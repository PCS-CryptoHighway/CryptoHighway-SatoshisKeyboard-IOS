//
//  SKKasaSayfasi.swift
//  CryptoHighway · Satoshi's Keyboard · Kasa takas sayfası (DERSLER KARAR 27 (a))
//
//  ═══ AKIŞ ═════════════════════════════════════════════════════════════════
//  yön (BUY | SELL) · adet (METİN, adımın katı) · canlı fiyat → tahmin
//  (aynı yuvarlama, `SKCoinPara.kasaTutari`) → REVIEW → ONAY diyaloğu →
//  tek POST (`SKCoinServisi.kasaTakasi`) → makbuz: RealizePop + Kasa defteri.
//
//  ═══ PARA YOLU YASALARI (`sk_coins_guard`) ════════════════════════════════
//  · Takas çağrısı YALNIZ onay diyaloğunun eylem gövdesinde (tek dokunuşta
//    para oynamaz; `gold_harcama_onayi_guard` Y1'in Kasa ikizi).
//  · Tekrar anahtarı girdiyle birlikte doğar; ağ hatasında AYNI anahtarla
//    yeniden denenir (sunucu ikinci kez ödetmez), girdi değişince yenilenir.
//  · Canlı tik yoksa tahmin YOK ve tuş kapalı — yedek fiyat yok, sayı
//    uydurulmaz. Dolumun fiyatı sunucunun o anki tikidir; ekrandaki tahmin
//    aynı kaynak (Binance akışı) ve aynı formüldür, makbuz sunucunun sayısıdır.
//  · Oyuncunun ödediği/aldığı sayı `netP1x`tir (makbuzda); `Double` değil.
//

import SwiftUI

struct SKKasaSayfasi: View {
    let hedef: SKKasaHedefi

    @EnvironmentObject private var userVM: UserViewModel
    @Environment(\.dismiss) private var kapat
    private let servis = SKCoinServisi.ortak

    @State private var yon: SKKasaYonu
    @State private var girdi = ""
    @State private var anahtar = UUID().uuidString
    @State private var onayAcik = false
    @State private var suruyor = false
    @State private var hata: SKKasaHatasi?
    @FocusState private var girdiOdakta: Bool

    init(hedef: SKKasaHedefi) {
        self.hedef = hedef
        _yon = State(initialValue: hedef.yon)
    }

    private var adim: String? { servis.cift(hedef.sembol)?.minQuantityCoin }

    var body: some View {
        SKTerminalBeslemeOkuyucu(sembol: hedef.sembol) { durum, tik, _ in
            let canli = durum == .canli
            let fiyatP1x = canli ? tik.flatMap { SKCoinPara.tikP1x($0.price) } : nil
            let denetim = SKKasaGirdi.denetle(girdi: girdi, adim: adim, fiyatP1x: fiyatP1x, yon: yon)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                    baslik(durum: durum)
                    yonPili
                    fiyatKarti(durum: durum, fiyat: tik?.price)
                    adetKarti
                    tahminKarti(denetim)
                    durumSatiri(denetim, canli: canli)
                    SKAksiyonTusu(
                        etiket: SKCoinMetin.t(suruyor ? "coin.kasa.suruyor" : "coin.kasa.gozden"),
                        bicim: .birincil,
                        acik: !suruyor && canli && Self.hazirMi(denetim),
                        basildi: {
                            girdiOdakta = false
                            hata = nil
                            onayAcik = true
                        }
                    )
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.vertical, normalizeHeight(16))
            }
            .background(Color.rdlZemin)
            .scrollDismissesKeyboard(.interactively)
            // ONAY — Kasa takasının TEK çağrı yeri bu gövdedir. Ortadaki modal
            // `.alert` (karede ölçüldü: `.confirmationDialog` iPhone'da REVIEW'a
            // bağlı baloncuk oldu, klavyeyle örtüştü ve "Vazgeç" görünmedi).
            .alert(onayBasligi(denetim), isPresented: $onayAcik) {
                Button(SKCoinMetin.t(yon == .alis ? "coin.kasa.onay.al" : "coin.kasa.onay.sat")) {
                    takasEt()
                }
                Button(SKCoinMetin.t("coin.kasa.onay.vazgec"), role: .cancel) {}
            } message: {
                Text(onayMesaji(denetim))
            }
        }
        // Ücret satırının iz kodu (UCT88WB1) sheet'in içinde kendi balon katmanıyla.
        .skIzAltSahnesi("coinKasa")
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .onChange(of: girdi) { _, _ in yeniAnahtar() }
        .onChange(of: yon) { _, _ in yeniAnahtar() }
        .onAppear {
            girdiOdakta = true
            kareArgumaniyla()
        }
    }

    /// KARE ARGÜMANI (DEBUG) — `-sk_kasa_adet 0.05` girdiyi doldurur,
    /// `-sk_kasa_onay` 3 sn sonra ONAY diyaloğunu açar. Diyalogun eylemine
    /// dokunmaz: takas yine oyuncunun "Buy/Sell" dokunuşudur.
    /// ⚠ RELEASE'te bu kod DERLENMEZ.
    private func kareArgumaniyla() {
        #if DEBUG
        let a = ProcessInfo.processInfo.arguments
        if let ix = a.firstIndex(of: "-sk_kasa_adet"), ix + 1 < a.count {
            girdi = a[ix + 1]
            girdiOdakta = false
        }
        if a.contains("-sk_kasa_onay") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) { onayAcik = true }
        }
        #endif
    }

    static func hazirMi(_ d: SKKasaGirdiDurumu) -> Bool {
        if case .hazir = d { return true }
        return false
    }

    // MARK: Parçalar

    private func baslik(durum: SKBeslemeDurumu) -> some View {
        HStack(spacing: normalizeWidth(8)) {
            Text(SKCoinMetin.t("coin.kasa.ad"))
                .rdlYazi(.ekranDegeri)
                .foregroundStyle(Color.rdlMetin)
                .skTekSatir()
            SKRozet(metin: hedef.sembol, renk: .rdlVurgu)
            Spacer(minLength: 0)
            SKCanliRozeti(durum: durum)
        }
    }

    private var yonPili: some View {
        HStack(spacing: 0) {
            ForEach(SKKasaYonu.allCases) { y in
                let secili = y == yon
                Button {
                    hapticFeedback(style: .light)
                    yon = y
                } label: {
                    // Rol kuralı: Item Terminal pilinin (`SKTerminalPili`) birebir
                    // görünümü — aynı rol, aynı malzeme; yön rengi tuşlarda.
                    Text(SKCoinMetin.t(y == .alis ? "coin.kasa.al" : "coin.kasa.sat"))
                        .rdlYazi(.rozet)
                        .skTekSatir()
                        .foregroundStyle(secili ? Color.inkOnAccent : Color.rdlSoluk)
                        .rdlTusIcBoslugu(.rozet, 8)
                        .padding(.vertical, normalize(2))
                        .background {
                            if secili {
                                RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi))
                                    .fill(Color.brandCyan)
                            }
                        }
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(secili ? [.isButton, .isSelected] : .isButton)
            }
        }
        .padding(normalize(2))
        .overlay(RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
        .fixedSize()
    }

    private func fiyatKarti(durum: SKBeslemeDurumu, fiyat: Double?) -> some View {
        SKYuzeyKarti(yogun: true) {
            HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                SKYuzeyEtiketi(metin: SKCoinMetin.t("coin.kasa.canliFiyat"))
                Spacer(minLength: 0)
                Text(verbatim: durum == .canli ? SKSanalDolar.fiyat(fiyat ?? .nan, dil: AppLocale.paraDili) : "—")
                    .rdlYazi(.buyukDeger)
                    .monospacedDigit()
                    .foregroundStyle(durum == .canli ? Color.rdlVeri : Color.rdlSoluk)
                    .skTekSatir()
            }
        }
    }

    private var adetKarti: some View {
        SKYuzeyKarti(yogun: true) {
            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                HStack(spacing: normalizeWidth(8)) {
                    SKYuzeyEtiketi(metin: SKCoinMetin.t("coin.kasa.adet"))
                    Spacer(minLength: 0)
                    TextField(adim ?? "0", text: $girdi)
                        .keyboardType(.decimalPad)
                        .focused($girdiOdakta)
                        .multilineTextAlignment(.trailing)
                        .rdlYazi(.buyukDeger)
                        .monospacedDigit()
                        .skTekSatir()
                        .foregroundStyle(Color.rdlMetin)
                        .frame(minHeight: 44)
                        .accessibilityLabel(Text(SKCoinMetin.t("coin.kasa.adet")))
                    Text(verbatim: hedef.sembol)
                        .rdlYazi(.satirMetni)
                        .foregroundStyle(Color.rdlSoluk)
                }
                if let adim {
                    Text(SKCoinMetin.t("coin.kasa.ipucu", adim, SKCoinPara.dolarMetni(p1x: SKCoinPara.asgariP1x, dil: AppLocale.paraDili)))
                        .rdlYazi(.etiket)
                        .foregroundStyle(Color.rdlSoluk)
                        .monospacedDigit()
                        .skTekSatir()
                }
            }
        }
    }

    @ViewBuilder
    private func tahminKarti(_ d: SKKasaGirdiDurumu) -> some View {
        SKYuzeyKarti(yogun: true) {
            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                if case .hazir(let t) = d {
                    satir(SKCoinMetin.t("coin.kasa.deger"), SKCoinPara.dolarMetni(p1x: t.brutP1x, dil: AppLocale.paraDili))
                    HStack(spacing: normalizeWidth(6)) {
                        SKYuzeyEtiketi(metin: SKCoinMetin.bicimli("coin.kasa.ucret"))
                        SKIzKodu("UCT88WB1")
                        Spacer(minLength: 0)
                        deger(SKCoinPara.dolarMetni(p1x: t.ucretP1x, dil: AppLocale.paraDili), renk: .rdlSoluk)
                    }
                    satir(SKCoinMetin.t(yon == .alis ? "coin.kasa.odersin" : "coin.kasa.alirsin"),
                          SKCoinPara.dolarMetni(p1x: t.netP1x, dil: AppLocale.paraDili), vurgu: true)
                } else {
                    satir(SKCoinMetin.t("coin.kasa.deger"), "—")
                    HStack(spacing: normalizeWidth(6)) {
                        SKYuzeyEtiketi(metin: SKCoinMetin.bicimli("coin.kasa.ucret"))
                        SKIzKodu("UCT88WB1")
                        Spacer(minLength: 0)
                        deger("—", renk: .rdlSoluk)
                    }
                    satir(SKCoinMetin.t(yon == .alis ? "coin.kasa.odersin" : "coin.kasa.alirsin"), "—", vurgu: true)
                }
                if yon == .alis, let bakiye = userVM.wallet.flatMap({ SKCoinPara.ondalik($0.p1xBalance) }) {
                    satir(SKCoinMetin.t("coin.kasa.bakiye"), SKCoinPara.dolarMetni(p1x: bakiye, dil: AppLocale.paraDili))
                }
            }
        }
    }

    private func satir(_ etiket: String, _ deger: String, vurgu: Bool = false) -> some View {
        HStack(spacing: normalizeWidth(6)) {
            SKYuzeyEtiketi(metin: etiket)
            Spacer(minLength: 0)
            self.deger(deger, renk: vurgu ? .rdlMetin : .rdlSoluk)
        }
    }

    private func deger(_ metin: String, renk: Color) -> some View {
        Text(verbatim: metin)
            .rdlYazi(.satirMetni)
            .monospacedDigit()
            .foregroundStyle(renk)
            .skTekSatir()
    }

    /// Tek satır durum — girdinin hâli ya da son takasın hatası.
    @ViewBuilder
    private func durumSatiri(_ d: SKKasaGirdiDurumu, canli: Bool) -> some View {
        if let hata {
            SKYuzeyDurumu(metin: SKCoinMetin.t(hata.metinAnahtari), renk: .rdlZarar)
        } else if !canli {
            SKYuzeyDurumu(metin: SKCoinMetin.t("coin.kasa.hata.fiyat"), renk: .rdlAmber)
        } else {
            switch d {
            case .bos, .hazir, .fiyatYok:
                EmptyView()
            case .bicimsiz:
                SKYuzeyDurumu(metin: SKCoinMetin.t("coin.kasa.hata.bicim"), renk: .rdlAmber)
            case .adimAlti:
                SKYuzeyDurumu(metin: SKCoinMetin.t("coin.kasa.hata.adimAlti"), renk: .rdlAmber)
            case .adimDisi:
                SKYuzeyDurumu(metin: SKCoinMetin.t("coin.kasa.hata.adimDisi"), renk: .rdlAmber)
            case .asgariAlti:
                SKYuzeyDurumu(metin: SKCoinMetin.t("coin.kasa.hata.asgari"), renk: .rdlAmber)
            }
        }
    }

    // MARK: Onay

    private func onayBasligi(_ d: SKKasaGirdiDurumu) -> String {
        let adet = SKCoinPara.girdiAdedi(girdi).map(SKCoinPara.coinMetni) ?? girdi
        return SKCoinMetin.t(yon == .alis ? "coin.kasa.onay.baslik.al" : "coin.kasa.onay.baslik.sat",
                             adet, hedef.sembol)
    }

    private func onayMesaji(_ d: SKKasaGirdiDurumu) -> String {
        guard case .hazir(let t) = d else { return SKCoinMetin.t("coin.kasa.hata.fiyat") }
        return SKCoinMetin.t(yon == .alis ? "coin.kasa.onay.mesaj.al" : "coin.kasa.onay.mesaj.sat",
                             SKCoinPara.dolarMetni(p1x: t.netP1x, dil: AppLocale.paraDili), SKCoinPara.dolarMetni(p1x: t.ucretP1x, dil: AppLocale.paraDili))
    }

    private func yeniAnahtar() {
        anahtar = UUID().uuidString
        hata = nil
    }

    // MARK: Takas — yalnız onay gövdesinden

    private func takasEt() {
        guard !suruyor, let adet = SKCoinPara.girdiAdedi(girdi) else { return }
        let istek = SKKasaIstegi(coinSymbol: hedef.sembol, side: yon.rawValue,
                                 quantity: SKCoinPara.coinMetni(adet), clientKey: anahtar)
        suruyor = true
        Task {
            let sonuc = await servis.kasaTakasi(istek)
            suruyor = false
            switch sonuc {
            case .success(let islem):
                makbuz(islem)
            case .failure(let h):
                hata = h
                SFXManager.shared.playEnhanced(ActionSound.error)
                HapticManager.fire(.error)
                // BAKİYE ESKİ KALMAZ (elle doğrulama 2026-10-02): ağ hatasında
                // takas sunucuda dolmuş olabilir; ret de eski bakiyeyle
                // verilmiş olabilir. Cüzdan + defter sunucudan yeniden okunur.
                userVM.getUserWallet(forceRefresh: true)
                Task { await servis.defterleriTazele() }
            }
        }
    }

    /// Makbuz: sheet kapanır, RealizePop sunucunun sayısını söyler (1.3
    /// `market.joinedCaravan` alımının grameri), cüzdan ve defter tazelenir.
    private func makbuz(_ islem: SKKasaIslemi) {
        HapticManager.fire(.success)
        userVM.getUserWallet(forceRefresh: true)
        Task { await servis.defterleriTazele() }
        let net = SKCoinPara.dolarMetni(p1xMetni: islem.netP1x, dil: AppLocale.paraDili) ?? "—"
        let ucret = SKCoinPara.dolarMetni(p1xMetni: islem.feeP1x, dil: AppLocale.paraDili) ?? "—"
        let payload = RealizePayload(
            heroText: (islem.alis ? "+" : "-") + SKSayi.dize(islem.quantity, dil: AppLocale.paraDili) + " " + islem.coinSymbol,
            subtitle: SKCoinMetin.t(islem.alis ? "coin.kasa.makbuz.alis" : "coin.kasa.makbuz.satis", net, ucret),
            header: SKCoinMetin.t("coin.kasa.ad"),
            magnitude: .medium,
            tone: .gain,
            sound: .reward
        )
        kapat()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            NotificationCenter.default.post(name: .realizePop, object: payload)
        }
    }
}

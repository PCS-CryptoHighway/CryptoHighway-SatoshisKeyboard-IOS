//
//  SKPaketlerKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M2 PACKS (I3-b)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Keyboard › Workshop › PACKS (`SKYol.skPacks`; çip hedefi I3-k'nın kabuk
//  kancası). Açık oranlı SK paketleri: Scroll Pack · Cosmetic Pack. Prototip
//  `screens/Packs.tsx`: başlık (PACKS etiketi · "Open a crate" · tek satır) ·
//  paket kartları · RECENT OPENINGS (roll · nonce) · sandık.
//
//  ═══ BİR AD = BİR ANLAM (M2 §2.2) ═════════════════════════════════════════
//  Buradaki "pack" oyun içi parayla açılan açık oranlı sandıktır. Mağazanın
//  gerçek parayla satılan 4 paketi STORE'da aynen durur; bu ekranın altındaki
//  tek satır "Store bundles ›" oraya gider (`pushPurchase(.packs)`), ⓘ
//  `packs.currency` farkı yazar.
//
//  ═══ ÖNCE ONAY (`gold_harcama_onayi_guard` Y1/Y2/Y6) ══════════════════════
//  OPEN tek dokunuşta harcamaz: onay diyaloğu fiyatı, zincir ücretini ve
//  oyuncunun BAKİYESİNİ gösterir; harcama çağrısı (`paketAc`) yalnız diyaloğun
//  gövdesindedir. Diyalog bir frendir, satış yüzeyi değil — baskı dili yok.
//
//  ═══ BAKİYE ÖNCEDEN (KARAR 55 e) ════════════════════════════════════════
//  Bakiye `/sk/wallet`tan (gold · H2O · KEYS) OPEN'dan önce okunur; kart
//  yetmeyen bakiyede düğmeyi basılmadan kapatır. KEYS sütunu ve bakiyesi
//  yalnız katalog `keys` verdiğinde görünür (sunucu yüklemi).
//
//  ═══ HEDİYE PAKETİ (S2-k) ═════════════════════════════════════════════════
//  Cosmetic Pack'te `gift.available` doğruysa "OPEN GIFT PACK"; aynı onay
//  alert'inden geçer (fiyat satırı yok — ücretsiz; ⓘ `packs.gift` cümlesi).
//
//  ═══ DÜRÜST BOŞ HÂL ═══════════════════════════════════════════════════════
//  OFFLINE (adres yok) · oturum yok · modül kapalı (404) · hesap bağlanmalı
//  (409) · ulaşılamadı: her biri tek satırla söylenir; uydurma paket, örnek
//  oran, "yakında" yok.
//

import SwiftUI

/// Onay bekleyen açılış.
private struct SKPaketIstegi: Identifiable, Equatable {
    let paket: SKPaketDTO
    let para: SKPaketParasi
    /// S2-k hediye paketi — ücretsiz, cüzdan başına bir kez.
    var hediye = false
    var id: String { hediye ? "\(paket.id)|gift" : "\(paket.id)|\(para.rawValue)" }
}

/// Ekranda açık duran sandık.
private struct SKAcikSandik: Equatable {
    let istek: SKPaketIstegi
    var acilis: SKPaketAcilisiDTO?
}

struct SKPaketlerKoku: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject private var userVM: UserViewModel
    @Environment(\.skBilgiAc) private var bilgiAc

    @State private var servis = SKPaketServisi.ortak
    @State private var paralar: [String: SKPaketParasi] = [:]
    @State private var onayBekleyen: SKPaketIstegi?
    @State private var sandik: SKAcikSandik?
    @State private var hatalar: [String: SKPaketHatasi] = [:]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: normalize(16)) {
                baslik
                durumSatiri
                ForEach(servis.paketler) { paket in
                    SKPaketKarti(paket: paket,
                                 para: paraBaglami(paket),
                                 bakiye: bakiyeSayisi(secilenPara(paket)),
                                 keysKazanilir: keysKazanilir(paket),
                                 hata: hatalar[paket.id]) {
                        hatalar[paket.id] = nil
                        onayBekleyen = SKPaketIstegi(paket: paket, para: secilenPara(paket))
                    } hediyeAc: {
                        hatalar[paket.id] = nil
                        onayBekleyen = SKPaketIstegi(paket: paket, para: .gold, hediye: true)
                    }
                }
                if servis.durum == .hazir { defter }
                magazaSatiri
            }
            .padding(normalize(12))
            .padding(.bottom, AltSeritAcikligi.pay)
        }
        .pageTitle(sayfaBasligi)
        .skM3KokZemini()
        // Onay bir ALERT'tir: iki seçenek (Aç · Vazgeç) + mesajda fiyat, ücret,
        // bakiye. Dize literalleri çağrının DIŞINDA (`alert_dili_guard`).
        .alert(onayBasligi, isPresented: onayAcik, presenting: onayBekleyen) { istek in
            Button(onayDugmesi(istek)) {
                sandik = SKAcikSandik(istek: istek, acilis: nil)
                Task {
                    let sonuc = await SKPaketServisi.ortak.paketAc(istek.paket, para: istek.para, hediye: istek.hediye)
                    switch sonuc {
                    case .success(let a):
                        RDLMotion.akici(RDLMotion.reveal) { sandik?.acilis = a }
                    case .failure(let h):
                        sandik = nil
                        hatalar[istek.paket.id] = h
                    }
                }
            }
            Button(vazgecMetni, role: .cancel) {}
        } message: { istek in
            Text(onayMesaji(istek))
        }
        .overlay {
            if let s = sandik {
                SKSandik(paketAdi: sandikAdi(s),
                         acilis: s.acilis,
                         odenen: odenenMetni(s)) {
                    RDLMotion.akici(RDLMotion.state) { sandik = nil }
                }
                .transition(.opacity)
            }
        }
        .task {
            await servis.yukle()
            #if DEBUG
            SKPaketProbu.kos(servis: servis) { istek in
                onayBekleyen = SKPaketIstegi(paket: istek.0, para: istek.1)
            }
            #endif
        }
        .refreshable { await servis.yukle() }
    }

    // MARK: - Başlık

    private var sayfaBasligi: String { AppLocale.t("sk.paket.sayfa", value: "Packs") }

    private var baslik: some View {
        VStack(alignment: .leading, spacing: normalize(4)) {
            Text(AppLocale.t("sk.paket.etiket", value: "PACKS"))
                .rdlYazi(.etiket)
                .skTekSatir()
                .foregroundStyle(Color.rdlSoluk)
            Text(AppLocale.t("sk.paket.baslik", value: "Open a crate"))
                .rdlYazi(.ekranDegeri)
                .skTekSatir()
                .foregroundStyle(Color.rdlMetin)
            HStack(spacing: normalize(6)) {
                Text(AppLocale.t("sk.paket.alt", value: "Public odds, verifiable rolls, 85% back at opening."))
                    .rdlYazi(.satirMetni)
                    .skTekSatir()
                    .foregroundStyle(Color.rdlSoluk)
                SKBilgiDugmesi(kimlik: "packs.odds")
            }
            Text(bakiyeMetni)
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .skTekSatir()
                .foregroundStyle(Color.rdlMetin)
        }
    }

    @ViewBuilder private var durumSatiri: some View {
        if let metin = durumMetni {
            Text(metin)
                .rdlYazi(.satirMetni)
                .skTekSatir()
                .foregroundStyle(Color.rdlSoluk)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(RDLOlcu.kartIcBosluk)
                .cardStyle()
        }
        // KARAR 167 (2) · #231: bayrak kapalıyken kök çıkmaz sokak olmaz — TEK düğme, açık bir yere.
        if case .kapali = servis.durum { SKKapaliYonDugmesi(kendi: .skPacks) }
    }

    private var durumMetni: String? {
        switch servis.durum {
        case .bilinmiyor, .yukleniyor:
            return servis.paketler.isEmpty ? AppLocale.t("sk.paket.yukleniyor", value: "Loading packs…") : nil
        case .offline:
            return AppLocale.t("sk.paket.offline", value: "OFFLINE — packs open when the server is reachable.")
        case .oturumYok:
            // KARAR 93 (Blok 240): yerel oturum yok = hesap hâli, tek söz.
            return SKM3KokDurumu.hesap.metin
        case .kapali(let h):
            return h.metin
        case .hazir:
            return servis.paketler.isEmpty ? AppLocale.t("sk.paket.bos", value: "No packs on this server.") : nil
        }
    }

    // MARK: - Defter

    private var defter: some View {
        VStack(alignment: .leading, spacing: normalize(6)) {
            HStack {
                Text(AppLocale.t("sk.paket.defter", value: "RECENT OPENINGS"))
                    .rdlYazi(.etiket)
                    .skTekSatir()
                    .foregroundStyle(Color.rdlSoluk)
                Spacer(minLength: 0)
                SKBilgiDugmesi(kimlik: "packs.odds")
            }
            if servis.acilislar.isEmpty {
                emptyState
            } else {
                ForEach(servis.acilislar.prefix(6)) { a in
                    HStack(spacing: normalize(8)) {
                        Circle()
                            .fill(a.nadirlik?.renk ?? Color.rdlSoluk)
                            .frame(width: normalize(8), height: normalize(8))
                        Text(defterAdi(a))
                            .rdlYazi(.satirMetni)
                            .skTekSatir()
                            .foregroundStyle(Color.rdlMetin)
                        Spacer(minLength: normalize(8))
                        Text(zarMetni(a))
                            .rdlYazi(.satirMetni)
                            .monospacedDigit()
                            .skTekSatir()
                            .foregroundStyle(Color.rdlSoluk)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
        .padding(RDLOlcu.kartIcBosluk)
        .cardStyle()
    }

    /// Defterin boş hâli — dört parça (`bos_durum_altin_standart_guard`):
    /// glif · başlık · SEBEP · kapı. Kapı zarın nasıl doğrulandığını anlatan
    /// ⓘ sayfasını açar (uydurma satır yok, "yakında" yok).
    private var emptyState: some View {
        HStack(alignment: .top, spacing: normalize(8)) {
            Image(systemName: "shippingbox")
                .foregroundStyle(Color.rdlSoluk)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: normalize(2)) {
                Text(AppLocale.t("sk.paket.defterBosBaslik", value: "No openings yet"))
                    .rdlYazi(.satir)
                    .skTekSatir()
                    .foregroundStyle(Color.rdlMetin)
                Text(AppLocale.t("sk.paket.defterBos", value: "Your openings appear here with their roll and nonce."))
                    .rdlYazi(.satirMetni)
                    .skTekSatir()
                    .foregroundStyle(Color.rdlSoluk)
                Button {
                    hapticFeedback(style: .light)
                    bilgiAc(SKBilgiIstegi(kimlik: "packs.odds", canli: []))
                } label: {
                    Text(AppLocale.t("sk.paket.defterBosKapi", value: "How rolls are checked ›"))
                        .rdlYazi(.satirMetni)
                        .skTekSatir()
                        .foregroundStyle(Color.rdlVurgu)
                        .frame(minHeight: normalize(44))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var magazaSatiri: some View {
        Button {
            hapticFeedback(style: .light)
            router.pushPurchase(tab: .packs)
        } label: {
            HStack {
                Text(AppLocale.t("sk.paket.magaza", value: "Store bundles"))
                    .rdlYazi(.satir)
                    .skTekSatir()
                    .foregroundStyle(Color.rdlMetin)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .foregroundStyle(Color.rdlSoluk)
            }
            .frame(height: normalize(44))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Onay

    private var onayAcik: Binding<Bool> {
        Binding(get: { onayBekleyen != nil }, set: { if !$0 { onayBekleyen = nil } })
    }

    private var vazgecMetni: String { AppLocale.t("sk.paket.onay.vazgec", value: "Cancel") }

    private var onayBasligi: String {
        AppLocale.t("sk.paket.onay.baslik", value: "Open this pack?")
    }

    private func onayDugmesi(_ i: SKPaketIstegi) -> String {
        let ac = AppLocale.t("sk.paket.onay.ac", value: "Open")
        guard !i.hediye, let f = i.paket.price.deger(i.para) else { return ac }
        return "\(ac) · \(i.para.metin(f, dil: AppLocale.paraDili))"
    }

    private func onayMesaji(_ i: SKPaketIstegi) -> String {
        var satirlar: [String] = [i.paket.ad]
        if i.hediye {
            // Ücretsiz: fiyat ve bakiye satırı yok; ⓘ `packs.gift` cümlesi.
            satirlar.append(SKPaketMetin.t("paket.hediye.onay"))
            satirlar.append(AppLocale.t("sk.paket.onay.geriAlim",
                                        value: "You can sell the item back for 85% right after opening."))
            return satirlar.joined(separator: "\n")
        }
        if let f = i.paket.price.deger(i.para) {
            var fiyat = AppLocale.t("sk.paket.onay.fiyat", value: "Price") + ": " + i.para.metin(f, dil: AppLocale.paraDili)
            if let u = i.paket.chainFee?.deger(i.para) {
                fiyat += " + " + i.para.metin(u, dil: AppLocale.paraDili) + " " + AppLocale.t("sk.paket.onay.ucret", value: "chain fee")
            }
            satirlar.append(fiyat)
        }
        satirlar.append(AppLocale.t("sk.paket.bakiye", value: "Balance") + ": " + bakiye(i.para))
        satirlar.append(AppLocale.t("sk.paket.onay.geriAlim",
                                    value: "You can sell the item back for 85% right after opening."))
        return satirlar.joined(separator: "\n")
    }

    // MARK: - Bakiye

    /// Gold: oyuncunun envanterindeki yığın (`goldItem`, üst çubukla aynı
    /// kaynak) ya da son sunucu cevabı. H2O ve KEYS: yalnız sunucunun
    /// söylediği (`/sk/wallet` ya da açılış cevabı); bilinmiyorsa `nil`
    /// (uydurma sayı yok).
    private func bakiyeSayisi(_ p: SKPaketParasi) -> Int? {
        switch p {
        case .gold: return userVM.goldBakiyesi ?? servis.bakiye?.deger(.gold)
        case .h2o, .keys: return servis.bakiye?.deger(p)
        }
    }

    private func bakiye(_ p: SKPaketParasi) -> String {
        bakiyeSayisi(p).map { p.metin($0, dil: AppLocale.paraDili) } ?? "—"
    }

    /// KEYS bakiyesi yalnız katalog KEYS sütununu verdiğinde başlıkta (KARAR 55 e).
    private var bakiyeMetni: String {
        var s = AppLocale.t("sk.paket.bakiye", value: "Balance") + ": " + bakiye(.gold)
        if servis.bakiye?.deger(.h2o) != nil { s += " · " + bakiye(.h2o) }
        if servis.paketler.contains(where: { $0.paralar.contains(.keys) }), servis.bakiye?.deger(.keys) != nil {
            s += " · " + bakiye(.keys)
        }
        return s
    }

    /// KEYS kaynak satırının hâli: `/sk/wallet keysEarnable`; cüzdan okunamadıysa
    /// kataloğun kendisi (sunucu `keys` fiyatını yalnız AYNI yüklem doğruyken verir).
    private func keysKazanilir(_ p: SKPaketDTO) -> Bool {
        servis.keysEarnable ?? p.paralar.contains(.keys)
    }

    // MARK: - Yardımcılar

    /// Seçilen para katalogda artık yoksa (ör. KEYS sütunu 409 PACK_CURRENCY_CLOSED
    /// sonrası kalktı) ilk sunulan paraya düşer.
    private func secilenPara(_ p: SKPaketDTO) -> SKPaketParasi {
        if let s = paralar[p.id], p.paralar.contains(s) { return s }
        return p.paralar.first ?? .gold
    }

    private func paraBaglami(_ p: SKPaketDTO) -> Binding<SKPaketParasi> {
        Binding(get: { secilenPara(p) }, set: { paralar[p.id] = $0; hatalar[p.id] = nil })
    }

    /// Prototip `Crate` başlığı: `COSMETIC PACK · GIFT` (`Packs.tsx:154`).
    private func sandikAdi(_ s: SKAcikSandik) -> String {
        let hediye = s.acilis?.hediye ?? s.istek.hediye
        return hediye ? s.istek.paket.ad + " · " + SKPaketMetin.t("paket.hediye.etiket") : s.istek.paket.ad
    }

    /// Hediyede ödenen yok (fiyat 0) — makbuz satırı çizilmez.
    private func odenenMetni(_ s: SKAcikSandik) -> String? {
        if s.acilis?.hediye ?? s.istek.hediye { return nil }
        let para = s.acilis?.para ?? s.istek.para
        guard let f = s.acilis?.price ?? s.istek.paket.price.deger(para) else { return nil }
        return para.metin(f, dil: AppLocale.paraDili)
    }

    private func defterAdi(_ a: SKPaketAcilisiDTO) -> String {
        let o = a.reward
        if o.type == "cosmetic" { return o.name ?? AppLocale.t("sk.paket.kozmetik", value: "Cosmetic") }
        return "\(o.copy ?? 0) Copy · \(o.boost ?? 0) Boost"
    }

    private func zarMetni(_ a: SKPaketAcilisiDTO) -> String {
        var s: [String] = []
        if let bps = a.roll?.bps { s.append("roll \(bps)") }
        if let n = a.roll?.nonce { s.append("nonce \(n)") }
        if a.soldBackAt != nil { s.append(AppLocale.t("sk.paket.satildi", value: "sold back")) }
        return s.joined(separator: " · ")
    }
}

#if DEBUG
/// `-sk_paket onay` — kare kapısı: paketler yüklendiyse ilk paketin onay
/// diyaloğunu GERÇEK yoldan açar (oyuncunun OPEN dokunuşunun kurduğu istek).
/// Harcamaz; diyalog açık kalır. Liste boşsa (OFFLINE, sunucu yok) hiçbir şey
/// uydurmaz, konsola "ölçülemedi" basar. RELEASE'te derlenmez.
@MainActor
enum SKPaketProbu {
    static func kos(servis: SKPaketServisi, onay: (( SKPaketDTO, SKPaketParasi)) -> Void) {
        let a = ProcessInfo.processInfo.arguments
        guard let ix = a.firstIndex(of: "-sk_paket"), ix + 1 < a.count else { return }
        guard let ilk = servis.paketler.first else {
            print("[skPaket] probe \(a[ix + 1]): paket listesi boş (durum=\(servis.durum)) — ölçülemedi")
            return
        }
        switch a[ix + 1] {
        case "onay": onay((ilk, ilk.paralar.first ?? .gold))
        default: print("[skPaket] probe: bilinmeyen senaryo \(a[ix + 1])")
        }
    }
}
#endif

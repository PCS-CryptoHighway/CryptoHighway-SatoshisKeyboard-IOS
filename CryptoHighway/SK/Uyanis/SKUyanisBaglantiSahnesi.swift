//
//  SKUyanisBaglantiSahnesi.swift
//  CryptoHighway · Satoshi's Keyboard uyanışı (M1-C5c)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  İki vuruş: **connect** (cüzdan kartı + sheet) ve **identity** (bağlı
//  hesabın kimliği). Kaynak: prototip `ConnectStage.tsx` + M0 `connectStage()`;
//  zamanlar `SKUyanisZamanlari` (A3): leaderboard → connect
//  `BOARD_TO_CONNECT_MS`, identity → arcade-call `IDENTITY_MS`.
//
//  ═══ PROTOTİPTEN BİLEREK SAPAN (yazılı) ═══════════════════════════════════
//  · Sheet: Passkey → Sign in with Apple · Social → Google (plan §0.3 Uyanış).
//    Kripto cüzdan markaları YOK ve "yakında" yazılmaz (AI Automation S9 L238).
//  · "Starter pack: +$10,000 · +300 gold · +40 H2O" vaat satırı YOK: paket artık
//    her bağlama yolunda sunucuda iniyor (S2-e' Server `ff264cff`, KARAR 36
//    `d86d8088`) ve inen paket ACTIVITY defterinde GERÇEK satır olarak görünür;
//    önceden sayı yazılmaz (S9). Sheet ayrıca KEYS bakiyesini çizer (#95 h16).
//  · SK·AI satırı "Paragon is mine for 30 minutes" demiyor: 30 dakikalık
//    deneme sunucuda yok. Cümle strike'ta gerçekten olanı söyler.
//  · Kimlik etiketi hesabın GERÇEK hâlini yazar: bağlıysa "CONNECTED · Apple",
//    misafirse "GUEST" (probe'da kartın yalanı olmaz).
//

import FirebaseAuth
import SwiftUI

// MARK: - CONNECT

struct SKUyanisBaglantiKarti: View {
    let akis: SKUyanisAkisi
    @State private var sheetAcik = false

    var body: some View {
        let servis = SKCuzdanServisi.ortak
        let acik = servis.acik == true
        VStack(spacing: normalize(8)) {
            Text(SKUyanisMetin.t("uyanis.baglanti.baslik"))
                .rdlYazi(.kartBasligi)
                .skTekSatir()
                .foregroundStyle(Color.rdlMetin)
            // "Connect in 3 seconds · N gold waiting" — gold sayısı SUNUCUDAN, yoksa satır sayısız.
            Text(verbatim: altSatir())
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlSoluk)
                .multilineTextAlignment(.center)
            if let not = akis.cuzdanNotu {
                Text(verbatim: not.metin)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlZarar)
                    .multilineTextAlignment(.center)
            }
            // Telefonda ALT ALTA (prototip `ConnectStage.tsx:33` `flex-col … sm:flex-row`;
            // orkestra denetimi 11): BAĞLA · ŞİMDİ DEĞİL · ⓘ — M0 ile aynı sıra.
            VStack(spacing: normalize(8)) {
                Button {
                    SFXManager.shared.haptic(.medium)
                    SKSesCalar.ortak.cal(.click)
                    sheetAcik = true
                } label: {
                    Text(SKUyanisMetin.t("uyanis.baglanti.bagla"))
                        .rdlYazi(.dugme)
                        .skTekSatir()
                        .foregroundStyle(Color.rdlVurguUstu)
                        .rdlTusIcBoslugu(.dugme, 20)
                        .frame(minHeight: 44)
                        .background(Color.rdlVurgu, in: RoundedRectangle(cornerRadius: normalize(6)))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(!acik || akis.kimlikBekleniyor)
                .compositingGroup()
                .opacity(acik ? 1 : 0.4)
                Button {
                    SFXManager.shared.haptic(.light)
                    akis.baglantiyiErtele()
                } label: {
                    // Sessiz düğme rolü (`.dugme` + soluk) — canlı kartın ŞİMDİ KAPAT'ı ile aynı.
                    Text(SKUyanisMetin.t("uyanis.baglanti.sonra"))
                        .rdlYazi(.dugme)
                        .skTekSatir()
                        .foregroundStyle(Color.rdlSoluk)
                        .padding(.horizontal, normalize(12))
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(akis.kimlikBekleniyor)
                SKBilgiDugmesi(kimlik: "wallet.connect")
            }
            // Kapalı tuş NEDENİNİ söyler (`olu_tap_guard`): 404 kapalı · hesap
            // isteyen cevap hesap cümlesi · ağ/5xx OFFLINE (Blok 211). Kapı henüz
            // sorulmadıysa (`nil`) sebep yok, satır yok.
            if !acik, servis.acik != nil {
                Text(servis.hesap ? SKM3KokDurumu.hesap.metin : (servis.kapali ? SKUyanisMetin.t("uyanis.cuzdan.kapali") : SKM3KokDurumu.offline.metin))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlSoluk)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(normalize(16))
        .frame(maxWidth: .infinity)
        .background(Color.rdlKart.opacity(0.95), in: RoundedRectangle(cornerRadius: normalize(8)))
        .overlay(RoundedRectangle(cornerRadius: normalize(8)).stroke(Color.rdlVurgu, lineWidth: 1))
        .sheet(isPresented: $sheetAcik) {
            SKUyanisCuzdanSheet(akis: akis) { sheetAcik = false }
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        // Bağlanınca sheet kapanır; akış identity'ye geçer.
        .onChange(of: akis.vurus) { _, v in if v != .connect { sheetAcik = false } }
    }

    private func altSatir() -> String {
        let bas = SKUyanisMetin.t("uyanis.baglanti.alt")
        guard let g = SKUyanisGoldDeposu.ortak.gold else { return bas }
        return bas + " · " + String(format: SKUyanisMetin.t("uyanis.baglanti.gold"), TrueScale.exact(g, dil: AppLocale.paraDili))
    }
}

/// Cüzdan sheet'i: iki gerçek kapı (Apple · Google). Kimlik penceresi
/// sistemindir; biz yalnız sonucu yazarız.
/// #95 h16 — cüzdan sheet'inin KEYS satırı (web `Wallet.tsx:146` `TokenRow symbol="KEYS"` · M0 `frag.wallet`).
/// Miktar sunucunun `balances.keyUnits`'inden `SKKeysBicim` ile (4 hane, kayan nokta yok); servis açık
/// değilse ya da alan yoksa OFFLINE — sayı uydurulmaz (h.42: KEY'in piyasa fiyatı yok, yalnız oyun bakiyesi).
enum SKUyanisKeysSatiri {
    static func miktar(acik: Bool?, keyUnits: Int?, dil: SKParaDili) -> String? {
        guard acik == true, let keyUnits else { return nil }
        return SKKeysBicim.metin(keyUnits, dil: dil)
    }
}

private struct SKUyanisCuzdanKeysSatiri: View {
    var body: some View {
        let servis = SKCuzdanServisi.ortak
        let miktar = SKUyanisKeysSatiri.miktar(acik: servis.acik, keyUnits: servis.durum?.balances?.keyUnits,
                                               dil: AppLocale.paraDili)
        VStack(alignment: .leading, spacing: normalize(2)) {
            HStack(spacing: normalize(6)) {
                Text(SKUyanisMetin.t("uyanis.cuzdan.keys"))
                    .rdlYazi(.etiket)
                    .skTekSatir()
                    .foregroundStyle(Color.rdlSoluk)
                SKBilgiDugmesi(kimlik: "craft.lanes")
                Spacer(minLength: 0)
                Text(verbatim: miktar ?? SKUyanisMetin.t("uyanis.rozet.cevrimdisi"))
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .skTekSatir()
                    .foregroundStyle(miktar == nil ? Color.rdlSoluk : Color.rdlMetin)
            }
            Text(SKUyanisMetin.t("uyanis.cuzdan.keys.not"))
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlSoluk)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }
}

private struct SKUyanisCuzdanSheet: View {
    let akis: SKUyanisAkisi
    let kapat: () -> Void
    @EnvironmentObject private var authVM: AuthViewModel
    /// Sheet'in KENDİ ⓘ sayfası: kökün sayfası sistem sheet'inin ARKASINDA
    /// kalıyordu — görünmez sayfa, donmuş akış (orkestra denetimi 6). Sayfa
    /// burada sheet'in ZStack kardeşi; kaynak izi balonu da sheet'in alt sahnesinde.
    @State private var bilgiIstegi: SKBilgiIstegi?

    var body: some View {
        ZStack(alignment: .bottom) {
            govde
                .environment(\.skBilgiAc, { bilgiIstegi = $0 })
            SKBilgiSayfasi(istek: $bilgiIstegi)
        }
        .skIzAltSahnesi("uyanis.cuzdan")
    }

    private var govde: some View {
        VStack(spacing: normalize(16)) {
            HStack {
                Text(SKUyanisMetin.t("uyanis.cuzdan.baslik"))
                    .rdlYazi(.kartBasligi)
                    .skTekSatir()
                    .foregroundStyle(Color.rdlMetin)
                Spacer(minLength: 0)
                SKBilgiDugmesi(kimlik: "wallet.connect")
            }
            Text(SKUyanisMetin.t("uyanis.cuzdan.alt"))
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlSoluk)
                .frame(maxWidth: .infinity, alignment: .leading)
            // Rol kuralı: CH'nin kendi Apple/Google düğmeleri (`OAuthReauthSheet`) —
            // aynı yazı, aynı yükseklik, aynı köşe. Zemin KOYU sheet'te HIG'in koyu
            // zemin stili: Apple BEYAZ düğme + siyah logo/yazı (siyah düğme koyu
            // zeminde ≈1,1:1 kontrasttı — orkestra denetimi 11); Google açık zemin
            // + mürekkep. CH'nin `OAuthReauthSheet`ine dokunulmadı (açık zemin).
            VStack(spacing: 12) {
                kapi(.apple, zemin: .white, yazi: Color.oauthMurekkep) {
                    Label(SKUyanisMetin.t(SKCuzdanSaglayici.apple.metinAnahtari), systemImage: "applelogo")
                } kimlik: {
                    try await authVM.getAppleCredential()
                }
                kapi(.google, zemin: .colorTextDark, yazi: Color.oauthMurekkep) {
                    Label(SKUyanisMetin.t(SKCuzdanSaglayici.google.metinAnahtari), image: "google")
                } kimlik: {
                    try await authVM.getGoogleCredential()
                }
            }
            if let not = akis.cuzdanNotu {
                Text(verbatim: not.metin)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlZarar)
                    .multilineTextAlignment(.center)
            }
            // M0 `frag.wallet` › KEYS satırı (#95 h16 · web `Wallet.tsx:146`): oyun içi bakiye.
            SKUyanisCuzdanKeysSatiri()
            // M0 `frag.wallet` › ACTIVITY (iOS Blok 363 · KARAR 115 S3): defterin son
            // 30 para satırı; kaydırılır, sheet `.large`a çekilebilir.
            ScrollView(showsIndicators: false) {
                SKUyanisCuzdanHareketleri()
            }
            .frame(maxHeight: .infinity)
            Button(action: kapat) {
                Text(AppLocale.t("common.cancel"))
                    .rdlYazi(.dugme)
                    .skTekSatir()
                    .foregroundStyle(Color.rdlSoluk)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(akis.kimlikBekleniyor)
        }
        .padding(normalize(16))
        .background(Color.rdlZemin.ignoresSafeArea())
        .overlay { if akis.kimlikBekleniyor { ProgressView().tint(Color.rdlVurgu) } }
    }

    private func kapi<E: View>(_ s: SKCuzdanSaglayici, zemin: Color, yazi: Color,
                               @ViewBuilder etiket: @escaping () -> E,
                               kimlik: @escaping () async throws -> AuthCredential) -> some View {
        Button {
            SFXManager.shared.playEnhanced(.login, haptic: .medium)
            akis.bagla(s, kimlik: kimlik)
        } label: {
            etiket()
                .font(.interOlcekli(normalize(14), relativeTo: .subheadline, weight: .semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, normalizeHeight(12))
                .background(zemin)
                .foregroundStyle(yazi)
                .clipShape(RoundedRectangle(cornerRadius: normalize(12)))
        }
        .buttonStyle(LFAPressStyle())
        .disabled(akis.kimlikBekleniyor)
    }
}

// MARK: - IDENTITY

/// Bağlı hesabın kimliği: etiket (hesabın GERÇEK hâli) · handle (glitch 900 ms)
/// · gerçek gold · SK·AI satırı (38 ms/harf, 1.200 ms sonra) · kendi klavyesi.
struct SKUyanisKimlikSahnesi: View {
    let akis: SKUyanisAkisi
    @EnvironmentObject private var authVM: AuthViewModel

    /// Prototip `Identity`: sekiz tık (150 + i·90 ms), yazı 1.200 ms sonra, 38 ms/harf, glitch 900 ms.
    static let tikSayisi = 8
    static let tikBaslangicMs = 150
    static let tikAdimiMs = 90
    static let yaziGecikmesiMs = 1_200
    static let harfMs = 38
    static let glitchMs = 900

    var body: some View {
        let bas = akis.kimlikBaslangic ?? Date()
        let durum = SKCuzdanServisi.ortak.durum
        VStack(spacing: normalize(12)) {
            Text(verbatim: etiket(durum))
                .rdlYazi(.etiket)
                .skTekSatir()
                .foregroundStyle(Color.rdlSoluk)
            HStack(spacing: normalize(8)) {
                SKGlitchYazi(metin: authVM.user?.username ?? SKUyanisMetin.t("uyanis.kimlik.adsiz"), bas: bas)
                SKBilgiDugmesi(kimlik: "wallet.handle")
            }
            if let g = SKUyanisGoldDeposu.ortak.gold {
                HStack(spacing: normalize(6)) {
                    Text(verbatim: String(format: SKUyanisMetin.t("uyanis.kimlik.gold"), TrueScale.exact(g, dil: AppLocale.paraDili)))
                        .rdlYazi(.satirMetni)
                        .foregroundStyle(Color.rdlSoluk)
                    SKBilgiDugmesi(kimlik: "bar.gold")
                }
                .skTekSatir()
            }
            SKKimlikAISatiri(bas: bas)
            HStack(spacing: normalize(12)) {
                VStack(alignment: .leading, spacing: normalize(2)) {
                    // #378: satır cüzdanın `keyboard.equipped`inden (sabit «Standard +0» yalnız
                    // sunucunun varsayılan yuvası için doğru: `equipped: null`).
                    let klavye = SKUyanisKimlikKlavyesi.coz(SKCuzdanServisi.ortak)
                    Text(verbatim: klavye.ad)
                        .rdlYazi(.satirMetni).fontWeight(.bold).skTekSatir()
                        .foregroundStyle(klavye.durumSatiri ? Color.rdlSoluk : Color.rdlMetin)
                    if let alt = klavye.alt(dil: AppLocale.paraDili) {
                        Text(verbatim: alt)
                            .rdlYazi(.satirMetni).skTekSatir()
                            .foregroundStyle(Color.rdlSoluk)
                    }
                }
                Spacer(minLength: 0)
                SKBilgiDugmesi(kimlik: "bar.standard")
            }
            .padding(.horizontal, normalize(12))
            .padding(.vertical, normalize(8))
            .background(Color.rdlKart.opacity(0.9), in: RoundedRectangle(cornerRadius: normalize(6)))
            .overlay(RoundedRectangle(cornerRadius: normalize(6)).stroke(Color.rdlCizgi, lineWidth: 1))
        }
        .frame(maxWidth: .infinity)
        // Handle sunucudan (`/users/me`): probe yolunda profil daha çekilmemiş olabilir.
        .onAppear { if authVM.user == nil { authVM.getAuthUser() } }
        .task {
            // Sekiz yükselen tık (prototip `play('tick', {gain: 0.25, rate: 1 + i*0.06})`).
            for i in 0..<Self.tikSayisi {
                try? await Task.sleep(for: .milliseconds(i == 0 ? Self.tikBaslangicMs : Self.tikAdimiMs))
                guard !Task.isCancelled else { return }
                SKSesCalar.ortak.cal(.tick, kazanc: 0.25, perde: 1 + Double(i) * 0.06)
            }
        }
    }

    private func etiket(_ d: SKCuzdanDurumuDTO?) -> String {
        guard let d, d.connected || d.account.linked else { return SKUyanisMetin.t("uyanis.kimlik.misafir") }
        if let p = d.provider, let s = SKCuzdanSaglayici(rawValue: p) {
            return SKUyanisMetin.t("uyanis.kimlik.bagli") + " · " + SKUyanisMetin.t(s.metinAnahtari)
        }
        return SKUyanisMetin.t("uyanis.kimlik.bagli")
    }
}

/// Prototip `GlitchText`: 900 ms boyunca harfler rastgele glifle titrer,
/// soldan sağa yerine oturur. Kadans harf saati (`.periodic` 38 ms), kare hızı değil.
private struct SKGlitchYazi: View {
    let metin: String
    let bas: Date
    private static let glifler = Array("#@%&$*+=?!<>/\\|0123456789")

    var body: some View {
        TimelineView(.periodic(from: bas, by: Double(SKUyanisKimlikSahnesi.harfMs) / 1000)) { baglam in
            let e = baglam.date.timeIntervalSince(bas) * 1000 / Double(SKUyanisKimlikSahnesi.glitchMs)
            let oran = min(1, max(0, e))
            let sabit = Int((Double(metin.count) * oran).rounded(.down))
            let harfler = Array(metin)
            let govde = String(harfler.enumerated().map { i, h -> Character in
                if i < sabit || h == " " { return h }
                // Deterministik karışıklık: an + konum (saf, `Int.random` yok).
                let k = Int(baglam.date.timeIntervalSinceReferenceDate * 1000) / SKUyanisKimlikSahnesi.harfMs
                return Self.glifler[(k * 31 + i * 17) % Self.glifler.count]
            })
            Text(verbatim: govde)
                .rdlYazi(.sonucDegeri)
                .skTekSatir()
                .foregroundStyle(Color.rdlMetin)
                .shadow(color: Color.rdlVurgu.opacity(0.45), radius: normalize(5))
                .accessibilityLabel(metin)
        }
    }
}

/// SK·AI satırı — yazım `SKUyanisAISatiri` ile aynı biçim, farklı saat (1.200 ms + 38 ms/harf).
private struct SKKimlikAISatiri: View {
    /// X412: ölçekli punto (`Font.sinirliOlcek`) gövdede hesaplanır; ortam okunmazsa metin boyu canlı değişince donar.
    @Environment(\.dynamicTypeSize) private var dinamikTip
    let bas: Date

    var body: some View {
        let metin = SKUyanisMetin.t("uyanis.kimlik.ai")
        let bitisMs = SKUyanisKimlikSahnesi.yaziGecikmesiMs + metin.count * SKUyanisKimlikSahnesi.harfMs
        TimelineView(.periodic(from: bas, by: Double(SKUyanisKimlikSahnesi.harfMs) / 1000)) { baglam in
            let gecen = min(bitisMs, Int(baglam.date.timeIntervalSince(bas) * 1000))
            let n = max(0, min(metin.count, (gecen - SKUyanisKimlikSahnesi.yaziGecikmesiMs) / SKUyanisKimlikSahnesi.harfMs))
            HStack(alignment: .firstTextBaseline, spacing: normalize(12)) {
                Text(verbatim: "SK·AI")
                    .rdlYazi(.rozet)
                    .skSatirSarar(dogalEn: true)
                    .foregroundStyle(Color.rdlVeri.opacity(0.6))
                    .rdlTusIcBoslugu(.rozet, 6)
                    .frame(minHeight: RDLOlcu.rozetYuksekligi)
                    .overlay(RoundedRectangle(cornerRadius: normalize(2)).stroke(Color.rdlVeri.opacity(0.6), lineWidth: 1))
                HStack(alignment: .firstTextBaseline, spacing: normalize(2)) {
                    Text(verbatim: String(metin.prefix(n)))
                        .font(.rdlAile(TemaYonetici.yazi.govde, normalize(14), relativeTo: .subheadline))
                        .foregroundStyle(Color.rdlVeri)
                    if n < metin.count { SKUyanisImleci() }
                }
                .frame(maxWidth: .infinity, minHeight: normalize(20), alignment: .leading)
            }
            .padding(.horizontal, normalize(12))
            .padding(.vertical, normalize(8))
            .background(Color.rdlKart.opacity(0.9), in: RoundedRectangle(cornerRadius: normalize(6)))
            .overlay(RoundedRectangle(cornerRadius: normalize(6)).stroke(Color.rdlCizgi, lineWidth: 1))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(metin)
            // Her üçüncü harfte hafif tık (prototip `n % 3 === 0 → click 0.1`).
            .onChange(of: n) { _, yeni in
                if yeni > 0, yeni % SKUyanisAkisi.aiTikAdimi == 0 { SKSesCalar.ortak.cal(.click, kazanc: 0.1) }
            }
        }
    }
}

// MARK: - Kimlik kartı klavye satırı (#378)

/// Kimlik kartındaki klavye satırının hâli — saf; ad ve kaldıraç cüzdan DTO'sundan.
/// Server `kusanma.service.ts` `KusanmaDurumu.equipped`: «null = varsayılan yuva
/// (Standard +0, 1,0×)» — onaylı sabit satır yalnız o hâlde çizilir.
enum SKUyanisKimlikKlavyesi: Equatable {
    /// Cüzdan cevabı yok — nedeni kök ailesinin hâliyle ayrı (Blok 208/210/211):
    /// soruluyor · sunucuda kapalı (404) · hesap ister · gerçek bağlantı düşüşü.
    case soruluyor, kapali, hesap, offline
    /// Kuşanılmış klavye yok: oyuncu varsayılan yuvada (Standard +0, 1,0×).
    case varsayilan
    /// Kuşanılmış klavye — ad `SKKlavyeMerdiveni.gorunenAd`, kaldıraç sunucunun.
    case kusanili(ad: String, kaldirac: Double)

    @MainActor
    static func coz(_ servis: SKCuzdanServisi) -> Self {
        guard let durum = servis.durum else {
            if servis.acik == nil { return .soruluyor }
            if servis.kapali { return .kapali }
            if servis.hesap { return .hesap }
            return .offline
        }
        guard let k = durum.keyboard?.equipped else { return .varsayilan }
        return coz(tier: k.tier, plus: k.plus, legend: k.legend, leverage: k.leverage, sunucuAdi: k.name)
    }

    /// Sınanabilir çekirdek (nöbet swiftc probu bunu çağırır).
    static func coz(tier: String, plus: Int, legend: Bool, leverage: Double, sunucuAdi: String) -> Self {
        let kod = tier.lowercased().replacingOccurrences(of: "_", with: "-")
        let ad = SKKademe(rawValue: kod).map { SKKlavyeMerdiveni.gorunenAd(kademe: $0, arti: plus, efsane: legend) } ?? sunucuAdi
        return .kusanili(ad: ad, kaldirac: leverage)
    }

    /// Klavye değil durum satırı mı (soluk çizilir).
    var durumSatiri: Bool {
        switch self {
        case .soruluyor, .kapali, .hesap, .offline: return true
        case .varsayilan, .kusanili: return false
        }
    }

    var ad: String {
        switch self {
        case .soruluyor: return SKM3KokDurumu.soruluyor.metin
        case .kapali: return SKM3KokDurumu.kapali.metin
        case .hesap: return SKM3KokDurumu.hesap.metin
        case .offline: return SKM3KokDurumu.offline.metin
        case .varsayilan: return SKUyanisMetin.t("uyanis.kimlik.klavye")
        case .kusanili(let ad, _): return ad
        }
    }

    func alt(dil: SKParaDili) -> String? {
        switch self {
        case .soruluyor, .kapali, .hesap, .offline: return nil
        case .varsayilan: return SKUyanisMetin.t("uyanis.kimlik.klavye.alt")
        case .kusanili(_, let x): return SKSayi.kaldirac(x, dil: dil)
        }
    }
}

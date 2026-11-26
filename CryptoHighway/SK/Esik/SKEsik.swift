//
//  SKEsik.swift
//  CryptoHighway · Satoshi's Keyboard eşiği (M1-C · h.53)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Uyanıştan önceki eşik, M0 sırasıyla (h.53 KARAR, Reader 2026-09-24):
//    0 · Logo + "CHOOSE YOUR LOOK" (renk + yazı) → CONTINUE
//    1 · Disclaimer — bugünkü `DisclaimerModal`, DEĞİŞMEZ (plan Ek B iOS-A:
//        metin sunucudan, kapatılamaz, tek çıkış kabul) · kabul edilmişse atlanır
//    2 · Guest — bugünkü `GuestEntryView` (17+ · SET OUT), altında
//        "I have an account" → bugünkü `AuthOptions` (Register · Sign in)
//    → oturum `.signedIn` → prefetch → uyanış (`SKUyanisKapisi`).
//
//  ═══ EKSİLTME YOK ═════════════════════════════════════════════════════════
//  Eşik yayındayken CH'nin `Onboarding` sayfaları eşikte çıkmaz; silinmez,
//  SK çekmecesinde yaşar (LOOK · SETTINGS › ONBOARDING). Classic lite'tır:
//  çekmecesine satır eklenmez (M1-C 1d, plan §0.3 "Classic modu"). `AuthOptions` "I have an account"un varışıdır.
//
//  ═══ BAYRAK ═══════════════════════════════════════════════════════════════
//  Eşik uyanışla AYNI bayrağın arkasında doğar (`SKUyanisKapisi.yayinda`):
//  uyanışsız bir SK eşiği Classic'e açılan yarım bir kapı olurdu. Bugün
//  `yayinda = false` ⇒ eşik yalnız `-skEsik` (DEBUG) ile açılır; bugünkü CH
//  eşiği (Onboarding → AuthOptions) aynen koşar.
//
//  ═══ SAAT ═════════════════════════════════════════════════════════════════
//  Disclaimer kabul edilmeden intro saati BAŞLAMAZ: eşikte kabul, GUEST'ten
//  önce istenir; uyanış kökü kabul edilmemiş (ya da politika sürümüyle yeniden
//  açılmış) disclaimer'ı üstünde taşır ve saati onunla bekletir
//  (`SKUyanisDisclaimerKatmani`).
//

import SwiftUI

// MARK: - Kapı

@MainActor
enum SKEsikKapisi {
    /// RootView'un TEK sorusu.
    static var acik: Bool { SKUyanisKapisi.yayinda || SKEsikProbu.acik }
}

/// `-skEsik` (yalnız DEBUG): eşiği oturumsuz açar (`-kabukProbe` gibi bir
/// YALITIM — faz gözlemcisi kurulmaz, sahte oturum yok). SET OUT gerçek misafir
/// kaydıdır; probe onu taklit etmez.
enum SKEsikProbu {
    static let acik: Bool = {
        #if DEBUG
        return ProcessInfo.processInfo.arguments.contains("-skEsik")
        #else
        return false
        #endif
    }()

    /// `-skEsikAdim devam|renkler|yazi` (yalnız DEBUG): görünümde CONTINUE'nun
    /// ya da satırın AYNI yolunu çağırır (dokunuş izni olmayan kare koşusu için; `-skTus` emsali).
    /// Disclaimer kabulünü TAKLİT ETMEZ — tek çıkış kabul düğmesidir.
    static let adim: String? = {
        #if DEBUG
        let a = ProcessInfo.processInfo.arguments
        guard let ix = a.firstIndex(of: "-skEsikAdim"), ix + 1 < a.count else { return nil }
        return a[ix + 1]
        #else
        return nil
        #endif
    }()
}

// MARK: - Metin

enum SKEsikMetin {
    static func t(_ key: String) -> String { SKUyanisMetin.t(key) }
}

// MARK: - 0 · Logo + görünüm seçici

struct SKEsikGorunumu: View {
    /// X412: ölçekli punto (`Font.sinirliOlcek`) gövdede hesaplanır; ortam okunmazsa metin boyu canlı değişince donar.
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject private var router: AuthFlowRouter
    @EnvironmentObject private var disclaimerVM: DisclaimerViewModel

    /// Tema yöneticisi gözlenir: seçim değişince gövde yeniden değerlendirilir
    /// ve rol renkleri (`Color.rdl…`, her çağrıda `TemaYonetici`den okunur)
    /// yeni temayla çizilir — canlı önizleme. Eşik TabView'ın dışındadır.
    @ObservedObject private var temaYonetici = TemaYonetici.ortak
    @State private var sayfa: SKEsikSayfasi?
    /// CONTINUE'dan sonra kabul bekleniyor (disclaimer adımı).
    @State private var uyariAdimi = false

    var body: some View {
        VStack(spacing: 0) {
            marka
            Spacer(minLength: normalize(24))
            secici
        }
        .padding(.horizontal, normalize(16))
        .padding(.top, normalize(64))
        .padding(.bottom, normalize(24))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.rdlZemin.ignoresSafeArea())
        // Disclaimer: Classic'in ve uyanış kökünün AYNI yolu — `.overlay { if }`
        // (`disclaimer_kapanmaz_guard`: sheet/cover yok, tek çıkış kabul).
        .overlay {
            if uyariAdimi && disclaimerVM.showFirstLaunchModal {
                DisclaimerModal()
                    .transition(.opacity)
            }
        }
        .onChange(of: disclaimerVM.showFirstLaunchModal) { _, acik in
            guard uyariAdimi, !acik else { return }
            uyariAdimi = false
            #if DEBUG
            print("[skEsik] disclaimer kabul → guest")
            #endif
            router.pushGuestEntry()
        }
        #if DEBUG
        .onAppear {
            print("[skEsik] görünüm tema=\(temaYonetici.tema.rawValue) disclaimerAcik=\(disclaimerVM.showFirstLaunchModal)")
            switch SKEsikProbu.adim {
            case "devam": DispatchQueue.main.asyncAfter(deadline: .now() + 1) { devam() }
            case "renkler": sayfa = .renkler
            case "yazi": sayfa = .yazi
            default: break
            }
        }
        #endif
    }

    // M0 BEATS[0]: logo 120 · CRYPTOHIGHWAY (vurgu, parıltı) · SATOSHI'S
    // KEYBOARD · slogan (soluk, tek satır).
    private var marka: some View {
        VStack(spacing: 0) {
            BrandGateMark(size: normalize(120))
            // #488 (AX1 TR 402 pt rol taraması): eşiğin yedi yazısı kesilmez, küçülmez, harf ortasından bölünmez; sığmazsa
            // alt alta. Marka adı #485 kuralıyla: tek satır doğal eninde ya da adın kendi sınırından «CRYPTO» / «HIGHWAY».
            ViewThatFits(in: .horizontal) {
                markaAdi(Text(SKEsikMetin.t("esik.marka")))
                VStack(spacing: 0) {
                    markaAdi(Text(verbatim: "CRYPTO"))
                    markaAdi(Text(verbatim: "HIGHWAY"))
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(SKEsikMetin.t("esik.marka")))
            .accessibilityAddTraits(.isHeader)
            .padding(.top, normalize(8))
            Text(SKEsikMetin.t("esik.altbaslik"))
                .font(.rdlGovde(normalize(13), relativeTo: .subheadline))
                .skHarfAraligi(3)
                .multilineTextAlignment(.center)
                .skSatirSarar()
                .foregroundStyle(Color.rdlMetin)
                .padding(.top, normalize(2))
            Text(Self.sloganBirimli(SKEsikMetin.t("esik.slogan")))
                .rdlYazi(.etiket)
                .multilineTextAlignment(.center)
                .skSatirSarar()
                .foregroundStyle(Color.rdlSoluk)
                .padding(.top, normalize(24))
        }
        .frame(maxWidth: .infinity)
    }

    /// #488: marka adının tek parçası — doğal eninde tek satır (`fixedSize()`), satır sınırı / ölçek tabanı yok.
    /// Parıltı yazının kendisinde (kap `ViewThatFits` üstünde gölge = büyük offscreen geçişi, `offscreen_census`).
    private func markaAdi(_ metin: Text) -> some View {
        metin
            .font(.rdlBaslik(normalize(24), relativeTo: .title2, weight: .bold))
            .skHarfAraligi(2)
            .fixedSize()
            .foregroundStyle(Color.rdlVurgu)
            .shadow(color: Color.rdlVurgu.opacity(0.35), radius: 24)
    }

    /// #488: slogan üç okuma birimidir («Canlı Veri · Sanal Para · Gerçek Disiplin»). Birim içi boşluklar bölünmez
    /// (`SKOkumaBirimi.bir`), «·» önceki birime yapışık; satır yalnız birimlerin ARASINDAN iner.
    static func sloganBirimli(_ s: String) -> String {
        s.components(separatedBy: " · ").map(SKOkumaBirimi.bir).joined(separator: "\u{00A0}· ")
    }

    private var secici: some View {
        VStack(spacing: 0) {
            Text(SKEsikMetin.t("esik.secici"))
                .rdlYazi(.etiket)
                .multilineTextAlignment(.center)
                .skSatirSarar()
                .foregroundStyle(Color.rdlSoluk)
                .padding(.bottom, normalize(4))
            SKGorunumSecici(sayfa: $sayfa)

            Button(action: devam) {
                Text(SKEsikMetin.t("esik.devam"))
                    .rdlYazi(.dugme)
                    .multilineTextAlignment(.center)
                    .skSatirSarar()
                    .foregroundStyle(Color.rdlVurguUstu)
                    .rdlTusIcBoslugu(.dugme)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: normalize(44))
                    .background(Color.rdlVurgu, in: RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi))
            }
            .buttonStyle(ScaleButtonStyle())
            .padding(.top, normalize(16))

            Text(SKEsikMetin.t("esik.ayarlar"))
                .rdlYazi(.bilgi)
                .multilineTextAlignment(.center)
                .skSatirSarar()
                .foregroundStyle(Color.rdlSoluk)
                .padding(.top, normalize(8))
        }
    }

    /// CONTINUE: disclaimer kabul edilmemişse önce o (sıra h.53), sonra GUEST.
    private func devam() {
        hapticFeedback(style: .light)
        #if DEBUG
        print("[skEsik] CONTINUE disclaimerAcik=\(disclaimerVM.showFirstLaunchModal)")
        #endif
        if disclaimerVM.showFirstLaunchModal {
            withAnimation(RDLMotion.honest(RDLMotion.reveal)) { uyariAdimi = true }
        } else {
            router.pushGuestEntry()
        }
    }
}

// MARK: - Görünüm seçici (eşik + SK Ayarlar › Look, 1a)

/// Renk + yazı satırları ve sayfası — eşiğin ve SK Ayarlar'ın ORTAK parçası:
/// aynı liste (`SKEsikSeciciSayfasi.temalar`), aynı kayıt (`TemaYonetici.sec` ·
/// `yaziSec` → `sk_tema` · `sk_yazi`). Eşikteki "Change it any time in
/// Settings." cümlesinin doğru olmasının tek yolu iki yerin tek parça olması.
///
/// Satırın BİÇİMİ yerine göre değişir, işi değişmez (§0.3 rol kuralı: aynı rol
/// = aynı görünüm). Eşikte satırlar M0 `.pickrow` kartıdır; Ayarlar'da komşu
/// satırlarla (Bildirimler · Dil · Grafik) AYNI roldedir ⇒ onların bileşeniyle
/// (`Settings.SettingsSectionCard` + `SettingsSectionRow`) çizilir: başlık
/// solda, seçili değer "Dil › Türkçe" gibi sağda. Renk şeridi ve "Aa" eşikte
/// ve açılan sayfada kalır.
struct SKGorunumSecici: View {
    /// X412: ölçekli punto (`Font.sinirliOlcek`) gövdede hesaplanır; ortam okunmazsa metin boyu canlı değişince donar.
    @Environment(\.dynamicTypeSize) private var dinamikTip
    enum Bicim { case esik, ayarlar }

    @Binding var sayfa: SKEsikSayfasi?
    var bicim: Bicim = .esik
    @State private var tema: SKTema = TemaYonetici.ortak.tema
    @State private var yazi: SKYaziSecimi? = TemaYonetici.ortak.yaziSecimi

    var body: some View {
        satirlar
            .sheet(item: $sayfa) { s in
                SKEsikSeciciSayfasi(sayfa: s, tema: $tema, yazi: $yazi)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
            }
            .onChange(of: tema) { _, yeni in TemaYonetici.ortak.sec(yeni) }
            .onChange(of: yazi) { _, yeni in TemaYonetici.ortak.yaziSec(yeni) }
    }

    @ViewBuilder private var satirlar: some View {
        switch bicim {
        case .ayarlar:
            Settings.SettingsSectionCard {
                Settings.SettingsSectionRow(title: SKEsikMetin.t("esik.renkler"),
                                            subtitle: tema.ad) { sayfa = .renkler }
                Settings.SettingsDivider()
                Settings.SettingsSectionRow(title: SKEsikMetin.t("esik.yazi"),
                                            subtitle: SKEsikSeciciSayfasi.yaziAdi(yazi)) { sayfa = .yazi }
            }
        case .esik:
            esikSatirlari
        }
    }

    private var esikSatirlari: some View {
        VStack(spacing: 0) {
            SKEsikSeciciSatiri(etiket: SKEsikMetin.t("esik.renkler")) { sarar in
                HStack(spacing: normalize(8)) {
                    SKEsikRenkOrnegi(tema: tema)
                    Text(verbatim: tema.ad).rdlYazi(.kartBasligi).skSatirSarar(dogalEn: !sarar)
                }
            } eylem: { sayfa = .renkler }
            .padding(.bottom, normalize(8))
            SKEsikSeciciSatiri(etiket: SKEsikMetin.t("esik.yazi")) { sarar in
                HStack(spacing: normalize(8)) {
                    Text(verbatim: "Aa")
                        .font(.rdlBaslik(normalize(15), relativeTo: .headline, weight: .bold))
                    // Seçilen seçeneğin gerçek adı (Auto · SF Mono · Inter +
                    // SF Mono · Inter); "Aa" o an çizilen fontla.
                    Text(SKEsikSeciciSayfasi.yaziAdi(yazi))
                        .rdlYazi(.kartBasligi).skSatirSarar(dogalEn: !sarar)
                }
            } eylem: { sayfa = .yazi }
        }
    }
}

// MARK: - Parçalar

enum SKEsikSayfasi: String, Identifiable {
    case renkler, yazi
    var id: String { rawValue }
}

private struct SKEsikSeciciSatiri<Deger: View>: View {
    let etiket: String
    /// `sarar` = `SKDefterIkiYan` yığın dalı (#488): değer yazısı doğal eninde değil, sarar.
    @ViewBuilder let deger: (_ sarar: Bool) -> Deger
    let eylem: () -> Void

    var body: some View {
        Button {
            hapticFeedback(style: .light)
            eylem()
        } label: {
            // #488: etiket · değer `SKDefterIkiYan` — yan yana doğal eninde sığmazsa değer alta iner; kesme / küçültme yok.
            HStack(spacing: normalize(8)) {
                SKDefterIkiYan(sol: { sarar in
                    Text(etiket)
                        .rdlYazi(.etiket)
                        .skSatirSarar(dogalEn: !sarar)
                        .foregroundStyle(Color.rdlSoluk)
                }, sag: { sarar in
                    deger(sarar).foregroundStyle(Color.rdlMetin)
                })
                Image(systemName: "chevron.right")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(Color.rdlSoluk)
            }
            .padding(.horizontal, normalize(12))
            .frame(minHeight: normalize(48))
            // M0 `.pickrow`: kart zemini + çizgi çerçeve.
            .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
            .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

/// Temanın dört rengi (zemin · kart · vurgu · amber) — M0'nun `sws` şeridi.
/// Renkler temanın kendi paletinden; sabit hex yok.
struct SKEsikRenkOrnegi: View {
    let tema: SKTema

    var body: some View {
        let p = tema.palet
        HStack(spacing: normalize(4)) {
            ForEach([p.zemin, p.kart, p.vurgu, p.amber], id: \.self) { hex in
                Color(hex: hex)
                    .frame(width: normalize(14), height: normalize(14))
                    .clipShape(RoundedRectangle(cornerRadius: normalize(4)))
                    .overlay(RoundedRectangle(cornerRadius: normalize(4)).stroke(Color.rdlCizgi, lineWidth: 1))
            }
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Renk / yazı sayfası

struct SKEsikSeciciSayfasi: View {
    /// X412: ölçekli punto (`Font.sinirliOlcek`) gövdede hesaplanır; ortam okunmazsa metin boyu canlı değişince donar.
    @Environment(\.dynamicTypeSize) private var dinamikTip
    let sayfa: SKEsikSayfasi
    @Binding var tema: SKTema
    @Binding var yazi: SKYaziSecimi?
    @Environment(\.dismiss) private var kapat

    /// Üç tema KARARI (Default · Simple · Focus); Simple ve Focus M1-E
    /// kontrast kapısı yeşil olana dek gizli ⇒ bugün yalnız Default.
    static var temalar: [SKTema] { SKTema.seciciyeAcik }

    /// Seçeneğin GERÇEK adı: "Auto" ya da çizilen fontun adı (`preset.ad`).
    static func yaziAdi(_ s: SKYaziSecimi?) -> String {
        s?.preset.ad ?? SKEsikMetin.t("esik.otomatik")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // #488: sayfa başlığı sarar (sözcük arasından), «Tamam» doğal eninde; ikisi de kesilmez, küçülmez.
            HStack {
                Text(SKEsikMetin.t(sayfa == .renkler ? "esik.renkler" : "esik.yazi"))
                    .rdlYazi(.kartBasligi)
                    .skSatirSarar()
                    .foregroundStyle(Color.rdlMetin)
                Spacer()
                Button {
                    hapticFeedback(style: .light)
                    kapat()
                } label: {
                    Text(SKEsikMetin.t("esik.tamam"))
                        .rdlYazi(.dugme)
                        .skSatirSarar(dogalEn: true)
                        .foregroundStyle(Color.rdlMetin)
                        .rdlTusIcBoslugu(.dugme, 12)
                        .frame(minHeight: normalize(44))
                }
                .buttonStyle(ScaleButtonStyle())
            }
            ScrollView {
                VStack(spacing: 0) {
                    if sayfa == .renkler {
                        ForEach(Self.temalar) { t in
                            satir(secili: tema == t, baslik: t.ad,
                                  aciklama: SKEsikMetin.t("esik.tema.\(t.rawValue)")) {
                                SKEsikRenkOrnegi(tema: t)
                            } eylem: { tema = t }
                        }
                    } else {
                        // Auto'nun açıklaması temanın bugün çizdiği fontu da söyler.
                        satir(secili: yazi == nil,
                              baslik: Self.yaziAdi(nil),
                              aciklama: SKEsikMetin.t("esik.otomatik.aciklama") + " · " + tema.yazi.ad) {
                            aa(tema.yazi)
                        } eylem: { yazi = nil }
                        ForEach(SKYaziSecimi.allCases) { s in
                            satir(secili: yazi == s, baslik: Self.yaziAdi(s),
                                  aciklama: SKEsikMetin.t("esik.yazi.\(s.rawValue)")) {
                                aa(s.preset)
                            } eylem: { yazi = s }
                        }
                    }
                }
            }
        }
        .padding(.horizontal, normalize(16))
        .padding(.top, normalize(16))
        .background(Color.rdlKart.ignoresSafeArea())
    }

    private func aa(_ p: SKYaziPreseti) -> some View {
        Text(verbatim: "Aa")
            .font(.rdlAile(p.baslik, normalize(16), relativeTo: .headline, weight: .bold))
            .foregroundStyle(Color.rdlMetin)
            .frame(width: normalize(40))
    }

    private func satir<Ornek: View>(secili: Bool, baslik: String, aciklama: String,
                                    @ViewBuilder ornek: () -> Ornek,
                                    eylem: @escaping () -> Void) -> some View {
        Button {
            hapticFeedback(style: .light)
            eylem()
        } label: {
            HStack(spacing: normalize(12)) {
                ornek()
                VStack(alignment: .leading, spacing: normalize(2)) {
                    Text(baslik)
                        .rdlYazi(.kartBasligi)
                        .skSatirSarar()
                        .foregroundStyle(Color.rdlMetin)
                    Text(aciklama)
                        .rdlYazi(.bilgi)
                        .foregroundStyle(Color.rdlSoluk)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                if secili {
                    Image(systemName: "checkmark")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(Color.rdlVurgu)
                }
            }
            .padding(.vertical, normalize(8))
            .frame(minHeight: normalize(44))
            .overlay(alignment: .bottom) { Rectangle().fill(Color.rdlCizgi).frame(height: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(ScaleButtonStyle())
        .accessibilityAddTraits(secili ? .isSelected : [])
    }
}

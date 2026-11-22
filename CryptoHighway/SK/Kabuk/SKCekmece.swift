//
//  SKCekmece.swift
//  CryptoHighway · Satoshi's Keyboard kabuğu (M1-B2)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Side navigatör = NOT DEFTERİ (plan §0.3). Dokuz rayın tamamı + rayda
//  olmayan her CH yüzeyi + henüz yazılmamış SK yüzeyleri, hepsi adıyla.
//
//  ═══ NEDEN `ZStack` KARDEŞİ, NEDEN `.sheet` DEĞİL ═════════════════════════
//  Bugünkü `SideMenuView`in bağlanma biçiminin BİREBİR aynısı: kökte tek
//  `@State Bool`, açılış bir `Environment` kapanışı, çekmecenin kendisi
//  `ZStack`in kardeşi. Üç sebep (tasarım notu §3.1):
//   · `.sheet` kökün gövdesine REAKTİF bir modifier ekler —
//     `root_purity_guard`ın başlığındaki cihaz donması tam olarak "TabView
//     içindeki gövdeye reaktif modifier" desenidir ve simülatör onu TOLERE
//     EDİYOR (yani bu kusur burada görünmez, telefonda görünür).
//   · Sol kenardan sürükleyerek kapatma geometrisi sheet'te yok.
//   · Sheet sistem kabuğu taşır; yüzen tab bar'ın üstünü örtme sırası bizim
//     değil sistemin kararı olur.
//
//  ═══ SÜRÜKLEME SICAK YOLU ═════════════════════════════════════════════════
//  `dragOffset` her karede yazılır. `SideMenuView`in kanıtlanmış korkuluğu
//  aynen alındı: `.animation(nil, value: dragOffset)` — parmak hiçbir miras
//  animasyona takılmadan izlenir, yaylanma yalnız BIRAKINCA.
//

import SwiftUI

struct SKCekmece: View {
    @Binding var acik: Bool

    @State private var kaydirma: CGFloat = 0

    private var genislik: CGFloat { normalizeWidth(300) }

    var body: some View {
        #if DEBUG
        let _ = SKCekmeceSayaci.say("dis")
        #endif
        ZStack(alignment: .leading) {
            if acik {
                // ⚠ Bu tam-ekran zemin bir `Button` OLAMAZ: olsaydı VoiceOver
                //   ekranın tamamını bir düğme sanardı (`tap_jesti_guard`ın
                //   kendi sınıflaması: "ARKA PLAN / KLAVYE"). Emsal
                //   `SideMenuView:108`, aynı yüzey aynı biçimde.
                Color.rdlOrtu.opacity(0.4)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    // his:[YOK] — çekmecenin arka planına dokunup kapatma;
                    //   kayma animasyonunun kendisi geri bildirimdir, oraya
                    //   bir haptik koymak kapanışı iki kez söylemek olur.
                    .onTapGesture { kapat() }
                    .accessibilityHidden(true)
                    .zIndex(1)

                // 🔴 GÖVDE AYRI BİR YAPI VE `.equatable()` (2026-09-22,
                //   denetim #48). Sürükleme her karede `kaydirma`yı yazar;
                //   gövde bu yapının içinde yaşasaydı her karede ~100 satırlık
                //   liste YENİDEN kurulurdu. Artık kareyi yalnız bu dış
                //   sarmalayıcının `offset`i okur; gövde kendi yayıncıları
                //   (router · durum · üst bar deposu) değişince yenilenir.
                SKCekmeceGovdesi(kapat: kapatVeSonra)
                    .equatable()
                    .frame(width: genislik)
                    .background(Color.rdlOrtuPaneli.ignoresSafeArea())
                    .offset(x: kaydirma)
                    .animation(nil, value: kaydirma)
                    .simultaneousGesture(surukleme)
                    .transition(.move(edge: .leading))
                    // VoiceOver KAÇIŞI — kör oyuncunun arka plana dokunma
                    // imkânı yok; kapanışın ikinci yolu budur (emsal
                    // `SideMenuView:469`).
                    .accessibilityAction(.escape) { kapat() }
                    .zIndex(2)
            }
        }
        .animation(RDLMotion.honest(RDLMotion.panel), value: acik)
    }

    // ── Davranış ─────────────────────────────────────────────────────────

    private func kapat() { kapat(sonra: nil) }
    /// Gövdeye verilen biçim (`SKCekmeceGovdesi.kapat`).
    private var kapatVeSonra: ((() -> Void)?) -> Void { { kapat(sonra: $0) } }

    /// Kapanış animasyonu BİTİNCE `sonra` (DENETIM-M1B #50): eski hâl
    /// 0,18 sn'lik bir `asyncAfter` tahminiydi; hareket kanon yaydan
    /// (`RDLMotion.panel`) gelir ve süresi ayarla değişir — tamamlanma
    /// animasyonun kendisinden okunur, saatten değil.
    private func kapat(sonra: (() -> Void)?) {
        withAnimation(RDLMotion.honest(RDLMotion.panel), completionCriteria: .removed) {
            acik = false
            kaydirma = 0
        } completion: {
            sonra?()
        }
    }

    private var surukleme: some Gesture {
        DragGesture()
            .onChanged { v in
                if v.translation.width < 0 { kaydirma = v.translation.width }
            }
            .onEnded { _ in
                if -kaydirma > normalizeWidth(100) {
                    acik = false
                    kaydirma = 0
                } else {
                    withAnimation(RDLMotion.honest(.spring)) { kaydirma = 0 }
                }
            }
    }
}

// MARK: - Çekmecenin gövdesi (#48)

/// Çekmecenin İÇERİĞİ. `kaydirma`yı OKUMAZ — sürükleme karesi bu yapının
/// gövdesini yeniden kurmaz. `==` her zaman `true`: tek girdisi `kapat`
/// kapanışıdır ve o, ebeveynin `@State` deposuna bağlı olduğu için ilk
/// örneği de doğru yere yazar. Gövdeyi yenileyen şey kendi gözlediği
/// yayıncılardır (router · durum · üst bar deposu), ebeveynin karesi değil.
private struct SKCekmeceGovdesi: View, Equatable {
    /// Kapat; verilen iş kapanış animasyonu BİTİNCE koşar (#50).
    let kapat: ((() -> Void)?) -> Void

    @EnvironmentObject private var router: MainFlowRouter
    /// Tur tekrarı için (orkestra 2026-09-26): `start(_:)` çağrılır, gözlenmez
    /// — gövde coachmark durumuyla yeniden kurulmaz (`kok_gozlem` ilkesi).
    @EnvironmentObject private var coachmark: TutorialCoordinator
    @ObservedObject private var durum = SKKabukDurumu.ortak
    @ObservedObject private var depo = SKUstBarDeposu.ortak
    /// PULSE rozetleri (I4-K2) — 1.3 çekmecesinin defteri; yaprak gözler.
    @ObservedObject private var nabiz = PulseLedger.shared
    @ObservedObject private var dmKutusu = DmInboxViewModel.shared
    /// Sunucu kapıları (I4-K2) — bayrağı kapalı satır dürüst KAPALI.
    @ObservedObject private var kapilar = SKKapiDurumu.ortak

    static func == (a: Self, b: Self) -> Bool { true }

    var body: some View {
        #if DEBUG
        let _ = SKCekmeceSayaci.say("govde")
        #endif
        pane
            // Çekmece açılınca rozet ve kapı kaynakları tazelenir — 1.3
            // `SideMenuView`in açılış tazelemesi (her biri kendi frenini taşır).
            .onAppear {
                PulseLedger.shared.refresh()
                DmInboxViewModel.shared.fetchIfStale()
                kapilar.tazele()
                satirProbu()
            }
    }

    /// 🔴 SATIR PROBU — `-sk_cekmece_git <dünya>:<pil>/<SATIR>`, DEBUG-ONLY (I4-K2).
    ///
    /// Elle denemenin ölçüm kapısı: simülatör dokunuşu bu oturuma verilmediğinde
    /// (cihaz erişim isteği cevapsız) satırın düğmesinin çağırdığı `git(satir)`
    /// ÇAĞRILIR — taklidi değil, aynı fonksiyon (emsal `-sk_yol`, `-sk_tekrar_probe`).
    /// Satır, çekmecenin kurduğu biçimle kurulur (dünya + pil + raydaki hedef);
    /// bilinmeyen satır sessizce yutulur, uydurma varış doğmaz. Sonuç konsola:
    /// `[skCekmeceProbe] …` (görünen yığın · açık çip · pil · kapalı kapılar). ⚠ RELEASE'te derlenmez.
    private func satirProbu() {
        #if DEBUG
        let a = ProcessInfo.processInfo.arguments
        guard let ix = a.firstIndex(of: "-sk_cekmece_git"), ix + 1 < a.count else { return }
        let parca = a[ix + 1].split(separator: "/", maxSplits: 1).map(String.init)
        let yer = parca.first?.split(separator: ":", maxSplits: 1).map(String.init) ?? []
        guard parca.count == 2, yer.count == 2, let d = SKDunya(rawValue: yer[0]),
              let cip = d.ray(yer[1]).first(where: { $0.ad == parca[1] }) else { return }
        let satir = SKCekmeceSatiri(ad: cip.ad, hedef: cip.hedef, dunya: d, pil: yer[1])
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            // NSLog (stderr, tamponsuz): `print` dosyaya yönlenince süreç
            // sonlanmadan yazılmıyordu (ölçüldü: 11 koşuda 0 bayt).
            NSLog("[skCekmeceProbe] dokunuş %@ önce activeTab=%@ çip=%@ kapalıKapılar=%@",
                  "\(d.rawValue):\(yer[1])/\(cip.ad)", "\(router.activeTab)", durum.rayCipi[d] ?? "—",
                  kapilar.kapali.map(\.rawValue).sorted().joined(separator: ","))
            git(satir)
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                NSLog("[skCekmeceProbe] sonra activeTab=%@ pil=%@ çip=%@ yığın=%d",
                      "\(router.activeTab)", durum.pilDegeri(d, proCoin: ""), durum.rayCipi[d] ?? "—",
                      router.activePathFor(router.activeTab).count)
            }
        }
        #endif
    }

    // ── Gövde ────────────────────────────────────────────────────────────

    private var pane: some View {
        VStack(alignment: .leading, spacing: 0) {
            baslik
            kabukAnahtari
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(SKDunya.allCases) { dunya in
                        dunyaBolumu(dunya)
                    }
                    bolum(baslik: "MORE · SK", anahtar: "sk.bolum.more.sk",
                          satirlar: SKCekmeceIcerigi.skFazlasi)
                    ForEach(SKCekmeceIcerigi.bolumler) { b in
                        bolum(baslik: b.baslik, anahtar: b.dilAnahtari,
                              satirlar: b.satirlar)
                    }
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.bottom, normalize(48))
            }
        }
    }

    private var baslik: some View {
        HStack(spacing: normalizeWidth(8)) {
            Avatar(imageName: depo.ozet.avatarUrl, frame: normalize(32))
            VStack(alignment: .leading, spacing: normalize(2)) {
                Text(AppLocale.t("sk.cekmece.baslik", value: "SATOSHI'S KEYBOARD"))
                    .rdlYazi(.bolum)
                    .skTekSatir()
                    .foregroundStyle(Color.rdlMetin)
                SKBakiyeSeridi(ozet: depo.ozet)
                    .foregroundStyle(Color.rdlSoluk)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.vertical, normalize(12))
    }

    /// Çekmecenin TEPESİNDEKİ kabuk anahtarı (plan §0.3 · h.46).
    ///
    /// ⚠ `ScrollView`IN İÇİNDE DEĞİL, ÜSTÜNDE. Çekmece bir NOT DEFTERİDİR
    ///   (§0.3) ve defteri karıştırırken kapağın kaybolmaması gerekir: 41
    ///   satır aşağı inen oyuncu anahtarı aramak için yukarı dönmez.
    ///   Classic'in çekmecesinde de aynı yerde — aynı rol, iki gramer.
    private var kabukAnahtari: some View {
        VStack(alignment: .leading, spacing: 0) {
            SKKabukAnahtari(kapanis: { sonra in kapat(sonra) })
            Rectangle()
                .fill(Color.rdlCizgi)
                .frame(height: 1)
                .padding(.top, normalize(12))
        }
        .padding(.horizontal, normalizeWidth(16))
    }

    /// Bir dünyanın bölümü: pil taraflarının HER BİRİ kendi başlığıyla.
    /// M0 taslağının çekmecesi de böyle (`rails.js` SEMBOL `drawer mid` —
    /// LESSONS ve DŌJŌ ayrı ayrı listelenir), çünkü not defterinin işi
    /// "şu an hangi pildeyim" değil, "neler VAR".
    @ViewBuilder
    private func dunyaBolumu(_ dunya: SKDunya) -> some View {
        ForEach(dunya.pil.secenekler, id: \.anahtar) { secenek in
            let cipler = dunya.ray(secenek.anahtar)
            if dunya != .pro || secenek.anahtar == dunya.pil.varsayilan {
                bolum(baslik: baslikMetni(dunya, secenek),
                      anahtar: "sk.bolum." + SKDilAnahtari.slug(dunya.rawValue + " " + secenek.anahtar),
                      satirlar: cipler.map {
                          SKCekmeceSatiri(ad: $0.ad, hedef: $0.hedef,
                                          dunya: dunya, pil: secenek.anahtar)
                      })
                // Tur tekrarı (orkestra 2026-09-26): rayda olmayan şey
                // çekmecede. `HeaderView`in ⓘ'si SK'de çizilmiyor (A8); işlev
                // burada, turu olan dünya bölümlerinin sonunda.
                if let ekran = Self.turEkrani(dunya, pilDegeri: secenek.anahtar) {
                    turSatiri(dunya: dunya, ekran: ekran)
                }
            }
        }
    }

    /// Hangi dünya kökünün coachmark turu var — `CryptoView` (.pro) ve
    /// `LFAPlayView` (.lfaPlay) kendi header'larında taşıyordu (A8).
    static func turEkrani(_ dunya: SKDunya, pilDegeri: String) -> CoachmarkScreen? {
        switch (dunya, pilDegeri) {
        case (.pro, _):          return .pro
        case (.train, "dojo"):   return .lfaPlay
        default:                 return nil
        }
    }

    /// "REPLAY TOUR" satırı: çekmece kapanır, o dünya görünür kılınır
    /// (`selectedBottomTab` → kök #42; Dōjō pili gerekirse seçilir), tur
    /// BAŞTAN oynar (`CoachmarkReplayButton` ile aynı çağrı: `start`).
    private func turSatiri(dunya: SKDunya, ekran: CoachmarkScreen) -> some View {
        Button {
            hapticFeedback(style: .light)
            kapat(nil)
            if dunya == .train { durum.sec(.train, "dojo") }
            router.selectedBottomTab = dunya.yigin
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                coachmark.start(ekran)
            }
        } label: {
            HStack(spacing: normalizeWidth(8)) {
                Text(AppLocale.t("sk.cekmece.replay.tour", value: "REPLAY TOUR"))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                Spacer(minLength: 0)
                // Semantik punto (`dinamik_tip_guard`): sabit 14 pt değil.
                Image(systemName: "info.circle")
                    .font(.subheadline.weight(.light))
                    .foregroundStyle(Color.rdlSoluk)
            }
            .frame(height: normalize(44))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(AppLocale.t("coachmark.replay.a11y"))
        .overlay(alignment: .bottom) {
            Rectangle().fill(Color.rdlCizgi).frame(height: 1)
        }
    }

    /// Pro'nun rayı coin'e göre DEĞİŞMEZ (tek liste, 26 çip); üç kez
    /// listelemek not defterini üç kat yanlış gösterirdi.
    private func baslikMetni(_ dunya: SKDunya, _ secenek: SKPilSecenegi) -> String {
        if dunya == .pro { return "PRO · CRYPTOHIGHWAY" }
        // X260-B: M0 çekmecesi (`ch-sk-m0.html` drawerHtml) sol dünyada dünya
        // adını pil adıyla tekrarlamaz — «FUN · FUN» değil «FUN»; «FUN · RANKED»
        // M0 başlığının kendisi. Öteki dünyalar aynen.
        let dunyaAdi = dunya.etiket(mod: .fun)
        return dunyaAdi.buyukHarf(.kod) == secenek.etiket.buyukHarf(.kod)   // "Fun" ↔ "FUN": kod adı karşılaştırması
            ? secenek.etiket
            : dunyaAdi + " · " + secenek.etiket   // büyütme `.rdlYazi(.etiket)` textCase'inde (#19)
    }

    @ViewBuilder
    private func bolum(baslik: String, anahtar: String,
                       satirlar: [SKCekmeceSatiri]) -> some View {
        Text(AppLocale.t(anahtar, value: baslik))
            .rdlYazi(.etiket)
            .skTekSatir()
            .foregroundStyle(Color.rdlSoluk)
            .padding(.top, normalize(16))
            .padding(.bottom, normalize(4))
        ForEach(satirlar) { satir in
            satirDugmesi(satir)
        }
    }

    private func satirDugmesi(_ satir: SKCekmeceSatiri) -> some View {
        // Sunucu kapısı kapalıysa satır yerinde DURUR ama dürüst KAPALI
        // çizilir (I4-K2 · 1.3 gizliyordu; eksiltme yasak, sahte kapı da yok).
        let kapali = kapilar.kapali(satir.hedef)
        let acik = satir.hedef.hazirMi && !kapali
        let isaret = nabizIsareti(satir)
        return Button {
            hapticFeedback(style: .light)
            git(satir)
        } label: {
            HStack(spacing: normalizeWidth(8)) {
                Text(AppLocale.t(satir.dilAnahtari, value: satir.ad))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(acik ? Color.rdlMetin : Color.rdlSoluk)
                    .skTekSatir()
                Spacer(minLength: 0)
                if acik {
                    if let isaret {
                        PulseMark(count: isaret.sayi, kind: isaret.tur)
                    }
                    Text(verbatim: "›").foregroundStyle(Color.rdlSoluk)
                } else if kapali {
                    Text(SKKabukMetin.t("kabuk.kapi.kapali"))
                        .rdlYazi(.rozet)
                        .skSatirSarar(dogalEn: true)
                        .foregroundStyle(Color.rdlSoluk)
                } else {
                    // "Henüz yok" bir ROZETTİR, bir sessizlik değil.
                    Text(AppLocale.t("sk.cekmece.bekliyor", value: "SOON"))
                        .rdlYazi(.rozet)
                        .skSatirSarar(dogalEn: true)
                        .foregroundStyle(Color.rdlSoluk)
                }
            }
            .frame(height: normalize(44))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!acik)
        .accessibilityValue(acik && isaret?.tur == .claim
                            ? SKKabukMetin.t("kabuk.rozet.toplanacak", isaret?.sayi ?? 0) : "")
        .accessibilityHint(kapali ? SKKabukMetin.t("kabuk.kapi.ipucu") : "")
        .overlay(alignment: .bottom) {
            Rectangle().fill(Color.rdlCizgi).frame(height: 1)
        }
    }

    /// Satırın PULSE işareti — sayı 0 ise `nil` (1.3: 0 = işaret yok).
    private func nabizIsareti(_ satir: SKCekmeceSatiri) -> (sayi: Int, tur: PulseMark.Kind)? {
        guard let n = SKCekmeceIcerigi.nabiz(satir) else { return nil }
        let (sayi, tur): (Int, PulseMark.Kind) = {
            switch n {
            case .anahtar(let k):  return (nabiz.count(k), k.kind)
            case .kategori(let k): return (nabiz.count(k), .claim)
            case .dmOkunmamis:     return (dmKutusu.toplamOkunmamis, .notice)
            }
        }()
        return sayi > 0 ? (sayi, tur) : nil
    }

    /// Satırın varışı. ÜÇ hâl (I4-K2, denetim EKSİLTME 2026-10-01):
    ///  · `.kok` — dünya bölümünün ilk satırı: o DÜNYANIN KÖKÜNE gider (M0
    ///    `drawerHtml` `row(…, pos)`: satır ekranı o dünyada açar). Eski hâl
    ///    burada sessizce düşüyordu — 11 satır '›' ile çizilip ölüydü.
    ///  · `.yol` — ekran itilir (orkestra KARARI 09-28: çekmece satırı itilen
    ///    ekran kalır).
    ///  · `.henuzYok` — düğme kapalı, buraya düşülmez.
    /// Her hâlde önce kapan, sonra yürü — `SideMenuView.handleAction`ın
    /// sırası; zamanlama animasyonun tamamlanmasından (#50).
    private func git(_ satir: SKCekmeceSatiri) {
        switch satir.hedef {
        case .kok:
            guard let dunya = satir.dunya else { return }
            let pil = satir.pil
            kapat({ durum.dunyaKokuneGit(dunya, pil: pil, router: router) })
        case .yol(let yol):
            if let sahip = SKCekmeceIcerigi.sahip(satir) {
                kapat({ durum.raydaAc(yol, dunya: sahip.dunya, pil: sahip.pil, router: router) })
            } else {
                kapat({ yol.yurut(router) })
            }
        case .henuzYok:
            break
        }
    }

}

#if DEBUG
/// `-sk_cekmece_sayac` ölçüm kapısı (#48): sürükleme sırasında dış sarmalayıcı
/// ile gövdenin kaç kez değerlendirildiğini konsola basar. RELEASE'te yok.
enum SKCekmeceSayaci {
    static let acik = ProcessInfo.processInfo.arguments.contains("-sk_cekmece_sayac")
    nonisolated(unsafe) static var sayac: [String: Int] = [:]
    static func say(_ ad: String) {
        guard acik else { return }
        sayac[ad, default: 0] += 1
        print("[skCekmece] \(ad)=\(sayac[ad]!)")
    }
}
#endif


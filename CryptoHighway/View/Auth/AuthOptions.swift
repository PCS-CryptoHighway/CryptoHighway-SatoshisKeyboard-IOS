//
//  AuthOptions.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 27.08.2025.
//

import Combine
import SwiftUI

struct AuthOptions: View {
    @EnvironmentObject private var router: AuthFlowRouter
    @State private var currentPage = 0
    @State private var dragOffset: CGFloat = 0
    var signIn: String = "Sign in"
    var createAccount: String = "Register"

    // T5(a) — sayfa-türevli tek satır. SAF türetim: basılan METİN için ayrı
    // @State yok (Canvas-stateless kuralının aynısı) — satır her zaman
    // `currentPage`ten TÜRETİLİR, hiçbir yerde kopyalanmaz. Anahtarlar
    // Localizable.strings'te EN/TR olarak var (lock-step).
    // 2026-08-22 DÜZELTME: bu not eskiden "onAppear yok" da diyordu. Artık
    // VAR (aşağıdaki rotasyon sürücüsü) — ama türetim kuralı bozulmadı:
    // `onAppear` yalnız ZAMANLAYICIYI kurar, metni asla saklamaz.
    // DENETİM BLOKER 2 — üçüncü satır "Nothing is bought that isn't earned."
    // idi. YALAN: oyunda gerçek satın almalar var (PACK, Genesis Founder,
    // Highway Pass premium, VIP). App Store'un ilk gördüğü yüzeyde satın
    // almayı inkâr eden bir cümle duramaz. Doktrinin 4. kuralı ile
    // değiştirildi — aynı "hak etme" damarı, ama DOĞRU.
    private static let gateLines = [
        "Focus is the only currency here.",
        "It is going to hurt more. That is the point.",
        "Don't try to feel good. Earn the right to feel proud.",
    ]

    /// #485: karşılama başlığındaki marka adına tek satır kırılma fırsatı (U+200B, görünmez) koyar: «Crypto|Highway».
    /// Ad sığarsa aynen tek parça; sığmazsa yalnız orada satıra iner (kesme işaretinden «CryptoHighway' / e» değil).
    /// Markdown (`**…**`) ve sözlükteki satır sonu korunur; dize bayt bayt aynı kalır, yalnız çizim değişir.
    static func markaBolunur(_ metin: String) -> AttributedString {
        let bolunur = metin.replacingOccurrences(of: "CryptoHighway", with: "Crypto\u{200B}Highway")
        let secenek = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        return (try? AttributedString(markdown: bolunur, options: secenek)) ?? AttributedString(bolunur)
    }

    // ── AN-0 OTOMATİK ANLATI SÜRÜCÜSÜ (2026-08-22, envanter PK-gorsel-02)
    //
    // KUSUR: `currentPage` DEĞERİNİ değiştiren TEK yer aşağıdaki
    // `DragGesture().onEnded`ti — dosyanın tamamında Timer/onReceive/
    // asyncAfter SIFIRDI. Başlangıç değeri 0 olduğu için ekran kalıcı olarak
    // `gateLines[0]`ı basıyor, ama alttaki nokta göstergeleri ÜÇ SAYFA VAAT
    // EDİYORDU. Yani vaat ekrandaydı, içerik erişilemezdi: kaydırmayı
    // denemeyen oyuncu — ki oyunun İLK karesinde kimse jest aramaz — üç
    // doktrin satırından İKİSİNİ hiç görmüyordu. Söylenmemiş iki cümle,
    // sessiz kayıp.
    //
    // ÇÖZÜM: TEK bir zamanlayıcı satırı ilerletir, son satırdan 0'a sarar.
    //  · Oyuncu kaydırdığı anda zamanlayıcı SIFIRLANIR (`restartRotation`) —
    //    niyet kazanır; okumaya başladığı satır elinin altından kaçmaz.
    //  · `onDisappear`da AÇIKÇA iptal edilir. Bu ekran pre-auth kök:
    //    NavigationStack SignIn/Register'ı ittiğinde view HAYATTA kalır,
    //    `autoconnect` yalnız SON ABONE düştüğünde söker ve burada abone
    //    düşmez — iptal edilmezse ekran arkada tik atmaya devam ederdi
    //    ([[feedback_animation_lifecycle]]).
    //  · Bütçe: 4 sn'de BİR tik + mevcut 0,25 sn'lik geçiş. Süren/tekrar eden
    //    bir animasyon YOK; 8,33ms'lik kareye hiç dokunmaz.
    //  · YENİ JEST EKLENMEDİ — mevcut `DragGesture` aynen korunur, tören
    //    (0,25 easeInOut) kaydırmayla BİREBİR aynıdır.
    private static let rotationInterval: TimeInterval = 4.0

    private static func makeRotationTimer() -> Publishers.Autoconnect<Timer.TimerPublisher> {
        Timer.publish(every: rotationInterval, on: .main, in: .common).autoconnect()
    }

    // `@State`, çünkü SIFIRLAMA = yayıncıyı DEĞİŞTİRMEK. Sabit `let` property
    // (LFAPlayView'ın hoist deseni) yeniden kurulamaz; `body` içinde inline
    // kurmak ise her yeniden çizimde yeni abonelik doğurur (aynı dosyanın
    // W8/BLOK-A dersi). Bu ikisinin ortası: view kimliği başına bir yayıncı,
    // ama BİLEREK değiştirilebilir.
    @State private var rotationTimer = AuthOptions.makeRotationTimer()

    var body: some View {
        GeometryReader { geo in
            let safeTop = geo.safeAreaInsets.top
            // 482 idi — o yükseklik tam-genişlik bir GÖRSEL içindi. Marka
            // kilidi daha az yer tutuyor; artan alan aşağıdaki karşılama
            // bloğuna gidiyor, ekranın ortasında delik kalmıyor.
            let imageHeight = normalizeWidth(408)

            ZStack(alignment: .top) {
                // PK-gorsel-18 (2026-09-10): AN-0 zincirin TEK gökyüzüne bağlandı.
                // Düz `Color.colorTabBar` levhası kuşanmış oyuncuda atmosferi
                // İKİ ekran (burası + GuestEntry) boyunca kaybettiriyordu;
                // `ThresholdBackdrop` dokunulabilir zemin + atmosfer/startBG
                // katmanını TEK yerde çizer (EsikGorseli AppDelegate'te ısıtılır).
                // Maliyet ölçülü: taban 360'ta alındı, "sonra" otomatik perf_sample.
                ThresholdBackdrop()



                // MARKA KAPISI — eski üç stok görselin yerine.
                //
                // Kaldırılanlar (2026-08-05) ve NEDENİ:
                //   authoptions1 → "Pro / Ultra / DRiP / Studio / Portfolio /
                //     Lend / Stake / Perps" — hiçbiri bu uygulamada YOK.
                //   authoptions3 → başka bir borsanın (Jupiter) pazarlama
                //     görseli: gerçek token'lar, gerçek dolar fiyatları,
                //     "New Proposal: DAO Resolution / Vote Now".
                // İkisi de üçüncü tarafın markasını izinsiz taşıyordu ve
                // "burada gerçek para yok" çerçevesini daha ilk ekranda
                // yalanlıyordu. Yerine KENDİ işaretimiz + künyemiz geçti.
                //
                // Kaydırma jesti korunur: değişen şey görsel değil, aşağıdaki
                // doktrin satırı. Kimlik sabit kalır, söz döner.
                VStack(spacing: 0) {
                    Spacer(minLength: 0)

                    BrandGateMark(size: normalizeWidth(152))

                    // Wordmark BİLEREK kısık: hemen altındaki karşılama
                    // başlığı zaten adı yüksek sesle söylüyor. Bu bir logo
                    // kilidi, bir manşet değil — ikisi yarışırsa ikisi de
                    // kaybeder.
                    Text("CRYPTOHIGHWAY")
                        .font(.inter(normalize(14), weight: .semibold))
                        .tracking(normalize(5.5))
                        .foregroundStyle(Color.rdlMetin.opacity(0.72))
                        .padding(.top, normalizeHeight(20))

                    // KÜNYE işaretin ALTINDA, ondan kopuk değil: ikisi tek bir
                    // kimlik kilidi. Önceki denemede araya Spacer girmişti ve
                    // ekranın ortasında boş bir delik açıyordu.
                    Spacer().frame(height: normalizeHeight(34))

                    // Dürüst atıf. "Powered by Binance" DEMİYORUZ:
                    // ortaklık/onay/lisans ima eder, öyle bir ilişki yok.
                    // Olan şey Binance'ın HERKESE AÇIK piyasa verisini
                    // okumamız — cümle tam olarak onu söyler.
                    VStack(spacing: normalizeHeight(6)) {
                        Rectangle()
                            .fill(Color.rdlMetin.opacity(0.10))
                            .frame(width: normalizeWidth(52), height: 1)
                            .padding(.bottom, normalizeHeight(4))

                        Text(AppLocale.t("auth.footer.marketData"))
                        Text(AppLocale.t("auth.footer.builtBy"))
                    }
                    .font(.system(size: normalize(9), weight: .semibold, design: .monospaced))
                    .tracking(normalize(1.2))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .multilineTextAlignment(.center)

                    Spacer(minLength: 0)
                }
                // Yükseklik aşağıdaki bloğun ayırdığı alanla BİREBİR aynı
                // olmalı. Ayrıca .padding(.top, safeTop) vermek bloğu
                // ayrılan alandan safeTop kadar taşırıyordu; büyük ekranda
                // görünmüyor ama dar ekranda künye alttaki başlığa girerdi.
                // Çentik boşluğunu Spacer'lar zaten veriyor.
                .frame(width: geo.size.width, height: imageHeight + safeTop)
                .clipped()
                // JEST BURADAN ALINDI (2026-08-22, envanter PK-gorsel-03).
                // `.contentShape(Rectangle())` + `.gesture(DragGesture…)` çifti
                // bu bloğun `imageHeight + safeTop` çerçevesine bağlıydı;
                // gerekçesi ve yeni yeri kök `ZStack`in altında.

                VStack(spacing: 0) {
                    Spacer().frame(height: imageHeight + safeTop)

                    ThresholdEyebrow(.arrive)
                        .padding(.top, normalizeHeight(20))

                    // #485 (TF AX1 TR 402 pt hesapsız: «CryptoHighway' / e…»): marka adı harf ortasından / kesme işaretinden
                    // bölünmez, satır kesilmez. Ad tek satırda aynı görünür; sığmazsa yalnız kendi sınırından (Crypto | Highway).
                    Text(Self.markaBolunur(NSLocalizedString("welcome_message", comment: "")))
                        .font(.inter(normalize(32), weight: .bold))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .foregroundStyle(LinearGradient(colors: [Color.brandTunes500, Color.brandCyan], startPoint: .topTrailing, endPoint: .bottomLeading))
                        .padding(.horizontal, normalizeWidth(16))

                    // Üst sınır sabit `2` idi — dizi kısalsaydı ÇÖKERDİ.
                    Text(LocalizedStringKey(Self.gateLines[min(max(currentPage, 0), Self.gateLines.count - 1)]))
                        .font(.inter(normalize(13), weight: .medium))
                        .foregroundStyle(Color.rdlMetin.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .padding(.top, normalizeHeight(8))
                        .padding(.horizontal, normalizeWidth(24))
                        .animation(.easeInOut(duration: 0.25), value: currentPage)

                    Spacer()

                    HStack(spacing: normalizeWidth(6)) {
                        // `0..<3` idi: nokta sayısı ile `gateLines` uzunluğu
                        // AYRI iki gerçekti. Vaat (nokta) ile içerik (satır)
                        // artık aynı kaynaktan doğar.
                        ForEach(Self.gateLines.indices, id: \.self) { index in
                            Capsule()
                                .fill(index == currentPage ? Color.rdlMetin : Color.rdlMetin.opacity(0.3))
                                .frame(
                                    width: index == currentPage ? normalizeWidth(20) : normalizeWidth(8),
                                    height: normalizeWidth(8)
                                )
                                .animation(.easeInOut(duration: 0.25), value: currentPage)
                        }
                    }
                    .padding(.bottom, normalizeHeight(16))

                    Spacer()
                }
                .safeAreaInset(edge: .bottom) {
                    VStack(spacing: 0) {
                        CustomButton(
                            title: createAccount,
                            bgColor: .brandTunes500,
                            textColor: .brandTunes950
                        ) {
                            router.pushCreateAccount()
                        }
                        .padding(.horizontal, normalizeWidth(16))

                        CustomButton(
                            title: signIn,
                            bgColor: .clear,
                            textColor: Color.rdlMetin
                        ) {
                            router.pushSignIn()
                        }
                        .padding(.top, normalizeHeight(8))
                        .padding(.horizontal, normalizeWidth(16))

                        // MİSAFİR S6 — üçüncü eylem (§3.3): üçüncü bir .clear
                        // CustomButton görsel hiyerarşiyi düzlerdi; düz
                        // metin-eylem. Asenkron iş bu ekranda DEĞİL —
                        // GuestEntryView kendi in-flight durumunu taşır.
                        Button {
                            SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                            router.pushGuestEntry()
                        } label: {
                            // OKUNABİLİRLİK (2026-09-11 ölçümü): bu ekranın üç
                            // eyleminden İKİSİ gerçek oyuncuda kırık — Google/Apple
                            // 30 günde 129 denemede 0 başarı, parola 87'de 11.
                            // Çalışan tek kapı BU ve ekrandaki en sönük öğeydi
                            // (%55 opaklık · 13 punto). Sönüklük kasıtlıydı ve
                            // bugünkü ölçümde anlamını yitirdi: çalışan tek kapıyı
                            // gizlemek artık tasarım tercihi değil KAYIPTIR.
                            // Hiyerarşi KORUNDU — sıra üçüncü, hâlâ buton değil
                            // (§3.3 kararı devrilmedi); değişen yalnız görünürlük.
                            Text(LocalizedStringKey("guest.entry.cta"))
                                .font(.inter(normalize(14), weight: .medium))
                                .foregroundStyle(Color.rdlMetin.opacity(0.85))
                                .underline()
                        }
                        .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
                        .padding(.top, normalizeHeight(8))
                        .padding(.bottom, normalizeHeight(2))
                    }
                }
            }
            // ── JEST KABI = EKRANIN TAMAMI (2026-08-22, envanter PK-gorsel-03)
            //
            // KUSUR: `.contentShape(Rectangle())` + `.gesture(DragGesture…)`
            // çifti YUKARIDAKİ marka bloğunun `.frame(width:height:)`
            // zincirine bağlıydı; o çerçevenin yüksekliği `imageHeight +
            // safeTop`. Yani kaydırmayı KABUL EDEN yüzey ekranın üst yarısıydı.
            // Sayfa noktaları (`Capsule()` ForEach) ve doktrin satırı ise
            // ALTTAKİ VStack'te, iki `Spacer()` arasında — kabın DIŞINDA.
            //
            // Ekranda görünen şey buydu: oyuncu üç noktayı görüyor, parmağını
            // doğal olarak NOKTALARIN ÜSTÜNDE kaydırıyor, hiçbir şey olmuyor.
            // Ekranın alt yarısı ölüydü. Gösterge, kendisini süren jestten
            // yarım ekran uzaktaydı: vaat bir yerde, kabul eden yüzey başka
            // yerde. (Oyunun İLK karesi; kimse ikinci kez denemez.)
            //
            // ÇÖZÜM: jest kabı kök `ZStack`e taşındı — görsel de, metin de,
            // noktalar da artık AYNI kabın içinde. Taşınan şey yalnızca KAP:
            // `DragGesture`, `threshold` hesabı, `currentPage` mantığı ve
            // `restartRotation()` çağrısı BİREBİR aynı. YENİ BİR JEST TÜRÜ
            // EKLENMEDİ — var olan tek jest yer değiştirdi.
            //
            //  · `alignment: .top` ZORUNLU (görsel kayma sigortası): kabın
            //    içindeki `Color…ignoresSafeArea()` ZStack'in doğal
            //    yüksekliğini alt güvenli alan kadar büyütür. Hizalama
            //    verilmezse `.frame` bu bloğu ORTALAR ve tüm ekran yukarı
            //    kayardı; `.top` bugünkü yerleşimi birebir korur.
            //  · Alttaki CTA'lar (Register / Sign in / guest.entry.cta)
            //    YUTULMAZ: `.gesture(_:)` ebeveyne ÇOCUKTAN DÜŞÜK öncelik
            //    verir, ayrıca `DragGesture`ın varsayılan 10pt minimum
            //    mesafesi bir dokunuşu hiç tanımaz (tap ≠ drag).
            //  · Nöbet: tools/numbers/auth_jest_kapsami_guard.py — gösterge ve
            //    satır, jesti TAŞIYAN görünümün İÇİNDE mi diye bakar (yerine
            //    değil, KAPSAMA); ayrıca kabın yüksekliğini kısan bir
            //    `.frame` kalıntısını reddeder.
            .frame(width: geo.size.width, height: geo.size.height, alignment: .top)
            .contentShape(Rectangle())
            .gesture(
                DragGesture()
                    .onChanged { value in
                        dragOffset = value.translation.width
                    }
                    .onEnded { value in
                        let threshold = geo.size.width * 0.3
                        withAnimation(RDLMotion.honest(.easeInOut(duration: 0.3))) {
                            // Sabit `2` idi. Sayfa sayısının TEK kaynağı
                            // artık `gateLines`: satır eklenirse/çıkarsa
                            // kaydırma sınırı sessizce yanlış kalamaz.
                            if value.translation.width < -threshold,
                               currentPage < Self.gateLines.count - 1 {
                                currentPage += 1
                            } else if value.translation.width > threshold, currentPage > 0 {
                                currentPage -= 1
                            }
                            dragOffset = 0
                        }
                        // NİYET KAZANIR: oyuncu kaydırdıysa sayaç sıfırdan
                        // başlar — aksi hâlde kaydırdığı satır 0,2 sn sonra
                        // otomatik olarak elinden alınabilirdi.
                        // `withAnimation` DIŞINDA: yayıncı değişimi görsel
                        // değil, animasyona sokulacak bir şeyi yok.
                        restartRotation()
                    }
            )
        }
        .ignoresSafeArea(edges: .top)
        // Sürücü KÖKTE duruyor, `GeometryReader` gövdesinin içinde değil:
        // gövde her boyut değişiminde yeniden değerlendirilir, abonelik
        // oradan kurulsa her seferinde yeniden kurulurdu.
        .onAppear { restartRotation() }
        .onReceive(rotationTimer) { _ in
            // Sarma `gateLines.count` üzerinden — sabit sayı YOK.
            withAnimation(RDLMotion.honest(.easeInOut(duration: 0.25))) {
                currentPage = (currentPage + 1) % Self.gateLines.count
            }
        }
        .onDisappear { stopRotation() }
    }

    /// Zamanlayıcıyı SIFIRDAN kurar (kaydırmadan sonra ve her görünüşte).
    /// Yayıncının kendisi değiştiği için `onReceive` yeni yayıncıya abone
    /// olur ve sayaç TAM BU ANDAN itibaren işler — yani kaydırmanın hemen
    /// ardından satır atlamaz.
    private func restartRotation() {
        stopRotation()
        rotationTimer = Self.makeRotationTimer()
    }

    /// Run loop'taki tik'i AÇIKÇA geçersiz kılar. `autoconnect` yalnız son
    /// abone düştüğünde söker; bu ekran push'un ARKASINDA kalırken abone
    /// düşmez — o yüzden iptal ELLE yapılır. `repeatForever`a `onDisappear`
    /// zorunluluğunun zamanlayıcı karşılığı budur.
    private func stopRotation() {
        rotationTimer.upstream.connect().cancel()
    }
}

#Preview {
    AuthOptions()
}

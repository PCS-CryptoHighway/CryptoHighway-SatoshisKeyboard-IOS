//
//  ThresholdBackdrop.swift
//  CryptoHighway
//
//  VİTRİN — GİRİŞ ZİNCİRİ (THE THRESHOLD) · T1
//
//  Giriş zincirinin TEK gökyüzü. Kuşanılmış doktrin varsa dünya kendi rengine
//  döner (DoctrineAtmosphere); yoksa CreateAccount'un birebir startBG dili.
//

import SwiftUI

/// Zincirin ortak zemini — ve 2026-08-22'den beri zincirin TEK gökyüzü.
///
/// ZİNCİR TEKİLLEŞTİ (2026-08-22, PK-görsel-18). Bu görünüm 10 ekranda
/// çağrılıyordu ama zincirin BAŞINDAKİ iki ekran (`StartView` ·
/// `CreateAccount`) kendi zeminini çiziyor ve `identityAmbienceLine`ı HİÇ
/// okumuyordu. Sonuç: doktrin kuşanmış oyuncu AuthOptions → StartView →
/// CreateAccount → CreateName yürürken atmosferi iki kez kaybediyordu
/// (sıcak → SOĞUK → SOĞUK → sıcak). Kuşanmamış oyuncuda üç dosya da aynı
/// görseli bastığı için ayrışma GÖRÜNMEZDİ — kusur yalnız kimlik sahibinde
/// vardı. O iki blok buraya devredildi; artık 12 çağrı yeri var ve "hangi
/// gökyüzü" kararı TEK yerde yaşıyor.
/// Nöbet: `tools/numbers/zincir_atmosferi_guard.py` (kafesin tekilliğini,
/// dokunma sözleşmesini ve zincir-başı iki çağrıyı ölçer).
///
/// DEMİR KURAL — `scaledToFill` DAİMA geo-frame + `clipped()` ile kafeslenir.
/// (build 219→220 regresyonu: kafessiz scaledToFill ideal genişliğiyle ZStack'i
/// itiyor, TÜM içerik sağa taşıyordu.) Kafes bu dosyada BİR KEZ yazılır.
///
/// DENETİM FIX 1 (YÜKSEK) — kök seviyede `.allowsHitTesting(false)` YOKTUR.
/// Bir ZStack'in dokunma bölgesi çocuklarının BİRLEŞİMİdir; bugün boş alana
/// dokununca `hideKeyboard()` çalışmasının sebebi tam-ekran, dokunulabilir
/// `Color.colorTabBar` katmanıdır. (Bu satırdaki `CreateAccount:30 … :49`
/// atfı 2026-08-22'de ÖLDÜ — o iki blok buraya devredildi ve satır referansı
/// zaten çürür; sözleşme artık SEMBOLLE çapalı: taban katman
/// `Color.colorTabBar` çıplak kalır, görsel katman `allowsHitTesting(false)`
/// taşır.) Bu yüzden burada da yalnız görsel/atmosfer katmanları dokunulmaz;
/// `Color.colorTabBar` DOKUNULABİLİR kalır ki call-site'lardaki
/// `.onTapGesture { hideKeyboard() }` ölmesin — bugün `CreateAccount` ·
/// `CreateName` · `CreateUsername` · `CreatePassword` · `SignIn` ·
/// `ResetPassword` bu çifte dayanıyor.
struct ThresholdBackdrop: View {
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }

    /// 20.27 — arka planda hazırlanmış bitmap varsa onu, yoksa asset'i çiz.
    /// Kafes/gradyan zinciri TEK yerde kalır (iki dal kopyalanmaz).
    private var esikKatmani: Image {
        if let hazir = EsikGorseli.hazir { return Image(uiImage: hazir) }
        return Image("startBG")
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // DOKUNULABİLİR katman — klavye-dismiss'in taşıyıcısı.
                // M1-E K4: derinlik rolü (Pro'da `colorTabBar`ın kendisi).
                Color.rdlDerinlik

                if worn != nil {
                    // DoctrineAtmosphere kendi içinde allowsHitTesting(false).
                    DoctrineAtmosphere(intensity: 0.85)
                } else {
                    // 20.27 (2026-09-06) — `startBG` 2048² @1x = 16 MiB ARGB ve
                    // SwiftUI onu ÇİZİM ANINDA, ANA THREAD'de çözüyordu; giriş
                    // zincirinin 12 ekranı bu görseli çiziyor ve `worn == nil`
                    // dalı yalnız İLK OTURUMDA doğru (9 donma bu sahnede).
                    // Hazırsa önceden çözülmüş bitmap çizilir (piksel birebir
                    // aynı), değilse eski yol — görsel asla kaybolmaz.
                    esikKatmani
                        .resizable()
                        .scaledToFill()
                        // KAFES — DEMİR KURAL, tek geçit.
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                        .overlay(alignment: .top) {
                            LinearGradient(
                                colors: [Color.rdlDerinlik, .clear],
                                startPoint: .bottom, endPoint: .top
                            )
                        }
                        .overlay(alignment: .bottom) {
                            LinearGradient(
                                colors: [Color.rdlDerinlik.opacity(0.6), .clear],
                                startPoint: .top, endPoint: .bottom
                            )
                        }
                        // Yalnız GÖRSEL katman temassız — zemin rengi değil.
                        .allowsHitTesting(false)
                }
            }
        }
        .ignoresSafeArea()
    }
}

/// Zincirin kapı adları — tek kaynak. Sırayla okunduğunda tören metni çıkar.
/// `join` ve `welcome` MEVCUT ÇAPALAR: metinleri aynen korunur.
///
/// Dil notu (KARAR 71, 2026-10-08): bu 13 eyebrow unvan seti DEĞİL, oyuncuya
/// hitap eden cümlelerdir → TR'de Türkçe; içindeki marka adı (HIGHWAY ·
/// CRYPTOHIGHWAY) EN kalır ve TR eki kesme işaretiyle alır (KARAR 60 b).
/// `rawValue` EN'dir ve `.strings`teki EN değerle birebirdir; ekrana
/// `metin` çıkar (`AppLocale.t(anahtar, value: rawValue)`). İki eski çapa
/// (`auth.create.join` · `auth.start.welcome`) zaten TR'ydi; öteki 11 anahtar
/// `auth.gate.<vaka>`. Önceki "EN-only ritüel dili" notu bir mühür değildi
/// (`strings_doctor` muafiyeti yalnız `i18n:[K]` yorumudur, unvan setleri için).
enum ThresholdGate: String {
    case arrive  = "THE THRESHOLD"              // AuthOptions
    case ret     = "THE HIGHWAY REMEMBERS YOU"  // SignIn
    case join    = "JOIN THE HIGHWAY"           // CreateAccount (mevcut çapa)
    case proof   = "THE FIRST PROOF"            // VerifyEmail
    case name    = "THE NAME YOU CARRY"         // CreateName
    case handle  = "THE NAME THEY WILL SAY"     // CreateUsername
    case key     = "THE KEY IS YOURS ALONE"     // CreatePassword
    case face    = "THE FACE YOU WEAR"          // AvatarSelection
    case welcome = "WELCOME TO CRYPTOHIGHWAY"   // StartView (mevcut çapa)

    // ── KURTARMA ZİNCİRİ (2026-08-17, vitrin-6) — dört ekran zincirin tek
    // gökyüzüne bağlanır. Adlandırma mevcut kümenin grameriyle aynı: ANI
    // isimlendirir, mekanizmayı değil. Dil: KARAR 71 (yukarıdaki not).
    //
    // Neden bir eşik daha: kilitlenmiş oyuncu zincirin EN KAYGILI anındadır.
    // Orada zincirin gökyüzünü kaybetmek — ve "kayıt olurken görülen dünya"
    // yerine düz renk görmek — güven eşiğini tam da en kırılgan yerde düşürür.
    case back    = "THE ROAD BACK"               // ForgotPassword
    case again   = "PROVE IT AGAIN"              // ForgotPasswordVerify
    case newKey  = "A NEW KEY"                   // ResetPassword
    case open    = "THE ROAD IS OPEN"            // ResetPasswordSuccess

    /// `.strings` anahtarı — LİTERAL yazılır ki `strings_doctor` C3/C20 çağrıyı görsün.
    var anahtar: String {
        switch self {
        case .arrive:  return "auth.gate.arrive"
        case .ret:     return "auth.gate.ret"
        case .join:    return "auth.create.join"      // mevcut çapa (CreateAccount)
        case .proof:   return "auth.gate.proof"
        case .name:    return "auth.gate.name"
        case .handle:  return "auth.gate.handle"
        case .key:     return "auth.gate.key"
        case .face:    return "auth.gate.face"
        case .welcome: return "auth.start.welcome"    // mevcut çapa (StartView)
        case .back:    return "auth.gate.back"
        case .again:   return "auth.gate.again"
        case .newKey:  return "auth.gate.newKey"
        case .open:    return "auth.gate.open"
        }
    }

    /// Ekrandaki söz: uygulama dilinde; tablo yoksa EN `rawValue`.
    var metin: String { AppLocale.t(anahtar, value: rawValue) }
}

/// Kanonik RDL mono eyebrow — StartView/CreateAccount/Onboarding ile birebir
/// aynı format (10pt black monospaced, tracking 2.5, brandCyan 0.85).
struct ThresholdEyebrow: View {
    let gate: ThresholdGate
    init(_ gate: ThresholdGate) { self.gate = gate }

    var body: some View {
        Text(gate.metin)
            .foregroundStyle(Color.brandCyan.opacity(0.85))
            .rdlYazi(.bolum)
    }
}

//
//  PasswordPolicy.swift
//  CryptoHighway
//
//  İKİZ EKRAN KURALI — TEK KAYNAK (2026-08-17)
//
//  Bu dosya `ResetPassword`ün İÇİNDE yaşayan şifre yordamlarını dışarı aldı.
//  Sebep ölçüldü, tercih değil: `CreatePassword` ↔ `ResetPassword` bir İKİZ
//  ÇİFTİDİR ve ikizler bu depoda ÜÇ kez ayrıştı —
//    (1) doktrin satırı yalnız `VerifyEmail`de vardı,
//    (2) ZeroLaw `max(1, …)` koruması yalnız `VerifyEmail`de vardı,
//    (3) şifre yordamları yalnız `ResetPassword`de var.
//  İlk ikisi 3775cc2'de kapandı. Üçüncüsünü metin kopyalayarak kapatmak
//  DÖRDÜNCÜSÜNÜ hazırlar — o yüzden yordamlar TEK yere alındı.
//
//  🔴 NEDEN ASCII (gerekçe `ResetPassword`den AYNEN taşındı — sebep taşınmazsa
//  bir sonraki denetim "gereksiz" diye söker): sunucunun regex'leri
//  `[a-z]` / `[A-Z]` / `\d` — hepsi ASCII. Swift'in `isLowercase`/`isNumber`
//  Unicode'dur ("ç" küçük harf, "٣" rakam sayılır). Unicode kullanılsaydı
//  istemci "geçerli" derken sunucu yine reddederdi; yani 2026-08-05'te
//  kapatılan tuzak yeniden açılırdı.
//

import SwiftUI

/// Bir şifre dizesi hakkında ÖLÇÜLEBİLİR olguları söyler. Karar vermez —
/// hangi olgunun *zorunlu* olduğu ekranın işidir (ikisi farklı, aşağıda).
struct PasswordPolicy {
    let raw: String

    init(_ raw: String) { self.raw = raw }

    var hasMinimumLength: Bool { raw.count >= 8 }

    var hasLowercase: Bool { raw.contains { $0.isASCII && $0.isLowercase } }
    var hasUppercase: Bool { raw.contains { $0.isASCII && $0.isUppercase } }
    /// Ekranda tek satırda birleşir çünkü kullanıcı için TEK eylemdir.
    var hasBothCases: Bool { hasLowercase && hasUppercase }

    var hasDigit: Bool { raw.contains { $0.isASCII && $0.isNumber } }

    /// Sunucu kuralı `[^A-Za-z0-9]`: ASCII harf/rakam OLMAYAN her şey özel
    /// karakter sayılır (bu yüzden "ç" de geçer — sunucu da öyle sayıyor).
    var hasSpecialCharacter: Bool {
        raw.contains { !($0.isASCII && ($0.isLetter || $0.isNumber)) }
    }

    /// `auth.schema.ts · resetPasswordSchema`ın BİREBİR aynası.
    /// **Yalnız KURTARMA yolu bunu dayatır** — o uç sunucuda doğrulanıyor.
    var meetsServerPolicy: Bool {
        hasMinimumLength && hasBothCases && hasDigit && hasSpecialCharacter
    }

    // ═══════════════════════════════════════════════════════════════════════
    // 🔒 MÜHÜR — ASİMETRİ KARARI VERİLDİ (2026-08-17). YENİDEN AÇILMAZ.
    // ═══════════════════════════════════════════════════════════════════════
    //
    // Burada bir `static let kayitKapisiReaderdaBekliyor = true` duruyordu:
    // tek işi "bu karar Reader'ı bekliyor" demek olan bir sabit. SİLİNDİ,
    // çünkü karar hiç Reader'ın değildi — eşik kararları motorun yetki
    // alanında (§4.10.A/E) ve bir kararı koda bekleme sabiti olarak park
    // etmek kusurun kendisiydi ([[feedback-route-at-birth]]).
    //
    // ÖLÇÜLEN GERÇEK (üç yüzey, üç farklı politika):
    //   · KAYIT (`CreatePassword`)      min 8            → Firebase'e gider
    //   · AYARLAR (`UpdatePasswordView`) min 6 ⟵ EN GEVŞEK → Firebase'e gider
    //   · KURTARMA (`ResetPassword`)     `meetsServerPolicy` → SUNUCU dayatır
    // Yani ürün kendi anahtar politikasını ÜÇ farklı sayıyla söylüyordu.
    //
    // HÜKÜM — üç parça:
    //  1. KAYIT KAPISI SIKILMAZ (min 8 kalır). Kayıt şifresi sunucuya HİÇ
    //     gitmiyor (`createUserSchema`da alan YOK), Firebase min 6 < bizim 8
    //     → ÇIKMAZ YOK; ve burası zincirin EN ZAYIF halkası (E4, 21 dokunuş).
    //     Dönüşüm ölçümü YOK (§4.10.D.5) → ölçümsüz sürtünme eklenmez.
    //  2. AYARLAR KAPISI KAYITLA HİZALANIR (6 → 8). Buradaki gerekçe TERS:
    //     AN-9 zaten bağlanmış oyuncunun bilinçli eylemi, sürtünmenin dönüşüm
    //     bedeli yok — ve en gevşek kapı olması hiçbir şeye hizmet etmiyordu.
    //  3. ASİMETRİ BEYANA DÖNÜŞÜR. `mixesNumbersAndSymbols` (rakam + özel)
    //     SİLİNDİ: kurtarma bundan fazlasını (+BÜYÜK/küçük harf) dayattığı
    //     için o predikat, uyulduğunda DAHİ sözünü tutmayan bir tavsiye
    //     üretiyordu (`abcd123!` tavsiyeye tam uyar, kurtarmada REDDEDİLİR).
    //     Yerine üç yüzey de `meetsServerPolicy` okur ve paylaşılan metin
    //     (`auth.password.tip.mix`) SEBEBİ söyler: kurtarma bunu ister.
    //
    // Bir sonraki denetim "kayıtta politika neden gevşek" derse cevap
    // burasıdır: BİLEREK, gerekçesi yazılı, ölçüsü ekranda. REJECTED.
}

/// Tek bir şifre kuralı satırı: sağlandığında renk döner, kural ÖĞRETİLMEZ —
/// olan İSİMLENDİRİLİR (`CreatePassword`ün "At least 8 characters." satırının
/// kanonik hâli).
struct PasswordRuleLine: View {
    /// Zorunlu ile tavsiye AYNI GÖRÜNMEZ — yoksa oyuncu tavsiyeyi kapı sanar
    /// ve buton açıldığında kafası karışır.
    enum Weight {
        case required     // kapının kendi kuralı → kapı yeşili
        case recommended  // tavsiye, kapı değil → kimlik aksanı (daha sessiz)

        var metColor: Color {
            switch self {
            case .required:    return Color.brandTunes500
            case .recommended: return Color.brandCyan.opacity(0.7)
            }
        }
    }

    let key: String
    let isMet: Bool
    let weight: Weight

    init(_ key: String, isMet: Bool, weight: Weight = .required) {
        self.key = key
        self.isMet = isMet
        self.weight = weight
    }

    var body: some View {
        Text(LocalizedStringKey(key))
            .foregroundStyle(
                isMet ? weight.metColor : Color.colorTextDark.opacity(0.6)
            )
            .animation(RDLMotion.honest(RDLMotion.reveal), value: isMet)
    }
}

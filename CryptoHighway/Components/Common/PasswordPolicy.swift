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

    /// Kayıt ekranının kendi tavsiyesinin ("sayı, metin ve sembol karıştır")
    /// ÖLÇÜLEBİLİR yarısı. İkinci tavsiye ("doğum tarihi / ad-soyad kullanma")
    /// tasarımı gereği ölçülemez ve düz tavsiye olarak kalır — ölçemediğim
    /// şeye yeşil vermek, kapıyı değersizleştirmektir.
    var mixesNumbersAndSymbols: Bool { hasDigit && hasSpecialCharacter }

    /// 🔴 ASİMETRİ, KAYDA GEÇER (ölçüldü 2026-08-17): KAYIT şifresi sunucuya
    /// HİÇ gitmiyor (`createUserSchema`da şifre alanı YOK) — yalnız Firebase'e
    /// gidiyor (varsayılan min 6; istemci 8 istediği için ÇIKMAZ YOK).
    /// Ama KURTARMA `meetsServerPolicy`yi dayatıyor. Sonuç: oyuncu kayıtta
    /// `abcd1234` ile hesap açabilir ve o şifreyi bir daha ASLA KURAMAZ.
    /// Kilitlenme değil (yeni şifre koyar) ama ürün kendi anahtar politikasını
    /// iki farklı şey olarak söylüyor. Kapıyı kayıtta da sıkmak HUNİ kararıdır
    /// (zincirin en zayıf halkası E4) ve dönüşüm ölçümü YOK → Reader kapısı.
    /// Bu satır o kararın yerini tutar; karar gelince buraya işlenir.
    static let kayitKapisiReaderdaBekliyor = true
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
            .animation(.easeOut(duration: 0.2), value: isMet)
    }
}

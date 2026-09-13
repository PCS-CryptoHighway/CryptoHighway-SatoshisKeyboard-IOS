//
//  AppleAndGoogleSquare.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 28.08.2025.
//
//  ═══ MÜHÜR (2026-08-22) — ÇAĞRISIZ · kalem PK-compliance-13 ═══
//
//  KUSUR NEYDİ: uyum kaydı GEREK-0014 ("Sign in with Apple diğer sağlayıcılarla
//  eşit konumda sunulmalı", ihlali Guideline 4.8 → ret) kanıtını `AppleAndGoogleSquare`a
//  dayandırıyordu. Repo taraması: bu tipin TÜM geçişleri üç tane — bu başlık,
//  aşağıdaki `struct` bildirimi, ve kendi `#Preview`ı. Dış çağrı SIFIR.
//
//  NASIL GÖRÜNÜYORDU: hiçbir oyuncu bu bileşeni görmüyor. Canlı giriş kapısı
//  (`View/Auth/SignIn/SignIn.swift` · `View/Auth/CreateAccount/CreateAccount.swift`)
//  kendi düzenini kuruyor ve `SignInWithCircleButton` kullanıyor. Yani kural
//  sağlansa da ihlal edilse de kanıt AYNI görünüyordu — bir denetimin en
//  tehlikeli hâli ([[feedback_vakum_basari]]).
//
//  NEDEN BU ÇÖZÜM: silinmiyor ([[feedback_transform_dont_delete]]). Korunan şey
//  render yolu değil KARAR: iki sağlayıcıyı EŞİT KARELİ (44×44) sunma biçimi
//  burada yazılı. Kare düzen bir gün geri istenirse ölçüler hazır.
//  Bu bileşenin tek çağırdığı `SquareButton` de bu yüzden geçişli ölüdür ve
//  `tools/numbers/auth_saglayici_esitlik_guard.py` BORÇ kütüğünde kayıtlıdır.
//
//  GEREK-0014'ün CANLI kapısı artık o nöbettir; bu dosyaya HİÇ bakmaz —
//  ölü kodu ölçmek, kapının kendi kurulumunu ölçmesidir.

import SwiftUI

struct AppleAndGoogleSquare: View {
    var appleAction: () -> Void = { }
    var googleAction: () -> Void = { }
    var body: some View {
        HStack(spacing: normalizeWidth(24)) {
            SquareButton(iconName: "apple-dark") { appleAction() }
            SquareButton(iconName: "google") { googleAction() }
        }
    }
}

#Preview {
    AppleAndGoogleSquare()
}

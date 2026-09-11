import Foundation

// KULLANIM YALDIZI PROBE — ÇALIŞAN SINAV (2026-09-11)
// `WornMetin.swift` bir CLI'da, tablo BUNDLE'DA YOKKEN sınanır:
//   · yedek EN gövde döner, anahtar adı DEĞİL (vakum: "worn.rule" basılmaz)
//   · biçimli anahtarlar `%1$d/%2$d/%3$d` ve `%d` ile doğru dolar
//   · bilinmeyen anahtar SESSİZ boş değil, görünür kusur (anahtarın kendisi)
//   · gövdede RAKAM yok — eşik sözcükle taşınır (ikiz sayı yasağı)
// Bu dosya `main.swift` olarak kopyalanıp derlenir (üst düzey kod).

let etiket = WornMetin.t("worn.label")
precondition(etiket == "WORN", "yedek dönmedi: \(etiket)")

let sayac = WornMetin.tf("worn.a11y.counter", 4, 5, 2)
precondition(sayac == "Owned 4 of 5. Gilded 2 of 5.", "biçim bozuk: \(sayac)")

let ilerleme = WornMetin.tf("worn.progress", 12)
precondition(ilerleme == "Worn through 12 of Twenty-five chains.", "biçim bozuk: \(ilerleme)")

precondition(WornMetin.t("worn.yok") == "worn.yok", "bilinmeyen anahtar sessizce değişti")

for (k, v) in WornMetin.enYedek {
    var temiz = v
    for yerTutucu in ["%1$d", "%2$d", "%3$d", "%d"] {
        temiz = temiz.replacingOccurrences(of: yerTutucu, with: "")
    }
    precondition(temiz.rangeOfCharacter(from: .decimalDigits) == nil, "rakam sızdı: \(k)")
}

print("WORN PROBE OK · \(WornMetin.enYedek.count) anahtar")

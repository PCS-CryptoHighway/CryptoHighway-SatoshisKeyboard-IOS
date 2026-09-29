//
//  SKParaCipi.swift
//  CryptoHighway · Satoshi's Keyboard · para çipinin TEK biçimi (M1-E · E-1)
//
//  ═══ NİYE VAR (mimari notu §3.3 · DORT-TESLIMAT "8 biçim") ════════════════
//  Aynı şey — bir bakiye ve birimi — sekiz yerde sekiz ayrı biçimde
//  yazılıyordu: üst çubuk, HeaderView, Activity kartları, Wallet, Terminal
//  kartları… Kimi `Text("\(gold) gold")` (enterpolasyon, çevrilemez), kimi
//  ayrı `Text`, kimi mono kimi Inter, kimi 10 kimi 12 punto. D7 (KARAR 16):
//  *"para çipi tek bileşen (8 biçim → 1)"*.
//
//  ═══ SÖZLEŞME ═════════════════════════════════════════════════════════════
//   · Değer ve birim AYRI `Text`lerdir (üst çubuğun kuralı: *"`Text("\(gold)
//     gold")` yazmak `strings_doctor` C11'e bir borç daha eklerdi"*). Birim
//     dil katmanından (`sk.birim.*`), değer `verbatim`.
//   · Rakamlar `monospacedDigit()` — sayı değişince genişlik zıplamaz.
//   · Rol: `.satirMetni` (12 px) · tek satır sözleşmesi · rengi çağıran
//     seçer (varsayılan `rdlMetin`; kazanç/zarar yönlü değerler `rdlKazanc`/
//     `rdlZarar`).
//   · Sanal dolar: `birim: .dolar` `$` ÖNEKİ basar ve `SKSanalDolar`ın
//     yanına sonek koymaz — "VIRTUAL $" rozeti kartın kendi işidir (§0.3
//     canlı dil), çipe gömülmez.
//   · Yapılmamış şey gösterilmez (D7): `deger` nil ise çip ÇİZİLMEZ — "—"
//     basılmaz. Üst çubuğun H2O çipi bu kuralla düşer (E-2 bağlar).
//

import SwiftUI

struct SKParaCipi: View {
    enum Birim {
        case dolar          // $ öneki
        case gold           // "gold" soneki (sk.birim.gold)
        case h2o            // "H2O" soneki (sk.birim.h2o)
        case p1x            // "P1X" soneki (sk.birim.p1x)
        case yok            // yalnız sayı
    }

    let deger: String?
    let birim: Birim
    var renk: Color = .rdlMetin

    var body: some View {
        if let deger {
            HStack(spacing: normalizeWidth(2)) {
                if birim == .dolar { Text(verbatim: "$") }
                Text(verbatim: deger).monospacedDigit()
                if let (anahtar, varsayilan) = sonek {
                    Text(AppLocale.t(anahtar, value: varsayilan))
                }
            }
            .rdlYazi(.satirMetni)
            .foregroundStyle(renk)
            .skTekSatir()
            .fixedSize()
        }
    }

    private var sonek: (String, String)? {
        switch birim {
        case .gold:  return ("sk.birim.gold", "gold")
        case .h2o:   return ("sk.birim.h2o", "H2O")
        case .p1x:   return ("sk.birim.p1x", "P1X")
        case .dolar, .yok: return nil
        }
    }
}

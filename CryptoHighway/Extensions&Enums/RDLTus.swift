//
//  RDLTus.swift
//  CryptoHighway
//
//  BUTONUN GÖRÜNÜŞ MERDİVENİ (2026-09-14 · indeks:21.200)
//  ======================================================
//
//  ═══ KUSUR NEYDİ ═════════════════════════════════════════════════════════
//  RDL'nin bir BASIŞ merdiveni vardı (`LFAPressStyle` birincil ·
//  `ScaleButtonStyle` ikincil) ve o merdiven iyi tanımlanmıştı. Ama basış
//  merdiveni parmağın HİSSİdir; GÖZÜN gördüğü şey için hiçbir merdiven
//  YOKTU. Sonuç ölçüldü (2026-09-14):
//
//      483 Button · 312'sine basış üslubu verilmiş · 171'i ÇIPLAK (%35)
//      → üslupsuz buton sessiz kalmaz, İOS'UN kendi gri solmasıyla konuşur:
//        yani "nötr" değil, BAŞKA BİR OYUNUN butonudur.
//
//  Ve görünüş tarafında her ekran kendi butonunu icat etti. LFA Equipment
//  ekranının TEK karesinde dört ayrı buton dili yan yana duruyordu:
//
//      PLAY                    dev MINT dolu kapsül, koyu yazı
//      WRITE THIS FOOTING      küçük ALTIN dolu kapsül, koyu yazı
//      SEE ALL IN INVENTORY    çıplak metin + ›
//      (i)                     çember
//
//  Dördü de "bas bana" diyor ve dördü de farklı dilde söylüyor. Üstelik
//  ikisi birden DOLU KAPSÜL — oysa dosyanın kendi yorumu şunu yazıyordu:
//  *"PLAY bu ekranın tek birincil eylemi kalır."* Kural VARDI, yarım
//  uygulanmıştı.
//
//  ⚠ VE ALTIN BİR KURAL İHLALİYDİ: `brandGold` bu oyunda PARA ve KAZANILMIŞ
//    KANIT rengidir. "Dizilimini yaz" ne para harcar ne para kazandırır;
//    altın kapsül oyuncuya bir para eylemi olduğunu SÖYLÜYORDU.
//
//  ═══ MERDİVEN — ÜÇ BASAMAK, FAZLASI YOK ══════════════════════════════════
//
//    ① BİRİNCİL   dolu kapsül · brandCyan zemin · koyu yazı
//                 SONUÇLU eylem: oyuna gir, satın al, gönder.
//                 🔴 EKRAN BAŞINA EN FAZLA BİR. İki dolu kapsül, iki
//                    birincil demektir ve o ekranın hiyerarşisi YOKTUR.
//
//    ② İKİNCİL    kenarlıklı kapsül · saydam zemin · cyan kenar + cyan yazı
//                 Gerçek ama ikinci derece eylem: adlandır, düzenle, aç.
//                 Birincilin YANINDA durabilir çünkü onunla yarışmaz.
//
//    ③ ÜÇÜNCÜL    çıplak yazı + › · muted renk
//                 Gezinme/keşif: "hepsini gör", "detaya git".
//
//  Renk basamağa GÖRE gelir, olaya göre DEĞİL: altın yalnız PARA
//  yüzeyindedir, kırmızı yalnız KAYIP/YIKIM eylemindedir. Bir eylemin
//  önemi RENKLE değil BASAMAKLA söylenir.
//
//  ⚠ Bu dosya BASIŞ üslubunu değiştirmez. Çağrı yeri `LFAPressStyle`
//    (birincil/ikincil) ya da `ScaleButtonStyle` (üçüncül) verir — RDL'nin
//    iki merdiveni ayrı yaşar ve ayrı yaşamalıdır: biri gözün, öteki elin.
//

import SwiftUI

enum RDLTusRolu {
    case birincil
    case ikincil
    case ucuncul
}

private struct RDLTusModifier: ViewModifier {
    let rol: RDLTusRolu

    func body(content: Content) -> some View {
        switch rol {
        case .birincil:
            content
                .rdlYazi(.eylem)
                .foregroundStyle(Color.rdlVurguUstu)
                .padding(.horizontal, normalizeWidth(16))
                .frame(minHeight: RDLOlcu.dokunmaTabani)
                .background(Capsule().fill(Color.brandCyan))

        case .ikincil:
            content
                .rdlYazi(.eylem)
                .foregroundStyle(Color.brandCyan)
                .padding(.horizontal, normalizeWidth(16))
                .frame(minHeight: RDLOlcu.dokunmaTabani)
                .background(
                    Capsule().strokeBorder(Color.brandCyan.opacity(0.55), lineWidth: 1)
                )

        case .ucuncul:
            content
                .rdlYazi(.eylem)
                .foregroundStyle(Color.brandMuted)
                .frame(minHeight: RDLOlcu.dokunmaTabani)
        }
    }
}

extension View {
    /// Butonun GÖRÜNÜŞ basamağı. Basış üslubu ayrı verilir (`LFAPressStyle`
    /// / `ScaleButtonStyle`) — göz ile el iki ayrı merdivendir.
    func rdlTus(_ rol: RDLTusRolu) -> some View {
        modifier(RDLTusModifier(rol: rol))
    }
}

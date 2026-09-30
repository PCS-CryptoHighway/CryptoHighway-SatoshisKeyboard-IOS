//
//  FightCeremonyGate.swift
//  CryptoHighway
//
//  Faz A (DŌJŌ) — MERDİVEN YASASI: tören ekranının BİRİNCİL tuşu.
//
//  Kapatılan kusur: kata temizlendiğinde sunucuda merdiven GERÇEKTEN
//  açılıyordu (fightarena.service.ts — kata N-1 temizlenmeden N
//  başlatılamaz) ama tören ekranının büyük tuşu hâlâ "ONE MORE BOUT"
//  diyordu; AÇILAN düğüm adıyla hiçbir yerde görünmüyordu. Oyuncu
//  zorluğu ödüyor, kazandığı kapıyı görmüyordu.
//
//  Bu tip SwiftUI'dan bağımsızdır (saf Foundation) — bilerek: nöbet onu
//  `swiftc` ile derleyip GERÇEKTEN koşturur (tools/numbers/
//  dojo_merdiven_kapisi_guard.py). Yasa bir görünümün içinde saklıysa
//  sınanamaz; burada sınanır.
//
//  ⚠ Kazanım, satış DEĞİL: bu kapının tek bedeli BECERİDİR. Hiçbir
//  yerde parayla/jetonla açılmaz, atlanmaz, hızlandırılmaz.
//

import Foundation

/// Sunucunun "bu bout merdiveni AÇTI" bildirimi (`unlockedKata`).
/// Sunucu bunu YALNIZ ilk temizlemede doldurur; replay/yenilgi/tepe → nil.
struct FightUnlockedKataDTO: Decodable, Equatable {
    let id: String
    let index: Int
    let title: String
}

/// Tören ekranının BİRİNCİL tuşu — üç hâl, tek yasa.
enum FightCeremonyCTA: Equatable {
    /// KAZANILAN KAPI: adıyla gösterilir ve DOĞRUDAN başlatır.
    /// `kataId` olmadan etiket bir süstür — hedefi taşımak zorunludur.
    case openGate(kataId: String, label: String)
    /// Temizlendi ama yeni kapı yok (tekrar temizleyiş ya da merdivenin tepesi).
    case oneMoreBout
    /// Yenilgi — ilerleme YOK, bedava rematch var.
    case attackAgain

    /// MERDİVEN YASASI (üç madde, sırası önemli):
    ///  1. YENİLGİ MERDİVEN AÇMAZ — `defeated` ise her koşulda `.attackAgain`.
    ///     (Sunucu da bunu garanti eder; kural iki katmanda da durur.)
    ///  2. KAPI YOKSA TEKRAR HAKKI VAR — `.oneMoreBout` asla kaybolmaz.
    ///  3. KAPI VARSA KAPI BİRİNCİLDİR — açılan düğüm adıyla ve hedefiyle.
    static func decide(defeated: Bool, unlocked: FightUnlockedKataDTO?) -> FightCeremonyCTA {
        if defeated { return .attackAgain }
        guard let gate = unlocked else { return .oneMoreBout }
        return .openGate(kataId: gate.id, label: gateLabel(index: gate.index, title: gate.title))
    }

    /// i18n:[K] — "KATA 02 · TWIN GATES ›" kanonik düğüm etiketi (kata
    /// başlıkları doktrin sesidir, çevrilmez — FightStance ile aynı sınıf).
    /// Hem SIRA (numara) hem AD taşır: numara merdiveni, ad kazanımı söyler.
    static func gateLabel(index: Int, title: String) -> String {
        "KATA \(String(format: "%02d", index)) · \(title.buyukHarf(.kod)) ›"
    }
}

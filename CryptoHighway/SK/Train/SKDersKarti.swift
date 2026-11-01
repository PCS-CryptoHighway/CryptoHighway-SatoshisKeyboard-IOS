//
//  SKDersKarti.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · ders kartı (TI-2)
//
//  ═══ NE (M0 `train-lessons` kartı) ════════════════════════════════════════
//  Başlık + ⓘ (`train.ders.<id>`) + tür rozeti (KARAR · ALGI · BİLGİ) ·
//  vaat (tek satır) · alt satır: gerçek süre (`aralık × tur`, KARAR 39: yoksa
//  satır yok) + oyuncu durumu + START. Kilitliyse START yok; yerine
//  sunucunun TEK satır koşulu (KARAR 15/61; "LOCKED" sözü yok).
//
//  ═══ M0'DAN GEÇMEYENLER (bilerek; TRAIN notu §1.6) ═══════════════════════
//  "9 min" (uydurma dakika — süre mumdan gelir) · "quiz 5 questions" (veriden
//  kopuk quiz yok, KARAR 30) · "+25 gold" (ödül tablosu null → satır yok,
//  KARAR 35) · M0'nun üç maddelik açıklaması (ⓘ'de, iki katman kuralı).
//
//  ═══ DOKUNUŞ ══════════════════════════════════════════════════════════════
//  Kartın TEK eylemi START → `pushSkTrainDers(id:)` (TI-0 sapma (a)). Kart
//  gövdesi düğme değildir: ⓘ ile START iki ayrı hedef (iç içe düğme yok).
//

import SwiftUI

struct SKDersKarti: View {
    let kart: SKTrainDersKartiDTO
    let ac: () -> Void

    var body: some View {
        SKYuzeyKarti(baslik: kart.baslik, bilgi: bilgiKimligi, rozet: turRozeti) {
            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                Text(verbatim: kart.vaat)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                if kart.oyuncuDurumu == .kilitli {
                    SKYuzeyDurumu(metin: kart.kosul ?? AppLocale.t("sk.train.hata.LESSON_LOCKED", value: "Not yet: the condition is written above."))
                } else {
                    altSatir
                    // KARAR 139: biten seferin ertesi UTC günü — açılış saati sunucunun.
                    if let satir = SKTrainZaman.yeniSeferSatiri(kart.yeniSeferAcilis) {
                        SKYuzeyDurumu(metin: satir)
                    }
                }
            }
        }
    }

    private var altSatir: some View {
        HStack(spacing: normalizeWidth(8)) {
            if let sure = Self.sureMetni(kart.sure) {
                Text(verbatim: sure)
                    .rdlYazi(.etiket)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
            }
            if let durum = durumRozeti {
                durum
            }
            Spacer(minLength: 0)
            SKAksiyonTusu(etiket: AppLocale.t("sk.train.eylem.basla", value: "START"), bicim: .birincil, basildi: ac)
                .fixedSize()
        }
    }

    /// ⓘ kimliği Server sayfasıyla (`train.ders.p01`); katalogda yoksa ⓘ çizilmez.
    private var bilgiKimligi: String { SKDersOynatici.bilgiKimligi(kart.id) }

    private var turRozeti: SKRozet {
        SKRozet(metin: kart.tur.metin, renk: .rdlAmber, bicim: .cerceve)
    }

    /// Bitti → BİTTİ · süren sefer → AÇIK · açık ders → rozet yok (START yeter).
    private var durumRozeti: SKRozet? {
        switch kart.oyuncuDurumu {
        case .bitti: return SKRozet(metin: AppLocale.t("sk.train.durum.bitti", value: "DONE"), renk: .rdlSoluk, bicim: .ciplak)
        case .devam: return SKRozet(metin: AppLocale.t("sk.train.durum.acik", value: "OPEN"), renk: .rdlVurgu, bicim: .cerceve, nokta: true)
        case .acik, .kilitli: return nil
        }
    }

    /// `15DK MUM · 12 TUR` · EN `5M CANDLES · 1 ROUND` — süre yoksa `nil` (sefer kalıpla biter, KARAR 39).
    /// Server çoğulu (`train:kart.sure_one/_other`, `i18n.cogul` p2 → ayna stringsdict `%3$#@n@`): üçüncü argüman
    /// tur SAYISI (`Int`), çoğul biçimini o seçer. Ders kartı · oynatıcı · Train kökü bu TEK yoldan (R3 kapanış ZAYIF #1).
    static func sureMetni(_ sure: SKTrainSureDTO?) -> String? {
        guard let sure else { return nil }
        return AppLocale.plural("sk.train.kart.sure", SKTrainZaman.aralik(sure.aralik),
                                SKSayi.sayi(Double(sure.tur), hane: 0, dil: AppLocale.paraDili), sure.tur)
    }
}

extension SKTrainDersTuru {
    /// DERSLER tür kuralının sözü — anahtar adıyla (ayna; elle yazılmaz).
    var metin: String {
        switch self {
        case .karar: return AppLocale.t("sk.train.kart.tur.KARAR", value: "DECISION")
        case .algi:  return AppLocale.t("sk.train.kart.tur.ALGI", value: "PERCEPTION")
        case .bilgi: return AppLocale.t("sk.train.kart.tur.BILGI", value: "KNOWLEDGE")
        }
    }
}

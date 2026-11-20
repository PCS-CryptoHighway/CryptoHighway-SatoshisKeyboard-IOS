"""
`x432_p03_pencere_guard` mutasyon sınavı (#432 karar A).

Kaynağı GEÇİCİ bir kopyaya alır (çalışma ağacına yazmaz), her mutasyonu tek tek uygular ve nöbetin KIRMIZI döndüğünü
ölçer. Mutasyonsuz kopya YEŞİL olmalı; kontrol mutantı (yalnız yorum) YEŞİL kalmalı. Çapa tek değilse «KURULAMADI».
Her mutant nöbetin kendi yasasını kırar: tuş etkinliği sayaçtan bağımsızlaşır, kapı Server kuralından sapar, söz uydurulur.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
K = "CryptoHighway/SK/Train/Kalip/SKKalipCagri.swift"
SV = "CryptoHighway/SK/Train/SKTrainServisi.swift"
IT = "CryptoHighway/SK/Train/Kalip/SKKalipItki.swift"
AK = "CryptoHighway/SK/Train/Kalip/SKKalipAkis.swift"
PS = "CryptoHighway/SK/Train/SKP18Parcalari.swift"
DOSYALAR = (EN, TR, K, SV, IT, AK, PS, "tools/numbers/x432_p03_pencere_guard.py")

MUTASYONLAR = [
    ("M1 EN söz baytı", EN, '"sk.train.hata.WINDOW_CLOSED" = "The decision window has closed.";', '"sk.train.hata.WINDOW_CLOSED" = "Window closed.";'),
    ("M2 TR söz baytı", TR, '"sk.train.hata.WINDOW_CLOSED" = "Karar penceresi kapandı.";', '"sk.train.hata.WINDOW_CLOSED" = "Pencere kapandı.";'),
    ("M3 kapı > (son anda tuş açık; Server >=)", K, "        return simdi >= bitis\n", "        return simdi > bitis\n"),
    ("M4 bitis yoksa kapandı denir", K, "        guard let bitis else { return false }\n        return simdi >= bitis", "        guard let bitis else { return true }\n        return simdi >= bitis"),
    ("M5 tuşlar sayaçtan bağımsız (kapı düşer)", K, "        let pencereKapali = kapananTur == t.id || sayaciBitenTur == t.id\n            || Self.pencereKapandi(bitis: bitis, simdi: SKTrainZaman.simdi(Date()))\n", "        let pencereKapali = kapananTur == t.id || sayaciBitenTur == t.id\n"),
    ("M6 sayaç sonKararMs yerine yerel saat", K, "        let bitis = Self.an(gorunur(t).sonKararMs)\n        let pencereKapali", "        let bitis: Date? = Date().addingTimeInterval(60)\n        let pencereKapali"),
    ("M7 tuşlar else dışında (kapalıyken de basılır)", K, "SKYuzeyDurumu(metin: SKTrainHatasi.pencereKapali.metin, renk: .rdlSoluk)\n            } else {", "SKYuzeyDurumu(metin: SKTrainHatasi.pencereKapali.metin, renk: .rdlSoluk)\n            }\n            do {"),
    ("M8 uyanış görevi yok (0:00'da tuş kalır)", K, '        .task(id: "\\(t.id)|\\(bitis?.timeIntervalSince1970 ?? -1)") { await pencereyiBekle(t.id, bitis) }\n', ""),
    ("M9 uyanış turu yazmaz", K, "if await Self.pencereninKapanmasiniBekle(bitis) { sayaciBitenTur = tur }", "if await Self.pencereninKapanmasiniBekle(bitis) { _ = tur }"),
    # #433 · ortak bekleyici + P16 / P18 (rol kuralı)
    ("M14 ortak bekleyici kapanışı bildirmez", K, "if pencereKapandi(bitis: bitis, simdi: simdi) { return true }", "if pencereKapandi(bitis: bitis, simdi: simdi) { return false }"),
    ("M15 P16 tuşlar sayaçtan bağımsız (yalnız 409)", IT, "let pencereKapali = canli && (kapananTur == t.id || sayaciBitenTur == t.id\n                                      || SKKalipCagri.pencereKapandi(bitis: bitis, simdi: SKTrainZaman.simdi(Date())))\n", "let pencereKapali = canli && kapananTur == t.id\n"),
    ("M16 P16 uyanış görevi yok", IT, "if canli, await SKKalipCagri.pencereninKapanmasiniBekle(bitis) { sayaciBitenTur = t.id }", "if canli { _ = bitis }"),
    ("M17 P16 kendi kapısını tanımlar", IT, "    @State private var sayaciBitenTur: String?\n", "    @State private var sayaciBitenTur: String?\n    static func pencereKapandi(bitis: Date?, simdi: Date) -> Bool { false }\n"),
    ("M18 P16 sefer değişince sayaç turu kalır", IT, "            sayaciBitenTur = nil\n", ""),
    ("M19 P18 tuşlar sayaçtan bağımsız (yalnız 409)", AK, "if kapananW == k.W || sayaciBitenW == k.W || SKKalipCagri.pencereKapandi(bitis: bitis, simdi: SKTrainZaman.simdi(Date())) {", "if kapananW == k.W {"),
    ("M20 P18 uyanış görevi yok", AK, "if k.durum == .CAGRI, await SKKalipCagri.pencereninKapanmasiniBekle(bitis) { sayaciBitenW = k.W }", "if k.durum == .CAGRI { _ = bitis }"),
    ("M21 P18 sayaç sonKararMs yerine yerel saat", AK, "case .CAGRI: return k.sonKararMs.map { Date(timeIntervalSince1970: Double($0) / 1000) }", "case .CAGRI: return Date().addingTimeInterval(60)"),
    ("M22 P18 409 satırı unutulur", AK, "if kararHatasi == .pencereKapali { kapananW = k.W }", "if kararHatasi == .pencereKapali { _ = k.W }"),
    # #435 · rozet tuş kapısını izler (P03 · P16 · P18 rol kuralı)
    ("M23 P03 rozet kapıdan bağımsız", K, "            && !(kapananTur == t.id || sayaciBitenTur == t.id\n                 || Self.pencereKapandi(bitis: Self.an(gorunur(t).sonKararMs), simdi: SKTrainZaman.simdi(Date())))\n", ""),
    ("M24 P03 rozet yalnız 409'u izler (sayaç 0:00'da ● kalır)", K, "\n                 || Self.pencereKapandi(bitis: Self.an(gorunur(t).sonKararMs), simdi: SKTrainZaman.simdi(Date())))", ")"),
    ("M25 P16 rozet kapıdan bağımsız", IT, "        let karar = g?.yol == nil\n            && !(", "        let karar = g?.yol == nil\n            || !("),
    ("M26 P18 kapı hep açık", AK, "        k.durum == .CAGRI\n            && (kapananW", "        false\n            && (kapananW"),
    ("M27 P18 kart rozeti kapıyı okumaz", AK, "SKP18Sunum.rozetSozu(k.durum, cagriKapandi: cagriKapandi(k))", "SKP18Sunum.rozetSozu(k.durum, cagriKapandi: false)"),
    ("M28 P18 kapalı çağrı amber ●", PS, '(AppLocale.t("sk.train.durum.bekliyor", value: "WAITING"), .soluk, false)', '(AppLocale.t("sk.train.durum.bekliyor", value: "WAITING"), .amber, true)'),
    ("M29 P18 defter kapıyı okumaz", AK, "cagriKapandi: etkin.map { $0.W == k.W && cagriKapandi($0) } ?? false)", "cagriKapandi: false)"),
    ("M30 P18 defter kapalıda ÇAĞRI AÇIK", PS, '        case .CAGRI where cagriKapandi: return (AppLocale.t("sk.train.durum.bekliyor", value: "WAITING"), .soluk)  // #435 rozetle aynı\n', ""),
    ("M31 P18 rozet cihaz saatiyle", AK, "                                               simdi: SKTrainZaman.simdi(Date())))", "                                               simdi: Date()))"),
    ("M32 rozet sözü uydurulur (TR bayt)", TR, '"sk.train.durum.bekliyor" = "BEKLİYOR";', '"sk.train.durum.bekliyor" = "KAPANDI";'),
    # #437 · seçim yönergesi tuş kapısını izler
    ("M33 P18 yönerge else dışında (kapalıda «seç»)", AK, "            okumaTuslari(k)\n            // #437", "            okumaTuslari(k)\n        }\n        do {\n            // #437"),
    ("M34 P16 yönerge kapıdan bağımsız", IT, "if !(pencereKapali && a == .talimat) {", "if true {"),
    ("M35 P16 kapalıda sonuç sözleri de gizlenir", IT, "if !(pencereKapali && a == .talimat) {", "if !pencereKapali {"),
    ("M36 P16 tuşlar ayrı kapıda (bağ kullanılmaz)", IT, "            if pencereKapali {\n                SKYuzeyDurumu", "            if canli && kapananTur == t.id {\n                SKYuzeyDurumu"),
    ("M37 P03 kapısız yönerge eklenir", K, "            kararAniSatirlari(t, dil, pencereKapali: pencereKapali)\n            if pencereKapali {", "            kararAniSatirlari(t, dil, pencereKapali: pencereKapali)\n            Text(AppLocale.t(\"sk.train.p18.secTalimat\"))\n            if pencereKapali {"),
    ("M10 kapı cihaz saatiyle (SKTrainZaman yok)", K, "|| Self.pencereKapandi(bitis: bitis, simdi: SKTrainZaman.simdi(Date()))", "|| Self.pencereKapandi(bitis: bitis, simdi: Date())"),
    ("M11 409 satırı unutulur", K, "        if kararHatasi == .pencereKapali { kapananTur = t.id }\n", ""),
    ("M12 sefer değişince sayaç turu kalır", K, "            sayaciBitenTur = nil\n", ""),
    ("M13 söz uydurulur (servis anahtarı)", SV, 'case .pencereKapali: return ("sk.train.hata.WINDOW_CLOSED",', 'case .pencereKapali: return ("sk.train.p03.pencereKapandi",'),
]
KONTROL = ("K yalnız yorum değişir", K, "/// #432 karar A · TEK KAPI:", "/// #432 · karar A · TEK KAPI:")


def kos(kok: Path) -> int:
    return subprocess.run([sys.executable, str(kok / "tools/numbers/x432_p03_pencere_guard.py")],
                          env={**os.environ, "SK_X432_KOK": str(kok)},
                          stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=300).returncode


def uygula(kok: Path, rel: str, eski: str, yeni: str):
    p = kok / rel
    asil = p.read_text(encoding="utf-8")
    if asil.count(eski) != 1:
        return None
    p.write_text(asil.replace(eski, yeni), encoding="utf-8")
    return asil


def main() -> int:
    with tempfile.TemporaryDirectory() as g:
        gecici = Path(g)
        for rel in DOSYALAR:
            (gecici / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(KOK / rel, gecici / rel)
        if kos(gecici) != 0:
            print("🔴 MUTASYON SINAVI: mutasyonsuz kopya kırmızı — sınav geçersiz")
            return 1
        oldu, kalan = 0, []
        for ad, rel, eski, yeni in MUTASYONLAR:
            asil = uygula(gecici, rel, eski, yeni)
            if asil is None:
                kalan.append(f"{ad}: KURULAMADI (çapa tek değil)")
                continue
            try:
                if kos(gecici) == 1:
                    oldu += 1
                else:
                    kalan.append(f"{ad}: YAŞADI (nöbet yeşil kaldı)")
            finally:
                (gecici / rel).write_text(asil, encoding="utf-8")
        ad, rel, eski, yeni = KONTROL
        asil = uygula(gecici, rel, eski, yeni)
        if asil is None:
            kalan.append(f"{ad}: KURULAMADI")
        else:
            try:
                if kos(gecici) != 0:
                    kalan.append(f"{ad}: kontrol KIRMIZI (nöbet yorumla kırılıyor)")
            finally:
                (gecici / rel).write_text(asil, encoding="utf-8")
        if kalan:
            print(f"🔴 MUTASYON {oldu}/{len(MUTASYONLAR)}:")
            for k in kalan:
                print(f"   ✕ {k}")
            return 1
        print(f"✅ MUTASYON {oldu}/{len(MUTASYONLAR)} kırmızı + kontrol yeşil: her mutasyon x432_p03_pencere_guard'ı düşürdü")
        return 0


# Mutasyon betiği nöbet DEĞİLDİR: keşif deseni tek parça yazılmaz. Elle koşum:
#   python3 tools/numbers/x432_p03_pencere_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)

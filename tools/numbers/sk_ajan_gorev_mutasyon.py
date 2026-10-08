#!/usr/bin/env python3
"""MUTASYON — `sk_ajan_gorev_guard`: görev önerisi yine görev olmayan ekrana dönünce KIRMIZI mı?
M1 · `.gorevler` önerisi `.streak`e döner → kırmızı (O1)
M2 · `yol(.quests)` `.streakHub` olur → kırmızı (O1)
M3 · `SKYol.dailyQuests.yurut` çıpayı koymaz → kırmızı (O2)
M4 · ActivityView'ın bir yerleşiminden çıpa `.id` düşer → kırmızı (O3)
M5 · çekmece DAILY QUESTS satırı StreakHub'a döner → kırmızı (O4)
M6 · kapalıyken dürüst cümle kalkar (`== false` dalı silinir) → kırmızı (O5)
M7 · TR düğme eski "Görevleri aç" olur → kırmızı (O6)
M8 · VAKUM: `func sor(` adı değişir → kırmızı (yeşil kalamaz)
Sonda dosyalar birebir geri yüklenir ve nöbet yeşil olmalı.
Bu dosya nöbet DEĞİLDİR: kaynak YAZAR (koşucunun keşif kuyruğu bilerek yok).
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
G = KOK / "tools/numbers/sk_ajan_gorev_guard.py"
UYG = KOK / "CryptoHighway"
AJAN = UYG / "SK/Cekirdek/SKAjan.swift"
DURUM = UYG / "SK/Terminal/SKAjanDurumu.swift"
YOL = UYG / "SK/Kabuk/SKYol.swift"
AKT = UYG / "View/Main/Activity/ActivityView.swift"
CEK = UYG / "SK/Kabuk/SKCekmeceIcerigi.swift"
TR = UYG / "Localization/tr.lproj/Localizable.strings"

CAPALAR = {
    AJAN: ["return SKAjanCevap(.gorevler, oneri: b.gorevlerAcik == true ? .quests : nil)",
           "if b.gorevlerAcik == false { return SKAjanCevap(.gorevlerKapali) }\n"],
    DURUM: ["case .quests: return .dailyQuests", "func sor("],
    YOL: ["SKKabukDurumu.ortak.activityCipasi = SKRayKoku.dailyQuestsCipasi\n"],
    AKT: ["                            .id(SKRayKoku.dailyQuestsCipasi)"],
    CEK: ['.init(ad: "DAILY QUESTS",    hedef: .yol(.dailyQuests)),'],
    TR: ['"sk.ajan.oneri.quests" = "Günlük Görevleri aç";'],
}


def kos() -> int:
    return subprocess.run([sys.executable, str(G)], capture_output=True).returncode


def main() -> int:
    asil = {p: p.read_text(encoding="utf-8") for p in CAPALAR}
    for p, parcalar in CAPALAR.items():
        for parca in parcalar:
            if parca not in asil[p]:
                print(f"🔴 ÇAPA YOK ({p.name}): {parca[:50]!r} — kaynak değişti, sınav güncellenmeli")
                return 1
    sonuc = []

    def dene(ad: str, p: Path, eski: str, yeni: str) -> None:
        p.write_text(asil[p].replace(eski, yeni, 1), encoding="utf-8")
        sonuc.append((ad, kos() == 1))
        p.write_text(asil[p], encoding="utf-8")

    try:
        dene("M1 görev önerisi .streak'e döndü", AJAN,
             "return SKAjanCevap(.gorevler, oneri: b.gorevlerAcik == true ? .quests : nil)",
             "return SKAjanCevap(.gorevler, oneri: .streak)")
        dene("M2 yol(.quests) StreakHub oldu", DURUM, "case .quests: return .dailyQuests", "case .quests: return .streakHub")
        dene("M3 dailyQuests çıpasız", YOL, "SKKabukDurumu.ortak.activityCipasi = SKRayKoku.dailyQuestsCipasi\n", "")
        dene("M4 bir yerleşimde çıpa düştü", AKT, "                            .id(SKRayKoku.dailyQuestsCipasi)", "")
        dene("M5 çekmece DAILY QUESTS → StreakHub", CEK,
             '.init(ad: "DAILY QUESTS",    hedef: .yol(.dailyQuests)),', '.init(ad: "DAILY QUESTS",    hedef: .yol(.streakHub)),')
        dene("M6 kapalıyken dürüst cümle kalktı", AJAN, "if b.gorevlerAcik == false { return SKAjanCevap(.gorevlerKapali) }\n", "")
        dene("M7 TR düğme eski ad", TR, '"sk.ajan.oneri.quests" = "Günlük Görevleri aç";', '"sk.ajan.oneri.quests" = "Görevleri aç";')
        dene("M8 VAKUM sor() adı değişti", DURUM, "func sor(", "func sorgu(")
    finally:
        for p, metin in asil.items():
            p.write_text(metin, encoding="utf-8")
    sonuc.append(("geri yüklendi → yeşil", kos() == 0))
    for ad, ok in sonuc:
        print(("✅ " if ok else "🔴 ") + ad)
    return 0 if all(ok for _, ok in sonuc) else 1


if __name__ == "__main__":
    raise SystemExit(main())

#!/usr/bin/env python3
"""
MUTASYON SINAVI — tr_yer_tutucu_sirasi_guard.py (Blok 117, 2026-10-09)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Nöbetin kendi istisna listesi de mutasyona girer.
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
from __future__ import annotations

import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
LOC = KOK / "CryptoHighway/Localization"
TR = LOC / "tr.lproj/Localizable.strings"
TR_SD = LOC / "tr.lproj/Localizable.stringsdict"  # Blok 156: fight.bout.answered çoğul girişi
EN = LOC / "en.lproj/Localizable.strings"
TR_FOOT = LOC / "tr.lproj/Footing.strings"
TR_ARENA = LOC / "tr.lproj/SKArena.strings"
NOBET = Path(__file__).with_name("tr_yer_tutucu_sirasi_guard.py")

MUTASYONLAR = [
    ("M1 fight satırı sırasıza döner", "Y1", TR_SD,
     "<string>%2$d vuruşun %1$d'ine", "<string>%d vuruşun %d'ine"),
    ("M2 Footing kesri ters konum", "Y1", TR_FOOT,
     "%2$d parçanın %1$d'i kuruldu.", "%1$d parçanın %2$d'i kuruldu."),
    ("M3 EN tarafı ters çevrilir", "Y1", EN,
     "\"highway.earn.usedA11y\" = \"%1$@: %2$d of %3$d",
     "\"highway.earn.usedA11y\" = \"%1$@: %3$d of %2$d"),
    ("M4 çapa: ELO ok yönü ters", "Y2", TR_ARENA,
     '"arena.result.elo" = "ELO puanı %@ → %@ (%@)";', '"arena.result.elo" = "ELO puanı %2$@ → %1$@ (%3$@)";'),
    ("M5 çapa: gold ile H2O tutarı yer değiştirir", "Y2", TR,
     '"sk.ajan.bakiye" = "%@ sanal · %@ gold · %@ H2O.";',
     '"sk.ajan.bakiye" = "%1$@ sanal · %3$@ gold · %2$@ H2O.";'),
    # Blok 122: events.soru istisnası silindi (Server 118 konumlu) → M6/M7 yeni hâle
    ("M6 events.soru eski sırasız aynaya döner (fiyat ↔ saat)", "Y2", TR,
     "\"sk.events.soru\" = \"%1$@, %3$@ UTC'de %2$@ üstünde mi?\";",
     "\"sk.events.soru\" = \"%@, %@ UTC'de %@ üstünde mi?\";"),
    ("M7 ihlalsiz satıra istisna yazılır (bayat)", "Y3", NOBET,
     "ISTISNA: dict[str, str] = {\n}",
     "ISTISNA: dict[str, str] = {\n    \"Localizable.strings:sk.events.soru\": \"x\",\n}"),
]


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return r.returncode, r.stdout


def calis() -> int:
    rc, cikti = kos()
    if rc != 0:
        print("🔴 taban kırmızı — mutasyon anlamsız\n" + cikti)
        return 1
    kotu = 0
    for ad, yasa, yol, eski, yeni in MUTASYONLAR:
        once = sha(yol)
        ham = yol.read_text(encoding="utf-8")
        if ham.count(eski) != 1:
            print(f"⚪ {ad}: çapa bulunamadı ({ham.count(eski)}) — mutasyon kurulamadı")
            kotu += 1
            continue
        try:
            yol.write_text(ham.replace(eski, yeni), encoding="utf-8")
            rc, cikti = kos()
        finally:
            yol.write_text(ham, encoding="utf-8")
        assert sha(yol) == once, f"geri konmadı: {yol}"
        tamam = rc != 0 and f"🔴 {yasa} " in cikti
        print(f"{'🔴 yakalandı' if tamam else '🟢 KAÇTI'} · {ad} ({yasa})")
        kotu += 0 if tamam else 1
    rc, _ = kos()
    print(f"{len(MUTASYONLAR) - kotu}/{len(MUTASYONLAR)} mutasyon tuttu · geri alma sonrası nöbet {'✅' if rc == 0 else '🔴'}")
    return 1 if kotu or rc else 0


if __name__ == "__main__":
    raise SystemExit(calis())

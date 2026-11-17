#!/usr/bin/env python3
"""
MUTASYON SINAVI — `x405_strings_ayrisma_guard.py` (X405, 2026-11-17)

Depoya YAZMAZ: `CryptoHighway/Localization` + `ContentPacks` + nöbetin kendisi geçici
bir köke kopyalanır, mutant orada yazılır, nöbet `--kok <geçici>` ile koşar.

  M1  · 730861266'nın yorumu geri gelir (blok yorumda `/* [K] */`)   → A1 + A2
  M2  · yorumda glob `/*` (içte kapanış yok, Apple hepsini okur)       → A2
  M3  · aynı anahtar iki kez yazılır (Apple 1, satır 2)                → A1
  M4  · girintili canlı kayıt (Apple okur, satır başı okumaz)          → A1
  M5  · yorum kapanışından sonra çöp (Apple tabloyu orada keser)       → A1
  M6  · `.strings.pending` kaynak blokta iç içe yorum                  → A2
  M7  · bir tablo yalnız yorum kalır (0 anahtar)                       → A3
  M8  · TR'de bir tablo silinir (dil tablo kümesi ayrışır)             → V1
  M9  · DayLedger'den bir kayıt silinir (42 → 41)                      → V4
  M10 · alet körleşir (plutil yerine `false`)                          → K0
  K1  · Hunt'tan bir kayıt satırı silinir (iki sayı birlikte iner)     → yeşil
  K2  · dize DEĞERİNDE `/*` geçer                                      → yeşil
  K3  · `//` satır yorumunda `/*` geçer                                → yeşil
  K4  · `/* [K] */` mührü kaydın önünde, aynı satırda                  → yeşil

Her mutant dosyayı GERÇEKTEN değiştirmeli (değişmezse KOŞUCU HATASI).
Kullanım: python3 tools/numbers/x405_strings_ayrisma_mutasyon.py
"""
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET_GORELI = "tools/numbers/x405_strings_ayrisma_guard.py"
L = "CryptoHighway/Localization"
DL_EN = f"{L}/en.lproj/DayLedger.strings"
HUNT_TR = f"{L}/tr.lproj/Hunt.strings"
SEFER = "ContentPacks/sefer/Sefer.en.strings.pending"
DL_YORUM = "   ortak ayrıştırıcı `tools/ortak/kaynak.py` satır başındaki blok yorum\n"
HUNT_BAS = "   THE HUNT (AV DEFTERİ) — CANLI dize tablosu (TR)  ·  2026-09-12\n"
HUNT_SATIR = '"hunt.row" = "Av Defteri";\n'


def degis(kok: Path, goreli: str, eski: str, yeni: str) -> None:
    p = kok / goreli
    t = p.read_text(encoding="utf-8")
    assert t.count(eski) == 1, f"çıpa tek değil ({goreli}): {eski[:60]!r}"
    p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")


def sil(kok: Path, goreli: str, *_):
    (kok / goreli).unlink()


MUT = [
    ("M1 yorumda `/* [K] */`", "A1", degis, DL_EN, DL_YORUM,
     "   ortak ayrıştırıcı `tools/ortak/kaynak.py` satır başındaki `/* [K] */`'yı\n"),
    ("M1' aynı mutant A2 de görür", "A2", degis, DL_EN, DL_YORUM,
     "   ortak ayrıştırıcı `tools/ortak/kaynak.py` satır başındaki `/* [K] */`'yı\n"),
    ("M2 yorumda glob `/*`", "A2", degis, HUNT_TR, HUNT_BAS,
     HUNT_BAS + "   kaynak: `src/content/av-defteri/*.ts`\n"),
    ("M3 mükerrer anahtar", "A1", degis, HUNT_TR, HUNT_SATIR, HUNT_SATIR + '"hunt.row" = "Av Defteri 2";\n'),
    ("M4 girintili kayıt", "A1", degis, HUNT_TR, HUNT_SATIR, HUNT_SATIR + '   "hunt.x405.girinti" = "x";\n'),
    ("M5 kapanıştan sonra çöp", "A1", degis, HUNT_TR, HUNT_SATIR, '/* not */ çöp\n' + HUNT_SATIR),
    ("M6 pending iç içe yorum", "A2", degis, SEFER, '"sefer.title" = "THE OUTBOUND";\n',
     '/* bak /* burada */ */\n"sefer.title" = "THE OUTBOUND";\n'),
    ("M7 boş tablo", "A3", lambda k, g, *_: (k / g).write_text("/* boş */\n", encoding="utf-8"),
     f"{L}/tr.lproj/SKKabuk.strings"),
    ("M8 TR tablosu yok", "V1", sil, f"{L}/tr.lproj/Loadout.strings"),
    ("M9 DayLedger 41", "V4", degis, DL_EN, '"dayLedger.mantra" = "FOUR CLOCKS TURN. ONE DOES NOT.";\n', ""),
    ("M10 alet kör", "K0", degis, NOBET_GORELI, 'PLUTIL = "plutil"', 'PLUTIL = "false"'),
]
KONTROL = [
    ("K1 satır silinir", degis, HUNT_TR, HUNT_SATIR, ""),
    ("K2 değerde `/*`", degis, HUNT_TR, HUNT_SATIR, HUNT_SATIR + '"hunt.x405.deger" = "a /* b";\n'),
    ("K3 `//` yorumda `/*`", degis, HUNT_TR, HUNT_SATIR, HUNT_SATIR + "// bak: src/*.ts\n"),
    ("K4 satır başı mühür", degis, HUNT_TR, HUNT_SATIR, HUNT_SATIR + '/* [K] */ "hunt.x405.muhur" = "X";\n'),
]


def kopya(td: Path) -> Path:
    k = td / "kok"
    shutil.copytree(KOK / L, k / L)
    shutil.copytree(KOK / "ContentPacks", k / "ContentPacks")
    (k / NOBET_GORELI).parent.mkdir(parents=True)
    shutil.copy2(KOK / NOBET_GORELI, k / NOBET_GORELI)
    return k


def kos(k: Path):
    r = subprocess.run([sys.executable, str(k / NOBET_GORELI), "--kok", str(k)],
                       capture_output=True, text=True, timeout=300)
    return r.returncode, r.stdout + r.stderr


def anlik(k: Path, goreli: str) -> bytes:
    p = k / goreli
    return p.read_bytes() if p.exists() else b"<yok>"


def main() -> int:
    sonuc = []
    with tempfile.TemporaryDirectory() as td:
        rc, cikti = kos(kopya(Path(td) / "taban"))
        print(f"TABAN rc={rc} {'🟢' if rc == 0 else '🔴 taban kırmızı — mutasyon anlamsız'}")
        if rc != 0:
            print(cikti)
            return 1
        for i, (ad, iz, f, goreli, *arg) in enumerate(MUT):
            k = kopya(Path(td) / f"m{i}")
            once = anlik(k, goreli)
            f(k, goreli, *arg)
            if anlik(k, goreli) == once:
                print(f"✕ {ad}: KOŞUCU HATASI — dosya değişmedi")
                sonuc.append(False)
                continue
            rc, cikti = kos(k)
            ok = rc != 0 and (f"✕ {iz} " in cikti or f"{iz} " in cikti.split("\n")[0])
            print(f"{'✓' if ok else '✕'} {ad}: rc={rc} iz={iz} {'yakalandı' if ok else 'KAÇTI'}")
            if not ok:
                print("   " + cikti.strip().replace("\n", "\n   "))
            sonuc.append(ok)
            shutil.rmtree(k)
        for i, (ad, f, goreli, *arg) in enumerate(KONTROL):
            k = kopya(Path(td) / f"k{i}")
            once = anlik(k, goreli)
            f(k, goreli, *arg)
            degisti = anlik(k, goreli) != once
            rc, cikti = kos(k)
            ok = degisti and rc == 0
            print(f"{'✓' if ok else '✕'} {ad}: rc={rc} {'yeşil kaldı' if ok else ('KOŞUCU HATASI' if not degisti else 'YANLIŞ ALARM')}")
            if not ok:
                print("   " + cikti.strip().replace("\n", "\n   "))
            sonuc.append(ok)
            shutil.rmtree(k)
    print(f"{'✅' if all(sonuc) else '🔴'} X405 STRINGS AYRIŞMA MUTASYON {sum(sonuc)}/{len(sonuc)}")
    return 0 if all(sonuc) else 1


if __name__ == "__main__":
    raise SystemExit(main())

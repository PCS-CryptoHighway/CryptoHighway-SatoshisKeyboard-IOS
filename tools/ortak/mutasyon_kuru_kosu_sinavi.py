"""MUTASYON KURU KOŞUSU SINAVI — araç bilerek kırılmış çapayı ve etkisiz mutantı görüyor mu.

⚠ Bu bir NÖBET DEĞİLDİR, bir SINAVDIR: keşif deseni (main çağrısının doğrudan çıkış olarak sarılması) kasten
  taşınmaz, yoksa `nobetler.sh` bunu nöbet sanar.

Geçici bir klasörde dört sahte mutasyon betiği + sahte nöbet + hedef dosya kurar ve aracın İÇ kipini (`--ic`) her
birinde koşar (dış kip deponun temiz ağacını ister; sınav depoya yazmaz):
  S1 SAĞLAM  — çapa tekil, mutant hedefi değiştirir      → Ç1 yok · Ç2 boş çağrı yok
  S2 KIRIK   — çapa artık kaynakta yok («ÇAPA 0 (1 olmalı)») → Ç1 isabeti
  S3 ETKİSİZ — çapa sayımı yapmadan replace; çapa yok, dosya aynen yazılır → Ç2 boş çağrı #1
  S4 ADI     — sağlam mutantın ADINDA «çapa yok edildi» geçer (durust_seri M6 biçimi) → Ç1 YOK
Koşum: python3 tools/ortak/mutasyon_kuru_kosu_sinavi.py
"""
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ARAC = Path(__file__).resolve().with_name("mutasyon_kuru_kosu.py")
sys.path.insert(0, str(ARAC.parent))
import mutasyon_kuru_kosu as K  # noqa: E402

NOBET = 'import sys\nsys.exit(0)\n'
BETIK = '''import subprocess, sys
from pathlib import Path
B = Path(__file__).parent
HEDEF, NOBET = B / "hedef.swift", B / "sahte_guard.py"
ESKI, YENI = {eski!r}, {yeni!r}
def kos():
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True).returncode
kos()  # kontrol
asil = HEDEF.read_text()
{govde}
raise SystemExit(0)
'''
SAYAN = '''if asil.count(ESKI) != 1:
    print(f"🔴 M1 bozuk mutant: ÇAPA {asil.count(ESKI)} (1 olmalı)")
else:
    try:
        HEDEF.write_text(asil.replace(ESKI, YENI, 1)); kos()
    finally:
        HEDEF.write_text(asil)'''
SAGLAM_ADLI = SAYAN.replace('else:', 'else:\n    print("✅ M6 çapa yok edildi (vakum) → çıkış 1")', 1)
SAYMAYAN = '''try:
    HEDEF.write_text(asil.replace(ESKI, YENI, 1)); kos()
finally:
    HEDEF.write_text(asil)'''


def koş(klasor: Path, ad: str, eski: str, govde: str) -> str:
    (klasor / ad).write_text(BETIK.format(eski=eski, yeni="let x = 2\n", govde=govde))
    return subprocess.run([sys.executable, str(ARAC), "--ic", str(klasor / ad)], capture_output=True, text=True, timeout=60).stdout


def main() -> int:
    hata = []
    with tempfile.TemporaryDirectory(prefix="kuru-sinav-") as t:
        k = Path(t)
        (k / "sahte_guard.py").write_text(NOBET)
        (k / "hedef.swift").write_text("let x = 1\n")
        s1 = koş(k, "s1_mutasyon.py", "let x = 1\n", SAYAN)
        s2 = koş(k, "s2_mutasyon.py", "let y = 1\n", SAYAN)
        s3 = koş(k, "s3_mutasyon.py", "let y = 1\n", SAYMAYAN)
        s4 = koş(k, "s4_mutasyon.py", "let x = 1\n", SAGLAM_ADLI)
        if (k / "hedef.swift").read_text() != "let x = 1\n":
            hata.append("hedef dosya geri alınmadı")
    bos = lambda c: re.search(r"«KURU-ÖZET çağrı=(\d+) boş=(\[.*?\])»", c)
    capa = lambda c: [l for l in c.splitlines() if K.CAPA.search(l) and "KURU-" not in l]
    if capa(s1) or not bos(s1) or bos(s1).group(2) != "[]" or bos(s1).group(1) != "2":
        hata.append(f"S1 sağlam betik temiz değil: {s1[-300:]!r}")
    if not capa(s2):
        hata.append(f"S2 kırık çapa Ç1'de görülmedi: {s2[-300:]!r}")
    if not bos(s3) or bos(s3).group(2) != "[1]":
        hata.append(f"S3 etkisiz mutant Ç2'de görülmedi: {s3[-300:]!r}")
    if "çapa yok edildi" not in s4 or capa(s4):
        hata.append(f"S4 adında «çapa» geçen sağlam mutant Ç1 sayıldı: {s4[-300:]!r}")
    if hata:
        print("🔴 KURU KOŞU SINAVI:\n  " + "\n  ".join(hata))
        return 1
    print("✅ KURU KOŞU SINAVI: S1 sağlam temiz · S2 kırık çapa Ç1 · S3 etkisiz mutant Ç2 · S4 adında «çapa» geçen sağlam mutant temiz · hedef geri alındı")
    return 0


_kod = main()
sys.exit(_kod)

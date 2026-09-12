#!/usr/bin/env python3
"""KAYDIRMA BAĞLAMI NÖBETİNİN MUTASYON SINAVI.

⚠ Bu dosya keşif imzasını TAŞIMAZ (kuyruğu parçalıdır) — mutasyon koşucusu
  kaynak ağacını değiştirir ve paralel süitte öteki nöbetlerin okuduğu
  dosyayı oyar.
"""
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/kaydirma_baglami_guard.py"


def sahne() -> Path:
    d = Path(tempfile.mkdtemp(prefix="kaydirma-"))
    (d / "tools/numbers").mkdir(parents=True)
    shutil.copy(NOBET, d / "tools/numbers" / NOBET.name)
    shutil.copytree(KOK / "CryptoHighway", d / "CryptoHighway")
    return d


def kos(d: Path):
    p = subprocess.run([sys.executable, str(d / "tools/numbers" / NOBET.name)],
                       cwd=str(d), capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def kaydiriciyi_sok(d: Path, dosya: str) -> None:
    """Bir hedeften kaydırma bağlamını çıkarır (kervanın yaşadığı kusur)."""
    p = d / "CryptoHighway" / dosya
    s = p.read_text(encoding="utf-8")
    p.write_text(s.replace("ScrollView {", "VStack {"), encoding="utf-8")


def yonlendiriciyi_bosalt(d: Path) -> None:
    p = d / "CryptoHighway/Routing/MainFlowRouter.swift"
    s = p.read_text(encoding="utf-8")
    p.write_text(s.replace("case .", "// case ."), encoding="utf-8")


def defter_olu_satir(d: Path) -> None:
    """Kendi kaydırıcısı olan bir hedefi deftere yazar — ölü satır kırmızıdır."""
    p = d / "tools/numbers" / NOBET.name
    # NOT: nöbetin KOPYASI düzenlenir, depodaki dosya değil.
    s = p.read_text(encoding="utf-8")
    p.write_text(s.replace('SABIT_YUZEYLER = {',
                           'SABIT_YUZEYLER = {\n    "HistoryView": "UYDURMA SATIR",', 1),
                 encoding="utf-8")


MUTASYONLAR = [
    ("M1 · kervandan kaydırıcı sökülür", "🔴",
     lambda d: kaydiriciyi_sok(d, "View/Main/Terminal/TerminalCaravanView.swift")),
    ("M2 · PnL'den kaydırıcı sökülür", "🔴",
     lambda d: kaydiriciyi_sok(d, "View/Main/Activity/PnlAnalysisView.swift")),
    ("M3 · Y2 vakum: yönlendirici boşaltılır", "🔴", yonlendiriciyi_bosalt),
    ("M4 · defterde ÖLÜ satır", "🔴", defter_olu_satir),
]


def main() -> int:
    print("═══ KAYDIRMA BAĞLAMI — MUTASYON SINAVI ═══")
    d = sahne()
    kod, cikti = kos(d)
    shutil.rmtree(d)
    print(f"M0 (mutasyonsuz)                      → çıkış {kod}  {cikti.splitlines()[-1][:80]}")
    if kod != 0:
        print("🔴 M0 YEŞİL DEĞİL — sınav anlamsız.")
        return 1

    gecen = 0
    for ad, beklenen, mut in MUTASYONLAR:
        d = sahne()
        mut(d)
        kod, cikti = kos(d)
        shutil.rmtree(d)
        gercek = "🔴" if kod != 0 else "🟢"
        tuttu = gercek == beklenen
        gecen += tuttu
        son = cikti.splitlines()[-1] if cikti else "(çıktı yok)"
        print(f"{'✓' if tuttu else '✗'} {ad:38s} bekleniyor {beklenen} · gerçek {gercek}  {son[:60]}")

    print(f"═══ {gecen}/{len(MUTASYONLAR)} ═══")
    return 0 if gecen == len(MUTASYONLAR) else 1


_kod = main()
sys.exit(_kod)

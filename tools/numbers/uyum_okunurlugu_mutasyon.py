#!/usr/bin/env python3
"""UYUM OKUNURLUĞU NÖBETİ — MUTASYON SINAVI (hüküm 21.237).

Her mutasyon KENDİ yasasını kırmalı; kontroller yeşil kalmalı.
⚠ Bu dosya bir nöbet DEĞİL: keşif desenini TAŞIMAZ.
  🔴 VE BU CÜMLE DE ONU YAZAMAZ: ilk hâli deseni alıntılıyordu ve
     `nobet_vakum_kapisi` bu dosyayı NÖBET sanıp 'kör' saydı.
     Kusuru ANLATAN yorum kusurun METNİNİ alıntılar ve aracı kandırır
     ([[feedback_yorum_kodu_taklit_eder]]). Desen: `sys.exit` + `main`
     çağrısının BİTİŞİK hâli; burada bilerek AYRI yazılıyor.
"""
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/uyum_okunurlugu_guard.py"
KARNE = KOK / "reports/uyum-okunurlugu/karne.txt"
YEDEK = KOK / "reports/uyum-okunurlugu"

ROZET = KOK / "CryptoHighway/NewComponents/Crypto/CoinValue.swift"
DIP = KOK / "CryptoHighway/Components/Common/TradingDisclaimerFooter.swift"
FILIGRAN = KOK / "CryptoHighway/NewComponents/Crypto/SimulatedChartWatermark.swift"


def kos(nobet=None):
    p = subprocess.run([sys.executable, str(nobet or NOBET)],
                       capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def u0_vakum():
    """Konusu olmayan ağaçta nöbet KIRMIZI yanmalı."""
    with tempfile.TemporaryDirectory() as td:
        s = Path(td)
        (s / "tools/numbers").mkdir(parents=True)
        (s / "CryptoHighway").mkdir(parents=True)
        shutil.copy2(NOBET, s / "tools/numbers" / NOBET.name)
        return kos(s / "tools/numbers" / NOBET.name)


SINAVLAR = [
    ("M1 rozet sönükleştirildi", "U1", ROZET,
     ".foregroundStyle(.colorTextDark.opacity(0.58))",
     ".foregroundStyle(.colorTextDark.opacity(0.45))", True),
    ("M2 dip uyarı sönükleştirildi", "U2", DIP,
     ".foregroundStyle(.colorTextDark.opacity(0.46))",
     ".foregroundStyle(.colorTextDark.opacity(0.28))", True),
    ("M3 filigranın KARAR yazısı silindi", "U3", FILIGRAN,
     "bir TAŞIYICI değil bir DOKU",
     "bir sey", True),
    ("M4 filigran α değişti, karar yazısı ESKİYİ anlatıyor", "U3", FILIGRAN,
     ".foregroundStyle(.colorTextDark.opacity(0.08))",
     ".foregroundStyle(.colorTextDark.opacity(0.33))", True),
    ("KONTROL-1 rozet DAHA GÜÇLÜ", "—", ROZET,
     ".foregroundStyle(.colorTextDark.opacity(0.58))",
     ".foregroundStyle(.colorTextDark.opacity(0.72))", False),
    ("KONTROL-2 zararsız yorum", "—", DIP,
     ".foregroundStyle(.colorTextDark.opacity(0.46))",
     "// zararsız\n                .foregroundStyle(.colorTextDark.opacity(0.46))", False),
]


def main() -> int:
    YEDEK.mkdir(parents=True, exist_ok=True)
    asil = {p: p.read_text(encoding="utf-8") for p in (ROZET, DIP, FILIGRAN)}
    for p, t in asil.items():
        (YEDEK / (p.name + ".orijinal")).write_text(t, encoding="utf-8")

    kod0, c0 = kos()
    satir = ["UYUM OKUNURLUĞU NÖBETİ — MUTASYON KARNESİ",
             f"nöbet: {NOBET.relative_to(KOK)}", "",
             f"M0 (dokunulmamış ağaç)  kod={kod0}  "
             f"{'YEŞİL' if kod0 == 0 else 'KIRMIZI'}",
             f"   {c0.splitlines()[0]}", ""]
    if kod0 != 0:
        satir.append("🔴 M0 KIRMIZI — sınav koşulamaz.")
        KARNE.write_text("\n".join(satir), encoding="utf-8")
        print("\n".join(satir))
        return 1

    gecen = 0
    try:
        for ad, yasa, dosya, eski, yeni, kirmizi_bekle in SINAVLAR:
            metin = asil[dosya]
            if metin.count(eski) != 1:
                satir.append(f"🔴 {ad}: çapa {metin.count(eski)} kez "
                             f"(1 olmalı) — SINAV GEÇERSİZ")
                continue
            dosya.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            kod, c = kos()
            oldu = (kod != 0) == kirmizi_bekle
            gecen += oldu
            satir.append(
                f"{'✅' if oldu else '🔴'} {ad}  [{yasa}]\n"
                f"   beklenen={'KIRMIZI' if kirmizi_bekle else 'YEŞİL'}  "
                f"gerçek={'KIRMIZI' if kod else 'YEŞİL'}\n"
                f"   {c.splitlines()[0] if c else '(çıktı yok)'}")
            dosya.write_text(metin, encoding="utf-8")
    finally:
        for p, t in asil.items():
            p.write_text(t, encoding="utf-8")

    kodv, cv = u0_vakum()
    vakum_ok = kodv != 0
    gecen += vakum_ok
    satir.append(
        f"{'✅' if vakum_ok else '🔴'} M5 KONUSUZ AĞAÇ  [U0]\n"
        f"   beklenen=KIRMIZI  gerçek={'KIRMIZI' if kodv else 'YEŞİL'}\n"
        f"   {cv.splitlines()[0] if cv else '(çıktı yok)'}")

    kod9, c9 = kos()
    satir += ["", f"GERİ YÜKLEME kod={kod9}  "
                  f"{'YEŞİL' if kod9 == 0 else '🔴 KIRMIZI'}",
              f"   {c9.splitlines()[0]}", "",
              f"SONUÇ  {gecen}/{len(SINAVLAR) + 1} geçti"]
    KARNE.write_text("\n".join(satir) + "\n", encoding="utf-8")
    print("\n".join(satir))
    return 0 if (gecen == len(SINAVLAR) + 1 and kod9 == 0) else 1


if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)

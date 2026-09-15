#!/usr/bin/env python3
"""KENAR KİMLİĞİ NÖBETİ — MUTASYON SINAVI (hüküm 21.231).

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
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/kenar_kimligi_guard.py"
KARNE = KOK / "reports/kenar-kimligi/karne.txt"

HEDEF = KOK / "CryptoHighway/View/Main/Terminal/CryptoView.swift"
YEDEK = KOK / "reports/kenar-kimligi/CryptoView.swift.orijinal"


def kos():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


MUTASYONLAR = [
    # (ad, yasa, eski, yeni, beklenen_kirmizi)
    ("M1 kimliği elden alıp kenarı markaya bırak", "K1",
     ".cardStyle(cornerRadius: normalize(8), accent: pnlColor)",
     ".cardStyle(cornerRadius: normalize(8))", True),
    ("M2 deseni aşan iç parantez (körlük)", "K0",
     ".cardStyle(cornerRadius: normalize(8), accent: pnlColor)",
     ".cardStyle(cornerRadius: normalize(max(8, 4)), accent: pnlColor)", True),
    ("KONTROL-1 nötr kap eklendi (kimlik yok)", "—",
     ".cardStyle(cornerRadius: normalize(8), accent: pnlColor)",
     ".cardStyle(cornerRadius: normalize(8), accent: pnlColor)\n        .padding(0)", False),
    ("KONTROL-2 kimlikli kap aksanını VERİYOR", "—",
     ".cardStyle(cornerRadius: normalize(8), accent: pnlColor)",
     ".cardStyle(\n            cornerRadius: normalize(8),\n            accent: pnlColor\n        )", False),
]


def main() -> int:
    KARNE.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(HEDEF, YEDEK)          # önce diske yedek
    orijinal = HEDEF.read_text(encoding="utf-8")

    kod0, ciktı0 = kos()
    satirlar = [f"KENAR KİMLİĞİ NÖBETİ — MUTASYON KARNESİ",
                f"nöbet: {NOBET.relative_to(KOK)}",
                f"hedef: {HEDEF.relative_to(KOK)}", "",
                f"M0 (dokunulmamış ağaç)   kod={kod0}  {'YEŞİL' if kod0 == 0 else 'KIRMIZI'}",
                f"   {ciktı0.splitlines()[0]}", ""]
    if kod0 != 0:
        satirlar.append("🔴 M0 KIRMIZI — sınav koşulamaz.")
        KARNE.write_text("\n".join(satirlar), encoding="utf-8")
        print("\n".join(satirlar))
        return 1

    gecen = 0
    try:
        for ad, yasa, eski, yeni, kirmizi_bekle in MUTASYONLAR:
            if orijinal.count(eski) != 1:
                satirlar.append(f"🔴 {ad}: çapa {orijinal.count(eski)} kez — sınav geçersiz")
                continue
            HEDEF.write_text(orijinal.replace(eski, yeni, 1), encoding="utf-8")
            kod, ciktı = kos()
            oldu = (kod != 0) == kirmizi_bekle
            gecen += oldu
            bas = ciktı.splitlines()[0] if ciktı else "(çıktı yok)"
            satirlar.append(
                f"{'✅' if oldu else '🔴'} {ad}  [{yasa}]\n"
                f"   beklenen={'KIRMIZI' if kirmizi_bekle else 'YEŞİL'}  "
                f"gerçek={'KIRMIZI' if kod else 'YEŞİL'}\n   {bas}")
    finally:
        HEDEF.write_text(orijinal, encoding="utf-8")

    kod9, ciktı9 = kos()
    satirlar += ["", f"GERİ YÜKLEME kod={kod9}  {'YEŞİL' if kod9 == 0 else '🔴 KIRMIZI'}",
                 f"   {ciktı9.splitlines()[0]}", "",
                 f"SONUÇ  {gecen}/{len(MUTASYONLAR)} geçti"]
    KARNE.write_text("\n".join(satirlar) + "\n", encoding="utf-8")
    print("\n".join(satirlar))
    return 0 if (gecen == len(MUTASYONLAR) and kod9 == 0) else 1


if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)

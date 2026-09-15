#!/usr/bin/env python3
"""YEŞİLİN KAPSAMI NÖBETİ — MUTASYON SINAVI (hüküm 21.240).

Her mutasyon KENDİ yasasını kırmalı; kontroller yeşil kalmalı.
⚠ Bu dosya bir nöbet DEĞİL: keşif desenini TAŞIMAZ.
  🔴 VE BU CÜMLE DE ONU YAZAMAZ: ilk hâli deseni alıntılıyordu ve
     `nobet_vakum_kapisi` bu dosyayı NÖBET sanıp 'kör' saydı.
     Kusuru ANLATAN yorum kusurun METNİNİ alıntılar ve aracı kandırır
     ([[feedback_yorum_kodu_taklit_eder]]). Desen: `sys.exit` + `main`
     çağrısının BİTİŞİK hâli; burada bilerek AYRI yazılıyor.
⚠ MANDAL DOSYASI YEDEKLENİR: nöbet düşüş gördüğünde tabanı KENDİ yazar;
  sınav onu geri koymazsa, sınavın kendisi kalıcı bir iz bırakırdı.
"""
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parent.parent
NOBET = KOK / "tools/yesil_kapsami_guard.py"
TABAN = KOK / "tools/yesil_kapsami_taban.txt"
KARNE = KOK / "reports/yesil-kapsami/karne.txt"
YEDEK = KOK / "reports/yesil-kapsami"

SAYILI = KOK / "tools/numbers/sayfa_kenari_guard.py"      # yeşilinde sayı VAR
SAYISIZ = KOK / "tools/numbers/cikis_onayi_guard.py"      # yeşilinde sayı YOK


def kos(nobet=None):
    p = subprocess.run([sys.executable, str(nobet or NOBET)],
                       capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def y0_vakum():
    """Nöbetsiz ağaçta KIRMIZI yanmalı."""
    with tempfile.TemporaryDirectory() as td:
        s = Path(td)
        (s / "tools").mkdir(parents=True)
        shutil.copy2(NOBET, s / "tools" / NOBET.name)
        return kos(s / "tools" / NOBET.name)


SINAVLAR = [
    ("M1 sayılı bir yeşil SAYISIZLAŞTIRILDI", "Y1", SAYILI,
     'print(f"✅ SAYFA KENARI HİZADA  ({hizada} sayfa {KANON}pt · "\n'
     '          f"{paysiz} kenardan kenara · {sayfa_sayisi} sayfa tarandı)")',
     'print("✅ SAYFA KENARI HİZADA")',
     True),
    ("KONTROL-1 zararsız yorum", "—", SAYILI,
     "def main() -> int:", "# zararsız\ndef main() -> int:", False),
    ("KONTROL-2 sayısız bir yeşil SAYI kazandı (mandal sıkılır)", "—", SAYISIZ,
     'print("✅ ÇIKIŞ ONAYI TEMİZ")',
     'print(f"✅ ÇIKIŞ ONAYI TEMİZ ({1} kapı)")', False),
]


def main() -> int:
    YEDEK.mkdir(parents=True, exist_ok=True)
    asil = {p: p.read_text(encoding="utf-8") for p in (SAYILI, SAYISIZ)}
    taban_asil = TABAN.read_text(encoding="utf-8") if TABAN.exists() else None
    for p, t in asil.items():
        (YEDEK / (p.name + ".orijinal")).write_text(t, encoding="utf-8")

    kod0, c0 = kos()
    satir = ["YEŞİLİN KAPSAMI NÖBETİ — MUTASYON KARNESİ",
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
            if taban_asil is not None:
                TABAN.write_text(taban_asil, encoding="utf-8")
    finally:
        for p, t in asil.items():
            p.write_text(t, encoding="utf-8")
        if taban_asil is not None:
            TABAN.write_text(taban_asil, encoding="utf-8")

    kodv, cv = y0_vakum()
    vakum_ok = kodv != 0
    gecen += vakum_ok
    satir.append(
        f"{'✅' if vakum_ok else '🔴'} M2 NÖBETSİZ AĞAÇ  [Y0]\n"
        f"   beklenen=KIRMIZI  gerçek={'KIRMIZI' if kodv else 'YEŞİL'}\n"
        f"   {cv.splitlines()[0] if cv else '(çıktı yok)'}")

    kod9, c9 = kos()
    satir += ["", f"GERİ YÜKLEME kod={kod9}  "
                  f"{'YEŞİL' if kod9 == 0 else '🔴 KIRMIZI'}",
              f"   {c9.splitlines()[0]}",
              f"   taban dosyası geri kondu: {TABAN.read_text(encoding='utf-8').strip().splitlines()[-1]}",
              "", f"SONUÇ  {gecen}/{len(SINAVLAR) + 1} geçti"]
    KARNE.write_text("\n".join(satir) + "\n", encoding="utf-8")
    print("\n".join(satir))
    return 0 if (gecen == len(SINAVLAR) + 1 and kod9 == 0) else 1


if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)

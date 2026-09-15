#!/usr/bin/env python3
"""SAYFA KENARI NÖBETİ — MUTASYON SINAVI (hüküm 21.233).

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
NOBET = KOK / "tools/numbers/sayfa_kenari_guard.py"
KARNE = KOK / "reports/sayfa-kenari/karne.txt"
YEDEK_DIZIN = KOK / "reports/sayfa-kenari"

# İki AYRI sayfa, iki AYRI sapma — kural tek dosyaya çivili olmasın
A = KOK / "CryptoHighway/View/Main/Identity/DojoHomeView.swift"
B = KOK / "CryptoHighway/View/Main/Game/CryptoEquipmentView.swift"

# 🔴 ÇAPA BENZERSİZ OLMAK ZORUNDA — İLK KOŞUDA DEĞİLDİ VE M2 YEŞİL KALDI.
#    `.padding(.horizontal, normalizeWidth(16))` bu iki dosyada 3-5 kez
#    geçiyor; `replace(..., 1)` DAHA İÇERİDEKİ bir satırı değiştirdi, nöbet
#    ise EN DIŞTAKİNE bakıyor. Yani mutasyon bir NO-OP'tu ve yeşil kalması
#    nöbetin değil SINAVIN kusuruydu ([[feedback_mutasyon_yesil_kalirsa]]).
#    Çare: çapa satırın KENDİ GİRİNTİSİNİ taşır ve benzersizliği DOĞRULANIR.
CAPA_A = ("//    içerik 4pt içeri kayıyordu.\n"
          "                .padding(.horizontal, normalizeWidth(16))")
CAPA_B = "\n                        .padding(.horizontal, normalizeWidth(16))"
YENI_A = ("//    içerik 4pt içeri kayıyordu.\n"
          "                .padding(.horizontal, normalizeWidth({n}))")
YENI_B = "\n                        .padding(.horizontal, normalizeWidth({n}))"


def kos(nobet=None):
    p = subprocess.run([sys.executable, str(nobet or NOBET)],
                       capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def s0_vakum():
    """Boş ağaçta nöbet KIRMIZI yanmalı — konusu yoksa 'temiz' demez."""
    with tempfile.TemporaryDirectory() as td:
        sahte = Path(td)
        (sahte / "tools/numbers").mkdir(parents=True)
        (sahte / "CryptoHighway/View/Main").mkdir(parents=True)
        shutil.copy2(NOBET, sahte / "tools/numbers" / NOBET.name)
        return kos(sahte / "tools/numbers" / NOBET.name)


def main() -> int:
    YEDEK_DIZIN.mkdir(parents=True, exist_ok=True)
    asil = {p: p.read_text(encoding="utf-8") for p in (A, B)}
    for p, t in asil.items():                       # önce DİSKE yedek
        (YEDEK_DIZIN / (p.name + ".orijinal")).write_text(t, encoding="utf-8")

    kod0, c0 = kos()
    satir = ["SAYFA KENARI NÖBETİ — MUTASYON KARNESİ",
             f"nöbet: {NOBET.relative_to(KOK)}", "",
             f"M0 (dokunulmamış ağaç)  kod={kod0}  "
             f"{'YEŞİL' if kod0 == 0 else 'KIRMIZI'}",
             f"   {c0.splitlines()[0]}", ""]
    if kod0 != 0:
        satir.append("🔴 M0 KIRMIZI — sınav koşulamaz.")
        KARNE.write_text("\n".join(satir), encoding="utf-8")
        print("\n".join(satir))
        return 1

    SINAVLAR = [
        ("M1 sayfa kenarı 16 → 20 (DojoHome)", "S1", A,
         CAPA_A, YENI_A.format(n=20), True),
        ("M2 sayfa kenarı 16 → 12 (Equipment)", "S1", B,
         CAPA_B, YENI_B.format(n=12), True),
        ("KONTROL-1 arkasında KUTU olan pay sayılmaz", "(c)", A,
         CAPA_A, CAPA_A + "\n                .background(Color.clear)", False),
        ("KONTROL-2 NEGATİF pay kenar değildir", "(b)", B,
         CAPA_B, "\n                        .padding(.horizontal, -normalizeWidth(20))",
         False),
    ]

    gecen = 0
    try:
        for ad, yasa, dosya, eski, yeni, kirmizi_bekle in SINAVLAR:
            metin = asil[dosya]
            if metin.count(eski) != 1:
                satir.append(f"🔴 {ad}: çapa {metin.count(eski)} kez geçiyor "
                             f"(1 olmalı) — SINAV GEÇERSİZ, mutasyon no-op olur")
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

    kodv, cv = s0_vakum()
    vakum_ok = kodv != 0
    gecen += vakum_ok
    satir.append(
        f"{'✅' if vakum_ok else '🔴'} M3 BOŞ AĞAÇ (konusu yok)  [S0]\n"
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

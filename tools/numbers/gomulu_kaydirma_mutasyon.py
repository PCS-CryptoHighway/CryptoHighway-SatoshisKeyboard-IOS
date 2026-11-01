#!/usr/bin/env python3
"""GÖMÜLÜ KAYDIRMA NÖBETİ — MUTASYON SINAVI (hüküm 21.241).

⚠ Bu dosya bir nöbet DEĞİL: keşif desenini TAŞIMAZ.
  Desen `sys.exit` + `main` çağrısının BİTİŞİK hâlidir; burada bilerek
  AYRI yazılıyor ([[feedback_yorum_kodu_taklit_eder]]).

🔴 M1 BU SINAVIN KALBİDİR: Reader'ın bulduğu kusurun TA KENDİSİNİ geri
   koyar. Nöbet onu yakalamıyorsa, nöbet o kusuru hiç görmemiş demektir.
"""
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/gomulu_kaydirma_guard.py"
KARNE = KOK / "reports/gomulu-kaydirma/karne.txt"
YEDEK = KOK / "reports/gomulu-kaydirma"

SIGNAL = KOK / "CryptoHighway/View/Main/Signal/Signal.swift"
ACTIVITY = KOK / "CryptoHighway/View/Main/Activity/ActivityView.swift"
PROFIL = KOK / "CryptoHighway/Components/Profile/ProfileItem.swift"
KARAVAN = KOK / "CryptoHighway/View/Main/Terminal/NewTerminalView.swift"


def kos(nobet=None):
    p = subprocess.run([sys.executable, str(nobet or NOBET)],
                       capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def g0_vakum():
    """Konusu olmayan ağaçta KIRMIZI yanmalı."""
    with tempfile.TemporaryDirectory() as td:
        s = Path(td)
        (s / "tools/numbers").mkdir(parents=True)
        (s / "CryptoHighway").mkdir(parents=True)
        shutil.copy2(NOBET, s / "tools/numbers" / NOBET.name)
        return kos(s / "tools/numbers" / NOBET.name)


SINAVLAR = [
    ("M1 KUSURUN KENDİSİ geri kondu (koşulsuz ScrollView)", "G1", SIGNAL,
     "        kaydirmaKabi {",
     "        ScrollView(showsIndicators: false) {", True),
    # 544-c: `gomulu: true` artık İKİ çağrıda (Signal + Karavan) — konusuz
    #   ağaç ancak ikisi birden sökülünce doğar.
    ("M2 gömülü çağrı SÖKÜLDÜ (yasa konusuz kalır)", "G0", (ACTIVITY, KARAVAN),
     ('Signal(pageName: "Activity", gomulu: true,', "TerminalCaravanView(gomulu: true)"),
     ('Signal(pageName: "Activity",', "TerminalCaravanView()"), True),
    # 🔴 G2'nin KENDİ KANITI: kapsam taramasında bulunan DÖRT nüshadan
    #    birini geri koyar. Bu kap `.sheet` içinde DEĞİL, `gomulu` ile
    #    koşullu DEĞİL ve DİKEY — yani tam G2'nin konusu.
    # ⚠ ÇAPA BÖLÜME ÖZGÜ OLMALI: ilk hâli dört bölümde de geçiyordu
    #    (dördü aynı desende) ve sınav KENDİ GEÇERSİZLİĞİNİ bildirdi.
    #    `storeItemsVM.userStoreItems` yalnız `tradeAskSection`da geçer.
    ("M4 Profil satırına iç DİKEY kap geri kondu", "G2", PROFIL,
     "                LazyVStack(spacing: normalizeHeight(8)) {\n"
     "                    ForEach(storeItemsVM.userStoreItems.prefix(3)) { item in",
     "                ScrollView(.vertical, showsIndicators: false) { EmptyView() }\n"
     "                LazyVStack(spacing: normalizeHeight(8)) {\n"
     "                    ForEach(storeItemsVM.userStoreItems.prefix(3)) { item in",
     True),
    ("KONTROL-1 zararsız yorum", "—", SIGNAL,
     "    private var govde: some View {",
     "    // zararsız\n    private var govde: some View {", False),
    ("KONTROL-2 gömülü dal KORUNUYOR (VStack yolu)", "—", SIGNAL,
     "            VStack { icerik() }          // kaydırma KAPSAYICININ",
     "            VStack(spacing: 0) { icerik() }   // kaydırma KAPSAYICININ",
     False),
]


def main() -> int:
    YEDEK.mkdir(parents=True, exist_ok=True)
    asil = {p: p.read_text(encoding="utf-8") for p in (SIGNAL, ACTIVITY, PROFIL, KARAVAN)}
    for p, t in asil.items():
        (YEDEK / (p.name + ".orijinal")).write_text(t, encoding="utf-8")

    kod0, c0 = kos()
    satir = ["GÖMÜLÜ KAYDIRMA NÖBETİ — MUTASYON KARNESİ",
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
            parcalar = (list(zip(dosya, eski, yeni)) if isinstance(dosya, tuple)
                        else [(dosya, eski, yeni)])
            gecersiz = [f"{d.name} {asil[d].count(e)} kez" for d, e, _ in parcalar if asil[d].count(e) != 1]
            if gecersiz:
                satir.append(f"🔴 {ad}: çapa {', '.join(gecersiz)} "
                             f"(1 olmalı) — SINAV GEÇERSİZ")
                continue
            for d, e, y in parcalar:
                d.write_text(asil[d].replace(e, y, 1), encoding="utf-8")
            kod, c = kos()
            oldu = (kod != 0) == kirmizi_bekle
            gecen += oldu
            satir.append(
                f"{'✅' if oldu else '🔴'} {ad}  [{yasa}]\n"
                f"   beklenen={'KIRMIZI' if kirmizi_bekle else 'YEŞİL'}  "
                f"gerçek={'KIRMIZI' if kod else 'YEŞİL'}\n"
                f"   {c.splitlines()[0] if c else '(çıktı yok)'}")
            for d, _, _ in parcalar:
                d.write_text(asil[d], encoding="utf-8")
    finally:
        for p, t in asil.items():
            p.write_text(t, encoding="utf-8")

    kodv, cv = g0_vakum()
    vakum_ok = kodv != 0
    gecen += vakum_ok
    satir.append(
        f"{'✅' if vakum_ok else '🔴'} M3 KONUSUZ AĞAÇ  [G0]\n"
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

#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — tus_grameri_guard.py

⚠ BU NÖBET ÜÇ KEZ YANLIŞ ÖLÇTÜ ve üçünde de yanlışlığı SESSİZDİ. O yüzden
sınavın bir kontrolü (K3) doğrudan şunu sorar: *"bir düzeltme yapıldığında
sayı GERÇEKTEN düşüyor mu?"* — bir aracın düzeltmeyi görmemesi, kusuru
görmemesiyle aynı körlüktür.
"""
import hashlib
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
NOBET = Path(__file__).with_name("tus_grameri_guard.py")
TABAN = Path(__file__).with_name("tus_grameri_taban.txt")

MERDIVEN = KAYNAK / "Extensions&Enums/RDLTus.swift"
TRADE = KAYNAK / "View/Main/Profile/ProfileSubViews/Trade.swift"
FOOT = KAYNAK / "Components/Footing/FootingSerit.swift"

MUTASYONLAR = [
    ("M1 çıplak buton eklendi", "T1", TRADE,
     "                Button(AppLocale.t(\"common.retry\")) {\n"
     "                    storeItemsVM.loadUserStoreItemsFirstPage(forceRefresh: true)\n"
     "                }",
     "                Button(\"SAHTE\") { }\n"
     "                Button(AppLocale.t(\"common.retry\")) {\n"
     "                    storeItemsVM.loadUserStoreItemsFirstPage(forceRefresh: true)\n"
     "                }"),

    ("M2 merdiven basamağı söküldü", "T2", MERDIVEN,
     "    case ucuncul", "    case ucunculSOKULDU"),

    # ⚠ İLK HÂLİ ZAYIFTI: `replace(..., 1)` yalnız BİR çağrı yerini
    #   değiştiriyordu, ikincisi ayakta kaldığı için merdiven "ölü" olmuyordu.
    #   Nöbet doğru davrandı; MUTASYON eksik soruyordu.
    #
    # 🔴 VE İKİNCİ KEZ ZAYIF DÜŞTÜ (2026-09-15 · hüküm 21.234) — SEBEBİ İYİ
    #   HABER: merdivenin benimseyen sayısı büyüdü (bu turda üç yeni çağrı
    #   yeri eklendi). "Merdiven ÇAĞRISIZ kaldı" senaryosu artık TEK DOSYALIK
    #   bir düzenlemeyle KURULAMIYOR — dosya tarafında ne söksen geriye
    #   yüzlerce çağrı kalıyor ve nöbet haklı olarak yeşil yanıyor.
    #   Bu yüzden M3 artık M5'in yaptığını yapar: yasanın TEPKİ YOLUNU nöbet
    #   tarafından sınar (sayaç hiçbir şey bulamazsa "ÇAĞRILMIYOR" demeli).
    #   ⚠ Sınırı yazılı: bu, kodun merdiveni terk etmesini DEĞİL, nöbetin
    #     terk edilmeyi GÖREBİLDİĞİNİ sınar.
    ("M3 merdiven ÇAĞRISIZ sayıldı (nöbet tarafı)", "T2", NOBET,
     'cagri += len(re.findall(r"\\.rdlTus\\(", suz(p.read_text(encoding="utf-8"))))',
     'cagri += len(re.findall(r"\\.rdlTusYOKOLDU\\(", suz(p.read_text(encoding="utf-8"))))'),

    ("M4 tarama daraltıldı", "V1", NOBET,
     'KAYNAK = KOK / "CryptoHighway"',
     'KAYNAK = KOK / "CryptoHighway/Components/Footing"'),

    ("M5 üslup deseni körleşti", "V2", NOBET,
     'if ".buttonStyle(" in g or ".rdlTus(" in g:',
     'if ".ZZZ_OLMAYAN(" in g:'),

    ("M6 kör nokta tavanı", "T3", NOBET,
     "KOR_TAVANI = 3", "KOR_TAVANI = 0"),
]


def sag(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()[:12] if p.exists() else "YOK"


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return r.returncode, (r.stdout + r.stderr).strip()


def sayi(cikti):
    for s in cikti.splitlines():
        if "çıplak metin" in s:
            for parca in s.split("·"):
                if "çıplak metin" in parca:
                    return int(parca.strip().split()[0])
    return None


def main() -> int:
    kasa = Path(tempfile.mkdtemp(prefix="tus-mutasyon-"))
    taban_yedek = TABAN.read_text(encoding="utf-8") if TABAN.exists() else None
    satir = []

    kod, cikti = kos()
    if kod != 0:
        print("🔴 M0 ZATEN KIRMIZI.\n" + cikti)
        return 1
    m0_sayi = sayi(cikti)
    satir.append(f"M0  temiz ağaç                       → 🟢 yeşil · çıplak {m0_sayi}")

    gecen = 0
    for ad, yasa, dosya, eski, yeni in MUTASYONLAR:
        yedek = kasa / (dosya.name + "." + ad.split()[0])
        shutil.copy2(dosya, yedek)
        once = sag(dosya)
        t = dosya.read_text(encoding="utf-8")
        if eski not in t:
            satir.append(f"{ad:36s} ⚠ ÇAPA ÇÜRÜDÜ ({yasa})")
            shutil.copy2(yedek, dosya)
            continue
        kac = -1 if yasa == "T2" and "merdiven ölü" in ad else 1
        dosya.write_text(t.replace(eski, yeni, kac), encoding="utf-8")
        if sag(dosya) == once:
            satir.append(f"{ad:36s} ⚠ DOSYA DEĞİŞMEDİ — koşucu hatası ({yasa})")
            shutil.copy2(yedek, dosya)
            continue
        kod, c = kos()
        shutil.copy2(yedek, dosya)
        if taban_yedek is not None:
            TABAN.write_text(taban_yedek, encoding="utf-8")
        if kod != 0:
            ilk = next((s for s in c.splitlines() if s.startswith("🔴")), "")
            satir.append(f"{ad:36s} → 🔴 {yasa}  {ilk[:52]}")
            gecen += 1
        else:
            satir.append(f"{ad:36s} → 🟢 YEŞİL KALDI — {yasa} KÖRlük!")

    # ── KONTROLLER ───────────────────────────────────────────────────────
    kod, _ = kos()
    satir.append(f"K1  geri yükleme                     → {'🟢 yeşil' if kod == 0 else '🔴 ağaç bozuk'}")

    yedek = kasa / "K2"
    shutil.copy2(MERDIVEN, yedek)
    MERDIVEN.write_text(MERDIVEN.read_text(encoding="utf-8") + "\n// zararsız yorum\n", encoding="utf-8")
    kod, _ = kos()
    shutil.copy2(yedek, MERDIVEN)
    satir.append(f"K2  zararsız yorum                   → {'🟢 yeşil (doğru)' if kod == 0 else '🔴 yanlış alarm'}")

    # 🔴 K3 — ARAÇ DÜZELTMEYİ GÖRÜYOR MU? (bu nöbetin kendi sicili)
    yedek = kasa / "K3"
    shutil.copy2(TRADE, yedek)
    t = TRADE.read_text(encoding="utf-8")
    t = t.replace("                .buttonStyle(ScaleButtonStyle())\n", "", 1)
    TRADE.write_text(t, encoding="utf-8")
    _, c = kos()
    dusuk = sayi(c)
    shutil.copy2(yedek, TRADE)
    if taban_yedek is not None:
        TABAN.write_text(taban_yedek, encoding="utf-8")
    iyi = dusuk is not None and m0_sayi is not None and dusuk == m0_sayi + 1
    satir.append(f"K3  bir üslup SÖKÜLDÜ, sayı arttı mı → "
                 f"{'🟢 ' + str(m0_sayi) + ' → ' + str(dusuk) + ' (araç görüyor)' if iyi else '🔴 SAYI KIMILDAMADI — araç kör'}")

    kod, son = kos()
    satir.append(f"K4  kapanış                          → {'🟢' if kod == 0 else '🔴'} {son.splitlines()[0] if son else ''}")

    print("═══ MUTASYON KARNESİ — tus_grameri_guard ═══\n")
    print("\n".join(satir))
    print(f"\n{gecen}/{len(MUTASYONLAR)} mutasyon kendi yasasını kırdı.")
    shutil.rmtree(kasa, ignore_errors=True)
    return 0 if gecen == len(MUTASYONLAR) and iyi else 1


_kod = main()
sys.exit(_kod)

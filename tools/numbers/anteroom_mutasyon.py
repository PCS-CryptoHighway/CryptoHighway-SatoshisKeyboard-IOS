#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""THE ANTEROOM nöbetinin MUTASYON SINAVI (2026-09-10).

Her mutasyon KENDİ yasasını kırar; iki KONTROL örneği yeşil KALMAK zorundadır.

⚠ YEDEK ÖNCE DİSKE: `finally` öldürülen süreçte KOŞMAZ. Yedekler mutasyondan
  ÖNCE `karne/anteroom/yedek/` altına yazılır ve her adım sonunda oradan geri
  yüklenir; süreç ortada ölse bile ağaç yedekten elle onarılabilir.
⚠ SONUÇ ARTIMLI YAZILIR: rapor her adımdan sonra diske eklenir, sonda değil.
  (Alet kendi kanıtını kirletmişti — 2026-09-09 dersi.)
"""
import json
import re
import shutil
import subprocess
import sys
from datetime import date
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/anteroom_icerik_guard.py"
ICERIK = KOK / "ContentPacks/anteroom/anteroom-icerik.json"
EN = KOK / "ContentPacks/anteroom/Anteroom.en.strings.pending"
TR = KOK / "ContentPacks/anteroom/Anteroom.tr.strings.pending"
SWIFT = KOK / "CryptoHighway/Components/LFAGame/Anteroom/AnteroomGate.swift"

KARNE = KOK / "karne/anteroom"
YEDEK = KARNE / "yedek"
RAPOR = KARNE / f"mutasyon-{date.today().isoformat()}.txt"

HEDEFLER = [NOBET, ICERIK, EN, TR, SWIFT]


def yedekle():
    YEDEK.mkdir(parents=True, exist_ok=True)
    for h in HEDEFLER:
        shutil.copy2(h, YEDEK / h.name)


def geri_yukle():
    for h in HEDEFLER:
        shutil.copy2(YEDEK / h.name, h)


def nobet_kos():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK))
    return p.returncode, p.stdout + p.stderr


def yaz(satir):
    with RAPOR.open("a", encoding="utf-8") as f:
        f.write(satir + "\n")
    print(satir)


# ── mutasyonlar ─────────────────────────────────────────────────────────────

def ma1():
    v = json.loads(ICERIK.read_text(encoding="utf-8"))
    v["kesikler"][0].pop("kanal", None)
    ICERIK.write_text(json.dumps(v, ensure_ascii=False, indent=2), encoding="utf-8")


def ma2():
    v = json.loads(ICERIK.read_text(encoding="utf-8"))
    v["kesikler"][0]["skora_etkisi"] = "+%10"
    ICERIK.write_text(json.dumps(v, ensure_ascii=False, indent=2), encoding="utf-8")


def ma3():
    v = json.loads(ICERIK.read_text(encoding="utf-8"))
    v["kesikler"][1]["token"] = "brandGold"   # edinim = acik
    ICERIK.write_text(json.dumps(v, ensure_ascii=False, indent=2), encoding="utf-8")


def ma4():
    v = json.loads(ICERIK.read_text(encoding="utf-8"))
    v["durus_slotlari"][0]["yuzey"] = "LFAGame.swift"   # durum = PARK-DEPOLAMA
    ICERIK.write_text(json.dumps(v, ensure_ascii=False, indent=2), encoding="utf-8")


def ma5():
    m = EN.read_text(encoding="utf-8").replace(
        '"anteroom.op.everyone" = "Everyone gets this one. It rotates at 00:00 UTC.";',
        '"anteroom.op.everyone" = "Last chance — only today. Hurry.";',
    )
    EN.write_text(m, encoding="utf-8")


def ma6():
    m = EN.read_text(encoding="utf-8").replace(
        '"anteroom.cut.header" = "THE CUT";',
        '"anteroom.cut.header" = "THE VOW";',
    )
    EN.write_text(m, encoding="utf-8")


def ma7():
    satirlar = [s for s in TR.read_text(encoding="utf-8").splitlines()
                if not s.startswith('"anteroom.cut.met"')]
    TR.write_text("\n".join(satirlar) + "\n", encoding="utf-8")


def ma8():
    """VAKUM SINAVI — dedektörü körleştir. Yeşil DÖNMEMELİ.

    🔴 (2026-10-02 · mutasyon süpürmesi) Çapa listenin İÇERİĞİNİ birebir
    arıyordu; nöbete `kisa_liste_suzgeci` bölümü eklenince `replace` sessizce
    hiçbir şey yapmadı ve sınav "vakum yeşil" diye ❌ verdi — mutasyon
    kurulmadan. Çapa artık satırın kendisidir (içerik değil) ve kurulamazsa
    sınav DURUR: kurulmamış mutasyon yeşil/kırmızı hükmü veremez.
    """
    t = NOBET.read_text(encoding="utf-8")
    m, n = re.subn(r"^KALEM_BOLUMLERI = \[[^\]]*\]$", "KALEM_BOLUMLERI = []", t, flags=re.M)
    if n != 1:
        raise RuntimeError(f"MA8 KURULAMADI — `KALEM_BOLUMLERI = [...]` satırı {n} kez geçiyor (1 gerekir)")
    NOBET.write_text(m, encoding="utf-8")


def mk1():
    """KONTROL — meşru metin düzeltmesi. Yeşil KALMALI."""
    v = json.loads(ICERIK.read_text(encoding="utf-8"))
    for op in v["gunun_operasyonu"]:
        if op["modifierId"] == "PRECISION":
            op["oda_satiri_EN"] = "One hundred chains, plain pay. The longest target on the board pays no more for its length. Endurance, not gear."
    ICERIK.write_text(json.dumps(v, ensure_ascii=False, indent=2), encoding="utf-8")


def mk2():
    """KONTROL — Swift YORUMUNA yasak jeton konur. Yeşil KALMALI.

    Yorum kodu TAKLİT eder: kusuru anlatan yorum kusurun metnini alıntılar.
    Nöbet önce yorumu ayıklıyor mu, bu örnek onu sınar.
    """
    m = SWIFT.read_text(encoding="utf-8")
    m = m.replace(
        "import Foundation",
        "// ⚠ Bu dosyada doğrudan withAnimation( KULLANILMAZ — RDLMotion kapısı zorunlu.\nimport Foundation",
    )
    SWIFT.write_text(m, encoding="utf-8")


ADIMLAR = [
    ("MA1", "kesikten `kanal` silinir", "Y1", ma1, "KIRMIZI"),
    ("MA2", "kesiğe skora_etkisi='+%10'", "Y5", ma2, "KIRMIZI"),
    ("MA3", "`acik` kaleme brandGold", "Y3", ma3, "KIRMIZI"),
    ("MA4", "park edilmiş duruşa yüzey", "Y4", ma4, "KIRMIZI"),
    ("MA5", "EN dizesine 'Last chance … Hurry'", "Y6", ma5, "KIRMIZI"),
    ("MA6", "EN'de kesik başlığı 'THE VOW'", "Y8", ma6, "KIRMIZI"),
    ("MA7", "TR'den bir anahtar silinir", "Y9", ma7, "KIRMIZI"),
    ("MA8", "dedektör körleştirilir (VAKUM)", "vakum", ma8, "KIRMIZI"),
    ("MK1", "meşru metin düzeltmesi", "—", mk1, "YESIL"),
    ("MK2", "Swift YORUMUNA withAnimation( ", "—", mk2, "YESIL"),
]


def main():
    KARNE.mkdir(parents=True, exist_ok=True)
    if RAPOR.exists():
        RAPOR.unlink()
    yedekle()
    yaz(f"THE ANTEROOM — mutasyon sınavı · {date.today().isoformat()}")
    yaz(f"yedek: {YEDEK.relative_to(KOK)}")   # depo-göreli: karne kişisel yol taşımaz
    yaz("=" * 74)

    kod, cikti = nobet_kos()
    yaz(f"M0  taban                                 → exit {kod}  {'🟢' if kod == 0 else '🔴'}")
    for s in cikti.strip().splitlines():
        yaz(f"      | {s}")
    if kod != 0:
        yaz("🔴 TABAN KIRMIZI — mutasyon sınavı ANLAMSIZ, durduruldu.")
        return 1

    basarisiz = 0
    for ad, aciklama, yasa, fn, beklenen in ADIMLAR:
        geri_yukle()
        fn()
        kod, cikti = nobet_kos()
        gercek = "YESIL" if kod == 0 else "KIRMIZI"
        tuttu = (gercek == beklenen)
        if not tuttu:
            basarisiz += 1
        isaret = "✅" if tuttu else "❌"
        yaz(f"{ad}  {aciklama:<42} beklenen={beklenen:<8} gerçek={gercek:<8} {isaret}")
        if yasa != "—":
            ilgili = [s for s in cikti.splitlines() if s.startswith("🔴") and yasa in s]
            for s in ilgili[:3]:
                yaz(f"      | {s}")
            if gercek == "KIRMIZI" and yasa not in cikti and yasa != "vakum":
                yaz(f"      | ⚠ KIRMIZI ama {yasa} DEĞİL — mutasyon YANLIŞ yasayı kırdı")
                basarisiz += 1
        elif gercek == "KIRMIZI":
            for s in cikti.splitlines():
                if s.startswith("🔴"):
                    yaz(f"      | {s}")

    geri_yukle()
    kod, _ = nobet_kos()
    yaz("=" * 74)
    yaz(f"GERİ YÜKLEME sonrası taban → exit {kod}  {'🟢' if kod == 0 else '🔴'}")
    yaz(f"SONUÇ: {len(ADIMLAR) - basarisiz}/{len(ADIMLAR)} adım beklendiği gibi.")
    return 0 if (basarisiz == 0 and kod == 0) else 1


# ═══ ⚠ GİRİŞ NOKTASI KASTEN KOŞUCU DESENİNDE DEĞİL ══════════════════════════
#
# 🔴 ÖLÇÜLDÜ (2026-09-10): `tools/nobetler.sh` nöbetleri DİSKTEN keşfediyor ve
# nöbet tanımı MEKANİK — çıkışı doğrudan `main()` dönüşüne bağlayan tek satırlık
# deseni taşıyan her `tools/**/*.py`. Bu dosya o deseni taşısaydı **her nöbet
# süpürmesinde
# otomatik koşardı** ve süpürme sırasında dört kaynak dosyayı MUTASYONA
# uğratırdı. Paralel koşuda (nobetler.sh 8 çekirdek) başka bir nöbet o
# mutasyonlu ağacı okur ve sebepsiz kırmızı yanardı — aletin kendi kanıtını
# kirletmesi, bu depoda 2026-09-09'da bir kez YAŞANMIŞ kusur sınıfı.
#
# Desen kırılınca dosya koşucunun `YARDIMCI` kovasına düşer: koşulmaz ama
# SAYILIR. Atlanan hiçbir şey sessiz kalmaz.
#
# Elle koşum:  python3 tools/numbers/anteroom_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)

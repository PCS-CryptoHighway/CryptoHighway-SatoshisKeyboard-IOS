#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""THE HUNT (AV DEFTERİ) nöbetinin MUTASYON SINAVI (2026-09-10).

Her mutasyon KENDİ yasasını kırar; üç KONTROL örneği yeşil KALMAK zorundadır.

⚠ YEDEK ÖNCE DİSKE: `finally` öldürülen süreçte KOŞMAZ. Yedekler mutasyondan
  ÖNCE `karne/av-defteri/yedek/` altına yazılır ve her adım sonunda oradan
  geri yüklenir; süreç ortada ölse bile ağaç yedekten elle onarılabilir.
⚠ SONUÇ ARTIMLI YAZILIR: rapor her adımdan sonra diske eklenir, sonda değil.
⚠ Nöbet her adımda çekirdeği DERLER (Y17) — bir adım ≈ 5-10 s.
"""
import json
import shutil
import subprocess
import sys
from datetime import date
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/av_defteri_icerik_guard.py"
ICERIK = KOK / "ContentPacks/av-defteri/av-defteri-icerik.json"
EN = KOK / "ContentPacks/av-defteri/TheHunt.en.strings.pending"
TR = KOK / "ContentPacks/av-defteri/TheHunt.tr.strings.pending"
SWIFT = KOK / "CryptoHighway/Components/LFAGame/AvDefteri/AvDefteriCekirdegi.swift"

KARNE = KOK / "karne/av-defteri"
YEDEK = KARNE / "yedek"
RAPOR = KARNE / f"mutasyon-{date.today().isoformat()}.txt"

HEDEFLER = [NOBET, ICERIK, EN, TR, SWIFT]


def yedekle():
    YEDEK.mkdir(parents=True, exist_ok=True)
    for h in HEDEFLER:
        # nöbetin yedeği `.orijinal` sonekli: keşif deseni taşıyan kopya nöbet sanılmasın
        shutil.copy2(h, YEDEK / (h.name + ".orijinal"))


def geri_yukle():
    for h in HEDEFLER:
        shutil.copy2(YEDEK / (h.name + ".orijinal"), h)


def nobet_kos():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK))
    return p.returncode, p.stdout + p.stderr


def yaz(satir):
    with RAPOR.open("a", encoding="utf-8") as f:
        f.write(satir + "\n")
    print(satir)


def json_oku():
    return json.loads(ICERIK.read_text(encoding="utf-8"))


def json_yaz(v):
    ICERIK.write_text(json.dumps(v, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def degistir(yol: Path, eski: str, yeni: str):
    m = yol.read_text(encoding="utf-8")
    if eski not in m:
        raise RuntimeError(f"mutasyon hedefi bulunamadı: {yol.name}: {eski[:60]}")
    yol.write_text(m.replace(eski, yeni, 1), encoding="utf-8")


# ── mutasyonlar ─────────────────────────────────────────────────────────────

def ma1():
    v = json_oku(); v["hedef_turleri"][0].pop("kanal", None); json_yaz(v)


def ma2():
    # 🔴 (2026-10-02) Sunucu A2: `acik` kazanım sınıfıdır ve brandGold GİYER — temel slot
    # artık meşru altın. Yasanın karşı yüzü: SATIN ALINAN altın giyer.
    v = json_oku(); s = v["slotlar"][0]
    if s.get("token") != "brandGold":
        raise RuntimeError(f"MA2 KURULAMADI — temel slot token '{s.get('token')}' (brandGold bekleniyordu)")
    s["edinim"] = "satin-alinan"; json_yaz(v)


def ma3():
    v = json_oku()
    paket = next(t for t in v["hedef_turleri"] if t.get("kanal") == "gercek-para")  # id 'paket' → 'nakit-paket' (2026-10-02)
    paket["ilerleme_cubugu"] = True                                             # gercek-para kanalına çubuk
    json_yaz(v)


def ma4():
    v = json_oku(); v["slotlar"][1]["fiyat_gold"] = 500; json_yaz(v)


def ma5():
    v = json_oku()
    if "dususOraniDegistirir" not in v["daraltma"]:        # alan adı SUNUCUDAN (eski: oran_degisir)
        raise RuntimeError("MA5 KURULAMADI — daraltma.dususOraniDegistirir yok")
    v["daraltma"]["dususOraniDegistirir"] = True; json_yaz(v)


def ma6():
    degistir(EN,
             '"hunt.distance.inRange.board" = "You are inside the item ranks. The daily board closes at 00:00 UTC.";',
             '"hunt.distance.inRange.board" = "Last chance — the board closes in 2 hours. Hurry.";')


def ma7():
    degistir(EN,
             '"hunt.notify.inRange.caravan" = "%@ is within reach — your P1X covers the cheapest listing.";',
             '"hunt.notify.inRange.caravan" = "%@ is within reach — buy Gold now to close the gap.";')


def ma8():
    satirlar = [s for s in TR.read_text(encoding="utf-8").splitlines() if not s.startswith('"hunt.compass.drop"')]
    TR.write_text("\n".join(satirlar) + "\n", encoding="utf-8")


def ma9():
    v = json_oku()
    # 'hedef-koyma' anı kalktı (2026-10-02): ölçülmemiş (PARK-OLCUM, bütçesi '0 sürekli'
    # demeyen) ilk an üretime alınır.
    an = next(a for a in v["hareket"]["anlar"]
              if a.get("durum") == "PARK-OLCUM" and "0 sürekli" not in str(a.get("kare_butcesi", "")))
    an["durum"] = "URETILDI"                                                    # ölçülmeden gönderilir
    json_yaz(v)


def ma10():
    v = json_oku()
    # `mesafe_dili` bölümü kalktı (2026-10-02): birim artık hedef türünün `dil` alanı.
    m = next(x for x in v["hedef_turleri"] if x["kanal"] == "omegatsu-zinciri")
    m["dil"] = "sessions"                                                       # kapalı küme dışı birim
    json_yaz(v)


def ma11():
    degistir(SWIFT, "static let seriSeviye2Gun = 316", "static let seriSeviye2Gun = 300")


def ma12():
    # `acilis` alanı kalktı (2026-10-02): açılış slotun kilit cümlesinde yazar.
    v = json_oku(); v["slotlar"][1]["kilit_EN"] += " Or purchase it now for 500 Gold."; json_yaz(v)


def ma13():
    degistir(SWIFT, "import Foundation\n", "import Foundation\nimport SwiftUI\n")


def ma14():
    degistir(EN, '"hunt.compass.header" = "COMPASS";', '"hunt.compass.header" = "PITY COUNTER";')


def ma15():
    # `bildirim` bölümü `menzil` oldu (2026-10-02).
    v = json_oku()
    if not str(v["menzil"].get("durum", "")).startswith("PARK-PROD"):
        raise RuntimeError("MA15 KURULAMADI — menzil PARK-PROD değil")
    v["menzil"]["yuzey"] = "LFAGame.swift"; json_yaz(v)                         # durum PARK-PROD iken yüzey


def ma16():
    # DAVRANIŞ mutasyonu: fiyat 0 geçerli sayılır → çalışan sınav düşer (regex bunu göremezdi)
    degistir(SWIFT, "guard let fiyat = enUcuzIlanP1x, fiyat > 0 else { return nil }",
             "guard let fiyat = enUcuzIlanP1x, fiyat >= 0 else { return nil }")


def ma17():
    """VAKUM SINAVI — dedektör körleştirilir. Yeşil DÖNMEMELİ."""
    degistir(NOBET,
             'KALEM_LISTELERI = ["mantralar", "hedef_turleri", "slotlar", "mesafe_dili"]\nKALEM_NESNELERI = ["hak", "daraltma", "antrenman_satiri", "bildirim"]',
             'KALEM_LISTELERI = []\nKALEM_NESNELERI = []')


def ma18():
    v = json_oku(); v["ux"]["hedef_alani_pt"] = 32; json_yaz(v)


def mk1():
    """KONTROL — meşru metin düzeltmesi (EN). Yeşil KALMALI."""
    degistir(EN, '"hunt.subtitle" = "One mark at a time.";', '"hunt.subtitle" = "One mark. Then the work.";')


def mk2():
    """KONTROL — Swift YORUMUNA yasak jetonlar konur. Yeşil KALMALI (yorum ayıklanır)."""
    degistir(SWIFT, "import Foundation",
             "// ⚠ Bu dosyada withAnimation( ve onTapGesture KULLANILMAZ — LFAStore gözlemi yok.\nimport Foundation")


def mk3():
    """KONTROL — `kopyalanmayanlar`a referans IP adı yazılır (ne ALMADIĞIMIZ). Yeşil KALMALI."""
    v = json_oku()
    v["kopyalanmayanlar"].append({"ne": "SUMMON banner rotasyonu", "niye": "gacha kılığı — alınmadı"})
    json_yaz(v)


ADIMLAR = [
    ("MA1", "hedef türünden `kanal` silinir", "Y1", ma1, "KIRMIZI"),
    ("MA2", "satın alınan slot brandGold giyer", "Y3", ma2, "KIRMIZI"),
    ("MA3", "pakete ilerleme çubuğu (gercek-para)", "Y3", ma3, "KIRMIZI"),
    ("MA4", "slota fiyat_gold=500 anahtarı", "Y4", ma4, "KIRMIZI"),
    ("MA5", "daraltma.dususOraniDegistirir=true", "Y5", ma5, "KIRMIZI"),
    ("MA6", "EN dizesine 'Last chance … Hurry'", "Y6", ma6, "KIRMIZI"),
    ("MA7", "bildirime 'buy Gold now'", "Y7", ma7, "KIRMIZI"),
    ("MA8", "TR'den bir anahtar silinir", "Y9", ma8, "KIRMIZI"),
    ("MA9", "ölçülmemiş .state anı URETILDI yapılır", "Y10", ma9, "KIRMIZI"),
    ("MA10", "zincir dili 'sessions' olur", "Y11", ma10, "KIRMIZI"),
    ("MA11", "çekirdek seriSeviye2Gun 316→300", "Y12", ma11, "KIRMIZI"),
    ("MA12", "slot açılışı satın almaya bağlanır", "Y13", ma12, "KIRMIZI"),
    ("MA13", "çekirdeğe import SwiftUI", "Y14", ma13, "KIRMIZI"),
    ("MA14", "EN başlığı 'PITY COUNTER'", "Y15", ma14, "KIRMIZI"),
    ("MA15", "PARK-PROD bildirime yüzey", "Y16", ma15, "KIRMIZI"),
    ("MA16", "fiyat 0 geçerli sayılır (DAVRANIŞ)", "Y17", ma16, "KIRMIZI"),
    ("MA17", "dedektör körleştirilir (VAKUM)", "vakum", ma17, "KIRMIZI"),
    ("MA18", "hedef alanı 32pt", "Y18", ma18, "KIRMIZI"),
    ("MK1", "meşru metin düzeltmesi", "—", mk1, "YESIL"),
    ("MK2", "Swift YORUMUNA yasak jeton", "—", mk2, "YESIL"),
    ("MK3", "kopyalanmayanlara IP adı", "—", mk3, "YESIL"),
]


def main():
    KARNE.mkdir(parents=True, exist_ok=True)
    if RAPOR.exists():
        RAPOR.unlink()
    yedekle()
    yaz(f"THE HUNT (AV DEFTERİ) — mutasyon sınavı · {date.today().isoformat()}")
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
        try:
            fn()
        except Exception as e:  # noqa: BLE001
            yaz(f"{ad}  {aciklama:<42} ❌ mutasyon UYGULANAMADI: {e}")
            basarisiz += 1
            continue
        kod, cikti = nobet_kos()
        gercek = "YESIL" if kod == 0 else "KIRMIZI"
        tuttu = (gercek == beklenen)
        if not tuttu:
            basarisiz += 1
        isaret = "✅" if tuttu else "❌"
        yaz(f"{ad}  {aciklama:<42} beklenen={beklenen:<8} gerçek={gercek:<8} {isaret}")
        if yasa not in ("—", "vakum"):
            ilgili = [s for s in cikti.splitlines() if s.startswith("🔴") and s.startswith(f"🔴 {yasa} ")]
            for s in ilgili[:3]:
                yaz(f"      | {s}")
            if gercek == "KIRMIZI" and not ilgili:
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
# `tools/nobetler.sh` nöbetleri DİSKTEN keşfeder; çıkışı doğrudan `main()`
# dönüşüne bağlayan tek satırlık deseni taşıyan her `tools/**/*.py` nöbet
# sayılır. Bu dosya kaynak ağacını DEĞİŞTİRİR — süite girseydi paralel koşuda
# öteki nöbetlerin okuduğu ağacı oyardı (2026-09-09/10 ısırışları). Desen
# kırık: dosya koşucunun YARDIMCI kovasına düşer, koşulmaz ama SAYILIR.
#
# Elle koşum:  python3 tools/numbers/av_defteri_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)

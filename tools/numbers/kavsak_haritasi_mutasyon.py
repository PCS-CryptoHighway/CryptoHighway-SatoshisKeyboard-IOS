#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""THE INTERCHANGE nöbetinin MUTASYON SINAVI (2026-09-10 · kavsak-haritasi).

Her mutasyon KENDİ yasasını kırar; iki KONTROL örneği yeşil KALMAK zorundadır.

⚠ YEDEK ÖNCE DİSKE: `finally` öldürülen süreçte KOŞMAZ. Yedekler mutasyondan
  ÖNCE `karne/kavsak-haritasi/yedek/` altına yazılır ve her adım sonunda
  oradan geri yüklenir; süreç ortada ölse bile ağaç yedekten elle onarılır.
⚠ SONUÇ ARTIMLI YAZILIR: rapor her adımdan sonra diske eklenir, sonda değil.
⚠ Yedek adı `.orijinal` sonekli ve `.`-dizin DEĞİL — nöbet koşucusu yedeği
  244. nöbet sanıp yanlış kökten koşturmasın (2026-09-10 dersi).
"""
import json
import shutil
import subprocess
import sys
from datetime import date
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/kavsak_haritasi_icerik_guard.py"
PAKET = KOK / "ContentPacks/kavsak-haritasi"
ICERIK = PAKET / "kavsak-haritasi-icerik.json"
EN = PAKET / "Interchange.en.strings.pending"
TR = PAKET / "Interchange.tr.strings.pending"
CORE = KOK / "CryptoHighway/Components/HighwayPass/Interchange/InterchangeCore.swift"
GISE = KOK / "CryptoHighway/View/Main/HighwayPassView.swift"   # tek dış çağıran (MA12)

KARNE = KOK / "karne/kavsak-haritasi"
YEDEK = KARNE / "yedek"
RAPOR = KARNE / f"mutasyon-{date.today().isoformat()}.txt"
KALICI = PAKET / f"mutasyon-karnesi-{date.today().isoformat()}.txt"

HEDEFLER = [NOBET, ICERIK, EN, TR, CORE, GISE]


def yedek_adi(h: Path) -> Path:
    return YEDEK / (h.name + ".orijinal")


def yedekle():
    YEDEK.mkdir(parents=True, exist_ok=True)
    for h in HEDEFLER:
        shutil.copy2(h, yedek_adi(h))


def geri_yukle():
    for h in HEDEFLER:
        shutil.copy2(yedek_adi(h), h)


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
    ICERIK.write_text(json.dumps(v, ensure_ascii=False, indent=2), encoding="utf-8")


def yol(v, tur):
    return next(y for y in v["yollar"] if y["odul_turu"] == tur)


# ── mutasyonlar ─────────────────────────────────────────────────────────────

def ma1():
    v = json_oku(); yol(v, "P1X").pop("kanal", None); json_yaz(v)


def ma2():
    v = json_oku(); yol(v, "RELIC")["guc_etkisi"] = "+5% APS"; json_yaz(v)


def ma3():
    v = json_oku(); v["mantralar"][0]["token"] = "brandGold"; json_yaz(v)   # edinim = acik


def ma4():
    v = json_oku(); v["atlas_bolumleri"][0]["durum"] = "PARK-OLCUM"; json_yaz(v)   # yuzey dolu kalır


def ma5():
    m = EN.read_text(encoding="utf-8").replace(
        '"interchange.rule.toll" = "This fork opens on your LFA record — not on Gold, not on the clock. Every run is an attempt. Attempts are free and do not run out.";',
        '"interchange.rule.toll" = "Last chance — the fork expires tonight. Hurry.";',
    )
    EN.write_text(m, encoding="utf-8")


def ma6():
    v = json_oku(); v["sinavlar"][0]["esik"] = 140; json_yaz(v)


def ma7():
    satirlar = [s for s in TR.read_text(encoding="utf-8").splitlines() if not s.startswith('"interchange.gate.met"')]
    TR.write_text("\n".join(satirlar) + "\n", encoding="utf-8")


def ma8():
    v = json_oku(); v["kavsak"]["adim"] = 4; json_yaz(v)


def ma9():
    m = EN.read_text(encoding="utf-8").replace(
        '"atlas.subtitle" = "One map. Where you stand, and what is next.";',
        '"atlas.subtitle" = "One map. The kata ladder opens in the arena.";',
    )
    EN.write_text(m, encoding="utf-8")


def ma10():
    """Çekirdeğe doğrudan animasyon girer → Y11."""
    m = CORE.read_text(encoding="utf-8").replace(
        "    public static func firstForkHxp(xpPerTier: Int) -> Int {\n        step * xpPerTier\n    }",
        "    public static func firstForkHxp(xpPerTier: Int) -> Int {\n        withAnimation(.easeInOut(duration: 0.3)) {}\n        return step * xpPerTier\n    }",
    )
    CORE.write_text(m, encoding="utf-8")


def ma11():
    """Çekirdek LFA'ya uzanır → Y5."""
    m = CORE.read_text(encoding="utf-8").replace(
        "import Foundation\n",
        "import Foundation\nimport SwiftUI\nlet kacak = LFAViewModel.self\n",
        1,
    )
    CORE.write_text(m, encoding="utf-8")


def degistir(yol_: Path, eski: str, yeni: str):
    m = yol_.read_text(encoding="utf-8")
    if m.count(eski) != 1:
        raise RuntimeError(f"KURULAMADI — çapa {m.count(eski)} kez geçiyor ({yol_.name}): {eski[:60]}")
    yol_.write_text(m.replace(eski, yeni), encoding="utf-8")


def ma12():
    """Mühür kalkmış, çağıran bağlanmaz → Y15.

    🔴 (2026-10-02 · mutasyon süpürmesi) 2026-09-11'de mühür DARALDI: çekirdek
    artık "MÜHÜRLÜ — KARAR ULAŞILAMAZ" yazar (nöbetin işareti değil) ve tek
    canlı üye `isInterchange(tier:)` `HighwayPassView`dan çağrılır. Eski
    mutasyon olmayan işareti siliyordu (no-op). Bugünkü "mühürsüz ama
    çağrılmıyor" hâli: tek çağıran kendi literaline döner.
    """
    if "MÜHÜRLÜ — ULAŞILAMAZ" in CORE.read_text(encoding="utf-8"):
        degistir(CORE, "MÜHÜRLÜ — ULAŞILAMAZ", "AÇIK")
    degistir(GISE, "let isInterchange = InterchangeCore.isInterchange(tier: tier)",
             "let isInterchange = tier % 5 == 0")


def ma13():
    """RELIC ROAD'un sezon iz cümlesi sunucuyla çelişir → Y16.

    🔴 (2026-10-02) Sunucu 2026-09-12'den beri `SEASON_TIER.izYazar` için
    `EARNED_SEASON` yazıyor; UNKNOWN dalı bu ağaçta artık kurulamaz. Y16'nın
    bugünkü yüzü: park cümlesi hâlâ UNKNOWN der → bayat.
    """
    v = json_oku()
    yol(v, "RELIC")["onkosul"] = "Sezon teslimatı izYazar UNKNOWN yazıyor — parça rozetsiz gelir."
    json_yaz(v)


def ma14():
    """Çekirdek adımı 4 olur → Y13 (ve probe düşer → Y17)."""
    m = CORE.read_text(encoding="utf-8").replace("public static let step = 5", "public static let step = 4")
    CORE.write_text(m, encoding="utf-8")


def ma15():
    """VAKUM SINAVI — dedektör körleştirilir. Yeşil DÖNMEMELİ."""
    m = NOBET.read_text(encoding="utf-8").replace(
        'KALEM_BOLUMLERI = ["mantralar", "sinavlar", "yollar", "atlas_bolumleri"]',
        'KALEM_BOLUMLERI = []',
    )
    NOBET.write_text(m, encoding="utf-8")


def mk1():
    """KONTROL — meşru metin düzeltmesi. Yeşil KALMALI."""
    m = EN.read_text(encoding="utf-8").replace(
        '"interchange.gate.where" = "Runs count in LFA. The clean record only — a flagged run writes nothing.";',
        '"interchange.gate.where" = "Runs count in LFA. Only the clean record counts — a flagged run writes nothing.";',
    )
    EN.write_text(m, encoding="utf-8")


def mk2():
    """KONTROL — Swift YORUMUNA yasak jetonlar konur. Yeşil KALMALI.

    Yorum kodu TAKLİT eder: kusuru anlatan yorum kusurun metnini alıntılar.
    Nöbet önce yorumu ayıklıyor mu, bu örnek onu sınar.
    """
    m = CORE.read_text(encoding="utf-8").replace(
        "import Foundation\n",
        "// ⚠ Bu dosyada withAnimation( ve LFAViewModel KULLANILMAZ — pushPurchase da.\nimport Foundation\n",
        1,
    )
    CORE.write_text(m, encoding="utf-8")


ADIMLAR = [
    ("MA1",  "P1X yolundan `kanal` silinir",                 "Y1",    ma1,  "KIRMIZI"),
    ("MA2",  "RELIC yoluna guc_etkisi='+5% APS'",            "Y6",    ma2,  "KIRMIZI"),
    ("MA3",  "`acik` mantraya brandGold",                    "Y3",    ma3,  "KIRMIZI"),
    ("MA4",  "PARK edilen bölüm yüzeyde kalır",              "Y4",    ma4,  "KIRMIZI"),
    ("MA5",  "EN kuralı 'Last chance … expires … Hurry'",    "Y8",    ma5,  "KIRMIZI"),
    ("MA6",  "sınav eşiği 140 yazılır",                      "Y12",   ma6,  "KIRMIZI"),
    ("MA7",  "TR'den bir anahtar silinir",                   "Y10",   ma7,  "KIRMIZI"),
    ("MA8",  "JSON adım 5→4",                                "Y13",   ma8,  "KIRMIZI"),
    ("MA9",  "EN atlas 'kata ladder … arena'",               "Y14",   ma9,  "KIRMIZI"),
    ("MA10", "çekirdeğe withAnimation(.easeInOut) girer",    "Y11",   ma10, "KIRMIZI"),
    ("MA11", "çekirdek SwiftUI + LFAViewModel'e uzanır",     "Y5",    ma11, "KIRMIZI"),
    ("MA12", "mühür kalkmış, çağıran bağlanmaz",            "Y15",   ma12, "KIRMIZI"),
    ("MA13", "RELIC iz cümlesi sunucudan bayat (UNKNOWN)", "Y16",   ma13, "KIRMIZI"),
    ("MA14", "çekirdek step 5→4",                            "Y13",   ma14, "KIRMIZI"),
    ("MA15", "dedektör körleştirilir (VAKUM)",               "vakum", ma15, "KIRMIZI"),
    ("MK1",  "meşru metin düzeltmesi",                       "—",     mk1,  "YESIL"),
    ("MK2",  "Swift YORUMUNA withAnimation( / LFAViewModel", "—",     mk2,  "YESIL"),
]


def main():
    KARNE.mkdir(parents=True, exist_ok=True)
    if RAPOR.exists():
        RAPOR.unlink()
    yedekle()
    yaz(f"THE INTERCHANGE — mutasyon sınavı · {date.today().isoformat()}")
    yaz(f"yedek: {YEDEK.relative_to(KOK)}")   # depo-göreli: karne kişisel yol taşımaz
    yaz("=" * 74)

    kod, cikti = nobet_kos()
    yaz(f"M0  taban                                          → exit {kod}  {'🟢' if kod == 0 else '🔴'}")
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
        yaz(f"{ad:<5} {aciklama:<46} beklenen={beklenen:<8} gerçek={gercek:<8} {isaret}")
        if yasa not in ("—", "vakum"):
            ilgili = [s for s in cikti.splitlines() if s.startswith("🔴") and s.startswith(f"🔴 {yasa} ")]
            for s in ilgili[:3]:
                yaz(f"      | {s[:160]}")
            if gercek == "KIRMIZI" and not ilgili:
                yaz(f"      | ⚠ KIRMIZI ama {yasa} DEĞİL — mutasyon YANLIŞ yasayı kırdı")
                basarisiz += 1
        elif yasa == "vakum":
            for s in cikti.splitlines():
                if "VAKUM" in s:
                    yaz(f"      | {s[:160]}")
        elif gercek == "KIRMIZI":
            for s in cikti.splitlines():
                if s.startswith("🔴"):
                    yaz(f"      | {s[:160]}")

    geri_yukle()
    kod, _ = nobet_kos()
    yaz("=" * 74)
    yaz(f"GERİ YÜKLEME sonrası taban → exit {kod}  {'🟢' if kod == 0 else '🔴'}")
    yaz(f"SONUÇ: {len(ADIMLAR) - basarisiz}/{len(ADIMLAR)} adım beklendiği gibi.")
    shutil.copy2(RAPOR, KALICI)
    yaz(f"kalıcı kopya: {KALICI.relative_to(KOK)}")   # depo-göreli: karne kişisel yol taşımaz
    return 0 if (basarisiz == 0 and kod == 0) else 1


# ═══ ⚠ GİRİŞ NOKTASI KASTEN KOŞUCU DESENİNDE DEĞİL ══════════════════════════
# `tools/nobetler.sh` nöbetleri, çıkışı doğrudan `main()` dönüşüne bağlayan
# tek satırlık deseniyle keşfeder — ve o deseni YORUMDA bile yazmak keşfi
# tetikler (ölçüldü 2026-09-11: bu blok deseni harfiyen alıntılıyordu, koşucu
# "MUTASYON KOŞUSU NÖBET SANILDI" dedi; yorum kodu taklit eder). Bu betik
# kaynak ağacını DEĞİŞTİRİR; paralel suitte öteki nöbetlerin okuduğu dosyayı
# oyar. Desen kırık: koşulmaz ama SAYILIR (YARDIMCI kovası).
# Elle koşum:  python3 tools/numbers/kavsak_haritasi_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)

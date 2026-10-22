#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""THE OUTBOUND (SEFER) iOS nöbetinin MUTASYON SINAVI (2026-09-10).

Her mutasyon KENDİ yasasını kırar; üç KONTROL örneği yeşil KALMAK zorundadır.

⚠ YEDEK ÖNCE DİSKE: `finally` öldürülen süreçte KOŞMAZ. Yedekler mutasyondan
  ÖNCE `karne/sefer/yedek/` altına yazılır; nöbet dosyası yalnız VAKUM
  adımında yerinde değişir ve her adım sonunda yedekten geri yüklenir.
⚠ AĞACA DOKUNMA İLKESİ: girdiler (JSON kopyası · ayna kopyası · Swift kökü
  kopyası · sonda) `karne/sefer/yedek/mut-*/` altına yazılır ve nöbete ÖRTÜ
  değişkenleriyle gösterilir. Sunucu deposuna ASLA yazılmaz. Örtü çalışmıyorsa
  mutasyon yeşil kalır ve karne "❌" der — bozuk örtü saklanmaz, görünür.
⚠ SONUÇ ARTIMLI YAZILIR: rapor her adımdan sonra diske eklenir, sonda değil.
⚠ `karne/*` git'te değil; karnenin kalıcı kopyası pakete de yazılır:
  ContentPacks/sefer/mutasyon-karnesi-<tarih>.txt
⚠ Yedek nöbet adı `.orijinal` sonekli: `tools/nobetler.sh` bir `…guard.py`
  yedeğini nöbet sanıp yanlış kökten koşturmuştu (2026-09-10 üçüncü ısırış).
"""
import json
import os
import re
import shutil
import subprocess
import sys
from datetime import date
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sefer_icerik_guard.py"
PAKET = KOK / "ContentPacks/sefer"
ICERIK = PAKET / "sefer-icerik.json"
EN = PAKET / "Sefer.en.strings.pending"
TR = PAKET / "Sefer.tr.strings.pending"
CEKIRDEK = KOK / "CryptoHighway/Components/LFAGame/Sefer/SeferCekirdegi.swift"

KARNE = KOK / "karne/sefer"
YEDEK = KARNE / "yedek"
RAPOR = KARNE / f"mutasyon-{date.today().isoformat()}.txt"
KALICI_KARNE = PAKET / f"mutasyon-karnesi-{date.today().isoformat()}.txt"

# (canlı yol, yedek adı) — nöbet yedeği `.orijinal` sonekli (keşif kemeri).
HEDEFLER = [(NOBET, "sefer_icerik_guard.py.orijinal"), (ICERIK, ICERIK.name), (EN, EN.name), (TR, TR.name), (CEKIRDEK, CEKIRDEK.name)]


def yedekle():
    if YEDEK.exists():
        shutil.rmtree(YEDEK)
    YEDEK.mkdir(parents=True)
    for h, ad in HEDEFLER:
        shutil.copy2(h, YEDEK / ad)


def geri_yukle():
    for h, ad in HEDEFLER:
        shutil.copy2(YEDEK / ad, h)


def nobet_kos(ortu=None):
    env = dict(os.environ)
    env.update(ortu or {})
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK), env=env)
    return p.returncode, p.stdout + p.stderr


def yaz(satir):
    with RAPOR.open("a", encoding="utf-8") as f:
        f.write(satir + "\n")
    print(satir)


# ── girdi kopyaları (ağaca DOKUNMAZ) ─────────────────────────────────────────

def json_kopyasi(ad, degistir):
    """JSON'un mutasyonlu KOPYASI. No-op mutasyon = hata."""
    orijinal = json.loads(ICERIK.read_text(encoding="utf-8"))
    yeni = json.loads(ICERIK.read_text(encoding="utf-8"))
    degistir(yeni)
    if yeni == orijinal:
        raise RuntimeError(f"{ad}: mutasyon JSON'u DEĞİŞTİRMEDİ — no-op mutasyon kanıt değildir")
    yol = YEDEK / f"mut-{ad}" / "sefer-icerik.json"
    yol.parent.mkdir(parents=True, exist_ok=True)
    yol.write_text(json.dumps(yeni, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return yol


def ayna_kopyasi(ad, en_degistir=None, tr_degistir=None):
    """İki bekleyen dosyanın kopyası; isteğe bağlı metin dönüşümü (no-op = hata)."""
    dizin = YEDEK / f"mut-{ad}" / "ayna"
    if dizin.exists():
        shutil.rmtree(dizin)
    dizin.mkdir(parents=True)
    for h in (EN, TR):
        shutil.copy2(h, dizin / h.name)
    for h, degistir in ((dizin / EN.name, en_degistir), (dizin / TR.name, tr_degistir)):
        if degistir is None:
            continue
        eski = h.read_text(encoding="utf-8")
        yeni = degistir(eski)
        if yeni == eski:
            raise RuntimeError(f"{ad}: ayna mutasyonu DEĞİŞTİRMEDİ — no-op mutasyon kanıt değildir")
        h.write_text(yeni, encoding="utf-8")
    return dizin


def swift_koku(ad, cekirdek_degistir=None, sonda=None):
    """Swift kökü kopyası: çekirdek (isteğe bağlı mutasyonlu) + isteğe bağlı klasör DIŞI sonda.
    Kurum dosyaları (RDLMotion · UnvanMuhru · host'lar) nöbetçe DAİMA gerçek ağaçtan okunur."""
    kok = YEDEK / f"mut-{ad}" / "swift"
    if kok.exists():
        shutil.rmtree(kok)
    sefer = kok / "Components/LFAGame/Sefer"
    sefer.mkdir(parents=True)
    govde = CEKIRDEK.read_text(encoding="utf-8")
    if cekirdek_degistir is not None:
        yeni = cekirdek_degistir(govde)
        if yeni == govde:
            raise RuntimeError(f"{ad}: çekirdek mutasyonu DEĞİŞTİRMEDİ — no-op mutasyon kanıt değildir")
        govde = yeni
    (sefer / CEKIRDEK.name).write_text(govde, encoding="utf-8")
    if sonda is not None:
        (kok / "Probe").mkdir(parents=True)
        (kok / "Probe" / "SeferProbe.swift").write_text(sonda, encoding="utf-8")
    return kok


# ── mutasyonlar (her biri ÖRTÜ sözlüğü döndürür) ─────────────────────────────

def ma1():
    """Y1 — yollar[0] kanalsız kalır."""
    def d(v):
        del v["yollar"][0]["kanal"]
    return {"SEFER_ICERIK": str(json_kopyasi("ma1", d))}


def ma1b():
    """Y1 — yollar[0] karanlık kanala (SEASON, bayrak arkası) yaslanır."""
    def d(v):
        v["yollar"][0]["kanal"] = "SEASON"
    return {"SEFER_ICERIK": str(json_kopyasi("ma1b", d))}


def ma2():
    """Y2 — sunucu kökü yok edilir: kanal kanıtı ve ayna kaynağı OKUNAMAZ, yeşil OLAMAZ."""
    return {"SEFER_SUNUCU": str(YEDEK / "mut-ma2" / "yok-sunucu")}


def ma3():
    """Y3 — yalnız ayna: EN lore yeniden yazılır (sunucu ve JSON aynı kalır)."""
    return {"SEFER_BEKLEYEN_DIZIN": str(ayna_kopyasi(
        "ma3",
        en_degistir=lambda t: t.replace(
            '"sefer.road.YAKIN_YOL.lore" = "Four hours without it. Long enough to feel the hand go light.";',
            '"sefer.road.YAKIN_YOL.lore" = "Four hours without it. Just enough to notice the hand is lighter.";',
        ),
    ))}


def ma3c():
    """Y3 · SERVER_ONCE (Blok 336) — TR sefer.empty aynası kök metnine (kıvrık ’) döner."""
    return {"SEFER_BEKLEYEN_DIZIN": str(ayna_kopyasi(
        "ma3c",
        tr_degistir=lambda t: t.replace("alır: LFA'da düşen", "alır: LFA’da düşen"),
    ))}


def ma3d():
    """Y3 — sunucu kökü `sefer.empty`yi değiştirir, iOS aynası yazılmaz → «ayna sunucudan SAPMIŞ».

    Blok 390 (bakım): eski hâl SERVER_ONCE istisnasını (Blok 336) `Server-seed-318` kardeş
    klasörüyle sınıyordu; istisna 1022-I'den beri boş, kardeş klasör Çöp'te. Çapa yeni
    gerçeğe taşındı: ana sunucu kökünün (tek kapı `sunucu_kok`) `node_modules`/`.git`
    dışındaki üst öğeleri APFS klonuyla (`cp -c`, yer kaplamaz) kopyalanır, kopyada
    `sefer.empty` kıvrık ’'ye döner. Ana kök okunur, yazılmaz."""
    sys.path.insert(0, str(KOK / "tools" / "ortak"))
    from sunucu_kok import ortak_kok
    kaynak = ortak_kok("ev")
    if not (kaynak / "src/features/sefer/sefer.icerik.ts").is_file():
        raise RuntimeError(f"sunucu kökü ({kaynak.name}) sefer.icerik.ts taşımıyor — mutasyon kurulamadı")
    kok = YEDEK / "mut-ma3d" / "sunucu"
    if kok.exists():
        shutil.rmtree(kok)
    kok.mkdir(parents=True)
    for oge in kaynak.iterdir():
        if oge.name in ("node_modules", ".git"):
            continue
        subprocess.run(["cp", "-c", "-R", str(oge), str(kok / oge.name)], check=True)
    ts = kok / "src/features/sefer/sefer.icerik.ts"
    eski = "alır: LFA'da düşen ya da"
    metin = ts.read_text(encoding="utf-8")
    if metin.count(eski) != 1:
        raise RuntimeError(f"sefer.empty çapası sunucu kökünde {metin.count(eski)} kez — mutasyon bayat")
    ts.write_text(metin.replace(eski, "alır: LFA’da düşen ya da"), encoding="utf-8")
    return {"SEFER_SUNUCU": str(kok)}


def ma3b():
    """Y3 — JSON'un sunucu hakkındaki iddiası şişirilir: '39 test' → '41 test' (iddia ≡ kanıt)."""
    def d(v):
        v["tek_kaynak"]["sunucu_nobet"] = v["tek_kaynak"]["sunucu_nobet"].replace("39 test", "41 test")
    return {"SEFER_ICERIK": str(json_kopyasi("ma3b", d))}


def ma4():
    """Y4 — KALIBRASYON_3 (edinim=kazanilan, merdivenin tepesi) brandCyan olur: kazanılan altını kaybeder."""
    def d(v):
        v["kalibrasyon"][3]["token"] = "brandCyan"
    return {"SEFER_ICERIK": str(json_kopyasi("ma4", d))}


def ma4b():
    """Y4 — gorsel_dil.mekanik_hex altına (FFD700) kayar: kart aksanı kanıt rozetiyle aynı dili konuşur."""
    def d(v):
        v["gorsel_dil"]["mekanik_hex"] = "FFD700"
    return {"SEFER_ICERIK": str(json_kopyasi("ma4b", d))}


def ma5():
    """Y5 — PARK'ken `yuzey` atanır: ölü varış.

    🔴 (2026-10-02 · mutasyon süpürmesi) Sefer 2026-09-12'de CANLI'ya indi;
    yüzey artık MEŞRU dolu. Eski mutasyon yalnız `yuzey` atıyordu → canlı
    sistemde ihlal yok. Aynı yasa bugün: yüzey dururken durum PARK'a döner.
    """
    def d(v):
        if not v.get("yuzey"):
            raise RuntimeError("ma5 KURULAMADI — `yuzey` boş (canlı sistem bekleniyordu)")
        v["durum"] = "PARK-OLCUM"
    return {"SEFER_ICERIK": str(json_kopyasi("ma5", d))}


def ma5b():
    """Y5 — CANLI ama çekirdeği klasör dışından kimse çağırmıyor: ölü kapı mühürsüz.

    🔴 (2026-10-02) PARK'ken "dışarıdan çağrı kaçak" yüzüydü; sistem CANLI
    olunca dış çağrı MEŞRU. Yasanın canlı yüzü: Swift kökünde yalnız çekirdek
    var, hiçbir dış çağıran yok.
    """
    return {"SEFER_SWIFT_KOK": str(swift_koku("ma5b"))}


def ma6():
    """Y6 — lfa_etkisi.combo = '+%5': sefer LFA'nın İÇİNE dokunur."""
    def d(v):
        v["lfa_etkisi"]["combo"] = "+%5"
    return {"SEFER_ICERIK": str(json_kopyasi("ma6", d))}


def ma7():
    """Y7 — JSON + ayna BİRLİKTE: boş durum CTA'ya 'HURRY' girer (ayna kaynağa sadık; yalnız sözlük kırılır)."""
    def d(v):
        m = next(x for x in v["yuzey_metinleri_ios"] if x["id"] == "sefer.empty.cta")
        m["EN"] = "HURRY — ENTER LFA"
    return {
        "SEFER_ICERIK": str(json_kopyasi("ma7", d)),
        "SEFER_BEKLEYEN_DIZIN": str(ayna_kopyasi(
            "ma7",
            en_degistir=lambda t: t.replace('"sefer.empty.cta" = "ENTER LFA";', '"sefer.empty.cta" = "HURRY — ENTER LFA";'),
        )),
    }


def ma8():
    """Y8 (+Y4) — çekirdek kopyası: kapı HER izi geçirir. Regex 'hasPrefix var mı' bunu yakalayamazdı; çalışan sınav yakalar."""
    return {"SEFER_SWIFT_KOK": str(swift_koku("ma8", cekirdek_degistir=lambda t: t.replace(
        'return iz.hasPrefix("EARNED_")', "return true",
    )))}


def ma9():
    """Y9 — TR'den bir anahtar silinir."""
    return {"SEFER_BEKLEYEN_DIZIN": str(ayna_kopyasi(
        "ma9",
        tr_degistir=lambda t: "\n".join(s for s in t.splitlines() if '"sefer.slot.2.opens"' not in s) + "\n",
    ))}


def ma10():
    """Y10 — hareket anı doğrudan withAnimation(.easeInOut(duration: 0.3)) taşır: Reduce Motion kapısını atlar."""
    def d(v):
        v["hareket"]["anlar"][1]["token"] = "withAnimation(.easeInOut(duration: 0.3))"
    return {"SEFER_ICERIK": str(json_kopyasi("ma10", d))}


def ma10b():
    """Y10 — ölçülmemiş RDLMotion geçişi URETILDI yapılır: ölçülmeden maliyet eklenir."""
    def d(v):
        an = v["hareket"]["anlar"][1]
        assert an["token"].startswith("RDLMotion.") and an["durum"] == "PARK-OLCUM"
        an["durum"] = "URETILDI"
    return {"SEFER_ICERIK": str(json_kopyasi("ma10b", d))}


def ma11():
    """Y11 — ilk dokunuş hedefi 32pt'ye iner."""
    def d(v):
        v["ux"]["dokunus_hedefleri"][0]["min_pt"] = 32
    return {"SEFER_ICERIK": str(json_kopyasi("ma11", d))}


def ma12():
    """Y12 — bir kopyalanmayanın gerekçesi silinir: gerekçesiz üretim."""
    def d(v):
        v["kopyalanmayanlar"][0]["gerekce"] = ""
    return {"SEFER_ICERIK": str(json_kopyasi("ma12", d))}


def ma13():
    """Y13 — tavan örneğinin toplamı 1 P1X şişirilir: sayı formülden değil elden."""
    def d(v):
        v["kazanim_egrisi"]["getiri_ornekleri"][3]["toplamP1x"] += 1
    return {"SEFER_ICERIK": str(json_kopyasi("ma13", d))}


def ma14():
    """VAKUM — nöbetin dize deseni körleştirilir: 0 anahtar okunur. Yeşil DÖNMEMELİ."""
    m = NOBET.read_text(encoding="utf-8")
    yeni = m.replace("r'^\\s*(?:/\\*\\s*(?P<muhur>", "r'(?!x)x^\\s*(?:/\\*\\s*(?P<muhur>", 1)
    if yeni == m:
        raise RuntimeError("ma14: desen bulunamadı — körleştirme uygulanmadı")
    NOBET.write_text(yeni, encoding="utf-8")
    return {}


def mk1():
    """KONTROL — EN aynasına yorum satırı + iki satırın yeri değişir. Yeşil KALMALI."""
    def d(t):
        s = t.splitlines()
        i = next(k for k, x in enumerate(s) if x.startswith('"sefer.send"'))
        j = next(k for k, x in enumerate(s) if x.startswith('"sefer.cost.header"'))
        s[i], s[j] = s[j], s[i]
        s.insert(i, "/* ⚠ meşru düzenleme: yorum eklendi, sıra değişti — nöbet buna kör kalmalı */")
        return "\n".join(s) + "\n"
    return {"SEFER_BEKLEYEN_DIZIN": str(ayna_kopyasi("mk1", en_degistir=d))}


def mk2():
    """KONTROL — klasör dışı sondada withAnimation( YORUMDA geçer. Yeşil KALMALI.

    (2026-10-02) Sefer CANLI: kopya kökte çekirdeğin bir dış çağıranı OLMAK
    zorunda (yoksa Y5 "ölü kapı" der — MA5b). Sonda kapıyı bir kez çağırır;
    sınanan şey yine yorumdaki withAnimation('ın kod sayılmamasıdır.
    """
    return {"SEFER_SWIFT_KOK": str(swift_koku("mk2", sonda=(
        "import SwiftUI\n"
        "// ⚠ Bu dosyada doğrudan withAnimation( KULLANILMAZ — RDLMotion.akici kapısı zorunlu.\n"
        "struct SeferProbeView: View {\n"
        "    @State private var shown = false\n"
        "    var body: some View {\n"
        "        Text(SeferGonderimKapisi.uygunMu(acquisition: \"EARNED_DROP\") ? \"probe\" : \"-\")\n"
        "            .onAppear { RDLMotion.akici(RDLMotion.reveal) { shown = true } }\n"
        "    }\n"
        "}\n"
    )))}


def mk3():
    """KONTROL — JSON'a `_not` alanı eklenir, anahtar sırası alfabetik olur. Yeşil KALMALI."""
    orijinal = json.loads(ICERIK.read_text(encoding="utf-8"))
    orijinal["_not"] = "meşru düzenleme: not alanı ve anahtar sırası — nöbet buna kör kalmalı"
    yol = YEDEK / "mut-mk3" / "sefer-icerik.json"
    yol.parent.mkdir(parents=True, exist_ok=True)
    yol.write_text(json.dumps(orijinal, ensure_ascii=False, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    return {"SEFER_ICERIK": str(yol)}


ADIMLAR = [
    ("MA1", "yollar[0] kanalsız kalır", "Y1", ma1, "KIRMIZI"),
    ("MA1b", "yollar[0] karanlık kanala (SEASON) yaslanır", "Y1", ma1b, "KIRMIZI"),
    ("MA2", "sunucu kökü yok edilir", "Y2", ma2, "KIRMIZI"),
    ("MA3", "yalnız ayna: EN lore yeniden yazılır", "Y3", ma3, "KIRMIZI"),
    ("MA3b", "JSON iddiası '39 test' → '41 test'", "Y3", ma3b, "KIRMIZI"),
    ("MA3c", "TR sefer.empty aynası kıvrık ’'ye döner", "Y3", ma3c, "KIRMIZI"),
    ("MA3d", "sunucu kökü sefer.empty'yi değiştirir, ayna yazılmaz (SAPMIŞ)", "Y3", ma3d, "KIRMIZI"),
    ("MA4", "KALIBRASYON_3 (kazanılan) brandCyan olur", "Y4", ma4, "KIRMIZI"),
    ("MA4b", "gorsel_dil.mekanik_hex altına (FFD700) kayar", "Y4", ma4b, "KIRMIZI"),
    ("MA5", "yüzey dururken durum PARK'a döner", "Y5", ma5, "KIRMIZI"),
    ("MA5b", "CANLI çekirdeği dışarıdan kimse çağırmaz", "Y5", ma5b, "KIRMIZI"),
    ("MA6", "lfa_etkisi.combo = '+%5'", "Y6", ma6, "KIRMIZI"),
    ("MA7", "JSON+ayna: boş durum CTA'ya 'HURRY'", "Y7", ma7, "KIRMIZI"),
    ("MA8", "çekirdek kopyası: kapı her izi geçirir", "Y8", ma8, "KIRMIZI"),
    ("MA9", "TR'den bir anahtar silinir", "Y9", ma9, "KIRMIZI"),
    ("MA10", "hareket anı doğrudan withAnimation(.easeInOut)", "Y10", ma10, "KIRMIZI"),
    ("MA10b", "ölçülmemiş RDLMotion geçişi URETILDI", "Y10", ma10b, "KIRMIZI"),
    ("MA11", "dokunuş hedefi 32pt", "Y11", ma11, "KIRMIZI"),
    ("MA12", "kopyalanmayanın gerekçesi silinir", "Y12", ma12, "KIRMIZI"),
    ("MA13", "tavan örneğinin toplamı 1 P1X şişirilir", "Y13", ma13, "KIRMIZI"),
    ("MA14", "dize deseni körleştirilir (VAKUM)", "vakum", ma14, "KIRMIZI"),
    ("MK1", "EN aynasına yorum + sıra değişimi", "—", mk1, "YESIL"),
    ("MK2", "klasör dışı sondada YORUMDA withAnimation(", "—", mk2, "YESIL"),
    ("MK3", "JSON'a `_not` alanı + alfabetik sıra", "—", mk3, "YESIL"),
]


def kirilan_yasalar(cikti):
    return sorted(set(re.findall(r"^🔴 (Y\d+|VAKUM)", cikti, re.M)), key=lambda y: (len(y), y))


def main():
    KARNE.mkdir(parents=True, exist_ok=True)
    if RAPOR.exists():
        RAPOR.unlink()
    yedekle()
    yaz(f"THE OUTBOUND (SEFER) iOS nöbeti — mutasyon sınavı · {date.today().isoformat()}")
    yaz(f"yedek: {YEDEK.relative_to(KOK)}")   # depo-göreli: karne kişisel yol taşımaz
    yaz("sunucu deposu: OKUNUR, YAZILMAZ (ma2 yalnız kökü yok sayar)")
    yaz("=" * 74)

    kod, cikti = nobet_kos()
    yaz(f"M0   taban                                          → exit {kod}  {'🟢' if kod == 0 else '🔴'}")
    for s in cikti.strip().splitlines():
        yaz(f"      | {s}")
    if kod != 0:
        yaz("🔴 TABAN KIRMIZI — mutasyon sınavı ANLAMSIZ, durduruldu.")
        return 1

    basarisiz = 0
    for ad, aciklama, yasa, fn, beklenen in ADIMLAR:
        geri_yukle()
        try:
            ortu = fn()
        except Exception as e:  # no-op mutasyon da bir başarısızlıktır
            basarisiz += 1
            yaz(f"{ad:<5} {aciklama:<46} ❌ mutasyon UYGULANAMADI: {e}")
            continue
        kod, cikti = nobet_kos(ortu)
        gercek = "YESIL" if kod == 0 else "KIRMIZI"
        kirilan = kirilan_yasalar(cikti)
        tuttu = gercek == beklenen
        if tuttu and yasa not in ("—", "vakum") and yasa not in kirilan:
            tuttu = False  # kırmızı ama YANLIŞ yasa
        if not tuttu:
            basarisiz += 1
        tek = " · TEK YASA" if (gercek == "KIRMIZI" and len(kirilan) == 1) else ""
        isaret = "✅" if tuttu else "❌"
        yaz(f"{ad:<5} {aciklama:<46} bekle={beklenen:<8} gerçek={gercek:<8} {isaret}  kırılan={','.join(kirilan) or '—'}{tek}")
        for s in cikti.splitlines():
            if s.startswith("🔴") and (yasa in s or yasa in ("—", "vakum")):
                yaz(f"      | {s[:150]}")
                break

    geri_yukle()
    # Blok 390: MA3d'nin sunucu klonu (APFS, yüzlerce MB görünür) koşu sonunda kalmaz.
    shutil.rmtree(YEDEK / "mut-ma3d", ignore_errors=True)
    kod, _ = nobet_kos()
    yaz("=" * 74)
    yaz(f"GERİ YÜKLEME sonrası taban → exit {kod}  {'🟢' if kod == 0 else '🔴'}")
    temiz = all((YEDEK / ad).read_bytes() == h.read_bytes() for h, ad in HEDEFLER)
    yaz(f"ağaç: {'TEMİZ (yedekle birebir)' if temiz else 'BOZUK — yedekten elle onar'}")
    yaz(f"SONUÇ: {len(ADIMLAR) - basarisiz}/{len(ADIMLAR)} adım beklendiği gibi.")
    shutil.copy2(RAPOR, KALICI_KARNE)
    yaz(f"kalıcı karne: {KALICI_KARNE.relative_to(KOK)}")
    return 0 if (basarisiz == 0 and kod == 0 and temiz) else 1


# ═══ ⚠ GİRİŞ NOKTASI KASTEN KOŞUCU DESENİNDE DEĞİL ══════════════════════════
# `tools/nobetler.sh` nöbetleri DİSKTEN keşfeder: çıkışı doğrudan main()
# dönüşüne bağlayan tek satırlık deseni taşıyan her `tools/**/*.py`. Bu dosya
# o deseni taşısaydı her süpürmede koşar ve nöbet dosyasını (VAKUM adımı)
# paralel koşuda oyardı. Desen kırık: dosya YARDIMCI kovasına düşer, koşulmaz
# ama SAYILIR. Elle koşum:  python3 tools/numbers/sefer_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)

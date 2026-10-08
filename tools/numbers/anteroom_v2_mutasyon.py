#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""THE ANTEROOM — içerik nöbetinin KUM HAVUZU mutasyon sınavı (v2 yasaları dahil).
(2026-09-10, üçüncü dalga)

═══ NİYE VAR ═══════════════════════════════════════════════════════════════
İkinci dalga nöbete ÜÇ yasa ekledi (Y11 uydurma uyum · Y12 çip etiketi canlı ·
Y13 mühür↔harita↔çağrı) ve nöbetin başlığına MA9–MA12 mutasyonlarını YAZDI —
ama `anteroom_mutasyon.py` değişmedi: o betik MA8'e kadar gider ve MA8'in
aradığı satır (`KALEM_BOLUMLERI = [... "durus_slotlari"]`) v2 nöbetinde artık
YOK (liste "kisa_liste_suzgeci" ile uzadı). Yani: (a) üç yasanın mutasyon
kanıtı yok, (b) vakum mutasyonu sessizce UYGULANMAZ hâle gelmiş — yeşil kalır
ve yeşil kalan mutasyon kanıt değildir. İDDİA DOĞRULUĞU basamağı (2): nöbet
başlığı olmayan bir kanıtı anıyor.

Bu betik o boşluğu kapatır: MA1–MA7 (v1 gerileme), MA8 (vakum, v2 satırıyla),
MA9–MA12 (v2 yasaları), MK1–MK3 (kontrol), MD0–MD2 (v3 delta birleşimi).

═══ KUM HAVUZU — CANLI AĞACA DOKUNULMAZ ═══════════════════════════════════
v2 dosyaları bu turda başka bir dalganın çalışma kopyasında DEĞİŞİK ve aynı
ağaçta başka ajanlar canlı. v1 betiği canlı dosyaları yerinde mutasyona uğratıp
geri yüklüyordu; o yol bugün güvenli değil (nobetler.sh 8 çekirdek paralel
okur — 2026-09-09 dersi: alet kendi kanıtını kirletir). Bu betik nöbeti ve
girdilerini GEÇİCİ bir dizine AYNI dizin düzeniyle kopyalar (nöbet KOK'u kendi
konumundan türetir), mutasyonları ORADA uygular, canlıya hiç yazmaz.
Sunucu deposu ve yuzeyler.json nöbet tarafından mutlak yoldan SALT-OKUR okunur.

⚠ SIFIRINCI SORU her adımda: metin gerçekten değişti mi? Değişmediyse
  UYGULANMADI — ve MA8-eski satırı tam olarak bunu göstermek için vardır.
⚠ SONUÇ HER ADIMDA DİSKE YAZILIR — `finally` öldürülen süreçte koşmaz.
⚠ Giriş noktası KASTEN koşucu deseninde değil (nobetler.sh keşfi).

Elle koşum:  python3 tools/numbers/anteroom_v2_mutasyon.py
Rapor:       karne/anteroom/mutasyon-v2-<tarih>.txt
"""
import hashlib
import json
import shutil
import subprocess
import sys
import tempfile
from datetime import date
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path("tools/numbers/anteroom_icerik_guard.py")
ICERIK = Path("ContentPacks/anteroom/anteroom-icerik.json")
EN = Path("ContentPacks/anteroom/Anteroom.en.strings.pending")
TR = Path("ContentPacks/anteroom/Anteroom.tr.strings.pending")
GATE = Path("CryptoHighway/Components/LFAGame/Anteroom/AnteroomGate.swift")
KACAK = Path("CryptoHighway/Components/Common/AnteroomKacakCagiran.swift")
DELTA = KOK / "ContentPacks/anteroom/anteroom-icerik.v3-delta.pending.json"

KARNE = KOK / "karne/anteroom"
RAPOR = KARNE / f"mutasyon-v2-{date.today().isoformat()}.txt"

# 2026-10-01 · iOS-KOPRU-18: nöbet sunucu kökünü `tools/ortak/sunucu_kok.py`den
# alır (köprü `--yol` kipiyle); havuzda yoksa nöbet ImportError'la düşer, taban
# "kırmızı" görünür — kopyalanır, mutasyona girmez.
SUNUCU_KAPISI = [Path("tools/ortak/sunucu_kok.py"), Path("tools/ortak/sunucu_koprusu.sh")]
HEDEFLER = [NOBET, ICERIK, EN, TR, GATE, *SUNUCU_KAPISI]

V1_BOLUM_SATIRI = 'KALEM_BOLUMLERI = ["mantralar", "okumalar", "gunun_operasyonu", "kesikler", "durus_slotlari"]'
V2_BOLUM_SATIRI = 'KALEM_BOLUMLERI = ["mantralar", "okumalar", "gunun_operasyonu", "kesikler", "durus_slotlari", "kisa_liste_suzgeci"]'


def yaz(satir):
    with RAPOR.open("a", encoding="utf-8") as f:
        f.write(satir + "\n")
    print(satir)


def ozet(yol: Path) -> str:
    return hashlib.sha256(yol.read_bytes()).hexdigest()[:12]


# ── kum havuzu ──────────────────────────────────────────────────────────────

class KumHavuzu:
    def __init__(self):
        self.kok = Path(tempfile.mkdtemp(prefix="chw-anteroom-kum-"))
        self.kaynak = self.kok / "_kaynak"   # dokunulmaz anlık görüntü
        self.calisma = self.kok / "calisma"  # nöbetin KOK'u
        self.dosya_sayisi = 0

    def kur(self):
        for rel in HEDEFLER:
            for hedef in (self.kaynak / rel, self.calisma / rel):
                hedef.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(KOK / rel, hedef)
        for p in (KOK / "CryptoHighway").rglob("*"):
            if not p.is_file():
                continue
            if p.suffix != ".swift" and p.name != "Localizable.strings":
                continue
            rel = p.relative_to(KOK)
            hedef = self.calisma / rel
            hedef.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(p, hedef)
            self.dosya_sayisi += 1

    def geri_yukle(self):
        for rel in HEDEFLER:
            shutil.copy2(self.kaynak / rel, self.calisma / rel)
        kacak = self.calisma / KACAK
        if kacak.exists():
            kacak.unlink()

    def oku(self, rel: Path) -> str:
        return (self.calisma / rel).read_text(encoding="utf-8")

    def yaz(self, rel: Path, metin: str):
        (self.calisma / rel).write_text(metin, encoding="utf-8")

    def degistir(self, rel: Path, aranan: str, yerine: str, hepsi=False) -> bool:
        """→ uygulandı mı (metin değişti mi)."""
        m = self.oku(rel)
        if aranan not in m:
            return False
        y = m.replace(aranan, yerine) if hepsi else m.replace(aranan, yerine, 1)
        self.yaz(rel, y)
        return y != m

    def json_oku(self):
        return json.loads(self.oku(ICERIK))

    def json_yaz(self, v):
        self.yaz(ICERIK, json.dumps(v, ensure_ascii=False, indent=2))

    def ekle(self, rel: Path, satirlar) -> bool:
        m = self.oku(rel)
        self.yaz(rel, m.rstrip("\n") + "\n" + "\n".join(satirlar) + "\n")
        return True

    def nobet_kos(self):
        p = subprocess.run([sys.executable, str(self.calisma / NOBET)],
                           capture_output=True, text=True, cwd=str(self.calisma))
        return p.returncode, p.stdout + p.stderr

    def sil(self):
        shutil.rmtree(self.kok, ignore_errors=True)


# ── mutasyonlar (her biri → uygulandı mı) ──────────────────────────────────

def ma1(k):
    v = k.json_oku(); v["kesikler"][0].pop("kanal", None); k.json_yaz(v); return True

def ma2(k):
    v = k.json_oku(); v["kesikler"][0]["skora_etkisi"] = "+%10"; k.json_yaz(v); return True

def ma3(k):
    v = k.json_oku(); v["kesikler"][1]["token"] = "brandGold"; k.json_yaz(v); return True

def ma4(k):
    v = k.json_oku(); v["durus_slotlari"][0]["yuzey"] = "LFAGame.swift"; k.json_yaz(v); return True

def ma5(k):
    return k.degistir(EN,
        '"anteroom.op.everyone" = "Everyone gets this one. It rotates at 00:00 UTC.";',
        '"anteroom.op.everyone" = "Last chance — only today. Hurry.";')

def ma6(k):
    return k.degistir(EN, '"anteroom.cut.header" = "THE CUT";', '"anteroom.cut.header" = "THE VOW";')

def ma7(k):
    m = k.oku(TR)
    satirlar = [s for s in m.splitlines() if not s.startswith('"anteroom.cut.met"')]
    y = "\n".join(satirlar) + "\n"
    k.yaz(TR, y)
    return y != m

def ma8_eski(k):
    """v1 betiğinin MA8'i, OLDUĞU GİBİ — v2 nöbetinde bu satır YOK, uygulanmaz."""
    return k.degistir(NOBET, V1_BOLUM_SATIRI, "KALEM_BOLUMLERI = []")

def ma8(k):
    """VAKUM SINAVI — dedektör v2 satırıyla körleştirilir. Yeşil DÖNMEMELİ."""
    return k.degistir(NOBET, V2_BOLUM_SATIRI, "KALEM_BOLUMLERI = []")

def ma9(k):
    a = k.ekle(EN, ['"anteroom.shortlist.meets" = "MEETS TODAY\'S TARGET";'])
    b = k.ekle(TR, ['"anteroom.shortlist.meets" = "BUGÜNÜN HEDEFİNE UYAR";'])
    return a and b

def ma10(k):
    v = k.json_oku(); v["kisa_liste_suzgeci"][0]["etiket_anahtari"] = "stat.YOK"; k.json_yaz(v); return True

def ma11(k):
    return k.degistir(GATE, "MÜHÜRLÜ — ULAŞILAMAZ", "ULAŞILAMAZ", hepsi=True)

def ma12(k):
    hedef = k.calisma / KACAK
    hedef.parent.mkdir(parents=True, exist_ok=True)
    hedef.write_text(
        "import Foundation\n\n"
        "enum AnteroomKacakCagiran {\n"
        "    static let hukum = AnteroomCutJudge.self\n"
        "}\n", encoding="utf-8")
    return True

def mk1(k):
    v = k.json_oku()
    for op in v["gunun_operasyonu"]:
        if op["modifierId"] == "PRECISION":
            op["oda_satiri_EN"] = ("One hundred chains, plain pay. The longest target on the board "
                                   "pays no more for its length. Endurance, not gear.")
    k.json_yaz(v); return True

def mk2(k):
    return k.degistir(GATE, "import Foundation",
        "// ⚠ Bu dosyada doğrudan withAnimation( KULLANILMAZ — RDLMotion kapısı zorunlu.\nimport Foundation")

def mk3(k):
    a = k.ekle(EN, ['"anteroom.op.read" = "Read today\'s operation before the door.";'])
    b = k.ekle(TR, ['"anteroom.op.read" = "Kapıdan önce günün operasyonunu oku.";'])
    return a and b

def _delta_birlestir(k):
    d = json.loads(DELTA.read_text(encoding="utf-8"))
    v = k.json_oku()
    v["tanima_kaydi"] = d["tanima_kaydi"]
    v["park_gerekceleri"].update(d["park_gerekceleri_ek"])
    k.json_yaz(v)
    ok = k.degistir(NOBET, V2_BOLUM_SATIRI, V2_BOLUM_SATIRI[:-1] + ', "tanima_kaydi"]')
    k.ekle(EN, d["dizeler"]["EN"])
    k.ekle(TR, d["dizeler"]["TR"])
    return ok

def md0(k):
    return _delta_birlestir(k)

def md1(k):
    ok = _delta_birlestir(k)
    v = k.json_oku(); v["tanima_kaydi"][0]["token"] = "brandCyan"; k.json_yaz(v)
    return ok

def md2(k):
    ok = _delta_birlestir(k)
    v = k.json_oku(); v["tanima_kaydi"][0]["yuzey"] = "KazanimSiciliView"; k.json_yaz(v)
    return ok


ADIMLAR = [
    # (ad, açıklama, beklenen yasa etiketi, fn, beklenen renk)
    ("MA1",  "kesikten `kanal` silinir",                 "Y1",    ma1,  "KIRMIZI"),
    ("MA2",  "kesiğe skora_etkisi='+%10'",               "Y5",    ma2,  "KIRMIZI"),
    ("MA3",  "`acik` kaleme brandGold",                  "Y3",    ma3,  "KIRMIZI"),
    ("MA4",  "park edilmiş duruşa yüzey",                "Y4",    ma4,  "KIRMIZI"),
    ("MA5",  "EN dizesine 'Last chance … Hurry'",        "Y6",    ma5,  "KIRMIZI"),
    ("MA6",  "EN'de kesik başlığı 'THE VOW'",            "Y8",    ma6,  "KIRMIZI"),
    ("MA7",  "TR'den bir anahtar silinir",               "Y9",    ma7,  "KIRMIZI"),
    ("MA8e", "v1 MA8 olduğu gibi (bayat satır)",         "bulgu", ma8_eski, "UYGULANMADI"),
    ("MA8",  "dedektör körleştirilir (VAKUM, v2 satırı)","VAKUM", ma8,  "KIRMIZI"),
    ("MA9",  "'MEETS TODAY'S TARGET' iki dile konur",    "Y11",   ma9,  "KIRMIZI"),
    ("MA10", "çip etiketi olmayan anahtara bağlanır",    "Y12",   ma10, "KIRMIZI"),
    ("MA11", "mühür silinir, çağıran bağlanmaz",         "Y13",   ma11, "KIRMIZI"),
    ("MA12", "dışarıdan çağıran eklenir, mühür kalır",   "Y13",   ma12, "KIRMIZI"),
    ("MK1",  "meşru metin düzeltmesi",                   "—",     mk1,  "YESIL"),
    ("MK2",  "Swift YORUMUNA withAnimation(",            "—",     mk2,  "YESIL"),
    ("MK3",  "'today's operation' ifadesi (Y11 sınırı)", "—",     mk3,  "YESIL"),
    ("MD0",  "v3 delta birleşimi (tanima_kaydi+dizeler)","—",     md0,  "YESIL"),
    ("MD1",  "delta: kazanılan kayda brandCyan",         "Y3",    md1,  "KIRMIZI"),
    ("MD2",  "delta: PARK-SUNUCU kayda yüzey",           "Y4",    md2,  "KIRMIZI"),
]


def main():
    KARNE.mkdir(parents=True, exist_ok=True)
    if RAPOR.exists():
        RAPOR.unlink()
    for rel in HEDEFLER:
        if not (KOK / rel).exists():
            yaz(f"🔴 kaynak YOK: {rel}"); return 1
    if not DELTA.exists():
        yaz(f"🔴 delta YOK: {DELTA}"); return 1

    baslangic = {str(rel): ozet(KOK / rel) for rel in HEDEFLER}
    k = KumHavuzu()
    k.kur()
    yaz(f"THE ANTEROOM — kum havuzu mutasyon sınavı (v2 yasaları) · {date.today().isoformat()}")
    yaz(f"kum havuzu: {k.calisma}  (CryptoHighway aynası: {k.dosya_sayisi} dosya — *.swift + Localizable.strings)")
    yaz("canlı ağaca YAZILMADI; kaynak özetleri sonda yeniden alınır")
    yaz("=" * 74)

    kod, cikti = k.nobet_kos()
    yaz(f"M0  taban (kum havuzunda)                      → exit {kod}  {'🟢' if kod == 0 else '🔴'}")
    for s in cikti.strip().splitlines():
        yaz(f"      | {s}")
    if kod != 0:
        yaz("🔴 TABAN KIRMIZI — mutasyon sınavı ANLAMSIZ, durduruldu.")
        k.sil(); return 1

    basarisiz = 0
    for ad, aciklama, yasa, fn, beklenen in ADIMLAR:
        k.geri_yukle()
        uygulandi = fn(k)
        if beklenen == "UYGULANMADI":
            # Bulgu satırı: v1 betiğinin bayatlığı — uygulanMAması beklenir.
            kod, cikti = k.nobet_kos()
            gercek = "UYGULANMADI" if not uygulandi else ("YESIL" if kod == 0 else "KIRMIZI")
            tuttu = (gercek == "UYGULANMADI")
            if not tuttu:
                basarisiz += 1
            yaz(f"{ad:<5} {aciklama:<42} beklenen={beklenen:<11} gerçek={gercek:<11} {'✅ BULGU' if tuttu else '❌'}")
            yaz("      | v1 anteroom_mutasyon.py MA8 bu satırı arar; v2 nöbetinde satır YOK → mutasyon sessizce uygulanmaz, nöbet YEŞİL kalır. Yeşil kalan mutasyon kanıt değildir.")
            continue
        if not uygulandi:
            basarisiz += 1
            yaz(f"{ad:<5} {aciklama:<42} UYGULANMADI — metin değişmedi ❌")
            continue
        kod, cikti = k.nobet_kos()
        gercek = "YESIL" if kod == 0 else "KIRMIZI"
        tuttu = (gercek == beklenen)
        if yasa not in ("—", "bulgu") and gercek == "KIRMIZI":
            if yasa == "VAKUM":
                yasa_tuttu = "VAKUM" in cikti
            else:
                yasa_tuttu = any(s.startswith("🔴 " + yasa + " ") for s in cikti.splitlines())
            if not yasa_tuttu:
                tuttu = False
        if not tuttu:
            basarisiz += 1
        yaz(f"{ad:<5} {aciklama:<42} beklenen={beklenen:<11} gerçek={gercek:<11} {'✅' if tuttu else '❌'}")
        if yasa not in ("—", "bulgu"):
            ilgili = [s for s in cikti.splitlines() if s.startswith("🔴") and (yasa in s)]
            for s in ilgili[:3]:
                yaz(f"      | {s}")
            if gercek == "KIRMIZI" and not ilgili:
                yaz(f"      | ⚠ KIRMIZI ama {yasa} DEĞİL — mutasyon YANLIŞ yasayı kırdı")
                for s in [s for s in cikti.splitlines() if s.startswith("🔴")][:3]:
                    yaz(f"      | {s}")
        elif gercek == "KIRMIZI":
            for s in [s for s in cikti.splitlines() if s.startswith("🔴")][:4]:
                yaz(f"      | {s}")

    k.geri_yukle()
    kod, _ = k.nobet_kos()
    yaz("=" * 74)
    yaz(f"GERİ YÜKLEME sonrası kum havuzu tabanı → exit {kod}  {'🟢' if kod == 0 else '🔴'}")
    bitis = {str(rel): ozet(KOK / rel) for rel in HEDEFLER}
    degisen = [r for r in baslangic if baslangic[r] != bitis[r]]
    yaz(f"canlı kaynak koşum boyunca değişti mi: {'HAYIR' if not degisen else 'EVET — ' + ', '.join(degisen) + ' (başka hat yazdı; sınav yinelenmeli)'}")
    sayilan = [a for a in ADIMLAR]
    yaz(f"SONUÇ: {len(sayilan) - basarisiz}/{len(sayilan)} adım beklendiği gibi.")
    k.sil()
    return 0 if (basarisiz == 0 and kod == 0 and not degisen) else 1


# ⚠ Giriş noktası KASTEN koşucu deseninde değil — nobetler.sh bunu YARDIMCI sayar.
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)

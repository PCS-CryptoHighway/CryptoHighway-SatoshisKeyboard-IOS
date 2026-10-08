#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""KÜL RAFI — THE ASH SHELF · iOS bekleyen-dize ÜRETECİ (2026-09-10).

═══ ELLE YAZILMAZ ══════════════════════════════════════════════════════════
Tek gerçek kaynak SUNUCUDAKİ bildirimdir:
    <sunucu>/src/content/kul-rafi/kul-rafi.icerik.ts
Bu betik o bildirimi OKUR ve üç bekleyen dosya TÜRETİR:
    ContentPacks/kul-rafi/AshShelf.en.strings.pending
    ContentPacks/kul-rafi/AshShelf.tr.strings.pending
    ContentPacks/kul-rafi/MantraVault.ash.swift.pending

Niye üretiliyor da yazılmıyor: kural İKİ YERDE DURURSA mutasyon yeşil kalır
([[feedback_mutasyon_yesil_kalirsa]]). Metin sunucu bildiriminde durur; iOS
tarafı onun AYNASIDIR ve nöbet (tools/numbers/kul_rafi_icerik_guard.py)
diskteki aynayı yeniden türetilenle karşılaştırır. TR'de bir kelimeyi
düzeltmek istiyorsan ÖNCE bildirimi düzeltir, sonra `--yaz` ile aynayı
yenilersin. Aynayı elle düzeltmek nöbeti KIRMIZI yakar — ve öyle olmalı.

═══ ÜÇ KAPI — üreteç kendi başına REDDEDER ═════════════════════════════════
  · KANALSIZ KALEM: `kanal` alanı boş ya da KANALLAR kümesinde değilse dize
    ÜRETİLMEZ (kanalı olmayan içerik ölü içeriktir).
  · BİLİNMEYEN KİMLİK: bildirime yeni bir METINLER kalemi eklenir de burada
    iOS anahtarı yoksa üreteç DURUR — yeni kalem sessizce dışarıda kalamaz.
  · MANTRA [K-BLOK]: mantra kalemleri `trMetin: null` olmak ZORUNDA
    (MantraVault.earnable: ustanın sesi tek dilde konuşur) ve kazanım tarifi
    KEPT eşiğinin kül sayısını taşımak zorunda (iki sayı ayrışamaz).

Kullanım:
    python3 ContentPacks/kul-rafi/gen_kul_rafi_strings.py            # kuru: ne türerdi, fark var mı
    python3 ContentPacks/kul-rafi/gen_kul_rafi_strings.py --yaz      # aynayı diske yaz
    python3 ContentPacks/kul-rafi/gen_kul_rafi_strings.py --kaynak X --cikti D
                                                                    # mutasyon sınavı için
"""
import argparse
import re
import sys
from collections import OrderedDict
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
PAKET = KOK / "ContentPacks/kul-rafi"
TARIH = "2026-09-10"

# Sunucu deposu TEK kapıdan (`tools/ortak/sunucu_kok.py`, 2026-10-08): bu
# üreteç kendi sabit yolunu taşıyordu, nöbetler `SK_SUNUCU_WORKTREE` ile
# worktree'ye bakarken bildirim ANA sunucudan okunuyordu. Değişken varsa
# YALNIZ o kök (geri düşüş yok), yoksa "ev" varsayılanı. Hiçbirinde bildirim
# yoksa üreteç DURUR, uydurmaz.
sys.path.insert(0, str(KOK / "tools/ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402

KAYNAK_ADAYLARI = ortak_adaylar("ev")
GORELI = "src/content/kul-rafi/kul-rafi.icerik.ts"

EN_AD = "AshShelf.en.strings.pending"
TR_AD = "AshShelf.tr.strings.pending"
MANTRA_AD = "MantraVault.ash.swift.pending"

# METINLER.kimlik → iOS anahtarı. Burada OLMAYAN kimlik = üreteç DURUR.
ANAHTAR_HARITASI = {
    "baslik": "ash.title",
    "tanim": "ash.subtitle",
    "kul-tanimi": "ash.info.body",
    "bos-durum": "ash.empty.body",
    "lore": "ash.lore",
}
# Mantra kalemleri Localizable'a DEĞİL MantraVault.earnable'a gider (Swift
# literal, [K-BLOK]); bir Localizable kopyası kuralı ikinci yere taşırdı.
MANTRA_KIMLIKLERI = {"mantra": "text", "mantra-kazanim-tarifi": "earnedBy"}
PARK_SONEKI = "-park-cumlesi"
# Kapı KAPALI değil ama SINIRLI açıksa kapsamını söyler: `<kapı>-kapsam-cumlesi` →
# `ash.gate.<kapı>.scope`. (2026-09-11: SPLIT ödeme rayı olmayan parçalarda açıldı;
# "açık" demek yetmez, NEREDE açık olduğu oyuncuya yazılır.)
KAPSAM_SONEKI = "-kapsam-cumlesi"


class Hata(Exception):
    """Bildirim okunamadı ya da bir kapıyı geçemedi — üreteç UYDURMAZ."""


# ═══ TS okuyucu — küçük, dize/parantez bilinçli ════════════════════════════

def yorumsuz(ts: str) -> str:
    """`//` ve `/* */` yorumlarını söker; dize içindeki `//` ve `'` korunur."""
    cikti = []
    i, n, tirnak = 0, len(ts), None
    while i < n:
        c = ts[i]
        if tirnak:
            cikti.append(c)
            if c == "\\" and i + 1 < n:
                cikti.append(ts[i + 1])
                i += 2
                continue
            if c == tirnak:
                tirnak = None
            i += 1
            continue
        if c in ("'", '"', "`"):
            tirnak = c
            cikti.append(c)
            i += 1
            continue
        if ts.startswith("//", i):
            j = ts.find("\n", i)
            i = n if j < 0 else j
            continue
        if ts.startswith("/*", i):
            j = ts.find("*/", i + 2)
            i = n if j < 0 else j + 2
            cikti.append(" ")
            continue
        cikti.append(c)
        i += 1
    return "".join(cikti)


def blok(ts: str, ad: str) -> str:
    """`export const AD ... = [` ya da `= {` gövdesini (parantezsiz) döndürür."""
    m = re.search(r"export\s+const\s+" + re.escape(ad) + r"\b[^=]*=\s*", ts)
    if not m:
        raise Hata(f"bildirimde `{ad}` bulunamadı")
    i = m.end()
    if i >= len(ts) or ts[i] not in "[{":
        raise Hata(f"`{ad}` bir dizi/nesne ile başlamıyor")
    acan = ts[i]
    kapanan = "]" if acan == "[" else "}"
    derinlik, tirnak, j = 0, None, i
    while j < len(ts):
        c = ts[j]
        if tirnak:
            if c == "\\":
                j += 2
                continue
            if c == tirnak:
                tirnak = None
        elif c in ("'", '"', "`"):
            tirnak = c
        elif c == acan:
            derinlik += 1
        elif c == kapanan:
            derinlik -= 1
            if derinlik == 0:
                return ts[i + 1 : j]
        j += 1
    raise Hata(f"`{ad}` kapanmadı")


def ust_duzey_parcalar(govde: str):
    """Üst düzey virgülle böler (dize ve parantez bilinçli)."""
    parcalar, derinlik, tirnak, bas = [], 0, None, 0
    i = 0
    while i < len(govde):
        c = govde[i]
        if tirnak:
            if c == "\\":
                i += 2
                continue
            if c == tirnak:
                tirnak = None
        elif c in ("'", '"', "`"):
            tirnak = c
        elif c in "[{(":
            derinlik += 1
        elif c in "]})":
            derinlik -= 1
        elif c == "," and derinlik == 0:
            parcalar.append(govde[bas:i])
            bas = i + 1
        i += 1
    parcalar.append(govde[bas:])
    return [p for p in parcalar if p.strip()]


def ust_duzey_nesneler(govde: str):
    """Dizi gövdesindeki `{ ... }` nesnelerinin İÇ metinlerini sırayla verir."""
    nesneler, derinlik, tirnak, bas = [], 0, None, None
    i = 0
    while i < len(govde):
        c = govde[i]
        if tirnak:
            if c == "\\":
                i += 2
                continue
            if c == tirnak:
                tirnak = None
        elif c in ("'", '"', "`"):
            tirnak = c
        elif c == "{":
            if derinlik == 0:
                bas = i + 1
            derinlik += 1
        elif c == "}":
            derinlik -= 1
            if derinlik == 0 and bas is not None:
                nesneler.append(govde[bas:i])
                bas = None
        i += 1
    return nesneler


def dize_literalleri(ham: str):
    """`'a' + 'b'` zincirindeki literalleri sırayla çözer; `as` görünce durur."""
    sonuc, i, n = [], 0, len(ham)
    while i < n:
        c = ham[i]
        if c in ("'", '"'):
            j = i + 1
            parca = []
            while j < n and ham[j] != c:
                if ham[j] == "\\" and j + 1 < n:
                    esc = ham[j + 1]
                    parca.append({"n": "\n", "t": "\t"}.get(esc, esc))
                    j += 2
                    continue
                parca.append(ham[j])
                j += 1
            sonuc.append("".join(parca))
            i = j + 1
            continue
        if ham.startswith("as", i) and (i + 2 >= n or not ham[i + 2].isalnum()):
            break
        i += 1
    return sonuc


def deger(ham: str):
    ham = ham.strip()
    if not ham:
        raise Hata("boş değer")
    if ham[0] in ("'", '"'):
        return "".join(dize_literalleri(ham))
    if ham[0] == "[":
        ic = blok("export const _X = " + ham, "_X")
        return ["".join(dize_literalleri(p)) for p in ust_duzey_parcalar(ic)]
    ilk = re.split(r"[\s,]", ham, 1)[0]
    if ilk == "null":
        return None
    if ilk == "true":
        return True
    if ilk == "false":
        return False
    if re.fullmatch(r"-?\d+", ilk):
        return int(ilk)
    if re.fullmatch(r"-?\d+\.\d+", ilk):
        return float(ilk)
    raise Hata(f"çözülemeyen değer: {ham[:40]!r}")


def alanlar(nesne: str) -> dict:
    d = {}
    for parca in ust_duzey_parcalar(nesne):
        m = re.match(r"\s*([A-Za-z_][A-Za-z0-9_]*)\s*:\s*(.*)$", parca, re.S)
        if not m:
            raise Hata(f"alan çözülemedi: {parca.strip()[:40]!r}")
        d[m.group(1)] = deger(m.group(2))
    return d


# ═══ bildirim ════════════════════════════════════════════════════════════════

def kaynak_bul(override=None) -> Path:
    if override:
        yol = Path(override)
        if not yol.exists():
            raise Hata(f"kaynak override YOK: {yol}")
        return yol
    for kok in KAYNAK_ADAYLARI:
        yol = kok / GORELI
        if yol.exists():
            return yol
    raise Hata("kaynak bildirimi HİÇBİR adayda yok — " + " · ".join(str(k / GORELI) for k in KAYNAK_ADAYLARI))


def bildirim_oku(yol: Path) -> dict:
    ts = yorumsuz(yol.read_text(encoding="utf-8"))
    b = {
        # Başlığa basılan kaynak: kişisel yol (ev dizini) taşımaz — `<sunucu>/…` kalıbı (kul-rafi-icerik.json ile aynı).
        "kaynak": f"<sunucu>/{GORELI}" if yol.as_posix().endswith(GORELI) else yol.name,
        "kanallar": deger("[" + blok(ts, "KANALLAR") + "]"),
        "metinler": [alanlar(n) for n in ust_duzey_nesneler(blok(ts, "METINLER"))],
        "esikler": [alanlar(n) for n in ust_duzey_nesneler(blok(ts, "KUL_ESIKLERI"))],
        "kapilar": [alanlar(n) for n in ust_duzey_nesneler(blok(ts, "UC_KAPI"))],
        "tablo": OrderedDict(),
        "yasak": {},
    }
    for parca in ust_duzey_parcalar(blok(ts, "KUL_TABLOSU")):
        m = re.match(r"\s*([A-Za-z]+)\s*:\s*(\d+)\s*$", parca)
        if not m:
            raise Hata(f"KUL_TABLOSU satırı çözülemedi: {parca.strip()!r}")
        b["tablo"][m.group(1)] = int(m.group(2))
    for ad in ("YASAK_ACILIYET", "YASAK_ZAR", "YASAK_SAKINLESTIRME"):
        b["yasak"][ad] = deger("[" + blok(ts, ad) + "]")
    return b


# ═══ türetme ═════════════════════════════════════════════════════════════════

def turet(b: dict) -> dict:
    """Bildirimden ayna: en/tr = anahtar → (değer, [K]) · mantra · kul sayıları."""
    kanallar = set(b["kanallar"])
    en, tr = OrderedDict(), OrderedDict()
    kanal_notu = OrderedDict()   # anahtar → kanal (dosyaya yorum olarak yazılır)
    mantra = {}

    def koy(anahtar, en_metin, tr_metin, kanal):
        muhur = tr_metin is None
        en[anahtar] = (en_metin, muhur)
        tr[anahtar] = (en_metin if muhur else tr_metin, muhur)
        kanal_notu[anahtar] = kanal

    park_kalemleri = []   # kapıların ARDINDAN yazılır (okuma sırası: kapı → sebebi)
    kapsam_kalemleri = []  # aynı sıra: kapı → kapsamı
    for m in b["metinler"]:
        kimlik = m.get("kimlik")
        kanal = m.get("kanal")
        if not kanal or kanal not in kanallar:
            raise Hata(f"KANALSIZ KALEM: `{kimlik}` — kanal={kanal!r}; kanalı olmayan içerik ÜRETİLMEZ")
        if kimlik in MANTRA_KIMLIKLERI:
            if m.get("trMetin") is not None:
                raise Hata(f"`{kimlik}` mantra kalemi [K-BLOK] olmalı — trMetin null değil")
            mantra[MANTRA_KIMLIKLERI[kimlik]] = m["enMetin"]
            mantra.setdefault("kanal", kanal)
            continue
        if kimlik in ANAHTAR_HARITASI:
            anahtar = ANAHTAR_HARITASI[kimlik]
        elif kimlik and kimlik.endswith(PARK_SONEKI):
            park_kalemleri.append((f"ash.gate.{kimlik[: -len(PARK_SONEKI)]}.parked", m["enMetin"], m.get("trMetin"), kanal))
            continue
        elif kimlik and kimlik.endswith(KAPSAM_SONEKI):
            kapsam_kalemleri.append((f"ash.gate.{kimlik[: -len(KAPSAM_SONEKI)]}.scope", m["enMetin"], m.get("trMetin"), kanal))
            continue
        else:
            raise Hata(f"BİLİNMEYEN KİMLİK: `{kimlik}` — iOS anahtarı yok; yeni kalem sessizce dışarıda kalamaz")
        koy(anahtar, m["enMetin"], m.get("trMetin"), kanal)

    kul_sayilari = OrderedDict()
    for e in b["esikler"]:
        k = e["kimlik"]
        kanal = mantra.get("kanal") or "LFA_DROP"
        koy(f"ash.threshold.{k}", e["ad"], e["adTR"], kanal)
        koy(f"ash.threshold.{k}.body", e["enMetin"], e["trMetin"], kanal)
        kul_sayilari[k] = e["kul"]

    for g in b["kapilar"]:
        k = g["kimlik"].lower()
        kanal = mantra.get("kanal") or "LFA_DROP"
        koy(f"ash.gate.{k}", g["ad"], g["adTR"], kanal)
        koy(f"ash.gate.{k}.body", g["enMetin"], g["trMetin"], kanal)
    for anahtar, en_metin, tr_metin, kanal in park_kalemleri:
        koy(anahtar, en_metin, tr_metin, kanal)
    for anahtar, en_metin, tr_metin, kanal in kapsam_kalemleri:
        koy(anahtar, en_metin, tr_metin, kanal)

    if "text" not in mantra or "earnedBy" not in mantra:
        raise Hata("mantra kalemleri eksik (mantra + mantra-kazanim-tarifi ikisi de gerekli)")
    kept = kul_sayilari.get("kept")
    if kept is None or str(kept) not in mantra["earnedBy"]:
        raise Hata(f"mantra kazanım tarifi KEPT eşiğinin sayısını ({kept}) taşımıyor: {mantra['earnedBy']!r}")
    mantra["id"] = "ash"

    return {
        "en": en,
        "tr": tr,
        "mantra": mantra,
        "kanal_notu": kanal_notu,
        "tablo": b["tablo"],
        "kul_sayilari": kul_sayilari,
        "kapilar": b["kapilar"],
        "kaynak": b["kaynak"],
    }


# ═══ yazım ═══════════════════════════════════════════════════════════════════

def _kacis(s: str) -> str:
    return s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")


def _baslik(dil: str, t: dict) -> str:
    tablo = " · ".join(f"{k} {v}" for k, v in t["tablo"].items())
    return f"""/* ═══════════════════════════════════════════════════════════════════════════
   THE ASH SHELF — bekleyen dize bloğu ({dil})  ·  {TARIH}
   ⚠ ELLE YAZILMAZ — ContentPacks/kul-rafi/gen_kul_rafi_strings.py türetir.
   Kaynak (tek gerçek): {t["kaynak"]}
   Nöbet : tools/numbers/kul_rafi_icerik_guard.py  (ayna ≡ kaynak)

   ⚠ NİYE .pending: yüzey HENÜZ YOK. SPLIT kapısı 2026-09-11'de KAPSAMLI açıldı
   (yalnız hiçbir ödeme rayının ulaşamadığı parça — `kul-kaynagi.ts#splitKapisi`),
   ama SPLIT eylemi ve kül sayacı henüz YOK (2026-09-15 ölçümü: şema · uç · iOS
   0 isabet); "①②③ kapanmadan tek satır kod yazılmaz" hükmü yürürlükte. Canlı tabloya
   şimdi anahtar eklemek, hiçbir ekranın okumadığı ÖLÜ DİZE olurdu. İkinci sebep
   ölçüldü: 23:05'te en/tr Localizable.strings temizdi, 23:25'te ikisi de BAŞKA
   HATLARCA değiştirilmiş bulundu (git status ` M`) — çakışan dosyaya yazılmaz;
   sahibi olan tur bu bloğu yüzey doğduğunda OLDUĞU GİBİ append eder.

   ⚠ KANAL: her anahtar bir kazanım kanalı taşır (satır üstü yorum). Kanalsız
   kalem üreteçten GEÇMEZ. Kanal LFA_DROP — CANLI, bayraksız
   (lfa.drop.ts resolveTieredDrop → userItem.upsert quantity increment).

   ⚠ [K] satırı DOKTRİN DAMGASIDIR — TR dosyasında da AYNEN EN kalır.
   ⚠ Mantra bu dosyada DEĞİL: MantraVault.ash.swift.pending ([K-BLOK]).

   Kül tablosu (bozulan BİR kopya · ilan edilmiş · sabit · zar YOK): {tablo}
   ═══════════════════════════════════════════════════════════════════════════ */
"""


def bolum_adi(anahtar: str) -> str:
    if anahtar in ("ash.title", "ash.subtitle"):
        return "RAF"
    if anahtar == "ash.info.body":
        return "KÜL NEDİR"
    if anahtar == "ash.empty.body":
        return "BOŞ DURUM — teaser yok, geri sayım yok"
    if anahtar == "ash.lore":
        return "LORE"
    if anahtar.startswith("ash.threshold."):
        return "EŞİKLER — parça başına, hesap geneli DEĞİL · brandGold (kazanılan)"
    if anahtar.endswith(".parked"):
        return "PARK — kapalı kapı SEBEBİNİ söyler (gizlemek yasak, yazmak dürüst hâl)"
    if anahtar.startswith("ash.gate."):
        return "ÜÇ KAPI — seans sonu kararı · SACRIFICE nötr token (Gold harcar)"
    return "DİĞER"


def _govde(dil: str, t: dict) -> str:
    tablo = t[dil]
    satirlar = [_baslik(dil.upper(), t)]
    acik_bolum = None
    for anahtar, (degeri, muhur) in tablo.items():
        ad = bolum_adi(anahtar)
        if ad != acik_bolum:
            acik_bolum = ad
            satirlar.append(f"\n/* ── {ad} ── */")
        kanal = t["kanal_notu"].get(anahtar, "?")
        ek = ""
        m = re.fullmatch(r"ash\.threshold\.([a-z]+)", anahtar)
        if m:
            ek = f"  /* kül: {t['kul_sayilari'][m.group(1)]} */"
        onek_k = "/* [K] */ " if muhur else ""
        satirlar.append(f'/* kanal: {kanal} */ {onek_k}"{anahtar}" = "{_kacis(degeri)}";{ek}')
    return "\n".join(satirlar) + "\n"


def _mantra_govde(t: dict) -> str:
    m = t["mantra"]
    kept = t["kul_sayilari"].get("kept")
    return f"""// ═══ KÜL RAFI ({TARIH}) — bekleyen kalem · `MantraVault.earnable` için ═══
// ⚠ TEK BAŞINA UYGULANMAZ (2026-09-15 · 21.268 · nöbet Y8): kasaya ancak kilidi açan
//   `unlock("{m["id"]}")` yoluyla BİRLİKTE girer — profil kartı "MANTRAS EARNED x/N"
//   paydasını `earnable.count`tan okur; yolsuz satır kazanılamayan bir mantra vaat eder.
//   Kilit SUNUCUNUN kül sayacından okunur (kül yalnız SPLIT'le, yalnız hiçbir ödeme
//   rayının ulaşamadığı parçada doğar — `kul-kaynagi.ts#splitKapisi`). 2026-09-15:
//   SPLIT eylemi ve kül sayacı henüz YOK; bu satır zincirin son halkasıdır.
// ⚠ ELLE YAZILMAZ — ContentPacks/kul-rafi/gen_kul_rafi_strings.py türetir.
// Kaynak (tek gerçek): {t["kaynak"]}
// DİL [K-BLOK] — BİLEREK ÇEVRİLMEZ: "— The Reader" imzalı KAZANILMIŞ mantra,
// ustanın sesi tek dilde konuşur (MantraVault 2026-08-10 kararı).
// Kanal: {m.get("kanal", "LFA_DROP")} · kilit: tek parçada {kept} kül (KEPT eşiği) — satılmaz, deterministik.
// Kutlama: achievement host (PnLCelebrationOverlay DNA) — izole ses YOK.
EarnableMantra(
    id: "{m["id"]}",
    text: "{_kacis(m["text"])}",
    earnedBy: "{_kacis(m["earnedBy"])}"
),
"""


def dosyalar(t: dict) -> dict:
    return {
        EN_AD: _govde("en", t),
        TR_AD: _govde("tr", t),
        MANTRA_AD: _mantra_govde(t),
    }


def yaz(t: dict, dizin: Path) -> list:
    dizin.mkdir(parents=True, exist_ok=True)
    yazilan = []
    for ad, govde in dosyalar(t).items():
        (dizin / ad).write_text(govde, encoding="utf-8")
        yazilan.append(dizin / ad)
    return yazilan


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--kaynak", help="bildirim .ts yolu (varsayılan: adaylardan keşif)")
    ap.add_argument("--cikti", help="çıktı dizini (varsayılan: ContentPacks/kul-rafi)")
    ap.add_argument("--yaz", action="store_true", help="diske yaz (yoksa kuru koşu)")
    a = ap.parse_args()
    try:
        kaynak = kaynak_bul(a.kaynak)
        t = turet(bildirim_oku(kaynak))
    except Hata as e:
        print(f"🔴 üreteç DURDU: {e}")
        return 1
    hedef = Path(a.cikti) if a.cikti else PAKET
    print(f"kaynak: {kaynak}")
    print(f"anahtar: {len(t['en'])} EN · {len(t['tr'])} TR · mantra: {t['mantra']['id']}")
    if a.yaz:
        for y in yaz(t, hedef):
            print(f"  yazıldı: {y.relative_to(KOK) if str(y).startswith(str(KOK)) else y}")
        return 0
    fark = 0
    for ad, govde in dosyalar(t).items():
        yol = hedef / ad
        durum = "YOK" if not yol.exists() else ("AYNI" if yol.read_text(encoding="utf-8") == govde else "FARKLI")
        fark += durum != "AYNI"
        print(f"  {durum:<6} {yol}")
    print("kuru koşu — yazmak için --yaz" + (" (fark var)" if fark else " (fark yok)"))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

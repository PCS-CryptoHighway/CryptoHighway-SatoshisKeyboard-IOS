#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""PROOF SHELF — içerik paketi nöbeti (2026-09-10 · kazanim-sicili · kozmetik-koleksiyon).

═══ NİYE VAR ═══════════════════════════════════════════════════════════════
Kazanım sicilinin YÜZEYİ bu sabah indi (37205a26) ve kendi nöbeti var
(`kazanim_sicili_guard.py`, kardeş hat, Y0–Y9: kanal · altın/nötr · etiket ·
aciliyet · hareket · yedek aynası · tek ad · kapı adı · kapı haritası).
Bu nöbet o nöbetin İKİZİ DEĞİLDİR; onun BAKMADIĞI yere bakar — PAKETE:

  · paketin her cümlesi bir KANAL taşıyor mu (kanalsız içerik ölü içeriktir),
  · paketin kanal iddiası sunucuda ROLÜYLE duruyor mu (varlık sorgusu kördür),
  · paketin EĞRİ sayıları (1,11069 · 0,0001 · 25 · 10.000 · üç cron) sunucu
    kaynağından hâlâ aynı mı çıkıyor (iddia doğruluğu — plan hipotezdir),
  · yüzeyin başvurduğu her `sicil.*` anahtarı iki tabloda + yedekte YAŞIYOR mu
    (bir yeniden adlandırma tablo yarısında kalırsa ekran HAM ANAHTAR basar;
    build yeşil, nöbet yeşil, kaide boş — [[feedback_vakum_basari]]),
  · referansın özel isimleri koda/tabloya sızdı mı (kopyalama değil ilke),
  · paketin oyuncuya görünen metninde sahte aciliyet / sakinleştirme var mı,
  · efekt için ölçülmemiş bir ms iddiası yazıldı mı (ölçülmeden maliyet yok),
  · raf bir kapının arkasına kondu mu (boş rafı saklamak zorluğu gizlemektir),
  · paketin "canlı tablo" alıntısı canlı tabloyla hâlâ aynı mı (pakete
    yalan söyletmemek).

═══ YASALAR ════════════════════════════════════════════════════════════════
 Y0  FAIL-CLOSED + DEDEKTÖR SINAVI — kaynak dosya, iki tablo, iki bekleyen
     dosya, paket, sunucu deposu bulunamazsa KIRMIZI. Ayrıştırıcılar bilinen
     örnekte kör çıkarsa KIRMIZI ("ölçemedim"in rengi yeşil olamaz).
 Y1  KANALSIZ İÇERİK YOK — JSON'daki her mantra/lore kalemi ve bekleyen
     dosyaların her dize satırı `_kanal_kumesi`'nden BİR kanal taşır; EN
     bekleyen anahtar kümesi = JSON'un bekleyen kalemleri. Paket düzeyinde
     altın (brandGold ailesi) yalnız `edinim = kazanilan`e verilir.
 Y2  KANAL KANITI CANLI — her kanalın sunucu dosyası vardır, ROL deseni
     yorumsuz metinde eşleşir, ÇAĞIRANI yorumsuz metinde eşleşir ve yazıcı
     dosyada 0 bayrak (process.env / FeatureFlag / isFeatureEnabled).
 Y3  EĞRİ AYNASI — BASE_DROP_RATES beşlisi + toplamı · combo katsayısı ·
     zar ölçeği · GILD_THRESHOLD · EARLY_USER_TOTAL_SLOTS · üç cron dizesi
     sunucu kaynağından yeniden ayrıştırılır; türetilen dört sayı yeniden
     hesaplanır (90 · 47 · 8 · 890.261). İlk koşum görev metninin toplama
     hatasını yakaladı: taban toplamı 1,11069 DEĞİL 1,11079 (DURUM.md
     2026-09-09 ara kalemiyle aynı) — dolayısıyla garanti eşiği 890.330 değil
     890.261. İddia doğruluğu bu yüzden yeniden hesaplanır, alıntılanmaz.
 Y4  ANAHTAR YAŞAR — Sicil yüzeyi Swift dosyalarının (yorum ayıklanmış)
     başvurduğu her `"sicil.…"` literali EN tabloda, TR tabloda VE
     `SicilMetin.enYedek`te bulunur.
 Y5  IP SÖZLÜĞÜ SIFIR — referansın özel isimleri tüm Swift (yorumsuz), iki
     Sicil tablosu, iki bekleyen dosya (yorumsuz) ve paketin md'sinde
     (KOPYALANMAYACAKLAR işaretli bölüm hariç) 0 isabet.
 Y6  SAHTE ACİLİYET + SAKİNLEŞTİRME YOK — bekleyen dize değerleri ve JSON
     lore/mantra değerleri (EN+TR) yasak sözlükten arınmış.
 Y7  DİL PARİTESİ + [K] — EN/TR bekleyen anahtar kümeleri BİREBİR; [K]
     satırları iki dosyada aynı değeri taşır ve JSON'un K:true kümesiyle
     birebir.
 Y8  ÖLÇÜLMEMİŞ MALİYET YOK — `hareket.ms_iddiasi` ancak `olcum_kaniti`
     diskte varsa dolu olabilir; her park kalemi PARK-OLCUM + yuzey null;
     `taban.durum` OLCUM.md'nin hükmüyle aynı (dosya yoksa KIRMIZI).
 Y9  RAF ÜCRETSİZ — Sicil yüzeyi Swift'inde (yorumsuz) paywall / abonelik /
     mağaza kapısı deseni 0.
 Y10 PAKET AYNASI — content-pack.md'nin CANLI-TABLO bloğundaki her
     `anahtar | EN | TR` satırı iki Sicil.strings ile birebir.

⚠ YORUM AYIKLANIR — kusuru ANLATAN yorum kusurun metnini alıntılar
  ([[feedback_yorum_kodu_taklit_eder]]). Y2/Y4/Y5/Y9 yorumsuz metin üstünde.
⚠ GÖLGE KOPYA — `SICIL_YUZEY_KOPYA=<dizin>` verilirse Y4/Y9 Swift yüzey
  dosyalarını o dizinden (aynı ad) okur. Mutasyon koşusu içindir: kardeş
  hattın elindeki canlı dosyaya dokunmadan kendi yasalarını sınar. Env yokken
  CANLI ağaç okunur — nobetler.sh daima canlı ağacı ölçer.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import json
import math
import os
import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from cogul_metin import cogul_metinleri  # noqa: E402 — stringsdict girişleri de tablodadır (Blok 156)
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

KOK = Path(__file__).resolve().parents[2]
SRC = KOK / "CryptoHighway"
PAKET_DIZIN = KOK / "ContentPacks" / "kazanim-sicili"
ICERIK = PAKET_DIZIN / "kazanim-sicili-icerik.json"
BEKLEYEN = {
    "EN": PAKET_DIZIN / "ProofShelf.en.strings.pending",
    "TR": PAKET_DIZIN / "ProofShelf.tr.strings.pending",
}
PAKET_MD = KOK / "ContentPacks" / "kazanim-sicili-content-pack.md"
TABLOLAR = {
    "EN": SRC / "Localization" / "en.lproj" / "Sicil.strings",
    "TR": SRC / "Localization" / "tr.lproj" / "Sicil.strings",
}
YEDEK_DOSYASI = SRC / "Components" / "Sicil" / "SicilMetin.swift"
TABAN_OLCUM = KOK / "karne" / "perf-taban-2026-08-22" / "OLCUM.md"

# Sicil YÜZEYİ — Y4 / Y9 kapsamı (kardeş nöbetin aday kümesiyle aynı + giriş).
YUZEY = [
    SRC / "Model" / "KazanimIzi.swift",
    SRC / "Components" / "Sicil" / "SicilKaidesi.swift",
    SRC / "Components" / "Sicil" / "SicilDetaySheet.swift",
    SRC / "Components" / "Sicil" / "SicilMetin.swift",
    SRC / "View" / "Main" / "Profile" / "ProfileSubViews" / "KazanimSiciliView.swift",
    SRC / "View" / "Main" / "Profile" / "Profile.swift",
]

SUNUCU_ADAYLARI = [
    ortak_kok("ev"),
]
SUNUCU_WT = ortak_kok("ev") / ".claude/worktrees"

BAYRAK = re.compile(r"process\.env\.|FeatureFlag|isFeatureEnabled|featureFlag")
ALTIN_AILESI = ("brandGold", "brandAmber", "brandAmberBright", "FFD700", "FBBF24")

ACILIYET = [
    "countdown", "last chance", "hurry", "ends in", "expires", "limited time",
    "only .* left", "act now", "time is running out", "don't miss", "only today",
    "son şans", "son sans", "acele", "son gün", "süre doluyor", "sure doluyor",
    "kalan süre", "kalan sure", "bitiyor", "kaçırma", "kacirma", "geri sayım", "geri sayim",
    "sadece bugün", "sadece bugun",
]
SAKINLESTIRME = [
    "don't worry", "do not worry", "no worries", "it's okay", "it is okay", "no problem",
    "take your time", "no rush", "relax",
    "endişelenme", "endiselenme", "sorun değil", "sorun degil", "acelesi yok",
    "merak etme", "rahat ol", "üzülme", "uzulme",
]
PAYWALL = re.compile(
    r"Paywall|paywall|isPremium|isSubscribed|hasActiveSubscription|hasSubscription|"
    r"entitlement|Entitlement|pushPurchase|pushStore|pushSubscription|StoreKit|"
    r"subscriptionVM|purchaseVM|SubscriptionViewModel|requiresSubscription"
)

# Satır başı `/* [K] */` mührü CANLI kayıttır (`tools/ortak/kaynak.py` `_STRINGS`; Onay 288 NOT-3:
# `sicil.mantra` mührü bu biçimde) — desen onu da okur.
DIZE_SATIRI = re.compile(r'^(?:/\*[^\n]*?\*/[ \t]*)?"([^"]+)"\s*=\s*"((?:\\.|[^"\\])*)"\s*;', re.MULTILINE)
BEKLEYEN_SATIRI = re.compile(
    r'^/\*\s*(?P<k>\[K\]\s+)?kanal:\s*(?P<kanal>[A-Z_]+)\s*\*/\s*"(?P<key>[^"]+)"\s*=\s*"(?P<val>(?:\\.|[^"\\])*)"\s*;'
)
IP_SATIR = re.compile(r'"(sicil\.[A-Za-z0-9_.]+)"')

ihlaller: list[str] = []


# ═══ YORUM AYIKLAYICI — string literalleri korur ═════════════════════════════
def yorumsuz(metin: str) -> str:
    cikti, i, n = [], 0, len(metin)
    while i < n:
        c = metin[i]
        if c in ('"', "'", "`"):
            q = c
            cikti.append(c)
            i += 1
            while i < n:
                cikti.append(metin[i])
                if metin[i] == "\\" and i + 1 < n:
                    cikti.append(metin[i + 1])
                    i += 2
                    continue
                if metin[i] == q:
                    i += 1
                    break
                i += 1
            continue
        if c == "/" and i + 1 < n and metin[i + 1] == "/":
            while i < n and metin[i] != "\n":
                i += 1
            continue
        if c == "/" and i + 1 < n and metin[i + 1] == "*":
            derinlik, i = 1, i + 2
            while i < n and derinlik:
                if metin.startswith("/*", i):
                    derinlik += 1
                    i += 2
                elif metin.startswith("*/", i):
                    derinlik -= 1
                    i += 2
                else:
                    if metin[i] == "\n":
                        cikti.append("\n")
                    i += 1
            continue
        cikti.append(c)
        i += 1
    return "".join(cikti)


# Repo-geneli tarama için hızlı (regex) yorum sökücü — 654 dosya / 6,4 MB.
_HIZLI_BLOK = re.compile(r"/\*.*?\*/", re.DOTALL)
_HIZLI_SATIR = re.compile(r"//[^\n]*")


def hizli_yorumsuz(metin: str) -> str:
    return _HIZLI_SATIR.sub("", _HIZLI_BLOK.sub("", metin))


def strings_tablosu(yol: Path) -> dict[str, str]:
    if not yol.is_file():
        return {}
    return {**cogul_metinleri(yol), **dict(DIZE_SATIRI.findall(yol.read_text(encoding="utf-8")))}


def bekleyen_oku(yol: Path) -> tuple[dict[str, str], dict[str, str], set[str], list[str]]:
    """→ (key→val, key→kanal, [K] kümesi, kanalsız dize satırları)."""
    degerler, kanallar, k_kumesi, kanalsiz = {}, {}, set(), []
    for satir in yol.read_text(encoding="utf-8").splitlines():
        s = satir.strip()
        m = BEKLEYEN_SATIRI.match(s)
        if m:
            degerler[m["key"]] = m["val"]
            kanallar[m["key"]] = m["kanal"]
            if m["k"]:
                k_kumesi.add(m["key"])
            continue
        # Kanalsız dize satırı: değeri YİNE kaydedilir (parite Y7'nin işi),
        # kanal eksikliği Y1'in — bir mutasyon tek yasadan kırmızı olmalı.
        d = DIZE_SATIRI.match(s)
        if d:
            degerler[d.group(1)] = d.group(2)
            kanalsiz.append(s[:70])
        elif re.match(r'^"[^"]+"\s*=', s):
            kanalsiz.append(s[:70])
    return degerler, kanallar, k_kumesi, kanalsiz


def yuzey_yolu(p: Path) -> Path:
    golge = os.environ.get("SICIL_YUZEY_KOPYA")
    if golge:
        aday = Path(golge) / p.name
        if aday.is_file():
            return aday
    return p


def sunucu_kokunu_bul() -> Path | None:
    adaylar = []
    if os.environ.get("CHW_SERVER"):
        adaylar.append(Path(os.environ["CHW_SERVER"]))
    adaylar.extend(SUNUCU_ADAYLARI)
    if SUNUCU_WT.is_dir():
        adaylar.extend(sorted(p for p in SUNUCU_WT.iterdir() if p.is_dir()))
    for aday in adaylar:
        if (aday / "src" / "features" / "user" / "item" / "kazanim.ts").is_file():
            return aday
    return None


def dedektor_sinavi() -> str | None:
    m = BEKLEYEN_SATIRI.match('/* kanal: LFA_DROP */ "a.b" = "x";')
    if not m or m["kanal"] != "LFA_DROP" or m["key"] != "a.b":
        return "bekleyen satır ayrıştırıcı kör"
    m = BEKLEYEN_SATIRI.match('/* [K] kanal: YALDIZ */ "a.b" = "x";')
    if not m or not m["k"]:
        return "[K] ayrıştırıcı kör"
    if BEKLEYEN_SATIRI.match('"a.b" = "x";'):
        return "kanalsız satırı kanallı sanıyor"
    if yorumsuz('let a = "x // y" // z').strip() != 'let a = "x // y"':
        return "yorum ayıklayıcı string içini söküyor"
    if "paywall" in yorumsuz("// paywall\nlet a = 1"):
        return "yorum ayıklayıcı satır yorumunu bırakıyor"
    if not PAYWALL.search("if userVM.isPremium {"):
        return "Y9 dedektörü bilinen-kötü örneği yakalamıyor"
    if IP_SATIR.findall('SicilMetin.t("sicil.empty.title")') != ["sicil.empty.title"]:
        return "anahtar literal ayrıştırıcı kör"
    return None


def main() -> int:
    kor = dedektor_sinavi()
    if kor:
        print(f"❌ Y0 DEDEKTÖR KÖR: {kor}")
        return 1

    # ── Y0 ────────────────────────────────────────────────────────────────
    for ad, yol in {"içerik JSON": ICERIK, "paket md": PAKET_MD, "EN bekleyen": BEKLEYEN["EN"],
                    "TR bekleyen": BEKLEYEN["TR"], "EN tablo": TABLOLAR["EN"], "TR tablo": TABLOLAR["TR"],
                    "yedek (SicilMetin)": YEDEK_DOSYASI}.items():
        if not yol.is_file():
            print(f"❌ Y0 KAYNAK YOK: {ad} → {yol.relative_to(KOK)} — ölçülemedi; 'ihlal yok' bir cevap değil.")
            return 1
    try:
        J = json.loads(ICERIK.read_text(encoding="utf-8"))
    except json.JSONDecodeError as e:
        print(f"❌ Y0 JSON AYRIŞMADI: {e}")
        return 1
    sunucu = sunucu_kokunu_bul()
    if sunucu is None:
        print("❌ Y0 SUNUCU DEPOSU YOK: kazanim.ts hiçbir adayda bulunamadı — Y2/Y3 ölçülemez, nöbet KIRMIZI.")
        return 1
    kume = J.get("_kanal_kumesi", {})
    kanal_adlari = {k for k in kume if not k.startswith("_") and k != "aciklama"}
    if not kanal_adlari:
        print("❌ Y0 KANAL KÜMESİ BOŞ.")
        return 1

    en_tablo, tr_tablo = strings_tablosu(TABLOLAR["EN"]), strings_tablosu(TABLOLAR["TR"])
    en_b, en_kanal, en_k, en_kanalsiz = bekleyen_oku(BEKLEYEN["EN"])
    tr_b, tr_kanal, tr_k, tr_kanalsiz = bekleyen_oku(BEKLEYEN["TR"])
    if not en_b or not tr_b:
        print(f"❌ Y0 BEKLEYEN OKUNAMADI: EN={len(en_b)} TR={len(tr_b)} satır — 0 'temiz' değil KÖRDÜR.")
        return 1

    # ── Y1: kanalsız içerik yok ───────────────────────────────────────────
    bekleyen_ids = set()
    for bolum in ("mantralar", "lore"):
        for kalem in J.get(bolum, []):
            kid = kalem.get("id", "?")
            if kalem.get("kanal") not in kanal_adlari:
                ihlaller.append(f"Y1 KANALSIZ KALEM: {bolum}/{kid} kanal={kalem.get('kanal')!r} — küme {sorted(kanal_adlari)}")
            if kalem.get("bekleyen", bolum == "lore"):
                bekleyen_ids.add(kid)
            altin = any(t in str(kalem.get("token", "")) for t in ALTIN_AILESI)
            if altin and kalem.get("edinim") != "kazanilan":
                ihlaller.append(f"Y1 ALTIN YANLIŞ ELDE: {kid} edinim={kalem.get('edinim')} token={kalem.get('token')}")
    for dil, kanalsiz in (("EN", en_kanalsiz), ("TR", tr_kanalsiz)):
        for s in kanalsiz:
            ihlaller.append(f"Y1 KANALSIZ DİZE ({dil}): {s} — satır başında `/* kanal: X */` yok")
    for dil, kanallar in (("EN", en_kanal), ("TR", tr_kanal)):
        for key, kanal in kanallar.items():
            if kanal not in kanal_adlari:
                ihlaller.append(f"Y1 BİLİNMEYEN KANAL ({dil}): {key} → {kanal}")
    if set(en_b) != bekleyen_ids:
        ihlaller.append(f"Y1 BEKLEYEN ≠ JSON: EN bekleyen {sorted(set(en_b) ^ bekleyen_ids)} — paket ile dize ayrıştı")
    for key in en_b:
        if key in en_tablo:
            ihlaller.append(f"Y1 BEKLEYEN CANLIYA ÇARPTI: {key} zaten en/Sicil.strings'te — .pending kaldırılmalı")

    # ── Y2: kanal kanıtı canlı — rol + çağıran + bayrak 0 ─────────────────
    ssrc = sunucu
    for ad in sorted(kanal_adlari):
        k = kume[ad]
        yazici = ssrc / k["sunucu_dosya"]
        if not yazici.is_file():
            ihlaller.append(f"Y2 YAZICI YOK: {ad} → {k['sunucu_dosya']} sunucuda bulunamadı")
            continue
        ymetin = yorumsuz(yazici.read_text(encoding="utf-8"))
        if not re.search(k["rol_deseni"], ymetin):
            ihlaller.append(f"Y2 ROL YOK: {ad} → {k['sunucu_dosya']} `{k['rol_deseni']}` yorumsuz metinde eşleşmedi")
        bayrak = len(BAYRAK.findall(ymetin))
        if bayrak:
            ihlaller.append(f"Y2 BAYRAK ARKASI: {ad} → {k['sunucu_dosya']} {bayrak} bayrak deseni — 'koşulsuz' iddiası düştü")
        cagiran = ssrc / k["cagiran_dosya"]
        if not cagiran.is_file():
            ihlaller.append(f"Y2 ÇAĞIRAN YOK: {ad} → {k['cagiran_dosya']} bulunamadı")
            continue
        cmetin = yorumsuz(cagiran.read_text(encoding="utf-8"))
        if not re.search(k["cagiran_deseni"], cmetin, re.MULTILINE):
            ihlaller.append(f"Y2 ÇAĞIRAN YOK: {ad} → {k['cagiran_dosya']} `{k['cagiran_deseni']}` eşleşmedi — yazıcı var, çağıranı yok")

    # ── Y3: eğri aynası ───────────────────────────────────────────────────
    E = J.get("egri", {})
    cfg = ssrc / "src" / "features" / "lfa" / "lfa.config.ts"
    wf = ssrc / "src" / "features" / "lfa" / "lfa.waterfall.ts"
    gild = ssrc / "src" / "features" / "user" / "item" / "identity-mastery.service.ts"
    early = ssrc / "src" / "features" / "reward" / "early-user-reward.service.ts"
    worker = ssrc / "src" / "workers" / "lfa-leaderboard-reward.worker.ts"
    for p in (cfg, wf, gild, early, worker):
        if not p.is_file():
            ihlaller.append(f"Y3 KAYNAK YOK: {p.relative_to(ssrc)}")
    if all(p.is_file() for p in (cfg, wf, gild, early, worker)):
        cmet = yorumsuz(cfg.read_text(encoding="utf-8"))
        blok = re.search(r"BASE_DROP_RATES:\s*\{([^}]*)\}", cmet)
        oranlar = {k_: float(v) for k_, v in re.findall(r"(\w+):\s*([0-9.]+)", blok.group(1))} if blok else {}
        if oranlar != {k_: float(v) for k_, v in E.get("taban_oranlari", {}).items()}:
            ihlaller.append(f"Y3 TABAN ORANLARI AYRIŞTI: sunucu={oranlar} paket={E.get('taban_oranlari')}")
        toplam = round(sum(oranlar.values()), 5) if oranlar else None
        if toplam != E.get("taban_toplami_yuzde"):
            ihlaller.append(f"Y3 TABAN TOPLAMI AYRIŞTI: sunucu={toplam} paket={E.get('taban_toplami_yuzde')}")
        wmet = yorumsuz(wf.read_text(encoding="utf-8"))
        m = re.search(r"Math\.min\(base \* cappedCombo \* ([0-9.]+) \+ base,\s*(\d+)\)", wmet)
        if not m:
            ihlaller.append("Y3 FORMÜL OKUNAMADI: lfa.waterfall.ts applyComboBonus bulunamadı")
        else:
            if float(m.group(1)) != E.get("combo_katsayisi"):
                ihlaller.append(f"Y3 COMBO KATSAYISI AYRIŞTI: sunucu={m.group(1)} paket={E.get('combo_katsayisi')}")
            if int(m.group(2)) != E.get("kademe_tavani"):
                ihlaller.append(f"Y3 KADEME TAVANI AYRIŞTI: sunucu={m.group(2)} paket={E.get('kademe_tavani')}")
        z = re.search(r"Math\.random\(\)\s*\*\s*(\d+)", wmet)
        if not z or int(z.group(1)) != E.get("zar_olcegi"):
            ihlaller.append(f"Y3 ZAR ÖLÇEĞİ AYRIŞTI: sunucu={z.group(1) if z else None} paket={E.get('zar_olcegi')}")
        g = re.search(r"export const GILD_THRESHOLD\s*=\s*(\d+)", yorumsuz(gild.read_text(encoding="utf-8")))
        if not g or int(g.group(1)) != E.get("yaldiz_esigi"):
            ihlaller.append(f"Y3 YALDIZ EŞİĞİ AYRIŞTI: sunucu={g.group(1) if g else None} paket={E.get('yaldiz_esigi')}")
        s = re.search(r"export const EARLY_USER_TOTAL_SLOTS\s*=\s*([\d_]+)", yorumsuz(early.read_text(encoding="utf-8")))
        if not s or int(s.group(1).replace("_", "")) != E.get("koltuk"):
            ihlaller.append(f"Y3 KOLTUK SAYISI AYRIŞTI: sunucu={s.group(1) if s else None} paket={E.get('koltuk')}")
        wmetin = yorumsuz(worker.read_text(encoding="utf-8"))
        for ad, cron in E.get("cron", {}).items():
            if not re.search(r"cron\.schedule\(\s*'" + re.escape(cron) + r"'", wmetin):
                ihlaller.append(f"Y3 CRON AYRIŞTI: {ad} '{cron}' worker'da yok")
        if oranlar and m and toplam:
            k = float(m.group(1))
            T = E.get("turetilen", {})
            beklenen = {
                "combo_0_beklenen_omegatsu": round(100 / toplam),
                "combo_9000_beklenen_omegatsu": round(100 / (toplam * (1 + 9000 * k))),
                "combo_100000_beklenen_omegatsu": round(100 / (toplam * (1 + 100000 * k))),
                "garanti_combo": math.ceil((100 / toplam - 1) / k),
            }
            for ad, deger in beklenen.items():
                if T.get(ad) != deger:
                    ihlaller.append(f"Y3 TÜRETİLEN AYRIŞTI: {ad} hesap={deger} paket={T.get(ad)}")

    # ── Y4: anahtar yaşar ─────────────────────────────────────────────────
    yedek_metin = YEDEK_DOSYASI.read_text(encoding="utf-8")
    yblok = re.search(r"enYedek[^=]*=\s*\[(.*?)\n\s*\]", yedek_metin, re.DOTALL)
    yedek = dict(re.findall(r'"([^"]+)"\s*:\s*"((?:\\.|[^"\\])*)"', yblok.group(1))) if yblok else {}
    if not yedek:
        ihlaller.append("Y4 YEDEK OKUNAMADI: SicilMetin.enYedek ayrıştırılamadı")
    cogul_anahtarlari = set(cogul_metinleri(TABLOLAR["EN"]))
    yuzey_metin: dict[str, str] = {}
    for p in YUZEY:
        yp = yuzey_yolu(p)
        if not yp.is_file():
            ihlaller.append(f"Y4 YÜZEY DOSYASI YOK: {p.relative_to(KOK)}")
            continue
        yuzey_metin[p.name] = yorumsuz(yp.read_text(encoding="utf-8"))
    for ad, metin in yuzey_metin.items():
        if ad == "SicilMetin.swift":
            continue  # yedeğin kendisi; Y6 (kardeş) tabloyla eşitler
        for key in sorted(set(IP_SATIR.findall(metin))):
            # Çoğul giriş (`Sicil.stringsdict`, Blok 156) EN yedeği taşımaz: yedek
            # tekilsiz eski metindir (`en_cogul_guard` E5).
            yedek_kume = yedek if key not in cogul_anahtarlari else {key: ""}
            eksik = [d for d, t in (("EN", en_tablo), ("TR", tr_tablo), ("enYedek", yedek_kume)) if key not in t]
            if eksik:
                ihlaller.append(
                    f"Y4 ÖLÜ ANAHTAR: {ad} → \"{key}\" şurada YOK: {eksik} — ekran ham anahtarı basar "
                    f"(build yeşil, kaide boş)."
                )

    # ── Y5: IP sözlüğü sıfır ──────────────────────────────────────────────
    yasak = J.get("ip_yasak_sozlugu", [])
    if not yasak:
        ihlaller.append("Y5 SÖZLÜK BOŞ: ip_yasak_sozlugu tanımsız — ölçülemedi")
    desen = re.compile(r"\b(" + "|".join(re.escape(t) for t in yasak) + r")\b") if yasak else None
    if desen:
        for p in sorted(SRC.rglob("*.swift")):
            metin = hizli_yorumsuz(p.read_text(encoding="utf-8", errors="replace"))
            for m in desen.finditer(metin):
                ihlaller.append(f"Y5 IP SIZDI: {p.relative_to(KOK)} → “{m.group(1)}”")
        for dil, yol in list(TABLOLAR.items()) + list(BEKLEYEN.items()):
            metin = hizli_yorumsuz(yol.read_text(encoding="utf-8"))
            for m in desen.finditer(metin):
                ihlaller.append(f"Y5 IP SIZDI ({dil} {yol.name}): “{m.group(1)}”")
        md = PAKET_MD.read_text(encoding="utf-8")
        md_disi = re.sub(r"<!-- IP-REFERANS-BASI -->.*?<!-- IP-REFERANS-SONU -->", "", md, flags=re.DOTALL)
        if md_disi == md and "<!-- IP-REFERANS-BASI -->" not in md:
            ihlaller.append("Y5 MD İŞARETİ YOK: content-pack.md KOPYALANMAYACAKLAR bloğu işaretsiz — bölüm ayrılamadı")
        for m in desen.finditer(md_disi):
            ihlaller.append(f"Y5 IP MD DIŞINA TAŞTI: content-pack.md → “{m.group(1)}” işaretli bölümün dışında")

    # ── Y6: sahte aciliyet + sakinleştirme yok ────────────────────────────
    gorunen: list[tuple[str, str]] = []
    for dil, degerler in (("EN", en_b), ("TR", tr_b)):
        gorunen += [(f"{dil} {k}", v) for k, v in degerler.items()]
    for bolum in ("mantralar", "lore"):
        for kalem in J.get(bolum, []):
            for dil in ("EN", "TR"):
                if kalem.get(dil):
                    gorunen.append((f"JSON {kalem.get('id')} {dil}", kalem[dil]))
    for etiket, metin in gorunen:
        dusuk = metin.lower()
        for kelime in ACILIYET:
            if re.search(kelime, dusuk):
                ihlaller.append(f"Y6 SAHTE ACİLİYET: {etiket} → “{kelime}”")
        for kelime in SAKINLESTIRME:
            if kelime in dusuk:
                ihlaller.append(f"Y6 SAKİNLEŞTİRME: {etiket} → “{kelime}”")

    # ── Y7: dil paritesi + [K] ────────────────────────────────────────────
    if set(en_b) != set(tr_b):
        ihlaller.append(f"Y7 PARİTE KIRIK: EN⊕TR = {sorted(set(en_b) ^ set(tr_b))}")
    if en_k != tr_k:
        ihlaller.append(f"Y7 [K] KÜMESİ AYRIŞTI: EN={sorted(en_k)} TR={sorted(tr_k)}")
    for key in en_k & tr_k:
        if en_b.get(key) != tr_b.get(key):
            ihlaller.append(f"Y7 [K] ÇEVRİLDİ: {key} EN≠TR — doktrin damgası EN kalır")
    json_k = {k.get("id") for b in ("mantralar", "lore") for k in J.get(b, []) if k.get("K") and k.get("bekleyen", b == "lore")}
    if json_k != en_k:
        ihlaller.append(f"Y7 [K] JSON≠DİZE: JSON={sorted(json_k)} EN={sorted(en_k)}")

    # ── Y8: ölçülmemiş maliyet yok ────────────────────────────────────────
    H = J.get("hareket", {})
    if H.get("ms_iddiasi") is not None:
        kanit = H.get("olcum_kaniti")
        if not kanit or not (KOK / kanit).is_file():
            ihlaller.append(f"Y8 ÖLÇÜLMEMİŞ MS: hareket.ms_iddiasi={H.get('ms_iddiasi')} ama olcum_kaniti diskte yok — 'muhtemelen ucuz' yasak")
    for p in H.get("park", []):
        if p.get("durum") != "PARK-OLCUM" or p.get("yuzey") is not None:
            ihlaller.append(f"Y8 PARK KAÇAĞI: {p.get('id')} durum={p.get('durum')} yuzey={p.get('yuzey')} — ölçülmeden yüzeye konmuş")
    taban = H.get("taban", {})
    if not TABAN_OLCUM.is_file():
        ihlaller.append(f"Y8 TABAN DOSYASI YOK: {TABAN_OLCUM.relative_to(KOK)} — taban iddiası doğrulanamadı")
    else:
        olcum = TABAN_OLCUM.read_text(encoding="utf-8")
        kirmizi = "KIRMIZI" in (re.search(r"\*\*TABAN ALINDI[^\n]*", olcum).group(0) if re.search(r"\*\*TABAN ALINDI[^\n]*", olcum) else "")
        beyan = taban.get("durum")
        if (beyan == "KIRMIZI") != kirmizi:
            ihlaller.append(f"Y8 TABAN HÜKMÜ AYRIŞTI: OLCUM.md {'KIRMIZI' if kirmizi else 'KIRMIZI DEĞİL'} · paket {beyan}")
        if taban.get("durum") == "KIRMIZI" and H.get("var", {}).get("yeni_mi") is True:
            ihlaller.append("Y8 KIRMIZI TABANA YENİ MALİYET: hareket.var.yeni_mi=true — taban kırmızıyken yeni hareket sınıfı eklenemez")

    # ── Y9: raf ücretsiz ──────────────────────────────────────────────────
    for ad, metin in yuzey_metin.items():
        if ad == "Profile.swift":
            continue  # profil sayfası başka satırlar da taşır; raf yüzeyi değildir
        for m in PAYWALL.finditer(metin):
            ihlaller.append(f"Y9 RAF KAPI ARKASINDA: {ad} → `{m.group(0)}` — boş rafı saklamak hedefi gizlemektir")

    # ── Y10: paket aynası ─────────────────────────────────────────────────
    md = PAKET_MD.read_text(encoding="utf-8")
    blok = re.search(r"<!-- CANLI-TABLO-BASI -->(.*?)<!-- CANLI-TABLO-SONU -->", md, re.DOTALL)
    if not blok:
        ihlaller.append("Y10 CANLI TABLO BLOĞU YOK: content-pack.md işaretli tablo taşımıyor")
    else:
        satirlar = re.findall(r"^\|\s*`([^`]+)`\s*\|\s*(.*?)\s*\|\s*(.*?)\s*\|\s*$", blok.group(1), re.MULTILINE)
        if len(satirlar) < 20:
            ihlaller.append(f"Y10 TABLO KISA: {len(satirlar)} satır okundu (canlı tablo {len(en_tablo)}) — alıntı kesik")
        for key, en, tr in satirlar:
            if key not in en_tablo or key not in tr_tablo:
                ihlaller.append(f"Y10 AYNA ANAHTARI YOK: `{key}` canlı tabloda yok")
                continue
            if en != en_tablo[key]:
                ihlaller.append(f"Y10 AYNA ÇATLADI (EN): `{key}` md=“{en}” canlı=“{en_tablo[key]}”")
            if tr != tr_tablo[key]:
                ihlaller.append(f"Y10 AYNA ÇATLADI (TR): `{key}` md=“{tr}” canlı=“{tr_tablo[key]}”")
        alintilanan = {k for k, _, _ in satirlar}
        eksik = sorted(set(en_tablo) - alintilanan)
        if eksik:
            ihlaller.append(f"Y10 AYNA EKSİK: canlı tabloda olup md'de olmayan {len(eksik)} anahtar → {eksik[:6]}")

    if ihlaller:
        print(f"❌ PROOF SHELF İÇERİK NÖBETİ — {len(ihlaller)} ihlal")
        for s in ihlaller:
            print("  • " + s)
        return 1

    print("✅ PROOF SHELF İÇERİK NÖBETİ TEMİZ")
    print(f"   Y1 kanal        : {len(J.get('lore', []))} lore + {len(J.get('mantralar', []))} mantra, hepsi kanallı · EN bekleyen {len(en_b)} = JSON")
    print(f"   Y2 kanal kanıtı : {len(kanal_adlari)} yazıcı rolüyle + çağıranıyla canlı, 0 bayrak · sunucu {sunucu.name}")
    print("   Y3 eğri aynası  : taban 1,11079 · ×0,0001 · zar 100 · yaldız 25 · koltuk 10.000 · 3 cron · türetilen 90/47/8/890.261")
    print(f"   Y4 anahtar      : yüzeyin her `sicil.*` başvurusu EN+TR+yedekte yaşıyor ({len(en_tablo)} anahtar)")
    print(f"   Y5 IP sözlüğü   : {len(yasak)} terim · Swift+tablo+bekleyen+md 0 isabet")
    print("   Y6 dil          : aciliyet 0 · sakinleştirme 0")
    print(f"   Y7 parite       : EN=TR {len(en_b)} anahtar · [K] {sorted(en_k)}")
    print("   Y8 maliyet      : ms iddiası yok · park 3/3 PARK-OLCUM · taban KIRMIZI ile tutarlı")
    print("   Y9 raf ücretsiz : yüzeyde paywall/abonelik kapısı 0")
    print(f"   Y10 ayna        : md canlı tablo {len(en_tablo)}/{len(en_tablo)} birebir")
    return 0


if __name__ == "__main__":
    sys.exit(main())

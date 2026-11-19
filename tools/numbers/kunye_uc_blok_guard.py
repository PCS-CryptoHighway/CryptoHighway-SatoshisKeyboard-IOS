#!/usr/bin/env python3
"""
KÜNYE — ÜÇ BLOK NÖBETİ — künye bir REKLAMA geri çökmesin (2026-09-10 · 21.6 · item-ailesi)

═══ NE KORUYOR ═══════════════════════════════════════════════════════════════
Referansta bir eşyanın künyesi bir SÖZLEŞMEDİR: ne yaptığı, kilitli olanın
şartı ve karşılığı aynı kartta, sayıyla yazılıdır. Bizim künyemiz üç bloktur:
  ① IN PLAY   — metin elle yazılmaz, SUNUCU DALINDAN türer; dalı olmayan eşya
                 stat cümlesi BASMAZ (dürüst sessizlik).
  ② THE LADDER — dört basamak sırayla; kilitli olan silinmez, ŞARTIYLA durur;
                 sıradaki basamağın sayıları Reforge önizlemesinden OKUNUR.
  ③ IN HAND   — kaç kopya, yakılırsa ne olur, hangi sette yeri var, ve
                 daha fazlası NEREDEN gelir (kanal).
Bu tasarım bir avuç kurala dayanır ve her biri derlemeyi bozmadan sessizce
kırılabilir: bir `Button` künyeyi vitrine çevirir, bir `brandGold` kazanılmış
ile satın alınmışı aynı dile sokar, bir `EmptyView()` kilitli basamağı
gizler, bir `.animation(` ölçülmemiş maliyeti içeri sokar, bir `.font(.system
(size:` künyeyi "Daha Büyük Metin" ayarına sağır eder. Bu nöbet ON ÜÇ yasa
çiviler:

  Y1  · DAL AYNASI            — `KunyeEtkiDali` kümesi sunucunun `ITEM_BLUEPRINTS`
                                anahtarlarıyla BİREBİR; ve sekiz kodun sekizi
                                sunucuda İŞLEYEN bir satır taşır (rol, varlık değil).
  Y2  · KANALSIZ İÇERİK YOK   — tablodaki her kalem kapalı kümeden kanal taşır;
                                kanalın sunucu ROLÜ canlı; künye ③'te kanal
                                satırını ÇİZER ve adlar `KokenKanali.ad` /
                                Sicil tablosuyla AYNI (ikinci sözlük yok).
  Y3  · SUNUCU-ÇAPA SAYILARI  — `KunyeSunucuCapasi` sabitleri sunucu literaliyle
                                sayıca eşit (50 · 5 · 5 · 11010 · 10).
  Y4  · MERDİVEN TAM          — dört basamak, sırayla; kilitli basamak
                                `state.after` şartıyla; `EmptyView()` yok.
  Y5  · SAYI OKUNUR, ÜRETİLMEZ— önizleme düşerse `.sessiz` → `ladder.silent`;
                                dosyada şans/bedel HESAPLANMAZ.
  Y6  · KAZANILAN ≠ SATIN ALINAN — künyede `brandGold` SIFIR; kilitli basamak
                                nötr token; kanıt altını yalnız `KokenHucresi`
                                ve yalnız `rozetBasar` arkasında.
  Y7  · SİCİL, VİTRİN DEĞİL   — `Button`/tap/satış sembolü yok; Reforge'a
                                yalnız `getPreview` (salt-okur), `refine(` yok.
  Y8  · AYNA                  — `KunyeMetin.enYedek` ≡ `en.lproj/Kunye.strings`;
                                TR anahtar kümesi aynı; [K] satırlar TR'de de EN;
                                yer tutucu sayıları eşit; koddaki her anahtar tabloda.
  Y9  · ÖLÇÜLMEMİŞ HAREKET GİRMEZ — `ÖLÇÜM BORCU` kayıtlı + animasyon sıfır;
                                ham `withAnimation(.easeInOut…)` koşulsuz yasak.
  Y10 · SAHTE ACİLİYET YOK    — geri sayım / son şans / süre dili yok (EN+TR).
  Y11 · MONTE + TEK GRAMER    — `ItemStageView` künyeyi ÇİZER (ölü varış yok) ve
                                ikinci bir "ne yapar" hücresi (`statMetni(`) çizmez.
  Y12 · DİNAMİK TİP           — künyede sabit punto sitesi SIFIR (semantik stil).
  Y14 · KARAR 133 (b, d)      — Copy Scroll malzemedir: consumable'ın üç dalı
                                (`effect` · `ladder` · `hand.burn.spent`) Copy Scroll'da
                                `KunyeCopyScroll.anahtar` ile `.material` eşine düşer ve
                                o satırlar «TÜKETİLİR / USED UP» der; Gold/Boost `.spent`
                                «harcanır / Spent» kalır; `hand.burn.material` ve
                                `.none` «yak-/burn» taşımaz (yak- yalnız korunan hedef).
  Y13 · OKUMA, KAPI DEĞİL     — bloklar VoiceOver'a TEK öğe (`.combine`) — göz
                                ne görüyorsa kulak onu duyar.

═══ VAKUM KORUMASI ═══════════════════════════════════════════════════════════
[[feedback_vakum_basari]]: aracın başarısızlığı başarısıyla aynı şekle sahip
olamaz. Bütün çapalar (künye · metin kapısı · sahne · köken hücresi · EN · TR
· Sicil TR · içerik tablosu · on sunucu dosyası) ÖNCE aranır; biri yoksa çıkış
2. Dize sayısı ölçülür (sıfır dize = `all([])` tuzağı → çıkış 2). Ölçülen her
gövde (`KunyeEtkiDali` · `KunyeSunucuCapasi` · `basamakSatiri` · `eldeBlogu` ·
`merdivenSatirlari` · `onizlemeSatirlari` · `bottomPanel`) ayrıştırılamazsa
çıkış 2. Her metin ölçümü YORUM SÖKÜLMÜŞ kaynakta yapılır
([[feedback_yorum_kodu_taklit_eder]]) — bu dosyanın kendi gerekçe yorumları
yasak sembolleri BİZZAT alıntılar.

═══ KOPYA AĞAÇ ═══════════════════════════════════════════════════════════════
`KUNYE_KOK=<dizin>` verilirse iOS dosyaları o kökten okunur; mutasyon sınavı
(`kunye_uc_blok_mutasyon.py`) canlı ağaca yazmaz. Sunucu yolu her zaman canlı
(kusak-0 worktree'si).

Kullanım:  python3 tools/numbers/kunye_uc_blok_guard.py
Çıkış   :  0 yeşil · 1 ihlal · 2 vakum
"""

from __future__ import annotations

import json
import os
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "ortak"))
from kaynak import strings_kayitlari, yorumsuz  # noqa: E402
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

_VARSAYILAN_KOK = pathlib.Path(__file__).resolve().parents[2]
IOS_KOK = pathlib.Path(os.environ.get("KUNYE_KOK") or _VARSAYILAN_KOK)
SRV_KOK = ortak_kok("ev")

KUNYE = IOS_KOK / "CryptoHighway/Components/Inventory/KunyeUcBlok.swift"
METIN = IOS_KOK / "CryptoHighway/Components/Inventory/KunyeMetin.swift"
SAHNE = IOS_KOK / "CryptoHighway/View/Main/Profile/ProfileSubViews/ItemStageView.swift"
KOKEN = IOS_KOK / "CryptoHighway/Components/Inventory/KokenKapisi.swift"
EN = IOS_KOK / "CryptoHighway/Localization/en.lproj/Kunye.strings"
TR = IOS_KOK / "CryptoHighway/Localization/tr.lproj/Kunye.strings"
SICIL_TR = IOS_KOK / "CryptoHighway/Localization/tr.lproj/Sicil.strings"
SICIL_EN = IOS_KOK / "CryptoHighway/Localization/en.lproj/Sicil.strings"
ICERIK = IOS_KOK / "ContentPacks/kunye/kunye-icerik.json"

BLUEPRINT = SRV_KOK / "src/features/items/item.blueprint.ts"
LFA_SERVICE = SRV_KOK / "src/features/lfa/lfa.service.ts"
DEPLOY = SRV_KOK / "src/features/leverage/deployment/deployment.service.ts"
REFINE = SRV_KOK / "src/features/refinement/refinement.service.ts"
REDIS = SRV_KOK / "src/features/lfa/lfa.redis.ts"
WORKER = SRV_KOK / "src/workers/lfa-leaderboard-reward.worker.ts"

ONEK = "kunye."
K_ANAHTARLAR = ("kunye.mantra", "kunye.ladder.range.max")   # doktrin/tier damgası — çevrilmez
KANAL_ANAHTARI = "kunye.hand.more"
KANAL_ANAHTARI_CONS = "kunye.hand.more.consumable"

# ── Y1 · dalın ROLÜ — sunucuda İŞLEYEN satır (varlık değil, rol) ─────────────
DAL_ROLU = {
    "ATACK_MASTER":    (LFA_SERVICE, "itemCode === 'ATACK_MASTER'", "appliedCombo += effects.comboDamageBonus"),
    "APS_MASTER":      (LFA_SERVICE, "itemCode === 'APS_MASTER'", "effects.cpsMasterLimit = Math.max"),
    "OMEGATSU_MASTER": (LFA_SERVICE, "itemCode === 'OMEGATSU_MASTER'", "effects.mugetsuMultiplier = Math.max(effects.mugetsuMultiplier, level)"),
    "FIRE_MASTER":     (LFA_SERVICE, "itemCode === 'FIRE_MASTER'", "effects.fireStackLimit = Math.max"),
    "PRISM_REFRACTOR": (LFA_SERVICE, "itemCode === 'PRISM_REFRACTOR'", "effects.phaseMultiplierBonus += level"),
    # KARAR 66 (2026-10-07, Server `sk-u1u5-ekonomi`): Ultimate bonusu sanal $
    # yerine GOLD öder → dalın rolü `goldBonusPercent`. Eski satır geri gelirse
    # (sanal $'ı çarpan dal) künye yine yalan söyler: rol yeni satırdır.
    "ULTIMATE_MASTER": (LFA_SERVICE, "itemCode === 'ULTIMATE_MASTER'", "effects.goldBonusPercent += stats.usdMultiplier"),
    "KEYBOARD":        (DEPLOY, "resolveKeyboardMultiplier", "KEYBOARD_REQUIRED"),
    "REFINE_MASTER":   (REFINE, "REFINE_FIRE_ITEM_CODE = 'REFINE_MASTER'", "REFINE_MASTER_INSUFFICIENT"),
}

# ── Y3 · sunucu-çapa sayıları: (Swift adı, sunucu dosyası, sunucu deseni) ───
CAPALAR = (
    ("esitSeviyeBonusu",    REFINE, r"EQUAL_LEVEL_BONUS\s*=\s*(\d+)"),
    ("scrollBasinaSans",    REFINE, r"BOOST_CHANCE_PER_SCROLL\s*=\s*(\d+)"),
    ("azamiScroll",         REFINE, r"MAX_BOOST_SCROLLS\s*=\s*(\d+)"),
    ("azamiKlavyeSeviyesi", DEPLOY, r"MAX_KEYBOARD_LEVEL\s*=\s*(\d+)"),
    ("fazTabani",           REDIS,  r"phaseBaseMul\s*=\s*(\d+)n"),
)

# ── Y7 · satış / kapı sembolleri ─────────────────────────────────────────────
KAPI_SEMBOLLERI = ("Button", "onTapGesture", ".gesture(", "StoreKit", "productId",
                   "PurchaseViewModel", "priceGold", "paywall", "offerRail",
                   ".refine(", "BuyItemSheet", "purchase(")

# ── Y9 · hareket ─────────────────────────────────────────────────────────────
BORC_CAPASI = "ÖLÇÜM BORCU"
HAREKET_SEMBOLLERI = ("withAnimation", ".animation(", "repeatForever", "RDLMotion",
                      "Animation.", ".transition(")
HAM_KACAK = re.compile(r"withAnimation\(\s*\.(?:easeInOut|easeOut|easeIn|linear)\s*\(")

# ── Y10 · sahte aciliyet sözlüğü (EN + TR) ───────────────────────────────────
ACELE = (
    "last chance", "son şans", "hurry", "acele", "expires", "süresi dolu",
    "süresi doluyor", "ends in", "bitiyor", "countdown", "geri sayım",
    "limited time", "sınırlı süre", "only today", "sadece bugün",
    "before it's gone", "kaçırma", "tükeniyor", "son gün",
)

# ── Y12 · sabit punto kalıbı (dinamik_tip_guard ile AYNI kalıp) ─────────────
SABIT_PUNTO = re.compile(r"\.font\(\.(?:system\(size:|inter\()")
SEMANTIK = re.compile(r"\.font\(\.system\(\s*(?:deger\s*\?\s*)?\.(?:caption2?|footnote|body|subheadline|callout)")

YER_TUTUCU = re.compile(r"%@|%%")


def _govde(kod: str, desen: re.Pattern) -> str | None:
    """Bir bildirimin süslü parantez gövdesi (denk parantez sayımı)."""
    m = desen.search(kod)
    if not m:
        return None
    bas = kod.find("{", m.end() - 1)
    if bas == -1:
        return None
    d = 0
    for j in range(bas, len(kod)):
        if kod[j] == "{":
            d += 1
        elif kod[j] == "}":
            d -= 1
            if d == 0:
                return kod[bas:j + 1]
    return None


def _yedek_sozlugu(metin_kodu: str) -> dict:
    """`KunyeMetin.enYedek` sözlüğü — KÖŞELİ parantez literali, süslü değil.

    ⚠ İlk yazım `_govde` (süslü sayaç) ile kesmeye kalktı ve sözlük yerine
    bir sonraki fonksiyonun gövdesini okudu: 0 kayıt → vakum. Denk KÖŞELİ
    parantez sayımıyla kesilir; dize içindeki `[` sayılmaz.
    """
    m = re.search(r"static\s+let\s+enYedek\s*:\s*\[String:\s*String\]\s*=\s*\[", metin_kodu)
    if not m:
        return {}
    bas = m.end() - 1
    d, dize, kacis = 0, False, False
    son = -1
    for j in range(bas, len(metin_kodu)):
        c = metin_kodu[j]
        if dize:
            if kacis:
                kacis = False
            elif c == "\\":
                kacis = True
            elif c == '"':
                dize = False
            continue
        if c == '"':
            dize = True
        elif c == "[":
            d += 1
        elif c == "]":
            d -= 1
            if d == 0:
                son = j
                break
    if son == -1:
        return {}
    govde = metin_kodu[bas:son + 1]
    return {a: v for a, v in re.findall(r'"((?:[^"\\]|\\.)*)"\s*:\s*"((?:[^"\\]|\\.)*)"', govde)}


def main() -> int:
    # ═══ VAKUM KAPISI ════════════════════════════════════════════════════════
    for ad, p in (("künye", KUNYE), ("metin kapısı", METIN), ("sahne", SAHNE),
                  ("köken hücresi", KOKEN), ("EN tablosu", EN), ("TR tablosu", TR),
                  ("Sicil TR tablosu", SICIL_TR), ("Sicil EN tablosu", SICIL_EN), ("içerik tablosu", ICERIK),
                  ("sunucu blueprint", BLUEPRINT), ("sunucu LFA servisi", LFA_SERVICE),
                  ("sunucu deployment", DEPLOY), ("sunucu refinement", REFINE),
                  ("sunucu lfa.redis", REDIS), ("sunucu sıralama ödül işçisi", WORKER)):
        if not p.exists():
            print(f"🔴 VAKUM: {ad} yok — {p}")
            print("   'Kural ihlali yok' ile 'dosyayı bulamadım' AYRI şeylerdir.")
            return 2

    kunye_ham = KUNYE.read_text(encoding="utf-8")
    kunye = yorumsuz(kunye_ham)
    metin = yorumsuz(METIN.read_text(encoding="utf-8"))
    sahne = yorumsuz(SAHNE.read_text(encoding="utf-8"))
    koken = yorumsuz(KOKEN.read_text(encoding="utf-8"))
    en = {k: v for k, v in strings_kayitlari(EN.read_text(encoding="utf-8")).items() if k.startswith(ONEK)}
    tr = {k: v for k, v in strings_kayitlari(TR.read_text(encoding="utf-8")).items() if k.startswith(ONEK)}
    sicil_tr = strings_kayitlari(SICIL_TR.read_text(encoding="utf-8"))
    try:
        icerik = json.loads(ICERIK.read_text(encoding="utf-8"))
    except json.JSONDecodeError as e:
        print(f"🔴 VAKUM: içerik tablosu JSON olarak okunamadı — {e}")
        return 2

    if len(en) < 30:
        print(f"🔴 VAKUM: EN tablosunda `{ONEK}*` kayıt sayısı {len(en)} (<30) — boş kümede her iddia doğrudur.")
        return 2

    dal_govdesi = _govde(kunye, re.compile(r"enum\s+KunyeEtkiDali\s*:"))
    capa_govdesi = _govde(kunye, re.compile(r"enum\s+KunyeSunucuCapasi\s*\{"))
    basamak_govdesi = _govde(kunye, re.compile(r"func\s+basamakSatiri\s*\("))
    elde_govdesi = _govde(kunye, re.compile(r"var\s+eldeBlogu\s*:\s*some\s+View\s*\{"))
    merdiven_satirlari = _govde(kunye, re.compile(r"var\s+merdivenSatirlari\s*:\s*\[KunyeSatir\]\s*\{"))
    onizleme_govdesi = _govde(kunye, re.compile(r"func\s+onizlemeSatirlari\s*\("))
    kabuk_govdesi = _govde(kunye, re.compile(r"func\s+kabuk\s*\("))
    okuyucu_govdesi = _govde(kunye, re.compile(r"final\s+class\s+KunyeMerdivenOkuyucu\s*:"))
    panel_govdesi = _govde(sahne, re.compile(r"var\s+bottomPanel\s*:\s*some\s+View\s*\{"))
    band_govdesi = _govde(sahne, re.compile(r"var\s+sicilBandi\s*:\s*some\s+View\s*\{"))
    hucre_govdesi = _govde(koken, re.compile(r"struct\s+KokenHucresi\s*:\s*View\s*\{"))
    for ad, g in (("KunyeEtkiDali", dal_govdesi), ("KunyeSunucuCapasi", capa_govdesi),
                  ("basamakSatiri", basamak_govdesi), ("eldeBlogu", elde_govdesi),
                  ("merdivenSatirlari", merdiven_satirlari), ("onizlemeSatirlari", onizleme_govdesi),
                  ("kabuk", kabuk_govdesi), ("KunyeMerdivenOkuyucu", okuyucu_govdesi),
                  ("ItemStageView.bottomPanel", panel_govdesi), ("ItemStageView.sicilBandi", band_govdesi),
                  ("KokenHucresi", hucre_govdesi)):
        if g is None:
            print(f"🔴 VAKUM: `{ad}` gövdesi ayrıştırılamadı — yasa ölçülecek kaynağı bulamadı.")
            return 2

    ihlal: list[str] = []

    # ═══ Y1 · DAL AYNASI ═════════════════════════════════════════════════════
    swift_dallar = set(re.findall(r'case\s+\w+\s*=\s*"([A-Z_]+)"', dal_govdesi))
    bp = yorumsuz(BLUEPRINT.read_text(encoding="utf-8"))
    bp_govde = bp[bp.find("ITEM_BLUEPRINTS"):]
    sunucu_dallar = set(re.findall(r"^\s{2}([A-Z_]+):\s*\{", bp_govde, flags=re.M))
    if not sunucu_dallar:
        print("🔴 VAKUM: sunucu `ITEM_BLUEPRINTS` anahtarları ayrıştırılamadı.")
        return 2
    if swift_dallar != sunucu_dallar:
        ihlal.append(
            f"Y1 · dal kümesi ayrışmış — künye {sorted(swift_dallar)} ↔ sunucu {sorted(sunucu_dallar)}. "
            "Künye sunucunun dalını yankılar; eksik dal 'stat yok' der, fazla dal olmayan güç vaat eder.")
    for kod, (dosya, desen, isleyen) in DAL_ROLU.items():
        k = yorumsuz(dosya.read_text(encoding="utf-8"))
        if desen not in k or isleyen not in k:
            ihlal.append(
                f"Y1 · `{kod}` dalı sunucuda İŞLEMİYOR (`{desen}` / `{isleyen}` — {dosya.name}). "
                "Vaat edilen her satırın arkasında işleyen bir dal olmalı; yoksa künye yalan söyler.")

    # ═══ Y2 · KANALSIZ İÇERİK YOK ════════════════════════════════════════════
    kume = icerik.get("_kanal_kumesi", {})
    kanal_adlari = {k for k in kume if not k.startswith("_") and k != "aciklama"}
    tablo = icerik.get("tablo", [])
    if not tablo or not kanal_adlari:
        print("🔴 VAKUM: içerik tablosu boş ya da kanal kümesi yok — 'kanalsız içerik yok' ölçülemez.")
        return 2
    for kalem in tablo:
        kanallar = kalem.get("kanallar") or []
        if not kanallar:
            ihlal.append(f"Y2 · `{kalem.get('kod')}` KANALSIZ — kanalı olmayan içerik ÜRETİLMEZ.")
        for kn in kanallar:
            if kn not in kanal_adlari:
                ihlal.append(f"Y2 · `{kalem.get('kod')}` kapalı küme dışı kanal anıyor: `{kn}`.")
    for kn in sorted(kanal_adlari):
        tanim = kume[kn]
        if not isinstance(tanim, dict):
            continue
        for alt in (tanim, tanim.get("kayit"), tanim.get("mount"), tanim.get("oran")):
            if not isinstance(alt, dict) or "dosya" not in alt:
                continue
            p = SRV_KOK / alt["dosya"]
            if not p.exists():
                ihlal.append(f"Y2 · `{kn}` kanalının dosyası yok: {alt['dosya']} — bakılmayan yer yeşil sayılmaz.")
                continue
            k = yorumsuz(p.read_text(encoding="utf-8"))
            roller = alt.get("rol") if isinstance(alt.get("rol"), list) else [alt.get("rol")]
            for rol in roller:
                if rol and rol not in k:
                    ihlal.append(f"Y2 · `{kn}` kanalı sunucuda ROL olarak yok: `{rol}` ({alt['dosya']}).")
    if KANAL_ANAHTARI not in elde_govdesi or KANAL_ANAHTARI_CONS not in elde_govdesi:
        ihlal.append(
            "Y2 · künye ③ kanal satırını ÇİZMİYOR (`kunye.hand.more` / `.consumable` eldeBlogu gövdesinde yok) — "
            "sicil kanal söylemezse oyuncu kartı okur, nasıl çoğalacağını öğrenmez.")
    for tablo_adi, t in (("EN", en), ("TR", tr)):
        for a in (KANAL_ANAHTARI, KANAL_ANAHTARI_CONS):
            if not t.get(a):
                ihlal.append(f"Y2 · `{a}` {tablo_adi} tablosunda GEÇERLİ kayıt olarak yok.")
    # Blok 139: `KokenKanali.ad` = `SicilMetin.t(adKey)` — EN adlar Sicil EN tablosundan çözülür.
    ad_govdesi = _govde(koken, re.compile(r"var\s+ad\s*:\s*String\s*\{"))
    adkey_govdesi = _govde(koken, re.compile(r"var\s+adKey\s*:\s*String\s*\{"))
    sicil_en = strings_kayitlari(SICIL_EN.read_text(encoding="utf-8"))
    koken_adlari = ([sicil_en.get(k, "") for k in re.findall(r'return\s+"([^"]+)"', adkey_govdesi or "")]
                    if "SicilMetin.t(adKey)" in (ad_govdesi or "") else [])
    if len(koken_adlari) < 2:
        print("🔴 VAKUM: `KokenKanali.ad` sözlüğü ayrıştırılamadı — kanal adı paritesi ölçülemez.")
        return 2
    en_kanal = (en.get(KANAL_ANAHTARI) or "").upper()
    for ad in ("LFA DROP", "LEADERBOARD"):
        if ad in koken_adlari and ad not in en_kanal:
            ihlal.append(
                f"Y2 · EN kanal satırı `{ad}` adını anmıyor — `KokenKanali.ad` sözlüğüyle aynı ekranda "
                "ikinci bir sözlük doğar (T18: tek mekaniğe iki ad, iki mekanik gibi okunur).")
    tr_kanal = (tr.get(KANAL_ANAHTARI) or "").upper()
    for anahtar in ("sicil.line.drop", "sicil.line.rank"):
        ad_tr = (sicil_tr.get(anahtar) or "").upper()
        if ad_tr and ad_tr not in tr_kanal:
            ihlal.append(
                f"Y2 · TR kanal satırı Sicil tablosunun `{anahtar}` adını (`{ad_tr}`) anmıyor — "
                "Türkçe oyuncu aynı kanalı iki adla okur.")

    # ═══ Y3 · SUNUCU-ÇAPA SAYILARI ═══════════════════════════════════════════
    for swift_ad, dosya, desen in CAPALAR:
        m_s = re.search(r"static\s+let\s+" + swift_ad + r"\s*=\s*(\d+)", capa_govdesi)
        m_v = re.search(desen, yorumsuz(dosya.read_text(encoding="utf-8")))
        if not m_s or not m_v:
            print(f"🔴 VAKUM: `{swift_ad}` çapası Swift'te ya da sunucuda ({dosya.name}) ayrıştırılamadı.")
            return 2
        if int(m_s.group(1)) != int(m_v.group(1)):
            ihlal.append(
                f"Y3 · `{swift_ad}` = {m_s.group(1)} ↔ sunucu {m_v.group(1)} ({dosya.name}). "
                "Künye sunucunun sayısını YANKILAR; ayrışan sayı oyuncuya yanlış bedel/şans okutur.")
    # Rütbe dilimleri — REWARD_TABLE'ın aynası (dalsız eşyanın kilitli basamak şartı buradan yazılır).
    isci = yorumsuz(WORKER.read_text(encoding="utf-8"))
    sunucu_dilim = {t: (int(a), int(b)) for a, b, t in re.findall(
        r'rankStart:\s*(\d+),\s*rankEnd:\s*(\d+),\s*tierName:\s*"(Primal|Ancient|Paragon)"', isci)}
    swift_dilim = {t: (int(a), int(b)) for t, a, b in re.findall(
        r"static\s+let\s+rutbe(Primal|Ancient|Paragon)\s*:\s*\(Int,\s*Int\)\s*=\s*\((\d+),\s*(\d+)\)", capa_govdesi)}
    if len(sunucu_dilim) != 3 or len(swift_dilim) != 3:
        print(f"🔴 VAKUM: rütbe dilimleri ayrıştırılamadı — sunucu {sunucu_dilim} · künye {swift_dilim}.")
        return 2
    for t in ("Primal", "Ancient", "Paragon"):
        if sunucu_dilim[t] != swift_dilim[t]:
            ihlal.append(
                f"Y3 · rütbe dilimi `{t}` künyede {swift_dilim[t]} ↔ REWARD_TABLE {sunucu_dilim[t]}. "
                "Kilitli basamağın şartı tahtanın gerçek dilimini söylemek zorunda.")

    # ═══ Y4 · MERDİVEN TAM ═══════════════════════════════════════════════════
    m_b = re.search(r"static\s+let\s+basamaklar\s*:\s*\[ItemTier\]\s*=\s*\[([^\]]*)\]", kunye)
    if not m_b:
        print("🔴 VAKUM: `KunyeMerdiven.basamaklar` ayrıştırılamadı.")
        return 2
    basamaklar = re.findall(r"\.(\w+)", m_b.group(1))
    if basamaklar != ["standard", "paragon", "ancient", "primalAncient"]:
        ihlal.append(
            f"Y4 · merdiven eksik/sırasız: {basamaklar}. Dört basamak SIRAYLA durur; kilitli olan da listede.")
    if "ForEach(KunyeMerdiven.basamaklar" not in kunye:
        ihlal.append("Y4 · künye `KunyeMerdiven.basamaklar` üzerinde dönmüyor — basamakların bir kısmı çizim dışı kalabilir.")
    if "EmptyView()" in kunye:
        ihlal.append("Y4 · künyede `EmptyView()` var. Kilitli basamak GİZLENMEZ: tez, bir sonraki kilidin ŞARTIYLA görünür durmasıdır.")
    for anahtar, ne in (("kunye.ladder.state.after", "Reforge yolu olan eşyanın şartı"),
                        ("kunye.ladder.state.rank.band", "Reforge yolu OLMAYAN eşyanın şartı (tahta dilimi)"),
                        ("kunye.ladder.consumable", "consumable'ın merdivensizliği")):
        if anahtar not in kunye:
            ihlal.append(f"Y4 · `{anahtar}` künyede yok — {ne} yazılmıyor; kilit gösterilip şartı söylenmiyor.")
        for tablo_adi, t in (("EN", en), ("TR", tr)):
            if not t.get(anahtar):
                ihlal.append(f"Y4 · `{anahtar}` {tablo_adi} tablosunda yok.")
    if "reforgeYolu:" not in basamak_govdesi:
        ihlal.append(
            "Y4 · kilitli basamağın şartı Reforge yolunun VARLIĞINA göre seçilmiyor (`reforgeYolu:` yok) — "
            "dövülmeyen bir ada 'AFTER +9' demek oynanarak karşılanamaz bir şart yazmaktır.")

    # ═══ Y5 · SAYI OKUNUR, ÜRETİLMEZ ═════════════════════════════════════════
    m_sessiz = re.search(r"case\s+\.sessiz\s*:\s*\n?\s*return\s*\[([^\n]*)", merdiven_satirlari)
    if not m_sessiz or "kunye.ladder.silent" not in m_sessiz.group(1):
        ihlal.append(
            "Y5 · önizleme düştüğünde (`.sessiz`) künye `kunye.ladder.silent` demiyor — "
            "sunucu cevap vermezse ekran SUSAR, tahmin etmez.")
    if not re.search(r"if\s+case\s+\.failure\s*=\s*\w+\s*\{\s*self\?\.durum\s*=\s*\.sessiz", okuyucu_govdesi):
        ihlal.append("Y5 · okuyucu istek düşünce `.sessiz`e geçmiyor — düşen istek bir tahmine dönüşebilir.")
    if re.search(r"(?:baseChance|effectiveChance|p1xCost|goldCost)\s*[\+\-\*/]\s*\d|\d\s*[\+\-\*/]\s*(?:baseChance|effectiveChance|p1xCost|goldCost)", kunye):
        ihlal.append("Y5 · künye şans/bedel HESAPLIYOR — sayı önizlemeden OKUNUR, üretilmez.")
    for alan in ("p.p1xCost", "p.goldCost", "p.baseChance", "p.nextLevel", "p.refineFireRequired", "p.minSacrificeLevel"):
        if alan not in onizleme_govdesi:
            ihlal.append(f"Y5 · sözleşme satırı `{alan}` alanını okumuyor — sayı kaynağı önizleme olmaktan çıkmış.")
    # Nötr seviye sayı BASMAZ: "cap at 0" bir stat değil, bir yokluğun yanlış dilidir (ZeroLaw).
    if not re.search(r"if\s+notr\(level:\s*level\)\s*\{\s*return\s+KunyeMetin\.t\(\"kunye\.effect\.zero\"\)", kunye):
        ihlal.append(
            "Y5 · nötr seviyede (toplamsal 0 / çarpımsal 1) künye sayıyı stat gibi basıyor — `kunye.effect.zero` "
            "dalı yok. Sıfır bir güç değil bir yokluktur; dürüst eksiklik + yol yazılır.")

    # ═══ Y6 · KAZANILAN ≠ SATIN ALINAN ═══════════════════════════════════════
    altin = kunye.count("brandGold")
    if altin != 0:
        ihlal.append(
            f"Y6 · künyede `brandGold` {altin} kez geçiyor, SIFIR olmalı. Künye NÖTRDÜR; kanıt altını "
            "yalnız `KokenHucresi`de ve yalnız kazanılmış satırda doğar.")
    # X95 T5: nötr token rol adıyla yazılır (`rdlSolukIkincil` Pro'da `colorTextMutedDark2`, değer birebir).
    if "colorTextMutedDark2.opacity(0.35)" not in basamak_govdesi and "rdlSolukIkincil.opacity(0.35)" not in basamak_govdesi:
        ihlal.append(
            "Y6 · kilitli basamağın NÖTR tokenı (`colorTextMutedDark2.opacity(0.35)`) yok — kilitli basamak "
            "tier rengiyle çizilirse kazanılmamış olan kazanılmış görünür.")
    if "brandGold" not in hucre_govdesi or "rozetBasar" not in hucre_govdesi:
        ihlal.append(
            "Y6 · köken hücresi altını `rozetBasar` kapısının arkasında taşımıyor — sahnedeki tek altın "
            "kazanım kanıtıdır ve kapısı sunucu kafesinin aynasıdır.")

    # ═══ Y7 · SİCİL, VİTRİN DEĞİL ════════════════════════════════════════════
    for sembol in KAPI_SEMBOLLERI:
        if sembol in kunye:
            ihlal.append(
                f"Y7 · künyeye kapı/satış sembolü girmiş (`{sembol}`). Künye bir vitrin değil bir SİCİLDİR: "
                "içinde P1X harcatan hiçbir kapı olmaz; Reforge'a yalnız salt-okur önizleme sorulur.")
    if "getPreview(" not in kunye:
        ihlal.append("Y7 · künye Reforge önizlemesini (`getPreview(`) OKUMUYOR — merdiven sayısız kalır.")

    # ═══ Y8 · AYNA ═══════════════════════════════════════════════════════════
    yedek = _yedek_sozlugu(metin)
    if len(yedek) < 30:
        print(f"🔴 VAKUM: `KunyeMetin.enYedek` {len(yedek)} kayıt (<30) ayrıştırıldı.")
        return 2
    for a in sorted(set(yedek) | set(en)):
        if a not in en:
            ihlal.append(f"Y8 · `{a}` yedekte var, EN tablosunda YOK — iki kopya ayrışmış.")
        elif a not in yedek:
            ihlal.append(f"Y8 · `{a}` EN tablosunda var, yedekte YOK — tablo bundle'a ulaşmazsa ekranda anahtar adı görünür.")
        elif yedek[a] != en[a]:
            ihlal.append(f"Y8 · `{a}` yedek ↔ EN DEĞER farkı: `{yedek[a]}` ↔ `{en[a]}`.")
    for a in sorted(en):
        if a not in tr:
            ihlal.append(f"Y8 · `{a}` TR tablosunda yok (parite).")
            continue
        if len(YER_TUTUCU.findall(en[a])) != len(YER_TUTUCU.findall(tr[a])):
            ihlal.append(f"Y8 · `{a}` yer tutucu sayısı EN ↔ TR ayrışmış — canlı cihazda çökme sınıfı.")
    for a in sorted(tr):
        if a not in en:
            ihlal.append(f"Y8 · `{a}` TR tablosunda var, EN'de yok — yabancı anahtar.")
    for a in K_ANAHTARLAR:
        if a in en and a in tr and en[a] != tr[a]:
            ihlal.append(f"Y8 · [K] `{a}` TR'de çevrilmiş — doktrin/tier damgası EN kalır.")
    # `"kunye.effect." + rawValue` gibi ÖNEK literalleri anahtar değildir (nokta ile
    # biten literal atlanır); dinamik anahtarlar dal kümesinden türetilir.
    kod_anahtarlari = {a for a in re.findall(r'"(kunye\.[a-zA-Z.]+)"', kunye) if not a.endswith(".")}
    kod_anahtarlari |= {"kunye.effect." + k for k in swift_dallar}
    for a in sorted(kod_anahtarlari):
        if a not in en:
            ihlal.append(f"Y8 · kod `{a}` anahtarını basıyor, EN tablosunda yok — ekranda ham anahtar görünür.")

    # ═══ Y9 · ÖLÇÜLMEMİŞ HAREKET GİRMEZ ══════════════════════════════════════
    if BORC_CAPASI not in kunye_ham:
        ihlal.append(
            f"Y9 · künye `{BORC_CAPASI}` kaydını taşımıyor — hareketin neden YOK olduğu yazılı değilse yokluk "
            "bir karar değil bir unutkanlık gibi okunur.")
    for sembol in HAREKET_SEMBOLLERI:
        if sembol in kunye:
            ihlal.append(
                f"Y9 · ölçüm borcu AÇIKKEN künyeye hareket girmiş (`{sembol}`). Ölçemediğin bir maliyeti "
                "'muhtemelen ucuz' diye eklemek bu deponun yasak listesindedir.")
    if HAM_KACAK.search(kunye) or HAM_KACAK.search(panel_govdesi):
        ihlal.append("Y9 · ham `withAnimation(.easeInOut…)` kaçağı — Reduce Motion kapısını ATLAR.")

    # ═══ Y10 · SAHTE ACİLİYET YOK ════════════════════════════════════════════
    for tablo_adi, t in (("EN", en), ("TR", tr)):
        for a, d in t.items():
            dusuk = d.lower()
            for kelime in ACELE:
                if kelime in dusuk:
                    ihlal.append(
                        f"Y10 · {tablo_adi} `{a}` sahte aciliyet taşıyor (`{kelime}`). Kıtlık ancak kurallar "
                        "şeffafsa statüdür; geri sayım ve 'son şans' dili YASAK.")

    # ═══ Y11 · MONTE + TEK GRAMER ════════════════════════════════════════════
    if "KunyeUcBlok(item: item)" not in band_govdesi:
        ihlal.append(
            "Y11 · `ItemStageView` künyeyi ÇİZMİYOR (`KunyeUcBlok(item: item)` sicil bandında yok) — "
            "monte edilmemiş içerik ölü varıştır; kod canlıda ≠ canlıda çalıştı.")
    if "statMetni(" in sahne:
        ihlal.append(
            "Y11 · sahne ikinci bir 'ne yapar' hücresi çiziyor (`statMetni(`) — aynı ekranda iki gramer, "
            "OMEGATSU'da iki sayı. Künye ETKİ hücresinin HALEFİDİR, komşusu değil.")
    if "KokenHucresi(" not in band_govdesi:
        ihlal.append("Y11 · sahne köken hücresini artık çizmiyor — künyenin kanal satırı köken kanıtıyla aynı bantta durmalı.")
    if not re.search(r"\.opacity\(bandIn\s*\?\s*1\s*:\s*0\)", panel_govdesi):
        ihlal.append("Y11 · bandın tek-atış girişi (`bandIn`) künyeyi kapsamıyor — künye ya anında ya da hiç gelir.")

    # ═══ Y12 · DİNAMİK TİP ═══════════════════════════════════════════════════
    sabit = len(SABIT_PUNTO.findall(kunye))
    if sabit:
        ihlal.append(
            f"Y12 · künyede {sabit} sabit punto sitesi — 'Daha Büyük Metin' ayarına sağır. Semantik stil "
            "(`.caption`/`.caption2`, monospaced) kullanılır; depo borcuna (dinamik_tip mandalı) site eklenmez.")
    if len(SEMANTIK.findall(kunye)) < 3:
        ihlal.append("Y12 · künyede semantik metin stili (<3) yok — metin hiç stil taşımıyor ya da kalıp değişmiş.")

    # ═══ Y13 · OKUMA, KAPI DEĞİL ═════════════════════════════════════════════
    if kunye.count(".accessibilityElement(children: .combine)") < 2:
        ihlal.append(
            "Y13 · bloklar VoiceOver'a tek öğe olarak sunulmuyor (`.accessibilityElement(children: .combine)` "
            "<2) — göz üç bloğu okur, kulak on iki sessiz satır duyar.")

    # ═══ Y14 · KARAR 133 (b, d) — Copy Scroll malzeme, yak- yalnız hedef (#330) ═══
    ortaklar = ("kunye.effect.consumable", "kunye.ladder.consumable", "kunye.hand.burn.spent")
    m_cs = re.search(r"enum KunyeCopyScroll \{(.*?)\n\}", kunye, flags=re.S)
    if not m_cs or 'static let kod = "REFINEMENT_COPY_SCROLL"' not in m_cs.group(1):
        ihlal.append("Y14 · `KunyeCopyScroll` (kod REFINEMENT_COPY_SCROLL) yok — Copy Scroll ortak bedel satırına düşer.")
    else:
        for o in ortaklar:
            if not re.search(rf'case "{re.escape(o)}":\s*return "{re.escape(o)}\.material"', m_cs.group(1)):
                ihlal.append(f"Y14 · Copy Scroll `{o}` → `.material` eşlemesi yok — «harcanır / bedel» der (KARAR 133 d).")
    for o in ortaklar:
        if re.search(rf'KunyeMetin\.t\("{re.escape(o)}"\)', kunye):
            ihlal.append(f"Y14 · `{o}` çıplak basılıyor — Copy Scroll ayrılmıyor (`KunyeCopyScroll.anahtar` yok).")
        elif f'KunyeCopyScroll.anahtar("{o}", item.itemCode)' not in kunye:
            ihlal.append(f"Y14 · `{o}` künyede `KunyeCopyScroll.anahtar` ile basılmıyor.")
        m = o + ".material"
        if "TÜKETİLİR" not in tr.get(m, "").upper().replace("i", "İ") and "tüketilir" not in tr.get(m, ""):
            ihlal.append(f"Y14 · TR `{m}` «tüketilir» demiyor: «{tr.get(m, 'YOK')}».")
        if "USED UP" not in en.get(m, "").upper():
            ihlal.append(f"Y14 · EN `{m}` «used up» demiyor: «{en.get(m, 'YOK')}».")
    if "harcanır" not in tr.get("kunye.hand.burn.spent", "") or not en.get("kunye.hand.burn.spent", "").startswith("Spent"):
        ihlal.append("Y14 · Gold/Boost `kunye.hand.burn.spent` «harcanır / Spent» değil — bedelin sözü kaydı (KARAR 133 a, d).")
    for k in ("kunye.hand.burn.material", "kunye.hand.burn.none"):
        if re.search(r"yak[ıa]|yakıl", tr.get(k, ""), flags=re.I) or re.search(r"burn", en.get(k, ""), flags=re.I):
            ihlal.append(f"Y14 · `{k}` «yak-/burn» taşıyor — Reforge'da yak- yalnız korunan hedefin güvencesi (KARAR 133 b).")

    # Y14 içerik aynası (denetçi-2 şart 2): kayıt JSON'u da Copy Scroll'u malzeme yazar; ayna sessizce eskiye dönemez.
    tablo = {r.get("kod"): r for r in icerik.get("tablo", []) if isinstance(r, dict)}
    for kod, b1, b2 in (("REFINEMENT_COPY_SCROLL", "kunye.effect.consumable.material", "yok-tuketilir"),
                        ("GOLD", "kunye.effect.consumable", "yok-harcanir"),
                        ("REFINEMENT_BOOST_SCROLL", "kunye.effect.consumable", "yok-harcanir")):
        r = tablo.get(kod)
        if not r:
            ihlal.append(f"Y14 · içerik tablosunda `{kod}` yok.")
        elif (r.get("blok1"), r.get("blok2")) != (b1, b2):
            ihlal.append(f"Y14 · içerik tablosu `{kod}` = ({r.get('blok1')}, {r.get('blok2')}) — beklenen ({b1}, {b2}) (KARAR 133 a, d).")

    if ihlal:
        print(f"🔴 KÜNYE KIRILDI — {len(ihlal)} ihlal:")
        for s in ihlal:
            print(f"   ✕ {s}")
        print("   Künye bir REKLAMA geri çökerse oyuncu harcamadan önce hesap yapamaz — karar yeniden kumar olur.")
        return 1

    print(
        f"✅ Künye sağlam: {len(swift_dallar)} dal ≡ sunucu · {len(tablo)} kalem hepsi kanallı · "
        f"{len(CAPALAR)} sunucu-çapa sayısı eşit · 4 basamak şartıyla · sayı okunur (sessiz dal var) · "
        f"brandGold 0 · kapı/satış sembolü 0 · {len(en)} dize (yedek ≡ EN, TR parite, [K] {len(K_ANAHTARLAR)}) · "
        f"ölçüm borcu kayıtlı, hareket 0 · aciliyet 0 · sahnede monte + tek gramer · sabit punto 0 · VoiceOver tek öğe · Copy Scroll tüketilir, yak- yalnız hedef (Y14)"
    )
    return 0


sys.exit(main())

#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""THE WITNESS — vitrine seyirci · iOS içerik nöbeti (2026-09-10 · indeks 21.6 / 6.30).

═══ NİYE VAR ═══════════════════════════════════════════════════════════════
"Vitrini değerli yapan şey bedeli değil SEYİRCİSİDİR." Bu hattın varoluş
sebebi iki cümledir: **İÇERİK KAZANIMLA GELİR** (kanalsız içerik üretilmez) ve
**GÖRÜNÜRLÜK SATILMAZ** (vitrinin bir izleyiciye açılması yalnız sıralama
dilimiyle kazanılır; kazanılan ile satın alınan aynı görsel dili konuşamaz).

Sunucu yarısının nöbeti `tests/showcase/vitrine-seyirci.test.ts` (§0–§11).
Bu nöbet iOS YARISINI çiviler. Denetlediği yüzey:
  ContentPacks/vitrin-seyirci/vitrin-seyirci-icerik.json   (iOS tek kaynak — sunucu AYNASI)
  CryptoHighway/Components/Showcase/Witness/*.swift        (yaprak + punto kapısı)
  CryptoHighway/Model/WitnessShowcase.swift                (beyaz liste aynası)
  CryptoHighway/Service/BackendService/WitnessService.swift
  CryptoHighway/Components/LeaderBoard/LeaderBoardListView.swift   (kapı 1)
  CryptoHighway/Components/Friends/FriendsDetailItem.swift         (kapı 2)
  CryptoHighway/View/Main/Profile/ProfileSubViews/Friends.swift    (kapı 2 yuvası)
  CryptoHighway/Localization/{en,tr}.lproj/Localizable.strings     (`witness.` dizeleri)
  karne/perf-taban-2026-08-22/OLCUM.md                     (hareket kapısının tabanı)
  + sunucu deposu (kanal kanıtı ve ayna kaynağı — SALT OKUNUR)

═══ YASALAR ════════════════════════════════════════════════════════════════
 Y0  VAKUM — hiçbir kalem/dize/swift taranmadıysa yeşil YALANDIR.
 Y1  KANALSIZ İÇERİK YOK — her kalem `_kanal_kumesi`'nden BİR kanal adı taşır.
 Y2  KANAL KANITI CANLI — kanal sunucu deposunda ROLÜYLE bulunur (varlık
     sorgusu kördür): `lfaSira(` bir FONKSİYON, `rankEnd: 100` bir KADEME,
     `app.use('/showcases'` bir MONTAJ olarak aranır; yorumlar ayıklanır.
     Sunucu bulunamazsa KIRMIZI — bakılmayan yer yeşil sayılmaz.
 Y3  AYNA ≡ KAYNAK — JSON'daki mantra · yüzey metni · mühür · yaldız · kanal
     cümlesi sunucunun `seyirci.icerik.ts`iyle BİREBİR (EN, TR, damga, kanal).
     Kural iki yerde durursa yanlış taraf sessizce kayar (ikiz ekran).
 Y4  BEYAZ LİSTE AYNASI — istemci modeli sunucunun izinli alan listelerinden
     GENİŞ olamaz; `userId · itemId · quantity · email · balance …` hiçbir
     Witness tipinde alan olamaz. Bir izleyicinin SAYABİLECEĞİ şey modele giremez.
 Y5  KAZANILAN ≠ SATIN ALINAN — JSON'da `edinim=kazanilan` ⟺ `token=brandGold`;
     `satin-alinan` edinim bu sistemde YASAK. Swift'te `brandGold` klasörde
     TEK bağlama (`SeyirciTonu`, `== "brandGold"` kapısıyla); `origin` yok;
     satın alma rotası yok; kilit glifi yok (kilit "ödersen açılır" der).
 Y6  SAHTE ACİLİYET / SAKİNLEŞTİRME YOK — oyuncuya görünen metinlerde geri
     sayım · "son şans" · "acele" · "endişelenme" sözlüğü 0.
 Y7  DİL PARİTESİ + [K] — `witness.` anahtar kümesi EN ≡ TR; JSON istemci
     dizeleri canlı tabloyla BİREBİR; damga TR=null, normal metin TR dolu.
 Y8  HAREKET KAPISI (MEKANİK) — taban `OLCUM.md` `plan_hijyen_guard` ile
     okunur. Taban kırmızıyken JSON `hareket.durum = PARK-OLCUM` ve klasörde
     animasyon çağrısı 0. Taban yeşile dönerse PARK-OLCUM BAYAT sayılır
     (ölçümle karar ver). Doğrudan `withAnimation(` HER HÂLDE yasak;
     `repeatForever` varsa `onDisappear` zorunlu.
 Y9  TEK YUVA + ÇAPA `username` — tahta: tek `.sheet(item: $seyirciHedefi)`;
     arkadaş: tek yuva enum dalı; `WitnessTarget` yalnız username taşır;
     servis yalnız `GET /showcases/:username`.
 Y10 ERİŞİLEBİLİRLİK — iki kapı da `Button` + `witness.a11y.hint`; kapat
     44×44 mutlak; kapılar minHeight 44; relic karesi sesli etiket; mühür
     metni her zaman yazılır (renk tek sinyal değil).
 Y11 LFA DONUK / JEST YOK — klasörde jest yok (Button tek yol), LFA tipleri yok.
 Y12 KUTLAMA / SES YOK — açılmak bir DURUM'dur, kazanım anı değil.
 Y13 DİNAMİK TİP — klasörde sabit punto sitesi 0; punto yalnız `WitnessTip`
     (relativeTo + UIFontMetrics), gövdeler `dynamicTypeSize` okur.

═══ MUTASYON KANITI (karne/vitrin-seyirci/) ════════════════════════════════
  MV1  yüzey metninden `kanal` silinir                 → 🔴 Y1
  MV2  JSON EN metni sunucudan sapar                   → 🔴 Y3
  MV3  modele `email` alanı eklenir                    → 🔴 Y4
  MV4  nötr ton da altın olur (ikinci altın bağlaması) → 🔴 Y5
  MV5  oyuncu metnine "Last chance — hurry"            → 🔴 Y6
  MV6  JSON istemci dizesi canlı tablodan sapar        → 🔴 Y7
  MV7  yaprağa doğrudan withAnimation( eklenir         → 🔴 Y8
  MV8  WitnessTarget `userId` taşır                    → 🔴 Y9
  MV9  kapat düğmesi 30×30                             → 🔴 Y10
  MV10 yaprağa .onTapGesture eklenir                   → 🔴 Y11
  MV11 yaprağa PnLCelebrationOverlay girer             → 🔴 Y12
  MV12 bir metne sabit punto döner                     → 🔴 Y13
  MV13 dedektör körleştirilir (VAKUM)                  → 🔴 Y0
  MK1  JSON'a meşru `not` alanı                        → 🟢 KALMALI
  MK2  Swift YORUMUNA yasak jetonlar                   → 🟢 KALMALI (yorum kodu taklit eder)
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

KOK = Path(__file__).resolve().parents[2]
ICERIK = KOK / "ContentPacks/vitrin-seyirci/vitrin-seyirci-icerik.json"
WITNESS_DIZIN = KOK / "CryptoHighway/Components/Showcase/Witness"
SHEET = WITNESS_DIZIN / "WitnessSheet.swift"
TIP = WITNESS_DIZIN / "WitnessTip.swift"
MODEL = KOK / "CryptoHighway/Model/WitnessShowcase.swift"
SERVIS = KOK / "CryptoHighway/Service/BackendService/WitnessService.swift"
TAHTA = KOK / "CryptoHighway/Components/LeaderBoard/LeaderBoardListView.swift"
ARKADAS_SATIR = KOK / "CryptoHighway/Components/Friends/FriendsDetailItem.swift"
ARKADAS = KOK / "CryptoHighway/View/Main/Profile/ProfileSubViews/Friends.swift"
LOCALIZABLE = {
    "EN": KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "TR": KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}
TABAN = KOK / "karne/perf-taban-2026-08-22/OLCUM.md"

# Sunucu deposu — iki aday (ana çalışma kopyası + worktree). Ana kopya `main`
# dalında durabilir ve seyirci modülünü TAŞIMAYABİLİR; her aday ayrı denenir,
# EN AZ İHLAL vereni seçilir ve HANGİSİ olduğu basılır (anteroom dersi).
SUNUCU_ADAYLARI = ortak_adaylar("ev")
SUNUCU_ICERIK = "src/features/showcase/seyirci/seyirci.icerik.ts"
SUNUCU_CEVAP = "src/features/showcase/seyirci/seyirci.cevap.ts"
SUNUCU_KAPI = "src/features/showcase/seyirci/seyirci.kapi.ts"
SUNUCU_ROTA = "src/features/showcase/seyirci/seyirci.route.ts"

# Y2 — kanal adı → [(dosya, ROL deseni)]. Varlık değil ROL aranır; yorumsuz.
KANAL_KANITI = {
    "LFA_PERIOD_BOARD": [
        ("src/features/leaderboard/leaderboard.service.ts", r"export\s+async\s+function\s+lfaSira\s*\("),
        ("src/workers/lfa-leaderboard-reward.worker.ts", r"rankEnd:\s*100"),
        ("src/workers/lfa-leaderboard-reward.worker.ts", r"Math\.min\(\s*rankedUserIds\.length\s*,\s*100\s*\)"),
        ("src/features/showcase/seyirci/seyirci.service.ts", r"\blfaSira\(\s*hedef\.id"),
    ],
    "LFA_DROP": [
        ("src/features/lfa/lfa.drop.ts", r"acquisition:\s*'EARNED_DROP'"),
    ],
    "EARLY_USER_EVENT": [
        ("src/features/reward/early-user-reward.service.ts", r"'EARNED_EVENT'"),
    ],
    "IDENTITY_MASTERY": [
        ("src/features/user/item/identity-mastery.service.ts", r"export\s+const\s+GILD_THRESHOLD\s*=\s*25\b"),
        ("src/features/user/item/identity-mastery.service.ts", r"masteryCount:\s*\{\s*gte:\s*GILD_THRESHOLD\s*\}"),
    ],
}
# Uç kanıtı — kanal değil, KAPI: montaj + rota + auth sırası.
UC_KANITI = [
    ("src/app.ts", r"app\.use\(\s*'/showcases'\s*,\s*showcaseWitnessRouter\s*\)"),
    (SUNUCU_ROTA, r"router\.get\(\s*'/:username'"),
    (SUNUCU_ROTA, r"router\.use\(\s*authenticator\s*\)"),
]

KALEM_BOLUMLERI = ["mantralar", "yuzey_metinleri", "muhurler", "serit_etiketleri"]
OYUNCU_METIN_ANAHTARLARI = {"EN", "TR", "cumle_EN", "cumle_TR", "not_EN"}

ACILIYET = [
    "last chance", "hurry", "only today", "ends in", "expires in", "countdown",
    "act now", "limited time", "time is running out", "don't miss",
    "son şans", "son sans", "geri sayım", "geri sayim", "acele", "sadece bugün",
    "sadece bugun", "süre doluyor", "sure doluyor", "kaçırma", "kacirma",
]
SAKINLESTIRME = [
    "don't worry", "dont worry", "no pressure", "take it easy", "it's okay", "its okay",
    "relax", "endişelenme", "endiselenme", "merak etme", "acelesi yok",
    "sorun değil", "sorun degil", "rahat ol", "üzülme", "uzulme",
]
YASAK_ALANLAR = ["userId", "itemId", "quantity", "email", "balance", "gold", "p1x", "password", "token", "deviceId"]
JEST_JETONLARI = ["onTapGesture", "DragGesture", "TapGesture", "LongPressGesture", ".gesture(", "simultaneousGesture", "highPriorityGesture"]
LFA_JETONLARI = ["LFAMultiTouchSurface", "LFAStore", "scoreBN", "LFAGameViewModel", "LFACore", "tapZone", "TapZone"]
KUTLAMA_JETONLARI = ["PnLCelebrationOverlay", "AudioManager", "SoundManager", "playSound", "AVAudioPlayer", "RDLMotion.ceremony", "confetti", "Lottie"]
SATIS_JETONLARI = ["pushPurchase", "pushStore", "pushGold", "PurchaseScreen", "StoreKit", "SKPayment", "Product."]
HAREKET_JETONLARI_KIRMIZI = ["RDLMotion.", ".transition(", "Material", ".blur(", "TimelineView", "Canvas("]

DIZE_DESENI = re.compile(r'^\s*"(?P<anahtar>witness\.[^"]+)"\s*=\s*"(?P<deger>.*)"\s*;\s*$')


# ── yardımcılar ─────────────────────────────────────────────────────────────

def oku(yol: Path) -> str:
    return yol.read_text(encoding="utf-8", errors="replace")


def yorumsuz(metin: str) -> str:
    """Blok ve satır yorumlarını düşürür — yorum kodu taklit eder. Satır
    yorumu yalnız `//` dize DIŞINDAYSA kesilir (çift tırnak sayısı çift)."""
    metin = re.sub(r"/\*.*?\*/", "", metin, flags=re.S)
    satirlar = []
    for s in metin.splitlines():
        if s.lstrip().startswith("//"):
            continue
        i = s.find("//")
        while i >= 0:
            if s[:i].count('"') % 2 == 0:
                s = s[:i]
                break
            i = s.find("//", i + 1)
        satirlar.append(s)
    return "\n".join(satirlar)


def dizeleri_oku(yol: Path) -> dict:
    sonuc = {}
    if not yol.exists():
        return sonuc
    for satir in oku(yol).splitlines():
        m = DIZE_DESENI.match(satir)
        if m:
            sonuc[m.group("anahtar")] = m.group("deger")
    return sonuc


def kalemleri_topla(veri):
    for bolum in KALEM_BOLUMLERI:
        for i, kalem in enumerate(veri.get(bolum, [])):
            yield bolum, kalem.get("id") or kalem.get("acquisition") or f"{bolum}[{i}]", kalem
    for i, kalem in enumerate(veri.get("istemci_dizeleri", {}).get("kalemler", [])):
        yield "istemci_dizeleri", kalem.get("anahtar") or f"istemci[{i}]", kalem
    if isinstance(veri.get("yaldiz"), dict):
        yield "yaldiz", "yaldiz", veri["yaldiz"]


def oyuncu_metinleri(veri):
    """JSON'da OYUNCUYA görünen metin alanlarını (EN/TR/cumle_*/not_EN) toplar."""
    bulunan = []

    def gez(dugum, yol):
        if isinstance(dugum, dict):
            for k, v in dugum.items():
                if k in OYUNCU_METIN_ANAHTARLARI and isinstance(v, str):
                    bulunan.append((f"{yol}.{k}", v))
                else:
                    gez(v, f"{yol}.{k}")
        elif isinstance(dugum, list):
            for i, v in enumerate(dugum):
                gez(v, f"{yol}[{i}]")

    gez(veri, "json")
    return bulunan


def ts_nesneleri(blok: str):
    """`{ kod: '…', en: '…', tr: null|'…', damga: true, kanal: '…' }` nesnelerini sözlüğe çevirir."""
    blok = re.sub(r"/\*.*?\*/", "", blok, flags=re.S)
    blok = "\n".join(s for s in blok.splitlines() if not s.lstrip().startswith("//"))
    nesneler = []
    for m in re.finditer(r"\{(.*?)\}", blok, flags=re.S):
        govde = m.group(1)
        nesne = {}
        for alan in re.finditer(r"(\w+):\s*(?:'((?:[^'\\]|\\.)*)'|\"((?:[^\"\\]|\\.)*)\"|(null)|(true|false))", govde):
            ad = alan.group(1)
            if alan.group(4) == "null":
                nesne[ad] = None
            elif alan.group(5):
                nesne[ad] = (alan.group(5) == "true")
            else:
                ham = alan.group(2) if alan.group(2) is not None else alan.group(3)
                nesne[ad] = ham.replace("\\'", "'").replace('\\"', '"')
        if nesne:
            nesneler.append(nesne)
    return nesneler


def ts_dizi(metin: str, ad: str) -> str | None:
    m = re.search(r"export\s+const\s+" + re.escape(ad) + r"\b.*?=\s*\[(.*?)\]\s*as\s+const", metin, flags=re.S)
    return m.group(1) if m else None


def ts_nesne(metin: str, ad: str) -> dict | None:
    m = re.search(r"export\s+const\s+" + re.escape(ad) + r"\s*=\s*\{(.*?)\}\s*as\s+const", metin, flags=re.S)
    if not m:
        return None
    n = ts_nesneleri("{" + m.group(1) + "}")
    return n[0] if n else None


def ts_dize_listesi(metin: str, ad: str) -> list | None:
    m = re.search(r"export\s+const\s+" + re.escape(ad) + r"\s*:\s*readonly\s+string\[\]\s*=\s*\[(.*?)\]", metin, flags=re.S)
    if not m:
        return None
    return re.findall(r"'([^']+)'", m.group(1))


def swift_structlar(metin: str) -> dict:
    """`struct Ad: … { … }` → {Ad: [saklanan alan adları]} (yalnız `let`; hesaplanan `var … {` sayılmaz)."""
    sonuc = {}
    for m in re.finditer(r"struct\s+(\w+)\s*:[^{]*\{(.*?)\n\}", metin, flags=re.S):
        alanlar = re.findall(r"^\s*let\s+(\w+)\s*:", m.group(2), flags=re.M)
        sonuc[m.group(1)] = alanlar
    return sonuc


def sunum_sayisi(metin: str) -> int:
    return len(re.findall(r"\.(?:sheet|fullScreenCover)\s*\(", metin))


# ── nöbet ───────────────────────────────────────────────────────────────────

def kosu():
    ihlaller = []
    sayac = {"kalem": 0, "dize": 0, "swift": 0}

    if not ICERIK.exists():
        return [f"Y0 · içerik dosyası YOK: {ICERIK}"], sayac
    try:
        veri = json.loads(oku(ICERIK))
    except ValueError as e:
        return [f"Y0 · içerik JSON'u OKUNAMADI: {e}"], sayac

    kanal_kumesi = {k for k in veri.get("_kanal_kumesi", {}) if k != "aciklama"}
    swift_dosyalari = sorted(WITNESS_DIZIN.glob("*.swift")) if WITNESS_DIZIN.exists() else []
    sayac["swift"] = len(swift_dosyalari)
    klasor_kod = "\n".join(yorumsuz(oku(f)) for f in swift_dosyalari)
    sheet_kod = yorumsuz(oku(SHEET)) if SHEET.exists() else ""
    model_kod = yorumsuz(oku(MODEL)) if MODEL.exists() else ""
    servis_kod = yorumsuz(oku(SERVIS)) if SERVIS.exists() else ""
    tahta_kod = yorumsuz(oku(TAHTA)) if TAHTA.exists() else ""
    satir_kod = yorumsuz(oku(ARKADAS_SATIR)) if ARKADAS_SATIR.exists() else ""
    arkadas_kod = yorumsuz(oku(ARKADAS)) if ARKADAS.exists() else ""
    dizeler = {dil: dizeleri_oku(yol) for dil, yol in LOCALIZABLE.items()}
    sayac["dize"] = len(dizeler["EN"]) + len(dizeler["TR"])

    for yol, ad in [(SHEET, "WitnessSheet.swift"), (TIP, "WitnessTip.swift"), (MODEL, "WitnessShowcase.swift"),
                    (SERVIS, "WitnessService.swift"), (TAHTA, "LeaderBoardListView.swift"),
                    (ARKADAS_SATIR, "FriendsDetailItem.swift"), (ARKADAS, "Friends.swift")]:
        if not yol.exists():
            ihlaller.append(f"Y0 · dosya YOK: {ad} — bakılmayan yer yeşil sayılmaz")

    # ── Y1 · KANALSIZ İÇERİK YOK ────────────────────────────────────────
    for bolum, etiket, kalem in kalemleri_topla(veri):
        sayac["kalem"] += 1
        kanal = kalem.get("kanal")
        if not kanal:
            ihlaller.append(f"Y1 · {bolum}/{etiket}: `kanal` YOK — kanalsız içerik üretilmez")
        elif kanal not in kanal_kumesi:
            ihlaller.append(f"Y1 · {bolum}/{etiket}: `kanal`='{kanal}' kapalı kümede YOK")

    # ── Y0 · KAPI KENDİ KURULUMUNU ÖLÇER ───────────────────────────────
    # Taranan kalem sayısı, dosyadan DOĞRUDAN sayılan toplama eşit olmak
    # zorunda: dedektör körleşirse (bölüm listesi kırpılır, gezici susar)
    # sayı düşer ama sıfıra inmeyebilir — sıfır kapısı tek başına kördür.
    beklenen = (
        sum(len(veri.get(b, [])) for b in ["mantralar", "yuzey_metinleri", "muhurler", "serit_etiketleri"])
        + len(veri.get("istemci_dizeleri", {}).get("kalemler", []))
        + (1 if isinstance(veri.get("yaldiz"), dict) else 0)
    )
    if sayac["kalem"] != beklenen:
        ihlaller.append(f"Y0 · dedektör KÖR: {sayac['kalem']} kalem tarandı, dosyada {beklenen} var")
    for bolum in ["mantralar", "yuzey_metinleri", "muhurler"]:
        if not veri.get(bolum):
            ihlaller.append(f"Y0 · `{bolum}` bölümü BOŞ — içerik yokken yeşil anlamsız")

    # ── Y2 · KANAL KANITI CANLI (çok-aday, ROL sorgusu, yorumsuz) ───────
    adaylar = [p for p in SUNUCU_ADAYLARI if (p / "src/app.ts").exists()]
    secilen = None
    if not adaylar:
        ihlaller.append("Y2 · sunucu deposu BULUNAMADI — kanal kanıtı OKUNAMADI (bakılmayan yer yeşil sayılmaz)")
    else:
        def aday_ihlalleri(kok: Path):
            bulunan = []
            for kanal in sorted(kanal_kumesi):
                receteler = KANAL_KANITI.get(kanal)
                if not receteler:
                    bulunan.append(f"Y2 · '{kanal}' kanalının kanıt reçetesi YOK")
                    continue
                for dosya, desen in receteler:
                    hedef = kok / dosya
                    if not hedef.exists():
                        bulunan.append(f"Y2 · '{kanal}': kanıt dosyası yok — {dosya}")
                        continue
                    if not re.search(desen, yorumsuz(oku(hedef))):
                        bulunan.append(f"Y2 · '{kanal}': ROL bulunamadı — {dosya} içinde /{desen}/")
            for dosya, desen in UC_KANITI:
                hedef = kok / dosya
                if not hedef.exists():
                    bulunan.append(f"Y2 · UÇ: dosya yok — {dosya}")
                elif not re.search(desen, yorumsuz(oku(hedef))):
                    bulunan.append(f"Y2 · UÇ: ROL bulunamadı — {dosya} içinde /{desen}/")
            rota = kok / SUNUCU_ROTA
            if rota.exists():
                r = yorumsuz(oku(rota))
                a, g = r.find("router.use(authenticator)"), r.find("router.get(")
                if a < 0 or g < 0 or a > g:
                    bulunan.append("Y2 · UÇ: `router.use(authenticator)` rotadan ÖNCE değil — kimliksiz uç alan kısıtını dayatır")
            return bulunan

        karne = sorted(((len(aday_ihlalleri(k)), i, k) for i, k in enumerate(adaylar)), key=lambda t: (t[0], t[1]))
        secilen = karne[0][2]
        sayac["sunucu"] = secilen.name   # klasör adı: çıktı (ve karne) kişisel yol taşımaz
        ihlaller.extend(aday_ihlalleri(secilen))

    # ── Y3 · AYNA ≡ KAYNAK ──────────────────────────────────────────────
    kaynak = (secilen / SUNUCU_ICERIK) if secilen else None
    if kaynak is None or not kaynak.exists():
        ihlaller.append(f"Y3 · sunucu içerik kaynağı OKUNAMADI ({SUNUCU_ICERIK}) — ayna doğrulanamaz")
    else:
        ts = oku(kaynak)
        s_mantra = ts_nesneleri(ts_dizi(ts, "MANTRALAR") or "")
        s_metin = ts_nesneleri(ts_dizi(ts, "SEYIRCI_METINLERI") or "")
        s_muhur = ts_nesneleri(ts_dizi(ts, "MUHURLER") or "")
        s_kanal = ts_nesneleri(ts_dizi(ts, "KANALLAR") or "")
        s_yaldiz = ts_nesne(ts, "YALDIZ_MUHRU")
        if not (s_mantra and s_metin and s_muhur and s_kanal and s_yaldiz):
            ihlaller.append("Y3 · sunucu kaynağı AYRIŞTIRILAMADI (MANTRALAR/SEYIRCI_METINLERI/MUHURLER/KANALLAR/YALDIZ_MUHRU) — ayrıştırıcı çürümüş olabilir")
        else:
            def kiyas(ad, sunucu_liste, json_liste, anahtar_s, anahtar_j):
                s_map = {n.get(anahtar_s): n for n in sunucu_liste if n.get(anahtar_s)}
                j_map = {k.get(anahtar_j): k for k in json_liste if k.get(anahtar_j)}
                for kod in sorted(set(s_map) - set(j_map)):
                    ihlaller.append(f"Y3 · {ad}/{kod}: kaynakta var, AYNADA YOK")
                for kod in sorted(set(j_map) - set(s_map)):
                    ihlaller.append(f"Y3 · {ad}/{kod}: aynada var, KAYNAKTA YOK — uydurma içerik")
                for kod in sorted(set(s_map) & set(j_map)):
                    s, j = s_map[kod], j_map[kod]
                    if s.get("en") != j.get("EN"):
                        ihlaller.append(f"Y3 · {ad}/{kod}: EN kaynaktan SAPMIŞ")
                    if (s.get("tr") or None) != (j.get("TR") or None):
                        ihlaller.append(f"Y3 · {ad}/{kod}: TR kaynaktan SAPMIŞ")
                    if bool(s.get("damga")) != bool(j.get("damga")):
                        ihlaller.append(f"Y3 · {ad}/{kod}: damga bayrağı kaynaktan SAPMIŞ")
                    if s.get("kanal") and s.get("kanal") != j.get("kanal"):
                        ihlaller.append(f"Y3 · {ad}/{kod}: kanal kaynaktan SAPMIŞ ('{s.get('kanal')}' ≠ '{j.get('kanal')}')")

            kiyas("mantra", s_mantra, veri.get("mantralar", []), "kod", "id")
            kiyas("metin", s_metin, veri.get("yuzey_metinleri", []), "kod", "id")
            kiyas("mühür", s_muhur, veri.get("muhurler", []), "acquisition", "acquisition")
            y = veri.get("yaldiz", {})
            if s_yaldiz.get("en") != y.get("EN") or s_yaldiz.get("tr") != y.get("TR") or s_yaldiz.get("kanal") != y.get("kanal"):
                ihlaller.append("Y3 · yaldız mührü kaynaktan SAPMIŞ")
            s_kanal_map = {n.get("kod"): n for n in s_kanal if n.get("kod")}
            if set(s_kanal_map) != kanal_kumesi:
                ihlaller.append(f"Y3 · kanal kümesi kaynaktan SAPMIŞ: kaynak {sorted(s_kanal_map)} ≠ ayna {sorted(kanal_kumesi)}")
            for kod in sorted(set(s_kanal_map) & kanal_kumesi):
                j = veri["_kanal_kumesi"].get(kod, {})
                if s_kanal_map[kod].get("en") != j.get("cumle_EN") or s_kanal_map[kod].get("tr") != j.get("cumle_TR"):
                    ihlaller.append(f"Y3 · kanal cümlesi/{kod}: kaynaktan SAPMIŞ")

    # ── Y4 · BEYAZ LİSTE AYNASI ─────────────────────────────────────────
    bl = veri.get("beyaz_liste", {})
    structlar = swift_structlar(model_kod)
    if not structlar:
        ihlaller.append("Y4 · WitnessShowcase.swift içinde struct BULUNAMADI — beyaz liste doğrulanamaz")
    else:
        for tip, izinli in [("WitnessEnvelope", bl.get("zarf", [])), ("WitnessPlayer", bl.get("oyuncu", [])), ("WitnessRelic", bl.get("relic", []))]:
            alanlar = structlar.get(tip)
            if alanlar is None:
                ihlaller.append(f"Y4 · {tip} tipi modelde YOK")
                continue
            fazla = sorted(set(alanlar) - set(izinli))
            if fazla:
                ihlaller.append(f"Y4 · {tip}: beyaz liste DIŞI alan {fazla} — izleyicinin sayabileceği şey modele giremez")
        for tip, alanlar in structlar.items():
            for a in alanlar:
                if a.lower() in {y.lower() for y in YASAK_ALANLAR}:
                    ihlaller.append(f"Y4 · {tip}.{a}: YASAK alan (userId · itemId · quantity · email · bakiye …)")
        if secilen:
            cevap, kapi = secilen / SUNUCU_CEVAP, secilen / SUNUCU_KAPI
            if cevap.exists() and kapi.exists():
                s_zarf = ts_dize_listesi(oku(cevap), "ZARF_IZINLI_ALANLAR")
                s_oyuncu = ts_dize_listesi(oku(cevap), "OYUNCU_IZINLI_ALANLAR")
                s_relic = ts_dize_listesi(oku(kapi), "RELIC_IZINLI_ALANLAR")
                for ad, s_liste, j_liste in [("zarf", s_zarf, bl.get("zarf")), ("oyuncu", s_oyuncu, bl.get("oyuncu")), ("relic", s_relic, bl.get("relic"))]:
                    if s_liste is None:
                        ihlaller.append(f"Y4 · sunucu izinli liste OKUNAMADI: {ad}")
                    elif sorted(s_liste) != sorted(j_liste or []):
                        ihlaller.append(f"Y4 · beyaz liste aynası SAPMIŞ ({ad}): sunucu {sorted(s_liste)} ≠ JSON {sorted(j_liste or [])}")
            else:
                ihlaller.append("Y4 · sunucu beyaz liste dosyaları OKUNAMADI (seyirci.cevap.ts / seyirci.kapi.ts)")

    # ── Y5 · KAZANILAN ≠ SATIN ALINAN ───────────────────────────────────
    for bolum, etiket, kalem in list(kalemleri_topla(veri)) + [("muhursuz", "muhursuz", veri.get("muhursuz", {}))]:
        edinim, token = kalem.get("edinim"), kalem.get("token")
        if edinim is None or token is None:
            continue
        if edinim == "satin-alinan":
            ihlaller.append(f"Y5 · {bolum}/{etiket}: bu sistemde `satin-alinan` edinim YASAK — görünürlük satılmaz")
        if edinim == "kazanilan" and token != "brandGold":
            ihlaller.append(f"Y5 · {bolum}/{etiket}: kazanılan kalem brandGold DEĞİL ('{token}')")
        if edinim != "kazanilan" and token == "brandGold":
            ihlaller.append(f"Y5 · {bolum}/{etiket}: kazanılmayan kalem brandGold TAŞIYOR")
    altin_satirlari = [s for s in klasor_kod.splitlines() if "brandGold" in s]
    if len(altin_satirlari) != 1:
        ihlaller.append(f"Y5 · Witness klasöründe `brandGold` {len(altin_satirlari)} satırda — TEK bağlama (SeyirciTonu) olmalı")
    elif '== "brandGold"' not in altin_satirlari[0] or "brandMuted" not in altin_satirlari[0]:
        ihlaller.append("Y5 · tek altın bağlaması sunucunun `tone` kapısıyla (== \"brandGold\" ? … : brandMuted) kurulmamış")
    if "brandGoldHex" in klasor_kod:
        ihlaller.append("Y5 · Witness klasöründe `brandGoldHex` — altın yalnız SeyirciTonu üzerinden")
    if re.search(r"\borigin\b", klasor_kod):
        ihlaller.append("Y5 · Witness klasöründe `origin` — para güvenliği kafesiyle mühür basılmaz (acquisition/tone kafesi)")
    for j in SATIS_JETONLARI:
        if j in klasor_kod:
            ihlaller.append(f"Y5 · Witness klasöründe satın alma rotası `{j}` — görünürlük satılmaz")
    if re.search(r'systemName:\s*"lock', klasor_kod):
        ihlaller.append("Y5 · Witness klasöründe kilit glifi — kilit 'ödersen açılır' der; kapalı vitrin eye.slash ile anlatılır")

    # ── Y6 · SAHTE ACİLİYET / SAKİNLEŞTİRME YOK ─────────────────────────
    metinler = oyuncu_metinleri(veri) + [(f"{dil}/{k}", v) for dil in dizeler for k, v in dizeler[dil].items()]
    for yol, m in metinler:
        d = m.lower()
        for ifade in ACILIYET:
            if ifade in d:
                ihlaller.append(f"Y6 · {yol}: sahte aciliyet — '{ifade}'")
        for ifade in SAKINLESTIRME:
            if ifade in d:
                ihlaller.append(f"Y6 · {yol}: sakinleştirme dili — '{ifade}' (zorluk bir mülkiyet kanıtıdır)")

    # ── Y7 · DİL PARİTESİ + [K] ─────────────────────────────────────────
    en, tr = dizeler["EN"], dizeler["TR"]
    if not en or not tr:
        ihlaller.append("Y7 · Localizable.strings içinde `witness.` dizesi YOK (EN ya da TR)")
    for k in sorted(set(en) - set(tr)):
        ihlaller.append(f"Y7 · TR'de EKSİK anahtar: {k}")
    for k in sorted(set(tr) - set(en)):
        ihlaller.append(f"Y7 · EN'de EKSİK anahtar: {k}")
    istemci = {k.get("anahtar"): k for k in veri.get("istemci_dizeleri", {}).get("kalemler", [])}
    for k in sorted(set(en) - set(istemci)):
        ihlaller.append(f"Y7 · canlı tabloda var, JSON aynasında YOK: {k}")
    for k in sorted(set(istemci) - set(en)):
        ihlaller.append(f"Y7 · JSON aynasında var, canlı tabloda YOK: {k}")
    for k in sorted(set(istemci) & set(en) & set(tr)):
        if istemci[k].get("EN") != en[k]:
            ihlaller.append(f"Y7 · {k}: JSON EN ≠ Localizable EN")
        if istemci[k].get("TR") != tr[k]:
            ihlaller.append(f"Y7 · {k}: JSON TR ≠ Localizable TR")
    for bolum, etiket, kalem in kalemleri_topla(veri):
        if not kalem.get("EN"):
            ihlaller.append(f"Y7 · {bolum}/{etiket}: EN BOŞ — EN kanoniktir")
        if kalem.get("damga"):
            if kalem.get("TR") is not None:
                ihlaller.append(f"Y7 · {bolum}/{etiket}: damga ÇEVRİLMİŞ — [K] EN kalır (TR null olmalı)")
        elif not kalem.get("TR"):
            ihlaller.append(f"Y7 · {bolum}/{etiket}: TR BOŞ — oyuncuya görünen normal metin TR paritesi ister")

    # ── Y8 · HAREKET KAPISI (MEKANİK) ───────────────────────────────────
    hareket = veri.get("hareket", {})
    if not TABAN.exists():
        ihlaller.append(f"Y8 · taban dosyası YOK ({TABAN.relative_to(KOK)}) — ölçülmeyen taban yeşil sayılmaz")
    else:
        sys.path.insert(0, str(Path(__file__).resolve().parent))
        try:
            from plan_hijyen_guard import taban_olcumu_ayristir  # noqa: E402
            t = taban_olcumu_ayristir(oku(TABAN))
        except Exception as e:  # ayrıştırıcı yoksa taban okunmamış sayılır
            t = None
            ihlaller.append(f"Y8 · taban ayrıştırıcısı ÇALIŞMADI ({e}) — bakılmayan yer yeşil sayılmaz")
        if t is not None:
            taban_kirmizi = (not t["olculen"]) or bool(t["kirmizi"])
            sayac["taban"] = f"build {t['build']} · ölçülen {len(t['olculen'])} · kırmızı {len(t['kirmizi'])} · eksik {len(t['eksik'])}"
            if taban_kirmizi and hareket.get("durum") != "PARK-OLCUM":
                ihlaller.append(f"Y8 · taban KIRMIZI ama hareket.durum='{hareket.get('durum')}' — ölçülmemiş maliyet eklenmez, PARK-OLCUM olmalı")
            if not taban_kirmizi and hareket.get("durum") == "PARK-OLCUM":
                ihlaller.append("Y8 · taban YEŞİL ama hareket hâlâ PARK-OLCUM — park BAYAT: efekt önce/sonra ölçümle açılır ya da gerekçe yeniden yazılır")
            if taban_kirmizi:
                for j in HAREKET_JETONLARI_KIRMIZI:
                    if j in klasor_kod:
                        ihlaller.append(f"Y8 · taban KIRMIZI iken Witness klasöründe `{j}` — animasyon/efekt çağrısı eklenmez")
    if "withAnimation(" in klasor_kod:
        ihlaller.append("Y8 · Witness klasöründe doğrudan `withAnimation(` — Reduce Motion kapısını atlar (RDLMotion.akici/honest zorunlu)")
    if ".animation(" in klasor_kod:
        ihlaller.append("Y8 · Witness klasöründe `.animation(` — RDL sözleşmesi dışı")
    for f in swift_dosyalari:
        k = yorumsuz(oku(f))
        if "repeatForever" in k and "onDisappear" not in k:
            ihlaller.append(f"Y8 · {f.name}: repeatForever var, onDisappear YOK — ambient durdurulmaz")

    # ── Y9 · TEK YUVA + ÇAPA username ───────────────────────────────────
    if tahta_kod:
        n = sunum_sayisi(tahta_kod)
        if n != 1:
            ihlaller.append(f"Y9 · LeaderBoardListView: {n} modal yuva — TEK `.sheet(item: $seyirciHedefi)` olmalı")
        if ".sheet(item: $seyirciHedefi)" not in tahta_kod:
            ihlaller.append("Y9 · LeaderBoardListView: `.sheet(item: $seyirciHedefi)` YOK")
        if "WitnessSheet(username: hedef.username)" not in tahta_kod:
            ihlaller.append("Y9 · LeaderBoardListView: yaprak `username` çapasıyla açılmıyor")
        if "WitnessTarget(username: row.username)" not in tahta_kod:
            ihlaller.append("Y9 · LeaderBoardListView: hedef `WitnessTarget(username: row.username)` DEĞİL")
    if arkadas_kod:
        if "case .vitrin(" not in arkadas_kod:
            ihlaller.append("Y9 · Friends: modal enum'unda `.vitrin` dalı YOK")
        if arkadas_kod.count("WitnessSheet(username: hedef.username)") != 1:
            ihlaller.append("Y9 · Friends: yaprak TEK yuvadan ve `username` çapasıyla açılmalı")
        if sunum_sayisi(arkadas_kod) != 1:
            ihlaller.append(f"Y9 · Friends: {sunum_sayisi(arkadas_kod)} modal yuva — tek yuva enum kuralı")
    for ad, k in [("LeaderBoardListView", tahta_kod), ("Friends", arkadas_kod)]:
        i = k.find("WitnessSheet(username: hedef.username)")
        if i >= 0:
            pencere = k[i:i + 300]
            if ".environmentObject(userVM)" not in pencere or ".environmentObject(router)" not in pencere:
                ihlaller.append(f"Y9 · {ad}: yaprağa userVM/router açıkça geçilmiyor — sheet ortamı miras almaz")
    if model_kod:
        hedef = swift_structlar(model_kod).get("WitnessTarget")
        if hedef is None or "username" not in hedef:
            ihlaller.append("Y9 · WitnessTarget `username` taşımıyor")
        if hedef and any(a.lower() == "userid" for a in hedef):
            ihlaller.append("Y9 · WitnessTarget `userId` TAŞIYOR — ham iç anahtar yaprağa girmez")
    if servis_kod:
        if '"/showcases/\\(username)"' not in servis_kod:
            ihlaller.append("Y9 · WitnessService: uç `/showcases/\\(username)` DEĞİL")
        if "method: .GET" not in servis_kod:
            ihlaller.append("Y9 · WitnessService: GET dışı yöntem — bu servis YALNIZ OKUR")
        for y in [".POST", ".PUT", ".DELETE", ".PATCH"]:
            if y in servis_kod:
                ihlaller.append(f"Y9 · WitnessService: `{y}` — seyirci ucu yazmaz")

    # ── Y10 · ERİŞİLEBİLİRLİK ───────────────────────────────────────────
    if tahta_kod:
        if not re.search(r"Button\s*\{\s*hapticFeedback\(\)\s*seyirciHedefi\s*=\s*WitnessTarget\(", tahta_kod):
            ihlaller.append("Y10 · LeaderBoardListView: satır kapısı `Button` DEĞİL — VoiceOver 'düğme' demeli")
        if '.accessibilityHint(AppLocale.t("witness.a11y.hint"))' not in tahta_kod:
            ihlaller.append("Y10 · LeaderBoardListView: `witness.a11y.hint` ipucu YOK")
    if satir_kod:
        if not re.search(r"if\s+let\s+showcaseAction\s*\{\s*Button\s*\{", satir_kod):
            ihlaller.append("Y10 · FriendsDetailItem: showcaseAction kapısı `Button` DEĞİL")
        if '.accessibilityHint(AppLocale.t("witness.a11y.hint"))' not in satir_kod:
            ihlaller.append("Y10 · FriendsDetailItem: `witness.a11y.hint` ipucu YOK")
    if sheet_kod:
        if ".frame(minWidth: 44, minHeight: 44)" not in sheet_kod:
            ihlaller.append("Y10 · WitnessSheet: kapat düğmesi 44×44 MUTLAK değil")
        if '.accessibilityLabel(AppLocale.t("witness.a11y.close"))' not in sheet_kod:
            ihlaller.append("Y10 · WitnessSheet: kapat düğmesinin VoiceOver etiketi YOK")
        kapi_i = sheet_kod.find("private func kapi(")
        if kapi_i < 0 or ".frame(minHeight: 44)" not in sheet_kod[kapi_i:kapi_i + 1200]:
            ihlaller.append("Y10 · WitnessSheet: kapı kalıbı ≥44pt değil")
        if ".accessibilityLabel(sesliEtiket)" not in sheet_kod:
            ihlaller.append("Y10 · WitnessRelicTile: sesli etiket YOK — renk tek sinyal olamaz")
        if "Text(WitnessMetin.sec(en: seal.en, tr: seal.tr))" not in sheet_kod:
            ihlaller.append("Y10 · WitnessRelicTile: mühür METNİ yazılmıyor — kapsül rengi tek başına durum taşıyamaz")
    for k in ["witness.a11y.hint", "witness.a11y.close"]:
        for dil in ("EN", "TR"):
            if k not in dizeler[dil]:
                ihlaller.append(f"Y10 · {dil} tablosunda `{k}` YOK")

    # ── Y11 · LFA DONUK / JEST YOK ──────────────────────────────────────
    for j in JEST_JETONLARI:
        if j in klasor_kod:
            ihlaller.append(f"Y11 · Witness klasöründe jest `{j}` — tek yol Button (VoiceOver düğme der; tap zone'a jest yok)")
    for j in LFA_JETONLARI:
        if re.search(r"\b" + re.escape(j) + r"\b", klasor_kod):
            ihlaller.append(f"Y11 · Witness klasöründe LFA tipi `{j}` — sistem LFA'nın ETRAFINDA durur, içine dokunmaz")

    # ── Y12 · KUTLAMA / SES YOK ─────────────────────────────────────────
    for j in KUTLAMA_JETONLARI:
        if j in klasor_kod:
            ihlaller.append(f"Y12 · Witness klasöründe `{j}` — açılmak bir DURUM'dur, kazanım anı değil; izole ses gürültüdür")

    # ── Y13 · DİNAMİK TİP ───────────────────────────────────────────────
    sabit = len(re.findall(r"\.font\(\.(?:system\(size:|inter\()", klasor_kod))
    if sabit:
        ihlaller.append(f"Y13 · Witness klasöründe {sabit} sabit punto sitesi — punto yalnız WitnessTip'ten gelir (dinamik_tip_guard mandalı)")
    if not TIP.exists():
        ihlaller.append("Y13 · WitnessTip.swift YOK")
    else:
        tip_kod = yorumsuz(oku(TIP))
        if "relativeTo:" not in tip_kod or "UIFontMetrics" not in tip_kod:
            ihlaller.append("Y13 · WitnessTip ölçeklenmiyor (relativeTo / UIFontMetrics yok)")
    if sheet_kod and sheet_kod.count("@Environment(\\.dynamicTypeSize)") < 2:
        ihlaller.append("Y13 · WitnessSheet/WitnessRelicTile `dynamicTypeSize` okumuyor — ayar değişince yeniden çizilmez")

    return ihlaller, sayac


def main():
    ihlaller, sayac = kosu()
    print("═" * 74)
    print("THE WITNESS — vitrine seyirci · iOS içerik nöbeti")
    print(f"  kalem: {sayac.get('kalem', 0)} · witness dizesi: {sayac.get('dize', 0)} · swift: {sayac.get('swift', 0)}")
    print(f"  kanal kanıtı / ayna kaynağı kökü: {sayac.get('sunucu', '—')}")
    print(f"  hareket tabanı: {sayac.get('taban', '—')}")
    print("═" * 74)
    if ihlaller:
        for i in ihlaller:
            print(f"🔴 {i}")
        print(f"\n🔴 {len(ihlaller)} İHLAL")
        return 1
    if sayac.get("kalem", 0) == 0 or sayac.get("dize", 0) == 0 or sayac.get("swift", 0) == 0:
        print("🔴 Y0 · VAKUM — hiçbir kalem/dize/swift taranmadı; yeşil bu hâlde anlamsızdır")
        return 1
    print("🟢 TEMİZ — on üç yasa da tutuyor · ayna ≡ kaynak · görünürlük satılmıyor")
    return 0


if __name__ == "__main__":
    sys.exit(main())

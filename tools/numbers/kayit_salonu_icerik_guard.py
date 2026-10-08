#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""KAYIT SALONU — THE RECORD HALL · iOS içerik nöbeti (2026-09-10).

═══ NİYE VAR ═══════════════════════════════════════════════════════════════
Sunucu tarafı ZATEN çivili: `tests/icerik/kayit-salonu-nobet.test.ts` (on yasa,
50 iddia — bu makinede 2026-09-10 gece yeniden koşuldu). Bu nöbet ONUN İKİZİ
DEĞİLDİR: iOS'a inen AYNAYI çiviler. Kural BİR yerde durur — sunucu bildirimi
KANONDUR — ve ayna onun peşinden gider; ayna kanondan sapıyorsa, kanon
regex'le "cast" edilmez: `.ts` tsx ile GERÇEKTEN yüklenir ve okunur
([[feedback_cast_iddiadir]]).

Denetlediği yüzey:
  ContentPacks/kayit-salonu/kayit-salonu-icerik.json      (iOS tek kaynağı)
  ContentPacks/kayit-salonu/RecordHall.en.strings.pending
  ContentPacks/kayit-salonu/RecordHall.tr.strings.pending
  CryptoHighway/Components/RecordHall/RecordHallReading.swift   (saf çekirdek)
  CryptoHighway/**/RecordHall*.swift                             (yüzey doğduğunda)
  <sunucu>/src/content/kayit-salonu/kayit-salonu.icerik.ts (KANON — tsx ile okunur)
  <sunucu>/src/features/**  ·  prisma/schema.prisma  ·  prisma/migrations/0_baseline
  CryptoHighway/Extensions&Enums/RDLMotion.swift · Color.swift · Utils/MantraVault.swift
  (CANLI token ve eşik çapaları — sayı elle yazılmaz, canlı dosyadan okunur)

═══ ON İKİ YASA + VAKUM ════════════════════════════════════════════════════
 Y0  KANALSIZ İÇERİK YOK — JSON'daki her kalem (mantra · katman · alan · desen ·
     mühür) `_kanal_kumesi`nden BİR kanal adı taşır. Taşımayan kalem üretilmez.
 Y1  KANAL CANLI + BAYRAKSIZ — dört kanalın her biri sunucu deposunda ROLÜYLE
     bulunur (TANIM ayrı, ÇAĞRI ayrı; yorumlar ayıklanır —
     [[feedback_varlik_sorgusu_kordur]] · [[feedback_yorum_kodu_taklit_eder]]).
     `evaluateFlagsForUser` kanal dizinlerinde (lfa · leaderboard ·
     daily-challenge · leverage/activeMission) 0 isabet. Sunucu deposu
     bulunamazsa yasa KIRMIZI — bakılmayan yer yeşil sayılmaz
     ([[feedback_vakum_basari]]). ⚠ `src/features/mission/` bu listede
     BİLEREK YOK: ölçüldü (2026-09-10 gece), orada 2 isabet var — biri import,
     öteki `streakMilestonesEnabled` (THE ROAD §5.6, `STREAK_MILESTONES_ENABLED`):
     seri KİLOMETRE TAŞI ödüllerini kapılar, `recordActivity`nin gün/zincir
     sayacını değil. Salon ödül değil satır okur; sayaç bayraksızdır.
 Y2  AYNA ≡ KANON — katman adları · alan etiketleri/kaynakları/durumları ·
     desen adları/metinleri/seansları · mühür adı · oyuncu metinleri · eşik
     kimlikleri/değerleri · kanal eşlemesi kanonla BİREBİR. İki ÖLÇÜLMÜŞ sapma
     ADIYLA muaf: `yemin`→`gunun-mantrasi` (VOW bu oyunda doktrin hattı
     kuşanmak demek — CharacterHeroCard.swift:99 · SideMenuView.swift:88) ve
     `yemin-1/2`→`mantra-1/2`. Muafiyet TEK kimliğe yazılır, desene değil.
 Y3  KAZANILAN ≠ SATIN ALINAN — `edinim=kazanilan` ⟺ `token=brandGold`;
     `satin-alinan` bu sistemde YASAK (karşı taraf boş); brandGold/brandMuted
     hex'i CANLI `Color.swift`ten okunur — elle yazılmış hex kanon değildir.
 Y4  ÖLÜ VARIŞ YOK — `durum` PARK* ⇒ `yuzey` null; CANLI ⇒ yüzey yazılı. PARK
     desenin dize anahtarı YOK, CANLI desenin üçü de (title/body/session) VAR.
     Saf çekirdek `cagiran: null` diyorsa klasör dışından 0 çağrı vardır;
     çağıran doğduğu gün JSON güncellenmezse mühür BAYATTIR (AnteroomGate dersi).
 Y5  DÖRT KATMAN ÜCRETSİZ · SATILMAZ · ÖDÜL TEKRARLANMAZ — ücret/kilit/kırpma/
     bulanıklık/saklama penceresi YOK; `satis.satilir=false`; ikinci geçiş
     P1X basmaz ve KİLİDİ CANLI (`claimRedisKey` + `NX: true` sunucuda durur);
     mühür ödemez, geri alınmaz.
 Y6  DOSYA UYDURMAZ — ARSIVDE her alanın `Model.kolon`u `prisma/schema.prisma`
     gövdesinde GERÇEKTEN var; PARK alanın kaynağı null ve sebebi ≥40 karakter.
     Arşiv masası (LFAScoreEntry + iki indeks) şemada VE migration SQL'inde.
     Swift aynası YAPISAL: `RecordHallRun`/`RecordHallPosition` saklı alan
     sayısı = ARSIVDE alan sayısı; PARK alanın (fiyat yolu · tepe zincir ·
     drop · günün mantrası) Swift'te ALANI YOK — olmayan alan doldurulamaz.
 Y7  EŞİK UYDURULMAZ — her eşiğin dayanağı ≥40 karakter; ZINCIR ve GUN
     merdivenleri kesin artar; 10/25 zincir ve 7/30 gün CANLI
     `MantraVault.earnable` metinlerinde AYNEN durur; taban ölçü (3,7 sn) sunucu
     kalibrasyon bloğunda; Swift `filesRequired`/`returnDaysRequired` = desen eşiği.
 Y8  DİL — kanonun KENDİ yasak listeleri (aciliyet · zar · sakinleştirme ·
     saklama penceresi · referans IP) elle kopyalanmaz, kanondan okunur ve her
     oyuncu metninde 0 isabet; tek kelimeler KELİME olarak eşleşir ("yazar"
     içindeki "zar" zar dili değildir). Ad çakışması: ledger (sunucunun
     defteri) · vow/oath/sworn/yemin (doktrin hattı) · unsealed (mühür C
     anlamı; A ile C aynı ekranda buluşamaz) GEÇEMEZ.
 Y9  DİL PARİTESİ + [K] + YER TUTUCU — EN/TR anahtar kümeleri birebir; [K]
     mühürleri aynı ve [K] değeri TR'de de EN kalır; `%d`/`%@` yer tutucu
     kümeleri iki dilde aynı (uyuşmazlık çalışma anında çöker).
 Y10 HAREKET KAPISI + SAF ÇEKİRDEK — CANLI hareket `RDLMotion.honest/akici`
     üzerinden ve yalnız CANLI `RDLMotion.swift` token'larıyla; ölçülmemiş
     CANLI efektin tek meşru dayanağı `EMSAL:`; Canvas/TimelineView ölçümsüz
     CANLI olamaz; Reduce Motion hâli ≥40 karakter (boşluk değil dürüst hâl);
     `repeatForever` ⇒ `onDisappear`; izole ses yok; kutlama achievement
     host'a. RecordHall*.swift: doğrudan `withAnimation(` ve
     `.easeInOut(duration:` kaçağı YOK. Saf çekirdek yalnız `Foundation`
     ithal eder, `Date()`/UserDefaults/SwiftUI/StoreKit taşımaz;
     `--strict` ile `xcrun swiftc -typecheck` de koşar.
 Y11 ULAŞILABİLİRLİK — her katman ≤2 dokunuş · ≥44pt · VoiceOver DÜĞME;
     `recordhall.a11y.*` altı anahtar iki dilde; her katmanın boş durumu
     yazılı ve gövdesi var (çıplak "yok" yasak).
 VAKUM — 0 anahtar / 0 kanon kalemi / 0 yasak kelime taranmışsa yeşil YALANDIR.

═══ ÖRTÜLER (yalnız mutasyon sınavı için — canlı koşumda YOK) ═════════════
  KAYIT_SALONU_JSON             iOS tek kaynağı (kopya)
  KAYIT_SALONU_BEKLEYEN_DIZIN   iki bekleyen dize dosyasının dizini
  KAYIT_SALONU_KANON            kanon .ts yolu (kopya; tsx yine gerçek depodan)
  KAYIT_SALONU_SUNUCU           kanal kanıtı / şema / kilit için sunucu kökü
  KAYIT_SALONU_SWIFT_KOK        RecordHall*.swift + dış çağıran taraması kökü
  KAYIT_SALONU_CEKIRDEK         saf çekirdek dosyası (kopya)
  KAYIT_SALONU_RDL · KAYIT_SALONU_COLOR · KAYIT_SALONU_MANTRA_VAULT
Her örtü çıktıda `⚠ ÖRTÜ` satırıyla BASILIR; örtülü koşum kanonik koşum değildir.

═══ MUTASYON KANITI (karne/kayit-salonu/ + ContentPacks/kayit-salonu/mutasyon-karnesi-*.txt) ═
  MA1  JSON: FALL_FILE katmanından `kanal` silinir                → 🔴 Y0 (+Y2: kanal eşlemesi de kopar — çift örtü, kusur değil)
  MA2  sunucu kökü yok edilir                                     → 🔴 Y1
  MA3  yalnız ayna: EN `pattern.noLine.body` yeniden yazılır       → 🔴 Y2
  MA4  JSON: mühür token'ı brandMuted olur                         → 🔴 Y3
  MA5  JSON: PARK katman ROW'a yüzey atanır                        → 🔴 Y4
  MA6  JSON: FALL_FILE `kilitli: true`                             → 🔴 Y5
  MA7  JSON+kanon birlikte: `kapanis` kaynağı olmayan kolona       → 🔴 Y6
  MA8  JSON+kanon birlikte: desen eşiği 7→5                        → 🔴 Y7
  MA9  EN aynasına "Last chance — hurry."                          → 🔴 Y8
  MA10 EN aynasında "sworn" (ad çakışması)                         → 🔴 Y8
  MA11 TR'den iOS'a özgü bir anahtar silinir                       → 🔴 Y9
  MA12 JSON: hareket yolu `withAnimation(.easeInOut(duration:0.3))`→ 🔴 Y10
  MA13 RecordHallProbe.swift doğrudan withAnimation( taşır          → 🔴 Y10
  MA14 JSON: PATTERN 3 dokunuşa çıkar                              → 🔴 Y11
  MA15 dize deseni körleştirilir (VAKUM)                           → 🔴 (yeşil DÖNMEMELİ; 0 anahtar Y2/Y4/Y11'i de düşürür)
  Koşum 2026-09-10 gece: 18/18 beklendiği gibi, 13 mutasyon TEK YASA ile.
  MK1  EN aynasına yorum + satır sırası değişir                    → 🟢 KALMALI
  MK2  Swift YORUMUNDA withAnimation(                               → 🟢 KALMALI
  MK3  JSON: `komsu_hat` (oyuncuya görünmeyen) prozası düzenlenir  → 🟢 KALMALI
"""
import json
import os
import re
import subprocess
import sys
import unicodedata
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from rdl_tokenlari import pro_hex as _pro_hex  # noqa: E402  (M1-B1 · tema-indeksli token çözücüsü)
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)
PAKET = KOK / "ContentPacks/kayit-salonu"
EN_AD = "RecordHall.en.strings.pending"
TR_AD = "RecordHall.tr.strings.pending"
KANON_GORELI = "src/content/kayit-salonu/kayit-salonu.icerik.ts"

# Sunucu deposu — iki aday (worktree + ana kopya). Ayrı dallarda durabilirler;
# kanonu TAŞIYAN aday seçilir ve hangisi olduğu BASILIR.
SUNUCU_ADAYLARI = ortak_adaylar("ev")

# ── Y1: kanal → [(dosya, ROL deseni, rol adı)] — varlık değil ROL aranır.
KANAL_KANITI = {
    "omegatsu-zinciri": [
        ("src/features/lfa/lfa.leaderboard.ts", r"static\s+async\s+updateRank\s*\(", "TANIM"),
        ("src/features/lfa/lfa.socket.ts", r"LFALeaderboardService\.updateRank\(\s*userId", "ÇAĞRI"),
    ],
    "streak": [
        ("src/features/mission/mission.progress.service.ts", r"isFirstChainOfDay\s*=\s*type\s*===\s*['\"]EXECUTE['\"]", "TANIM"),
        ("src/features/lfa/lfa.socket.ts", r"recordActivity\(\s*userId\s*,\s*['\"]EXECUTE['\"]", "ÇAĞRI"),
    ],
    "gunluk-zincir": [
        ("src/features/daily-challenge/daily-challenge.service.ts", r"function\s+bugunkuZincir\s*\(", "TANIM"),
        ("src/features/daily-challenge/daily-challenge.service.ts", r"bugunkuZincir\(\s*progress\s*\)", "ÇAĞRI"),
    ],
    "dusus": [
        ("src/features/user/user-record.service.ts", r"['\"]ceremony\.firstFall['\"]\s*,", "TANIM (REKOR_ANAHTARLARI)"),
        ("src/features/leverage/activeMission/activeMission.service.ts", r"yuksekSuIsaretiYaz\(\s*userId\s*,\s*['\"]ceremony\.firstFall['\"]", "ÇAĞRI"),
    ],
}
BAYRAKSIZ_DIZINLER = [
    "src/features/lfa",
    "src/features/leaderboard",
    "src/features/daily-challenge",
    "src/features/leverage/activeMission",
]
# Kanon kanal adı (sunucu sözlüğü) → iOS kanal adı.
KANAL_ESLEME = {"LFA_COMBO": "omegatsu-zinciri", "STREAK": "streak", "ZINCIR": "gunluk-zincir", "DUSUS": "dusus"}

# ── Y2: kanon kimliği → dize anahtarı eşlemeleri (ayna hangi anahtarda yaşar).
KATMAN_BASLIK = {
    "ROW": "recordhall.rows.header",
    "FALL_FILE": "recordhall.file.header",
    "PATTERN": "recordhall.pattern.header",
    "SECOND_PASS": "recordhall.secondPass.header",
}
KATMAN_TANIM_METNI = {"ROW": "satir-tanimi", "FALL_FILE": "dosya-tanimi", "PATTERN": "desen-tanimi", "SECOND_PASS": "ikinci-gecis-tanimi"}
SATIR_ETIKET = {"tarih": "recordhall.row.date", "skor": "recordhall.row.score", "tepe-aps": "recordhall.row.peakAps"}
DOSYA_ETIKET = {
    "giris": "recordhall.file.entry",
    "likidasyon-cizgisi": "recordhall.file.liquidationLine",
    "hedef": "recordhall.file.yourTarget",
    "cizgi": "recordhall.file.yourLine",
    "kapanis": "recordhall.file.closingTick",
    "kapanis-sebebi": "recordhall.file.howItEnded",
    "acilis-ani": "recordhall.file.opened",
    "kapanis-ani": "recordhall.file.closed",
    "el-agirligi": "recordhall.file.power",
    "sembol": "recordhall.file.pair",
}
METIN_ANAHTARI = {
    "baslik": "recordhall.title",
    "tanim": "recordhall.intro",
    "satir-tanimi": "recordhall.rows.sub",
    "bos-satir": ("recordhall.rows.empty.title", "recordhall.rows.empty.body"),
    "dosya-tanimi": "recordhall.file.sub",
    "bos-dosya": ("recordhall.file.empty.title", "recordhall.file.empty.body"),
    "fiyat-yolu-park-cumlesi": "recordhall.file.pricePath",
    "desen-tanimi": "recordhall.pattern.sub",
    "bos-desen": ("recordhall.pattern.empty.files.title", "recordhall.pattern.empty.files.body"),
    "muhur-tanimi": "recordhall.lesson.body",
    "ikinci-gecis-tanimi": "recordhall.secondPass.body",
    "bos-ikinci-gecis": ("recordhall.secondPass.empty.title", "recordhall.secondPass.empty.body"),
    "lore": "recordhall.lore",
    "mantra": "recordhall.mantra",
    "mantra-kazanim-tarifi": None,  # dize değil: JSON mantralar[].earnedBy (MantraVault kalemi)
}
MUHUR_BASLIK = "recordhall.lesson.header"
ALAN_TAKMA = {"yemin": "gunun-mantrasi"}          # ölçülmüş sapma (VOW = doktrin hattı)
ESIK_TAKMA = {"yemin-1": "mantra-1", "yemin-2": "mantra-2"}
IMZA = " — The Reader"

# ── Y6: PARK alan kimliği → Swift'te DOĞMAMASI gereken alan adları.
PARK_ALAN_YASAGI = {
    "tepe-zincir": ["peakChain", "peakCombo", "chainPeak"],
    "drop": ["drop", "dropTier", "droppedItem"],
    "gunun-mantrasi": ["mantra", "vow", "mantraOfTheDay"],
    "fiyat-yolu": ["pricePath", "priceSeries", "candles", "ticks"],
}

# ── Y8: ad çakışması (ölçülmüş — bkz. başlık).
AD_CAKISMASI = ["ledger", "vow", "oath", "sworn", "unsworn", "yemin", "unsealed"]

# ── Y11
A11Y_ANAHTARLARI = [
    "recordhall.a11y.entry", "recordhall.a11y.day", "recordhall.a11y.file",
    "recordhall.a11y.pattern", "recordhall.a11y.lesson.taken", "recordhall.a11y.lesson.open",
]

DIZE_DESENI = re.compile(
    r'^\s*(?:/\*\s*(?P<muhur>\[K\])\s*\*/\s*)?'
    r'"(?P<anahtar>[^"]+)"\s*=\s*"(?P<deger>(?:[^"\\]|\\.)*)"\s*;'
)
YER_TUTUCU = re.compile(r"%(?:\d+\$)?[@dfsu]")
CEKIRDEK_TIPLERI = re.compile(r"\bRecordHall(?:Reading|Run|Day|Position|Pattern|PatternGate|CloseReason)\b")


class Hata(Exception):
    pass


def _gorunen_yol(p):
    """Depo kökünün adı + göreli yol: karne ve çıktı kişisel yol (ev dizini) taşımaz."""
    p = Path(p)
    kok = next((k for k in p.parents if (k / ".git").exists()), None)
    return f"{kok.name}/{p.relative_to(kok)}" if kok else p.name


def ortu(ad, varsayilan):
    v = os.environ.get(ad)
    if v:
        print(f"⚠ ÖRTÜ {ad}={v}")
        return Path(v)
    return varsayilan


def coz(s):
    return s.replace('\\"', '"').replace("\\n", "\n").replace("\\\\", "\\")


def dizeleri_oku(yol):
    """anahtar → (değer, [K]) — yorum ve sıra dikkate alınmaz."""
    tablo = {}
    for satir in yol.read_text(encoding="utf-8").splitlines():
        m = DIZE_DESENI.match(satir)
        if m:
            tablo[m.group("anahtar")] = (coz(m.group("deger")), m.group("muhur") is not None)
    return tablo


def yorumsuz(kaynak):
    """/* */ blokları ve satır başı // yorumları söker — yorum kodu taklit eder."""
    kaynak = re.sub(r"/\*[\s\S]*?\*/", " ", kaynak)
    return "\n".join(s for s in kaynak.splitlines() if not s.lstrip().startswith("//"))


def katla(s):
    s = unicodedata.normalize("NFKD", s.lower())
    s = "".join(ch for ch in s if not unicodedata.combining(ch))
    for a, b in (("ş", "s"), ("ı", "i"), ("ğ", "g"), ("ü", "u"), ("ö", "o"), ("ç", "c")):
        s = s.replace(a, b)
    return s


def kelimeler(metin):
    return set(p for p in re.split(r"[^\w']+", katla(metin)) if p)


def yasak_isabet(metin, kelime):
    """Çok kelimeli kalıp: katlanmış metinde alt dize. Tek kelime: KELİME olarak."""
    k = katla(kelime).strip()
    if " " in k:
        return k in katla(metin)
    return k in kelimeler(metin)


def imzasiz(s):
    return s[: -len(IMZA)] if s.endswith(IMZA) else s


def model_govdesi(sema, model):
    bas = sema.find(f"model {model} {{")
    if bas < 0:
        return ""
    son = sema.find("\n}", bas)
    return sema[bas: son if son >= 0 else len(sema)]


def model_kolonlari(sema, model):
    govde = model_govdesi(sema, model)
    adlar = []
    for satir in govde.split("\n")[1:]:
        if satir.strip().startswith("//") or "@@" in satir:
            continue
        m = re.match(r"^\s{2,}([a-zA-Z][a-zA-Z0-9_]*)\s+\S", satir)
        if m:
            adlar.append(m.group(1))
    return adlar


def swift_sakli_alanlar(kod, tip):
    bas = kod.find(f"struct {tip}")
    if bas < 0:
        return None
    son = kod.find("\n}", bas)
    govde = kod[bas: son if son >= 0 else len(kod)]
    return [a for a in re.findall(r"\bpublic\s+let\s+(\w+)\s*:", govde) if a != "id"]


def sunucu_bul(sunucu_ortu):
    if sunucu_ortu:
        return Path(sunucu_ortu) if (Path(sunucu_ortu) / "src/app.ts").exists() else None
    for k in SUNUCU_ADAYLARI:
        if (k / "src/app.ts").exists() and (k / KANON_GORELI).exists():
            return k
    for k in SUNUCU_ADAYLARI:
        if (k / "src/app.ts").exists():
            return k
    return None


def tsx_bul():
    for k in SUNUCU_ADAYLARI:
        t = k / "node_modules/.bin/tsx"
        if t.exists():
            return t
    return None


def kanon_oku(kanon_yolu):
    """Kanon .ts'yi tsx ile GERÇEKTEN yükler ve export'ları JSON olarak alır."""
    if not kanon_yolu.exists():
        raise Hata(f"kanon dosyası YOK: {kanon_yolu}")
    tsx = tsx_bul()
    if tsx is None:
        raise Hata("tsx bulunamadı — kanon YÜKLENEMEDİ (regex'le cast edilmez)")
    kod = (
        "import(%s).then(m=>{const d=(m.default&&Object.keys(m.default).length)?m.default:m;"
        "process.stdout.write(JSON.stringify(d))}).catch(e=>{process.stderr.write(String(e));process.exit(2)})"
        % json.dumps(str(kanon_yolu))
    )
    try:
        p = subprocess.run([str(tsx), "-e", kod], capture_output=True, text=True, timeout=90, cwd=str(tsx.parents[2]))
    except (OSError, subprocess.SubprocessError) as e:
        raise Hata(f"tsx koşamadı: {e}")
    if p.returncode != 0 or not p.stdout.strip():
        raise Hata(f"kanon yüklenemedi (exit {p.returncode}): {p.stderr.strip()[:200]}")
    try:
        return json.loads(p.stdout)
    except ValueError as e:
        raise Hata(f"kanon JSON çözülemedi: {e}")


def kalemleri_topla(veri):
    for bolum in ("mantralar", "katmanlar", "satir_alanlari", "dosya_alanlari", "desenler"):
        for i, kalem in enumerate(veri.get(bolum, [])):
            yield bolum, kalem.get("kimlik") or kalem.get("id") or f"{bolum}[{i}]", kalem
    if isinstance(veri.get("muhur"), dict):
        yield "muhur", veri["muhur"].get("kimlik", "muhur"), veri["muhur"]


def oyuncu_alanlari(veri):
    """JSON'da oyuncuya GÖRÜNEN metin alanları (proza/park sebepleri değil)."""
    for m in veri.get("mantralar", []):
        for k in ("EN", "earnedBy"):
            if m.get(k):
                yield f"json/mantra/{k}", m[k]
    for k in veri.get("katmanlar", []):
        for a in ("ad_EN", "ad_TR"):
            if k.get(a):
                yield f"json/katman/{k.get('kimlik')}/{a}", k[a]
    for bolum in ("satir_alanlari", "dosya_alanlari"):
        for al in veri.get(bolum, []):
            for a in ("etiket_EN", "etiket_TR"):
                if al.get(a):
                    yield f"json/{bolum}/{al.get('kimlik')}/{a}", al[a]
    for d in veri.get("desenler", []):
        for a in ("ad_EN", "ad_TR", "seans_EN"):
            if d.get(a):
                yield f"json/desen/{d.get('kimlik')}/{a}", d[a]
    mu = veri.get("muhur") or {}
    for a in ("ad_EN", "ad_TR"):
        if mu.get(a):
            yield f"json/muhur/{a}", mu[a]


def kosu(strict=False):
    ihlaller = []
    sayac = {"anahtar": 0, "kalem": 0, "yasak": 0, "swift": 0, "dis_cagri": 0}

    json_yolu = ortu("KAYIT_SALONU_JSON", PAKET / "kayit-salonu-icerik.json")
    bekleyen = ortu("KAYIT_SALONU_BEKLEYEN_DIZIN", PAKET)
    swift_kok = ortu("KAYIT_SALONU_SWIFT_KOK", KOK / "CryptoHighway")
    rdl = ortu("KAYIT_SALONU_RDL", KOK / "CryptoHighway/Extensions&Enums/RDLMotion.swift")
    color = ortu("KAYIT_SALONU_COLOR", KOK / "CryptoHighway/Extensions&Enums/Color.swift")
    mantra_vault = ortu("KAYIT_SALONU_MANTRA_VAULT", KOK / "CryptoHighway/Utils/MantraVault.swift")
    sunucu_ortu = os.environ.get("KAYIT_SALONU_SUNUCU")
    if sunucu_ortu:
        print(f"⚠ ÖRTÜ KAYIT_SALONU_SUNUCU={sunucu_ortu}")
    kanon_ortu = os.environ.get("KAYIT_SALONU_KANON")
    if kanon_ortu:
        print(f"⚠ ÖRTÜ KAYIT_SALONU_KANON={kanon_ortu}")

    if not json_yolu.exists():
        return [f"Y0 · iOS tek kaynağı YOK: {json_yolu}"], sayac
    veri = json.loads(json_yolu.read_text(encoding="utf-8"))
    kanal_kumesi = {k for k in veri.get("_kanal_kumesi", {}) if k != "aciklama"}

    cekirdek_goreli = (veri.get("saf_cekirdek") or {}).get("dosya") or "CryptoHighway/Components/RecordHall/RecordHallReading.swift"
    cekirdek = ortu("KAYIT_SALONU_CEKIRDEK", KOK / cekirdek_goreli)

    # ── disk aynası ───────────────────────────────────────────────────────
    disk = {}
    for etiket, ad in (("EN", EN_AD), ("TR", TR_AD)):
        yol = bekleyen / ad
        if not yol.exists():
            ihlaller.append(f"Y9 · ayna dosyası YOK: {yol}")
            continue
        disk[etiket] = dizeleri_oku(yol)
        sayac["anahtar"] += len(disk[etiket])
    en = disk.get("EN", {})
    tr = disk.get("TR", {})

    def en_deger(a):
        return en[a][0] if a in en else None

    def tr_deger(a):
        return tr[a][0] if a in tr else None

    # ── Y0 · KANALSIZ İÇERİK YOK ──────────────────────────────────────────
    for bolum, etiket, kalem in kalemleri_topla(veri):
        sayac["kalem"] += 1
        kanal = kalem.get("kanal")
        if not kanal:
            ihlaller.append(f"Y0 · {bolum}/{etiket}: `kanal` YOK — kanalsız içerik üretilmez")
        elif kanal not in kanal_kumesi:
            ihlaller.append(f"Y0 · {bolum}/{etiket}: `kanal`='{kanal}' kapalı kümede YOK")

    # ── Y1 · KANAL CANLI + BAYRAKSIZ ──────────────────────────────────────
    sunucu = sunucu_bul(sunucu_ortu)
    if sunucu is None:
        ihlaller.append("Y1 · sunucu deposu BULUNAMADI — kanal kanıtı OKUNAMADI; bakılmayan yer yeşil sayılmaz")
    else:
        sayac["sunucu"] = sunucu.name   # klasör adı: çıktı (ve karne) kişisel yol taşımaz
        for kanal in sorted(kanal_kumesi):
            if kanal not in KANAL_KANITI:
                ihlaller.append(f"Y1 · '{kanal}' kanalının kanıt reçetesi YOK")
                continue
            for dosya, desen, rol in KANAL_KANITI[kanal]:
                hedef = sunucu / dosya
                if not hedef.exists():
                    ihlaller.append(f"Y1 · '{kanal}': kanıt dosyası yok — {dosya}")
                    continue
                if not re.search(desen, yorumsuz(hedef.read_text(encoding="utf-8", errors="replace"))):
                    ihlaller.append(f"Y1 · '{kanal}': {rol} rolü bulunamadı — {dosya} içinde /{desen}/")
        for dizin in BAYRAKSIZ_DIZINLER:
            d = sunucu / dizin
            if not d.exists():
                ihlaller.append(f"Y1 · bayraksızlık ölçülemedi — dizin yok: {dizin}")
                continue
            for ts in sorted(d.rglob("*.ts")):
                if "evaluateFlagsForUser" in yorumsuz(ts.read_text(encoding="utf-8", errors="replace")):
                    ihlaller.append(f"Y1 · kanal bayrak arkasına girmiş: {ts.relative_to(sunucu)}")

    # ── kanon ─────────────────────────────────────────────────────────────
    kanon = None
    kanon_yolu = Path(kanon_ortu) if kanon_ortu else (sunucu_bul(None) or SUNUCU_ADAYLARI[0]) / KANON_GORELI
    try:
        kanon = kanon_oku(kanon_yolu)
        sayac["kanon"] = _gorunen_yol(kanon_yolu)   # depo adı + göreli yol: çıktı (ve karne) kişisel yol taşımaz
        sayac["kanon_kalem"] = sum(len(kanon.get(k, [])) for k in ("KATMANLAR", "SATIR_ALANLARI", "DOSYA_ALANLARI", "DESENLER", "METINLER", "ESIKLER"))
    except Hata as e:
        ihlaller.append(f"Y2 · KANON OKUNAMADI — {e}")

    # ── Y2 · AYNA ≡ KANON ─────────────────────────────────────────────────
    if kanon is not None:
        js_katman = {k.get("kimlik"): k for k in veri.get("katmanlar", [])}
        for kk in kanon.get("KATMANLAR", []):
            kim = kk["kimlik"]
            jk = js_katman.get(kim)
            if jk is None:
                ihlaller.append(f"Y2 · katman kanonda var, aynada YOK — {kim}")
                continue
            if jk.get("ad_EN") != kk["ad"] or jk.get("ad_TR") != kk["adTR"]:
                ihlaller.append(f"Y2 · katman adı kanondan SAPMIŞ — {kim}")
            anahtar = KATMAN_BASLIK.get(kim)
            if anahtar is None:
                ihlaller.append(f"Y2 · katman {kim} için başlık anahtarı eşlemesi YOK")
            else:
                if en_deger(anahtar) != kk["ad"]:
                    ihlaller.append(f"Y2 · EN: ayna kanondan SAPMIŞ — {anahtar}")
                if tr_deger(anahtar) != kk["adTR"]:
                    ihlaller.append(f"Y2 · TR: ayna kanondan SAPMIŞ — {anahtar}")
            # kanal eşlemesi: katmanın kanalı, kanondaki tanım metninin kanalıyla aynı
            tanim_kimligi = KATMAN_TANIM_METNI.get(kim)
            km = next((m for m in kanon.get("METINLER", []) if m["kimlik"] == tanim_kimligi), None)
            if km is not None and KANAL_ESLEME.get(km["kanal"]) != jk.get("kanal"):
                ihlaller.append(f"Y2 · katman {kim} kanalı ({jk.get('kanal')}) kanonun kanalından ({km['kanal']}) SAPMIŞ")

        for bolum, kanon_adi, etiket_haritasi in (("satir_alanlari", "SATIR_ALANLARI", SATIR_ETIKET), ("dosya_alanlari", "DOSYA_ALANLARI", DOSYA_ETIKET)):
            js = {a.get("kimlik"): a for a in veri.get(bolum, [])}
            for ka in kanon.get(kanon_adi, []):
                kim = ka["kimlik"]
                takma = ALAN_TAKMA.get(kim)
                ja = js.get(takma or kim)
                if ja is None:
                    ihlaller.append(f"Y2 · alan kanonda var, aynada YOK — {bolum}/{kim}")
                    continue
                if takma:
                    if "vow" not in (ja.get("parkSebebi") or "").lower():
                        ihlaller.append(f"Y2 · {bolum}/{kim}→{takma}: takma ad var ama ÖLÇÜLMÜŞ sebep (vow) yazılı değil")
                elif ja.get("etiket_EN") != ka["etiket"] or ja.get("etiket_TR") != ka["etiketTR"]:
                    ihlaller.append(f"Y2 · alan etiketi kanondan SAPMIŞ — {bolum}/{kim}")
                if ja.get("kaynak") != ka["kaynak"] or ja.get("durum") != ka["durum"]:
                    ihlaller.append(f"Y2 · alan kaynağı/durumu kanondan SAPMIŞ — {bolum}/{kim}")
                anahtar = etiket_haritasi.get(kim)
                if ka["durum"] == "ARSIVDE":
                    if anahtar is None:
                        ihlaller.append(f"Y2 · ARSIVDE alan {kim} için etiket anahtarı eşlemesi YOK")
                    else:
                        if en_deger(anahtar) != ka["etiket"]:
                            ihlaller.append(f"Y2 · EN: ayna kanondan SAPMIŞ — {anahtar}")
                        if tr_deger(anahtar) != ka["etiketTR"]:
                            ihlaller.append(f"Y2 · TR: ayna kanondan SAPMIŞ — {anahtar}")
                elif anahtar is not None and (anahtar in en or anahtar in tr):
                    ihlaller.append(f"Y2 · PARK alan {kim} dizede ETİKET taşıyor — olmayan alan çizilemez")

        js_desen = {d.get("kimlik"): d for d in veri.get("desenler", [])}
        for kd in kanon.get("DESENLER", []):
            kim = kd["kimlik"]
            jd = js_desen.get(kim)
            if jd is None:
                ihlaller.append(f"Y2 · desen kanonda var, aynada YOK — {kim}")
                continue
            if jd.get("ad_EN") != kd["ad"] or jd.get("ad_TR") != kd["adTR"]:
                ihlaller.append(f"Y2 · desen adı kanondan SAPMIŞ — {kim}")
            if jd.get("seans_EN") != kd["seansEN"]:
                ihlaller.append(f"Y2 · desen seansı kanondan SAPMIŞ — {kim}")
            if sorted(jd.get("olcut", [])) != sorted(kd["olcut"]):
                ihlaller.append(f"Y2 · desen ölçütü kanondan SAPMIŞ — {kim}")
            if not str(jd.get("durum", "")).startswith("PARK"):
                on = jd.get("id")
                for son, en_bek, tr_bek in (("title", kd["ad"], kd["adTR"]), ("body", kd["enMetin"], kd["trMetin"]), ("session", kd["seansEN"], kd["seansTR"])):
                    a = f"{on}.{son}"
                    if en_deger(a) != en_bek:
                        ihlaller.append(f"Y2 · EN: ayna kanondan SAPMIŞ — {a}")
                    if tr_deger(a) != tr_bek:
                        ihlaller.append(f"Y2 · TR: ayna kanondan SAPMIŞ — {a}")

        km = kanon.get("MUHUR", {})
        jm = veri.get("muhur") or {}
        if jm.get("ad_EN") != km.get("ad") or jm.get("ad_TR") != km.get("adTR"):
            ihlaller.append("Y2 · mühür adı kanondan SAPMIŞ")
        if en_deger(MUHUR_BASLIK) != km.get("ad") or tr_deger(MUHUR_BASLIK) != km.get("adTR"):
            ihlaller.append(f"Y2 · ayna kanondan SAPMIŞ — {MUHUR_BASLIK}")

        mantra = (veri.get("mantralar") or [{}])[0]
        for m in kanon.get("METINLER", []):
            kim = m["kimlik"]
            if kim not in METIN_ANAHTARI:
                ihlaller.append(f"Y2 · kanon metni {kim} için ayna eşlemesi YOK")
                continue
            hedef = METIN_ANAHTARI[kim]
            en_bek = m["enMetin"]
            tr_bek = m["trMetin"] if m["trMetin"] is not None else m["enMetin"]
            if hedef is None:
                if mantra.get("earnedBy") != en_bek:
                    ihlaller.append(f"Y2 · mantra kazanım tarifi kanondan SAPMIŞ — {kim}")
                continue
            if kim == "mantra":
                if mantra.get("EN") != en_bek:
                    ihlaller.append("Y2 · JSON mantra metni kanondan SAPMIŞ")
                if en_deger(hedef) is None or imzasiz(en_deger(hedef)) != imzasiz(en_bek):
                    ihlaller.append(f"Y2 · EN: ayna kanondan SAPMIŞ — {hedef}")
                if tr_deger(hedef) is None or imzasiz(tr_deger(hedef)) != imzasiz(tr_bek):
                    ihlaller.append(f"Y2 · TR: ayna kanondan SAPMIŞ — {hedef}")
                if not (en.get(hedef, ("", False))[1] and tr.get(hedef, ("", False))[1]):
                    ihlaller.append(f"Y2 · {hedef}: kanonda trMetin=null (doktrin damgası) ama aynada [K] mührü YOK")
                continue
            if isinstance(hedef, tuple):
                b, g = hedef
                en_var = None if (en_deger(b) is None or en_deger(g) is None) else f"{en_deger(b)}. {en_deger(g)}"
                tr_var = None if (tr_deger(b) is None or tr_deger(g) is None) else f"{tr_deger(b)}. {tr_deger(g)}"
                if en_var != en_bek:
                    ihlaller.append(f"Y2 · EN: ayna kanondan SAPMIŞ — {b} + {g}")
                if tr_var != tr_bek:
                    ihlaller.append(f"Y2 · TR: ayna kanondan SAPMIŞ — {b} + {g}")
            else:
                if en_deger(hedef) != en_bek:
                    ihlaller.append(f"Y2 · EN: ayna kanondan SAPMIŞ — {hedef}")
                if tr_deger(hedef) != tr_bek:
                    ihlaller.append(f"Y2 · TR: ayna kanondan SAPMIŞ — {hedef}")

        js_esik = {e.get("kimlik"): e for e in veri.get("esikler", [])}
        for ke in kanon.get("ESIKLER", []):
            kim = ESIK_TAKMA.get(ke["kimlik"], ke["kimlik"])
            je = js_esik.get(kim)
            if je is None:
                ihlaller.append(f"Y2 · eşik kanonda var, aynada YOK — {ke['kimlik']}")
            elif je.get("olcu") != ke["olcu"] or je.get("deger") != ke["deger"]:
                ihlaller.append(f"Y2 · eşik ölçüsü/değeri kanondan SAPMIŞ — {kim}")
        for kk in kanon.get("KANAL_KANITI", []):
            if KANAL_ESLEME.get(kk["kanal"]) not in kanal_kumesi:
                ihlaller.append(f"Y2 · kanon kanalı {kk['kanal']} iOS kümesinde karşılıksız")

    # ── Y3 · KAZANILAN ≠ SATIN ALINAN ─────────────────────────────────────
    for bolum, etiket, kalem in kalemleri_topla(veri):
        edinim, token = kalem.get("edinim"), kalem.get("token")
        if edinim is None and token is None:
            continue
        if edinim == "satin-alinan":
            ihlaller.append(f"Y3 · {bolum}/{etiket}: bu sistemde `satin-alinan` edinim YASAK — karşı taraf boştur")
        if edinim == "kazanilan" and token != "brandGold":
            ihlaller.append(f"Y3 · {bolum}/{etiket}: kazanılan kalem brandGold DEĞİL ('{token}')")
        if edinim != "kazanilan" and token == "brandGold":
            ihlaller.append(f"Y3 · {bolum}/{etiket}: kazanılmayan kalem brandGold TAŞIYOR")
    gd = veri.get("gorsel_dil") or {}
    if gd.get("kazanilan_token") != "brandGold":
        ihlaller.append("Y3 · gorsel_dil.kazanilan_token brandGold değil")
    if "YOK" not in str(gd.get("satin_alinan", "")).upper():
        ihlaller.append("Y3 · gorsel_dil.satin_alinan: satın alınan tarafın YOKLUĞU yazılı değil")
    if color.exists():
        cs = color.read_text(encoding="utf-8", errors="replace")
        for token, alan in (("brandGold", "kazanilan_hex"), ("brandMuted", "notr_hex")):
            # M1-B1 (2026-09-21): tema-indeksli token'ın şekli `static let`
            # değil; hex'i ortak çözücü verir (Pro = bugünkü görünüm).
            kanon_hex = _pro_hex(token)   # ⚠ `kanon` adı bu gövdede DOLU (satır 826)
            if not kanon_hex:
                ihlaller.append(f"Y3 · Color.swift'te `{token}` tanımı okunamadı")
            elif str(gd.get(alan, "")).upper() != kanon_hex:
                ihlaller.append(f"Y3 · gorsel_dil.{alan}='{gd.get(alan)}' canlı `{token}` ({kanon_hex}) ile AYRIŞIYOR")
    else:
        ihlaller.append(f"Y3 · Color.swift YOK: {color} — token doğrulanamadı")

    # ── Y4 · ÖLÜ VARIŞ YOK ────────────────────────────────────────────────
    for bolum in ("mantralar", "katmanlar", "desenler"):
        for kalem in veri.get(bolum, []):
            if "durum" not in kalem:
                ihlaller.append(f"Y4 · {bolum}/{kalem.get('kimlik') or kalem.get('id')}: `durum` YOK")
                continue
            parkli = str(kalem["durum"]).startswith("PARK")
            yuzey = kalem.get("yuzey")
            etiket = kalem.get("kimlik") or kalem.get("id")
            if parkli and yuzey is not None:
                ihlaller.append(f"Y4 · {bolum}/{etiket}: PARK edilmiş kalem yüzeye bağlı ('{str(yuzey)[:40]}') — ölü varış")
            if not parkli and not yuzey:
                ihlaller.append(f"Y4 · {bolum}/{etiket}: park DEĞİL ama yüzeyi yok — sahipsiz kalem")
    for d in veri.get("desenler", []):
        on = d.get("id")
        anahtarlar = [f"{on}.{s}" for s in ("title", "body", "session")]
        parkli = str(d.get("durum", "")).startswith("PARK")
        for a in anahtarlar:
            var = a in en or a in tr
            if parkli and var:
                ihlaller.append(f"Y4 · PARK desen {d.get('kimlik')} dize taşıyor — {a}")
            if not parkli and not (a in en and a in tr):
                ihlaller.append(f"Y4 · CANLI desen {d.get('kimlik')} dizesi eksik — {a}")
    sc = veri.get("saf_cekirdek") or {}
    dis = []
    if swift_kok.exists():
        for swift in swift_kok.rglob("*.swift"):
            if "RecordHall" in {p.name for p in swift.parents}:
                continue
            if CEKIRDEK_TIPLERI.search(yorumsuz(swift.read_text(encoding="utf-8", errors="replace"))):
                dis.append(swift.name)
    sayac["dis_cagri"] = len(dis)
    if sc.get("cagiran") is None and dis:
        ihlaller.append(f"Y4 · saf çekirdek 'çağıranı yok' diyor ama dışarıdan {len(dis)} çağrı var — mühür bayat ya da çağrı kaçak: {', '.join(dis[:3])}")
    if sc.get("cagiran") is not None and not dis:
        ihlaller.append("Y4 · saf çekirdek çağıran yazıyor ama kimse çağırmıyor — ölü kapı")

    # ── Y5 · ÜCRETSİZ · SATILMAZ · ÖDÜL TEKRARLANMAZ ──────────────────────
    for k in veri.get("katmanlar", []):
        kim = k.get("kimlik")
        for alan in ("ucretli", "kilitli", "kirpilir", "bulanik"):
            if k.get(alan) is not False:
                ihlaller.append(f"Y5 · katman {kim}: {alan}={k.get(alan)!r} — dört katman da ücretsiz, kapı ardı sessiz kayıptır")
        if k.get("saklamaPenceresiGun") is not None:
            ihlaller.append(f"Y5 · katman {kim}: saklama penceresi var — pencere bir kıtlık kaldıracıdır")
    st = veri.get("satis") or {}
    if st.get("satilir") is not False or st.get("kirpilipSatilir") is not False:
        ihlaller.append("Y5 · satis: satılır/kırpılıp satılır — salon SATILMAZ")
    if st.get("saklamaPenceresiGun") is not None or st.get("kilitliKatmanSayisi", 1) != 0:
        ihlaller.append("Y5 · satis: saklama penceresi ya da kilitli katman var")
    ig = veri.get("ikinci_gecis") or {}
    if ig.get("odulOder") is not False or ig.get("p1xBasar") is not False:
        ihlaller.append("Y5 · ikinci geçiş ödül/P1X ödüyor — ödül TEKRARLANMAZ")
    jm = veri.get("muhur") or {}
    if jm.get("odulOder") is not False or jm.get("p1xBasar") is not False or jm.get("geriAlinir") is not False:
        ihlaller.append("Y5 · mühür ödüyor ya da geri alınıyor — mühür bir kayıttır")
    if sunucu is not None:
        kilit = sunucu / str(ig.get("kilitDosyasi", ""))
        if not ig.get("kilitDosyasi") or not kilit.exists():
            ihlaller.append(f"Y5 · ikinci geçiş kilit dosyası yok — {ig.get('kilitDosyasi')}")
        else:
            kod = yorumsuz(kilit.read_text(encoding="utf-8", errors="replace"))
            if not re.search(r"function\s+" + re.escape(str(ig.get("kilitSembolu", "claimRedisKey"))) + r"\s*\(", kod):
                ihlaller.append("Y5 · ikinci geçiş kilidi TANIMSIZ — kilitSembolu bulunamadı")
            if str(ig.get("kilitKalibi", "NX: true")) not in kod:
                ihlaller.append("Y5 · ikinci geçiş kilidi ATOMİK DEĞİL — kilitKalibi bulunamadı")

    # ── Y6 · DOSYA UYDURMAZ ───────────────────────────────────────────────
    sema = None
    if sunucu is not None:
        sema_yolu = sunucu / "prisma/schema.prisma"
        if sema_yolu.exists():
            sema = re.sub(r"^\s*///.*$", "", sema_yolu.read_text(encoding="utf-8", errors="replace"), flags=re.M)
        else:
            ihlaller.append("Y6 · prisma/schema.prisma YOK — alan kaynağı doğrulanamadı")
    arsiv_sayimi = {"satir_alanlari": 0, "dosya_alanlari": 0}
    for bolum in ("satir_alanlari", "dosya_alanlari"):
        for al in veri.get(bolum, []):
            kim, durum, kaynak = al.get("kimlik"), al.get("durum"), al.get("kaynak")
            if durum == "ARSIVDE":
                arsiv_sayimi[bolum] += 1
                m = re.match(r"^(\w+)\.(\w+)$", str(kaynak or ""))
                if not m:
                    ihlaller.append(f"Y6 · {bolum}/{kim}: ARSIVDE ama kaynak `Model.kolon` biçiminde değil ({kaynak!r})")
                elif sema is not None:
                    kolonlar = model_kolonlari(sema, m.group(1))
                    if not kolonlar:
                        ihlaller.append(f"Y6 · {bolum}/{kim}: model {m.group(1)} şemada YOK")
                    elif m.group(2) not in kolonlar:
                        ihlaller.append(f"Y6 · {bolum}/{kim}: kolon {kaynak} şemada YOK — dosya uydurmaz")
            elif str(durum).startswith("PARK"):
                if kaynak is not None:
                    ihlaller.append(f"Y6 · {bolum}/{kim}: PARK ama kaynak yazılı ({kaynak})")
                if len(str(al.get("parkSebebi") or "").strip()) < 40:
                    ihlaller.append(f"Y6 · {bolum}/{kim}: PARK ama sebep yok/kısa — park bir sessizlik değil CÜMLEDİR")
            else:
                ihlaller.append(f"Y6 · {bolum}/{kim}: durum '{durum}' tanınmıyor")
    if sema is not None:
        govde = model_govdesi(sema, "LFAScoreEntry")
        for k in ("userId", "score", "mr", "scoredAt"):
            if k not in model_kolonlari(sema, "LFAScoreEntry"):
                ihlaller.append(f"Y6 · arşiv masası LFAScoreEntry.{k} şemada YOK")
        for idx in ("@@index([userId, scoredAt])", "@@index([userId, score, mr])"):
            if idx not in govde:
                ihlaller.append(f"Y6 · arşiv masası indeksi şemada YOK — {idx}")
        sql = sunucu / "prisma/migrations/0_baseline/migration.sql"
        if not sql.exists():
            ihlaller.append("Y6 · migration SQL YOK — masa kurulu iddiası doğrulanamadı")
        else:
            s = sql.read_text(encoding="utf-8", errors="replace")
            for parca in ('CREATE TABLE "LFAScoreEntry"', 'CREATE INDEX "LFAScoreEntry_userId_scoredAt_idx"', 'CREATE INDEX "LFAScoreEntry_userId_score_mr_idx"'):
                if parca not in s:
                    ihlaller.append(f"Y6 · migration SQL'de yok — {parca}")
    if cekirdek.exists():
        kod = yorumsuz(cekirdek.read_text(encoding="utf-8", errors="replace"))
        for tip, bolum in (("RecordHallRun", "satir_alanlari"), ("RecordHallPosition", "dosya_alanlari")):
            alanlar = swift_sakli_alanlar(kod, tip)
            if alanlar is None:
                ihlaller.append(f"Y6 · saf çekirdekte `struct {tip}` YOK")
            elif len(alanlar) != arsiv_sayimi[bolum]:
                ihlaller.append(f"Y6 · {tip} {len(alanlar)} saklı alan taşıyor, ARSIVDE {bolum} sayısı {arsiv_sayimi[bolum]} — ayna yapısal değil")
        for kim, adlar in PARK_ALAN_YASAGI.items():
            for ad in adlar:
                if re.search(r"\b(?:let|var)\s+" + re.escape(ad) + r"\s*:", kod):
                    ihlaller.append(f"Y6 · PARK alan '{kim}' Swift'te `{ad}` olarak DOĞMUŞ — olmayan alan doldurulamaz")
    else:
        ihlaller.append(f"Y6 · saf çekirdek dosyası YOK: {cekirdek}")

    # ── Y7 · EŞİK UYDURULMAZ ──────────────────────────────────────────────
    esikler = veri.get("esikler", [])
    mv = mantra_vault.read_text(encoding="utf-8", errors="replace") if mantra_vault.exists() else None
    if mv is None:
        ihlaller.append(f"Y7 · MantraVault.swift YOK: {mantra_vault} — eşik çapaları doğrulanamadı")
    son = {"ZINCIR": 0, "GUN": 0}
    for e in esikler:
        kim, olcu, deger = e.get("kimlik"), e.get("olcu"), e.get("deger")
        if len(str(e.get("dayanak") or "").strip()) < 40:
            ihlaller.append(f"Y7 · eşik {kim}: dayanak yok/kısa — eşik uydurulmaz")
        if olcu in son:
            if not isinstance(deger, (int, float)) or deger <= son[olcu]:
                ihlaller.append(f"Y7 · eşik {kim}: {olcu} merdiveni kesin artmıyor ({son[olcu]} → {deger})")
            else:
                son[olcu] = deger
        elif olcu == "OLAY":
            if deger is not None or "ceremony.firstFall" not in str(e.get("dayanak", "")):
                ihlaller.append(f"Y7 · eşik {kim}: OLAY eşiği sayı taşıyor ya da çapası (ceremony.firstFall) yazılı değil")
        else:
            ihlaller.append(f"Y7 · eşik {kim}: ölçü '{olcu}' tanınmıyor")
        if mv is not None:
            if olcu == "ZINCIR" and str(kim).startswith("mantra-"):
                if f'earnedBy: "{deger} Omegatsu chains"' not in mv:
                    ihlaller.append(f"Y7 · eşik {kim}={deger}: MantraVault.earnable'da '{deger} Omegatsu chains' YOK — sayı yayınlanmış sabit değil")
            if olcu == "GUN":
                if f'earnedBy: "a {deger}-day return streak"' not in mv:
                    ihlaller.append(f"Y7 · eşik {kim}={deger}: MantraVault.earnable'da 'a {deger}-day return streak' YOK")
    desen_esigi = next((e.get("deger") for e in esikler if e.get("kimlik") == "desen"), None)
    if cekirdek.exists() and desen_esigi is not None:
        kod = yorumsuz(cekirdek.read_text(encoding="utf-8", errors="replace"))
        for sabit in ("filesRequired", "returnDaysRequired"):
            m = re.search(r"static\s+let\s+" + sabit + r"\s*=\s*(\d+)", kod)
            if not m:
                ihlaller.append(f"Y7 · saf çekirdekte `{sabit}` sabiti YOK")
            elif int(m.group(1)) != int(desen_esigi):
                ihlaller.append(f"Y7 · saf çekirdek {sabit}={m.group(1)} ≠ desen eşiği {desen_esigi}")
    to = veri.get("taban_olcu") or {}
    if to.get("zincirAltSinirSn") != 3.7:
        ihlaller.append(f"Y7 · taban ölçü {to.get('zincirAltSinirSn')} — kalibrasyon bloğu 3,7 sn der")
    if sunucu is not None:
        cfg = sunucu / str(to.get("dayanakDosyasi", ""))
        if not to.get("dayanakDosyasi") or not cfg.exists() or "3,7 sn" not in cfg.read_text(encoding="utf-8", errors="replace"):
            ihlaller.append("Y7 · taban ölçünün dayanağı (3,7 sn kalibrasyon bloğu) sunucu config'inde bulunamadı")

    # ── Y8 · DİL ──────────────────────────────────────────────────────────
    metinler = [(f"{d}/{a}", v[0]) for d, tablo in disk.items() for a, v in tablo.items()]
    metinler.extend(oyuncu_alanlari(veri))
    yasak_listeleri = []
    if kanon is not None:
        for ad, etiket in (("YASAK_ACILIYET", "sahte aciliyet"), ("YASAK_ZAR", "zar dili"), ("YASAK_SAKINLESTIRME", "sakinleştirme"), ("YASAK_SAKLAMA", "saklama penceresi dili"), ("YASAK_REFERANS_IP", "referans IP")):
            liste = kanon.get(ad) or []
            if not liste:
                ihlaller.append(f"Y8 · kanon yasak listesi BOŞ/YOK — {ad}")
            yasak_listeleri.append((etiket, liste))
    yasak_listeleri.append(("ad çakışması", AD_CAKISMASI))
    sayac["yasak"] = sum(len(l) for _, l in yasak_listeleri)
    for yer, metin in metinler:
        for etiket, liste in yasak_listeleri:
            for k in liste:
                if yasak_isabet(metin, k):
                    ihlaller.append(f"Y8 · {yer}: {etiket} — '{k}'")

    # ── Y9 · DİL PARİTESİ + [K] + YER TUTUCU ──────────────────────────────
    if en and tr:
        for eksik in sorted(set(en) - set(tr)):
            ihlaller.append(f"Y9 · TR'de EKSİK anahtar: {eksik}")
        for fazla in sorted(set(tr) - set(en)):
            ihlaller.append(f"Y9 · EN'de EKSİK anahtar: {fazla}")
        for a in sorted(set(en) & set(tr)):
            (ed, em), (td, tm) = en[a], tr[a]
            if em != tm:
                ihlaller.append(f"Y9 · {a}: [K] mührü iki dosyada AYRIŞIYOR")
            elif em and ed != td:
                ihlaller.append(f"Y9 · {a}: [K] damgası TR'de ÇEVRİLMİŞ — damga EN kalır")
            if sorted(YER_TUTUCU.findall(ed)) != sorted(YER_TUTUCU.findall(td)):
                ihlaller.append(f"Y9 · {a}: yer tutucu kümesi iki dilde farklı — çalışma anında çöker")

    # ── Y10 · HAREKET KAPISI + SAF ÇEKİRDEK ───────────────────────────────
    rdl_tokenlar = set()
    if rdl.exists():
        rdl_tokenlar = set(re.findall(r"static\s+(?:let|func)\s+(\w+)", yorumsuz(rdl.read_text(encoding="utf-8", errors="replace"))))
    else:
        ihlaller.append(f"Y10 · RDLMotion.swift YOK: {rdl}")
    for h in veri.get("hareket", []):
        kim, durum, yol = h.get("kimlik"), h.get("durum"), h.get("rdlYolu")
        if durum == "CANLI":
            if not yol or not re.match(r"^RDLMotion\.(honest|akici)\(", yol):
                ihlaller.append(f"Y10 · hareket {kim}: CANLI ama RDLMotion.honest/akici kapısından geçmiyor ({yol!r})")
            if yol and re.search(r"withAnimation\s*\(|easeInOut\s*\(\s*duration", yol):
                ihlaller.append(f"Y10 · hareket {kim}: doğrudan withAnimation/easeInOut(duration:) kaçağı — Reduce Motion kapısını atlar")
            if yol and rdl_tokenlar:
                for t in re.findall(r"RDLMotion\.(\w+)", yol):
                    if t not in rdl_tokenlar:
                        ihlaller.append(f"Y10 · hareket {kim}: `RDLMotion.{t}` canlı sözlükte YOK")
            if not h.get("olculdu") and not str(h.get("dayanak", "")).startswith("EMSAL:"):
                ihlaller.append(f"Y10 · hareket {kim}: ölçülmemiş CANLI efektin tek meşru dayanağı EMSAL'dir")
            if h.get("timelineViewVeyaCanvas") and not h.get("olculdu"):
                ihlaller.append(f"Y10 · hareket {kim}: Canvas/TimelineView ölçümsüz CANLI olamaz")
        elif durum == "PARK-OLCUM":
            if yol is not None:
                ihlaller.append(f"Y10 · hareket {kim}: PARK ama RDL yolu yazılı")
        else:
            ihlaller.append(f"Y10 · hareket {kim}: durum '{durum}' tanınmıyor")
        if len(str(h.get("reduceMotionHali") or "").strip()) < 40:
            ihlaller.append(f"Y10 · hareket {kim}: Reduce Motion hâli yazılı değil — boşluk değil DÜRÜST hâl")
        # CANLI efektin döngüsü CÜMLEDİR (başlar/durur); PARK efektin döngüsü
        # "Yok (park)." diye YAZILI olmak zorunda — boş bırakılamaz, ama
        # olmayan bir döngüyü uzun anlatmak da uydurma olurdu (kanon aynı).
        dongu = str(h.get("yasamDongusu") or "").strip()
        if (durum == "CANLI" and len(dongu) < 20) or not dongu:
            ihlaller.append(f"Y10 · hareket {kim}: yaşam döngüsü yazılı değil")
        if h.get("repeatForever") and "onDisappear" not in str(h.get("yasamDongusu", "")):
            ihlaller.append(f"Y10 · hareket {kim}: repeatForever var, onDisappear ile durmuyor")
        if h.get("izoleSes"):
            ihlaller.append(f"Y10 · hareket {kim}: izole ses = gürültü")
    if "achievement host" not in str(veri.get("kutlama", "")).lower():
        ihlaller.append("Y10 · kutlama: achievement host'a bağlanma kuralı yazılı değil")
    if swift_kok.exists():
        for swift in sorted(swift_kok.rglob("RecordHall*.swift")):
            sayac["swift"] += 1
            kod = yorumsuz(swift.read_text(encoding="utf-8", errors="replace"))
            if re.search(r"\bwithAnimation\s*\(", kod):
                ihlaller.append(f"Y10 · {swift.name}: doğrudan `withAnimation(` — RDLMotion.honest/akici kapısını atlar")
            if re.search(r"easeInOut\s*\(\s*duration\s*:", kod):
                ihlaller.append(f"Y10 · {swift.name}: `.easeInOut(duration:` kaçağı — süre token'dan gelir")
            if "repeatForever" in kod and "onDisappear" not in kod:
                ihlaller.append(f"Y10 · {swift.name}: `repeatForever` var, `onDisappear` YOK")
    if cekirdek.exists():
        ham = cekirdek.read_text(encoding="utf-8", errors="replace")
        kod = yorumsuz(ham)
        ithaller = set(re.findall(r"^\s*import\s+(\w+)", kod, flags=re.M))
        if ithaller != {"Foundation"}:
            ihlaller.append(f"Y10 · saf çekirdek yalnız Foundation ithal eder; bulunan: {sorted(ithaller)}")
        for desen, ad in ((r"\bDate\(\)", "Date() — saat girdi olmalı (saatsiz türetme)"), (r"\bUserDefaults\b", "UserDefaults — depolama yok"), (r"\bStoreKit\b|\bSKProduct\b|\bpurchase", "mağazaya yol"), (r"\bURL\(", "URL — ağ yok")):
            if re.search(desen, kod):
                ihlaller.append(f"Y10 · saf çekirdek {ad} taşıyor")
        if strict:
            try:
                p = subprocess.run(["xcrun", "swiftc", "-typecheck", "-parse-as-library", str(cekirdek), str(KOK / "CryptoHighway/Utils/BuyukHarf.swift")], capture_output=True, text=True, timeout=240)
                sayac["typecheck"] = f"exit={p.returncode}"
                if p.returncode != 0:
                    ihlaller.append(f"Y10 · saf çekirdek typecheck KIRMIZI: {p.stderr.strip().splitlines()[:1]}")
            except (OSError, subprocess.SubprocessError) as e:
                ihlaller.append(f"Y10 · typecheck koşamadı: {e}")
        else:
            sayac["typecheck"] = "atlandı (--strict değil)"

    # ── Y11 · ULAŞILABİLİRLİK ─────────────────────────────────────────────
    ux = veri.get("ux") or {}
    katman_kimlikleri = {k.get("kimlik") for k in veri.get("katmanlar", [])}
    goruldu = set()
    for d in ux.get("dokunus", []):
        kat = d.get("katman")
        goruldu.add(kat)
        if not isinstance(d.get("dokunusSayisi"), int) or d["dokunusSayisi"] > 2:
            ihlaller.append(f"Y11 · {kat}: {d.get('dokunusSayisi')} dokunuş — kazanılmış şey uzakta durmaz (≤2)")
        if not isinstance(d.get("hedefAlaniPt"), (int, float)) or d["hedefAlaniPt"] < 44:
            ihlaller.append(f"Y11 · {kat}: hedef alanı {d.get('hedefAlaniPt')}pt < 44")
        if d.get("voiceOverRolu") != "DÜĞME":
            ihlaller.append(f"Y11 · {kat}: tap jesti VoiceOver'a DÜĞME demiyor")
    for kat in sorted(katman_kimlikleri - goruldu):
        ihlaller.append(f"Y11 · katman {kat} için dokunuş yolu yazılı değil")
    for a in A11Y_ANAHTARLARI:
        if a not in en or a not in tr:
            ihlaller.append(f"Y11 · VoiceOver anahtarı eksik — {a}")
    for k in veri.get("katmanlar", []):
        b = k.get("bosDurumAnahtari")
        if not b:
            ihlaller.append(f"Y11 · katman {k.get('kimlik')}: boş durum anahtarı YOK")
            continue
        g = b.replace(".title", ".body")
        for a in (b, g):
            if a not in en or a not in tr:
                ihlaller.append(f"Y11 · katman {k.get('kimlik')}: boş durum dizesi eksik — {a} (çıplak 'yok' yasak)")
    for kaynak, alan in ((gd, "hedef_alani_pt"), ((ux.get("erisilebilirlik") or {}), "hedef_alani_pt")):
        if not isinstance(kaynak.get(alan), (int, float)) or kaynak.get(alan) < 44:
            ihlaller.append(f"Y11 · {alan}={kaynak.get(alan)} < 44")

    return ihlaller, sayac


def main():
    strict = "--strict" in sys.argv[1:]
    ihlaller, sayac = kosu(strict=strict)
    print("═" * 74)
    print("KAYIT SALONU — THE RECORD HALL · iOS içerik nöbeti" + (" (--strict)" if strict else ""))
    print(f"  ayna anahtar: {sayac.get('anahtar', 0)} · iOS kalem: {sayac.get('kalem', 0)} · kanon kalem: {sayac.get('kanon_kalem', 0)} · yasak kelime: {sayac.get('yasak', 0)} · RecordHall*.swift: {sayac.get('swift', 0)} · dış çağrı: {sayac.get('dis_cagri', 0)}")
    print(f"  kanon: {sayac.get('kanon', '—')}")
    print(f"  kanal kanıtı kökü: {sayac.get('sunucu', '—')} · typecheck: {sayac.get('typecheck', '—')}")
    print("═" * 74)
    if ihlaller:
        for i in ihlaller:
            print(f"🔴 {i}")
        print(f"\n🔴 {len(ihlaller)} İHLAL")
        return 1
    if sayac.get("anahtar", 0) == 0 or sayac.get("kalem", 0) == 0 or sayac.get("yasak", 0) == 0 or sayac.get("kanon_kalem", 0) == 0:
        print("🔴 VAKUM — hiçbir anahtar/kalem/yasak kelime/kanon kalemi taranmadı; yeşil bu hâlde anlamsızdır")
        return 1
    print(f"✅ TEMİZ — on iki yasa tutuyor · {sayac['anahtar']} anahtar · ayna ≡ kanon")
    return 0


if __name__ == "__main__":
    sys.exit(main())

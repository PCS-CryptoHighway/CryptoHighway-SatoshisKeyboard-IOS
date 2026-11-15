#!/usr/bin/env python3
"""
TR ETİKET KOPYASI — TR ekranda İngilizce kalan KISA etiket (sk-dil-tarama, 2026-09-30)

═══ BULGU ════════════════════════════════════════════════════════════════
Orkestra, efsane karesinde (`IOS-efsane/karne/efsane/sonra-tr.png`): TR dilde
Forge seçicisi "KEYBOARD & MASTER" · "KEYBOARDS" başlıkları ve "TRIAL"
rozetiyle duruyordu. Anahtarlar TR tablosunda VARDI; değerleri EN'in bayt
kopyasıydı. Hiçbir kapı görmedi:
  · `sk_dil_kapsami_guard` anahtarın VARLIĞINA bakar → var.
  · `cevirisiz_kopya_guard` yalnız NESRİ sayar (işlev kelimesi ya da 4+
    kelime); 1–3 kelimelik etiketi "ad" sayıp atlar → "TRIAL" ad sanıldı.
  · `kanonik_ad_guard` FAZLA çeviriyi ölçer, eksiğini değil.
Aynı turda iki komşu delik daha ölçüldü: `chat.block.*` · `chat.report.*`
dört anahtarı İKİ tabloda da yoktu (ekrana ham anahtar basılıyordu) ve
ParallelLanes TR tablosunda iki anahtar eksikti (bilinçli [K] — aşağıda).

═══ YASA ═════════════════════════════════════════════════════════════════
F3.1: "Oyuncunun kazandığı ad TEK DİLDEDİR; oyuncuya bir şey anlatan her
kelime oyuncunun dilindedir." Kısa etiket de bir şey anlatır: "TRIAL" ürün
adı değil süre tanımıdır (TR tablosundaki [K] notu: TRIAL/DENEME ayrımı →
çevrildi); "&" bir bağlaçtır ("ve").

═══ DENETİMLER ═══════════════════════════════════════════════════════════
  E1 TABLO PARİTESİ — her `en.lproj/*.strings|.stringsdict` için TR eşi var
     ve TR anahtar kümesi EN'inkini kapsar (bilinçli eksik: `BILINCLI_EKSIK`).
  E2 KODDAKİ ANAHTAR — `AppLocale.t("a.b")` · `AppLocale.plural("a.b")` ·
     `LocalizedStringKey("a.b")` literal nokta-anahtarı EN'de ve TR'de var.
  E3 KISA ETİKET KOPYASI — TR değeri EN'in birebir kopyası, nesir değil
     (nesri `cevirisiz_kopya_guard` sayar), biçim belirteci değil; geriye
     kalan her kelime ya kanonik ad (`kanonik_ad_guard.KANONIK`, İÇE
     AKTARILIR) ya `OZEL_AD` ya `TERIM` olmalı; ya da anahtar kazanılan-ad
     ailesinde (`AD_AILESI`) ya da gerekçeli `ISTISNA`da. "&" bağlaçtır:
     kalan kelime sayılır.
  V  VAKUM — kanonik liste ≥ 15 · tablo ≥ 20 · koddaki anahtar ≥ 1000 ·
     E3'ün ham aday kümesi ≥ 100 (dedektör körleşirse sayı düşer) ·
     karar satırı dosyada.

═══ KÖR NOKTA — YAZILI ═══════════════════════════════════════════════════
  · Dinamik anahtar (`"sk.ajan.oneri." + x`) E2'ye girmez; nokta ile biten
    önek atlanır.
  · Kullanılmayan cümle-anahtar (Swift'te literal geçmeyen, noktasız) E3'e
    girmez — ekrana çıkmaz; yetimliği `strings_doctor` C20 sayar.
  · Swift'teki çıplak literal nesir bu kapının değildir (`strings_doctor`
    C8–C19).

MUTASYON: `tr_etiket_kopyasi_mutasyon.py`.
"""
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
# 🔴 TEK KAYNAK — kanonik ad listesi kopyalanmaz, İÇE AKTARILIR.
from kanonik_ad_guard import AD_ICINDE_KALAN, KANONIK  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
LOC = KOK / "CryptoHighway/Localization"
KAYNAK = KOK / "CryptoHighway"

SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)
DICT_ANAHTAR = re.compile(r"^\t<key>([^<]+)</key>\s*\n\t<dict>", re.M)
BICIM = re.compile(r"^[\s%@$0-9dfsilu.,:·×→+\-–—/()#◇|]*$")

# E1 — TR'de BİLEREK olmayan anahtarlar. Her satır kaynağında yazılı karara
# dayanır; yeni satır = yeni karar.
BILINCLI_EKSIK = {
    ("ParallelLanes", "highwater.mantra"):
        "ParallelLanesMetin.swift DİL SINIFI: kazanılmış mantra [K], EN yedeğe düşer",
    ("ParallelLanes", "highwater.mantra.earnedby"):
        "ParallelLanesMetin.swift DİL SINIFI: kazanılmış mantra [K], EN yedeğe düşer",
}

# E3 — ÖZEL ADLAR: oyun, yüzey, dünya, eşya, marka. [K] dünya adları kararı
# (DURUM M1-B2: "dünya adları · gold · H2O · SATOSHI'S KEYBOARD · CLASSIC").
OZEL_AD = set("""
reforge quantum satoshi's satoshi’s cryptohighway highway pass lfa laser focus again
fight arena pvparena clash minerift mine rift merge fall mergefall btc hunt sefer
dojo dōjō terminal item gold auction leaderboards honest part true mind locker pvp
royale sk ai sk·ai signal signals train ranked fun legend lessons workshop activity
arcade classic pro paragon ancient primal standard copy boost scroll aps fire
attack ultimate h2o p1x caravan jackpot hub highwaystores cryptomarket marketplace
refine refinemaster ulti keys lfk
""".split())
# `keys` (birlesim-6 tur 18): KEYS varlık kodu — KARAR 23 (b) "varlık kodları
# bilerek EN" (gold · h2o · p1x ile aynı aile); tablo grubu "RANKED · KEYS".
# `lfk` (birlesim-6 tur 19): LFA oyununun iki dilde aynı yazılan ekran adı (çekmece
# `sk.cekmece.lfk` · web `fx.json` "Fun · LFK" EN = TR); `lfa` ile aynı özel ad ailesi.
# `ulti` (iOS 4. dalga, 2026-10-08): LFA oyun tuşundaki ULTIMATE'in kısa adı;
# `ultimate` [K] özel ad, kısaltması da ad.

# E3 — TERİMLER: TR oyuncunun da İngilizce okuduğu kripto/trade terimleri
# (proje dil kuralı: "teknik terimler İngilizce") ve TR'de aynı yazılan
# sözcükler (platform · solo · premium · ultra · combo · set · slot · market).
TERIM = set("""
long short pnl upnl sim usdt usd paxg coin crypto blockchain trading stop loss take
profit mark trail trailing ticker bonding curve pumping dumping anti sniper
unrealized drop tier slot set combo ltpi mtpi platform solo premium ultra market
tp sl vested atr
""".split())
# `atr` (iOS sk-p08a, 2026-11-02): gösterge adı Average True Range — ders içeriğinin onaylı TR metni de «ATR» der
# (`p08.json` TR `nasilCalisir` «ATR: bir saatlik mark mumunun ortalama aralığı.»; P02/P04 TR «%@ ATR» emsali).
# `tp sl` (iOS 4. dalga, 2026-10-08): KARAR 58 (c) — dar etiket ve grafik çizgisi
# TP · SL · TRAIL iki dilde aynı; uzun ad KÂR AL · ZARAR DURDUR ayrı anahtarda.
# `vested` (iOS 6. dalga, 2026-10-08): KARAR 57 (c) — rozet TR'de de VESTED
# (`sk.m3.piyasa.vested`, Server 53d59e06); "vesting · VESTED İngilizce kalanlar
# listesine girer". Süreç adı vesting zaten muaf.

# E3 — KAZANILAN/SATILAN AD AİLELERİ (F3.1: kazanılan ad tek dildedir).
AD_AILESI = (
    "ach.",                    # başarım unvanları
    "purchase.tier.", "purchase.asc.", "purchase.starter.name",   # ürün adları
    "clash.card.", "clash.ability.",                              # kart/yetenek adı
    "arena.league.", "lfk.base.", "lsa.lucky", "btcfall.power.",  # lig/eşya/güç (M4 kimlik adları)
    "tally.sigil.", "whatRemains.rung.",                          # sigil / basamak adı
    "sk.cip.", "sk.cekmece.", "sk.pil.", "sk.sekme.", "sk.bolum.", "sk.kabuk.",  # [K] dünya adları
    "sk.ajan.rota.", "page.", "games.hub.", "subsTut.",           # oyun/sayfa/paket içerik adları
)

# E3 — GEREKÇELİ İSTİSNA (anahtar → neden). Boşaltmak serbest; eklemek karar.
ISTISNA = {
    "lfa.mantra.line1": "LFA mantrası — markanın sesi (Laser Focus Again), CH 1.3'te iki dilde aynı",
    "lfa.mantra.line2": "LFA mantrası — markanın sesi, CH 1.3'te iki dilde aynı",
    "lfa.card.again": "\"AGAIN\" Laser Focus Again adının yankısıdır; çevrilince ad kopar",
    "sk.pro.tus.reinforce": "Pro tuş üçlüsü (ATTACK [K]); kardeşi çevrilirse karışık ad olur",
    "sk.pro.tus.action": "Pro tuş üçlüsü (ATTACK [K]); kardeşi çevrilirse karışık ad olur",
    "sk.pro.baslik": "Pro yüzeyinin adı (MARKET OPS)",
    "lfa.card.activeTitle": "LFA marka yazısı \"Laser Focus & / Again\" — iki satıra bölünmüş ad",
    "Laser Focus! &": "LFA marka yazısı (1.3 cümle-anahtarı) — iki satıra bölünmüş ad",
    # iOS Blok 363 (KARAR 115 S3): cüzdan hareket satırının zamanı "%@ UTC" — UTC saat dilimi adıdır, çevrilecek
    # söz yok; TR'de `dayLedger.clock.day` «00:00 UTC’de döner» emsali; web `ActivityRow` iki dilde aynı.
    "uyanis.cuzdan.hareket.an": "UTC saat dilimi adı + sayı; iki dilde aynı (dayLedger.clock.* emsali)",
    # iOS Blok 534-e: pilot P01-T024:101 `data-tr="R:R · NET"` — terim satırı (oran + «NET», Türkçede de NET);
    # Onay 159 ONAY, Server `sk-train-etiket` TERIM_AYNI aynı istisna.
    "sk.train.p01.rrNet": "R:R · NET terim satırı; pilot TR baytı aynı, Onay 159 (Server TERIM_AYNI)",
    # iOS X276 (Onay 285 (e), DENETIM-TR-ONAY-285.md «KARAR: DÜZELTEREK KABUL»): «Barbell Strategy» çevrilmez ad — Signal kartı
    # başlığı ile cüzdan başlığı iki dilde aynı bayt (`ba79001dce49`); `tools/i18n/x276_onayli.txt`. `kanonik_ad_guard`
    # listesine eklenmedi (orkestra: ölü iki satırla çelişir, ayrı karar).
    "signal.barbell.mode": "«Barbell Strategy» çevrilmez ad, Onay 285 (e-1); EN = TR",
    "wallet.barbellStrategy": "«Barbell Strategy» çevrilmez ad, Onay 285 (e-2); EN = TR",
    "sk.train.etiket.netKisa": "kısa NET sütunu; pilot P05-T030:689 `T('NET','NET')`, Türkçede de NET (Server TERIM_AYNI)",
    # I-P09a-1 (P09-PLAN §3 Onay listesi · KARAR 57 terim ailesi «OKUMA · KUTU · PENCERE · TREND · YATAY …»): TREND
    # Türkçede de TREND (karşıtı YATAY çevrilir); pilot P09-T012 `T('TREND','TREND')`, Onay 210 ✅. Yalnız bu üç P09 satırı;
    # genel TERIM'e girmez (başka yüzeyde EN «trend» sızıntısı yine yakalanır).
    # X213-i (DERSLER KARAR 157 d · Onay 281): başlık toplam hücresinin etiketi «EQUITY» EN = TR — İngilizce kalan terim,
    # komşu hücreler GOLD · uPNL · USD gibi (KARAR 57); yedek TR adayı «VARLIK» yalnız Reader isterse. Yalnız bu anahtar;
    # genel TERIM'e girmez (başka yüzeyde EN «equity» sızıntısı yine yakalanır).
    "header.coin.equity": "başlık toplam hücresi EQUITY; KARAR 157 (d), Onay 281: EN = TR İngilizce kalan terim",
    "sk.train.p09.karar.TREND": "P09 okuma tuşu TREND; KARAR 57 terim ailesi, pilot TR baytı aynı, Onay 210",
    "sk.train.p09.durum.trend": "P09 sonuç rozeti TREND; KARAR 57 terim ailesi, Onay 210",
    "sk.train.p09.isabet.trend": "P09 karne satırı «TREND → TREND»; KARAR 57 terim ailesi, Onay 210",
    # I-P11a-1 (P11-PLAN §3 Onay listesi · KARAR 57 terim ailesi «ÜCRET · R · STOP · MUM · NET · BRÜT · TP · SL · VOID»):
    # «TP · NET» = P01 `rrNet`/`netKisa` emsali (Türkçede de NET); «VOID: n» = pilot P11-T130 onaylı TR baytı (Onay 128,
    # plan §3 ara hâl 6 «VOID: n»). Server `sk-train-etiket` TERIM_AYNI eşi 541'in (S-P11-1); yalnız bu iki satır.
    "sk.train.p11.sutun.tpNet": "«TP · NET» sütun başlığı; KARAR 57 terim ailesi, P01 rrNet/netKisa emsali",
    "sk.train.p11.voidSayisi": "«VOID: n» defter dipnotu; KARAR 57 terim ailesi, pilot TR baytı Onay 128",
    "sk.train.p12.voidSayisi": "«VOID: n» defter dipnotu (P11 `p11.voidSayisi` ile aynı söz); KARAR 57 terim ailesi, Onay 226",
    "sk.train.p12.void": "«VOID» SONRA hücresi + ELLE KAZANÇ/KAYIP sayımı (pilot TR baytı «VOID»); KARAR 57 terim ailesi, Server S-P12-2 `p12.void` EN = TR (orkestra 11-07 olur)",
}

# ── AYNA İSTİSNASI (dalga-10a, 2026-10-03) — DAR, GEREKÇELİ, KENDİLİĞİNDEN KAPANAN ──
# MUAF DEĞİLDİR: satır GERÇEK ihlaldir (TR oyuncu İngilizce "Daily" görür) ama evi
# Server'dır (`sk.*` aynası `ayna.py --i18n` bayt bayt yazar; elle değişen satırı
# `sk_i18n_ayna_guard` kırmızı yakar). Server 935f55a2 dalga-9'un kanonik ad
# çakışmasını kapatırken "Günlük Seri"yi "Daily Streak" yaptı; "Streak" kanonik
# kalmalı, "Daily" çevrilmeli (iOS emsali: "günlük streak"). Düzeltme Server'da:
# `src/content/sk/i18n/tr/train.json` › `etiket.seri` (öneri "Günlük Streak").
# İstisna YALNIZ (tablo, anahtar, değer) üçlüsü içindir; değer değişirse ya da
# ihlal kalkarsa istisna BAYAT sayılır ve nöbet kırmızıya döner.
#
# KAPANDI (dil-rol, 2026-10-06): KARAR 60 (`DERSLER.md`) Daily Streak'i iki
# dilde İngilizce KANONİK AD yaptı (kısa STREAK; EN = TR, K4) — satır ihlal
# değil, kural. Muafiyet artık değere bağlı ifade: `KANONIK_IFADE`. Mekanizma
# (boş sözlük) bir sonraki gerçek ayna çakışması için kalır.
AYNA_ISTISNASI: dict = {}

# E3 — KANONİK İFADELER: iki sözcüklü kanonik ad, sözcükleri ayrı ayrı muaf
# DEĞİL ("Daily Bonus" yine kırmızı); yalnız ifadenin tamamı düşer.
KANONIK_IFADE = (
    "daily streak",   # KARAR 60 — Daily Streak rolünün kanonik adı, EN = TR
)

ISLEV = {
    "the", "a", "an", "to", "of", "in", "on", "at", "for", "with", "from",
    "your", "you", "we", "is", "are", "was", "will", "can", "and", "or",
    "not", "no", "yes", "this", "that", "it", "be", "have", "has", "do",
    "does", "now", "then", "when", "if", "but", "by", "as", "up", "out",
    "into", "over", "all", "every", "each", "more", "less", "than", "so",
}


def oku(p: Path) -> dict:
    t = re.sub(r"/\*[\s\S]*?\*/", "", p.read_text(encoding="utf-8"))
    return {m.group(1): m.group(2) for m in SATIR.finditer(t)}


def dict_anahtarlari(p: Path) -> set:
    return set(DICT_ANAHTAR.findall(p.read_text(encoding="utf-8"))) if p.exists() else set()


def nesir_mi(v: str) -> bool:
    k = [w.lower() for w in re.findall(r"[A-Za-z']+", v)]
    return bool(k) and (any(w in ISLEV for w in k) or len(k) >= 4)


def kelimeler(v: str) -> list:
    v = re.sub(r"%(?:\d+\$)?(?:ld|lu|[@dfsiu%])", " ", v)   # biçim belirteci kelime değil
    for ifade in KANONIK_IFADE:
        v = re.sub(re.escape(ifade), " ", v, flags=re.I)
    v = v.replace("&", " and ")
    return [w.lower() for w in re.findall(r"[A-Za-zÀ-ž'’·]+", v)]


def yorumsuz(t: str) -> str:
    t = re.sub(r"^[^\S\n]*//.*$", "", t, flags=re.M)
    return re.sub(r"/\*.*?\*/", "", t, flags=re.S)


def main() -> int:
    kirmizi = []
    # KARAR 57 (d) · iOS Blok 137: Keyboard kanonik listeden çıktı ama ad içinde EN kalır.
    muaf = {w.lower() for w in KANONIK + AD_ICINDE_KALAN} | OZEL_AD | TERIM

    if len(KANONIK) < 15:
        print(f"🔴 VAKUM: kanonik ad listesi {len(KANONIK)} — budanmış")
        return 1
    karar = [s for s in Path(__file__).read_text(encoding="utf-8").splitlines()
             if s.strip().startswith("if t is None or t != e:")]
    if not karar:
        print("🔴 VAKUM: E3 eşitlik KARAR SATIRI kayıp — bu kapı ölçmüyor")
        return 1

    en_tablolar = sorted((LOC / "en.lproj").glob("*.strings"))
    if len(en_tablolar) < 20:
        print(f"🔴 VAKUM: yalnız {len(en_tablolar)} EN tablosu (≥ 20)")
        return 1

    # ── E1 ────────────────────────────────────────────────────────────────
    tablolar = {}
    for en in en_tablolar:
        tr = LOC / "tr.lproj" / en.name
        if not tr.exists():
            kirmizi.append(f"E1 · {en.name}: TR tablosu YOK")
            continue
        E, T = oku(en), oku(tr)
        tablolar[en.stem] = (E, T)
        for k in E:
            if k not in T and (en.stem, k) not in BILINCLI_EKSIK:
                kirmizi.append(f"E1 · {en.stem}: TR'de yok → {k}")
    for en in sorted((LOC / "en.lproj").glob("*.stringsdict")):
        eksik = dict_anahtarlari(en) - dict_anahtarlari(LOC / "tr.lproj" / en.name)
        kirmizi += [f"E1 · {en.name}: TR'de yok → {k}" for k in sorted(eksik)]

    # ── E2 ────────────────────────────────────────────────────────────────
    E_L, T_L = tablolar.get("Localizable", ({}, {}))
    en_d = dict_anahtarlari(LOC / "en.lproj/Localizable.stringsdict")
    tr_d = dict_anahtarlari(LOC / "tr.lproj/Localizable.stringsdict")
    desen = re.compile(r'(?:AppLocale\.(?:t|plural)|LocalizedStringKey)\(\s*"([a-z][A-Za-z0-9_]*(?:\.[A-Za-z0-9_\-]+)+)"')
    kod_anahtari = {}
    swift_metni = []
    for p in KAYNAK.rglob("*.swift"):
        t = yorumsuz(p.read_text(encoding="utf-8"))
        swift_metni.append(t)
        for k in desen.findall(t):
            kod_anahtari.setdefault(k, str(p.relative_to(KOK)))
    if len(kod_anahtari) < 1000:
        print(f"🔴 VAKUM: koddan yalnız {len(kod_anahtari)} anahtar okundu (≥ 1000)")
        return 1
    for k, yer in sorted(kod_anahtari.items()):
        for dil, tab, dic in (("en", E_L, en_d), ("tr", T_L, tr_d)):
            if k not in tab and k not in dic:
                kirmizi.append(f"E2 · {dil}: {k}  ← {yer} (ekrana ham anahtar basar)")

    # ── E3 ────────────────────────────────────────────────────────────────
    butun_swift = "\n".join(swift_metni)
    aday = 0
    ayna_tutan = set()
    for tablo, (E, T) in tablolar.items():
        for k, e in E.items():
            t = T.get(k)
            if t is None or t != e:
                continue
            if BICIM.match(e) or len(e.strip()) <= 3 or nesir_mi(e):
                continue
            aday += 1
            if k in ISTISNA or any(k.startswith(a) for a in AD_AILESI):
                continue
            if "." not in k and f'"{k}"' not in butun_swift:
                continue      # ekrana çıkmayan yetim cümle-anahtar (C20)
            kalan = [w for w in kelimeler(e) if w not in muaf and len(w) > 1]
            if kalan and (tablo, k, e) in AYNA_ISTISNASI:
                ayna_tutan.add((tablo, k, e))
                continue
            if kalan:
                kirmizi.append(f"E3 · {tablo}: {k} = \"{e}\"  ← TR'de İngilizce: {' '.join(kalan)}")
    for (tablo, k, e), gerekce in sorted(AYNA_ISTISNASI.items()):
        if (tablo, k, e) in ayna_tutan:
            print(f"  ⚪ E3 AYNA İSTİSNASI · {tablo}: {k} = \"{e}\" — {gerekce} (düzeltme Server'a)")
        else:
            kirmizi.append(f"E3 AYNA İSTİSNASI BAYAT · {tablo}: {k} artık «{e}» değil ya da ihlal "
                           "kalktı — istisnayı sil (kendiliğinden kapanır kuralı)")
    if aday < 100:
        print(f"🔴 VAKUM: E3 yalnız {aday} TR=EN kısa etiket gördü (≥ 100) — dedektör kör")
        return 1

    if kirmizi:
        for s in kirmizi:
            print(f"  · {s}")
        print(f"🔴 TR ETİKET KOPYASI — {len(kirmizi)} bulgu: TR oyuncu İngilizce ya da ham anahtar görür.")
        return 1
    print(f"✅ TR ETİKET KOPYASI TEMİZ — {len(tablolar)} tablo EN⊆TR · {len(kod_anahtari)} kod anahtarı "
          f"iki dilde · {aday} TR=EN kısa etiketin hepsi ad/terim/aile ({len(ISTISNA)} gerekçeli istisna)")
    return 0


sys.exit(main())

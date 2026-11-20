#!/usr/bin/env python3
"""DOKTRİN SESİ — katalog TEK ağızdan konuşur (D1 vaat · D2 konum · D3 kuyruk).

═══ NİYE TEK DOSYA ════════════════════════════════════════════════════════
Üç kural da aynı şeyi ölçer: *aynı iddia iki farklı ağızdan söylenemez.*
Her sınıfın KENDİ tabanı ve KENDİ mutasyonu var; ortak olan yalnız katalog
okuma. Ayrı ayrı üç dosya yazmak nöbet değil kalabalık üretirdi.

─── D1 · VAAT DİLİ (PK-dil-09 · GEREK-2412/2417/2223) ─────────────────────
"Coming soon" bir SÖZDÜR ve tarihi yoktur: oyuncuya bekleyiş satar, karşılığı
yoktur — *tarih verilemeyen vaat bir BORÇTUR.* Doktrinin karşılığı bir gecikme
değil bir HÂLDİR: `Sealed. / Mühürlü.` (canlı emsal: `caravan.sealed.body` ·
`vip.sealed.body` · `orders.sealed.title`).

⚠ YANLIŞ POZİTİF TUZAĞI — ve ilk taslağım ona düşecekti: TR'de `yakında`
KAPANIŞ uyarısında da geçer (`orders.closingSoon.title` = "The Convergence
yakında kapanıyor"; Sezon 1 satırları). O cümlelerin ARKASINDA gerçek bir
sezon bitişi var — yani vaat değil UYARI. Ayrım: **açılış vaadi yasak,
kapanış uyarısı serbest.** Kapanış fiili taşıyan değer muaftır.

Kapsam DEĞERLER ve ANAHTARLAR — çünkü cümle-anahtar arama ıskasında EKRANA
BASILIR (PK-dil-03): yasaklı ifadeyi anahtarda saklamak onu gizlemez.

─── D2 · KONUM CÜMLESİ (PK-dil-10 · GEREK-2268/2220/2365) ─────────────────
Konum cümlesi ÜÇ varyanttaydı ve `wallet.barbell.positioning` AYNI ANAHTARDA
iki dilde İKİ FARKLI İDDİA söylüyordu (EN "Simulated money" ↔ TR "Sahte para").
Kanon Reader'ın ONAYLADIĞI planda yazılı (`continue-nifty-pnueli.md` ×8) ve
mağaza paketinde aynen geçiyor (`play-listeleme-uyum-paketi.md`):
  EN "Real prices. Fake money. Real discipline."
  TR "Gerçek fiyatlar. Sahte para. Gerçek disiplin."
⇒ Hizalama TR'ye değil **EN'e** uygulandı; kayıtlı karar üzerine yazılmadı
([[feedback_karar_kaydi_once]]).

⚠ `SIMULATED` çipi/filigranı BU KURALIN DIŞINDA ve MÜHÜRLÜ
(`SimulatedChartWatermark:26` — "kanonik EN", F3.1 [K]). Kural yalnız KONUM
CÜMLESİNİ tanır: "Real prices." / "Gerçek fiyatlar." bir CÜMLE olarak
(nokta ile) geçen değer. `account.seatShare.message` ("gerçek fiyatlar,
sanal para" — VİRGÜL) bilerek dışarıda.

─── D3 · KUYRUK SIRASI (PK-dil-11 · GEREK-2286/2287/2244) ─────────────────
🔴 KALEMİN ÖNCÜLÜ YANLIŞ OKUNABİLİR: "P1X ALTI formda" bir YAZIM sayımı
değildir — `P1X` katalogda 232 kez ve TEK yazımda geçer (+Türkçe ekleri
`P1X'i/'in/'ini/'inin` ve çift sembolü `P1XUSDT`). Kalemin saydığı şey
KUYRUK CÜMLESİDİR ("earned in play"), ve o gerçekten 7+ farklı cümle.

Ama 7 cümlenin hepsini tek mantraya indirmek nesri düzleştirirdi. ÖLÇÜLEN
gerçek kusur SIRADIR: baskın kanon 4 yerde **yasağı önce** söylüyor
("P1X is never sold — earned in play."), iki PARA yüzeyi ise tersine
çevirmişti. Para harcanan ekranda cümle ÖDÜLLE başlarsa "oyunda kazanılır"
satın alınanın bir ÖZELLİĞİ gibi okunur.

⇒ Kural yalnız PARA yüzeylerinde: yasak ifadesi kazanım ifadesinden ÖNCE.
⚠ `vip.guardrail` ters ama MÜHÜRLÜ — katalog yorumu onu "oyunun ADALET
cümlesi" ilan edip kuyruğunu adıyla çiviliyor. Muafiyet her koşumda
GEREKÇESİYLE basılır ([[feedback_muhur_kapsami_tiptir]]: muafiyet sessiz
olamaz).
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parent.parent.parent
TABLOLAR = {
    "en": KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}
SATIR = re.compile(r'^\s*"([^"\\]*(?:\\.[^"\\]*)*)"\s*=\s*"([^"\\]*(?:\\.[^"\\]*)*)"\s*;')

# ── D1 ────────────────────────────────────────────────────────────────────
VAAT_EN = re.compile(r"coming soon|opens? soon|launching soon|not open yet|available soon", re.I)
VAAT_TR = re.compile(r"yakında", re.I)
KAPANIS_TR = re.compile(r"kapan|bit(iyor|ecek)|sona er|son gün", re.I)
D1_MUAF = {
    "events.cal.startingSoon": "TARİHLİ — sunucudan gelen `cal.soon` listesinin BAŞLIĞI; "
                               "altındaki her satırın gerçek başlangıç saati var "
                               "(LiveEventCalendarView.swift, section events: cal.soon). "
                               "Vaat değil ETİKET.",
}

# ── D2 ────────────────────────────────────────────────────────────────────
KONUM = re.compile(r"\b(Real prices|Gerçek fiyatlar)\s*\.", re.I)
# M1-E · E-0 (2026-09-28): kanon "fake money" → "virtual money" (plan §0.3
# canlı dil; disclaimer 2.0 ve slogan "Live Data · Virtual Money · Real
# Discipline" ile aynı cümle).
KANON_PARA = {"en": "virtual money", "tr": "sanal para"}

# ── D3 ────────────────────────────────────────────────────────────────────
PARA_YUZEYI = re.compile(r"^(purchase|subs|caravan|store|pack|gold|vip|offer|paywall)\.")
YASAK = re.compile(r"never sold|never bought|asla satılmaz|asla satın alınmaz", re.I)
KAZANIM = re.compile(r"earned in play|oyunda kazanılır|oynayarak kazanılır", re.I)
D3_MUAF = {
    "vip.guardrail": "MÜHÜR — katalog yorumu: \"oyunun ADALET cümlesidir\"; "
                     "kuyruğu adıyla çivili (\"earned in play\" → \"oynayarak KAZANILIR\")",
}

# ── D4 · KASA (PK-dil-13 · GEREK-2284/2304) ───────────────────────────────
KASA = re.compile(r"\bvault\b|\bkasa(da|ya|dan|nın|sı)?\b", re.I)
D4_MUAF = {
    # KAPSAM DIŞI ve sebebi TİP: kimlik epithet'i, Gold'un yeri hakkında bir
    # iddia DEĞİL. Beşli set — chain/flame/forge/vault/relic — ve dördü de
    # olmayan yerleri anıyor; birini ayıklamak seti bozardı.
    # (Swift literali olduğu için bu sözlük katalogda karşılık aramaz.)
    # 2026-10-08 (sk-k6-y7, Y7): set kataloğa taşındı → aynı TİP muafiyeti
    # anahtarla; anahtar ya da tip değişirse muaf düşer, nöbet yeniden ölçer.
    "hero.epithet.wealth": "kimlik epithet'i (CharacterHeroCard beşli seti)",
    "hero.strand.wealth": "kimlik epithet'inin kısa adı (CharacterHeroCard beşli seti)",
}

# ── D5 · KİLİT (PK-dil-16 · GEREK-2144/2480/2482) ─────────────────────────
# 🔴 İLK DESENİM İKİ DİLDE FARKLI KAPSAM TUTUYORDU: `locked|kilitli` yazmıştım,
# ve EN'deki `"LOCK MY SIDE"` / `"LOCKING…"` hiç görünmedi — TR ikizi görünürken.
# Kapsamı ölçülmemiş bir nöbet "denetleniyor" sandırır ([[feedback_arac_kapsami]]).
# Aile TAM alınır; ayıklama MUAFİYETLE yapılır, dar regexle değil.
KILIT = re.compile(r"\b(lock(ed|ing|s)?|kilitl(i|e[a-zçğıöşü]*)|kilid[a-zçğıöşü]*)\b", re.I)
# KAZANIM: "unlock" · TR'de kilit kökü ile `aç` fiili AYNI DEĞERDE buluşur
# (\n ile bölünmüş olabilir: "Streak'in Kilidini\nPremium ile Aç") — bu yüzden
# bitişiklik değil BİRLİKTE GEÇİŞ aranır.
KAZANIM_KILIDI = re.compile(r"\bunlock\w*", re.I)
TR_KILIT_KOKU = re.compile(r"kilid[a-zçğıöşü]*", re.I)
TR_ACMA = re.compile(r"\baç[a-zçğıöşü]*", re.I)
# YASAĞIN KENDİSİ kilit sözcüğünü kullanır: "içeriği asla KİLİTLEMEZ" bir kapı
# iddiası değil, kapı OLMADIĞININ sözüdür — para etiğinin ta kendisi.
KILIT_YOKSAMASI = re.compile(r"never locks?\b|asla kilitle(me|mez)", re.I)
# Muafiyet TİPTİR, dosya ya da tek anahtar değil ([[feedback_muhur_kapsami_tiptir]]).
# Sonu `*` ile biten kayıt bir ÖNEK ailesini kapsar.
D5_MUAF = {
    # PK-dil-29 (2026-09-08): cümle-anahtardı, nokta-anahtara taşındı —
    # KELİMELER KALDI (A kovası), yalnız anahtarın ŞEKLİ değişti.
    "lfa.drop.locked.banner":
        "A KOVASI (kilit = KAZANILDI) — DropMultiplierLockedOverlayHost'un kendi "
        "yorumu: \"consumed_combo backend'de lock'landığında … kilidin GERÇEKLEŞTİĞİ "
        "olgu\"; Reader 2026-05-05'te bannera adıyla \"drop locked pop-up\" diyor",
    "barter.sheet.lock*":
        "A KOVASI (AİLE) — iki taraflı takas el sıkışması: oyuncunun KENDİ "
        "bağlanması (LOCK MY SIDE · LOCKING… · You locked · They locked). "
        "Kapı değil, taahhüt.",
    "orders.mine.empty.title": "A KOVASI — emirde bağlanan P1X; kardeşi `orders.mine.locks.p1x` "
                              "aynı olguyu \"HOLDING\" diye adlandırıyor",
    "streak.tut.drop.*": "A KOVASI (AİLE) — LFA drop kilidi combo'dan OKUNUR ve "
                        "GÜVENCEYE ALINIR; öğretici satırları o olguyu anlatıyor, "
                        "bir kapıyı değil (LFA mekaniği DONUK)",
    "daily.nudge.closing": "A KOVASI — \"ödüllerin sıfırlamada KİLİTLENİR\" = kazanılan "
                          "tier ödülü mühürlenir; kapanış uyarısı, kapı değil",
    "settings.graphics.fpsCounter.detail": "C KOVASI — teknik (\"locked to the panel ceiling\")",
    # M3 · I4-A (2026-09-28): arcade/events KİLİDİ bir KAPI değil, ZAMANDIR —
    # turun giriş penceresinin kapanış anı (`lockAt`; prototip `Arcade.tsx`
    # "locks in", M0 "locks 0:01"; S4-B piyasa 12:00 UTC'de kilitlenir). İki
    # taraf için aynı, satın almayla açılmaz; "kilit fiyatı" = referans fiyat.
    # Sözlük (OPEN/READY/NOT YET) burada anlamı bozardı: "ready" bir tur
    # başlangıcı değil, "open" ise havuzun hâli. MEKANİK kovası, AİLE.
    "sk.arcade.*": "MEKANİK (AİLE) — arcade turunun kilidi = giriş penceresinin kapanış ANI "
                   "(lockAt); kapı değil zaman; iki tarafa aynı; satın almayla açılmaz",
    "sk.events.*": "MEKANİK (AİLE) — event piyasası 12:00 UTC'de kilitlenir (S4-B); "
                   "kapı değil zaman; alım yalnız kilitten önce",
    # Brif 545 (R3 I3): P04 bölgesi çizilince sunucuda KİLİTLENİR (ⓘ «Lock it. From then on it cannot move.»,
    # pilot P04-T013 `lockDraft`) — mekanik; OFFLINE çizim kilidi veri yokluğudur, hiçbir şeyle «açılmaz».
    "sk.train.p04.*": "MEKANİK (AİLE) — bölge kilidi = çizimin sunucuda sabitlendiği an; OFFLINE çizim "
                      "kilidi canlı veri yokluğu; kapı değil, satın almayla açılmaz",
    # P07-PLAN I-P07a: oyuncu tahminlerini KİLİTLER (pilot P07-A017 «LOCK & SELL / KİLİTLE VE SAT», Server
    # `likidite.ts` kararı 'kilit'); kilitten 3 sn sonraki defter dolumu verir — mekanik, kapı değil.
    "sk.train.p07.*": "MEKANİK (AİLE) — tahmin kilidi = oyuncunun tahminlerini sunucuda sabitlediği an "
                      "(dolum kilitten sonraki defterle); kapı değil, satın almayla açılmaz",
    # P09-PLAN I-P09a-1: oyuncu okumasını (TREND/YATAY) KİLİTLER; kutu ve ATR o an sunucuda dondurulur, pencere
    # kilitten sonra başlar (pilot P09-T012 «LOCK», Server `rejim` kilit kapısı MAXO/SPACE/HAZIR_DEGIL/TUR_DOLU) —
    # mekanik, kapı değil. Kart satırı ve BOX_CHANGED satırı aynı kilidin sözü (P09'a özgü iki anahtar, tam ad).
    "sk.train.p09.*": "MEKANİK (AİLE) — okuma kilidi = oyuncunun okumasını sunucuda sabitlediği an (kutu/ATR "
                      "kilitte donar); OFFLINE kilit canlı veri yokluğu; kapı değil, satın almayla açılmaz",
    "sk.train.kart.okuma": "MEKANİK — P09 kart satırı «~4H AFTER YOU LOCK»: okuma kilidinden sonraki puan süresi",
    "sk.train.hata.BOX_CHANGED": "MEKANİK — P09 «lock again»: görülen kutu değişti, okuma yeniden kilitlenir",
    # P10-PLAN I-P10a-1: oyuncu korelasyon tahminini KİLİTLER; pencere (120 kapanmış gün) o an sunucuda sabitlenir, ölçü
    # kilitten SONRA açılır (pilot P10-Y014 «LOCK GUESS», Server `ikili` kilit kapısı AYNI_COIN/BEKLEYEN_VAR/TUR_DOLU/
    # PENCERE_ESKI) — mekanik, kapı değil. PENCERE_ESKI satırı aynı kilidin sözü (P10'a özgü anahtar, tam ad).
    "sk.train.p10.*": "MEKANİK (AİLE) — tahmin kilidi = oyuncunun tahminini sunucuda sabitlediği an (pencere kilitte "
                      "donar, ölçü kilitten sonra açılır); OFFLINE kilit canlı veri yokluğu; kapı değil, satın almayla açılmaz",
    "sk.train.hata.PENCERE_ESKI": "MEKANİK — P10 «lock again»: gün döndü, tahmin yeni pencereyle yeniden kilitlenir",
    # P17-PLAN I-P17a-1 (Server S-P17-1 `p17.*`, Onay 248): oyuncu bölgesini okumasıyla (KABUL/RET) KİLİTLER; geçmiş ve ölçü
    # kilitten SONRA sunucuda ölçülür (pilot P17-T110, Server `kabul-ret` kilit kapısı MAXZ/TUR_DOLU/HAZIR_DEGIL/OFFLINE) —
    # P09 emsali, mekanik, kapı değil. OFFLINE kilit canlı veri yokluğu.
    "sk.train.p17.*": "MEKANİK (AİLE) — bölge kilidi = oyuncunun bölgesini ve okumasını sunucuda sabitlediği an (ölçü "
                      "kilitten sonra); OFFLINE kilit canlı veri yokluğu; kapı değil, satın almayla açılmaz",
    # P11-PLAN §3 ara hâl 4 (I-P11a-1, Server S-P11-1 `p11.kilitli`): tur açıkken mum seçici ve stop kilitli; bilet donar
    # («Locked. Only price closes this round.»; pilot P11-T130 kare 3). Oyuncunun kendi kararının sabitlenmesi — kapı değil,
    # satın almayla açılmaz. Yalnız bu anahtar (P11'in öteki sözleri D5 taramasında kalır).
    "sk.train.p11.kilitli": "MEKANİK — P11 açık tur: oyuncunun mum + stop kararı sunucuda sabit, bileti yalnız fiyat kapatır",
    # P14-PLAN ara hâl 2 (I-P14, Server S-P14-1 `p14.gostergeYok`, orkestra: pilot baytı): günlük kapanışlar gelmeden
    # değerleme göstergesi yok → BAŞLAT kilitli. Veri yokluğu (OFFLINE emsali) — kapı değil, satın almayla açılmaz.
    "sk.train.p14.gostergeYok": "MEKANİK — P14 gösterge yok: günlük kapanış verisi gelmeden BAŞLAT kilitli (veri yokluğu, OFFLINE emsali)",
    # I-P14b (Server S-P14-2d `p14.kur.cevrimdisi`, Onay 233 mühürlü, pilot P14-Y032 :549 baytı): canlı fiyat yokken
    # BAŞLAT kilitli. Veri yokluğu (OFFLINE) — kapı değil, satın almayla açılmaz; `p14.gostergeYok` ile aynı kova.
    "sk.train.p14.kur.cevrimdisi": "MEKANİK — P14 OFFLINE: canlı fiyat yokken BAŞLAT kilitli (veri yokluğu, OFFLINE emsali)",
    "sk.train.p14.kur.sonIslem": "MEKANİK — P14 SON İŞLEM (#136 · KARAR 169): sembol sessiz, taze fiyat yokken BAŞLAT kilitli (veri yokluğu, `p14.kur.cevrimdisi` emsali)",
    # I-P18a-1 (Server S-P18-1 `p18.secTalimat`, Onay 243 mühürlü): «Numbers open after you lock» — oyuncu okumasını seçip
    # KİLİTLER, ölçü (dX · pX) kilitten SONRA açılır (P18 hüküm gizliliği K4; P09/P10 okuma kilidi emsali). Oyuncunun kendi
    # kararının sabitlenmesi — kapı değil, satın almayla açılmaz. Yalnız bu anahtar (P18'in öteki sözleri D5 taramasında kalır).
    "sk.train.p18.secTalimat": "MEKANİK — P18 okuma kilidi: seçim sunucuda sabitlenir, ölçü kilitten sonra açılır (K4)",
}

# ── D6 · APPLE HESABI (PK-dil-14 · GEREK-2240/2285) ───────────────────────
ESKI_APPLE = re.compile(r"Apple ID|Apple Kimliği", re.I)

# ── D7 · ANAHTAR YALANI (PK-dil-30 · GEREK-2374/2459/2439) ────────────────
# CÜMLE-anahtarda anahtar ile EN değeri ayrışırsa, arama ıskasında ekrana
# DEĞER değil ANAHTAR basılır — yani oyuncu yazılmış cümleyi değil, ESKİ
# cümleyi görür. Ölçüm (2026-09-08) dokuz ayrışma buldu ve BEŞİ emekliye
# ayrılmış terimi taşıyordu:
#   "Leveraged Trading Warning"      (ban-proof çerçevesi bu terimi KALDIRDI)
#   "…not the real stock market"     (uyum cümlesi yenilendi)
#   "…Cannot be refined further." · "start forging" · "New to forging?"
#                                    (T18: mekaniğin adı QUANTUM REFORGE)
# Yani tek bir ıska, bir uyum turunun geri aldığı cümleyi ekrana geri getirir.
# İkisi CANLIYDI; nokta-anahtara taşındı, yedi yetim silindi. TABAN 0 — ve
# 0'da mandallı: bugün temiz olan sınıfı mandallamak bedavadır.

TABAN = {"D1": 0, "D2": 0, "D3": 0, "D4": 0, "D5": 0, "D6": 0, "D7": 0}

# ── D7 ÖLÜ ANAHTAR İSTİSNASI (X395, 2026-11-17) — DAR, ADLI, KENDİLİĞİNDEN KAPANAN ──
# Onay 294 2.g (KARAR 44 c) iki ESKİ cümle-anahtarın EN DEĞERİNİ değiştirdi; anahtar adı
# KARAR 44 d gereği kalır. İkisinin Swift çağıranı 0 (KARAR 132: ölü anahtar → bayt değişmez,
# silme Reader'ın L-7 ölü listesi). Iska olamaz, çünkü kimse aramıyor; D7'nin koruduğu risk
# ancak biri anahtarı yeniden çağırırsa doğar. Karar: `DENETIM-TUR29-X395-2026-11-17.md` § 3 (A).
# Üç koşul: (1) üçlü (dil, anahtar, değer) tutmazsa ya da anahtar katalogdan kalkarsa BAYAT/ÖLÜ 🔴
# (2) anahtarın Swift'te dize literali olarak çağıranı doğarsa 🔴 (3) başka anahtar yararlanamaz.
D7_OLU_ISTISNASI = {
    ("en", "Check back later for new campaigns."): "Check back later for new rewards.",
    ("en", "Active Campaigns"): "Active Rewards",
}
SWIFT_KOK = KOK / "CryptoHighway"


def swift_cagiranlari(anahtar):
    """Anahtarı dize literali olarak taşıyan Swift dosyaları (çağıran = ıska riski)."""
    literal = '"' + anahtar.replace("\\", "\\\\").replace('"', '\\"') + '"'
    return sorted(str(y.relative_to(KOK)) for y in SWIFT_KOK.rglob("*.swift")
                  if literal in y.read_text(encoding="utf-8", errors="replace"))


def oku(yol: Path):
    ciftler = []
    if not yol.exists():
        return ciftler
    for no, satir in enumerate(yol.read_text(encoding="utf-8").splitlines(), 1):
        m = SATIR.match(satir)
        if m:
            ciftler.append((no, m.group(1), m.group(2)))
    return ciftler


def d1(dil, ciftler):
    """Tarihsiz AÇILIŞ vaadi — anahtarda da değerde de."""
    out = []
    for no, k, v in ciftler:
        if k in D1_MUAF:
            continue
        for rol, metin in (("ANAHTAR", k), ("DEĞER", v)):
            if VAAT_EN.search(metin):
                out.append((dil, no, k, rol, metin, "EN vaat"))
            elif dil == "tr" and VAAT_TR.search(metin) and not KAPANIS_TR.search(v):
                out.append((dil, no, k, rol, metin, "TR vaat (kapanış fiili YOK)"))
    return out


def d2(dil, ciftler):
    """Konum cümlesi kanonik para kelimesini taşır."""
    out = []
    for no, k, v in ciftler:
        if KONUM.search(v) and KANON_PARA[dil] not in v.lower():
            out.append((dil, no, k, "DEĞER", v, f"kanon '{KANON_PARA[dil]}' yok"))
    return out


def d3(dil, ciftler):
    """Para yüzeyinde YASAK, KAZANIM'dan önce gelir."""
    out = []
    for no, k, v in ciftler:
        if not PARA_YUZEYI.match(k) or k in D3_MUAF:
            continue
        my, mk = YASAK.search(v), KAZANIM.search(v)
        if my and mk and my.start() > mk.start():
            out.append((dil, no, k, "DEĞER", v, "kazanım YASAKTAN önce geliyor"))
    return out


def d4(dil, ciftler):
    """Gold için olmayan bir oda: "vault / kasa"."""
    out = []
    for no, k, v in ciftler:
        if k in D4_MUAF:
            continue
        for rol, metin in (("ANAHTAR", k), ("DEĞER", v)):
            if KASA.search(metin):
                out.append((dil, no, k, rol, metin, "Gold envanterde yaşar; kasa ekranı YOK"))
                break
    return out


def muaf_mi(anahtar, sozluk):
    """Tam ad ya da `önek*` ailesi."""
    if anahtar in sozluk:
        return True
    return any(m.endswith("*") and anahtar.startswith(m[:-1]) for m in sozluk)


# ── AYNA İSTİSNASI (dalga-9, 2026-10-03) — DAR, GEREKÇELİ, KENDİLİĞİNDEN KAPANAN ──
# MUAF (anlamca doğru kullanım) DEĞİLDİR: bu satırlar GERÇEK ihlaldir ama evi
# Server'dır (`sk.*` aynası `ayna.py --i18n` bayt bayt yazar; elle değişen satırı
# `sk_i18n_ayna_guard` kırmızı yakar). Düzeltme Server'da: `src/content/sk/i18n/
# {en,tr}/train.json` › `hata.LESSON_LOCKED` (sözlük OPEN/READY/NOT YET). İstisna
# YALNIZ bu (dil, anahtar, değer) üçlüsü içindir; değer değişirse (Server düzeltti,
# ayna tazelendi) istisna BAYAT sayılır ve nöbet kırmızıya döner.
# KAPANDI (dalga-10a, 2026-10-03): Server 935f55a2 "Not yet:/Henüz değil:" yazdı,
# ayna tazelendi, iki istisna bayatladı ve silindi. Mekanizma kalır.
# AÇILDI (Blok 534-d6 Ek, 2026-10-29; orkestra 534-d5 b): `sk.train.p01.kilitli` P01 AÇIK TUR BİLETİNİN rozeti
# (pilot P01-T024:666 `CK.t('LOCKED','KİLİTLİ')`, `rozet veri`) — kapı/ders kilidi değil, oyuncunun kilitlediği bilet
# (START locks this ticket). Üçlü dar: değer değişirse bayat → kırmızı. Server tarafı `sk-train-etiket` aynı adlı istisna.
D5_AYNA_ISTISNASI = {("en", "sk.train.p01.kilitli"): "LOCKED", ("tr", "sk.train.p01.kilitli"): "KİLİTLİ"}


def d5(dil, ciftler):
    """KAPI anlamındaki kilit dili (A kovası = kazanım, muaf)."""
    out = []
    for no, k, v in ciftler:
        if muaf_mi(k, D5_MUAF) or D5_AYNA_ISTISNASI.get((dil, k)) == v:
            continue
        # KAZANIM dili (`unlock` · TR "kilidini … aç") ve KİLİT YOKSAMASI
        # ("içeriği asla kilitlemez") sınıflandırmanın DIŞINDADIR; onları
        # saymak doğru cümleyi bug ilan etmek olurdu.
        if KILIT_YOKSAMASI.search(v) or KILIT_YOKSAMASI.search(k):
            continue
        if TR_KILIT_KOKU.search(v) and TR_ACMA.search(v):
            continue
        for rol, metin in (("ANAHTAR", k), ("DEĞER", v)):
            temiz = KAZANIM_KILIDI.sub("", metin)
            if KILIT.search(temiz):
                # Nokta-anahtar bir TANIMLAYICIDIR, oyuncu metni değil; yalnız
                # CÜMLE-anahtar ekrana basılabilir (PK-dil-03).
                if rol == "ANAHTAR" and "." in k and " " not in k:
                    continue
                out.append((dil, no, k, rol, metin, "kapı anlamında kilit dili (sözlük: OPEN/READY/NOT YET)"))
                break
    return out


def d6(dil, ciftler):
    """Apple'ın ESKİ adı — sunucu "Apple Account" diyor, iOS geride kalamaz."""
    return [(dil, no, k, "DEĞER", v, "güncel ad: Apple Account / Apple Hesabı")
            for no, k, v in ciftler if ESKI_APPLE.search(v) or ESKI_APPLE.search(k)]


def d7(dil, ciftler):
    """Cümle-anahtar ile EN değeri ayrışıyor mu (ıskada ANAHTAR basılır)."""
    if dil != "en":          # kural EN tablosunda tanımlı: anahtar = kaynak metin
        return []
    return [(dil, no, k, "ANAHTAR", f"{k[:40]} → {v[:40]}", "ıskada ekrana ANAHTAR basılır")
            for no, k, v in ciftler if " " in k and v and v != k
            and D7_OLU_ISTISNASI.get((dil, k)) != v]


SINIFLAR = (("D1", "VAAT DİLİ", d1), ("D2", "KONUM CÜMLESİ", d2), ("D3", "KUYRUK SIRASI", d3),
            ("D4", "KASA DİLİ", d4), ("D5", "KİLİT DİLİ", d5), ("D6", "APPLE HESABI", d6),
            ("D7", "ANAHTAR YALANI", d7))


def main() -> int:
    tablolar = {d: oku(y) for d, y in TABLOLAR.items()}
    toplam = sum(len(c) for c in tablolar.values())
    # VAKUM: katalog okunamazsa "0 ihlal" İYİ HABER DEĞİLDİR.
    if toplam < 2000:
        print(f"🔴 VAKUM: yalnız {toplam} satır okundu — katalog okuma kırık. "
              "'Sıfır ihlal' burada ÖLÇÜLMEMEKTİR.")
        return 1

    # MUAFİYET SESSİZ OLAMAZ — ve ÖLÜ de olamaz. Kataloğunda karşılığı kalmamış
    # bir muafiyet kimsenin vermediği bir aftır: bugün hiçbir şeyi örtmez, yarın
    # aynı adla doğan başka bir dizeyi sessizce örter ([[feedback_vakum_basari]]).
    kirmizi = 0
    mevcut = {k for c in tablolar.values() for _, k, _ in c}
    for etiket, muaf in (("D1", D1_MUAF), ("D3", D3_MUAF), ("D5", D5_MUAF)):
        for anahtar, gerekce in sorted(muaf.items()):
            kapsar = (any(k.startswith(anahtar[:-1]) for k in mevcut) if anahtar.endswith("*")
                      else anahtar in mevcut)
            if kapsar:
                print(f"⚪ {etiket} MUAF · {anahtar} — {gerekce}")
            else:
                kirmizi = 1
                print(f"🔴 {etiket} ÖLÜ MUAFİYET · {anahtar} katalogda YOK — "
                      "muafiyet kaldırılmalı (kimsenin vermediği af)")

    for (dil, anahtar), deger in sorted(D5_AYNA_ISTISNASI.items()):
        if any(k == anahtar and v == deger for _, k, v in tablolar.get(dil, [])):
            print(f"⚪ D5 AYNA İSTİSNASI · {dil} {anahtar} — gerçek ihlal, evi Server (düzeltme Server'a)")
        else:
            kirmizi = 1
            print(f"🔴 D5 AYNA İSTİSNASI BAYAT · {dil} {anahtar} artık «{deger}» değil — "
                  "istisnayı sil (kendiliğinden kapanır kuralı)")

    for (dil, anahtar), deger in sorted(D7_OLU_ISTISNASI.items()):
        if not any(k == anahtar and v == deger for _, k, v in tablolar.get(dil, [])):
            kirmizi = 1
            print(f"🔴 D7 ÖLÜ ANAHTAR İSTİSNASI BAYAT · {dil} {anahtar!r} artık «{deger}» değil ya da "
                  "katalogda yok — istisnayı sil (kendiliğinden kapanır kuralı)")
            continue
        cagiran = swift_cagiranlari(anahtar)
        if cagiran:
            kirmizi = 1
            print(f"🔴 D7 ÖLÜ ANAHTAR ÇAĞRILDI · {dil} {anahtar!r} — Swift çağıranı: {', '.join(cagiran)} "
                  "(ıskada eski cümle basılır; istisna yalnız ölü anahtar içindir)")
        else:
            print(f"⚪ D7 ÖLÜ ANAHTAR İSTİSNASI · {dil} {anahtar!r} → «{deger}» — Swift çağıranı 0 "
                  "(Onay 294 2.g · KARAR 44 d · KARAR 132 ölü, silme Reader L-7)")

    for kod, ad, fn in SINIFLAR:
        bulgular = [b for dil, c in tablolar.items() for b in fn(dil, c)]
        if len(bulgular) > TABAN[kod]:
            kirmizi = 1
            print(f"\n🔴 {kod} · {ad}: {len(bulgular)} > taban {TABAN[kod]}")
            for dil, no, k, rol, metin, neden in bulgular[:12]:
                print(f"   · {dil}:{no} [{rol}] {k[:44]!r} — {neden}")
                print(f"       {metin[:96]!r}")
        else:
            print(f"✅ {kod} · {ad}: {len(bulgular)} (taban {TABAN[kod]})")
    print(f"   kapsam: {toplam} katalog satırı")
    return kirmizi


if __name__ == "__main__":
    sys.exit(main())

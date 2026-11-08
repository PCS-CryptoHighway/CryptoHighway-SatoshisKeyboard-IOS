#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
KANIT KOZMETİKLERİ NÖBETİ — üç rafın on bir yasası
(indeks:21.6 · aday `kanit-kozmetikleri` · 2026-09-10)

═══ NEYİ KORUR ══════════════════════════════════════════════════════════════
`CryptoHighway/Components/Kanit/` üç raf çizer: GILT GROUND (yaldız) ·
PERIOD SEAL (dönem mührü) · REFORGE MARK (dövme izi). Her rafın kendi n/N
sayacı ve kendi CANLI besleyicisi vardır; hiçbiri satılmaz; kilitli karo
şartıyla görünür. Bu yüzeyin bozulma biçimleri ekranda bağırmaz — hepsi
sessizdir ve hepsi "iyi niyetli bir satır" ile gelir:

  · biri "raf boş görünüyor" diye kanalı OLMAYAN dördüncü bir raf ekler,
  · biri kilitli karoya da altın verir ve kanıt ile hedef aynı dile düşer,
  · biri eşiği metne yazar ("25") ve sunucu eşiği değişince ekran yalan söyler,
  · biri kilitli karoları gizler ("temiz görünsün") ve hedef kaybolur,
  · biri mühür rafına "son 12 dönem, sonra kaybolur" yazar — kaçırma korkusu,
  · biri hareketi RDL kapısının dışına taşır ve Reduce Motion sözü tutulmaz,
  · biri rotayı siler, sayfa derlenir, kimse ulaşamaz — ölü içerik.

Yedisi de derlemeyi kırmaz, testi kırmaz, ekranda güzel görünür.

═══ ON İKİ YASA ═════════════════════════════════════════════════════════════
  Y0  VAKUM       dosyalar var, tablolar taban üstü, sunucu deposu bulundu.
                  "Ölçemedim" bir başarı değildir; kapı kırmızı yanar.
  Y1  KANAL       her `KanitRafi` bir `kanalKaynagi` + `kanalSembolu` taşır;
                  dosya SUNUCUDA vardır ve sembol yorumsuz gövdesindedir.
                  EN kanal satırı bir kanal ADI anar; yüzey onu ÇİZER.
  Y2  EŞİK KODDA  10/1010/11010 `TierConstants`ten, 25 `IdentityAppearance-
                  Slot.ustaEsik`ten; Kanit gövdesinde bu literaller YOK;
                  şart metinleri `%d` ile alır.
  Y3  ALTIN       yüzeyde `brandGold` YALNIZ `kanitCipi` ve `acikZemin`
                  bildirimlerinde; `kilitliKaro` · `eldeKaro` · `eldeSeridi`
                  · `sayacMetni` gövdelerinde altın ailesinden hiçbir token
                  yok. Kanıt seçicisi sunucu kafesinin aynası (`rozetBasar` ·
                  `isGilded` · `isSealed`) — yeni bir "kazanıldı mı" testi YOK.
  Y4  PARA        Kanit gövdesi + iki tablo: fiyat / satın alma / paket dili
                  SIFIR. Sınır cümleleri (mantra · alt başlık) yalnız
                  OLUMSUZLAMA ile para kelimesi taşıyabilir ("NOTHING HERE
                  HAS A PRICE") — vitrin sözleşmesinin ikizi.
  Y5  ACELE YOK   geri sayım / son şans / yenilenme dili YOK; mühür
                  metinlerinde kayıp dili ("kaybolur/lost/expire") YOK.
  Y6  KİLİT       kurucu her raf için N karo üretir; yüzey `.kilitli` dalını
                  ÇİZER (EmptyView değil); `ForEach` karoları duruma göre
                  SÜZMEZ; kilitli karo şart anahtarını (`kanit.cond.`) basar.
  Y7  HAREKET     çıplak `withAnimation(` / ham `.animation(.easeInOut(` yok;
                  `RDLMotion.honest` var; `repeatForever` varsa `onDisappear`
                  şart; `TimelineView` · `Canvas` · `.blur(` · `Timer` yok.
  Y8  ÖLÜ RAF YOK sayfa `KanitRafiView()` çağırır; rota `case .kanitKozmetikleri`
                  + `pushKanitKozmetikleri` taşır; Profil satırı push eder.
  Y9  AYNA        `KanitMetin.enYedek` ≡ `en.lproj/Kanit.strings` (anahtar VE
                  değer); TR anahtar kümesi ≡ EN; `kanit.mantra` TR'de EN kalır.
  Y10 LFA DONUK   Kanit gövdesi LFA mekaniği okumaz (`LFAViewModel` ·
                  `LFAStore` · `scoreBN` · `combo`) ve JEST kurmaz
                  (`onTapGesture` · `DragGesture` · `LongPressGesture`).
  Y11 ERİŞİM      kilitli karo düğmedir: `.isButton` + etiket + ipucu;
                  hedef alanı `minHeight: 44` en az üç karoda.
  Y12 PUNTO       (2026-09-10, dinamik_tip mandalı) Kanit yüzeyinde sabit
                  punto kalıbı (`.font(.system(size:` · `.font(.inter(`) SIFIR;
                  punto yalnız `KanitTip`ten gelir ve Dynamic Type ile büyür.
                  `KanitTip.swift` diskte, yüzey onu ÇAĞIRIR.

═══ YORUM AYIKLANIR ═════════════════════════════════════════════════════════
Her metin araması yorumsuz gövdede yapılır: kusuru ANLATAN yorum kusurun
metnini alıntılar ([[feedback_yorum_kodu_taklit_eder]]). Bu dosyanın kendi
başlığı da o alıntıları taşır.

═══ KOMUTLAR ════════════════════════════════════════════════════════════════
  python3 tools/numbers/kanit_kozmetikleri_guard.py
  python3 tools/numbers/kanit_kozmetikleri_guard.py --kok DIZIN   # gölge ağaç
  CHW_SERVER=<sunucu kökü> python3 tools/numbers/kanit_kozmetikleri_guard.py
Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import argparse
import os
import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS_KOK = Path(__file__).resolve().parents[2]

MODEL = "CryptoHighway/Components/Kanit/KanitKozmetikleri.swift"
METIN = "CryptoHighway/Components/Kanit/KanitMetin.swift"
YUZEY = "CryptoHighway/Components/Kanit/KanitRafiView.swift"
SAYFA = "CryptoHighway/View/Main/Profile/ProfileSubViews/KanitKozmetikleriView.swift"
TIP = "CryptoHighway/Components/Kanit/KanitTip.swift"
ROTA = "CryptoHighway/Routing/MainFlowRouter.swift"
PROFIL = "CryptoHighway/View/Main/Profile/Profile.swift"
EN = "CryptoHighway/Localization/en.lproj/Kanit.strings"
TR = "CryptoHighway/Localization/tr.lproj/Kanit.strings"

TABAN_ANAHTAR = 30          # 2026-09-10: 36 anahtar. Düşerse tablo sessizce küçülmüştür.

# Y12 — dinamik_tip_guard ile AYNI kalıp (tek sözlük, iki nöbet aynı şeyi sayar).
RE_SABIT_PUNTO = re.compile(r"\.font\(\.(?:system\(size:|inter\()")
RAFLAR = ("yaldiz", "muhur", "forge")

# Y1 — kanal sözlüğü: EN kanal satırı bunlardan en az birini anar.
KANAL_SOZLUGU = ("REFORGE", "BOARD", "LEADERBOARD", "CHAIN", "DROP")

# Y3 — altın ailesi ve izinli bildirimler.
ALTIN_AILESI = ("brandGold", "brandAmber", "FFD700")
KANIT_BILDIRIMLERI = {"kanitCipi", "acikZemin"}
NOTR_GOVDELER = ("kilitliKaro", "eldeKaro", "eldeSeridi", "sayacMetni")

# Y4 — para dili (küçük harfe indirgenmiş gövdede aranır; brandGold maskelenir).
PARA_SOZLUGU = (
    "price", "priced", "buy ", "purchase", "p1x", "sku", "storekit", "paket",
    "teklif", "offer", "checkout", "fiyat", "satın al", "premium", "gold",
)
# Sınır cümleleri: para kelimesi ancak OLUMSUZLAMA ile.
SINIR_ANAHTARLARI = {"kanit.mantra", "kanit.subtitle"}
OLUMSUZLAMA = ("nothing", "none", "no ", "hiçbiri", "değil", "yok")

# Y5 — sahte aciliyet + kayıp dili.
ACELE_SOZLUGU = (
    "last chance", "ends in", "hurry", "countdown", "expires", "only today",
    "limited time", "refreshes", "son şans", "bitiyor", "kalan süre",
    "sınırlı süre", "acele", "yenilenir",
)
KAYIP_SOZLUGU = ("lost", "disappear", "expire", "kaybol", "silin", "yok olur")

# Y7 — ölçülmemiş maliyet sınıfları.
YASAK_MALIYET = ("TimelineView", "Timer.publish", ".blur(", "Canvas {", "Canvas(")

# Y10 — LFA mekaniği ve jest.
LFA_SEMBOLLERI = ("LFAViewModel", "LFAStore", "scoreBN", "comboCount", "resolveDrop", "equipItem")
JESTLER = ("onTapGesture", "DragGesture", "LongPressGesture", "MagnificationGesture")

RE_BILDIRIM = re.compile(
    r'^\s*(?:@\w+(?:\([^)]*\))?\s+)*'
    r'(?:private\s+|fileprivate\s+|internal\s+|public\s+|static\s+|@ViewBuilder\s+)*'
    r'(?:func|var|let)\s+(\w+)'
)
RE_ANAHTAR = re.compile(r'^"(kanit\.[A-Za-z0-9_.]+)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
RE_YEDEK = re.compile(r'^\s*"(kanit\.[A-Za-z0-9_.]+)":\s*"((?:[^"\\]|\\.)*)",\s*$')


# ── yorum ayıklama ──────────────────────────────────────────────────────────
def yorumsuz_swift(metin: str) -> str:
    """`//` ve `/* */` ayıklanmış gövde (dize içindekilere dokunmaz)."""
    cikti, i, n = [], 0, len(metin)
    dizede = blokta = satirda = False
    while i < n:
        c = metin[i]
        iki = metin[i:i + 2]
        if blokta:
            if iki == "*/":
                blokta = False
                i += 2
                continue
            cikti.append("\n" if c == "\n" else " ")
            i += 1
            continue
        if satirda:
            if c == "\n":
                satirda = False
                cikti.append("\n")
            else:
                cikti.append(" ")
            i += 1
            continue
        if dizede:
            cikti.append(c)
            if c == "\\":
                if i + 1 < n:
                    cikti.append(metin[i + 1])
                i += 2
                continue
            if c == '"':
                dizede = False
            i += 1
            continue
        if iki == "//":
            satirda = True
            cikti.append(" ")
            i += 2
            continue
        if iki == "/*":
            blokta = True
            cikti.append(" ")
            i += 2
            continue
        if c == '"':
            dizede = True
        cikti.append(c)
        i += 1
    return "".join(cikti)


def yorumsuz_strings(metin: str) -> str:
    return re.sub(r'/\*.*?\*/', lambda m: "\n" * m.group(0).count("\n"), metin, flags=re.S)


def anahtarlar(yol: Path) -> dict[str, str]:
    if not yol.is_file():
        return {}
    govde = yorumsuz_strings(yol.read_text(encoding="utf-8", errors="replace"))
    out: dict[str, str] = {}
    for satir in govde.splitlines():
        m = RE_ANAHTAR.match(satir.strip())
        if m:
            out[m.group(1)] = m.group(2)
    return out


def govde(kaynak: str, ad: str) -> str | None:
    """`func ad(` / `var ad` bildiriminin süslü-parantez gövdesi."""
    m = re.search(r'(?:func|var)\s+' + re.escape(ad) + r'\b[^{]*\{', kaynak)
    if not m:
        return None
    i = m.end() - 1
    derinlik = 0
    j = i
    while j < len(kaynak):
        if kaynak[j] == "{":
            derinlik += 1
        elif kaynak[j] == "}":
            derinlik -= 1
            if derinlik == 0:
                return kaynak[i:j + 1]
        j += 1
    return None


def bildirim_haritasi(kaynak: str) -> list[str]:
    harita: list[str] = []
    ad = "<dosya>"
    for satir in kaynak.splitlines():
        m = RE_BILDIRIM.match(satir)
        if m:
            ad = m.group(1)
        harita.append(ad)
    return harita


def sunucu_adaylari() -> list[Path]:
    adaylar: list[Path] = []
    if os.environ.get("CHW_SERVER"):
        adaylar.append(Path(os.environ["CHW_SERVER"]))
    tabani = ortak_kok("kardes")
    adaylar.append(tabani)
    wt = tabani / ".claude" / "worktrees"
    if wt.is_dir():
        adaylar.extend(sorted(p for p in wt.iterdir() if p.is_dir()))
    return [a for a in adaylar if (a / "src" / "app.ts").is_file()]


def kanal_puani(kok: Path, kanallar: dict[str, tuple[str, str]]) -> int:
    """Kaç rafın (dosya, sembol) çifti bu kökte YORUMSUZ gövdede çözülüyor."""
    puan = 0
    for dosya, sembol in kanallar.values():
        yol = kok / dosya
        if yol.is_file() and sembol in yorumsuz_swift(yol.read_text(encoding="utf-8", errors="replace")):
            puan += 1
    return puan


def sunucu_kokunu_bul(kanallar: dict[str, tuple[str, str]]) -> tuple[Path | None, str]:
    """ÇOK-ADAY (2026-09-10, ilk M0'da ölçüldü): sunucu deposunun ana kopyası
    ile worktree'leri AYRI DALLARDA durur — ana kopyada `getLfaSealedRanks`
    0, worktree `kusak-0`'da 2. İlk adayı seçip "yazıcı değil" demek YANLIŞ
    ALARM olurdu ve yanlış alarm veren nöbet bir hafta içinde kapatılır
    (`anteroom_icerik_guard` Y2 emsali). Her aday denenir, EN ÇOK kanal
    çözen seçilir ve HANGİSİ olduğu BASILIR. Hiçbir aday `src/app.ts`
    taşımıyorsa kök YOK: bakılmayan yer yeşil sayılmaz."""
    adaylar = sunucu_adaylari()
    if not adaylar:
        return None, "aday yok"
    en_iyi = max(adaylar, key=lambda a: kanal_puani(a, kanallar))
    return en_iyi, f"{en_iyi.name} · {kanal_puani(en_iyi, kanallar)}/{len(kanallar)} kanal çözüldü · {len(adaylar)} aday"


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--kok", default=str(IOS_KOK))
    a = ap.parse_args()
    kok = Path(a.kok).resolve()

    ihlaller: list[str] = []
    notlar: list[str] = []

    yollar = {
        "model": kok / MODEL, "metin": kok / METIN, "yüzey": kok / YUZEY,
        "sayfa": kok / SAYFA, "rota": kok / ROTA, "profil": kok / PROFIL,
        "EN": kok / EN, "TR": kok / TR,
    }

    # ── Y0 VAKUM: dosyalar ─────────────────────────────────────────────────
    for etiket, yol in yollar.items():
        if not yol.is_file():
            ihlaller.append(f"Y0 VAKUM · {etiket} dosyası YOK: {yol}")
    if ihlaller:
        for i in ihlaller:
            print(f"  🔴 {i}")
        print("✕ KANIT KOZMETİKLERİ — ölçülecek gövde yok (vakum)")
        return 1

    model = yorumsuz_swift(yollar["model"].read_text(encoding="utf-8", errors="replace"))
    metin_ham = yollar["metin"].read_text(encoding="utf-8", errors="replace")
    metin = yorumsuz_swift(metin_ham)
    yuzey = yorumsuz_swift(yollar["yüzey"].read_text(encoding="utf-8", errors="replace"))
    sayfa = yorumsuz_swift(yollar["sayfa"].read_text(encoding="utf-8", errors="replace"))
    rota = yorumsuz_swift(yollar["rota"].read_text(encoding="utf-8", errors="replace"))
    profil = yorumsuz_swift(yollar["profil"].read_text(encoding="utf-8", errors="replace"))
    en, tr = anahtarlar(yollar["EN"]), anahtarlar(yollar["TR"])
    kanit_govde = "\n".join((model, metin, yuzey, sayfa))

    if len(en) < TABAN_ANAHTAR or len(tr) < TABAN_ANAHTAR:
        ihlaller.append(
            f"Y0 VAKUM · kanit.* anahtar sayısı taban altı (EN {len(en)} · TR {len(tr)} < {TABAN_ANAHTAR})"
        )

    # ── Y1 KANAL ───────────────────────────────────────────────────────────
    kaynak_govdesi = govde(model, "kanalKaynagi") or ""
    sembol_govdesi = govde(model, "kanalSembolu") or ""
    if not kaynak_govdesi or not sembol_govdesi:
        ihlaller.append("Y1 KANAL · `kanalKaynagi` / `kanalSembolu` gövdesi bulunamadı — raflar kanalsız")
    kanallar: dict[str, tuple[str, str]] = {}
    for raf in RAFLAR:
        mk = re.search(r'case\s+\.' + raf + r':\s*return\s+"([^"]+)"', kaynak_govdesi)
        ms = re.search(r'case\s+\.' + raf + r':\s*return\s+"([^"]+)"', sembol_govdesi)
        if not mk or not mk.group(1).strip():
            ihlaller.append(f"Y1 KANAL · `.{raf}` bir `kanalKaynagi` taşımıyor — kanalsız içerik ÜRETİLMEZ")
            continue
        if not ms or not ms.group(1).strip():
            ihlaller.append(f"Y1 KANAL · `.{raf}` bir `kanalSembolu` taşımıyor — kanıt adressiz")
            continue
        kanallar[raf] = (mk.group(1), ms.group(1))

    sunucu, sunucu_notu = sunucu_kokunu_bul(kanallar)
    if sunucu is None:
        ihlaller.append(
            "Y0 VAKUM · SUNUCU DEPOSU BULUNAMADI — kanal kanıtı ölçülemedi "
            "(SK_SUNUCU_WORKTREE=<kardeş klasör> ya da CHW_SERVER=<sunucu kökü> ile koş). Ölçemediğini 'temiz' saymak vakum başarısıdır."
        )
    else:
        notlar.append(f"sunucu kökü: {sunucu_notu}")
        for raf, (dosya, sembol) in kanallar.items():
            yol = sunucu / dosya
            if not yol.is_file():
                ihlaller.append(f"Y1 KANAL · `.{raf}` → {dosya} sunucuda BULUNAMADI (ölü kanal)")
                continue
            ts = yorumsuz_swift(yol.read_text(encoding="utf-8", errors="replace"))
            if sembol not in ts:
                ihlaller.append(
                    f"Y1 KANAL · {dosya} yorumsuz gövdesinde `{sembol}` YOK — rafı dolduran yazıcı değil"
                )
    for raf, anahtar in (("yaldiz", "kanit.channel.gilt"), ("muhur", "kanit.channel.seal"),
                         ("forge", "kanit.channel.forge")):
        deger = en.get(anahtar, "")
        if not deger:
            ihlaller.append(f"Y1 KANAL · `{anahtar}` EN tablosunda YOK — raf kanalsız")
        elif not any(k in deger.upper() for k in KANAL_SOZLUGU):
            ihlaller.append(
                f"Y1 KANAL · `{anahtar}` bir kazanım kanalı ADI taşımıyor: {deger!r} "
                f"(sözlük: {', '.join(KANAL_SOZLUGU)})"
            )
        if anahtar not in tr:
            ihlaller.append(f"Y1 KANAL · `{anahtar}` TR tablosunda YOK — Türk oyuncu kanalı görmez")
    if "raf.raf.kanalKey" not in yuzey:
        ihlaller.append("Y1 KANAL · yüzey kanal satırını (`kanalKey`) ÇİZMİYOR — yorumdaki geçiş sayılmaz")

    # ── Y2 EŞİK KODDA ──────────────────────────────────────────────────────
    for sembol in ("TierConstants.standardMax", "TierConstants.paragonMax", "TierConstants.ancientMax"):
        if sembol not in model:
            ihlaller.append(f"Y2 EŞİK · model `{sembol}` okumuyor — basamak eşiği kopmuş")
    if "IdentityAppearanceSlot.ustaEsik" not in yuzey and "IdentityAppearanceSlot.ustaEsik" not in model:
        ihlaller.append("Y2 EŞİK · yaldız eşiği `IdentityAppearanceSlot.ustaEsik`ten okunmuyor")
    for etiket, g, literaller in (("model", model, ("10", "25", "1010", "11010")),
                                  ("yüzey", yuzey, ("25", "1010", "11010"))):
        for lit in literaller:
            for m in re.finditer(r'(?<![\w.])' + lit + r'(?![\w.])', g):
                satir = g[:m.start()].count("\n") + 1
                ihlaller.append(f"Y2 EŞİK · {etiket} gövdesinde çıplak eşik literali `{lit}` (satır {satir}) — eşik metne/koda gömülmüş")
                break
    for tablo, ad in ((en, "EN"), (tr, "TR")):
        if "%d" not in tablo.get("kanit.cond.forge", ""):
            ihlaller.append(f"Y2 EŞİK · {ad}/kanit.cond.forge `%d` taşımıyor — basamak metne gömülmüş")
        if "%d" not in tablo.get("kanit.forge.rung", ""):
            ihlaller.append(f"Y2 EŞİK · {ad}/kanit.forge.rung `%d` taşımıyor")
        gilt = tablo.get("kanit.cond.gilt", "")
        if "%1$d" not in gilt or "%2$d" not in gilt:
            ihlaller.append(f"Y2 EŞİK · {ad}/kanit.cond.gilt iki yer tutucu taşımıyor: {gilt!r}")
        sayac = tablo.get("kanit.count", "")
        if "%1$d" not in sayac or "%2$d" not in sayac:
            ihlaller.append(f"Y2 EŞİK · {ad}/kanit.count n/N yer tutucuları eksik: {sayac!r}")

    # ── Y3 ALTIN ───────────────────────────────────────────────────────────
    harita = bildirim_haritasi(yuzey)
    altin_isabet = 0
    for satir_no, satir in enumerate(yuzey.splitlines(), 1):
        if "brandGold" not in satir:
            continue
        altin_isabet += 1
        ad = harita[satir_no - 1]
        if ad not in KANIT_BILDIRIMLERI:
            ihlaller.append(
                f"Y3 ALTIN · `brandGold` kanıt DIŞI bir bildirimde: `{ad}` (satır {satir_no}). "
                f"İzinli: {', '.join(sorted(KANIT_BILDIRIMLERI))}"
            )
    if altin_isabet == 0:
        ihlaller.append("Y3 ALTIN · VAKUM: yüzeyde hiç `brandGold` yok — kanıt dili yok olmuş")
    for ad in NOTR_GOVDELER:
        g = govde(yuzey, ad)
        if g is None:
            ihlaller.append(f"Y3 ALTIN · nötr gövde `{ad}` bulunamadı — ayrım ölçülemiyor")
            continue
        for t in ALTIN_AILESI:
            if t in g:
                ihlaller.append(f"Y3 ALTIN · `{ad}` gövdesinde `{t}` — kilit/elde kanıt dilini giydi")
    for secici in ("rozetBasar", "isGilded", "isSealed"):
        if secici not in model:
            ihlaller.append(f"Y3 ALTIN · model kanıt seçicisi `{secici}`yi kullanmıyor — sunucu kafesinden kopmuş")
    if "hasPrefix(" in model:
        ihlaller.append("Y3 ALTIN · model kendi 'kazanıldı mı' testini kuruyor (`hasPrefix`) — kural iki yerde")

    # ── Y4 PARA ────────────────────────────────────────────────────────────
    # `enYedek` satırları EN tablosunun BİREBİR aynasıdır (Y9) ve aşağıda
    # tablo kuralıyla (sınır cümlesi + olumsuzlama) ayrıca tartılır; Swift
    # gövdesinde İKİNCİ kez tartmak mantranın kendisini ("NOTHING HERE HAS A
    # PRICE") ihlal sayardı — ilk M0 tam bunu yaptı (2026-09-10). Ayna
    # satırları düşer, Swift'in geri kalanı olduğu gibi tartılır.
    metin_yedeksiz = "\n".join(l for l in metin.splitlines() if not RE_YEDEK.match(l))
    para_govdesi = "\n".join((model, metin_yedeksiz, yuzey, sayfa))
    maskeli = para_govdesi.replace("brandGoldHex", "«KANIT»").replace("brandGold", "«KANIT»").lower()
    for kelime in PARA_SOZLUGU:
        if kelime in maskeli:
            ihlaller.append(f"Y4 PARA · Kanit gövdesinde satış dili: {kelime!r}")
    for tablo, ad in ((en, "EN"), (tr, "TR")):
        for k, v in tablo.items():
            vl = v.lower()
            for kelime in PARA_SOZLUGU:
                if kelime not in vl:
                    continue
                if k in SINIR_ANAHTARLARI and any(o in vl for o in OLUMSUZLAMA):
                    notlar.append(f"sınır cümlesi {ad}/{k}: {kelime!r} olumsuzlamayla ({v[:40]!r})")
                    continue
                ihlaller.append(f"Y4 PARA · {ad}/{k} satış dili taşıyor: {kelime!r}")

    # ── Y5 ACELE YOK ───────────────────────────────────────────────────────
    for tablo, ad in ((en, "EN"), (tr, "TR")):
        for k, v in tablo.items():
            vl = v.lower()
            for kelime in ACELE_SOZLUGU:
                if kelime in vl:
                    ihlaller.append(f"Y5 ACELE · {ad}/{k} sahte aciliyet dili: {kelime!r}")
            if "seal" in k or "muhur" in k:
                for kelime in KAYIP_SOZLUGU:
                    if kelime in vl:
                        ihlaller.append(f"Y5 ACELE · {ad}/{k} mühür rafına kayıp dili: {kelime!r} — pencere kapanma değildir")
    for lit in ("12", "twelve", "on iki"):
        for tablo, ad in ((en, "EN"), (tr, "TR")):
            for k, v in tablo.items():
                if re.search(r'(?<!\d)' + re.escape(lit) + r'(?!\d)', v.lower()):
                    ihlaller.append(f"Y5 ACELE · {ad}/{k} 12'lik pencereyi metne basıyor — görüntüleme sınırı hedef gibi okunur")

    # ── Y6 KİLİT ───────────────────────────────────────────────────────────
    for ifade in ("forgeBasamaklari.map", "donemler.map", "IdentitySet.allCases.map"):
        if ifade not in model:
            ihlaller.append(f"Y6 KİLİT · kurucu `{ifade}` ile N karo üretmiyor — kilitli karo doğmuyor")
    if not re.search(r'case\s+\.kilitli:\s*kilitliKaro\(', yuzey):
        ihlaller.append("Y6 KİLİT · yüzey `.kilitli` dalını `kilitliKaro` ile ÇİZMİYOR")
    if re.search(r'karolar\s*\.\s*filter', yuzey) or re.search(r'\.filter\s*\{[^}]*durum', yuzey):
        ihlaller.append("Y6 KİLİT · yüzey karoları DURUMA göre süzüyor — kilitli karo gizlenmiş")
    kilit = govde(yuzey, "kilitliKaro") or ""
    if "sart(karo)" not in kilit:
        ihlaller.append("Y6 KİLİT · `kilitliKaro` şartı basmıyor (`sart(karo)` yok)")
    sart_g = govde(yuzey, "sart") or ""
    if "kanit.cond." not in sart_g:
        ihlaller.append("Y6 KİLİT · `sart` gövdesi `kanit.cond.*` anahtarı basmıyor — şart metinsiz")
    if "ZeroLaw.toTarget" not in yuzey:
        ihlaller.append("Y6 KİLİT · sıfır sayaç hedef biçimini (`ZeroLaw.toTarget`) kaybetmiş")

    # ── Y7 HAREKET ─────────────────────────────────────────────────────────
    for etiket, g in (("yüzey", yuzey), ("sayfa", sayfa)):
        ciplak = len(re.findall(r'\bwithAnimation\s*\(', g))
        if ciplak:
            ihlaller.append(f"Y7 HAREKET · {etiket}te çıplak `withAnimation(` ×{ciplak} — Reduce Motion kapısı atlanıyor")
        ham = re.findall(r'\.animation\(\s*\.(?:easeInOut|easeOut|easeIn|linear|spring)\s*\(', g)
        if ham:
            ihlaller.append(f"Y7 HAREKET · {etiket}te ham süreli `.animation(.easeInOut(` ×{len(ham)} — RDL kapısı dışında")
        if "repeatForever" in g and "onDisappear" not in g:
            ihlaller.append(f"Y7 HAREKET · {etiket}te `repeatForever` var, `onDisappear` YOK — ömür sızıyor")
        for sinif in YASAK_MALIYET:
            if sinif in g:
                ihlaller.append(f"Y7 HAREKET · {etiket}te ölçülmemiş maliyet sınıfı: {sinif!r}")
    if "RDLMotion.honest" not in yuzey:
        ihlaller.append("Y7 HAREKET · VAKUM: yüzeyde `RDLMotion.honest` yok — hareket kapısı sökülmüş")
    if ".onDisappear" not in yuzey:
        ihlaller.append("Y7 HAREKET · yüzey `onDisappear` ile varışı sıfırlamıyor")

    # ── Y8 ÖLÜ RAF YOK ─────────────────────────────────────────────────────
    if "KanitRafiView()" not in sayfa:
        ihlaller.append("Y8 ÖLÜ RAF · sayfa `KanitRafiView()` çağırmıyor — raf ölü içerik")
    if not re.search(r'case\s+\.kanitKozmetikleri:\s*KanitKozmetikleriView\(\)', rota):
        ihlaller.append("Y8 ÖLÜ RAF · rota `.kanitKozmetikleri` için sayfayı KURMUYOR")
    if "func pushKanitKozmetikleri" not in rota:
        ihlaller.append("Y8 ÖLÜ RAF · rota `pushKanitKozmetikleri` taşımıyor")
    if "router.pushKanitKozmetikleri()" not in profil:
        ihlaller.append("Y8 ÖLÜ RAF · Profil satırı sayfaya push ETMİYOR — ulaşılamayan içerik")
    if 'KanitMetin.t("kanit.row")' not in profil:   # X60-C4: satır kendi satır anahtarı (Onay 260)
        ihlaller.append("Y8 ÖLÜ RAF · Profil satırı başlığı kendi tablosundan okumuyor")

    # ── Y9 AYNA ────────────────────────────────────────────────────────────
    yedek: dict[str, str] = {}
    for satir in metin_ham.splitlines():
        m = RE_YEDEK.match(satir)
        if m:
            yedek[m.group(1)] = m.group(2)
    if len(yedek) < TABAN_ANAHTAR:
        ihlaller.append(f"Y9 AYNA · `enYedek` taban altı ({len(yedek)} < {TABAN_ANAHTAR}) — yedek ayna kırık")
    for k in sorted(set(yedek) | set(en)):
        if k not in en:
            ihlaller.append(f"Y9 AYNA · `{k}` enYedek'te var, EN tablosunda YOK")
        elif k not in yedek:
            ihlaller.append(f"Y9 AYNA · `{k}` EN tablosunda var, enYedek'te YOK")
        elif yedek[k] != en[k]:
            ihlaller.append(f"Y9 AYNA · `{k}` değeri ayrıştı: yedek {yedek[k]!r} ≠ EN {en[k]!r}")
    for k in sorted(set(en) ^ set(tr)):
        ihlaller.append(f"Y9 AYNA · parite: `{k}` {'EN' if k in en else 'TR'} tablosunda tek")
    if en.get("kanit.mantra") and tr.get("kanit.mantra") != en.get("kanit.mantra"):
        ihlaller.append("Y9 AYNA · `kanit.mantra` TR'de EN kalmalı (doktrin damgası)")

    # ── Y10 LFA DONUK ──────────────────────────────────────────────────────
    for s in LFA_SEMBOLLERI:
        if s in kanit_govde:
            ihlaller.append(f"Y10 LFA · Kanit gövdesi LFA mekaniğine dokunuyor: `{s}`")
    for j in JESTLER:
        if j in kanit_govde:
            ihlaller.append(f"Y10 LFA · Kanit gövdesi JEST kuruyor: `{j}` — tap zone'a jest ASLA")

    # ── Y11 ERİŞİM ─────────────────────────────────────────────────────────
    if ".accessibilityAddTraits(.isButton)" not in kilit:
        ihlaller.append("Y11 ERİŞİM · kilitli karo VoiceOver'a DÜĞME demiyor")
    if ".accessibilityLabel(" not in kilit or ".accessibilityHint(" not in kilit:
        ihlaller.append("Y11 ERİŞİM · kilitli karo etiket/ipucu taşımıyor")
    if yuzey.count("minHeight: 44") < 3:
        ihlaller.append(f"Y11 ERİŞİM · `minHeight: 44` isabeti {yuzey.count('minHeight: 44')} < 3 — hedef alanı daralmış")

    # ── Y12 PUNTO ──────────────────────────────────────────────────────────
    # dinamik_tip mandalı (2026-09-10): yeni sabit punto YASAK. İlk kesim 21
    # sabit site taşıyordu; punto artık yalnız `KanitTip`ten (Dynamic Type).
    if not (kok / TIP).is_file():
        ihlaller.append("Y12 PUNTO · `KanitTip.swift` YOK — punto kapısı sökülmüş")
    for etiket, g in (("yüzey", yuzey), ("sayfa", sayfa)):
        sabit = len(RE_SABIT_PUNTO.findall(g))
        if sabit:
            ihlaller.append(
                f"Y12 PUNTO · {etiket}te sabit punto sitesi ×{sabit} — punto yalnız `KanitTip`ten gelir (Dynamic Type)"
            )
    if "KanitTip." not in yuzey:
        ihlaller.append("Y12 PUNTO · yüzey `KanitTip` çağırmıyor — kapı var, geçen yok")

    # ── HÜKÜM ──────────────────────────────────────────────────────────────
    if ihlaller:
        for i in ihlaller:
            print(f"  🔴 {i}")
        print(f"✕ KANIT KOZMETİKLERİ — {len(ihlaller)} ihlal")
        return 1

    print(
        f"✅ KANIT KOZMETİKLERİ — 12 yasa yeşil · anahtar EN {len(en)}/TR {len(tr)} · "
        f"3 kanal sunucuda doğrulandı · brandGold {altin_isabet} isabet, hepsi kanıt bildiriminde"
    )
    for n in notlar:
        print(f"   · {n}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

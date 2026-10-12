#!/usr/bin/env python3
"""
TR KLAVYE EŞYA NÖBETİ — Türkçe ekranda eşya adı "klavye", "Keyboard" değil
(DERSLER KARAR 57 d · iOS Blok 150 `sk-ios-klavye-150`; Server aynası Blok 128
`tests/sk/tr-klavye-esya.test.ts`)

═══ NEDEN ═════════════════════════════════════════════════════════════════
KARAR 57 (d): eşya TR **klavye** (KLAVYELER · SENİN KLAVYEN · Deneme
klavyeleri); İngilizce kelimeye TR ek takılmaz. **Keyboard** yalnız
dünya/çip/çekmece/sekme adında, "Satoshi's Keyboard"da ve nadirlik sözlü özel
eşya adında ("Primal Ancient Keyboard", RC-I9) kalır. Server ve iOS aynası
(Blok 128 · 137) bunu uyguladı; iOS-yerli TR tablo hâlâ "Keyboard'u Kuşan",
"KEYBOARD'UN YOLU", "bir Keyboard kuşan", "Keyboard +0 → Keyboard +9"
taşıyordu → aynı eşya iki söz. Kod adları (`KEYBOARD` enum, `sk_pil_keyboard`,
anahtar adları) kapsam dışı (KARAR 57 g).

═══ YASALAR ═══════════════════════════════════════════════════════════════
  K1 TR TABLO — `Localization/tr.lproj/*.strings{,dict}` + `ContentPacks/**/
     *.tr.strings{,.pending}` + `SK/Bilgi/icerik-tr/*.json` DEĞERİNDE
     "keyboard" (büyük/küçük harf duyarsız) → 🔴; yalnız şunlar kalır:
     "Satoshi's Keyboard" (’ dahil, her harf büyüklüğünde) · "The Reader on
     The Keyboard" (özel ad) · nadirlik sözlü özel ad (`<Kademe> Keyboard`,
     kademe = Standard · Paragon · Ancient · Primal Ancient · Legendary) ·
     İSTİSNA tablosundaki (dosya, anahtar) satırları.
  K2 EK — TR değerinde "Keyboard'" + Türkçe ek → 🔴 (istisna satırı dahil
     değil: tabloda adıyla durur; ürün adı "Satoshi's Keyboard'a" Server ⓘ
     aynasında onaylı, Blok 128 ayrımı → K1 izinlisiyle düşer).
  K3 SÖZ — TR'de (tablo + Swift TR dizesi) eşya cümle ortasında büyük
     "Klavye" (küçük harf ya da "=" + boşluk + "Klavye"; ad dizisindeki
     ", Klavye" ögesi büyük kalır) ve "klavye giy-" (equip = kuşan, KARAR 59)
     → 🔴.
  K4 SWIFT TR DİZESİ — `CryptoHighway/**/*.swift` dize sabitinde (yorum dışı)
     Türkçe harf VE "keyboard" birlikte → 🔴 (Satoshi's Keyboard hariç).
  K5 AYNI ROL AYNI SÖZ — `trade.keyboard.equip` TR = `trade.keyboard.equip.cta`
     TR ("Klavyeyi Kuşan"); `market.leverage.keyboard` / `noKeyboard` TR
     "KLAVYE" ailesinde; `trial.feel.body` (sunucunun kademe adı + Keyboard =
     özel ad) yalnız `tierLabel` doluyken, boşken `trial.feel.body.genel`
     ("klavye") — Swift çağrısı ölçülür.
  K6 EN DEĞİŞMEZ — DEGISEN anahtarlarının EN değeri "Keyboard"/"KEYBOARD"
     taşır (TR düzeltmesi EN'e sızmadı).
  K7 ONAYSIZ DEFTER — Blok 212 (TR onay 4 §C): 14 satır ONAY → defterde kalmaz;
     DÜZELT'in yeni metni (K2 · K8 = DUZELT_212) `klavye_onaysiz_tr.txt`te
     (KARAR 81: yazan onaylamaz). Defterde DEGISEN dışı satır olmaz.
  K8 İSTİSNA CANLI — her İSTİSNA satırının değeri kendi dosyasında BİREBİR.
  K9 VAKUM — tr.lproj tablo ≥ 20 · Swift ≥ 500 · ⓘ TR json ≥ 30 · TR
     değerlerinde "klavye" ailesi ≥ 25 · "Satoshi's Keyboard" ≥ 5.
"""
import json
import pathlib
import re
import sys
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "ortak"))
from cogul_metin import cogul_metinleri  # noqa: E402 — stringsdict girişleri de tablodadır (Blok 156)

KOK = pathlib.Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
TR_LPROJ = UYG / "Localization" / "tr.lproj"
EN_LPROJ = UYG / "Localization" / "en.lproj"
PAKET = KOK / "ContentPacks"
BILGI_TR = UYG / "SK" / "Bilgi" / "icerik-tr"
DEFTER = KOK / "tools" / "i18n" / "klavye_onaysiz_tr.txt"
LSS = UYG / "NewComponents" / "Terminal" / "LongShortSheet" / "LongShortSheet.swift"

STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
DIZE = re.compile(r'"(?:[^"\\]|\\.)*"')
TR_HARF = re.compile(r"[çğıöşüÇĞİÖŞÜ]")
KEYBOARD = re.compile(r"keyboard", re.IGNORECASE)
IZINLI = [
    re.compile(r"satoshi[’']s\s+keyboard", re.IGNORECASE),
    re.compile(r"The Reader on The Keyboard"),
    re.compile(r"(?:Primal Ancient|Standard|Paragon|Ancient|Legendary)\s+Keyboard"),
]
EK = re.compile(r"Keyboard[’'][a-zçğıöşü]+", re.IGNORECASE)
BUYUK_ORTA = re.compile(r"[a-zçğıöşü=] Klavye")  # liste ögesi (", Klavye") ad dizisinde büyük kalır
GIY = re.compile(r"klavye\w*\s+giy", re.IGNORECASE)
KLAVYE = re.compile(r"klavye", re.IGNORECASE)

# Dünya/çip/çekmece/sekme/bölüm adı (KARAR 57 d, plan §0.3 beş dünya) ve sunucu
# kademe adını taşıyan özel ad şablonu. (dosya [KOK'a göre], anahtar, değer, gerekçe)
ISTISNA: list[tuple[str, str, str, str]] = [
    ("CryptoHighway/Localization/tr.lproj/Localizable.strings", "sk.sekme.keyboard", "Keyboard",
     "sekme adı (Server sekme:keyboard, EN = TR)"),
    ("CryptoHighway/Localization/tr.lproj/Localizable.strings", "sk.cip.keyboard", "KEYBOARD",
     "çip adı (Server cip:keyboard)"),
    ("CryptoHighway/Localization/tr.lproj/Localizable.strings", "sk.cekmece.keyboard", "KEYBOARD",
     "çekmece adı (Server cekmece:keyboard)"),
    ("CryptoHighway/Localization/tr.lproj/Localizable.strings", "sk.bolum.keyboard.legend", "KEYBOARD · LEGEND",
     "dünya bölüm adı (Server bolum:keyboard.legend)"),
    ("CryptoHighway/Localization/tr.lproj/Localizable.strings", "sk.bolum.keyboard.workshop", "KEYBOARD · WORKSHOP",
     "dünya bölüm adı (Server bolum:keyboard.workshop)"),
    # Blok 156: çoğul giriş → Localizable.stringsdict (EN "1 use"); TR metni aynı, yer tutucu konumlu.
    ("CryptoHighway/Localization/tr.lproj/Localizable.stringsdict", "trial.feel.body",
     "%1$@x ile işlem aç — %2$@ Keyboard hissi, %3$@ kullanım. Oyun içi — yalnızca sanal para birimi.",
     "%@ = sunucunun kademe adı (tierLabel) → nadirlik sözlü özel eşya adı (RC-I9, Server MASTER_TIER emsali); boş kademe → trial.feel.body.genel"),
    ("CryptoHighway/SK/Bilgi/icerik-tr/kabuk.icerik.tr.json", "pill.kb.baslik", "Keyboard modları",
     "dünya adı: Keyboard pilinin WORKSHOP/LEGEND yüzleri (yerli ⓘ, Reader onayı 2026-09-25)"),
    ("CryptoHighway/SK/Bilgi/icerik-tr/kabuk.icerik.tr.json", "pill.kb.nedir",
     "Bu pilin yanındaki ray Keyboard'un hangi yüzünü listeliyor: WORKSHOP ya da LEGEND.",
     "dünya adı (aynı sayfa); eşya değil"),
]

# Blok 212 (DENETIM-TR-ONAY-4 §C): K2 · K8 DÜZELT — yeni metin yeniden onaysız (KARAR 81).
DUZELT_212 = {
    "Only Master items reforge: APS, Omegatsu, Fire, Attack, Reforge, Ultimate, Keyboard.",
    "trade.leverage.contract.alert",
}

# Blok 150'nin değiştirdiği TR satırları (anahtar → beklenen TR, dosya adı).
DEGISEN: dict[str, tuple[str, str]] = {
    "wayin.gate.terminal.key": ("KeyNetwork.strings", "Crypto yuvasına kuşanılı bir klavye."),
    "Only Master items reforge: APS, Omegatsu, Fire, Attack, Reforge, Ultimate, Keyboard.":
        ("Localizable.strings", "Yalnız Master eşyalar reforge edilir: APS, Omegatsu, Fire, Attack, Reforge, Ultimate, Klavye."),  # Blok 212 K2 (TR onay 4 §C)
    "forge.empty.items.reason":
        ("Localizable.strings", "Yalnız Master eşyalar reforge edilir: APS, Omegatsu, Fire, Attack, Reforge, Ultimate, Klavye."),  # Blok 155: işle- → reforge (KARAR 57 f)
    "tier.tut.standard.example": ("Localizable.strings", "Klavye +0 → Klavye +9"),
    "trade.keyboard.roadTitle": ("Localizable.strings", "KLAVYENİN YOLU"),
    "trade.keyboard.equip": ("Localizable.strings", "Klavyeyi Kuşan"),
    "trade.leverage.contract": ("Localizable.strings",
        "Pozisyon açmak için Crypto yuvasına bir klavye kuşan. Kaldıraç = klavye seviyesi + 1 (seviye 0 = 1x)."),
    "trade.leverage.contract.alert": ("Localizable.strings",
        "Pozisyon açmak için Crypto yuvasına bir klavye kuşan. Kaldıracın, klavyenin seviyesi + 1'dir (seviye 0 = 1x). Oyun içi işlem — yalnızca sanal para birimi."),  # Blok 212 K8
    "trade.leverage.equipToOpen": ("Localizable.strings", "Pozisyon açmak için Crypto yuvasına bir klavye kuşan."),
    "market.err.keyboardBody": ("Localizable.strings", "İşlem açmak için Crypto yuvasına bir klavye kuşanmalısın."),  # Blok 155: slot → yuva
    "founder.hero.subtitle": ("Localizable.strings", "3.000 GOLD · KLAVYE · İKİ MASTER"),
    "trial.complete.forgePath": ("Localizable.strings", "DENEME TAMAM · REFORGE YOLU: REFINE MASTER → KLAVYE"),
    "trial.feel.body.genel": ("Localizable.strings",  # Blok 156: stringsdict girişi (cogul_metin ile okunur)
        "%1$@x ile işlem aç — %2$@ klavye hissi, %3$@ kullanım. Oyun içi — yalnızca sanal para birimi."),
    "market.leverage.keyboard": ("Localizable.strings", "KLAVYE"),
    "market.leverage.noKeyboard": ("Localizable.strings", "KLAVYE YOK"),
    "errors.backend.keyboardRequired": ("Localizable.strings", "Bu özellik için klavye kuşanmalısın"),
}


def strings_tablosu(yol: pathlib.Path) -> list[tuple[int, str, str]]:
    satirlar = []
    for n, s in enumerate(yol.read_text(encoding="utf-8").splitlines(), 1):
        m = STRINGS_SATIR.match(s)
        if m:
            satirlar.append((n, m.group(1), m.group(2)))
    return satirlar


def stringsdict_degerleri(yol: pathlib.Path) -> list[tuple[int, str, str]]:
    cikti = []
    for n, s in enumerate(yol.read_text(encoding="utf-8").splitlines(), 1):
        for d in re.findall(r"<string>(.*?)</string>", s):
            cikti.append((n, "", d))
    return cikti


def json_metinleri(dugum, yol=""):
    if isinstance(dugum, str):
        yield yol, dugum
    elif isinstance(dugum, list):
        for i, x in enumerate(dugum):
            yield from json_metinleri(x, f"{yol}.{i}")
    elif isinstance(dugum, dict):
        for k, v in dugum.items():
            yield from json_metinleri(v, f"{yol}.{k}" if yol else k)


def istisna_mi(dosya: pathlib.Path, anahtar: str, deger: str) -> bool:
    rel = str(dosya.relative_to(KOK))
    for d, a, v, _ in ISTISNA:
        if d == rel and v == deger and (a == anahtar or anahtar.endswith(a) or a.endswith(anahtar)):
            return True
    return False


def izinlisiz(deger: str) -> str:
    d = deger
    for p in IZINLI:
        d = p.sub("", d)
    return d


def izinsiz_keyboard(deger: str) -> bool:
    return bool(KEYBOARD.search(izinlisiz(deger)))


def yorumsuz(satir: str) -> str:
    dizede = False
    i = 0
    while i < len(satir):
        c = satir[i]
        if c == "\\" and dizede:
            i += 2
            continue
        if c == '"':
            dizede = not dizede
        elif not dizede and satir.startswith("//", i):
            return satir[:i]
        i += 1
    return satir


def degerleri_denetle(dosya, satirlar, bulgu, yasa):
    sayi = 0
    for n, anahtar, deger in satirlar:
        sayi += len(KLAVYE.findall(deger))
        ist = istisna_mi(dosya, anahtar, deger)
        if not ist and izinsiz_keyboard(deger):
            bulgu.append(f"{yasa} {dosya.relative_to(KOK)}:{n} {anahtar} → «{deger[:90]}»")
        ek = EK.search(izinlisiz(deger))
        if not ist and ek:
            bulgu.append(f"K2 {dosya.relative_to(KOK)}:{n} {anahtar} → İngilizce kelimeye ek «{ek.group(0)}»")
        if BUYUK_ORTA.search(deger) or GIY.search(deger):
            bulgu.append(f"K3 {dosya.relative_to(KOK)}:{n} {anahtar} → «{deger[:90]}» (eşya küçük 'klavye', fiil 'kuşan')")
    return sayi


def main() -> int:
    bulgu: list[str] = []
    klavye = 0

    tablolar = sorted(TR_LPROJ.glob("*.strings")) + sorted(TR_LPROJ.glob("*.stringsdict"))
    tr_tablo: dict[str, dict[str, str]] = {}
    for t in tablolar:
        satirlar = strings_tablosu(t) if t.suffix == ".strings" else stringsdict_degerleri(t)
        if t.suffix == ".strings":
            tr_tablo[t.name] = {**cogul_metinleri(t), **{a: v for _, a, v in satirlar}}
        klavye += degerleri_denetle(t, satirlar, bulgu, "K1")

    paketler = sorted(PAKET.rglob("*.tr.strings")) + sorted(PAKET.rglob("*.tr.strings.pending"))
    for p in paketler:
        degerleri_denetle(p, strings_tablosu(p), bulgu, "K1")

    bilgiler = sorted(BILGI_TR.glob("*.json"))
    satoshi = 0
    for b in bilgiler:
        veri = json.loads(b.read_text(encoding="utf-8"))
        satirlar = []
        for yol, deger in json_metinleri(veri.get("sayfalar", veri)):
            satirlar.append((0, yol, deger))
        klavye += degerleri_denetle(b, satirlar, bulgu, "K1")

    for t in tablolar:
        satoshi += len(IZINLI[0].findall(t.read_text(encoding="utf-8")))

    swiftler = sorted(UYG.rglob("*.swift"))
    for s in swiftler:
        blok_yorum = False
        for n, satir in enumerate(s.read_text(encoding="utf-8").splitlines(), 1):
            duz = satir.strip()
            if blok_yorum:
                if "*/" in duz:
                    blok_yorum = False
                continue
            if duz.startswith("/*") and "*/" not in duz:
                blok_yorum = True
                continue
            if duz.startswith("//") or duz.startswith("*"):
                continue
            for d in DIZE.findall(yorumsuz(satir)):
                if TR_HARF.search(d) and izinsiz_keyboard(d):
                    bulgu.append(f"K4 {s.relative_to(KOK)}:{n} → {d[:90]}")
                if TR_HARF.search(d) and (BUYUK_ORTA.search(d) or GIY.search(d)):
                    bulgu.append(f"K3 {s.relative_to(KOK)}:{n} → {d[:90]} (eşya küçük 'klavye', fiil 'kuşan')")

    # K5 aynı rol aynı söz
    loc = tr_tablo.get("Localizable.strings", {})
    if loc.get("trade.keyboard.equip") != loc.get("trade.keyboard.equip.cta"):
        bulgu.append(f"K5 trade.keyboard.equip «{loc.get('trade.keyboard.equip')}» ≠ equip.cta «{loc.get('trade.keyboard.equip.cta')}» (aynı eylem iki söz)")
    for a in ("market.leverage.keyboard", "market.leverage.noKeyboard"):
        if not KLAVYE.search(loc.get(a, "")):
            bulgu.append(f"K5 {a} TR «{loc.get(a)}» klavye ailesinde değil")
    lss = LSS.read_text(encoding="utf-8") if LSS.exists() else ""
    if not re.search(r'AppLocale\.(?:t|plural)\("trial\.feel\.body\.genel"', lss):
        bulgu.append("K5 LongShortSheet: kademe adı boşken trial.feel.body.genel kullanılmıyor (yedek 'en üst tier Keyboard' olur)")
    if re.search(r'tierLabel\s*\?\?\s*AppLocale\.t\("trial\.feel\.topTier"\)', lss):
        bulgu.append("K5 LongShortSheet: trial.feel.body'ye kademe yerine 'trial.feel.topTier' yediriliyor (özel ad şablonu sıradan eşyaya düşer)")

    # K6 EN değişmez
    en: dict[str, str] = {}
    for t in sorted(EN_LPROJ.glob("*.strings")):
        for _, a, v in strings_tablosu(t):
            en.setdefault(a, v)
        for a, v in cogul_metinleri(t).items():
            en.setdefault(a, v)
    for a in DEGISEN:
        if not KEYBOARD.search(en.get(a, "")):
            bulgu.append(f"K6 EN {a} «{en.get(a)}» Keyboard taşımıyor (EN değişmez)")

    # K7 onaysız defter + beklenen TR
    defter = set()
    if DEFTER.exists():
        for s in DEFTER.read_text(encoding="utf-8").splitlines():
            s = s.split("#", 1)[0].strip()
            if s:
                defter.add(s)
    for a, (dosya, beklenen) in DEGISEN.items():
        gercek = tr_tablo.get(dosya, {}).get(a)
        if gercek != beklenen:
            bulgu.append(f"K7 {dosya} {a} TR «{gercek}» ≠ «{beklenen}»")
        if a in DUZELT_212 and a not in defter:
            bulgu.append(f"K7 {a} onaysız defterde yok (KARAR 81: yazan onaylamaz)")
        if a not in DUZELT_212 and a in defter:
            bulgu.append(f"K7 {a} onaylı (TR onay 4 §C) ama onaysız defterde kalmış")
    for a in defter - set(DEGISEN):
        bulgu.append(f"K7 defterde beklenmeyen satır {a}")

    # K8 istisna canlı
    for d, a, v, gerekce in ISTISNA:
        yol = KOK / d
        icerik = yol.read_text(encoding="utf-8") if yol.exists() else ""
        if json.dumps(v, ensure_ascii=False)[1:-1] not in icerik and v not in icerik:
            bulgu.append(f"K8 istisna çürümüş: {d} {a} «{v}» ({gerekce}) dosyada birebir yok")

    vakum = [
        ("tr.lproj tablo", len(tablolar), 20),
        ("Swift", len(swiftler), 500),
        ("ⓘ TR json", len(bilgiler), 30),
        ("klavye", klavye, 25),
        ("Satoshi's Keyboard", satoshi, 5),
    ]
    for ad, sayi, alt in vakum:
        if sayi < alt:
            bulgu.append(f"K9 VAKUM: {ad} {sayi} < {alt}")

    ozet = " · ".join(f"{ad} {sayi}" for ad, sayi, _ in vakum)
    if bulgu:
        print(f"🔴 tr_klavye_esya_guard: TR eşya 'Keyboard' {len(bulgu)} yer (KARAR 57 d: eşya TR klavye) [{ozet}]")
        for b in bulgu:
            print("   " + b)
        return 1
    print(f"✅ tr_klavye_esya_guard: TR eşya klavye; değişen {len(DEGISEN)} satır (onaylı {len(DEGISEN) - len(DUZELT_212)} · onaysız defterde {len(DUZELT_212)}), istisna {len(ISTISNA)} canlı [{ozet}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())

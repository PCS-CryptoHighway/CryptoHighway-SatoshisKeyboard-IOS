#!/usr/bin/env python3
"""
TR SÖZLÜK NÖBETİ (Blok 155) — reforge tek söz · slot = yuva · market kapat
düğmeleri TR (DERSLER KARAR 57 f · 57 K1 · KARAR 81; iOS Blok 155
`sk-ios-sozluk-155`)

═══ NEDEN ═════════════════════════════════════════════════════════════════
Blok 150'nin hükme girmeyen üç bulgusu:
 (ii) forge ekranının TR başlığı "Eşya Rafinasyonu", gövdesi "rafine
      seviyeleri". KARAR 57 (f): ekranın adı QUANTUM REFORGE; "Eşya
      Rafinasyonu → Eşya Reforge", "dövme/ocak → reforge", "Quantum-Reforge →
      Quantum Reforge", yer adı "the forge → the Quantum Reforge". Aynı rolde
      TR'de dört söz yaşıyordu: rafine · döv- · ocak · işle-.
(iii) `market.err.keyboardBody` "Crypto slotuna" ↔ öteki üç satır "Crypto
      yuvasına" (aynı yer iki söz). Sözlük (`tr-taslak/SOZLUK.md` › Terimler:
      "slot → yuva") ve KARAR 57 K1: bir EN rol, her TR yüzeyde tek kelime.
      TR'de "slot" ~30 değerde, "yuva" ~15 değerde (vitrin bile iki söz:
      "3 Slotluk Vitrin" ↔ "%d / %d YUVA").
 (iv) TR market ekranında "Close Short · Close Long · Close All" EN: kod
      `closeButton(text: "Close\\nShort")` sabit dize geçiyordu; tablodaki
      eski TR satırları ("Close\\n Bear" …) başka anahtardaydı → TR hiç basılmadı.
      Sözlük: LONG · SHORT İngilizce kalır (`SOZLUK.md:15`, KARAR 23 b; iOS
      `pro.zone.short/long`); "kapat" fiil (`pro.zone.realize` KAPAT);
      tümünü kapatma TR'de "Tümünü Kapat" (`wallet.realizeAll.confirm`,
      `etiket.realizeAllConfirm`). İngilizce kelimeye ek takılmaz (KARAR 57 d).

═══ YASALAR ═══════════════════════════════════════════════════════════════
  R1 TR REFORGE — `tr.lproj/*.strings{,dict}` + `ContentPacks/**/*.tr.strings
     {,.pending}` + Swift TR dizesi DEĞERİNDE rafin- · döv- (dövüş hariç) ·
     ocak/ocağ · çıplak "forge" (reforge değil) · "Quantum-Reforge" → 🔴;
     yalnız İSTİSNA tablosu (metafor: tetsu "dövüldü", yapım hâli "DÖVÜLÜYOR",
     kayıt "DÖVÜLÜYOR", lore silah) kalır.
  R2 TR FORGE ANAHTARI — `forge.*` ve eski forge anahtarlarının TR'sinde
     "işle-" (işlen/işley/işler/işled) → 🔴 (işlem = trade, kapsam dışı).
  R3 EN AD — EN tablolarında çıplak forge/forged/forging/unforged ·
     "Quantum-Reforge" · refined/refinable → 🔴; yalnız İSTİSNA_EN (yapım ve
     kayıt fiili · anahtar = metin eski satırı). Swift EN yedek sözlükleri (`KanitMetin`,
     `SKM4Metin`, `SKUyanisMetin`) DEGISEN_EN değerini birebir taşır;
     `InventoryPageItem` künyesi ve forge toast başlığı eski sözü taşımaz.
  S1 YUVA — TR değerinde (tablo + paket + Swift TR dizesi) "slot" → 🔴; yalnız
     ISTISNA_SLOT (Server aynası Sefer · BareChain: iOS bayt bayt taşır) kalır.
     X36 (orkestra 2026-11-07): içerik paketlerinin JSON TR alanları da taranır (`ContentPacks/**/*.json`,
     anahtarı `_TR` ile biten ya da `TR` dizisindeki değer; `"anahtar" = "değer";` biçimli satırda yalnız değer).
     `.strings` paketi «yuva» derken JSON ikizi «slot» kalmıştı (anteroom: 10 satır).
  K1 KAPAT — `Market.swift` kapat düğmeleri `AppLocale.t("market.close.*")`
     ile; "Close\\n…" sabiti yok. EN `market.close.*` "Close\\nShort/Long/All";
     TR "Short\\nKapat" · "Long\\nKapat" · "Tümünü\\nKapat" (EN sözcüğe ek yok).
  D1 BEKLENEN + DEFTER — DEGISEN_TR'nin her satırı beklenen değerde; Blok 212'de
     ONAY'landı (TR onay 3 §C · 4 §C) → hiçbir `*_onaysiz_tr.txt` defterinde kalmaz. DEGISEN_EN
     beklenen değerde.
  I1 İSTİSNA CANLI — her istisna değeri dosyasında birebir (bayatlarsa 🔴).
  V1 VAKUM — tr.lproj tablo ≥ 20 · Swift ≥ 500 · TR "reforge" ≥ 40 · TR
     "yuva" ≥ 40 · paket TR ≥ 10.
Hukuki metin (Gizlilik/Kullanım/Disclaimer Swift'i) Reader'ındır, taranmaz.
"""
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
DEFTERLER = sorted((KOK / "tools" / "i18n").glob("*_onaysiz_tr.txt"))
MARKET = UYG / "View" / "Main" / "Market" / "PiyasaKapatTuslari.swift"   # X403: kapat tuşları kendi tipinde (Onay 294 3.b)
ENVANTER_SATIRI = UYG / "Components" / "Inventory" / "InventoryPageItem.swift"
RAFINE_VM = UYG / "ViewModel" / "RefinementViewModel.swift"
YEDEKLER = [
    UYG / "Components" / "Kanit" / "KanitMetin.swift",
    UYG / "SK" / "Bilesen" / "SKM4Metin.swift",
    UYG / "SK" / "Uyanis" / "SKUyanisMetin.swift",
]
HUKUK = {"PrivacyPolicySheet.swift", "TermsOfUseSheet.swift", "DisclaimerViewModel.swift"}

STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
DIZE = re.compile(r'"(?:[^"\\]|\\.)*"')
TR_HARF = re.compile(r"[çğıöşüÇĞİÖŞÜ]")
# "rafin" büyük/küçük harf duyarsız koşulmaz: Python ı ↔ i eşler, "tarafın" düşerdi.
REFORGE_TR = re.compile(
    r"\b[Rr]afin|\bRAFİN|[Dd]öv(?!üş)|DÖV(?!ÜŞ)|\b[Oo]ca[kğ]\b|\b[Oo]cağ|\bOCA[KĞ]|\b[Ff]orge\b|\bFORGE\b|Quantum-Reforge")
ISLE = re.compile(r"(?:i|İ)ş(?:le[nyrd])|İŞLE[NYRD]")
REFORGE_EN = re.compile(r"\b(?:un)?forg(?:e|ed|ing)\b|\bforge's\b|Quantum-Reforge|\brefin(?:ed|able)\b",
                        re.IGNORECASE)
SLOT = re.compile(r"slot", re.IGNORECASE)
REFORGE = re.compile(r"reforge", re.IGNORECASE)
YUVA = re.compile(r"yuva|YUVA")

# Metafor ve ayrı rol: Quantum Reforge eylemi değil. (dosya [KOK'a göre], anahtar, değer, gerekçe)
ISTISNA_TR: list[tuple[str, str, str, str]] = [
    ("CryptoHighway/Localization/tr.lproj/Localizable.strings", "games.hub.inForging", "DÖVÜLÜYOR",
     "yapım hâli (EN IN FORGING): modül yapılıyor, reforge eylemi değil"),
    ("CryptoHighway/Localization/tr.lproj/Localizable.strings", "auth.loading.forgingRecord", "KAYDIN DÖVÜLÜYOR",
     "kayıt kuruluyor (EN FORGING YOUR RECORD); reforge değil"),
    ("CryptoHighway/Localization/tr.lproj/Localizable.strings", "pass.ledger.tetsu", "%@ · her mil dövüldü, verilmedi",
     "Tetsu (demir) doktrini metaforu: mil emekle kazanıldı"),
    ("CryptoHighway/Localization/tr.lproj/Localizable.strings", "pass.cer.tetsu",
     "Kademe %d. Dövüldü, verilmedi. Yolda yeni ödüller bekliyor.", "Tetsu doktrini metaforu"),  # Blok 427: KARAR 123 S1 (onay 94)
    ("CryptoHighway/Localization/tr.lproj/Localizable.strings", "REFORGE YOUR KEY", "ANAHTARINI DÖV",
     "şifre yenileme: 'anahtar dövmek' = yeni şifre; Quantum Reforge değil"),
    ("CryptoHighway/Localization/tr.lproj/Localizable.strings", "settings.password.tips.title", "YENİ ANAHTAR DÖV",
     "şifre ipuçları başlığı (aynı metafor)"),
    ("CryptoHighway/Localization/tr.lproj/Localizable.strings", "auth.reset.tips.title", "YENİDEN DÖV",
     "şifre sıfırlama ipuçları başlığı (aynı metafor)"),
    ("CryptoHighway/Localization/tr.lproj/Localizable.strings", "item.desc.fallbackWeapon",
     "Kadim Terminal'de dövülmüş efsanevi bir silah.", "lore: eşya geçmişi, Quantum Reforge eylemi değil"),
]
ISTISNA_EN: list[tuple[str, str, str, str]] = [
    ("CryptoHighway/Localization/en.lproj/Localizable.strings", "No refinable items yet", "No refinable items yet",
     "anahtar = metin (eski CH): değer anahtardan ayrılırsa ıskada ekrana anahtar basılır (doktrin_sesi D7); kod çağırmıyor"),
    ("CryptoHighway/Localization/en.lproj/Localizable.strings", "games.hub.inForging", "IN FORGING",
     "yapım hâli; reforge eylemi değil"),
    ("CryptoHighway/Localization/en.lproj/Localizable.strings", "auth.loading.forgingRecord", "FORGING YOUR RECORD",
     "kayıt kuruluyor; reforge değil"),
]

# Server'ın aynası olan TR satırları: iOS tek başına değiştiremez (contentpacks_server_tr_ayna ·
# sefer_icerik Y3 bayt bayt ister). Server TR "yuva" olunca iner; o gün istisna bayatlar (I1 🔴).
ISTISNA_SLOT: list[tuple[str, str, str, str]] = [
    # Blok 178 (Server 166 Sefer · Çıplak Zincir · Av Defteri TR "yuva"): sekiz istisna kapandı, liste boş.
]

L = "Localizable.strings"
# Blok 155'in değiştirdiği TR satırları: (dosya adı, anahtar) → beklenen TR. Paket .pending
# satırları kendi dosya adıyla.
DEGISEN_TR: dict[tuple[str, str], str] = {
    # (ii) reforge tek söz
    (L, "forge.hero.title"): "Eşya Reforge",
    (L, "forge.hero.desc"): "Eşya feda ederek teçhizatını Ancient ve Primal kademelerine doğru yükselt. Yüksek Reforge seviyeleri Master pasiflerini güçlendirir.",  # harf: onay 252 (X60-550 d, KARAR 121 c)
    (L, "Item upgrade & reforge"): "Eşya yükseltme ve Reforge",  # harf: onay 257 (X73, KARAR 121 c)
    (L, "lfa.tut.nav.forge.sub"): "Eşya yükseltme ve Reforge",  # harf: onay 257 (X73, KARAR 121 c)
    (L, "currency.gold.desc"): "Satın alınır ya da kazanılır. Reforge'da, paketlerde ve pazarda harcanır.",
    (L, "item.unforged"): "REFORGE EDİLMEMİŞ",
    (L, "item.band.forged"): "REFORGE EDİLDİ",
    (L, "forge.fullPath.primalLaw"): "PRIMAL SATIN ALINAMAZ. YALNIZCA REFORGE EDİLİR.",
    (L, "guide.gold.i2"): "Reforge bedeli + oyuncu pazarının para birimi",
    (L, "subs.premium.desc"): "Tam taban set, reforge edilmiş ve teslim. Teslim etmediği şey streak — o hâlâ direksiyonda 14 gün.",
    (L, "ach.forge_first.desc"): "Herhangi bir eşyayı ilk kez reforge et.",
    (L, "forge.err.sacSameStack"): "Reforge ettiğin yığının kendisini feda edemezsin.",
    (L, "forge.err.copyScope"): "Copy Scroll yalnızca Standard Reforge'da çalışır (+0 ile +9 arası).",  # harf: onay 254 (X68, KARAR 121 c)
    (L, "forge.err.quantity"): "Reforge için eşya adedi yetersiz.",
    (L, "forge.err.notRefinable"): "Bu eşya reforge edilemez.",
    (L, "menu.row.quantumReforge"): "Quantum Reforge",
    (L, "forge.primal.max.body"): "Merdiven burada bitiyor. Bu eşya daha fazla reforge edilemez.",
    (L, "forge.empty.title"): "Reforge Edilecek Bir Eşya Seç",
    (L, "forge.empty.body"): "Eşyalarını reforge ederek üst kademeleri aç",
    (L, "forge.empty.items.title"): "Henüz reforge edilebilir eşyan yok",
    (L, "forge.empty.items.reason"): "Yalnız Master eşyalar reforge edilir: APS, Omegatsu, Fire, Attack, Reforge, Ultimate, Klavye.",
    (L, "forge.sheet.selectItem"): "Reforge Edilecek Eşyayı Seç",
    ("Kanit.strings", "kanit.shelf.forge"): "REFORGE İZİ",
    ("Kanit.strings", "kanit.gate.forge"): "QUANTUM REFORGE'U AÇ",
    ("Kanit.strings", "kanit.a11y.gate.forge"): "Quantum Reforge'u açar",
    ("SKLfk.strings", "lfk.forge.closed"): "+ ve Reforge, Quantum Reforge'un doğrulanabilir zarıyla açılır",  # harf: onay 254 (X68, KARAR 121 c)
    ("SKUyanis.strings", "uyanis.kimlik.ai"): "Paragon vuruş için ödünçtü. Kalıcı olsun istiyorsan kendininkini reforge et.",
    # (iii) slot → yuva
    (L, "market.err.keyboardBody"): "İşlem açmak için Crypto yuvasına bir klavye kuşanmalısın.",
    (L, "fight.bout.trainingYield"): "ANTRENMAN VERİMİ — YUVALAR KAPANDI, İLERLEME İŞLENDİ",
    (L, "fight.gate.rewardSlots"): "BUGÜNÜN ÖDÜL YUVALARI",
    (L, "equip.slots.title"): "TEÇHİZAT YUVALARI",
    (L, "showcase.threeSlot"): "3 Yuvalı Vitrin",
    (L, "lfa.tut.nav.equip.sub"): "Rozet yuvaları ve teçhizat",  # Blok 395: KARAR 120 b (onay 88)
    (L, "identity.loadout.footer.unsworn"): "BEŞ YUVA · HİÇBİRİ ALINMADI",
    (L, "purchase.grant.fillsOne"): "KOLEKSİYONUNDA 1 YENİ YUVA DOLDURUR",
    (L, "purchase.grant.fillsMany"): "KOLEKSİYONUNDA %d YENİ YUVA DOLDURUR",
    (L, "fight.dojo.slotsSettled"): "Bugünün yuvaları kapandı. Antrenman sürer — ilerleme ve rekorlar yine sayılır.",
    (L, "fight.dojo.slotRule"): "1-3. yuvalar tam öder, 4-6 yarım, sonrası saf antrenman. Yenilgi asla yuva yakmaz.",
    (L, "fight.bout.slotYield"): "YUVA %d · %%%d VERİM",
    (L, "fight.bout.answered"): "%2$d vuruşun %1$d'ine karşılık verdin. Kapı açık kalır — hiçbir yuva yanmadı.",
    (L, "equip.toSlot"): "Yuva %d'e Kuşan",
    (L, "showcase.nSlot"): "%d Yuvalı Vitrin",
    (L, "showcase.slot.buy.title"): "BİR YUVA EKLE",
    (L, "equip.slotSwap.title"): "Tüm yuvalar kuşanılı — değiştirilecek birini seç",
    (L, "equip.slotSwap.row"): "Yuva %1$@ — %2$@",
    (L, "equip.current.label"): "YUVADA",
    (L, "item.band.consumed"): "REFORGE'DA HARCANIR — YUVA TAŞIMAZ",
    (L, "item.band.equippedDojo"): "KUŞANILI · DŌJŌ YUVASI %d",
    (L, "item.band.equippedMarket"): "KUŞANILI · MARKET YUVASI %d",
    ("Hunt.strings", "hunt.a11y.unmark"): "Hedefi bırak. Yuvayı boşaltır; yeni hedef günün ilk zincirini ister.",
    ("Hunt.strings", "hunt.rule.noSale"): "Burada satılık bir şey yok — ne hedef, ne yuva, ne eğim.",
    ("TheHunt.tr.strings.pending", "hunt.a11y.unmark"): "Hedefi bırak. Yuvayı boşaltır; yeni hedef günün ilk zincirini ister.",
    ("TheHunt.tr.strings.pending", "hunt.rule.noSale"): "Burada satılık bir şey yok — ne hedef, ne yuva, ne eğim.",
    ("Anteroom.tr.strings.pending", "anteroom.op.line.TIMED_FRENZY"): "Doksan zincir, en zengin kese. Burada yarım bıraktığın bir yuva affedilmez.",
    ("Anteroom.tr.strings.pending", "anteroom.cut.oneSlot.title"): "BİR YUVA BOŞ",
    ("Anteroom.tr.strings.pending", "anteroom.cut.oneSlot.body"): "Üç yuvadan biri boşken gir.",
    ("Anteroom.tr.strings.pending", "anteroom.cut.allSlots.title"): "TÜM YUVALAR BOŞ",
    # (iv) market kapat düğmeleri
    (L, "market.close.short"): "Short\\nKapat",
    (L, "market.close.long"): "Long\\nKapat",
    (L, "market.close.all"): "Tümünü\\nKapat",
}
DEGISEN_EN: dict[tuple[str, str], str] = {
    (L, "market.close.short"): "Close\\nShort",
    (L, "market.close.long"): "Close\\nLong",
    (L, "market.close.all"): "Close\\nAll",
    (L, "menu.row.quantumReforge"): "Quantum Reforge",
    (L, "item.unforged"): "NOT REFORGED",
    (L, "forge.empty.items.title"): "No reforgeable items yet",
    (L, "guide.gold.i2"): "Used for reforge cost + player marketplace currency",
    ("Kanit.strings", "kanit.shelf.forge"): "REFORGE MARK",
    ("Kanit.strings", "kanit.gate.forge"): "OPEN QUANTUM REFORGE",
    ("Kanit.strings", "kanit.a11y.gate.forge"): "Opens Quantum Reforge",
    ("SKLfk.strings", "lfk.forge.closed"): "+ and reforge open with Quantum Reforge's verifiable dice",
    ("SKUyanis.strings", "uyanis.kimlik.ai"): "The Paragon was on loan for the strike. Reforge your own to keep it.",
}
# iOS Blok 489 (DERSLER KARAR 78 c; orkestra ffeacdcc): «oyuncu pazarı» / "player marketplace" → pazar /
# Marketplace. Çapa yeni bayta taşınır; yeni TR bayt `pazar489_onaysiz_tr.txt` defterinde (tr_pazar_yatirilan_guard
# P6) onay 142'yi bekler. «reforge» sözü (KARAR 57 f) aynen.
DEGISEN_TR[(L, "guide.gold.i2")] = "Reforge bedeli + pazarın para birimi"
DEGISEN_EN[(L, "guide.gold.i2")] = "Used for reforge cost + Marketplace currency"
# Swift yedek sözlüğünde aynı anahtarın EN'i (dosya → anahtarlar)
YEDEK_ANAHTAR = {
    "KanitMetin.swift": ["kanit.shelf.forge", "kanit.gate.forge", "kanit.a11y.gate.forge"],
    "SKM4Metin.swift": ["lfk.forge.closed"],
    "SKUyanisMetin.swift": ["uyanis.kimlik.ai"],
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


def json_tr_degerleri(yol: pathlib.Path):
    """(alan yolu, TR değer) — anahtarı `_TR` ile biten ya da `TR` altındaki dizgeler; strings satırında yalnız değer."""
    import json

    def gez(o, iz, tr):
        if isinstance(o, dict):
            for k, v in o.items():
                yield from gez(v, f"{iz}.{k}" if iz else k, tr or k.endswith("_TR") or k == "TR")
        elif isinstance(o, list):
            for i, v in enumerate(o):
                yield from gez(v, f"{iz}[{i}]", tr)
        elif isinstance(o, str) and tr:
            m = STRINGS_SATIR.match(o)
            yield iz, (m.group(2) if m else o)

    yield from gez(json.loads(yol.read_text(encoding="utf-8")), "", False)


def istisna_mi(tablo, dosya: pathlib.Path, anahtar: str, deger: str) -> bool:
    rel = str(dosya.relative_to(KOK))
    return any(d == rel and a == anahtar and v == deger for d, a, v, _ in tablo)


def swift_dizeleri(s: pathlib.Path):
    blok = False
    for n, satir in enumerate(s.read_text(encoding="utf-8").splitlines(), 1):
        duz = satir.strip()
        if blok:
            if "*/" in duz:
                blok = False
            continue
        if duz.startswith("/*") and "*/" not in duz:
            blok = True
            continue
        if duz.startswith("//") or duz.startswith("*"):
            continue
        kod = satir
        i = kod.find("//")
        while i != -1:
            if kod[:i].count('"') % 2 == 0:
                kod = kod[:i]
                break
            i = kod.find("//", i + 2)
        for d in DIZE.findall(kod):
            yield n, d


def main() -> int:
    bulgu: list[str] = []
    reforge = yuva = 0

    tablolar = sorted(TR_LPROJ.glob("*.strings")) + sorted(TR_LPROJ.glob("*.stringsdict"))
    paketler = sorted(PAKET.rglob("*.tr.strings")) + sorted(PAKET.rglob("*.tr.strings.pending"))
    tr_deger: dict[tuple[str, str], str] = {}
    for t in tablolar + paketler:
        satirlar = stringsdict_degerleri(t) if t.suffix == ".stringsdict" else strings_tablosu(t)
        for n, a, v in satirlar:
            if t.suffix != ".stringsdict":
                tr_deger.setdefault((t.name, a), v)
            reforge += len(REFORGE.findall(v))
            yuva += len(YUVA.findall(v))
            yer = f"{t.relative_to(KOK)}:{n} {a}"
            m = REFORGE_TR.search(v)
            if m and not istisna_mi(ISTISNA_TR, t, a, v):
                bulgu.append(f"R1 {yer} → «{m.group(0)}» «{v[:80]}» (KARAR 57 f: reforge)")
            if (a.startswith("forge.") or a == "No refinable items yet") and ISLE.search(v):
                bulgu.append(f"R2 {yer} → «{v[:80]}» (forge rolünde 'işle-'; KARAR 57 f: reforge)")
            if SLOT.search(v) and not istisna_mi(ISTISNA_SLOT, t, a, v):
                bulgu.append(f"S1 {yer} → «{v[:80]}» (slot → yuva; SOZLUK + KARAR 57 K1)")

    # Blok 156: `.strings`ten `.stringsdict`e taşınan çoğul girişler aynı
    # tablonun satırıdır (jeton `other` ile açılır; R1/S1 yukarıda ham okudu).
    for t in sorted(TR_LPROJ.glob("*.strings")):
        for a, v in cogul_metinleri(t).items():
            tr_deger.setdefault((t.name, a), v)

    swiftler = sorted(UYG.rglob("*.swift"))
    for s in swiftler:
        if s.name in HUKUK:
            continue
        for n, d in swift_dizeleri(s):
            if not TR_HARF.search(d):
                continue
            if REFORGE_TR.search(d):
                bulgu.append(f"R1 {s.relative_to(KOK)}:{n} Swift TR → {d[:90]}")
            if SLOT.search(d):
                bulgu.append(f"S1 {s.relative_to(KOK)}:{n} Swift TR → {d[:90]} (slot → yuva)")

    # R3 EN
    en_deger: dict[tuple[str, str], str] = {}
    for t in sorted(EN_LPROJ.glob("*.strings")):
        for n, a, v in strings_tablosu(t):
            en_deger.setdefault((t.name, a), v)
            m = REFORGE_EN.search(v)
            if m and not istisna_mi(ISTISNA_EN, t, a, v):
                bulgu.append(f"R3 {t.relative_to(KOK)}:{n} {a} → «{m.group(0)}» «{v[:80]}» (KARAR 57 f)")
    for dosya, anahtarlar in YEDEK_ANAHTAR.items():
        yol = next((y for y in YEDEKLER if y.name == dosya), None)
        icerik = yol.read_text(encoding="utf-8") if yol and yol.exists() else ""
        for a in anahtarlar:
            tablo = next(t for (t, k) in DEGISEN_EN if k == a)
            beklenen = DEGISEN_EN[(tablo, a)]
            if f'"{a}": "{beklenen}"' not in icerik:
                bulgu.append(f"R3 {dosya} yedek {a} EN ≠ «{beklenen}» (tablo ile yedek ayrıştı)")
    envanter = ENVANTER_SATIRI.read_text(encoding="utf-8") if ENVANTER_SATIRI.exists() else ""
    for eski in ('"REFINED %dx IN THE FORGE"', '"UNFORGED · BASE"'):
        if eski in envanter:
            bulgu.append(f"R3 InventoryPageItem künyesi eski söz {eski} (KARAR 57 f)")
    vm = RAFINE_VM.read_text(encoding="utf-8") if RAFINE_VM.exists() else ""
    if '"Forge Unavailable"' in vm:
        bulgu.append('R3 RefinementViewModel toast başlığı "Forge Unavailable" (ekran adı Quantum Reforge)')

    # K1 market kapat düğmeleri
    market = MARKET.read_text(encoding="utf-8") if MARKET.exists() else ""
    if re.search(r'closeButton\([^)]*text:\s*"Close', market):
        bulgu.append("K1 Piyasa kapat düğmesi sabit EN dize taşıyor (TR'de 'Close Short' basılır)")
    for a in ("market.close.short", "market.close.long", "market.close.all"):
        if f'AppLocale.t("{a}")' not in market:
            bulgu.append(f"K1 Piyasa kapat düğmeleri {a} kullanılmıyor")
    for a in ("market.close.short", "market.close.long"):
        if re.search(r"(?:Long|Short)[’']", tr_deger.get((L, a), "")):
            bulgu.append(f"K1 TR {a} İngilizce kelimeye ek (KARAR 57 d)")

    # D1 beklenen + defter
    defter: set[str] = set()
    for d in DEFTERLER:
        for s in d.read_text(encoding="utf-8").splitlines():
            s = s.split("#", 1)[0].strip()
            if s:
                defter.add(s)
    for (dosya, a), beklenen in DEGISEN_TR.items():
        gercek = tr_deger.get((dosya, a))
        if gercek != beklenen:
            bulgu.append(f"D1 TR {dosya} {a} «{gercek}» ≠ «{beklenen}»")
        # Blok 212: hepsi ONAY (DENETIM-TR-ONAY-3 §C · TR-ONAY-4 §C) → defterlerden çıktı; değer yukarıda sabit.
        if a in defter:
            bulgu.append(f"D1 {a} onaylı (TR onay 3 §C / 4 §C) ama bir onaysız defterde kalmış")
    for (dosya, a), beklenen in DEGISEN_EN.items():
        gercek = en_deger.get((dosya, a))
        if gercek != beklenen:
            bulgu.append(f"D1 EN {dosya} {a} «{gercek}» ≠ «{beklenen}»")

    # I1 istisna canlı
    for d, a, v, gerekce in ISTISNA_TR + ISTISNA_EN + ISTISNA_SLOT:
        yol = KOK / d
        satirlar = strings_tablosu(yol) if yol.exists() else []
        if not any(k == a and x == v for _, k, x in satirlar):
            bulgu.append(f"I1 istisna bayat: {d} {a} «{v}» ({gerekce})")

    # X36: içerik paketi JSON TR alanları (anteroom JSON'u «slot» taşıyordu, `.strings` ikizi «yuva»).
    json_tr = 0
    for j in sorted(PAKET.rglob("*.json")):
        for yol_, v in json_tr_degerleri(j):
            json_tr += 1
            yuva += len(YUVA.findall(v))
            if SLOT.search(v) and not istisna_mi(ISTISNA_SLOT, j, yol_, v):
                bulgu.append(f"S1 {j.relative_to(KOK)} {yol_} → «{v[:80]}» (slot → yuva; SOZLUK + KARAR 57 K1)")

    vakum = [
        ("tr.lproj tablo", len(tablolar), 20),
        ("paket TR", len(paketler), 10),
        ("paket JSON TR alanı", json_tr, 250),
        ("Swift", len(swiftler), 500),
        ("TR reforge", reforge, 40),
        ("TR yuva", yuva, 40),
    ]
    for ad, sayi, alt in vakum:
        if sayi < alt:
            bulgu.append(f"V1 VAKUM: {ad} {sayi} < {alt}")

    ozet = " · ".join(f"{ad} {sayi}" for ad, sayi, _ in vakum)
    if bulgu:
        print(f"🔴 tr_sozluk_155_guard: {len(bulgu)} yer (KARAR 57 f reforge · slot=yuva · market kapat TR) [{ozet}]")
        for b in bulgu:
            print("   " + b)
        return 1
    print(f"✅ tr_sozluk_155_guard: reforge tek söz · yuva · kapat TR; TR {len(DEGISEN_TR)} + EN {len(DEGISEN_EN)} satır, "
          f"istisna {len(ISTISNA_TR) + len(ISTISNA_EN) + len(ISTISNA_SLOT)} canlı [{ozet}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())

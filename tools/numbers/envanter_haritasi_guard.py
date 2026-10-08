#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
ENVANTER HARİTASI NÖBETİ — on bir yasa + vakum (F21.6 · 2026-09-10)

═══ NEYİ KORUR ══════════════════════════════════════════════════════════════
Envanter haritası: sahip OLUNMAYAN her kart, o eşyanın GERÇEK kanallarını
listeler ve dokununca oyuncuyu oraya götürür. Liste ELLE YAZILMAZ — sunucu
`kanal-haritasi.ts` içinde canlı config'lerden TÜRETİR, telefon YANKILAR.
Böyle bir yüzeyin ölme şekilleri bellidir ve bu nöbet her birini adıyla
kapatır:

  Y1  HARITA-CAPA CANLI       — `Model/EnvanterHaritasi.swift` başlığındaki
                                 `HARITA-CAPA: <yol> :: <sembol>` iddiaları
                                 sunucu diskinde AÇILIR, sembol YORUMSUZ
                                 gövdede aranır. Çürük çapa = kırmızı.
  Y2  KANAL METNİ SUNUCUNUN   — kart dosyasında hiçbir kanal ADI literal
                                 olarak yazılı değildir (adlar SUNUCUDAN
                                 okunur ve nöbet o adları sunucudan alır);
                                 kart `ad/adTr` · `satir/satirTr` · `HaritaDil`
                                 · `bosDurumMetni` okur. Kanalsız kart yok.
  Y3  İKİ BİRLİK AYNADA       — `HaritaKanalId` ≡ TS `KanalId` · `HaritaYuzeyi`
                                 ≡ `VarisYuzeyi` · `HaritaRenkRolu` ≡ `RenkRolu`
                                 · `HaritaBosDurum` ≡ `BosDurum`; Swift kart
                                 alanları ⊆ TS `HaritaKarti` (+ controller'ın
                                 eklediği `bosDurumMetni`); Swift kanal
                                 alanları ⊆ TS `KanalSatiri`.
  Y4  ORAN / ACİLİYET YOK     — `Harita.strings` (EN+TR) ve kart dosyasının
                                 dize literalleri: yüzde · kademe adı · geri
                                 sayım · "son şans" · sınırlı süre · şans dili
                                 YOK (sunucu testinin YASA-7 aynası).
  Y5  KAZANILAN ≠ SATIN ALINAN— `brandGold` kart dosyasında YALNIZ
                                 `HaritaRenkKanunu` içinde ve YALNIZ
                                 `.brandGold` dalında; `.notr` dalı altın
                                 taşımaz; bilinmeyen rol `.notr`a düşer.
  Y6  SIRA SUNUCUNUNDUR       — kart/hesap dosyalarında `sorted` · `reversed`
                                 · `shuffled` · `kanallar.filter` YOK; katlama
                                 `prefix` + `GORUNEN_TAVAN`, "+N" düğmesi var.
  Y7  DÜRTÜ YOK               — kırmızı nokta · "!" rozeti · kilit ikonu ·
                                 sayaç/zamanlayıcı YOK.
  Y8  METİN AYNASI            — `HaritaMetin.enYedek` ≡ `en.lproj/Harita.strings`
                                 (anahtar VE değer) · TR anahtar kümesi ≡ EN ·
                                 boş değer yok · her `HaritaYuzeyi` ham değeri
                                 için `harita.a11y.opens.<HAM>` iki tabloda ·
                                 kartın çağırdığı her anahtar tabloda.
  Y9  ÖLÇÜLMEMİŞ HAREKET GİRMEZ— kart dosyasında `ÖLÇÜM BORCU` literali
                                 dururken hiçbir animasyon sembolü yok; ham
                                 `withAnimation(.easeInOut` KOŞULSUZ yasak;
                                 `repeatForever`/`TimelineView`/`Canvas` yok.
  Y10 HEDEF 44 + DÜĞME        — her `Button` `.frame(minHeight: 44` +
                                 `.contentShape(Rectangle())` taşır; 44
                                 normalize EDİLMEZ; `onTapGesture` yok;
                                 kapalı yüzey (`acikMi == false`) düğme değil;
                                 `.yok` dalı `break`.
  Y11 ÖLÜ HARİTA YOK          — `Inventory.swift` bölümü ÇAĞIRIR, depoyu
                                 KURAR ve `harita.oku()` ile OKUR; düşüş
                                 SÖYLENİR (`harita.failed.title` kartta);
                                 servis `/items/harita` yolunu taşır.

═══ VAKUM KAPILARI ══════════════════════════════════════════════════════════
  · Dedektör önce KENDİ sınavını verir (bilinen-kötü örnekleri görüyor mu).
  · Çapa dosyalarından biri yoksa → 🔴 ÖLÇÜLEMEDİ.
  · Sunucu deposu bulunamazsa → 🔴 (ana kopya bayatsa `.claude/worktrees/*`).
  · Ayrıştırıcı 0 çapa / 0 union üyesi / 0 anahtar bulursa → 🔴 (0 kör).

═══ SINIR (dürüstçe) ════════════════════════════════════════════════════════
Bu nöbet METNİ ölçer, çalışan uygulamayı değil. Hesap yarısı için derlenen
kanıt `tools/numbers/envanter_haritasi_probe.swift` (swiftc ile koşar);
SwiftUI gövdesi bu makinede derlenemedi (xcodebuild yok) — bu bir borçtur ve
karneye yazılıdır.

MUTASYON KANITI (yedeği: reports/envanter-haritasi-mutasyon-<tarih>/)
  MH1 `.notr` dalı altına boyanır                      → 🔴 Y5
  MH2 kanallar `reversed()` ile yeniden sıralanır       → 🔴 Y6
  MH3 kanal satırının 44pt çerçevesi 32'ye iner         → 🔴 Y10
  MH4 kanal adı sunucudan değil literalden okunur       → 🔴 Y2
  MH5 `harita.oku()` yoruma alınır                      → 🔴 Y11
  MH6 "+N" açılışı ham `withAnimation(.easeInOut` alır  → 🔴 Y9
  MH7 `RANK_SLICE` ham değeri `RANK_SLICES` olur        → 🔴 Y3
  MH8 `enYedek` bir değeri tablodan ayrışır             → 🔴 Y8
  KONTROL mantra metni değişir                         → ✅ (yasa kırılmadı)
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(IOS_KOK / "tools" / "ortak"))
from kaynak import strings_kayitlari, yorumsuz  # noqa: E402
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

KART = IOS_KOK / "CryptoHighway/Components/Inventory/HaritaKarti.swift"
HESAP = IOS_KOK / "CryptoHighway/Components/Inventory/HaritaHesap.swift"
METIN = IOS_KOK / "CryptoHighway/Components/Inventory/HaritaMetin.swift"
MODEL = IOS_KOK / "CryptoHighway/Model/EnvanterHaritasi.swift"
SERVIS = IOS_KOK / "CryptoHighway/Service/BackendService/EnvanterHaritasiService.swift"
DEPO = IOS_KOK / "CryptoHighway/ViewModel/EnvanterHaritasiStore.swift"
LISTE = IOS_KOK / "CryptoHighway/View/Main/Profile/ProfileSubViews/Inventory.swift"
EN = IOS_KOK / "CryptoHighway/Localization/en.lproj/Harita.strings"
TR = IOS_KOK / "CryptoHighway/Localization/tr.lproj/Harita.strings"

SUNUCU_KANAL = "src/features/user/item/kanal-haritasi.ts"
SUNUCU_KURULUM = "src/features/user/item/envanter-haritasi.kurulum.ts"
SUNUCU_CONTROLLER = "src/features/user/item/envanter-haritasi.controller.ts"

CAPA_DESENI = re.compile(r"HARITA-CAPA:\s*([^\s:]+)\s*::\s*(.+?)\s*$", re.MULTILINE)
CASE_DESENI = re.compile(r"case\s+(\w+)\s*=\s*\"([^\"]+)\"")
CASE_HAMSIZ_DESENI = re.compile(r"^\s*case\s+(\w+)\s*$", re.MULTILINE)
SWIFT_DIZE = re.compile(r'"((?:[^"\\]|\\.)*)"')
YER_TUTUCU = re.compile(r"%\d*\$?[@dsl]")

# Y4 — sunucu testinin YASA-7 aynası (tests/item/envanter-kanal-nobeti.test.ts).
YASAKLI = [
    ("yüzde", re.compile(r"%|percent|yüzde", re.I)),
    ("kademe iddiası", re.compile(r"\b(Primal|Ancient|Paragon|Basic)\b")),
    ("geri sayım", re.compile(r"countdown|geri say|ends in|kalan süre", re.I)),
    ("son şans", re.compile(r"last chance|son şans|hurry|acele|only today|sadece bugün", re.I)),
    ("sınırlı süre", re.compile(r"limited time|sınırlı süre|expires", re.I)),
    ("garanti/şans dili", re.compile(r"guaranteed drop|garantili düşüş|chance to|şansı", re.I)),
]

# Y7 — dürtü izleri.
DURTU_IZLERI = [
    re.compile(r"brandRed"), re.compile(r"Color\.red\b"), re.compile(r"\.red\b"),
    re.compile(r"exclamationmark"), re.compile(r"\.badge\("), re.compile(r"\"lock"),
    re.compile(r"\block\.fill"), re.compile(r"\bTimer\b"), re.compile(r"countdown", re.I),
    re.compile(r"timeIntervalSince"), re.compile(r"Date\(\)"),
]

# Y9 — hareket sembolleri (ÖLÇÜM BORCU dururken hiçbiri).
HAREKET_IZLERI = ("withAnimation", ".animation(", "repeatForever", "RDLMotion", "Animation.",
                  ".transition(", "TimelineView", "Canvas {")
HAM_KACAK = "withAnimation(.easeInOut"

# Y5 — altın TOKEN (rol enum dalı DEĞİL): Color.brandGold · brandGold.opacity · (.brandGold)
ALTIN_TOKEN = re.compile(r"Color\.brandGold|brandGold\.opacity|\(\.brandGold\)")

# Y6 — sıra bozucular.
SIRA_BOZUCU = (".sorted(", ".sorted {", ".reversed(", ".shuffled(", "kanallar.filter")


# ─── ayrıştırıcılar ──────────────────────────────────────────────────────────

def onizlemesiz(kaynak: str) -> str:
    """`#Preview` bloğunu KESER — önizleme kasten sunucu cümleleri taşır."""
    im = kaynak.find("#Preview")
    return kaynak if im < 0 else kaynak[:im]


def blok_govdesi(kaynak: str, imza_deseni: str) -> str | None:
    """`imza ... {` sonrası süslü-sayarak gövde."""
    im = re.search(imza_deseni + r"[^{]*\{", kaynak)
    if not im:
        return None
    i = im.end() - 1
    derinlik = 0
    for j in range(i, len(kaynak)):
        if kaynak[j] == "{":
            derinlik += 1
        elif kaynak[j] == "}":
            derinlik -= 1
            if derinlik == 0:
                return kaynak[i + 1 : j]
    return None


def enum_govdesi(kaynak: str, ad: str) -> str | None:
    return blok_govdesi(kaynak, r"enum\s+" + re.escape(ad) + r"\b")


def struct_govdesi(kaynak: str, ad: str) -> str | None:
    return blok_govdesi(kaynak, r"struct\s+" + re.escape(ad) + r"\b")


def swift_sozluk(kaynak: str, ad: str) -> dict[str, str]:
    """`static let <ad>: [String: String] = [ "k": "v", … ]` → dict."""
    im = re.search(r"static\s+let\s+" + re.escape(ad) + r"\s*:\s*\[String\s*:\s*String\]\s*=\s*\[", kaynak)
    if not im:
        return {}
    i = im.end() - 1
    derinlik = 0
    for j in range(i, len(kaynak)):
        if kaynak[j] == "[":
            derinlik += 1
        elif kaynak[j] == "]":
            derinlik -= 1
            if derinlik == 0:
                govde = kaynak[i + 1 : j]
                return dict(re.findall(r'"((?:[^"\\]|\\.)*)"\s*:\s*"((?:[^"\\]|\\.)*)"', govde))
    return {}


def ts_union(kaynak: str, ad: str) -> list[str]:
    im = re.search(r"export\s+type\s+" + re.escape(ad) + r"\s*=([^;]+);", kaynak)
    if not im:
        return []
    return re.findall(r"'([A-Za-z_]+)'", im.group(1))


def ts_arayuz_alanlari(kaynak: str, ad: str) -> list[str]:
    govde = blok_govdesi(kaynak, r"export\s+interface\s+" + re.escape(ad) + r"\b")
    if govde is None:
        return []
    return re.findall(r"^\s*(\w+)\??\s*:", govde, re.MULTILINE)


def swift_struct_alanlari(kaynak: str, ad: str) -> list[str]:
    govde = struct_govdesi(kaynak, ad)
    if govde is None:
        return []
    return re.findall(r"^\s*let\s+(\w+)\s*:", govde, re.MULTILINE)


def ts_ad_degerleri(kaynak: str) -> set[str]:
    """`ad: 'LFA Drop'` biçimindeki kanal/boş-hâl adları — sunucudan, elle değil."""
    return set(re.findall(r"\bad:\s*'([^']+)'", kaynak))


def sunucu_koku() -> Path | None:
    adaylar = [
        *ortak_adaylar("kardes", "kok"),
    ]
    for kok in list(adaylar):
        adaylar.extend(sorted((kok / ".claude" / "worktrees").glob("*")))
    for kok in adaylar:
        if (kok / SUNUCU_KANAL).is_file() and (kok / SUNUCU_KURULUM).is_file():
            return kok
    return None


def dedektor_sinavi() -> str | None:
    """VAKUM 0 — ayrıştırıcılar bilinen-kötü örnekleri GÖRÜYOR mu."""
    if "HaritaBolumu(" in yorumsuz("// HaritaBolumu( yalnız yorumda\n"):
        return "yorum sökücü çalışmıyor"
    if "PARK" in onizlemesiz('let a = 1\n#Preview {\n "PARK"\n}\n') or "let a" not in onizlemesiz("let a = 1\n#Preview {}\n"):
        return "önizleme kesici bozuk"
    capalar = CAPA_DESENI.findall("//  HARITA-CAPA: src/a/b.ts :: router.get('/harita'\n")
    if capalar != [("src/a/b.ts", "router.get('/harita'")]:
        return f"HARITA-CAPA ayrıştırıcı kör: {capalar}"
    if ts_union("export type KanalId =\n  | 'A'\n  | 'B_C';\n", "KanalId") != ["A", "B_C"]:
        return "TS union ayrıştırıcı kör"
    if ts_arayuz_alanlari("export interface X {\n  a: string;\n  /** y */\n  b?: number;\n}\n", "X") != ["a", "b"]:
        return "TS arayüz ayrıştırıcı kör"
    if swift_struct_alanlari("struct X: Decodable {\n    let a: String\n    let b: Int\n    var c: Int { 1 }\n}\n", "X") != ["a", "b"]:
        return "Swift struct ayrıştırıcı kör"
    if swift_sozluk('static let s: [String: String] = [\n "k": "v",\n "k2": "%@ X",\n]\n', "s") != {"k": "v", "k2": "%@ X"}:
        return "Swift sözlük ayrıştırıcı kör"
    if dict(CASE_DESENI.findall('case a = "A"\ncase b = "B_C"')) != {"a": "A", "b": "B_C"}:
        return "case ayrıştırıcı kör"
    if ts_ad_degerleri("en: { ad: 'LFA Drop', satir: 'x' }") != {"LFA Drop"}:
        return "TS ad ayrıştırıcı kör"
    if not YASAKLI[1][1].search("comes from Ancient") or YASAKLI[0][1].search(YER_TUTUCU.sub("", "%@ OF %@")):
        return "Y4 deseni kör ya da yer tutucu sökülmüyor"
    if ALTIN_TOKEN.search("rol == .brandGold, kanal.rol == .notr") or not ALTIN_TOKEN.search("return Color.brandGold"):
        return "altın token deseni rol dalını token sanıyor ya da token'ı görmüyor"
    govde = blok_govdesi("enum K {\n static func a() -> Int {\n  if x { return 1 }\n  return 2\n }\n}\n", r"enum\s+K\b")
    if govde is None or "return 2" not in govde:
        return "gövde okuyucu iç blokta yarım kaldı"
    return None


# ─── nöbet ───────────────────────────────────────────────────────────────────

def main() -> int:
    kor = dedektor_sinavi()
    if kor:
        print(f"🔴 VAKUM: {kor}")
        return 1

    for yol in (KART, HESAP, METIN, MODEL, SERVIS, DEPO, LISTE, EN, TR):
        if not yol.is_file():
            print(f"🔴 ÖLÇÜLEMEDİ: {yol.relative_to(IOS_KOK)} yok.")
            print("   'ihlal yok' burada bir CEVAP DEĞİL.")
            return 1

    sunucu = sunucu_koku()
    if sunucu is None:
        print(f"🔴 ÖLÇÜLEMEDİ: sunucu deposu bulunamadı (çapa: {SUNUCU_KANAL}).")
        return 1

    kart_ham = KART.read_text(encoding="utf-8")
    kart = yorumsuz(onizlemesiz(kart_ham))
    hesap = yorumsuz(HESAP.read_text(encoding="utf-8"))
    metin_src = yorumsuz(METIN.read_text(encoding="utf-8"))
    model_ham = MODEL.read_text(encoding="utf-8")
    model = yorumsuz(model_ham)
    servis = yorumsuz(SERVIS.read_text(encoding="utf-8"))
    liste = yorumsuz(LISTE.read_text(encoding="utf-8"))
    en = strings_kayitlari(EN.read_text(encoding="utf-8"))
    tr = strings_kayitlari(TR.read_text(encoding="utf-8"))
    ts_kanal = yorumsuz((sunucu / SUNUCU_KANAL).read_text(encoding="utf-8"))
    ts_kurulum = yorumsuz((sunucu / SUNUCU_KURULUM).read_text(encoding="utf-8"))
    ts_controller = yorumsuz((sunucu / SUNUCU_CONTROLLER).read_text(encoding="utf-8")) \
        if (sunucu / SUNUCU_CONTROLLER).is_file() else ""

    bulgular: list[str] = []

    # ═══ Y1 — HARITA-CAPA CANLI ══════════════════════════════════════════
    capalar = CAPA_DESENI.findall(model_ham)
    if not capalar:
        bulgular.append("Y1 · hiç `HARITA-CAPA:` iddiası yok — 0 çapa 'temiz' değil KÖRDÜR")
    for rel, sembol in capalar:
        yol = sunucu / rel
        if not yol.is_file():
            bulgular.append(f"Y1 · çapa diskte YOK: {rel}")
            continue
        govde = yorumsuz(yol.read_text(encoding="utf-8"))
        if sembol not in govde:
            bulgular.append(f"Y1 · çapa ÇÜRÜK: `{sembol}` artık `{rel}` yorumsuz gövdesinde yok")

    # ═══ Y2 — KANAL METNİ SUNUCUNUN ══════════════════════════════════════
    sunucu_adlari = ts_ad_degerleri(ts_kanal)
    if len(sunucu_adlari) < 5:
        print(f"🔴 VAKUM: sunucu kanal adları okunamadı ({len(sunucu_adlari)}).")
        return 1
    kart_dizeleri = set(SWIFT_DIZE.findall(kart))
    for ad in sorted(sunucu_adlari):
        if ad in kart_dizeleri or ad.upper() in kart_dizeleri:
            bulgular.append(f"Y2 · kart kanal adını KENDİ yazıyor: \"{ad}\" — adlar sunucudan okunur, liste elle yazılmaz")
    for gerekli in ("kanal.adTr", "kanal.ad", "kanal.satirTr", "kanal.satir", "HaritaDil.tr", "bosDurumMetni"):
        if gerekli not in kart:
            bulgular.append(f"Y2 · kart `{gerekli}` okumuyor — kanal/boş-hâl cümlesi sunucudan gelmeli, kart uyduramaz")

    # ═══ Y3 — İKİ BİRLİK AYNADA ══════════════════════════════════════════
    def swift_hamlar(ad: str) -> list[str]:
        g = enum_govdesi(model, ad)
        return [h for _, h in CASE_DESENI.findall(g)] if g else []

    def swift_caseler(ad: str) -> list[str]:
        g = enum_govdesi(model, ad)
        return CASE_HAMSIZ_DESENI.findall(g) if g else []

    for swift_ad, ts_ad, kaynak, hamlar in (
        ("HaritaKanalId", "KanalId", ts_kanal, swift_hamlar("HaritaKanalId")),
        ("HaritaYuzeyi", "VarisYuzeyi", ts_kanal, swift_hamlar("HaritaYuzeyi")),
        ("HaritaRenkRolu", "RenkRolu", ts_kanal, swift_caseler("HaritaRenkRolu")),
        ("HaritaBosDurum", "BosDurum", ts_kurulum, swift_hamlar("HaritaBosDurum")),
    ):
        ts = ts_union(kaynak, ts_ad)
        if not ts or not hamlar:
            print(f"🔴 VAKUM: `{swift_ad}` ↔ `{ts_ad}` ayrıştırılamadı (swift={len(hamlar)} ts={len(ts)}).")
            return 1
        if set(hamlar) != set(ts):
            bulgular.append(
                f"Y3 · `{swift_ad}` ≠ TS `{ts_ad}`: yalnız iOS {sorted(set(hamlar) - set(ts))} · "
                f"yalnız sunucu {sorted(set(ts) - set(hamlar))}"
            )

    ts_kart_alanlari = set(ts_arayuz_alanlari(ts_kurulum, "HaritaKarti"))
    if "bosDurumMetni:" in ts_controller:
        ts_kart_alanlari.add("bosDurumMetni")
    swift_kart_alanlari = set(swift_struct_alanlari(model, "HaritaKarti"))
    ts_kanal_alanlari = set(ts_arayuz_alanlari(ts_kanal, "KanalSatiri"))
    swift_kanal_alanlari = set(swift_struct_alanlari(model, "HaritaKanali"))
    if not ts_kart_alanlari or not swift_kart_alanlari or not ts_kanal_alanlari or not swift_kanal_alanlari:
        print("🔴 VAKUM: kart/kanal alanları ayrıştırılamadı.")
        return 1
    if not swift_kart_alanlari <= ts_kart_alanlari:
        bulgular.append(f"Y3 · Swift `HaritaKarti` alanı sunucuda yok: {sorted(swift_kart_alanlari - ts_kart_alanlari)}")
    if not swift_kanal_alanlari <= ts_kanal_alanlari:
        bulgular.append(f"Y3 · Swift `HaritaKanali` alanı sunucuda yok: {sorted(swift_kanal_alanlari - ts_kanal_alanlari)}")

    # ═══ Y4 — ORAN / ACİLİYET YOK ════════════════════════════════════════
    for tablo_adi, tablo in (("EN", en), ("TR", tr)):
        for anahtar, deger in tablo.items():
            temiz = YER_TUTUCU.sub("", deger)
            for ad, desen in YASAKLI:
                if desen.search(temiz):
                    bulgular.append(f"Y4 · {tablo_adi} `{anahtar}` {ad} dili taşıyor: \"{deger}\"")
    for dize in sorted(kart_dizeleri):
        temiz = YER_TUTUCU.sub("", dize)
        for ad, desen in YASAKLI:
            if desen.search(temiz):
                bulgular.append(f"Y4 · kart literali {ad} dili taşıyor: \"{dize}\"")

    # ═══ Y5 — KAZANILAN ≠ SATIN ALINAN ═══════════════════════════════════
    kanun = enum_govdesi(kart, "HaritaRenkKanunu")
    if kanun is None:
        bulgular.append("Y5 · `HaritaRenkKanunu` yok — renk kararı tek yerde durmalı")
    else:
        # ⚠ ROL ile TOKEN AYRILIR: `rol == .brandGold` / `case .brandGold` bir
        # ENUM DALIDIR (HaritaRenkRolu), renk değil. Yasak olan Color TOKEN'ıdır:
        # `Color.brandGold` · `brandGold.opacity` · `(.brandGold)` stil argümanı.
        # İlk yazım bunu ayırmadı ve kendi ilk koşusunda kırmızı yandı.
        disari = kart.replace(kanun, "")
        im = ALTIN_TOKEN.search(disari)
        if im:
            bulgular.append(f"Y5 · altın TOKEN kanunun DIŞINDA: `{im.group(0)}` — altın yalnız `HaritaRenkKanunu` `.brandGold` dalında")
        if not ALTIN_TOKEN.search(kanun):
            bulgular.append("Y5 · kanun altın dalı taşımıyor — kazanım yolu kanıt rengini kaybetti")
        for satir in kanun.splitlines():
            if "case .notr" in satir and ALTIN_TOKEN.search(satir):
                bulgular.append(f"Y5 · NÖTR dal altına boyanmış: `{satir.strip()}` — satın alınan kanıt dili giyemez")
            if ALTIN_TOKEN.search(satir) and "case .brandGold" not in satir:
                bulgular.append(f"Y5 · altın, `.brandGold` dalı dışında bir satırda: `{satir.strip()}`")
    if "?? .notr" not in model:
        bulgular.append("Y5 · `HaritaRenkRolu.coz` bilinmeyen rolü `.notr`a düşürmüyor — kanıt dili fail-closed olmalı")

    # ═══ Y6 — SIRA SUNUCUNUNDUR ══════════════════════════════════════════
    for iz in SIRA_BOZUCU:
        if iz in kart:
            bulgular.append(f"Y6 · kart kanalları YENİDEN SIRALIYOR/SÜZÜYOR: `{iz}` — sıra sunucunundur (kazanım önce, ödeme sonda)")
        if iz in hesap:
            bulgular.append(f"Y6 · hesap kanalları yeniden sıralıyor: `{iz}`")
    if "GORUNEN_TAVAN" not in hesap or "prefix(" not in hesap:
        bulgular.append("Y6 · katlama `prefix` + `GORUNEN_TAVAN` ile değil — kart bir künyedir, en çok iki satır")
    if "harita.more" not in kart:
        bulgular.append("Y6 · \"+N MORE ROADS\" düğmesi yok — katlanan satırlar gizli kalır")

    # ═══ Y7 — DÜRTÜ YOK ══════════════════════════════════════════════════
    for desen in DURTU_IZLERI:
        im = desen.search(kart)
        if im:
            bulgular.append(f"Y7 · kartta dürtü izi: `{im.group(0)}` — kırmızı nokta/kilit/sayaç bu haritada yoktur")

    # ═══ Y8 — METİN AYNASI ═══════════════════════════════════════════════
    yedek = swift_sozluk(metin_src, "enYedek")
    if not yedek or not en or not tr:
        print(f"🔴 VAKUM: metin tabloları boş (yedek={len(yedek)} en={len(en)} tr={len(tr)}).")
        return 1
    if set(yedek) != set(en):
        bulgular.append(f"Y8 · `enYedek` ≠ EN anahtar kümesi: yalnız yedek {sorted(set(yedek) - set(en))} · yalnız EN {sorted(set(en) - set(yedek))}")
    for k in set(yedek) & set(en):
        if yedek[k] != en[k]:
            bulgular.append(f"Y8 · `{k}` yedek ile EN AYRIŞMIŞ: \"{yedek[k]}\" ≠ \"{en[k]}\"")
    if set(tr) != set(en):
        bulgular.append(f"Y8 · TR ≠ EN anahtar kümesi: yalnız TR {sorted(set(tr) - set(en))} · yalnız EN {sorted(set(en) - set(tr))}")
    for tablo_adi, tablo in (("EN", en), ("TR", tr)):
        for k, v in tablo.items():
            if not v.strip():
                bulgular.append(f"Y8 · {tablo_adi} `{k}` BOŞ")
    for ham in swift_hamlar("HaritaYuzeyi"):
        k = f"harita.a11y.opens.{ham}"
        if k not in en or k not in tr:
            bulgular.append(f"Y8 · yüzey `{ham}` için VoiceOver ipucu eksik: `{k}` iki tabloda da olmalı")
    for k in re.findall(r'HaritaMetin\.tf?\("([^"]+)"', kart):
        if k not in en:
            bulgular.append(f"Y8 · kart `{k}` çağırıyor ama EN tabloda yok — ekranda anahtar adı basılır")

    # ═══ Y9 — ÖLÇÜLMEMİŞ HAREKET GİRMEZ ══════════════════════════════════
    if "ÖLÇÜM BORCU" in kart_ham:
        for iz in HAREKET_IZLERI:
            if iz in kart:
                bulgular.append(f"Y9 · `ÖLÇÜM BORCU` dururken hareket sembolü: `{iz}` — ölçülmemiş maliyet eklenmez")
    else:
        bulgular.append("Y9 · `ÖLÇÜM BORCU` literali kalkmış — borç kapandıysa karne + önce/sonra cihaz örneği gerekir")
    if HAM_KACAK in kart:
        bulgular.append(f"Y9 · ham `{HAM_KACAK}` — Reduce Motion kapısını atlar, koşulsuz yasak")

    # ═══ Y10 — HEDEF 44 + DÜĞME ═══════════════════════════════════════════
    dugme = len(re.findall(r"\bButton\s*[{(]", kart))
    cerceve = kart.count(".frame(minHeight: 44")
    sekil = kart.count(".contentShape(Rectangle())")
    if dugme == 0:
        bulgular.append("Y10 · kartta hiç `Button` yok — kanal satırı dokunulabilir olmalı")
    if cerceve < dugme:
        bulgular.append(f"Y10 · {dugme} düğmeye karşı {cerceve} `.frame(minHeight: 44` — hedef alanı 44pt altına iner")
    if sekil < dugme:
        bulgular.append(f"Y10 · {dugme} düğmeye karşı {sekil} `.contentShape(Rectangle())` — dokunma alanı metne çöker")
    if "minHeight: normalize(44" in kart:
        bulgular.append("Y10 · 44 NORMALIZE edilmiş — HIG eşiği mutlaktır, küçük cihazda delinir")
    if "onTapGesture" in kart:
        bulgular.append("Y10 · `onTapGesture` — VoiceOver düğme demez; native Button kullan")
    if ".accessibilityAddTraits(.isButton)" not in kart:
        bulgular.append("Y10 · `.isButton` traiti yok")
    if not re.search(r"if\s+kanal\.varis\.acikMi", kart):
        bulgular.append("Y10 · kapalı yüzey dallanması yok — `yuzey == YOK` satırı düğme olamaz")
    if not re.search(r"case\s+\.yok:\s*break", model):
        bulgular.append("Y10 · `HaritaYuzeyi.yurut` `.yok` dalı `break` değil — kapalı kapı bir yere gidemez")

    # ═══ Y11 — ÖLÜ HARİTA YOK ════════════════════════════════════════════
    if "HaritaBolumu(" not in liste:
        bulgular.append("Y11 · `Inventory.swift` `HaritaBolumu(` çağırmıyor — çağrısız harita ölü içeriktir")
    if "EnvanterHaritasiStore()" not in liste:
        bulgular.append("Y11 · `Inventory.swift` depoyu kurmuyor")
    if "harita.oku()" not in liste:
        bulgular.append("Y11 · `Inventory.swift` haritayı OKUMUYOR (`harita.oku()`) — bölüm çizilir, kart hiç gelmez")
    if "HaritaOkumaNotu" not in liste or "harita.failed.title" not in kart:
        bulgular.append("Y11 · düşüş SÖYLENMİYOR — okunamayan harita sessizce eski vitrine düşer")
    if "/items/harita" not in servis:
        bulgular.append("Y11 · servis `/items/harita` yolunu taşımıyor")

    if bulgular:
        print(f"🔴 ENVANTER HARİTASI — {len(bulgular)} BULGU")
        for b in bulgular:
            print(f"   · {b}")
        print("\n   Doktrin: kanalsız içerik ölü içeriktir; liste elle yazılmaz, sunucu")
        print("   türetir; kazanılan ile satın alınan aynı görsel dili paylaşmaz; sıra")
        print("   sunucunundur; ölçülmemiş maliyet eklenmez.")
        return 1

    print(
        f"✅ envanter haritası temiz — {len(capalar)} çapa canlı, "
        f"{len(sunucu_adlari)} sunucu adı kartta yok, {len(en)} anahtar aynada, "
        f"{dugme} düğme/{cerceve}×44pt, 11 yasa, sunucu: {sunucu.name}"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())

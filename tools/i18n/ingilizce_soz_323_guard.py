#!/usr/bin/env python3
"""İNGİLİZCE SÖZ BÜYÜK HARFİ — iOS Blok 323 (KARAR 110 (e) eki)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 RN 320 ölçtü: karışık Türkçe cümlede İngilizce kalan söz (eşya/özellik adı)
 metnin TAMAMI Türkçe yerelle büyütülünce noktalı İ alıyor: «🔥 FİRE YIĞINI».
 iOS'ta `buyukHarf(.dil)` aynı sınıftır — `uppercased(with: tr)` cümlenin
 her `i`sini `İ` yapar; sunucudan gelen ad ya da çevrilmiş cümlenin içindeki
 «Fire» · «Refine Master» · «Ancient» TR'de «FİRE» · «REFİNE» · «ANCİENT» olur.
 KARAR 110 (e) eki: İngilizce kalan söz KELİME DÜZEYİNDE yerelsiz büyür,
 Türkçe sözler Türkçe kuralla («🔥 FIRE YIĞINI», «TERMİNAL»). Liste tek
 kaynaktan, Server katalog adlarıyla eşit, nöbetle sabit.

═══ TEK KAYNAK ════════════════════════════════════════════════════════════
 `CryptoHighway/Utils/BuyukHarf.swift` › `enum IngilizceSozler`:
   · `katalog` — Server katalog adlarının sözleri (DB `Item.name`, KARAR 105).
     Server kanonik seed hattı (`src/seed/start.ts` `seedMasterItems`):
       item.seed.json (`name`) · start.ts (`itemCode: 'X', name: 'Y'`) ·
       sk-items.seed.ts (`SK_ITEMS`) · coin-esyalari.seed.ts (`COIN_ADI`).
     Söz = ad içindeki `[A-Za-z0-9]+` parçası, en az 2 karakter.
   · `karar` — katalogda olmayan KARAR'lı İngilizce kalanlar (aşağıda
     `KARAR_SOZLERI`, dayanağıyla).
 Biçim (RN 324 bayt bayt karşılaştırır): her dizi kod noktası sırasında,
 tekrarsız, `"söz", "söz", …` literal. Kanonik metin:
   "\\n".join(katalog) + "\\n--\\n" + "\\n".join(karar)   → sha256 yeşilde basılır.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  L1 SERVER EŞİTLİĞİ — `katalog` = Server adlarının söz kümesi (iki yön de).
  L2 KARAR — `karar` = `KARAR_SOZLERI` (bayt bayt); katalog ∩ karar = ∅
     (büyük/küçük harf duyarsız); KARAR 57 "İngilizce kalanlar"ın
     (`KARAR57_TERIMLER`, SOZLUK.md:15 + 57 c + 60 e) her sözü katalog ∪ karar
     içinde (Blok 327: First · Strike · trailing · sniper · Again · VIRTUAL …).
  L3 BİÇİM — iki dizi kod noktası sırasında, tekrarsız, `^[A-Za-z0-9]+$`.
  L4 KANONİK HAT — start.ts `item.seed.json`ı okur, `seedSkItems` ve
     `seedCoinEsyalari`yı çağırır (kaynak listesi bu hatta bağlı); Server adı
     ASCII (Türkçe ad listeye söz SOKMAZ — gelirse karar gerekir).
  P1 ÇAPA — gerçek `BuyukHarf.swift` swiftc ile derlenir; TR/EN çapa
     cümleleri bayt bayt («🔥 Fire yığını» → «🔥 FIRE YIĞINI» · «Kadim
     Terminal» → «KADİM TERMİNAL» · «Firestorm» → «FİRESTORM» (tam söz) ·
     `.kod` «seviye» → «SEVIYE»).
  P2 HER SÖZ — listedeki her söz (olduğu gibi · küçük · `'ın` ekli · `s`
     çoğullu) TR'de yerelsiz büyür; İngilizce çoğul «Coins» → «COINS».
  N1 NOKTALI İ 0 — TR tablolarının (tr.lproj/*.strings) her değeri
     `buyukHarf(.dil)`den geçer; çıktıda İngilizce söze düşen noktalı İ 0.
  N2 YALNIZ İ DEĞİŞİR — kelime düzeyi, tüm-metin TR büyütmesinden yalnız
     İ→I kadar ayrılır (başka harf/boşluk/işaret değişmez).
  N3 EN AYNI — EN tablolarının her değerinde yeni = `uppercased(with: en)`.
  N4 SAKLI METİN (Blok 327) — TR tabloları (tablo + stringsdict) · ContentPacks
     TR · SK Bilgi TR JSON · Swift literalleri: İngilizce kalan sözün noktalı
     İ'li yazımı («FİRST» · «STRİKE» · «SNİPER» · «AGAİN») 0. N1 ve N4'ün söz
     ölçüsü liste ∪ KARAR 57 sözleri (liste söz düşürse de ölçü kör olmaz).
  L5 İMZA (Blok 327) — kanonik metnin sha256 ilk 16'sı = `LISTE_IMZASI`;
     liste değişince imza bilerek güncellenir (RN aynı baytı alır).
  R1 FIRE ROLÜ (KARAR 107 · Blok 323 eki, orkestra 571a6c0f) — Fire Master'ın
     biriktirdiği birim EN "fire stack(s)" · TR «fire yığını». TR değerlerde
     (tr.lproj tablo · ContentPacks TR tablo · SK Bilgi `icerik-tr` JSON)
     «ateş yığını / alev yükü / alev yığını» 0; EN değerlerde (en.lproj tablo ·
     `KunyeMetin.enYedek` · SK Bilgi `icerik` JSON) "flame stack" 0. Çapalar
     bayt bayt: `loadout.dial.fire` TR «FIRE YIĞINI» · `kunye.effect.FIRE_MASTER`
     TR/EN (EN yedek aynası dahil). «köz/alev» renk ve Streak rolü ayrı roldür.
  T1 KASA YOLUNDA KATALOG ADI (Blok 328) — büyük harfli rolün (`rdlYazi`
     .bolum/.satir/.eylem/.etiket/.rozet/.dugme/.tus/.istem · `appBuyukHarf()` ·
     `.textCase(.uppercase)`) `.textCase` yolu metne erişmez, kelime düzeyi
     olamaz: sunucu/katalog adı TR'de «FİRE MASTER» · «BİTCOİN» · «PRİMAL VIP»
     çıkar. Ad ifadesi (`.name` · `itemName` · `displayName` · `coinName` ·
     `esyaAdi` · `EsyaAdi.goster(`; dize içi sayılmaz) taşıyan `Text(` büyük
     harfli rolün zincirinde (a) ya da kapsayıcı bloğunda (b, `tr_buyuk_ad_guard`
     `kapsayici_blok` makinesi, kaynağından derlenir) `buyukHarf(` / `AppLocale.t(`
     olmadan 0. Çözüm tek bileşen `RDLBuyukMetin` (metin rolden önce
     `buyukHarf(.dil)`, kasa `.appBuyukHarf(nil)` ile kapalı). İstisna yalnız
     adıyla (`T1_ISTISNA`); istisna satırı kaybolursa bayat → kırmızı.
  T2 YOL — `RDLBuyukMetin` (`Extensions&Enums/RDLKasa.swift`) metni
     `buyukHarf(.dil)` ile büyütür ve kasayı `.appBuyukHarf(nil)` ile kapatır.
  V1 VAKUM — katalog ≥ 40 · karar ≥ 10 · Server kaynakları (20 · 6 · 4 · 5) ·
     TR değer ≥ 3000 · EN değer ≥ 3000 · prob satır sayısı = girdi.

 KÖR NOKTA (yazılı): `.textCase(.uppercase)` yolu (`rdlYazi` rol kasası,
 `appBuyukHarf`) SwiftUI'da metne erişmez, kelime düzeyi olamaz; o yolda
 İngilizce söz tabloda BÜYÜK saklanır (`tr_buyuk_ad_guard` K1–K5). Server'da
 kanonik hattın dışına yeni eşya seed'i eklenirse L1 görmez (L4 hattı sabitler).

MUTASYON: `ingilizce_soz_323_mutasyon.py`.
"""
from __future__ import annotations

import hashlib
import json
import os
import pathlib
import re
import subprocess
import sys
import tempfile

KOK = pathlib.Path(__file__).resolve().parents[2]
YARDIMCI = KOK / "CryptoHighway" / "Utils" / "BuyukHarf.swift"
PROB = pathlib.Path(__file__).with_name("ingilizce_soz_323_probe.swift")
TR_DIR = KOK / "CryptoHighway" / "Localization" / "tr.lproj"
EN_DIR = KOK / "CryptoHighway" / "Localization" / "en.lproj"
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402
from kaynak import strings_kayitlari  # noqa: E402  (çıpalı `.strings` sökücü, tek kaynak)

# L2 — katalogda olmayan İngilizce kalanlar, dayanağıyla (DERSLER.md).
# L2 — katalogda olmayan İngilizce kalanlar, dayanağıyla (DERSLER.md).
# Blok 327 (KARAR 110 (e) eki, RN 324 farkı): KARAR 57 "İngilizce kalanlar"
# listesinin bütün sözleri. Liste metni KARAR 57'nin sorusunun sözlüğünde:
# web `CryptoHighwayApp-tr/karne/web/tr-taslak/SOZLUK.md:15` § "İngilizce
# kalanlar" (w-tr 63ee88cd); KARAR 57 (c) (DERSLER.md:228) bu listeye
# vesting · VESTED'i, KARAR 60 (e) (DERSLER.md:234) Daily Streak'i ekler;
# KARAR 110 (e) eki (DERSLER.md:295) listeyi büyük harf söz listesine bağlar.
# Söz yazımı listedeki İLK geçişiyle (büyük/küçük harf arama duyarsız).
KARAR_SOZLERI: dict[str, str] = {
    "AI": "KARAR 57 İngilizce kalanlar (SK·AI)",
    "Again": "KARAR 57 İngilizce kalanlar (Laser Focus Again)",
    "Ancient": "KARAR 110 (e) basamak adı («ANCİENT» 0)",
    "Arcade": "KARAR 57 İngilizce kalanlar",
    "Arena": "KARAR 57 İngilizce kalanlar (PvP Arena)",
    "BTC": "KARAR 57 İngilizce kalanlar (BTC Fall · varlık kodu)",
    "Bonding": "KARAR 57 İngilizce kalanlar (Bonding curve)",
    "DEV": "KARAR 57 İngilizce kalanlar",
    "DUMPING": "KARAR 57 İngilizce kalanlar",
    "Daily": "KARAR 60 (Daily Streak)",
    "ELO": "KARAR 57 İngilizce kalanlar",
    "ETH": "KARAR 57 İngilizce kalanlar (varlık kodu)",
    "Fall": "KARAR 57 İngilizce kalanlar (Merge Fall · BTC Fall)",
    "First": "KARAR 57 İngilizce kalanlar (First Strike)",
    "Focus": "KARAR 57 İngilizce kalanlar (Laser Focus Again)",
    "Founder": "KARAR 59 (l)",
    "Fun": "KARAR 23 (b) (Fun/Ranked)",
    "JUP": "KARAR 57 İngilizce kalanlar (varlık kodu)",
    "KEYS": "KARAR 57 İngilizce kalanlar",
    "LFA": "KARAR 57 İngilizce kalanlar",
    "LFK": "KARAR 57 İngilizce kalanlar",
    "LOCK": "KARAR 57 İngilizce kalanlar (LOCK-ON)",
    "LONG": "KARAR 57 İngilizce kalanlar",
    "LUCKY": "KARAR 57 İngilizce kalanlar (LUCKY STRIKE)",
    "Laser": "KARAR 57 İngilizce kalanlar (Laser Focus Again)",
    "Legendary": "KARAR 57 İngilizce kalanlar (Primal Ancient Legendary)",
    "Merge": "KARAR 57 İngilizce kalanlar (Merge Fall)",
    "Mugetsu": "KARAR 105 (a) (LFA zirve derecesi)",
    "ON": "KARAR 57 İngilizce kalanlar (LOCK-ON)",
    "PUMPING": "KARAR 57 İngilizce kalanlar",
    "Paragon": "KARAR 110 (e) basamak adı",
    "PnL": "KARAR 110 (c)",
    "Primal": "KARAR 110 (e) basamak adı",
    "PvP": "KARAR 57 İngilizce kalanlar (PvP Arena)",
    "Ranked": "KARAR 23 (b) (Fun/Ranked)",
    "SHORT": "KARAR 57 İngilizce kalanlar",
    "SK": "KARAR 57 İngilizce kalanlar (SK·AI)",
    "SOL": "KARAR 57 İngilizce kalanlar (varlık kodu)",
    "Standard": "KARAR 110 (e) basamak adı",
    "Streak": "KARAR 60 (Daily Streak · STREAK)",
    "Strike": "KARAR 57 İngilizce kalanlar (First Strike · LUCKY STRIKE)",
    "VIRTUAL": "KARAR 57 İngilizce kalanlar (VIRTUAL $; TR adı SANAL $ — KARAR 52 g, DERSLER.md:93 notu: VIRTUAL $ yalnız EN için)",
    "Vested": "KARAR 57 (c)",
    "Vesting": "KARAR 57 (c)",
    "anti": "KARAR 57 İngilizce kalanlar (anti-sniper)",
    "curve": "KARAR 57 İngilizce kalanlar (Bonding curve)",
    "loss": "KARAR 57 İngilizce kalanlar (stop-loss)",
    "mark": "KARAR 57 İngilizce kalanlar",
    "nonce": "KARAR 57 İngilizce kalanlar",
    "profit": "KARAR 57 İngilizce kalanlar (take-profit)",
    "pump": "KARAR 57 İngilizce kalanlar",
    "royale": "KARAR 57 İngilizce kalanlar",
    "rug": "KARAR 57 İngilizce kalanlar",
    "sniper": "KARAR 57 İngilizce kalanlar (anti-sniper)",
    "stop": "KARAR 57 İngilizce kalanlar (trailing stop · stop-loss)",
    "take": "KARAR 57 İngilizce kalanlar (take-profit)",
    "token": "KARAR 57 İngilizce kalanlar",
    "trailing": "KARAR 57 İngilizce kalanlar (trailing stop)",
}
# KARAR 57 "İngilizce kalanlar" terimleri — SOZLUK.md:15 sırasıyla, ayraç içi
# Türkçe notlar atılarak (varlık kodlarının ayracı listedir: BTC · ETH · SOL ·
# JUP); + 57 (c) vesting · VESTED + 60 (e) Daily Streak. Her terimin her sözü
# (`[A-Za-z0-9]+`, 2+ karakter) katalog ∪ karar içinde olmalı (L2).
KARAR57_TERIMLER: tuple[str, ...] = (
    "Fun", "Ranked", "FUN", "RANKED", "VIRTUAL $", "KEYS", "gold", "H2O", "LONG", "SHORT",
    "PnL", "PNL", "ELO", "Arcade", "Merge Fall", "BTC Fall", "PvP Arena", "royale",
    "Satoshi’s Keyboard", "Master", "Quantum Reforge", "Quantum Reforge Master", "reforge",
    "Copy Scroll", "Boost Scroll", "Paragon", "Ancient", "Legendary", "Primal Ancient Legendary",
    "First Strike", "trailing stop", "stop-loss", "take-profit", "nonce", "SK·AI", "LFK", "LFA",
    "Laser Focus Again", "LOCK-ON", "LUCKY STRIKE", "pump", "rug", "RUG", "DEV", "PUMPING",
    "DUMPING", "Bonding curve", "anti-sniper", "BTC", "ETH", "SOL", "JUP", "coin", "token", "mark",
    "vesting", "VESTED", "Daily Streak",
)
# L5 — liste imzası (kanonik metnin sha256 ilk 16'sı). RN `src/sk/harf` aynı
# baytı taşır; liste değişince imza BİLEREK güncellenir ve RN'ye iletilir.
LISTE_IMZASI = "6ed39f36501ad6cf"

# R1 — Fire rolü (KARAR 107): yasak sözler + çapalar.
FIRE_TR_YASAK = re.compile(r"(?:ateş|ATEŞ|Ateş)\s+(?:yığın|YIĞIN|Yığın)|(?:alev|ALEV|Alev)\s+(?:yük|YÜK|Yük|yığın|YIĞIN|Yığın)")
FIRE_EN_YASAK = re.compile(r"(?i)\bflame\s+stacks?\b")
FIRE_CAPA: list[tuple[str, str, str, str]] = [
    ("tr", "Loadout", "loadout.dial.fire", "FIRE YIĞINI"),
    ("tr", "Kunye", "kunye.effect.FIRE_MASTER",
     "Fire yığını tavanı %@. On APS bir fire yığını yakar; Ultimate hepsini harcar."),
    ("en", "Kunye", "kunye.effect.FIRE_MASTER",
     "Fire stacks cap at %@. Ten APS lights one; Ultimate spends them all."),
]
KUNYE_METIN = KOK / "CryptoHighway" / "Components" / "Inventory" / "KunyeMetin.swift"
BILGI = KOK / "CryptoHighway" / "SK" / "Bilgi"
KASA = KOK / "CryptoHighway" / "Extensions&Enums" / "RDLKasa.swift"
TR_BUYUK_AD = pathlib.Path(__file__).with_name("tr_buyuk_ad_guard.py")

# T1 — büyük harfli rol + ad ifadesi (Blok 328; 323 eki ölçümünün yöntemi).
T1_UST = ("bolum", "satir", "eylem", "etiket", "rozet", "dugme", "tus", "istem")
T1_ROL = re.compile(r"\.rdlYazi\(\.(?:" + "|".join(T1_UST) + r")\)|\.appBuyukHarf\(\s*\)"
                    r"|\.appBuyukHarf\([^)\n]*\.uppercase|\.textCase\(\.uppercase\)"
                    r"|\.rdlYazi\([^)\n]*\?[^)\n]*\.(?:" + "|".join(T1_UST) + r")\b")
T1_AD = re.compile(r"\.name\b|\bitemName\b|\bdisplayName\b|\bcoinName\b|\besyaAdi\b|EsyaAdi\.goster\(")
# (dosya, satırın kırpılmış hâli) → gerekçe. Satır kaybolursa istisna bayat (kırmızı).
T1_ISTISNA: dict[tuple[str, str], str] = {
    ("CryptoHighway/Components/Footing/FootingSerit.swift", "Text(verbatim: footing.name)"):
        "oyuncunun kendi yazdığı dizilim adı — katalog/sunucu adı değil, dili bilinmez (323 eki ölçümü: kapsam dışı)",
}
T1_ESIK = 300   # taranan büyük harfli rol satırı (dedektör körleşirse vakum)
PAKET = KOK / "ContentPacks"

# P1 — çapalar (dil, kip, girdi, beklenen); KARAR 110 (e) eki örneği bayt bayt.
CAPALAR: list[tuple[str, str, str, str]] = [
    ("tr", "dil", "🔥 Fire yığını", "🔥 FIRE YIĞINI"),
    ("tr", "dil", "fire yığını", "FIRE YIĞINI"),
    ("tr", "dil", "Refine Master'ın seviyesi", "REFINE MASTER'IN SEVİYESİ"),
    ("tr", "dil", "Omegatsu düşüşü", "OMEGATSU DÜŞÜŞÜ"),
    ("tr", "dil", "Primal Ancient kademe", "PRIMAL ANCIENT KADEME"),
    ("tr", "dil", "Kadim Terminal", "KADİM TERMİNAL"),
    ("tr", "dil", "Satoshi's Keyboard", "SATOSHI'S KEYBOARD"),
    ("tr", "dil", "Coins · Bitcoin", "COINS · BITCOIN"),
    ("tr", "dil", "Critical Overdrive +3 · vesting bitti", "CRITICAL OVERDRIVE +3 · VESTING BİTTİ"),
    ("tr", "dil", "DÜŞÜŞ · %@ · %@", "DÜŞÜŞ · %@ · %@"),
    ("tr", "dil", "seviye 1.250x", "SEVİYE 1.250X"),
    ("tr", "dil", "Firestorm iz", "FİRESTORM İZ"),
    ("tr", "dil", "", ""),
    # Blok 327 — KARAR 57 "İngilizce kalanlar" (SOZLUK.md:15; Server onaylı «İLK STRIKE»)
    ("tr", "dil", "First Strike hazır", "FIRST STRIKE HAZIR"),
    ("tr", "dil", "İlk Strike", "İLK STRIKE"),
    ("tr", "dil", "anti-sniper koruması", "ANTI-SNIPER KORUMASI"),
    ("tr", "dil", "Laser Focus Again turu", "LASER FOCUS AGAIN TURU"),
    ("tr", "dil", "trailing stop · take-profit · stop-loss", "TRAILING STOP · TAKE-PROFIT · STOP-LOSS"),
    ("tr", "dil", "Bonding curve · PUMPING · DUMPING", "BONDING CURVE · PUMPING · DUMPING"),
    ("tr", "dil", "SK·AI ajanı · VIRTUAL $", "SK·AI AJANI · VIRTUAL $"),
    ("tr", "dil", "LOCK-ON · LUCKY STRIKE · profit", "LOCK-ON · LUCKY STRIKE · PROFIT"),
    ("en", "dil", "fire stack · trial", "FIRE STACK · TRIAL"),
    ("en", "dil", "Refine Master's gate", "REFINE MASTER'S GATE"),
    ("tr", "kod", "seviye", "SEVIYE"),
    ("tr", "kod", "Fire yığını", "FIRE YIĞINI"),
]

BLOK_YORUM = re.compile(r"/\*.*?\*/", re.S)
SOZ = re.compile(r"[^\W_]+")


def dizi(swift: str, ad: str) -> list[str] | None:
    m = re.search(r"static\s+let\s+" + ad + r"\s*:\s*\[String\]\s*=\s*\[(.*?)\]", swift, re.S)
    if not m:
        return None
    return re.findall(r'"([^"]*)"', m.group(1))


def server_adlari(srv: pathlib.Path, bulgu: list[str]) -> dict[str, list[str]]:
    """Kanonik seed hattının eşya adları, kaynağa göre."""
    out: dict[str, list[str]] = {}
    seed = srv / "src" / "seed"
    yol = seed / "item.seed.json"
    if yol.is_file():
        out["item.seed.json"] = [s["name"] for s in json.loads(yol.read_text(encoding="utf-8"))
                                 if isinstance(s, dict) and isinstance(s.get("name"), str) and s.get("itemCode")]
    yol = seed / "start.ts"
    if yol.is_file():
        t = yol.read_text(encoding="utf-8")
        out["start.ts"] = [m[1] for m in re.findall(r"itemCode:\s*'([A-Z0-9_]+)',\s*name:\s*'([^']*)'", t)]
        for capa, ne in ((r"readSeed<[\s\S]*?>\(\s*'item\.seed\.json'\s*\)", "item.seed.json okuması"),
                         (r"await\s+seedSkItems\(", "seedSkItems çağrısı"),
                         (r"await\s+seedCoinEsyalari\(", "seedCoinEsyalari çağrısı")):
            if not re.search(capa, t):
                bulgu.append(f"L4 KANONİK HAT: start.ts'te {ne} yok — kaynak listesi yeniden ölçülmeli")
    yol = seed / "sk-items.seed.ts"
    if yol.is_file():
        t = yol.read_text(encoding="utf-8")
        out["sk-items.seed.ts"] = [a or b for _, a, b in re.findall(
            r"itemCode:\s*'([A-Z0-9_]+)',\s*name:\s*(?:'([^']*)'|\"([^\"]*)\")", t)]
    yol = seed / "coin-esyalari.seed.ts"
    if yol.is_file():
        m = re.search(r"const\s+COIN_ADI\s*:[^=]*=\s*\{(.*?)\};", yol.read_text(encoding="utf-8"), re.S)
        out["coin-esyalari.seed.ts"] = re.findall(r"[A-Z0-9]+:\s*'([^']*)'", m.group(1)) if m else []
    return out


def sozler(ad: str) -> list[str]:
    return [p for p in re.findall(r"[A-Za-z0-9]+", ad) if len(p) >= 2 and re.search(r"[A-Za-z]", p)]


def tablo_degerleri(d: pathlib.Path) -> list[str]:
    out = []
    for p in sorted(d.glob("*.strings")):
        t = BLOK_YORUM.sub("", p.read_text(encoding="utf-8"))
        for v in strings_kayitlari(t).values():
            out.append(v.replace("\\n", " ").replace('\\"', '"').replace("\\\\", "\\").replace("\n", " "))
    return out


def prob_derle(d: pathlib.Path) -> tuple[pathlib.Path | None, str]:
    dev = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
    exe = d / "prob"
    r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(YARDIMCI), str(PROB), "-o", str(exe)],
                       capture_output=True, text=True, env={**os.environ, "DEVELOPER_DIR": dev}, timeout=600)
    if r.returncode != 0:
        return None, ((r.stderr or r.stdout).strip().splitlines() or ["?"])[0][:200]
    return exe, ""


def prob_kos(exe: pathlib.Path, d: pathlib.Path, dil: str, kip: str, satirlar: list[str]) -> list[tuple[str, str]] | None:
    girdi = d / f"girdi-{dil}-{kip}.txt"
    girdi.write_text("".join(s + "\n" for s in satirlar), encoding="utf-8")
    r = subprocess.run([str(exe), kip, str(girdi), "-app_language", dil], capture_output=True, timeout=120)
    if r.returncode != 0:
        return None
    cikti = r.stdout.decode("utf-8").split("\n")
    if cikti and cikti[-1] == "":
        cikti.pop()
    if len(cikti) != len(satirlar):
        return None
    out = []
    for c in cikti:
        yeni, _, eski = c.partition("\x1f")
        out.append((yeni, eski))
    return out


def main() -> int:
    bulgu: list[str] = []
    if not YARDIMCI.is_file() or not PROB.is_file():
        print("🔴 ingilizce_soz_323_guard: VAKUM — BuyukHarf.swift ya da prob dosyası yok")
        return 1
    swift = YARDIMCI.read_text(encoding="utf-8")
    katalog = dizi(swift, "katalog")
    karar = dizi(swift, "karar")
    if katalog is None or karar is None or "enum IngilizceSozler" not in swift:
        bulgu.append("L1 LİSTE YOK: `enum IngilizceSozler` + `static let katalog/karar: [String]` "
                     "BuyukHarf.swift'te yok (tek kaynak)")
        katalog, karar = katalog or [], karar or []

    # L3 biçim
    for ad, d in (("katalog", katalog), ("karar", karar)):
        if d != sorted(d):
            bulgu.append(f"L3 {ad} kod noktası sırasında değil")
        if len(d) != len(set(d)):
            bulgu.append(f"L3 {ad} tekrar taşıyor: {sorted({x for x in d if d.count(x) > 1})}")
        kotu = [x for x in d if not re.fullmatch(r"[A-Za-z0-9]+", x)]
        if kotu:
            bulgu.append(f"L3 {ad} biçim dışı söz: {kotu[:6]}")

    # L1 · L4 Server
    srv = ortak_kok("ev")
    kaynaklar = server_adlari(srv, bulgu)
    server_soz: set[str] = set()
    for kaynak, alt in (("item.seed.json", 20), ("start.ts", 6), ("sk-items.seed.ts", 4), ("coin-esyalari.seed.ts", 5)):
        adlar = kaynaklar.get(kaynak)
        if adlar is None:
            bulgu.append(f"V1 Server {kaynak} okunamadı ({srv.name}) — ölçülemedi, temiz DEĞİL")
            continue
        if len(adlar) < alt:
            bulgu.append(f"V1 VAKUM Server {kaynak} {len(adlar)} ad < {alt}")
        for a in adlar:
            if not a.isascii():
                bulgu.append(f"L4 Server adı ASCII değil: «{a}» ({kaynak}) — İngilizce mi? karar gerekir")
                continue
            server_soz.update(sozler(a))
    ks = set(katalog)
    if katalog or karar:
        eksik = sorted(server_soz - ks)
        fazla = sorted(ks - server_soz)
        if eksik:
            bulgu.append(f"L1 Server'da var, listede yok: {eksik}")
        if fazla:
            bulgu.append(f"L1 listede var, Server kataloğunda yok: {fazla}")

    # L2 karar
    if karar != sorted(KARAR_SOZLERI):
        bulgu.append(f"L2 karar listesi ≠ KARAR_SOZLERI: eksik {sorted(set(KARAR_SOZLERI) - set(karar))} · "
                     f"fazla {sorted(set(karar) - set(KARAR_SOZLERI))}")
    ortak = sorted({w.lower() for w in katalog} & {w.lower() for w in karar})
    if ortak:
        bulgu.append(f"L2 iki dizide birden: {ortak} (bir sözün tek evi var; büyük/küçük harf duyarsız)")
    liste_kucuk = {w.lower() for w in katalog + karar}
    k57_eksik = sorted({w for terim in KARAR57_TERIMLER for w in sozler(terim)
                        if w.lower() not in liste_kucuk}, key=str.lower)
    if k57_eksik:
        bulgu.append(f"L2 KARAR 57 İngilizce kalan söz listede yok: {k57_eksik}")

    kume = {w.lower() for w in katalog + karar}
    # N1 · N4 ölçüsü listeden bağımsız: KARAR 57 sözleri de (liste düşse de «FİRST» görünür).
    k57_kume = {w.lower() for terim in KARAR57_TERIMLER for w in sozler(terim)}

    def listede(tok: str) -> bool:
        t = tok.replace("İ", "I").lower()
        k = kume | k57_kume
        return t in k or (len(t) > 2 and t.endswith("s") and t[:-1] in k)

    # Prob
    tr_deger = tablo_degerleri(TR_DIR)
    en_deger = tablo_degerleri(EN_DIR)
    p2: list[tuple[str, str]] = []
    for w in katalog + karar:
        u = w.upper()
        p2 += [(w, u), (w.lower(), u), (w + "'ın", u + "'IN"), (w + "s", u + "S")]
    sayac = {"tr_degisen": 0, "capa": 0, "p2": len(p2)}
    with tempfile.TemporaryDirectory(prefix="chw-ingsoz-323-") as d:
        dd = pathlib.Path(d)
        exe, hata = prob_derle(dd)
        if exe is None:
            bulgu.append(f"P1 prob DERLENMEDİ (BuyukHarf.swift + prob): {hata}")
        else:
            gruplar: dict[tuple[str, str], list[tuple[str, str]]] = {}
            for dil, kip, g, b in CAPALAR:
                gruplar.setdefault((dil, kip), []).append((g, b))
            tr_dil = gruplar.pop(("tr", "dil"))
            en_dil = gruplar.pop(("en", "dil"))
            # TR dil: çapa + P2 + tablo tek koşuda
            girdi_tr = [g for g, _ in tr_dil] + [g for g, _ in p2] + tr_deger
            r = prob_kos(exe, dd, "tr", "dil", girdi_tr)
            if r is None:
                bulgu.append("P1 prob TR koşmadı ya da satır sayısı tutmadı")
            else:
                n1 = len(tr_dil)
                for (g, b), (yeni, _) in zip(tr_dil, r[:n1]):
                    sayac["capa"] += 1
                    if yeni != b:
                        bulgu.append(f"P1 TR «{g}» → «{yeni}» (beklenen «{b}»)")
                for (g, b), (yeni, _) in zip(p2, r[n1:n1 + len(p2)]):
                    if yeni != b:
                        bulgu.append(f"P2 TR söz «{g}» → «{yeni}» (yerelsiz «{b}» beklenir)")
                for v, (yeni, eski) in zip(tr_deger, r[n1 + len(p2):]):
                    if yeni != eski:
                        sayac["tr_degisen"] += 1
                    if yeni.replace("İ", "I") != eski.replace("İ", "I"):
                        bulgu.append(f"N2 TR «{v[:50]}» → «{yeni[:50]}»: İ→I dışında fark (eski «{eski[:50]}»)")
                    for tok in SOZ.findall(yeni):
                        if "İ" in tok and listede(tok):
                            bulgu.append(f"N1 noktalı İ İngilizce sözde: «{tok}» ← «{v[:60]}»")
            r = prob_kos(exe, dd, "en", "dil", [g for g, _ in en_dil] + en_deger)
            if r is None:
                bulgu.append("P1 prob EN koşmadı ya da satır sayısı tutmadı")
            else:
                n1 = len(en_dil)
                for (g, b), (yeni, _) in zip(en_dil, r[:n1]):
                    sayac["capa"] += 1
                    if yeni != b:
                        bulgu.append(f"P1 EN «{g}» → «{yeni}» (beklenen «{b}»)")
                for v, (yeni, eski) in zip(en_deger, r[n1:]):
                    if yeni != eski:
                        bulgu.append(f"N3 EN «{v[:50]}» → «{yeni[:50]}» ≠ «{eski[:50]}»")
            for (dil, kip), cifts in gruplar.items():
                r = prob_kos(exe, dd, dil, kip, [g for g, _ in cifts])
                if r is None:
                    bulgu.append(f"P1 prob {dil}/{kip} koşmadı")
                    continue
                for (g, b), (yeni, _) in zip(cifts, r):
                    sayac["capa"] += 1
                    if yeni != b:
                        bulgu.append(f"P1 {dil}/.{kip} «{g}» → «{yeni}» (beklenen «{b}»)")

    # R1 · Fire rolü (KARAR 107)
    fire_tr = fire_en = 0
    for dil, yasak, tablolar, ekler in (
            ("tr", FIRE_TR_YASAK, sorted(TR_DIR.glob("*.strings")) + sorted(
                q for q in PAKET.rglob("*.tr.strings*") if q.is_file()),
             sorted((BILGI / "icerik-tr").glob("*.json"))),
            ("en", FIRE_EN_YASAK, sorted(EN_DIR.glob("*.strings")), sorted((BILGI / "icerik").glob("*.json")) + [KUNYE_METIN])):
        for p in tablolar:
            for a, v in strings_kayitlari(BLOK_YORUM.sub("", p.read_text(encoding="utf-8"))).items():
                if dil == "tr":
                    fire_tr += 1
                else:
                    fire_en += 1
                if yasak.search(v):
                    bulgu.append(f"R1 {dil.upper()} {p.name} {a[:40]} «{v[:60]}» → KARAR 107 «fire yığını» / \"fire stack\"")
        for p in ekler:
            if not p.is_file():
                bulgu.append(f"R1 {p.relative_to(KOK)} yok — ölçülemedi")
                continue
            for n, satir in enumerate(p.read_text(encoding="utf-8").splitlines(), 1):
                if satir.lstrip().startswith("//"):
                    continue
                if yasak.search(satir):
                    bulgu.append(f"R1 {dil.upper()} {p.name}:{n} «{satir.strip()[:60]}» → KARAR 107")
    for dil, tablo_ad, anahtar, bek in FIRE_CAPA:
        p = (TR_DIR if dil == "tr" else EN_DIR) / f"{tablo_ad}.strings"
        v = strings_kayitlari(BLOK_YORUM.sub("", p.read_text(encoding="utf-8"))).get(anahtar) if p.is_file() else None
        if v != bek:
            bulgu.append(f"R1 ÇAPA {dil.upper()} {tablo_ad} {anahtar} «{(v or '—')[:60]}» ≠ «{bek}»")
        if dil == "en" and tablo_ad == "Kunye" and KUNYE_METIN.is_file():
            if f'"{anahtar}": "{bek}",' not in KUNYE_METIN.read_text(encoding="utf-8"):
                bulgu.append(f"R1 ÇAPA EN `KunyeMetin.enYedek` {anahtar} ≠ «{bek}» (Y8 aynası)")

    # N4 · saklı metin — TR tablolarında, ContentPacks TR'de, SK Bilgi TR JSON'da
    # ve Swift literallerinde İngilizce kalan sözün noktalı İ'li yazımı 0
    # («FİRST STRİKE» büyük saklanırsa `.textCase` yolu da onu basar).
    n4_dosya = 0
    saklilar = (sorted(TR_DIR.glob("*.strings")) + sorted(TR_DIR.glob("*.stringsdict"))
                + sorted(q for q in PAKET.rglob("*.tr.strings*") if q.is_file())
                + sorted((BILGI / "icerik-tr").glob("*.json")))
    for q in saklilar + sorted((KOK / "CryptoHighway").rglob("*.swift")):
        n4_dosya += 1
        for n, satir in enumerate(q.read_text(encoding="utf-8").splitlines(), 1):
            if satir.lstrip().startswith(("//", "/*", "*")):
                continue
            govde = satir.split("//")[0] if q.suffix == ".swift" else satir
            parcalar = re.findall(r'"((?:[^"\\]|\\.)*)"', govde) if q.suffix == ".swift" else [govde]
            for parca in parcalar:
                for tok in SOZ.findall(parca):
                    if "İ" in tok and listede(tok):
                        bulgu.append(f"N4 saklı noktalı İ İngilizce sözde: «{tok}» ← {q.relative_to(KOK)}:{n}")

    # T1 · T2 — kasa yolunda katalog adı (Blok 328)
    ns: dict = {"re": re}
    try:
        agac = __import__("ast").parse(TR_BUYUK_AD.read_text(encoding="utf-8"))
        fn = [n for n in agac.body if getattr(n, "name", None) == "kapsayici_blok"]
        exec(compile(__import__("ast").Module(body=fn, type_ignores=[]), str(TR_BUYUK_AD), "exec"), ns)
    except (OSError, SyntaxError):
        pass
    kapsayici_blok = ns.get("kapsayici_blok")
    if kapsayici_blok is None:
        bulgu.append("T1 `tr_buyuk_ad_guard.kapsayici_blok` okunamadı — kapsayıcı yolu ölçülemedi")

    def t1_aday(kod: str) -> bool:
        m = re.search(r"\bText\(", kod)
        if not m:
            return False
        arg = re.sub(r'"(?:[^"\\]|\\.)*"', '""', kod[m.start():])
        return bool(T1_AD.search(arg)) and "buyukHarf(" not in arg and "AppLocale.t(" not in arg

    t1_rol = 0
    t1_gorulen: set[tuple[str, str]] = set()
    for q in sorted((KOK / "CryptoHighway").rglob("*.swift")):
        rel = str(q.relative_to(KOK))
        L = q.read_text(encoding="utf-8").split("\n")
        adaylar: dict[int, str] = {}
        for i, s in enumerate(L):
            if s.lstrip().startswith("//"):
                continue
            kod = s.split("//")[0]
            if t1_aday(kod):
                zincir, j = kod, i + 1
                while j < len(L) and j < i + 8 and L[j].strip().startswith("."):
                    zincir += L[j].split("//")[0]
                    j += 1
                if T1_ROL.search(zincir[re.search(r"\bText\(", zincir).start():]):
                    adaylar[i] = "rol"
            r = T1_ROL.search(kod)
            if r:
                t1_rol += 1
                b = kapsayici_blok(L, i, r.start()) if kapsayici_blok else None
                if b:
                    for j in range(b[0], b[1] + 1):
                        if not L[j].lstrip().startswith("//") and t1_aday(L[j].split("//")[0]):
                            adaylar.setdefault(j, "kapsayıcı")
        for i, yol in sorted(adaylar.items()):
            anahtar = (rel, L[i].strip())
            if anahtar in T1_ISTISNA:
                t1_gorulen.add(anahtar)
                continue
            bulgu.append(f"T1 kasa yolunda katalog adı [{yol}] {rel}:{i + 1} «{L[i].strip()[:80]}» — "
                         f"metni `RDLBuyukMetin` ile rolden önce `buyukHarf(.dil)` büyüt")
    for anahtar in sorted(set(T1_ISTISNA) - t1_gorulen):
        bulgu.append(f"T1 istisna bayat: {anahtar[0]} «{anahtar[1]}» artık aday değil — istisnayı sil")
    kasa = KASA.read_text(encoding="utf-8") if KASA.is_file() else ""
    if not re.search(r"struct\s+RDLBuyukMetin\s*:\s*View\b", kasa):
        bulgu.append("T2 `RDLBuyukMetin` yok (RDLKasa.swift) — kasa yolunda tek bileşen")
    elif not re.search(r"Text\(verbatim:\s*metin\.buyukHarf\(\.dil\)\)\.appBuyukHarf\(nil\)", kasa):
        bulgu.append("T2 `RDLBuyukMetin` metni `buyukHarf(.dil)` ile büyütüp `.appBuyukHarf(nil)` ile kasayı kapatmıyor")

    # V1
    for ad, sayi, alt in (("Fire rolü TR değer", fire_tr, 3000), ("Fire rolü EN değer", fire_en, 3000),
                          ("katalog", len(katalog), 40), ("karar", len(karar), 10),
                          ("TR değer", len(tr_deger), 3000), ("EN değer", len(en_deger), 3000),
                          ("N4 saklı dosya", n4_dosya, 1000), ("KARAR 57 sözü", len(k57_kume), 60),
                          ("T1 büyük harfli rol satırı", t1_rol, T1_ESIK)):
        if sayi < alt:
            bulgu.append(f"V1 VAKUM {ad} {sayi} < {alt}")

    kanonik = "\n".join(katalog) + "\n--\n" + "\n".join(karar)
    imza = hashlib.sha256(kanonik.encode("utf-8")).hexdigest()[:16]
    if imza != LISTE_IMZASI:
        bulgu.append(f"L5 liste imzası {imza} ≠ LISTE_IMZASI {LISTE_IMZASI} — liste değişti: imzayı bilerek "
                     f"güncelle ve RN `src/sk/harf` aynı baytı alsın")
    ozet = (f"katalog {len(katalog)} söz = Server {len(server_soz)} ({srv.name}) · karar {len(karar)} · "
            f"sha256 {imza} · çapa {sayac['capa']} · söz sınavı {sayac['p2']} · TR {len(tr_deger)} değer "
            f"({sayac['tr_degisen']} kelime düzeyinde değişti) · EN {len(en_deger)} · Fire rolü TR {fire_tr} · EN {fire_en} "
            f"değer + çapa {len(FIRE_CAPA)} · T1 {t1_rol} kasalı rol satırı, istisna {len(T1_ISTISNA)}")
    if bulgu:
        print(f"🔴 ingilizce_soz_323_guard: {len(bulgu)} bulgu [{ozet}]")
        for b in bulgu[:60]:
            print("   ·", b)
        if len(bulgu) > 60:
            print(f"   … +{len(bulgu) - 60}")
        return 1
    print(f"✅ ingilizce_soz_323_guard: İngilizce söz yerelsiz, Türkçe söz TR kuralıyla, noktalı İ İngilizce sözde 0, Fire rolü tek söz [{ozet}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())

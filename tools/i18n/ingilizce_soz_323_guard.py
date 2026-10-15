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
  L2 KARAR — `karar` = `KARAR_SOZLERI` (bayt bayt); katalog ∩ karar = ∅;
     KARAR 57 sözleri (Keyboard · Quantum · Reforge) katalog ∪ karar içinde.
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
  R1 FIRE ROLÜ (KARAR 107 · Blok 323 eki, orkestra 571a6c0f) — Fire Master'ın
     biriktirdiği birim EN "fire stack(s)" · TR «fire yığını». TR değerlerde
     (tr.lproj tablo · ContentPacks TR tablo · SK Bilgi `icerik-tr` JSON)
     «ateş yığını / alev yükü / alev yığını» 0; EN değerlerde (en.lproj tablo ·
     `KunyeMetin.enYedek` · SK Bilgi `icerik` JSON) "flame stack" 0. Çapalar
     bayt bayt: `loadout.dial.fire` TR «FIRE YIĞINI» · `kunye.effect.FIRE_MASTER`
     TR/EN (EN yedek aynası dahil). «köz/alev» renk ve Streak rolü ayrı roldür.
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
KARAR_SOZLERI: dict[str, str] = {
    "Ancient": "KARAR 110 (e) basamak adı («ANCİENT» 0)",
    "Daily": "KARAR 60 (Daily Streak)",
    "Founder": "KARAR 59 (l)",
    "Fun": "KARAR 23 (b) (Fun/Ranked)",
    "Mugetsu": "KARAR 105 (a) (LFA zirve derecesi)",
    "Paragon": "KARAR 110 (e) basamak adı",
    "PnL": "KARAR 110 (c)",
    "Primal": "KARAR 110 (e) basamak adı",
    "Ranked": "KARAR 23 (b) (Fun/Ranked)",
    "Standard": "KARAR 110 (e) basamak adı",
    "Streak": "KARAR 60 (Daily Streak · STREAK)",
    "Vested": "KARAR 57 (c)",
    "Vesting": "KARAR 57 (c)",
}
KARAR57 = ("Keyboard", "Quantum", "Reforge")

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
    ortak = sorted(ks & set(karar))
    if ortak:
        bulgu.append(f"L2 iki dizide birden: {ortak} (bir sözün tek evi var)")
    for w in KARAR57:
        if w not in ks and w not in karar:
            bulgu.append(f"L2 KARAR 57 sözü listede yok: {w}")

    kume = {w.lower() for w in katalog + karar}

    def listede(tok: str) -> bool:
        t = tok.replace("İ", "I").lower()
        return t in kume or (len(t) > 2 and t.endswith("s") and t[:-1] in kume)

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

    # V1
    for ad, sayi, alt in (("Fire rolü TR değer", fire_tr, 3000), ("Fire rolü EN değer", fire_en, 3000),
                          ("katalog", len(katalog), 40), ("karar", len(karar), 10),
                          ("TR değer", len(tr_deger), 3000), ("EN değer", len(en_deger), 3000)):
        if sayi < alt:
            bulgu.append(f"V1 VAKUM {ad} {sayi} < {alt}")

    kanonik = "\n".join(katalog) + "\n--\n" + "\n".join(karar)
    imza = hashlib.sha256(kanonik.encode("utf-8")).hexdigest()[:16]
    ozet = (f"katalog {len(katalog)} söz = Server {len(server_soz)} ({srv.name}) · karar {len(karar)} · "
            f"sha256 {imza} · çapa {sayac['capa']} · söz sınavı {sayac['p2']} · TR {len(tr_deger)} değer "
            f"({sayac['tr_degisen']} kelime düzeyinde değişti) · EN {len(en_deger)} · Fire rolü TR {fire_tr} · EN {fire_en} "
            f"değer + çapa {len(FIRE_CAPA)}")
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

#!/usr/bin/env python3
"""
TR BÜYÜK AD — İngilizce kalan adın TR yereliyle büyütülmesi (sk-dil-2, 2026-09-30)

═══ BULGU ════════════════════════════════════════════════════════════════
`sk-dil-tarama` karesi (`IOS-dil/karne/dil/activity-sonra-tr.png`): TR dilde
Activity başlığı "ACTİVİTY", üst şerit "ONLİNE". Kök: büyük harf ROLE
bağlıdır (`rdlYazi(.bolum|.satir|…)`, `appBuyukHarf()`, `buyukHarf(.dil)`)
ve uygulama yereliyle yapılır — Türkçe metin için doğru ("BİLDİRİMLER"),
ama TR'de İngilizce KALAN kelime için yanlış: `i → İ`. İki kaynak:
  · koddaki ham literal (`router.pageTitle = "Activity"`,
    `metricCol(label: "online")`) — çevrilmemiş VE yanlış büyütülmüş;
  · TR tablosunda İngilizce adı küçük harfle taşıyan değer
    (`page.highwayPass` = "Highway Pass" → "HİGHWAY PASS").

═══ YASA ═════════════════════════════════════════════════════════════════
Büyük harf rolü altında TR'de İngilizce kelime küçük `i` taşımaz. Ya TR
karşılığı yazılır (sözcükse) ya da ad ise tabloda/kodda BÜYÜK harfle
saklanır ("ACTIVITY", "HIGHWAY PASS", "İlk STRIKE") — büyük `I` her
yerelde `I` kalır.

═══ DENETİMLER ═══════════════════════════════════════════════════════════
  K1 TABLO DEĞERİ — büyük harf bağlamında çözülen anahtarın TR değerinde,
     EN değerinde de AYNEN geçen, küçük `i` taşıyan ASCII kelime. EN çoğulu
     (söz + s/es) da aynı söz sayılır (onay 74 §D-3: TR «her relic» ↔ EN
     "earned relics" eşleşmiyordu → ekranda «RELİC» görülmedi).
  K2 HAM LİTERAL — büyük harf bağlamındaki ham (anahtar olmayan) literalde
     küçük `i` taşıyan kelime. Üç yol: `Text(…)` zinciri · sayfa başlığı
     (`.pageTitle(…)` / `router.pageTitle = …` → `PageTitleView.appBuyukHarf`)
     · parametreyle taşınan etiket (`func f(label:)` içinde `Text(label)` +
     büyük harf rolü → çağrı yerindeki `label: "…"`).
  V  VAKUM — büyük harf bağlamı ≥ 500 · çözülen anahtar ≥ 400 · sayfa
     başlığı kaynağı ≥ 40 · parametre yolu ≥ 80 · kapsayıcı ≥ 4 · bileşen
     biçimi ≥ 12 (dedektör körleşirse düşer).

  K3 KAPSAYICI (sk-dil-3) — rol bir `{…}` bloğuna bağlıysa
     (`HStack { … }.rdlYazi(.satir)`, `.overlay {…}` atlanarak) `.textCase`
     ORTAMDIR: bloğun içindeki her literal/anahtar yargılanır.
  K4 ORTAK BİLEŞEN (sk-dil-3) — parametre yolu bileşenin parametreyi çizdiği
     her biçimi tanır: `Text(p)` · `Text(verbatim: p)` ·
     `Text(LocalizedStringKey(p))` · `Text(AppLocale.t(p))`; rol bir ifadeyle
     gelebilir (`.rdlYazi(buyuk ? .kartBasligi : .rozet)`,
     `.appBuyukHarf(.uppercase)`). Çağrı yerinde YALNIZ o parametrenin değeri
     okunur (satırın kalanı başka parametredir).
     Ölçüm (taban `4e6228de` üstünde): eski nöbet 0, genişletilmiş nöbet 3 —
     `SettingsSectionTitle(title: "Visuals" | "Account & Security" |
     "Legal & Policies")`; üçü de nokta-anahtara bağlandı.

  K5 İFADE KAYNAĞI (sk-tr-terim-buyuk, 2026-10-08; kare
     `IOS-k6-birlesim-6/karne/cekmece-gorev/`: ajan çipleri TR'de "BRİEF" ·
     "MY POSİTİON") — değer literal değil ifadedir; kaynağı AYNI DOSYADA
     çözülür: `ForEach(Self.T) { x in … x.alan }` + `[(alan: String, …)]` ya da
     `[Tip(alan: "…")]` tablosu · `x.rawValue` + `enum E: String` (ham değeri
     yazılmayan durumun ham değeri ADIDIR: `case bushido` → BUSHİDO) ·
     `Self.D[k] ?? …` + `["K": "…"]` sözlüğü · `Self.alan` statik literal.
     Parametre kaydı üçlünün else dalını da tanır (`Text(c ? t(…)\n : ad)`).
     Ölçüm (taban 136c2ff5): 9 bulgu — ajan çipi 2 · IdentitySet 2 ·
     StreakHub kademe 3 · Terminal pazar adı 2; hepsi BÜYÜK saklandı ya da
     `.buyukHarf(.kod)`. Elle bulunan, nöbetin görmediği 2: `SKOrs*`
     `kademeAdi(…)` dönüşü (başka dosyanın tablosu) → `.kod`.

═══ KÖR NOKTA — YAZILI ═══════════════════════════════════════════════════
  · Kapsayıcı tespiti satır tabanlıdır: alıcı `}` ile bitmeli; tek satırda
    `VStack { Text(a) }.rdlYazi(.satir)` biçimi de tutulur, ama rolü bir
    değişkende saklayıp (`let stil = …; x.rdlYazi(stil)`) uygulayan yer
    görülmez (ölçüldü 10-01: 0 yer).
  · Dinamik anahtar (`kok + ".title"`) çözülmez (ölçüldü 09-30: KeyNetwork ·
    RecordHall `.title` değerlerinin hepsi Türkçe büyük harf).
  · Sunucudan gelen metin (model üyesi) — `strings_doctor` C14'ün alanı.
  · K5 yalnız aynı dosyada çözer: başka dosyadaki tablodan dönen fonksiyon
    (`SKKlavyeMerdiveni.kademeAdi`), birden çok atlamalı ifade ve
    interpolasyon içindeki çağrı görülmez (10-08 Explore süpürmesi 25 ifade
    yüzeyini elle izledi: 2 bulgu, ikisi düzeltildi).

MUTASYON: `tr_buyuk_ad_mutasyon.py`.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
LOC = KOK / "CryptoHighway/Localization"
KAYNAK = KOK / "CryptoHighway"

SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)
BUYUK = re.compile(r"\.rdlYazi\(\.(?:bolum|satir|eylem|etiket|rozet|dugme|tus|istem)\)"
                   r"|\.appBuyukHarf\(\s*\)|buyukHarf\(\.dil\)"
                   # sk-dil-3 — ROL BİR İFADEYLE GELİR: `.rdlYazi(buyuk ? .kartBasligi : .rozet)`
                   # dallardan biri kasalıysa bağlamdır; `.appBuyukHarf(.uppercase)` açık argümanla.
                   r"|\.rdlYazi\([^)\n]*\?[^)\n]*\.(?:bolum|satir|eylem|etiket|rozet|dugme|tus|istem)\b"
                   r"|\.appBuyukHarf\([^)\n]*\.uppercase")
# Parametre yolu: büyük harf rolü altındaki `Text(p)` · `Text(verbatim: p)` ·
# `Text(LocalizedStringKey(p))` · `Text(AppLocale.t(p))` — ortak bileşenin
# kendi parametresini çizdiği her biçim (sk-dil-3: `SettingsSectionTitle`
# `Text(LocalizedStringKey(title)).appBuyukHarf()` ilk biçimle görünmüyordu).
# `RDLBuyukMetin(p)` (iOS Blok 328, katalog adı) aynı yoldan büyütür.
# `RDLCarpanliMetin(p)` (K6 · I-K6-7) metni uygulama yereliyle KENDİSİ büyütür
# (`buyukHarf(.dil)`): aynı TR i → İ sorusu, aynı yol.
TEXT_PARAM = re.compile(r"\b(?:Text|RDLCarpanliMetin|RDLBuyukMetin)\(\s*(?:verbatim:\s*)?(?:LocalizedStringKey\(\s*|AppLocale\.t\(\s*)?"
                        r"([a-z][A-Za-z0-9_]*)\s*\)")
TERNER_DAL = re.compile(r"^\s*:\s*([a-z][A-Za-z0-9_]*)\s*\)\s*$")
# K6 ANAHTAR PARAMETRESİ (2026-11-02, TR Train kökü «DAİLY STREAK»): bileşen anahtarı isteğe bağlı parametreyle alır
# ve içeride çözer — `Text(dilAnahtari.map { AppLocale.t($0, value: metin) } ?? metin)` (SKYuzeyEtiketi · SKYuzeyKarti).
# Çağrı yerindeki ANAHTAR (`dilAnahtari: "sk.train.etiket.seri"`) yargılanır; yedek metin anahtar varken çizilmez.
ANAHTAR_PARAM = re.compile(r"\bText\(\s*([a-z][A-Za-z0-9_]*)\.map \{ AppLocale\.t\(\$0, value: ([a-z][A-Za-z0-9_]*)\) \} \?\? \2\s*\)")
LITERAL = re.compile(r'"((?:[^"\\]|\\.)*)"')
NOKTA = re.compile(r"[a-zA-Z0-9_]+(?:\.[a-zA-Z0-9_]+)+")
KELIME = re.compile(r"[A-Za-z]+")
GERI = 16   # büyük harf modifier'ından geriye bakılan satır
# sk-dil-3 ölçümü (2026-10-01): 7 kapsayıcı bağlam (bağımsız sayımla aynı) ·
# 160 parametre yolu · 27 bileşen biçimi (LSK/AppLocale/verbatim). Eşik ≈ yarısı.
KAPSAYICI_ESIK = 4
PARAMETRE_ESIK = 80
BILESEN_BICIMI_ESIK = 12
# K5 ölçümü (sk-tr-terim-buyuk, 2026-10-08, taban 136c2ff5): ifade yolu 60 ·
# kaynağa çözülen 5 · `enum …: String` 135. Eşik ≈ yarısı.
IFADE_ESIK = 30
IFADE_COZULEN_ESIK = 3
ENUM_ESIK = 70

# TR'de de sözcük olan ASCII kelimeler: TR yereliyle büyütülmesi DOĞRUDUR.
ISTISNA_KELIME = {
    "Terminal": "TR sözcüğü (terminal) — `page.terminal` TR'de TERMİNAL doğru Türkçe",
}


# ── K5 · İFADE KAYNAĞI ─────────────────────────────────────────────────────
IFADE = re.compile(r"[A-Za-z_]\w*(?:\.[A-Za-z_]\w*)+")
# `Self.adlar[s] ?? s` — sözlük alt simgesi (yedeği ne olursa olsun) → "adlar[]".
SOZLUK_DEGER = re.compile(r"((?:Self\.)?\w+\[)[^\]]*\](?:\s*\?\?.*)?")
IFADE_TEXT = re.compile(r"\b(?:Text|RDLCarpanliMetin|RDLBuyukMetin)\(\s*(?:verbatim:\s*)?(" + IFADE.pattern + r")\s*\)")


def dengeli_govde(t: str, a: int, ac: str, kap: str) -> str:
    """`t[a]` açılış parantezi → dengeli gövde (dize içi sayılmaz)."""
    derin, tirnak, j = 0, False, a
    while j < len(t):
        ch = t[j]
        if tirnak:
            if ch == "\\":
                j += 2
                continue
            if ch == '"':
                tirnak = False
        elif ch == '"':
            tirnak = True
        elif ch == ac:
            derin += 1
        elif ch == kap:
            derin -= 1
            if derin == 0:
                return t[a + 1:j]
        j += 1
    return t[a + 1:]


def ust_duzey_bol(s: str) -> list:
    """Virgülle böl — parantez/dize içindeki virgül sayılmaz."""
    parca, derin, tirnak, bas, j = [], 0, False, 0, 0
    while j < len(s):
        ch = s[j]
        if tirnak:
            if ch == "\\":
                j += 2
                continue
            if ch == '"':
                tirnak = False
        elif ch == '"':
            tirnak = True
        elif ch in "([{":
            derin += 1
        elif ch in ")]}":
            derin -= 1
        elif ch == "," and derin == 0:
            parca.append(s[bas:j])
            bas = j + 1
        j += 1
    parca.append(s[bas:])
    return [x.strip() for x in parca if x.strip()]


def enum_ham_degerleri(dosyalar) -> dict:
    """`enum E: String { case a, b = "x" }` → {E: ["a", "x"]} (ham değer
    yazılmayan durumun ham değeri durumun ADIDIR — `case bushido` → "bushido")."""
    out = {}
    for p in dosyalar:
        t = re.sub(r"//.*$", "", p.read_text(encoding="utf-8"), flags=re.M)
        for m in re.finditer(r"\benum\s+(\w+)\s*:\s*String\b[^{]*\{", t):
            govde = dengeli_govde(t, m.end() - 1, "{", "}")
            derin, degerler = 0, []
            for s in govde.split("\n"):
                if derin == 0 and re.match(r"\s*case\s", s):
                    for oge in ust_duzey_bol(re.sub(r"^\s*case\s+", "", s)):
                        lm = re.fullmatch(r'(\w+)\s*=\s*"((?:[^"\\]|\\.)*)"', oge)
                        if lm:
                            degerler.append(lm.group(2))
                        elif re.fullmatch(r"`?\w+`?", oge):
                            degerler.append(oge.strip("`"))
                derin += s.count("{") - s.count("}")
            out.setdefault(m.group(1), degerler)
    return out


def ifade_kaynagi(t: str, ifade: str, enumlar: dict) -> list:
    """İfadenin aynı dosyadaki kaynağı → [(kaynak adı, literal)].

    · `x.rawValue` — `x`in türü dosyada yazılı (`x: E` · `x: E?` ·
      `ForEach(E.allCases…) { x in`) ve `E` bir `enum …: String` → ham değerler.
    · `x.alan` — `ForEach(Self.T…) { x in` / `ForEach(T…) { x in` ve `T` dosyada
      `[(alan: String, …)] = [ … ]` tablosu → tablodaki o sütunun literalleri.
    · `x.alan` — `T: [Tip] = [Tip(alan: "…"), …]` yapı tablosu → o argüman.
    · `D[k]` (`Self.adlar[s] ?? s`) — `let D = ["K": "…"]` sözlüğünün değerleri.
    · `Self.alan` — `static let alan = "…"`.
    """
    t = re.sub(r"//.*$", "", t, flags=re.M)
    if ifade.endswith("["):
        # `D[k]` — `let D = ["K": "değer", …]` sözlüğünün DEĞERLERİ.
        ad = ifade[:-1].split(".")[-1]
        dm = re.search(r"(?:let|var)\s+" + ad + r"(?:\s*:\s*\[[^\]=]*\])?\s*=\s*\[", t)
        if not dm:
            return []
        out = []
        for oge in ust_duzey_bol(dengeli_govde(t, dm.end() - 1, "[", "]")):
            vm = re.fullmatch(r'"(?:[^"\\]|\\.)*"\s*:\s*"((?:[^"\\]|\\.)*)"', oge)
            if vm:
                out.append((f"{ad}[]", vm.group(1)))
        return out
    parca = ifade.split(".")
    taban, alan = parca[-2], parca[-1]
    if alan == "rawValue":
        tm = (re.search(r"\b" + taban + r"\s*:\s*\[?([A-Z]\w*)\??", t)
              or re.search(r"ForEach\(\s*([A-Z]\w*)\.allCases[^{\n]*\{\s*" + taban + r"\s+in", t))
        if tm and tm.group(1) in enumlar:
            return [(f"{tm.group(1)}.rawValue", v) for v in enumlar[tm.group(1)]]
        return []
    if taban == "Self":
        sm = re.search(r"static\s+(?:let|var)\s+" + alan + r'(?:\s*:\s*String)?\s*=\s*"((?:[^"\\]|\\.)*)"', t)
        return [(f"Self.{alan}", sm.group(1))] if sm else []
    fm = re.search(r"ForEach\(\s*(?:Self\.)?(\w+)[^{\n]*\{\s*" + taban + r"\s+in", t)
    if not fm:
        return []
    tablo = fm.group(1)
    dm = re.search(r"(?:let|var)\s+" + tablo + r"\s*:\s*\[\(([^\]]*?)\)\]\s*=\s*\[", t)
    if not dm:
        # `T: [Tip] = [ Tip(alan: "…", …), … ]` — yapı kurucusu tablosu.
        sm = re.search(r"(?:let|var)\s+" + tablo + r"\s*:\s*\[(\w+)\]\s*=\s*\[", t)
        if not sm:
            return []
        out = []
        for oge in ust_duzey_bol(dengeli_govde(t, sm.end() - 1, "[", "]")):
            if oge.startswith(sm.group(1) + "("):
                for arg in ust_duzey_bol(oge[len(sm.group(1)) + 1:oge.rfind(")")]):
                    am = re.fullmatch(alan + r'\s*:\s*"((?:[^"\\]|\\.)*)"', arg)
                    if am:
                        out.append((f"{tablo}.{alan}", am.group(1)))
        return out
    etiketler = [x.split(":")[0].strip() for x in ust_duzey_bol(dm.group(1))]
    if alan not in etiketler:
        return []
    k = etiketler.index(alan)
    out = []
    for satir in ust_duzey_bol(dengeli_govde(t, dm.end() - 1, "[", "]")):
        if satir.startswith("("):
            ogeler = ust_duzey_bol(satir[1:satir.rfind(")")])
            if k < len(ogeler):
                lm = re.fullmatch(r'"((?:[^"\\]|\\.)*)"', re.sub(r"^\w+:\s*", "", ogeler[k]))
                if lm:
                    out.append((f"{tablo}.{alan}", lm.group(1)))
    return out


def tablolar():
    en, tr = {}, {}
    for dil, hedef in (("en", en), ("tr", tr)):
        for p in sorted((LOC / f"{dil}.lproj").glob("*.strings")):
            for m in SATIR.finditer(p.read_text(encoding="utf-8")):
                hedef[m.group(1)] = m.group(2)
    return en, tr


def enterpolasyonsuz(s: str) -> str:
    out, i = [], 0
    while i < len(s):
        if s.startswith("\\(", i):
            i, derin = i + 2, 1
            while i < len(s) and derin:
                derin += {"(": 1, ")": -1}.get(s[i], 0)
                i += 1
            out.append(" ")
            continue
        out.append(s[i])
        i += 1
    return "".join(out).replace("\\n", " ")


def i_kelimeleri(metin: str, en_deger=None) -> list:
    ws = [w for w in KELIME.findall(enterpolasyonsuz(metin)) if "i" in w and w not in ISTISNA_KELIME]
    if en_deger is not None:
        ev = set(KELIME.findall(enterpolasyonsuz(en_deger)))
        # Onay 74 §D-3: EN çoğulu da aynı sözdür — TR "relic" ↔ EN "relics" (KARAR 57 d: TR'de İngilizce
        # söze ek yok, çoğul EN'de kalır). `IngilizceSozler.iceriyor` kuralı gibi: söz + s / es.
        ws = [w for w in ws if w in ev or w + "s" in ev or w + "es" in ev]
    return ws


def literaller(kod: str):
    for m in LITERAL.finditer(kod):
        once = kod[:m.start()]
        if re.search(r"value:\s*$", once):
            continue          # `t(key, value: "EN yedek")` — ekrana TR değeri gider
        if re.search(r"(systemName|named|forKey|Image)\s*:?\s*\(?\s*$", once):
            continue
        yield m.group(1)


def arguman_degeri(kalan: str) -> str:
    """`par: <değer>, öteki: …)` → `<değer>` (dize ve iç parantez dengeli)."""
    derin, tirnak, j = 0, False, 0
    while j < len(kalan):
        ch = kalan[j]
        if tirnak:
            if ch == "\\":
                j += 2
                continue
            if ch == '"':
                tirnak = False
        elif ch == '"':
            tirnak = True
        elif ch in "([{":
            derin += 1
        elif ch in ")]}":
            if derin == 0:
                return kalan[:j]
            derin -= 1
        elif ch == "," and derin == 0:
            return kalan[:j]
        j += 1
    return kalan


def kapsayici_blok(satirlar, i, sutun):
    """Büyük harf niteleyicisi bir `{…}` bloğuna mı bağlı? → (ilk, son) | None.

    Niteleyici zincirini geriye yürür (`.` ile başlayan satırlar; içinde
    blok açan niteleyici — `.overlay { … }` — bütünüyle atlanır), alıcının
    son satırına varır. Alıcı `}` ile bitiyorsa parantez dengesiyle bloğun
    açılışı bulunur. Dize içi parantez sayılmaz.
    """
    def kod(j):
        return re.sub(r'"(?:[^"\\]|\\.)*"', '""', satirlar[j].split("//")[0])

    def acilis(son):
        derin = 0
        for j in range(son, max(-1, son - 400), -1):
            t = kod(j) if j != son else kod(j)
            for ch in reversed(t):
                if ch == "}":
                    derin += 1
                elif ch == "{":
                    derin -= 1
                    if derin == 0:
                        return j
        return None

    on = kod(i)[:sutun].rstrip()
    if on.lstrip() and not on.lstrip().startswith("."):
        alici, j = on, i
    else:
        j = i - 1
        while j >= 0:
            t = kod(j).strip()
            if not t:
                j -= 1
                continue
            if t.startswith("."):
                j -= 1
                continue
            if t.startswith("}"):
                a = acilis(j)
                if a is not None and kod(a).strip().startswith("."):
                    j = a - 1          # niteleyici bloğu (`.overlay {`) — alıcı yukarıda
                    continue
            break
        if j < 0:
            return None
        alici = kod(j).rstrip()
    if not alici.endswith("}"):
        return None
    a = acilis(j)
    return (a, j) if a is not None and a < j else None


def main() -> int:
    en, tr = tablolar()
    dosyalar = sorted(KAYNAK.rglob("*.swift"))
    kirmizi: dict = {}
    baglam = cozulen = sayfa = kapsayici = 0
    parametreler = []   # (fonksiyon/yapı adı, parametre)
    ifadeler = []       # K5 — (dosya, yer, ifade, yol)
    ifade_cozulen = 0

    def yargila(lit, yer, yol):
        nonlocal cozulen
        if NOKTA.fullmatch(lit):
            if lit in tr:
                cozulen += 1
                w = i_kelimeleri(tr[lit], en.get(lit, ""))
                if w:
                    kirmizi[(yer, lit)] = f"K1 · {yer} [{yol}] {lit} = \"{tr[lit]}\"  ← {' '.join(w)}"
            return
        if lit.endswith(".") or lit.startswith("."):
            return            # dinamik anahtar öneki/soneki (`kok + ".title"`)
        w = i_kelimeleri(lit)
        if w:
            kirmizi[(yer, lit)] = f"K2 · {yer} [{yol}] \"{lit[:60]}\"  ← {' '.join(w)}"

    bilesen_bicimi = set()   # Text(LSK(p)) · Text(AppLocale.t(p)) · Text(verbatim: p)
    anahtar_parametresi = set()   # K6 — Text(p.map { AppLocale.t($0, value: q) } ?? q)

    def parametre_kaydet(satirlar, j, kod):
        # K5 — üçlünün else dalı `Text(kosul ? AppLocale.t(…)\n : ad)`: parametre
        # kendi satırında Text'i kapatır (SKPazarKarti `ad`, sk-tr-terim-buyuk).
        tm = TERNER_DAL.match(kod)
        if tm and j > 0 and re.search(r"\bText\([^\n]*\?", satirlar[j - 1]):
            for k in range(j, -1, -1):
                fm = re.search(r"\bfunc\s+([A-Za-z0-9_]+)\s*\(|\bstruct\s+([A-Za-z0-9_]+)", satirlar[k])
                if fm:
                    parametreler.append((fm.group(1) or fm.group(2), tm.group(1)))
                    break
        for m in ANAHTAR_PARAM.finditer(kod):
            for k in range(j, -1, -1):
                fm = re.search(r"\bfunc\s+([A-Za-z0-9_]+)\s*\(|\bstruct\s+([A-Za-z0-9_]+)", satirlar[k])
                if fm:
                    parametreler.append((fm.group(1) or fm.group(2), m.group(1)))
                    bilesen_bicimi.add((fm.group(1) or fm.group(2), m.group(1)))
                    anahtar_parametresi.add((fm.group(1) or fm.group(2), m.group(1)))
                    break
        for m in TEXT_PARAM.finditer(kod):
            for k in range(j, -1, -1):
                fm = re.search(r"\bfunc\s+([A-Za-z0-9_]+)\s*\(|\bstruct\s+([A-Za-z0-9_]+)", satirlar[k])
                if fm:
                    parametreler.append((fm.group(1) or fm.group(2), m.group(1)))
                    if re.search(r"LocalizedStringKey\(|AppLocale\.t\(|verbatim:", m.group(0)):
                        bilesen_bicimi.add((fm.group(1) or fm.group(2), m.group(1)))
                    break

    for p in dosyalar:
        rel = p.relative_to(KOK)
        satirlar = p.read_text(encoding="utf-8").split("\n")
        for i, s in enumerate(satirlar):
            if s.lstrip().startswith("//") or not BUYUK.search(s):
                continue
            baglam += 1
            # ── KAPSAYICI (sk-dil-3) — kural bir `{…}` bloğuna bağlıysa
            #    (`HStack { Text(a); Text(b) }.rdlYazi(.satir)`) `.textCase`
            #    ORTAMDIR: bloğun İÇİNDEKİ her Text büyür. Eski tarama en yakın
            #    `Text(`te duruyor, kardeşleri görmüyordu.
            blok = kapsayici_blok(satirlar, i, BUYUK.search(s).start())
            if blok:
                kapsayici += 1
                for j in range(blok[0], blok[1] + 1):
                    kod = satirlar[j].split("//")[0]
                    for lit in literaller(kod):
                        yargila(lit, f"{rel}:{j + 1}", "kapsayıcı")
                    parametre_kaydet(satirlar, j, kod)
                continue
            for j in range(i, max(-1, i - GERI), -1):
                kod = satirlar[j].split("//")[0]
                for lit in literaller(kod):
                    yargila(lit, f"{rel}:{j + 1}", "rol")
                parametre_kaydet(satirlar, j, kod)
                for m in IFADE_TEXT.finditer(kod):
                    ifadeler.append((p, f"{rel}:{j + 1}", m.group(1), "rol"))
                if re.search(r"\bText\(|\bRDLCarpanliMetin\(|\bRDLBuyukMetin\(|Label\(|Button\(", kod):
                    break

    # Parametre yolu yalnız çağrısı bir literal/anahtar TAŞIYANLAR için anlamlı.
    parametre_yolu = 0
    for p in dosyalar:
        rel = p.relative_to(KOK)
        for i, s in enumerate(p.read_text(encoding="utf-8").split("\n")):
            if s.lstrip().startswith("//"):
                continue
            kod = s.split("//")[0]
            m = re.search(r"pageTitle(?:\s*=\s*|\()(.*)", kod)
            if m and "func " not in kod:
                sayfa += 1
                for lit in literaller(m.group(1)):
                    yargila(lit, f"{rel}:{i + 1}", "sayfa başlığı")
            for ad, par in set(parametreler):
                if re.search(r"\b" + ad + r"\(", kod):
                    pm = re.search(r"\b" + par + r":\s*(.*)", kod)
                    if pm:
                        parametre_yolu += 1
                        # Yalnız O parametrenin değeri (ilk üst-düzey `,`/`)`a kadar):
                        # satırın kalanı (`a11y: "…"`) başka parametredir — ölçüldü
                        # sk-dil-3, `zoneButton(sub:)` satırındaki a11y anahtarı sızıyordu.
                        deger = arguman_degeri(pm.group(1))
                        for lit in literaller(deger):
                            yargila(lit, f"{rel}:{i + 1}", f"{ad}({par}:)")
                        im = IFADE.fullmatch(deger.strip()) or SOZLUK_DEGER.fullmatch(deger.strip())
                        if im:
                            ifadeler.append((p, f"{rel}:{i + 1}", im.group(1) if im.re is SOZLUK_DEGER
                                             else im.group(0), f"{ad}({par}:)"))

    # ── K6 ANAHTAR PARAMETRESİ İZİ (2026-11-02) — `SKYuzeyEtiketi(metin: etiket, dilAnahtari: anahtar)` gibi
    #    çağrıda anahtar bir DEĞİŞKENSE bir düzey izlenir: (a) sarmalayan `func f(_ e: String, _ a: String …)`
    #    parametresiyse aynı dosyadaki `f(…)` çağrılarının o konumdaki/etiketteki literali; (b) sarmalayan yapının
    #    saklı özelliğiyse (`let dilAnahtari: String?`) her dosyadaki `Yapi(… dilAnahtari: "…")` literali.
    k6_iz = 0
    for p in dosyalar:
        rel = p.relative_to(KOK)
        metin_p = p.read_text(encoding="utf-8")
        satirlar_p = metin_p.split("\n")
        for i, s_ in enumerate(satirlar_p):
            kod = s_.split("//")[0]
            for ad, par in anahtar_parametresi:
                m = re.search(r"\b" + ad + r"\([^\n]*\b" + par + r":\s*([a-z][A-Za-z0-9_]*)\s*[,)]", kod)
                if not m:
                    continue
                degisken = m.group(1)
                for k in range(i, -1, -1):
                    fm = re.search(r"\bfunc\s+([A-Za-z0-9_]+)\s*\(", satirlar_p[k])
                    sm = re.search(r"\bstruct\s+([A-Za-z0-9_]+)", satirlar_p[k])
                    if fm:
                        imza = dengeli_govde(satirlar_p[k], satirlar_p[k].index("(", fm.start()), "(", ")")
                        parametreler_f = ust_duzey_bol(imza)
                        for n, pr in enumerate(parametreler_f):
                            pm = re.match(r"(?:([_A-Za-z][A-Za-z0-9_]*)\s+)?([a-z][A-Za-z0-9_]*)\s*:", pr)
                            if not pm or pm.group(2) != degisken:
                                continue
                            dis = pm.group(1) or pm.group(2)
                            for cm in re.finditer(r"\b" + fm.group(1) + r"\(", metin_p):
                                if re.match(r"\s*func\b", metin_p[max(0, cm.start() - 5):cm.start()]) or metin_p[max(0, cm.start() - 5):cm.start()].endswith("func "):
                                    continue
                                argler = ust_duzey_bol(dengeli_govde(metin_p, cm.end() - 1, "(", ")"))
                                arg = None
                                if dis == "_":
                                    arg = argler[n] if n < len(argler) else None
                                else:
                                    arg = next((x.split(":", 1)[1] for x in argler if x.startswith(dis + ":")), None)
                                for lit in literaller(arg or ""):
                                    k6_iz += 1
                                    yargila(lit, f"{rel}:{metin_p[:cm.start()].count(chr(10)) + 1}", f"{fm.group(1)}→{ad}({par}:)")
                        break
                    if sm:
                        if re.search(r"\b(?:let|var)\s+" + degisken + r"\s*:", metin_p):
                            for q in dosyalar:
                                qm = q.read_text(encoding="utf-8")
                                for cm in re.finditer(r"\b" + sm.group(1) + r"\(", qm):
                                    argler = ust_duzey_bol(dengeli_govde(qm, cm.end() - 1, "(", ")"))
                                    for x in argler:
                                        if x.startswith(degisken + ":"):
                                            for lit in literaller(x.split(":", 1)[1]):
                                                k6_iz += 1
                                                yargila(lit, f"{q.relative_to(KOK)}:{qm[:cm.start()].count(chr(10)) + 1}",
                                                        f"{sm.group(1)}→{ad}({par}:)")
                        break

    # ── K5 İFADE KAYNAĞI (sk-tr-terim-buyuk) — değer bir literal değil bir
    #    ifadedir (`cip.etiket`, `set.rawValue`); kaynağı aynı dosyadaki
    #    sabit tablo ya da `enum …: String`in ham değeridir.
    enumlar = enum_ham_degerleri(dosyalar)
    for p, yer, ifade, yol in ifadeler:
        kaynaklar = ifade_kaynagi(p.read_text(encoding="utf-8"), ifade, enumlar)
        if kaynaklar:
            ifade_cozulen += 1
        for kaynak, lit in kaynaklar:
            if NOKTA.fullmatch(lit):
                # K6 (2026-11-02): ifade bir KATALOG ANAHTARINA çözüldü (`Self.dilAnahtari` = "sk.cip.train") —
                # anahtarın kendisi değil, TR değeri yargılanır (anahtar adı ekranda çizilmez).
                if lit in tr:
                    w = i_kelimeleri(tr[lit], en.get(lit, ""))
                    if w:
                        kirmizi[(yer, lit)] = f"K6 · {yer} [{yol}] {ifade} ← {kaynak} {lit} = \"{tr[lit]}\"  ← {' '.join(w)}"
                continue
            w = i_kelimeleri(lit)
            if w:
                kirmizi[(yer, lit)] = (f"K5 · {yer} [{yol}] {ifade} ← {kaynak} \"{lit[:50]}\"  "
                                       f"← {' '.join(w)}")

    vakum = []
    if baglam < 500:
        vakum.append(f"büyük harf bağlamı {baglam} (≥ 500)")
    if cozulen < 400:
        vakum.append(f"çözülen anahtar {cozulen} (≥ 400)")
    if sayfa < 40:
        vakum.append(f"sayfa başlığı kaynağı {sayfa} (≥ 40)")
    if parametre_yolu < PARAMETRE_ESIK:
        vakum.append(f"parametre yolu {parametre_yolu} (≥ {PARAMETRE_ESIK})")
    if len(bilesen_bicimi) < BILESEN_BICIMI_ESIK:
        vakum.append(f"bileşen biçimi {len(bilesen_bicimi)} (≥ {BILESEN_BICIMI_ESIK}) — "
                     "`Text(LocalizedStringKey(p))` yolu körleşti")
    if k6_iz < 5:   # ölçüm 2026-11-02: 6 (SKTrainKoku sayac ×3 · SKLaunchDetayi · sarmalayıcı yapılar)
        vakum.append(f"K6 anahtar parametresi izi {k6_iz} (≥ 5) — sarmalayıcı yolu körleşti")
    if kapsayici < KAPSAYICI_ESIK:
        vakum.append(f"kapsayıcı bağlam {kapsayici} (≥ {KAPSAYICI_ESIK})")
    if len(ifadeler) < IFADE_ESIK or ifade_cozulen < IFADE_COZULEN_ESIK or len(enumlar) < ENUM_ESIK:
        vakum.append(f"ifade yolu {len(ifadeler)} (≥ {IFADE_ESIK}) · çözülen {ifade_cozulen} "
                     f"(≥ {IFADE_COZULEN_ESIK}) · String enum {len(enumlar)} (≥ {ENUM_ESIK}) — K5 kör")
    if vakum:
        print("🔴 VAKUM: " + " · ".join(vakum) + " — dedektör kör")
        return 1

    if kirmizi:
        for s in sorted(kirmizi.values()):
            print(f"  · {s}")
        print(f"🔴 TR BÜYÜK AD — {len(kirmizi)} bulgu: TR'de İngilizce kelime TR yereliyle "
              f"büyütülüyor (i → İ). TR karşılığını yaz ya da adı BÜYÜK harfle sakla.")
        return 1
    print(f"✅ TR BÜYÜK AD TEMİZ — {baglam} büyük harf bağlamı · {cozulen} çözülen anahtar · "
          f"{sayfa} sayfa başlığı · {parametre_yolu} parametre yolu · {kapsayici} kapsayıcı · "
          f"{len(bilesen_bicimi)} bileşen biçimi · "
          f"{len(ifadeler)} ifade yolu ({ifade_cozulen} kaynağa çözüldü) · "
          f"{len(ISTISNA_KELIME)} gerekçeli istisna kelime")
    return 0


sys.exit(main())

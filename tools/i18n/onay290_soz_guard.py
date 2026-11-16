#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — Onay 290 · iOS söz dilimi (2026-11-16, dal sk-x340-sayi-sayac)

Kaynak: `DENETIM-TR-ONAY-290.md` «Kesin baytlar» + «Uygulama» (2) · (3b) · (4) iOS sütunu + NOT-5 · NOT-9.

  B  BAYT — anahtarın EN ve TR değeri okurun kesin baytı (sha256[:12]); EN yedek tablosu olan tabloda
     yedek ≡ EN tablo.
  C  CARAVAN (2 · X339): resmi raf kartının rozeti sunucu kodunu (`ResmiHat` = EQUIPMENT | DOCTRINE) ham
     basmaz — `SKCaravanOfficial.hatRozeti` iki kodu `SKCoin` anahtarına eşler, bilinmeyen kodda ham değer;
     kart rozeti `hatRozeti(satir.line)`. Yan bulgu (NOT-11 (5)): `SK/**`'da «OFFLINE» rozeti anahtarsız
     literal değil — var olan `sk.rozet.cevrimdisi` (TR «ÇEVRİMDIŞI»).
  P  PAKET (3b · X341 b iOS yarısı): KEYS kaynak cümlesinde mod adı «Ranked» (plan § 0.3: Play/Craft → Fun/Ranked);
     `SKPaket` tablolarında «Craft» / «Play» 0; paket hatası ekranda `paket.hata.keysKapali` + boşluk + (3b-2)
     birleşik baytı (okurun «ekranda» sha'sı, iki dil) ve birleştiren kod yerinde.
  E  EMİR ÇİPİ (4 · X337 a): Pro emir sayfasının cüzdan çipi değer + etiket aynı satırda, değerden sonra
     (`trade.sheet.free` «%@ free» / «%@ serbest», bayt `SKCoin` `coin.elde.kullanilabilir` ile aynı); aynı
     metin `accessibilityLabel`; cüzdan okunmadıysa «—» tek başına (etiket çizilmez).
  V  VAKUM — kaynaklar okunur; okunamayan = 🔴 (bakamadım ≠ temiz).

Koşum: python3 tools/i18n/onay290_soz_guard.py · Mutasyon: `onay290_soz_mutasyon.py` (SK_ONAY290_KOK=<kopya>).
"""
from __future__ import annotations

import hashlib
import os
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from kaynak import strings_kayitlari  # noqa: E402

KOK = Path(os.environ.get("SK_ONAY290_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
LOC = UYG / "Localization"

# (kalem, tablo, anahtar, EN sha256[:12], TR sha256[:12], EN yedek dosyası | None)
BAYTLAR = [
    ("2-E", "SKCoin", "caravan.resmi.hat.ekipman", "9c1bc9516ab0", "b1182bda74c7", "SK/Coin/SKCoinMetin.swift"),
    ("2-D", "SKCoin", "caravan.resmi.hat.doktrin", "8282ffeb8bb2", "38812f4880c4", "SK/Coin/SKCoinMetin.swift"),
    ("3b-1", "SKPaket", "paket.keys.kaynak.kazanilir", "dfa015ab47c1", "2f49a626e402", "SK/Paket/SKPaketMetin.swift"),
    ("3b-2", "SKPaket", "paket.keys.kaynak.kazanilmaz", "e4699dc24eec", "68a64968134e", "SK/Paket/SKPaketMetin.swift"),
    ("4", "Localizable", "trade.sheet.free", "adb17cb5999e", "2d35fca1aa16", None),
]
EMIR = UYG / "NewComponents" / "Terminal" / "LongShortSheet" / "LongShortSheet.swift"
# (3b) ekranda: keysKapali + " " + kazanilmaz
EKRAN_3B = {"en": "8b72c61e307d", "tr": "c8d066a6436a"}
PAKET_METIN = UYG / "SK" / "Paket" / "SKPaketMetin.swift"

CARAVAN = UYG / "SK" / "Ekranlar" / "SKCaravanOfficial.swift"


def sha(s: str) -> str:
    return hashlib.sha256(s.encode("utf-8")).hexdigest()[:12]


def kod(src: str) -> str:
    src = re.sub(r"/\*[\s\S]*?\*/", "", src)
    return "\n".join(s if s.find("//") < 0 else s[: s.find("//")] for s in src.split("\n"))


def main() -> int:
    yasa: dict[str, list[str]] = {"B": [], "C": [], "P": [], "E": [], "V": []}

    def oku(p: Path) -> str:
        try:
            return p.read_text(encoding="utf-8")
        except OSError as e:
            yasa["V"].append(f"okunamadı: {p.relative_to(KOK) if p.is_relative_to(KOK) else p} ({e})")
            return ""

    tablolar: dict = {}

    def tablo(dil: str, ad: str) -> dict:
        if (dil, ad) not in tablolar:
            t = oku(LOC / f"{dil}.lproj" / f"{ad}.strings")
            tablolar[(dil, ad)] = strings_kayitlari(t) if t else {}
        return tablolar[(dil, ad)]

    # ── B · kesin baytlar ────────────────────────────────────────────────
    for kalem, ad, anahtar, en_sha, tr_sha, yedek in BAYTLAR:
        en, tr = tablo("en", ad).get(anahtar), tablo("tr", ad).get(anahtar)
        if en is None or tr is None:
            yasa["B"].append(f"({kalem}) {ad}.{anahtar}: EN/TR tabloda yok")
            continue
        if sha(en) != en_sha:
            yasa["B"].append(f"({kalem}) {anahtar} EN «{en}» sha {sha(en)} ≠ {en_sha}")
        if sha(tr) != tr_sha:
            yasa["B"].append(f"({kalem}) {anahtar} TR «{tr}» sha {sha(tr)} ≠ {tr_sha}")
        if yedek:
            y = oku(UYG / yedek)
            m = re.search(r'"' + re.escape(anahtar) + r'":\s*"((?:[^"\\]|\\.)*)"', y)
            if not m:
                yasa["B"].append(f"({kalem}) {anahtar}: EN yedekte ({yedek}) yok")
            elif m.group(1) != en:
                yasa["B"].append(f"({kalem}) {anahtar}: EN yedek «{m.group(1)}» ≠ EN tablo «{en}»")

    # ── C · Caravan resmi raf rozeti ──────────────────────────────────────
    c = kod(oku(CARAVAN))
    fn = re.search(r"static func hatRozeti\(_ line: String\) -> String \{(.*?)\n    \}", c, re.S)
    if not fn:
        yasa["C"].append("SKCaravanOfficial.hatRozeti yok (raf kodu ham basılıyor)")
    else:
        g = fn.group(1)
        for kodu, anahtar in (("EQUIPMENT", "caravan.resmi.hat.ekipman"), ("DOCTRINE", "caravan.resmi.hat.doktrin")):
            if not re.search(rf'case "{kodu}":\s*return SKCoinMetin\.t\("{re.escape(anahtar)}"\)', g):
                yasa["C"].append(f"hatRozeti {kodu} → {anahtar} eşlemesi yok")
        if not re.search(r"default:\s*return line\b", g):
            yasa["C"].append("hatRozeti bilinmeyen kodda ham değeri döndürmüyor")
    if "SKRozet(metin: Self.hatRozeti(satir.line)" not in c:
        yasa["C"].append("resmi raf kartının rozeti hatRozeti(satir.line) değil")
    if re.search(r"SKRozet\(metin:\s*satir\.line\b", c):
        yasa["C"].append("resmi raf rozeti yine ham `satir.line`")
    sk_dosya = sorted((UYG / "SK").rglob("*.swift"))
    if len(sk_dosya) < 200:
        yasa["V"].append(f"SK Swift dosyası {len(sk_dosya)} < 200")
    literal = []
    for p in sk_dosya:
        for m in re.finditer(r'SKRozet\(metin:\s*"OFFLINE"', kod(p.read_text(encoding="utf-8", errors="ignore"))):
            literal.append(str(p.relative_to(UYG)))
    if literal:
        yasa["C"].append("«OFFLINE» rozeti anahtarsız literal (sk.rozet.cevrimdisi kullan): " + ", ".join(literal))
    if tablo("tr", "Localizable").get("sk.rozet.cevrimdisi") != "ÇEVRİMDIŞI":
        yasa["C"].append("sk.rozet.cevrimdisi TR «ÇEVRİMDIŞI» değil")

    # ── P · KEYS kaynak cümlesi (3b) ─────────────────────────────────────
    for dil, beklenen in EKRAN_3B.items():
        tb = tablo(dil, "SKPaket")
        if not tb:
            yasa["V"].append(f"{dil} SKPaket tablosu boş")
            continue
        for a, d in tb.items():
            if re.search(r"\b(Craft|Play)\b", d):
                yasa["P"].append(f"{dil} SKPaket {a}: eski mod adı «{d}»")
        ekran = tb.get("paket.hata.keysKapali", "") + " " + tb.get("paket.keys.kaynak.kazanilmaz", "")
        if sha(ekran) != beklenen:
            yasa["P"].append(f"{dil} paket hatası ekranda «{ekran}» sha {sha(ekran)} ≠ {beklenen}")
    pm = kod(oku(PAKET_METIN))
    if 't("paket.hata.keysKapali") + " " + keysKaynak(kazanilir: false)' not in pm:
        yasa["P"].append("paket hatası birleşimi (keysKapali + boşluk + kazanilmaz) yerinde değil")
    if re.search(r'"paket\.[^"]+":\s*"[^"]*\b(Craft|Play)\b', pm):
        yasa["P"].append("SKPaketMetin EN yedekte eski mod adı")

    # ── E · emir sayfası cüzdan çipi (4) ─────────────────────────────────
    for dil in ("en", "tr"):
        a, b = tablo(dil, "Localizable").get("trade.sheet.free"), tablo(dil, "SKCoin").get("coin.elde.kullanilabilir")
        if a is None or a != b:
            yasa["E"].append(f"{dil} trade.sheet.free «{a}» ≠ SKCoin coin.elde.kullanilabilir «{b}» (aynı rol, aynı söz)")
    e = kod(oku(EMIR))
    m = re.search(r"let serbestMetni = userVM\.wallet\.map \{(.*?)\} \?\? ZeroLaw\.unknownTight", e, re.S)
    if not m:
        yasa["E"].append("cüzdan çipi `serbestMetni` (wallet varsa etiketli, yoksa «—» tek başına) yok")
    elif not re.search(r'AppLocale\.t\("trade\.sheet\.free",\s*P1XSymbol\.dolar\(\$0\.marketAvailableBalance', m.group(1)):
        yasa["E"].append("cüzdan çipi değeri `trade.sheet.free` kalıbına (değerden sonra etiket) girmiyor")
    if "Text(serbestMetni)" not in e or ".accessibilityLabel(serbestMetni)" not in e:
        yasa["E"].append("çip metni / VoiceOver etiketi `serbestMetni` değil")
    if re.search(r"Text\(userVM\.wallet\.map \{ P1XSymbol\.dolar\(\$0\.marketAvailableBalance", e):
        yasa["E"].append("etiketsiz eski çip geri döndü")

    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        for k, v in kirmizi.items():
            for s in v:
                print(f"{k} {s}")
        print(f"🔴 onay290_soz: {sum(len(v) for v in kirmizi.values())} ihlal")
        return 1
    print(f"✅ onay290_soz: B {len(BAYTLAR)} kesin bayt (EN+TR+yedek) · C rozet EQUIPMENT/DOCTRINE → TEÇHİZAT/DOKTRİN, OFFLINE literali 0 ({len(sk_dosya)} SK dosyası) · P KEYS «Ranked» + ekranda 2 dil · E çip «%@ free / %@ serbest» + VoiceOver")
    return 0


if __name__ == "__main__":
    sys.exit(main())

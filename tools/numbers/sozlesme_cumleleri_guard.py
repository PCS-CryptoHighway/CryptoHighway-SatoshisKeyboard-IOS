#!/usr/bin/env python3
"""
SÖZLEŞME CÜMLELERİ NÖBETİ — derin yüzeylerde KALICI, iki dilde, coachmark dışında (anayasa 'sıralama satılmaz' kuralı · anayasa 'sözleşme TR + coachmark dışı' kuralı, 2026-09-10)

═══ NİYE VAR ════════════════════════════════════════════════════════════════
Anayasa iki cümle sınıfını "kalıcı" ister ve 2026-08-25 denetimi ikisini de
KISMEN buldu: (0020) "sıralama satılmaz" cümlesi derin oyuncu yüzeylerinde
durmalı — cümle vardı ama hiçbir kapı varlığını çivilemiyordu; (0022) kaldıraç
sözleşmesi ve klavye sözleşmesi TR'de de olmalı ve coachmark DIŞINDA da
anlatılmalı — TR vardı ama silinirse strings_doctor C5 yalnız "bilgilendirir",
"coachmark dışında" yarısını hiçbir mekanizma ölçmüyordu.

═══ YASALAR ═════════════════════════════════════════════════════════════════
  Y1  Her sözleşme anahtarı EN ve TR tablosunda VAR, boş değil, iki dilde
      birebir aynı değil (çeviri yapılmış).
  Y2  Her anahtar coachmark/tutorial DIŞINDA en az bir Swift dosyasından
      `AppLocale.t("<anahtar>")` ile ÇAĞRILIYOR (yorumlar sökülerek) — sözlükte
      durup ekrana çıkmayan cümle "kalıcı" değildir.
  Y3  VAKUM: tablo okunamaz ya da anahtar listesi < 4 ise ölçüm yok.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
TABLOLAR = {
    "en": KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}
# anahtar → (hangi kural, çağıran dosyanın adında geçmesi BEKLENEN kök)
ANAHTARLAR = {
    "vip.guardrail": "anayasa 'sıralama satılmaz' kuralı",
    "leaderboard.self.unlisted.body": "anayasa 'sıralama satılmaz' kuralı",
    "trade.leverage.contract": "anayasa 'sözleşme TR + coachmark dışı' kuralı",
    "trade.keyboard.required.title": "anayasa 'sözleşme TR + coachmark dışı' kuralı",
}
COACHMARK = re.compile(r"coachmark|tutorial", re.I)
STRINGS = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')


def yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)


def tablo(p: Path) -> dict:
    t = {}
    for satir in p.read_text(encoding="utf-8").splitlines():
        m = STRINGS.match(satir)
        if m:
            t[m.group(1)] = m.group(2)
    return t


def main() -> int:
    if len(ANAHTARLAR) < 4:
        print("🔴 VAKUM: anahtar listesi < 4"); return 2
    for p in TABLOLAR.values():
        if not p.exists():
            print("🔴 VAKUM: sözlük yok — %s" % p.name); return 2
    en, tr = tablo(TABLOLAR["en"]), tablo(TABLOLAR["tr"])
    if len(en) < 1000 or len(tr) < 1000:
        print("🔴 VAKUM: tablo çözülemedi (EN %d · TR %d)" % (len(en), len(tr))); return 2
    cagiranlar = {k: [] for k in ANAHTARLAR}
    tarama = 0
    for f in KAYNAK.rglob("*.swift"):
        if any(part.startswith(".") for part in f.parts):
            continue
        tarama += 1
        s = yorumsuz(f.read_text(encoding="utf-8", errors="replace"))
        for k in ANAHTARLAR:
            if ('AppLocale.t("%s"' % k) in s and not COACHMARK.search(f.name):
                cagiranlar[k].append(f.name)
    if tarama < 300:
        print("🔴 VAKUM: %d Swift dosyası tarandı (< 300)" % tarama); return 2
    ihlal = []
    for k, kural in ANAHTARLAR.items():
        e, t = en.get(k), tr.get(k)
        if not e or not e.strip():
            ihlal.append("Y1 %s `%s` EN'de yok/boş" % (kural, k))
        if not t or not t.strip():
            ihlal.append("Y1 %s `%s` TR'de yok/boş — TR oyuncu sözleşmeyi okumaz" % (kural, k))
        elif e and e == t:
            ihlal.append("Y1 %s `%s` TR = EN (çeviri yok)" % (kural, k))
        if not cagiranlar[k]:
            ihlal.append("Y2 %s `%s` coachmark dışında hiçbir yüzeyden çağrılmıyor — sözlükte duran cümle kalıcı değildir" % (kural, k))
    if ihlal:
        print("🔴 SÖZLEŞME CÜMLELERİ: %d ihlal" % len(ihlal))
        for s in ihlal:
            print("   ✕ %s" % s)
        return 1
    print("✅ SÖZLEŞME CÜMLELERİ KALICI — %d anahtar iki dilde, coachmark dışında çağrılıyor (%s) · %d dosya tarandı"
          % (len(ANAHTARLAR), "; ".join("%s←%s" % (k.split(".")[-1], ",".join(sorted(set(v)))) for k, v in cagiranlar.items()), tarama))
    return 0


sys.exit(main())

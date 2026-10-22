#!/usr/bin/env python3
"""
TR ETİKET KOPYASI — mutasyon sınavı (sk-dil-tarama, 2026-09-30)
  nöbet: tools/i18n/tr_etiket_kopyasi_guard.py

  M1 · TR rozeti yine "TRIAL" (efsane karesindeki hâl)          → E3 kırmızı
  M2 · TR seçici başlığı yine "KEYBOARD & MASTER" ("&" bağlaç)  → E3 kırmızı
  M3 · TR bölüm başlığı yine "KEYBOARDS"                        → E3 kırmızı
  M4 · SK tablosunda (SKArena) TR'ye EN kısa etiket kopyası     → E3 kırmızı
  M5 · TR'den bir `sk.*` anahtarı silinir                       → E1 kırmızı
  M6 · `chat.block.done` iki tablodan da silinir (ham anahtar)  → E2 kırmızı
  M7 · stringsdict TR'den bir anahtar düşer                     → E1 kırmızı
  M8 · kanonik ad listesi budanır                               → VAKUM
  M9 · E3 karar satırı susturulur                               → VAKUM
  M10 · KARAR 60 ifadesi yalnız "Daily Streak"i örter ("Daily Bonus") → E3 kırmızı
  M11 · tutmayan ayna istisnası (dil-rol: sözlük boş doğdu)      → BAYAT kırmızı
  KONTROL · TR'ye kanonik ad kopyası ("Keyboard") eklenir       → yeşil

Yedek DİSKTE (`tools/i18n/.mutasyon-tr-etiket/`) + SHA karşılaştırması.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
LOC = IOS / "CryptoHighway/Localization"
TR = LOC / "tr.lproj/Localizable.strings"
EN = LOC / "en.lproj/Localizable.strings"
TR_ARENA = LOC / "tr.lproj/SKArena.strings"
TR_DICT = LOC / "tr.lproj/Localizable.stringsdict"
KANON = IOS / "tools/i18n/kanonik_ad_guard.py"
NOBET = IOS / "tools/i18n/tr_etiket_kopyasi_guard.py"
YEDEK = IOS / "tools/i18n/.mutasyon-tr-etiket"
DOSYALAR = [TR, EN, TR_ARENA, TR_DICT, KANON, NOBET]


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    satirlar = (p.stdout + p.stderr).strip().splitlines()
    return p.returncode, (satirlar[-1] if satirlar else "").strip()[:110]


def degis(p, eski, yeni):
    s = p.read_text(encoding="utf-8")
    assert s.count(eski) >= 1, "çıpa yok: %r" % eski[:70]
    p.write_text(s.replace(eski, yeni, 1), encoding="utf-8")


def ilk_dict_anahtari():
    import re
    return re.search(r"^\t<key>([^<]+)</key>\s*\n\t<dict>", TR_DICT.read_text(encoding="utf-8"), re.M).group(1)


def arena_ek(p):
    s = p.read_text(encoding="utf-8")
    p.write_text(s + '\n"arena.mutasyon.etiket" = "WINNERS";\n', encoding="utf-8")


MUTASYONLAR = [
    ("M1 rozet TRIAL", TR, '"sk.ors.rozet.trial" = "DENEME";', '"sk.ors.rozet.trial" = "TRIAL";'),
    # iOS Blok 137 (Server 128 aynası, KARAR 57 d): çapalar TR klavye sözüne taşındı.
    ("M2 KEYBOARD & MASTER", TR, '"sk.ors.secici.baslik" = "KLAVYE VE MASTER";',
     '"sk.ors.secici.baslik" = "KEYBOARD & MASTER";'),
    ("M3 KEYBOARDS", TR, '"sk.ors.secici.klavyeler" = "KLAVYELER";', '"sk.ors.secici.klavyeler" = "KEYBOARDS";'),
    ("M5 TR anahtar silindi", TR, '"sk.ors.secici.trial" = "Deneme · reforge edilemez";\n', ''),
    # iOS Blok 345: KARAR 103 a/b ile 'Trade' listeden çıktı → çapa yeni ilk satır (17 ad; budanınca 12 < 15).
    ("M8 kanonik liste budandı", KANON, "KANONIK = [\n    'Streak', 'Core', 'Store', 'Quantum', 'LFA',\n",
     "KANONIK = [\n"),
    ("M9 karar satırı susturuldu", NOBET, "            if t is None or t != e:\n", "            if t is None:\n"),
    ("M11 tutmayan ayna istisnası bayat", NOBET, "AYNA_ISTISNASI: dict = {}",
     'AYNA_ISTISNASI: dict = {("Localizable", "sk.train.etiket.seri", "Günlük Streak"): "mutasyon"}'),
]


def main():
    YEDEK.mkdir(parents=True, exist_ok=True)
    # ⚠ yedek adı dil klasörünü taşır: iki `Localizable.strings` aynı yedeğe yazılmasın
    orj = {p: YEDEK / f"{p.parent.name}-{p.name}.orijinal" for p in DOSYALAR}
    for p, o in orj.items():
        shutil.copyfile(p, o)
    ilk = {p: sha(p) for p in DOSYALAR}

    rc, sat = kos()
    print(f"TABAN  rc={rc}  {sat}")
    if rc != 0:
        print("🔴 taban kırmızı — mutasyon anlamsız")
        return 1
    sonuc = []

    def olc(ad, beklenen_kirmizi=True):
        rc, sat = kos()
        ok = (rc != 0) if beklenen_kirmizi else (rc == 0)
        sonuc.append(ok)
        print(f"{'✓' if ok else '✕'} {ad}: rc={rc}  {sat}")

    def geri():
        for p, o in orj.items():
            shutil.copyfile(o, p)

    try:
        for ad, p, eski, yeni in MUTASYONLAR:
            degis(p, eski, yeni)
            olc(ad)
            geri()
        arena_ek(TR_ARENA)
        s = (LOC / "en.lproj/SKArena.strings").read_text(encoding="utf-8")
        (YEDEK / "en-arena").write_text(s, encoding="utf-8")
        en_arena = LOC / "en.lproj/SKArena.strings"
        en_arena.write_text(s + '\n"arena.mutasyon.etiket" = "WINNERS";\n', encoding="utf-8")
        olc("M4 SK tablosunda EN kopya")
        en_arena.write_text(s, encoding="utf-8")
        geri()
        degis(TR, '"chat.block.done" = "Engellendi. Onu bir daha görmeyeceksin.";\n', "")
        degis(EN, '"chat.block.done" = "Blocked. You will not see them again.";\n', "")
        olc("M6 chat.block.done iki tabloda yok")
        geri()
        # E3 yalnız TR=EN çiftine bakar: kanonik ifadenin sözcüğü başka adla iki dilde
        degis(TR, '"sk.ors.rozet.trial" = "DENEME";', '"sk.ors.rozet.trial" = "Daily Bonus";')
        degis(EN, '"sk.ors.rozet.trial" = "TRIAL";', '"sk.ors.rozet.trial" = "Daily Bonus";')
        olc("M10 KARAR 60 ifadesi yalnız Daily Streak'i örter")
        geri()
        k = ilk_dict_anahtari()
        degis(TR_DICT, f"\t<key>{k}</key>", "\t<key>mutasyon.yok</key>")
        olc(f"M7 stringsdict TR'de {k} yok")
        geri()
        s = TR.read_text(encoding="utf-8")
        TR.write_text(s + '\n"sk.ors.defter.klavye.mutasyon" = "Keyboard";\n', encoding="utf-8")
        s2 = EN.read_text(encoding="utf-8")
        EN.write_text(s2 + '\n"sk.ors.defter.klavye.mutasyon" = "Keyboard";\n', encoding="utf-8")
        olc("KONTROL kanonik ad kopyası", beklenen_kirmizi=False)
    finally:
        geri()
        ea = YEDEK / "en-arena"
        if ea.exists():
            (LOC / "en.lproj/SKArena.strings").write_text(ea.read_text(encoding="utf-8"), encoding="utf-8")
    bozuk = [p.name for p in DOSYALAR if sha(p) != ilk[p]]
    if bozuk:
        print("🔴 KAYNAK GERİ KONMADI:", bozuk)
        return 2
    n = sum(sonuc)
    print(f"MUTASYON {n}/{len(sonuc)} doğru · kaynak SHA birebir")
    return 0 if n == len(sonuc) else 1


if __name__ == "__main__":
    raise SystemExit(main())

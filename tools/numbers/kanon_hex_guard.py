#!/usr/bin/env python3
"""
KANON HEX NÖBETİ — palet token'ının hex'i Color.swift DIŞINDA ham yaşamaz (13.2, 2026-09-10)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`#2DD4A8` (marka camgöbeği) ÜÇ mekanizmayla çiziliyordu: `.brand` asset colorset ·
`.brandCyan` token · ham `"2DD4A8"` dizesi (21 dosya: tutorial/onboarding/rozet
verileri). Ölçüldü (2026-09-10): 25 palet token'ının 16'sının hex'i kaynakta
115 kez HAM kopyalanmıştı (F59E0B 13 · 8B5CF6 12 · FFD700 12 · EF4444 11 …).
Token evi TEK, kopyası çok — RDL "renk token'dan gelir" yasası kâğıtta kalıyordu.
Göç: `Color(hex: "X")` → `Color.<token>` · veri dizesi `"X"` → `Color.<token>Hex`.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  Y1  Color.swift'te `Color(hex: "X")` ya da `<ad>Hex = "X"` ile tanımlı her X
      için, Color.swift DIŞINDA (yorum dışı) `"X"`/`"#X"` literali sayısı
      MANDALDIR: taban `kanon_hex_taban.txt`, yalnız DÜŞER (hedef 0).
  Y2  VAKUM: token sayısı < 10 → ölçüm yok.
Yorumlar sökülerek ölçülür.
"""
import os
import re
import sys

IOS = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
KAYNAK = os.path.join(IOS, "CryptoHighway")
COLOR = os.path.join(KAYNAK, "Extensions&Enums", "Color.swift")
# M1-B1 (2026-09-21): KANON ARTIK İKİ DOSYA. `Color.swift` rol → renk der,
# `SKTema.swift` tema → rol der ve dokuz temanın paletini DİZE olarak taşır.
# O dizeler "ham kopya" değil paletin KENDİSİdir; tablo dışında aranırlar,
# tablonun içinde değil. (Palet dosyası bilerek `Color(hex:` ÇAĞIRMAZ —
# çağırsaydı `rdl_token_guard`ın literal mandalı ~130 artardı.)
TEMA = os.path.join(KAYNAK, "Extensions&Enums", "SKTema.swift")
# M1-C3 (2026-09-24): klavye malzemesi aynı sınıftadır — prototipin kademe
# paleti DİZE tablosu (`SKTema` emsali), prototiple `sk_cekirdek_guard`da eşli.
MALZEME = os.path.join(KAYNAK, "SK", "Cekirdek", "SKKlavyeMalzemesi.swift")
# M1-E E-1 süpürme (d): Foundation-only hex taşıyıcı da kanondur — `Color.swift`
# `Color(hex: RenkHex.x)` diye okur; dizenin evi burası, ham kopya değil.
RENKHEX = os.path.join(KAYNAK, "Extensions&Enums", "RenkHex.swift")
TABAN = os.path.join(os.path.dirname(os.path.abspath(__file__)), "kanon_hex_taban.txt")


def yorumsuz(s):
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)


TIRNAKLI_HEX = re.compile(r'"#?([0-9A-Fa-f]{6})(?=")')


# Mandal/taban yazımı yalnız `--yaz` ile; `--ilk-olcum` yalnız olmayan tabanı kurar — süit salt-okur (tools/ortak/yazim_kapisi.py, 2026-11-01).
import os as _os, sys as _sys  # noqa: E401,E402
_sys.path.insert(0, _os.path.join(_os.path.dirname(_os.path.abspath(__file__)), "..", "ortak"))
import yazim_kapisi  # noqa: E402
yazim_kapisi.kur()


def main() -> int:
    if not os.path.isfile(COLOR):
        print("🔴 VAKUM: Color.swift yok"); return 1
    cs = open(COLOR, encoding="utf-8").read()
    hexler = {}
    for ad, hx in re.findall(r'static let (\w+)\s*=\s*Color\(hex: "([0-9A-Fa-f]{6})"\)', cs):
        hexler.setdefault(hx.upper(), ad)
    for ad, hx in re.findall(r'static let (\w+Hex)\s*=\s*"([0-9A-Fa-f]{6})"', cs):
        hexler.setdefault(hx.upper(), ad)
    if os.path.isfile(RENKHEX):
        for ad, hx in re.findall(r'static let (\w+)\s*=\s*"([0-9A-Fa-f]{6})"',
                                  open(RENKHEX, encoding="utf-8").read()):
            hexler.setdefault(hx.upper(), "RenkHex." + ad)
    # Paletin kendi hex'leri: dokuz temanın rol değerleri de kanondur.
    #
    # ⚠ İKİ DEĞER DIŞARIDA: saf beyaz ve saf siyah. Açık temalar zemin olarak
    #   #FFFFFF, Pro kart malzemesi olarak #000000 kullanıyor; bunları palet
    #   kanonu saymak, depodaki HER beyazı "palet hex'inin ham kopyası" ilan
    #   ederdi. Ölçüldü (2026-09-21): tek isabet `LFAPlayView.swift:2214`
    #   ve orada beyaz bir palet rolü DEĞİL, bir çizim rengi. Bir kuralın
    #   kapsamı, yakaladığı ilk yanlış şeyle ölçülür.
    EVRENSEL = {"FFFFFF", "000000"}
    if os.path.isfile(TEMA):
        for rol, hx in re.findall(r'(\w+):\s*"([0-9A-Fa-f]{6})"',
                                  open(TEMA, encoding="utf-8").read()):
            if hx.upper() in EVRENSEL:
                continue
            hexler.setdefault(hx.upper(), "SKTema." + rol)
    if os.path.isfile(MALZEME):
        for rol, hx in re.findall(r'(\w+):\s*"([0-9A-Fa-f]{6})"',
                                  open(MALZEME, encoding="utf-8").read()):
            hexler.setdefault(hx.upper(), "SKKlavyeMalzemesi." + rol)
    if len(hexler) < 10:
        print("🔴 VAKUM: yalnız %d palet hex'i bulundu — ölçüm yok" % len(hexler)); return 1
    ham = []
    for kok, _, ds in os.walk(KAYNAK):
        for d in ds:
            if not d.endswith(".swift"):
                continue
            p = os.path.join(kok, d)
            if os.path.abspath(p) in (os.path.abspath(COLOR), os.path.abspath(TEMA),
                                      os.path.abspath(MALZEME), os.path.abspath(RENKHEX)):
                continue
            for i, l in enumerate(yorumsuz(open(p, encoding="utf-8", errors="replace").read()).split("\n"), 1):
                # Satırdaki tırnaklı hex'ler BİR KEZ toplanır, palete küme olarak
                # sorulur. Eskiden her satır × her palet hex'i ayrı `re.search`
                # idi: 50 milyon çağrı, pre-push'un en yavaş ikinci nöbeti (33 sn,
                # Blok 505). Lookahead kapanış tırnağını tüketmez → bitişik iki
                # dize (`"AAAAAA"BBBBBB"`) eskisi gibi ikisi de sayılır; ekleme
                # sırası paletin sırasıdır → `ham` listesi birebir aynı.
                bulunan = {m.upper() for m in TIRNAKLI_HEX.findall(l)}
                if not bulunan:
                    continue
                for hx, ad in hexler.items():
                    if hx in bulunan:
                        ham.append("%s:%d %s (%s)" % (os.path.relpath(p, KAYNAK), i, hx, ad))
    taban = None
    if os.path.isfile(TABAN):
        for l in open(TABAN, encoding="utf-8"):
            l = l.strip()
            if l and not l.startswith("#"):
                taban = int(l.split()[0]); break
    if taban is None:
        # DENETIM-M1B #41 (M1-E · E-0): taban yoksa YEŞİL DÖNMEZ. Dosya kaybolursa
        # nöbet kendi tabanını yazıp "temiz" diyordu — ölçülemeyen şey geçmiş sayılmaz.
        # İlk ölçüm yalnız açık bayrakla yazılır.
        if "--ilk-olcum" not in sys.argv:
            print("🔴 VAKUM: taban dosyası yok — 'taban yok' yeşil sayılmaz. "
                  "İlk ölçüm yalnız açık bayrakla: python3 tools/numbers/kanon_hex_guard.py --ilk-olcum")
            return 1
        open(TABAN, "w", encoding="utf-8").write(
            "# KANON HEX MANDALI — palet hex'inin Color.swift dışı ham kopyası. İlk ölçüm 2026-09-10.\n"
            "# Yalnız DÜŞER; düşünce aynı commit'te buraya işlenir. Hedef 0.\n%d\n" % len(ham))
        print("ⓘ taban yazıldı: %d ham kopya (ilk ölçüm)" % len(ham)); taban = len(ham)
    if len(ham) > taban:
        print("🔴 KANON HEX: ham kopya ARTTI %d > taban %d — renk token'dan gelir" % (len(ham), taban))
        for h in ham[-8:]:
            print("   ✕ %s" % h)
        return 1
    if len(ham) < taban:
        open(TABAN, "w", encoding="utf-8").write(
            "# KANON HEX MANDALI — palet hex'inin Color.swift dışı ham kopyası.\n"
            "# Yalnız DÜŞER; düşünce aynı commit'te buraya işlenir. Hedef 0.\n%d\n" % len(ham))
        print("✅ TABAN DÜŞÜRÜLDÜ: %d → %d [kanon_hex_taban.txt kilitlendi]" % (taban, len(ham)))
    print("✅ KANON HEX — %d palet hex'i · ham kopya %d (taban %d)" % (len(hexler), len(ham), taban))
    return 0


sys.exit(main())

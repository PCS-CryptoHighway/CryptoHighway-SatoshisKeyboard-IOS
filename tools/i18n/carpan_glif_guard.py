#!/usr/bin/env python3
"""
ÇARPAN GLİFİ NÖBETİ — oyuncuya görünen çarpan sonda ASCII `x` taşır, `×` değil
(KARAR 62 c · RC2-S29; Train P07 sonuç şablonu, 2026-10-08 `sk-train-p07-glif`)

═══ NEDEN ═════════════════════════════════════════════════════════════════
Server Train P07 sonuç şablonu `{{oran}}` / `{{kat}}` yer tutucularını
istemciye bırakır ("Same money, {{oran}} the push."); Server DURUM devri:
"dolduran istemci glifi `x` yazmalı". iOS'ta P07 gövdesi (`SKKalipLikidite`)
bugün TI-0 iskeleti — doldurucu henüz yok. Rol kuralı (plan §0.3): bir örnek →
aynı roldeki her yer. Çarpan rolü iOS'ta Train kalıplarında, Kervan adedinde,
Örs tarifinde, Forge özetinde, kurucu teklifinde ve öğretici dizelerde hâlâ
`×N` / `N×` basıyordu. Bu nöbet rolü kalıpla yakalar; TI-3f P07'yi
doldurduğunda `×` yazarsa kırmızı olur.

KARAR 62 tablosu (KARAR-NOTU-ROL-2 §4 D9): kaldıraç olmayan çarpanlar — adet
`3×` → `3x` · ATR katı `2.5×` → `2,5x` · kombo/zincir/Arcade `×N` → `Nx` —
TR virgül ondalık, sonda ASCII x. **Aritmetik işaret "a × b" değişmez**
(iki yanında boşluk ve iki işlenen: "fiyat × adet", "DROP RATE × STREAK").

═══ YASALAR ═══════════════════════════════════════════════════════════════
  G1 SWIFT DİZESİ — `CryptoHighway/**/*.swift` dize sabitinde (yorum hariç)
     sayıya ya da yer tutucuya yapışık `×`: `×3`, `×%d`, `×\\(n)`, `3×`,
     `%d×`, `\\(n)×`, `%.1f×` → 🔴; birleştirmeyle kurulan `"×" + n` da.
     Doğrusu `SKSayi.carpan(…, dil:)` ya da sonda `x`.
  G2 TABLO DEĞERİ — `Localization/{en,tr}.lproj/*.strings` değerinde aynı
     kalıp → 🔴 (anahtar metin olarak kullanılıyorsa anahtar da G1'e düşer).
  G3 P07 DOLDURUCUSU — `{{oran}}` ya da `{{kat}}` yer tutucusunu Swift'te
     anan her dosya `SKSayi.carpan(` çağırır ve dize sabitinde `×` taşımaz →
     yoksa 🔴. Doldurucu henüz yoksa (TI-3f) satır ⓘ ile söylenir, yeşil
     sayılmaz diye yazılmaz: G1 aynı rolü zaten tüm ağaçta tutar.
  G4 VAKUM — taranan Swift dosyası ≥ 500 ve `.strings` ≥ 4; altı → ⚪ kırmızı
     (keşif bozuk, nöbet sessizce boş geçmez).

İzinli: yorumlar (`//`, `///`, `/* */` satırları), aritmetik "a × b",
`#Preview` / `PreviewProvider` blokları değil — önizleme dizesi de oyuncu
metninin kopyasıdır, onlar da düzeltilir.
"""
import pathlib
import re
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
SWIFT_KOK = KOK / "CryptoHighway"
TABLO_KOK = SWIFT_KOK / "Localization"

DIZE = re.compile(r'"(?:[^"\\]|\\.)*"')
# Sayıya / yer tutucuya yapışık çarpan glifi.
CARPAN = re.compile(
    r'×(?:\d|%|\\\()'              # önde: ×3 · ×%d · ×\(n)
    r'|(?:\d|%[\d.]*[a-z@]|\))×'   # sonda: 3× · %d× · %.1f× · \(n)×
)
# Birleştirmeyle kurulan çarpan: `"×" + sayi` · `sayi + "×"`.
BIRLESIK = re.compile(r'"×"\s*\+|\+\s*"×"')
# P07 sonuç şablonu yer tutucuları (Server `train/dersler/p07.json`).
P07_YER = re.compile(r'\{\{(?:oran|kat)\}\}')


def yorumsuz(satir: str) -> str:
    """`//` yorumunu dize dışındaysa keser."""
    cikti, i, dizede = [], 0, False
    while i < len(satir):
        c = satir[i]
        if dizede:
            cikti.append(c)
            if c == "\\" and i + 1 < len(satir):
                cikti.append(satir[i + 1])
                i += 2
                continue
            if c == '"':
                dizede = False
        else:
            if satir.startswith("//", i):
                break
            cikti.append(c)
            if c == '"':
                dizede = True
        i += 1
    return "".join(cikti)


def swift_ihlalleri():
    ihlal, sayac, p07 = [], 0, []
    for yol in sorted(SWIFT_KOK.rglob("*.swift")):
        sayac += 1
        metin = yol.read_text(encoding="utf-8")
        goreli = yol.relative_to(KOK)
        if P07_YER.search(metin):
            p07.append(goreli)
            if "SKSayi.carpan(" not in metin:
                ihlal.append(f"G3 {goreli} P07 doldurucusu `SKSayi.carpan(` çağırmıyor")
        blok = False
        for no, satir in enumerate(metin.splitlines(), 1):
            s = satir.strip()
            if blok:
                if "*/" in s:
                    blok = False
                continue
            if s.startswith("/*"):
                blok = "*/" not in s
                continue
            kod = yorumsuz(satir)
            if BIRLESIK.search(kod):
                ihlal.append(f"G1 {goreli}:{no} birleştirmeyle çarpan `\"×\" +` → sonda x")
            for dize in DIZE.findall(kod):
                if "×" not in dize:
                    continue
                if CARPAN.search(dize):
                    ihlal.append(f"G1 {goreli}:{no} çarpan `×` → sonda x: {dize[:80]}")
                elif goreli in p07:
                    ihlal.append(f"G3 {goreli}:{no} P07 doldurucusunda `×`: {dize[:80]}")
    return ihlal, sayac, p07


def tablo_ihlalleri():
    ihlal, sayac = [], 0
    satir_re = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
    for dil in ("en", "tr"):
        for yol in sorted((TABLO_KOK / f"{dil}.lproj").glob("*.strings")):
            sayac += 1
            for no, satir in enumerate(yol.read_text(encoding="utf-8").splitlines(), 1):
                m = satir_re.match(satir)
                if m and CARPAN.search(m.group(2)):
                    ihlal.append(f"G2 {yol.relative_to(KOK)}:{no} değer çarpan `×` → sonda x: {m.group(2)[:80]}")
    return ihlal, sayac


def main() -> int:
    s_ihlal, s_say, p07 = swift_ihlalleri()
    t_ihlal, t_say = tablo_ihlalleri()
    if s_say < 500 or t_say < 4:
        print(f"⚪ carpan_glif: VAKUM — Swift {s_say} · .strings {t_say} (keşif bozuk)")
        return 1
    ihlal = s_ihlal + t_ihlal
    if ihlal:
        print(f"🔴 carpan_glif: {len(ihlal)} ihlal (KARAR 62 c — çarpan sonda ASCII x; aritmetik 'a × b' izinli)")
        for i in ihlal:
            print("   " + i)
        return 1
    p07_satiri = f"P07 doldurucusu {len(p07)} dosya, hepsi SKSayi.carpan" if p07 else "ⓘ P07 doldurucusu yok (SKKalipLikidite iskelet, TI-3f)"
    print(f"🟢 carpan_glif: çarpan `×` 0 · {p07_satiri} · Swift {s_say} · .strings {t_say}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

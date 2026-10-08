"""
SK İNŞAATÇI NOTU NÖBETİ — oyuncu ekranına kilometre taşı çizilmez.
(2026-09-22, M1-B düzeltme · orkestra denetimi #20 · #7)

═══ KUSUR NEYDİ ══════════════════════════════════════════════════════════════
SK kabuğunun bekleyen dünyaları oyuncuya "NOT BUILT YET · M1-D" basıyordu;
kapalı çiplerin VoiceOver ipucu "Not built yet · içerik hattı" okuyordu
(İngilizce ipucuna Türkçe iç not). Gerekçe "bu yüzeyi hiçbir oyuncu görmüyor"
idi ve B4'te anahtar canlanınca YANLIŞ oldu. Plan §0.3: *"oyuncu ekranında
inşaatçı notu bulunmaz."*

═══ NE ÖLÇER (yorumlar söküldükten sonra, `CryptoHighway/SK/**.swift`) ═══════
  Y1 · Kilometre taşı / iç not biçimli bir dize (`M1-D`, `M2`, `içerik hattı`,
       `content line`, `NOT BUILT`) YALNIZ `.henuzYok("…")`un yükü olarak
       yaşayabilir. Başka her yerde → kırmızı.
  Y2 · `henuzYok`un yükü HİÇBİR YERDE okunmaz (`henuzYok(let …)`,
       `case let .henuzYok(…)`) — `CryptoHighway/**` tamamında. Yük okunmazsa
       hiçbir `Text`e ya da ipucuna ulaşamaz: yapısal kilit.

⚠ KAPSAM: bu nöbet DİZE ve YAPI ölçer, ekranı değil. Kare kanıtı DURUM'da.
"""
from __future__ import annotations
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
SK = KOK / "CryptoHighway" / "SK"
UYGULAMA = KOK / "CryptoHighway"

# Taş notu: dizenin TAMAMI bir taş (`"M1-D"`, `"M2"`) ya da `· M…` ile biten
# bir ek; ya da iç not sözcükleri. SVG yol verisi (`"M118 348 L150…"`) taş
# DEĞİLDİR — ilk hâl onu da yakaladı (ölçüldü, SKKlavyeDuzeni:189-191).
NOT_DESENI = re.compile(
    r'"(?:[^"\n]*·\s*)?M\d+(?:-[A-Z]\d*)?"'
    r'|"[^"\n]*(?:içerik hattı|content line|NOT BUILT|Not built)[^"\n]*"')
YUK_IZNI = re.compile(r'henuzYok\(\s*$')
YUK_OKUMA = re.compile(r'henuzYok\s*\(\s*(let|var)\b|case\s+(let|var)\s+\.?henuzYok')


def kodu_ayikla(metin: str) -> str:
    """Yorumları söker; dizenin içindeki `//`yi yorum saymaz."""
    cikti, i, n, dizede, blok = [], 0, len(metin), False, 0
    while i < n:
        c = metin[i]
        if dizede:
            cikti.append(c)
            if c == "\\" and i + 1 < n:
                cikti.append(metin[i + 1]); i += 2; continue
            if c == '"':
                dizede = False
            i += 1; continue
        if blok:
            if metin.startswith("/*", i):
                blok += 1; i += 2; continue
            if metin.startswith("*/", i):
                blok -= 1; i += 2; continue
            if c == "\n":
                cikti.append(c)
            i += 1; continue
        if metin.startswith("//", i):
            while i < n and metin[i] != "\n":
                i += 1
            continue
        if metin.startswith("/*", i):
            blok = 1; i += 2; continue
        if c == '"':
            dizede = True
        cikti.append(c); i += 1
    return "".join(cikti)


def sokucu_sinavi() -> str | None:
    ornek = ('let a = "NOT OPEN YET"\n// let b = "NOT BUILT · M1-D"\n'
             '/* "M2" */\nlet c = "x" // "M3"\n.init(ad: "X", hedef: .henuzYok("M4"))\n')
    k = kodu_ayikla(ornek)
    if "M1-D" in k or '"M2"' in k or '"M3"' in k:
        return "körlük — yorumdaki not kod sayıldı"
    if '"NOT OPEN YET"' not in k or '"M4"' not in k:
        return "aşırı sökme — gerçek dize yutuldu"
    return None


def main() -> int:
    sinav = sokucu_sinavi()
    if sinav:
        print(f"🔴 VAKUM — sökücü kendi sınavını geçemedi: {sinav}")
        return 1
    dosyalar = sorted(SK.rglob("*.swift"))
    if len(dosyalar) < 10:
        print(f"🔴 VAKUM — SK altında yalnız {len(dosyalar)} Swift dosyası; yol yanlış.")
        return 1
    ihlal, yuk_sayisi = [], 0
    for f in dosyalar:
        kod = kodu_ayikla(f.read_text(encoding="utf-8"))
        for no, satir in enumerate(kod.splitlines(), 1):
            for m in NOT_DESENI.finditer(satir):
                if YUK_IZNI.search(satir[:m.start()]):
                    yuk_sayisi += 1
                    continue
                ihlal.append(f"Y1 {f.relative_to(KOK)}:{no} → {m.group(0)}")
    for f in sorted(UYGULAMA.rglob("*.swift")):
        kod = kodu_ayikla(f.read_text(encoding="utf-8", errors="ignore"))
        for no, satir in enumerate(kod.splitlines(), 1):
            if YUK_OKUMA.search(satir):
                ihlal.append(f"Y2 {f.relative_to(KOK)}:{no} → henuzYok'un yükü okunuyor")
    # 🔁 VAKUM ÇAPASI (TI-0 2026-10-08): son taş notları — Train › Lessons
    #   rayının dört `henuzYok("content line")`ı — gerçek köke bağlandı; diskte
    #   yük 0 artık HEDEFİN kendisidir, körlük değil. Körlüğü dedektörün kendi
    #   sınavı ölçer: bilinen yük sayılmalı, bilinen ihlal yakalanmalı.
    yuk_ornek = '.init(ad: "X", hedef: .henuzYok("content line")),'
    ihlal_ornek = 'Text("NOT BUILT · M1-D")'
    yuk_gorur = any(YUK_IZNI.search(yuk_ornek[:m.start()]) for m in NOT_DESENI.finditer(yuk_ornek))
    ihlal_gorur = any(not YUK_IZNI.search(ihlal_ornek[:m.start()]) for m in NOT_DESENI.finditer(ihlal_ornek))
    if not (yuk_gorur and ihlal_gorur):
        print("🔴 VAKUM — dedektör kendi sınavını geçemedi (bilinen yük ya da ihlal görülmedi).")
        return 1
    if ihlal:
        print("🔴 SK İNŞAATÇI NOTU — oyuncu metnine kilometre taşı/iç not ulaşabiliyor:")
        for h in ihlal:
            print(f"   ✕ {h}")
        return 1
    print(f"✅ SK İNŞAATÇI NOTU: {len(dosyalar)} SK dosyası · {yuk_sayisi} taş notu "
          f"yalnız `henuzYok` yükünde · yük hiçbir yerde okunmuyor · dedektör sınavı geçti")
    return 0


sys.exit(main())

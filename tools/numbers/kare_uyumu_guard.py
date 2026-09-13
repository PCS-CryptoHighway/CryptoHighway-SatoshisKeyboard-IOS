#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — KARE UYUMU (G-serisi · GÖRSEL AUTHENTICITY'nin ilk aleti)

═══ NEDEN VAR ══════════════════════════════════════════════════════════════
The Reader, 2026-09-13:

    "bro geçip gittiğin mesela equip.png görüyorum ekranda sen orada
     authenticity görüyor musun o kadar kopuk ki görsel deneyim. renk bile
     tutmuyor renk dedim diye sadece rengi dönüştürüp geçme ben true
     authenticity istiyorum pixel pixel her yere gir çık ... baştan sonra
     kopuk bir deneyim veriyor."

Bugüne kadarki authenticity ailesi (A1–A7) **VERİYİ** ölçüyordu: sahte veri,
sessiz düşüş, ham kayıt, ayna ayrışması. Hepsi doğruydu ve hiçbiri
**DENEYİMİ** ölçmüyordu. Oyuncu ekrana baktığında "bu oyun kendini biliyor
mu" sorusunun cevabını renkten, ritimden, kap dilinden alır — veriden değil.

⚠ VE BU ARAÇ TAM OLARAK NEYİ ÖLÇTÜĞÜNÜ SÖYLER: "renk bile tutmuyor" cümlesi
öznel. Ölçülebilir hâli şu: **bir karede kaç ayrı TASARIM RENGİ ailesi var,
o aileler RDL kanonunda mı, ve bu ekran oyunun geri kalanıyla aynı dili mi
konuşuyor?** Başka hiçbir şeyi ölçtüğünü iddia etmez (bkz. §KÖR NOKTA).

═══ 🔴 ÖLÇÜM ALETİNİN KENDİSİ BİR KEZ REDDEDİLDİ ═══════════════════════════
İlk yazımda her piksel doğrudan token'a mesafeyle karşılaştırılıyordu ve
`#187564` gibi onlarca renk "KANON DIŞI" çıkıyordu. Ölçüm gösterdi ki bunlar
kanon renginin **saydamlıkla zemine karışmış** hâli:

    ölçülen = α·token + (1−α)·zemin

yani ölçülen renk, ZEMİN ile TOKEN arasındaki DOĞRU PARÇASI üstünde durur.
Doğrudan mesafe bu yolu göremez ⇒ her yumuşak kenar, her `%40 opacity`
gölge, her gradyan "ihlal" sayılırdı. **Ayırt etmeyen alet süstür**
(hüküm 21.143). Bu yüzden sınıflandırma artık bir İZDÜŞÜMDÜR: ölçülen renk
o doğru parçasına ne kadar yakınsa o kadar "o token'ın bir tonu"dur.

Ve hue kovaları da kaldırıldı: bir turkuazın 150°/165°/180° kovalarına
dağılması dört ayrı aksan DEĞİL, bir ailenin kenar yumuşatmasıdır. Aile
artık KANON TOKEN'IN KENDİSİDİR.

═══ YASALAR ════════════════════════════════════════════════════════════════
  G1  AKSAN SAYISI       Bir karede baskın renk AİLESİ `TAVAN_AKSAN`ı
                         aşamaz. Aşan kare göze "kopuk" gelir.
  G2  KANON ÜYELİĞİ      Hiçbir baskın renk, kanon tokenlerinden hiçbirinin
                         zemin-üstü tonu olamayacak kadar uzak olamaz.
                         Uzaksa: ekrana ELLE boyanmış bir renktir.
  G3  YABANCI AKSAN      Bir karede baskın olup oyunun geri kalanında
                         (> `KOMSU` kare) hiç görünmeyen aile, o ekranı
                         diğerlerinden KOPARIR. Süreklilik yasası.
                         ⚠ VARLIK-KAPSAMLI TOKENLER MUAF (`coin*`, `tier*`):
                         `coinSOL` YALNIZ SOL gösteren karede görünür ve bu
                         bir kopukluk değil bir ANLAMDIR. Muafiyet 2026-09-13
                         ölçümüyle kondu: Ayarlar temizlenince G3 11→13 çıktı
                         çünkü palet daraldıkça anlamı gereği nadir olan
                         tokenler eşiğe düşüyordu — yasanın kendi başarısı
                         sahte alarm üretiyordu. Muafiyet bir AF değil bir
                         TİP ayrımıdır: marka aksanı ↔ varlık rengi.

═══ VAKUM — ARACIN BAŞARISIZLIĞI BAŞARISI GİBİ GÖRÜNEMEZ ═══════════════════
"0 ihlal" diyebilmek için ÖNCE şunlar kanıtlanır; biri düşerse çıktı YEŞİL
DEĞİL KIRMIZI olur ([[feedback_vakum_basari]]):

  V1  Kanon BOŞ olamaz. `Color.swift` okunamazsa/desen çürümüşse araç düşer;
      0 token ile "karşılaştıracak bir şey yok, temiz" DEMEZ.
  V2  Çözülen kare BOŞ olamaz. 0 incelenen piksel "aksan yok" diye yeşil
      dönerse araç körlüğünü başarı sayar.
  V3  ÇIPA KARE: `fikstur/kare-uyumu-cipa.png` BİLEREK bozuk bir karedir
      (kanon dışı macenta blok + kanon içi turkuaz blok). Araç macentayı
      göremezse ya da turkuazı YANLIŞLIKLA ihlal sayarsa kendi ölçüsü
      ölmüştür — ikisi de ayrı kapı. Çıpa ağacın içinde ama `karne/probe`
      DIŞINDA durur: temizlik onu silmez (hüküm 21.140).

═══ KÖR NOKTA — ÖLÇÜLDÜ, YAZILDI, GİZLENMEDİ ═══════════════════════════════
Bu araç ŞUNLARI GÖRMEZ ve yeşili onları aklamaz:
  · hizalama / ritim / dikey boşluk ölçeği
  · tipografi kuralı (büyük harf ↔ cümle düzeni, tracking, ağırlık)
  · kap dili (köşe yarıçapı, dolgu, zemin)
  · kenar kırpılması ve alt barın içeriği örtmesi
  · RENGİN ANLAMI: `brandGold` bir ekranda para, ötekinde eylem tuşu olabilir
    ve bu araç ikisini de "kanon içi" görür. **Anlam çakışması AYRI yasadır.**
Her biri AYRI alet ister. Bu aracın yeşili yalnız **renk paleti** hakkında.

Koşum:
    python3 tools/numbers/kare_uyumu_guard.py            # mandal kapısı
    python3 tools/numbers/kare_uyumu_guard.py --rapor    # kare kare döküm
"""

from __future__ import annotations

import colorsys
import re
import struct
import sys
import zlib
from collections import Counter
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KANON_DOSYASI = KOK / "CryptoHighway/Extensions&Enums/Color.swift"
KARE_DIZINI = KOK / "karne/probe"
CIPA = Path(__file__).resolve().parent / "fikstur/kare-uyumu-cipa.png"
TABAN_DOSYASI = Path(__file__).resolve().parent / "kare_uyumu_taban.txt"

# ── Eşikler ───────────────────────────────────────────────────────────────
DOYGUNLUK = 0.42      # altı "nötr" (zemin, gri metin) sayılır
PARLAKLIK = 0.30      # altı karanlık zemin
PAY_ESIGI = 0.0035    # incelenen pikselin ‰3.5'inden azı leke, aksan değil
IZDUSUM_ESIGI = 26    # zemin→token doğrusuna bu mesafe içindeyse "o tonun"
MIN_ALFA = 0.25       # α bunun altındaysa renk zemine o kadar karışmış ki
                      # artık bir aksan değil bir gölgedir
TAVAN_AKSAN = 4
KOMSU = 2

# Sistem çubuğu bizim tasarımımız DEĞİL (saat, pil, şarj ikonu). Ölçümden
# çıkarılır, yoksa her karede sahte bir yeşil/beyaz aksan sayılır.
UST_KIRP = 60
ALT_KIRP = 8


# ══ PNG ÇÖZÜCÜ — bağımlılık yok (PIL/numpy bu makinede kurulu değil) ═══════

def png_oku(yol: Path) -> tuple[int, int, bytes]:
    """RGBA8, interlace'siz PNG'yi çözer. Başka biçimde AÇIKÇA düşer."""
    d = yol.read_bytes()
    if d[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError(f"{yol.name}: PNG değil")
    i, w, h, veri = 8, 0, 0, bytearray()
    while i + 8 <= len(d):
        ln = struct.unpack(">I", d[i : i + 4])[0]
        typ = d[i + 4 : i + 8]
        govde = d[i + 8 : i + 8 + ln]
        if typ == b"IHDR":
            w, h, bd, ct, _cm, _fl, il = struct.unpack(">IIBBBBB", govde[:13])
            if bd != 8 or ct != 6 or il != 0:
                raise ValueError(
                    f"{yol.name}: yalnız 8-bit RGBA, interlace'siz destekli "
                    f"(bitdepth={bd} colortype={ct} interlace={il})"
                )
        elif typ == b"IDAT":
            veri += govde
        elif typ == b"IEND":
            break
        i += 12 + ln
    if w == 0 or h == 0 or not veri:
        raise ValueError(f"{yol.name}: IHDR/IDAT okunamadı")

    ham = zlib.decompress(bytes(veri))
    bpp, uzunluk = 4, w * 4
    cikti = bytearray(h * uzunluk)
    onceki = bytearray(uzunluk)
    p = 0
    for y in range(h):
        filtre = ham[p]
        p += 1
        satir = bytearray(ham[p : p + uzunluk])
        p += uzunluk
        if filtre == 1:
            for x in range(bpp, uzunluk):
                satir[x] = (satir[x] + satir[x - bpp]) & 0xFF
        elif filtre == 2:
            for x in range(uzunluk):
                satir[x] = (satir[x] + onceki[x]) & 0xFF
        elif filtre == 3:
            for x in range(uzunluk):
                sol = satir[x - bpp] if x >= bpp else 0
                satir[x] = (satir[x] + ((sol + onceki[x]) >> 1)) & 0xFF
        elif filtre == 4:
            for x in range(uzunluk):
                a = satir[x - bpp] if x >= bpp else 0
                b = onceki[x]
                c = onceki[x - bpp] if x >= bpp else 0
                pa, pb, pc = abs(b - c), abs(a - c), abs(a + b - 2 * c)
                pr = a if (pa <= pb and pa <= pc) else (b if pb <= pc else c)
                satir[x] = (satir[x] + pr) & 0xFF
        elif filtre != 0:
            raise ValueError(f"{yol.name}: bilinmeyen satır filtresi {filtre}")
        cikti[y * uzunluk : (y + 1) * uzunluk] = satir
        onceki = satir
    return w, h, bytes(cikti)


# ══ KANON — koddan okunur, ELLE YAZILMAZ (V1) ═════════════════════════════

TOKEN_DESENI = re.compile(r'static let\s+(\w+)\s*=\s*Color\(hex:\s*"([0-9A-Fa-f]{6})"\)')
HEX_SABIT_DESENI = re.compile(r'static let\s+(\w+)Hex\s*=\s*"([0-9A-Fa-f]{6})"')


def kanon_oku() -> dict[str, tuple[int, int, int]]:
    if not KANON_DOSYASI.exists():
        raise ValueError(f"kanon dosyası yok: {KANON_DOSYASI}")
    metin = KANON_DOSYASI.read_text(encoding="utf-8")
    kanon: dict[str, tuple[int, int, int]] = {}
    for desen in (TOKEN_DESENI, HEX_SABIT_DESENI):
        for ad, h in desen.findall(metin):
            kanon[ad.removesuffix("Hex")] = (
                int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)
            )
    return kanon


# ══ SINIFLANDIRMA — İZDÜŞÜM (aracın düzeltilen matematiği) ════════════════

def izdusum_mesafesi(m, k, z) -> tuple[float, float]:
    """Ölçülen `m` rengin, zemin `z` → token `k` doğru parçasına uzaklığı.

    `α·k + (1−α)·z` ailesi bir doğru parçasıdır; ölçülen renk saydamlıkla
    zemine karışmışsa o parçanın ÜSTÜNDE durur. (mesafe, α) döner.
    """
    dk = [k[i] - z[i] for i in range(3)]
    dm = [m[i] - z[i] for i in range(3)]
    kk = sum(v * v for v in dk)
    if kk == 0:
        return 1e9, 0.0
    a = sum(dm[i] * dk[i] for i in range(3)) / kk
    a = max(0.0, min(1.0, a))
    yansima = [z[i] + a * dk[i] for i in range(3)]
    d = sum((m[i] - yansima[i]) ** 2 for i in range(3)) ** 0.5
    return d, a


def aile_bul(rgb, kanon, zemin) -> tuple[str | None, float, float]:
    en_ad, en_d, en_a = None, 1e9, 0.0
    for ad, k in kanon.items():
        d, a = izdusum_mesafesi(rgb, k, zemin)
        if a < MIN_ALFA:
            continue
        if d < en_d:
            en_ad, en_d, en_a = ad, d, a
    if en_ad is None or en_d > IZDUSUM_ESIGI:
        return None, en_d, en_a
    return en_ad, en_d, en_a


def kare_olc(yol: Path, kanon: dict) -> tuple[dict[str, float], dict[str, float], int]:
    """(aile→pay, kanon-dışı renk→pay, incelenen piksel)"""
    w, h, px = png_oku(yol)
    ust, alt = min(UST_KIRP, h), max(0, h - ALT_KIRP)

    sayac: Counter = Counter()
    koyu: Counter = Counter()
    incelenen = 0
    for y in range(ust, alt):
        taban = y * w * 4
        for x in range(w):
            o = taban + x * 4
            if px[o + 3] < 200:
                continue
            incelenen += 1
            rgb = (px[o], px[o + 1], px[o + 2])
            hh, ss, vv = colorsys.rgb_to_hsv(rgb[0] / 255, rgb[1] / 255, rgb[2] / 255)
            if ss < DOYGUNLUK or vv < PARLAKLIK:
                if vv < 0.25:
                    koyu[rgb] += 1
                continue
            sayac[rgb] += 1
    if incelenen == 0:
        raise ValueError(f"{yol.name}: 0 piksel incelendi — çözüm başarısız (V2)")

    zemin = koyu.most_common(1)[0][0] if koyu else (0, 0, 0)

    aileler: Counter = Counter()
    yabanci: Counter = Counter()
    for rgb, n in sayac.items():
        ad, _d, _a = aile_bul(rgb, kanon, zemin)
        if ad:
            aileler[ad] += n
        else:
            # kanon dışı renkleri 16'lık kovalarda topla (kenar yumuşatma
            # tek bir "elle boyanmış renk"i yüzlerce tona bölmesin)
            yabanci[(rgb[0] // 16 * 16, rgb[1] // 16 * 16, rgb[2] // 16 * 16)] += n

    a_pay = {ad: n / incelenen for ad, n in aileler.items() if n / incelenen >= PAY_ESIGI}
    y_pay = {
        f"#{r:02X}{g:02X}{b:02X}": n / incelenen
        for (r, g, b), n in yabanci.items()
        if n / incelenen >= PAY_ESIGI
    }
    return a_pay, y_pay, incelenen


def main() -> int:
    rapor = "--rapor" in sys.argv

    # ── V1 ────────────────────────────────────────────────────────────────
    try:
        kanon = kanon_oku()
    except ValueError as e:
        print(f"🔴 VAKUM V1 — kanon okunamadı: {e}")
        return 1
    if len(kanon) < 20:
        print(f"🔴 VAKUM V1 — kanon şüpheli küçük ({len(kanon)}); desen çürümüş olabilir")
        return 1

    # ── V3 — çıpa İKİ YÖNLÜ sınanır ───────────────────────────────────────
    if not CIPA.exists():
        print(f"🔴 VAKUM V3 — çıpa kare yok: {CIPA}")
        return 1
    try:
        c_aile, c_yabanci, _ = kare_olc(CIPA, kanon)
    except ValueError as e:
        print(f"🔴 VAKUM V3 — çıpa çözülemedi: {e}")
        return 1
    if not c_yabanci:
        print("🔴 VAKUM V3a — ÇIPADAKİ KANON DIŞI MACENTA GÖRÜLMEDİ. Araç kör.")
        return 1
    if "brandCyan" not in c_aile:
        print("🔴 VAKUM V3b — ÇIPADAKİ KANON İÇİ TURKUAZ TANINMADI. "
              "Araç kanonu da göremiyorsa 'kanon dışı' sayımı anlamsızdır.")
        return 1

    kareler = sorted(p for p in KARE_DIZINI.glob("*.png"))
    if not kareler:
        print(f"🔴 VAKUM — {KARE_DIZINI} altında kare yok; ölçüm YAPILMADI")
        return 1

    tablo: dict[str, tuple[dict, dict]] = {}
    for kare in kareler:
        try:
            a, y, _ = kare_olc(kare, kanon)
        except ValueError as e:
            print(f"🔴 ÇÖZÜLEMEYEN KARE: {e}")
            return 1
        tablo[kare.stem] = (a, y)

    yayilim: Counter = Counter()
    for a, _ in tablo.values():
        for ad in a:
            yayilim[ad] += 1

    ihlaller: list[tuple[str, str, str]] = []
    for ad in sorted(tablo):
        aileler, yabanci = tablo[ad]
        if len(aileler) > TAVAN_AKSAN:
            ihlaller.append(
                (ad, "G1", f"{len(aileler)} renk ailesi (tavan {TAVAN_AKSAN}): "
                           + ", ".join(sorted(aileler, key=lambda k: -aileler[k])))
            )
        for renk, pay in sorted(yabanci.items(), key=lambda kv: -kv[1]):
            ihlaller.append((ad, "G2", f"{renk} kanon dışı (%{pay*100:.2f})"))
        for aile in aileler:
            # Varlık-kapsamlı token (coin*/tier*) nadir olmak ZORUNDADIR.
            if aile.startswith(("coin", "tier")):
                continue
            if yayilim[aile] <= KOMSU:
                ihlaller.append(
                    (ad, "G3", f".{aile} yalnız {yayilim[aile]} karede — ekranı koparıyor")
                )

    if rapor:
        print(f"ⓘ KANON {len(kanon)} token · {len(tablo)} kare")
        print(f"ⓘ ÇIPA: kanon dışı {len(c_yabanci)} görüldü ✓ · kanon içi brandCyan tanındı ✓\n")
        for ad in sorted(tablo):
            aileler, yabanci = tablo[ad]
            isaret = "🔴" if (len(aileler) > TAVAN_AKSAN or yabanci) else "  "
            print(f"{isaret} {ad:<22} {len(aileler)} aile" + (f" · {len(yabanci)} kanon dışı" if yabanci else ""))
            for aile, pay in sorted(aileler.items(), key=lambda kv: -kv[1]):
                print(f"      .{aile:<20} %{pay*100:5.2f}   [{yayilim[aile]} karede]")
            for renk, pay in sorted(yabanci.items(), key=lambda kv: -kv[1]):
                print(f"      🔴 {renk:<20} %{pay*100:5.2f}   KANON DIŞI")
        print()

    taban = 0
    if TABAN_DOSYASI.exists():
        taban = int(TABAN_DOSYASI.read_text(encoding="utf-8").strip() or 0)

    g1 = sum(1 for _, y, _ in ihlaller if y == "G1")
    g2 = sum(1 for _, y, _ in ihlaller if y == "G2")
    g3 = sum(1 for _, y, _ in ihlaller if y == "G3")
    print(f"ⓘ KARE UYUMU: {len(tablo)} kare · {len(ihlaller)} ihlal "
          f"(G1 {g1} · G2 {g2} · G3 {g3}) · taban {taban}")
    print("   ⚠ BU ARAÇ YALNIZ RENK PALETİNİ ÖLÇER. Hizalama, tipografi, kap")
    print("     dili, kenar kırpılması ve RENGİN ANLAMI (aynı token hem para")
    print("     hem eylem olabilir) AYRI aletler ister ve HENÜZ YOKTUR.")
    print("     Bu yeşil 'ekran uyumlu' demek DEĞİLDİR.")
    if ihlaller and not rapor:
        for ad, yasa, ne in ihlaller[:15]:
            print(f"   {yasa} · {ad}: {ne}")
        if len(ihlaller) > 15:
            print(f"   … +{len(ihlaller) - 15} ihlal daha (--rapor ile tamamı)")

    if len(ihlaller) > taban:
        print(f"🔴 MANDAL KIRILDI: {len(ihlaller)} > taban {taban}")
        return 1
    if len(ihlaller) < taban:
        print(f"🟢 MANDAL SIKILABİLİR: {len(ihlaller)} < taban {taban} — tabanı düşür")
    return 0


sys.exit(main())

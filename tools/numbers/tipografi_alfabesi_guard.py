#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — TİPOGRAFİ ALFABESİ (G7 · görsel authenticity)

═══ NEDEN VAR ══════════════════════════════════════════════════════════════
The Reader (2026-09-13): *"baştan sonra kopuk bir deneyim veriyor."*

Renk ve kap ekseninden sonra üçüncü eksen: YAZI. Ölçüm (2026-09-14):

    2482 punto kullanımı · **41 AYRI DEĞER**
    yarım puntolar dahil: 6,5 · 7,5 · 8,5 · 9,5 · 10,5 · 11,5
    9 ağırlık · 20 tracking değeri · ölçeklenmemiş 101

    .inter 1367 (marka) · .system·mono 785 (teknik) ·
    .system düz 389 — bunun 381'i İKON boyutu, yalnız 8'i METİN

⚠ Bir tasarım dilinin punto ÖLÇEĞİ vardır: 41 harf bir ölçek değil bir
  TORTUDUR. Ama hangi 41'in 8'e ineceği GÖRSEL bir karardır ve 2482 sahaya
  kör dokunmak, doğrulanamayan tasarımları bozar. Bu nöbet o kararı VERMEZ —
  alfabenin BÜYÜMESİNİ engeller ve kuyruğu adıyla sayar.

═══ YASALAR ════════════════════════════════════════════════════════════════
  T1  YENİ PUNTO DOĞMAZ. Ayrı punto değeri sayısı `PUNTO_TABAN`ı aşamaz.
  T2  YENİ AĞIRLIK DOĞMAZ. **METİN** ağırlıklarının ayrı sayısı
      `AGIRLIK_TABAN`ı aşamaz.
      ⚠ İKON ÇİZGİ KALINLIĞI BU SAYIYA GİRMEZ ve bu KASITLIDIR: bir SF
        Symbol'ün `.light` olması meşru bir çizgi tercihidir (ölçüldü:
        28 saha), bir gövde metninin `.light` olması bir tipografi
        kararıdır (2 saha). İkisini aynı mandala koymak, birini
        düzeltirken ötekini bozmayı davet ederdi. (T4 bu ayrımı PUNTO
        için zaten yapıyordu; T2 YAPMIYORDU — 2026-09-14'te eklendi.)
      ⚠ `weight: .recommended` BİR FONT AĞIRLIĞI DEĞİLDİR: şifre gücü
        API'sinin etiketi (`UpdatePasswordView` · `CreatePassword`).
        Sayıma girmiyordu sanıyordum — GİRİYORDU ve T2'nin "9"unu
        kirletiyordu. Artık AÇIKÇA dışarıda.
  T3  ÖLÇEKLENMEMİŞ PUNTO ARTMAZ. `normalize()`sız yazılmış punto sayısı
      `OLCEKSIZ_TABAN`ı aşamaz — sabit punto küçük ekranda oransız kalır.
  T4  MARKA SESİ KORUNUR. Düz `.system` ile yazılan METİN sayısı
      `DUZ_METIN_TABAN`ı aşamaz.
      ⚠ İKON boyutu (`Image(systemName:)` üstündeki `.font(.system(size:))`)
        bu sayıya GİRMEZ: o bir font değil bir ÖLÇÜDÜR. Ölçüldü: 389'un
        381'i ikon. Ayırmasaydım sayı 48 kat şişerdi.
  T5  HARF ARALIĞI ÖLÇEKTEN ÇIKMAZ. `.tracking()` değerleri ilan edilmiş
      `TRACKING_OLCEGI` içinde kalır ve ayrı değer sayısı `TRACKING_TABAN`ı
      aşamaz. ⚠ Bu SAYMA değil ÜYELİK nöbetidir: sadece saysaydım 3'ü
      söküp 7 koymak sessiz geçerdi.
  T7  MARKA SESİNİN İMZA ALFABESİ BÜYÜMEZ. `.inter(punto, weight)`
      İKİLİLERİNİN ayrı sayısı `INTER_IMZA_TABAN`ı aşamaz.
      ⚠ NEDEN BİR MANDAL, NEDEN BİR SÜPÜRGE DEĞİL: mono ses ROLE
        bağlanabildi çünkü rolü anahtar adından okunabiliyordu. Inter
        sesinde sahaların **%85'inin rolü kaynaktan OKUNAMIYOR** (ölçüldü:
        1289 kullanımın 1092'si). Rolü bilmeden süpürmek, bu oturumda
        270 satır silen kör kuralın aynısı olurdu.
        ⇒ Bu mandal bir ÇÖZÜM DEĞİL, bir KANAMA DURDURUCUDUR: alfabe
          küçülebilir, BÜYÜYEMEZ. Rol turu ayrı ve ekran ekran okumak ister.
  T6  SIKIŞTIRMA BİR ÖLÇEK DEĞİLDİR. Negatif `.tracking()` (satıra sığdırma
      düzeltmesi) `NEGATIF_TABAN`ı aşamaz — bugün 0. Doğarsa gerekçesiyle
      mandala yazılır, sessizce çoğalamaz.
  ⓘ T5/T6 `.tracking(x)` ile `.skHarfAraligi(x)`i (X25 tek satır yardımcısı, aynı çizim) BİRLİKTE okur;
    sayısal olmayan değer (`normalize(3.6)`, ifade) ikisinde de sayılmaz.

═══ VAKUM ══════════════════════════════════════════════════════════════════
  V1  Hiç punto bulunamazsa ölçüm YAPILMAMIŞTIR → kırmızı.
  V2  `.inter` reçetesi kaynakta yoksa "marka sesi" ölçüsü dayanaksızdır.
  V3  ÇIPA: `fikstur/TipografiFiksturu.swift.ornek` kanonda olmayan bir
      punto + düz-system METİN taşır. Görülmezse tarama kördür.

═══ 🔴 AYIRICI REGEX'İN KENDİSİ ÖLÇÜLDÜ (hüküm 21.173) ════════════════════
`.system(...)` çağrısını mono/düz diye ayırırken tembel bir `(.*?)` İLK
`)`de durur ve `design: .monospaced` HİÇ GÖRÜNMEZ — çünkü `size:`
argümanının içinde `normalize(12)` diye bir iç parantez vardır. İlk
ölçümümde mono 785 yerine **39** çıktı, yani sonuç TERSİNE döndü.
⇒ Bu dosyada argüman gövdesi PARANTEZ DENGESİ SAYILARAK alınır.

═══ KÖR NOKTA — YAZILI ═════════════════════════════════════════════════════
  · `lineSpacing` SAYILMAZ. `tracking` + `skHarfAraligi` (X38) ölçülüyor (T5/T6, 2026-09-14:
    20 ayrı değer → ölçek uygulandı → 6).
  · Bir puntonun DOĞRU olduğunu söylemez; alfabenin kaç harfi olduğunu sayar.
  · Büyük-harf/cümle düzeni (case) ölçülmez.
"""

from __future__ import annotations

import re
import sys
from collections import Counter
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
FONT_DOSYASI = KAYNAK / "Extensions&Enums/Font.swift"
CIPA = Path(__file__).resolve().parent / "fikstur/TipografiFiksturu.swift.ornek"

PUNTO_TABAN = 20        # ÖLÇÜLDÜ 2026-09-14, ÖLÇEK UYGULANDIKTAN SONRA
                        # (41 idi; 308 punto ölçeğe çekildi — 15→14 ×92,
                        #  18→16 ×52, 22→20 ×45, yarım puntolar tamamen)
AGIRLIK_TABAN = 6       # ÖLÇÜLDÜ 2026-09-14, METİN/İKON ayrımı VE ölçek
                        # sonrası: regular · medium · semibold · bold · black
                        # + MÜHÜRLÜ `light`.
                        # (Kirli sayım 9 diyordu: içinde 357 İKON çizgi
                        #  kalınlığı ve font OLMAYAN `recommended` vardı.
                        #  Kuyruk süpürüldü: heavy→black ×18, light→regular ×1.)
#
# 🔴 `light` NEDEN ÖLÇEKTE: MÜHÜRLÜ BİR KARAR.
# Mikro-kart sözleşmesinin üçüncü maddesi *"açıklama · Inter · light"*
# (`mikro_kart_sozlesmesi_guard`). Ölçeği süpürürken o sahayı KÖR bir
# kuralla `.regular` yapmıştım ve KOMŞU NÖBET yakaladı. Bir ölçek bir
# mührün üstünden geçemez; geçerse bu bir sadeleştirme değil bir İPTALDİR.
AGIRLIK_OLCEGI = ("regular", "medium", "semibold", "bold", "black", "light")
_ESKI_AGIRLIK_TABAN = 9 # ÖLÇÜLDÜ
OLCEKSIZ_TABAN = 99     # ÖLÇÜLDÜ 2026-09-14, G7 düzeltmesinden SONRA
                        # (101 idi; SignInWithButton + TrueMindCard normalize'a çevrildi)
DUZ_METIN_TABAN = 6     # ÖLÇÜLDÜ: 8 idi, 3'ü düzeltildi → 5 meşru kaldı
                        # 5 → 6 (2026-09-28, M1-E · E-0, DENETIM-M1B #18): tek YENİ yer
                        # `Font.sistemOlcekli` (Font.swift) — Simple/Focus'un KARARLI
                        # ailesi (KARAR 2026-09-21 "sistem yazısı"), `rdlAile` üzerinden
                        # tek kapıdan. Ad-hoc `.system` metni değil; serif dersi (üçüncü
                        # alfabe, çağrısız yol) burada geçerli değil: çağıranı iki tema.

# ── DÖRDÜNCÜ ALFABE: HARF ARALIĞI ────────────────────────────────────────
# ÖLÇÜLDÜ 2026-09-14: 713 kullanım · 20 AYRI DEĞER (0.2 · 0.3 · 0.4 · 0.6 ·
# 0.8 · 1.2 · 1.8 · 2.5 · 4 · 5 · 6 …). Aynı rol — bölüm başlığı — 69 ayrı
# imzayla kuruluyordu. Ölçek uygulandı: 283 saha · 123 dosya → 6 harf.
# ── MARKA SESİ (INTER) — imza alfabesi ──────────────────────────────────
# ÖLÇÜLDÜ 2026-09-14: 1289 kullanım · 54 AYRI (punto, ağırlık) ikilisi ·
# 240 dosya. Kuyruk: 16 imza <5 kullanım (6/medium · 7/black · 8/bold …).
INTER_IMZA_TABAN = 54
INTER_IMZA = re.compile(
    r"\.inter\(\s*normalize\((\d+(?:\.\d+)?)\)"
    r"(?:[^)]*weight:\s*\.(\w+))?[^)]*\)")

TRACKING_OLCEGI = (0.0, 0.5, 1.0, 1.5, 2.0, 3.0)
TRACKING_TABAN = 6      # ilan edilen ölçeğin harf sayısı
NEGATIF_TABAN = 0       # ÖLÇÜLDÜ: bugün sıfır sıkıştırma var

PUNTO_DESEN = [
    (re.compile(r"\.inter\(\s*normalize\((\d+(?:\.\d+)?)\)"), True),
    (re.compile(r"\.inter\(\s*(\d+(?:\.\d+)?)\s*[,)]"), False),
    (re.compile(r"\.system\(size:\s*normalize\((\d+(?:\.\d+)?)\)"), True),
    (re.compile(r"\.system\(size:\s*(\d+(?:\.\d+)?)\s*[,)]"), False),
]
AGIRLIK_DESEN = re.compile(r"weight:\s*\.(\w+)")
# X38 (11-07): X25 tek satır yazıların elle aralığını `skHarfAraligi(x)`e taşıdı (aynı çizim, ölçer görür) — 30 yer
# `.tracking(` okuyan desenden düştü (250 → 222). İkisi aynı harf aralığıdır; T5/T6 ikisini birlikte sayar.
TRACKING_DESEN = re.compile(r"\.(?:tracking|skHarfAraligi)\(\s*(-?\d+(?:\.\d+)?)\s*\)")


def suz(t: str) -> str:
    """ÖNCE satır yorumu, SONRA blok — sıra ters olursa bir `//` içindeki
    `/*` sahte blok açar ve dosyayı yutar (2026-09-13 dersi)."""
    t = re.sub(r"^[^\S\n]*//.*$", "", t, flags=re.M)
    return re.sub(r"/\*.*?\*/", "", t, flags=re.S)


def arguman(t: str, bas: int) -> str:
    """`(`den sonraki gövdeyi PARANTEZ DENGESİ sayarak al (hüküm 21.173)."""
    d, j = 1, bas
    while j < len(t) and d > 0 and j - bas < 400:
        if t[j] == "(":
            d += 1
        elif t[j] == ")":
            d -= 1
        j += 1
    return t[bas:j]


def olc(kokler: list[Path]):
    punto: Counter = Counter()
    agirlik: Counter = Counter()
    olceksiz = 0
    inter_imza: Counter = Counter()
    tracking: Counter = Counter()
    yardimci = 0
    duz_metin: list[str] = []
    for kk in kokler:
        dosyalar = sorted(kk.rglob("*.swift")) if kk.is_dir() else [kk]
        for p in dosyalar:
            try:
                t = suz(p.read_text(encoding="utf-8"))
            except (OSError, UnicodeDecodeError):
                continue
            for desen, olcekli in PUNTO_DESEN:
                for g in desen.findall(t):
                    punto[float(g)] += 1
                    if not olcekli:
                        olceksiz += 1
            for m in AGIRLIK_DESEN.finditer(t):
                g = m.group(1)
                if g == "recommended":
                    continue        # font ağırlığı DEĞİL (şifre gücü API'si)
                onceki = t[max(0, m.start() - 320):m.start()]
                i_img = onceki.rfind("Image(systemName:")
                i_txt = max(onceki.rfind("Text("), onceki.rfind("TextField("),
                            onceki.rfind("SecureField("), onceki.rfind("Label("))
                if i_img > i_txt:
                    continue        # İKON çizgi kalınlığı — ayrı eksen
                agirlik[g] += 1
            for m in TRACKING_DESEN.finditer(t):
                tracking[float(m.group(1))] += 1
                yardimci += m.group(0).startswith(".skHarfAraligi")
            for m in INTER_IMZA.finditer(t):
                inter_imza[(float(m.group(1)), m.group(2) or "regular")] += 1
            for m in re.finditer(r"\.system\(", t):
                g = arguman(t, m.end())
                if "monospaced" in g or "rounded" in g:
                    continue
                onceki = t[max(0, m.start() - 300):m.start()]
                # İKON mu METİN mi: en yakın komşu hangisi?
                if onceki.rfind("Image(systemName:") > max(onceki.rfind("Text("),
                                                           onceki.rfind("TextField(")):
                    continue
                satir = t[:m.start()].count("\n") + 1
                duz_metin.append(f"{p.relative_to(KOK)}:{satir}")
    return punto, agirlik, olceksiz, duz_metin, tracking, inter_imza, yardimci


def main() -> int:
    rapor = "--rapor" in sys.argv

    # ── V2 ───────────────────────────────────────────────────────────────
    if not FONT_DOSYASI.exists() or "static func inter(" not in FONT_DOSYASI.read_text(encoding="utf-8"):
        print("🔴 VAKUM V2 — `.inter` reçetesi bulunamadı; 'marka sesi' ölçüsü dayanaksız.")
        return 1

    punto, agirlik, olceksiz, duz, tracking, inter_imza, yardimci = olc([KAYNAK])

    # ── V1 ───────────────────────────────────────────────────────────────
    if not punto:
        print("🔴 VAKUM V1 — hiç punto bulunamadı; ÖLÇÜM YAPILMADI.")
        return 1

    # ── V3 ───────────────────────────────────────────────────────────────
    if not CIPA.exists():
        print(f"🔴 VAKUM V3 — çıpa yok: {CIPA}")
        return 1
    c_punto, _, _, c_duz, c_tracking, _, _ = olc([CIPA])
    if not c_punto or not c_duz:
        print(f"🔴 VAKUM V3 — ÇIPA GÖRÜLMEDİ (punto {len(c_punto)} · düz metin {len(c_duz)}). Tarama kör.")
        return 1

    # ── V4 — harf aralığı taraması da ÇIPALI ─────────────────────────────
    # Çıpa ölçek DIŞI bir tracking taşır. Görülmezse T5 bir SÜSTÜR:
    # "0 ihlal" ile "hiç bakmadım" aynı şekle sahip olurdu (vakum yasası).
    c_disari = [v for v in c_tracking if v not in TRACKING_OLCEGI]
    if not c_disari:
        print(f"🔴 VAKUM V4 — ÇIPADA ölçek dışı tracking GÖRÜLMEDİ "
              f"(bulunan: {sorted(c_tracking) or 'hiç'}). T5 taraması kör.")
        return 1

    # ── V5 — `skHarfAraligi` gerçekten okunuyor mu (X38) ─────────────────
    # T5/T6'nın KENDİ deseni sayısal `skHarfAraligi(` görmeli (X25: 28 yer); görmüyorsa
    # 28 harf aralığı T5/T6 dışında kalır ve nöbet bunu söylemez.
    if yardimci == 0:
        print("🔴 VAKUM V5 — kaynakta sayısal `skHarfAraligi(` GÖRÜLMEDİ; X25 yardımcısının harf aralığı "
              "T5/T6 dışında (desen kör ya da yardımcı kalktı).")
        return 1

    kuyruk = {v: n for v, n in punto.items() if n < 5}
    print(f"ⓘ TİPOGRAFİ ALFABESİ: {sum(punto.values())} punto · "
          f"**{len(punto)} AYRI DEĞER** (taban {PUNTO_TABAN})")
    print(f"   METİN ağırlığı {len(agirlik)} ayrı (taban {AGIRLIK_TABAN}, "
          f"ikon çizgisi HARİÇ) · "
          f"ölçeklenmemiş {olceksiz} (taban {OLCEKSIZ_TABAN})")
    print(f"   düz `.system` METİN: {len(duz)} (taban {DUZ_METIN_TABAN}) — "
          f"İKON boyutu bu sayıya GİRMEZ")
    disari = {v: n for v, n in tracking.items() if v >= 0 and v not in TRACKING_OLCEGI}
    negatif = {v: n for v, n in tracking.items() if v < 0}
    print(f"   harf aralığı: {sum(tracking.values())} kullanım · "
          f"**{len([v for v in tracking if v >= 0])} AYRI DEĞER** (taban {TRACKING_TABAN}) · "
          f"ölçek {' · '.join(f'{v:g}' for v in TRACKING_OLCEGI)} · `skHarfAraligi` {yardimci}")
    i_kuyruk = sorted(f"{pt:g}/{w}" for (pt, w), n in inter_imza.items() if n < 5)
    print(f"   marka sesi (Inter): {sum(inter_imza.values())} kullanım · "
          f"**{len(inter_imza)} AYRI İMZA** (taban {INTER_IMZA_TABAN}) · "
          f"kuyruk {len(i_kuyruk)}")
    print(f"   çıpa görüldü: punto {sorted(c_punto)} · düz metin {len(c_duz)} · "
          f"ölçek dışı tracking {sorted(c_disari)} ✓")
    print("   ⚠ Bu nöbet bir puntonun DOĞRU olduğunu söylemez; alfabenin kaç")
    print("     harfi olduğunu sayar. `lineSpacing` ve büyük-harf düzeni")
    print("     ÖLÇÜLMEZ — ayrı tur ister.")
    if kuyruk:
        print(f"   ── kuyruk ({len(kuyruk)} punto, her biri <5 kullanım) ──")
        print("      " + " · ".join(f"{v:g}({n})" for v, n in sorted(kuyruk.items())))
    if rapor:
        print("\n   ── punto dağılımı ──")
        for v, n in punto.most_common():
            print(f"   {v:6.1f} → {n:4d}")
        print("\n   ── ağırlıklar ──")
        for v, n in agirlik.most_common():
            print(f"   {v:<14} → {n:4d}")
        print("\n   ── harf aralığı ──")
        for v, n in tracking.most_common():
            isaret = "  " if v in TRACKING_OLCEGI else "🔴"
            print(f"   {isaret} {v:6.2f} → {n:4d}")
        if duz:
            print("\n   ── düz `.system` METİN (meşru olanlar dahil) ──")
            for d in duz:
                print(f"   · {d}")

    kirmizi = False

    # ── T2 ÜYELİK — ölçek dışı bir METİN ağırlığı doğmuş mu? ─────────────
    # SAYMAK ≠ ÜYELİK (T5'te öğrenildi): `black`i söküp `heavy` koymak
    # sayıyı değiştirmez ama ölçeği bozar.
    agirlik_disari = {w: n for w, n in agirlik.items() if w not in AGIRLIK_OLCEGI}
    if agirlik_disari:
        print("🔴 T2 ÖLÇEK DIŞI METİN AĞIRLIĞI: "
              + " · ".join(f"{w}(×{n})" for w, n in sorted(agirlik_disari.items())))
        print(f"   ilan edilen ölçek: {' · '.join(AGIRLIK_OLCEGI)}")
        print("   ⚠ İKON çizgi kalınlığı bu yasaya TABİ DEĞİL (ayrı eksen).")
        kirmizi = True

    # ── T5 — ÜYELİK: ölçek dışı bir harf doğmuş mu? ──────────────────────
    if disari:
        print("🔴 T5 ÖLÇEK DIŞI HARF ARALIĞI: "
              + " · ".join(f"{v:g}(×{n})" for v, n in sorted(disari.items())))
        print(f"   ilan edilen ölçek: {' · '.join(f'{v:g}' for v in TRACKING_OLCEGI)}")
        kirmizi = True

    # ── T6 — SIKIŞTIRMA bir ölçek değildir ───────────────────────────────
    if len(negatif) > NEGATIF_TABAN:
        print("🔴 T6 NEGATİF (SIKIŞTIRMA) TRACKING: "
              + " · ".join(f"{v:g}(×{n})" for v, n in sorted(negatif.items()))
              + f" — taban {NEGATIF_TABAN}")
        print("   Sıkıştırma bir düzeltmedir, ölçek değil: gerekçesiyle mandala yazılır.")
        kirmizi = True

    if i_kuyruk and rapor:
        print("   ── Inter kuyruğu (her biri <5 kullanım) ──")
        print("      " + " · ".join(i_kuyruk))

    for ad, deger, taban in (("T1 punto", len(punto), PUNTO_TABAN),
                             ("T2 ağırlık", len(agirlik), AGIRLIK_TABAN),
                             ("T3 ölçeklenmemiş", olceksiz, OLCEKSIZ_TABAN),
                             ("T4 düz metin", len(duz), DUZ_METIN_TABAN),
                             ("T5 harf aralığı", len([v for v in tracking if v >= 0]), TRACKING_TABAN),
                             ("T7 Inter imzası", len(inter_imza), INTER_IMZA_TABAN)):
        if deger > taban:
            print(f"🔴 {ad} MANDAL KIRILDI: {deger} > {taban}")
            kirmizi = True
        elif deger < taban:
            print(f"🟢 {ad} MANDAL SIKILABİLİR: {deger} < {taban}")
    return 1 if kirmizi else 0


sys.exit(main())

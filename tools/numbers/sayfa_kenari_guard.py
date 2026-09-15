#!/usr/bin/env python3
"""SAYFA KENARI NÖBETİ — ekrandan ekrana geçerken içerik kenarı oynamaz
(hüküm 21.233).

Reader: *"renkler uymuyor GEOMETRİ UYMUYOR butonlar görsel deneyim hâlâ
bozuk."* Geometri alfabesi ölçüldü ve nizamsız ÇIKMADI (9 köşe yarıçapı,
%88'i ilk üçte). Ama oyuncunun hissettiği geometri alfabe değil HİZADIR:

    39 sayfanın 32'si kök yatay payı 16pt · 5'i 20pt · 1'i 24pt

16'lık bir sayfadan 20'lik bir sayfaya geçince BÜTÜN içerik 4pt içeri
kayıyordu — sayfa "yerinden oynamış" gibi görünür. VIP'in baskın payı da
16'dır (8 kullanım). Altısı 16'ya çekildi.

YASA S1 — SAYFANIN KÖK YATAY PAYI 16pt
    Bir sayfanın (`View/Main|Auth|Onboarding` altında, adı `View.swift` ya
    da `Screen.swift` ile biten) KENDİ `var body`sindeki en dış yatay pay
    16 değilse KIRMIZI.

⚠ KAPSAM, YAZILI — üç şey bilerek kapsam dışı:
  (a) Kökünde HİÇ yatay pay olmayan sayfa. Kenardan kenara tasarım bir
      KUSUR DEĞİL bir KARARDIR; bu nöbet onu ölçmez.
  (b) NEGATİF pay (`-normalizeWidth(n)`) — hizalama düzeltmesidir, kenar
      değil.
  (c) Arkasında KUTU olan pay: satırın hemen ardından (≤3 satır)
      `.background(` geliyorsa o bir SAYFA KENARI değil bir KUTU İÇ PAYIDIR.
      🔴 Bu kural bir dosya muafiyeti DEĞİL bir TİP kuralıdır
      ([[feedback_muhur_kapsami_tiptir]]): `MainTabView`in içindeki kutu tam
      bu yüzden düşüyor, adı yüzünden değil.

🔴 VAKUM KAPISI (S0) — konusu yoksa "temiz" demez: hiç sayfa bulunamazsa ya
   da hiç gövde okunamazsa KIRMIZI. `all([])` her zaman True'dur.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2] / "CryptoHighway"
KANON = "16"
YORUM = ("//", "///", "*")
YATAY = re.compile(r'\.padding\(\.horizontal,\s*(-?)normalize(?:Width)?\((\d+)\)')
SAYFA_DIZIN = ("View/Main", "View/Auth", "View/Onboarding")


def body_araligi(satirlar, ad):
    """`struct <ad>: View` içindeki `var body` gövdesinin satır aralığı."""
    yapi = re.compile(rf'^\s*(?:public\s+)?struct\s+{re.escape(ad)}\s*:')
    bas = next((i for i, s in enumerate(satirlar) if yapi.match(s)), None)
    if bas is None:
        return None
    for i in range(bas, min(bas + 600, len(satirlar))):
        if not re.match(r'\s*(?:@ViewBuilder\s+)?var\s+body\s*:', satirlar[i]):
            continue
        derinlik, basladi = 0, False
        for j in range(i, min(i + 1500, len(satirlar))):
            if satirlar[j].strip().startswith(YORUM):
                continue
            derinlik += satirlar[j].count("{") - satirlar[j].count("}")
            if "{" in satirlar[j]:
                basladi = True
            if basladi and derinlik <= 0:
                return (i, j)
        return (i, min(i + 1500, len(satirlar) - 1))
    return None


def main() -> int:
    sapan, hizada, paysiz = [], 0, 0
    sayfa_sayisi, govde_okunan = 0, 0
    for yol in sorted(KOK.rglob("*.swift")):
        bagil = str(yol.relative_to(KOK))
        if not any(bagil.startswith(d) for d in SAYFA_DIZIN):
            continue
        if not (bagil.endswith("View.swift") or bagil.endswith("Screen.swift")):
            continue
        sayfa_sayisi += 1
        satirlar = yol.read_text(encoding="utf-8", errors="ignore").split("\n")
        aralik = body_araligi(satirlar, yol.stem)
        if aralik is None:
            continue
        govde_okunan += 1
        bas, son = aralik
        en_dis = None
        for i in range(bas, son + 1):
            s = satirlar[i]
            if s.strip().startswith(YORUM):
                continue
            m = YATAY.search(s)
            if not m or m.group(1) == "-":          # (b) negatif pay
                continue
            # (c) arkasında KUTU var mı — tip kuralı, dosya muafiyeti değil
            kuyruk = "\n".join(satirlar[i + 1:i + 4])
            if ".background(" in kuyruk:
                continue
            girinti = len(s) - len(s.lstrip())
            if en_dis is None or girinti < en_dis[0]:
                en_dis = (girinti, m.group(2), i + 1)
        if en_dis is None:                          # (a) kenardan kenara
            paysiz += 1
            continue
        if en_dis[1] == KANON:
            hizada += 1
        else:
            sapan.append((bagil, en_dis[2], en_dis[1]))

    # S0 — konusu yoksa hüküm de yoktur
    if sayfa_sayisi == 0 or govde_okunan == 0:
        print(f"🔴 SAYFA KENARI — S0 VAKUM: sayfa {sayfa_sayisi} · "
              f"gövde {govde_okunan}. Bu 'temiz' değil KÖRLÜKTÜR.")
        return 1

    if sapan:
        print(f"🔴 SAYFA KENARI — S1 İHLALİ ({len(sapan)})")
        print(f"   Kök yatay payı {KANON}pt değil; oyuncu bu sayfaya girince")
        print(f"   bütün içerik yerinden oynuyor:")
        for bagil, sat, deger in sapan:
            print(f"   · {bagil}:{sat}   {deger}pt  (kanon {KANON}pt)")
        return 1

    print(f"✅ SAYFA KENARI HİZADA  ({hizada} sayfa {KANON}pt · "
          f"{paysiz} kenardan kenara · {sayfa_sayisi} sayfa tarandı)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

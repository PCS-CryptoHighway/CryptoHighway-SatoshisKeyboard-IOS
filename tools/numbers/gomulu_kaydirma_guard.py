#!/usr/bin/env python3
"""GÖMÜLÜ KAYDIRMA — bir yüzey KAPSAYICININ içindeyken kendi kabını kurmaz.

═══ NEDEN (2026-09-15 · hüküm 21.241 · READER BULDU) ═══════════════════════
Reader'ın cümlesi:
    *"merge ettiğin sinyal sayfası bazen tüm activity sayfasından
      bağımsızmış gibi tek başına kayabiliyor."*

Sebep tam olarak buydu: `Signal` gömülü kipte çağrılıyordu
(`Signal(pageName: "Activity", gomulu: true)`) ve `gomulu` bayrağı ÜÇ şeyi
koruyordu — `GeometryReader`, zemin, `refreshable` — ama KAYDIRMA KABINI
korumuyordu. Ekranda İKİ dikey kaydırma vardı:

    ActivityView:100   ScrollView          ← kapsayıcı
    Signal:118         ScrollView          ← gömülü olduğu hâlde KURULUYORDU

Parmak hangisine düşerse o yakalar. Reader'ın "BAZEN" demesinin sebebi bu:
kusur her dokunuşta değil, dokunuşun NEREYE düştüğüne göre görünüyordu.

YASA G1 — GÖMÜLÜ YÜZEY KENDİ KAYDIRMA KABINI KURMAZ
    Bir görünüm bir yerde `gomulu: true` ile çağrılıyorsa, o görünümün
    dosyasındaki HER `ScrollView(` çağrısı, onu çevreleyen üye gövdesinde
    `gomulu` bayrağıyla KOŞULLU olmalıdır. Koşulsuz bir kap → KIRMIZI.

⚠ KABI KALDIRMAK YETMEZ, DİZİLİMİ KORUMAK GEREKİR (düzeltmenin kendi dersi):
  `ScrollView` çoklu çocuğa örtük bir dikey dizilim verir. Kabı düşürüp
  yerine hiçbir şey koymamak, kusuru düzeltirken YERLEŞİMİ bozar. Doğru
  düzeltme gömülü dalda aynı dizilimi VARSAYILAN boşluklu bir `VStack` ile
  kurar.

🔴 VAKUM KAPISI (G0) — konusu yoksa "temiz" DEMEZ:
   Hiçbir `gomulu: true` çağrısı bulunamazsa yasa konusuz kalmıştır ve
   `all([])` True döner. O yeşil bir ölçüm değil bir körlüktür → KIRMIZI.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2] / "CryptoHighway"
YORUM = ("//", "///", "*")
# `X(... gomulu: true ...)` — çağrı yeri
CAGRI = re.compile(r'\b([A-Z]\w*)\s*\([^)]*\bgomulu:\s*true')
UYE = re.compile(r'^\s*(?:@\w+\s+)*(?:private\s+|fileprivate\s+|internal\s+)?'
                 r'(?:static\s+)?(?:var|func)\s+\w+')
# Aynı desen AMA adı YAKALAYAN — G2'nin perde muafiyeti ada bakar.
UYE_AD = re.compile(r'^\s*(?:@\w+\s+)*(?:private\s+|fileprivate\s+|internal\s+)?'
                    r'(?:static\s+)?(?:var|func)\s+(\w+)')


def temiz(metin: str) -> list:
    """Yorumları boşaltır ama SATIR SAYISINI korur (yorum kodu taklit eder)."""
    return ["" if s.strip().startswith(YORUM) else s
            for s in metin.split("\n")]


def _kap_govdesi(satirlar, i, tavan=600):
    """`i` satırındaki kabın kapanış satırı."""
    d, basladi = 0, False
    for j in range(i, min(i + tavan, len(satirlar))):
        d += satirlar[j].count("{") - satirlar[j].count("}")
        if "{" in satirlar[j]:
            basladi = True
        if basladi and d <= 0:
            return j
    return min(i + tavan, len(satirlar) - 1)


def g2_ic_ice():
    """DİKEY kap içinde DİKEY kap — bayraktan bağımsız genel sınıf.

    MUAF (ve gerekçeleri yazılı):
      · YATAY kap — yatay bir kap dikey kabı ÇALMAZ.
      · `.sheet`/`fullScreenCover` içeriği — perde kendi kabını KURAR,
        `LFAItemEquipSection.itemPickerSheet` bunun örneğidir.
      · gömme bayrağıyla koşullu kap — G1'in konusu, iki kez sayılmaz.
    """
    tanim = {}
    for p in KOK.rglob("*.swift"):
        for s in temiz(p.read_text(encoding="utf-8", errors="ignore")):
            m = re.match(r'\s*(?:public\s+)?struct\s+(\w+)\s*:\s*View', s)
            if m:
                tanim[m.group(1)] = p

    ihlal, bakilan = [], 0
    for p in sorted(KOK.rglob("*.swift")):
        satirlar = temiz(p.read_text(encoding="utf-8", errors="ignore"))
        for i, s in enumerate(satirlar):
            if "ScrollView(" not in s or ".horizontal" in s:
                continue
            son = _kap_govdesi(satirlar, i)
            govde = "\n".join(satirlar[i:son + 1])
            for m in re.finditer(r'\b([A-Z]\w{2,})\s*\(', govde):
                tip = m.group(1)
                hedef = tanim.get(tip)
                if hedef is None or hedef == p:
                    continue
                bakilan += 1
                ic = temiz(hedef.read_text(encoding="utf-8", errors="ignore"))
                ic_metin = "\n".join(ic)
                for k, ks in enumerate(ic):
                    if "ScrollView(" not in ks or ".horizontal" in ks:
                        continue
                    # çevreleyen üye
                    # 🔴 İLK HÂLİ ADI YANLIŞ OKUDU: satırın SON kelimesini
                    #    alıyordu ve `private var itemPickerSheet: some View {`
                    #    için `{` çıkıyordu → perde muafiyeti hiç eşleşmiyordu.
                    #    Ad, desenin KENDİ yakalama grubundan alınır.
                    uye, bas = "?", 0
                    for j in range(k, -1, -1):
                        mu = UYE_AD.match(ic[j])
                        if mu:
                            uye = mu.group(1)
                            bas = j
                            break
                    uye_govde = "\n".join(ic[bas:k + 1])
                    if "gomulu" in uye_govde:
                        continue                      # G1'in konusu
                    # perde içeriği mi: üye adı bir sheet/cover bloğunda anılıyor mu
                    perde = re.search(
                        r'(?:\.sheet\(|fullScreenCover\()[^\n]*\n(?:[^\n]*\n){0,4}?'
                        r'[^\n]*\b' + re.escape(uye) + r'\b', ic_metin)
                    if perde:
                        continue
                    ihlal.append((tip, f"{p.relative_to(KOK.parent)}:{i+1}",
                                  f"{hedef.relative_to(KOK.parent)}:{k+1}", uye))
    # aynı (tip, iç kap) bir kez
    gorulen, tekil = set(), []
    for a in ihlal:
        if (a[0], a[2]) in gorulen:
            continue
        gorulen.add((a[0], a[2]))
        tekil.append(a)
    return tekil, bakilan


def main() -> int:
    # ── gömülü çağrılan bileşenleri topla ────────────────────────────────
    gomulu_tipler = set()
    for p in KOK.rglob("*.swift"):
        satirlar = temiz(p.read_text(encoding="utf-8", errors="ignore"))
        for s in satirlar:
            for m in CAGRI.finditer(s):
                gomulu_tipler.add(m.group(1))

    # ── G0 VAKUM ─────────────────────────────────────────────────────────
    if not gomulu_tipler:
        print("🔴 G0 VAKUM: hiçbir `gomulu: true` çağrısı bulunamadı.")
        print("   Yasa konusuz kaldı; bu 'temiz' değil KÖRLÜKTÜR.")
        return 1

    # ── tipin tanımlandığı dosyayı bul ───────────────────────────────────
    ihlal = []
    korunan = 0
    bakilan = []
    for tip in sorted(gomulu_tipler):
        tanim = re.compile(rf'^\s*(?:public\s+)?struct\s+{re.escape(tip)}\s*:')
        for p in KOK.rglob("*.swift"):
            satirlar = temiz(p.read_text(encoding="utf-8", errors="ignore"))
            if not any(tanim.match(s) for s in satirlar):
                continue
            bakilan.append(f"{tip} → {p.relative_to(KOK.parent)}")
            for i, s in enumerate(satirlar):
                if "ScrollView(" not in s:
                    continue
                # çevreleyen üye gövdesinde `gomulu` var mı
                bas = 0
                for j in range(i, -1, -1):
                    if UYE.match(satirlar[j]):
                        bas = j
                        break
                govde = "\n".join(satirlar[bas:i + 1])
                if "gomulu" in govde:
                    korunan += 1
                else:
                    ihlal.append((str(p.relative_to(KOK.parent)), i + 1, tip))

    if ihlal:
        print(f"🔴 G1 GÖMÜLÜ YÜZEY KENDİ KAYDIRMA KABINI KURUYOR ({len(ihlal)})")
        for yol, sat, tip in ihlal:
            print(f"   · {yol}:{sat}   (`{tip}` bir yerde `gomulu: true` ile çağrılıyor)")
        print("   Kapsayıcının içinde ikinci bir dikey kaydırma, parmağı ÇALAR:")
        print("   sayfa 'bazen tek başına kayıyor' gibi görünür.")
        print("   ⚠ Kabı kaldırmak YETMEZ: `ScrollView`in çoklu çocuğa verdiği")
        print("     örtük dizilim de korunmalı (varsayılan boşluklu `VStack`).")
        return 1

    # ── G2 — BAYRAKTAN BAĞIMSIZ GENEL SINIF ──────────────────────────────
    #    Kusur bayrağa bağlı DEĞİL: bir DİKEY kabın içine konan HERHANGİ bir
    #    yüzey kendi DİKEY kabını kuruyorsa parmak çalınır. Reader'ın
    #    Sinyal'de hissettiği şeyin dört nüshası daha `ProfileItem`de
    #    bulundu (kapsam taraması, 2026-09-15).
    g2, ic_ice_bakilan = g2_ic_ice()
    if g2:
        print(f"🔴 G2 DİKEY KAP İÇİNDE DİKEY KAP ({len(g2)})")
        for tip, kap, hedef, uye in g2:
            print(f"   · `{tip}` — kap {kap}")
            print(f"     iç kap: {hedef}  (üye `{uye}`)")
        print("   Kapsayıcının içindeki ikinci dikey kap parmağı ÇALAR;")
        print("   oyuncu bunu 'sayfa bazen tek başına kayıyor' diye tarif eder.")
        print("   ⚠ MUAF olanlar: yatay kap · `.sheet`/`fullScreenCover` içeriği")
        print("     · gömme bayrağıyla koşullu kap.")
        return 1

    print(f"✅ GÖMÜLÜ KAYDIRMA TEMİZ  ({len(gomulu_tipler)} gömülü tip · "
          f"{len(bakilan)} tanım dosyası · {korunan} kap `gomulu` ile koşullu · "
          f"koşulsuz 0 · G2: {ic_ice_bakilan} kap-içinde-tip incelendi · "
          f"dikey-içinde-dikey 0)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

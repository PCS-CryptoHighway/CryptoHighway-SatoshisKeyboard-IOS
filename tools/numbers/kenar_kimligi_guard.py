#!/usr/bin/env python3
"""KENAR KİMLİĞİ NÖBETİ — VIP'in dili mandala çevrildi (hüküm 21.231).

VIP ölçüldü (21.230): kenarlarının 5/5'i KARTIN KENDİ AKSANI, 2/5'i DURUM
taşıyor. Kanon (`cardStyle`) ise varsayılanda herkese SABİT `brandCyan`
veriyor — ne kimlik ne durum. Yetenek kanonda vardı, benimseme yoktu.

YASA K1 — KİMLİK ELDEYSE KENAR ONU TAŞIR
    Bir `cardStyle()` çağrısı, onu çevreleyen ÜYE GÖVDESİNDE bir kimlik/
    kademe/durum rengi varken `accent:` vermiyorsa KIRMIZI. Kart kim
    olduğunu biliyor ama kenarı marka rengi söylüyor demektir.

⚠ "Hepsi versin" YANLIŞ olurdu ve bu nöbet onu İSTEMEZ: nötr bir kartın
  (ayar satırı, boş durum, bilgi kutusu) kimliği YOKTUR; zorla takılan
  kimlik kimliği anlamsızlaştırır. Bugün 56 kap doğru şekilde nötrdür.

🔴 VAKUM KAPISI — İKİ YARIM, İKİSİ DE GEREKLİ
YASA K0a — KONUSU YOKSA "TEMİZ" DEMEZ
    İlk hâli boş bir ağaçta yeşil yandı: 0 kap bulunca `borclu` boş kalıyor
    ve `all([])` True dönüyordu. Nöbetlerin kendi sınavı (`nobet_vakum_kapisi`)
    onu KÖR saydı ve mandalı kırdı — haklıydı. Konu yoksa hüküm de yoktur.

YASA K0b — DESEN HAM SAYIMI KARŞILAMALI · ONUNCU YÜZDEN DOĞDU
   Bu nöbetin ATASI kendi düzelttiği çağrıları göremedi: onları ÇOK SATIRLI
   yazdım, deseni tek satır okuyordu, toplam 68'den 64'e düştü ve araç
   "0 aday" dedi. Cevabın bir kısmı düzeltme, bir kısmı KÖRLÜKTÜ.
   Bu yüzden her koşu ham `.cardStyle(` sayısını desen eşleşmesiyle
   KARŞILAŞTIRIR; tutmuyorsa yeşil basmaz, KIRMIZI basar.

⚠ KÖR NOKTA, YAZILI: kimlik en yakın üye gövdesinden DAHA ÜST bir blokta
  durursa görünmez. Sayı bir ALT SINIRDIR; üst sınır iddiası yoktur.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2] / "CryptoHighway"
# bir seviye iç parantez (parantez tuzağı, 9. yüz) + çok satır (10. yüz)
CAGRI = re.compile(r'\.cardStyle\(((?:[^()]|\([^()]*\))*)\)', re.DOTALL)
KIMLIK = re.compile(r'\b(accent|acc|tierColor|frameColor|nameColor|set\.accent'
                    r'|line\.accent|worn|identitySet|IdentitySet|ItemTier|tier)\b')
UYE = re.compile(r'^\s*(?:@\w+\s+)*(?:private\s+|fileprivate\s+|internal\s+)?'
                 r'(?:static\s+)?(?:var|func)\s+\w+')
YORUM = ("//", "///", "*")


def govde_basi(satirlar, i):
    for j in range(i, -1, -1):
        if UYE.match(satirlar[j]):
            return j
    return 0


def main() -> int:
    borclu, nötr, veren = [], 0, 0
    ham = eslesen = 0
    for yol in sorted(KOK.rglob("*.swift")):
        metin = yol.read_text(encoding="utf-8", errors="ignore")
        if ".cardStyle(" not in metin:
            continue
        satirlar = metin.split("\n")
        # yorumu boşalt ama SATIR SAYISINI koru (yorum kodu taklit eder)
        temiz = "\n".join("" if s.strip().startswith(YORUM) else s for s in satirlar)
        ham += temiz.count(".cardStyle(")
        for m in CAGRI.finditer(temiz):
            eslesen += 1
            sat = temiz[:m.start()].count("\n")
            if "accent:" in m.group(1):
                veren += 1
                continue
            bas = govde_basi(satirlar, sat)
            govde = "\n".join(x for x in satirlar[bas:sat + 1]
                              if not x.strip().startswith(YORUM))
            k = KIMLIK.search(govde)
            if k:
                borclu.append((str(yol.relative_to(KOK.parent)), sat + 1,
                               k.group(1), satirlar[bas].strip()[:44]))
            else:
                nötr += 1

    # K0a — KONUSU YOKSA "TEMİZ" DEMEZ (nöbetlerin kendi sınavı, indeks 16.4)
    #        Boş bir ağaçta bu nöbet 0 kap bulur ve `borclu` boş kalır:
    #        `all([])` her zaman True'dur. O yeşil bir ölçüm DEĞİL bir
    #        körlüktür. Konu yoksa hüküm de yoktur.
    if eslesen == 0:
        print("🔴 KENAR KİMLİĞİ — K0a VAKUM: agacta tek bir `cardStyle(` yok.")
        print("   Bu 'temiz' degil KORLUKTUR — olculecek konu bulunamadi.")
        return 1

    # K0b — vakum kapısı: desen körlüğü sessiz kalamaz
    if ham != eslesen:
        print(f"🔴 KENAR KİMLİĞİ — K0b VAKUM: ham {ham} · desen {eslesen}")
        print(f"   {ham - eslesen} çağrı desene TAKILMIYOR; okuma güvenilir değil.")
        return 1

    if borclu:
        print(f"🔴 KENAR KİMLİĞİ — K1 İHLALİ ({len(borclu)})")
        print("   Kart kim olduğunu biliyor ama kenarı MARKA rengi söylüyor:")
        for yol, sat, k, uye in borclu:
            print(f"   · {yol}:{sat}   gövde `{uye}`  ·  eldeki kimlik `{k}`")
        print("   ⇒ `cardStyle(accent: <o kimlik>)` ver; kimlik gerçekten YOKSA")
        print("     gövdedeki adı kimlik sözlüğünden çıkar (ve sebebini yaz).")
        return 1

    print(f"✅ KENAR KİMLİĞİ TEMİZ  ({eslesen} kap · {veren} kendi aksanını veriyor "
          f"· {nötr} nötr · borçlu 0)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
ÜST ÇUBUK H2O — SUNUCUDAN, TEK İSTEK, TEK BİÇİM (sk-ustbar-h2o, 2026-10-08)

═══ NEDEN ═════════════════════════════════════════════════════════════════════
`SKUstBarKoprusu` `h2o: nil` sabitiyle kuruluyordu → H2O çipi hiç çizilmiyordu.
§9 D7'nin koşulu "kaynak gelene dek çizilmez" idi; kaynak geldi: Server
`GET /sk/wallet` `balances.h2oCenti` (M2 §4.5; G4 başlangıç kiti H2O 40). RN
aynı dalgada (`sk-rn-ustbar-seri`) okuyor; iOS sabit kalırsa "her şey gerçek"
ihlali ve iki istemci farklı oyuncu sayısı gösterir.

KARAR: okunan değer basılır (0 dahil: sunucu 0 dediyse "0"); okunamayan H2O
`nil` kalır ve çip ÇİZİLMEZ (D7 — "—" basmak "ölçtüm, boştu" demektir).

═══ YASALAR ═══════════════════════════════════════════════════════════════════
  H1 KAYNAK: köprünün `h2o:` argümanı `SKPaketServisi.ortak.bakiye?.h2oCenti`
     okur; `nil` / `"-"` / `"—"` / sayı sabiti değildir.
  H2 TEK BİÇİM: H2O sayısı `SKPaketParasi.h2oSayi` ile kurulur; paket metni
     (`metin` · `.h2o`) de aynı fonksiyonu çağırır (formül iki yerde yazılmaz).
  H3 TAZELEME: köprü açılış tazelemesinde VE tekrar basışta
     `SKPaketServisi.ortak.cuzdaniYukle()` çağırır (çubuk eski bakiyede kalmaz).
  H4 YOKLUK: `SKBakiyeSeridi` H2O çipini yalnız `ozet.h2o != nil` iken çizer.
  H5 TEK İSTEK: `"/sk/wallet"` GET'i yalnız mevcut iki serviste (paket ·
     uyanış cüzdanı); üst çubuk yeni istemci açmaz.
  VAKUM: dosyalardan biri yoksa ya da köprü bulunamazsa çıkış 2.

Kullanım:  python3 tools/numbers/ustbar_h2o_guard.py
Çıkış   :  0 yeşil · 1 ihlal · 2 vakum
"""

import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "ortak"))
from kaynak import yorumsuz  # noqa: E402

KOK = pathlib.Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
USTBAR = UYG / "SK" / "Kabuk" / "SKUstBar.swift"
PAKET = UYG / "SK" / "Paket" / "SKPaketServisi.swift"
CUZDAN_IZINLI = {"SK/Paket/SKPaketServisi.swift", "SK/Uyanis/SKUyanisCuzdanServisi.swift"}


def vakum(m):
    print("🔴 VAKUM: " + m)
    print("   Boş küme hüküm veremez; 'bulamadım' ile 'yok' AYRI şeylerdir.")
    return 2


def main():
    for p in (USTBAR, PAKET):
        if not p.exists():
            return vakum("dosya yok — %s" % p.relative_to(KOK))
    ust = yorumsuz(USTBAR.read_text(encoding="utf-8"))
    paket = yorumsuz(PAKET.read_text(encoding="utf-8"))
    kopru = re.search(r"struct SKUstBarKoprusu: ViewModifier \{(.*?)\n\}\n", ust, re.S)
    if not kopru:
        return vakum("`SKUstBarKoprusu` bulunamadı")
    k = kopru.group(1)
    ihlal = []

    # H1
    h2o = re.search(r"\n\s*h2o: ([^\n]*?),?\n", k)
    if not h2o:
        ihlal.append("H1 köprüde `h2o:` argümanı bulunamadı (ölçülemedi = kırmızı).")
    else:
        arg = h2o.group(1).strip()
        if not re.search(r"SKPaketServisi\.ortak\.bakiye\?\.h2oCenti", arg):
            ihlal.append("H1 `h2o:` sunucu bakiyesini okumuyor: %r" % arg)
        if re.fullmatch(r'(nil|"-"|"—"|"[0-9.,]*"|[0-9]+)', arg) or re.search(r'\?\?\s*("-"|"—"|"0"|0\b)', arg):
            ihlal.append("H1 `h2o:` sabit ya da uydurma yokluk işareti: %r" % arg)
        if "SKPaketParasi.h2oSayi(" not in arg:
            ihlal.append("H2 üst çubuk H2O'yu `SKPaketParasi.h2oSayi` ile biçimlemiyor: %r" % arg)

    # H2
    fn = re.search(r"static func h2oSayi\(_ miktar: Int, dil: SKParaDili\) -> String \{(.*?)\n    \}", paket, re.S)
    if not fn or "SKSayi.sayi(Double(miktar) / 100, hane: miktar % 100 == 0 ? 0 : 2, dil: dil)" not in fn.group(1):
        ihlal.append("H2 `SKPaketParasi.h2oSayi` yok ya da formülü değişmiş (centi/100, tam ise 0 hane, seçili dil).")
    metin = re.search(r"case \.h2o:\s*\n\s*return ([^\n]*)", paket)
    if not metin or "SKPaketParasi.h2oSayi(miktar, dil: dil)" not in metin.group(1):
        ihlal.append("H2 paket `metin` `.h2o` aynı fonksiyonu çağırmıyor (formül iki yerde).")
    if len(re.findall(r"Double\(miktar\) / 100", paket)) != 1:
        ihlal.append("H2 H2O formülü paket dosyasında birden çok yerde yazılı.")

    # H3
    acilis = re.search(r"acilistaTazelenir\(\) \{(.*?)\n\s*\}", k, re.S)
    if not acilis or "SKPaketServisi.ortak.cuzdaniYukle()" not in acilis.group(1):
        ihlal.append("H3 açılış tazelemesi SK cüzdanını okumuyor (`cuzdaniYukle`).")
    basis = re.search(r"\.onChange\(of: tekrarBasis\)(.*?)\n\s*\}", k, re.S)
    if not basis or "SKPaketServisi.ortak.cuzdaniYukle()" not in basis.group(1):
        ihlal.append("H3 tekrar basış SK cüzdanını tazelemiyor (`cuzdaniYukle`).")

    # H4
    serit = re.search(r"struct SKBakiyeSeridi: View \{(.*?)\n\}\n", ust, re.S)
    if not serit:
        return vakum("`SKBakiyeSeridi` bulunamadı")
    if not re.search(r"if ozet\.h2o != nil \{\s*Text\(verbatim: \"·\"\)\s*SKParaCipi\(deger: ozet\.h2o, birim: \.h2o\)", serit.group(1)):
        ihlal.append("H4 `SKBakiyeSeridi` H2O çipini `ozet.h2o != nil` koşuluyla çizmiyor (okunamayan H2O gizli kalmalı).")

    # H5
    istekler = []
    for p in sorted(UYG.rglob("*.swift")):
        kod = yorumsuz(p.read_text(encoding="utf-8"))
        if re.search(r'path: "/sk/wallet", method: \.GET', kod):
            istekler.append(str(p.relative_to(UYG)))
    if not istekler:
        return vakum("`/sk/wallet` GET'i hiç bulunamadı")
    for r in istekler:
        if r not in CUZDAN_IZINLI:
            ihlal.append("H5 %s yeni `/sk/wallet` istemcisi açıyor (tek istek: `SKPaketServisi.cuzdaniYukle`)." % r)

    if ihlal:
        print("🔴 ustbar_h2o: %d ihlal" % len(ihlal))
        for i in ihlal:
            print("   " + i)
        return 1
    print("🟢 ustbar_h2o: H2O ← /sk/wallet h2oCenti · tek biçim h2oSayi · açılış+tekrar basış tazeler · okunamayan gizli · /sk/wallet istemcisi %d (izinli)" % len(istekler))
    return 0


if __name__ == "__main__":
    sys.exit(main())

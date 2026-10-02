#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
GOLD BAKİYESİ — TEK KAYNAK, TEK BİÇİM (elle doğrulama K3, 2026-10-02)

═══ NEDEN ═════════════════════════════════════════════════════════════════════
Gold'u 0 olan oyuncu üç yerde üç biçim görüyordu: üst çubuk "- gold", Caravan
onayı "from your — gold", OFFERS "0". Kök tek: Server liste ucu `quantity > 0`
süzer (`user.item.service.ts`), Gold 0'da GOLD satırı HİÇ gelmez; istemci
`goldItem` nil kalır ve her yüzey "yokluğu" kendi işaretiyle uydururdu. Aynı
kök 23 → 0 düşüşünde eski "23"ü ekranda bırakıyordu (nil yazılmıyordu).

KARAR (ZeroLaw para yüzeyi sınırı): "sunucu cevap verdi, satır yok" = 0 (gerçek
değer, "0" basılır) · "cevap gelmedi" = bilinmiyor (`ZeroLaw.unknownTight` "—").

═══ YASALAR ═══════════════════════════════════════════════════════════════════
  G1 TEK KAYNAK: `UserViewModel` dışında hiçbir Swift KODU `goldItem` okumaz;
     Gold bakiyesi `goldBakiyesi` (Int?) ya da `goldMetni` (String) ile okunur.
  G2 TEK BİÇİM: `goldMetni` = `goldBakiyesi.map { TrueScale.exact($0) } ??
     ZeroLaw.unknownTight`; `goldBakiyesi` satır yokken `goldYanitlandi ? 0 : nil`.
  G3 YANIT = BİLGİ: `fetchGoldItem` başarısı `goldItem`ı KOŞULSUZ yazar (nil
     dahil — eski bakiye kalmaz) ve `goldYanitlandi = true` der.
  G4 TERMİNAL KARTLARI: OFFERS cüzdan satırı (TerminalCashCard ·
     TerminalMerchantsCard) GOLD'u `userVM.goldMetni` ile basar (`userItems`
     ilk sayfası GOLD'u taşımayabilir — "0" uydurulmaz).
  G5 YOKLUK İŞARETİ: Gold bakiyesi yanında `?? "-"`, `?? "…"`, `?? 0` yok
     (goldBakiyesi/goldMetni okuyan satırlarda) — Market hata metni hariç
     (`%d` biçimi; satır sayılır, ihlal değil — ⓘ).
  VAKUM: `goldMetni`/`goldBakiyesi` okuyan dosya < 10 ise çıkış 2.

Kullanım:  python3 tools/numbers/gold_bakiye_bicimi_guard.py
Çıkış   :  0 yeşil · 1 ihlal · 2 vakum
"""

import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "ortak"))
from kaynak import yorumsuz  # noqa: E402

KOK = pathlib.Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
VM = UYG / "ViewModel" / "UserViewModel.swift"
KARTLAR = [UYG / "NewComponents" / "Terminal" / "TerminalCashCard.swift",
           UYG / "NewComponents" / "Terminal" / "TerminalMerchantsCard.swift"]
ASGARI_TUKETICI = 10
# `%d` biçimli hata cümlesi — bilinmeyen Gold'da 0 der; sayılır, basılır.
BILINEN_ISTISNA = {"View/Main/Market/Market.swift"}


def vakum(m):
    print("🔴 VAKUM: " + m)
    print("   Boş küme hüküm veremez; 'bulamadım' ile 'yok' AYRI şeylerdir.")
    return 2


def main():
    for p in (VM, *KARTLAR):
        if not p.exists():
            return vakum("dosya yok — %s" % p.relative_to(KOK))
    ihlal, bilgi = [], []
    tuketici = []

    # G1 + G5
    for p in sorted(UYG.rglob("*.swift")):
        if p == VM:
            continue
        kod = yorumsuz(p.read_text(encoding="utf-8"))
        rel = str(p.relative_to(UYG))
        for m in re.finditer(r"\bgoldItem\b", kod):
            satir = kod.count("\n", 0, m.start()) + 1
            ihlal.append("G1 %s:%d `goldItem` okunuyor — tek kaynak `goldBakiyesi`/`goldMetni`." % (rel, satir))
        if re.search(r"\bgold(Bakiyesi|Metni)\b", kod):
            tuketici.append(rel)
        for m in re.finditer(r"goldBakiyesi[^\n]*\?\?\s*(\"-\"|\"…\"|0\b)", kod):
            satir = kod.count("\n", 0, m.start()) + 1
            if rel in BILINEN_ISTISNA:
                bilgi.append("ⓘ G5 %s:%d bilinen istisna (`%%d` hata cümlesi)" % (rel, satir))
            else:
                ihlal.append("G5 %s:%d Gold yokluğu uydurma işaretle: %r" % (rel, satir, m.group(0)))

    vm = yorumsuz(VM.read_text(encoding="utf-8"))
    # G2
    if not re.search(r"var goldMetni: String \{\s*goldBakiyesi\.map \{ TrueScale\.exact\(\$0\) \} \?\? ZeroLaw\.unknownTight\s*\}", vm):
        ihlal.append("G2 `goldMetni` tek biçimde değil (TrueScale.exact · ZeroLaw.unknownTight).")
    gb = re.search(r"var goldBakiyesi: Int\? \{(.*?)\n    \}", vm, re.S)
    if not gb or "goldItem.availableQuantity" not in gb.group(1) or "goldYanitlandi ? 0 : nil" not in gb.group(1):
        ihlal.append("G2 `goldBakiyesi` satır yokken `goldYanitlandi ? 0 : nil` demiyor.")
    # G3
    fg = re.search(r"func fetchGoldItem\(.*?\n    \}", vm, re.S)
    if not fg:
        ihlal.append("G3 `fetchGoldItem` bulunamadı (ölçülemedi = kırmızı).")
    else:
        g = fg.group(0)
        if "self?.goldItem = gold\n" not in g or "self?.goldYanitlandi = true" not in g:
            ihlal.append("G3 `fetchGoldItem` yanıtı koşulsuz yazmıyor (eski bakiye kalır / 0 bilinmez).")
        if re.search(r"if let gold \{ self\?\.goldItem = gold \}", g):
            ihlal.append("G3 `fetchGoldItem` satır yokken goldItem'ı yazmıyor (23 → 0 düşüşü görünmez).")
    # G4
    for p in KARTLAR:
        kod = yorumsuz(p.read_text(encoding="utf-8"))
        if not re.search(r'== "GOLD"', kod) or "userVM.goldMetni" not in kod:
            ihlal.append("G4 %s OFFERS cüzdan satırı GOLD'u `userVM.goldMetni` ile basmıyor." % p.name)

    if len(tuketici) < ASGARI_TUKETICI:
        return vakum("`goldBakiyesi`/`goldMetni` okuyan dosya %d < %d" % (len(tuketici), ASGARI_TUKETICI))

    for b in bilgi:
        print(b)
    if ihlal:
        print("🔴 GOLD BAKİYESİ — %d ihlal" % len(ihlal))
        for i in ihlal:
            print("   · " + i)
        return 1
    print("✅ GOLD BAKİYESİ TEK KAYNAK, TEK BİÇİM — %d tüketici dosya · 0 = \"0\" · bilinmiyor = \"—\"" % len(tuketici))
    return 0


if __name__ == "__main__":
    sys.exit(main())

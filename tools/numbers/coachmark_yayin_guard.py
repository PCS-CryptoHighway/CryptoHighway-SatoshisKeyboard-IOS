#!/usr/bin/env python3
"""COACHMARK YAYIN NÖBETİ (2026-09-06, HAT ㉔ · 20.43)

Ölçüldü: `TutorialCoordinator.updateAnchorFrames` tur AKTİFKEN HER KAREDE `objectWillChange.send()`
yolluyordu; koordinatörün 14 abonesi var (11'i aynı zamanda anchor ÜRETİCİSİ) ve frame'i okuyan
TEK abone overlay'di. Yayın → gövde yeniden değerlendirme → yeni preference → yayın (yankı):
tur açıkken NewTerminalView + CryptoView + LFAPlayView (~4.200 satır) her karede yeniden
değerlendiriliyordu (120Hz = 8,33 ms bütçe).

Korunanlar:
  1. `CoachmarkAnchorBox` VAR; `frames` ONDA ve `@Published` DEĞİL (scroll tur KAPALIYKEN de
     frame üretir — yayın elle ve yalnız tur aktifken).
  2. `TutorialCoordinator` gövdesinde depolanmış `anchorFrames` alanı YOK (kare-başı yayının eski kaynağı).
  3. `TutorialCoordinator` gövdesinde `objectWillChange.send()` YOK — yayın kutuya taşındı.
  4. `anchorKutusu` `let` (referans sabit) ve `@Published` DEĞİL — kutunun yayını koordinatöre SIÇRAMAZ.
  5. `updateAnchorFrames` kutuya yazar ve kapı `isActive`tir (tur kapalıyken kimse uyandırılmaz).
  6. `CoachmarkAnchorBox.guncelle` `yayinla` koşuluyla `objectWillChange.send()` yollar
     (aksi hâlde spotlight hiç tazelenmez — sessiz ölüm).
  7. `CoachmarkOverlayGovde` kutuya `@ObservedObject` ile ABONE ve frame'i `anchorlar.frames[` ile okur;
     tüm depoda `coachmark.anchorFrames` okuması 0.
  8. Kök montajı (`CoachmarkOverlayView`) kutuyu ELDEN geçirir.

Mutasyon: `updateAnchorFrames`e `objectWillChange.send()` geri ⇒ 🔴 · `anchorKutusu` `@Published var` ⇒ 🔴 ·
`@ObservedObject` sökülür ⇒ 🔴 · `guncelle`den yayın silinir ⇒ 🔴 · `yayinla: isActive` → `true` ⇒ 🔴.
"""
import re, sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
APP = KOK / "CryptoHighway"
ENG = APP / "Components/Tutorial/CoachmarkEngine.swift"


def yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    s = re.sub(r"^\s*///.*$", "", s, flags=re.M)
    return re.sub(r"^\s*//.*$", "", s, flags=re.M)


def govde(kaynak: str, imza: str) -> str:
    """imza'yı içeren bloğun { … } gövdesi (süslü parantez dengeli)."""
    i = kaynak.find(imza)
    if i < 0:
        return ""
    j = kaynak.find("{", i)
    if j < 0:
        return ""
    d, k = 0, j
    while k < len(kaynak):
        if kaynak[k] == "{":
            d += 1
        elif kaynak[k] == "}":
            d -= 1
            if d == 0:
                return kaynak[j:k + 1]
        k += 1
    return kaynak[j:]


def main() -> int:
    if not ENG.exists():
        print(f"🔴 dosya yok: {ENG.relative_to(KOK)}")
        return 1
    eng = yorumsuz(ENG.read_text(encoding="utf-8"))
    hata = []

    # 1. Kutu var, frames onda, @Published değil
    kutu = govde(eng, "final class CoachmarkAnchorBox")
    if not kutu:
        hata.append("CoachmarkAnchorBox yok (vakum: kare-başı yayının dar alıcısı)")
    else:
        if not re.search(r"private\(set\)\s+var\s+frames:\s*\[String:\s*CGRect\]", kutu):
            hata.append("CoachmarkAnchorBox.frames alanı yok")
        if re.search(r"@Published[^\n]*\bframes\b", kutu):
            hata.append("frames @Published olmuş — tur KAPALIYKEN de her scroll karesinde overlay uyanır")
        # 6. yayın kapılı ve VAR
        g = govde(kutu, "func guncelle(")
        if not g:
            hata.append("CoachmarkAnchorBox.guncelle yok")
        elif "objectWillChange.send()" not in g:
            hata.append("guncelle yayın YOLLAMIYOR — spotlight taze frame görmez (sessiz ölüm)")
        elif "if yayinla" not in g:
            hata.append("guncelle yayını `yayinla` kapısına bağlı değil (tur kapalıyken de yayın)")

    # 2-5. Koordinatör
    koord = govde(eng, "final class TutorialCoordinator")
    if not koord:
        hata.append("TutorialCoordinator gövdesi okunamadı (vakum)")
    else:
        if re.search(r"var\s+anchorFrames\s*:\s*\[String:\s*CGRect\]", koord):
            hata.append("TutorialCoordinator'da depolanmış anchorFrames geri gelmiş (20.43 kaynağı)")
        if "objectWillChange.send()" in koord:
            hata.append("TutorialCoordinator kare-başı yayına geri dönmüş (objectWillChange.send)")
        if not re.search(r"^\s*let\s+anchorKutusu\s*=\s*CoachmarkAnchorBox\(\)", koord, re.M):
            hata.append("anchorKutusu `let` değil / yok — referans sabit olmalı")
        if re.search(r"@Published[^\n]*anchorKutusu", koord):
            hata.append("anchorKutusu @Published olmuş — kutunun yayını 14 aboneye geri sıçrar")
        u = govde(koord, "func updateAnchorFrames(")
        if not u:
            hata.append("updateAnchorFrames yok")
        else:
            if "anchorKutusu.guncelle(frames, yayinla: isActive)" not in u:
                hata.append("updateAnchorFrames kutuya `yayinla: isActive` kapısıyla yazmıyor")

    # 7. Overlay gövdesi kutuya abone + frame'i kutudan okuyor
    gov = govde(eng, "struct CoachmarkOverlayGovde")
    if not gov:
        hata.append("CoachmarkOverlayGovde yok (overlay bölünmesi geri alınmış)")
    else:
        if not re.search(r"@ObservedObject\s+var\s+anchorlar:\s*CoachmarkAnchorBox", gov):
            hata.append("CoachmarkOverlayGovde kutuya @ObservedObject ile ABONE değil — spotlight donar")
        if "anchorlar.frames[step.anchorID]" not in gov:
            hata.append("spotlight frame'i kutudan okumuyor")

    # 8. Kök montajı kutuyu elden geçirir
    kok = govde(eng, "struct CoachmarkOverlayView")
    if not kok or "CoachmarkOverlayGovde(anchorlar: coachmark.anchorKutusu)" not in kok:
        hata.append("kök montajı kutuyu gövdeye elden geçirmiyor")

    # 7b. Depo genelinde eski okuma kalmadı
    for p in sorted(APP.rglob("*.swift")):
        if "coachmark.anchorFrames" in yorumsuz(p.read_text(encoding="utf-8")):
            hata.append(f"eski okuma duruyor: {p.relative_to(KOK)} → coachmark.anchorFrames")

    if hata:
        print("🔴 COACHMARK YAYIN NÖBETİ")
        for h in hata:
            print(f"   • {h}")
        print("   Kural: kare-başı anchor yayını YALNIZ CoachmarkAnchorBox'a gider; koordinatörün")
        print("   yayını ADIM başınadır (14 abone, 11'i anchor üreticisi → yankı).")
        return 1
    print("✅ coachmark yayın nöbeti: kare-başı yayın kutuda, koordinatör adım başına")
    return 0


if __name__ == "__main__":
    sys.exit(main())

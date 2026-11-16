#!/usr/bin/env python3
"""X328 DİL SATIRI BÜTÜNÜYLE DOKUNULUR — TF 2017 öncesi küçükler (2026-11-16) · mutasyon: x328_dil_satiri_mutasyon.py

Ayarlar › Language (`ChooseLanguageView` › `ChooseLanguageItem`): dokunuşu yalnız sağdaki daire / onay düğmesi
alıyordu; bayrak ve dil adı ölüydü (X321T2Kare 4. koşu ölçtü: metne dokunuş hiçbir şey yapmıyordu). Onarım görünümü
değiştirmez, yeni söz yok; satır var olan seçim eylemini çağırır.

  E  TEK EYLEM — `private func sec()` sesi çalar ve `action()`ı çağırır; gövdede `action()` yalnız orada, `sec()`yi
     çağıran tek `Button`.
  S  SATIR TEK DÜĞME — `ChooseLanguageItem.body` = `Button { sec() } label: { satir }` + `.buttonStyle(ScaleButtonStyle())`
     (merdiven); `private var satir` = `HStack(alignment: .top) { bayrak · ad · açıklama · işaret · ayraç }
     .contentShape(Rectangle())` (hedef alanı satırın tamamı; etiket ayrı özellikte, `hedef_alani` 40 pt bayrağı düğme
     sanmasın).
     Gövdede ikinci `Button` yok (daire yalnız işaret), `.onTapGesture` yok (`tap_jesti` / `voiceover_kumanda`:
     kumanda = Button). VoiceOver: `.accessibilityAddTraits(isSelected ? .isSelected : [])`.
  R  ROL TARAMASI — seçim işareti (`Image("checkGreen")` ↔ `else { Circle()` ikilisi) uygulamada yalnız
     `ChooseLanguageItem`de (11-16 ölçüldü: 1 yer; öteki `checkGreen`ler durum işareti). Etiketi YALNIZ bu işaret
     olan bir `Button` (eski kusurun biçimi: satırın geri kalanı ölü) hiçbir dosyada yok. Dil sayfası iki satırı da
     bu bileşenle çizer (Türkçe · English).
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, çıpalar bulunur; değilse 🔴.

Kök: `SK_X328_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X328_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
DIL = UYG / "NewComponents" / "Settings" / "ChooseLanguageView.swift"
KALIP_ONAYLI = {"NewComponents/Settings/ChooseLanguageView.swift"}


def kodsuz(s: str) -> str:
    return "\n".join(l.split("//")[0] if "//" in l and '"' not in l.split("//")[0] else l for l in s.split("\n")
                     if not l.strip().startswith("//"))


def govde(t: str, bas: str) -> str:
    i = t.find(bas)
    if i < 0:
        return ""
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[j:k + 1]
    return ""


ISARET = re.compile(r'Image\("checkGreen"\)[^{}]*(?:\{[^{}]*\}[^{}]*)*?\}\s*else\s*\{\s*Circle\(\)')
YALNIZ_ISARET = re.compile(r'label:\s*\{\s*if\s+[\w.!]+\s*\{\s*Image\("checkGreen"\)')


def main() -> int:
    yasa: dict[str, list[str]] = {"E": [], "S": [], "R": [], "V1": []}
    try:
        t = kodsuz(DIL.read_text(encoding="utf-8"))
    except OSError as e:
        print(f"🔴 x328_dil_satiri:\n   V1  okunamadı: {DIL.name} ({e})")
        return 1

    kalem = govde(t, "struct ChooseLanguageItem: View")
    if not kalem:
        yasa["V1"].append("`struct ChooseLanguageItem: View` gövdesi yok")
    else:
        sec = govde(kalem, "private func sec()")
        if not sec:
            yasa["E"].append("`private func sec()` yok (satır tek eylemden geçmiyor)")
        elif "action()" not in sec or "SFXManager.shared.playEnhanced(.success, haptic: .successPop)" not in sec:
            yasa["E"].append("`sec()` sesi + `action()`ı birlikte taşımıyor")
        if kalem.count("action()") != 1:
            yasa["E"].append(f"`action()` gövdede {kalem.count('action()')} kez (yalnız `sec()` içinde 1 beklenir)")
        bodyg = govde(kalem, "var body: some View")
        if not bodyg:
            yasa["V1"].append("`ChooseLanguageItem.body` yok")
        else:
            if not re.match(r"\{\s*Button\s*\{\s*sec\(\)\s*\}\s*label:\s*\{\s*satir\s*\}\s*"
                            r"\.buttonStyle\(ScaleButtonStyle\(\)\)", bodyg):
                yasa["S"].append("gövde `Button { sec() } label: { satir }` + `.buttonStyle(ScaleButtonStyle())` değil "
                                 "(satır düğme değil ya da bası görünmez)")
            satir = govde(kalem, "private var satir: some View")
            if not satir:
                yasa["S"].append("`private var satir: some View` (düğmenin etiketi) yok")
            dugme = len(re.findall(r"\bButton\s*\{", kalem))
            if dugme != 1:
                yasa["S"].append(f"bileşende {dugme} `Button` (1 beklenir: satırın kendisi)")
            if ".onTapGesture" in kalem:
                yasa["S"].append("bileşende `.onTapGesture` (kumanda Button olur)")
            hst = govde(satir, "HStack(alignment: .top)") if satir else ""
            kuyruk = satir[satir.find(hst) + len(hst):] if hst else ""
            if satir and not re.match(r"\s*\.contentShape\(Rectangle\(\)\)\s*\}\s*$", kuyruk):
                yasa["S"].append("`satir` `.contentShape(Rectangle())` ile kapanmıyor (Spacer boşluğu ölü)")
            if satir and not all(s in satir for s in ("Image(flagName)", "Text(title)", "Text(description)")):
                yasa["S"].append("`satir` bayrak + ad + açıklamayı taşımıyor (düğmenin etiketi satırın tamamı değil)")
            if ".accessibilityAddTraits(isSelected ? .isSelected : [])" not in bodyg:
                yasa["S"].append("VoiceOver seçili hâli duymuyor (`.accessibilityAddTraits(isSelected ? .isSelected : [])` yok)")

    dilg = govde(t, "struct ChooseLanguageView: View")
    if dilg.count("ChooseLanguageItem(") != 2:
        yasa["R"].append(f"dil sayfası {dilg.count('ChooseLanguageItem(')} satırı bileşenle çiziyor (2 beklenir)")

    sayac = 0
    for p in sorted(UYG.rglob("*.swift")):
        try:
            s = kodsuz(p.read_text(encoding="utf-8"))
        except OSError:
            continue
        rel = p.relative_to(UYG).as_posix()
        n = len(ISARET.findall(s))
        sayac += n
        if n and rel not in KALIP_ONAYLI:
            yasa["R"].append(f"{rel}: seçim işareti (checkGreen ↔ Circle) {n} yerde — satır kalıbı ölçülüp sınıflanmadı")
        if YALNIZ_ISARET.search(s):
            yasa["R"].append(f"{rel}: etiketi yalnız seçim işareti olan Button (satırın geri kalanı ölü)")
    if sayac == 0:
        yasa["V1"].append("rol taraması seçim işaretini hiç bulmadı (ChooseLanguageItem en az 1)")

    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x328_dil_satiri:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x328_dil_satiri: E tek eylem `sec()` · S satır tek Button (merdiven + VoiceOver seçili) · "
          f"R seçim işareti {sayac} yerde, dil sayfası 2 satır bileşenden")
    return 0


if __name__ == "__main__":
    sys.exit(main())

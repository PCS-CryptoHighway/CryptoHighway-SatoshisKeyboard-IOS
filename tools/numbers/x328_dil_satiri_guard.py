#!/usr/bin/env python3
"""X328 DİL SATIRI BÜTÜNÜYLE DOKUNULUR — TF 2017 öncesi küçükler (2026-11-16) · mutasyon: x328_dil_satiri_mutasyon.py

Ayarlar › Language (`ChooseLanguageView` › `ChooseLanguageItem`): dokunuşu yalnız sağdaki daire / onay düğmesi
alıyordu; bayrak ve dil adı ölüydü (X321T2Kare 4. koşu ölçtü: metne dokunuş hiçbir şey yapmıyordu). Onarım görünümü
değiştirmez, yeni söz yok; satır var olan seçim eylemini çağırır.

  E  TEK EYLEM — `private func sec()` sesi çalar ve `action()`ı çağırır; gövdede `action()` yalnız orada (iki yol
     ayrı eylem taşımaz). Daire düğmesi `sec()` çağırır.
  S  SATIR DOKUNULUR — `ChooseLanguageItem.body` dış `HStack`i `.contentShape(Rectangle())` + `.onTapGesture { sec() }`
     ile kapanır (boşluk dahil satırın tamamı; daire kendi düğmesi olarak önce yakalar).
  R  ROL TARAMASI — aynı seçim kalıbı (bir `Button` etiketinde `Image("checkGreen")` ↔ `Circle()` seçili / seçisiz
     ikilisi) uygulamada yalnız `ChooseLanguageItem`de (11-16 ölçüldü: 1 yer; öteki `checkGreen`ler durum işareti,
     düğme değil). Yeni bir dosya bu kalıbı satır dokunuşu olmadan taşırsa 🔴. Dil sayfası iki satırı da bu bileşenle
     çizer (Türkçe · English).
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


def kalip_var(t: str) -> bool:
    # Button etiketi içinde seçili → checkGreen, değil → Circle() (radyo düğmesi kalıbı)
    for m in re.finditer(r"Button\s*\{", t):
        parca = t[m.start(): m.start() + 900]
        if 'Image("checkGreen")' in parca and "Circle()" in parca and "label:" in parca:
            return True
    return False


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
            yasa["E"].append("`private func sec()` yok (satır ve daire tek eylemden geçmiyor)")
        else:
            if "action()" not in sec or "SFXManager.shared.playEnhanced(.success, haptic: .successPop)" not in sec:
                yasa["E"].append("`sec()` sesi + `action()`ı birlikte taşımıyor")
        if kalem.count("action()") != 1:
            yasa["E"].append(f"`action()` gövdede {kalem.count('action()')} kez (yalnız `sec()` içinde 1 beklenir)")
        if not re.search(r"Button\s*\{\s*sec\(\)\s*\}\s*label:", kalem):
            yasa["E"].append("daire düğmesi `sec()` çağırmıyor")
        bodyg = govde(kalem, "var body: some View")
        if not bodyg:
            yasa["V1"].append("`ChooseLanguageItem.body` yok")
        else:
            hst = govde(bodyg, "HStack(alignment: .top)")
            if not hst:
                yasa["V1"].append("dış `HStack(alignment: .top)` yok")
            else:
                kuyruk = bodyg[bodyg.find(hst) + len(hst):]
                if not re.match(r"\s*\.contentShape\(Rectangle\(\)\)\s*\.onTapGesture\s*\{\s*sec\(\)\s*\}\s*\}\s*$", kuyruk):
                    yasa["S"].append("dış HStack `.contentShape(Rectangle())` + `.onTapGesture { sec() }` ile kapanmıyor "
                                     "(bayrak ve ad ölü)")

    dilg = govde(t, "struct ChooseLanguageView: View")
    if dilg.count("ChooseLanguageItem(") != 2:
        yasa["R"].append(f"dil sayfası {dilg.count('ChooseLanguageItem(')} satırı bileşenle çiziyor (2 beklenir)")

    sayac = 0
    for p in sorted(UYG.rglob("*.swift")):
        try:
            s = kodsuz(p.read_text(encoding="utf-8"))
        except OSError:
            continue
        if not kalip_var(s):
            continue
        sayac += 1
        rel = p.relative_to(UYG).as_posix()
        if rel not in KALIP_ONAYLI and not re.search(r"\.contentShape\(Rectangle\(\)\)\s*\.onTapGesture", s):
            yasa["R"].append(f"{rel}: seçim kalıbı (checkGreen ↔ Circle düğmesi) satır dokunuşu olmadan")
    if sayac == 0:
        yasa["V1"].append("rol taraması kalıbı hiç bulmadı (ChooseLanguageItem en az 1)")

    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x328_dil_satiri:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x328_dil_satiri: E tek eylem `sec()` · S bütün satır dokunulur · R seçim kalıbı {sayac} yerde, "
          f"dil sayfası 2 satır bileşenden")
    return 0


if __name__ == "__main__":
    sys.exit(main())

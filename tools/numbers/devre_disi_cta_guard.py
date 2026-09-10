#!/usr/bin/env python3
"""
DEVRE DIŞI CTA NÖBETİ — sönük buton da OKUNUR, ve bunu tek yer çizer (15.2 · D-10, 2026-09-10)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
D-10 (37-avatar.png): devre dışı devam butonu "içi boş gri bar" — etiket okunmuyordu.
Kök: `CustomButton` `isEnabled`i OKUMUYORDU; 44 çağrı yerinin 22'si devre dışı
görünümü KENDİ icat etmişti, beş lehçe: `.brand.opacity(0.1)` zemin + koyu mürekkep
(+ ayrıca `.opacity(0.5)`) · sistem `.gray` · bütün butona `.opacity(0.6)` ·
`.colorTextDark.opacity(0.2)` · hiçbir fark yok (devre dışıyken etkin görünen 3).
Kanon artık bileşende: devre dışı = zemin `colorSurfaceDark` + etiket
`colorTextDark.opacity(0.6)`; çağrı yeri yalnız `.disabled(...)` der.

═══ YASALAR ═════════════════════════════════════════════════════════════════
  Y1  `CustomButton` gövdesi `@Environment(\\.isEnabled)` okur ve HEM zemini HEM
      etiketi `isEnabled ? … : Color.<token>` şekliyle çizer (jeton değil ŞEKİL).
  Y2  Hiçbir `CustomButton(` çağrısı sönük lehçe taşımaz: `bgColor:`/`textColor:`
      koşulunda `.opacity(` ya da `.gray` dalı YOK; çağrının zincirinde koşullu
      `.opacity(<koşul> ? … : …)` YOK. (Yön rengi gibi anlamlı koşullar —
      brandRed/brandGreen — serbesttir: kural DİM şeklini yakalar.)
  Y3  VAKUM: çağrı yeri < 30 → tarayıcı bozuk.
  Y4  `CustomButton(` içinde sistem `.gray` = 0 (renk kanonu: sistem rengi yok).
Yorumlar sökülerek ölçülür.
"""
import os
import re
import sys

IOS = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
KAYNAK = os.path.join(IOS, "CryptoHighway")
BILESEN = os.path.join(KAYNAK, "Components", "Common", "CustomButton.swift")
DIM = re.compile(r"\?[^\n]*(\.opacity\(|\.gray\b)|(\.opacity\(|\.gray\b)[^\n]*\?")


def yorumsuz(s):
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"//[^\n]*", "", s)


def kapanis(L, i):
    d = 0; basladi = False
    for j in range(i, len(L)):
        for ch in L[j]:
            if ch in "({":
                d += 1; basladi = True
            elif ch in ")}":
                d -= 1
        if basladi and d == 0:
            return j
    return i


def main() -> int:
    ihlal = []
    if not os.path.exists(BILESEN):
        print("🔴 VAKUM: CustomButton.swift yok"); return 1
    b = yorumsuz(open(BILESEN, encoding="utf-8").read())
    if r"@Environment(\.isEnabled)" not in b:
        ihlal.append("Y1 CustomButton `isEnabled` OKUMUYOR — devre dışı hâl çağrı yerine kalır")
    if len(re.findall(r"isEnabled\s*\?\s*\w+\s*:\s*Color\.\w+", b)) < 2:
        ihlal.append("Y1 CustomButton devre dışı ŞEKLİ eksik — zemin ve etiket ikisi de `isEnabled ? x : Color.<token>` olmalı")
    cagri = 0
    for kok, _, fs in os.walk(KAYNAK):
        for f in fs:
            if not f.endswith(".swift") or f == "CustomButton.swift":
                continue
            yol = os.path.join(kok, f)
            L = yorumsuz(open(yol, encoding="utf-8", errors="replace").read()).split("\n")
            rel = os.path.relpath(yol, KAYNAK)
            for i, l in enumerate(L):
                if "CustomButton(" not in l:
                    continue
                cagri += 1
                k = kapanis(L, i)
                for j in range(i, k + 1):
                    x = L[j]
                    if ("bgColor:" in x or "textColor:" in x) and DIM.search(x):
                        ihlal.append("Y2 `%s:%d` sönük lehçe: %s" % (rel, j + 1, x.strip()[:80]))
                    if ("bgColor:" in x or "textColor:" in x) and ".gray" in x:
                        ihlal.append("Y4 `%s:%d` sistem `.gray`: %s" % (rel, j + 1, x.strip()[:80]))
                j = k + 1
                while j < len(L) and L[j].strip().startswith("."):
                    if re.search(r"\.opacity\([^\n]*\?[^\n]*:", L[j]):
                        ihlal.append("Y2 `%s:%d` zincirde koşullu opaklık: %s" % (rel, j + 1, L[j].strip()[:80]))
                    j += 1
    if cagri < 30:
        ihlal.append("Y3 VAKUM: yalnız %d CustomButton çağrısı (≥30 beklenir)" % cagri)
    if ihlal:
        print("🔴 DEVRE DIŞI CTA: %d ihlal" % len(ihlal))
        for s in ihlal[:25]:
            print("   ✕ %s" % s)
        return 1
    print("✅ DEVRE DIŞI CTA — kanon bileşende (isEnabled · zemin+etiket) · %d çağrı yeri lehçesiz · sistem gri 0" % cagri)
    return 0


sys.exit(main())

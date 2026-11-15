#!/usr/bin/env python3
"""X300 KABUK + TRAIN ONARIMLARI (2026-11-15, TF 2017 son doğrulamanın kusurları) · mutasyon: x300_kabuk_train_mutasyon.py

Kaynak: `TF-2017-kanit/son-dogrulama-9497a97e/RAPOR.md` + brif `BRIF-ONARIM-TUR2-2017-2026-11-15.md` › «Ajan A».
Her kalem kendi harfiyle:

  Z  ZİL İLE ÇEKMECE AYNI SAYI (X300 · B62 yeniden açıldı) — okunmamış bildirim sayısını taşıyan HER rozet tek
     biçimleyiciden (`RozetSayisi.metin`) TEK tavanla (`RozetSayisi.bildirimTavani` = 9) yazar: üst çubuk zili
     (`SKUstBar.zilRozeti`), çekmecenin Pro › BİLDİRİMLER işareti (`PulseMark`, köprü `unreadNotices`), Classic
     avatar rozeti (`Avatar.badgeView`) ve profil satırı (`ProfileItem.badgeCount`). Kök 1: X261 zile 99, işarete 9
     tavanı verdi → 59 okunmamışta zil «59», çekmece «9+». Kök 2: sayı açılışta okunmuyordu (`SKUstBarKoprusu`
     açılış tazelemesi $ · gold · seri · H2O okuyor, zili okumuyordu) → taze açılışta rozet yok (`tr/59b` 21:39,
     `tr/34` 21:28). Kök 3: «tümünü oku» / «tümünü sil» sıfırı köprüye gitmiyordu → iki rozet ayrışıyordu; köprü artık
     `unreadNotificationCount.didSet`te, kodda başka `setUnreadNotices(` çağrısı yok. Aynı rol: hiçbir yerde
     `PulseMark(count: min(` (59'a «9» der) yok.
  L  LİSANS ETİKETİ BÖLÜNMEZ (X301 · B35 kalanı, `tr/39`) — lisans sayfasında sürüm / lisans / tür etiketleri
     (`.s`, `.t`) `white-space:nowrap`: WebKit «Apache-2.0»yı tirede kırıyordu («Apache-» / «2.0 SPM»). Etiket bütün
     olarak alt satıra iner; uzun ad (`.ad`) kelime sınırından kırılır (`word-break:break-word` aynen). Üreteç
     (`tools/lisans/uret.py`) ve gemideki `lisanslar.html` aynı kuralı taşır; her satırın (`<summary>`) etiketleri
     yalnız bu üç sınıftan (sınıfsız etiket yok — bütün satırlar aynı kural).
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, çıpalar bulunur; değilse ⚪ (çıkış 2).

Kök: `SK_X300_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X300_KOK") or Path(__file__).resolve().parents[2])
CH = KOK / "CryptoHighway"
PULSE = "CryptoHighway/NewComponents/Common/PulseMark.swift"
UST = "CryptoHighway/SK/Kabuk/SKUstBar.swift"
UVM = "CryptoHighway/ViewModel/UserViewModel.swift"
AVA = "CryptoHighway/Components/Common/Avatar.swift"
PIT = "CryptoHighway/Components/Profile/ProfileItem.swift"
CIC = "CryptoHighway/SK/Kabuk/SKCekmeceIcerigi.swift"
URET = "tools/lisans/uret.py"
HTML = "CryptoHighway/Resources/Lisanslar/lisanslar.html"

YASALAR = ["Z", "L", "V1"]
TAVAN = "tavan: RozetSayisi.bildirimTavani"


def oku(yasa: dict, yol: str) -> str:
    p = KOK / yol
    try:
        return p.read_text(encoding="utf-8")
    except OSError:
        yasa["V1"].append(f"{yol} okunamadı")
        return ""


def govde(t: str, imza: str) -> str | None:
    i = t.find(imza)
    if i < 0:
        return None
    j = t.find("{", i + len(imza) - 1)
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[j:k + 1]
    return None


def zil(yasa: dict) -> None:
    z = yasa["Z"]
    pm = oku(yasa, PULSE)
    if pm:
        if not re.search(r"static let bildirimTavani = 9\b", pm):
            z.append("`RozetSayisi.bildirimTavani` 9 değil (B62: 9'dan büyükse «9+»)")
        if f"Text(verbatim: RozetSayisi.metin(count, {TAVAN}))" not in pm:
            z.append("PulseMark (çekmece işareti) sayıyı `bildirimTavani` ile yazmıyor")
    ub = oku(yasa, UST)
    if ub:
        rz = govde(ub, "private var zilRozeti: some View {")
        if rz is None:
            yasa["V1"].append("SKUstBar.zilRozeti bulunamadı")
        elif f"Text(verbatim: RozetSayisi.metin(depo.ozet.okunmamis, {TAVAN}))" not in rz:
            z.append("zil sayısı çekmeceyle aynı tavanla (`bildirimTavani`) yazılmıyor — 59'da «59» ile «9+» ayrışır")
        ac = govde(ub, "if SKUstBarDeposu.ortak.acilistaTazelenir() {")
        if ac is None:
            yasa["V1"].append("SKUstBarKoprusu açılış tazelemesi bulunamadı")
        elif "userVM.getUnreadNotificationCount()" not in ac:
            z.append("açılış tazelemesi okunmamış sayısını okumuyor — taze açılışta zil rozetsiz (`tr/59b`)")
    uv = oku(yasa, UVM)
    if uv:
        if not re.search(r"@Published var unreadNotificationCount: Int = 0 \{\s*didSet \{ PulseLedger\.shared\."
                         r"setUnreadNotices\(unreadNotificationCount\) \}", uv):
            z.append("köprü `unreadNotificationCount.didSet`te değil — sıfırlama çekmeceye gitmez")
    toplam = 0
    for p in sorted(CH.rglob("*.swift")):
        t = p.read_text(encoding="utf-8", errors="ignore")
        toplam += t.count("setUnreadNotices(")
        for n, s in enumerate(t.splitlines(), 1):
            if re.search(r"PulseMark\(count:\s*min\(", s):
                z.append(f"{p.relative_to(KOK)}:{n} PulseMark'a kırpılmış sayı (59'a «9» der)")
            if re.search(r'Text\("\\\((userVM\.)?unreadNotificationCount\)"\)|Text\("\\\(badgeCount\)"\)', s):
                z.append(f"{p.relative_to(KOK)}:{n} bildirim rozeti tavansız ham sayı (aynı rol)")
    if toplam != 2:   # tanım (PulseLedger) + didSet
        z.append(f"`setUnreadNotices(` {toplam} yerde (beklenen 2: tanım + didSet) — köprü tek yerden değil")
    for yol, cagri in ((AVA, "RozetSayisi.metin(userVM.unreadNotificationCount, " + TAVAN + ")"),
                       (PIT, "RozetSayisi.metin(badgeCount, " + TAVAN + ")")):
        t = oku(yasa, yol)
        if t and cagri not in t:
            z.append(f"{yol}: bildirim rozeti `bildirimTavani` ile yazılmıyor (aynı rol)")
    ci = oku(yasa, CIC)
    if ci and "case .yol(.notifications):  return .anahtar(.unreadNotices)" not in ci:
        z.append("çekmecenin BİLDİRİMLER satırı okunmamış köprüsünü okumuyor")


def lisans(yasa: dict) -> None:
    l = yasa["L"]
    kural = ".s,.t{color:var(--soluk);margin-left:6px;font-size:12px;white-space:nowrap}"
    for yol in (URET, HTML):
        t = oku(yasa, yol)
        if t and kural not in t:
            l.append(f"{yol}: `.s,.t` etiketleri bölünebilir (`white-space:nowrap` yok) — «Apache-» / «2.0» kırılır")
    t = oku(yasa, HTML)
    if t:
        if ".ad{font-weight:600;word-break:break-word}" not in t:
            l.append("uzun ad kelime sınırından kırılmıyor (`.ad` `word-break:break-word`)")
        ozet = re.findall(r"<summary>(.*?)</summary>", t)
        if not ozet:
            yasa["V1"].append("lisanslar.html'de satır (<summary>) yok")
        yabanci = sorted({c for s in ozet for c in re.findall(r'<span(?: class="([^"]*)")?>', s)} - {"ad", "s", "t"})
        if yabanci:
            l.append(f"lisans satırında bu kuralın dışında etiket: {yabanci}")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    zil(yasa)
    lisans(yasa)

    print("X300 KABUK + TRAIN ONARIMLARI")
    for k in YASALAR:
        print(f"  {'✅' if not yasa[k] else ('⚪' if k == 'V1' else '🔴')} {k}")
        for b in yasa[k]:
            print(f"      · {b}")
    if yasa["V1"]:
        print("⚪ ÖLÇÜLEMEDİ — yeşil sayılmaz")
        return 2
    if any(yasa[k] for k in YASALAR):
        print("🔴 KIRMIZI")
        return 1
    print("✅ yeşil · zil ile çekmece aynı sayı, 9'dan büyükse «9+»; sayı açılışta okunur, köprü tek yerden · lisans etiketi bölünmez")
    return 0


if __name__ == "__main__":
    sys.exit(main())

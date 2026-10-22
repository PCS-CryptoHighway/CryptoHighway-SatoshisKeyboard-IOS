#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""UYANIŞ SONUÇ KARTI · "KAZANDI ∧ ALAN YOK" ROLÜ — onay 29 E-1 (iOS Blok 302, 2026-10-15).

Kazanan oyuncunun sonucu sunucudan alan (field = öteki oyuncuların strike'ları)
olmadan geldiğinde iOS kaybeden satırını basıyordu: «Sanal para — gerçek para
hareket etmedi.» (`uyanis.sonuc.sanal`). Web aynı dalda onaylı
`strike:result.noField` der (`StrikeStage.tsx` `standing()`: kazanmadıysa
`flat ? flat : lost`; kazandı ∧ alan yok → `noField`, rengi `text-amber-dim`).
KARAR 57 (bir rol tek söz) + 52 (canlı dil, gerçek durum).

Web'in ikinci alan-yok dalı `result.ranking` («Ranking you against…») yalnız
web'in kalabalık sayacı sunucudan geliyorsa çizilir (`crowd.ts` `crowdCount`).
iOS'ta alan sonuçla AYNI cevapta gelir (Server `strike.service.ts`: SETTLED ise
`field` dolu); alan yoksa sonradan gelmez → "sıralanıyorsun" sözü tutulmayan
bir vaat olurdu. iOS bu yüzden web'in üründeki dalını (noField) çizer.

Yasalar:
  S1 KARAR AĞACI — `satir(won:duz:)` içinde `guard let f = sonuc.field else`
     dalı `uyanis.sonuc.alan.yok`u pencere saatiyle
     (`SKStrikeSaatBicimi.pencereSaat`) basar; kaybeden sözü (`sanal`) bu
     dalda YOK.
  S2 ÖTEKİ DALLAR DEĞİŞMEZ — yüzdelik (`f.windowHours`) · ilk sensin
     (`alan.bos`, `f.windowHours`) · kaybetti/düz (`duz ? duz : sanal`)
     aynen; `sanal` yalnız kaybeden dalında.
  S3 METİN — EN/TR tablo ve `enYedek` web onaylı metniyle bayt bayt
     (`{{h}}` ↔ `%@`).
  S4 PENCERE — `SKStrikeSaatBicimi.pencereSaat` = Server `ALAN_PENCERE_MS`
     / 3 600 000 (web `STRIKE_WINDOW_HOURS` aynı aynadır).
  S5 RENK — alan-yok satırı soluk (`rdlSoluk` = prototip amber-dim; web
     `text-amber-dim`); kazanan satırı `rdlMetin`, kaybeden `rdlVurgu` aynen.
  S6 VAKUM — dosyalar okunur, tablolar boş değil.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

UYG = KOK / "CryptoHighway"
LOC = UYG / "Localization"
UY_EN = LOC / "en.lproj" / "SKUyanis.strings"
UY_TR = LOC / "tr.lproj" / "SKUyanis.strings"
METIN = UYG / "SK" / "Uyanis" / "SKUyanisMetin.swift"
STRIKE = UYG / "SK" / "Uyanis" / "SKUyanisStrikeSahnesi.swift"

ANAHTAR = "uyanis.sonuc.alan.yok"
# Web `CryptoHighwayApp` (w-beat-247 6ab3b7c) `src/i18n/{en,tr}/strike.json` › `result.noField`
# — TR onay 29 W33 ONAY (bayt bayt). `{{h}}` iOS'ta `%@` (SKStrikeSaatBicimi.metin).
WEB_EN = "No ranking for the last {{h}} h yet: other strikers come from the game server."
WEB_TR = "Son {{h}} saatin sıralaması henüz yok: diğer oyuncuların strike'ları oyun sunucusundan gelir."
BEK_EN = WEB_EN.replace("{{h}}", "%@")
BEK_TR = WEB_TR.replace("{{h}}", "%@")

SATIR = re.compile(r'^\s*"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)


def tablo(p: Path) -> dict[str, str]:
    return dict(SATIR.findall(p.read_text(encoding="utf-8"))) if p.is_file() else {}


def yorumsuz(kod: str) -> str:
    kod = re.sub(r"/\*.*?\*/", "", kod, flags=re.S)
    return "\n".join(re.sub(r"//.*$", "", s) for s in kod.splitlines())


def govde(kod: str, imza: str) -> str | None:
    m = re.search(imza, kod)
    if not m:
        return None
    bas = kod.find("{", m.end())
    if bas == -1:
        return None
    d = 0
    for j in range(bas, len(kod)):
        if kod[j] == "{":
            d += 1
        elif kod[j] == "}":
            d -= 1
            if d == 0:
                return kod[bas:j + 1]
    return None


def sunucu_penceresi() -> float | None:
    kural = ortak_kok("ev") / "src" / "features" / "sk-onboarding" / "strike.rules.ts"
    if not kural.is_file():
        return None
    m = re.search(r"export\s+const\s+ALAN_PENCERE_MS\s*=\s*([0-9_\s*]+?)\s*;?\s*$", kural.read_text(encoding="utf-8"), re.M)
    if not m:
        return None
    carpim = 1
    for parca in m.group(1).replace("_", "").split("*"):
        parca = parca.strip()
        if not parca.isdigit():
            return None
        carpim *= int(parca)
    return carpim / 3_600_000


def main() -> int:
    ihlal: list[str] = []
    eksik = [str(p.relative_to(KOK)) for p in (UY_EN, UY_TR, METIN, STRIKE) if not p.is_file()]
    if eksik:
        print(f"🔴 UYANIŞ SONUÇ ALAN — S6 VAKUM: dosya yok {eksik}")
        return 1
    en, tr = tablo(UY_EN), tablo(UY_TR)
    if min(len(en), len(tr)) < 20:
        print("🔴 UYANIŞ SONUÇ ALAN — S6 VAKUM: SKUyanis tablosu boş ya da okunamadı")
        return 1
    metin = METIN.read_text(encoding="utf-8")
    strike = yorumsuz(STRIKE.read_text(encoding="utf-8"))
    satir = govde(strike, r"func\s+satir\s*\(\s*won\s*:")
    if not satir:
        print("🔴 UYANIŞ SONUÇ ALAN — S6 VAKUM: `satir(won:duz:)` bulunamadı")
        return 1

    # S1 — kazandı ∧ alan yok dalı
    m = re.search(r"guard\s+let\s+f\s*=\s*sonuc\.field\s+else\s*\{", satir)
    dal = govde(satir[m.start():], r"else") if m else None
    if not dal:
        ihlal.append("S1 `guard let f = sonuc.field else { … }` dalı yok — alan-yok dalı okunamıyor")
    else:
        if f'"{ANAHTAR}"' not in dal:
            ihlal.append(f"S1 kazandı ∧ alan yok dalı `{ANAHTAR}` basmıyor (web `strike:result.noField`)")
        if '"uyanis.sonuc.sanal"' in dal:
            ihlal.append("S1 kazandı ∧ alan yok dalı kaybeden sözünü (`uyanis.sonuc.sanal`) basıyor — onay 29 E-1")
        if "SKStrikeSaatBicimi.pencereSaat" not in dal:
            ihlal.append("S1 alan-yok satırı pencere saatini `SKStrikeSaatBicimi.pencereSaat`ten almıyor")

    # S2 — öteki dallar aynen
    if not re.search(r'"uyanis\.sonuc\.yuzdelik"\).*?f\.windowHours', satir, re.S):
        ihlal.append("S2 yüzdelik dalı (`uyanis.sonuc.yuzdelik`, `f.windowHours`) değişmiş")
    if not re.search(r'"uyanis\.sonuc\.alan\.bos"\)\s*,\s*SKStrikeSaatBicimi\.metin\(f\.windowHours', satir):
        ihlal.append("S2 ilk-sensin dalı (`uyanis.sonuc.alan.bos`, `f.windowHours`) değişmiş")
    if 'SKUyanisMetin.t(duz ? "uyanis.sonuc.duz" : "uyanis.sonuc.sanal")' not in satir:
        ihlal.append("S2 kaybetti/düz dalı `duz ? duz : sanal` değil")
    if satir.count('"uyanis.sonuc.sanal"') != 1:
        ihlal.append(f"S2 `uyanis.sonuc.sanal` satır içinde {satir.count(chr(34) + 'uyanis.sonuc.sanal' + chr(34))} kez — yalnız kaybeden dalında olmalı")

    # S3 — metin bayt bayt
    if en.get(ANAHTAR) != BEK_EN:
        ihlal.append(f"S3 EN `{ANAHTAR}` «{en.get(ANAHTAR)}» ≠ web «{BEK_EN}»")
    if tr.get(ANAHTAR) != BEK_TR:
        ihlal.append(f"S3 TR `{ANAHTAR}` «{tr.get(ANAHTAR)}» ≠ web onaylı «{BEK_TR}»")
    if f'"{ANAHTAR}": "{BEK_EN}",' not in metin:
        ihlal.append(f"S3 `SKUyanisMetin.enYedek` `{ANAHTAR}` web EN'iyle bayt bayt değil")

    # S4 — pencere aynası
    bicim = govde(strike, r"enum\s+SKStrikeSaatBicimi\b") or ""
    pm = re.search(r"static\s+let\s+pencereSaat\s*:\s*Double\s*=\s*([0-9.]+)", bicim)
    sunucu = sunucu_penceresi()
    if not pm:
        ihlal.append("S4 `SKStrikeSaatBicimi.pencereSaat` yok — alan yokken saat nereden?")
    elif sunucu is None:
        ihlal.append("S4 Server `strike.rules.ts` › `ALAN_PENCERE_MS` okunamadı — ölçülemedi, temiz DEĞİL")
    elif float(pm.group(1)) != sunucu:
        ihlal.append(f"S4 `pencereSaat` {pm.group(1)} ≠ Server `ALAN_PENCERE_MS` {sunucu:g} saat")

    # S5 — renk
    if not re.search(r"let\s+alanYok\s*=\s*won\s*&&\s*sonuc\.field\s*==\s*nil", strike):
        ihlal.append("S5 sonuç kartında `alanYok = won && sonuc.field == nil` yok")
    if not re.search(r"Text\(verbatim:\s*satir\(won:\s*won,\s*duz:\s*duz\)\)[^}]*?"
                     r"\.foregroundStyle\(alanYok\s*\?\s*Color\.rdlSoluk\s*:\s*\(won\s*\?\s*Color\.rdlMetin\s*:\s*Color\.rdlVurgu\)\)",
                     strike, re.S):
        ihlal.append("S5 sonuç satırı rengi `alanYok ? rdlSoluk : (won ? rdlMetin : rdlVurgu)` değil (web `text-amber-dim`)")

    if ihlal:
        print(f"🔴 UYANIŞ SONUÇ ALAN — {len(ihlal)} ihlal (onay 29 E-1 · KARAR 57/52)")
        for s in ihlal:
            print("   · " + s)
        return 1
    print(f"✅ UYANIŞ SONUÇ ALAN — kazandı ∧ alan yok → `{ANAHTAR}` (web noField, bayt bayt EN+TR) · "
          f"pencere {sunucu:g} sa Server'dan · öteki dallar aynen · soluk renk")
    return 0


if __name__ == "__main__":
    sys.exit(main())

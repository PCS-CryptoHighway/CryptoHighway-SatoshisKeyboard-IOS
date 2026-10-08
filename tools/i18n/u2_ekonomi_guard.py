#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""U2 EKONOMİ NÖBETİ — Ultimate Gold bonusu + rozet pasifi (iOS, 2026-10-08).

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
DERSLER KARAR 66 (Ultimate bonusu sanal $ yerine Gold), 67 (rozet pasifi
yalnız sahip olunan eşyadan, o eşyanın kendi seviyesinde; sahipsiz pasif uyur)
ve 68 (günde en çok 1.000 Gold). Server dilimi `sk-u1u5-ekonomi`; iOS'un
oyuncuya söylediği her şey bu nöbetle Server'a bağlanır.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  T1 · TAVAN SAYISI — EN/TR `lfa.gold.bonusLine` Server
       `ULTIMATE_GOLD_GUNLUK_TAVAN` sabitini yazar (EN "1,000" · TR "1.000").
  M1 · METİN — dilimin anahtarları iki tabloda; TR ≠ EN (TR "Lv" değil "Seviye");
       tavan cümlesi karar notundaki cümle; uyku tostu Server şablonu
       `lfa_badge_passive_dormant` ile aynı cümle ({{item}} ↔ %@).
  E1 · ESKİ ETİKET YOK — yorumsuz Swift'te "Virtual $ Multiplier" yok.
  S1 · SONUÇ — `lfa:state_update` `goldEarned` + `goldBonusTavan` çözülür;
       `LFAStore` ikisini `lastP1xEarned`ten ÖNCE yazar; sonuç bandı Gold
       satırını `LFAGoldBonusu.kazanc`tan, tavanı `lfa.gold.capFull`dan basar.
  P1 · PASİF — `BadgeSlot` `passiveLevel`/`passiveState` taşır; seçici ham
       kodu basmaz (`pasifEsyaAdi`); panel durum satırını basar; Activity
       `passives` SÖZLÜĞÜNÜ çözer (dizi beklemek çözümü düşürüyordu).
  H1 · HATA — `PASSIVE_NOT_OWNED` → `errors.backend.passiveNotOwned`; Server
       aynı kodu atar.
  U1 · UYKU TOSTU BİR KEZ — aynı (slot, eşya) uykusu için işaret okunmadan
       tost atılmaz.
  K1 · KAPSAM — abonelik ekranı `subs.ultimate.scope` cümlesini basar;
       Activity kilitli rozet canlı kuralı (`lfa.passive.badgeRule`) söyler,
       eski "UNLOCKS: ULTIMATE MASTER BADGE" sözünü değil.
VAKUM / ÖLÇÜLEMEDİ: dosya, sabit ya da şablon bulunamazsa YEŞİL DEMEZ (2).
Sunucu kökü tek kapıdan (`tools/ortak/sunucu_kok.py`; paralel dalda
`SK_SUNUCU_WORKTREE=Server-u1u5`).
Mutasyon: `python3 tools/i18n/u2_ekonomi_mutasyon.py`.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
LOC = UYG / "Localization"
SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)

ANAHTARLAR = {  # anahtar → TR=EN serbest mi
    "lfa.gold.earned": False, "lfa.gold.capFull": False, "lfa.gold.bonusLine": False,
    "stat.ULTIMATE_MASTER": False, "stat.ATACK_MASTER": False,
    "lfa.passive.state.active": False, "lfa.passive.state.asleep": False,
    "lfa.passive.level": False, "lfa.passive.asleep.line": False,
    "lfa.passive.asleep.toastTitle": False, "lfa.passive.asleep.toastBody": False,
    "errors.backend.passiveNotOwned": False, "lfa.passive.picker.title": False,
    "lfa.passive.picker.rule": False, "lfa.passive.failed": False, "subs.ultimate.scope": False,
    "lfa.passive.badgeRule": False, "lfa.passive.picker.empty": False,
}
TAVAN_CUMLESI = {"en": "Today's Gold bonus is full.", "tr": "Bugünün Gold bonusu doldu."}


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def tablo(dil: str) -> dict[str, str]:
    p = LOC / f"{dil}.lproj/Localizable.strings"
    return dict(SATIR.findall(p.read_text(encoding="utf-8"))) if p.is_file() else {}


def oku(goreli: str) -> str:
    p = UYG / goreli
    return yorumsuz(p.read_text(encoding="utf-8")) if p.is_file() else ""


def olculemedi(m: str) -> int:
    print(f"⚠ U2 EKONOMİ ÖLÇÜLEMEDİ: {m} — temiz DEĞİL")
    return 2


def main() -> int:
    try:
        srv = ortak_kok("kok")
    except SystemExit:
        return olculemedi("sunucu kökü çözülemedi")
    lfa_ts = srv / "src/features/lfa/lfa.service.ts"
    sablon_ts = srv / "src/seed/notification-templates.data.ts"
    rozet_ts = srv / "src/features/v3-badge/badge.service.ts"
    for p in (lfa_ts, sablon_ts, rozet_ts):
        if not p.is_file():
            return olculemedi(f"sunucu dosyası yok: {p}")
    m = re.search(r"ULTIMATE_GOLD_GUNLUK_TAVAN\s*=\s*([\d_]+)", lfa_ts.read_text(encoding="utf-8"))
    if not m:
        return olculemedi("Server ULTIMATE_GOLD_GUNLUK_TAVAN yok (U1+U5 dalı mı? SK_SUNUCU_WORKTREE=Server-u1u5)")
    tavan = int(m.group(1).replace("_", ""))
    sab = sablon_ts.read_text(encoding="utf-8")
    i = sab.find("'lfa_badge_passive_dormant'")
    if i < 0:
        return olculemedi("Server şablonu lfa_badge_passive_dormant yok")
    blok = sab[i:i + 900]
    sablon = {}
    for loc, dil in (("en-US", "en"), ("tr-TR", "tr")):
        b = re.search(r"locale: '" + loc + r"'.*?body: '((?:[^'\\]|\\.)*)'", blok, re.S)
        if not b:
            return olculemedi(f"şablon gövdesi yok: {loc}")
        sablon[dil] = b.group(1).replace("\\'", "'").replace("{{item}}", "%@")

    en, tr = tablo("en"), tablo("tr")
    if not en or not tr:
        return olculemedi("Localizable tablosu yok")
    hatalar: list[str] = []

    # T1
    beklenen = {"en": f"{tavan:,}", "tr": f"{tavan:,}".replace(",", ".")}
    for dil, t in (("en", en), ("tr", tr)):
        if beklenen[dil] not in t.get("lfa.gold.bonusLine", ""):
            hatalar.append(f"T1 {dil} lfa.gold.bonusLine Server tavanını ({beklenen[dil]}) yazmıyor")

    # M1
    for k, serbest in ANAHTARLAR.items():
        if k not in en or k not in tr:
            hatalar.append(f"M1 anahtar eksik: {k}")
        elif not serbest and en[k] == tr[k]:
            hatalar.append(f"M1 TR değeri EN kopyası: {k}")
    for dil, t in (("en", en), ("tr", tr)):
        if t.get("lfa.gold.capFull") != TAVAN_CUMLESI[dil]:
            hatalar.append(f"M1 {dil} tavan cümlesi karar notundan ayrıştı")
        if t.get("lfa.passive.asleep.toastBody") != sablon[dil]:
            hatalar.append(f"M1 {dil} uyku tostu Server şablonundan ayrıştı")

    # E1
    for p in UYG.rglob("*.swift"):
        if "Virtual $ Multiplier" in yorumsuz(p.read_text(encoding="utf-8")):
            hatalar.append(f"E1 eski etiket: {p.relative_to(KOK)}")

    # S1
    rt = oku("Service/RealTime/RealTimeService.swift")
    for alan in ("let goldEarned: String?", "let goldBonusTavan: Bool?",
                 'goldEarned: p.goldEarned ?? "0"', "goldBonusTavan: p.goldBonusTavan ?? false"):
        if alan not in rt:
            hatalar.append(f"S1 lfa:state_update çözümü eksik: {alan}")
    st = oku("Model/LFAStore.swift")
    a, b = st.find("self.lastGoldEarned = state.goldEarned"), st.find("self.lastP1xEarned = state.p1xEarned")
    if a < 0 or b < 0 or a > b:
        hatalar.append("S1 LFAStore Gold bonusunu lastP1xEarned'ten önce yazmıyor")
    bant = oku("Components/LFAGame/DropMultiplierLockedOverlayHost.swift")
    for parca in ("LFAGoldBonusu.kazanc(lfaStore.lastGoldEarned)", 'AppLocale.t("lfa.gold.capFull")',
                  "goldTavanDoldu: lfaStore.lastGoldBonusTavan"):
        if parca not in bant:
            hatalar.append(f"S1 sonuç bandı eksik: {parca}")

    # P1
    slot = oku("Model/BadgeSlot.swift")
    for parca in ("let passiveLevel: Int?", "let passiveState: String?"):
        if parca not in slot:
            hatalar.append(f"P1 BadgeSlot eksik: {parca}")
    oyun = oku("View/Main/Game/LFAGame.swift")
    if re.search(r"Button\(passive\)", oyun):
        hatalar.append("P1 seçici ham kodu basıyor (Button(passive))")
    for parca in ("Button(lfaVM.pasifEsyaAdi(passive))", "Self.pasifDurumSatiri(slot)",
                  'AppLocale.t("lfa.passive.picker.rule")', "LFAGoldBonusu.satir(yuzde:"):
        if parca not in oyun:
            hatalar.append(f"P1 LFAGame eksik: {parca}")
    rozet = oku("Model/LFABadge.swift")
    if "[String: Double].self, forKey: .passives" not in rozet:
        hatalar.append("P1 Activity rozeti passives sözlüğünü çözmüyor")
    if '"lfa.gold.bonusLine"' not in rozet:
        hatalar.append("P1 Gold bonusu satırı tek kapıdan değil")

    # H1
    em = oku("Utils/ErrorMapper.swift")
    if not re.search(r'"PASSIVE_NOT_OWNED":\s*\(\s*code:\s*\.passiveNotOwned,\s*key:\s*"errors\.backend\.passiveNotOwned"', em):
        hatalar.append("H1 PASSIVE_NOT_OWNED eşlemesi yok")
    if "'PASSIVE_NOT_OWNED'" not in rozet_ts.read_text(encoding="utf-8"):
        hatalar.append("H1 Server PASSIVE_NOT_OWNED atmıyor (sözleşme kaydı)")

    # U1
    vm = oku("ViewModel/LFAViewModel.swift")
    if "guard defaults.string(forKey: anahtar) != kod else { return }" not in vm:
        hatalar.append("U1 uyku tostu işaretsiz (her okumada yeniden atılır)")

    # K1
    if 'AppLocale.t("subs.ultimate.scope")' not in oku("View/Main/Purchase/PurchaseScreen.swift"):
        hatalar.append("K1 abonelik ekranı kapsam cümlesini basmıyor")
    rozet_ekrani = oku("NewComponents/Activity/LFABadgeSection.swift")
    if 'AppLocale.t("activity.badge.unlocks")' in rozet_ekrani or 'AppLocale.t("lfa.passive.badgeRule")' not in rozet_ekrani:
        hatalar.append("K1 Activity kilitli rozet eski Ultimate sözünü basıyor")

    if hatalar:
        print("🔴 U2 EKONOMİ — %d ihlal:" % len(hatalar))
        for h in hatalar:
            print("   · " + h)
        return 1
    print(f"✅ U2 EKONOMİ — tavan {tavan} · {len(ANAHTARLAR)} anahtar · sonuç · pasif · hata · tost · kapsam")
    return 0


if __name__ == "__main__":
    sys.exit(main())

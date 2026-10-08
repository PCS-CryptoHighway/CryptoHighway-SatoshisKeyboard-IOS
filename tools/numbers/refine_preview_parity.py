#!/usr/bin/env python3
"""
FORGE ÖNİZLEME PARİTESİ — istemci fallback'i sunucuyu birebir söyler
(2026-08-21, envanter [141])

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`RefinementViewModel.generateLocalPreview` başlığında "matches backend"
yazıyordu ve DÖRT NOKTADA sapıyordu. Üçü oyuncuya YANLIŞ MALİYET gösteriyordu:

  (a) `distFromParagon` +1 fazla. Sunucu `calcBaseChance`:
        dist = level - STANDARD_MAX ; dist <= 0 → 99
      İstemci `- standardMax + 1` diyordu → level 11'de istemci 98,9252
      gösterirken sunucu 99,0 uyguluyordu (her seviyede 0,0748 sabit sapma).
  (b) `copyScrollAllowed` — sunucu `isStandard && !isTransitionToParagon`
      (`currentLevel === 9`). İstemci yalnız `< standardMax` diyordu →
      **+9→+10 geçişinde ekran "Copy Scroll kullanabilirsin" diyor, sunucu
      REDDEDİYOR.**
  (c) `requiresSacrifice` — sunucu KOŞULSUZ `true`; istemci `>= standardMax`.
  (d) `refineFireRequired` — sunucu KOŞULSUZ `currentLevel`; istemci Ancient
      altında `0`.

⚠ Gövde bir FALLBACK: yalnız `/refinement/preview` isteği DÜŞERSE çalışır.
"Nadiren görünür" bir yalan yine yalandır — oyuncu o sayılara bakarak karar
veriyor.

═══ NEDEN SEMBOL DENETİMİ, SAYISAL SİMÜLASYON DEĞİL ════════════════════════
Formülü burada üçüncü kez yazmak, ayrışabilecek ÜÇÜNCÜ bir gerçek üretirdi.
Bu nöbet iki KAYNAĞI okur ve kritik ifadelerin/sabitlerin eşitliğini
denetler ([[feedback-satir-referansi-curur]]: çapa SEMBOL, satır değil).

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS_KOK = Path(__file__).resolve().parents[2]
VM = IOS_KOK / "CryptoHighway" / "ViewModel" / "RefinementViewModel.swift"
TIER = IOS_KOK / "CryptoHighway" / "Model" / "ItemTier.swift"

SUNUCU_ADAYLARI = [
    *ortak_adaylar("kardes", "kok"),
]
SERVIS_REL = Path("src/features/refinement/refinement.service.ts")


def kodu_ayikla(src: str, blok_yorumu: str = r"/\*[\s\S]*?\*/") -> str:
    src = re.sub(blok_yorumu, "", src)
    cikti = []
    for satir in src.split("\n"):
        i = satir.find("//")
        if i < 0:
            cikti.append(satir)
            continue
        once = satir[:i]
        cikti.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(cikti)


def main() -> int:
    for y in (VM, TIER):
        if not y.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: {y.name} yok — 'bakamadım' ile 'temiz' aynı değildir.")
            return 1
    sunucu = next((a for a in SUNUCU_ADAYLARI if (a / SERVIS_REL).exists()), None)
    if sunucu is None:
        print("🔴 ÖLÇÜLEMEDİ: sunucu deposu bulunamadı — parite denetlenemez.")
        for a in SUNUCU_ADAYLARI:
            print(f"     {a / SERVIS_REL}")
        return 1

    vm = kodu_ayikla(VM.read_text(encoding="utf-8"))
    tier = kodu_ayikla(TIER.read_text(encoding="utf-8"))
    srv = kodu_ayikla((sunucu / SERVIS_REL).read_text(encoding="utf-8"))

    # ── 🔴 VAKUM: gövdeler gerçekten okundu mu?
    bas = vm.find("private func generateLocalPreview")
    if bas < 0:
        print("🔴 VAKUM: `generateLocalPreview` bulunamadı — dosya beklenenden farklı.")
        return 1
    govde = vm[bas:bas + 3000]
    if "baseChance" not in govde or len(govde) < 500:
        print("🔴 VAKUM: önizleme gövdesi kesilmiş ya da boş — denetim anlamsız.")
        return 1
    if "calcBaseChance" not in srv:
        print("🔴 VAKUM: sunucuda `calcBaseChance` yok — parite kaynağı kayıp.")
        return 1

    ihlaller: list[str] = []

    # ── 1. SABİT PARİTESİ (iki gerçek ayrışamaz)
    for ios_ad, srv_ad in (("standardMax", "STANDARD_MAX"), ("paragonMax", "PARAGON_MAX"),
                           ("ancientMax", "ANCIENT_MAX")):
        mi = re.search(rf"static let {ios_ad}\s*=\s*(\d+)", tier)
        ms = re.search(rf"const {srv_ad}\s*=\s*(\d+)", srv)
        if not mi or not ms:
            ihlaller.append(f"SABİT OKUNAMADI: {ios_ad} / {srv_ad} — parite doğrulanamaz.")
            continue
        if mi.group(1) != ms.group(1):
            ihlaller.append(
                f"SABİT AYRIŞMASI: iOS `{ios_ad}` = {mi.group(1)} ↔ sunucu `{srv_ad}` = {ms.group(1)}"
            )

    # ── 2. baseChance: +1 KAYMASI GERİ GELMEZ
    if re.search(r"currentLevel\s*-\s*TierConstants\.standardMax\s*\+\s*1", govde):
        ihlaller.append(
            "`distFromParagon` yine `+ 1` taşıyor — sunucu `level - STANDARD_MAX` "
            "hesaplıyor; +1 her seviyede 0,0748 puanlık sabit sapma üretir."
        )
    if not re.search(r"distFromParagon\s*<=\s*0", govde):
        ihlaller.append(
            "Sunucudaki `dist <= 0 → 99` dalı istemcide yok — Paragon'un ilk "
            "adımında iki taraf farklı şans gösterir."
        )
    if not re.search(r"distFromParagon\s*<=\s*0", srv):
        ihlaller.append("SUNUCU DEĞİŞMİŞ: `dist <= 0` dalı yok — parite yeniden ölçülmeli.")

    # ── 3. copyScrollAllowed: +9→+10 geçişi HARİÇ
    # ⚠ ATAMANIN KENDİSİ denetlenir, "gövdede geçiyor mu" DEĞİL. İlk yazımda
    # kural `isTransitionToParagon` kelimesini arıyordu; mutasyon turu bunun
    # yetmediğini gösterdi: değişken TANIMLI kalıp `copyScrollAllowed`tan
    # düşürülünce nöbet YEŞİL kaldı. Dedektör doğru yere bakmalı.
    if not re.search(r"copyScrollAllowed\s*=\s*isStandard\s*&&\s*!isTransitionToParagon", govde):
        ihlaller.append(
            "🔴 `copyScrollAllowed` +9→+10 geçişini dışlamıyor — ekran 'Copy Scroll "
            "kullanabilirsin' derken sunucu reddeder (`isStandard && !isTransitionToParagon`)."
        )
    if not re.search(r"isTransitionToParagon\s*=\s*currentLevel\s*==\s*TierConstants\.standardMax\s*-\s*1", govde):
        ihlaller.append(
            "`isTransitionToParagon` sunucunun tanımıyla (`currentLevel === 9`, yani "
            "`standardMax - 1`) kurulmuyor — eşik sessizce kayabilir."
        )
    if not re.search(r"copyScrollAllowed:\s*isStandard\s*&&\s*!isTransitionToParagon", srv):
        ihlaller.append("SUNUCU DEĞİŞMİŞ: `copyScrollAllowed` kuralı farklı — parite yeniden ölçülmeli.")

    # ── 4. requiresSacrifice: KOŞULSUZ
    if not re.search(r"let requiresSacrifice\s*=\s*true", govde):
        ihlaller.append(
            "🔴 `requiresSacrifice` koşullu — sunucu KOŞULSUZ `true` döndürüyor; "
            "istemci 'feda gerekmez' derse oyuncu hazırlıksız yakalanır."
        )
    if not re.search(r"requiresSacrifice:\s*true", srv):
        ihlaller.append("SUNUCU DEĞİŞMİŞ: `requiresSacrifice` artık koşulsuz değil.")

    # ── 5. refineFireRequired: KOŞULSUZ currentLevel
    if not re.search(r"let refineFireRequired\s*=\s*currentLevel\s*$", govde, re.M):
        ihlaller.append(
            "🔴 `refineFireRequired` koşullu — sunucu KOŞULSUZ `currentLevel` döndürüyor."
        )
    if not re.search(r"refineFireRequired:\s*currentLevel", srv):
        ihlaller.append("SUNUCU DEĞİŞMİŞ: `refineFireRequired` artık `currentLevel` değil.")

    if ihlaller:
        print(f"🔴 FORGE ÖNİZLEME PARİTE İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ FORGE ÖNİZLEME PARİTESİ TAM")
    print("   · sabitler eşit (standardMax/paragonMax/ancientMax)")
    print("   · baseChance +1 kayması yok, `dist <= 0` dalı iki tarafta da var")
    print("   · copyScrollAllowed +9→+10 geçişini dışlıyor")
    print("   · requiresSacrifice ve refineFireRequired koşulsuz — sunucuyla aynı")
    return 0


if __name__ == "__main__":
    sys.exit(main())

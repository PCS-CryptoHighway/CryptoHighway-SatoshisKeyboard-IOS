#!/usr/bin/env python3
"""
UNVAN ALTINI KANIT NÖBETİ — kazanılmış unvanın ALTINI sahiplikten değil
KANITTAN gelir (sk-k6-birlesim-6 tur 14, 2026-10-08, orkestra local_f482ec38)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Tur 13 Dōjō merdiveninin altınını `IdentityLadder.kanitli`ye bağladı (beşi de
`KazanimIzi.rozetBasar`; Server `leaderboard.service.ts › unvanHesapla`
`earned` = `set.codes.every(c => kazanilan.has(c))`). Ama aynı rol — "beşi
toplanmış hattın UNVANI altında" — başka yüzeylerde hâlâ SAHİPLİKTEN
(`isComplete(in:)` = `quantity > 0`) boyanıyordu:

  · `IdentityTitleNameplate` köprüsü (`identitySetComplete`) → üst bar
  · plakanın üç çağıranı → LFA · Kervan · Dōjō başlığı
  · unvan kapsülleri → kuşanma töreni · profil vitrini · envanter CODEX ·
    yan menü · Dōjō kapısı · duruş odası
  · vitrin kahraman ikonunun altın cilası (`gilded:`)

Gold'la alınan 5/5'te Dōjō şeridi aksan, plaka altın çıkıyordu: aynı ekranda
iki gerçek. Server kuralı iki eksenlidir ve iOS da öyle olur:
  UNVAN GÖRÜNÜR  ← sahiplik (`isComplete(in:)`, tören + tablo, DOKUNULMAZ)
  UNVAN ALTINI   ← kanıt    (`isProven(in:)` = `IdentityLadder.kanitli`)

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
  K1 · köprü: `refreshSetCompleteBridge` kanıt bayrağını
       (`setProvenKey` = "identitySetProven") `isProven(in:)`den yazar.
  K2 · plaka: `earnedResolved` kanıt bayrağını okur, sahiplik bayrağını DEĞİL.
  K3 · hesap değişiminde kanıt bayrağı da silinir (`HesapKapsami`).
  K4 · plakanın üç çağıranı `earned:` girdisini kanıttan hesaplar.
  K5 · unvan kapısının (sahiplik) içindeki her `brandGold` satırı kanıt
       belirteci taşır; kapı başına beklenen altın sayısı vakum çapasıdır.
  K6 · `gilded:` cilası sahiplikten beslenmez.
  K7 · `isProven(in:)` tanımı `IdentityLadder.kanitli`ye bağlıdır (tek kaynak).

Kapsam dışı (renk değil ŞİDDET, ayrı eksen): `DoctrineAtmosphere.ustalikVar`
ve Dōjō/Activity `ChamberPhase.ultimate` sahiplik köprüsünü okur; tören
(`SetCompletionHost`) sahiplikle tetiklenir (REJECTED-BY-DESIGN, muhur nöbeti).
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
APP = KOK / "CryptoHighway"

HOST = APP / "Components/Identity/SetCompletionHost.swift"
PLAKA = APP / "NewComponents/Common/IdentityTitleNameplate.swift"
HESAP = APP / "Service/HesapKapsami.swift"
LFA = APP / "View/Main/Game/LFAPlayView.swift"
KERVAN = APP / "View/Main/Terminal/TerminalCaravanView.swift"
DOJO = APP / "View/Main/Identity/DojoHomeView.swift"
VITRIN = APP / "Components/Profile/IdentityShowcaseCard.swift"

# K5 · (dosya, sahiplik kapısı deseni, kapının içinde beklenen altın satırı)
KAPILAR = [
    (APP / "Components/Identity/DoctrineInvestitureHost.swift", r"if line\.isComplete\(in:", 1),
    (VITRIN, r"if set\.isComplete\(in:", 1),
    (APP / "View/Main/Profile/ProfileSubViews/Inventory.swift", r"if complete \{", 1),
    (APP / "Components/MainTab/SideMenuView.swift", r"if status\.isTitle \{", 1),
    (APP / "View/Main/Games/FightArena/DojoGateView.swift", r"if stance\.isMaster\(", 1),
    (APP / "View/Main/Games/FightArena/StanceChamberView.swift", r"if focused\.isMaster\(", 1),
]
KANIT = re.compile(r"isProven\(in:|kanitli|Kanitli|kanit\b")
PENCERE = 12


def oku(p):
    try:
        return p.read_text(encoding="utf-8")
    except FileNotFoundError:
        return None


def govde(metin, imza):
    """`imza` satırından başlayan bloğun gövdesi (süslü parantez dengesiyle)."""
    i = metin.find(imza)
    if i < 0:
        return None
    j = metin.find("{", i)
    if j < 0:
        return None
    d = 0
    for k in range(j, len(metin)):
        if metin[k] == "{":
            d += 1
        elif metin[k] == "}":
            d -= 1
            if d == 0:
                return metin[j:k + 1]
    return None


def main():
    ihlal = []
    olcum = []

    host = oku(HOST) or ""
    # K7 — tek kaynak
    tanim = govde(host, "func isProven(in items: [UserItem]) -> Bool")
    if not tanim or "IdentityLadder.kanitli(self, items: items)" not in tanim:
        ihlal.append("K7 · `IdentitySet.isProven(in:)` yok ya da `IdentityLadder.kanitli(self, items: items)`a bağlı değil.")
    # K1 — köprü kanıtı yazar
    if 'static let setProvenKey = "identitySetProven"' not in host:
        ihlal.append("K1 · `setProvenKey = \"identitySetProven\"` tanımı yok.")
    kopru = govde(host, "static func refreshSetCompleteBridge(items: [UserItem])") or ""
    if not re.search(r"set\(worn\.isProven\(in: items\), forKey: setProvenKey\)", kopru):
        ihlal.append("K1 · `refreshSetCompleteBridge` kanıt bayrağını `worn.isProven(in: items)`den yazmıyor.")
    if not re.search(r"set\(false, forKey: setProvenKey\)", kopru):
        ihlal.append("K1 · kuşanma yokken kanıt bayrağı `false`a çekilmiyor (bayat altın).")

    # K2 — plaka kanıtı okur
    plaka = oku(PLAKA) or ""
    cozum = govde(plaka, "private var earnedResolved: Bool") or ""
    if "@AppStorage(IdentitySet.setProvenKey)" not in plaka:
        ihlal.append("K2 · plaka kanıt bayrağını (`setProvenKey`) okumuyor.")
    if "setCompleteKey" in plaka:
        ihlal.append("K2 · plaka hâlâ SAHİPLİK bayrağını (`setCompleteKey`) okuyor — Gold'la alınan 5/5 altın olur.")
    if not re.search(r"koprHat == wornRaw && koprKanit", cozum):
        ihlal.append("K2 · `earnedResolved` kanıt bayrağını hat çivisiyle (`koprHat == wornRaw && koprKanit`) okumuyor.")

    # K3 — hesap kapsamı
    if '"identitySetProven"' not in (oku(HESAP) or ""):
        ihlal.append("K3 · `HesapKapsami` hesap değişiminde `identitySetProven`i silmiyor — önceki hesabın altını taşınır.")

    # K4 — üç çağıran
    lfa = govde(oku(LFA) or "", "private var wornSetComplete: Bool") or ""
    if "isProven(in: userVM.userItems)" not in lfa or "isComplete(in" in lfa:
        ihlal.append("K4 · LFA `wornSetComplete` plaka altınını kanıttan hesaplamıyor.")
    kervan = oku(KERVAN) or ""
    m = re.search(r"CaravanThresholdHeader\(\s*setComplete:(.*?)\)\s*\n", kervan, re.S)
    if not m or "isProven(in: userVM.userItems)" not in m.group(1) or "isComplete(in" in m.group(1):
        ihlal.append("K4 · Kervan `CaravanThresholdHeader(setComplete:)` plaka altınını kanıttan hesaplamıyor.")
    dojo = oku(DOJO) or ""
    m = re.search(r"IdentityTitleNameplate\(earned:\s*([^,]+),", dojo)
    if not m or not KANIT.search(m.group(1)) or "setTam" in m.group(1):
        ihlal.append("K4 · Dōjō başlığı `IdentityTitleNameplate(earned:)`e kanıt geçmiyor (sahiplik köprüsü `setTam`).")

    # K5 — unvan kapısı içindeki altın
    for p, desen, beklenen in KAPILAR:
        metin = oku(p)
        ad = p.relative_to(KOK)
        if metin is None:
            ihlal.append(f"K5 · {ad} yok.")
            continue
        satirlar = metin.splitlines()
        kapi = [i for i, s in enumerate(satirlar) if re.search(desen, s)]
        if not kapi:
            ihlal.append(f"K5 · {ad}: kapı `{desen}` bulunamadı (VAKUM — çapa kaydı).")
            continue
        altin = 0
        for i in kapi:
            for k in range(i, min(i + PENCERE, len(satirlar))):
                s = satirlar[k]
                if "brandGold" in s and not s.lstrip().startswith("//"):
                    altin += 1
                    if not KANIT.search(s):
                        ihlal.append(f"K5 · {ad}:{k + 1} unvan altını SAHİPLİKTEN: `{s.strip()}`")
        if altin != beklenen:
            ihlal.append(f"K5 · {ad}: kapı içinde {altin} altın satırı, beklenen {beklenen} (VAKUM/kayma).")
        olcum.append(f"{ad.name}:{altin}")

    # K6 — altın cila
    for i, s in enumerate((oku(VITRIN) or "").splitlines()):
        if "gilded:" in s and "isComplete(in" in s:
            ihlal.append(f"K6 · {VITRIN.name}:{i + 1} altın cila SAHİPLİKTEN: `{s.strip()}`")

    if ihlal:
        print("🔴 UNVAN ALTINI KANIT NÖBETİ — altın sahiplikten veriliyor:")
        for x in ihlal:
            print("  " + x)
        print(f"  ({len(ihlal)} ihlal)")
        return 1
    print(f"✅ UNVAN ALTINI KANIT — köprü + plaka + 3 çağıran + {len(KAPILAR)} kapı ({', '.join(olcum)}) + cila kanıttan.")
    return 0


if __name__ == "__main__":
    sys.exit(main())

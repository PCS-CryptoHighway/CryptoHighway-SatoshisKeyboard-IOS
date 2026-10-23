#!/usr/bin/env python3
"""
PAZAR SEVİYE NÖBETİ — seviyeli (+N) eşyada «Sat» görünmez (iOS Blok 429 · DERSLER KARAR 130 a)

═══ KAPATILAN KUSUR (ölçüldü, `OLCUM-424-PAZAR-SEVIYE-2026-10-23.md`) ═══
Pazar yalnız +0 işlem görür (Server `market.deployment.service.ts` rezervasyonu
`level: 0` satırında arar). iOS `ItemStageView.isSellable` seviyeye bakmıyordu:
+3 eşyada «Sat» görünüyordu. P1: yalnız +3 varsa sunucu yanıltıcı
`INSUFFICIENT_ITEMS` döner. P2: +3 ve +0 varsa ilan açılır, **+0 satılır**
(rütbe kanıtı gider, +3 elde kalır). KARAR 130 (a): istemcide satılabilirlik
`level == 0` ister (iOS · RN · web); sunucu `LEVELED_ITEM_NOT_TRADABLE` ile
erken ve dürüst reddeder (Blok 425a; cümle `oyuncuHatasi` details en/tr →
`APIError.sunucuSozu` eşlemesiz çizilir, iOS'ta yeni bayt yok).

═══ YASALAR ════════════════════════════════════════════════════════════
P1 TEK EV: `UserItem.pazaraCikabilir` tanımlıdır ve koşulu tam olarak
   `availableQuantity > 0 && itemCode != "GOLD" && aktarilabilir && level == 0`.
   (Ters kural: `level == 0` düşerse, `level != 0`/`level > 0` olursa ya da
   `||` ile gevşerse 🔴.)
P2 KOPYA YOK: eski satır içi kural (`availableQuantity > 0` ile `itemCode !=
   "GOLD"` aynı ifadede) `UserItem.swift` dışında 0. Pazar yüzeyleri tek evi
   okur: `ItemStageView.isSellable` = `item.pazaraCikabilir`; `CreateStoreItem`
   envanter seçicisinde boş-durum ve liste süzgeci `$0.pazaraCikabilir` (tam 2).
P3 KAPI: pazara ilan açan her yol bu süzgeçten geçer. `createStoreItem(`
   görünüm çağrısı tam iki yerde (`ItemStageView` · `TerminalCaravanView`);
   `ItemStageView` ilan sheet'i yalnız `if isSellable {` bloğunda açılır
   (`showListSheet = true` tam 1, o blokta); Caravan'ın `.openMerchant(item:`
   ataması tam 1 ve `CreateStoreItem { selected in` seçicisinin içinde.
P4 SUNUCU SÖZÜ: `AppError.localizedMessage` sunucunun iki dilli cümlesini
   (`sunucuSozu`) yerel katalogun ÖNÜNDE çizer — `LEVELED_ITEM_NOT_TRADABLE`
   için iOS katalogunda bayt üretilmez (`ErrorMapper`da anahtar 0).
P0 VAKUM: dosyalar bulunur; bulunamazsa kırmızı.
Yorumlar ve string gövdeleri maskelenir (P4'te dize anahtarı ham metinle).
Çıkış: 0 yeşil · 1 kırmızı.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
MODEL = KAYNAK / "Model" / "UserItem.swift"
SAHNE = KAYNAK / "View" / "Main" / "Profile" / "ProfileSubViews" / "ItemStageView.swift"
SECICI = KAYNAK / "Components" / "Silkroad" / "CreateStoreItem.swift"
KERVAN = KAYNAK / "View" / "Main" / "Terminal" / "TerminalCaravanView.swift"
HATA = KAYNAK / "Model" / "AppError.swift"
ESLEME = KAYNAK / "Utils" / "ErrorMapper.swift"
KURAL = 'availableQuantity > 0 && itemCode != "GOLD" && aktarilabilir && level == 0'

_JETON = re.compile(r'//[^\n]*|/\*[\s\S]*?(?:\*/|\Z)|"(?:[^"\\\n]|\\.)*"?')


def maskele(metin: str) -> str:
    """Yorumları ve string gövdelerini boşlukla değiştirir (uzunluk korunur)."""
    def parca(m):
        s = m.group(0)
        if s.startswith('"'):
            return '"' + " " * max(0, len(s) - 2) + ('"' if len(s) >= 2 else "")
        return re.sub(r"[^\n]", " ", s)
    return _JETON.sub(parca, metin)


def kapanis(metin: str, ac: int) -> int:
    d = 0
    for j in range(ac, len(metin)):
        if metin[j] == "{":
            d += 1
        elif metin[j] == "}":
            d -= 1
            if d == 0:
                return j
    return -1


def blok(metin: str, imza: str):
    m = re.search(imza, metin)
    if not m:
        return None
    ac = metin.find("{", m.end() - 1)
    son = kapanis(metin, ac) if ac >= 0 else -1
    return metin[ac + 1:son] if son >= 0 else None


def main() -> int:
    eksik = [p.name for p in (MODEL, SAHNE, SECICI, KERVAN, HATA, ESLEME) if not p.is_file()]
    if eksik:
        print(f"🔴 PAZAR SEVİYE İHLALİ: P0 dosya yok — {', '.join(eksik)} (vakum)")
        return 1
    ham = {p: p.read_text(encoding="utf-8") for p in (MODEL, SAHNE, SECICI, KERVAN, HATA, ESLEME)}
    m = {p: maskele(t) for p, t in ham.items()}
    ihlaller = []

    # P1 — tek ev, tam koşul (ham metin: GOLD dizesi koşulun parçası).
    tanim = re.findall(r"var pazaraCikabilir: Bool \{([^}]*)\}", ham[MODEL])
    if len(tanim) != 1:
        ihlaller.append(f"P1 `UserItem.pazaraCikabilir` tanımı {len(tanim)} (tam 1).")
    elif re.sub(r"\s+", " ", tanim[0]).strip() != KURAL:
        ihlaller.append(f"P1 `pazaraCikabilir` koşulu «{re.sub(chr(92) + 's+', ' ', tanim[0]).strip()}» ≠ «{KURAL}» "
                        "(KARAR 130 a: pazar yalnız +0).")

    # P2 — kopya yok; yüzeyler tek evi okur.
    eski = re.compile(r'availableQuantity\s*>\s*0[^\n]*itemCode\s*!=\s*"GOLD"')
    for p in sorted(KAYNAK.rglob("*.swift")):
        if p == MODEL:
            continue
        metin = p.read_text(encoding="utf-8", errors="replace")
        mm = maskele(metin)
        for no, (h, s) in enumerate(zip(metin.split("\n"), mm.split("\n")), 1):
            if eski.search(h) and s.strip() and "availableQuantity" in s:
                ihlaller.append(f"P2 {p.relative_to(KOK)}:{no}: satılabilirlik kuralının satır içi kopyası — "
                                "`pazaraCikabilir`i oku (tek ev, KARAR 130 a).")
    sat = blok(m[SAHNE], r"private var isSellable: Bool \{")
    if sat is None or sat.strip() != "item.pazaraCikabilir":
        ihlaller.append("P2 `ItemStageView.isSellable` `item.pazaraCikabilir` değil.")
    if m[SECICI].count("$0.pazaraCikabilir") != 2:
        ihlaller.append(f"P2 `CreateStoreItem` süzgeci `$0.pazaraCikabilir` {m[SECICI].count('$0.pazaraCikabilir')} kez (tam 2: boş durum + liste).")

    # P3 — pazara giden her yol süzgeçten geçer.
    cagri = []
    for p in sorted((KAYNAK / "View").rglob("*.swift")) + sorted((KAYNAK / "Components").rglob("*.swift")) + sorted((KAYNAK / "SK").rglob("*.swift")):
        if re.search(r"\.createStoreItem\(", maskele(p.read_text(encoding="utf-8", errors="replace"))):
            cagri.append(p)
    if sorted(cagri) != sorted([SAHNE, KERVAN]):
        ihlaller.append(f"P3 `createStoreItem(` görünüm çağrısı {[str(p.relative_to(KAYNAK)) for p in cagri]} — "
                        "yalnız ItemStageView + TerminalCaravanView (yeni yol süzgeçten geçmeli).")
    if m[SAHNE].count("showListSheet = true") != 1:
        ihlaller.append(f"P3 `ItemStageView` ilan sheet'i {m[SAHNE].count('showListSheet = true')} yerden açılıyor (tam 1).")
    else:
        i = m[SAHNE].find("if isSellable {")
        son = kapanis(m[SAHNE], m[SAHNE].find("{", i)) if i >= 0 else -1
        j = m[SAHNE].find("showListSheet = true")
        if not (0 <= i < j < son):
            ihlaller.append("P3 `ItemStageView` ilan sheet'i `if isSellable {` bloğunun dışında açılıyor.")
    if m[KERVAN].count(".openMerchant(item:") != 1:
        ihlaller.append(f"P3 Caravan `.openMerchant(item:` {m[KERVAN].count('.openMerchant(item:')} kez (tam 1, seçicinin içinde).")
    else:
        sec = blok(m[KERVAN], r"CreateStoreItem \{ selected in")
        if sec is None or ".openMerchant(item: selected)" not in sec:
            ihlaller.append("P3 Caravan ilan sheet'i `CreateStoreItem` seçicisinin dışından açılıyor.")

    # P4 — sunucu sözü önce; iOS'ta yeni bayt yok.
    lm = blok(m[HATA], r"var localizedMessage: String \{")
    if lm is None or not re.match(r"\s*if let sunucuSozu, !sunucuSozu\.isEmpty \{\s*return sunucuSozu\s*\}", lm):
        ihlaller.append("P4 `AppError.localizedMessage` sunucunun iki dilli cümlesini ilk sırada döndürmüyor.")
    if "LEVELED_ITEM_NOT_TRADABLE" in ham[ESLEME]:
        ihlaller.append("P4 `ErrorMapper`da `LEVELED_ITEM_NOT_TRADABLE` anahtarı — sunucu cümlesi zaten çizilir, iOS baytı üretilmez.")

    if ihlaller:
        print(f"🔴 PAZAR SEVİYE İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"  ✕ {i}")
        print("\n  Dayanak: DERSLER KARAR 130 (a) · OLCUM-424 P1/P2 · DURUM.md › Blok 429.")
        return 1
    taranan = sum(1 for _ in KAYNAK.rglob("*.swift"))
    print(f"✅ PAZAR SEVİYE TEMİZ: `pazaraCikabilir` tek ev (+0, GOLD değil, aktarılabilir, stokta) · "
          f"{taranan} dosyada satır içi kopya 0 · ItemStageView 1 + CreateStoreItem {m[SECICI].count('$0.pazaraCikabilir')} okur · "
          f"ilan yolu {len(cagri)} giriş, ikisi süzgeçte · sunucu sözü önce, iOS baytı 0")
    return 0


sys.exit(main())

"""
SK KÖK KATMANI NÖBETİ — SK kökü, Classic kökünün yaptığını yapıyor mu?
(2026-09-22, M1-B düzeltme · orkestra denetimi #21 · #42 · #43 · #44 · #45 · #46)

═══ KUSUR NEYDİ ══════════════════════════════════════════════════════════════
`SKKokKabuk`ta Classic kökünün (`MainTabView`) 24 tören/overlay host'u, kök
yan etkileri ve zorunlu disclaimer YOKTU; B4'ten beri oyuncu o kökte
yaşayabiliyor. Reader hükmü 1b `MainTabView`e dokunmayı yasakladığı için SK
kökünün katmanı (`SKKokKatmani`) Classic'in İKİZİDİR — ve ikiz liste sessizce
sürüklenir. Bu nöbet sürüklenmeyi kırmızıya çevirir.

═══ NE ÖLÇER ═════════════════════════════════════════════════════════════════
  K1 · `MainTabView`de çağrılan her `*Host` / `*Watcher` / `*Bridge` / `*Modal` /
       `*OverlayView` / `*Modifier` adı SK tarafında ya AYNI adla, ya İKİZ
       sözlüğündeki adla geçer, ya da İSTİSNA sözlüğünde gerekçesiyle durur.
  K2 · `MainTabView`in dinlediği her bildirim (`publisher(for: .x)`) SK
       tarafında da dinlenir (ya da istisnadır).
  K3 · `handleRootAppear`in (DEBUG dışı) her `X.shared.y(` / `X.sync(` yan
       etkisi ve her özel metot çağrısı SK tarafında karşılığıyla geçer
       (ya da istisnadır).
  K4 · Yapı: (a) SK'de `DisclaimerModal` `showFirstLaunchModal` koşuluyla
       çizilir; (b) kapının kartı `!…showFirstLaunchModal` koşulu altında;
       (c) `SKKabukSecimi.sec` router'ı `mod`dan ÖNCE sıfırlar; (d) SK kökü
       `router.selectedBottomTab`i dinler; (e) SK kökü fiyat sürücüsünü ve
       ambiyansı sürer; (f) SK kökü katmanı takar; (g) coachmark overlay'i
       koşulsuz ve çapa akışı asenkron (2026-09-23).
  K5 · İstisna sözlüğü bayatlamaz: Classic'te artık geçmeyen bir istisna da
       kırmızıdır (ölü af).

⚠ KAPSAM: AD ve YAPI ölçer, DAVRANIŞ ölçmez. İkizlerin davranış eşliği kod
  incelemesinin ve karenin işidir; bu sınır yazılı.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from kaynak import yorumsuz  # noqa: E402

UYG = KOK / "CryptoHighway"
CLASSIC = UYG / "View" / "MainTabView.swift"
KABUK = UYG / "SK" / "Kabuk"
SK_DOSYALARI = ["SKKokKatmani.swift", "SKKokKabuk.swift", "SKKabukKapisi.swift"]
SECIM = KABUK / "SKKabukSecimi.swift"

# Classic adı → SK'deki ikizi (Classic'te `private` olan parçalar).
IKIZ = {
    "AccountLinkBridge": "SKHesapBagiKoprusu",
    "DropInventoryBridge": "SKHesapBagiKoprusu",
    "OmegatsuTransparencyModifier": "SKOmegatsuSaydamligi",
    "CoachmarkBridge": "SKCoachmarkKoprusu",
    "requestPushPermissionContextual": "pushIzniniBaglamlaIste",
    "handleInAppToast": "SKBildirimTostuHost",
    "handleBarbellToggled": "SKBildirimTostuHost",
}

# Bilerek SK'de olmayanlar — her biri GEREKÇELİ (DURUM tasarım notu).
ISTISNA = {
    # 2026-09-23 · #21 kalıntısı: CoachmarkBridge + CoachmarkOverlayView istisnadan
    # ÇIKTI (çapalar CH ekranlarında; SK'de overlay yokken görünmez tur törenleri
    # susturuyordu — ölçüldü). Bridge'in SK ikizi IKIZ'de.
    "configureTabBarAppearance": "Classic sekme çubuğu; SK kendi çubuğunu kurar (SKKokKabuk.sekmeCubuguGorunumu)",
    "checkEarlySupporterWelcome": "tek seferlik erken destekçi tostu, private ağ zinciri; M1-E ortak yaprağa",
}

HOST_DESENI = re.compile(
    r"(?<!struct )\b([A-Z]\w*(?:Host|Watcher|Bridge|Modal|OverlayView|Modifier))\b(?=\s*\()")
BILDIRIM_DESENI = re.compile(r"publisher\(\s*for:\s*\.(\w+)\s*\)")


def kok_yan_etkileri(classic: str) -> set[str]:
    a = classic.find("private func handleRootAppear")
    b = classic.find("private func requestPushPermissionContextual")
    if a < 0 or b < 0:
        return set()
    govde = re.sub(r"#if DEBUG.*?#endif", "", classic[a:b], flags=re.S)
    toplam = {f"{x}.{y}" for x, y in re.findall(r"\b([A-Z]\w+)\.shared\??\.(\w+)\(", govde)}
    toplam |= {f"{x}.{y}" for x, y in re.findall(r"\b([A-Z]\w+)\.(sync|senkronize)\(", govde)}
    toplam |= set(re.findall(r"^\s*([a-z]\w+)\(\)\s*$", govde, flags=re.M))
    return toplam


def main() -> int:
    for f in [CLASSIC, SECIM] + [KABUK / d for d in SK_DOSYALARI]:
        if not f.exists():
            print(f"🔴 KAYNAK YOK: {f.relative_to(KOK)}")
            return 1
    classic = yorumsuz(CLASSIC.read_text(encoding="utf-8"))
    sk = "\n".join(yorumsuz((KABUK / d).read_text(encoding="utf-8")) for d in SK_DOSYALARI)
    secim = yorumsuz(SECIM.read_text(encoding="utf-8"))

    hostlar = set(HOST_DESENI.findall(classic))
    bildirimler = set(BILDIRIM_DESENI.findall(classic))
    yan = kok_yan_etkileri(classic)
    # VAKUM: desen ya da dosya kaydıysa "eksik yok" sessiz bir yalan olur.
    if len(hostlar) < 20 or len(bildirimler) < 3 or len(yan) < 6:
        print(f"🔴 VAKUM — Classic kökünden {len(hostlar)} host · {len(bildirimler)} bildirim · "
              f"{len(yan)} yan etki okundu; beklenen ≥20/≥3/≥6. Desen ya da kaynak kaydı.")
        return 1
    # private toast/barbell yöneticileri Classic'te bildirimle tetiklenir; adlarını da say.
    ozel = {m for m in ("handleInAppToast", "handleBarbellToggled") if m in classic}

    hata: list[str] = []

    def sk_de_var(ad: str) -> bool:
        ikiz = IKIZ.get(ad)
        kisa = ad.split(".")[-1] if "." in ad else ad
        adaylar = [ad, kisa] + ([ikiz] if ikiz else [])
        return any(re.search(rf"\b{re.escape(x)}\b", sk) for x in adaylar)

    for ad in sorted(hostlar | yan | ozel):
        if ad in ISTISNA:
            continue
        if not sk_de_var(ad):
            hata.append(f"K1/K3 `{ad}` Classic kökünde var, SK kökünde yok (ne ikiz ne istisna)")
    for b in sorted(bildirimler):
        if b not in ISTISNA and not re.search(rf"publisher\(\s*for:\s*\.{b}\s*\)", sk):
            hata.append(f"K2 `.{b}` bildirimi Classic'te dinleniyor, SK'de dinlenmiyor")

    # K4 · yapı
    if not re.search(r"if\s+disclaimerVM\.showFirstLaunchModal\s*\{\s*DisclaimerModal\(\)", sk):
        hata.append("K4a SK'de `DisclaimerModal` `showFirstLaunchModal` koşuluyla çizilmiyor")
    if not re.search(r"if\s+!disclaimerVM\.showFirstLaunchModal\s*\{\s*SKYeniKabukKarti\(", sk):
        hata.append("K4b kapının kartı disclaimer açıkken de doğabiliyor")
    m = re.search(r"func sec\(_ yeni: KabukModu\)\s*\{(.*?)\n    \}", secim, flags=re.S)
    govde = m.group(1) if m else ""
    s1, s2 = govde.find("kabukDegisimindeSifirla()"), govde.find("mod = yeni")
    if not (0 <= s1 < s2):
        hata.append("K4c `SKKabukSecimi.sec` router'ı `mod`dan ÖNCE sıfırlamıyor")
    if not re.search(r"\.onChange\(of:\s*router\.selectedBottomTab\)", sk):
        hata.append("K4d SK kökü `router.selectedBottomTab`i dinlemiyor (#42)")
    if "setProTabVisible(dunya == .pro)" not in sk or "setProTabVisible(false)" not in sk:
        hata.append("K4e SK kökü fiyat sürücüsünü açıp kapatmıyor (#45)")
    if "AmbienceManager.shared.transition" not in sk:
        hata.append("K4e SK kökü ambiyansı sürmüyor (#46)")
    if ".skKokKatmani(" not in sk:
        hata.append("K4f SK kökü `skKokKatmani`yi takmıyor")
    # K4g · coachmark (2026-09-23, #21 kalıntısı): tur SK'de de GÖRÜNÜR ve çapaları
    # beslenir; overlay'siz tur `coachmarkActive`i oturum boyu `true` bırakıp
    # törenleri susturuyordu (ölçüldü). Overlay koşulsuz, akış asenkron.
    if not re.search(r"\.overlay\s*\{\s*CoachmarkOverlayView\(\)\s*\}", sk):
        hata.append("K4g SK'de `CoachmarkOverlayView` koşulsuz overlay değil — görünmez tur törenleri susturur")
    if not re.search(r"onPreferenceChange\(\s*CoachmarkAnchorKey\.self\s*\)\s*\{\s*frames\s+in\s*coachmark\.updateAnchorFrames\(frames\)", sk):
        hata.append("K4g SK'de coachmark çapa akışı (`onPreferenceChange(CoachmarkAnchorKey…)` → `updateAnchorFrames`) yok")

    # K5 · ölü af
    for ad in ISTISNA:
        if not re.search(rf"\b{re.escape(ad)}\b", classic):
            hata.append(f"K5 istisna `{ad}` Classic'te artık yok — af bayat, sözlükten çıkar")

    if hata:
        print("🔴 SK KÖK KATMANI — SK kökü Classic kökünün yaptığını yapmıyor:")
        for h in hata:
            print(f"   ✕ {h}")
        return 1
    print(f"✅ SK KÖK KATMANI: Classic'in {len(hostlar)} host'u · {len(bildirimler)} bildirimi · "
          f"{len(yan)} kök yan etkisi SK'de karşılıklı ({len(ISTISNA)} yazılı istisna) · "
          f"disclaimer + kart sırası + router sıfırlama + sekme eşleme yerinde")
    return 0


sys.exit(main())

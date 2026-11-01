#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
ÖN PLAN NÖBETİ — Blok 529 (2026-10-27). `scenePhase` süpürmesi uygulama geneli.

Ölçüm (Blok 527, DURUM.md): bu UIKit-yaşam-döngülü uygulamada SwiftUI
`\\.scenePhase` uygulama öndeyken de `.background` döner; `.onChange(of:
scenePhase)` hiç tetiklenmez. Ona bağlı her öne geliş yenilemesi, her
`== .active` kapısı ölü kalıyordu. Ön plan bildirimden okunur:
`UIApplication.willResignActiveNotification` / `didBecomeActiveNotification`;
ekranda olmak `.onAppear { gorunur = true }` / `.onDisappear { gorunur = false }`.

═══ YASA ═══════════════════════════════════════════════════════════════════
  O1  `CryptoHighway/**/*.swift` kodunda `scenePhase` 0 (yorum sayılmaz).
  O2  Öne gelişte yenileyen ekranlar (tablo YENILEYENLER): görünürlük çifti +
      `didBecomeActive` gövdesi `if gorunur` / `guard gorunur,` ile açılır ve
      dosyanın kendi yenileme çağrısını taşır.
  O3  LASER: `willResign` → `if gorunur { vm.kapat() }` (koşu arka planda
      sürmez), `didBecomeActive` → `if gorunur { vm.ac() }`.
  O4  `onde` kapıları (tablo ONDE): `@State private var onde =
      UIApplication.shared.applicationState == .active`, `willResign` →
      `onde = false`, `didBecomeActive` → `onde = true`, ve dosyanın kapısı
      `onde`yi okur (Coins defter döngüsü · klavye kor sızıntısı ·
      AmbientBreath `gatesOpen` · Caravan `tazelemeIzni`). Blok 529-d1:
      AmbientBreath ve Caravan kapısı `gorunur && onde` (görünmeyen kök/gömülü
      gövde sürmez); Caravan tik Timer'ı `@State` (struct yeniden kurulunca
      yayıncı yenilenip tik hiç dolmuyordu).
  O5  BİLDİRİM AYARLARI (Blok 529-d1): `didBecomeActive` izin durumunu okur;
      sunucu tazelemesi YALNIZ `saveDebounce == nil && kayit.kayitGovdesi(
      ekran: ekranHali) == nil` iken (izin diyaloğundan dönüş bekleyen
      autosave'i ezip toggle'ı söndürmez).
  O6  COINS (Blok 529-d1): `yukle()` iptali OFFLINE yazmaz (catch'te
      `Task.isCancelled`); döngü liste hazır değilse yeniden `yukle()`;
      aralık `aralik: Double = 30` (çift başına 30 sn).
  O7  STREAK (Blok 529-d1): öne gelişte `bildirimIzni` yeniden okunur.
  VAKUM: ≥ 500 Swift dosyası okunmalı, tablodaki her dosya bulunmalı; sökücü
      kendi sınavını geçer (yorumdaki `scenePhase` sayılmaz, koddaki sayılır).
      Eksikse ÖLÇÜLEMEDİ (çıkış 2).

Train ekranları ayrıca `sk_train_guard` T13'te kilitli.
Kullanım: python3 tools/numbers/on_plan_guard.py   ·   Mutasyon: on_plan_mutasyon.py
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
AGAC = KOK / "CryptoHighway"

YENILEYENLER = {
    "Components/Settings/NotificationsSettingsView.swift": "refreshPermissionState()",
    "SK/Arena/SKArenaDuelEkrani.swift": "await vm.yenile()",
    "SK/Arena/SKArenaRoyaleEkrani.swift": "await vm.yenile()",
    "SK/Ekranlar/Arcade/SKArcadeKoku.swift": "await servis.yenile()",
    "SK/Ekranlar/Events/SKEventsKoku.swift": "await servis.yenile()",
    "SK/Ekranlar/SKStreakKoku.swift": "await servis.yenile()",
    "SK/Lsa/SKLsaEkrani.swift": "await vm.yenile()",
    "SK/MergeFall/SKMergeFallEkrani.swift": "await oyun.yenile()",
    "View/Main/Profile/ProfileSubViews/AccountInfo.swift": "dogrulamaDurumunuTazele()",
}
LASER = "SK/Lfk/SKLaserEkrani.swift"
NOTIF = "Components/Settings/NotificationsSettingsView.swift"
COINS = "SK/Coin/SKCoinsGovdesi.swift"
COIN_SERVIS = "SK/Coin/SKCoinServisi.swift"
STREAK = "SK/Ekranlar/SKStreakKoku.swift"
ONDE = {
    "SK/Coin/SKCoinsGovdesi.swift": (r"\.task\(id: onde\)", r"while !Task\.isCancelled, onde \{",
                                     r"guard !Task\.isCancelled, onde else \{ break \}"),
    "SK/Klavye/SKKlavyeKademeGorunumu.swift": (r"korSizintisi && kademe == \.pal && onde\b",),
    "Utils/AmbientBreath.swift": (r"private var gatesOpen: Bool \{[^}]*&& onde\s*&& gorunur\s*\}",
                                  r"\.onAppear \{ gorunur = true \}", r"\.onDisappear \{ gorunur = false \}"),
    # 543-b (2026-11-01): `AmbientBreath`in katman kipi — aynı kapı beşlisi, rozet nabzı.
    "Utils/AmbientNabiz.swift": (r"private var nabizAcik: Bool \{[^}]*&& onde\s*&& gorunur\s*\}",
                                 r"\.onAppear \{ gorunur = true \}", r"\.onDisappear \{ gorunur = false \}"),
    # 547-b (2026-11-01): sürücünün eşi (P01 açık tur dairesi) — aynı kapı beşlisi.
    "Utils/AmbientNabizEsi.swift": (r"private var nabizAcik: Bool \{[^}]*&& onde\s*&& gorunur\s*&& durum\.atan\.contains\(surucu\)\s*\}",
                                    r"\.onAppear \{ gorunur = true \}", r"\.onDisappear \{ gorunur = false \}"),
    "View/Main/Terminal/TerminalCaravanView.swift": (r"private var tazelemeIzni: Bool \{\s*gorunur\s*&& onde\s*&& !showSearch",
                                                     r"\.onAppear \{ gorunur = true \}", r"\.onDisappear \{ gorunur = false \}",
                                                     r"@State private var refreshTimer = Timer\.publish\(every: 8,"),
}

BILDIRIM = r"\.onReceive\(NotificationCenter\.default\.publisher\(for: UIApplication\.{}Notification\)\) \{{ _ in"


def yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$|(?<=\s)//[^\n]*$", "", s, flags=re.M)


def dengeli(k: str, i: int) -> str:
    """`k[i] == '{'` — eşleşen `}`e kadar gövde."""
    d = 0
    for j in range(i, len(k)):
        if k[j] == "{":
            d += 1
        elif k[j] == "}":
            d -= 1
            if d == 0:
                return k[i + 1:j]
    return ""


def bildirim_govdeleri(k: str, ad: str) -> list[str]:
    """`{ _ in … }` gövdeleri, `_ in` önekinden sonrası."""
    return [dengeli(k, m.end() - len("{ _ in"))[len(" _ in"):] for m in re.finditer(BILDIRIM.format(ad), k)]


def gorunurluk(k: str) -> bool:
    return ".onAppear { gorunur = true }" in k and ".onDisappear { gorunur = false }" in k


def main() -> int:
    if yorumsuz("// scenePhase\nlet a = 1 // scenePhase\n").count("scenePhase") != 0 \
            or "scenePhase" not in yorumsuz("@Environment(\\.scenePhase) var s\n"):
        print("🔴 ÖLÇÜLEMEDİ: yorum sökücü kendi sınavını geçmedi (vakum)")
        return 2
    dosyalar = sorted(AGAC.rglob("*.swift"))
    if len(dosyalar) < 500:
        print(f"🔴 ÖLÇÜLEMEDİ: {len(dosyalar)} Swift dosyası (≥ 500 beklenir, vakum)")
        return 2
    kod = {p.relative_to(AGAC).as_posix(): yorumsuz(p.read_text(encoding="utf-8")) for p in dosyalar}
    eksik = [y for y in [*YENILEYENLER, LASER, *ONDE, COIN_SERVIS] if y not in kod]
    if eksik:
        print(f"🔴 ÖLÇÜLEMEDİ: tablodaki dosya yok: {', '.join(eksik)} (vakum)")
        return 2
    hata: list[str] = []

    for yol, k in kod.items():
        if "scenePhase" in k:
            hata.append(f"O1 {yol} `scenePhase` okuyor — bu uygulamada hep `.background`, `.onChange` hiç tetiklenmez")

    for yol, cagri in YENILEYENLER.items():
        k = kod[yol]
        if not gorunurluk(k):
            hata.append(f"O2 {yol} görünürlük çifti (onAppear/onDisappear `gorunur`) yok")
        g = bildirim_govdeleri(k, "didBecomeActive")
        if len(g) != 1:
            hata.append(f"O2 {yol} `didBecomeActive` bloğu {len(g)} (1 olmalı)")
            continue
        if not re.match(r"\s*(if gorunur \{|guard gorunur,)", g[0]):
            hata.append(f"O2 {yol} öne geliş yalnız görünürken değil (`if gorunur` / `guard gorunur,` yok)")
        if cagri not in g[0]:
            hata.append(f"O2 {yol} öne gelişte `{cagri}` çağrılmıyor")

    k = kod[LASER]
    if not gorunurluk(k):
        hata.append("O3 LASER görünürlük çifti yok")
    if [g.strip() for g in bildirim_govdeleri(k, "willResignActive")] != ["if gorunur { vm.kapat() }"]:
        hata.append("O3 LASER arka plana geçişte koşu kapanmıyor (`willResign` → `if gorunur { vm.kapat() }`)")
    if [g.strip() for g in bildirim_govdeleri(k, "didBecomeActive")] != ["if gorunur { vm.ac() }"]:
        hata.append("O3 LASER öne gelişte açılmıyor (`didBecomeActive` → `if gorunur { vm.ac() }`)")

    for yol, kapilar in ONDE.items():
        k = kod[yol]
        if "@State private var onde = UIApplication.shared.applicationState == .active" not in k:
            hata.append(f"O4 {yol} `onde` uygulamanın gerçek hâliyle doğmuyor")
        if [g.strip() for g in bildirim_govdeleri(k, "willResignActive")] != ["onde = false"]:
            hata.append(f"O4 {yol} `willResign` → `onde = false` yok")
        if [g.strip() for g in bildirim_govdeleri(k, "didBecomeActive")] != ["onde = true"]:
            hata.append(f"O4 {yol} `didBecomeActive` → `onde = true` yok")
        for desen in kapilar:
            if not re.search(desen, k, flags=re.S):
                hata.append(f"O4 {yol} kapı `onde`yi okumuyor: /{desen}/")

    # O5 — Bildirim ayarları: öne geliş bekleyen autosave'i ezmez.
    g = bildirim_govdeleri(kod[NOTIF], "didBecomeActive")
    g5 = re.sub(r"\s+", " ", g[0]) if len(g) == 1 else ""
    if "refreshPermissionState()" not in g5:
        hata.append("O5 Bildirim ayarları öne gelişte izin durumunu okumuyor")
    if not re.search(r"if saveDebounce == nil && kayit\.kayitGovdesi\(ekran: ekranHali\) == nil \{ refreshBackendData\(\) \}", g5) \
            or g5.count("refreshBackendData()") != 1:
        hata.append("O5 Bildirim ayarları öne gelişte sunucuyu koşulsuz tazeliyor (bekleyen autosave ezilir)")

    # O6 — Coins: iptal OFFLINE değildir · liste yeniden yüklenir · 30 sn.
    servis = re.sub(r"\s+", " ", kod[COIN_SERVIS])
    if not re.search(r"\} catch \{ if Task\.isCancelled[^{}]*\{ return \} hal = \.offline", servis):
        hata.append("O6 Coins `yukle()` iptali OFFLINE yazıyor (catch başında `Task.isCancelled` dönüşü yok)")
    cg = re.sub(r"\s+", " ", kod[COINS])
    if "static let aralik: Double = 30" not in cg:
        hata.append("O6 Coins tazeleme aralığı çift başına 30 sn değil")
    if not re.search(r"guard !Task\.isCancelled, onde else \{ break \} if servis\.hal != \.hazir \{ await servis\.yukle\(\)", cg):
        hata.append("O6 Coins döngüsü liste hazır değilken yeniden yüklemiyor (kart OFFLINE'a çivilenir)")

    # O7 — Streak: öne gelişte izin satırı.
    g = bildirim_govdeleri(kod[STREAK], "didBecomeActive")
    if len(g) != 1 or "bildirimIzni = await izin.authorizationStatus" not in g[0]:
        hata.append("O7 Streak öne gelişte `bildirimIzni` yeniden okunmuyor")

    if hata:
        print(f"🔴 ÖN PLAN NÖBETİ — {len(hata)} ihlal")
        for h in hata:
            print(f"   ✕ {h}")
        return 1
    print(f"✅ ÖN PLAN: {len(kod)} Swift dosyası · scenePhase 0 (O1) · öne gelişte yenileyen "
          f"{len(YENILEYENLER)} (O2) · Laser arka planda kapanır (O3) · `onde` kapısı {len(ONDE)} (O4) · "
          f"bildirim autosave (O5) · Coins iptal/30 sn (O6) · Streak izin (O7)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

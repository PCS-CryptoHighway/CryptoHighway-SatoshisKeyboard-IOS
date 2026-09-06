#!/usr/bin/env python3
"""İLK OTURUM YÜKÜ NÖBETİ (2026-09-06, HAT ㉒ · 20.27)

Ölçüldü (prod, 45 gün): ilk oturumun 67-230. saniyesinde 21 donma (1.011-3.067 ms);
donmadan önceki son huni olayına göre 9'u GİRİŞ DUVARI, 9'u COACHMARK/TÖREN, 3'ü LFA.
İki mekanizma iki bağımsız kod okumasıyla ölçüldü:

  C — `startBG` 2048x2048 @1x = 16 MiB ARGB, SwiftUI `Image("startBG")` ile ÇİZİM ANINDA
      ana thread'de çözülüyordu; `ThresholdBackdrop` giriş zincirinin 12 ekranında,
      `worn == nil` dalı yalnız İLK OTURUMDA. Bellek uyarısı bitmap'i atınca her duvar
      yeniden çözüyordu.
  B — `AmbienceManager.transition` gövdesi tamamen senkron ve ana thread'deydi
      (`isOtherAudioPlaying` XPC + `AVAudioPlayer(contentsOf:)` 413 KB-2,35 MB CAF +
      `prepareToPlay()`); `MainTabView.onChange(of: selectedTab)` her sekme değişiminde
      çağırıyor, coachmark turu sekme sekme yürüyor.

Korunanlar:
  1. `ThresholdBackdrop` `Image("startBG")` zinciri DOĞRUDAN çizmez: `esikKatmani`
     üzerinden ve `EsikGorseli.hazir` yolu var (fallback `Image("startBG")` serbest).
  2. `EsikGorseli`: `isit()` gövdesi arka plan kuyruğunda; AppDelegate açılışta `isit()`,
     bellek uyarısında `birak()` çağırır.
  3. `AmbienceManager.transition`: `AVAudioPlayer(contentsOf:` ve `prepareToPlay()`
     `hazirlikKuyrugu.async` bloğunun İÇİNDE; `activePlayer` ataması `main.async` içinde;
     `activeTrack == track` kimlik kapısı var (bayat hazırlık sesi başlatmaz).

Mutasyon: `esikKatmani` yerine doğrudan `Image("startBG")` ⇒ 1 🔴 · `isit()` çağrısı
silinir ⇒ 2 🔴 · `birak()` silinir ⇒ 2 🔴 · `prepareToPlay()` ana thread'e alınır ⇒ 3 🔴 ·
kimlik kapısı silinir ⇒ 3 🔴.
"""
import re, sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
APP = KOK / "CryptoHighway"
BACKDROP = APP / "View/Auth/ThresholdBackdrop.swift"
ESIK = APP / "View/Auth/EsikGorseli.swift"
DELEGATE = APP / "AppDelegate.swift"
AMB = APP / "Service/AmbienceManager.swift"


def yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    s = re.sub(r"^\s*///.*$", "", s, flags=re.M)
    return re.sub(r"^\s*//.*$", "", s, flags=re.M)


def govde(kaynak: str, imza: str) -> str:
    i = kaynak.find(imza)
    if i < 0:
        return ""
    j = kaynak.find("{", i)
    d, k = 0, j
    while k < len(kaynak):
        if kaynak[k] == "{":
            d += 1
        elif kaynak[k] == "}":
            d -= 1
            if d == 0:
                return kaynak[j : k + 1]
        k += 1
    return kaynak[j:]


def main() -> int:
    for p in (BACKDROP, ESIK, DELEGATE, AMB):
        if not p.exists():
            print(f"🔴 dosya yok: {p.relative_to(KOK)}")
            return 1
    b, e, d, a = (yorumsuz(p.read_text(encoding="utf-8")) for p in (BACKDROP, ESIK, DELEGATE, AMB))
    hata = []

    # 1 — giriş duvarı hazır bitmap yolundan çizer
    if "private var esikKatmani: Image" not in b:
        hata.append("1: ThresholdBackdrop.esikKatmani yok (16 MiB çözme ana thread'e döner)")
    if "EsikGorseli.hazir" not in b:
        hata.append("1: esikKatmani hazır bitmapi okumuyor")
    if not re.search(r"esikKatmani\s*\n?\s*\.resizable\(\)", b):
        hata.append("1: çizim zinciri esikKatmani üzerinden gitmiyor (doğrudan Image(\"startBG\") çiziliyor)")
    # `Image("startBG")` YALNIZ fallback satırında geçebilir (esikKatmani içinde)
    g = govde(b, "private var esikKatmani: Image")
    disarda = b.replace(g, "")
    if 'Image("startBG")' in disarda:
        hata.append("1: Image(\"startBG\") esikKatmani DIŞINDA çiziliyor")

    # 2 — ısıtma arka planda, açılışta; bellek uyarısında bırakma
    gi = govde(e, "static func isit()")
    if "DispatchQueue.global" not in gi or "preparingForDisplay()" not in gi:
        hata.append("2: EsikGorseli.isit() arka planda preparingForDisplay yapmıyor")
    if "static func birak()" not in e:
        hata.append("2: EsikGorseli.birak() yok")
    # ⚠ Kural GÖVDEYE bağlı: `isit()` bellek-uyarısı dalında da geçiyor; dosya
    # genelinde aramak, açılış çağrısı silinse bile yeşil kalırdı (MI2 kaçtı).
    # (imza çok satırlı olabilir → jetondan yakala; `govde` ilk `{`'ten sayar)
    acilis = govde(d, "didFinishLaunchingWithOptions")
    if not acilis:
        hata.append("2: AppDelegate didFinishLaunching gövdesi bulunamadı (vakum)")
    elif "EsikGorseli.isit()" not in acilis:
        hata.append("2: AppDelegate AÇILIŞINDA (didFinishLaunching) EsikGorseli.isit() yok")
    gm = govde(d, "func applicationDidReceiveMemoryWarning")
    if "EsikGorseli.birak()" not in gm:
        hata.append("2: bellek uyarısında EsikGorseli.birak() yok (16 MiB jetsam'a yem)")

    # 3 — ambiyans kurulumu ana thread'de DEĞİL
    gt = govde(a, "func transition(to requested: AmbienceTrack)")
    if not gt:
        hata.append("3: AmbienceManager.transition yok (vakum)")
    else:
        i_kuyruk = gt.find("hazirlikKuyrugu.async")
        i_player = gt.find("AVAudioPlayer(contentsOf:")
        i_prepare = gt.find("prepareToPlay()")
        if i_kuyruk < 0:
            hata.append("3: transition hazırlığı arka plan kuyruğuna almıyor")
        if i_player < 0 or i_prepare < 0:
            hata.append("3: transition player kurulumu bulunamadı (vakum)")
        if i_kuyruk >= 0 and (i_player < i_kuyruk or i_prepare < i_kuyruk):
            hata.append("3: AVAudioPlayer/prepareToPlay ANA THREAD'de (kuyruk bloğundan önce)")
        if "self.activeTrack == track" not in gt:
            hata.append("3: kimlik kapısı yok (bayat hazırlık sesi başlatabilir)")
        i_main = gt.find("DispatchQueue.main.async")
        i_atama = gt.find("self.activePlayer = incoming")
        if i_atama < 0 or i_main < 0 or i_atama < i_main:
            hata.append("3: activePlayer ataması main.async içinde değil")
        if "private static let hazirlikKuyrugu" not in a:
            hata.append("3: hazirlikKuyrugu tanımı yok")
        # 4 (20.42) — track başına TEK kurulum: player önbelleği + bellek uyarısında boşaltma
        if "private var onbellek: [AmbienceTrack: AVAudioPlayer]" not in a:
            hata.append("4: ambiyans player önbelleği yok (her sekme geçişinde yeniden kurulur)")
        if "if let hazir = self.onbellek[track]" not in gt:
            hata.append("4: transition önbelleği okumuyor")
        if "self.onbellek[track] = yeni" not in gt:
            hata.append("4: kurulan player önbelleğe yazılmıyor")
        if "func onbellegiBosalt()" not in a:
            hata.append("4: onbellegiBosalt() yok (bellek baskısında 7 CAF tutulur)")
        if "AmbienceManager.shared.onbellegiBosalt()" not in gm:
            hata.append("4: bellek uyarısında ambiyans önbelleği boşaltılmıyor")

    if hata:
        print(f"🔴 İLK OTURUM YÜKÜ NÖBETİ: {len(hata)} ihlal")
        for h in hata:
            print("   ✕ " + h)
        return 1
    print("✅ İLK OTURUM YÜKÜ NÖBETİ TEMİZ — eşik bitmapi arka planda · bellek uyarısında bırakılır · ambiyans kurulumu ana thread'de değil")
    return 0


if __name__ == "__main__":
    sys.exit(main())

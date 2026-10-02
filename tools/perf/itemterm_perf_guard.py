#!/usr/bin/env python3
"""
ITEM TERMINAL PERF NÖBETİ — zemin efektleri ana thread'e geri dönemez
(2026-10-02, iOS Item Terminal perf onarımı; dal `sk-itemterm-perf`)

═══ KAPATILAN KUSUR (ölçüldü) ══════════════════════════════════════════
iOS-5 elle doğrulama (Time Profiler, sim): Item Terminal ana thread
OFFERS 138 · COINS 112 · Kasa 84–93 ms/s; Fun › Terminal 13. `sample`
çağrı ağacı (OFFERS, 15 s) ana thread'in meşgul payını ikiye böldü:
  • ~%53 `ViewGraphDisplayLink` tiki → `ChwWarpEmblem`in
    `TimelineView(.animation)`ı her ekran karesinde görünüm grafiğini
    uyandırıyor, kök yerleşimi + display list yeniden kuruluyordu.
  • ~%46 `CA::Transaction::commit` → `RBLayer display` →
    `_MTLCommandBuffer waitUntilScheduled` + `SurfacePool::wait_image_queue`:
    `LivingGlassLayer`ın `Rectangle().fill(ShaderLibrary…)` yolu (RenderBox)
    her tikte shader'ı ANA THREAD'de kodlayıp GPU planlamasını bekliyordu.
Onarım efekti değiştirmedi: halkalar Core Animation'da döner
(`CABasicAnimation transform.rotation.z`, 82°/s, flip + içine-giriş aynen);
zemin AYNI `livingGlass` shader'ıyla `CAMetalLayer` üstünde, kendi arka
iş parçacığında çizilir (`LivingGlassMetalView`).

═══ YASALAR ════════════════════════════════════════════════════════════
Y1 `ChwWarpEmblem` gövdesinde `TimelineView(` YOK; dönüş
   `CABasicAnimation(keyPath: "transform.rotation.z")` ile kurulur.
Y2 `LivingGlassLayer` gövdesinde `ShaderLibrary.livingGlass(` YOK (RenderBox
   yolu); gövde `LivingGlassMetalBridge` kullanır.
Y3 `LivingGlass.metal`: `livingGlass` imzası (position, bounds, time,
   energy, breath, tint, tint2) DEĞİŞMEDİ ve `lg_fragment` onu çağırır
   (shader tek, iki yol yok).
Y4 `LivingGlassMetalView`: çizim kendi `Thread`inde (`CADisplayLink`
   arka runloop'a eklenir), tavan `min(30, maxFPS)` (eski kanon), duraklama
   tek statik kare (`staticFrameDrawn`), ana thread çizimi beklemez
   (`waitUntilScheduled`/`waitUntilCompleted` YOK).
Y5 Amblem sayıları aynen: spinSpeed 82 · decayTau 0.22 · dedup 0.05 ·
   momentum +0.42 (tavan 1.0) · opaklık 0.14 + 0.24·energy + 0.34·depth.
Y6 Amblem sinyalleri bağlı: `.chwRingFlip` ve `.chwWarpPulse` gözlenir,
   `GlobalTapMonitor.shared.install()` çağrılır; Frame Rate Limit bağı
   (`preferredFrameRateRange`) hem amblemde hem zeminde var.
Y7 `TimerProgressView` (TerminalCashCardInfo'nun 5 sn geri sayım halkası)
   `TimelineView(` kullanmaz; halka `CABasicAnimation(keyPath: "strokeEnd")`
   ile doğrusal iner, 12'den başlar (−π/2), iz opaklığı 0.2 aynen.
Y0 VAKUM: dosyalar ve `ChwWarpEmblem`/`LivingGlassLayer` gövdeleri bulunur;
   bulunamazsa "ihlal yok" DEĞİL, kırmızı.

Yorumlar ve string gövdeleri maskelenir (yorumdaki `TimelineView` sayılmaz).
Çıkış: 0 yeşil · 1 kırmızı.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
CHAMBER = UYG / "Components" / "LFAGame" / "FocusChamberEnvironment.swift"
GLASS = UYG / "NewComponents" / "Pulse" / "LivingGlassLayer.swift"
METAL_VIEW = UYG / "NewComponents" / "Pulse" / "LivingGlassMetalView.swift"
METAL = UYG / "NewComponents" / "Pulse" / "LivingGlass.metal"
TIMER = UYG / "NewComponents" / "Terminal" / "TimerProgressView.swift"


def maskele(metin: str) -> str:
    """Yorumları ve string gövdelerini boşlukla değiştirir (satır sayısı korunur)."""
    out = []
    i, n = 0, len(metin)
    while i < n:
        c = metin[i]
        if metin.startswith("//", i):
            j = metin.find("\n", i)
            j = n if j < 0 else j
            out.append(" " * (j - i)); i = j
        elif metin.startswith("/*", i):
            j = metin.find("*/", i + 2)
            j = n if j < 0 else j + 2
            out.append(re.sub(r"[^\n]", " ", metin[i:j])); i = j
        elif c == '"':
            j = i + 1
            while j < n and metin[j] != '"':
                j += 2 if metin[j] == "\\" else 1
            j = min(n, j + 1)
            out.append('"' + " " * max(0, j - i - 2) + '"'); i = j
        else:
            out.append(c); i += 1
    return "".join(out)


def govde(kaynak: str, baslik_deseni: str):
    """`baslik_deseni` ile başlayan tipin süslü parantez gövdesini döndürür."""
    m = re.search(baslik_deseni, kaynak)
    if not m:
        return None
    i = kaynak.find("{", m.end())
    if i < 0:
        return None
    derinlik, j = 0, i
    while j < len(kaynak):
        if kaynak[j] == "{":
            derinlik += 1
        elif kaynak[j] == "}":
            derinlik -= 1
            if derinlik == 0:
                return kaynak[i:j + 1]
        j += 1
    return None


def main() -> int:
    ihlaller = []
    for p in (CHAMBER, GLASS, METAL_VIEW, METAL, TIMER):
        if not p.exists():
            print(f"🔴 Y0 VAKUM: {p.relative_to(KOK)} yok — ölçülemedi.")
            return 1

    chamber_ham = CHAMBER.read_text(encoding="utf-8")
    chamber = maskele(chamber_ham)
    glass = maskele(GLASS.read_text(encoding="utf-8"))
    mview = maskele(METAL_VIEW.read_text(encoding="utf-8"))
    metal_ham = METAL.read_text(encoding="utf-8")
    metal = maskele(metal_ham)

    amblem = govde(chamber, r"struct ChwWarpEmblem\s*:\s*View")
    amblem_view = govde(chamber, r"final class ChwWarpEmblemView\s*:\s*UIView")
    glass_govde = govde(glass, r"struct LivingGlassLayer\s*:\s*View")
    if amblem is None or amblem_view is None or glass_govde is None:
        print("🔴 Y0 VAKUM: `ChwWarpEmblem` / `ChwWarpEmblemView` / `LivingGlassLayer` gövdesi bulunamadı — ölçülemedi.")
        return 1
    amblem_hepsi = amblem + amblem_view

    # Y1 — amblem SwiftUI saatinde değil, CA'da döner.
    if "TimelineView(" in amblem_hepsi:
        ihlaller.append("Y1 `ChwWarpEmblem` yine `TimelineView(` kullanıyor — her kare görünüm grafiğini uyandırır.")
    if 'CABasicAnimation(keyPath: "transform.rotation.z")' not in chamber_ham:
        ihlaller.append("Y1 halka dönüşü `CABasicAnimation(keyPath: \"transform.rotation.z\")` ile kurulmuyor.")

    # Y2 — zemin RenderBox yolunda değil.
    if "ShaderLibrary.livingGlass(" in glass_govde or ".fill(ShaderLibrary" in glass_govde:
        ihlaller.append("Y2 `LivingGlassLayer` yine `ShaderLibrary.livingGlass(` (RenderBox, ana thread) çiziyor.")
    if "LivingGlassMetalBridge(" not in glass_govde:
        ihlaller.append("Y2 `LivingGlassLayer` gövdesi `LivingGlassMetalBridge` kullanmıyor.")

    # Y3 — tek shader, imza sabit, fragment onu çağırır.
    imza = re.search(
        r"\[\[\s*stitchable\s*\]\]\s*half4\s+livingGlass\s*\(\s*float2\s+position\s*,\s*float4\s+bounds\s*,"
        r"\s*float\s+time\s*,\s*float\s+energy\s*,\s*float\s+breath\s*,\s*half4\s+tint\s*,\s*half4\s+tint2\s*\)",
        metal_ham)
    if not imza:
        ihlaller.append("Y3 `livingGlass` stitchable imzası (position, bounds, time, energy, breath, tint, tint2) değişmiş.")
    if not re.search(r"fragment\s+half4\s+lg_fragment\s*\(", metal) or "livingGlass(in.position.xy" not in metal_ham:
        ihlaller.append("Y3 `lg_fragment` yok ya da `livingGlass(in.position.xy, …)` çağırmıyor — iki ayrı shader yolu doğar.")
    if metal_ham.count("livingGlass(") < 2:
        ihlaller.append("Y3 `.metal` içinde `livingGlass(` tanım + çağrı bekleniyordu.")

    # Y4 — arka thread çizici, 30 tavanı, duraklama tek kare, bekleme yok.
    if "CADisplayLink(target:" not in mview or "Thread {" not in mview and "Thread(" not in mview:
        ihlaller.append("Y4 `LivingGlassMetalView`: `CADisplayLink` kendi `Thread`inde kurulmuyor.")
    if "min(30, maxFPS)" not in mview:
        ihlaller.append("Y4 zemin tavanı `min(30, maxFPS)` değil (eski `ambientMinInterval(floor: 1/30)` kanonu).")
    if "staticFrameDrawn" not in mview:
        ihlaller.append("Y4 duraklama tek statik kare (`staticFrameDrawn`) yok — duraklatılan zemin ya hiç çizilmez ya da döner.")
    for yasak in ("waitUntilScheduled", "waitUntilCompleted", "DispatchQueue.main.sync"):
        if yasak in mview:
            ihlaller.append(f"Y4 `{yasak}` çiziciye girmiş — ana thread/GPU beklemesi.")
    if "didEnterBackgroundNotification" not in mview:
        ihlaller.append("Y4 arka planda saat durmuyor (`didEnterBackgroundNotification` yok).")

    # Y5 — amblem sayıları.
    sayilar = {
        "spinSpeed: Double = 82": "spinSpeed 82°/s",
        "decayTau: Double = 0.22": "decayTau 0.22 s",
        "> 0.05": "dedup 50 ms",
        "cur + 0.42": "momentum +0.42",
        "min(1.0, cur": "momentum tavanı 1.0",
        "0.14 + 0.24 * energy": "taban opaklık 0.14 + 0.24·energy",
        "0.34 * momentum": "derinlik 0.34·depth",
    }
    for metin, ad in sayilar.items():
        if metin not in amblem_hepsi:
            ihlaller.append(f"Y5 amblem sayısı kaymış: {ad} (`{metin}`) yok.")

    # Y6 — sinyaller + Frame Rate Limit bağı.
    for sinyal in ("forName: .chwRingFlip,", "forName: .chwWarpPulse,"):
        if sinyal not in amblem_hepsi:
            ihlaller.append(f"Y6 amblem `{sinyal}` sinyalini gözlemiyor — tap yön çevirmez.")
    if "GlobalTapMonitor.shared.install()" not in amblem_hepsi:
        ihlaller.append("Y6 `GlobalTapMonitor.shared.install()` çağrılmıyor — global tap gözlemcisi kurulmaz.")
    if "preferredFrameRateRange" not in amblem_hepsi:
        ihlaller.append("Y6 amblemde Frame Rate Limit bağı (`preferredFrameRateRange`) yok.")
    if "preferredFrameRateRange" not in mview:
        ihlaller.append("Y6 zeminde Frame Rate Limit bağı (`preferredFrameRateRange`) yok.")

    # Y7 — geri sayım halkası CA'da.
    timer_ham = TIMER.read_text(encoding="utf-8")
    timer = maskele(timer_ham)
    if "TimelineView(" in timer:
        ihlaller.append("Y7 `TimerProgressView` yine `TimelineView(` — 30 Hz tik kök yerleşimini yeniden kurar.")
    if 'CABasicAnimation(keyPath: "strokeEnd")' not in timer_ham:
        ihlaller.append("Y7 halka `CABasicAnimation(keyPath: \"strokeEnd\")` ile inmiyor.")
    if "CATransform3DMakeRotation(-.pi / 2" not in timer_ham:
        ihlaller.append("Y7 halka 12'den başlamıyor (−π/2 dönüşü yok; eski `.rotationEffect(.degrees(-90))`).")
    if "withAlphaComponent(0.2 *" not in timer_ham:
        ihlaller.append("Y7 iz opaklığı 0.2 değil (eski `color.opacity(0.2)`).")
    if "CAMediaTimingFunction(name: .linear)" not in timer_ham:
        ihlaller.append("Y7 halka doğrusal inmiyor (eski formül `1 − elapsed/duration` doğrusaldı).")

    if ihlaller:
        print(f"🔴 ITEM TERMINAL PERF İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"  ✕ {i}")
        print("\n  Dayanak: Time Profiler + `sample` (OFFERS, sim) — DURUM.md › 2026-10-02 · iOS Item Terminal perf.")
        return 1

    print(
        "✅ ITEM TERMINAL PERF TEMİZ: amblem CA'da (TimelineView 0) · zemin CAMetalLayer arka thread "
        f"(tavan min(30, maxFPS)) · shader imzası tek · amblem sayıları {len(sayilar)}/{len(sayilar)} · "
        "sinyal 2/2 · Frame Rate Limit bağı 2/2 · geri sayım halkası CA'da (TimelineView 0)"
    )
    return 0


sys.exit(main())

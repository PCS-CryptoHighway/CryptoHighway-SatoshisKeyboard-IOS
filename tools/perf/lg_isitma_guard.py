#!/usr/bin/env python3
"""
LIVING GLASS PIPELINE ÖN-ISITMA NÖBETİ — Metal derlemesi ana thread'e geri dönemez
(2026-10-16, iOS Blok 355 · Ö2-a; dal `sk-ios-ilk-355`)

═══ KAPATILAN KUSUR (ölçüldü, Blok 301 System Trace) ══════════════════
Pro dünyasına ilk dokunuşta hang 519–623 ms; bekleyen %42–46'nın %80–85'i
TEK yer: `LivingGlassRenderer.init()` her görünüm için `makeDefaultLibrary`
+ `makeFunction` ×2 + `makeRenderPipelineState(descriptor:)` SENKRON, ana
thread'de → `MTLCompilerScheduler::buildRequest` → `kevent_id` 191–224 ms
(4/4 koşu-dil). Çözüm: pipeline paylaşılan tekilde (`LivingGlassPipeline`),
uygulama açılışından sonra ARKA iş parçacığında BİR kez derlenir
(`isit()`, `AppCoordinator.handleDataFinished`); görünüm hazırı alır;
hazır değilse eski davranış (çağıranın thread'inde derlenir). Görsel fark
yok, yükleme göstergesi yok, shader ve descriptor aynen.

═══ YASALAR ════════════════════════════════════════════════════════════
Y1 Ana thread'de senkron derleme 0: `LivingGlassMetalView.swift`te
   `makeRenderPipelineState(` TEK yerde ve o yer `LivingGlassPipeline.derle()`
   gövdesi; `LivingGlassRenderer` gövdesinde `makeRenderPipelineState(` ·
   `makeDefaultLibrary(` · `makeFunction(` 0; `LivingGlassRenderer.init()`
   pipeline'ı `LivingGlassPipeline.shared` + `.pipelineState()`tan alır.
Y2 Derleme tek kez: `static let shared` + `private init()`;
   `pipelineState()` gövdesinde kilit (`lock.lock()`) derlemeden önce
   alınır ve hazır varsa derlenmez (`if let s = state { return s }`
   `state = derle()`den önce).
Y3 Isıtma arkada: `isit()` gövdesi `DispatchQueue.global(` ile
   `pipelineState()` çağırır; `DispatchQueue.main`, `.sync(`, `wait` yok.
Y4 Çağrı noktası tek: `LivingGlassPipeline.shared.isit()` uygulama
   ağacında TAM 1 kez, `AppCoordinator.handleDataFinished()` gövdesinde;
   aynı gövde `isDataFetchFinished = true` ve `checkAndNavigate()`
   taşımaya devam eder (davranış aynen).
Y5 Descriptor aynen + stitchable bağlı: `derle()` gövdesi `makeDefaultLibrary()` ·
   `"lg_vertex"` · `"lg_fragment"` · `"livingGlass"` · `.bgra8Unorm` ·
   `isBlendingEnabled = false` · `MTLLinkedFunctions()` ·
   `fragmentLinkedFunctions = ` taşır (bağlanmazsa derleme "unresolved visible
   function reference: livingGlass" ile düşer; 10-02'den 355'e dek öyleydi).
Y6 Görünüm/yükleme göstergesi yok: `LivingGlassPipeline` gövdesinde
   `ProgressView` · `onAppear` · `.task` · `UIView` · `Text(` · `View {` 0;
   `LivingGlassMetalBridge.makeUIView` aynen (`LivingGlassMetalView(frame: .zero)`
   + `v.apply(params)`).
Y7 DEBUG sayaç: `derle()` gövdesinde `#if DEBUG` altında `derlemeSayisi += 1`.
Y8 Ölçüm aracı yerinde: `scripts/kaydirma-olc.sh` `SK_IZ_MODU` sistem kipi
   `'System Call Trace'` kaydeder; `scripts/sistem-izi-oku.py`
   `def sistem_cagrilari` + `def thread_durumlari` taşır.
Y0 VAKUM: dosyalar bulunur; bulunamazsa kırmızı.
Yorumlar ve string gövdeleri maskelenir (yorumdaki çağrı sayılmaz; Y5
literal adları ham metinden okunur).
Çıkış: 0 yeşil · 1 kırmızı.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
MV = KAYNAK / "NewComponents" / "Pulse" / "LivingGlassMetalView.swift"
AC = KAYNAK / "Coordinators" / "AppCoordinator.swift"
OLC = KOK / "scripts" / "kaydirma-olc.sh"
OKU = KOK / "scripts" / "sistem-izi-oku.py"


def maskele(metin: str) -> str:
    """Yorumları ve string gövdelerini boşlukla değiştirir (uzunluk korunur)."""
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


def blok_araligi(kaynak: str, i: int):
    """`i` konumundaki `{` ile başlayan süslü gövdenin [i, j] aralığı."""
    derinlik, j = 0, i
    while j < len(kaynak):
        if kaynak[j] == "{":
            derinlik += 1
        elif kaynak[j] == "}":
            derinlik -= 1
            if derinlik == 0:
                return i, j + 1
        j += 1
    return None


def govde_araligi(kaynak: str, baslik_deseni: str, bas: int = 0, son=None):
    son = len(kaynak) if son is None else son
    m = re.compile(baslik_deseni).search(kaynak, bas, son)
    if not m:
        return None
    i = kaynak.find("{", m.end(), son)
    return None if i < 0 else blok_araligi(kaynak, i)


def main() -> int:
    ihlaller = []
    for p in (MV, AC, OLC, OKU):
        if not p.exists():
            print(f"🔴 Y0 VAKUM: {p.relative_to(KOK)} yok — ölçülemedi.")
            return 1

    ham = MV.read_text(encoding="utf-8")
    mv = maskele(ham)

    tekil = govde_araligi(mv, r"\bfinal class LivingGlassPipeline\b")
    cizici = govde_araligi(mv, r"\bfinal class LivingGlassRenderer\b")
    if tekil is None or cizici is None:
        ihlaller.append("Y1 `LivingGlassPipeline` ya da `LivingGlassRenderer` gövdesi bulunamadı.")
    else:
        ta, tb = tekil
        ca, cb = cizici
        tekil_m = mv[ta:tb]
        cizici_m = mv[ca:cb]
        derle = govde_araligi(mv, r"\bprivate func derle\s*\(\s*\)", ta, tb)
        ps = govde_araligi(mv, r"\bfunc pipelineState\s*\(\s*\)", ta, tb)
        isit = govde_araligi(mv, r"\bfunc isit\s*\(\s*\)", ta, tb)
        cinit = govde_araligi(mv, r"\boverride init\s*\(\s*\)", ca, cb)

        # Y1 — senkron derleme yalnız tekilin derle() gövdesinde.
        toplam = mv.count("makeRenderPipelineState(")
        if toplam != 1:
            ihlaller.append(f"Y1 `makeRenderPipelineState(` dosyada {toplam} kez (tek yer: `LivingGlassPipeline.derle()`).")
        if derle is None:
            ihlaller.append("Y1 `LivingGlassPipeline.derle()` gövdesi yok.")
        elif "makeRenderPipelineState(" not in mv[derle[0]:derle[1]]:
            ihlaller.append("Y1 `makeRenderPipelineState(` `derle()` gövdesinde değil.")
        for parca in ("makeRenderPipelineState(", "makeDefaultLibrary(", "makeFunction("):
            if parca in cizici_m:
                ihlaller.append(f"Y1 `LivingGlassRenderer` gövdesi `{parca}` çağırıyor — derleme görünümün kurulduğu thread'e geri döndü.")
        if cinit is None:
            ihlaller.append("Y1 `LivingGlassRenderer.init()` gövdesi yok.")
        else:
            g = mv[cinit[0]:cinit[1]]
            if "LivingGlassPipeline.shared" not in g or ".pipelineState()" not in g:
                ihlaller.append("Y1 `LivingGlassRenderer.init()` pipeline'ı `LivingGlassPipeline.shared` + `.pipelineState()`tan almıyor.")

        # Y2 — tek kez.
        if not re.search(r"\bstatic let shared\s*=\s*LivingGlassPipeline\(\)", tekil_m):
            ihlaller.append("Y2 `static let shared = LivingGlassPipeline()` yok — tekil değil.")
        if not re.search(r"\bprivate init\s*\(\s*\)", tekil_m):
            ihlaller.append("Y2 `private init()` yok — ikinci örnek kurulabilir.")
        if ps is None:
            ihlaller.append("Y2 `pipelineState()` gövdesi yok.")
        else:
            g = mv[ps[0]:ps[1]]
            k = g.find("lock.lock()")
            h = re.search(r"if let s = state \{.*?return s\b", g, re.S)
            d = g.find("state = derle()")
            if k < 0 or d < 0 or k > d:
                ihlaller.append("Y2 `pipelineState()` kilidi (`lock.lock()`) derlemeden önce almıyor — iki thread iki kez derler.")
            if h is None or d < 0 or h.start() > d:
                ihlaller.append("Y2 `pipelineState()` hazır varsa derlemiyor olmalı (`if let s = state { return s }` `state = derle()`den önce).")

        # Y3 — ısıtma arkada.
        if isit is None:
            ihlaller.append("Y3 `isit()` gövdesi yok.")
        else:
            g = mv[isit[0]:isit[1]]
            if "DispatchQueue.global(" not in g or "pipelineState()" not in g:
                ihlaller.append("Y3 `isit()` arka kuyrukta `pipelineState()` çağırmıyor.")
            for yasak in ("DispatchQueue.main", ".sync(", "wait"):
                if yasak in g:
                    ihlaller.append(f"Y3 `isit()` gövdesinde `{yasak}` — ısıtma ana thread'e/beklemeye döndü.")

        # Y5 — descriptor aynen (literal adlar ham metinden, aynı aralık).
        if derle is not None:
            g_ham = ham[derle[0]:derle[1]]
            for parca in ("makeDefaultLibrary()", '"lg_vertex"', '"lg_fragment"', '"livingGlass"', ".bgra8Unorm",
                          "isBlendingEnabled = false", "MTLLinkedFunctions()", "fragmentLinkedFunctions = "):
                if parca not in g_ham:
                    ihlaller.append(f"Y5 `derle()` gövdesinde `{parca}` yok — pipeline descriptor değişti.")
            # Y7 — DEBUG sayaç.
            g_m = mv[derle[0]:derle[1]]
            s = re.search(r"#if DEBUG\s*\n\s*derlemeSayisi \+= 1\s*\n\s*#endif", g_m)
            if s is None:
                ihlaller.append("Y7 `derle()` gövdesinde `#if DEBUG … derlemeSayisi += 1 … #endif` yok — derleme sayısı kanıtlanamaz.")

        # Y6 — görünüm/yükleme göstergesi yok.
        for yasak in ("ProgressView", "onAppear", ".task", "UIView", "Text(", "View {"):
            if yasak in tekil_m:
                ihlaller.append(f"Y6 `LivingGlassPipeline` gövdesinde `{yasak}` — ısıtma görünüm kuruyor/gösterge çiziyor.")
    kopru = govde_araligi(mv, r"\bfunc makeUIView\s*\(")
    if kopru is None:
        ihlaller.append("Y6 `LivingGlassMetalBridge.makeUIView` yok.")
    else:
        g = mv[kopru[0]:kopru[1]]
        if "LivingGlassMetalView(frame: .zero)" not in g or "v.apply(params)" not in g:
            ihlaller.append("Y6 `makeUIView` `LivingGlassMetalView(frame: .zero)` + `v.apply(params)` değil — görünüm kuruluşu değişti.")

    # Y4 — tek çağrı noktası, handleDataFinished gövdesinde.
    cagri = 0
    for p in sorted(KAYNAK.rglob("*.swift")):
        cagri += maskele(p.read_text(encoding="utf-8", errors="replace")).count("LivingGlassPipeline.shared.isit()")
    if cagri != 1:
        ihlaller.append(f"Y4 `LivingGlassPipeline.shared.isit()` uygulama ağacında {cagri} kez (tam 1: `AppCoordinator.handleDataFinished`).")
    ac = maskele(AC.read_text(encoding="utf-8"))
    hdf = govde_araligi(ac, r"\bprivate func handleDataFinished\s*\(\s*\)")
    if hdf is None:
        ihlaller.append("Y4 `AppCoordinator.handleDataFinished()` gövdesi yok.")
    else:
        g = ac[hdf[0]:hdf[1]]
        for parca in ("LivingGlassPipeline.shared.isit()", "isDataFetchFinished = true", "checkAndNavigate()"):
            if parca not in g:
                ihlaller.append(f"Y4 `handleDataFinished()` gövdesinde `{parca}` yok.")

    # Y8 — ölçüm aracı.
    olc = OLC.read_text(encoding="utf-8")
    if "SK_IZ_MODU" not in olc or "'System Call Trace'" not in olc:
        ihlaller.append("Y8 `scripts/kaydirma-olc.sh` sistem kipinde `'System Call Trace'` kaydetmiyor — bekleme sembolü ölçülemez.")
    oku = OKU.read_text(encoding="utf-8")
    if "def sistem_cagrilari(" not in oku or "def thread_durumlari(" not in oku:
        ihlaller.append("Y8 `scripts/sistem-izi-oku.py` `sistem_cagrilari`/`thread_durumlari` okumuyor.")

    if ihlaller:
        print(f"🔴 LIVING GLASS ISITMA İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"  ✕ {i}")
        print("\n  Dayanak: Blok 301 System Trace (sim) — Pro hang'inde 191–224 ms `buildRequest`; DURUM.md › Blok 355.")
        return 1
    print("✅ LIVING GLASS ISITMA TEMİZ: `makeRenderPipelineState(` 1/1 yerde (`LivingGlassPipeline.derle()`), "
          "çizici gövdesinde 0 · tekil + kilit + hazırı kullanır · `isit()` arka kuyruk · "
          f"çağrı noktası {cagri}/1 (`handleDataFinished`) · descriptor 8/8 parça · DEBUG sayaç · "
          "köprü aynen · ölçüm aracı sistem kipi · 8 yasa")
    return 0


sys.exit(main())

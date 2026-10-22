#!/usr/bin/env python3
"""
Ö2-b ISITMA PROTOTİPİ NÖBETİ — ölçüm prototipi ürüne sızamaz, görünmez host görünür olamaz
(2026-10-16, iOS Blok 356 · K2; dal `sk-ios-ilk-356`)

═══ KONU ═══════════════════════════════════════════════════════════════
`CryptoHighway/SK/Kabuk/SKIsitmaPrototipi.swift` Pro + ACTIVITY tip kümesini
açılıştan sonra GÖRÜNMEZ bir `UIHostingController`da bir kez kurar ve
DEBUG sayaçla yan etkileri sayar (mimari not §3 Ö2-b). Bu bir ÖLÇÜM
prototipidir: Release'te derlenmez; DEBUG'da varsayılan kapalıdır; ürün
davranışı değişmez. Nöbet bunu yapısal olarak tutar.

═══ YASALAR ════════════════════════════════════════════════════════════
Y1 Prototip dosyası baştan sona `#if DEBUG || SK_ISITMA_OLCUM` … `#endif`
   içindedir (ilk kod satırı koşul, son kod satırı `#endif`).
Y2 Prototipe her atıf (`SKIsitmaSayaci` · `SKIsitmaPrototipi`) prototip
   dosyası dışında YALNIZ `#if DEBUG || SK_ISITMA_OLCUM` bloğu içindedir.
Y3 `SK_ISITMA_OLCUM` `project.pbxproj`da ve hiçbir `.xcconfig`te YOK —
   ölçüm bayrağı yalnız xcodebuild satırıyla verilir; Release varsayılanı
   kapalı.
Y4 DEBUG'da varsayılan KAPALI: `kip` kapanışının `#else` dalı
   `"-sk_isitma_prototip"` argümanına bakar ve yoksa `.kapali` döner;
   `planla` `kip != .kapali` ile başlar ve `planlandi` ile tek atımdır.
Y5 Host GÖRÜNMEZ: prototip dosyasında `addSubview(` · `rootViewController =`
   · `makeKeyAndVisible` · `UIWindow(` · `present(` · `addChild(` 0;
   `hostlar.removeAll()` ile ağaç bırakılır.
Y6 Her şey gerçek: `planla(` yalnız `AppCoordinator.startMainFlow` gövdesinde
   çağrılır ve kapanışı `ortakOrtam(` zincirini kullanır; ağaç
   `SKDunyaKoku(dunya: .pro` ve `destinationView(for: .activity)` +
   `SKItilenKabuk(dunya: .pro)` ile kurulur (sahte VM/router yok).
Y7 Sayaç yuvaları yerinde: `APIClient.send` gövdesinde `say(.ag` ·
   `SKKokYanEtkileri.kokGorundu` gövdesinde `say(.kokGorundu` ·
   `FunnelTelemetry.emit` gövdesinde `say(.telemetry` ·
   `askForPermission` gövdesinde `say(.pushIzni`; prob `onAppear` · `.task`
   · `onDisappear` sayar; `Tur` sekiz hâl taşır.
Y8 Ürün yolu aynen: `handleDataFinished` gövdesi `isDataFetchFinished = true`
   + `LivingGlassPipeline.shared.isit()` + `checkAndNavigate()` taşır;
   `startMainFlow`da kök kurulumu (`window.rootViewController = hosting`)
   prototip çağrısından ÖNCE gelir.
Y0 VAKUM: dosyalar bulunur; bulunamazsa kırmızı.
Yorumlar ve string gövdeleri maskelenir; Y7 literal adları ham metinden.
Çıkış: 0 yeşil · 1 kırmızı.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
PR = KAYNAK / "SK" / "Kabuk" / "SKIsitmaPrototipi.swift"
AC = KAYNAK / "Coordinators" / "AppCoordinator.swift"
API = KAYNAK / "Service" / "Core" / "APIClient.swift"
KK = KAYNAK / "SK" / "Kabuk" / "SKKokKatmani.swift"
FT = KAYNAK / "Service" / "FunnelTelemetry.swift"
ND = KAYNAK / "ViewModel" / "Notifications" / "NotificationsDevicesViewModel.swift"
PBX = KOK / "CryptoHighway.xcodeproj" / "project.pbxproj"
KOSUL = "#if DEBUG || SK_ISITMA_OLCUM"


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
            j = min(j + 1, n)
            out.append('"' + " " * max(0, j - i - 2) + ('"' if j - i >= 2 else "")); i = j
        else:
            out.append(c); i += 1
    return "".join(out)


def govde_araligi(metin: str, imza: str):
    m = re.search(imza, metin)
    if not m:
        return None
    i = metin.find("{", m.end())
    if i < 0:
        return None
    derinlik, j = 0, i
    while j < len(metin):
        if metin[j] == "{":
            derinlik += 1
        elif metin[j] == "}":
            derinlik -= 1
            if derinlik == 0:
                return (i, j + 1)
        j += 1
    return None


def kosul_disi_atiflar(metin: str):
    """`KOSUL` bloğu dışında kalan prototip atıflarının satır numaraları."""
    disi = []
    yigin = []  # her `#if` için True = bizim koşul
    for no, satir in enumerate(metin.splitlines(), 1):
        s = satir.strip()
        if s.startswith("#if "):
            yigin.append(s == KOSUL)
        elif s.startswith("#elseif") or s.startswith("#else"):
            if yigin:
                yigin[-1] = False
        elif s.startswith("#endif"):
            if yigin:
                yigin.pop()
        elif ("SKIsitmaSayaci" in s or "SKIsitmaPrototipi" in s) and not any(yigin):
            disi.append(no)
    return disi


def main() -> int:
    ihlaller = []
    for p in (PR, AC, API, KK, FT, ND, PBX):
        if not p.exists():
            ihlaller.append(f"Y0 VAKUM: {p.relative_to(KOK)} yok.")
    if ihlaller:
        print("🔴 ISITMA PROTOTİPİ VAKUM\n" + "\n".join("  ✕ " + i for i in ihlaller)); return 1

    ham = PR.read_text(encoding="utf-8")
    pr = maskele(ham)
    kod = [s.strip() for s in pr.splitlines() if s.strip()]
    if not kod or kod[0] != KOSUL or kod[-1] != "#endif":
        ihlaller.append(f"Y1 prototip dosyası baştan sona `{KOSUL}` … `#endif` içinde değil.")

    # Y2 — dışarıdaki atıflar koşul altında.
    for p in sorted(KAYNAK.rglob("*.swift")):
        if p == PR:
            continue
        m = maskele(p.read_text(encoding="utf-8", errors="replace"))
        if "SKIsitma" not in m:
            continue
        disi = kosul_disi_atiflar(m)
        if disi:
            ihlaller.append(f"Y2 {p.relative_to(KOK)} satır {disi}: prototip atıfı `{KOSUL}` dışında.")

    # Y3 — bayrak projede yok.
    if "SK_ISITMA_OLCUM" in PBX.read_text(encoding="utf-8", errors="replace"):
        ihlaller.append("Y3 `SK_ISITMA_OLCUM` project.pbxproj'da — ölçüm bayrağı ürün derlemesine girmiş.")
    for x in KOK.rglob("*.xcconfig"):
        if "SK_ISITMA_OLCUM" in x.read_text(encoding="utf-8", errors="replace"):
            ihlaller.append(f"Y3 `SK_ISITMA_OLCUM` {x.relative_to(KOK)} içinde.")

    # Y4 — varsayılan kapalı + tek atım.
    kip = govde_araligi(pr, r"static let kip: SKIsitmaKipi = ")
    if kip is None:
        ihlaller.append("Y4 `kip` kapanışı yok.")
    else:
        g_ham = ham[kip[0]:kip[1]]
        if "#else" not in g_ham:
            ihlaller.append("Y4 `kip` kapanışında `#else` (DEBUG dalı) yok.")
        else:
            dal = g_ham[g_ham.find("#else"):]
            if '"-sk_isitma_prototip"' not in dal or ".kapali" not in dal:
                ihlaller.append("Y4 DEBUG dalı `-sk_isitma_prototip` yoksa `.kapali` dönmüyor — varsayılan açık.")
    pl = govde_araligi(pr, r"static func planla\(")
    if pl is None:
        ihlaller.append("Y4 `planla(` yok.")
    else:
        g = pr[pl[0]:pl[1]]
        if "kip != .kapali" not in g or "!planlandi" not in g or "planlandi = true" not in g:
            ihlaller.append("Y4 `planla` `kip != .kapali` + `planlandi` tek-atım kapısı taşımıyor.")

    # Y5 — görünmez host.
    for yasak in ("addSubview(", "rootViewController =", "makeKeyAndVisible", "UIWindow(", "present(", "addChild("):
        if yasak in pr:
            ihlaller.append(f"Y5 prototip dosyasında `{yasak}` — host görünür olabilir.")
    if "hostlar.removeAll()" not in pr:
        ihlaller.append("Y5 ağaç bırakılmıyor (`hostlar.removeAll()` yok).")

    # Y6 — gerçek ortam, tek çağrı noktası.
    ac = maskele(AC.read_text(encoding="utf-8"))
    cagri = 0
    for p in sorted(KAYNAK.rglob("*.swift")):
        if p == PR:
            continue
        cagri += maskele(p.read_text(encoding="utf-8", errors="replace")).count("SKIsitmaPrototipi.planla(")
    if cagri != 1:
        ihlaller.append(f"Y6 `SKIsitmaPrototipi.planla(` uygulama ağacında {cagri} kez (tam 1: `startMainFlow`).")
    smf = govde_araligi(ac, r"\bprivate func startMainFlow\s*\(\s*\)")
    if smf is None:
        ihlaller.append("Y6 `startMainFlow()` gövdesi yok.")
    else:
        g = ac[smf[0]:smf[1]]
        i_pl = g.find("SKIsitmaPrototipi.planla(")
        if i_pl < 0:
            ihlaller.append("Y6 `planla(` `startMainFlow` gövdesinde değil.")
        else:
            if "ortakOrtam(" not in g[i_pl:]:
                ihlaller.append("Y6 `planla` kapanışı `ortakOrtam(` zincirini kullanmıyor (sahte ortam).")
            i_kok = g.find("window.rootViewController = hosting")
            if i_kok < 0 or i_kok > i_pl:
                ihlaller.append("Y8 gerçek kök kurulumu prototip çağrısından önce değil.")
    for parca in ("SKDunyaKoku(dunya: .pro", "destinationView(for: .activity)", "SKItilenKabuk(dunya: .pro)"):
        if parca not in pr:
            ihlaller.append(f"Y6 ağaç `{parca}` ile kurulmuyor — gerçek yolun aynısı değil.")

    # Y7 — yuvalar.
    def yuva(dosya, imza, parca, ad):
        m = maskele(dosya.read_text(encoding="utf-8"))
        g = govde_araligi(m, imza)
        if g is None:
            ihlaller.append(f"Y7 {ad} gövdesi yok."); return
        if parca not in m[g[0]:g[1]]:
            ihlaller.append(f"Y7 {ad} gövdesinde `{parca}` yok — yuva sökülmüş.")
    yuva(API, r"func send<RequestBody: Encodable, ResponseBody: Decodable>\(", "say(.ag", "`APIClient.send`")
    yuva(KK, r"static func kokGorundu\(router: MainFlowRouter\)", "say(.kokGorundu", "`kokGorundu`")
    yuva(FT, r"func emit\(_ event: FunnelEvent", "say(.telemetry", "`FunnelTelemetry.emit`")
    yuva(ND, r"private func askForPermission\(\)", "say(.pushIzni", "`askForPermission`")
    prob = govde_araligi(pr, r"struct SKIsitmaProbu<")
    if prob is None:
        ihlaller.append("Y7 `SKIsitmaProbu` yok.")
    else:
        g = pr[prob[0]:prob[1]]
        for parca in (".onAppear {", ".task {", ".onDisappear {", "say(.govde"):
            if parca not in g:
                ihlaller.append(f"Y7 prob `{parca}` saymıyor.")
    for hal in ("govde", "onAppear", "task", "onDisappear", "ag", "kokGorundu", "pushIzni", "telemetry"):
        if not re.search(r"\bcase\b[^\n]*\b" + hal + r"\b", pr):
            ihlaller.append(f"Y7 `Tur` `{hal}` hâlini taşımıyor.")

    # Y8 — ürün yolu.
    hdf = govde_araligi(ac, r"\bprivate func handleDataFinished\s*\(\s*\)")
    if hdf is None:
        ihlaller.append("Y8 `handleDataFinished()` yok.")
    else:
        g = ac[hdf[0]:hdf[1]]
        for parca in ("isDataFetchFinished = true", "LivingGlassPipeline.shared.isit()", "checkAndNavigate()"):
            if parca not in g:
                ihlaller.append(f"Y8 `handleDataFinished()` gövdesinde `{parca}` yok.")

    if ihlaller:
        print(f"🔴 ISITMA PROTOTİPİ İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"  ✕ {i}")
        print("\n  Dayanak: mimari not §3 Ö2-b — sayaç 0 ölçülmeden ürün koduna girmez; DURUM.md › Blok 356.")
        return 1
    print("✅ ISITMA PROTOTİPİ TEMİZ: dosya tümüyle DEBUG||SK_ISITMA_OLCUM altında · dış atıflar koşullu · "
          "bayrak pbxproj'da yok · DEBUG varsayılan kapalı + tek atım · host görünmez + bırakılır · "
          f"çağrı noktası {cagri}/1 (`startMainFlow`, `ortakOrtam`) · ağaç gerçek yol (Pro + Activity) · "
          "4 yuva + prob 3 olay + 8 hâl · ürün yolu aynen · 8 yasa")
    return 0


sys.exit(main())

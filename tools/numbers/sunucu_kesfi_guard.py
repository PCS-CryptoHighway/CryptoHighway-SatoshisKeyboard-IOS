#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
SUNUCU KEŞFİ NÖBETİ — TestFlight yerel sunucuyu servis türüyle bulur, IP tek
kaynakta, makine adı hiçbir yerde (2026-09-28, dal `sk-bonjour`)

═══ NEDEN VAR ════════════════════════════════════════════════════════════════
TF 2001–2008 Mac'in o günkü Wi-Fi adresini ikiliye gömdü; modem adresi başka
cihaza verince telefondaki build OFFLINE açıldı (ORKESTRA-ARSIV 09-24 10:1x).
Çare Bonjour servis keşfi: sunucu `_skgame._tcp` + "SK Dev Server" yayınlar,
uygulama türü arar ve IP'ye çözer. Kural: `….local` makine adı YASAK (Mac adı
kişisel ad taşıyabilir → ikiliye girer); gömülü IP yalnız YEDEK ve tek kaynakta.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  K1 TEK KAYNAK — `forInfoDictionaryKey: "SKAPIBase"` Swift'te TEK yerde
                  (`APIConfig.gomuluAdres`); Swift · Info.plist · pbxproj · keşif
                  betiklerinde IPv4 SAYI DİZGESİ yok (IP yalnız derleme anında
                  ortamdan gelir).
  K2 AD YOK     — `<ad>.local` biçimli makine adı Swift · Info.plist · pbxproj ·
                  `testflight.sh` · `yerel-api-adresi.sh` · `api-kapisi.sh` kod
                  satırlarında yok (yorumlar sayılmaz).
  K3 PLIST      — `NSLocalNetworkUsageDescription` dolu · `NSBonjourServices`
                  yalnız servis türü · `SKBonjourKesfi = $(SK_BONJOUR_KESFI)` ·
                  pbxproj'ta `SK_BONJOUR_KESFI` Debug YES, Release NO (App Store
                  derlemesi yerel ağı ARAMAZ).
  K4 SÖZLEŞME   — Server `src/core/process/bonjour-yayini.ts` tür ve ad sabitleri
                  plist türüne ve `SKSunucuKesfiKurali.servisAdi`na birebir eşit.
  K5 BAĞLANTI   — `APIConfig.adres` = `SKSunucuKesfiKurali.etkin(kesif:
                  SKSunucuKesfi.shared.bulunan, gomulu: gomuluAdres)` · AppDelegate
                  `baslat()` · AppCoordinator ilk ağ çağrısı (`SessionManager.start`)
                  `bekle` kapısında · `NWBrowser(` yalnız `SKSunucuKesfi.swift`te.
  K6 GÜVENLİK   — çözüm IPv4'e zorlanır (`ip.version = .v4`), URL yalnız
                  `SKSunucuKesfiKurali.adres(` ile (özel ağ süzgeci) kurulur; uç
                  ADINDAN (`.name`) URL kurulmaz.
  K7 TESTFLIGHT — `testflight.sh` arşive `SK_BONJOUR_KESFI=YES` verir ve arşivin
                  `SKBonjourKesfi`ini doğrular.
  T  TABLO      — `SKSunucuKesfiKurali.swift` + `sunucu_kesfi_probe.swift` swiftc
                  ile derlenip KOŞAR (≥ 30 iddia, 0 düşen).
⚠ ÖLÇÜLEMEDİ ≠ TEMİZ: swiftc ya da sunucu deposu yoksa 2 döner.
Mutasyon: `python3 tools/numbers/sunucu_kesfi_mutasyon.py`.
"""
from __future__ import annotations

import os
import plistlib
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from kaynak import yorumsuz  # noqa: E402

UYG = KOK / "CryptoHighway"
CORE = UYG / "Service/Core"
KURAL = CORE / "SKSunucuKesfiKurali.swift"
KESIF = CORE / "SKSunucuKesfi.swift"
APICLIENT = CORE / "APIClient.swift"
APPDELEGATE = UYG / "AppDelegate.swift"
KOORDINATOR = UYG / "Coordinators/AppCoordinator.swift"
PLIST = UYG / "Info.plist"
PBX = KOK / "CryptoHighway.xcodeproj/project.pbxproj"
TF = KOK / "scripts/testflight.sh"
BETIKLER = [TF, KOK / "scripts/yerel-api-adresi.sh", KOK / "scripts/api-kapisi.sh"]
PROBE = Path(__file__).resolve().parent / "sunucu_kesfi_probe.swift"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

IPV4_DIZGE = re.compile(r'"[^"\n]*\b(?:\d{1,3}\.){3}\d{1,3}\b[^"\n]*"')
IPV4_CIPLAK = re.compile(r"\b(?:\d{1,3}\.){3}\d{1,3}\b")
MAKINE_ADI = re.compile(r"\b[a-z0-9][a-z0-9-]*\.local\b", re.I)
TUR = re.compile(r"^_[a-z0-9-]{1,15}\._tcp$")


def sunucu_kok() -> Path | None:
    r = subprocess.run(["bash", str(KOK / "tools/ortak/sunucu_koprusu.sh"), "--yol"],
                       capture_output=True, text=True, cwd=KOK)
    yol = r.stdout.strip()
    return Path(yol) if r.returncode == 0 and yol and Path(yol).is_dir() else None


def sh_kod(t: str) -> str:
    """Kabuk betiğinin yorum satırlarını atar (tam satır `#`)."""
    return "\n".join(l for l in t.splitlines() if not l.lstrip().startswith("#"))


def govde(t: str, imza: str) -> str | None:
    i = t.find(imza)
    if i < 0:
        return None
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[j:k + 1]
    return None


def tablo_kos() -> tuple[bool | None, str]:
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-kesif-") as d:
        cikti = Path(d) / "probe"
        try:
            derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(KURAL), str(PROBE), "-o", str(cikti)],
                                   capture_output=True, text=True, env=env, timeout=300)
        except (OSError, subprocess.TimeoutExpired) as e:
            return None, f"swiftc koşulamadı: {e}"
        if derle.returncode != 0:
            hata = [l for l in derle.stderr.splitlines() if "error:" in l]
            return False, "derlenmedi: " + ((hata or derle.stderr.strip().splitlines() or ["?"])[0])
        kos = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=120)
    m = re.search(r"IDDIA (\d+) DUSEN (\d+)", kos.stdout)
    if kos.returncode != 0 or not m or m.group(2) != "0" or int(m.group(1)) < 30:
        dusen = [l.strip() for l in kos.stdout.splitlines() if l.strip().startswith("✕")]
        return False, f"tablo düştü (çıkış {kos.returncode}): " + ("; ".join(dusen[:4]) or kos.stdout[-200:])
    return True, f"{m.group(1)} iddia"


def main() -> int:
    for p in (KURAL, KESIF, APICLIENT, APPDELEGATE, KOORDINATOR, PLIST, PBX, TF, PROBE):
        if not p.is_file():
            print(f"🔴 ÖLÇÜLEMEDİ: {p.relative_to(KOK)} yok")
            return 2
    sunucu = sunucu_kok()
    yayin = sunucu / "src/core/process/bonjour-yayini.ts" if sunucu else None
    if not yayin or not yayin.is_file():
        print(f"🔴 ÖLÇÜLEMEDİ: sunucu `bonjour-yayini.ts` okunamadı ({yayin or 'sunucu kökü yok'})")
        return 2

    k: list[str] = []
    olcum = 0
    swiftler = sorted(UYG.rglob("*.swift"))
    kodlar = {f: yorumsuz(f.read_text(encoding="utf-8", errors="ignore")) for f in swiftler}

    # K1 — tek kaynak
    okuyan = [f for f, t in kodlar.items() if re.search(r'forInfoDictionaryKey:\s*"SKAPIBase"', t)]
    olcum += len(kodlar)
    if [f.name for f in okuyan] != ["APIClient.swift"]:
        k.append(f"K1 TEK KAYNAK: `SKAPIBase` okuyan dosyalar {[str(f.relative_to(KOK)) for f in okuyan]} — yalnız APIClient.swift")
    else:
        g = govde(kodlar[APICLIENT], "static let gomuluAdres")
        if not g or 'forInfoDictionaryKey: "SKAPIBase"' not in g:
            k.append("K1 TEK KAYNAK: `SKAPIBase` `APIConfig.gomuluAdres` dışında okunuyor")
    for f, t in kodlar.items():
        for x in IPV4_DIZGE.finditer(t):
            k.append(f"K1 GÖMÜLÜ IP: {f.relative_to(KOK)}:{t.count(chr(10), 0, x.start()) + 1} `{x.group(0)[:60]}`")
    plist_ham = PLIST.read_text(encoding="utf-8")
    pbx_ham = PBX.read_text(encoding="utf-8")
    for ad, t in (("Info.plist", re.sub(r"<!--.*?-->", "", plist_ham, flags=re.S)), ("project.pbxproj", pbx_ham)):
        olcum += 1
        for x in IPV4_CIPLAK.finditer(t):
            k.append(f"K1 GÖMÜLÜ IP: {ad} `{x.group(0)}`")
    betik_kodlari = {b: sh_kod(b.read_text(encoding="utf-8")) for b in BETIKLER if b.is_file()}
    if len(betik_kodlari) != len(BETIKLER):
        k.append("K1/K2: keşif betiklerinden biri yok — ölçülemedi")
    for b, t in betik_kodlari.items():
        olcum += 1
        # `echo` satırı kullanıcıya KURALI anlatır ("localhost/127.0.0.1 telefonda …"), adres üretmez.
        t = "\n".join(l for l in t.splitlines() if not l.lstrip().startswith("echo "))
        for x in IPV4_CIPLAK.finditer(t):
            # api-kapisi.sh'in izin listesi ve üretim teşhisi IP BÖLGELERİNİ anar, adres değil.
            if b.name == "api-kapisi.sh" and x.group(0) == "56.228.79.197":
                continue
            k.append(f"K1 GÖMÜLÜ IP: {b.relative_to(KOK)} `{x.group(0)}`")

    # K2 — makine adı yok
    for f, t in kodlar.items():
        for x in MAKINE_ADI.finditer(t):
            k.append(f"K2 MAKİNE ADI: {f.relative_to(KOK)}:{t.count(chr(10), 0, x.start()) + 1} `{x.group(0)}`")
    for ad, t in (("Info.plist", re.sub(r"<!--.*?-->", "", plist_ham, flags=re.S)), ("project.pbxproj", pbx_ham)):
        for x in MAKINE_ADI.finditer(t):
            k.append(f"K2 MAKİNE ADI: {ad} `{x.group(0)}`")
    for b, t in betik_kodlari.items():
        for satir in t.splitlines():
            # `echo` satırı kullanıcıya KURALI anlatır ("ad (.local dahil) …"), adres üretmez.
            if satir.lstrip().startswith("echo "):
                continue
            for x in MAKINE_ADI.finditer(satir):
                k.append(f"K2 MAKİNE ADI: {b.relative_to(KOK)} `{x.group(0)}`")

    # K3 — plist + pbxproj
    plist = plistlib.loads(PLIST.read_bytes())
    olcum += 1
    if not str(plist.get("NSLocalNetworkUsageDescription") or "").strip():
        k.append("K3 PLIST: `NSLocalNetworkUsageDescription` yok ya da boş — iOS izni sormaz, bağlantı sessizce düşer")
    turler = plist.get("NSBonjourServices")
    plist_tur = None
    if not isinstance(turler, list) or len(turler) != 1 or not TUR.match(str(turler[0])):
        k.append(f"K3 PLIST: `NSBonjourServices` tek bir `_ad._tcp` türü olmalı — {turler!r}")
    else:
        plist_tur = turler[0]
    if plist.get("SKBonjourKesfi") != "$(SK_BONJOUR_KESFI)":
        k.append(f"K3 PLIST: `SKBonjourKesfi` = {plist.get('SKBonjourKesfi')!r} — `$(SK_BONJOUR_KESFI)` olmalı")
    bloklar = re.findall(r"/\* (Debug|Release) \*/ = \{\s*isa = XCBuildConfiguration;(.*?)\n\t\t\};", pbx_ham, re.S)
    uyg_bloklari = [(ad, g) for ad, g in bloklar if "INFOPLIST_FILE = CryptoHighway/Info.plist" in g]
    degerler = {ad: re.findall(r"SK_BONJOUR_KESFI = (\w+);", g) for ad, g in uyg_bloklari}
    olcum += len(uyg_bloklari)
    if degerler.get("Debug") != ["YES"] or degerler.get("Release") != ["NO"]:
        k.append(f"K3 PBXPROJ: `SK_BONJOUR_KESFI` Debug YES · Release NO olmalı — {degerler}")

    # K4 — sunucu sözleşmesi
    ts = yayin.read_text(encoding="utf-8")
    s_tur = re.search(r"SK_BONJOUR_SERVIS_TURU\s*=\s*'([^']+)'", ts)
    s_ad = re.search(r"SK_BONJOUR_SERVIS_ADI\s*=\s*'([^']+)'", ts)
    i_ad = re.search(r'static let servisAdi\s*=\s*"([^"]+)"', kodlar[KURAL])
    olcum += 1
    if not s_tur or not s_ad or not i_ad:
        k.append("K4 SÖZLEŞME: sunucu `SK_BONJOUR_SERVIS_TURU/ADI` ya da iOS `servisAdi` okunamadı")
    else:
        if plist_tur and s_tur.group(1) != plist_tur:
            k.append(f"K4 SÖZLEŞME: sunucu türü `{s_tur.group(1)}` ≠ plist `{plist_tur}`")
        if s_ad.group(1) != i_ad.group(1):
            k.append(f"K4 SÖZLEŞME: sunucu adı `{s_ad.group(1)}` ≠ iOS `{i_ad.group(1)}`")
        if MAKINE_ADI.search(s_ad.group(1)) or MAKINE_ADI.search(i_ad.group(1)):
            k.append("K4 SÖZLEŞME: servis adı makine adı biçiminde")

    # K5 — bağlantı
    api = kodlar[APICLIENT]
    olcum += 1
    if not re.search(r"static\s+var\s+adres\s*:\s*URL\?\s*\{\s*SKSunucuKesfiKurali\.etkin\(\s*kesif:\s*SKSunucuKesfi\.shared\.bulunan\s*,\s*gomulu:\s*gomuluAdres\s*\)\s*\}", api):
        k.append("K5 BAĞLANTI: `APIConfig.adres` keşif → gömülü sırasını `SKSunucuKesfiKurali.etkin` ile okumuyor")
    if not re.search(r"SKSunucuKesfi\.shared\.baslat\(\)", kodlar[APPDELEGATE]):
        k.append("K5 BAĞLANTI: AppDelegate `SKSunucuKesfi.shared.baslat()` çağırmıyor — keşif hiç başlamaz")
    bas = govde(kodlar[KOORDINATOR], "func start()") or ""
    kapi = re.search(r"SKSunucuKesfi\.shared\.bekle\s*\{(.*?)\n\s*\}", bas, re.S)
    if not kapi or "SessionManager.shared.start()" not in kapi.group(1):
        k.append("K5 BAĞLANTI: `start()` ilk ağ çağrısını (`SessionManager.shared.start()`) keşif kapısına koymuyor")
    if re.search(r"^\s*SessionManager\.shared\.start\(\)", bas.replace(kapi.group(0) if kapi else "", ""), re.M):
        k.append("K5 BAĞLANTI: `SessionManager.shared.start()` keşif kapısının DIŞINDA da çağrılıyor")
    tarayan = [f for f, t in kodlar.items() if "NWBrowser(" in t]
    if [f.name for f in tarayan] != ["SKSunucuKesfi.swift"]:
        k.append(f"K5 BAĞLANTI: `NWBrowser(` yalnız SKSunucuKesfi.swift'te olmalı — {[f.name for f in tarayan]}")
    kes = kodlar[KESIF]
    if 'forInfoDictionaryKey: "SKBonjourKesfi"' not in kes or 'forInfoDictionaryKey: "NSBonjourServices"' not in kes:
        k.append("K5 BAĞLANTI: keşif anahtarını ya da türü Info.plist'ten okumuyor")

    # K6 — güvenlik
    olcum += 1
    if not re.search(r"ip\.version\s*=\s*\.v4", kes):
        k.append("K6 GÜVENLİK: çözüm IPv4'e zorlanmıyor (`ip.version = .v4`)")
    if "SKSunucuKesfiKurali.adres(" not in kes:
        k.append("K6 GÜVENLİK: bulunan uç özel ağ süzgecinden (`SKSunucuKesfiKurali.adres`) geçmiyor")
    if re.search(r"case\s+(let\s+)?\.name\b|\.name\(", kes) or re.search(r"URL\(string:", kes):
        k.append("K6 GÜVENLİK: SKSunucuKesfi uç ADINDAN ya da serbest dizgeden URL kuruyor")

    # K7 — testflight
    tf = sh_kod(TF.read_text(encoding="utf-8"))
    olcum += 1
    if not re.search(r"SK_BONJOUR_KESFI=YES", tf):
        k.append("K7 TESTFLIGHT: arşive `SK_BONJOUR_KESFI=YES` verilmiyor — TF build sunucuyu aramaz")
    if not re.search(r"plutil -extract SKBonjourKesfi raw \"\$ARCHIVE\"", tf):
        k.append("K7 TESTFLIGHT: arşivin `SKBonjourKesfi` değeri doğrulanmıyor")

    # T — tablo
    ok, not_ = tablo_kos()
    if ok is None:
        print(f"🔴 ÖLÇÜLEMEDİ: {not_}")
        return 2
    if not ok:
        k.append(f"T TABLO: {not_}")

    if k:
        print(f"🔴 SUNUCU KEŞFİ — {len(k)} ihlal:")
        for h in k:
            print(f"   ✕ {h}")
        return 1
    if olcum < 100:
        print(f"🔴 VAKUM — yalnız {olcum} ölçüm; Swift taraması boş mu?")
        return 1
    print(f"✅ SUNUCU KEŞFİ: Bonjour `{plist_tur}` · IP tek kaynak · makine adı 0 · tablo {not_} · {olcum} ölçüm")
    return 0


sys.exit(main())

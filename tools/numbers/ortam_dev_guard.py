#!/usr/bin/env python3
"""ORTAM `dev` BAYRAĞI + ÇIKIŞ METRİĞİ NÖBETİ (2026-09-05, F20 · 20.18)

Ne korur:
  1. `AuthTelemetry.ortamBayraklari` `dev` anahtarını taşır ve `isDevKurulum`dan
     türetir; `isDevKurulum` iki kaynağı da okur: `chw.devTouched` (Debug bir kez
     koştu, kalıcı) ve `embedded.mobileprovision` (geliştirme/ad-hoc imza).
     Ölçüldü: dbg derleme zamanı; `device-deploy.sh --release` kurulan geliştirme
     telefonu "gerçek kullanıcı" sayılıyordu (43 kirlinin 43'ü).
  2. `CrashDiagnostics` `didReceive(_ payloads: [MXMetricPayload])` uygular ve
     `.appExit` yayar (OOM'un dürüst sayacı); FunnelEvent sözlüğünde `app_exit` var.
  3. `app_exit` props'u yalnız sayı: her değer `String(<Int>)` biçiminde
     (kapalı küme; serbest metin yok).

Mutasyon: `"dev":` anahtarı ortamBayraklari'ndan silinir ⇒ 🔴 · `isDevImzali`
kaynağı silinir ⇒ 🔴 · `didReceive(_ payloads: [MXMetricPayload])` silinir ⇒ 🔴.
"""
import re, sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
AUTH = KOK / "CryptoHighway/Service/AuthTelemetry.swift"
DIAG = KOK / "CryptoHighway/Service/CrashDiagnostics.swift"
FUN = KOK / "CryptoHighway/Service/FunnelTelemetry.swift"


def yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^\s*//.*$", "", s, flags=re.M)


def main() -> int:
    hata = []
    for p in (AUTH, DIAG, FUN):
        if not p.exists():
            print(f"🔴 dosya yok: {p}"); return 1
    a, d, f = (yorumsuz(p.read_text(encoding="utf-8")) for p in (AUTH, DIAG, FUN))

    if '"dev": isDevKurulum ? "1" : "0"' not in a:
        hata.append('AuthTelemetry.ortamBayraklari `"dev": isDevKurulum` taşımıyor')
    if 'd.bool(forKey: devTouchedKey) || isDevImzali' not in a:
        hata.append("isDevKurulum iki kaynağı (devTouched || isDevImzali) birlikte okumuyor")
    if 'forResource: "embedded", ofType: "mobileprovision"' not in a:
        hata.append("isDevImzali `embedded.mobileprovision` yokluğuna bakmıyor")
    if 'if isDebugBuild && !d.bool(forKey: devTouchedKey) { d.set(true, forKey: devTouchedKey) }' not in a:
        hata.append("Debug koşunca `chw.devTouched` kalıcı yazılmıyor")

    if "func didReceive(_ payloads: [MXMetricPayload])" not in d:
        hata.append("CrashDiagnostics `didReceive(_ payloads: [MXMetricPayload])` uygulamıyor — çıkış metrikleri hiç gelmez")
    if "applicationExitMetrics" not in d or ".appExit" not in d:
        hata.append("CrashDiagnostics `applicationExitMetrics` → `.appExit` yaymıyor")
    if 'case appExit = "app_exit"' not in f:
        hata.append('FunnelEvent `appExit = "app_exit"` yok')
    # 3) yalnız sayı: appExit bloğundaki her prop değeri String(<...Count>)
    blok = re.search(r"\.appExit,\s*props:\s*\[(.*?)\]\s*\)", d, re.S)
    if not blok:
        hata.append(".appExit props bloğu bulunamadı")
    else:
        for k, v in re.findall(r'"(\w+)":\s*([^,\n]+)', blok.group(1)):
            if not re.match(r'^String\((fg|bg)\.cumulative\w+Count\)$', v.strip()):
                hata.append(f"app_exit `{k}` sayı değil: {v.strip()[:60]}")
    if hata:
        print(f"🔴 ORTAM/ÇIKIŞ NÖBETİ: {len(hata)} ihlal")
        for h in hata: print("   ✕ " + h)
        return 1
    print("✅ ORTAM/ÇIKIŞ NÖBETİ TEMİZ — dev bayrağı iki kaynaklı; MXAppExitMetric → app_exit (yalnız sayı)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

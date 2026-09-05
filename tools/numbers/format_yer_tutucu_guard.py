#!/usr/bin/env python3
"""FORMAT YER TUTUCU NÖBETİ (2026-09-05, HAT ⑰ · 20.24)

Ölçüldü: build 285'te gerçek cihazda SIGSEGV (EXC_BAD_ACCESS @0x2) — telefondan çekilen .ips + 285 dSYM:
`QuantumForgeView.sacrificeNeedCopy(for:)` → `String(format: AppLocale.t("forge.need.twoOptions"), tier, tier, Int, ad)`.
EN kalıbı `%@ %@ %@ %d` (Int'i nesne sanıp isa okudu → 0x2'ye dokundu), TR kalıbı `%@ %@ %d %@` doğruydu.
08-16'dan beri canlı; tetik: uygulama dili TR-dışı + tier-üstü hedef + kurban listesi boş/yükleniyor.
Bir önceki tarayıcı tipi DEĞİŞKEN ADINDAN tahmin edip "0/202 uyumsuz" demişti — vakum başarı.

Korunanlar:
  1. `String(format: AppLocale.t("<anahtar>")` ile kullanılan HER anahtarda EN ve TR yer tutucu DİZİLİMİ aynı:
     (konum, tür) kümesi — tür `@` (nesne) ya da sayı (`d ld lld u f …`). Konumlu (`%1$@`) ve sırasız karışık
     kalıp yasak (Foundation tanımsız). Ayrışma = iki dilden biri yanlış (285'in sınıfı).
  2. GERÇEK MEKANİZMA sınavı: forge.need.* üçlüsü çağrı yerindeki argüman tipleriyle (String,String,Int,String vb.)
     swiftc ile derlenip KOŞULUR — kalıp Int'i `%@` diye okursa süreç SIGSEGV ile ölür → 🔴. İsim tahmini yok.

Mutasyon: EN twoOptions eski hâline (%@ %@ %@ %d) ⇒ 1 + 2 🔴 · TR de aynı yanlışa çekilir (EN=TR) ⇒ 1 yeşil kalır ama
2 🔴 (mekanizma sınavı gerekliliği) · Swift çağrısında argüman sırası değişir ⇒ 2 🔴.
"""
import json, os, re, subprocess, sys, tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
APP = KOK / "CryptoHighway"
EN = APP / "Localization/en.lproj/Localizable.strings"
TR = APP / "Localization/tr.lproj/Localizable.strings"
FORGE = APP / "View/Main/Forge/QuantumForgeView.swift"

# Çağrı yerindeki gerçek tipler (QuantumForgeView.sacrificeNeedCopy) — kaynaktan doğrulanır.
FORGE_CAGRILAR = {
    "forge.need.standard": ('"Standard +2"', '"Sword"'),
    "forge.need.tierFloor": ('"Ancient"', '"Sword"'),
    "forge.need.twoOptions": ('"Ancient"', '"Ancient"', "2", '"Sword"'),
}

YT = re.compile(r"%(?:(\d+)\$)?([-+ 0#]*\d*(?:\.\d+)?)(l{0,2}|h{0,2}|z|t|q)?([@dDiuUxXoOfFeEgGcCsSpaA%])")


def sozluk(p: Path) -> dict:
    d = {}
    for m in re.finditer(r'^"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', p.read_text(encoding="utf-8"), re.M):
        d[m.group(1)] = m.group(2)
    return d


def dizilim(kalip: str):
    """→ (küme{(konum, tür)}, karışık?)  tür: 's' nesne · 'n' sayı; '%%' atlanır."""
    konumlu, sirasiz, kume, i = 0, 0, set(), 0
    for m in YT.finditer(kalip):
        if m.group(4) == "%":
            continue
        tur = "s" if m.group(4) in "@sS" else "n"
        if m.group(1):
            konumlu += 1; kume.add((int(m.group(1)), tur))
        else:
            sirasiz += 1; i += 1; kume.add((i, tur))
    return kume, (konumlu > 0 and sirasiz > 0)


def yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^\s*//.*$", "", s, flags=re.M)


def swift_kacis(s: str) -> str:
    # .strings kaçışları (\n \" \\) Swift literaline birebir taşınır; %% olduğu gibi kalır.
    return s.replace("\\", "\\\\").replace('"', '\\"').replace("\\\\n", "\\n").replace('\\\\"', '\\"')


def mekanizma_sinavi(en: dict, tr: dict) -> list:
    """forge.need.* kalıplarını çağrı yerindeki tiplerle derleyip koşar; çökerse hata."""
    hata = []
    satirlar = ["import Foundation"]
    for k, args in FORGE_CAGRILAR.items():
        for dil, sz in (("en", en), ("tr", tr)):
            if k not in sz:
                hata.append(f"{dil}: {k} yok"); continue
            satirlar.append(f'_ = String(format: "{swift_kacis(sz[k])}", {", ".join(args)})')
    satirlar.append('print("OK")')
    with tempfile.TemporaryDirectory() as td:
        src = Path(td) / "probe.swift"; src.write_text("\n".join(satirlar) + "\n", encoding="utf-8")
        exe = Path(td) / "probe"
        c = subprocess.run(["swiftc", "-O", "-o", str(exe), str(src)], capture_output=True, text=True, timeout=180)
        if c.returncode != 0:
            return hata + [f"mekanizma sınavı DERLENMEDİ (kanıt değil): {c.stderr.strip().splitlines()[-1] if c.stderr.strip() else '?'}"]
        r = subprocess.run([str(exe)], capture_output=True, text=True, timeout=30)
        if r.returncode != 0 or "OK" not in r.stdout:
            hata.append(f"forge.need.* kalıbı gerçek argüman tipleriyle ÇÖKTÜ (exit {r.returncode}; 285 SIGSEGV sınıfı)")
    return hata


def main() -> int:
    for p in (EN, TR, FORGE):
        if not p.exists():
            print(f"🔴 dosya yok: {p.relative_to(KOK)}"); return 1
    en, tr = sozluk(EN), sozluk(TR)
    hata = []

    # 1. String(format: AppLocale.t("key") ile kullanılan anahtarlar → EN/TR dizilim eşitliği
    anahtarlar = set()
    for p in APP.rglob("*.swift"):
        for m in re.finditer(r'String\(\s*format:\s*AppLocale\.t\(\s*"([^"]+)"', yorumsuz(p.read_text(encoding="utf-8"))):
            anahtarlar.add(m.group(1))
    if len(anahtarlar) < 50:
        hata.append(f"vakum: String(format: AppLocale.t(…)) anahtarı yalnız {len(anahtarlar)} bulundu (beklenen ≥50)")
    for k in sorted(anahtarlar):
        if k not in en or k not in tr:
            hata.append(f"{k}: {'EN' if k not in en else 'TR'} sözlüğünde yok"); continue
        ke, karisik_e = dizilim(en[k]); kt, karisik_t = dizilim(tr[k])
        if karisik_e or karisik_t:
            hata.append(f"{k}: konumlu + sırasız yer tutucu karışık ({'EN' if karisik_e else 'TR'}) — Foundation tanımsız")
        if ke != kt:
            hata.append(f"{k}: EN/TR yer tutucu dizilimi ayrışıyor EN={sorted(ke)} TR={sorted(kt)} — biri yanlış (285 sınıfı)")

    # 2. çağrı yeri argüman sırası kaynaktan (Swift değişirse sınav girdisi de değişmeli)
    fk = yorumsuz(FORGE.read_text(encoding="utf-8"))
    for imza in ('AppLocale.t("forge.need.standard"), levelTag, baseName',
                 'AppLocale.t("forge.need.tierFloor"), tierName, baseName',
                 'AppLocale.t("forge.need.twoOptions"),\n                      tierName, tierName, displayLvl, baseName'):
        if imza not in fk:
            hata.append(f"QuantumForgeView çağrı imzası değişmiş: {imza.split(')')[0]}) — nöbetin tip tablosu güncellenmeli")

    # 3. gerçek mekanizma
    hata += mekanizma_sinavi(en, tr)

    if hata:
        print(f"🔴 FORMAT YER TUTUCU NÖBETİ: {len(hata)} ihlal")
        for h in hata: print("   ✕ " + h)
        return 1
    print(f"✅ FORMAT YER TUTUCU NÖBETİ TEMİZ — {len(anahtarlar)} anahtar EN=TR dizilim · forge.need.* gerçek tiplerle koştu")
    return 0


if __name__ == "__main__":
    sys.exit(main())

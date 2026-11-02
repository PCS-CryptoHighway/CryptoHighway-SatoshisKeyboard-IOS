#!/usr/bin/env python3
"""DÜRÜST 4xx SATIRI NÖBETİ — KUYRUK (P09 pencere bulgusu, orkestra 938ef051, 2026-11-02)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Train'de 4xx cevabı `SKTerminalHatasi.sinifla` / `SKTrainHatasi.sinifla` içinde `default → .ulasilamadi`ya düşüyor ve
 ekranda «Could not reach the server.» / «OFFLINE · NOT CONNECTED» yazıyordu (P09 ham sembol: 75 × 400 böyle gösterildi).
 Sunucuya ULAŞILDI; isteği kabul etmedi (KARAR 97: dürüst satır). Düzeltme: 4xx ayrı sınıf `istekReddi` (terminalde
 ayrıca 429 → `sinirli`), satırlar katalogdaki `errors.http.badRequest` (EN/TR var) ve `errors.backend.rateLimited`;
 grafik reddedilen isteği yeniden sormaz; P05 tekrar notu ve P01 önizleme kapısı aynı sınıfı tanır. Kök durum satırı
 (`sk.m3.durum.*`, BÜYÜK HARF rolü) yeni anahtar ister → anahtar gelene dek kapılı (OFFLINE), KUYRUK.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D  DAVRANIŞ — `enum SKTerminalHatasi` kesilir, probe ile swiftc'de derlenir: 400/403 (bilinmeyen kod)/405/418 →
     `istekReddi` · 429 → `sinirli` · tanınan kodlar (403 ACCOUNT_LINK_REQUIRED · 422 · 404 · 409 · 401 · 503) aynen ·
     5xx · ağ · bilinmeyen → `ulasilamadi`; anahtarlar `errors.http.badRequest` · `errors.backend.rateLimited` · `sk.terminal.hata.ag`.
  K  KAPI — `SKTrainHatasi`: `case istekReddi` + `(400...499, _) → .istekReddi` default'tan hemen önce + satır
     `errors.http.badRequest` · `SKTrainGrafigi.yukle` + `SKFiyatGrafigi` (Terminal, iniş d1 K1) `istekReddi` → `.kalici` (yeniden
     sorulmaz) · P05 `replayNotu` 4xx →
     `istekReddi` + satırı `SKTerminalHatasi.istekReddi` anahtarından · P01 `p01Onizleme` `.istekReddi?` → `.kalici` ·
     kök durum `init(trainHatasi:)` `.istekReddi` dalı yazılı (kapılı) · katalog: iki anahtar EN+TR'de var ·
     Train/Terminal'de `(400...499` dışında kalan `default: return .ulasilamadi` sınıflandırıcıları yalnız bu ikisi.
  V1 VAKUM — kaynaklar okunur, kesim bulunur, swiftc koşar; yoksa ÖLÇÜLEMEDİ (2).
Koşum: python3 tools/numbers/sk_4xx_satiri_guard.py · Mutasyon: `sk_4xx_satiri_mutasyon.py` (nöbet değildir).
"""
from __future__ import annotations

import hashlib
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

BURASI = Path(__file__).resolve().parent
sys.path.insert(0, str(BURASI))
from sk_defter_sunum_534_guard import blok  # noqa: E402  (dize/yorum duyarlı Swift kesici)

KOK = Path(os.environ.get("SK_TRAIN_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
TERM = UYG / "SK/Terminal/SKTerminalServisi.swift"
TRS = UYG / "SK/Train/SKTrainServisi.swift"
GRF = UYG / "SK/Train/SKTrainGrafigi.swift"
FGR = UYG / "SK/Terminal/SKFiyatGrafigi.swift"
P05 = UYG / "SK/Train/SKP05Parcalari.swift"
P01 = UYG / "SK/Train/Kalip/SKKalipTpSlTur.swift"
ISK = UYG / "SK/Train/SKTrainIskelet.swift"
EN = UYG / "Localization/en.lproj/Localizable.strings"
TR = UYG / "Localization/tr.lproj/Localizable.strings"
PROBE = next(p for p in (KOK / "tools/numbers/sk_4xx_satiri_probe.swift", BURASI / "sk_4xx_satiri_probe.swift") if p.is_file())
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
YASALAR = ("D", "K", "V1")
ANAHTARLAR = ("errors.http.badRequest", "errors.backend.rateLimited")


def oku(p: Path) -> str:
    return p.read_text(encoding="utf-8") if p.is_file() else ""


def yorumsuz(k: str) -> str:
    return re.sub(r"//[^\n]*", "", k)


def probe(yasa: dict[str, list[str]]) -> int:
    kesim = blok(oku(TERM), "enum SKTerminalHatasi: Error, Equatable {")
    if not kesim:
        yasa["V1"].append("kesim yok: `enum SKTerminalHatasi` (SKTerminalServisi.swift)")
        return 0
    kaynak = "import Foundation\n\n" + kesim + "\n"
    ozet = hashlib.sha256(kaynak.encode() + PROBE.read_bytes()).hexdigest()[:16]
    onbellek = Path(tempfile.gettempdir()) / f"sk-4xx-satiri-{ozet}"
    if not onbellek.is_file():
        with tempfile.TemporaryDirectory(prefix="sk-4xx-satiri-") as d:
            kes = Path(d) / "kesim.swift"
            kes.write_text(kaynak, encoding="utf-8")
            cikti = Path(d) / "probe"
            try:
                derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(kes), str(PROBE), "-o", str(cikti)],
                                       capture_output=True, text=True, env=dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR), timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşmadı: {e}")
                return 0
            if derle.returncode != 0:
                h = [l for l in derle.stderr.splitlines() if "error:" in l] or ["?"]
                yasa["D"].append(f"probe derlenmedi: {h[0][-220:]}")
                return 0
            kos = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=120)
            onbellek.write_text(f"{kos.returncode}\n{kos.stdout}", encoding="utf-8")
    satirlar = onbellek.read_text(encoding="utf-8").splitlines()
    kod = int(satirlar[0]) if satirlar and satirlar[0].strip().lstrip("-").isdigit() else 1
    if kod != 0:
        for s in satirlar[1:]:
            if s.startswith("🔴"):
                yasa["D"].append(s[2:].strip())
        if not yasa["D"]:
            yasa["D"].append("probe kırmızı, satır yok")
    return sum(1 for s in satirlar[1:] if s.startswith("✅"))


def kapi(yasa: dict[str, list[str]]) -> None:
    trs, grf, fgr, p05, p01, isk, term = (yorumsuz(oku(p)) for p in (TRS, GRF, FGR, P05, P01, ISK, TERM))
    if not all((trs, grf, fgr, p05, p01, isk, term)):
        yasa["V1"].append("kaynak okunamadı")
        return
    for parca, neden in (
        ("    case istekReddi\n", "SKTrainHatasi `istekReddi` sınıfı yok"),
        ("        case (429, _): return .sinirli\n        case (400...499, _): return .istekReddi\n        default: return .ulasilamadi\n",
         "SKTrainHatasi 4xx `istekReddi`ye değil «ulaşılamadı»ya düşüyor (ya da sırası bozuk)"),
        ('        case .istekReddi:    return ("errors.http.badRequest", "Invalid request")\n', "SKTrainHatasi `istekReddi` satırı `errors.http.badRequest` değil"),
    ):
        if parca not in trs:
            yasa["K"].append(neden)
    if "return not == .hesapGerekli || not == .istekReddi ? .kalici : .hata" not in grf:
        yasa["K"].append("SKTrainGrafigi reddedilen isteği (4xx) yeniden soruyor (`.kalici` değil)")
    if "return not == .hesapGerekli || not == .istekReddi ? .kalici : .hata" not in fgr:
        yasa["K"].append("SKFiyatGrafigi (Terminal) reddedilen isteği (4xx) yeniden soruyor (iniş d1 K1)")
    for parca, neden in (
        ("enum ReplayNotu: Equatable { case mumYok, sinirli, istekReddi, ulasilamadi }", "P05 ReplayNotu `sinirli`/`istekReddi` taşımıyor"),
        ("            if durum == 429 { return .sinirli }\n            return (400...499).contains(durum) ? .istekReddi : .ulasilamadi\n", "P05 replayNotu 429 → sinirli / 4xx → istekReddi değil"),
        ("        case .istekReddi: return SKTerminalHatasi.istekReddi.metinAnahtari\n", "P05 tekrar notu satırı `istekReddi` anahtarından değil"),
        ("                                                : AppLocale.t(tekrarNotu.metinAnahtari), renk: .rdlSoluk)", "P05 tekrar notu satırı tek kaynaktan (`ReplayNotu.metinAnahtari`) değil"),
    ):
        if parca not in p05:
            yasa["K"].append(neden)
    if "case .modulKapali?, .hesapGerekli?, .bulunamadi?, .seferKapali?, .istekReddi?: return .kalici" not in p01:
        yasa["K"].append("P01 önizleme kapısı `istekReddi`yi «çevrimdışı» sayıyor")
    if "        case .istekReddi: self = .offline\n" not in isk:
        yasa["K"].append("kök durum `init(trainHatasi:)` `istekReddi` dalını yazmıyor (kapılı dal; anahtar gelince `sk.m3.durum.istekReddi`)")
    en, tr = oku(EN), oku(TR)
    for a in ANAHTARLAR:
        if f'"{a}" = ' not in en or f'"{a}" = ' not in tr:
            yasa["K"].append(f"katalog anahtarı EN+TR'de yok: {a}")
    # Train/Terminal'de `default: return .ulasilamadi` sınıflandırıcıları: yalnız 4xx dalı yazılı iki yer.
    for p in sorted(list((UYG / "SK/Train").rglob("*.swift")) + [TERM]):
        k = yorumsuz(oku(p))
        for m in re.finditer(r"default: return \.ulasilamadi", k):
            onceki = k[max(0, m.start() - 400):m.start()]
            if "(400...499, _): return .istekReddi" not in onceki and p != P01:
                yasa["K"].append(f"{p.relative_to(UYG)}: `default: return .ulasilamadi` sınıflandırıcısında 4xx dalı yok")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    vaka = probe(yasa)
    kapi(yasa)
    if yasa["V1"]:
        for s in yasa["V1"]:
            print(f"⚪ V1 {s}")
        print("⚪ ÖLÇÜLEMEDİ — sk_4xx_satiri_guard")
        return 2
    kirmizi = [(y, s) for y in YASALAR for s in yasa[y]]
    if kirmizi:
        for y, s in kirmizi:
            print(f"🔴 {y} {s}")
        print(f"🔴 sk_4xx_satiri_guard — {len(kirmizi)} ihlal")
        return 1
    print(f"✅ sk_4xx_satiri_guard — {vaka} vaka (4xx → istekReddi · 429 → sinirli · 5xx/ağ → ulaşılamadı) · Train/grafik/P05/P01/kök çapalı · katalog EN+TR (D K V1)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

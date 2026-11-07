#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
sk_x56_olay — X56: tp-sl-tur (P01 · P11) tur olayı tostu. Server X56-S (`gorunurDurum.olay`, `train:p01.olay.*` ·
`train:p11.olay.*`) ↔ iOS `SKTrainTpSlGorunurDurumu.olay` + `SKTpSlOlay` + `SKKalipTpSlTur`.

  M  model    — `olay` alanı Server cümlesini `SKCumleSatiri` ile okur (istemci cümle kurmaz, KARAR 61).
  K  kablo    — tost grafiğin üstünde (`SKTrainToast`, P04 emsali) · ilk görünüş izi kurar · arka plana geçince iz düşer
                (KARAR 143 «yalnız taze olay») · yeni sefer izi ve tostu sıfırlar · metin `olay.metin(sonucCumleleri)` ·
                tost `RDLMotion.akici` içinde (oyuncu hareket düğmesi + sistem Reduce Motion) · kalıp SES ÇALMAZ: ses
                oynatıcının tur sesinde (`gecisiSoyle` win/loss/dismiss) → tek olay, tek ses.
  A  ayna     — 7 anahtar EN+TR `Localizable.strings`te, Server katalog sırasıyla (`sk.train.p01.olay.*` · `p11.olay.*`).
  F  fikstür  — 375 tost fikstürü (`SKTpSlOlayGenislikFiksturu`) `sk_x56_375_fikstur_uret.py`nin aynı Server çıktısından
                kurduğu dizeyle bayt bayt aynı; 375 ölçüm listesi tost parçalarını gerçekten ekler.
  D  davranış — Server'ın KENDİ fikstürü: `sk_x56_olay_uret.ts` (Server tsx'i, Server kökünde; X15 gerçek açık tur + Server
                `tpSlKapanisCumlesi` 8 vaka, hepsi `TpSlGorunurDurumSemasi`ndan geçer) → `sk_x56_olay_probe.swift` swiftc ile
                modeller + `SKTpSlOlay` + `SKHamJSON` kesitiyle derlenir ve koşar (≥ 60 iddia, düşen 0).

Server kökü `tools/ortak/sunucu_kok` (paralel dalda `SK_SUNUCU_WORKTREE`). Kaynak, derleyici ya da Server yoksa ÖLÇÜLEMEDİ (2).
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ARAC = Path(__file__).resolve().parent
# Mutasyon sınavı ağacın geçici kopyasını `SK_TRAIN_KOK` ile verir (uygulama kaynağı oradan; prob ve üreteç buradan).
KOK = Path(os.environ.get("SK_TRAIN_KOK") or ARAC.parents[1])
sys.path.insert(0, str(ARAC.parent / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

UYG = KOK / "CryptoHighway"
MODELLER = UYG / "SK/Train/SKTrainModelleri.swift"
OLAY = UYG / "SK/Train/SKTpSlOlay.swift"
KALIP = UYG / "SK/Train/Kalip/SKKalipTpSlTur.swift"
HAM_JSON = UYG / "SK/Ekranlar/SKM3KokYoklamasi.swift"
EN = UYG / "Localization/en.lproj/Localizable.strings"
TR = UYG / "Localization/tr.lproj/Localizable.strings"
URET = ARAC / "sk_x56_olay_uret.ts"
PROBE = ARAC / "sk_x56_olay_probe.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
ANAHTARLAR = ["p01.olay.tpVurdu", "p01.olay.slVurdu", "p01.olay.void",
              "p11.olay.tpVurdu", "p11.olay.tpVurduEksi", "p11.olay.slVurdu", "p11.olay.void"]


def oku(p: Path) -> str:
    return p.read_text(encoding="utf-8") if p.is_file() else ""


def islev(src: str, ad: str) -> str:
    m = re.search(r"private func " + re.escape(ad) + r"\(", src)
    if not m:
        return ""
    i = src.index("{", m.end())
    derin = 0
    for j in range(i, len(src)):
        derin += {"{": 1, "}": -1}.get(src[j], 0)
        if derin == 0:
            return src[i:j + 1]
    return ""


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("M", "K", "A", "F", "D")}
    model, olay, kalip = oku(MODELLER), oku(OLAY), oku(KALIP)
    if not model or not olay or not kalip:
        print("🔴 sk_x56_olay: kaynak bulunamadı (modeller / SKTpSlOlay / SKKalipTpSlTur) — ölçülemedi")
        return 2

    # M
    g = re.search(r"struct SKTrainTpSlGorunurDurumu: Equatable \{(.*?)\n\}\n", model, re.S)
    gov = g.group(1) if g else ""
    if "let olay: SKCumleSatiri?" not in gov:
        yasa["M"].append("`SKTrainTpSlGorunurDurumu.olay: SKCumleSatiri?` yok")
    if 'olay = h["olay"].flatMap(SKCumleSatiri.init)' not in gov:
        yasa["M"].append("`olay` Server cümlesinden (`SKCumleSatiri.init`) okunmuyor")

    # K
    if not re.search(r"SKTrainGrafigi\(sembol: SKTerminalBeslemeSaati\.temizle\(s\)[^\n]*\n[^\n]*dikeyler: p05Dikeyleri\)\s*\n\s*"
                     r"\.overlay\(alignment: \.top\) \{ SKTrainToast\(icerik: \$toast\)", kalip):
        yasa["K"].append("tost grafiğin üstünde değil (`SKTrainToast(icerik: $toast)` overlay, P04 emsali)")
    if ".onAppear { oncekiOlayIzi = olayIzi }" not in kalip:
        yasa["K"].append("ilk görünüş izi kurmuyor (KARAR 143: ilk okuma tost çıkarmaz)")
    if not re.search(r"willResignActiveNotification\)\) \{ _ in\s*oncekiOlayIzi = nil", kalip):
        yasa["K"].append("arka plana geçişte iz düşmüyor (dönüşte biriken olay tost çıkarırdı)")
    if ".onChange(of: olayIzi) { _, yeni in olayiSoyle(yeni) }" not in kalip:
        yasa["K"].append("olay izi değişince `olayiSoyle` çağrılmıyor")
    sefer = re.search(r"\.onChange\(of: baglam\.sefer\.id\) \{ _, _ in(.*?)\n        \}", kalip, re.S)
    if not sefer or "oncekiOlayIzi = nil" not in sefer.group(1) or "toast = nil" not in sefer.group(1):
        yasa["K"].append("yeni sefer izi ve tostu sıfırlamıyor")
    soyle = islev(kalip, "olayiSoyle")
    if "SKTpSlOlay.tazeOlay(eski: oncekiOlayIzi, yeni: yeni)" not in soyle:
        yasa["K"].append("`olayiSoyle` taze olayı `SKTpSlOlay.tazeOlay` ile seçmiyor")
    if "taze.olay?.metin(baglam.ders.sonucCumleleri)" not in soyle:
        yasa["K"].append("tost metni sunucunun cümlesinden değil (`olay.metin(sonucCumleleri)`)")
    if not re.search(r"RDLMotion\.akici\(RDLMotion\.reveal\) \{ toast = SKTrainToastIcerigi\(id: SKTpSlOlay\.tostKimligi\(taze\), metin: metin\) \}", soyle):
        yasa["K"].append("tost hareket kapısından geçmiyor (`RDLMotion.akici`; hareket düğmesi + Reduce Motion)")
    if re.search(r"SFXManager|playEnhanced|\.play\(", soyle):
        yasa["K"].append("kalıp olayda ses çalıyor — ses oynatıcının tur sesinde (çift ses)")
    if "static func tazeOlay(eski: [Iz]?, yeni: [Iz]) -> Iz?" not in olay or "guard let eski else { return nil }" not in olay:
        yasa["K"].append("`SKTpSlOlay.tazeOlay` ilk okumada sessiz değil")

    # A
    en, tr = oku(EN), oku(TR)
    for a in ANAHTARLAR:
        for ad, dosya in (("EN", en), ("TR", tr)):
            if not re.search(r'^"sk\.train\.' + re.escape(a) + r'" = "[^"\n]+";$', dosya, re.M):
                yasa["A"].append(f"{ad} `sk.train.{a}` aynada yok")

    # D
    try:
        sunucu = ortak_kok()
    except SystemExit:
        return 2
    tsx = sunucu / "node_modules/.bin/tsx"
    ham = re.search(r"\nenum SKHamJSON: Decodable \{.*?\n\}\n", oku(HAM_JSON), re.S)
    if not tsx.exists() or not ham or not PROBE.is_file() or not URET.is_file():
        print(f"🔴 sk_x56_olay: ÖLÇÜLEMEDİ — tsx ({tsx.exists()}) / SKHamJSON / prob / üreteç eksik")
        return 2
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-x56-") as d:
        fik = Path(d) / "olay.json"
        u = subprocess.run([str(tsx), str(URET), str(sunucu), str(fik)], capture_output=True, text=True, timeout=180, cwd=str(sunucu))
        mu = re.search(r"URET (\d+) DUSEN (\d+)", u.stdout)
        if u.returncode != 0 or not mu or mu.group(2) != "0" or int(mu.group(1)) < 8 or not fik.is_file():
            print("🔴 sk_x56_olay: ÖLÇÜLEMEDİ — Server fikstürü üretilemedi: " + (u.stdout + u.stderr)[-300:])
            return 2
        # F — 375 tost fikstürü bu koşunun Server çıktısıyla aynı (elle düzenleme / bayat Server yakalanır).
        import importlib.util, json as _json
        spec = importlib.util.spec_from_file_location("x56_375_uretec", ARAC / "sk_x56_375_fikstur_uret.py")
        if spec and spec.loader:
            u375 = importlib.util.module_from_spec(spec)
            spec.loader.exec_module(u375)
            if oku(UYG / "SK/Train/SKTpSlOlayGenislikFiksturu.swift") != u375.swift(_json.loads(fik.read_text(encoding="utf-8"))):
                yasa["F"].append("SKTpSlOlayGenislikFiksturu üretecin çıktısıyla aynı değil (elle düzenleme / bayat Server)")
        else:
            yasa["F"].append("375 tost üreteci yüklenemedi")
        olcum = oku(UYG / "SK/Train/SKP11GenislikOlcumu.swift")
        if "+ SKTpSlOlayGenislikParcalari.parcalar()" not in olcum:
            yasa["F"].append("375 ölçümü tost parçalarını eklemiyor")
        if "SKTrainToast(icerik: .constant(SKTrainToastIcerigi(id: ad, metin: m)))" not in oku(UYG / "SK/Train/SKTpSlOlayGenislikParcalari.swift"):
            yasa["F"].append("375 tost parçası gerçek `SKTrainToast` değil")
        kesit = Path(d) / "SKHamJSONKesit.swift"
        kesit.write_text("import Foundation\n" + ham.group(0), encoding="utf-8")
        cikti = Path(d) / "probe"
        try:
            dr = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(MODELLER), str(kesit), str(OLAY), str(PROBE),
                                 "-o", str(cikti)], capture_output=True, text=True, env=env, timeout=300)
        except (FileNotFoundError, subprocess.TimeoutExpired) as e:
            print(f"🔴 sk_x56_olay: ÖLÇÜLEMEDİ — derleyici çalışmadı: {e}")
            return 2
        if dr.returncode != 0:
            hatalar = [l.split("error:", 1)[1].strip() for l in dr.stderr.splitlines() if "error:" in l]
            yasa["D"].append("prob derlenmedi: " + ("; ".join(hatalar[:3]) or dr.stderr[-200:]))
        else:
            k = subprocess.run([str(cikti), str(fik)], capture_output=True, text=True, timeout=60)
            mm = re.search(r"IDDIA (\d+) DUSEN (\d+)", k.stdout)
            if k.returncode != 0 or not mm or mm.group(2) != "0" or int(mm.group(1)) < 60:
                dus = [l.strip() for l in k.stdout.splitlines() if l.strip().startswith("✕")]
                yasa["D"].append(f"prob düştü (çıkış {k.returncode}): " + ("; ".join(dus[:3]) or k.stdout[-200:]))
            else:
                iddia = mm.group(1)

    kirmizi = [f"{a}: {x}" for a in ("M", "K", "A", "F", "D") for x in yasa[a]]
    if kirmizi:
        print("🔴 sk_x56_olay:")
        for x in kirmizi:
            print("   ✕ " + x)
        return 1
    print(f"✅ sk_x56_olay: M Server cümlesi · K tost/taze olay/arka plan/hareket kapısı/tek ses · A 7 anahtar EN+TR · F 375 tost fikstürü · "
          f"D Server fikstürü {mu.group(1)} vaka · prob {iddia} iddia")
    return 0


if __name__ == "__main__":
    sys.exit(main())

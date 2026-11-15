#!/usr/bin/env python3
"""X287 TRAIN'DE TEK CANLI FİYAT (KARAR 161 f) — mutasyon koşusu (2026-11-15) · tools/numbers/x287_tek_canli_fiyat_guard.py

`CryptoHighway` Swift + strings dosyalarının GEÇİCİ kopyası bozulur; nöbet `SK_X287F_KOK=<kopya>` ile koşar ve beklenen yasayla
KIRMIZI (V1 için ÖLÇÜLEMEDİ) olmalı. KONTROL'ler yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu
`raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x287_tek_canli_fiyat_guard.py"
T = "CryptoHighway/SK/Train/SKTrainGrafigi.swift"
P = "CryptoHighway/SK/Train/Kalip/SKKalipTpSlTur.swift"
K = "CryptoHighway/SK/Train/Kalip/SKKalipKabulRet.swift"
Z = "CryptoHighway/SK/Train/Kalip/SKKalipZamanaYayma.swift"

MUTANTLAR = [
    # S1 · saf kural
    ("M1 OFFLINE'da da etiket", T, "guard canliTikUygulandi, !cevrimdisi, !perp, let son,", "guard canliTikUygulandi, !perp, let son,", "S1"),
    ("M2 ilk tike dek etiket", T, "guard canliTikUygulandi, !cevrimdisi, !perp, let son,", "guard !cevrimdisi, !perp, let son,", "S1"),
    ("M3 perp etiketi", T, "guard canliTikUygulandi, !cevrimdisi, !perp, let son,", "guard canliTikUygulandi, !cevrimdisi, let son,", "S1"),
    ("M4 sunucu önce", T, "        if let etiket, etiket.isFinite, etiket > 0 { return etiket }\n        return sunucu\n",
     "        return sunucu ?? etiket\n", "S1"),
    # G1 · yayın
    ("M5 grafik yayınlamaz", T, "            .onChange(of: canliEtiketDegeri, initial: true) { _, f in if !kaynak.perp { SKTrainGrafikEtiketi.ortak.yaz(sembol, f) } }\n", "", "G1"),
    ("M6 ekrandan çıkınca kalır", T, "            .onDisappear { if !kaynak.perp { SKTrainGrafikEtiketi.ortak.yaz(sembol, nil) } }\n", "", "G1"),
    ("M7 etiket X272 bayrağı olmadan", T, "canliTikUygulandi: canliTikUygulandi,\n                                       cevrimdisi: cevrimdisi, perp: kaynak.perp)",
     "canliTikUygulandi: true,\n                                       cevrimdisi: cevrimdisi, perp: kaynak.perp)", "G1"),
    ("M8 okuyucu turda da etiket", T, "icerik(acik ? sembol.flatMap { SKTrainGrafikEtiketi.ortak.oku($0) } : nil)",
     "icerik(sembol.flatMap { SKTrainGrafikEtiketi.ortak.oku($0) })", "G1"),
    # H1 · P01/P12
    ("M9 P01 sunucuya döner", P, "            let f = SKTrainGrafikSunum.baslikFiyati(etiket: etiket, sunucu: sunucu)\n",
     "            let f = sunucu\n", "H1"),
    ("M10 P01 turda da etiket", P, "acik: surenTur == nil) { etiket in\n            let f", "acik: true) { etiket in\n            let f", "H1"),
    # H2 · P17
    ("M11 P17 sunucuya döner", K, "                let f = SKTrainGrafikSunum.baslikFiyati(etiket: etiket, sunucu: canliFiyat)\n",
     "                let f = canliFiyat\n", "H2"),
    # K1 · koruma
    ("M12 GİRİŞ etiketten", P, "if let f = o.canli?.fiyat { c.append(R.seviyeCizgisi(.giris, f)) }",
     "if let f = SKTrainGrafikEtiketi.ortak.oku(\"BTC\") { c.append(R.seviyeCizgisi(.giris, f)) }", "K1"),
    ("M13 yoklama 1 sn", P, "static let onizlemeAraligi: TimeInterval = 5\n", "static let onizlemeAraligi: TimeInterval = 1\n", "K1"),
    # R1 · rol
    ("M14 yeni başlık önizlemeyi basar", Z, "    private func canliFiyat(_ sembol: String, dil: SKParaDili) -> String {\n",
     "    private var x287Baslik: some View { Text(verbatim: onizleme?.canli?.fiyat.description ?? \"—\") }\n"
     "    private func canliFiyat(_ sembol: String, dil: SKParaDili) -> String {\n", "R1"),
    # P1 · perf
    ("M15 kalıp gövdesi etiketi okur", P, "    private var p01CanliFiyat: some View {\n",
     "    private var x287Oku: Double? { SKTrainGrafikEtiketi.ortak.oku(\"BTC\") }\n    private var p01CanliFiyat: some View {\n", "P1"),
    # V1
    ("M16 P17 dosyası yok", K, None, None, "V1"),
    ("M17 p01CanliFiyat adı değişir", P, "private var p01CanliFiyat: some View", "private var p01BuyukFiyat: some View", "V1"),
]

KONTROLLER = [
    ("K1 yorumda önizleme fiyatı", K, "    private var canliFiyat: Double? {",
     "    // Text(verbatim: onizleme?.canli?.fiyat) eski hâldi\n    private var canliFiyat: Double? {"),
]

def kos(kok: Path) -> int:
    env = dict(os.environ, SK_X287F_KOK=str(kok))
    return subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=900).returncode


def kopya(hedef: Path) -> None:
    for p in (KOK / "CryptoHighway").rglob("*.swift"):
        q = hedef / p.relative_to(KOK)
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, q)


def bozul(kok: Path, dosya: str, eski, yeni) -> bool:
    p = kok / dosya
    if eski is None:
        p.unlink()
        return True
    if eski == "":
        if p.exists():
            return False
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(yeni, encoding="utf-8")
        return True
    s = p.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        return False
    p.write_text(s.replace(eski, yeni), encoding="utf-8")
    return True


def main() -> int:
    ok, toplam = 0, len(MUTANTLAR) + len(KONTROLLER) + 1
    with tempfile.TemporaryDirectory(prefix="x287f-mut-") as t:
        temiz = Path(t) / "temiz"
        kopya(temiz)
        rc = kos(temiz)
        print(f"  {'✓' if rc == 0 else '✕'} K0 temiz kopya yeşil (rc={rc})", flush=True)
        ok += rc == 0
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                print(f"  ✕ {ad}: çapa bulunamadı", flush=True)
                continue
            rc = kos(d)
            istenen = 2 if beklenen == "V1" else 1
            print(f"  {'✓' if rc == istenen else '✕'} {ad} → {beklenen} (rc={rc}, beklenen {istenen})", flush=True)
            ok += rc == istenen
            shutil.rmtree(d, ignore_errors=True)
        for ad, dosya, eski, yeni in KONTROLLER:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                print(f"  ✕ {ad}: çapa bulunamadı", flush=True)
                continue
            rc = kos(d)
            print(f"  {'✓' if rc == 0 else '✕'} {ad} yeşil kalır (rc={rc})", flush=True)
            ok += rc == 0
            shutil.rmtree(d, ignore_errors=True)
    print(f"MUTASYON {ok}/{toplam}")
    return 0 if ok == toplam else 1


if __name__ == "__main__":
    raise SystemExit(main())

#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
İSTEK SELİ — MUTASYON KOŞUCUSU (2026-10-02)

⚠ BU BİR NÖBET DEĞİLDİR, KOŞUCUDUR — keşif desenini bilerek taşımaz
(kuyruk `raise SystemExit`; emsal `ws_geri_cekilme_mutasyon.py`).
⚠ CANLI AĞACA DOKUNULMAZ: `CryptoHighway/` APFS klonuyla (`cp -c -R`) GEÇİCİ
gölgeye kopyalanır; her mutasyon gölgede uygulanır, nöbet `--kok` / `--envanter`
ile gölgeyi ölçer. Canlı ağacın baytları koşudan önce ve sonra karşılaştırılır.
⚠ SIFIRINCI SORU: mutasyon metni gerçekten değiştirdi mi? Değişmediyse adım
UYGULANMADI ve başarısızdır.

Kullanım:  python3 tools/numbers/istek_seli_mutasyon.py
"""
from __future__ import annotations

import hashlib
import shutil
import subprocess
import tempfile
from pathlib import Path

BURASI = Path(__file__).resolve().parent
GUARD = BURASI / "istek_seli_guard.py"
ENVANTER = BURASI / "istek_seli_envanter.tsv"
DEPO = BURASI.parents[1]
KAYNAK = DEPO / "CryptoHighway"

GRAFIK = "SK/Terminal/SKFiyatGrafigi.swift"
TIK = "Service/RealTime/PriceTickService.swift"
POLITIKA = "Service/RealTime/IstekGeriCekilme.swift"
ENV = "@envanter"

YOKLAMA = '''
    func yeniYoklama() async {
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(1))
        }
    }
}
'''

# (ad, dosya, eski, yeni, beklenen işaret, anlam) — işaret None = YEŞİL kalmalı, "VAKUM" = çıkış 2
MUTASYONLAR = [
    ("K1", GRAFIK, "//  ═══ İSTEK SELİ (2026-10-02", "//  ═══ İSTEK SELİ [kontrol] (2026-10-02", None,
     "yorum — YEŞİL kalmalı"),
    ("M1", GRAFIK, "                guard s != sonSoket else { return }\n", "", "S2",
     "önceki değer kilidi düştü → ölçülen hata: her yeniden abonelikte `.connected` → istek"),
    ("M2", GRAFIK, "await IstekGeriCekilme.kos(\n                    etkin: { etkin },\n                    getir: { await yukle() },\n"
                   "                    uyu: { try await Task.sleep(for: .seconds($0)) })",
     "_ = await yukle()", "S3", "döngü atlandı → boş yanıtta geri çekilme yok"),
    ("M3", GRAFIK, '.task(id: "\\(sembol)|\\(etkin)|\\(uyandirma)")', '.task(id: "\\(sembol)|\\(gorunur)|\\(uyandirma)")',
     "S3", "anahtar önde bilgisini taşımaz → arkadayken istek sürer"),
    ("M4", GRAFIK, "UIApplication.willResignActiveNotification", "UIApplication.didReceiveMemoryWarningNotification",
     "S3", "önde bilgisi okunmaz"),
    ("M5", POLITIKA, "return d / 2 + d / 2 * r", "return 0", "S1",
     "gecikme sıfır → boş yanıtta sel (fikstür B1)"),
    ("M6", POLITIKA, "let r = rastgele.isFinite ? min(max(rastgele, 0), 1) : 0", "let r = 1.0", "S1",
     "sarsıntı yok → 400 cihaz aynı saniyede (fikstür J1)"),
    ("M7", POLITIKA, "let d = sinirli ? tavan : WSGeriCekilme.gecikme(deneme: deneme, tavan: tavan)",
     "let d = WSGeriCekilme.gecikme(deneme: deneme, tavan: tavan)", "S1", "429 tavana sıçramaz (fikstür R1)"),
    ("M8", POLITIKA, "while !Task.isCancelled, etkin() {", "while !Task.isCancelled {", "S1",
     "ekran kapalı okunmaz → kapalıyken istek (fikstür K1/K2)"),
    ("M9", TIK, "        guard Date() >= sonrakiIzin else { return }  // geri çekilme sürüyor\n", "", "S4",
     "tik kapısı yok → hata/429'da 5 s'de bir dövmeye devam"),
    ("M10", TIK, "                    self.basarisiz(sinirli: false)\n                    return", "                    return",
     "S4", "boş olcum geri çekilme saymaz (Binance kapalı hâli; X227 /market/prices)"),
    ("M11", "ViewModel/CoinStatsViewModel.swift", "import Foundation",
     "import Foundation\nprivate let selSaati = Timer.publish(every: 5, on: .main, in: .common)", "S4",
     "/market/ çağıran dosyaya geri çekilmesiz zamanlayıcı"),
    ("M12", "SK/Terminal/SKJetonKarti.swift", "__SON__", YOKLAMA, "S5",
     "deftere girmemiş yeni yoklama döngüsü"),
    ("M13", ENV, "View/Auth/AuthOptions.swift\t1\tagsiz", "View/Auth/AuthOptions.swift\t1\tsabit-kadans", "S5",
     "açık istisna sayısı tabanı aşar (mandal)"),
    ("M14", ENV, "Service/RealTime/PriceTickService.swift\t1\t", "Service/RealTime/PriceTickService.swift\t2\t", "S5",
     "defter sayısı keşifle tutmuyor"),
    ("M15", ENV, "SK/Terminal/SKEmirPaneli.swift\t1\thata-durur", "SK/Terminal/SKEmirPaneli.swift\t1\tgeri-cekilmeli",
     "S5", "geri çekilme okumayan dosyaya sahte sınıf"),
    ("M16", ENV, "# MANDAL sabit-kadans = 15\n", "", "VAKUM", "mandal satırı yok → ölçülemedi"),
]


def agac_ozeti() -> str:
    h = hashlib.sha256()
    for p in sorted(KAYNAK.rglob("*.swift")) + [ENVANTER]:
        h.update(str(p).encode())
        h.update(p.read_bytes())
    return h.hexdigest()


def kos(golge: Path, dosya: str, eski: str, yeni: str) -> tuple[int | None, str]:
    kok = golge / "CryptoHighway"
    env = golge / "envanter.tsv"
    shutil.copyfile(ENVANTER, env)
    hedef = env if dosya == ENV else kok / dosya
    once = hedef.read_text(encoding="utf-8")
    if eski == "__SON__":
        i = once.rstrip().rfind("}")
        sonra = once[:i] + YOKLAMA.lstrip("\n")
    else:
        sonra = once.replace(eski, yeni, 1)
    if sonra == once:
        return None, "UYGULANMADI"
    hedef.write_text(sonra, encoding="utf-8")
    try:
        r = subprocess.run(["python3", str(GUARD), "--kok", str(kok), "--envanter", str(env)],
                           capture_output=True, text=True, timeout=900)
    finally:
        hedef.write_text(once, encoding="utf-8")
    return r.returncode, r.stdout


def main() -> int:
    once = agac_ozeti()
    basarisiz = 0
    with tempfile.TemporaryDirectory(prefix="sk-sel-golge-") as d:
        golge = Path(d)
        subprocess.run(["cp", "-c", "-R", str(KAYNAK), str(golge / "CryptoHighway")], check=True)
        for ad, dosya, eski, yeni, isaret, anlam in MUTASYONLAR:
            kod, cikti = kos(golge, dosya, eski, yeni)
            if isaret is None:
                iyi = kod == 0
            elif isaret == "VAKUM":
                iyi = kod == 2
            else:
                iyi = kod == 1 and f"✕ {isaret}" in cikti
            basarisiz += 0 if iyi else 1
            satir = next((l.strip() for l in cikti.splitlines() if isaret and f"✕ {isaret}" in l),
                         (cikti.strip().splitlines() or [""])[-1 if kod == 0 else 0])
            print(f"{'✓' if iyi else '✕'} {ad} [{isaret or 'YEŞİL'}] {anlam}\n     → çıkış {kod}: {satir[:220]}")
        # Taban (92cf0053) kontrolü: ölçülen hatanın kendisi kırmızı yanmalı.
        eski = subprocess.run(["git", "-C", str(DEPO), "show", f"92cf0053:CryptoHighway/{GRAFIK}"],
                              capture_output=True, text=True)
        if eski.returncode == 0:
            kod, cikti = kos(golge, GRAFIK, (KAYNAK / GRAFIK).read_text(encoding="utf-8"), eski.stdout)
            iyi = kod == 1 and "✕ S2" in cikti and "✕ S3" in cikti
            basarisiz += 0 if iyi else 1
            print(f"{'✓' if iyi else '✕'} T0 [S2+S3] taban 92cf0053 grafiği (ölçülen sel) → çıkış {kod}")
        else:
            basarisiz += 1
            print("✕ T0 taban grafiği okunamadı (git show) — ÖLÇÜLEMEDİ")
    sonra = agac_ozeti()
    if once != sonra:
        print("🔴 CANLI AĞAÇ DEĞİŞTİ — koşucu gölge dışına yazdı")
        return 1
    toplam = len(MUTASYONLAR) + 1
    print(f"{'✅' if basarisiz == 0 else '🔴'} İSTEK SELİ MUTASYON: {toplam - basarisiz}/{toplam} beklenen sonuç · canlı ağaç bayt bayt aynı")
    return 0 if basarisiz == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())

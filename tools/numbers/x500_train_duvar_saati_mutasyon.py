"""
`x500_train_duvar_saati_guard` mutasyon sınavı (#500).

Kaynağı GEÇİCİ bir kopyaya alır (çalışma ağacına yazmaz), her mutasyonu tek tek uygular ve nöbetin KIRMIZI döndüğünü
ölçer. Mutasyonsuz kopya YEŞİL olmalı; kontrol mutantı (yalnız yorum) YEŞİL kalmalı. Çapa tek değilse «KURULAMADI».
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
O = "CryptoHighway/SK/Sunum/SKOyunSaati.swift"
R = "CryptoHighway/SK/Sunum/SKSunumKurali.swift"
T = "CryptoHighway/SK/Train/SKTurDurumu.swift"
K = "CryptoHighway/SK/Train/Kalip/SKKalipCagri.swift"
U = "CryptoHighway/SK/Kabuk/SKUstBar.swift"

MUTASYONLAR = [
    ("M1 Train ofsetli saati okur (eski #434)", T, "{ SKOyunSaati.ortak.trainSaat }", "{ SKOyunSaati.ortak.saat }"),
    ("M2 trainSaat ofsetli epochMs ile hizalanır", O, "trainSaat.hizala(sunucuEpochMs: cevap.duvarEpochMs,", "trainSaat.hizala(sunucuEpochMs: cevap.epochMs,"),
    ("M3 duvar anı ofseti ekler (işaret ters)", R, "var duvarEpochMs: Int64 { epochMs - (saatOfsetMs ?? 0) }", "var duvarEpochMs: Int64 { epochMs + (saatOfsetMs ?? 0) }"),
    ("M4 duvar anı ofseti yok sayar", R, "var duvarEpochMs: Int64 { epochMs - (saatOfsetMs ?? 0) }", "var duvarEpochMs: Int64 { epochMs }"),
    ("M5 saatOfsetMs zorunlu (eski sunucu çözülmez)", R, "    let iso: String?\n    let saatOfsetMs: Int64?\n", "    let iso: String?\n    let saatOfsetMs: Int64\n"),
    ("M6 Train dışı saat duvar anına kayar", O, "saat.hizala(sunucuEpochMs: cevap.epochMs, cihazEpochMs: cihaz,", "saat.hizala(sunucuEpochMs: cevap.duvarEpochMs, cihazEpochMs: cihaz,"),
    ("M7 iki saat ayrı cihaz anıyla", O, "trainSaat.hizala(sunucuEpochMs: cevap.duvarEpochMs, cihazEpochMs: cihaz,", "trainSaat.hizala(sunucuEpochMs: cevap.duvarEpochMs, cihazEpochMs: kaynak.cihazEpochMs,"),
    ("M8 Train dışı yüzey trainSaat okur (deneme çipi)", U, "sunucuFarkiMs: SKOyunSaati.ortak.saat.sunucuFarkiMs)\n        if let d", "sunucuFarkiMs: SKOyunSaati.ortak.trainSaat.sunucuFarkiMs)\n        if let d"),
    ("M9 kapı bitiş ms'inde açık (> yerine >=)", K, "        return simdi >= bitis\n", "        return simdi > bitis\n"),
]
KONTROL = ("K yalnız yorum değişir", O, "    /// #500 · Train saati:", "    /// #500 · train saati:")


def kos(kok: Path) -> int:
    return subprocess.run([sys.executable, str(kok / "tools/numbers/x500_train_duvar_saati_guard.py")],
                          env={**os.environ, "SK_X500_KOK": str(kok)},
                          stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=300).returncode


def uygula(kok: Path, rel: str, eski: str, yeni: str):
    p = kok / rel
    asil = p.read_text(encoding="utf-8")
    if asil.count(eski) != 1:
        return None
    p.write_text(asil.replace(eski, yeni), encoding="utf-8")
    return asil


def main() -> int:
    with tempfile.TemporaryDirectory() as g:
        gecici = Path(g)
        shutil.copytree(KOK / "CryptoHighway/SK", gecici / "CryptoHighway/SK")
        (gecici / "tools/numbers").mkdir(parents=True)
        shutil.copy2(KOK / "tools/numbers/x500_train_duvar_saati_guard.py", gecici / "tools/numbers/x500_train_duvar_saati_guard.py")
        if kos(gecici) != 0:
            print("🔴 MUTASYON SINAVI: mutasyonsuz kopya kırmızı — sınav geçersiz")
            return 1
        oldu, kalan = 0, []
        for ad, rel, eski, yeni in MUTASYONLAR:
            asil = uygula(gecici, rel, eski, yeni)
            if asil is None:
                kalan.append(f"{ad}: KURULAMADI (çapa tek değil)")
                continue
            try:
                if kos(gecici) == 1:
                    oldu += 1
                else:
                    kalan.append(f"{ad}: YAŞADI (nöbet yeşil kaldı)")
            finally:
                (gecici / rel).write_text(asil, encoding="utf-8")
        ad, rel, eski, yeni = KONTROL
        asil = uygula(gecici, rel, eski, yeni)
        if asil is None:
            kalan.append(f"{ad}: KURULAMADI")
        else:
            try:
                if kos(gecici) != 0:
                    kalan.append(f"{ad}: kontrol KIRMIZI (nöbet yorumla kırılıyor)")
            finally:
                (gecici / rel).write_text(asil, encoding="utf-8")
        if kalan:
            print(f"🔴 MUTASYON {oldu}/{len(MUTASYONLAR)}:")
            for k in kalan:
                print(f"   ✕ {k}")
            return 1
        print(f"✅ MUTASYON {oldu}/{len(MUTASYONLAR)} kırmızı + kontrol yeşil: her mutasyon x500_train_duvar_saati_guard'ı düşürdü")
        return 0


# Mutasyon betiği nöbet DEĞİLDİR: keşif deseni tek parça yazılmaz. Elle koşum:
#   python3 tools/numbers/x500_train_duvar_saati_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)

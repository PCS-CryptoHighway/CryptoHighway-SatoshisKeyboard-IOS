"""
`sk_kapali_offline_guard` mutasyon sınavı (Blok 208).

Kaynağı GEÇİCİ bir kopyaya alır (çalışma ağacına yazmaz — eşzamanlı düzenleme
kaybı dersi), her mutasyonu tek tek uygular ve nöbetin KIRMIZI döndüğünü
ölçer. Önce mutasyonsuz kopyada YEŞİL olmalı. Bir mutasyon tutmazsa (çapa
metni kaynakta yok) "KURULAMADI" sayılır ve sınav kırmızıdır.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_kapali_offline_guard.py"

MUTASYONLAR = [
    ("M1 Events kartı ayrımı siler", "SK/Ekranlar/Events/SKEventsKoku.swift",
     "servis.kapali ? SKM3KokDurumu.kapali.metin : SKM3KokDurumu.offline.metin", "SKM3KokDurumu.offline.metin"),
    ("M2 Events hata metni OFFLINE'a döner", "SK/Servis/SKEventServisi.swift",
     'case .modulKapali: return ("sk.m3.durum.kapali", "NOT OPEN ON THIS SERVER")',
     'case .modulKapali: return ("sk.m3.durum.offline", "OFFLINE · NOT CONNECTED")'),
    ("M3 Arcade 404'ü kapalı saymaz", "SK/Servis/SKArcadeSalonServisi.swift",
     "kapali = SKArcadeHatasi.sinifla(error) == .modulKapali", "kapali = false"),
    ("M4 MergeFall bitiş satırı ayrımı siler", "SK/MergeFall/SKMergeFallKatmanlari.swift",
     "oyun.bitisHatasi == .modulKapali ? SKM3KokDurumu.kapali.metin : SKM3KokDurumu.offline.metin",
     "SKM3KokDurumu.offline.metin"),
    ("M5 MergeFall okuması yine try?", "SK/MergeFall/SKMergeFallOyunu.swift",
     "async let k = Self.sonuc { try await SKMergeFallServisi.kurul() }",
     "async let k = try? SKMergeFallServisi.kurul()"),
    ("M6 Manipulation board yine try?", "SK/Ekranlar/Manipulation/SKManipulationEkrani.swift",
     "            board = try await SKPiyasaServisi.ortak.board()\n            boardDurumu = .hazir",
     "            board = try? await SKPiyasaServisi.ortak.board()\n            boardDurumu = .hazir"),
    ("M7 Kaynak İzi 404'ü OFFLINE sayar", "SK/KaynakIzi/SKKaynakIziDeposu.swift",
     "self?.durum = Self.kapaliMi(error) ? .kapali : .offline", "self?.durum = .offline"),
    ("M7b Kaynak İzi canlı ölçüm 404'ü OFFLINE sayar", "SK/KaynakIzi/SKKaynakIziDeposu.swift",
     "                durum = Self.kapaliMi(error) ? .kapali : .offline", "                durum = .offline"),
    ("M8 Kata merdiveni kapalı sözünü çizmez", "View/Main/Games/FightArena/DojoGateView.swift",
     "SKYuzeyDurumu(metin: SKM3KokDurumu.kapali.metin)", "SKYuzeyDurumu(metin: SKM3KokDurumu.offline.metin)"),
    ("M9 Fight Arena düşüşü yine sessiz", "ViewModel/FightArenaViewModel.swift",
     "if case .failure = sonuc, self?.home == nil { self?.okunamadi = true }", "_ = sonuc"),
    ("M10 yeni ekran 404'ü OFFLINE basar (LSA)", "SK/Lsa/SKLsaEkrani.swift",
     "vm.kapali ? SKM3KokDurumu.kapali.metin : SKM3KokDurumu.offline.metin", "SKM3KokDurumu.offline.metin"),
]


def kos(kok: Path) -> int:
    return subprocess.run([sys.executable, str(NOBET)], env={**os.environ, "SK_KAPALI_KOK": str(kok)},
                          stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).returncode


def main() -> int:
    with tempfile.TemporaryDirectory() as g:
        gecici = Path(g)
        shutil.copytree(KOK / "CryptoHighway", gecici / "CryptoHighway",
                        ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.json", "*.strings", "*.ttf", "*.otf"))
        if kos(gecici) != 0:
            print("🔴 MUTASYON SINAVI: mutasyonsuz kopya kırmızı — sınav geçersiz")
            return 1
        oldu, kalan = 0, []
        for ad, rel, eski, yeni in MUTASYONLAR:
            p = gecici / "CryptoHighway" / rel
            asil = p.read_text(encoding="utf-8")
            if asil.count(eski) != 1:
                kalan.append(f"{ad}: KURULAMADI (çapa {asil.count(eski)} kez)")
                continue
            p.write_text(asil.replace(eski, yeni), encoding="utf-8")
            try:
                if kos(gecici) == 1:
                    oldu += 1
                else:
                    kalan.append(f"{ad}: YAŞADI (nöbet yeşil kaldı)")
            finally:
                p.write_text(asil, encoding="utf-8")
        if kalan:
            print(f"🔴 MUTASYON {oldu}/{len(MUTASYONLAR)}:")
            for k in kalan:
                print(f"   ✕ {k}")
            return 1
        print(f"✅ MUTASYON {oldu}/{len(MUTASYONLAR)}: her mutasyon sk_kapali_offline_guard'ı kırmızıya düşürdü")
        return 0


# Mutasyon betiği nöbet DEĞİLDİR: keşif deseni tek parça yazılmaz
# (emsal `odul_seridi_mutasyon.py`). Elle koşum:
#   python3 tools/numbers/sk_kapali_offline_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)

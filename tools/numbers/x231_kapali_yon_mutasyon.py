"""
`x231_kapali_yon_guard` mutasyon sınavı (KARAR 167 · sk-orkestra #231).

Kaynağı GEÇİCİ bir kopyaya alır (çalışma ağacına yazmaz — eşzamanlı düzenleme
kaybı dersi), her mutasyonu tek tek uygular ve nöbetin KIRMIZI döndüğünü
ölçer. Önce mutasyonsuz kopyada YEŞİL olmalı. Çapa kaynakta tam bir kez
bulunmazsa "KURULAMADI" sayılır ve sınav kırmızıdır.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x231_kapali_yon_guard.py"
L = "Localization/"

MUTASYONLAR = [
    ("M1 kendine yönlendirir", "SK/Kabuk/SKKapaliYon.swift", "yol != kendi,\n", "\n"),
    ("M2 açıklığı bilinmeyene gider", "SK/Kabuk/SKKapaliYon.swift",
     "                  SKRayKoku.acikligiBilinir(yol), !kapali(cip.hedef)", "                  !kapali(cip.hedef)"),
    ("M3 kapısı kapalı çipe gider", "SK/Kabuk/SKKapaliYon.swift",
     "SKRayKoku.acikligiBilinir(yol), !kapali(cip.hedef)", "SKRayKoku.acikligiBilinir(yol)"),
    ("M4 Pro yedeği yok", "SK/Kabuk/SKKapaliYon.swift", "        return .proKoku\n    }\n}",
     "        return .cip(.settings, ad: \"SETTINGS\", dilAnahtari: \"sk.cip.settings\")\n    }\n}"),
    ("M5 Classic'te de çizer", "SK/Kabuk/SKKapaliYon.swift", "if SKKabukSecimi.ortak.mod == .sk {", "if true {"),
    ("M6 kilit rozeti", "SK/Kabuk/SKKapaliYon.swift", "            .accessibilityIdentifier(\"sk.kapali.yon\")",
     "            .accessibilityIdentifier(\"sk.kapali.yon\")\n            Image(systemName: \"lock.fill\")"),
    ("M7 açıklık M4 köklerini sayar", "SK/Ekranlar/SKRayKoku.swift",
     "ekranlar[yol] != nil || kabuk2Sayfalari.contains(yol) || trainKokleri.contains(yol)",
     "ekranlar[yol] != nil || kabuk2Sayfalari.contains(yol) || trainKokleri.contains(yol) || m4Kokleri.contains(yol)"),
    ("M8 iskelet düğmesi düşer", "SK/Ekranlar/SKM3KokIskeleti.swift",
     "                if durum == .kapali { SKKapaliYonDugmesi(kendi: yol) }\n", ""),
    ("M9 Council kendi yolunu vermez", "SK/Ekranlar/SKCouncilKoku.swift", ", yol: .council)", ")"),
    ("M10 LASER düğmesi düşer", "SK/Lfk/SKLaserEkrani.swift",
     "if !(vm.hesap) && vm.kapali { SKKapaliYonDugmesi(kendi: .laser) }", ""),
    ("M11 BTC FALL kapalıda START kalır", "SK/BtcFall/SKBtcFallKatmanlari.swift",
     "            SKKapaliYonDugmesi(kendi: .btcFall)\n", "            EmptyView()\n"),
    ("M12 Paketler düğmesi düşer", "SK/Paket/SKPaketlerKoku.swift",
     "        if case .kapali = servis.durum { SKKapaliYonDugmesi(kendi: .skPacks) }\n", ""),
    ("M13 TR arena yine sunucu der", L + "tr.lproj/SKArena.strings",
     '"arena.error.closed" = "ŞU AN KAPALI";', '"arena.error.closed" = "BU SUNUCUDA AÇIK DEĞİL";'),
    ("M14 EN ilerleme yine yet", L + "en.lproj/SKIlerleme.strings",
     '"ilerleme.adimlar.yok" = "No step of the path is open right now.";',
     '"ilerleme.adimlar.yok" = "No step of the path is open yet.";'),
    ("M15 EN yedek ayrışır", "SK/Kabuk/SKKabukMetin.swift",
     '"kabuk.kapi.ipucu": "Closed right now",', '"kabuk.kapi.ipucu": "Closed on the server right now",'),
    ("M16 düğme anahtarı TR'de yok", L + "tr.lproj/SKKabuk.strings", '"kabuk.kapali.yon" = "%@ ›";\n', ""),
    ("M18 Streak düğmesi düşer", "SK/Ekranlar/SKStreakKoku.swift",
     "                    if d == .kapali { SKKapaliYonDugmesi(kendi: .skStreak) }   // KARAR 167 (2) · #231\n", ""),
    ("M19 Manipulation düğmesi düşer", "SK/Ekranlar/Manipulation/SKManipulationEkrani.swift",
     "if case .kapali = model.durum { SKKapaliYonDugmesi(kendi: .manipulation) }", ""),
    ("M20 DojoGate düğmesi düşer", "View/Main/Games/FightArena/DojoGateView.swift",
     "                SKKapaliYonDugmesi(kendi: .fightArena)\n", ""),
    ("M21 TR hafta satırı yine sunucu/henüz", "Localization/tr.lproj/SKIlerleme.strings",
     '"ilerleme.hafta.sayilmiyor" = "şu an sayılmıyor";', '"ilerleme.hafta.sayilmiyor" = "oyun sunucusunda henüz sayılmıyor";'),
    ("M22 TR m3 kapalı yine sunucu der", L + "tr.lproj/Localizable.strings",
     '"sk.m3.durum.kapali" = "ŞU AN KAPALI";', '"sk.m3.durum.kapali" = "BU SUNUCUDA AÇIK DEĞİL";'),
    ("M23 Swift yedeği eski söz", "SK/Train/SKTrainServisi.swift",
     '("sk.m3.durum.kapali", "CLOSED RIGHT NOW")', '("sk.m3.durum.kapali", "NOT OPEN ON THIS SERVER")'),
    ("M17 Train düğmesi düşer", "SK/Train/SKTrainKoku.swift",
     "                if kok.durum == .kapali { SKKapaliYonDugmesi(kendi: nil) }   // KARAR 167 (2) · #231\n", ""),
]


def kos(kok: Path) -> int:
    return subprocess.run([sys.executable, str(NOBET)], env={**os.environ, "SK_X231_KOK": str(kok)},
                          stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).returncode


def main() -> int:
    with tempfile.TemporaryDirectory() as g:
        gecici = Path(g)
        shutil.copytree(KOK / "CryptoHighway", gecici / "CryptoHighway",
                        ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.json", "*.ttf", "*.otf"))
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
        print(f"✅ MUTASYON {oldu}/{len(MUTASYONLAR)}: her mutasyon x231_kapali_yon_guard'ı kırmızıya düşürdü")
        return 0


# Mutasyon betiği nöbet DEĞİLDİR: keşif deseni tek parça yazılmaz
# (emsal `sk_kapali_offline_mutasyon.py`). Elle koşum:
#   python3 tools/numbers/x231_kapali_yon_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)

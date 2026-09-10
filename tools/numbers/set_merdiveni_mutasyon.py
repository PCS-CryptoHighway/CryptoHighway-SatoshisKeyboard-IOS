#!/usr/bin/env python3
"""
SET MERDİVENİ — MUTASYON SINAVI (2026-09-10 · 21.6)

Nöbetin ISIRDIĞINI kanıtlar: her mutasyon KENDİ yasasını kırar, kontrol
örnekleri YEŞİL kalır. Ve her mutasyon `swiftc -parse` ile DERLENEBİLİR
olduğu doğrulanır — derlenmeyen mutasyon kanıt değildir.

⚠ YEDEK ÖNCE DİSKE: `finally` öldürülen süreçte KOŞMAZ. Her adım kaynağı
  yedekten GERİ YÜKLEYEREK başlar; süreç ortada ölse bile dosyalar
  `<yedek>/` altında bozulmamış durur ve elle geri konabilir.

Kullanım: python3 tools/numbers/set_merdiveni_mutasyon.py
"""

from __future__ import annotations

import shutil
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
SERIT = KOK / "CryptoHighway/Components/Identity/IdentityLadderRail.swift"
EN = KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings"
NOBET = KOK / "tools/numbers/set_merdiveni_guard.py"

YEDEK = KOK / "reports/set-merdiveni-mutasyon"
GUNLUK = YEDEK / "karne.txt"

DOSYALAR = {"serit": SERIT, "en": EN}


def yedekle() -> None:
    YEDEK.mkdir(parents=True, exist_ok=True)
    for ad, p in DOSYALAR.items():
        shutil.copy2(p, YEDEK / f"{ad}.orijinal")


def geri_yukle() -> None:
    for ad, p in DOSYALAR.items():
        shutil.copy2(YEDEK / f"{ad}.orijinal", p)


def yaz(satir: str) -> None:
    print(satir)
    with GUNLUK.open("a", encoding="utf-8") as f:
        f.write(satir + "\n")


def nobet() -> int:
    return subprocess.run([sys.executable, str(NOBET)],
                          capture_output=True, text=True, cwd=str(KOK)).returncode


def ayrisir_mi() -> bool:
    """Mutasyon geçerli Swift mi — derlenmeyen mutasyon kanıt DEĞİLDİR."""
    r = subprocess.run(["swiftc", "-parse", str(SERIT)],
                       capture_output=True, text=True, cwd=str(KOK))
    return r.returncode == 0


def degistir(p: Path, eski: str, yeni: str) -> bool:
    s = p.read_text(encoding="utf-8")
    if eski not in s:
        return False
    p.write_text(s.replace(eski, yeni, 1), encoding="utf-8")
    return True


# (ad, yasa, uygulayıcı, beklenen_çıkış)  — çıkış 1 = kırmızı, 0 = yeşil
MUTASYONLAR = [
    ("M1", "Y2 · brandGold YALNIZ 5/5",
     lambda: degistir(SERIT, "case .cevap, .durus: return hat.accent",
                      "case .cevap, .durus: return Color.brandGold"), 1),
    ("M2", "Y1 · kanalsız içerik yok",
     lambda: degistir(SERIT, 'AppLocale.t("identity.ladder.channel"))\n',
                      'AppLocale.t("identity.ladder.header"))\n'), 1),
    # M2b — kanal cümlesi GÖREN oyuncuda durur ama VoiceOver'dan düşerse:
    # aynı yasanın ikinci yüzü. M2 ilk turda YEŞİL kaldığı için yasa
    # güçlendirildi; ikizi de sınanmadan kapatılmaz ([[feedback_ikiz_ekran]]).
    ("M2b", "Y1 · kanal VoiceOver'da da geçer",
     lambda: degistir(SERIT, 'parcalar.append(AppLocale.t("identity.ladder.channel"))',
                      'parcalar.append(AppLocale.t("identity.ladder.header"))'), 1),
    ("M3", "Y3 · kilitli basamak GÖRÜNÜR",
     lambda: degistir(SERIT, "                    Text(IdentityLadder.sartCumlesi(basamak,",
                      "                    EmptyView()\n                    Text(IdentityLadder.sartCumlesi(basamak,"), 1),
    ("M4", "Y7 · ölçülmemiş hareket girmez",
     lambda: degistir(SERIT, ".frame(width: normalize(7), height: normalize(7))",
                      ".frame(width: normalize(7), height: normalize(7))\n"
                      "                .animation(.easeInOut(duration: 0.3), value: sahiplenilen)"), 1),
    ("M5", "Y4 · son eşik codes.count'ten TÜRETİLİR",
     lambda: degistir(SERIT, "case .ad: return toplam", "case .ad: return 5"), 1),
    ("M6", "Y5 · sahte aciliyet yok",
     lambda: degistir(EN, '"identity.ladder.channel" = "Pieces fall in LFA.',
                      '"identity.ladder.channel" = "LAST CHANCE. Pieces fall in LFA.'), 1),
    ("M7", "Y8 · 5/5 gerçeğinin ikinci kaynağı doğmaz",
     lambda: degistir(SERIT, "    /// Bu basamak AÇILDI mı.",
                      "    static func isComplete(_ n: Int, toplam: Int) -> Bool { n >= toplam }\n\n"
                      "    /// Bu basamak AÇILDI mı."), 1),
    ("M8", "Y9 · şerit bir OKUMADIR, kapı değil",
     lambda: degistir(SERIT, "        .accessibilityElement(children: .combine)",
                      "        .onTapGesture { }\n        .accessibilityElement(children: .combine)"), 1),
    # ── KONTROL 1: alakasız ama GERÇEK bir düzenleme → nöbet yeşil kalmalı.
    ("K1", "KONTROL · boşluk değişikliği nöbeti tetiklemez",
     lambda: degistir(SERIT, "VStack(alignment: .leading, spacing: normalizeHeight(6))",
                      "VStack(alignment: .leading, spacing: normalizeHeight(7))"), 0),
    # ── KONTROL 2: YASAK sözcükleri YORUMA yaz → nöbet yorumu kod sanmamalı.
    #    ([[feedback_yorum_kodu_taklit_eder]] — bu depoda üç kez ısırdı.)
    ("K2", "KONTROL · yorumdaki yasak sözcük kod sayılmaz",
     lambda: degistir(SERIT, "import SwiftUI",
                      "// LAST CHANCE · withAnimation(.easeInOut(duration: 0.3)) · "
                      "EmptyView() · BUSHIDO_ZANSHIN_BLADE · priceGold\n"
                      "import SwiftUI"), 0),
]


def main() -> int:
    YEDEK.mkdir(parents=True, exist_ok=True)
    GUNLUK.write_text("", encoding="utf-8")
    yedekle()
    yaz(f"YEDEK: {YEDEK}")

    geri_yukle()
    m0 = nobet()
    yaz(f"M0 (temiz)            → çıkış {m0}  [{'✅ yeşil' if m0 == 0 else '🔴'}]")
    if m0 != 0:
        yaz("🔴 M0 yeşil değil — mutasyon sınavı anlamsız, durduruldu.")
        return 2

    basarisiz = 0
    for ad, yasa, uygula, beklenen in MUTASYONLAR:
        geri_yukle()
        if not uygula():
            yaz(f"{ad} {yasa}: 🔴 MUTASYON UYGULANAMADI (çapa metni bulunamadı) — "
                "sıfırıncı soru: mutasyon gerçekten uygulandı mı?")
            basarisiz += 1
            continue
        ayristi = ayrisir_mi()
        kod = nobet()
        tamam = (kod == beklenen) and ayristi
        damga = "✅" if tamam else "🔴"
        yaz(f"{ad} {yasa}: çıkış {kod} (beklenen {beklenen}) · "
            f"swiftc -parse {'OK' if ayristi else 'BAŞARISIZ'}  {damga}")
        if not tamam:
            basarisiz += 1

    geri_yukle()
    son = nobet()
    yaz(f"GERİ YÜKLEME sonrası   → çıkış {son}  [{'✅ yeşil' if son == 0 else '🔴'}]")
    if son != 0:
        basarisiz += 1

    yaz("")
    if basarisiz:
        yaz(f"🔴 MUTASYON SINAVI: {basarisiz} kalem beklendiği gibi davranmadı.")
        return 1
    yaz(f"✅ MUTASYON SINAVI TAM: {len(MUTASYONLAR) - 2} mutasyon kendi yasasini "
        "kırdı, 2 kontrol yeşil kaldı, hepsi geçerli Swift.")
    return 0


# ⚠ KEŞİF DESENİ BİLEREK TEK PARÇA YAZILMADI (2026-09-10): bu betik KAYNAĞI
# DEĞİŞTİRİR; `tools/nobetler.sh` deseni taşıyan her .py dosyasını nöbet
# sayıp PARALEL koşar ve bu betik öteki nöbetlerin okuduğu ağacı oyardı
# (TestFlight 347 kapısı: EN sözlüğü mutasyondayken 0 anahtar okundu).
# nobetler.sh artık `*_mutasyon.py` deseni taşırsa KIRMIZI yanar.
# Elle koşum:  python3 tools/numbers/set_merdiveni_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)

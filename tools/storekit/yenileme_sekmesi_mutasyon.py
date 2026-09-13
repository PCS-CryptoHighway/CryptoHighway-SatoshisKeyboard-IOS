#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""YENİLEME CÜMLESİ YALNIZ ABONELİK SEKMESİNDE — mutasyon sınavı (2026-09-14).

`deneme_vaadi_kapisi_guard`a eklenen dört yasayı sınar. Her mutasyon KENDİ
yasasını kırar; iki KONTROL yeşil KALMAK zorundadır.

⚠ YEDEK ÖNCE DİSKE: `finally` öldürülen süreçte KOŞMAZ.
⚠ 21.108 dersi: kaçan mutasyon önce SINIFLANDIRILIR — yasa mı kör, nişan mı
  kötü. "Dosya değişti" doğru yere değildi demek değildir.
"""
import shutil
import subprocess
import sys
from datetime import date
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/storekit/deneme_vaadi_kapisi_guard.py"
EKRAN = KOK / "CryptoHighway/View/Main/Purchase/PurchaseScreen.swift"
EN = KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR = KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings"
HEDEFLER = [EKRAN, EN, TR]

KARNE = KOK / "karne/yenileme-sekmesi"
YEDEK = KARNE / "yedek"
RAPOR = KARNE / f"mutasyon-{date.today().isoformat()}.txt"
KALICI = KOK / f"ContentPacks/yenileme-sekmesi-mutasyon-karnesi-{date.today().isoformat()}.txt"


def yedekle() -> None:
    if YEDEK.exists():
        shutil.rmtree(YEDEK)
    YEDEK.mkdir(parents=True)
    for i, h in enumerate(HEDEFLER):
        shutil.copy2(h, YEDEK / f"{i}-{h.name}")


def geri_yukle() -> None:
    for i, h in enumerate(HEDEFLER):
        shutil.copy2(YEDEK / f"{i}-{h.name}", h)


def yaz(satir: str) -> None:
    with RAPOR.open("a", encoding="utf-8") as f:
        f.write(satir + "\n")
    print(satir)


def nobet_kos() -> tuple[int, str]:
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True,
                       text=True, cwd=str(KOK))
    return p.returncode, (p.stdout + p.stderr)


def degistir(hedef: Path, eski: str, yeni: str) -> bool:
    s = hedef.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        return False
    hedef.write_text(s.replace(eski, yeni, 1), encoding="utf-8")
    return True


def adim(ad: str, beklenen: str, kural: str, hedef: Path, eski: str, yeni: str) -> str:
    if not degistir(hedef, eski, yeni):
        geri_yukle()
        yaz(f"{ad:<5} {'(ÇIPA YOK — UYGULANMADI)':<40} bekle={beklenen:<8} "
            "!!! ESLESMEDI — KANIT DEGIL !!!")
        yaz(f"      kural : {kural}")
        return "ESLESMEDI"
    kod, cikti = nobet_kos()
    sonuc = "YESIL" if kod == 0 else "KIRMIZI"
    # VAKUM: nöbet gerçekten koştu mu? (çökme → boş çıktı → sahte sonuç)
    kosdu = (".swift tarandı" in cikti) or ("DENEME VAADİ KAPISI KIRILDI" in cikti)
    kirilan = " | ".join(s.strip() for s in cikti.splitlines()
                         if s.strip().startswith("✕")) or "—"
    if not kosdu:
        hukum = "!!! KOSMADI — KANIT DEGIL !!!"
    elif sonuc != beklenen:
        hukum = "!!! KACIRDI !!!"
    else:
        hukum = "TUTTU"
    geri_yukle()
    yaz(f"{ad:<5} {'nöbet koştu' if kosdu else 'NÖBET KOŞMADI':<40} "
        f"bekle={beklenen:<8} sonuc={sonuc:<8} {hukum}")
    yaz(f"      kural : {kural}")
    yaz(f"      kırılan: {kirilan[:150]}")
    return hukum


def main() -> int:
    KARNE.mkdir(parents=True, exist_ok=True)
    RAPOR.write_text("", encoding="utf-8")
    yedekle()

    yaz(f"YENİLEME CÜMLESİ YALNIZ ABONELİK SEKMESİNDE — KARNE · {date.today().isoformat()}")
    yaz(f"nöbet : {NOBET.relative_to(KOK)}")
    yaz("─────────────────────────────────────────────────────────────────────")

    kod, cikti = nobet_kos()
    if kod != 0:
        yaz(f"{'M0':<5} {'mutasyonsuz taban':<40} bekle=YESIL    sonuc=KIRMIZI  "
            "!!! TABAN BOZUK !!!")
        yaz(cikti)
        return 1
    yaz(f"{'M0':<5} {'mutasyonsuz taban':<40} bekle=YESIL    sonuc=YESIL    TUTTU")
    sonuclar = ["TUTTU"]

    # ── M1 · ESKİ KUSUR GERİ: dipnot yine KOŞULSUZ yenileme diyor ───────
    sonuclar.append(adim(
        "M1", "KIRMIZI", "YASA-① yenileme cümlesi sekmeden bağımsız basılamaz",
        EKRAN,
        """                    Text(AppLocale.t(selectedTab == .subscriptions
                                     ? "purchase.legal.autorenew"
                                     : "purchase.legal.onetime"))""",
        """                    Text(AppLocale.t("purchase.legal.autorenew"))
                        .accessibilityHidden(false)""",
    ))

    # ── M2 · TÜKETİLİR DALIN CÜMLESİ SİLİNDİ (dal boş kalır) ───────────
    sonuclar.append(adim(
        "M2", "KIRMIZI", "YASA-② tüketilir dalın kendi cümlesi VAR olmalı",
        EKRAN,
        '                                     : "purchase.legal.onetime"))',
        '                                     : "purchase.legal.autorenew"))',
    ))

    # ── M3 · EN karşılığı silindi ──────────────────────────────────────
    sonuclar.append(adim(
        "M3", "KIRMIZI", "YASA-④ tek-sefer cümlesinin EN karşılığı olmalı",
        EN,
        '"purchase.legal.onetime" =',
        '"purchase.legal.onetime.SILINDI" =',
    ))

    # ── M4 · TR karşılığı silindi ──────────────────────────────────────
    sonuclar.append(adim(
        "M4", "KIRMIZI", "YASA-④ tek-sefer cümlesinin TR karşılığı olmalı",
        TR,
        '"purchase.legal.onetime" =',
        '"purchase.legal.onetime.SILINDI" =',
    ))

    # ── M5 · TÜKETİLİR CÜMLEYE YENİLEME SÖZÜ SIZDI (EN) ────────────────
    sonuclar.append(adim(
        "M5", "KIRMIZI", "YASA-④ tek seferlik alım YENİLENMEZ (EN)",
        EN,
        '"purchase.legal.onetime" = "One-time purchase — no subscription, no renewal.',
        '"purchase.legal.onetime" = "One-time purchase. Auto-renews monthly.',
    ))

    # ── M6 · TÜKETİLİR CÜMLEYE YENİLEME SÖZÜ SIZDI (TR) ────────────────
    sonuclar.append(adim(
        "M6", "KIRMIZI", "YASA-④ tek seferlik alım YENİLENMEZ (TR)",
        TR,
        '"purchase.legal.onetime" = "Tek seferlik alım — abonelik yok, yenileme yok.',
        '"purchase.legal.onetime" = "Tek seferlik alım. Aylık otomatik yenilenir.',
    ))

    # ── M7 · VAKUM: yenileme çapası ekrandan tamamen kayboldu ──────────
    #   Yasa, çapası yokken SUSARSA hiçbir şey ölçmüyordur.
    sonuclar.append(adim(
        "M7", "KIRMIZI", "VAKUM: çapa kaybolursa yasa SUSMAZ",
        EKRAN,
        '"purchase.legal.autorenew"',
        '"purchase.legal.KAYIP"',
    ))

    # ── K1 · yorum değişikliği YEŞİL kalmalı ───────────────────────────
    sonuclar.append(adim(
        "K1", "YESIL", "KONTROL: yorum yasayı kırmaz",
        EKRAN,
        "                    // 🔴 DİPNOT SEKMEYE GÖRE AYRIŞIR (2026-09-14).",
        "                    // 🔴 (kontrol) DİPNOT SEKMEYE GÖRE AYRIŞIR (2026-09-14).",
    ))

    # ── K2 · tüketilir cümlenin ZARARSIZ kelime değişimi YEŞİL kalmalı ─
    sonuclar.append(adim(
        "K2", "YESIL", "KONTROL: yenileme sözü içermeyen düzenleme serbest",
        EN,
        '"purchase.legal.onetime" = "One-time purchase — no subscription, no renewal.',
        '"purchase.legal.onetime" = "Single purchase — no subscription, no renewal.',
    ))

    geri_yukle()
    yaz("─────────────────────────────────────────────────────────────────────")
    tuttu = sum(1 for s in sonuclar if s == "TUTTU")
    kacirdi = sum(1 for s in sonuclar if "KACIRDI" in s)
    eslesmedi = sum(1 for s in sonuclar if "ESLESMEDI" in s)
    kosmadi = sum(1 for s in sonuclar if "KOSMADI" in s)
    yaz(f"TUTTU    : {tuttu}/{len(sonuclar)}")
    yaz(f"KACIRDI  : {kacirdi}")
    yaz(f"ESLESMEDI: {eslesmedi}")
    yaz(f"KOSMADI  : {kosmadi}")

    KALICI.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(RAPOR, KALICI)
    yaz(f"kalıcı karne: {KALICI.relative_to(KOK)}")
    return 0 if (kacirdi + eslesmedi + kosmadi) == 0 else 1


# ⚠ MUTASYON KOŞUCUSU — `sys.exit(main())` keşif desenini BİLEREK kullanmaz;
#   `nobetler.sh` onu nöbet sanmasın (21.112: koşmayan nöbet, nöbet değildir —
#   ama koşucu da nöbet DEĞİLDİR).
_kod = main()
sys.exit(_kod)

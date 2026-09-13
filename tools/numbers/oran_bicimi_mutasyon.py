#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""ORAN BİÇİMİ (Y5) — mutasyon sınavı (2026-09-14).

`drop_merdiveni_aynasi_guard`a eklenen üç biçim yasasını sınar. Her mutasyon
KENDİ yasasını kırar; iki KONTROL yeşil KALMAK zorundadır.

⚠ YEDEK ÖNCE DİSKE: `finally` öldürülen süreçte KOŞMAZ.
⚠ 21.108: kaçan mutasyon önce SINIFLANDIRILIR — yasa mı kör, nişan mı kötü.
"""
import shutil
import subprocess
import sys
from datetime import date
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/drop_merdiveni_aynasi_guard.py"
BICIM = KOK / "CryptoHighway/View/Main/Streak/StreakHubView.swift"
HEDEFLER = [BICIM]

KARNE = KOK / "karne/oran-bicimi"
YEDEK = KARNE / "yedek"
RAPOR = KARNE / f"mutasyon-{date.today().isoformat()}.txt"
KALICI = KOK / f"ContentPacks/oran-bicimi-mutasyon-karnesi-{date.today().isoformat()}.txt"


def yedekle() -> None:
    if YEDEK.exists():
        shutil.rmtree(YEDEK)
    YEDEK.mkdir(parents=True)
    for h in HEDEFLER:
        shutil.copy2(h, YEDEK / h.name)


def geri_yukle() -> None:
    for h in HEDEFLER:
        shutil.copy2(YEDEK / h.name, h)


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
        yaz(f"{ad:<5} {'(ÇIPA YOK — UYGULANMADI)':<38} bekle={beklenen:<8} "
            "!!! ESLESMEDI — KANIT DEGIL !!!")
        yaz(f"      kural : {kural}")
        return "ESLESMEDI"
    kod, cikti = nobet_kos()
    sonuc = "YESIL" if kod == 0 else "KIRMIZI"
    # VAKUM: nöbet gerçekten koştu mu? (çökme → traceback → sahte KIRMIZI)
    kosdu = ("DROP MERDİVENİ" in cikti) and ("Traceback" not in cikti)
    kirilan = " | ".join(s.strip() for s in cikti.splitlines()
                         if s.strip().startswith("✕")) or "—"
    if not kosdu:
        hukum = "!!! KOSMADI/COKTU — KANIT DEGIL !!!"
    elif sonuc != beklenen:
        hukum = "!!! KACIRDI !!!"
    else:
        hukum = "TUTTU"
    geri_yukle()
    yaz(f"{ad:<5} {'nöbet koştu' if kosdu else 'NÖBET KOŞMADI/ÇÖKTÜ':<38} "
        f"bekle={beklenen:<8} sonuc={sonuc:<8} {hukum}")
    yaz(f"      kural : {kural}")
    yaz(f"      kırılan: {kirilan[:160]}")
    return hukum


def main() -> int:
    KARNE.mkdir(parents=True, exist_ok=True)
    RAPOR.write_text("", encoding="utf-8")
    yedekle()

    yaz(f"ORAN BİÇİMİ (Y5) — MUTASYON KARNESİ · {date.today().isoformat()}")
    yaz(f"nöbet : {NOBET.relative_to(KOK)}")
    yaz("─────────────────────────────────────────────────────────────────────")

    kod, cikti = nobet_kos()
    if kod != 0:
        yaz(f"{'M0':<5} {'mutasyonsuz taban':<38} bekle=YESIL    sonuc=KIRMIZI  "
            "!!! TABAN BOZUK !!!")
        yaz(cikti)
        return 1
    yaz(f"{'M0':<5} {'mutasyonsuz taban':<38} bekle=YESIL    sonuc=YESIL    TUTTU")
    sonuclar = ["TUTTU"]

    # ── M1 · ESKİ KUSUR GERİ: %1 altında iki ondalık (0,0999 ⇒ "0.10%") ──
    sonuclar.append(adim(
        "M1", "KIRMIZI", "Y5-① %1 altında sabit ondalık yasak",
        BICIM,
        "        if value >= 0.00001 { return Self.tamOran(value) }",
        '        if value >= 0.01 { return String(format: "%.2f%%", value) }\n'
        "        if value >= 0.00001 { return Self.tamOran(value) }",
    ))

    # ── M2 · TAM YAZIM YARDIMCISI SÖKÜLDÜ ───────────────────────────────
    sonuclar.append(adim(
        "M2", "KIRMIZI", "Y5-② tam-yazım yardımcısı çağrılmalı",
        BICIM,
        "        if value >= 0.00001 { return Self.tamOran(value) }",
        '        if value >= 0.00001 { return String(format: "%.4f%%", value) }',
    ))

    # ── M3 · TABAN SENTİNELİ EN KÜÇÜK ORANIN ÜSTÜNE ÇEKİLDİ ─────────────
    #   0,00009 yine "<0.0001%" diye gizlenir.
    sonuclar.append(adim(
        "M3", "KIRMIZI", "Y5-③ taban sentineli en küçük kanonik orandan KÜÇÜK olmalı",
        BICIM,
        '        return "<0.00001%"',
        '        return "<0.0001%"',
    ))

    # ── M4 · VAKUM: çapa (fonksiyon adı) kayboldu, yasa SUSMAMALI ───────
    sonuclar.append(adim(
        "M4", "KIRMIZI", "VAKUM: `formatTierRate` çapası kaybolursa yasa susmaz",
        BICIM,
        "    private func formatTierRate(_ value: Double) -> String {",
        "    private func formatKademeOrani(_ value: Double) -> String {",
    ))

    # ── K1 · yorum değişikliği YEŞİL kalmalı ────────────────────────────
    sonuclar.append(adim(
        "K1", "YESIL", "KONTROL: yorum yasayı kırmaz",
        BICIM,
        "    /// 🔴 AYNI ORAN İKİ EKRANDA İKİ SAYI OLAMAZ (2026-09-14, simülatör turu).",
        "    /// 🔴 (kontrol) AYNI ORAN İKİ EKRANDA İKİ SAYI OLAMAZ (2026-09-14).",
    ))

    # ── K2 · %1 ÜSTÜ banda dokunmak SERBEST (yasa orayı kapsamaz) ───────
    sonuclar.append(adim(
        "K2", "YESIL", "KONTROL: %1 üstü bant yasanın konusu değil",
        BICIM,
        '        if value >= 100 { return String(format: "%.0f%%", value) }',
        '        if value >= 100 { return String(format: "%.0f%%", value.rounded()) }',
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


# ⚠ MUTASYON KOŞUCUSU — `sys.exit(main())` keşif desenini BİLEREK kullanmaz.
_kod = main()
sys.exit(_kod)

#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""YOKLUK SIFIR GİBİ GÖRÜNEMEZ nöbetinin MUTASYON SINAVI (2026-09-14).

Her mutasyon KENDİ yasasını kırar; üç KONTROL yeşil KALMAK zorundadır.
Üçüncü kontrol özel: kusur metnini bir YORUMUN İÇİNE koyar — nöbet yeşil
kalmalıdır, yoksa "yorum kodu taklit ediyor" demektir.

⚠ YEDEK ÖNCE DİSKE: `finally` öldürülen süreçte KOŞMAZ. Yedekler mutasyondan
  ÖNCE `karne/yokluk-sifir-degil/yedek/` altına yazılır ve her adım sonunda
  KOŞULSUZ geri yüklenir.
⚠ 21.108 dersi: `cmp` kapısı "DEĞDİ" der, "DOĞRU YERE DEĞDİ" DEMEZ. Kaçan
  mutasyon önce SINIFLANDIRILIR: yasa mı kör, mutasyon mu kötü nişanlanmış.
"""
import shutil
import subprocess
import sys
from datetime import date
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/yokluk_sifir_degil_guard.py"
AGAC = KOK / "CryptoHighway"

DOJO = AGAC / "View/Main/Games/FightArena/DojoGateView.swift"
CLASH_MAC = AGAC / "View/Main/Clash/ClashMatchView.swift"
CLASH_LOBI = AGAC / "View/Main/Clash/ClashLobbyView.swift"
ZEROLAW = AGAC / "Extensions&Enums/ZeroLaw.swift"
HEDEFLER = [DOJO, CLASH_MAC, CLASH_LOBI, ZEROLAW]

KARNE = KOK / "karne/yokluk-sifir-degil"
YEDEK = KARNE / "yedek"
RAPOR = KARNE / f"mutasyon-{date.today().isoformat()}.txt"
KALICI = KOK / f"ContentPacks/yokluk-sifir-degil-mutasyon-karnesi-{date.today().isoformat()}.txt"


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
    p = subprocess.run(
        [sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK)
    )
    return p.returncode, (p.stdout + p.stderr)


def degistir(hedef: Path, eski: str, yeni: str) -> bool:
    """Tek isabetli değişim. Çıpa yoksa/çoksa YALAN SÖYLEMEZ — False döner."""
    s = hedef.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        return False
    hedef.write_text(s.replace(eski, yeni, 1), encoding="utf-8")
    return True


def adim(ad: str, beklenen: str, kural: str, hedef: Path, eski: str, yeni: str) -> str:
    if not degistir(hedef, eski, yeni):
        geri_yukle()
        yaz(f"{ad:<5} {'(ÇIPA YOK — mutasyon UYGULANMADI)':<44} bekle={beklenen:<8} "
            f"!!! ESLESMEDI — KANIT DEGIL !!!")
        yaz(f"      kural : {kural}")
        return "ESLESMEDI"

    kod, cikti = nobet_kos()
    sonuc = "YESIL" if kod == 0 else "KIRMIZI"
    # VAKUM: nöbet hiç koşmadıysa (çökme/boş çıktı) bu bir KANIT DEĞİLDİR.
    kosdu = "taranan Swift dosyası:" in cikti
    kirilan = " | ".join(
        s.strip() for s in cikti.splitlines() if s.startswith("❌")
    ) or "—"
    if not kosdu:
        hukum = "!!! KOSMADI — KANIT DEGIL !!!"
    elif sonuc != beklenen:
        hukum = "!!! KACIRDI !!!"
    else:
        hukum = "TUTTU"
    geri_yukle()
    yaz(f"{ad:<5} {'nöbet koştu' if kosdu else 'NÖBET KOŞMADI':<44} "
        f"bekle={beklenen:<8} sonuc={sonuc:<8} {hukum}")
    yaz(f"      kural : {kural}")
    yaz(f"      kırılan: {kirilan}")
    return hukum


def main() -> int:
    KARNE.mkdir(parents=True, exist_ok=True)
    RAPOR.write_text("", encoding="utf-8")
    yedekle()

    yaz(f"YOKLUK SIFIR GİBİ GÖRÜNEMEZ — MUTASYON KARNESİ · {date.today().isoformat()}")
    yaz(f"nöbet : {NOBET.relative_to(KOK)}")
    yaz("─────────────────────────────────────────────────────────────────────")

    kod, cikti = nobet_kos()
    m0 = "TUTTU" if kod == 0 else "!!! M0 KIRMIZI — TABAN BOZUK !!!"
    yaz(f"{'M0':<5} {'mutasyonsuz taban':<44} bekle=YESIL    "
        f"sonuc={'YESIL' if kod == 0 else 'KIRMIZI':<8} {m0}")
    if kod != 0:
        yaz(cikti)
        return 1

    sonuclar = [m0]

    # ── M1 · DŌJŌ: ödül sayısı yine `?? 0` ile uyduruluyor ───────────────
    sonuclar.append(adim(
        "M1", "KIRMIZI", "YASA-1 ekranda basılan sayı `?? 0` ile uydurulamaz",
        DOJO,
        'Text("\\(kusak.altin)g")',
        'Text("\\(tablo[kusak.ad] ?? 0)g")',
    ))

    # ── M2 · CLASH kart rozeti: yokluk yine 0 ───────────────────────────
    sonuclar.append(adim(
        "M2", "KIRMIZI", "YASA-1 kart rozeti yokluğu 0 diye basamaz",
        CLASH_MAC,
        'Text(verbatim: ZeroLaw.reported(k?.cost))',
        'Text(verbatim: "\\(k?.cost ?? 0)")',
    ))

    # ── M3 · CLASH kuyruk: ölçülmemiş süre yine 0 ───────────────────────
    sonuclar.append(adim(
        "M3", "KIRMIZI", "YASA-1 ölçülmemiş süre 0 diye basılamaz",
        CLASH_LOBI,
        'Text(verbatim: olculenler.joined(separator: " · "))',
        'Text(verbatim: "\\(vm.queue?.waitedSeconds ?? 0)s")',
    ))

    # ── M4 · DŌJŌ: kuşak listesi yine istemcide elle yazılıyor ──────────
    sonuclar.append(adim(
        "M4", "KIRMIZI", "YASA-2 sunucu sözlüğü elle yazılmış anahtarla gezilemez",
        DOJO,
        'ForEach(kusaklar, id: \\.ad) { kusak in',
        'ForEach(["S", "A", "B", "C"], id: \\.self) { kusak in',
    ))

    # ── M5 · Sözlükten `reported` silindi ───────────────────────────────
    sonuclar.append(adim(
        "M5", "KIRMIZI", "YASA-3 yokluğun yardımcısı sözlükte durur",
        ZEROLAW,
        "    static func reported(_ value: Int?, missing: String = unknownTight) -> String {",
        "    static func silindi(_ value: Int?, missing: String = unknownTight) -> String {",
    ))

    # ── M6 · Sözlükten dar biçim silindi ────────────────────────────────
    sonuclar.append(adim(
        "M6", "KIRMIZI", "YASA-3 yokluğun dar biçimi sözlükte durur",
        ZEROLAW,
        '    static let unknownTight = "—"',
        '    static let darBicim = "—"',
    ))

    # ── M7 · DŌJŌ: boş tablo yine kart açıyor ───────────────────────────
    sonuclar.append(adim(
        "M7", "KIRMIZI", "YASA-4 boş ödül tablosu kart AÇMAZ",
        DOJO,
        "        if !kusaklar.isEmpty {",
        "        if true {",
    ))

    # ── M8 · DŌJŌ: kuşak sırasının tek kaynağı kayboldu ─────────────────
    sonuclar.append(adim(
        "M8", "KIRMIZI", "YASA-4 kuşak sırası TEK KAYNAKTAN okunur",
        DOJO,
        "    private static let kusakSirasi = [",
        "    private static let siralama = [",
    ))

    # ── K1 · yorum değişikliği YEŞİL kalmalı ────────────────────────────
    sonuclar.append(adim(
        "K1", "YESIL", "KONTROL: yorum yasayı kırmaz",
        DOJO,
        "        // 🔴 YOKLUK SIFIR GİBİ GÖRÜNEMEZ (2026-09-14).",
        "        // 🔴 (kontrol) YOKLUK SIFIR GİBİ GÖRÜNEMEZ (2026-09-14).",
    ))

    # ── K2 · boşluk değişikliği YEŞİL kalmalı ───────────────────────────
    sonuclar.append(adim(
        "K2", "YESIL", "KONTROL: boşluk yasayı kırmaz",
        ZEROLAW,
        # dil-rol 10-07: ZeroLaw sözcüğü seçili dilde (`static var … { dil(…) }`).
        '    static var unknown: String { dil("UNKNOWN", "BİLİNMİYOR") }',
        '    static var unknown: String  { dil("UNKNOWN", "BİLİNMİYOR") }',
    ))

    # ── K3 · kusur metni YORUMUN İÇİNDE — nöbet YEŞİL kalmalı ───────────
    #   "Yorum kodu taklit eder": eğer bu kırmızı verirse, nöbet kusuru değil
    #   kusurun ANLATIMINI sayıyor demektir.
    sonuclar.append(adim(
        "K3", "YESIL", "KONTROL: yorumdaki kusur metni sayılmaz (ayıklama canlı)",
        CLASH_MAC,
        "    private func kartRozeti(",
        '    // sahte: Text(verbatim: "\\(k?.cost ?? 0)") ve ForEach(["S"], id:\n'
        "    private func kartRozeti(",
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


_kod = main()
sys.exit(_kod)

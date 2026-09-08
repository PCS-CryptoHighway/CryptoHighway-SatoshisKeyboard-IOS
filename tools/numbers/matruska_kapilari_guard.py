#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""MATRUŞKANIN KAPILARI — EV kök · TERMINAL ODA'dan · MARKET TEK KAPI.

Kaynak: `anatomi-tuvali/SPEC.md` §1 (EKRAN DOĞUŞ TABLOSU) + §3 (kısayol).
İndeks kalemleri: **7.2** (EV kökü) · **7.4** (TERMINAL, ODA içinden) ·
**7.5** (MARKET, TEK KAPI).

SPEC'in cümlesi birebir:

    "MARKET'e YALNIZ Terminal'den girilir. Hiçbir sekme/çekmece/kısayol onu
     doğrudan kök yapmaz (kısayol istisnası §3)."

ve §3 kısayolun bedelini yazıyor:

    "kısayol hedefe giderken ARA KATMANLARI DA YIĞINA İTER (EV → ODA →
     TERMINAL → MARKET), yalnız son ekranı göstererek. … Vitrin'deki market
     kartına basıldı → MARKET açılır → geri basılınca TERMINAL'e çıkar
     (Vitrin'e değil)."

🔴 BUGÜNKÜ ÖLÇÜM (2026-09-08): meşru kapının (`AltSerit.onMarket`) DIŞINDA
**yedi** doğrudan giriş var ve hiçbiri ara katmanları itmiyor. Yani oyuncu
kısayolla MARKET'e inip geri bastığında matruşkanın söylediği yere ÇIKMIYOR.
Kural bugün 0'da tutulamaz — o yüzden bu nöbet bir MANDAL'dır: sayı yalnız
DÜŞER, ve her düşüş SEBEBİYLE birlikte taban defterine yazılır
(`matruska_kapilari_taban.txt` — taban bir SAYI değil bir DEFTERDİR).

Beş yasa:
  Y1 (7.2)  EV KÖKTÜR: `BottomTab.landing == .ev` ve halka dizisi `.ev` ile başlar.
  Y2 (7.4)  HALKA SIRASI doktrin zinciri: EV → ODA → TERMINAL → MARKET.
  Y3 (7.5)  TERMINAL'in üst barında AŞAĞI ÇİP YOKTUR (market kapısı ALTTA).
  Y4 (7.5)  Doğrudan MARKET girişleri ≤ TABAN ve taban defteri her birini SAYAR.
  Y5        Meşru kapı YERİNDE (`onMarket:` alt şeritte) — yoksa yasa boşa döner.

⚠ VAKUM: dosya/dizi ayrıştırılamazsa KIRMIZI. "Ölçemedim" ile "temiz" aynı
şekle sahip olamaz ([[feedback_vakum_basari]]).
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KABUK = "CryptoHighway/View/MainTabView.swift"
AGAC = KOK / "CryptoHighway"
TABAN = Path(__file__).with_name("matruska_kapilari_taban.txt")

# 🔴 BİRİM SATIR DEĞİL **KAPI**. İlk yazımım iki deseni de ayrı ayrı sayıyordu
#    ve KANONİK İKİ-ALAN DESENİ (`selectedBottomTab` + `activeTab` yan yana)
#    tek kapıyı İKİ kez saydırıyordu: 7 kapı "13" görünüyordu. Bir kalem "N
#    tane" diyorsa N ÖNCE sınıflandırılır ([[feedback_ham_sayi_yaniltir]]).
#
#    Kapı = `selectedBottomTab = .pro` (görünen sekmeyi çeviren alan). Yanındaki
#    `activeTab = .pro` aynı kapının ikinci yarısıdır, ayrı bir giriş değil.
KAPI = re.compile(r"\b(?:router\.)?selectedBottomTab\s*=\s*\.pro\b")
# Eşi olmayan `activeTab = .pro` KENDİ BAŞINA bir kusurdur: görünen sekme
# değişmeden yığın seçicisi kayar (gerekçe: `MainFlowRouter.activeTab` başlığı).
YARIM = re.compile(r"\b(?:router\.)?activeTab\s*=\s*\.pro\b")
# Meşru kapı: alt şeridin market düğmesi.
MESRU_KAPI = re.compile(r"onMarket:\s*\{\s*yuzeyeGec\(\.pro\)\s*\}")


def _yorum_soy(kaynak: str) -> str:
    """Swift yorumlarını siler, dizeleri KORUR (yorum kodu taklit eder)."""
    cikti, i, n = [], 0, len(kaynak)
    durum = "normal"
    tirnak = ""
    while i < n:
        ch = kaynak[i]
        iki = kaynak[i:i + 2]
        if durum == "normal":
            if iki == "/*":
                durum, i = "blok", i + 2
                continue
            if iki == "//":
                durum, i = "satir", i + 2
                continue
            if ch == '"':
                durum, tirnak = "dize", ch
                cikti.append(ch)
                i += 1
                continue
            cikti.append(ch)
            i += 1
            continue
        if durum == "blok":
            if iki == "*/":
                durum, i = "normal", i + 2
            else:
                if ch == "\n":
                    cikti.append(ch)
                i += 1
            continue
        if durum == "satir":
            if ch == "\n":
                durum = "normal"
                cikti.append(ch)
            i += 1
            continue
        if ch == "\\":
            cikti.append(kaynak[i:i + 2])
            i += 2
            continue
        if ch == tirnak:
            durum = "normal"
        cikti.append(ch)
        i += 1
    return "".join(cikti)


def _taban():
    """İlk satır SAYI; kalanı GEREKÇE. Sayı yoksa VAKUM."""
    if not TABAN.exists():
        return None
    for satir in TABAN.read_text(encoding="utf-8").splitlines():
        s = satir.strip()
        if s and not s.startswith("#"):
            try:
                return int(s)
            except ValueError:
                return None
    return None


def main() -> int:
    p = KOK / KABUK
    if not p.exists():
        print(f"🔴 VAKUM: kabuk dosyası yok — {KABUK}")
        return 2
    kod = _yorum_soy(p.read_text(encoding="utf-8"))

    swiftler = sorted(AGAC.rglob("*.swift"))
    if len(swiftler) < 400:
        print(f"🔴 VAKUM: ağaçta {len(swiftler)} .swift — çok az, tarama kör.")
        return 2

    taban = _taban()
    if taban is None:
        print(f"🔴 VAKUM: taban defteri okunamadı — {TABAN.name}")
        print("   Mandalsız bir sayım, artışı da düşüşü de aynı gösterir.")
        return 2

    ihlal = []

    # ═══ Y1 · EV KÖKTÜR (7.2) ════════════════════════════════════════════
    if not re.search(r"static\s+let\s+landing\s*:\s*BottomTab\s*=\s*\.ev\b", kod):
        ihlal.append(
            "`BottomTab.landing` `.ev` DEĞİL — uygulama kökten başka bir yerde "
            "açılıyor. Matruşkanın kökü kayarsa her geri tuşu yalan söyler.")

    m = re.search(r"halkalar\s*:\s*\[BottomTab\]\s*=\s*\[([^\]]*)\]", kod)
    if not m:
        print("🔴 VAKUM: halka dizisi (`halkalar`) ayrıştırılamadı.")
        return 2
    halkalar = [h.strip() for h in m.group(1).split(",") if h.strip()]

    if not halkalar or halkalar[0] != ".ev":
        ihlal.append(
            f"Halka dizisi `.ev` ile BAŞLAMIYOR ({halkalar}) — EV kök değilse "
            "matruşka dıştan içe okunamaz.")

    # ═══ Y2 · HALKA SIRASI DOKTRİN ZİNCİRİ (7.4) ═════════════════════════
    # EV → ODA → TERMINAL → MARKET. `.streak` ODA'nın canlı evi (`.lfa` C-15
    # mührüyle sekme değil), `.main` TERMINAL, `.pro` MARKET.
    BEKLENEN = [".ev", ".streak", ".main", ".pro"]
    if halkalar != BEKLENEN:
        ihlal.append(
            f"Halka sırası doktrin zincirinden SAPTI: {halkalar} ≠ {BEKLENEN}. "
            "Sıra bozulursa `TERMINAL ▸` çipi ODA'da değil başka bir odada "
            "belirir ve oyuncu ne nereden doğduğunu ne nereye döneceğini bilir.")

    # ═══ Y3 · TERMINAL'in ÜST BARINDA AŞAĞI ÇİP YOK (7.5) ════════════════
    if not re.search(r"\(t\s*==\s*\.main\)\s*\?\s*nil", kod):
        ihlal.append(
            "TERMINAL'in üst barı aşağı çip TAŞIYOR — MARKET'in kapısı ALTTA "
            "(`CRYPTOMARKET` barı) olmalı. İki kapı, TEK KAPI kuralının "
            "kendisini çürütür.")

    # ═══ Y5 · MEŞRU KAPI YERİNDE ═════════════════════════════════════════
    if not MESRU_KAPI.search(kod):
        ihlal.append(
            "Alt şeridin market kapısı (`onMarket: { yuzeyeGec(.pro) }`) YOK — "
            "TEK KAPI kuralı kapısız kalır; o zaman sayılan her doğrudan giriş "
            "'ihlal' değil TEK YOL olur ve yasa anlamını yitirir.")

    # ═══ Y4 · DOĞRUDAN GİRİŞLER ≤ TABAN (mandal) ═════════════════════════
    girisler, yarimlar = [], []
    for f in swiftler:
        govde = _yorum_soy(f.read_text(encoding="utf-8", errors="ignore"))
        satirlar = govde.splitlines()
        kapi_satirlari = set()
        for satir_no, satir in enumerate(satirlar, 1):
            if KAPI.search(satir):
                kapi_satirlari.add(satir_no)
                girisler.append(f"{f.relative_to(KOK)}:{satir_no}")
        for satir_no, satir in enumerate(satirlar, 1):
            if YARIM.search(satir):
                # Kanonik desende iki alan BİTİŞİK yazılır; ±2 satır penceresi
                # o deseni tanır, uzaktaki yalnız bir `activeTab`ı tanımaz.
                if not any(abs(satir_no - k) <= 2 for k in kapi_satirlari):
                    yarimlar.append(f"{f.relative_to(KOK)}:{satir_no}")

    for y in yarimlar:
        ihlal.append(
            f"`activeTab = .pro` EŞSİZ ({y}) — görünen sekme değişmeden yalnız "
            "yığın seçicisi kayıyor. Oyuncu EV'e bakarken MARKET'in görünmeyen "
            "yığınına itilir; kanonik desen İKİ alanı birlikte yazar.")

    if len(girisler) > taban:
        ihlal.append(
            f"MARKET'e doğrudan giriş {len(girisler)} > taban {taban} — YENİ bir "
            "kısayol açılmış. SPEC §3: kısayol ara katmanları YIĞINA İTMELİ "
            "(EV → ODA → TERMINAL → MARKET), yoksa geri tuşu matruşkayı yalanlar.")
        for g in girisler:
            ihlal.append(f"    · {g}")

    if ihlal:
        print("🔴 MATRUŞKA KAPILARI KIRIK")
        for i in ihlal:
            print(("  ✕ " + i) if not i.startswith("    ") else i)
        return 1

    dusus = ""
    if len(girisler) < taban:
        dusus = (f"  ⚠ DÜŞÜŞ: {len(girisler)} < taban {taban} — tabanı AYNI "
                 "commit'te indir ve SEBEBİNİ defterine yaz.")
    print(f"✅ Matruşka kapıları: EV kök · halka sırası {halkalar} · TERMINAL'in "
          f"üst barında aşağı çip yok · meşru kapı yerinde · doğrudan MARKET "
          f"girişi {len(girisler)} ≤ taban {taban}")
    if dusus:
        print(dusus)
    return 0


sys.exit(main())

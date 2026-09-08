#!/usr/bin/env python3
"""
PULSE AĞACI — kırmızı nokta YANLIŞ KAPIYI gösteremez.
(2026-09-08, indeks:26.38)

═══ KUSUR NEYDİ (ölçüldü) ═════════════════════════════════════════════════════
`indeks:26.38` = *"`PulseLedger` **gerçek ağaç**"*. Ağaç gerçek DEĞİLDİ:
aynı yaprağın üyeliği ÜÇ yerde ÜÇ farklı şey söylüyordu.

  · `PulseCategory.activityHub` YORUMU  → "Daily Return + Quest board +
    **Daily Challenge**"
  · `PulseKey.category` HARİTASI        → `.dailyChallenge` ⇒ **`.daily`**
  · `activityFoldCount` (SEKME ROZETİ)  → üçünü birden sayıyor

Yani yorum, haritayı YALANLIYORDU. Ve fark hiçbir yerde yazılı değildi:
bir sonraki tur birini "yanlış" sanıp ötekine eşitlerdi ve nokta YANLIŞ
KAPIYI göstermeye başlardı — aynı dosyanın `reforgeTrial` için bir kez
düzelttiği kusur (*"oyuncu noktayi takip edip Activity'ye dusuyordu ve
tadimi ORADA bulamiyordu"*).

═══ FARK KUSUR DEĞİL; SEBEPSİZLİK KUSURDU ════════════════════════════════════
İki sayı AYRI sorular cevaplıyor ve ayrı KALMALI:
  · `activityFoldCount`  → "Activity'ye GİDEREK ne toplayabilirim?"
    Daily Challenge GİRER (ActivityView'de kendi kartı var).
  · `count(.activityHub)` → "çekmecenin HANGİ akordiyonu rozet taşır?"
    Daily Challenge GİRMEZ (satırı Daily akordiyonunda).

Bu nöbet farkı SİLMEZ; farkın YAZILI kalmasını ve haritanın yorumla
tutmasını çiviler.

═══ VE ÜÇ YAPISAL DEĞİŞMEZ ═══════════════════════════════════════════════════
1. Kategori sayısı TÜRETİLİR (`filter { $0.category == … }`), elle liste
   yazılmaz — dosyanın kendi kuralı: *"Kategori sayilari ASLA elle atanmaz"*.
2. Her `PulseKey` bir kategoriye ve bir ROTAYA bağlıdır; rotasız yaprak,
   basılınca hiçbir yere gitmeyen bir nokta demektir.
3. Satış yüzeyi deftere GİRMEZ (ekonomi-guard #5): pulse asla satın-almaya
   işaret eden aciliyet üretmez.

Kullanım:  python3 tools/numbers/pulse_agaci_guard.py
Çıkış   :  0 yeşil · 1 ihlal · 2 vakum
"""

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
DEFTER = "CryptoHighway/Model/PulseLedger.swift"

# Satış yüzeyi sözcükleri — deftere girerse aciliyet satışı doğar.
SATIS = ["offers", "founder", "purchase", "topup", "paywall", "vip.buy"]


def _yorum_soy(kaynak: str) -> str:
    """Yorumları boşlukla doldurur; satır yapısı korunur."""
    cikti = []
    i, n, durum = 0, len(kaynak), "normal"
    while i < n:
        ch, ikili = kaynak[i], kaynak[i:i + 2]
        if durum == "normal":
            if ikili == "//":
                durum, i = "satir", i + 2
                cikti.append("  ")
                continue
            if ikili == "/*":
                durum, i = "blok", i + 2
                cikti.append("  ")
                continue
            if ch == '"':
                durum = "string"
            cikti.append(ch)
            i += 1
            continue
        if durum == "satir":
            cikti.append("\n" if ch == "\n" else " ")
            if ch == "\n":
                durum = "normal"
            i += 1
            continue
        if durum == "blok":
            if ikili == "*/":
                durum, i = "normal", i + 2
                cikti.append("  ")
                continue
            cikti.append("\n" if ch == "\n" else " ")
            i += 1
            continue
        if ch == "\\" and i + 1 < n:
            cikti.append(kaynak[i:i + 2])
            i += 2
            continue
        if ch == '"' or ch == "\n":
            durum = "normal"
        cikti.append(ch)
        i += 1
    return "".join(cikti)


def _govde(kod, desen):
    m = desen.search(kod)
    if not m:
        return None
    bas = kod.find("{", m.end() - 1)
    if bas == -1:
        return None
    d = 0
    for j in range(bas, len(kod)):
        if kod[j] == "{":
            d += 1
        elif kod[j] == "}":
            d -= 1
            if d == 0:
                return kod[bas:j + 1]
    return None


def main():
    p = KOK / DEFTER
    if not p.exists():
        print(f"🔴 VAKUM: dosya yok — {DEFTER}")
        return 2
    ham = p.read_text(encoding="utf-8")
    kod = _yorum_soy(ham)

    # ── VAKUM: üç çapa ───────────────────────────────────────────────────
    kategori_govde = _govde(kod, re.compile(r"var\s+category\s*:\s*PulseCategory"))
    rota_govde = _govde(kod, re.compile(r"func\s+route\s*\("))
    if kategori_govde is None or rota_govde is None:
        print("🔴 VAKUM: `category` ya da `route` gövdesi ayrıştırılamadı.")
        print("   Ağacın iki ekseninden biri okunamadı; ölçüm anlamsızdır.")
        return 2

    anahtarlar = set(re.findall(r"case\s+(\w+)\s*$", kod, re.M))
    anahtarlar |= set(re.findall(r"case\s+(\w+)\s*\n", kod))
    yapraklar = sorted({m for m in re.findall(r"case\s+\.(\w+)", kategori_govde)})
    if len(yapraklar) < 5:
        print(f"🔴 VAKUM: `category` haritasında yalnız {len(yapraklar)} yaprak "
              "bulundu (≥5 beklenir).")
        return 2

    ihlal = []

    # ═══ Y1 · YORUM HARİTAYI YALANLAYAMAZ ════════════════════════════════
    # `activityHub` yorumu, haritanın o kategoriye koyduğu yaprakları anmalı
    # ve ANMADIĞI bir yaprağı SAYMAMALIDIR.
    m_yorum = re.search(
        r"((?://[^\n]*\n\s*)+)case\s+activityHub", ham)
    if m_yorum is None:
        print("🔴 VAKUM: `activityHub` yorum bloğu bulunamadı.")
        return 2
    # 🔴 DÜZELTME KAYDI ALINTI YAPAR — nöbet onu ihlal sayamaz.
    #    İlk yazımım kendi düzeltme notumu yakaladı: not "eskiden '+ Daily
    #    Challenge' yazıyordu" diye KUSURU ALINTILIYOR ve regex alıntıyı
    #    canlı iddia sandı ([[feedback_yorum_kodu_taklit_eder]], bu kez
    #    nöbetin kendi içinde).
    #    Deponun kanonu: `🔴` işareti "buradan sonrası DÜZELTME KAYDIDIR"
    #    demektir. Canlı iddia yalnız o işaretten ÖNCEKİ satırlardır.
    yorum = m_yorum.group(1).split("🔴")[0]
    hub_yapraklari = set(re.findall(
        r"case\s+((?:\.\w+(?:,\s*)?)+):\s*return\s+\.activityHub", kategori_govde))
    hub = set()
    for grup in hub_yapraklari:
        hub |= {x.strip().lstrip(".") for x in grup.split(",") if x.strip()}
    if not hub:
        print("🔴 VAKUM: `activityHub` hiçbir yaprak taşımıyor (harita okunamadı).")
        return 2
    # Yorumda ANILAN ama haritada OLMAYAN yaprak = yalan.
    for aday, imza in (("dailyChallenge", "Daily Challenge"),
                       ("seasonTiers", "Highway Pass"),
                       ("liveEventJoin", "Live Event"),
                       ("reforgeTrial", "Reforge Trial")):
        if imza.lower() in yorum.lower() and aday not in hub:
            ihlal.append(
                f"`activityHub` YORUMU '{imza}'ı sayıyor ama HARİTA onu bu "
                "kategoriye koymuyor. Yorum bir KAYITTIR; kodu yalanlayan kayıt "
                "bir sonraki okuyucuyu YANLIŞ KAPIYA gönderir.")

    # ═══ Y2 · KATEGORİ SAYISI TÜRETİLİR ══════════════════════════════════
    say_govde = _govde(kod, re.compile(r"func\s+count\s*\(\s*_\s+category\s*:"))
    if say_govde is None:
        print("🔴 VAKUM: kategori `count` gövdesi ayrıştırılamadı.")
        return 2
    if "allCases" not in say_govde or "category ==" not in say_govde.replace(" ", " "):
        ihlal.append(
            "Kategori sayısı `allCases` üzerinden TÜRETİLMİYOR — dosyanın kendi "
            "kuralı: 'Kategori sayilari ASLA elle atanmaz; count(kategori) = "
            "Σ(cocuk yapraklar)'. Elle liste, ilk yeni yaprakta sessizce ayrışır.")

    # ═══ Y3 · SEKME ROZETİNİN FARKI YAZILI KALIR ═════════════════════════
    m_fold = re.search(
        r"((?://[^\n]*\n\s*)+)var\s+activityFoldCount\s*:", ham)
    if m_fold is None:
        ihlal.append("`activityFoldCount` gerekçe yorumu YOK.")
    else:
        fold_yorum = m_fold.group(1)
        if "count(.activityHub)" not in fold_yorum.replace(" ", ""):
            ihlal.append(
                "`activityFoldCount` yorumu `count(.activityHub)` ile FARKINI "
                "açıklamıyor. İki sayı ayrı sorular cevaplıyor; fark SEBEPSİZ "
                "kalırsa bir sonraki tur birini 'yanlış' sanıp ötekine eşitler "
                "ve nokta YANLIŞ KAPIYI gösterir.")

    # ═══ Y4 · HER YAPRAK BİR ROTAYA BAĞLI ════════════════════════════════
    # 🔴 `case` VARLIĞI YETMEZ — GÖVDESİ İŞ YAPMALI (MP2d ilk turda kaçtı).
    #    `case .unreadNotices: break` bir rota DEĞİLDİR: nokta basılır, hiçbir
    #    şey olmaz. "Var mı" kör bir sorudur; doğru soru NE YAPTIĞIDIR
    #    ([[feedback_varlik_sorgusu_kordur]]).
    rotali = set()
    _dallar = list(re.finditer(r"case\s+((?:\.\w+(?:,\s*)?)+):", rota_govde))
    for idx, mm in enumerate(_dallar):
        son = _dallar[idx + 1].start() if idx + 1 < len(_dallar) else len(rota_govde)
        govde = rota_govde[mm.end():son]
        # Yorumsuz gövdede gerçek bir çağrı/atama var mı?
        etkin = re.sub(r"\bbreak\b|\s+", "", govde).strip("}")
        if not etkin:
            continue
        rotali |= {x.strip().lstrip(".") for x in mm.group(1).split(",") if x.strip()}
    rotasiz = sorted(set(yapraklar) - rotali)
    if rotasiz:
        ihlal.append(
            f"ROTASIZ yaprak: {', '.join(rotasiz)} — basılınca hiçbir yere "
            "gitmeyen bir nokta, duvar kâğıdıdır ve güveni öldürür.")

    # ═══ Y5 · SATIŞ YÜZEYİ DEFTERE GİRMEZ ════════════════════════════════
    for s in SATIS:
        if re.search(r"case\s+" + s + r"\b", kod, re.I):
            ihlal.append(
                f"Deftere SATIŞ yüzeyi girmiş (`{s}`) — ekonomi-guard #5: pulse "
                "asla satın-almaya işaret eden aciliyet üretmez.")

    if ihlal:
        print(f"🔴 PULSE AĞACI KIRILDI — {len(ihlal)} ihlal:")
        for x in ihlal:
            print(f"   ✕ {x}")
        print("   Kırmızı nokta bir SÖZDÜR: basana aradığını BULDURMALI.")
        print("   Yanlış kapıyı gösteren nokta, duvar kâğıdına dönmeden önce")
        print("   güveni harcar.")
        return 1

    print(f"✅ Pulse ağacı gerçek: {len(yapraklar)} yaprak, hepsi rotalı · "
          f"activityHub {len(hub)} yaprak (yorum ↔ harita tutuyor) · "
          f"kategori sayısı TÜRETİLİYOR · sekme rozetinin farkı YAZILI · "
          f"satış yüzeyi 0")
    return 0


sys.exit(main())

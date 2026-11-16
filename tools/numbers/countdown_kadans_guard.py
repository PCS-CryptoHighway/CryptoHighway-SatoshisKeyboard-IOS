#!/usr/bin/env python3
"""
GERİ SAYIM KADANS NÖBETİ — iOS (2026-08-22, envanter PK-teknik-21)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Sekiz yüzey `TimelineView(.periodic(from: .now, by: 1))` kuruyordu. `by:`
argümanı SABİT bir sayıdır: kalan süreye bakmaz. Reset 20 saat ötedeyken de
saniyede bir uyanılıyor, "19:23:45" → "19:23:44" için ekran açık kalan her
saatte 3.600 render harcanıyordu. Kayıp SESSİZDİR — hiçbir yerde kırmızı
yanmaz, yalnız pil erir ([[feedback-vakum-basari]]: aracın başarısızlığı
başarısıyla aynı şekle sahipti; burada kusurun kendisi hiç şekil üretmiyordu).

Çözüm bir sayı değil bir TAKVİM: `CountdownCadence` + `CountdownSchedule`
(CryptoHighway/Utils/CountdownCadence.swift). Uzakken dakikalık, 5dk–1sa
arasında 10sn, son 5 dakikada saniyelik; eşikler ATLANMAZ.

═══ NEDEN AD DEĞİL DEĞER YASAKLANIYOR ═══════════════════════════════════════
Plan "izin listesi yalnız AmbientBreath.swift" diyordu. Ölçtük: o liste
VAKUMDU — AmbientBreath `by: 1.0 / 20.0` yazıyor, yani zaten `by: <literal>`
desenine hiç uymuyor; adı listeye koymak hiçbir şeyi muaf tutmuyordu ve
listenin çalıştığını kimse ölçemezdi. Kural o yüzden ADA değil DEĞERE bakar:

    🔴 `.periodic(... by: <literal ≥ 1 sn>)` = koşulsuz saniye-ölçekli tik.

AmbientBreath bu nöbetten ADIYLA değil ESERİYLE geçer (0,05 sn = 20Hz efekt
sürücüsü, geri sayım değil). Yarın biri onu `by: 1` yaparsa — ki bu gerçek
bir 1Hz nefes olurdu — nöbet DOĞRU biçimde kırmızı yanar. Muafiyet yok,
ölçü var.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
1. 🔴 Hiçbir .swift'te `.periodic(... by: <literal ≥ 1>)` yok.
2. 🔴 Kadans tablosu DÜZLEŞTİRİLEMEZ: 3600/300 eşikleri + 60/10/1 kadansları
      sabit. (Yardımcı yerinde durup değerleri 1'e çekmek kusuru KURAL 1'e
      yakalanmadan geri getirirdi — bu maddenin varlık sebebi budur.)
3. 🔴 VAKUM: taranan .swift sayısı basılır; 0 ise "temiz" değil ÖLÇÜLEMEDİ.
4. 🔴 VAKUM-2 (DETEKTÖR CANLI): düzeltme uygulandıktan sonra depoda tek bir
      literal `.periodic` sitesi KALMADI — yani KURAL 1'in sayacı 0. Bozuk bir
      regex de tam olarak 0 üretir ve sonsuza dek yeşil yanardı. O yüzden
      nöbet ÖNCE kendi detektörünü sınar: bilinen-kötü örneğe EŞLEŞMELİ,
      bilinen-iyi örneğe (türetilmiş 20Hz kadans) EŞLEŞMEMELİ. Sınav düşerse
      hiçbir şey taranmadan kırmızı.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"
KADANS = KAYNAK / "Utils" / "CountdownCadence.swift"

# `.periodic( ... by: <sayı> )` — sayı hemen kapanış parantezinden önce
# gelmeli. `by: 1.0 / 20.0)` bilerek EŞLEŞMEZ (türetilmiş kadans, sabit değil).
PERIODIC = re.compile(r"\.periodic\(\s*from:[^()]*?by:\s*([0-9]+(?:\.[0-9]+)?)\s*\)")

# Kadans tablosunun çivileri — düzleştirmeye karşı.
TABLO = {
    "coarseThreshold": ("static let coarseThreshold: TimeInterval = 3600", "1 saat eşiği"),
    "mediumThreshold": ("static let mediumThreshold: TimeInterval = 300", "5 dakika eşiği"),
    "coarse": ("static let coarse: TimeInterval = 60", "kaba kadans 60 sn"),
    "medium": ("static let medium: TimeInterval = 10", "orta kadans 10 sn"),
    "fine": ("static let fine: TimeInterval = 1", "ince kadans 1 sn"),
}


def kodu_ayikla(src: str) -> str:
    """Yorumları söker — bir KURALI ANLATAN yorum ihlal sayılmamalı."""
    src = re.sub(r"/\*[\s\S]*?\*/", "", src)
    cikti = []
    for satir in src.split("\n"):
        i = satir.find("//")
        if i < 0:
            cikti.append(satir)
            continue
        once = satir[:i]
        # Dize içindeki "//" yorum değildir (kaba ama yeterli tırnak sayımı).
        cikti.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(cikti)


def satir_no(metin: str, konum: int) -> int:
    return metin.count("\n", 0, konum) + 1


# DETEKTÖR SINAVI — (örnek, eşleşmeli mi)
DETEKTOR_SINAVI = [
    ("TimelineView(.periodic(from: .now, by: 1)) { _ in", True),
    ("TimelineView(.periodic(from: .now, by: 1.0)) { _ in", True),
    ("TimelineView(.periodic(from: .now, by: 60)) { _ in", True),
    ("TimelineView(.periodic(from: .now, by: 1.0 / 20.0)) { ctx in", False),
    ("SKSayacTakvimi(.countdown(deadline: resetDeadline)) { _ in", False),
]


def detektor_canli() -> bool:
    """Kusur DURURKEN kırmızı yanabildiğini kanıtla — 0 isabet 'temiz' değil
    'kör' de olabilir. Bu sınav ikisini ayırır."""
    saglam = True
    for ornek, beklenen in DETEKTOR_SINAVI:
        m = PERIODIC.search(ornek)
        oldu = bool(m) and float(m.group(1)) >= 1.0
        if oldu != beklenen:
            saglam = False
            print(f"🔴 DETEKTÖR KÖR: {ornek!r} → {oldu}, beklenen {beklenen}")
    return saglam


def main() -> int:
    # ── KURAL 0 — önce detektörün kendisi (kör nöbet sessizce yeşil yanar).
    if not detektor_canli():
        print("🔴 KURAL 0 — nöbet kendi kusur desenini tanıyamıyor; ölçüm geçersiz.")
        return 1
    print(f"✅ KURAL 0 — detektör canlı ({len(DETEKTOR_SINAVI)} örnekli sınav geçildi).")

    if not KAYNAK.is_dir():
        print(f"🔴 ÖLÇÜLEMEDİ: {KAYNAK} yok — 'bakamadım' ile 'temiz' aynı değildir.")
        return 1

    # ── TARAMA (glob TIRNAK içinde değil, Python'da — zsh glob ölümü yok).
    dosyalar = sorted(KAYNAK.rglob("*.swift"))
    tarandi = len(dosyalar)

    ihlaller: list[str] = []
    periodic_siteleri: list[str] = []
    turetilmis: list[str] = []   # .periodic VAR ama kadansı literal değil (canlı negatif kontrol)

    for yol in dosyalar:
        try:
            ham = yol.read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError) as hata:
            print(f"🔴 OKUNAMADI: {yol.relative_to(IOS_KOK)} — {hata}")
            return 1
        kod = kodu_ayikla(ham)
        if ".periodic(" not in kod:
            continue
        if not PERIODIC.search(kod):
            turetilmis.append(str(yol.relative_to(IOS_KOK)))
        for m in PERIODIC.finditer(kod):
            deger = float(m.group(1))
            etiket = f"{yol.relative_to(IOS_KOK)}:{satir_no(kod, m.start())} → by: {m.group(1)}"
            periodic_siteleri.append(etiket)
            if deger >= 1.0:
                ihlaller.append(etiket)

    # ── KURAL 3 (VAKUM) — önce, çünkü sıfır dosyada her kural "geçer".
    print(
        f"── taranan .swift: {tarandi} · literal .periodic sitesi: {len(periodic_siteleri)}"
        f" · türetilmiş kadanslı .periodic: {len(turetilmis)}"
    )
    for t in turetilmis:
        print(f"   · {t} — .periodic VAR, kadansı literal DEĞİL (kural gereği serbest)")
    if tarandi == 0:
        print("🔴 VAKUM: hiç .swift taranmadı — ölçüm yapılmadı, 'temiz' denemez.")
        return 1

    kirmizi = 0

    # ── KURAL 1 — koşulsuz saniye-ölçekli tik.
    if ihlaller:
        kirmizi += 1
        print(f"🔴 KURAL 1 — koşulsuz sabit kadans ({len(ihlaller)} site):")
        for s in ihlaller:
            print(f"   ✕ {s}   (kalan süreye bakmıyor → CountdownCadence kullan)")
    else:
        print("✅ KURAL 1 — hiçbir yüzeyde literal ≥1sn sabit kadans yok.")

    # ── KURAL 2 — kadans tablosu düzleştirilmemiş.
    if not KADANS.exists():
        kirmizi += 1
        print(f"🔴 KURAL 2 — {KADANS.relative_to(IOS_KOK)} YOK; kadansın tek kaynağı silinmiş.")
    else:
        kadans_kod = kodu_ayikla(KADANS.read_text(encoding="utf-8"))
        eksik = [aciklama for anahtar, (imza, aciklama) in TABLO.items() if imza not in kadans_kod]
        if "func interval(remaining: TimeInterval) -> TimeInterval" not in kadans_kod:
            eksik.append("saf fonksiyon interval(remaining:)")
        if "struct CountdownSchedule: TimelineSchedule" not in kadans_kod:
            eksik.append("CountdownSchedule takvimi")
        if eksik:
            kirmizi += 1
            print("🔴 KURAL 2 — kadans tablosu düzleşmiş/sökülmüş:")
            for e in eksik:
                print(f"   ✕ {e}")
        else:
            print("✅ KURAL 2 — kadans tablosu çivili (3600/300 · 60/10/1 · takvim yerinde).")

    if kirmizi:
        print(f"🔴 {kirmizi} kural düştü — geri sayım kadansı gerilemiş.")
        return 1

    print("✅ KADANS ÇİVİLİ — geri sayımlar kalan süreye göre uyanıyor.")
    return 0


if __name__ == "__main__":
    sys.exit(main())

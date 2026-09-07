#!/usr/bin/env python3
"""
SIRALAMA DÖNEM SEÇİCİSİ YERELDEN — tahta ADI ise [K] (25.16, 2026-09-07)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`LBPeriod.rawValue` bir İÇ KİMLİKTİR ("Daily" · "Weekly" · "Monthly") ve
doğrudan ekrana basılıyordu ⇒ **Türk oyuncu sıralama ekranında İngilizce
görüyordu.** Bu 25.13'ün EKRAN İKİZİDİR: sunucu yarısı 2026-09-04'te inmişti
(`periyot-etiketi.ts` — bildirim başlığı artık cihaz diliyle), ama aynı
kelimeler EKRANDA hâlâ İngilizceydi. **Tek yerde kapatılan kusur ikizinde
yaşar** ([[feedback_ikiz_ekran]]).

═══ İKİ ŞEY AYRILIR — VE BU AYRIM KURALIN KENDİSİDİR ═══════════════════════
 · **DÖNEM** (`LBPeriod`) bir ZAMAN DİLİMİDİR → yerelleştirilir.
 · **TAHTA ADI** (`LBModule`) bir ÖZEL İSİMDİR → [K] mühürlü, ÇEVRİLMEZ:
   "Laser Focus Again" · "Crypto Market" · "Mind League" · "Streak".
   (`LeaderBoardFilterModel` kendi yorumunda yazıyor: *"Ad [K] — 'Mind
   League' kanonik, çevrilmez."*)
⇒ Bu nöbet dönemi ZORLAR, tahta adına DOKUNULMASINI ise YASAKLAR. İkisi de
kırmızı yakar: eksik çeviri kadar FAZLA çeviri de bir kusurdur.

⚠ SÖZLÜK SUNUCUYLA AYNI OLMALI (`periyotEtiketi` → GÜNLÜK/HAFTALIK/AYLIK):
iki yüzey aynı dönemi başka türlü adlandırırsa oyuncu iki farklı şey sanır.

MUTASYON KANITI:
  MS1 filtre çubuğu `rawValue`ya döner        → 🔴
  MS2 `baslik` yerelden okumayı bırakır       → 🔴
  MS3 TR dize düşer                            → 🔴
  MS4 tahta adı ÇEVRİLİR ([K] ihlali)          → 🔴
  MS5 dedektör körleştirilir                   → 🔴 (vakum)
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
MODEL = KOK / "CryptoHighway/Components/LeaderBoard/LeaderBoardFilterModel.swift"
BAR = KOK / "CryptoHighway/Components/LeaderBoard/LeaderBoardFilterBar.swift"
DIZELER = [
    KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
]

DONEM_ANAHTARLARI = [
    "leaderboard.period.daily",
    "leaderboard.period.weekly",
    "leaderboard.period.monthly",
]
# [K] mühürlü tahta adları — ÇEVRİLMEZ.
TAHTA_ADLARI = ["Laser Focus Again", "Crypto Market", "Mind League"]


def yorumsuz(metin: str) -> str:
    metin = re.sub(r"/\*[\s\S]*?\*/", "", metin)
    return "\n".join(
        l for l in metin.split("\n")
        if not l.strip().startswith("//") and not l.strip().startswith("///")
    )


def main() -> int:
    hata = []

    # 🔴 VAKUM — NÖBET KENDİ SUSTURULMASINI DA GÖRMELİ (MS5 dersi).
    # Dönem anahtarı listesi boşaltılırsa aşağıdaki "eksik anahtar" döngüsü
    # hiç dönmez ve "kusur yok" der; **boş kümede her iddia doğrudur**
    # ([[feedback_vakum_basari]]).
    if len(DONEM_ANAHTARLARI) != 3 or len(TAHTA_ADLARI) < 3:
        print("🔴 VAKUM: kural kümeleri bozulmuş (dönem %d/3 · tahta %d) — "
              "boş kümede 'kusur yok' her zaman doğrudur"
              % (len(DONEM_ANAHTARLARI), len(TAHTA_ADLARI)))
        return 1

    for yol in (MODEL, BAR):
        if not yol.exists():
            print(f"🔴 DOSYA YOK: {yol.name}")
            return 1

    model = yorumsuz(MODEL.read_text(encoding="utf-8"))
    bar = yorumsuz(BAR.read_text(encoding="utf-8"))

    # VAKUM — gerçekten gövde okuduk mu?
    if len(model) < 400 or len(bar) < 300:
        print("🔴 VAKUM: kaynak şüpheli biçimde küçük — tarama kör olabilir")
        return 1

    # 1 · DÖNEM ekranda YERELDEN gelir: `baslik` var ve AppLocale okur.
    if "var baslik: String" not in model:
        hata.append("`LBPeriod.baslik` YOK — dönem adı ekrana ham `rawValue` ile basılıyor olabilir")
    else:
        # ⚠ BU KURAL SÜSTÜ (MS2) ve mutasyon yakaladı: ilk hâli *"blokta
        # `AppLocale.t(` geçiyor mu"* diye soruyordu. ÜÇ `case` var; birini
        # sabit dizeye çeviren mutasyon YEŞİL geçti çünkü öteki ikisi jetonu
        # ayakta tutuyordu — *bir jeton, üç geçiş*
        # ([[feedback_varlik_sorgusu_kordur]]).
        # Kural SAYIYA çekildi: ÜÇ dönemin ÜÇÜ de yerelden okumalı.
        blok = model[model.index("var baslik: String"):][:800]
        n = blok.count("AppLocale.t(")
        if n < 3:
            hata.append(
                "`baslik` %d/3 dönemde yerelden okuyor — kalanı sabit dize (biri bile "
                "İngilizce kalırsa oyuncu karışık dil görür)" % n
            )

    # 2 · Filtre çubuğu DÖNEMİ `rawValue` ile ÇİZEMEZ.
    #    ⚠ Kural role bağlı: `LBPeriod.*.rawValue` ya da `period.rawValue`.
    for desen in (r"LBPeriod\.\w+\.rawValue", r"\bperiod\.rawValue\b"):
        if re.search(desen, bar):
            hata.append(f"filtre çubuğu dönemi HAM basıyor ({desen}) — yerelleştirme atlanıyor")

    # 3 · Dizeler İKİ dilde ve DEĞERLERİ ayrışmalı (TR ≠ EN).
    degerler = {}
    for yol in DIZELER:
        metin = yol.read_text(encoding="utf-8")
        for k in DONEM_ANAHTARLARI:
            m = re.search(r'^"%s"\s*=\s*"([^"]*)"' % re.escape(k), metin, re.M)
            if not m:
                hata.append(f"`{k}` eksik: {yol.parent.name}")
            else:
                degerler.setdefault(k, []).append(m.group(1))
    for k, v in degerler.items():
        if len(v) == 2 and v[0] == v[1]:
            hata.append(f"`{k}` iki dilde AYNI ({v[0]}) — çeviri yapılmamış")

    # 4 · TAHTA ADLARI ÇEVRİLMEZ — [K] mührü. Fazla çeviri de kusurdur.
    for yol in DIZELER:
        metin = yol.read_text(encoding="utf-8")
        for ad in TAHTA_ADLARI:
            m = re.search(r'^"([^"]*)"\s*=\s*"%s"' % re.escape(ad), metin, re.M)
            # Ad bir DEĞER olarak geçiyorsa sorun yok; ANAHTAR olup BAŞKA bir
            # değere çevrildiyse [K] ihlalidir.
            m2 = re.search(r'^"%s"\s*=\s*"([^"]*)"' % re.escape(ad), metin, re.M)
            if m2 and m2.group(1) != ad:
                hata.append(f"[K] İHLALİ: tahta adı çevrilmiş — \"{ad}\" → \"{m2.group(1)}\" ({yol.parent.name})")
            del m

    if hata:
        print("🔴 SIRALAMA DÖNEM DİLİ — %d KUSUR" % len(hata))
        for h in hata:
            print(f"   · {h}")
        print("\n   DÖNEM bir zaman dilimidir → yerelleştirilir.")
        print("   TAHTA ADI bir özel isimdir → [K] mühürlü, çevrilmez. İkisi de kırmızı yakar.")
        return 1

    print("✅ dönem seçicisi yerelden (3 anahtar × 2 dil, değerler ayrışık) · tahta adları [K] korunuyor")
    return 0


if __name__ == "__main__":
    sys.exit(main())

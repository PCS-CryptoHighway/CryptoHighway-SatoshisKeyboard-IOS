#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""GİZLİ JEST BÜTÇESİ — görünmez jest EKLENMEZ (anatomi SPEC §2.5).

Kaynak: `anatomi-tuvali/SPEC.md` §2.5 REDDEDİLEN JESTLER. Belge üç jesti
gerekçesiyle reddediyor ve bir bütçe koyuyor:

    "Gizli jest bütçesi: 1, ve DOLU (basılı-tut = DŌJŌ KİLİDİ)."

Reddetme gerekçeleri ürünün fiziğinden geliyor, zevkten değil:
  · ÇİFT-TIK ayrı hedefe → tek-tıka ~300 ms bekleme dayatır; saniyedeki
    dokunuş sayısıyla oynanan bir oyunda bu ZEHİRDİR.
  · ALT-ORTA TUŞTA KAYDIRMA → iOS home-indicator / Android gesture-nav ile
    çakışır.
  · GÖRÜNMEZ ÇOKLU JEST → coachmark ve erişilebilirlik borcu doğurur.

🔴 NİYE BU BİR NÖBET: bu deponun kayıtlı yasağı zaten var — *"Tap zone'a yeni
gesture ASLA"* — ve o yasak İKİ KEZ REVERT'le öğrenildi. Ama yasak yalnız
anayasada yazılıydı; hiçbir kapı onu ölçmüyordu. Hatırlamak bir mekanizma
değildir ([[feedback_hatirlamak_mekanizma_degil]]).

ÖLÇÜM (2026-09-09, ana iOS deposu):
    onLongPressGesture 0 · LongPressGesture 0 · çift-tık (`count: 2`) 0
Yani bütçe bugün **0/1 kullanılmış**: matruşkanın dōjō kilidi henüz bu
depoya inmedi (EV/matruşka `CryptoHighwayIOS-anatomi` hattında yaşıyor).

⚠ TABAN NİYE 0 VE NE ZAMAN 1 OLUR: dōjō kilidi bu depoya İNDİĞİ commit'te
taban 1'e çıkar — ÖNCE değil. Bir tabanı "ileride gerekecek" diye şimdiden
gevşetmek, kapıyı o gün gelmeden açmaktır. Taban bir SAYI değil bir DEFTER:
yükselişi aynı commit'te gerekçesiyle yazılır.

⚠ KAPSAM DÜRÜSTÇE: `DragGesture` ve `simultaneousGesture` SAYILMAZ. Ölçüldü
(26 · 5) ve sınıflandırılmadan sayılırlarsa kapı gürültü üretir — kaydırma,
sayfa geçişi ve swipe-back standart yüzeylerdir, "gizli jest" değildir. Bu
kapı yalnız SPEC'in ADIYLA reddettiği iki aileyi ölçer: basılı-tut ve
çift-tık. Ham sayı önce sınıflandırılır ([[feedback_ham_sayi_yaniltir]]).
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
TABAN_DOSYA = Path(__file__).resolve().parent / "gizli_jest_taban.txt"

# SPEC §2.5'in ADIYLA reddettiği aileler. Desen KOD üzerinde aranır.
AILELER = {
    "basılı-tut": r"\.onLongPressGesture\b|LongPressGesture\s*\(",
    "çift-tık": r"\.onTapGesture\s*\(\s*count:\s*2\b",
}
MIN_DOSYA = 400


def kodu_ayikla(metin: str) -> str:
    """Yorum ve dizeleri BOŞLUKLA değiştirir — satır sayısı korunur.

    Bu depo yasaklarını YORUMDA yazar; bu dosyanın kendi başlığı
    `onLongPressGesture` sözcüğünü taşıyor. Yorumu koda saymak, kuralı
    anlatan cümleyi ihlal sanmaktır ([[feedback_yorum_kodu_taklit_eder]]).
    """
    metin = re.sub(r"/\*.*?\*/", lambda m: " " * len(m.group(0)), metin, flags=re.S)
    metin = re.sub(r"//[^\n]*", lambda m: " " * len(m.group(0)), metin)
    metin = re.sub(r'"(?:[^"\\\n]|\\.)*"', lambda m: " " * len(m.group(0)), metin)
    return metin


def taban_oku():
    if not TABAN_DOSYA.exists():
        return None
    for satir in TABAN_DOSYA.read_text(encoding="utf-8").splitlines():
        s = satir.strip()
        if s and not s.startswith("#"):
            try:
                return int(s.split()[0])
            except ValueError:
                return None
    return None


def main() -> int:
    if not KAYNAK.is_dir():
        print("🔴 VAKUM: kaynak ağacı yok (%s) — kapı ÖLÇEMEZ." % KAYNAK)
        return 2
    if not AILELER:
        print("🔴 VAKUM: aile kümesi boş — bu kapı ÖLÇMÜYOR.")
        return 2

    dosyalar = sorted(KAYNAK.rglob("*.swift"))
    if len(dosyalar) < MIN_DOSYA:
        print("🔴 VAKUM: yalnız %d .swift tarandı (beklenen ≥%d) — kök yanlış "
              "ya da ağaç budanmış; 'ihlal yok' burada iyi haber DEĞİL."
              % (len(dosyalar), MIN_DOSYA))
        return 2

    bulgular = []
    for p in dosyalar:
        try:
            kod = kodu_ayikla(p.read_text(encoding="utf-8"))
        except Exception:
            continue
        for ad, desen in AILELER.items():
            for m in re.finditer(desen, kod):
                satir = kod[:m.start()].count("\n") + 1
                bulgular.append((ad, p.relative_to(KOK), satir))

    taban = taban_oku()
    if taban is None:
        print("🔴 TABAN YOK — `%s` kurulmadan bu kapı bir MANDAL değildir."
              % TABAN_DOSYA.name)
        return 1

    n = len(bulgular)
    if n > taban:
        print("🔴 GİZLİ JEST BÜTÇESİ AŞILDI — %d > taban %d" % (n, taban))
        for ad, yol, satir in bulgular:
            print("  ✕ %-12s %s:%d" % (ad, yol, satir))
        print("   SPEC §2.5: gizli jest bütçesi 1 ve DOLU (basılı-tut = dōjō "
              "kilidi). Çift-tık tek-tıka ~300 ms bekleme dayatır ve bu oyun "
              "saniyedeki dokunuşla oynanır; görünmez jest coachmark ve "
              "erişilebilirlik borcu doğurur.")
        print("   ⚠ Bu deponun tap yüzeyine jest ekleme geçmişi İKİ REVERT'tir.")
        return 1

    if n < taban:
        print("⚠ TABAN DÜŞÜRÜLEBİLİR: %d < taban %d — `%s` güncellenmeli "
              "(mandal yalnız düşer)." % (n, taban, TABAN_DOSYA.name))
        return 1

    print("✅ GİZLİ JEST BÜTÇESİ TUTUYOR — %d = taban %d · %d .swift tarandı "
          "(aileler: %s · yorum ve dizeler SOYULDU)"
          % (n, taban, len(dosyalar), " · ".join(AILELER)))
    return 0


sys.exit(main())

#!/usr/bin/env python3
"""
FREE TRIAL PARİTESİ — `.storekit` yerel yapılandırması ↔ ASC gerçeği (2026-08-22)

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
KUSUR NEYDİ: App Store Connect'te dört aboneliğin DÖRDÜNDE de FREE_TRIAL
(1×ONE_WEEK, 175 ülke) kuruluydu — Apple'ın kendi kaydıyla ölçüldü
(`scripts/asc-verify-free-trial.ts`, 2026-08-22: `4/4 abonelikte FREE_TRIAL`).
Ama HER İKİ `.storekit` dosyasında da dört abonelikte `introductoryOffer`
**null**'dı.

NASIL GÖRÜNÜYORDU: hiçbir şekilde. Sessizdi. Simülatör/StoreKit-test
koşumunda paywall açılıyor, ürünler geliyor, fiyatlar doğru — yalnız
"7 gün ücretsiz" satırı hiç doğmuyordu. Yeşil bir ekranda EKSİK olan şey
görünmez. Katalog nöbeti (`catalog_parity.py`) bu ayrışmayı göremezdi:
o yalnız ürün kimliği + FİYAT karşılaştırıyor, `introductoryOffer` orada
0 isabet. Yani ürün "var"dı, fiyatı "doğru"ydu, teklifi YOKTU —
[[feedback-var-olmak-anlamli-degil]]: bir alanın var olması, anlamlı bir
değer taşıdığı anlamına gelmez.

NEDEN BU ÇÖZÜM: teklifin varlığını sormak yetmez, **DOĞRU TÜRÜNÜ** sormak
gerekir. `paymentMode` yanlış olursa (`payAsYouGo`/`payUpFront`) giriş
periyodu ÜCRETLİdir — deneme değil indirimdir; ekran yine bir şeyler
gösterir ve yine yanlış olur. O yüzden burada tür, süre ve periyot sayısı
AYRI AYRI ölçülür.

⚠ SINIR — dürüstçe yazılıyor: bu dosya YEREL yapılandırmadır.
`.storekit` yalnız simülatör/StoreKit-test koşumunu besler; CANLI satın
almayı ETKİLEMEZ. Buradaki yeşil "kullanıcılara trial açıldı" demek
DEĞİLDİR — "trial artık yerelde GÖRÜNÜR ve bir regresyon sessiz kalmaz"
demektir. Canlı gerçeği yalnız ASC söyler (bkz. asc-verify-free-trial.ts).

⚠ İKİZ KURALI: iki `.storekit` dosyası bugün birebir aynıdır. Biri
düzeltilip diğeri unutulursa kusur ikizinde yaşamaya devam eder
([[feedback-ikiz-ekran]]) — bu yüzden EŞİTLİK de bir kapıdır.

Çıkış kodu: ayrışma ya da ölçülemezlik varsa 1, temizse 0.
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
STOREKIT = [
    IOS_KOK / "CryptoHighway" / "CryptoHighway.storekit",
    IOS_KOK / "CryptoHighway" / "CryptoHighwaySynced.storekit",
]

# ── BEKLENEN GERÇEK — Apple'ın kendi kaydından alındı, uydurulmadı.
#    Ölçüm: scripts/asc-verify-free-trial.ts · 2026-08-22
#      com.cryptohighway.sub.{basic,premium,pro,ultimate}
#      → FREE_TRIAL 1×ONE_WEEK ×175 ülke  (READY_TO_SUBMIT)
#    ONE_WEEK, StoreKit yapılandırma şemasında ISO-8601 "P1W" karşılığıdır.
BEKLENEN_ODEME = "free"          # paymentMode: free | payAsYouGo | payUpFront
BEKLENEN_SURE = "P1W"            # subscriptionPeriod (ASC: ONE_WEEK)
BEKLENEN_PERIYOT = 1             # numberOfPeriods

# Beklenen abonelik kimlikleri. SAYI yetmez — KİMLİK sorulur: dört kayıt
# okumak, DOĞRU dört kaydı okumak değildir ([[feedback-ham-sayi-yaniltir]]).
BEKLENEN_ABONELIKLER = {
    "com.cryptohighway.sub.basic",
    "com.cryptohighway.sub.premium",
    "com.cryptohighway.sub.pro",
    "com.cryptohighway.sub.ultimate",
}


def abonelikler(veri: dict) -> dict[str, dict]:
    """productID → abonelik nesnesi (tüm gruplar düzleştirilir)."""
    sonuc: dict[str, dict] = {}
    for g in veri.get("subscriptionGroups", []):
        for s in g.get("subscriptions", []):
            pid = s.get("productID")
            if pid:
                sonuc[pid] = s
    return sonuc


def teklif_sorunlari(pid: str, abone: dict) -> list[str]:
    """Bir aboneliğin giriş teklifini ölçer; sorun METİNLERİ döndürür."""
    teklif = abone.get("introductoryOffer")
    if teklif is None:
        return [
            f"{pid}: introductoryOffer NULL — ASC'de FREE_TRIAL var, yerelde YOK. "
            "Simülatörde deneme satırı HİÇ doğmaz."
        ]
    if not isinstance(teklif, dict):
        return [f"{pid}: introductoryOffer bir nesne değil ({type(teklif).__name__})."]

    sorunlar: list[str] = []
    odeme = teklif.get("paymentMode")
    if odeme != BEKLENEN_ODEME:
        sorunlar.append(
            f"{pid}: paymentMode={odeme!r} (beklenen {BEKLENEN_ODEME!r}) — "
            "'free' değilse giriş periyodu ÜCRETLİdir; deneme değil indirimdir."
        )
    sure = teklif.get("subscriptionPeriod")
    if sure != BEKLENEN_SURE:
        sorunlar.append(
            f"{pid}: subscriptionPeriod={sure!r} (ASC {BEKLENEN_SURE!r} diyor) — "
            "yerel ekran yanlış süre gösterir."
        )
    sayi = teklif.get("numberOfPeriods")
    if sayi != BEKLENEN_PERIYOT:
        sorunlar.append(
            f"{pid}: numberOfPeriods={sayi!r} (beklenen {BEKLENEN_PERIYOT})."
        )
    if not str(teklif.get("internalID", "")).strip():
        sorunlar.append(f"{pid}: internalID boş — Xcode teklifi kimliksiz kaydeder.")
    return sorunlar


def dedektor_kor_mu() -> str | None:
    """
    🔴 VAKUM KORUMASI — ÖLÇERİN KENDİSİNİ ÖLÇER.
    Bir kapı kendi kurulumunu ölçmemeli: `teklif_sorunlari` her girdiye
    "temiz" diyorsa, yeşil bir rapor hiçbir şey kanıtlamaz. Bu yüzden
    BOZUK örnekler dedektöre sunulur ve YAKALANMALARI beklenir.
    """
    saglam = {
        "displayPrice": "0.00",
        "internalID": "TEST0001",
        "numberOfPeriods": BEKLENEN_PERIYOT,
        "paymentMode": BEKLENEN_ODEME,
        "subscriptionPeriod": BEKLENEN_SURE,
    }
    if teklif_sorunlari("x", {"introductoryOffer": saglam}):
        return "sağlam teklif REDDEDİLDİ — dedektör yanlış alarm veriyor."

    bozuklar = {
        "null teklif": None,
        "ücretli giriş": {**saglam, "paymentMode": "payAsYouGo"},
        "yanlış süre": {**saglam, "subscriptionPeriod": "P1M"},
        "yanlış periyot sayısı": {**saglam, "numberOfPeriods": 3},
        "kimliksiz": {**saglam, "internalID": ""},
    }
    for ad, bozuk in bozuklar.items():
        if not teklif_sorunlari("x", {"introductoryOffer": bozuk}):
            return f"BOZUK örnek yakalanmadı: {ad}"
    return None


def main() -> int:
    # ── Önce ölçer sınanır, sonra ölçülen.
    kor = dedektor_kor_mu()
    if kor:
        print(f"🔴 DEDEKTÖR KÖR: {kor}")
        print("   Yeşil rapor bu durumda YALANDIR — bu yüzden exit 1.")
        return 1

    toplam_sorun = 0
    ham_metinler: dict[str, str] = {}

    for yol in STOREKIT:
        # "Bakamadım" ile "temiz" AYNI ŞEY DEĞİLDİR.
        if not yol.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: {yol} yok.")
            return 1
        ham = yol.read_text(encoding="utf-8")
        ham_metinler[yol.name] = ham
        try:
            veri = json.loads(ham)
        except json.JSONDecodeError as e:
            print(f"🔴 ÖLÇÜLEMEDİ: {yol.name} ayrıştırılamadı — {e}")
            print("   Bozuk JSON'u Xcode de açamaz; 'sorun yok' demek YANLIŞ olur.")
            return 1

        abone_haritasi = abonelikler(veri)
        print(f"\n── {yol.name} · {len(abone_haritasi)} abonelik ──")

        # 🔴 VAKUM: boş/eksik liste üzerinde her `all(...)` TEMİZ görünür.
        # `all([])` True'dur — sıfır abonelik okunmuş bir dosya, dört
        # aboneliği de doğru olan bir dosyayla AYNI ŞEKLE sahip olurdu.
        eksik_kimlik = BEKLENEN_ABONELIKLER - set(abone_haritasi)
        if eksik_kimlik:
            print(f"🔴 VAKUM: beklenen abonelikler okunamadı: {sorted(eksik_kimlik)}")
            print(f"   Okunan: {sorted(abone_haritasi)}")
            print("   Sıfır/eksik kayıt üzerinde 'ayrışma yok' demek anlamsızdır.")
            return 1

        dosya_sorun = 0
        for pid in sorted(BEKLENEN_ABONELIKLER):
            sorunlar = teklif_sorunlari(pid, abone_haritasi[pid])
            for s in sorunlar:
                print(f"   🔴 {s}")
            dosya_sorun += len(sorunlar)

        toplam_sorun += dosya_sorun
        if dosya_sorun == 0:
            print(
                f"   ✅ 4/4 abonelikte FREE_TRIAL "
                f"({BEKLENEN_ODEME} · {BEKLENEN_SURE} · ×{BEKLENEN_PERIYOT})"
            )

    # ── İKİZ KAPISI: biri düzeltilip diğeri unutulursa kusur ikizinde yaşar.
    adlar = list(ham_metinler)
    if len(adlar) == 2 and ham_metinler[adlar[0]] != ham_metinler[adlar[1]]:
        print(f"\n🔴 İKİZLER AYRIŞTI: {adlar[0]} ≠ {adlar[1]}")
        print("   İki dosya bugüne dek birebir aynıydı; ayrışma yeni bir sessiz kayıptır.")
        toplam_sorun += 1

    print()
    if toplam_sorun == 0:
        print("✅ FREE TRIAL PARİTESİ TAM — yerel yapılandırma ASC gerçeğiyle aynı.")
        print("   (yerel görünürlük kapısıdır; canlı hakikat ASC'dedir)")
        return 0
    print(f"🔴 TOPLAM AYRIŞMA: {toplam_sorun}")
    return 1


if __name__ == "__main__":
    sys.exit(main())

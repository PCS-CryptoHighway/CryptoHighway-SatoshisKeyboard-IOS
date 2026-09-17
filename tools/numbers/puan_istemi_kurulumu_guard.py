#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""PUAN İSTEMİ KURULUMU — ölü kapı nöbeti (2026-09-17 · hüküm 21.290).

═══ NİYE VAR ═══════════════════════════════════════════════════════════════
`ReviewPrompt` tam yazılmış bir kapıydı: beş şart (≥12 kazanım · likidasyondan
20 dk uzak · yılda ≤3 · 45 gün aralık · tören üstüne inmez · ön planda aktif
sahne) ve kendi NotificationCenter bağlantıları `begin()` içinde hazırdı.
AMA `begin()` HİÇBİR YERDEN ÇAĞRILMIYORDU. Dosyanın kendi uyarısı birebir
gerçekleşmişti: *"Bu tek satır uygulamanın açılışında ÇAĞRILMALIDIR.
Çağrılmazsa bu dosya sessizce ölüdür."*

Kusurun şekli "hata" değil SESSİZLİK: kod derlenir, test edilecek bir davranış
yoktur, hiçbir yere uyarı düşmez — yalnız istem hiç sorulmaz ve 12 kazanım
sayacı ömür boyu 0 kalır. Bir satır silinince aynı sessizlik geri gelir; bu
yüzden kural YORUMA değil MEKANİZMAYA bağlandı
([[feedback_hatirlamak_mekanizma_degil]]).

═══ YASALAR ═════════════════════════════════════════════════════════════════
  Y1  KURULUM VAR — `AppDelegate.swift` içinde `ReviewPrompt.begin()` çağrısı
      KOD olarak geçer. Yorumdaki anma SAYILMAZ (`//` öncesi aranır):
      [[feedback_yorum_kodu_taklit_eder]].
  Y2  GÖZLEMCİ BOŞ KAPIDA BEKLEMEZ — `ReviewPrompt.swift`in `addObserver`
      ile DİNLEDİĞİ her bildirim adı, depoda gerçekten POST edilir.
      ⚠ Ad listesi burada YENİDEN YAZILMAZ, kaynaktan ÇIKARILIR (üreteç):
      elle yazılmış bir liste kaynak değişince sessizce ayrışır.
      ⚠ Ve arama ÇOK SATIRLI çağrıyı görmek zorundadır: `NotificationCenter
      .default.post(` çağrısı bu depoda ad ve nesneyi AYRI satırlara yazıyor;
      tek satırlık bir desen "post yok" der ve YANLIŞ bir yokluk iddiası üretir
      (2026-09-17'de tam bu oldu). Bu yüzden dosya bütün olarak taranır.
  Y3  İDEMPOTENT — `begin()` ikinci çağrıda no-op kalır (`guard !started`).
      Bu olmazsa gözlemciler iki kez kurulur ve her kazanım ÇİFT sayılır.
  VAKUM  Kaynak dosyalar yoksa/boşsa ya da hiç dinlenen ad bulunamazsa
      ÖLÇÜM YOK sayılır ve KIRMIZI yanar — "koşamadım" ile "temiz" aynı şekle
      sahip olamaz ([[feedback_vakum_basari]]).
"""
import re
import sys
from pathlib import Path

# parents[2] = depo kökü (`tools/numbers/<dosya>` → `tools` → kök).
# parents[1] yazıp `tools`u kök sanmak vakum kapısını tetikledi (2026-09-17):
# kapı "dosya yok" deyip KIRMIZI yandı — sessizce "temiz" DEMEDİ.
KOK = Path(__file__).resolve().parents[2]
APPDELEGATE = KOK / "CryptoHighway/AppDelegate.swift"
REVIEWPROMPT = KOK / "CryptoHighway/Utils/ReviewPrompt.swift"
SWIFT_KOK = KOK / "CryptoHighway"


def kod_satirlari(metin: str) -> str:
    """`//` sonrasını atar — yorumdaki anma kod sayılmaz."""
    ciktilar = []
    for satir in metin.splitlines():
        kesik = satir.split("//", 1)[0]
        ciktilar.append(kesik)
    return "\n".join(ciktilar)


def main() -> int:
    bulgular: list[str] = []

    # ── VAKUM ──────────────────────────────────────────────────────────────
    for yol in (APPDELEGATE, REVIEWPROMPT):
        if not yol.is_file() or yol.stat().st_size == 0:
            print(f"🔴 VAKUM: {yol.relative_to(KOK)} yok ya da BOŞ — ölçüm yapılamadı")
            return 1

    ad_metni = APPDELEGATE.read_text(encoding="utf-8")
    rp_metni = REVIEWPROMPT.read_text(encoding="utf-8")

    # ── Y1 · kurulum var (KOD olarak) ─────────────────────────────────────
    ad_kod = kod_satirlari(ad_metni)
    if "ReviewPrompt.begin()" not in ad_kod:
        bulgular.append(
            "Y1 KURULUM YOK — `ReviewPrompt.begin()` AppDelegate'te KOD olarak geçmiyor. "
            "Bu satır olmadan gözlemciler hiç kurulmaz: kazanım sayacı 0 kalır, istem "
            "HİÇ sorulmaz ve hiçbir yere uyarı düşmez (sessiz ölüm)."
        )

    # ── Y3 · idempotent ────────────────────────────────────────────────────
    rp_kod = kod_satirlari(rp_metni)
    if "guard !started" not in rp_kod:
        bulgular.append(
            "Y3 İDEMPOTENT DEĞİL — `begin()` içinde `guard !started` yok. İkinci çağrı "
            "gözlemcileri TEKRAR kurar ve her kazanım ÇİFT sayılır."
        )

    # ── Y2 · dinlenen her ad gerçekten post ediliyor ───────────────────────
    #   Adlar KAYNAKTAN çıkarılır: `forName: .<ad>` deseni.
    dinlenen = sorted(set(re.findall(r"forName:\s*\.(\w+)", rp_kod)))
    if not dinlenen:
        print("🔴 VAKUM: ReviewPrompt hiçbir bildirim dinlemiyor görünüyor — desen kaymış olabilir")
        return 1

    # Tüm Swift kaynağı BÜTÜN olarak taranır: post çağrısı bu depoda ad ve
    # nesneyi ayrı satırlara yazıyor, satır satır aramak yanlış "yok" üretir.
    havuz = []
    for p in SWIFT_KOK.rglob("*.swift"):
        try:
            havuz.append(kod_satirlari(p.read_text(encoding="utf-8")))
        except (UnicodeDecodeError, OSError):
            continue
    if len(havuz) < 300:
        print(f"🔴 VAKUM: yalnız {len(havuz)} Swift dosyası okundu (<300) — tarama kapsamı şüpheli")
        return 1
    tum_kod = "\n".join(havuz)

    for ad in dinlenen:
        # `post(` ile aynı çağrı içinde `.<ad>` geçiyor mu (çok satırlı çağrı dahil).
        desen = re.compile(r"\.post\((?:[^()]|\([^()]*\))*?\.%s\b" % re.escape(ad), re.S)
        if not desen.search(tum_kod):
            bulgular.append(
                f"Y2 BOŞ KAPI — `.{ad}` dinleniyor ama depoda hiçbir yerden POST edilmiyor. "
                "Gözlemci ömür boyu tetiklenmez; kurulum yapılmış görünür, davranış ölüdür."
            )

    # ── HÜKÜM ──────────────────────────────────────────────────────────────
    if bulgular:
        print(f"🔴 PUAN İSTEMİ KURULUMU: {len(bulgular)} ihlal")
        for b in bulgular:
            print(f"  ✕ {b}")
        return 1

    print(
        "✅ PUAN İSTEMİ KURULU — begin() AppDelegate'te kod olarak var · "
        f"idempotent · dinlenen {len(dinlenen)} bildirim ({', '.join(dinlenen)}) "
        f"gerçekten post ediliyor ({len(havuz)} Swift dosyası tarandı)"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())

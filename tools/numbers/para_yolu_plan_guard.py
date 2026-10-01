#!/usr/bin/env python3
"""
PARA YOLU PLAN NÖBETİ — para yolundaki backend adsız kalamaz (2026-08-23, GEREK-0876)

═══ ÇİVİLENEN HÜKÜM ═════════════════════════════════════════════════════════
`continue-nifty-pnueli.md` §4.12.C / §4.14.B8 T12:

    "'Para yolunda ama planda YOK' satırı F1'e alınır — özellikle `refund`
     (iade/askı) ve `v3-apple` (makbuz doğrulama), çünkü ikisi de
     *'para alındı, ürün yok'* sınıfının kalan yüzeyleridir."

İhlali şöyle görünür: *"Oyuncu parasını verir, ürünü gelmez; iade/askı yolu
gözetimsiz kalır."* Gözetimin ilk adımı ADI ANMAKTIR: planda adı geçmeyen
bir yüzey için kimse kapı yazmaz, kimse test istemez, kimse sormaz.

═══ NEDEN BU NÖBET (kapı ölçüldü, YOKTU) ════════════════════════════════════
Hüküm planda YAZILI ve bugün KARŞILANIYOR — `refund` ve `v3-apple` planın
F1 satırında adıyla anılıyor. Ama bunu ölçen hiçbir şey yoktu: iOS'taki 73
nöbetin hiçbiri `continue-nifty-pnueli.md`yi OKUMUYOR, sunucudaki 214 süitin
hiçbiri plan belgesine bakmıyor. Yani kazanım tamamen bir hatırlamaya
dayanıyordu; sunucuya yeni bir para özelliği eklendiği gün sessizce kaybolurdu.

═══ 🔴 TÜRETME TEK BAŞINA YETMEZ — ÖLÇÜLDÜ ══════════════════════════════════
İlk tasarım "para yolunu koddan TÜRET" idi. Türetme (bir `src/features/*`
dizini `prisma.purchase.` / `prisma.refund.` / `appleProductId` /
`PaymentProvider` sembollerinden birine dokunuyorsa para yolundadır) 12 dizin
buluyor — ve **`v3-apple` onlardan biri DEĞİL**. Çünkü o dizin yalnız webhook
rotasını monte ediyor; parayı `subscription.service` işliyor. Yani türetme,
hükmün ADIYLA işaret ettiği yüzeyi tam da orada kaçırıyor.

Bu yüzden kapı İKİ YARIMDIR ve ikisi de gerekir:
  A. ADLI KAPSAM — hükmün kendi listesi (anayasa `kapsam` alanı). Değişmez
     zemin; her adın hem diskte VAR olması hem planda ANILMASI beklenir.
  B. TÜRETİLEN KAPSAM — koddan bulunan para yolu. Yeni doğan bir para
     özelliği planda adsızsa BURADA yakalanır (A onu bilemez).

═══ ÜÇ SÖZLEŞME ═════════════════════════════════════════════════════════════
1. 🔴 ADLI KAPSAMIN her adı `src/features/<ad>/` olarak DİSKTE var.
   Yoksa kapsam kurgudur: plan ile kod ayrışmış demektir.
2. 🔴 ADLI + TÜRETİLEN kapsamdaki her ad PLANDA adıyla anılır.
3. 🔴 `refund` ve `v3-apple` planda **F1 ile aynı satırda** anılır — hüküm
   "adı geçsin" demiyor, "F1'e alınır" diyor.

⚠ KAPSAM (aşırı iddia edilmez): bu kapı ADIN ANILDIĞINI ölçer. O yüzeyin
GERÇEKTEN yapıldığını, test edildiğini ya da doğru çalıştığını SÖYLEMEZ.

═══ NEDEN PLAN BİRLEŞİMİ (2026-09-27) ═══════════════════════════════════════
SK 2.0 programının planı AYRI dosyada yaşıyor (`humming-yawning-moon.md` +
`humming-yawning-moon-arsiv.md`); nöbet ise ilk-bulunan TEK dosyayı (1.3'ün
"MONEY IN" planı) okuyordu. Server `sk` birleşimiyle doğan para yolu
`sk-onboarding` (arcade stake'i sanal $→P1X + başlangıç paketi) SK planında
adıyla anılıyor ama 1.3 planında anılmıyor → nöbet KIRMIZI, TestFlight 2008
kapısı arşivi başlatmadı. Çözüm kuralı gevşetmek DEĞİL: plan artık MEVCUT
bütün adayların BİRLEŞİMİDİR. Adlı kapsam, türetme ve dışlama listesi aynen
duruyor; hiçbir aday yoksa ÖLÇÜLEMEDİ (kırmızı) davranışı korunur.
Mutasyon: `para_yolu_plan_mutasyon.py` (okunan planlar `PARA_YOLU_PLANLARI`
ortam değişkeniyle geçersiz kılınır — yalnız test kancası; plan dosyalarına
yazılmaz).

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS_KOK = Path(__file__).resolve().parents[2]

PLAN_ADAYLARI = [
    # 2026-09-03: ana plan bölündü — §4.12.C / §4.14.B8 gövdesi ARŞİV'de yaşıyor;
    # `continue-nifty-pnueli.md` artık 700 baytlık bir işaretçi (VAKUM kapısı onu yakalar).
    Path.home() / ".claude" / "plans" / "ARSIV-continue-nifty-pnueli.md",
    Path.home() / ".claude" / "plans" / "continue-nifty-pnueli.md",
    # 2026-09-27: SK 2.0 programının planı (ayrı dosya) — bkz. künye "NEDEN PLAN BİRLEŞİMİ".
    Path.home() / ".claude" / "plans" / "humming-yawning-moon.md",
    Path.home() / ".claude" / "plans" / "humming-yawning-moon-arsiv.md",
]
# Test kancası (mutasyon koşusu): os.pathsep ile ayrılmış yollar PLAN_ADAYLARI'nın
# yerine geçer. Kanca kullanıldığında çıktıda adıyla basılır — sessiz değil.
PLAN_ORTU = os.environ.get("PARA_YOLU_PLANLARI")
if PLAN_ORTU:
    PLAN_ADAYLARI = [Path(y) for y in PLAN_ORTU.split(os.pathsep) if y]
SUNUCU_ADAYLARI = [
    *ortak_adaylar("kardes", "kok"),
]

# ── A. ADLI KAPSAM — anayasa GEREK-0876 `kapsam` alanının kendisi.
ADLI_KAPSAM = (
    "refund",
    "offer-engine",
    "store-offer",
    "store-product",
    "store-provider",
    "v3-apple",
    "marketplace",
    "caravan",
)

# Hükmün ÖZELLİKLE işaret ettiği ikisi: F1 satırında anılmak zorunda.
F1_ZORUNLU = ("refund", "v3-apple")

# ── B. TÜRETME — para yoluna dokunan semboller.
# 🔴 SET GENİŞLETİLDİ (2026-08-23) — SAHTE YEŞİL HASIM DOĞRULAMADA ÜRETİLDİ.
#
# İlk set yalnız `prisma.purchase.|prisma.refund.|appleProductId|PaymentProvider`
# idi. Doğrulayıcı sunucuya `topup-nobet.service.ts` adında yeni bir özellik
# ekledi — oyuncunun bakiyesine GERÇEK para yazıyor
# (`prisma.topUp.findUnique` → `prisma.memoryCore.update({ p1xBalance })` →
# `prisma.memoryCoreTransaction.create({ type: 'DEPOSIT' })`) — ve `tsc` exit 0
# ile derlendi. Kapı: **exit 0, ✅**, türetilen liste değişmeden 12'de kaldı.
#
# Kapının kendi gerekçesi *"sunucuya yeni bir para özelliği eklendiği gün
# sessizce kaybolurdu"* diyordu. Tam orada kayboldu: bakiyeyi FİİLEN oynatan
# modeller (`TopUp`, `MemoryCoreTransaction`, `MemoryCore.p1xBalance`,
# `StoreSale`, `StoreItemBid`, `P2PTrade`) sette YOKTU.
#
# ⇒ Sembol seti artık PARANIN NEREDE DURDUĞUNU izliyor, yalnız nereden
# GELDİĞİNİ değil. Ödeme sağlayıcısı bir kapıdır; bakiye ise paranın kendisi.
PARA_SEMBOLLERI = re.compile(
    r"prisma\.purchase\.|prisma\.refund\.|appleProductId|PaymentProvider"
    r"|prisma\.topUp\.|prisma\.memoryCoreTransaction\.|prisma\.storeSale\."
    r"|prisma\.storeItemBid\.|prisma\.p2PTrade\.|prisma\.p2pTrade\."
    r"|p1xBalance\s*:|depositFunds\s*\(|consumeUserItemByCode\s*\("
)

# Türetmenin gürültüsü: bunlar para YOLU değil, para RAPORUDUR/altyapısıdır.
# Dışlama gerekçeleriyle basılır — sessiz dışlama yok.
TURETME_DISLAMA = {
    "analytics": "gelir RAPORU okur, para yolunu yürütmez",
    "reward": "ödül hattı; satın alma referansı yalnız kaynak ayrımı için",
    "events": "etkinlik vitrininde ürün gösterir, tahsilat yapmaz",
}

KANARYA_YOK = "__nobet_vakum_kanaryasi_bulunmamali__"
KANARYA_VAR = "Highway Pass"


def ad_gecer(plan: str, ad: str) -> bool:
    """Ad planda kelime olarak geçiyor mu (backtick/tire toleranslı)."""
    return re.search(rf"(?<![\w-]){re.escape(ad)}(?![\w-])", plan) is not None


def f1_satirinda(plan: str, ad: str) -> bool:
    for satir in plan.split("\n"):
        if ad_gecer(satir, ad) and re.search(r"(?<![\w])F1(?![\w])", satir):
            return True
    return False


def main() -> int:
    # ══ VAKUM 0 — ARAÇ SINAVI ══════════════════════════════════════════════
    if not ad_gecer("bak `v3-apple` burada", "v3-apple"):
        print("🔴 DEDEKTÖR KÖR: ad arayıcı tireli adı bulamıyor.")
        return 1
    if ad_gecer("v3-apple-legacy satırı", "v3-apple"):
        print("🔴 DEDEKTÖR KÖR: ad arayıcı daha uzun bir adı yanlışlıkla eşliyor.")
        return 1
    if not f1_satirinda("| PARA | `refund` | F1 |", "refund"):
        print("🔴 DEDEKTÖR KÖR: F1 satır okuyucusu bozuk.")
        return 1
    if f1_satirinda("| PARA | `refund` | F2 |", "refund"):
        print("🔴 DEDEKTÖR KÖR: F1 okuyucusu F2'yi F1 sanıyor.")
        return 1
    if not PARA_SEMBOLLERI.search("await prisma.purchase.findMany()"):
        print("🔴 DEDEKTÖR KÖR: para sembolü deseni bozuk.")
        return 1

    # Plan = MEVCUT bütün adayların birleşimi (ilk-bulunan tek dosya DEĞİL).
    plan_yollari = [y for y in PLAN_ADAYLARI if y.exists()]
    if not plan_yollari:
        print("🔴 ÖLÇÜLEMEDİ: hiçbir plan adayı bulunamadı ("
              + " · ".join(y.name for y in PLAN_ADAYLARI) + ").")
        return 1
    plan = "\n".join(y.read_text(encoding="utf-8") for y in plan_yollari)

    sunucu = next((a for a in SUNUCU_ADAYLARI if (a / "src" / "features").is_dir()), None)
    if sunucu is None:
        print("🔴 ÖLÇÜLEMEDİ: sunucu deposu (`src/features`) bulunamadı.")
        return 1
    ozellik_kok = sunucu / "src" / "features"

    # ══ VAKUM 1 — BELGE GERÇEKTEN OKUNDU MU ════════════════════════════════
    if len(plan) < 100_000:
        print(f"🔴 VAKUM: plan yalnız {len(plan)} karakter — kırpılmış ya da yanlış dosya.")
        return 1
    if KANARYA_VAR not in plan:
        print(f"🔴 VAKUM: planda `{KANARYA_VAR}` yok — yanlış belge okunuyor.")
        return 1
    if KANARYA_YOK in plan:
        print("🔴 VAKUM: olmayan kanarya bulundu — arama yöntemi bozuk.")
        return 1

    dizinler = sorted(d.name for d in ozellik_kok.iterdir() if d.is_dir())
    if len(dizinler) < 20:
        print(f"🔴 VAKUM: yalnız {len(dizinler)} özellik dizini görüldü — kök yanlış.")
        return 1

    ihlaller: list[str] = []

    # ══ SÖZLEŞME 1 — ADLI KAPSAM DİSKTE VAR MI ═════════════════════════════
    for ad in ADLI_KAPSAM:
        if ad not in dizinler:
            ihlaller.append(
                f"ADLI KAPSAM `{ad}` diskte YOK (`src/features/{ad}/`). Plan ile kod "
                "ayrışmış: ya dizin yeniden adlandırıldı ya kaldırıldı. İkisi de "
                "planın ve bu nöbetin GÜNCELLENMESİNİ gerektirir."
            )

    # ══ TÜRETME — koddan para yolu ═════════════════════════════════════════
    turetilen: list[str] = []
    for ad in dizinler:
        d = ozellik_kok / ad
        for ts in d.rglob("*.ts"):
            try:
                if PARA_SEMBOLLERI.search(ts.read_text(encoding="utf-8", errors="ignore")):
                    turetilen.append(ad)
                    break
            except OSError:
                continue

    # ══ VAKUM 2 — TÜRETME ÇALIŞTI MI ═══════════════════════════════════════
    if len(turetilen) < 5:
        print(f"🔴 VAKUM: türetme yalnız {len(turetilen)} para dizini buldu (beklenen 5+).")
        print("   Prisma modeli ya da sembol adları değiştiyse bu yarım artık kör.")
        return 1

    yargilanan_turetme = [a for a in turetilen if a not in TURETME_DISLAMA]

    # ══ SÖZLEŞME 2 — PLANDA ANILIYOR MU ════════════════════════════════════
    for ad in sorted(set(ADLI_KAPSAM) | set(yargilanan_turetme)):
        if ad in dizinler and not ad_gecer(plan, ad):
            kok = "ADLI" if ad in ADLI_KAPSAM else "TÜRETİLEN"
            ihlaller.append(
                f"{kok} para yolu `{ad}` PLANDA ADSIZ. Planda adı geçmeyen bir para "
                "yüzeyi için kimse kapı yazmaz — 'para alındı, ürün yok' sınıfı "
                "orada gözetimsiz kalır."
            )

    # ══ SÖZLEŞME 3 — F1 ════════════════════════════════════════════════════
    for ad in F1_ZORUNLU:
        if not f1_satirinda(plan, ad):
            ihlaller.append(
                f"`{ad}` planda F1 ile AYNI SATIRDA anılmıyor. Hüküm 'adı geçsin' "
                "demiyor: *\"F1'e alınır — özellikle `refund` ve `v3-apple`\"*."
            )

    if ihlaller:
        print(f"🔴 PARA YOLU PLAN İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ PARA YOLU PLANDA ADIYLA ANILIYOR")
    if PLAN_ORTU:
        print("   ⓘ plan adayları PARA_YOLU_PLANLARI ile geçersiz kılındı (test kancası)")
    print(f"   · plan birleşimi {len(plan_yollari)} dosya ({len(plan):,} karakter): "
          + " · ".join(y.name for y in plan_yollari))
    print(f"   · ADLI kapsam {len(ADLI_KAPSAM)}: " + " · ".join(ADLI_KAPSAM))
    print(f"   · TÜRETİLEN para dizini {len(turetilen)}: " + " · ".join(sorted(turetilen)))
    for ad, neden in TURETME_DISLAMA.items():
        if ad in turetilen:
            print(f"   ⓘ türetmeden dışlandı: {ad} — {neden}")
    print(f"   · F1 satırında: " + " · ".join(F1_ZORUNLU))
    print("   ⚠ KAPSAM: ADIN ANILDIĞINI ölçer; o yüzeyin yapıldığını/test edildiğini")
    print("     SÖYLEMEZ.")
    return 0


if __name__ == "__main__":
    sys.exit(main())

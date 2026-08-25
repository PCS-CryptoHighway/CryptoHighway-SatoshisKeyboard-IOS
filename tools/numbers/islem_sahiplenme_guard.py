#!/usr/bin/env python3
"""
İŞLEM SAHİPLENME NÖBETİ — GEREK-0945 (2026-08-25)

═══ KURAL ═══════════════════════════════════════════════════════════════════
Anayasa: *"İstemci kendi ürünü olmayan bir işlemi sahiplenmemeli;
`transaction.productID` beklenen ürünle eşleşmiyorsa POST atılmamalı."*

═══ MEKANİZMA — bu kural neden var ═════════════════════════════════════════
StoreKit'in `purchase()` çağrısı **her zaman az önce seçilen ürünü döndürmez.**
Kuyrukta bitirilmemiş eski bir işlem varsa ONU döndürür. Kodun kendi yorumu
(FounderOfferViewModel) mekanizmayı satır satır yazıyor:

    "`product.id` ekranda seçilen üründür; kuyrukta bitirilmemiş eski bir
     işlem varsa `purchase()` ONU döndürür ve etiket yanlış olur → sunucu
     bütünlük kontrolü reddeder, işlem asla bitirilemez, KİLİT KENDİNİ BESLER."

Yani ihlalin bedeli tek bir hatalı grant değil: **oyuncu kalıcı olarak kilitli
kalır.** Ödeme alınmıştır, ürün gelmez, ve her yeniden deneme aynı zehirli
işlemi yeniden çeker. Bu, bu deponun `PurchaseIncident` sınıfının kaynağıdır.

═══ İKİ DOĞRU DESEN VAR — ve nöbet İKİSİNİ DE tanımalı ═════════════════════
Ölçüm (2026-08-25) kuralın bugün **iki farklı biçimde** karşılandığını gösterdi:

  A · REDDET     `if transaction.productID != item.appleProductId {
                     try await iapManager.deliverForeignTransaction(transaction); return }`
                 → CaravanViewModel · CaravanTopupsViewModel

  B · SAHİPLENME `purchasePackAsync(packProductId: transaction.productID, …)`
                 → FounderOfferViewModel · LiveEventDetailView
                 Kendi ürününü İDDİA ETMEZ; işlemin KENDİ kimliğini gönderir.
                 Sunucu ne satıldıysa onu teslim eder.

İkisi de kuralı karşılıyor. Bir nöbetin yalnız A'yı araması B'yi **yanlış
suçlar**; ve yanlış suçlayan bir kapı, ilk yanlış alarmda "sus" edilir —
yani bir daha hiçbir şeyi korumaz.

⇒ Nöbet A'yı ya da B'yi arar; YASAKLADIĞI tek şey C'dir:

  C · SAHTE İDDİA `purchaseX(productId: product.id, transactionId: transaction.id)`
                  → ekranda seçilen ürünü, gelen işlemin kimliğiyle POST etmek.
                  İki gerçek karışır ve kilit doğar.

═══ NEDEN DÜZ GREP YETMEZ ══════════════════════════════════════════════════
`product.id` bu dosyalarda MEŞRU biçimde de geçiyor (`purchasedProductsID
.contains(product.id)` gibi okumalar). Yasak olan şey **POST gövdesine
konması**. Bu yüzden nöbet `purchase()` çağrısından sonraki PENCEREYİ okur ve
o pencerede ya A ya B arar — dosyanın geri kalanına bakmaz.

Ve yorumlar ÖNCE sökülür: bu dosyaların gerekçe blokları `transaction.productID`
sözcüğünü zaten geçiriyor. Kusuru ANLATAN yorum onu ÇÖZMÜŞ sayılmaz.

Bulgular satırla değil SEMBOLLE çapalanır ([[feedback_satir_referansi_curur]]).
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"

# StoreKit satın alma çağrısı — dönen değer `transaction`.
CAGRI = re.compile(r"\b(?:iapManager|IAPManager\.shared)\.purchase\(\s*product\b")

# A · REDDET: işlem kimliği beklenenle karşılaştırılıyor.
DESEN_A = re.compile(r"transaction\.productID\s*(?:!=|==)")

# B · SAHİPLENME: işlemin KENDİ kimliği gönderiliyor.
#
# 🔴 ALAN ADI LİSTESİ ELLE YAZILMAZ — ilk yazımda öyleydi ve HEMEN yanıldı:
# `productId|productID|packProductId|caravanItemId` yazmıştım, gerçek kod
# `storeProductId` kullanıyordu (abonelik yolu) ve nöbet DOĞRU kodu ihlal
# saydı. Kapsamı saymak yerine DESENDEN türet ([[feedback_hatirlamak_mekanizma_degil]]:
# "kusur ikinci kez olduysa ilk çözüm YORUMDU").
# ⇒ ...Product... biçimindeki HER argüman adı kabul edilir.
ARGUMAN_ADI = r"\w*[Pp]roduct\w*"
DESEN_B = re.compile(ARGUMAN_ADI + r"\s*:\s*transaction\.productID")

# C · SAHTE İDDİA: ekranda seçilen ürün **POST gövdesine** konuyor.
#
# 🔴 İLK YAZIMDA BU DESEN ÜÇ KALEMİ YANLIŞ SUÇLADI ve suçlama ikna ediciydi:
# `productID: product.id,` satırları GERÇEKTEN vardı. Ama üçü de
# `AnalyticsManager.trackPurchase(...)` çağrısındaydı — yani TELEMETRİ, POST
# değil. Ve telemetride `product.id` DOĞRU olandır: oyuncunun neye tıkladığını
# ölçüyoruz, sunucuya ne iddia ettiğimizi değil.
#
# Ders kayıtlı ve burada tekrarlandı: yanlış suçlayan kapı GEVŞETİLMEZ, DAHA
# DOĞRU yapılır. Çözüm deseni daraltmak değil, BAĞLAMI okumak — `product.id`
# yalnız bir **PurchaseService POST çağrısının** argüman listesindeyse ihlaldir.
POST_CAGRISI = re.compile(r"PurchaseService\.shared\.\w+\(")
DESEN_C_ALAN = re.compile(ARGUMAN_ADI + r"\s*:\s*product\.id\b")


def sahte_iddia(pencere: str) -> bool:
    """`product.id` bir PurchaseService POST çağrısının argümanında mı?

    Telemetri (`trackPurchase`) ve okuma (`purchasedProductsID.contains`)
    çağrıları MEŞRUDUR ve bu fonksiyon onları görmez.
    """
    for m in POST_CAGRISI.finditer(pencere):
        # Çağrının argüman listesi: açılış parantezinden eşleşen kapanışa.
        derinlik, i = 0, m.end() - 1
        while i < len(pencere):
            if pencere[i] == "(":
                derinlik += 1
            elif pencere[i] == ")":
                derinlik -= 1
                if derinlik == 0:
                    break
            i += 1
        if DESEN_C_ALAN.search(pencere[m.end() : i]):
            return True
    return False

# Çağrıdan sonra bakılacak pencere. Neden 60: en uzun meşru gövde
# (PurchaseScreen abonelik dalı) ~45 satır; 60 pay bırakır ama bir sonraki
# `purchase()` çağrısına taşacak kadar geniş değil.
PENCERE = 60


def yorumsuz(src: str) -> str:
    """Blok ve satır yorumlarını sil; dize içindeki `//` korunur."""
    bloksuz = re.sub(r"/\*[\s\S]*?\*/", lambda m: re.sub(r"[^\n]", " ", m.group()), src)
    out = []
    for satir in bloksuz.split("\n"):
        i = satir.find("//")
        if i < 0:
            out.append(satir)
            continue
        once = satir[:i]
        out.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(out)


def _kendini_sina() -> None:
    """İyi örnekte sus, kötü örnekte bağır — her koşuda."""
    assert DESEN_A.search("if transaction.productID != item.appleProductId {")
    assert DESEN_B.search("packProductId: transaction.productID,")
    # 🔴 elle yazılmış liste bunu KAÇIRMIŞTI — desenden türetme sınanır:
    assert DESEN_B.search("storeProductId: transaction.productID,")
    assert DESEN_B.search("caravanItemProductID: transaction.productID,")
    # 🔴 C YALNIZ POST BAĞLAMINDA ihlaldir — üç sentetik örnekle sınanır:
    assert sahte_iddia("PurchaseService.shared.purchasePackAsync(\n  packProductId: product.id,\n)")
    # …ama TELEMETRİ meşrudur (ilk yazım tam burada üç kalemi yanlış suçladı):
    assert not sahte_iddia('AnalyticsManager.shared.trackPurchase(\n "purchase_success",\n productID: product.id,\n)')
    # …ve B, C sanılmamalı:
    assert not sahte_iddia("PurchaseService.shared.purchasePackAsync(\n  packProductId: transaction.productID,\n)")
    # …ve meşru okuma POST değildir:
    assert not sahte_iddia("iapManager.purchasedProductsID.contains(product.id)")
    assert "let a = 1" in yorumsuz("let a = 1 // transaction.productID")
    assert "productID" not in yorumsuz("let a = 1 // transaction.productID")


def main() -> int:
    _kendini_sina()

    dosyalar = sorted(KAYNAK.rglob("*.swift"))
    if len(dosyalar) < 100:
        print(f"🔴 ÖLÇÜLEMEDİ: yalnız {len(dosyalar)} Swift dosyası bulundu (≥100 beklenir).")
        return 1

    ihlaller: list[str] = []
    cagri_sayisi = 0
    desenler: dict[str, int] = {"A-REDDET": 0, "B-SAHİPLENME": 0}

    for p in dosyalar:
        kod = yorumsuz(p.read_text(encoding="utf-8"))
        satirlar = kod.split("\n")
        for i, satir in enumerate(satirlar):
            if not CAGRI.search(satir):
                continue
            cagri_sayisi += 1
            pencere = "\n".join(satirlar[i : i + PENCERE])
            sembol = f"{p.relative_to(KOK).as_posix()} → `purchase(product)` #{cagri_sayisi}"

            # C önce: sahte iddia varsa diğerleri onu affetmez.
            if sahte_iddia(pencere):
                ihlaller.append(
                    f"{sembol}: POST gövdesine **`product.id`** konuyor — ekranda seçilen "
                    "ürün, gelen işlemin kimliğiyle birlikte gönderiliyor. Kuyrukta eski bir "
                    "işlem varsa iki gerçek karışır; sunucu reddeder, işlem bitirilemez ve "
                    "KİLİT KENDİNİ BESLER (ödeme alınmış, ürün gelmez)."
                )
                continue

            if DESEN_A.search(pencere):
                desenler["A-REDDET"] += 1
            elif DESEN_B.search(pencere):
                desenler["B-SAHİPLENME"] += 1
            else:
                ihlaller.append(
                    f"{sembol}: işlem kimliği NE karşılaştırılıyor NE gönderiliyor. "
                    "`purchase()` dönen işlemin gerçekten seçilen ürün olduğunu hiçbir yerde "
                    "doğrulamıyor — yabancı bir işlem sessizce kendi ürünümüz sayılabilir."
                )

    # 🔴 VAKUM: hiç çağrı bulunamadıysa bu "temiz" değil, ÖLÇÜLEMEDİ'dir.
    if cagri_sayisi == 0:
        print("🔴 VAKUM: hiçbir `iapManager.purchase(product)` çağrısı bulunamadı.")
        print("   IAPManager API'si yeniden adlandırıldıysa bu nöbet artık HİÇBİR ŞEY")
        print("   ölçmüyor demektir — desen güncellenmeli.")
        return 1

    if ihlaller:
        print(f"🔴 İŞLEM SAHİPLENME İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        print("\n   İki DOĞRU desen var, biri uygulanmalı:")
        print("     A · REDDET     — `transaction.productID != beklenen` → deliverForeignTransaction")
        print("     B · SAHİPLENME — POST'a `transaction.productID` gönder (kendi ürününü İDDİA ETME)")
        return 1

    print(f"✅ İŞLEM SAHİPLENME TEMİZ ({cagri_sayisi} satın alma çağrısı)")
    print(f"   · A-REDDET {desenler['A-REDDET']} · B-SAHİPLENME {desenler['B-SAHİPLENME']}")
    print("   · yasak desen (POST'a `product.id`) hiçbir çağrı penceresinde YOK")
    print("   ⚠ SINIR: nöbet çağrı SONRASI 60 satırlık pencereyi okur; doğrulama")
    print("     daha uzağa taşınırsa yanlış alarm verir — o durumda pencere değil")
    print("     KODUN YERİ düzelir (doğrulama çağrının yanında durmalı).")
    return 0


if __name__ == "__main__":
    sys.exit(main())

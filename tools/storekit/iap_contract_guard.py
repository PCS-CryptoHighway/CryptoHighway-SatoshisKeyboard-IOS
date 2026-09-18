#!/usr/bin/env python3
"""
IAP TAŞIYICI SÖZLEŞME NÖBETİ — satın alma hattının dört çivisi (2026-08-22)

═══ NEDEN VAR: KUSUR "BUGÜN YOK", KAPI DA YOKTU ═════════════════════════
`IAPManager.swift` bugün DÖRT sözleşmenin dördünü de DOĞRU uyguluyor. Sorun
kodda değil, kodun ETRAFINDA: bu dosyayı hiçbir nöbet TUTMUYORDU.

  · iOS'ta test target'ı YOK (`*Tests*` araması boş döner).
  · Çapraz-depo jest nöbetlerinin hiçbiri IAPManager'a bakmıyor.
  · IAPManager'a BAKAN üç alet vardı, ÜÇÜ DE BAŞKA ŞEY tutuyordu:
      - `rail_product_guard.py`  → yalnız `unknownProductIDs` / `subtracting` /
        `formUnion` / catch dalı. MERGE'e HİÇ bakmıyor.
      - `misafir_odeme_koprusu_guard.py` → IAPManager.swift'i AÇIKÇA ATLIYOR
        (`if y.name in ("IAPManager.swift", ALERT.name): continue`), yalnız
        ÇAĞIRAN yüzeyleri tutuyor.
      - `cta_sku_yukleme_guard.py` → yalnız `IAPManager.shared.products` okumasını.

Ölçüm: `merged` · `.finish()` · `product.purchase()` sözcüklerinin tools/
ağacında **0 isabeti** vardı. Yani `self.products = storeProducts` yazan ya da
`finish()`i `purchase(_:)`e geri koyan bir refactor, diskteki nöbetlerin
HEPSİNİ yeşil bırakırdı. Yeşil, "denetlendi" demek değildi; "kimse bakmadı"
demekti — bu deponun kayıtlı vakum sınıfı.

Bu nöbet o boşluğu kapatır. Dört sözleşme, tek dosya, dört bağımsız denetim.

═══ ÇİVİLENEN DÖRT SÖZLEŞME ═════════════════════════════════════════════
(1) TEK-NOKTA KAPI — misafir kontrolü `product.purchase()` çağrısından ÖNCE.
    VARLIK DEĞİL SIRA denetlenir: kontrol StoreKit akışı başladıktan sonra
    gelirse Apple ödemeyi çoktan almış olur; hata artık "satın alamazsın"
    değil, "paran alındı ama teslim edemiyorum" anlamına gelir.

(2) MERGE (replace DEĞİL) — `loadProducts` ÜÇ AYRIK ID setinden çağrılıyor
    (abonelik+starter / GOLD-USD topup / caravan item). Düz atama önceki
    setin Product'larını siler → o sekmede satın alma "product not found"
    ile düşer, ray fiyatsız kalır. Denetim iki yönlü: sözlük ÖNCEKİ
    `self.products`ten TOHUMLANMALI, ve `self.products`e yapılan HER atamanın
    sağ tarafı `merged`den gelmeli (yalnız `= storeProducts` yasağı yetmez;
    `= storeProducts.sorted(...)` de aynı kusurdur).

(3) FINISH YALNIZ BACKEND'DEN SONRA — `purchase(_:)` gövdesinde `.finish()`
    (ve `finishTransaction(` çağrısı) YASAK; `finishTransaction(_:)` gövdesinde
    `await transaction.finish()` ZORUNLU. İki yön de para kaybettirir:
    erken finish → para alınır teslim edilmez (Apple bir daha vermez);
    finish'in hiç yapılmaması → StoreKit her açılışta yeniden teslim eder.

(4) TESLİM YOLU ASLA GATE'LENMEZ — `handleIncoming` / `notifyBackend` /
    `deliverForeignTransaction` gövdelerinde `isAnonymous` ya da
    `accountLinkRequired` ARANMAZ. Bu, hattın EN PAHALI ters yönü: parası
    alınmış misafir işlemi yanlışlıkla gate'lenirse teslim EDİLEMEZ hâle
    gelir. Kapı yalnız (1)'deki tek noktadadır; teslim koşulsuzdur.

═══ NÖBET KENDİ KURULUMUNU ÖLÇMEZ ═══════════════════════════════════════
Dört denetim BAĞIMSIZ: her mutasyon tam birini düşürür, diğer üçünü yeşil
bırakır. Kanıtlanan mutasyonlar (bkz. kalem PK-ekonomi-12):
  M1 misafir throw'unu `product.purchase()` SONRASINA taşı  → yalnız (1)
  M2 `self.products = merged...` → `self.products = storeProducts` → yalnız (2)
  M3 `purchase(_:)` içine `await transaction.finish()` ekle   → yalnız (3)
  M4 `notifyBackend` başına isAnonymous guard'ı ekle          → yalnız (4)
  M0 IAPManager okunamaz / `purchase(` yok                    → VAKUM, exit 1

Yorumlar SÖKÜLEREK taranır: IAPManager yasaklarını yorumda YAZIYOR
("// finish YOK — caller backend doğrulaması sonrası…"). Kuralı ANLATAN
satır, kuralı UYGULAYAN satır değildir; sökücü olmadan nöbet yorum okur.

Çıkış kodu: ihlal ya da vakum varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2] / "CryptoHighway"
IAP = KOK / "Service" / "IAPManager.swift"


def kodu_ayikla(src: str) -> str:
    """Yorumları söker — kuralı ANLATAN satır, kuralı UYGULAYAN satır değildir."""
    src = re.sub(r"/\*[\s\S]*?\*/", "", src)
    cikti = []
    for satir in src.split("\n"):
        i = satir.find("//")
        if i < 0:
            cikti.append(satir)
            continue
        once = satir[:i]
        cikti.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(cikti)


def govde(kod: str, imza: str) -> str:
    """`imza` regex'inden sonraki ilk `{`den başlayıp süslü parantez dengeleyerek
    fonksiyon gövdesini keser. Dize içindeki süsler atlanır (kesim kaymasın).
    Bulunamazsa BOŞ döner — çağıran bunu vakum sayar, 'temiz' saymaz."""
    m = re.search(imza, kod)
    if not m:
        return ""
    i = kod.find("{", m.start())
    if i < 0:
        return ""
    derinlik = 0
    dizede = False
    kacis = False
    for j in range(i, len(kod)):
        c = kod[j]
        if dizede:
            if kacis:
                kacis = False
            elif c == "\\":
                kacis = True
            elif c == '"':
                dizede = False
            continue
        if c == '"':
            dizede = True
        elif c == "{":
            derinlik += 1
        elif c == "}":
            derinlik -= 1
            if derinlik == 0:
                return kod[i : j + 1]
    return ""


def main() -> int:
    ihlaller: list[str] = []

    # ══ M0 VAKUM: dosya okunmadan verilen hüküm hüküm değildir ═══════════
    if not IAP.exists():
        print(f"🔴 VAKUM: {IAP} YOK — 'bakamadım' ile 'temiz' aynı şey değildir.")
        return 1
    ham = IAP.read_text(encoding="utf-8", errors="replace")
    if len(ham) < 3000:
        print(f"🔴 VAKUM: IAPManager.swift beklenenden küçük ({len(ham)} bayt) — okuma yarım.")
        return 1
    iap = kodu_ayikla(ham)
    if "func purchase(" not in iap:
        print("🔴 VAKUM: `func purchase(` BULUNAMADI — dosya taşınmış ya da desen bozuk.")
        return 1
    # Sökücü kör olursa TÜM denetimler yorum okur ve sahte-yeşil verir.
    if kodu_ayikla("// await transaction.finish()").strip():
        print("🔴 DEDEKTÖR KÖR: yorum sökücü bozuk — nöbetin tamamı anlamsız.")
        return 1
    if not kodu_ayikla('let s = "// bu bir dize, yorum değil"').strip():
        print("🔴 DEDEKTÖR KÖR: yorum sökücü dize içindeki `//`yi kesiyor.")
        return 1

    # Gövdeler TEK YERDE kesilir; her biri kendi çapasıyla vakum korumalı.
    # (Çapa, o denetimin ÖLÇTÜĞÜ şey DEĞİL — yoksa kapı kendi kurulumunu ölçerdi.)
    g_purchase = govde(iap, r"func\s+purchase\s*\(\s*_\s+product\s*:")
    g_load = govde(iap, r"func\s+loadProducts\s*\(\s*ids\s*:")
    g_finish = govde(iap, r"func\s+finishTransaction\s*\(\s*_\s+transaction\s*:")
    g_incoming = govde(iap, r"func\s+handleIncoming\s*\(")
    g_notify = govde(iap, r"func\s+notifyBackend\s*\(")
    g_foreign = govde(iap, r"func\s+deliverForeignTransaction\s*\(")

    capalar = [
        ("purchase(_:)", g_purchase, "product.purchase("),  # 21.301: `options:` alabilir
        ("loadProducts(ids:)", g_load, "Product.products(for:"),
        ("finishTransaction(_:)", g_finish, "purchasedProductsID"),
        ("handleIncoming(_:)", g_incoming, "checkVerified"),
        ("notifyBackend(_:)", g_notify, "PurchaseService"),
        ("deliverForeignTransaction(_:)", g_foreign, "notifyBackend"),
    ]
    for ad, gov, capa in capalar:
        if len(gov) < 40:
            print(f"🔴 VAKUM: `{ad}` gövdesi kesilemedi ({len(gov)} bayt) — imza değişmiş olabilir.")
            return 1
        if capa not in gov:
            print(f"🔴 VAKUM: `{ad}` gövdesinde çapa `{capa}` YOK — yanlış blok kesilmiş.")
            return 1

    # ══ 1. TEK-NOKTA KAPI: misafir kontrolü StoreKit akışından ÖNCE ══════
    # VARLIK değil SIRA. Kontrol `product.purchase()`ten sonraysa Apple parayı
    # çoktan almıştır; kapı artık kapı değil, teslim engelidir.
    i_anon = g_purchase.find("isAnonymous")
    i_throw = g_purchase.find("StoreError.accountLinkRequired")
    i_store = g_purchase.find("product.purchase(")
    if i_anon < 0 or i_throw < 0:
        ihlaller.append(
            "🔴 MİSAFİR KAPISI YOK: `purchase(_:)` gövdesinde `isAnonymous` + "
            "`throw StoreError.accountLinkRequired` bulunamadı. Misafir oturum "
            "parayla temas eder ve teslim edilecek hesap YOKTUR."
        )
    elif not (i_anon < i_store and i_throw < i_store):
        ihlaller.append(
            "🔴 KAPI GEÇ: misafir kontrolü `product.purchase()` çağrısından "
            f"SONRA (isAnonymous@{i_anon} · throw@{i_throw} · purchase@{i_store}). "
            "StoreKit akışı başlamışken atılan hata parayı geri getirmez — "
            "'satın alamazsın' cümlesi 'paran alındı, teslim edemiyorum'a döner."
        )

    # ══ 2. MERGE (replace DEĞİL) ═════════════════════════════════════════
    # Sözlük ÖNCEKİ listeden tohumlanmalı; boş sözlükten başlamak replace'in
    # kılık değiştirmiş hâlidir.
    if not re.search(r"var\s+merged\s*=\s*Dictionary\(\s*self\.products", g_load):
        ihlaller.append(
            "🔴 MERGE TOHUMU YOK: `var merged = Dictionary(self.products…` "
            "bulunamadı. `loadProducts` 3 AYRIK ID setinden çağrılıyor "
            "(abonelik+starter / GOLD-USD topup / caravan item); önceki setten "
            "tohumlanmayan sözlük onların Product'larını SİLER → o sekmede "
            "satın alma 'product not found' ile düşer."
        )
    if not re.search(r"for\s+\w+\s+in\s+storeProducts\s*\{[^}]*merged\[[^\]]+\]\s*=", g_load):
        ihlaller.append(
            "🔴 UPSERT YOK: `for … in storeProducts { merged[…] = … }` "
            "bulunamadı — yeni gelen ürün eskisinin üzerine yazılmıyor, "
            "fiyat/lokalizasyon güncellemesi raya hiç ulaşmaz."
        )
    atamalar = re.findall(r"self\.products\s*=\s*([^\n]+)", g_load)
    if not atamalar:
        ihlaller.append(
            "🔴 VAKUM/İHLAL: `loadProducts` gövdesinde `self.products` ATAMASI YOK "
            "— ya yükleme koptu ya desen değişti; ikisi de sessiz kalamaz."
        )
    for rhs in atamalar:
        if not rhs.lstrip().startswith("merged"):
            ihlaller.append(
                f"🔴 REPLACE: `self.products = {rhs.strip()[:60]}` — atama "
                "`merged`den GELMİYOR. Bu düz atama, başka ekranın yüklediği "
                "ürünleri siler (`= storeProducts` kadar `= storeProducts.sorted(…)` "
                "de aynı kusurdur). Ray fiyatsız kalır."
            )

    # ══ 3. FINISH YALNIZ BACKEND DOĞRULAMASINDAN SONRA ═══════════════════
    if re.search(r"\.finish\(\s*\)", g_purchase):
        ihlaller.append(
            "🔴 ERKEN FINISH: `purchase(_:)` gövdesinde `.finish()` VAR. "
            "Backend doğrulamadan finish edilen işlemi Apple bir daha teslim "
            "ETMEZ → para alınır, ürün verilmez. finish'in tek yeri "
            "`finishTransaction(_:)`dir ve onu caller backend onayından sonra çağırır."
        )
    if "finishTransaction(" in g_purchase:
        ihlaller.append(
            "🔴 ERKEN FINISH (dolaylı): `purchase(_:)` `finishTransaction(` "
            "ÇAĞIRIYOR — sonuç aynı: backend doğrulamadan 'teslim edildi' denir."
        )
    if not re.search(r"await\s+transaction\.finish\(\s*\)", g_finish):
        ihlaller.append(
            "🔴 FINISH HİÇ YAPILMIYOR: `finishTransaction(_:)` gövdesinde "
            "`await transaction.finish()` YOK. Sözleşmenin diğer yönü: finish "
            "edilmeyen işlemi StoreKit HER AÇILIŞTA yeniden teslim eder "
            "(sonsuz retry + tekrar tekrar grant denemesi)."
        )

    # ══ 4. TESLİM YOLU ASLA GATE'LENMEZ (en pahalı ters yön) ═════════════
    # Parası alınmış işlem KİMİN adına geldiyse ona teslim edilir. Buraya
    # konan bir misafir kontrolü, ödemiş oyuncunun ürününü kalıcı olarak yer.
    for ad, gov in (
        ("handleIncoming(_:)", g_incoming),
        ("notifyBackend(_:)", g_notify),
        ("deliverForeignTransaction(_:)", g_foreign),
    ):
        for yasak in ("isAnonymous", "accountLinkRequired"):
            if yasak in gov:
                ihlaller.append(
                    f"🔴 TESLİM GATE'LENDİ: `{ad}` gövdesinde `{yasak}` VAR. "
                    "Teslim/restore yolları misafir kapısından GEÇMEZ — parası "
                    "alınmış işlem burada durdurulursa oyuncu ödemiş ama ürünü "
                    "ALAMAMIŞ olur ve hiçbir retry bunu çözmez. Kapı yalnız "
                    "`purchase(_:)` içindeki TEK noktadadır."
                )

    if ihlaller:
        print(f"🔴 IAP TAŞIYICI SÖZLEŞME İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ IAP TAŞIYICI SÖZLEŞME NÖBETİ TEMİZ")
    print("   · misafir kapısı StoreKit akışından ÖNCE (sıra ölçüldü, varlık değil)")
    print("   · loadProducts MERGE ediyor — self.products'e her atama merged'den")
    print("   · purchase finish ETMİYOR · finishTransaction finish EDİYOR")
    print("   · teslim yolları (handleIncoming/notifyBackend/foreign) gate'siz")
    return 0


if __name__ == "__main__":
    sys.exit(main())

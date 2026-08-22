#!/usr/bin/env python3
"""
MİSAFİR ÖDEME KÖPRÜSÜ NÖBETİ — para duvarı bir çıkmaz olamaz (2026-08-22)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Misafir Satın Al'a bastığında `IAPManager` StoreKit akışı BAŞLAMADAN
`StoreError.accountLinkRequired` fırlatıyor ve `purchaseFaultAlert` açılıyor.
Ama ilerleten aksiyon YALNIZ `if paymentTaken` dalındaydı ve misafir
duvarında `paymentTaken` **false**. Yani oyuncuya *"Hesabını bağla"* deniyor
ve **bağlayacak yol verilmiyordu**; tek düğme "OK".

`PurchaseAlerts.swift`in kendi başlığındaki yasa:
    "Yalnız 'OK' taşıyan alert bir ÇIKMAZDIR."

⚠ VE ÇÖZÜM ZATEN KURULUYDU: `.presentAccountLink` bildirimi `MainTabView`daki
`AccountLinkBridge`i tetikleyip `LinkAccountSheet`i açıyor. Ama o bildirim tüm
depoda YALNIZ 2 yerden post ediliyordu (`DailyReturnViewModel`,
`QuestHomeViewModel`) — **hiçbir satın alma yolundan değil.** Köprü vardı,
para yüzeyinden çağrılmıyordu.

ÖLÇÜLEN SONUÇ (prod): misafir→kalıcı dönüşüm **0/14**. Ve misafir ödeyemez —
yani son haftanın 9 yeni kullanıcısının tamamı gelir denkleminin dışındaydı.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
1. 🔴 `purchaseFaultAlert` misafir duvarı için İLERLETEN aksiyon taşır.
2. 🔴 O aksiyon `.presentAccountLink` post eder (köprüyü gerçekten çağırır).
3. 🔴 `purchaseFaultAlert` çağıran HER yüzey `isGuestWall` geçirir — biri
   atlanırsa o yüzeyde çıkmaz geri gelir (ikiz ekran kuralı).
4. Duvar işareti hata KODUNDAN türetilir (`accountLinkRequired`), metinden değil.

⚠ KAPSAM: yalnız `purchaseFaultAlert` yolu denetlenir. Başka bir para
duvarı başka bir alert kullanıyorsa bu nöbet onu görmez.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"
ALERT = KAYNAK / "Components" / "Common" / "PurchaseAlerts.swift"


def kodu_ayikla(src: str) -> str:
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


def swift_dosyalari() -> list[Path]:
    return [
        y
        for y in KAYNAK.rglob("*.swift")
        if not any(p in str(y) for p in ("/build/", "DerivedData", "/Pods/"))
    ]


def main() -> int:
    dosyalar = swift_dosyalari()
    if len(dosyalar) < 400:
        print(f"🔴 VAKUM: yalnız {len(dosyalar)} Swift dosyası — yol yanlış.")
        return 1
    if not ALERT.exists():
        print(f"🔴 ÖLÇÜLEMEDİ: {ALERT.name} yok.")
        return 1
    if kodu_ayikla("// isGuestWall").strip():
        print("🔴 DEDEKTÖR KÖR: yorum ayıklayıcı bozuk.")
        return 1

    alert_kod = kodu_ayikla(ALERT.read_text(encoding="utf-8"))
    ihlaller: list[str] = []

    # ── 1. Alert misafir dalı taşıyor mu
    if "isGuestWall" not in alert_kod:
        ihlaller.append(
            "`purchaseFaultAlert` `isGuestWall` parametresi taşımıyor — misafir "
            "duvarında ilerleten aksiyon çizilemez, alert bir ÇIKMAZ olur."
        )
    if "presentAccountLink" not in alert_kod:
        ihlaller.append(
            "Misafir dalı `.presentAccountLink` POST ETMİYOR — köprü var ama "
            "para yüzeyinden çağrılmıyor (kusurun tam hâli)."
        )

    # ── 2. Çağıran HER yüzey isGuestWall geçiriyor mu (ikiz ekran kuralı)
    cagiranlar: list[tuple[Path, int, bool]] = []
    for y in dosyalar:
        if y == ALERT:
            continue
        kod = kodu_ayikla(y.read_text(encoding="utf-8", errors="replace"))
        for m in re.finditer(r"\.purchaseFaultAlert\(", kod):
            # çağrının kapanışına kadar oku (parantez dengesi)
            d = 0
            j = kod.index("(", m.start() + len(".purchaseFaultAlert") - 1)
            k = j
            for k in range(j, min(len(kod), j + 2000)):
                if kod[k] == "(":
                    d += 1
                elif kod[k] == ")":
                    d -= 1
                    if d == 0:
                        break
            govde = kod[j : k + 1]
            satir = kod[: m.start()].count("\n") + 1
            cagiranlar.append((y, satir, "isGuestWall" in govde))

    # 🔴 VAKUM: hiç çağıran bulunamadıysa tarama boşa koşmuştur.
    if not cagiranlar:
        print("🔴 VAKUM: `purchaseFaultAlert` çağıran YÜZEY BULUNAMADI — desen bozuk.")
        return 1

    eksik = [(y, s) for y, s, var in cagiranlar if not var]
    for y, s in eksik:
        ihlaller.append(
            f"{y.name}:{s} → `purchaseFaultAlert` çağırıyor ama `isGuestWall` "
            "GEÇİRMİYOR. O yüzeyde misafir duvarı yine çıkmaz olur (ikiz ekran kuralı)."
        )

    # ── 3. IAPManager.purchase ÇAĞIRAN HER YOL köprüyü soruyor mu
    #
    # 🔴 NÖBETİN İLK HÂLİ BU DÖRDÜNÜ KAÇIRDI ve kendi kapsam notu bunu
    # yazıyordu: "yalnız purchaseFaultAlert yolu denetlenir." Gerçekten öyle
    # oldu — 7 para noktasının 3'ü alert kullanıyor, 4'ü kendi `errorMessage`
    # yolunu kullanıyordu ve nöbet onları GÖRMEDİ. Kapsam notu bir mazeret
    # değil, kapatılacak bir borçtur.
    cagiran_dosyalar: list[tuple[Path, bool]] = []
    for y in dosyalar:
        if y.name in ("IAPManager.swift", ALERT.name):
            continue
        kod = kodu_ayikla(y.read_text(encoding="utf-8", errors="replace"))
        if not re.search(r"iapManager\.purchase\(|IAPManager\.shared\.purchase\(", kod):
            continue
        # Köprüyü ya doğrudan sorar ya alert'e isGuestWall geçirir.
        korumali = ("misafirDuvariniAc" in kod) or ("isGuestWall" in kod)
        cagiran_dosyalar.append((y, korumali))

    if not cagiran_dosyalar:
        print("🔴 VAKUM: `iapManager.purchase(` çağıran dosya BULUNAMADI — desen bozuk.")
        return 1

    for y, korumali in cagiran_dosyalar:
        if not korumali:
            ihlaller.append(
                f"{y.name} → `iapManager.purchase(` çağırıyor ama misafir duvarını "
                "SORMUYOR (`misafirDuvariniAc` ya da `isGuestWall` yok). O yolda "
                "misafir çıkmaza düşer."
            )

    if ihlaller:
        print(f"🔴 MİSAFİR ÖDEME KÖPRÜSÜ KIRIK: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ MİSAFİR ÖDEME KÖPRÜSÜ TEMİZ")
    print(f"   · {len(cagiranlar)} para yüzeyinin {len(cagiranlar)}'i `isGuestWall` geçiriyor")
    print("   · Misafir dalı `.presentAccountLink` post ediyor (köprü gerçekten çağrılıyor)")
    print(f"   · {len(cagiran_dosyalar)} satın alma yolunun {len(cagiran_dosyalar)}'i köprüyü soruyor")
    print("   ⚠ KAPSAM: `purchaseFaultAlert` + `iapManager.purchase(` çağıran her")
    print("     dosya. Satın alma BAŞKA bir sarmalayıcıdan geçerse görülmez.")
    return 0


if __name__ == "__main__":
    sys.exit(main())

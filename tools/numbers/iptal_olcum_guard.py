#!/usr/bin/env python3
"""
İPTAL ÖLÇÜM NÖBETİ — "vazgeçti" ile "hiç denemedi" aynı şekle sahip olamaz
(2026-08-22)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`IAPManager.purchase(_:)` içinde `case .userCancelled:` çıplak `return nil`di.
Oyuncu Apple'ın ödeme sayfasını AÇIP vazgeçtiğinde HİÇBİR olay doğmuyordu.
$0 gelirde "kimse butona basmadı" ile "herkes Apple sayfasında vazgeçti"
ayırt edilemiyordu: `purchase_start` → `purchase_success` uçurumunun sebebi
(fiyat direnci mi, ödeme sürtünmesi mi) yapısal olarak cevapsızdı.

⚠ VE ÖLÇÜM "VAR" SANILABİLİRDİ — `Var Olmak Anlamlı Olmak Değildir`:
`purchase(_:)`in 7 çağrı yeri sayıldı. nil dönüşünü YALNIZ 3'ü ölçüyordu
(PurchaseScreen, `purchase_fail` + `reason=client.no_transaction`). Diğer 4'ü
sessizdi: LiveEventDetailView `else { return } // iptal`, CaravanViewModel /
CaravanTopupsViewModel / FounderOfferViewModel ise `if let` ile. İKİZ EKRAN
KURALI gereği ölçüm ÇAĞIRANA değil KAYNAĞA yazıldı — yedi yüzey tek hamlede.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
1. 🔴 `.userCancelled` dalı `purchase_cancel` olayı YAZAR.
2. 🔴 `@unknown default` dalı AYRI bir ad yazar: `purchase_unknown_result`.
   (Aynı adı taşısalardı "vazgeçti" sayısı, hiç anlamadığımız bir StoreKit
   sonucuyla kirlenirdi — ölçüm ancak AYIRDIĞI kadar ölçüdür.)
3. 🔴 İki ad BİRBİRİNDEN FARKLI olmalı — 1 ve 2 tek başına bunu garanti etmez.
4. 🔴 DÖNÜŞ SÖZLEŞMESİ KORUNUR: her iki dal da `return nil` — `throw` DEĞİL.
   7 çağrı yerinin tamamı `nil == iptal` davranışına dayanıyor; `.pending`in
   `throw`u bu iki dal için ÖRNEK ALINMAZ.
5. 🔴 `.pending` dalı hâlâ `throw` eder — 4. maddeyi "her dal nil dönsün"
   diye okuyan bir düzeltme KALKAN §6-4'ü geri söküyor olurdu.

⚠ VAKUM KORUMASI (bu nöbetin İLK testi kendi görme yetisidir):
· Kaynak dosya/fonksiyon/switch bulunamazsa nöbet YEŞİL DÖNMEZ, exit 1 verir.
  "Ölçtüm, temiz" ile "bakacak yeri bulamadım" aynı şekle sahip olamaz.
· Denetim YORUMLARI SÖKÜLMÜŞ kod üzerinde yapılır. Bu şart: dosyadaki gerekçe
  yorumu `purchase_cancel` sözcüğünü METİN olarak içeriyor — yorum silinmeden
  aranırsa nöbet, kod silinse bile yorumu görüp YEŞİL kalırdı.
· `all([])` yok: her madde TEK TEK assert edilir, sayıya bakılmaz.

MUTASYON (bu nöbet gerçekten kırmızı dönüyor mu):
    `trackPurchase("purchase_cancel"` satırı silinir → exit 1 (madde 1)
    `purchase_unknown_result` → `purchase_cancel` yapılır → exit 1 (madde 3)
    `.userCancelled`ın `return nil`i `throw`a çevrilir → exit 1 (madde 4)

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
IAP = IOS_KOK / "CryptoHighway" / "Service" / "IAPManager.swift"

IPTAL_OLAYI = "purchase_cancel"
BILINMEYEN_OLAYI = "purchase_unknown_result"


def kodu_ayikla(src: str) -> str:
    """Yorumları ve string literal İÇERİKLERİNİ söker.

    Yorum sökmek ZORUNLU: gerekçe yorumu olay adlarını metin olarak taşıyor.
    String içerikleri ise ayrıca korunur — çünkü olay adları GERÇEKTEN string
    literal; bu yüzden literal'ler silinmez, yalnız brace sayımında zarar
    vermesinler diye ayrı bir kopyada boşaltılır (bkz. `govde_bul`).
    """
    src = re.sub(r"/\*[\s\S]*?\*/", "", src)
    cikti = []
    for satir in src.split("\n"):
        i = satir.find("//")
        while i >= 0:
            # Tırnak sayısı tekse `//` bir string'in İÇİNDE — yorum değil.
            if satir[:i].count('"') % 2 == 0:
                satir = satir[:i]
                break
            i = satir.find("//", i + 2)
        cikti.append(satir)
    return "\n".join(cikti)


def govde_bul(kod: str, imza: str) -> str | None:
    """`imza`dan başlayan fonksiyonun gövdesini brace eşleyerek çıkarır."""
    basla = kod.find(imza)
    if basla < 0:
        return None
    acik = kod.find("{", basla)
    if acik < 0:
        return None
    # Brace sayımı için string literal'leri boşalt (içlerinde `{` olabilir).
    guvenli = re.sub(r'"(?:[^"\\\n]|\\.)*"', '""', kod)
    if len(guvenli) != len(kod):
        # Uzunluk korunmazsa indeksler kayar — sessiz yanlış yerine dur.
        guvenli = kod
    derinlik = 0
    for i in range(acik, len(guvenli)):
        if guvenli[i] == "{":
            derinlik += 1
        elif guvenli[i] == "}":
            derinlik -= 1
            if derinlik == 0:
                return kod[acik : i + 1]
    return None


def dal_govdesi(govde: str, etiket: str) -> str | None:
    """`switch` içinde `etiket`ten sonraki dalı, bir sonraki dala kadar verir."""
    basla = govde.find(etiket)
    if basla < 0:
        return None
    kalan = govde[basla + len(etiket) :]
    sonraki = [
        m.start()
        for m in re.finditer(r"\n\s*(?:case\s|@unknown\s+default\s*:)", kalan)
    ]
    return kalan[: sonraki[0]] if sonraki else kalan


def main() -> int:
    ihlal: list[str] = []

    if not IAP.is_file():
        print(f"🔴 VAKUM: kaynak bulunamadı → {IAP}")
        return 1

    kod = kodu_ayikla(IAP.read_text(encoding="utf-8"))

    govde = govde_bul(kod, "func purchase(_ product: Product)")
    if govde is None:
        print("🔴 VAKUM: `func purchase(_ product: Product)` gövdesi çıkarılamadı.")
        print("   Nöbet bakacağı yeri bulamadı — YEŞİL DÖNMEZ.")
        return 1

    if "switch result" not in govde:
        print("🔴 VAKUM: `switch result` bulunamadı; dal denetimi dayanaksız.")
        return 1

    iptal = dal_govdesi(govde, "case .userCancelled:")
    bilinmeyen = dal_govdesi(govde, "@unknown default:")
    pending = dal_govdesi(govde, "case .pending:")

    for ad, dal in (
        ("case .userCancelled:", iptal),
        ("@unknown default:", bilinmeyen),
        ("case .pending:", pending),
    ):
        if dal is None:
            print(f"🔴 VAKUM: `{ad}` dalı bulunamadı — sözleşme okunamıyor.")
            return 1

    # ── 1. İptal ölçülüyor mu ────────────────────────────────────────────────
    if "trackPurchase(" not in iptal:
        ihlal.append(
            "1. `.userCancelled` dalı hiçbir `trackPurchase` çağrısı taşımıyor — "
            "iptal yine sessiz."
        )
    elif f'"{IPTAL_OLAYI}"' not in iptal:
        ihlal.append(
            f'1. `.userCancelled` dalında `"{IPTAL_OLAYI}"` olay adı yok '
            "(ölçüm var ama adı sözleşmeye uymuyor)."
        )

    # ── 2. Bilinmeyen sonuç ölçülüyor mu ─────────────────────────────────────
    if "trackPurchase(" not in bilinmeyen:
        ihlal.append(
            "2. `@unknown default` dalı hiçbir `trackPurchase` çağrısı taşımıyor — "
            "SDK sözleşmesi altımızdan değişse sessiz kalırdık."
        )
    elif f'"{BILINMEYEN_OLAYI}"' not in bilinmeyen:
        ihlal.append(
            f'2. `@unknown default` dalında `"{BILINMEYEN_OLAYI}"` olay adı yok.'
        )

    # ── 3. İki ad AYRI mı (1+2 bunu garanti ETMEZ) ───────────────────────────
    if f'"{IPTAL_OLAYI}"' in bilinmeyen:
        ihlal.append(
            f'3. `@unknown default` dalı `"{IPTAL_OLAYI}"` yazıyor — bilinmeyen '
            "StoreKit sonucu İPTAL sayısına karışır; ayrım kayboldu."
        )
    if f'"{BILINMEYEN_OLAYI}"' in iptal:
        ihlal.append(
            f'3. `.userCancelled` dalı `"{BILINMEYEN_OLAYI}"` yazıyor — adlar takas '
            "edilmiş; iptal, bilinmeyen kovasına akıyor."
        )

    # ── 4. Dönüş sözleşmesi korunuyor mu ─────────────────────────────────────
    for ad, dal in (("case .userCancelled:", iptal), ("@unknown default:", bilinmeyen)):
        if not re.search(r"\breturn\s+nil\b", dal):
            ihlal.append(
                f"4. `{ad}` dalı artık `return nil` DEĞİL — `nil == iptal` "
                "sözleşmesine dayanan 7 çağrı yeri kırılır."
            )
        if re.search(r"\bthrow\b", dal):
            ihlal.append(
                f"4. `{ad}` dalı `throw` ediyor — `.pending`in davranışı bu iki "
                "dal için ÖRNEK ALINMAZ (çağrı yerleri `nil` bekliyor)."
            )

    # ── 5. `.pending` hâlâ fırlatıyor mu (KALKAN §6-4 geri sökülmesin) ───────
    if not re.search(r"\bthrow\s+StoreError\.purchasePending\b", pending):
        ihlal.append(
            "5. `case .pending:` artık `throw StoreError.purchasePending` etmiyor — "
            "Ask-to-Buy/SCA bekleyen işlem yeniden sessizce yutulur (KALKAN §6-4)."
        )

    if ihlal:
        print("🔴 İPTAL ÖLÇÜM NÖBETİ — SÖZLEŞME İHLALİ")
        print(f"   dosya: {IAP}")
        for satir in ihlal:
            print(f"   · {satir}")
        return 1

    print("🟢 İPTAL ÖLÇÜM NÖBETİ — 5/5 sözleşme ayakta")
    print(f'   · `.userCancelled` → "{IPTAL_OLAYI}" (return nil korunuyor)')
    print(f'   · `@unknown default` → "{BILINMEYEN_OLAYI}" (ayrı ad)')
    print("   · `.pending` → throw StoreError.purchasePending (KALKAN §6-4)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

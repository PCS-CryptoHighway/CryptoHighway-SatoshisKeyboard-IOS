#!/usr/bin/env python3
"""
KAZANIM FİİLİ ÜCRETLİ YÜZEYE YAZILMAZ (3.14, 2026-09-07)

═══ NİYE VAR ════════════════════════════════════════════════════════════════
Oyunun merkezî doktrini KAZANILAN ile SATIN ALINANI ayırmaktır
([[user_zorluk_gece_bekcisi]]: zorluk satılamaz · kazanım bir MÜLKİYET
KANITIDIR). Dil bu ayrımı taşır: oyun "claim" fiilini tutarlı biçimde
KAZANILMIŞ şeyler için kullanıyor —
  · `quest.claim.*`      görev ödülü
  · `pass.claim.*`       oynayarak ulaşılan kademe ödülü
  · `highway.milestone.ready` = "READY TO CLAIM"
  · `identity.claim.freeNote` = *"Your first name is EARNED — it costs nothing"*

⚠ ÖLÇÜLDÜ (2026-09-07): `founder.claimCta` = **"CLAIM GENESIS — %@"** ve
`%@` FİYATTI (`founderVM.displayPrice`). Yani bir SATIN ALMA butonu "claim"
diyordu. Üstelik İKİ DİL AYNI BUTONDA FARKLI ŞEY SÖYLÜYORDU: TR zaten
dürüsttü ("GENESIS'İ AL"), yalnız EN blurluyordu. Düzeltildi → "GET GENESIS".

⚠ NE YASAK DEĞİL — VE BU AYRIM ÖNEMLİ:
  · Ücretli bir rayda KAZANILAN ödülü toplamak "claim"dir (`pass.claim.*`):
    oyuncu o kademeye OYNAYARAK ulaştı. Yasak olan SATIN ALMANIN KENDİSİNE
    "claim" demektir.
  · Bu yüzden kural anahtarın FİYAT taşıyıp taşımadığına değil, anahtarın
    SATIN ALMA EYLEMİNİ adlandırıp adlandırmadığına bakar: `*.cta` /
    `*.buy` / `*.purchase` gibi EYLEM anahtarları.

⚠ DÜRÜST SINIR: bu bir SÖZLÜKTÜR, anlam çözücü değil. Başka bir kazanım
fiili ("earn", "unlock" satın almaya verilirse) listeye EKLENİR.

MUTASYON KANITI:
  MK1 "CLAIM GENESIS" geri konur              → 🔴
  MK2 başka bir ücretli CTA'ya "claim" sızar  → 🔴
  MK3 TR'ye "hak et" sızar                    → 🔴
  MK4 dedektör körleştirilir                  → 🔴 (vakum)
  MK5 kapsam boşaltılır                       → 🔴 (vakum)
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
DIZELER = [
    KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
]

# SATIN ALMA EYLEMİNİ adlandıran anahtarlar — para ödenerek yapılan iş.
EYLEM_ANAHTARI = re.compile(
    r"^\"(purchase|store|shop|vip|offer|founder|genesis|iap|topup|paywall|subs)\."
    r"[^\"]*(cta|buy|purchase|checkout|button|action)[^\"]*\"",
    re.IGNORECASE,
)

# Kazanım fiilleri — bunlar KAZANILMIŞ şeyin dilidir.
KAZANIM_FIILI = [
    (r"\bclaim(ed|ing)?\b", "kazanım fiili 'claim' (EN)"),
    (r"\bhak et\w*", "kazanım fiili 'hak et' (TR)"),
    (r"\btalep et\w*", "kazanım fiili 'talep et' (TR)"),
    (r"\bearn(ed|ing)?\b", "kazanım fiili 'earn' (EN)"),
    (r"\bkazan(dın|ıldı|)\b", "kazanım fiili 'kazan' (TR)"),
]

KANIT_ORNEGI = '"founder.claimCta" = "CLAIM GENESIS — %@";'


def satirlar(yol: Path):
    for i, l in enumerate(yol.read_text(encoding="utf-8").split("\n"), 1):
        s = l.strip()
        if not s or s.startswith("//") or s.startswith("/*") or s.startswith("*"):
            continue
        if "=" not in s:
            continue
        yield i, s


def ihlal(satir: str):
    if not EYLEM_ANAHTARI.match(satir):
        return None
    # Yalnız DEĞER tarafına bakılır: anahtar adı ("claimCta") bir vaat DEĞİL,
    # oyuncunun OKUDUĞU cümle vaattir.
    deger = satir.split("=", 1)[1]
    for desen, aciklama in KAZANIM_FIILI:
        if re.search(desen, deger, re.IGNORECASE):
            return aciklama
    return None


def main() -> int:
    # VAKUM 1 — dedektör bilinen-kötü örneği yakalıyor mu?
    if ihlal(KANIT_ORNEGI) is None:
        print("🔴 VAKUM: dedektör bilinen-kötü örneği YAKALAYAMADI — tarama kör")
        return 1

    bulgular = []
    eylem_sayisi = 0
    for yol in DIZELER:
        if not yol.exists():
            print(f"🔴 DİZE DOSYASI YOK: {yol.name}")
            return 1
        for no, s in satirlar(yol):
            if EYLEM_ANAHTARI.match(s):
                eylem_sayisi += 1
            a = ihlal(s)
            if a:
                bulgular.append(f"{yol.parent.name}:{no} — {a}\n      {s[:100]}")

    # VAKUM 2 — hiç eylem anahtarı bulunamadıysa desen bozulmuştur;
    # "ihlal yok" o hâlde bir CEVAP DEĞİL bir ARIZADIR.
    if eylem_sayisi < 4:
        print(f"🔴 VAKUM: yalnız {eylem_sayisi} satın-alma eylem anahtarı bulundu — desen bozulmuş olabilir")
        return 1

    if bulgular:
        print("🔴 KAZANIM FİİLİ ÜCRETLİ YÜZEYDE — %d BULGU" % len(bulgular))
        for b in bulgular:
            print(f"   · {b}")
        print("\n   Doktrin: KAZANILAN ile SATIN ALINAN ayrıdır; aynı fiil ikisini birbirine karıştırır.")
        print("   Ücretli rayda KAZANILAN ödülü toplamak serbesttir; SATIN ALMAYA 'claim' demek değil.")
        return 1

    print(f"✅ ücretli eylem yüzeyi temiz — {eylem_sayisi} eylem anahtarı, {len(KAZANIM_FIILI)} fiil")
    return 0


if __name__ == "__main__":
    sys.exit(main())

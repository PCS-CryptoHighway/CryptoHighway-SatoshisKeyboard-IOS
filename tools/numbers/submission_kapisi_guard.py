#!/usr/bin/env python3
"""
SUBMISSION KAPISI — anayasanın kapısız İKİ compliance kuralı (2026-08-23)

═══ NEDEN YALNIZ İKİ KURAL ═════════════════════════════════════════════════
`anayasa.json`da **212 compliance kuralı** "denetlenebilir + `mevcutKapi: YOK`"
işaretli. On tanesi koda karşı ölçüldü ve **onu da KARŞILANMIŞ** çıktı; sonra
mevcut 79 nöbetin kapsamı ölçüldü ve sekizinin kapısı ZATEN VARDI:

    Sign in with Apple eşitliği (4.8) → auth_saglayici_esitlik_guard
    first-launch disclaimer          → policy_notice_guard · sim_cercevesi_guard …
    TradingDisclaimerFooter          → simulated_kapsam_guard · sim_cercevesi_guard
    hesap silme (5.1.1(v))           → hesap_silme_kapanis_guard
    P1X parayla alınamaz             → tier-grant.config.ts'in ÜÇ katmanı
                                        (tip + çalışma zamanı + test)

⇒ Bu dosya yalnız kapsam DIŞINDA kalan ikisini alır. İkiz nöbet yazmak,
sessizce ayrışacak iki gerçek üretir ([[feedback-ikiz-ekran]]).

═══ ÇİVİLENEN İKİ KURAL ════════════════════════════════════════════════════
GEREK-0015 🔴 `PrivacyInfo.xcprivacy` tam doldurulmuş olmalı.
   İhlali: *"App Store Connect yüklemede privacy manifest uyarısı verir;
   BUILD REDDEDİLİR."* — yani bu, koda değil SEVKİYATA çarpan bir kusur ve
   hiçbir ekranda görünmez.

GEREK-0012 🔴 Forge odds satın almadan ÖNCE gösterilmeli.
   İhlali: *"Loot-box olasılığı gizli kalır; Guideline 3.1.1 (odds disclosure)
   ihlali → RET."* Bu depoda forge bir loot-box değil ama Apple'ın odds
   açıklama kuralı olasılık taşıyan HER satın almayı kapsar.

⚠ KAPSAM: ikisi de KAYNAK/DOSYA düzeyinde ölçülür. Manifestin İÇERİĞİNİN
Apple'ın beklediği kategorilerle eşleştiğini yalnız ASC yüklemesi söyler —
bu nöbet "dosya var ve DOLU" der, "Apple kabul eder" DEMEZ. Aşırı iddia,
kapıyı yalancı yapar.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import plistlib
import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"

# Apple'ın manifest anahtarları (adları sabit — Apple tanımlar).
ZORUNLU_ANAHTARLAR = [
    "NSPrivacyCollectedDataTypes",
    "NSPrivacyAccessedAPITypes",
    "NSPrivacyTracking",
]


def kodu_ayikla(src: str) -> str:
    """Yorumları düşür — kusuru ANLATAN yorum onu ÇÖZMÜŞ sayılmasın."""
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


def blok(kod: str, bas: int) -> str:
    """`bas` indisindeki `{`den süslü parantez dengesiyle blok okur."""
    d = 0
    for i in range(bas, len(kod)):
        if kod[i] == "{":
            d += 1
        elif kod[i] == "}":
            d -= 1
            if d == 0:
                return kod[bas : i + 1]
    return ""


def main() -> int:
    ihlaller: list[str] = []

    # 🔴 VAKUM 1: dedektör körlüğü — ayıklayıcı gövdeyi yutuyorsa nöbet sağır.
    if "costAndChance" in kodu_ayikla("// costAndChanceSection(preview:)"):
        print("🔴 DEDEKTÖR KÖR: yorum içindeki çağrı kod sayılıyor.")
        return 1

    # ── GEREK-0015 · PrivacyInfo.xcprivacy
    manifestler = [p for p in IOS_KOK.rglob("PrivacyInfo.xcprivacy")
                   if "/build/" not in str(p) and "SourcePackages" not in str(p)]
    if not manifestler:
        ihlaller.append(
            "`PrivacyInfo.xcprivacy` DİSKTE YOK — ASC yüklemesi privacy "
            "manifest uyarısı verir ve build reddedilir (GEREK-0015)."
        )
    else:
        for m in manifestler:
            try:
                with open(m, "rb") as f:
                    veri = plistlib.load(f)
            except Exception as e:
                ihlaller.append(
                    f"{m.relative_to(IOS_KOK)} OKUNAMADI ({type(e).__name__}) — "
                    "bozuk manifest, dolu manifestten kötüdür: yükleme anında patlar."
                )
                continue
            for anahtar in ZORUNLU_ANAHTARLAR:
                if anahtar not in veri:
                    ihlaller.append(
                        f"{m.relative_to(IOS_KOK)}: `{anahtar}` YOK — manifest "
                        "eksik doldurulmuş (GEREK-0015)."
                    )
            # 🔴 "Dolu" ile "var" farkı: boş bir dizi de anahtarı sağlar ama
            # hiçbir şey beyan etmez. Bu depo veri TOPLUYOR (e-posta, cihaz
            # token'ı, analytics) — boş `CollectedDataTypes` bir yokluk
            # BEYANIDIR ve yanlıştır.
            ct = veri.get("NSPrivacyCollectedDataTypes")
            if isinstance(ct, list) and len(ct) == 0:
                ihlaller.append(
                    f"{m.relative_to(IOS_KOK)}: `NSPrivacyCollectedDataTypes` BOŞ — "
                    "oysa uygulama e-posta, cihaz token'ı ve analytics topluyor; "
                    "boş liste bir YOKLUK BEYANIDIR ve yanlıştır."
                )
            api = veri.get("NSPrivacyAccessedAPITypes")
            if isinstance(api, list) and len(api) == 0:
                ihlaller.append(
                    f"{m.relative_to(IOS_KOK)}: `NSPrivacyAccessedAPITypes` BOŞ — "
                    "`UserDefaults` bu depoda yoğun kullanılıyor ve Apple onu "
                    "gerekçe bildirimi ZORUNLU API listesine koyar."
                )

            # ── GEREK-0057 · DEVICEID BEYANI (2026-08-25 eklendi)
            #
            # GEREK-0015 manifestin DOLU olduğunu sorar; GEREK-0057 daha dar
            # ve daha sert bir şey ister: *"toplanan HER veri türü beyan
            # edilmeli; DeviceID **Linked=true** olmalı."*
            # Ölçüldü: kapı denetimi 0057'yi KRİTİK-KAPISIZ işaretlemişti ve
            # haklıydı — bu dosya `DeviceID` kelimesini hiç aramıyordu.
            #
            # 🔴 NEDEN `Linked` ÖNEMLİ: bu uygulama cihaz kimliğini kullanıcı
            # hesabına BAĞLIYOR (push token → `NotificationsDevice`, install_id
            # → analytics). `Linked=false` beyan etmek, Apple'a "kimliğe
            # bağlamıyoruz" demektir — dolu ama YANLIŞ bir manifest, boş
            # manifestten daha kötüdür: ilki reddedilir, ikincisi GÜVEN verir.
            if isinstance(ct, list) and ct:
                dev = [
                    t for t in ct
                    if isinstance(t, dict)
                    and t.get("NSPrivacyCollectedDataType", "").endswith("DeviceID")
                ]
                if not dev:
                    ihlaller.append(
                        f"{m.relative_to(IOS_KOK)}: `DeviceID` BEYAN EDİLMEMİŞ "
                        "(GEREK-0057) — push token'ı ve install_id toplanıyor."
                    )
                else:
                    for t in dev:
                        if t.get("NSPrivacyCollectedDataTypeLinked") is not True:
                            ihlaller.append(
                                f"{m.relative_to(IOS_KOK)}: `DeviceID` "
                                "`Linked` **true DEĞİL** (GEREK-0057) — cihaz "
                                "kimliği hesaba bağlanıyor; aksini beyan etmek "
                                "dolu ama YANLIŞ bir manifesttir."
                            )

    # ── GEREK-0012 · Forge odds satın almadan ÖNCE
    forge = list((KAYNAK).rglob("QuantumForgeView.swift"))
    forge = [p for p in forge if "/build/" not in str(p)]
    if not forge:
        print("🔴 ÖLÇÜLEMEDİ: `QuantumForgeView.swift` bulunamadı — yol değişmiş.")
        return 1
    kod = kodu_ayikla(forge[0].read_text(encoding="utf-8"))

    # 🔴 VAKUM 2: dosya bulundu ama desen hiç yoksa tarama yola çıkmamıştır.
    if "forge" not in kod.lower():
        print("🔴 VAKUM: QuantumForgeView içinde `forge` geçmiyor — dosya değişmiş.")
        return 1

    # Olasılık/maliyet önizlemesi ÇİZİLİYOR mu?
    #
    # 🔴 KAPI İLK YAZIMDA KAÇIRDI (mutasyonla yakalandı, 2026-08-23): desen
    # `\bcostAndChanceSection\s*\(` idi ve `func costAndChanceSection(...)`
    # TANIMINI buluyordu. Çağrı silinip tanım bırakıldığında nöbet YEŞİL
    # kaldı — oysa çağrılmayan bir bölüm ekranda ÇİZİLMEZ, yani odds
    # gösterilmez. **Bir şeyin TANIMLI olması, GÖSTERİLDİĞİNİ kanıtlamaz**
    # ([[feedback-var-olmak-anlamli-degil]]).
    # Artık `func` ile başlayan bildirim HARİÇ tutuluyor: aranan şey bir
    # ÇAĞRI YERİdir.
    cagrilar = [
        m for m in re.finditer(r"\bcostAndChanceSection\s*\(", kod)
        if not re.search(r"\b(func|var|let)\s+$", kod[max(0, m.start() - 24): m.start()])
    ]
    onizleme = cagrilar[0] if cagrilar else None
    if not onizleme:
        ihlaller.append(
            "Forge ekranında maliyet+olasılık önizlemesi (`costAndChanceSection`) "
            "ÇAĞRILMIYOR — bölüm tanımlı olsa bile çizilmiyorsa odds satın "
            "almadan önce gösterilmez (GEREK-0012 / Apple 3.1.1)."
        )
    else:
        # SIRA ÖNEMLİ: önizleme, dövme fiilinden ÖNCE çizilmeli. Sonra
        # gelirse oyuncu olasılığı ödedikten SONRA görür — kuralın tam tersi.
        fiil = re.search(r"\b(startForge|forgeItem|performForge|refine)\s*\(", kod)
        if fiil and fiil.start() < onizleme.start():
            ihlaller.append(
                "Forge fiili (`%s`) olasılık önizlemesinden ÖNCE geliyor — "
                "oyuncu odds'u ödedikten SONRA görür." % fiil.group(1)
            )

    if ihlaller:
        print(f"🔴 SUBMISSION KAPISI: {len(ihlaller)} ihlal\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ SUBMISSION KAPISI TEMİZ")
    print(f"   · PrivacyInfo.xcprivacy: {len(manifestler)} manifest, "
          f"{len(ZORUNLU_ANAHTARLAR)}/{len(ZORUNLU_ANAHTARLAR)} anahtar dolu")
    print("   · Forge odds satın almadan ÖNCE (`costAndChanceSection`)")
    print("   ⚠ KAPSAM: dosya/kaynak düzeyi. Manifestin Apple'ın beklediği")
    print("     kategorilerle eşleştiğini yalnız ASC yüklemesi söyler.")
    return 0


if __name__ == "__main__":
    sys.exit(main())

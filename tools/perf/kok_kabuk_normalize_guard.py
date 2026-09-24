#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""KÖK KABUKTA PENCERE OKUMASI YAYILMAZ (indeks:7.23 · anatomi parmak testi).

Kaynak kalem (`00-INDEKS.md#7.23`, durum "AÇIK — alet"):

    "kural adayı: KÖK-seviyesi kabuk gövdesinde `normalize*` çağrısı YASAK
     (gövde içinde UIKit pencere okuması SwiftUI güncellemesini düşürüyor)
     — nöbet (`tools/`) + `Normalize` için güvenli alternatif"

═══ MEKANİZMA ═══════════════════════════════════════════════════════════════
`Normalize` ölçeği UIKit'ten okur: sahne → pencere → `bounds` + `safeAreaInsets`.
Bu okuma bir SwiftUI GÖVDESİNİN İÇİNDE yapıldığında, SwiftUI o bağımlılığı
GÖREMEZ: pencere ölçüsü değiştiğinde (dönme · split-view · dış ekran) gövdeyi
yeniden değerlendirmesi gerektiğini bilmez. Sonuç sessizdir — çizim eski
ölçekle kalır ya da güncelleme düşer. Anatomi hattının parmak testi bunu
oradaki kök kabukta yakaladı.

⚠ MALİYET YARISI BU DEPODA ZATEN KAPALI, KARIŞTIRILMASIN: `Utils/Normalize.swift`
anahtarlı önbellek (2026-08-12) + KARE BAŞINA sahne taraması (2026-08-13)
taşıyor; yani 7.461 çağrı yeri pahalı DEĞİL. Bu nöbetin ölçtüğü şey HIZ değil
DOĞRULUK: okumanın kök gövdede YAPILMASI.

═══ ÖLÇÜM (2026-09-09) ══════════════════════════════════════════════════════
Kök kabuk `View/MainTabView.swift` · `struct MainTabView` gövdesi: **8** çağrı.
Sınıflandırıldı (ham sayı tek başına yanıltır):
  · 1'i `tabBarStaticHeight` hesaplanan özelliği (satır ~190) — gövde dışında
    tanımlı ama gövdeden okunur, aynı sınıf.
  · 7'si `showBarbellFeedback` KOŞULLU overlay'i (satır ~855-870) — toast
    görünmedikçe değerlendirilmez, yani bugünkü risk DAR.
`Coordinators/AppCoordinator.swift`: 0.

═══ NİYE MANDAL, NİYE SIFIR DEĞİL ═══════════════════════════════════════════
Bugünkü 8 çağrıyı sökmek kök kabuğu yeniden yazmak demek ve kalemin istediği
"güvenli alternatif" (ölçüyü ortamdan/`GeometryReader`dan enjekte etmek) ayrı
bir iştir. Nöbetin bugünkü işi YAYILMAYI DURDURMAK: sayı yalnız DÜŞER.
Sıfıra inmesi, güvenli alternatif indiği gün olur.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
TABAN_DOSYA = Path(__file__).resolve().parent / "kok_kabuk_normalize_taban.txt"

# KÖK KABUKLAR — uygulamanın her karesinde canlı olan gövdeler.
KABUKLAR = {
    "MainTabView": KOK / "CryptoHighway/View/MainTabView.swift",
    "AppCoordinator": KOK / "CryptoHighway/Coordinators/AppCoordinator.swift",
    # M1-C: uyanış kökü — `MainTabView`den ÖNCE kurulur, gövdesinde 0 çağrı.
    "SKUyanisRoot": KOK / "CryptoHighway/SK/Uyanis/SKUyanisRoot.swift",
}
CAGRI = re.compile(r"\bnormalize(?:Width|Height)?\s*\(")


def kodu_ayikla(metin: str) -> str:
    """Yorum ve dizeler BOŞLUKLA değiştirilir — satır sayısı korunur.

    Bu dosyanın kendi başlığı `normalize*` sözcüğünü taşıyor; yorumu koda
    saymak kuralı anlatan cümleyi ihlal sanmaktır
    ([[feedback_yorum_kodu_taklit_eder]]).
    """
    metin = re.sub(r"/\*.*?\*/", lambda m: " " * len(m.group(0)), metin, flags=re.S)
    metin = re.sub(r"//[^\n]*", lambda m: " " * len(m.group(0)), metin)
    metin = re.sub(r'"(?:[^"\\\n]|\\.)*"', lambda m: " " * len(m.group(0)), metin)
    return metin


def govde_araligi(kod: str, tip: str):
    """`struct <tip>: View {` … eşleşen kapanış süslüsü."""
    m = re.search(r"^\s*(?:public\s+)?(?:final\s+)?(?:struct|class)\s+"
                  + re.escape(tip) + r"\b[^\n{]*\{", kod, re.M)
    if not m:
        return None
    derinlik, i = 0, m.end() - 1
    while i < len(kod):
        if kod[i] == "{":
            derinlik += 1
        elif kod[i] == "}":
            derinlik -= 1
            if derinlik == 0:
                return m.start(), i
        i += 1
    return None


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
    if not KABUKLAR:
        print("🔴 VAKUM: kök kabuk listesi boş — bu nöbet ÖLÇMÜYOR.")
        return 2

    toplam, ayrinti = 0, []
    for tip, yol in KABUKLAR.items():
        if not yol.exists():
            print("🔴 VAKUM: kök kabuk yok — %s (%s). Dosya taşındıysa nöbet "
                  "de güncellenir; ölçemeyen bir kapı 'temiz' DEMEZ."
                  % (tip, yol.name))
            return 2
        kod = kodu_ayikla(yol.read_text(encoding="utf-8"))
        aralik = govde_araligi(kod, tip)
        if aralik is None:
            print("🔴 VAKUM: `%s` gövdesi ayrıştırılamadı (%s) — kural "
                  "ölçülemez." % (tip, yol.name))
            return 2
        bas, son = aralik
        for m in CAGRI.finditer(kod, bas, son):
            satir = kod[:m.start()].count("\n") + 1
            ayrinti.append((tip, satir))
            toplam += 1

    taban = taban_oku()
    if taban is None:
        print("🔴 TABAN YOK — `%s` kurulmadan bu kapı bir MANDAL değildir."
              % TABAN_DOSYA.name)
        return 1

    if toplam > taban:
        print("🔴 KÖK KABUKTA PENCERE OKUMASI YAYILDI — %d > taban %d"
              % (toplam, taban))
        for tip, satir in ayrinti:
            print("  ✕ %s:%d" % (tip, satir))
        print("   `Normalize` ölçeği UIKit'ten okur (sahne → pencere → bounds).")
        print("   Bu okuma bir SwiftUI GÖVDESİNDE yapılırsa SwiftUI bağımlılığı")
        print("   GÖREMEZ: pencere ölçüsü değişince gövdeyi yeniden")
        print("   değerlendirmesi gerektiğini bilmez ve güncelleme SESSİZCE düşer.")
        return 1

    if toplam < taban:
        print("⚠ TABAN DÜŞÜRÜLEBİLİR: %d < taban %d — `%s` güncellenmeli "
              "(mandal yalnız düşer)." % (toplam, taban, TABAN_DOSYA.name))
        return 1

    print("✅ KÖK KABUK MANDALI TUTUYOR — %d = taban %d (%s · yorum ve dizeler "
          "SOYULDU)" % (toplam, taban, " · ".join(KABUKLAR)))
    return 0


sys.exit(main())

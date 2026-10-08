#!/usr/bin/env python3
"""
POLİTİKA BİLDİRİMİ NÖBETİ — iOS yarısı (2026-08-21, envanter [94])

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Gizlilik Politikası §11 ve Kullanım Şartları §14 şunu taahhüt ediyor:
*"When we make material changes … we will notify you within the App."*
Ölçüldü: `policyVersion` / `POLICY_VERSION` İKİ REPODA DA **0 isabet**
veriyordu — istemci "değişti mi" sorusunu soramıyordu, yani taahhüt
KARŞILIKSIZDI. Sunucu yalnız statik bir `LAST_UPDATED` etiketi basıyordu
ve o etiket bile ELLE güncelleniyordu (2026-08-21'de unutuldu: metin
değişti, tarih 08-19'da kaldı).

═══ NEDEN YENİ BİR YÜZEY YOK ════════════════════════════════════════════════
Gösterilecek şey zaten disclaimer metninin KENDİSİ ve politikanın kendi
cümlesi *"continued use after an update means you accept the revised
policy"* diyor — doğru eylem YENİDEN ONAY, bir bilgi çubuğu değil. Mevcut
`showFirstLaunchModal` akışı yeniden kullanılır.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
1. 🔴 Model `policyVersion`ı OPSİYONEL taşır (`Int?`) — `?? 0` YASAK:
   sunucu göndermezse `nil`dir ve `nil` "bilinmiyor"dur. `0` saymak,
   sürüm 1 karşısında sahte bir "artış" üretip HERKESE yanlış bildirim
   gönderirdi.
2. 🔴 Damgası OLMAYAN oyuncuda (0) bildirim YOK — sessizce benimsenir.
   Geçmiş sürümler numaralanmamıştı; "değişti" demek YALAN olurdu.
3. 🔴 Yalnız `gelen > görülen` iken bildirilir.
4. Damga KABUL ANINDA atılır (`dismissFirstLaunch`), fetch anında değil —
   yoksa oyuncu metni görmeden "görmüş" sayılırdı.
5. Yerel fallback `policyVersion: nil` taşır (sunucudan gelmez).

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS_KOK = Path(__file__).resolve().parents[2]
VM = IOS_KOK / "CryptoHighway" / "ViewModel" / "DisclaimerViewModel.swift"
SERVIS = IOS_KOK / "CryptoHighway" / "Service" / "BackendService" / "DisclaimerService.swift"

SUNUCU_ADAYLARI = [
    *ortak_adaylar("kardes", "kok"),
]
LEGAL_REL = Path("src/features/app/legal.route.ts")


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


def govde(kaynak: str, imza: str) -> str:
    """
    ⚠ SABİT UZUNLUKLU PENCERE KULLANILMAZ — SINIRA KADAR OKUNUR.
    İlk yazımda `kaynak[i:i+1400]` vardı ve nöbet TABANDA KIRMIZI verdi:
    yorumlar sökülünce mesafeler kısalıyor, pencere bir sonraki fonksiyonun
    içine taşıyor ve oradaki kod yanlış yere atfediliyordu. (Aynı sınıf bu
    oturumda beş kez çıktı: gölgelenen kural, kayan pencere, maskelenen ikiz.)
    Sınır: bir sonraki `func ` ya da `private static let`.
    """
    i = kaynak.find(imza)
    if i < 0:
        return ""
    govde_bas = i + len(imza)
    sonraki = [
        k for k in (
            kaynak.find("\n    func ", govde_bas),
            kaynak.find("\n    private func ", govde_bas),
            kaynak.find("\n    private static let ", govde_bas),
            kaynak.find("\n    static let ", govde_bas),
        )
        if k > 0
    ]
    son = min(sonraki) if sonraki else len(kaynak)
    return kaynak[i:son]


def main() -> int:
    for y in (VM, SERVIS):
        if not y.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: {y.name} yok — 'bakamadım' ile 'temiz' aynı değildir.")
            return 1

    vm = kodu_ayikla(VM.read_text(encoding="utf-8"))
    servis = kodu_ayikla(SERVIS.read_text(encoding="utf-8"))

    # 🔴 VAKUM
    if len(vm) < 2000 or "showFirstLaunchModal" not in vm:
        print("🔴 VAKUM: DisclaimerViewModel okunamadı ya da ayrıştırılamadı.")
        return 1
    if kodu_ayikla("// let policyVersion: Int?").strip():
        print("🔴 DEDEKTÖR KÖR: yorum sökücü bozuk.")
        return 1

    ihlaller: list[str] = []

    # ── 1. Model alanı OPSİYONEL
    if not re.search(r"let policyVersion:\s*Int\?", servis):
        ihlaller.append(
            "`DisclaimerData.policyVersion: Int?` yok ya da opsiyonelliği kayboldu — "
            "`Int` yapmak eski sunucu yanıtında DECODE'U ÇÖKERTİR."
        )
    if re.search(r"policyVersion\s*\?\?\s*0", vm + servis):
        ihlaller.append(
            "🔴 `policyVersion ?? 0` — bilinmeyeni 0 saymak sürüm 1 karşısında sahte "
            "bir 'artış' üretir ve HERKESE yanlış 'politika değişti' bildirimi gider."
        )

    # ── 2/3. Karar mantığı
    karar = govde(vm, "func politikaSurumunuDegerlendir")
    if not karar:
        ihlaller.append(
            "🔴 `politikaSurumunuDegerlendir` YOK — istemci 'değişti mi' sorusunu "
            "soramaz; §11/§14 taahhüdü karşılıksız kalır."
        )
    else:
        if not re.search(r"guard let gelen else \{ return \}", karar):
            ihlaller.append("Sunucu sürüm göndermediğinde (nil) sessiz çıkış yok.")
        if not re.search(r"if gorulen == 0 \{", karar):
            ihlaller.append(
                "🔴 Damgası olmayan oyuncu için SESSİZ BENİMSEME dalı yok — "
                "mekanizmadan önceki her kullanıcıya sahte bildirim gider."
            )
        if not re.search(r"guard gelen > gorulen else \{ return \}", karar):
            ihlaller.append(
                "🔴 Bildirim koşulu `gelen > gorulen` değil — eşit ya da küçük "
                "sürümde de bildirim tetiklenebilir."
            )
        if "showFirstLaunchModal = true" not in karar:
            ihlaller.append("Artış tespit edilince disclaimer yeniden gösterilmiyor.")

    # ── 4. Damga KABUL anında
    kapanis = govde(vm, "func dismissFirstLaunch")
    if not kapanis:
        ihlaller.append("`dismissFirstLaunch` bulunamadı.")
    elif not re.search(r"set\(s, forKey: Self\.gorulenSurumAnahtari\)", kapanis):
        ihlaller.append(
            "🔴 Sürüm damgası KABUL anında atılmıyor — fetch anında damgalanırsa "
            "oyuncu metni GÖRMEDEN 'görmüş' sayılır."
        )
    # Fetch anında damgalanmamalı:
    fetch = govde(vm, "func fetchDisclaimer")
    if fetch and re.search(r"set\([^)]*forKey: Self\.gorulenSurumAnahtari\)", fetch):
        ihlaller.append("🔴 Damga FETCH anında atılıyor — oyuncu metni görmeden onaylanmış sayılır.")

    # ── 5. Yerel fallback sürüm TAŞIMAZ
    for m in re.finditer(r"private static let fallback\w*\s*=\s*DisclaimerData\(", vm):
        # Sınır: bir sonraki `private static let` ya da `func` — sabit
        # uzunluk kullanılmaz (fallback blokları 4000 karakteri aşıyor).
        kalan = vm[m.start() + 40:]
        adaylar = [k for k in (kalan.find("\n    private static let "), kalan.find("\n    func ")) if k > 0]
        blok = vm[m.start():m.start() + 40 + (min(adaylar) if adaylar else len(kalan))]
        if not re.search(r"policyVersion:\s*nil", blok):
            ihlaller.append(
                "Yerel fallback `policyVersion: nil` taşımıyor — sunucudan gelmeyen "
                "bir değer sürüm kararı tetikleyemez."
            )
            break

    # ── 6. SUNUCU tarafı hâlâ gönderiyor mu (parite)
    sunucu = next((a for a in SUNUCU_ADAYLARI if (a / LEGAL_REL).exists()), None)
    if sunucu is None:
        ihlaller.append("ÖLÇÜLEMEDİ: sunucu deposu bulunamadı — sürüm paritesi denetlenemedi.")
    else:
        legal = (sunucu / LEGAL_REL).read_text(encoding="utf-8")
        if "export const POLICY_VERSION" not in legal:
            ihlaller.append("SUNUCU DEĞİŞMİŞ: `POLICY_VERSION` yok — istemci hep `nil` alır.")
        if "POLICY_CONTENT_HASH" not in legal:
            ihlaller.append(
                "SUNUCU DEĞİŞMİŞ: `POLICY_CONTENT_HASH` yok — metin sessizce "
                "değişebilir ve sürüm geride kalır."
            )

    if ihlaller:
        print(f"🔴 POLİTİKA BİLDİRİMİ İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ POLİTİKA BİLDİRİMİ TEMİZ")
    print("   · model sürümü opsiyonel taşıyor · `?? 0` yok")
    print("   · damgasız oyuncuda sessiz benimseme (sahte bildirim yok)")
    print("   · yalnız gerçek artışta yeniden onay · damga KABUL anında")
    print("   · yerel fallback sürüm taşımıyor · sunucu tarafı yerinde")
    return 0


if __name__ == "__main__":
    sys.exit(main())

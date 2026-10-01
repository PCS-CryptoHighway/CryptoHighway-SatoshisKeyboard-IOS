#!/usr/bin/env python3
"""
LAZER HASAT PARİTESİ — ekran, sunucunun beklediği süreyi söyler
(2026-08-21, envanter [157])

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`lfa.laser.harvestEmpty` şunu diyordu:
    "No yield yet — **it takes 1+ hour** since your last claim."
Sunucu (`v3-tycoon/tycoon.service.ts`) ise:
    if (offlineHours < 0.01) return { claimed: false … }
0,01 saat = **36 saniye**. Yani oyuncu bir dakika sonra toplayabilecekken
ekran ona "bir saat bekle" diyordu — kimsenin ölçmediği bir bekletme.

⚠ MEKANİZMA GERÇEK VE DOĞRU ANLATILIYORDU: `MAX_OFFLINE_HOURS = 12` ve
metin "12 hours" diyor — bu yarı DOĞRUYDU ve dokunulmadı. Envanterin
"pasif gelir dili ihlali" gerekçesi de tek başına yetmezdi: laser
GERÇEKTEN oyuncu yokken doluyor. Değişen şey ÇERÇEVE oldu — "bedava gelir"
değil, "SENİN kurduğun şeyin çalışması" (Aşama-5: bedeli satıyoruz,
zahmetsizliği değil).

⚖ "Yield" kelimesi `yieldTitle`/`claim`/`claimSentence`te KALDI ve bu bir
kapsam kararıdır, yarım iş değil: oradaki kullanım bir ÇIKTININ ADI'dır ve
zahmetsizlik İMA ETMEZ. Yasak olan vaat diliydi ("keeps burning while
you're away", "yield accrued") ve o kaldırıldı.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS_KOK = Path(__file__).resolve().parents[2]
EN = IOS_KOK / "CryptoHighway" / "Localization" / "en.lproj" / "Localizable.strings"
TR = IOS_KOK / "CryptoHighway" / "Localization" / "tr.lproj" / "Localizable.strings"

SUNUCU_ADAYLARI = [
    *ortak_adaylar("kardes", "kok"),
]
SERVIS_REL = Path("src/features/v3-tycoon/tycoon.service.ts")


def dize(dosya: Path, anahtar: str) -> str | None:
    d = re.compile(r'^"' + re.escape(anahtar) + r'" = "((?:[^"\\]|\\.)*)";$', re.M)
    m = d.search(dosya.read_text(encoding="utf-8"))
    return m.group(1) if m else None


def main() -> int:
    for y in (EN, TR):
        if not y.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: {y.name} yok — 'bakamadım' ile 'temiz' aynı değildir.")
            return 1
    sunucu = next((a for a in SUNUCU_ADAYLARI if (a / SERVIS_REL).exists()), None)
    if sunucu is None:
        print("🔴 ÖLÇÜLEMEDİ: `tycoon.service.ts` bulunamadı — parite denetlenemez.")
        return 1

    srv = (sunucu / SERVIS_REL).read_text(encoding="utf-8")
    ihlaller: list[str] = []

    # ── 🔴 VAKUM: sunucu sabitleri gerçekten okundu mu?
    m_saat = re.search(r"MAX_OFFLINE_HOURS\s*=\s*(\d+)", srv)
    m_esik = re.search(r"offlineHours\s*<\s*([\d.]+)", srv)
    if not m_saat or not m_esik:
        print("🔴 VAKUM: sunucuda `MAX_OFFLINE_HOURS` / eşik bulunamadı — denetim anlamsız.")
        return 1
    tavan_saat = int(m_saat.group(1))
    esik_saat = float(m_esik.group(1))
    esik_dakika = esik_saat * 60

    en_bos = dize(EN, "lfa.laser.harvestEmpty")
    en_blurb = dize(EN, "lfa.laser.blurb")
    tr_bos = dize(TR, "lfa.laser.harvestEmpty")
    if en_bos is None or en_blurb is None or tr_bos is None:
        print("🔴 VAKUM: laser anahtarları bulunamadı.")
        return 1

    # ── 1. EŞİK PARİTESİ: ekran, kodun beklediğinden fazlasını isteyemez
    if re.search(r"\b1\+?\s*hour", en_bos, re.I):
        ihlaller.append(
            f"`lfa.laser.harvestEmpty` '1+ hour' diyor — sunucu eşiği {esik_saat} saat "
            f"(~{esik_dakika:.0f} dakika). Ekran oyuncuyu boşuna bekletiyor."
        )
    # ⚠ EN ve TR AYRI AYRI denetlenir. İlk yazımda ikisi birleştirilip
    # aranıyordu (`en_bos + tr_bos`) ve mutasyon turu bunun ikizi
    # MASKELEDİĞİNİ gösterdi: EN'den "minute" düşünce TR'deki "dakika"
    # kuralı geçiriyordu. Birleştirilmiş arama, iki dilden birinin sessizce
    # bozulmasına izin verir.
    if esik_dakika <= 5:
        if not re.search(r"minute", en_bos, re.I):
            ihlaller.append(
                f"EN: sunucu eşiği ~{esik_dakika:.0f} dakika ama metin dakika ölçeğinden "
                "söz etmiyor — oyuncu ne kadar bekleyeceğini bilmiyor."
            )
        if not re.search(r"dakika", tr_bos, re.I):
            ihlaller.append(f"TR: aynı eksik — dakika ölçeği yok (ikiz açık).")

    # ── 2. TAVAN PARİTESİ: 12 saat iddiası koddan gelmeli
    if str(tavan_saat) not in en_blurb:
        ihlaller.append(
            f"`lfa.laser.blurb` sunucunun tavanını ({tavan_saat} saat) söylemiyor — "
            "iddia ile motor ayrışır."
        )

    # ── 3. ZAHMETSİZLİK DİLİ (§4.5: 'zahmetsizlik ima eden her cümle ihlaldir')
    YASAK = [
        (r"keeps burning while you'?re away", "eski pasif-gelir vaadi geri geldi"),
        (r"yield accrued", "'yield accrued' — finansal pasif gelir dili"),
        (r"passive income", "'passive income' doğrudan zahmetsizlik vaadi"),
        (r"free\s+(gold|p1x|money)", "'bedava' vaadi"),
        (r"while you sleep|uyurken", "'sen uyurken' — klasik idle vaadi"),
    ]
    tum_metin = " ".join(
        (dize(EN, k) or "") + " " + (dize(TR, k) or "")
        for k in ("lfa.laser.blurb", "lfa.laser.harvestBody", "lfa.laser.status.none",
                  "lfa.laser.status.ready", "lfa.laser.harvestEmpty")
    )
    for desen, aciklama in YASAK:
        if re.search(desen, tum_metin, re.I):
            ihlaller.append(f"Laser metninde zahmetsizlik dili: {aciklama}")

    # Dedektör kör mü? Bilinen-kötü cümle YAKALANMALI.
    if not any(re.search(d, "The laser keeps burning while you're away.", re.I) for d, _ in YASAK):
        print("🔴 DEDEKTÖR KÖR: bilinen-kötü cümle yakalanmıyor.")
        return 1

    if ihlaller:
        print(f"🔴 LAZER HASAT PARİTE İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ LAZER HASAT PARİTESİ TAM")
    print(f"   · eşik: sunucu {esik_saat} sa (~{esik_dakika:.0f} dk) ↔ metin dakika ölçeğinde")
    print(f"   · tavan: sunucu {tavan_saat} sa ↔ metinde yazılı")
    print("   · zahmetsizlik dili yok — çerçeve 'senin kurduğun şey çalışıyor'")
    return 0


if __name__ == "__main__":
    sys.exit(main())

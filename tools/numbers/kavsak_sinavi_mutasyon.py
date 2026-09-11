#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""THE TOLL AHEAD — mutasyon sınavı (2026-09-11 · hat 21.6 · kavsak-sinavi).

Nöbet: `tools/numbers/kavsak_sinavi_icerik_guard.py`.
Her mutasyon KENDİ yasasını kırar; KONTROL örnekleri hiçbir yasayı kırmaz ve
YEŞİL kalır. Yeşil kalan bir mutasyon, o yasanın YOK olduğunun kanıtıdır.

⚠ YEDEK ÖNCE DİSKE. `finally` öldürülen süreçte KOŞMAZ — bu deponun kayıtlı
  dersi. Kaynak dosyaların birebir kopyası `karne/kavsak-sinavi/yedek/`
  altına YAZILIR, sonra mutasyon başlar; koşum ölürse ağaç oradan onarılır.

⚠ DERLENMEYEN MUTASYON KANIT DEĞİLDİR. M16 tam olarak bunu ölçer: çekirdeği
  derlenmez hâle getirir ve nöbetin bunu KIRMIZI saydığını gösterir. Bir
  mutasyon sadece derlenmediği için kırmızıysa o kırmızı bir kanıt değil bir
  kazadır; bu yüzden her mutasyonun KIRDIĞI YASA ADIYLA doğrulanır.

Elle koşum:  python3 tools/numbers/kavsak_sinavi_mutasyon.py
"""

import json
import re
import shutil
import subprocess
import sys
from datetime import date
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/kavsak_sinavi_icerik_guard.py"
PAKET = KOK / "ContentPacks/kavsak-sinavi"
ICERIK = PAKET / "kavsak-sinavi-icerik.json"
EN = PAKET / "TollAhead.en.strings.pending"
TR = PAKET / "TollAhead.tr.strings.pending"
CEKIRDEK = KOK / "CryptoHighway/Components/LFAGame/TollTrial/TollAheadCekirdegi.swift"

KARNE = KOK / "karne/kavsak-sinavi"
YEDEK = KARNE / "yedek"
RAPOR = KARNE / f"mutasyon-{date.today().isoformat()}.txt"
KALICI = PAKET / f"mutasyon-karnesi-{date.today().isoformat()}.txt"

HEDEFLER = [ICERIK, EN, TR, CEKIRDEK]

satirlar = []


def yaz(s: str = "") -> None:
    print(s)
    satirlar.append(s)


def nobet_kos():
    p = subprocess.run([sys.executable, str(NOBET), "--strict"], capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr)


def json_yukle():
    return json.loads(ICERIK.read_text(encoding="utf-8"))


def json_yaz(d) -> None:
    ICERIK.write_text(json.dumps(d, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def metin_degis(p: Path, eski: str, yeni: str) -> None:
    s = p.read_text(encoding="utf-8")
    if eski not in s:
        raise AssertionError(f"ankraj YOK: {p.name} ← {eski[:60]!r}")
    p.write_text(s.replace(eski, yeni, 1), encoding="utf-8")


# ═══ MUTASYONLAR — (ad, kırması beklenen yasa, uygulayıcı) ══════════════════

def m1():
    d = json_yukle()
    d["metinler"][1].pop("kanal", None)
    json_yaz(d)


def m2():
    d = json_yukle()
    d["_kanal_kumesi"].append("FIGHTARENA")
    json_yaz(d)


def m3():
    d = json_yukle()
    d["olculer"][0]["adEN"] = "TODAY'S RUN"
    json_yaz(d)


def m4():
    metin_degis(CEKIRDEK,
                "case .longestChainCount: return false",
                "case .longestChainCount: return true ")


def m5():
    d = json_yukle()
    d["metinler"][2]["enMetin"] = (
        "Runs count in LFA. The clean record only — a flagged run writes nothing."
    )
    json_yaz(d)
    metin_degis(EN, '"toll.ahead.subtitle" = "Your season climbs while you play. This is the one node it does not climb into on its own.";',
                '"toll.ahead.subtitle" = "Runs count in LFA. The clean record only — a flagged run writes nothing.";')


def m6():
    metin_degis(CEKIRDEK,
                "        if sahne.sahaUstu { return nil }",
                "        // sahne kapısı kaldırıldı")


def m7():
    metin_degis(CEKIRDEK, "import Foundation", "import Foundation\nimport SwiftUI")


def m8():
    metin_degis(CEKIRDEK,
                "        if sart.olcu == .bestPeakAps, esik >= TollHileTavani.tekParmak {",
                "        if sart.olcu == .bestPeakAps, esik >= 99999 {")


def m9():
    metin_degis(EN, '"toll.ahead.cleared" = "CLEARED";',
                '"toll.ahead.cleared" = "CLEARED · 140 APS";')
    d = json_yukle()
    for k in d["metinler"]:
        if k["kimlik"] == "toll.ahead.cleared":
            k["enMetin"] = "CLEARED · 140 APS"
    json_yaz(d)


def m10():
    d = json_yukle()
    for k in d["metinler"]:
        if k["kimlik"] == "toll.ahead.short":
            k["token"] = "brandGold"
    json_yaz(d)


def m11():
    metin_degis(EN, '"toll.ahead.title" = "THE TOLL AHEAD";',
                '"toll.ahead.title" = "THE TOLL AHEAD — $4.99";')
    d = json_yukle()
    for k in d["metinler"]:
        if k["kimlik"] == "toll.ahead.title":
            k["enMetin"] = "THE TOLL AHEAD — $4.99"
    json_yaz(d)


def m12():
    metin_degis(EN, '"toll.ahead.cleared" = "CLEARED";',
                '"toll.ahead.cleared" = "CLEARED — LAST CHANCE";')
    d = json_yukle()
    for k in d["metinler"]:
        if k["kimlik"] == "toll.ahead.cleared":
            k["enMetin"] = "CLEARED — LAST CHANCE"
    json_yaz(d)


def m13():
    metin_degis(TR, '"toll.ahead.record" = "SENİN KAYDIN · %d";',
                '"toll.ahead.record" = "SENİN KAYDIN";')


def m14():
    d = json_yukle()
    d["hareket"]["kare_butcesi_ms"] = 0.4
    json_yaz(d)


def m15():
    d = json_yukle()
    d["ux"]["geri_sayim"] = True
    json_yaz(d)


def m16():
    metin_degis(CEKIRDEK, "enum TollAheadCekirdegi {", "enum TollAheadCekirdegi {\n    let derlenmez =")


def m17():
    EN.write_text("/* boşaltıldı */\n", encoding="utf-8")


# ═══ KONTROLLER — hiçbir yasayı kırmaz, YEŞİL kalmalı ══════════════════════

def k1():
    """Metin kalemlerinin SIRASI bir yasa değildir."""
    d = json_yukle()
    d["metinler"] = d["metinler"][::-1]
    json_yaz(d)


def k2():
    """Serbest gerekçe metni bir yasa değildir."""
    d = json_yukle()
    d["sahneler"][0]["gerekce"] += " (kontrol örneği — hiçbir yasaya dokunmaz)"
    json_yaz(d)


def k3():
    """Çekirdeğe eklenen bir YORUM davranışı değiştirmez."""
    metin_degis(CEKIRDEK, "import Foundation",
                "// kontrol örneği: bu yorum hiçbir yasayı kırmaz\nimport Foundation")


ADIMLAR = [
    ("M1", "K1", "metin kaleminden kanal SÖKÜLDÜ", m1, "KIRMIZI"),
    ("M2", "K1", "kanal kümesine karanlık sistem eklendi", m2, "KIRMIZI"),
    ("M3", "K3", "ölçü adı sunucudan AYRIŞTIRILDI", m3, "KIRMIZI"),
    ("M4", "K3", "çekirdek park ölçüyü SAYI KABUL EDER yaptı", m4, "KIRMIZI"),
    ("M5", "K4", "kardeş hattın cümlesi YENİDEN YAZILDI", m5, "KIRMIZI"),
    ("M6", "K5", "SAHNE KAPISI söküldü (saha üstünde kart)", m6, "KIRMIZI"),
    ("M7", "K5", "çekirdeğe SwiftUI sokuldu", m7, "KIRMIZI"),
    ("M8", "K6", "hile bandı kapısı etkisizleştirildi", m8, "KIRMIZI"),
    ("M9", "K6", "oyuncu metnine ÇIPLAK 140 yazıldı", m9, "KIRMIZI"),
    ("M10", "K8", "kazanılmamış hâle altın giydirildi", m10, "KIRMIZI"),
    ("M11", "K9", "başlığa FİYAT kondu", m11, "KIRMIZI"),
    ("M12", "K10", "sahte aciliyet dili eklendi", m12, "KIRMIZI"),
    ("M13", "K12", "TR biçim jetonu düşürüldü", m13, "KIRMIZI"),
    ("M14", "K13", "ölçülmemiş kare bütçesi SAYIYLA yazıldı", m14, "KIRMIZI"),
    ("M15", "K14", "geri sayım açıldı", m15, "KIRMIZI"),
    ("M16", "K15", "çekirdek DERLENMEZ hâle getirildi", m16, "KIRMIZI"),
    ("M17", "VAKUM", "dize tablosu boşaltıldı", m17, "KIRMIZI"),
    ("KONTROL-1", "—", "metin sırası ters çevrildi", k1, "YESIL"),
    ("KONTROL-2", "—", "serbest gerekçe metni uzatıldı", k2, "YESIL"),
    ("KONTROL-3", "—", "çekirdeğe yorum satırı eklendi", k3, "YESIL"),
]


def geri_yukle() -> None:
    for h in HEDEFLER:
        shutil.copy2(YEDEK / h.name, h)


def main() -> int:
    KARNE.mkdir(parents=True, exist_ok=True)
    YEDEK.mkdir(parents=True, exist_ok=True)
    # 🔴 YEDEK ÖNCE DİSKE — finally öldürülen süreçte koşmaz.
    for h in HEDEFLER:
        shutil.copy2(h, YEDEK / h.name)

    yaz(f"THE TOLL AHEAD — mutasyon sınavı · {date.today().isoformat()}")
    yaz(f"nöbet: {NOBET.relative_to(KOK)}")
    yaz(f"yedek: {YEDEK.relative_to(KOK)}  (koşum ölürse ağaç buradan onarılır)")
    yaz("=" * 78)

    kod, cikti = nobet_kos()
    yaz(f"M0       taban                                  bekle=YESIL   sonuc={'YESIL' if kod == 0 else 'KIRMIZI'}   "
        f"{'TUTTU' if kod == 0 else 'TUTMADI'}")
    yaz(f"         {cikti.strip().splitlines()[-1][:100] if cikti.strip() else ''}")
    taban_yesil = kod == 0
    basarisiz = 0 if taban_yesil else 1

    for ad, yasa, aciklama, uygula, bekle in ADIMLAR:
        geri_yukle()
        try:
            uygula()
        except AssertionError as e:
            yaz(f"{ad:<9}{yasa:<7}ANKRAJ DÜŞTÜ — {e}")
            basarisiz += 1
            continue
        kod, cikti = nobet_kos()
        sonuc = "YESIL" if kod == 0 else "KIRMIZI"
        tuttu = sonuc == bekle
        # Kırmızıysa: KENDİ yasasını mı kırdı? (kaza kırmızısı kanıt değildir)
        kirilanlar = sorted({s.split(" — ")[0].replace("🔴 ", "").strip()
                             for s in cikti.splitlines() if s.startswith("🔴")})
        dogru_yasa = (yasa == "—") or any(k.startswith(yasa) or "VAKUM" in k for k in kirilanlar) \
            if sonuc == "KIRMIZI" else True
        if not dogru_yasa:
            tuttu = False
        if not tuttu:
            basarisiz += 1
        yaz(f"{ad:<9}{yasa:<7}bekle={bekle:<8}sonuc={sonuc:<8}{'TUTTU' if tuttu else '🔴 TUTMADI'}")
        yaz(f"         {aciklama}")
        if kirilanlar:
            yaz(f"         kırılan: {' | '.join(kirilanlar)}")

    geri_yukle()
    kod, _ = nobet_kos()
    yaz("=" * 78)
    yaz(f"GERİ YÜKLEME sonrası taban → exit {kod}  {'🟢' if kod == 0 else '🔴'}")
    temiz = all((YEDEK / h.name).read_bytes() == h.read_bytes() for h in HEDEFLER)
    yaz(f"ağaç: {'TEMİZ (yedekle birebir)' if temiz else '🔴 BOZUK — yedekten elle onar'}")
    yaz(f"SONUÇ: {len(ADIMLAR) + 1 - basarisiz}/{len(ADIMLAR) + 1} adım beklendiği gibi.")

    RAPOR.write_text("\n".join(satirlar) + "\n", encoding="utf-8")
    shutil.copy2(RAPOR, KALICI)
    print(f"\nkarne: {RAPOR.relative_to(KOK)}")
    print(f"kalıcı karne: {KALICI.relative_to(KOK)}")
    return 0 if (basarisiz == 0 and kod == 0 and temiz) else 1


# ═══ ⚠ GİRİŞ NOKTASI KASTEN KOŞUCU DESENİNDE DEĞİL ══════════════════════════
# `tools/nobetler.sh` nöbetleri diskten keşfeder ve deseni tek satırda çıkışı
# main()'e bağlayan her `tools/**/*.py`yi NÖBET sayar. Bu dosya kaynak ağacını
# YAZAR; süitte paralel koşsa öteki nöbetlerin okuduğu ağacı oyardı (ölçülmüş
# emsal: set_merdiveni_mutasyon EN sözlüğünü değiştirirken komşu nöbet 0
# anahtar okudu). Desen bilerek kırık: dosya YARDIMCI kovasına düşer.
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)

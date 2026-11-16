#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""THE FOOTING nöbetinin MUTASYON SINAVI (2026-09-11 · durus-hafizasi).

Her mutasyon KENDİ yasasını kırar; üç KONTROL örneği yeşil KALMAK zorundadır.

⚠ YEDEK ÖNCE DİSKE: `finally` öldürülen süreçte KOŞMAZ. Yedekler mutasyondan
  ÖNCE `karne/durus-hafizasi/yedek/` altına yazılır ve her adım sonunda oradan
  geri yüklenir; süreç ortada ölse bile ağaç yedekten ELLE onarılabilir.
⚠ SONUÇ ARTIMLI YAZILIR: rapor her adımdan sonra diske eklenir, sonda değil.
⚠ Yedek adı `.orijinal` sonekli ve `.`-dizin DEĞİL — nöbet koşucusu yedeği
  ayrı bir nöbet sanıp yanlış kökten koşturmasın.
"""
from __future__ import annotations

import json
import shutil
import subprocess
import sys
from datetime import date
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/durus_hafizasi_icerik_guard.py"
PAKET = KOK / "ContentPacks/durus-hafizasi"
ICERIK = PAKET / "durus-hafizasi-icerik.json"
EN = PAKET / "Footing.en.strings.pending"
TR = PAKET / "Footing.tr.strings.pending"
CORE = KOK / "CryptoHighway/Components/Footing/FootingCore.swift"

KARNE = KOK / "karne/durus-hafizasi"
YEDEK = KARNE / "yedek"
RAPOR = KARNE / f"mutasyon-{date.today().isoformat()}.txt"
KALICI = PAKET / f"mutasyon-karnesi-{date.today().isoformat()}.txt"

HEDEFLER = [NOBET, ICERIK, EN, TR, CORE]


def yedek_adi(h: Path) -> Path:
    return YEDEK / (h.name + ".orijinal")


def yedekle() -> None:
    YEDEK.mkdir(parents=True, exist_ok=True)
    for h in HEDEFLER:
        shutil.copy2(h, yedek_adi(h))


def geri_yukle() -> None:
    for h in HEDEFLER:
        shutil.copy2(yedek_adi(h), h)


def nobet_kos() -> tuple[int, str]:
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK))
    return p.returncode, p.stdout + p.stderr


def yaz(satir: str) -> None:
    with RAPOR.open("a", encoding="utf-8") as f:
        f.write(satir + "\n")
    print(satir)


def json_oku() -> dict:
    return json.loads(ICERIK.read_text(encoding="utf-8"))


def json_yaz(v: dict) -> None:
    ICERIK.write_text(json.dumps(v, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def metin_degistir(yol: Path, eski: str, yeni: str) -> None:
    s = yol.read_text(encoding="utf-8")
    if eski not in s:
        raise SystemExit(f"MUTASYON KURULAMADI — çapa yok: «{eski[:60]}» ∉ {yol.name}")
    yol.write_text(s.replace(eski, yeni, 1), encoding="utf-8")


def dizilim(v: dict, kimlik: str) -> dict:
    return next(d for d in v["diziligler"] if d["kimlik"] == kimlik)


# ── MUTASYONLAR — her biri KENDİ yasasını kırar ────────────────────────────

def m01_kanalsiz():
    """Y1 — bir dizilimin kanalı sökülür."""
    v = json_oku(); dizilim(v, "footing_I").pop("kanal", None); json_yaz(v)


def m02_kanal_uydurma():
    """Y1 — kapalı kümede olmayan kanal adı."""
    v = json_oku(); dizilim(v, "footing_II")["kanal"] = "gunluk-hediye"; json_yaz(v)


def m03_capa_bayat():
    """Y2 — kanal çapası (sunucu sembolü) yanlış yazılır."""
    v = json_oku()
    v["_kanal_kumesi"]["omegatsu-zinciri"]["cagri_yeri"] = "src/features/lfa/lfa.socket.ts SEMBOL `yok`"
    json_yaz(v)
    metin_degistir(NOBET, '"void registerIdentityMasteryTick(userId)"', '"void registerFootingTick(userId)"')


def m04_bayrakli_kanal():
    """Y3 — üretilen kanal bayrak arkasına alınır."""
    v = json_oku(); v["_kanal_kumesi"]["siralama-dilimi"]["bayrak"] = "LEADERBOARD_ENABLED"; json_yaz(v)


def m05_red_sizinti():
    """Y4 — reddedilen streak kanalı üretimde kullanılır."""
    v = json_oku(); dizilim(v, "footing_I")["kanal"] = "streak-zinciri"
    v["_kanal_kumesi"]["streak-zinciri"] = {"rol": "kaçak", "bayrak": "YOK"}
    json_yaz(v)


def m06_bayrak_uretimde():
    """Y4 — bayrak adı ÜRETİLEN bölgeye sızar."""
    v = json_oku()
    v["_kanal_kumesi"]["siralama-dilimi"]["kalibrasyon"] += " (SEASON_ENABLED ile birlikte)"
    json_yaz(v)


def m07_esik_uydurma():
    """Y5 — eşik sunucu literalinden koparılır (25 → 10)."""
    v = json_oku(); dizilim(v, "footing_I")["esik"] = 10; json_yaz(v)


def m08_altin_kaybi():
    """Y6 — kazanılan kalem nötr token'a çekilir."""
    v = json_oku(); dizilim(v, "footing_II")["token"] = "textSecondary"; json_yaz(v)


def m09_satisa_acilir():
    """Y7 — yuva satılabilir yapılır."""
    v = json_oku(); dizilim(v, "footing_II")["satis"] = "satilabilir"; json_yaz(v)


def m10_satis_sozlugu():
    """Y7 — oyuncu metnine satış dili girer."""
    metin_degistir(EN, '"footing.write" = "WRITE THIS FOOTING";',
                       '"footing.write" = "BUY ANOTHER FOOTING";')


def m11_carpan_eklenir():
    """Y8 — dizilime güç etkisi eklenir."""
    v = json_oku(); dizilim(v, "footing_I")["guc_etkisi"] = "+%5 drop"; json_yaz(v)


def m12_magazaya_cikar():
    """Y9 — boş yuva mağazaya yönlendirilir."""
    metin_degistir(EN, '"footing.piece.missing.cta" = "EARN IT IN LFA";',
                       '"footing.piece.missing.cta" = "GET IT NOW";')
    v = json_oku()
    v["ux"]["bos_durum"]["parca_eksik"]["EN_cta"] = "GET IT NOW"
    json_yaz(v)


def m13_sahte_aciliyet():
    """Y10 — kilit cümlesine geri sayım girer."""
    metin_degistir(EN, '"footing.locked.II" = "FOOTING II opens in the weekly top %d.";',
                       '"footing.locked.II" = "FOOTING II — last chance, ends in %d days!";')
    metin_degistir(TR, '"footing.locked.II" = "II. dizilim haftalık tabloda ilk %d\'e girince açılır.";',
                       '"footing.locked.II" = "II. dizilim — son şans, %d gün kaldı!";')


def m14_sakinlestirme():
    """Y11 — TME tonu sakinleştirme diline kayar."""
    metin_degistir(EN, '"footing.empty.body" = "Stand the way you stand. Then write it down.";',
                       '"footing.empty.body" = "Don\'t worry, no pressure — coming soon.";')


def m15_K_cevrilir():
    """Y12 — [K] mantra TR'de çevrilir."""
    # Onay 288 G10 F6 (2026-11-16): `footing.mantra.wrote` artık TR geri bildirim
    # («BUNU SEN YAZDIN.», `mantralar_K` dışında) — mutasyon kalan bir [K] satırını çevirir.
    metin_degistir(TR, '"footing.mantra.remembers" = "A FOOTING REMEMBERS. IT DOES NOT LIFT.";',
                       '"footing.mantra.remembers" = "BİR DİZİLİM HATIRLAR. KALDIRMAZ.";')


def m16_hareket_sevk():
    """Y13 — ölçülmemiş hareket sevk edilir.

    🔴 (2026-10-02 · mutasyon süpürmesi) Hareket 2026-09-11'de MEŞRU olarak
    CANLI'ya indi (`sevk_emsali` ile); eski mutasyon zaten CANLI olan şeyi
    "CANLI" yapıyordu ve nöbet haklı olarak yeşil kalıyordu. Kırmızı tabanın
    üstünde ÖLÇÜLMEMİŞ sevkin bugünkü biçimi: emsalsiz sevk.
    """
    v = json_oku()
    v["hareket"]["durum"] = "CANLI"
    v["hareket"]["sevk_edilen_hareket"] = "yuva-varisi + kuruldu-hali"
    v["hareket"]["sevk_emsali"] = []
    json_yaz(v)


def m17_ham_animasyon():
    """Y13 — Reduce Motion kapısını atlayan ham token."""
    v = json_oku()
    v["hareket"]["tasarlanan"][0]["token"] = "withAnimation(.easeInOut(duration: 0.22))"
    json_yaz(v)


def m18_muhur_bayat():
    """Y14 — mühür duruyorken dış çağrı doğar."""
    # Kaçak dosya çekirdeğin klasörünün DIŞINA yazılır — mühür yasası
    # "klasör dışı çağrı" sayar, klasör içindeki komşu dosya çağrı değildir.
    dis = KOK / "CryptoHighway/Extensions&Enums/FootingKacak.swift"
    dis.write_text("import Foundation\nlet kacak = FootingLayout.berthCount\n", encoding="utf-8")
    return dis


def m19_karanlik_sozcuk():
    """Y15 — karanlık FightArena sözcüğü oyuncu metnine girer."""
    metin_degistir(EN, '"footing.title" = "YOUR FOOTINGS";',
                       '"footing.title" = "YOUR STANCES";')


def m20_ucuncu_vaat():
    """Y16 — üçüncü yuva üretilmiş sayılır."""
    v = json_oku(); v["ucuncu_dizilim"]["uretildi"] = True; json_yaz(v)


def m21_cekirdek_kirilir():
    """Y17 — çekirdeğin hükmü bozulur (probe düşer)."""
    # çapa 2026-10-02: `remaining` artık Int? (ilerleme bilinmiyorsa nil)
    metin_degistir(CORE, "public var remaining: Int? { progress.map { max(0, threshold - $0) } }",
                         "public var remaining: Int? { progress.map { threshold - $0 } }")


def m22_magaza_case():
    """Y9 — çekirdeğe mağaza yolu eklenir."""
    metin_degistir(CORE, "    case earnInLFA\n", "    case earnInLFA\n    case store\n")


# ── KONTROL örnekleri — yeşil KALMALI ──────────────────────────────────────

def k01_yorum_degisir():
    """KONTROL — çekirdeğin YORUMU değişir; kural değişmez."""
    metin_degistir(CORE, "//  THE FOOTING — dizilim hafızasının SAF çekirdeği",
                         "//  THE FOOTING — dizilim hafızasının saf ÇEKİRDEĞİ")


def k02_lore_eklenir():
    """KONTROL — lore'a bir satır eklenir; hiçbir yasa kırılmaz."""
    v = json_oku()
    v["lore"]["EN"].append("You did not find the road. You kept walking it.")
    v["lore"]["TR"].append("Yolu bulmadın. Yürümeye devam ettin.")
    json_yaz(v)


def k03_ad_degisir():
    """KONTROL — bir dizilimin GÖRÜNEN adı değişir; kanal/eşik/token durur."""
    v = json_oku()
    dizilim(v, "footing_I")["ad_EN"] = "FOOTING ONE"
    json_yaz(v)


MUTASYONLAR = [
    ("MU01", "Y1", "kanalsız dizilim", m01_kanalsiz),
    ("MU02", "Y1", "kapalı küme dışı kanal", m02_kanal_uydurma),
    ("MU03", "Y2", "kanal çapası bayatlatılır", m03_capa_bayat),
    ("MU04", "Y3", "üretilen kanal bayrak arkasına alınır", m04_bayrakli_kanal),
    ("MU05", "Y4", "reddedilen streak kanalı üretime sızar", m05_red_sizinti),
    ("MU06", "Y4", "bayrak adı üretilen bölgeye sızar", m06_bayrak_uretimde),
    ("MU07", "Y5", "eşik 25 → 10 uydurulur", m07_esik_uydurma),
    ("MU08", "Y6", "kazanılan kalem nötr token'a çekilir", m08_altin_kaybi),
    ("MU09", "Y7", "yuva satılabilir yapılır", m09_satisa_acilir),
    ("MU10", "Y7", "oyuncu metnine satış dili girer", m10_satis_sozlugu),
    ("MU11", "Y8", "dizilime güç etkisi eklenir", m11_carpan_eklenir),
    ("MU12", "Y9", "boş yuva mağazaya yönlendirilir", m12_magazaya_cikar),
    ("MU13", "Y10", "kilit cümlesine geri sayım girer", m13_sahte_aciliyet),
    ("MU14", "Y11", "sakinleştirme dili girer", m14_sakinlestirme),
    ("MU15", "Y12", "[K] mantra TR'de çevrilir", m15_K_cevrilir),
    ("MU16", "Y13", "ölçülmemiş hareket sevk edilir", m16_hareket_sevk),
    ("MU17", "Y13", "ham withAnimation token'ı", m17_ham_animasyon),
    ("MU18", "Y14", "mühür duruyorken dış çağrı doğar", m18_muhur_bayat),
    ("MU19", "Y15", "karanlık 'STANCE' sözcüğü metne girer", m19_karanlik_sozcuk),
    ("MU20", "Y16", "üçüncü yuva üretilmiş sayılır", m20_ucuncu_vaat),
    ("MU21", "Y17", "çekirdek hükmü bozulur (probe düşer)", m21_cekirdek_kirilir),
    ("MU22", "Y9", "çekirdeğe mağaza case'i eklenir", m22_magaza_case),
]

KONTROLLER = [
    ("KO01", "çekirdek yorumu değişir", k01_yorum_degisir),
    ("KO02", "lore satırı eklenir", k02_lore_eklenir),
    ("KO03", "dizilimin görünen adı değişir", k03_ad_degisir),
]


def main() -> int:
    KARNE.mkdir(parents=True, exist_ok=True)
    if RAPOR.exists():
        RAPOR.unlink()

    yaz("═" * 74)
    yaz(f"THE FOOTING — MUTASYON KARNESİ · {date.today().isoformat()}")
    yaz("═" * 74)
    yaz(f"nöbet   : {NOBET.relative_to(KOK)}")
    yaz(f"yedek   : {YEDEK.relative_to(KOK)}  (mutasyondan ÖNCE diske yazıldı)")
    yaz("")

    yedekle()
    yaz(f"YEDEK ALINDI: {len(HEDEFLER)} dosya")

    kod, cikti = nobet_kos()
    m0 = "🟢" if kod == 0 else "🔴"
    sayac_satiri = next((s for s in cikti.splitlines() if "sayaçlar" in s), "")
    yaz(f"M0 (mutasyonsuz) : {m0} exit={kod}   {sayac_satiri.strip()}")
    if kod != 0:
        yaz("🔴 M0 KIRMIZI — mutasyon sınavı anlamsız, durduruldu.")
        return 1
    yaz("")

    basarili = 0
    yaz("── MUTASYONLAR (her biri KENDİ yasasını kırmalı) ──────────────────────")
    ekler: list[Path] = []
    for kimlik, yasa, ad, fn in MUTASYONLAR:
        try:
            ek = fn()
            if isinstance(ek, Path):
                ekler.append(ek)
        except SystemExit as e:
            yaz(f"{kimlik} [{yasa}] {ad}: 🔴 KURULAMADI — {e}")
            geri_yukle()
            continue
        kod, cikti = nobet_kos()
        kirilan = [s.strip() for s in cikti.splitlines() if s.strip().startswith("🔴")]
        kendi = any(s.startswith(f"🔴 {yasa}:") for s in kirilan)
        if kod != 0 and kendi:
            isaret, basarili = "🔴 YAKALANDI", basarili + 1
            sebep = next(s for s in kirilan if s.startswith(f"🔴 {yasa}:"))
        elif kod != 0:
            isaret = "🟡 KIRDI AMA BAŞKA YASADAN"
            sebep = kirilan[0] if kirilan else "?"
        else:
            isaret, sebep = "🟢 KAÇTI (nöbet KÖR)", "—"
        yaz(f"{kimlik} [{yasa}] {ad}")
        yaz(f"      {isaret}  ⟵ {sebep[:150]}")
        geri_yukle()
        for e in ekler:
            if e.exists():
                e.unlink()
        ekler.clear()

    yaz("")
    yaz("── KONTROLLER (yeşil KALMALI) ────────────────────────────────────────")
    kontrol_ok = 0
    for kimlik, ad, fn in KONTROLLER:
        try:
            fn()
        except SystemExit as e:
            yaz(f"{kimlik} {ad}: 🔴 KURULAMADI — {e}")
            geri_yukle()
            continue
        kod, cikti = nobet_kos()
        if kod == 0:
            yaz(f"{kimlik} {ad}: 🟢 YEŞİL KALDI (nöbet aşırı hassas değil)")
            kontrol_ok += 1
        else:
            ilk = next((s.strip() for s in cikti.splitlines() if s.strip().startswith("🔴")), "?")
            yaz(f"{kimlik} {ad}: 🔴 YANLIŞ KIRMIZI — {ilk[:150]}")
        geri_yukle()

    kod, _ = nobet_kos()
    yaz("")
    yaz("═" * 74)
    yaz(f"SONUÇ: {basarili}/{len(MUTASYONLAR)} mutasyon KENDİ yasasından yakalandı · "
        f"{kontrol_ok}/{len(KONTROLLER)} kontrol yeşil kaldı")
    yaz(f"GERİ YÜKLEME DOĞRULAMASI: nöbet exit={kod} {'🟢' if kod == 0 else '🔴 AĞAÇ ONARILMADI'}")
    yaz("═" * 74)

    shutil.copy2(RAPOR, KALICI)
    print(f"\nkalıcı karne: {KALICI.relative_to(KOK)}")
    return 0 if (basarili == len(MUTASYONLAR) and kontrol_ok == len(KONTROLLER) and kod == 0) else 1


if __name__ == "__main__":
    # ⚠ KEŞİF DESENİ TAŞIMAZ: `sys.exit(main())` tek parça yazılırsa
    # `tools/nobetler.sh` bu betiği NÖBET sanır ve paralel suitte kaynak
    # ağacını oyar (emsal: odul_seridi_mutasyon.py · hitch_adresi_mutasyon.py).
    _kod = main()
    sys.exit(_kod)

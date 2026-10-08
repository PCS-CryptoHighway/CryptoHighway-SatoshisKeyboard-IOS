#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
THE WAY IN — kilit/anahtar ağı NÖBETİ (2026-09-11 · hat 21.6 · kilit-anahtar-agi)

═══ BU NÖBET NEYİ ÇİVİLER ═══════════════════════════════════════════════════
Ağın tek işi bir ŞEFFAFLIK katmanı olmak: her kilit kendi anahtarının ADINI ve
o anahtarın İLERLEMESİNİ (X/Y) ekranda söyler. O yüzden kırılması en kolay üç
şey şunlardır ve üçü de burada yasaya bağlıdır:

  1. Kilidin yazdığı koşul, kapıyı gerçekten açan koşul OLMAYABİLİR.
     (Ölçüm 2026-09-11: `lfa/badge/badge.blueprint.ts` BADGE_SETS üçlüsü —
     FIRE_MASTER + APS_MASTER + OMEGATSU_MASTER — çalışma zamanında HİÇBİR
     yerden okunmuyor; canlı kural `v3-badge/badge.service.ts REQUIRED_ITEMS`
     SAYIMI. İki defter var; ekranda yazacak olan CANLI olandır. YASA-4 bunu
     hem içerikte hem sunucu ağacında denetler.)

  2. Çubuk, ilerleme OLMAYAN bir şeyi ilerleme gibi gösterebilir.
     (Belirli bir master'ın düşme şansı ≈ %0,002/Omegatsu. Onu çubuk yapmak
     sahte ilerlemedir — YASA-5.)

  3. Kazanılmış kopya ile teslim edilmiş kopya aynı rengi konuşabilir.
     (KEYBOARD abonelik kademesiyle de geliyor. brandGold yalnız EARNED izine
     — YASA-9, ve çekirdekte teslim edileni altına boyayan bir DAL YOK.)

═══ VE BİR SESSİZ KAYBI DA BEKLER (YASA-16) ═════════════════════════════════
`/lfa/badge` yanıtı `equippedCount` GÖNDERMİYORDU; iOS `LFABadge.swift` onu
`let equippedCount: Int` (opsiyonel DEĞİL) bekliyordu. Swift JSONDecoder eksik
anahtarda TÜM yanıtı düşürür, `LFAViewModel` hatayı sessizce yutuyordu ⇒
`LFABadgeSection` HİÇBİR ŞEY çizmiyordu. Kilidin X/Y çubuğu kodda VARDI,
ekranda YOKTU. Mevcut `decode_sozlesme_guard.py` bu sınıfı GÖRMEZ: o, bölmeyle
üretilen alanın `Int` okunmasını arar. Bu nöbet ikinci kapıyı kurar:
**opsiyonel olmayan her alanın sunucuda bir YAZARI olmalı.**

Çıkış kodu: ihlal varsa 1. Vakum (hiçbir şey taranmadıysa) da 1 —
"ölçemedim" ile "temiz" aynı şekle sahip olamaz.
"""
from __future__ import annotations

import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

KOK = Path(__file__).resolve().parents[2]
ICERIK = KOK / "ContentPacks/kilit-anahtar-agi/kilit-anahtar-agi-icerik.json"
EN = KOK / "ContentPacks/kilit-anahtar-agi/KeyNetwork.en.strings.pending"
TR = KOK / "ContentPacks/kilit-anahtar-agi/KeyNetwork.tr.strings.pending"
CEKIRDEK = KOK / "CryptoHighway/Components/KeyNetwork/KilitAgiCekirdegi.swift"
SINAV = KOK / "tools/kilit-anahtar-agi/kilit_agi_cekirdek_sinav.swift"
ZEROLAW = KOK / "CryptoHighway/Extensions&Enums/ZeroLaw.swift"
IOS_BADGE_MODEL = KOK / "CryptoHighway/Model/LFABadge.swift"

SUNUCU_ADAYLARI = ortak_adaylar("ev")

# ── sözlükler ───────────────────────────────────────────────────────────────

ACILIYET = [
    "last chance", "son şans", "son sans", "hurry", "acele", "expires",
    "süre doluyor", "sure doluyor", "geri sayım", "geri sayim", "countdown",
    "only today", "sadece bugün", "sadece bugun", "time is running out",
    "kalan süre", "kalan sure", "don't miss", "kaçırma", "kacirma",
    "hours left", "minutes left", "saat kaldı", "dakika kaldı",
    "speed up", "speed-up", "hızlandır", "hizlandir", "skip the wait",
    "beklemeyi atla", "instant unlock", "anında aç", "aninda ac",
]

SAKINLESTIRME = [
    "don't worry", "dont worry", "no pressure", "take it easy",
    "it's okay", "its okay", "endişelenme", "endiselenme", "merak etme",
    "acelesi yok", "sorun değil", "sorun degil", "rahat ol", "üzülme", "uzulme",
]

IP_SOZLUGU = [
    "growth gift", "gift pack", "mastery pack", "coming soon", "gacha",
    "banner", "pity", "wish list", "wishlist", "summon", "divination",
    "battle pass tier skip", "grade up pack",
]

OLASILIK_SOZLUGU = ["drop chance", "düşme şansı", "dusme sansi", "chance to drop",
                    "odds", "olasılık", "olasilik", "rng", "% chance"]

RDL_YOLLARI = {"yok", "RDLMotion.state", "RDLMotion.reveal", "RDLMotion.panel",
               "RDLMotion.arrive", "RDLMotion.ceremony", "RDLMotion.tapIn",
               "RDLMotion.tapOut"}

ILERLEME_BIRIMLERI = {"takili_esya", "sahiplik_ve_takili", "gold"}
YASAK_BIRIMLER = {"dusus_sansi", "olasilik", "sure", "tahmini_seans"}

# Çekirdeğin SAF kalması için yasak jetonlar.
CEKIRDEK_YASAK = ["import SwiftUI", "import UIKit", "import Combine", "Timer",
                  "TimelineView", "DispatchQueue", "withAnimation(", "Gesture",
                  "onTapGesture", "Date(", "repeatForever", "LFAStore"]

# Oyuncuya GÖRÜNEN JSON alanları.
GORUNEN_ALANLAR = {"EN", "TR", "ad_EN", "ad_TR", "ad_TR_baslik", "anahtar_EN",
                   "anahtar_TR", "acilan_EN", "acilan_TR"}

DIZE_DESENI = re.compile(
    r'^\s*(?:/\*\s*(?P<muhur>\[K\])\s*\*/\s*)?"(?P<anahtar>[^"]+)"\s*=\s*"(?P<deger>.*)"\s*;\s*$'
)
YER_TUTUCU = re.compile(r"%(?:\d+\$)?[@df]")

ihlaller: list[str] = []
sayac = {"kapi": 0, "kenar": 0, "dize": 0, "kanal": 0, "ayna": 0, "swift_iddia": 0}


def ihlal(yasa: str, mesaj: str) -> None:
    ihlaller.append(f"{yasa} · {mesaj}")


def oku(y: Path) -> str:
    return y.read_text(encoding="utf-8")


def sunucu_kok() -> Path | None:
    for aday in SUNUCU_ADAYLARI:
        if (aday / "src/features/lfa").is_dir():
            return aday
    return None


def yorumsuz_ts(metin: str) -> str:
    """Yorum kodu taklit eder — blok/satır yorumları ayıklanır (satır sayısı korunur).

    ⚠ Bu fonksiyon TS için de Swift için de aynıdır ve İKİSİNDE DE zorunludur:
    bu nöbet ilk koşumunda kendi çekirdeğinin BAŞLIK YORUMUNDAKİ *"Timer yok,
    DispatchQueue yok"* cümlesini ihlal sandı. Kusuru ANLATAN yorum, kusurun
    metnini ALINTILAR — metin nöbeti önce yorumu ayıklamak zorundadır."""
    metin = re.sub(r"/\*[\s\S]*?\*/", lambda m: re.sub(r"[^\n]", " ", m.group(0)), metin)
    return "\n".join(s if s.find("//") < 0 else s[: s.find("//")] for s in metin.splitlines())


def dizeleri_oku(y: Path) -> dict[str, tuple[str, bool]]:
    sonuc: dict[str, tuple[str, bool]] = {}
    for satir in oku(y).splitlines():
        m = DIZE_DESENI.match(satir)
        if m:
            sonuc[m.group("anahtar")] = (m.group("deger"), m.group("muhur") is not None)
    return sonuc


def gorunen_metinler(veri) -> list[tuple[str, str]]:
    """(yol, metin) — yalnız oyuncuya GÖRÜNEN alanlar. `kopyalanmayanlar`,
    `olcum_notu`, `gerekce` gibi defter alanları KAPSAM DIŞI: onlar referansın
    ne yaptığını ANLATIR ve yasak sözlüğü doğal olarak alıntılar."""
    cikti: list[tuple[str, str]] = []

    def gez(dugum, yol: str):
        if isinstance(dugum, dict):
            for k, v in dugum.items():
                if k in ("kopyalanmayanlar", "kapsam_disi", "kanal_kaniti", "agin_kenarlari"):
                    continue
                if k in GORUNEN_ALANLAR and isinstance(v, str):
                    cikti.append((f"{yol}.{k}", v))
                else:
                    gez(v, f"{yol}.{k}")
        elif isinstance(dugum, list):
            for i, v in enumerate(dugum):
                gez(v, f"{yol}[{i}]")

    gez(veri, "")
    return cikti


def main() -> int:
    # ── YASA-0 · VAKUM KAPISI (dosyalar) ────────────────────────────────────
    for y in (ICERIK, EN, TR, CEKIRDEK, SINAV, ZEROLAW, IOS_BADGE_MODEL):
        if not y.exists() or y.stat().st_size == 0:
            print(f"🔴 YASA-0 · kaynak yok/boş: {y}")
            return 1

    srv = sunucu_kok()
    if srv is None:
        print("🔴 YASA-0 · sunucu ağacı bulunamadı — AYNA yasaları ölçülemez. "
              "'Ölçemedim' bir başarı değildir; nöbet kırmızı.")
        return 1

    veri = json.loads(oku(ICERIK))
    en_tablo = dizeleri_oku(EN)
    tr_tablo = dizeleri_oku(TR)
    cekirdek = oku(CEKIRDEK)
    sayac["dize"] = len(en_tablo)

    kapilar = veri.get("kapilar", [])
    kenarlar = veri.get("agin_kenarlari", [])
    kanal_kaniti = veri.get("kanal_kaniti", {})
    sayac["kapi"] = len(kapilar)
    sayac["kenar"] = len(kenarlar)
    sayac["kanal"] = len(kanal_kaniti)

    if len(kapilar) < 2:
        ihlal("YASA-0", f"ağ {len(kapilar)} kapı çiziyor — bir AĞ en az iki kapı ister")

    # ── YASA-1 · KANALSIZ İÇERİK YOK ────────────────────────────────────────
    for kapi in kapilar:
        kanal = kapi.get("kanal")
        if not kanal:
            ihlal("YASA-1", f"{kapi.get('id')} kanalsız — kanalsız içerik ölü içeriktir")
        elif kanal not in kanal_kaniti:
            ihlal("YASA-1", f"{kapi.get('id')} kanalı defterde yok: {kanal}")
        for k in kapi.get("kanallar", []):
            if k not in kanal_kaniti:
                ihlal("YASA-1", f"{kapi.get('id')} yan kanalı defterde yok: {k}")
    for kenar in kenarlar:
        if kenar.get("kanal") not in kanal_kaniti:
            ihlal("YASA-1", f"{kenar.get('id')} kanalı defterde yok: {kenar.get('kanal')}")

    # ── YASA-2 · KANAL KANITI (varlık değil ROL) ────────────────────────────
    for ad, kanit in kanal_kaniti.items():
        dosya = srv / kanit["dosya"]
        if not dosya.exists():
            ihlal("YASA-2", f"{ad} kanıt dosyası yok: {kanit['dosya']}")
            continue
        if not re.search(kanit["rol"], yorumsuz_ts(oku(dosya))):
            ihlal("YASA-2", f"{ad} kanalının ROLÜ bulunamadı ({kanit['dosya']}): {kanit['rol']}")

    # ── YASA-3 · AYNA (eşik/fiyat/görev sunucudan) ──────────────────────────
    v3 = yorumsuz_ts(oku(srv / "src/features/v3-badge/badge.service.ts"))
    m = re.search(r"REQUIRED_ITEMS\s*=\s*(\d+)", v3)
    if not m:
        ihlal("YASA-3", "sunucuda REQUIRED_ITEMS okunamadı")
    else:
        sayac["ayna"] += 1
        rozet = next((k for k in kapilar if k.get("kural_tipi") == "sayim"), None)
        if rozet is None:
            ihlal("YASA-3", "sayım kuralı taşıyan kapı yok")
        elif int(rozet["esik"]) != int(m.group(1)):
            ihlal("YASA-3", f"rozet eşiği ayrıştı: içerik {rozet['esik']} ≠ sunucu {m.group(1)}")

    dep = yorumsuz_ts(oku(srv / "src/features/leverage/deployment/deployment.service.ts"))
    m = re.search(r"KEYBOARD_ITEM_CODE\s*=\s*'([A-Z_]+)'", dep)
    if not m:
        ihlal("YASA-3", "sunucuda KEYBOARD_ITEM_CODE okunamadı")
    else:
        sayac["ayna"] += 1
        kod = m.group(1)
        terminal = next((k for k in kapilar if k.get("id") == "kapi.terminal"), None)
        if terminal is None:
            ihlal("YASA-3", "kapi.terminal içerikte yok")
        else:
            # Eşleştirme METİNDE değil ALANDA yapılır: oyuncuya görünen cümle
            # "A Keyboard…" yazar, kod `KEYBOARD`tır. Görünen metne bakan bir
            # ayna, bir gün cümle değişince sessizce kırılırdı.
            if terminal.get("anahtar_kodu") != kod:
                ihlal("YASA-3", f"Terminal kapısının anahtar kodu ayrıştı: "
                                f"içerik {terminal.get('anahtar_kodu')} ≠ sunucu {kod}")
            if "KEYBOARD_REQUIRED" not in dep:
                ihlal("YASA-3", "403 KEYBOARD_REQUIRED dalı sunucuda bulunamadı")
            vend = yorumsuz_ts(oku(srv / "src/features/marketplace/vendor/vendor-liquidity.config.ts"))
            mf = re.search(r"KEYBOARD:\s*(\d+)", vend)
            if not mf:
                ihlal("YASA-3", "GOLD_PRICES.KEYBOARD okunamadı")
            else:
                sayac["ayna"] += 1
                if int(terminal.get("fiyat_gold", -1)) != int(mf.group(1)):
                    ihlal("YASA-3", f"Keyboard fiyatı ayrıştı: içerik {terminal.get('fiyat_gold')} ≠ sunucu {mf.group(1)}")

    quest = yorumsuz_ts(oku(srv / "src/features/quest/quest.katalogu.ts"))
    for satir in veri.get("gorev_serisi", {}).get("satirlar", []):
        kalip = (rf"code:\s*'{re.escape(satir['kod'])}'[\s\S]{{0,400}}?target:\s*(\d+)"
                 rf"[\s\S]{{0,200}}?rewardGold:\s*(\d+)")
        mq = re.search(kalip, quest)
        if not mq:
            ihlal("YASA-3", f"görev satırı sunucuda bulunamadı: {satir['kod']}")
            continue
        sayac["ayna"] += 1
        if int(satir["hedef"]) != int(mq.group(1)) or int(satir["gold"]) != int(mq.group(2)):
            ihlal("YASA-3", f"{satir['kod']} ayrıştı: içerik {satir['hedef']}/{satir['gold']} "
                            f"≠ sunucu {mq.group(1)}/{mq.group(2)}")

    for kenar in kenarlar:
        dosya = srv / kenar["kanit_dosya"]
        if not dosya.exists():
            ihlal("YASA-3", f"{kenar['id']} kanıt dosyası yok: {kenar['kanit_dosya']}")
        elif not re.search(kenar["kanit_rol"], yorumsuz_ts(oku(dosya))):
            ihlal("YASA-3", f"{kenar['id']} kenarının ROLÜ kayboldu: {kenar['kanit_rol']}")
        else:
            sayac["ayna"] += 1

    # ── YASA-4 · ÖLÜ DEFTER EKRANA YAZILAMAZ ────────────────────────────────
    # (a) içerik, rozet kapısını SAYIM olarak anlatmalı.
    rozet = next((k for k in kapilar if k.get("id") == "kapi.ucuncu_yuva"), None)
    if rozet is None:
        ihlal("YASA-4", "kapi.ucuncu_yuva içerikte yok")
    else:
        if rozet.get("kural_tipi") != "sayim":
            ihlal("YASA-4", "rozet kapısı sayım DEĞİL diye yazılmış — canlı kural sayımdır")
        gorunur = " ".join([rozet.get("anahtar_EN", ""), rozet.get("anahtar_TR", "")])
        for olu in ("FIRE_MASTER", "APS_MASTER", "OMEGATSU_MASTER"):
            if olu in gorunur:
                ihlal("YASA-4", f"ölü defterin üçlüsü koşul diye yazılmış: {olu}")
    for anahtar, (deger, _) in en_tablo.items():
        for olu in ("FIRE_MASTER", "APS_MASTER", "OMEGATSU_MASTER"):
            if olu in deger:
                ihlal("YASA-4", f"{anahtar} ölü defterin üçlüsünü koşul diye basıyor: {olu}")
    # (b) sunucu ağacında BADGE_SETS hâlâ okuyucusuz mu? Biri onu bağlarsa
    #     canlı kural DEĞİŞİR ve bu içerik yeniden ölçülmelidir.
    okuyucular = []
    for kok in ("src", "tests", "scripts"):
        d = srv / kok
        if not d.is_dir():
            continue
        p = subprocess.run(["grep", "-rln", "BADGE_SETS", str(d)], capture_output=True, text=True)
        for aday in p.stdout.splitlines():
            if aday.endswith("badge.blueprint.ts"):
                continue
            # YORUM OKUYUCU DEĞİLDİR: ölü defteri ANAN bir açıklama satırı
            # (v3-badge/badge.service.ts'teki ölçüm notu gibi) onu bağlamaz.
            if "BADGE_SETS" in yorumsuz_ts(Path(aday).read_text(encoding="utf-8")):
                okuyucular.append(aday)
    if okuyucular:
        ihlal("YASA-4", "BADGE_SETS artık okunuyor — canlı kural değişmiş olabilir, "
                        f"içerik yeniden ölçülmeli: {okuyucular[:3]}")

    # ── YASA-5 · SAHTE İLERLEME YOK ─────────────────────────────────────────
    yasa = veri.get("ilerleme_yasasi", {})
    for kapi in kapilar:
        birim = kapi.get("ilerleme_birimi")
        if birim not in ILERLEME_BIRIMLERI:
            ihlal("YASA-5", f"{kapi.get('id')} çubuğu sayılamaz bir şeyi gösteriyor: {birim}")
    for yasakli in YASAK_BIRIMLER:
        if yasakli not in yasa.get("cubuk_asla_gostermez", []):
            ihlal("YASA-5", f"yasak birim defterde ilan edilmemiş: {yasakli}")
    for yol, metin in gorunen_metinler(veri):
        dusuk = metin.lower()
        for kelime in OLASILIK_SOZLUGU:
            if kelime in dusuk:
                ihlal("YASA-5", f"{yol} oyuncuya olasılık gösteriyor: '{kelime}'")
    for anahtar, (deger, _) in list(en_tablo.items()) + list(tr_tablo.items()):
        # Yer tutucular ÖNCE düşer: `%1$d/%2$d` bir yüzde değil bir sayaçtır.
        cikartilmis = YER_TUTUCU.sub("", deger)
        if re.search(r"\d\s*%|%\s*\d", cikartilmis):
            ihlal("YASA-5", f"{anahtar} dizesinde yüzde/olasılık var: {deger[:40]}")

    # ── YASA-6 · SÜRE SATILMAZ / ACİLİYET YOK ───────────────────────────────
    # ── YASA-7 · SAKİNLEŞTİRME DİLİ YASAK ───────────────────────────────────
    # ── YASA-13 · REFERANS IP SÖZLÜĞÜ ───────────────────────────────────────
    hedefler = [(f"icerik{y}", m) for y, m in gorunen_metinler(veri)]
    hedefler += [(f"EN:{a}", d) for a, (d, _) in en_tablo.items()]
    hedefler += [(f"TR:{a}", d) for a, (d, _) in tr_tablo.items()]
    for yol, metin in hedefler:
        dusuk = metin.lower()
        for kelime in ACILIYET:
            if kelime in dusuk:
                ihlal("YASA-6", f"{yol} aciliyet/süre dili taşıyor: '{kelime}'")
        for kelime in SAKINLESTIRME:
            if kelime in dusuk:
                ihlal("YASA-7", f"{yol} sakinleştirme dili taşıyor: '{kelime}'")
        for kelime in IP_SOZLUGU:
            if kelime in dusuk:
                ihlal("YASA-13", f"{yol} referans IP'si taşıyor: '{kelime}'")
    if veri.get("satilir_mi") is not False:
        ihlal("YASA-6", "ağ satılabilir işaretlenmiş — ağ bir şeffaflık katmanıdır, ürün değil")

    # ── YASA-8 · RAKAM DİZEDE YASAK ─────────────────────────────────────────
    for etiket, tablo in (("EN", en_tablo), ("TR", tr_tablo)):
        for anahtar, (deger, _) in tablo.items():
            cikartilmis = YER_TUTUCU.sub("", deger)
            if re.search(r"\d", cikartilmis):
                ihlal("YASA-8", f"{etiket}:{anahtar} eşik/fiyat rakamını dizeye gömmüş: {deger[:50]}")

    # ── YASA-9 · KAZANILAN ≠ SATIN ALINAN ───────────────────────────────────
    for kapi in kapilar:
        gd = kapi.get("gorsel_dil", {})
        if gd.get("kazanilmis") != "brandGold":
            ihlal("YASA-9", f"{kapi.get('id')} kazanılmış kopyaya brandGold vermiyor")
        if gd.get("teslim_edilmis") == "brandGold" or gd.get("kilitli") == "brandGold":
            ihlal("YASA-9", f"{kapi.get('id')} brandGold'u kazanılmamış kopyaya veriyor")
    if 'case .teslimEdilmis: return tokenTeslimEdilmis' not in cekirdek.replace("  ", " "):
        if not re.search(r"case\s+\.teslimEdilmis:\s*return\s+tokenTeslimEdilmis", cekirdek):
            ihlal("YASA-9", "çekirdekte teslim edilmiş kopyanın token dalı yok/değişmiş")
    m = re.search(r'tokenTeslimEdilmis\s*=\s*"([^"]+)"', cekirdek)
    if not m or m.group(1) == "brandGold":
        ihlal("YASA-9", "çekirdek teslim edilmiş kopyayı altına boyuyor")
    m = re.search(r'tokenKazanilmis\s*=\s*"([^"]+)"', cekirdek)
    if not m or m.group(1) != "brandGold":
        ihlal("YASA-9", "çekirdek kazanılmış kopyadan brandGold'u almış")
    if veri.get("ux", {}).get("gorsel_dil_ayrimi", {}).get("kazanilmis", "").find("brandGold") < 0:
        ihlal("YASA-9", "UX sözleşmesi kazanılmışın token'ını adlandırmıyor")

    # ── YASA-10 · HAREKET ───────────────────────────────────────────────────
    hareket = veri.get("hareket", {})
    if hareket.get("durum") == "PARK-OLCUM" and hareket.get("kare_butcesi_ms") is not None:
        ihlal("YASA-10", "PARK-OLCUM hem park hem ms iddia ediyor — ikisi bir arada olamaz")
    if hareket.get("kare_butcesi_ms") is None and hareket.get("durum") != "PARK-OLCUM":
        ihlal("YASA-10", "kare bütçesi yok ama efekt park edilmemiş — ölçülmemiş maliyet eklenemez")
    for an in hareket.get("anlar", []):
        if an.get("rdl_yolu") not in RDL_YOLLARI:
            ihlal("YASA-10", f"hareket RDL dışı: {an.get('rdl_yolu')}")
        if not an.get("reduce_motion"):
            ihlal("YASA-10", f"{an.get('an')} Reduce Motion hâlini yazmıyor")
        if not an.get("yasam_dongusu"):
            ihlal("YASA-10", f"{an.get('an')} yaşam döngüsünü yazmıyor")
        cagri = an.get("cagri", "")
        if "withAnimation(" in cagri or ".easeInOut(duration:" in cagri:
            ihlal("YASA-10", f"{an.get('an')} Reduce Motion kapısını ATLIYOR: {cagri}")
    if hareket.get("repeatForever") is False and hareket.get("onDisappear_iddiasi") is not False:
        ihlal("YASA-10", "repeatForever yokken onDisappear iddia ediliyor — olmayan döngüyü "
                         "durdurma taklidi de bir yalandır")
    if hareket.get("toren_sayisi", 0) > 1:
        ihlal("YASA-10", "ekran girişi başına birden fazla tören (RDL yasa 2)")

    # ── YASA-11 · UX ────────────────────────────────────────────────────────
    ux = veri.get("ux", {})
    if float(ux.get("min_hedef_pt", 0)) < 44:
        ihlal("YASA-11", "hedef alanı 44pt altında")
    if ux.get("voiceover_trait") != "isButton":
        ihlal("YASA-11", "tap jesti VoiceOver'a DÜĞME demiyor")
    if ux.get("sahte_aciliyet") is not False or ux.get("geri_sayim") is not False:
        ihlal("YASA-11", "sahte aciliyet/geri sayım kapatılmamış")
    if not ux.get("bos_durum"):
        ihlal("YASA-11", "boş durum yazılmamış")
    if not ux.get("kilitli_okunakliligi"):
        ihlal("YASA-11", "kilitli satırın okunaklılığı sözleşmede yok — kilit gizlenemez")
    for anahtar in ("wayin.a11y.locked", "wayin.a11y.open", "wayin.a11y.hint"):
        if anahtar not in en_tablo or anahtar not in tr_tablo:
            ihlal("YASA-11", f"a11y dizesi eksik: {anahtar}")
    kilitli = en_tablo.get("wayin.a11y.locked", ("", False))[0]
    if kilitli.count("%") < 3:
        ihlal("YASA-11", "kilitli a11y satırı ad + anahtar + ilerlemeyi birden taşımıyor")
    if f"static let hedefAlaniPt: CGFloat = {int(float(ux.get('min_hedef_pt', 0)))}" not in cekirdek:
        ihlal("YASA-11", "çekirdek hedef alanını taşımıyor (sözleşme iki yerde ayrışabilir)")

    # ── YASA-12 · ZEROLAW AYNASI (ikinci sözlük yok) ────────────────────────
    zerolaw = oku(ZEROLAW)
    for kapi in kapilar:
        kaynak = kapi.get("bos_durum_kaynagi", "")
        sembol = kaynak.split(".")[-1]
        if not sembol or not re.search(rf"\b{re.escape(sembol)}\b", zerolaw):
            ihlal("YASA-12", f"{kapi.get('id')} boş durumu ZeroLaw'da yok: {kaynak}")
        else:
            sayac["ayna"] += 1
    for kelime in ("NOT YET", "DAY ONE", "UNSEALED", "UNMARKED", "UNMEASURED"):
        if kelime in cekirdek:
            ihlal("YASA-12", f"çekirdek ZeroLaw sözlüğünü KOPYALAMIŞ: {kelime}")
    for etiket, tablo in (("EN", en_tablo), ("TR", tr_tablo)):
        for anahtar, (deger, _) in tablo.items():
            if deger.strip() in ("NOT YET", "DAY ONE"):
                ihlal("YASA-12", f"{etiket}:{anahtar} ZeroLaw kelimesini dizeye kopyalamış")

    # ── YASA-14 · ÇEKİRDEK SAF ──────────────────────────────────────────────
    cekirdek_kod = yorumsuz_ts(cekirdek)   # yorum kodu taklit eder
    for jeton in CEKIRDEK_YASAK:
        if jeton in cekirdek_kod:
            ihlal("YASA-14", f"çekirdek saf değil: {jeton}")
    if "import Foundation" not in cekirdek_kod:
        ihlal("YASA-14", "çekirdek Foundation'ı bile import etmiyor")
    if re.search(r"esik\s*[:=]\s*\d|=\s*30\b", cekirdek_kod):
        ihlal("YASA-14", "çekirdek eşik/fiyat rakamı taşıyor — eşik DIŞARIDAN gelir")

    # ── YASA-15 · DİZE PARİTESİ ─────────────────────────────────────────────
    if set(en_tablo) != set(tr_tablo):
        eksik = set(en_tablo) ^ set(tr_tablo)
        ihlal("YASA-15", f"EN/TR anahtar kümeleri ayrışık: {sorted(eksik)[:5]}")
    for anahtar in veri.get("dizeler", {}).get("anahtarlar", []):
        if anahtar not in en_tablo:
            ihlal("YASA-15", f"içerikte ilan edilen dize EN'de yok: {anahtar}")
        if anahtar not in tr_tablo:
            ihlal("YASA-15", f"içerikte ilan edilen dize TR'de yok: {anahtar}")
    for anahtar, (deger, muhur) in en_tablo.items():
        if anahtar not in tr_tablo:
            continue
        tr_deger, tr_muhur = tr_tablo[anahtar]
        if muhur != tr_muhur:
            ihlal("YASA-15", f"{anahtar} [K] mührü iki dilde farklı")
        if muhur and deger != tr_deger:
            ihlal("YASA-15", f"{anahtar} [K] damgası çevrilmiş — doktrin damgası çevrilmez")
        if sorted(YER_TUTUCU.findall(deger)) != sorted(YER_TUTUCU.findall(tr_deger)):
            ihlal("YASA-15", f"{anahtar} yer tutucuları ayrışmış (canlı cihazda SIGSEGV sınıfı)")
    mantra = veri.get("mantra", {})
    if mantra.get("muhurlu_K") and en_tablo.get(mantra.get("anahtar"), ("", False))[1] is not True:
        ihlal("YASA-15", "mantra [K] ilan edilmiş ama dizede mühür yok")

    # ── YASA-16 · ANAHTAR YAZARI (decode sözleşmesi) ────────────────────────
    model = oku(IOS_BADGE_MODEL)
    govde = re.search(r"struct BadgeStatus\s*:\s*Decodable\s*\{([\s\S]*?)\n\s{4}struct ", model)
    alanlar: list[str] = []
    if govde:
        for m2 in re.finditer(r"let\s+(\w+)\s*:\s*([^\n=]+)", govde.group(1)):
            tip = m2.group(2).strip()
            if not tip.endswith("?"):
                alanlar.append(m2.group(1))
    if not alanlar:
        ihlal("YASA-16", "BadgeStatus alanları okunamadı — sözleşme ölçülemedi")
    yanit = yorumsuz_ts(oku(srv / "src/features/lfa/badge/badge.service.ts")) + \
        yorumsuz_ts(oku(srv / "src/features/lfa/lfa.controller.ts"))
    for alan in alanlar:
        if not re.search(rf"\b{re.escape(alan)}\s*:", yanit):
            ihlal("YASA-16", f"iOS opsiyonel OLMAYAN '{alan}' alanını bekliyor ama sunucu "
                             f"yanıtında YAZARI YOK — eksik anahtar TÜM yanıtı düşürür, "
                             f"ekran sessizce boş açılır")
        else:
            sayac["ayna"] += 1

    # ── YASA-17 · DERLEME (derlenmeyen kanıt değildir) ──────────────────────
    sayac["swift_iddia"] = len(re.findall(r"^\s*dogrula\(", oku(SINAV), flags=re.M))
    if sayac["swift_iddia"] < 20:
        ihlal("YASA-17", f"çekirdek sınavı yalnız {sayac['swift_iddia']} iddia taşıyor")
    with tempfile.TemporaryDirectory() as g:
        ikili = Path(g) / "sinav"
        derle = subprocess.run(
            ["xcrun", "swiftc", "-O", "-o", str(ikili), str(CEKIRDEK), str(SINAV)],
            capture_output=True, text=True,
        )
        if derle.returncode != 0:
            ihlal("YASA-17", "çekirdek DERLENMİYOR: "
                             f"{derle.stderr.strip().splitlines()[:2]}")
        else:
            kos = subprocess.run([str(ikili)], capture_output=True, text=True)
            if kos.returncode != 0:
                dusen = [s for s in kos.stdout.splitlines() if "🔴" in s]
                ihlal("YASA-17", f"çekirdek sınavı DÜŞTÜ: {dusen[:3]}")

    # ── VAKUM ───────────────────────────────────────────────────────────────
    if sayac["kapi"] == 0 or sayac["dize"] == 0 or sayac["kanal"] == 0 or sayac["ayna"] == 0:
        print("🔴 VAKUM — hiçbir kapı/dize/kanal/ayna taranmadı; yeşil bu hâlde anlamsızdır")
        return 1

    if ihlaller:
        for i in ihlaller:
            print(f"🔴 {i}")
        print(f"\n🔴 {len(ihlaller)} İHLAL")
        return 1

    print(f"✅ TEMİZ — on yedi yasa tutuyor · {sayac['kapi']} kapı · {sayac['kenar']} kenar · "
          f"{sayac['kanal']} kanal · {sayac['dize']} dize · {sayac['ayna']} ayna · "
          f"çekirdek {sayac['swift_iddia']} iddiayla KOŞTU")
    return 0


if __name__ == "__main__":
    sys.exit(main())

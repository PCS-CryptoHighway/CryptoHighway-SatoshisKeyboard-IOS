#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""THE FOOTING — içerik nöbeti (2026-09-11 · durus-hafizasi).

═══ NİYE VAR ═══════════════════════════════════════════════════════════════
Dizilim hafızası bu oyunun en kolay BOZULACAK sistemidir: bir "kolaylık
ürünü"dür ve kolaylık ürünleri satılmaya doğru kayar. Referansta tam olarak
o olmuş (30 ekranın 18'i kısmen kilitli, slot satılabilir kalem). Bu nöbet
kaymayı imkânsızlaştırır:

  · kanalsız içerik ÜRETİLMEZ ve kanal BAYRAK ARKASINDA olamaz
  · reddedilen kanal (streak · sezon · usta yaldızı · rekor defteri) geri SIZAMAZ
  · sayı UYDURULMAZ — eşik sunucudaki literalle birebir tutmalı
  · dizilim HİÇBİR ÇARPAN vermez (alan yok ⇒ doldurulamaz)
  · boş yuva MAĞAZAYA çıkmaz (tek yol: LFA'da kazan)
  · kazanılan ≠ satın alınan görsel dili (brandGold yalnız kanıt rozetinde)
  · ölçülmemiş hareket SEVK EDİLMEZ (taban kırmızı ⇒ PARK-OLCUM)
  · karanlık yüzeyin sözcüğü (STANCE / duruş) ALINMAZ

Denetlediği yüzey:
  ContentPacks/durus-hafizasi/durus-hafizasi-icerik.json   (tek gerçek kaynak)
  ContentPacks/durus-hafizasi/Footing.en.strings.pending
  ContentPacks/durus-hafizasi/Footing.tr.strings.pending
  CryptoHighway/Components/Footing/FootingCore.swift        (mühürlü)
  tools/numbers/durus_hafizasi_probe.swift                  (derlenir + koşar)

═══ ON YEDİ YASA ═══════════════════════════════════════════════════════════
 Y0  VAKUM — 0 kalem / 0 dize / 0 iddia taranmışsa yeşil YALANDIR.
 Y1  KANALSIZ İÇERİK YOK — her dizilim `_kanal_kumesi`'nden BİR kanal taşır.
 Y2  KANAL KANITI CANLI — kanalın çapası sunucu deposunda ROLÜYLE bulunur
     (`void registerIdentityMasteryTick(userId)` bir ÇAĞRI, `rankEnd: 100`
     bir TABLO SATIRI, `startLFALeaderboardRewardWorker()` bir KAYIT).
     Depo bulunamazsa yasa KIRMIZI — bakılmayan yer yeşil sayılmaz.
 Y3  KANAL BAYRAKSIZ — üretilen her kanal `bayrak: YOK` der ve bu ölçülür:
     aynı çağrı yerindeki bayraklı kardeşler (`tickQuest` · `tickSeasonXp`)
     dosyada BULUNUR (karışık blok iddiası doğrulanır), worker kaydı
     `run-worker.ts` içinde bayrak koşulu OLMADAN durur.
 Y4  REDDEDİLEN KANAL GERİ SIZMAZ — dört red gerekçesiyle defterde durur ve
     hiçbiri üretilen bir kalemin `kanal`ı değildir; `DAILY_ENABLED` /
     `SEASON_ENABLED` yalnız red bölümünde geçer.
 Y5  SAYI UYDURULMAZ — 25 ⟺ sunucu `GILD_THRESHOLD = 25`; 100 ⟺ worker
     `rankEnd: 100`; süre dayanağı 1900/3700 sunucu config'inde durur.
 Y6  KAZANILAN ≠ SATIN ALINAN — `edinim=kazanilan` ⟺ `token=brandGold`;
     `satin-alinan` edinimli kalem sayısı 0; brandGold hex FFD700 kanonu.
 Y7  SATILMAZ — her kalem `satis=satilmaz`; oyuncu metninde satış sözlüğü 0;
     çekirdekte `price/sku/purchase/StoreKit/IAP` jetonu YOK.
 Y8  ÇARPAN YOK — her kalem `guc_etkisi/skora_etkisi/stat = yok`; çekirdekte
     `multiplier/bonus/boost` alan adı YOK.
 Y9  BOŞ YUVA MAĞAZAYA ÇIKMAZ — eksik parça rotası LFA; çekirdekte
     `MissingRoute` TEK case ve `store` case'i YOK.
 Y10 SAHTE ACİLİYET YOK — geri sayım / "last chance" / "hurry" / "son şans"
     sözlüğü oyuncu DEĞERLERİNDE 0 (yorumlar ayıklanır).
 Y11 SAKİNLEŞTİRME YOK — "don't worry / no pressure / coming soon / yakında /
     merak etme" 0.
 Y12 DİL PARİTESİ + [K] — EN/TR anahtar kümeleri birebir; mantra ([K])
     değerleri AYNEN aynı; biçim jetonları anahtar başına aynı çoklu küme.
 Y13 HAREKET KAPISI — durum PARK-OLCUM ya da CANLI. İKİSİNDE DE taban
     dosyası VAR ve `BUILD:` taşır, build eşleşir. PARK-OLCUM'da sevk YOK.
     CANLI'da `sevk_emsali` ZORUNLU: kırmızı tabanın üstünde sevk yalnız
     "bu sınıf ZATEN canlı" gerekçesiyle meşrudur ve o gerekçe ÖLÇÜLÜR —
     emsal dosya açılır, satır ARANIR, bulunmazsa kırmızı;
     tasarlanan hiçbir token ham `withAnimation`/
     `easeInOut(duration` değildir; çekirdekte `withAnimation(` 0;
     `repeatForever` varsa `onDisappear` zorunlu; sevk edilen hareket YOK.
 Y14 MÜHÜR ↔ ÇAĞRI — çekirdekte "MÜHÜRLÜ — ULAŞILAMAZ" mührü ⟺ klasör dışı
     çağrı 0 (yorumlar ayıklanır). Mühür kalkıp çağıran bağlanmazsa kırmızı.
 Y15 KARANLIK SÖZCÜK ALINMAZ — oyuncu değerlerinde `stance` / `duruş` /
     `loadout` 0 isabet; ad dayanağı FIGHTARENA çakışmasını ADIYLA yazar.
 Y16 ÜÇÜNCÜ DİZİLİM VAAT EDİLMEZ — `ucuncu_dizilim.uretildi=false`, yeniden
     açılma koşulu YAZILI, ve oyuncu metninde üçüncü yuvadan söz EDİLMEZ.
 Y17 ÇEKİRDEK DERLENİR VE SINAV GEÇER — swiftc ile probe derlenir ve koşar;
     ✕ = 0, ✓ ≥ 40. Derlenmeyen kanıt kanıt DEĞİLDİR.

═══ MUTASYON KANITI (karne/durus-hafizasi/) ════════════════════════════════
  tools/numbers/durus_hafizasi_mutasyon.py — 14 mutasyon 🔴 + 3 kontrol 🟢.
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
PAKET = KOK / "ContentPacks/durus-hafizasi"
ICERIK = PAKET / "durus-hafizasi-icerik.json"
DIZELER = {
    "EN": PAKET / "Footing.en.strings.pending",
    "TR": PAKET / "Footing.tr.strings.pending",
}
CORE = KOK / "CryptoHighway/Components/Footing/FootingCore.swift"
CORE_DIZIN = CORE.parent
PROBE = KOK / "tools/numbers/durus_hafizasi_probe.swift"
KAYNAK_DIZIN = KOK / "CryptoHighway"
TABAN = KOK / "karne/perf-taban-2026-08-22/OLCUM.md"
CANLI_EN = KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings"

SUNUCU_ADAYLARI = ortak_adaylar("ev")

MUHUR_ISARETI = "MÜHÜRLÜ — ULAŞILAMAZ"

hatalar: list[str] = []
notlar: list[str] = []
sayaclar: dict[str, int] = {}


def kirmizi(yasa: str, mesaj: str) -> None:
    hatalar.append(f"{yasa}: {mesaj}")


def yesil(mesaj: str) -> None:
    notlar.append(mesaj)


# ── yardımcılar ─────────────────────────────────────────────────────────────

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from kaynak import strings_kayitlari  # noqa: E402


def swift_yorum_ayikla(metin: str) -> str:
    """Yorum kodu taklit eder: metin nöbeti önce yorumu ayıklar."""
    metin = re.sub(r"/\*.*?\*/", " ", metin, flags=re.S)
    metin = re.sub(r"//[^\n]*", " ", metin)
    return metin


def strings_degerleri(yol: Path) -> dict[str, str]:
    """Yalnız `"anahtar" = "değer";` satırlarını döndürür — yorumlar DIŞARIDA.

    Gerekçe: bu dosyaların yorum bloklarında ad kararının GEREKÇESİ yazılı ve
    orada 'STANCE' · 'duruş' · 'loadout' sözcükleri BİLEREK geçiyor. Yorumu
    ayıklamayan bir nöbet kendi gerekçesini ihlal sanardı.
    """
    ham = yol.read_text(encoding="utf-8")
    ham = re.sub(r"/\*.*?\*/", " ", ham, flags=re.S)
    # TEK KAYNAK: `strings_kayitlari` satır başına ÇİVİLİDİR, yani
    # `// "olu" = "x";` kaydını canlı saymaz. Kendi desenimiz çıpasızdı ve
    # bu depoda gerçekten 8+8 yorumlanmış kayıt var (EN/TR).
    return strings_kayitlari(ham)


def tr_kucult(metin: str) -> str:
    """Türkçe-doğru küçültme. Python `.lower()` 'I'yı 'i' yapar ve "ÇIKMAZ"
    → "çikmaz" olur; nöbet kendi kuralını göremez hâle gelirdi (2026-09-11'de
    Y9 tam bu yüzden yanlış kırmızı yandı)."""
    return metin.replace("I", "ı").replace("İ", "i").lower()


def jetonsuz(deger: str) -> str:
    """Biçim jetonlarını (`%1$d` · `%@` · `%%`) ayıklar.

    Gerekçe: `%1$d` içindeki `$` bir PARA İŞARETİ DEĞİLDİR. Ayıklamayan nöbet
    her konumlu jetonu "satış sözlüğü" sanar (2026-09-11'de altı kez yandı)."""
    return re.sub(r"%(?:\d+\$)?[@dfs]|%%", " ", deger)


def biçim_jetonlari(deger: str) -> list[str]:
    return sorted(re.findall(r"%(?:\d+\$)?[@dfs]|%%", deger))


def sunucu_koku() -> Path | None:
    for p in SUNUCU_ADAYLARI:
        if (p / "src/app.ts").exists():
            return p
    return None


def dosya_oku(p: Path) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError:
        return ""


# ── yükleme ─────────────────────────────────────────────────────────────────

if not ICERIK.exists():
    print(f"🔴 içerik dosyası yok: {ICERIK}")
    sys.exit(1)

try:
    V = json.loads(ICERIK.read_text(encoding="utf-8"))
except json.JSONDecodeError as e:
    print(f"🔴 içerik JSON bozuk: {e}")
    sys.exit(1)

DIZILIMLER = V.get("diziligler", [])
KANALLAR = V.get("_kanal_kumesi", {})
REDLER = V.get("_reddedilen_kanallar", {})
sayaclar["dizilim"] = len(DIZILIMLER)

METIN = {ad: strings_degerleri(p) for ad, p in DIZELER.items()}
sayaclar["dize_EN"] = len(METIN.get("EN", {}))
sayaclar["dize_TR"] = len(METIN.get("TR", {}))

CORE_METIN = dosya_oku(CORE)
CORE_KOD = swift_yorum_ayikla(CORE_METIN)
SUNUCU = sunucu_koku()

KANAL_ADLARI = {k for k, v in KANALLAR.items() if not k.startswith("_") and isinstance(v, dict)}

# ══ Y0 VAKUM ════════════════════════════════════════════════════════════════
if sayaclar["dizilim"] == 0:
    kirmizi("Y0", "0 dizilim tarandı — vakum; yeşil yalan olurdu")
if sayaclar["dize_EN"] == 0 or sayaclar["dize_TR"] == 0:
    kirmizi("Y0", f"dize sayacı boş: EN={sayaclar['dize_EN']} TR={sayaclar['dize_TR']}")
if not CORE_METIN:
    kirmizi("Y0", f"çekirdek okunamadı: {CORE}")
if not KANAL_ADLARI:
    kirmizi("Y0", "kanal kümesi boş — kanalsız üretim kapısı açık kalırdı")
if not hatalar:
    yesil(f"Y0 vakum: {sayaclar['dizilim']} dizilim · {sayaclar['dize_EN']}/{sayaclar['dize_TR']} dize · "
          f"{len(KANAL_ADLARI)} kanal")

# ══ Y1 KANALSIZ İÇERİK YOK ══════════════════════════════════════════════════
for d in DIZILIMLER:
    kanal = d.get("kanal")
    if not kanal:
        kirmizi("Y1", f"{d.get('kimlik')}: kanal YOK — kanalsız içerik üretilmez")
    elif kanal not in KANAL_ADLARI:
        kirmizi("Y1", f"{d.get('kimlik')}: '{kanal}' kapalı kümede yok")
if not any(h.startswith("Y1") for h in hatalar):
    yesil("Y1 her dizilim kapalı kümeden bir kanal taşıyor")

# ══ Y2 KANAL KANITI CANLI ═══════════════════════════════════════════════════
CAPALAR = {
    "omegatsu-zinciri": [
        ("src/features/lfa/lfa.socket.ts", "void registerIdentityMasteryTick(userId)"),
        ("src/features/user/item/identity-mastery.service.ts", "GILD_THRESHOLD = 25"),
    ],
    "siralama-dilimi": [
        ("src/workers/lfa-leaderboard-reward.worker.ts", "rankEnd: 100"),
        ("src/workers/lfa-leaderboard-reward.worker.ts", "export const startLFALeaderboardRewardWorker"),
        ("src/workers/run-worker.ts", "startLFALeaderboardRewardWorker()"),
    ],
}
SUBSTRAT = [
    ("prisma/schema.prisma", "@@unique([userId, gameSlug, slot])"),
    ("src/features/user/item/user.item.service.ts", "export async function equipUserItem"),
    ("src/features/user/item/user.item.service.ts", "Valid slots are 1, 2, 3."),
    ("src/features/leverage/deployment/deployment.service.ts", "KEYBOARD_ITEM_CODE = 'KEYBOARD'"),
    ("src/features/lfa/lfa.config.ts", "DECAY_WINDOW_MS: 1900"),
    ("src/features/lfa/lfa.config.ts", "OMEGATSU_PHASE_MS: 3700"),
]

if SUNUCU is None:
    kirmizi("Y2", "sunucu deposu bulunamadı — bakılmayan yer YEŞİL SAYILMAZ")
else:
    capa_sayisi = 0
    for kanal, capalar in CAPALAR.items():
        if kanal not in KANAL_ADLARI:
            kirmizi("Y2", f"'{kanal}' kapalı kümede yok ama çapası tanımlı")
            continue
        for rel, jeton in capalar:
            metin = dosya_oku(SUNUCU / rel)
            if not metin:
                kirmizi("Y2", f"{kanal}: {rel} okunamadı")
            elif jeton not in metin:
                kirmizi("Y2", f"{kanal}: `{jeton}` {rel} içinde BULUNAMADI (rol kanıtı düştü)")
            else:
                capa_sayisi += 1
    for rel, jeton in SUBSTRAT:
        metin = dosya_oku(SUNUCU / rel)
        if jeton not in metin:
            kirmizi("Y2", f"substrat çapası düştü: `{jeton}` ∉ {rel}")
        else:
            capa_sayisi += 1
    # iOS uçları
    lfa_servis = dosya_oku(KOK / "CryptoHighway/Service/BackendService/LFAService.swift")
    for jeton in ["/items/equipped/lfa", "/items/equipped/crypto"]:
        if jeton not in lfa_servis:
            kirmizi("Y2", f"iOS ucu düştü: `{jeton}` ∉ LFAService.swift")
        else:
            capa_sayisi += 1
    sayaclar["capa"] = capa_sayisi
    if capa_sayisi == 0:
        kirmizi("Y0", "0 çapa doğrulandı — vakum")
    if not any(h.startswith("Y2") for h in hatalar):
        yesil(f"Y2 {capa_sayisi} çapa sunucu/iOS deposunda ROLÜYLE bulundu")

# ══ Y3 KANAL BAYRAKSIZ ══════════════════════════════════════════════════════
for ad in KANAL_ADLARI:
    k = KANALLAR[ad]
    if k.get("bayrak") != "YOK":
        kirmizi("Y3", f"'{ad}' bayrak arkasında ({k.get('bayrak')}) — bayraklı kanal yuva taşıyamaz")
if SUNUCU is not None:
    soket = dosya_oku(SUNUCU / "src/features/lfa/lfa.socket.ts")
    # karışık blok iddiası: bayraklı kardeşler AYNI dosyada durmalı
    for kardes in ["tickQuest(userId, 'OMEGATSU_COMPLETE')", "tickSeasonXp(userId, 'OMEGATSU_COMPLETE')"]:
        if kardes not in soket:
            kirmizi("Y3", f"karışık blok iddiası çürüdü: `{kardes}` lfa.socket.ts'te yok")
    # worker kaydı bayrak koşulu olmadan durmalı
    runner = dosya_oku(SUNUCU / "src/workers/run-worker.ts")
    for satir in runner.splitlines():
        if "startLFALeaderboardRewardWorker()" in satir and satir.strip().startswith("if"):
            kirmizi("Y3", "worker kaydı bir if koşuluna sarılmış — bayraksızlık iddiası çürüdü")
if not any(h.startswith("Y3") for h in hatalar):
    yesil("Y3 üretilen iki kanal da bayraksız (karışık blok + koşulsuz kayıt doğrulandı)")

# ══ Y4 REDDEDİLEN KANAL GERİ SIZMAZ ═════════════════════════════════════════
BEKLENEN_RED = {"streak-zinciri", "sezon-ucretsiz-ray", "usta-yaldizi", "kullanici-rekor-defteri"}
red_adlari = {k for k, v in REDLER.items() if not k.startswith("_") and isinstance(v, dict)}
eksik_red = BEKLENEN_RED - red_adlari
if eksik_red:
    kirmizi("Y4", f"red defterinden düşen kanal(lar): {sorted(eksik_red)} — sessizce geri sızabilir")
for ad in red_adlari:
    if not REDLER[ad].get("red_sebebi"):
        kirmizi("Y4", f"'{ad}' red gerekçesi YOK — gerekçesiz red bir sonraki turda unutulur")
kullanilan = {d.get("kanal") for d in DIZILIMLER}
sizanlar = kullanilan & BEKLENEN_RED
if sizanlar:
    kirmizi("Y4", f"reddedilen kanal üretimde kullanılmış: {sorted(sizanlar)}")
# bayrak adları yalnız red bölümünde
# Kural ÜRETİLEN bölgeye bakar, "izin verilen bölge" listesine değil: bir
# bayrak adı `_kanal_kumesi` ya da `diziligler` içinde geçemez. Red defterinde,
# üretilmeyen üçüncü yuvada ve `_kalan`da geçmesi ZORUNLUDUR — orada geçmezse
# reddin gerekçesi kaybolur. (İlk yazım "tüm dosyada yalnız redde geçsin" diyordu
# ve kendi kalan-defterini ihlal sandı — 2026-09-11 dersi.)
URETILEN_BOLGE = json.dumps(
    {"kanallar": KANALLAR, "diziligler": DIZILIMLER}, ensure_ascii=False)
for bayrak in ["DAILY_ENABLED", "SEASON_ENABLED", "QUEST_ENABLED", "FIGHTARENA_ENABLED"]:
    if bayrak in URETILEN_BOLGE:
        kirmizi("Y4", f"`{bayrak}` ÜRETİLEN bölgede (kanal kümesi / dizilimler) geçiyor — "
                      f"bayraklı kanal yuva taşıyamaz")
if "SEASON_ENABLED" not in json.dumps(REDLER, ensure_ascii=False):
    kirmizi("Y4", "SEASON_ENABLED red defterinde ADIYLA geçmiyor — reddin gerekçesi kayboldu")
if not any(h.startswith("Y4") for h in hatalar):
    yesil(f"Y4 {len(red_adlari)} reddedilen kanal gerekçesiyle defterde, hiçbiri üretimde")

# ══ Y5 SAYI UYDURULMAZ ══════════════════════════════════════════════════════
ESIK_KANITI = {"omegatsu-zinciri": 25, "siralama-dilimi": 100}
for d in DIZILIMLER:
    kanal, esik = d.get("kanal"), d.get("esik")
    if kanal in ESIK_KANITI and esik != ESIK_KANITI[kanal]:
        kirmizi("Y5", f"{d.get('kimlik')}: eşik {esik} ≠ sunucu literali {ESIK_KANITI[kanal]}")
    if not d.get("esik_dayanagi"):
        kirmizi("Y5", f"{d.get('kimlik')}: eşik dayanağı YOK — sayı uydurulmuş sayılır")
if SUNUCU is not None:
    mastery = dosya_oku(SUNUCU / "src/features/user/item/identity-mastery.service.ts")
    m = re.search(r"GILD_THRESHOLD\s*=\s*(\d+)", mastery)
    if not m:
        kirmizi("Y5", "GILD_THRESHOLD sunucuda bulunamadı")
    elif int(m.group(1)) != 25:
        kirmizi("Y5", f"GILD_THRESHOLD sunucuda {m.group(1)} — 25 iddiası BAYAT")
    worker = dosya_oku(SUNUCU / "src/workers/lfa-leaderboard-reward.worker.ts")
    if not re.search(r"rankStart:\s*26,\s*rankEnd:\s*100", worker):
        kirmizi("Y5", "REWARD_TABLE 26-100 bandı sunucuda bulunamadı — 100 iddiası BAYAT")
if not any(h.startswith("Y5") for h in hatalar):
    yesil("Y5 iki eşik de sunucu literaliyle birebir (25 · 100)")

# ══ Y6 KAZANILAN ≠ SATIN ALINAN ═════════════════════════════════════════════
for d in DIZILIMLER:
    edinim, token = d.get("edinim"), d.get("token")
    if edinim == "kazanilan" and token != "brandGold":
        kirmizi("Y6", f"{d.get('kimlik')}: kazanılan ama token '{token}' (brandGold olmalı)")
    if edinim == "satin-alinan":
        kirmizi("Y6", f"{d.get('kimlik')}: 'satin-alinan' edinim bu sistemde YASAK")
    if token == "brandGold" and edinim != "kazanilan":
        kirmizi("Y6", f"{d.get('kimlik')}: brandGold kanıt dilidir, kazanılmayana sürülemez")
ux_ayrim = V.get("ux", {}).get("kazanilan_vs_satin_alinan", {})
if ux_ayrim.get("satin_alinan_token") != "YOK":
    kirmizi("Y6", "satın alınan token'ı tanımlanmış — bu sistemde satın alınan HİÇBİR ŞEY yok")
if ux_ayrim.get("kazanilan_hex") != "FFD700":
    kirmizi("Y6", "brandGold hex kanonu FFD700 değil")
if not any(h.startswith("Y6") for h in hatalar):
    yesil("Y6 kazanılan brandGold · satın alınan token YOK")

# ══ Y7 SATILMAZ ═════════════════════════════════════════════════════════════
for d in DIZILIMLER:
    if d.get("satis") != "satilmaz":
        kirmizi("Y7", f"{d.get('kimlik')}: satis '{d.get('satis')}'")
if V.get("satis", {}).get("durum") != "satilmaz":
    kirmizi("Y7", "sistem satış hükmü 'satilmaz' değil")
SATIS_SOZLUGU = ["buy", "purchase", "unlock for", "$", "gold", "p1x", "store",
                 "satın al", "mağaza", "fiyat", "ücret"]
for lang, sozluk in METIN.items():
    for anahtar, deger in sozluk.items():
        alt = tr_kucult(jetonsuz(deger))
        for kelime in SATIS_SOZLUGU:
            if kelime in alt:
                kirmizi("Y7", f"{lang}/{anahtar}: satış sözlüğü '{kelime}' → «{deger}»")
for jeton in ["price", "sku", "purchase", "StoreKit", "IAP", "Product("]:
    if jeton in CORE_KOD:
        kirmizi("Y7", f"çekirdekte satış jetonu `{jeton}`")
if not any(h.startswith("Y7") for h in hatalar):
    yesil("Y7 satılmaz: metinde satış sözlüğü 0, çekirdekte satış jetonu 0")

# ══ Y8 ÇARPAN YOK ═══════════════════════════════════════════════════════════
for d in DIZILIMLER:
    for alan in ["guc_etkisi", "skora_etkisi", "stat"]:
        if d.get(alan) != "yok":
            kirmizi("Y8", f"{d.get('kimlik')}: {alan}='{d.get(alan)}' — dizilim HATIRLAR, VERMEZ")
for jeton in ["multiplier", "bonus:", "boostValue", "statBonus", "powerLevel"]:
    if jeton in CORE_KOD:
        kirmizi("Y8", f"çekirdekte çarpan jetonu `{jeton}`")
if not any(h.startswith("Y8") for h in hatalar):
    yesil("Y8 hiçbir kalem güç/skor/stat vermiyor; çekirdekte çarpan alanı yok")

# ══ Y9 BOŞ YUVA MAĞAZAYA ÇIKMAZ ═════════════════════════════════════════════
eksik = V.get("ux", {}).get("bos_durum", {}).get("parca_eksik", {})
rota = tr_kucult(eksik.get("rota") or "")
if "mağaza" not in rota or "çıkmaz" not in rota:
    kirmizi("Y9", "eksik parça rotası mağazayı ADIYLA reddetmiyor")
for cta_alan in ["EN_cta", "TR_cta"]:
    cta = (eksik.get(cta_alan) or "").upper()
    if not cta:
        kirmizi("Y9", f"eksik parça {cta_alan} boş")
    elif "LFA" not in cta:
        kirmizi("Y9", f"eksik parça {cta_alan} LFA'ya çıkmıyor: «{cta}»")
if "case earnInLFA" not in CORE_KOD:
    kirmizi("Y9", "çekirdekte `.earnInLFA` yolu yok")
if re.search(r"case\s+store\b", CORE_KOD):
    kirmizi("Y9", "çekirdeğe `.store` yolu eklenmiş — boş yuva satışa çıkıyor")
route_case_sayisi = len(re.findall(r"case\s+\w+", CORE_KOD.split("public enum MissingRoute")[-1].split("}")[0])) \
    if "public enum MissingRoute" in CORE_KOD else 0
if route_case_sayisi != 1:
    kirmizi("Y9", f"MissingRoute case sayısı {route_case_sayisi} (1 olmalı)")
if not any(h.startswith("Y9") for h in hatalar):
    yesil("Y9 boş yuva LFA'da kazan yoluna çıkıyor; mağaza case'i yapısal olarak yok")

# ══ Y10 SAHTE ACİLİYET YOK ══════════════════════════════════════════════════
ACILIYET = ["last chance", "hurry", "ends in", "expires", "countdown", "only today",
            "son şans", "acele", "bitiyor", "geri sayım", "kaçırma", "sınırlı süre"]
for lang, sozluk in METIN.items():
    for anahtar, deger in sozluk.items():
        alt = tr_kucult(deger)
        for kelime in ACILIYET:
            if kelime in alt:
                kirmizi("Y10", f"{lang}/{anahtar}: sahte aciliyet '{kelime}' → «{deger}»")
_sa = (V.get("ux", {}).get("bos_durum", {}).get("yuva_kilitli", {}).get("sahte_aciliyet") or "").strip()
if not _sa.startswith("YOK"):
    kirmizi("Y10", "kilit cümlesi sahte aciliyet reddini yazmıyor")
if not any(h.startswith("Y10") for h in hatalar):
    yesil("Y10 geri sayım / son şans sözlüğü 0")

# ══ Y11 SAKİNLEŞTİRME YOK ═══════════════════════════════════════════════════
SAKINLESTIRME = ["don't worry", "dont worry", "no pressure", "take it easy",
                 "coming soon", "merak etme", "endişelenme", "yakında", "acelesi yok"]
for lang, sozluk in METIN.items():
    for anahtar, deger in sozluk.items():
        alt = tr_kucult(deger)
        for kelime in SAKINLESTIRME:
            if kelime in alt:
                kirmizi("Y11", f"{lang}/{anahtar}: sakinleştirme dili '{kelime}' → «{deger}»")
if not any(h.startswith("Y11") for h in hatalar):
    yesil("Y11 sakinleştirme sözlüğü 0 — zorluk bir MÜLKİYET KANITI")

# ══ Y12 DİL PARİTESİ + [K] ══════════════════════════════════════════════════
en, tr = METIN.get("EN", {}), METIN.get("TR", {})
if set(en) != set(tr):
    kirmizi("Y12", f"anahtar kümeleri ayrışıyor: EN−TR={sorted(set(en) - set(tr))} "
                   f"TR−EN={sorted(set(tr) - set(en))}")
mantralar = {m["anahtar"]: m["EN"] for m in V.get("metinler", {}).get("mantralar_K", [])}
if not mantralar:
    kirmizi("Y0", "mantra ([K]) kümesi boş — vakum")
for anahtar, beklenen in mantralar.items():
    if en.get(anahtar) != beklenen:
        kirmizi("Y12", f"[K] {anahtar}: EN dosyası «{en.get(anahtar)}» ≠ JSON «{beklenen}»")
    if tr.get(anahtar) != beklenen:
        kirmizi("Y12", f"[K] {anahtar}: TR çevrilmiş «{tr.get(anahtar)}» — [K] ÇEVRİLMEZ")
for anahtar in set(en) & set(tr):
    if biçim_jetonlari(en[anahtar]) != biçim_jetonlari(tr[anahtar]):
        kirmizi("Y12", f"{anahtar}: biçim jetonları ayrışıyor "
                       f"EN={biçim_jetonlari(en[anahtar])} TR={biçim_jetonlari(tr[anahtar])}")
if not any(h.startswith("Y12") for h in hatalar):
    yesil(f"Y12 {len(en)} anahtar birebir · {len(mantralar)} mantra [K] aynen · jeton paritesi tam")

# ══ Y13 HAREKET KAPISI ══════════════════════════════════════════════════════
hareket = V.get("hareket", {})
durum = hareket.get("durum")
if durum not in ("PARK-OLCUM", "CANLI"):
    kirmizi("Y13", f"hareket durumu '{durum}' — yalnız PARK-OLCUM ya da CANLI olabilir")

# Taban dosyası HER İKİ DALDA da aranır: kırmızı bir tabanın üstünde sevk
# etmek, tabanı OKUMADAN sevk etmekle aynı şey değildir.
if not TABAN.exists():
    kirmizi("Y13", f"taban dosyası yok: {TABAN}")
else:
    taban_metin = TABAN.read_text(encoding="utf-8")
    if "BUILD:" not in taban_metin:
        kirmizi("Y13", "taban dosyası BUILD: taşımıyor — hangi build'de ölçüldüğü bilinmiyor")
    m = re.search(r"BUILD:\s*(\d+)", taban_metin)
    if m and hareket.get("taban_build") != int(m.group(1)):
        kirmizi("Y13", f"taban_build {hareket.get('taban_build')} ≠ dosyadaki {m.group(1)} — BAYAT")

if durum == "PARK-OLCUM":
    if hareket.get("sevk_edilen_hareket", "").strip().upper()[:3] != "YOK":
        kirmizi("Y13", "PARK-OLCUM ama hareket sevk edilmiş görünüyor")
elif durum == "CANLI":
    # 🔴 SEVK GEREKÇESİ ÖLÇÜLÜR, OKUNMAZ (2026-09-12).
    #   Kırmızı bir tabanın üstüne hareket sevk etmenin TEK meşru gerekçesi
    #   şudur: eklenen şey yeni bir maliyet SINIFI değil, o gün ZATEN CANLI
    #   olan bir sınıfın aynısıdır. O iddia bir cümleyle kanıtlanamaz —
    #   emsal ÇAĞRI YERİ adıyla verilir ve dosyada ARANIR.
    emsaller = hareket.get("sevk_emsali", [])
    if not emsaller:
        kirmizi("Y13", "CANLI ama `sevk_emsali` yok — kırmızı tabanın üstünde "
                       "sevk, ADIYLA gösterilen canlı bir emsal ister")
    for e in emsaller:
        yol = KOK / e.get("dosya", "")
        satir = (e.get("satir") or "").strip()
        if not yol.exists():
            kirmizi("Y13", f"sevk emsali dosyası YOK: {e.get('dosya')}")
        elif satir and satir not in yol.read_text(encoding="utf-8"):
            kirmizi("Y13", f"sevk emsali ÇÜRÜMÜŞ: '{satir}' artık {e.get('dosya')} içinde yok")
    if hareket.get("sevk_edilen_hareket", "").strip().upper()[:3] == "YOK":
        kirmizi("Y13", "CANLI ama `sevk_edilen_hareket` hâlâ 'YOK' diyor — bildirim kendiyle çelişiyor")
tasarlanan = hareket.get("tasarlanan", [])
sayaclar["hareket"] = len(tasarlanan)
if not tasarlanan:
    kirmizi("Y0", "tasarlanan hareket kümesi boş — vakum (park edilecek bir şey yok)")
for h in tasarlanan:
    ad = h.get("ad")
    for zorunlu in ["reduce_motion", "yasam_dongusu"]:
        if not h.get(zorunlu):
            kirmizi("Y13", f"hareket '{ad}': {zorunlu} yazılmamış")
    if not (h.get("kare_butcesi_borcu") or "").strip():
        kirmizi("Y13", f"hareket '{ad}': kare bütçesi borcu yazılmamış")
    token = h.get("token", "")
    if "withAnimation(" in token or "easeInOut(duration" in token:
        kirmizi("Y13", f"hareket '{ad}': ham animasyon token'ı `{token}` — Reduce Motion kapısını atlar")
    # ⚠ Bayrak ALANDAN okunur, proza'dan DEĞİL: `yasam_dongusu` metni
    # "`repeatForever` YOK" diye yazınca jeton taraması kendi İNKÂRINI ihlal
    # sanıyordu (yorum kodu taklit eder — 2026-09-11 dersi).
    if h.get("repeat_forever") is None:
        kirmizi("Y13", f"hareket '{ad}': `repeat_forever` alanı yok — inkâr proza'ya bırakılamaz")
    elif h.get("repeat_forever") is True and "onDisappear" not in (h.get("yasam_dongusu") or ""):
        kirmizi("Y13", f"hareket '{ad}': repeat_forever=true ama onDisappear YOK")
    for kod_alani in ["token", "cagri_sekli"]:
        if "repeatForever" in (h.get(kod_alani) or "") and h.get("repeat_forever") is not True:
            kirmizi("Y13", f"hareket '{ad}': {kod_alani} repeatForever taşıyor ama bayrak false")
if "withAnimation(" in CORE_KOD:
    kirmizi("Y13", "çekirdekte `withAnimation(` — saf çekirdek hareket taşımaz")
if "repeatForever" in CORE_KOD:
    kirmizi("Y13", "çekirdekte `repeatForever`")
if not any(h.startswith("Y13") for h in hatalar):
    yesil(f"Y13 hareket PARK-OLCUM (taban BUILD {hareket.get('taban_build')} kırmızı) · "
          f"{len(tasarlanan)} hareket tasarlandı, 0'ı sevk edildi")

# ══ Y14 MÜHÜR ↔ ÇAĞRI ═══════════════════════════════════════════════════════
muhurlu = MUHUR_ISARETI in CORE_METIN
dis_cagri = 0
dis_ornek: list[str] = []
for swift in KAYNAK_DIZIN.rglob("*.swift"):
    if CORE_DIZIN in swift.parents or swift == CORE:
        continue
    kod = swift_yorum_ayikla(dosya_oku(swift))
    for sembol in ["FootingCore", "FootingSetPlan", "FootingGate", "FootingLayout", "FootingBerth"]:
        if re.search(rf"\b{sembol}\b", kod):
            dis_cagri += 1
            dis_ornek.append(f"{swift.relative_to(KOK)}:{sembol}")
sayaclar["taranan_swift"] = sum(1 for _ in KAYNAK_DIZIN.rglob("*.swift"))
if sayaclar["taranan_swift"] == 0:
    kirmizi("Y0", "0 swift dosyası tarandı — vakum")
if muhurlu and dis_cagri > 0:
    kirmizi("Y14", f"mühür duruyor ama {dis_cagri} dış çağrı var: {dis_ornek[:3]} — mühür BAYAT")
if not muhurlu and dis_cagri == 0:
    kirmizi("Y14", "mühür kalkmış ama çağıran bağlanmamış — ölü kapı mühürsüz")
if not any(h.startswith("Y14") for h in hatalar):
    yesil(f"Y14 mühür duruyor · {sayaclar['taranan_swift']} swift tarandı · dış çağrı 0")

# ══ Y15 KARANLIK SÖZCÜK ALINMAZ ═════════════════════════════════════════════
KARANLIK = ["stance", "duruş", "durus", "loadout", "dojo", "kata", "arena"]
for lang, sozluk in METIN.items():
    for anahtar, deger in sozluk.items():
        alt = tr_kucult(deger)
        for kelime in KARANLIK:
            if kelime in alt:
                kirmizi("Y15", f"{lang}/{anahtar}: alınmış/karanlık sözcük '{kelime}' → «{deger}»")
dayanak = json.dumps(V.get("ad_dayanagi", {}), ensure_ascii=False)
for kanit in ["fight.gate.stanceChamber", "FightArena", "activity.hero.loadout"]:
    if kanit not in dayanak:
        kirmizi("Y15", f"ad dayanağı çakışmayı adıyla yazmıyor: `{kanit}` yok")
if CANLI_EN.exists():
    canli = strings_degerleri(CANLI_EN)
    for anahtar in en:
        if anahtar in canli:
            kirmizi("Y15", f"anahtar çakışması: `{anahtar}` canlı Localizable.strings'te zaten var")
if not any(h.startswith("Y15") for h in hatalar):
    yesil("Y15 karanlık/alınmış sözcük 0 · ad dayanağı çakışmayı adıyla yazıyor · anahtar çakışması 0")

# ══ Y16 ÜÇÜNCÜ DİZİLİM VAAT EDİLMEZ ═════════════════════════════════════════
ucuncu = V.get("ucuncu_dizilim", {})
if ucuncu.get("uretildi") is not False:
    kirmizi("Y16", "üçüncü dizilim üretilmiş görünüyor — kanalı kanıtlanamıyor")
if not ucuncu.get("yeniden_acilma_kosulu"):
    kirmizi("Y16", "üçüncü dizilim için yeniden açılma koşulu yazılmamış")
if "PREMIUM" not in (ucuncu.get("asla_kosulu") or "").upper():
    kirmizi("Y16", "üçüncü dizilimin 'premium raydan ASLA' şartı yazılmamış")
if len(DIZILIMLER) != 2:
    kirmizi("Y16", f"{len(DIZILIMLER)} dizilim üretilmiş — bugün kanıtlanan kanal sayısı 2")
for lang, sozluk in METIN.items():
    for anahtar, deger in sozluk.items():
        if re.search(r"footing iii|iii\. diz|üçüncü diz", deger.lower()):
            kirmizi("Y16", f"{lang}/{anahtar}: üçüncü yuva vaat ediliyor → «{deger}»")
if not any(h.startswith("Y16") for h in hatalar):
    yesil("Y16 üçüncü dizilim üretilmedi, açılma koşulu yazılı, oyuncuya vaat edilmiyor")

# ══ Y17 ÇEKİRDEK DERLENİR VE SINAV GEÇER ════════════════════════════════════
if not PROBE.exists():
    kirmizi("Y17", f"probe yok: {PROBE}")
else:
    with tempfile.TemporaryDirectory() as td:
        ikili = Path(td) / "probe"
        derle = subprocess.run(
            ["xcrun", "swiftc", "-O", "-o", str(ikili), str(CORE), str(PROBE)],
            capture_output=True, text=True, cwd=str(KOK),
        )
        if derle.returncode != 0:
            kirmizi("Y17", "çekirdek DERLENMEDİ — derlenmeyen kanıt kanıt değildir: "
                           + (derle.stderr.strip().splitlines() or ["?"])[0])
        else:
            kos = subprocess.run([str(ikili)], capture_output=True, text=True)
            cikti = kos.stdout
            # ⚠ SONUC satırı hem ✓ hem ✕ taşır; ham sayım onu bir DÜŞÜŞ sanar.
            satirlar = [s.strip() for s in cikti.splitlines()]
            carpi = sum(1 for s in satirlar if s.startswith("✕"))
            tik = sum(1 for s in satirlar if s.startswith("✓"))
            sayaclar["iddia"] = tik
            if carpi > 0:
                for satir in satirlar:
                    if satir.startswith("✕"):
                        kirmizi("Y17", f"sınav düştü: {satir.strip()}")
            if tik < 40:
                kirmizi("Y17", f"yalnız {tik} iddia koştu (≥40 beklenir) — vakum")
            if carpi == 0 and tik >= 40:
                yesil(f"Y17 çekirdek derlendi ve koştu: {tik} ✓ · 0 ✕")

# ── karne ───────────────────────────────────────────────────────────────────
print("═" * 74)
print("THE FOOTING — içerik nöbeti (durus-hafizasi)")
print("═" * 74)
for n in notlar:
    print(f"  🟢 {n}")
if hatalar:
    print()
    for h in hatalar:
        print(f"  🔴 {h}")
    print()
    print(f"🔴 {len(hatalar)} ihlal · sayaçlar: {sayaclar}")
else:
    print()
    print(f"🟢 17 yasa YEŞİL · sayaçlar: {sayaclar}")


def main() -> int:
    """KEŞİF İMZASI — hüküm yukarıda basıldı, burada yalnız KODA çevrilir.

    🔴 NİYE DEĞİŞTİ (2026-09-12): bu dosya `sys.exit(1)` / `sys.exit(0)` ile
      bitiyordu ve `nobetler.sh`in keşif deseni (`sys.exit(main())`) ona
      uymuyordu. Sonuç: on yedi yasa diskte duruyor ve 291 nöbetin İÇİNDE
      DEĞİL. Elle koşturulunca Y13 KIRMIZI çıktı — yani bir yasa aylardır
      kırmızıydı ve kimse görmüyordu. Var olmak koşmak değildir.
    """
    return 1 if hatalar else 0


sys.exit(main())

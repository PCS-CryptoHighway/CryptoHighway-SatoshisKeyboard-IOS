#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""THE HUNT (AV DEFTERİ) — içerik nöbeti (2026-09-10 · 21.6).

═══ NİYE VAR ═══════════════════════════════════════════════════════════════
Bu hattın varoluş sebebi tek cümle: **İÇERİK KAZANIMLA GELİR** ve **KANALI
OLMAYAN İÇERİK ÜRETİLMEZ.** Av defteri bunun en keskin hâli: oyuncunun
ULAŞAMADIĞI şeyi bile bir kanala bağlar — niyet kaydedilir, mesafe hedefin
dilinde okunur, teslim noktasında havuz ilan edilen aileye yönelir. Ve
hiçbir parçası satılmaz: ne slot, ne hak, ne eğim.

Denetlediği yüzey:
  ContentPacks/av-defteri/av-defteri-icerik.json          (tek gerçek kaynak)
  ContentPacks/av-defteri/TheHunt.en.strings.pending
  ContentPacks/av-defteri/TheHunt.tr.strings.pending
  CryptoHighway/Components/LFAGame/AvDefteri/*.swift       (saf çekirdek)
  tools/av-defteri/av_defteri_cekirdek_sinav.swift         (çalışan sınav)
  sunucu deposu (ROL sorgusu) — bakılmayan yer yeşil sayılmaz

═══ ON SEKİZ YASA ══════════════════════════════════════════════════════════
 Y1  KANALSIZ İÇERİK YOK — her kalem `_kanal_kumesi`'nden BİR kanal adı taşır
     (ek kanallar da kümeden).
 Y2  KANAL KANITI CANLI — kanal adı sunucu deposunda ROLÜYLE bulunur
     (`tickQuest(userId, 'OMEGATSU_COMPLETE')` bir ÇAĞRI olarak, rastgele
     seçim satırı bir SEÇİM olarak). Varlık sorgusu kördür; rol sorgusu ısırır.
     Sunucu deposu bulunamazsa yasa KIRMIZI.
 Y3  KAZANILAN ≠ SATIN ALINAN — `edinim=kazanilan` ⟺ `token=brandGold`.
     `gercek-para` kanalı: nötr token + ÇUBUKSUZ + BİLDİRİMSİZ (madde e).
 Y4  SATILMAZ — her kalem `satis="satilmaz"`; fiyat/price/gold_bedeli/iap
     anahtarı hiçbir yerde doğmaz.
 Y5  LFA DONUK — `lfa_etkisi` altı alan "yok" + tap_zone "sıfır temas";
     daraltma yalnız `grantRewardItem`; kademe/oran/sıra değişmez; drop
     tablosu DONUK; `resolveTieredDrop` uygulama noktası OLAMAZ.
 Y6  SAHTE ACİLİYET YOK — geri sayım / "son şans" / "acele et" sözlüğü RED
     (oyuncuya görünen metin: dizeler + JSON EN/TR alanları).
     ⚠ "00:00 UTC'de kapanır" İHLAL DEĞİLDİR: rotasyon beyanıdır (anteroom emsali).
 Y7  BİLDİRİMDE SATIŞ CÜMLESİ YOK — `hunt.notify.*` ve `bildirim.EN/TR`:
     buy / gold / offer / pack / discount / subscribe / upgrade / premium …
 Y8  SAKİNLEŞTİRME DİLİ YASAK — "endişelenme / sorun değil / acelesi yok".
 Y9  DİL PARİTESİ + [K] MÜHRÜ + ANAHTAR CANLI — EN/TR anahtar kümeleri
     BİREBİR; [K] satırları iki dosyada aynı; çekirdeğin döndürdüğü her
     `hunt.*` anahtarı dizede TANIMLI (ölü anahtar ekrana ham basar).
 Y10 HAREKET KAPISI — çekirdek dizininde `withAnimation(` YASAK; `repeatForever`
     varsa `onDisappear` ZORUNLU; JSON `hareket.anlar` her anda token /
     reduce_motion / yasam_dongusu / kare_butcesi_ms / durum; ÖLÇÜLMEMİŞ
     MALİYET EKLENMEZ: durum≠PARK-OLCUM olan an "0 sürekli · 0" bütçeli olmak
     zorunda; token yalnız RDLMotion sözlüğünden ya da mevcut host; ceremony ≤1.
 Y11 UYDURMA MESAFE YOK — mesafe birimi kanal başına KAPALI: kervan→P1X ·
     tahta→places · zincir→chains (SAYIM, kalan değil) · gerçek-para→yok.
     "N seans kaldı / days left / until it drops" cümlesi YASAK; çekirdeğin
     `MesafeBirimi` sözlüğü tam olarak {P1X, places, chains}.
 Y12 EŞİK AYNASI — slot eşikleri UYDURULMAZ: JSON (316 · 25) == sunucu
     (`STREAK_LEVEL_2` · REWARD_TABLE eşya kademelerinin son `rankEnd`i) ==
     çekirdek sabitleri; slot dizesi sayıyı `%d` ile alır, elle yazmaz.
 Y13 TEK HEDEF — 3 slot; tam BİR `temel`; ötekiler yalnız `streak-seviye-2` /
     `aylik-tahta-esya-siralari`; gold/reklam/satın alma açılışı yok; hak
     günde 1 (`gunlukHakSayisi = 1`).
 Y14 TAP ZONE'A SIFIR TEMAS — çekirdek dizini Foundation-only: SwiftUI /
     UIKit / Gesture / LFAStore / Timer / TimelineView / DispatchQueue YOK.
 Y15 IP ALINMAZ — wish list / pity / banner / summon / divination / tarot /
     gacha / ex-move oyuncuya görünen metinde geçmez (`kopyalanmayanlar`
     bölümü kapsam DIŞI: orada ne ALMADIĞIMIZ yazılır).
 Y16 ÖLÜ VARIŞ YOK — `durum` PARK ile başlayan kalem `yuzey=null`; mühürlü
     ölü yüzeyler (Market.swift · SearchAndFavoritesSheet.swift) yüzey olarak
     ADLANDIRILAMAZ; uç yokken (PARK-UC) çekirdek tipleri klasör DIŞINDAN
     çağrılmaz.
 Y17 ÇEKİRDEK SINAVI — `xcrun swiftc` ile çekirdek + sınav DERLENİR ve
     ÇALIŞIR; derlenmeyen çekirdek kanıt değildir; swiftc yoksa KIRMIZI.
 Y18 UX — hedef alanı ≥44pt · VoiceOver "düğme" · boş durum metin+CTA taşır
     ve CTA satın almaya GÖTÜRMEZ.
 VAKUM — kalem / dize / swift sayımı 0 ise nöbet KIRMIZI (0/0 yeşil değildir).

═══ MUTASYON KANITI (karne/av-defteri/) ════════════════════════════════════
  tools/numbers/av_defteri_mutasyon.py — her mutasyon KENDİ yasasını kırar,
  üç KONTROL yeşil kalır; yedek DİSKE mutasyondan ÖNCE.
"""
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

KOK = Path(__file__).resolve().parents[2]
ICERIK = KOK / "ContentPacks/av-defteri/av-defteri-icerik.json"
DIZE_EN = KOK / "ContentPacks/av-defteri/TheHunt.en.strings.pending"
DIZE_TR = KOK / "ContentPacks/av-defteri/TheHunt.tr.strings.pending"
SWIFT_DIZIN = KOK / "CryptoHighway/Components/LFAGame/AvDefteri"
CEKIRDEK = SWIFT_DIZIN / "AvDefteriCekirdegi.swift"
SINAV = KOK / "tools/av-defteri/av_defteri_cekirdek_sinav.swift"
KAYNAK_DIZIN = KOK / "CryptoHighway"

SUNUCU_ADAYLARI = ortak_adaylar("ev")

# Kalem taşıyan bölümler — listeler ve tekil nesneler; hepsi `kanal` ZORUNLU.
KALEM_LISTELERI = ["mantralar", "hedef_turleri", "slotlar", "mesafe_dili"]
KALEM_NESNELERI = ["hak", "daraltma", "antrenman_satiri", "bildirim"]

# Y2 — kanal adı → (dosya, ROL deseni). Varlık değil ROL aranır.
KANAL_KANITI = {
    "omegatsu-zinciri": ("src/features/lfa/lfa.socket.ts", r"tickQuest\(\s*userId\s*,\s*['\"]OMEGATSU_COMPLETE['\"]\s*\)"),
    "gunun-ilk-zinciri": ("src/features/mission/mission.progress.service.ts", r"isFirstChainOfDay\s*:\s*boolean"),
    "siralama-dilimi": ("src/features/lfa/lfa.socket.ts", r"LFALeaderboardService\.updateRank\(\s*userId"),
    # 🔴 ROL ÇAPASI KABLOYU İZLER (2026-09-12). Teslim noktası artık DARALTILMIŞ
    #    havuzdan seçiyor (`havuz[...]`) — hedef modeli (`UserHunt`) indi ve
    #    daraltma canlı. Eski çapa `items[...]` idi ve kablo çekilince kırmızı
    #    yandı; HAKLI olarak, çünkü rolün kanıtı "rastgele seçim var" değil
    #    "SEÇİM BU NOKTADA yapılıyor"dur. Yeni çapa daha güçlü: daraltma
    #    sökülürse de kırılır.
    "tahta-teslimi": ("src/workers/lfa-leaderboard-reward.worker.ts", r"havuz\[Math\.floor\(Math\.random\(\)\s*\*\s*havuz\.length\)\]"),
    # Aylık dönemin SENİN satırınla kapanması — sayı değil OLAY. Kanalın
    # kendi bildirimi bu sembolü adlandırıyor; reçete oradan türedi.
    "tahta-muhru": ("src/features/statistics/statistics.service.ts", r"getLfaSealedRanks"),
    "kervan-ilani": ("src/features/store/item/store.item.service.ts", r"export const createStoreItem\s*="),
    "gunluk-gorev": ("src/app.ts", r"app\.use\(\s*['\"]/quests['\"]"),
    "klavye-ilk-odul": ("src/features/reward/early-user-reward.service.ts", r"EARLY_USER_REWARD_ITEMS\s*=\s*\[[^\]]*['\"]KEYBOARD['\"]"),
    "gercek-para": (None, None),   # kapı: satın alma — kanıtı Y3'ün kendisidir (çubuksuz, bildirimsiz)
    "acik-herkese": (None, None),  # kapı YOK
}

# Y12 — sunucu sabitleri (aynalar)
SERI_SABIT = ("src/features/mission/mission.progress.service.ts", r"const STREAK_LEVEL_2\s*=\s*(\d+)")
TAHTA_TABLO = ("src/workers/lfa-leaderboard-reward.worker.ts", r"rankEnd:\s*(\d+),\s*tierName:\s*\"[A-Za-z]+\",\s*level:\s*\d+,\s*consumableOnly:\s*false")

ACILIYET = [
    "last chance", "son şans", "son sans", "hurry", "acele",
    "expires", "süre doluyor", "sure doluyor", "geri sayım", "geri sayim",
    "only today", "sadece bugün", "sadece bugun", "time is running out",
    "kalan süre", "kalan sure", "don't miss", "kaçırma", "kacirma",
    "hours left", "minutes left", "saat kaldı", "dakika kaldı",
]

SAKINLESTIRME = [
    "don't worry", "dont worry", "no pressure", "take it easy",
    "it's okay", "its okay", "endişelenme", "endiselenme", "merak etme",
    "acelesi yok", "sorun değil", "sorun degil", "rahat ol", "üzülme", "uzulme",
]

# Y7 — bildirimde geçemeyecek satış sözlüğü (EN tam sözcük, TR alt-dize)
SATIS_EN = ["buy", "purchase", "gold", "offer", "pack", "discount", "subscribe",
            "subscription", "upgrade", "shop", "store", "sale", "deal", "premium", "vip"]
SATIS_TR = ["satın al", "satin al", "teklif", "paket", "indirim", "abone", "mağaza", "magaza", "gold"]

# Y11 — kalan-tahmini sözlüğü (rastgele düşüşe vaat)
KALAN_TAHMINI = ["session", "seans", "days left", "gün kaldı", "gun kaldi",
                 "until it drops", "left to drop", "düşene kadar", "dusene kadar"]

# Y15 — referans IP sözlüğü
IP_SOZLUGU = ["wish list", "wishlist", "pity", "banner", "summon", "divination",
              "tarot", "gacha", "ex-move", "fraksiyon"]

# Y10 — hareket sözlüğü
# KAZANIM ↔ SATIN ALIM ayrımı — içeriğin `token_aynasi` bölümünün aynası.
# Sunucu KAZANIM = ['brandGold'], SATIN_ALIM = ['brandMuted','surfaceNeutral'];
# iOS'ta brandMuted/surfaceNeutral yok, en yakın nötrlere eşlenir. Kazanım
# sınıfı ÜÇ değerlidir: alındı · alınabilir · bedelsiz açık. Üçü de parayla
# alınmadığı için üçü de altındır.
KAZANIM_SINIFI = {"kazanilan", "kazanilabilir", "acik"}
KAZANIM_TOKENLARI = {"brandGold"}
SATIN_ALIM_TOKENLARI = {"brandMuted", "colorTextDark"}

# Token ADLARI çıplak yazılır; `RDLMotion.` öneki bir Swift çağrısıdır,
# bir sözlük adı değil. Kapı ikisini de kabul eder (önek soyulur).
RDL_TOKENLARI = {"yok", "state", "reveal", "panel", "arrive",
                 "ceremony", "tapIn", "tapOut", "breathPeriod"}

# Y14 — çekirdek dizininde yasak jetonlar (Foundation-only)
TAP_ZONE_YASAK = ["import SwiftUI", "import UIKit", "Gesture", "onTapGesture", "LFAStore",
                  "lfaStore", "Timer", "TimelineView", "DispatchQueue", "withAnimation("]

# Y16 — mühürlü ölü yüzeyler (favori listesinin ölü kapıları)
OLU_YUZEYLER = ["Market.swift", "SearchAndFavoritesSheet.swift"]
CEKIRDEK_TIPLERI = re.compile(
    r"\b(AvDefteriAynasi|HedefTuru|AvSlotu|SlotHesabi|HakHesabi|MesafeBirimi|MesafeHesabi|"
    r"PusulaAnahtari|AileAnahtari|BildirimKurali|GorselDil)\b"
)

DIZE_DESENI = re.compile(r'^\s*(?:/\*\s*(?P<muhur>\[K\])\s*\*/\s*)?"(?P<anahtar>[^"]+)"\s*=\s*"(?P<deger>.*)"\s*;\s*$')

# Oyuncuya GÖRÜNEN JSON alanları (Y6/Y8/Y15 kapsamı) — açıklama alanları değil.
GORUNEN_ALANLAR = {"EN", "TR", "ad_EN", "ad_TR", "ad_TR_baslik", "title", "caravan", "board"}


def yorumsuz_swift(metin: str) -> str:
    """Yorum kodu taklit eder — önce blok ve satır yorumları ayıklanır."""
    metin = re.sub(r"/\*[\s\S]*?\*/", lambda m: re.sub(r"[^\n]", " ", m.group(0)), metin)
    satirlar = []
    for s in metin.splitlines():
        i = s.find("//")
        satirlar.append(s if i < 0 else s[:i])
    return "\n".join(satirlar)


def dizeleri_oku(yol: Path):
    sonuc = {}
    for satir in yol.read_text(encoding="utf-8").splitlines():
        m = DIZE_DESENI.match(satir)
        if m:
            sonuc[m.group("anahtar")] = (m.group("deger"), m.group("muhur") is not None)
    return sonuc


def kalemleri_topla(veri):
    for bolum in KALEM_LISTELERI:
        for i, kalem in enumerate(veri.get(bolum, [])):
            etiket = kalem.get("id") or kalem.get("kanal") or f"{bolum}[{i}]"
            yield bolum, etiket, kalem
    for bolum in KALEM_NESNELERI:
        kalem = veri.get(bolum)
        if isinstance(kalem, dict):
            yield bolum, bolum, kalem


def gorunen_metinler(veri):
    """(yol, metin) — yalnız oyuncuya görünen alanlar; `kopyalanmayanlar` ve
    `reddedilenler` KAPSAM DIŞI (orada ne almadığımız yazılır)."""
    def gez(dugum, yol):
        if isinstance(dugum, dict):
            for k, v in dugum.items():
                if k in ("kopyalanmayanlar", "reddedilenler", "_kanal_kumesi"):
                    continue
                if isinstance(v, str) and k in GORUNEN_ALANLAR:
                    yield f"{yol}.{k}", v
                else:
                    yield from gez(v, f"{yol}.{k}")
        elif isinstance(dugum, list):
            for i, v in enumerate(dugum):
                yield from gez(v, f"{yol}[{i}]")
    yield from gez(veri, "json")


def anahtarlari_tara(dugum, yol, bulunan):
    if isinstance(dugum, dict):
        for k, v in dugum.items():
            bulunan.append((f"{yol}.{k}", k))
            anahtarlari_tara(v, f"{yol}.{k}", bulunan)
    elif isinstance(dugum, list):
        for i, v in enumerate(dugum):
            anahtarlari_tara(v, f"{yol}[{i}]", bulunan)


def sunucu_koku():
    return [p for p in SUNUCU_ADAYLARI if (p / "src/app.ts").exists()]


def kosu():
    ihlaller = []
    if not ICERIK.exists():
        return [f"Y0 · içerik dosyası YOK: {ICERIK}"], {}
    veri = json.loads(ICERIK.read_text(encoding="utf-8"))
    kanal_kumesi = {k for k in veri.get("_kanal_kumesi", {}) if k != "aciklama"}
    sayac = {"kalem": 0, "dize": 0, "swift": 0, "sunucu": "—"}

    # ── Y1 · KANALSIZ İÇERİK YOK ────────────────────────────────────────
    for bolum, etiket, kalem in kalemleri_topla(veri):
        sayac["kalem"] += 1
        kanal = kalem.get("kanal")
        if not kanal:
            ihlaller.append(f"Y1 · {bolum}/{etiket}: `kanal` YOK — kanalsız içerik üretilmez")
        elif kanal not in kanal_kumesi:
            ihlaller.append(f"Y1 · {bolum}/{etiket}: `kanal`='{kanal}' kapalı kümede YOK")
        for ek in kalem.get("kanallar_ek", []) or []:
            if ek not in kanal_kumesi:
                ihlaller.append(f"Y1 · {bolum}/{etiket}: ek kanal '{ek}' kapalı kümede YOK")

    # ── Y2 · KANAL KANITI CANLI (ROL sorgusu, çok-aday) ─────────────────
    adaylar = sunucu_koku()
    if not adaylar:
        ihlaller.append("Y2 · sunucu deposu BULUNAMADI — kanal kanıtı OKUNAMADI. Bakılmayan yer yeşil sayılmaz.")
        secilen = None
    else:
        def aday_ihlalleri(kok):
            bulunan = []
            for kanal in sorted(kanal_kumesi):
                if kanal not in KANAL_KANITI:
                    bulunan.append(f"Y2 · '{kanal}' kanalının kanıt reçetesi YOK")
                    continue
                dosya, desen = KANAL_KANITI[kanal]
                if dosya is None:
                    continue
                hedef = kok / dosya
                if not hedef.exists():
                    bulunan.append(f"Y2 · '{kanal}': kanıt dosyası yok — {dosya}")
                    continue
                if not re.search(desen, hedef.read_text(encoding="utf-8", errors="replace")):
                    bulunan.append(f"Y2 · '{kanal}': ROL bulunamadı — {dosya} içinde /{desen}/")
            return bulunan
        sonuclar = [(kok, aday_ihlalleri(kok)) for kok in adaylar]
        secilen, en_az = min(sonuclar, key=lambda t: len(t[1]))
        sayac["sunucu"] = secilen.name   # klasör adı: çıktı (ve karne) kişisel yol taşımaz
        ihlaller.extend(en_az)

    # ── Y3 · KAZANILAN ≠ SATIN ALINAN ───────────────────────────────────
    for bolum, etiket, kalem in kalemleri_topla(veri):
        edinim, token, kanal = kalem.get("edinim"), kalem.get("token"), kalem.get("kanal")
        if edinim is None and token is None:
            continue
        # KAZANIM SINIFI üç değerlidir, bir değil: `kazanilan` (alındı),
        # `kazanilabilir` (kazanılır, henüz alınmadı), `acik` (bedelsiz ve
        # herkese). Üçü de ALTINDIR çünkü üçü de para ile alınmaz. Karşı
        # taraf tek: `satin-alinan`. Tek kelimeye bakan eski yasa, kilitli
        # bir relic'i "satın alınmış" sanıyordu.
        if (edinim in KAZANIM_SINIFI) != (token in KAZANIM_TOKENLARI):
            ihlaller.append(f"Y3 · {bolum}/{etiket}: edinim='{edinim}' ↔ token='{token}' — kazanım sınıfı ⟺ {sorted(KAZANIM_TOKENLARI)}")
        if kanal == "gercek-para":
            if token not in SATIN_ALIM_TOKENLARI or edinim != "satin-alinan":
                ihlaller.append(f"Y3 · {bolum}/{etiket}: gercek-para kanalı {sorted(SATIN_ALIM_TOKENLARI)} token + satin-alinan edinim ister")
            if kalem.get("ilerleme_cubugu") is not False or kalem.get("hatirlatma") is not False:
                ihlaller.append(f"Y3 · {bolum}/{etiket}: gercek-para kanalı ÇUBUK/HATIRLATMA alamaz (madde e)")
            if kalem.get("dil") not in (None, "NAKIT"):
                ihlaller.append(f"Y3 · {bolum}/{etiket}: gercek-para kanalına mesafe dili yazılamaz ('{kalem.get('dil')}')")
    gd = veri.get("gorsel_dil", {})
    if gd.get("kazanilan") != "brandGold":
        ihlaller.append(f"Y3 · gorsel_dil.kazanilan='{gd.get('kazanilan')}' — brandGold olmalı")
    for alan in ("satin_alinan", "notr_cizgi"):
        if gd.get(alan) == "brandGold":
            ihlaller.append(f"Y3 · gorsel_dil.{alan} brandGold OLAMAZ — kazanılanla aynı dili konuşur")
    ta = veri.get("token_aynasi", {})
    if set(ta.get("kazanim_ios") or []) != KAZANIM_TOKENLARI:
        ihlaller.append(f"Y3 · token_aynasi.kazanim_ios={ta.get('kazanim_ios')} ≠ {sorted(KAZANIM_TOKENLARI)}")
    if set(ta.get("satin_alim_ios") or []) != SATIN_ALIM_TOKENLARI:
        ihlaller.append(f"Y3 · token_aynasi.satin_alim_ios={ta.get('satin_alim_ios')} ≠ {sorted(SATIN_ALIM_TOKENLARI)}")

    # ── Y4 · SATILMAZ ───────────────────────────────────────────────────
    for bolum, etiket, kalem in kalemleri_topla(veri):
        if kalem.get("satis") != "satilmaz":
            ihlaller.append(f"Y4 · {bolum}/{etiket}: `satis` 'satilmaz' DEĞİL ('{kalem.get('satis')}')")
    for k, v in (veri.get("satis") or {}).items():
        if k != "not" and v not in ("satilmaz", "yok"):
            ihlaller.append(f"Y4 · satis.{k}='{v}' — satılmaz/yok olmalı")
    bulunan = []
    anahtarlari_tara(veri, "json", bulunan)
    for yol, k in bulunan:
        kk = k.lower()
        if kk in ("fiyat", "price", "gold_bedeli", "fiyat_gold", "usd", "iap", "fiyat_usd", "bedel_gold"):
            ihlaller.append(f"Y4 · {yol}: fiyat anahtarı doğdu — bu sistemde satılık şey yok")

    # ── Y5 · LFA DONUK ──────────────────────────────────────────────────
    lfa = veri.get("lfa_etkisi", {})
    for alan in ("combo", "drop", "tier", "siralama", "quantum", "pasif"):
        if lfa.get(alan) != "yok":
            ihlaller.append(f"Y5 · lfa_etkisi.{alan}='{lfa.get(alan)}' — LFA'ya etki 'yok' olmak zorunda")
    if lfa.get("tap_zone") != "sıfır temas":
        ihlaller.append("Y5 · lfa_etkisi.tap_zone 'sıfır temas' değil")
    d = veri.get("daraltma", {})
    # Alan adları SUNUCUDAN gelir (`src/content/av-defteri/av-defteri.icerik.ts`):
    # `noktaSembolu` · `kademeDegistirir` · … Nöbetin ilk yazımı bunları
    # snake_case uydurmuştu ve her biri None okunup kırmızı yanıyordu.
    if d.get("noktaSembolu") != "grantRewardItem":
        ihlaller.append(f"Y5 · daraltma.noktaSembolu='{d.get('noktaSembolu')}' — yalnız grantRewardItem")
    for alan in ("kademeDegistirir", "seviyeDegistirir", "siraDegistirir", "dususOraniDegistirir"):
        if d.get(alan) is not False:
            ihlaller.append(f"Y5 · daraltma.{alan}={d.get(alan)} — kademe/seviye/sıra/oran DEĞİŞMEZ")
    if d.get("drop_tablosu") != "DONUK":
        ihlaller.append("Y5 · daraltma.drop_tablosu 'DONUK' değil")
    if "DOKUNULMAZ" not in str(d.get("ikinci_havuz", "")) or "resolveTieredDrop" not in str(d.get("ikinci_havuz", "")):
        ihlaller.append("Y5 · daraltma.ikinci_havuz resolveTieredDrop'u DOKUNULMAZ diye adlandırmalı")

    # ── Y6 / Y8 / Y15 · oyuncuya görünen metin sözlükleri ───────────────
    en = dizeleri_oku(DIZE_EN) if DIZE_EN.exists() else {}
    tr = dizeleri_oku(DIZE_TR) if DIZE_TR.exists() else {}
    sayac["dize"] = len(en) + len(tr)
    metinler = [(f"EN/{k}", v[0]) for k, v in en.items()] + [(f"TR/{k}", v[0]) for k, v in tr.items()]
    metinler += list(gorunen_metinler(veri))
    for yol, metin in metinler:
        kucuk = metin.lower()
        for jeton in ACILIYET:
            if jeton in kucuk:
                ihlaller.append(f"Y6 · {yol}: sahte aciliyet sözlüğü — '{jeton}'")
        for jeton in SAKINLESTIRME:
            if jeton in kucuk:
                ihlaller.append(f"Y8 · {yol}: sakinleştirme dili — '{jeton}'")
        for jeton in IP_SOZLUGU:
            if jeton in kucuk:
                ihlaller.append(f"Y15 · {yol}: referans IP — '{jeton}'")
        for jeton in KALAN_TAHMINI:
            if jeton in kucuk:
                ihlaller.append(f"Y11 · {yol}: kalan-tahmini cümlesi — '{jeton}' (rastgele düşüşe vaat)")

    # ── Y7 · BİLDİRİMDE SATIŞ CÜMLESİ YOK ───────────────────────────────
    bildirim_metinleri = [(f"EN/{k}", v[0]) for k, v in en.items() if k.startswith("hunt.notify.")]
    bildirim_metinleri += [(f"TR/{k}", v[0]) for k, v in tr.items() if k.startswith("hunt.notify.")]
    # Bildirim bölümünün adı `menzil` — "menzile girdi" haberini o taşıyor.
    b = veri.get("menzil", {})
    for dil in ("EN", "TR"):
        for k, v in (b.get(dil) or {}).items():
            bildirim_metinleri.append((f"json.menzil.{dil}.{k}", v))
    if not bildirim_metinleri:
        ihlaller.append("Y7 · bildirim metni YOK — menzil haberi tanımsız (0/0 yeşil değildir)")
    for yol, metin in bildirim_metinleri:
        kucuk = metin.lower()
        for w in SATIS_EN:
            if re.search(rf"\b{re.escape(w)}\b", kucuk):
                ihlaller.append(f"Y7 · {yol}: bildirimde satış cümlesi — '{w}'")
        for w in SATIS_TR:
            if w in kucuk:
                ihlaller.append(f"Y7 · {yol}: bildirimde satış cümlesi — '{w}'")
    # DAVRANIŞ sınavı, metin sınavı değil: "YASAK" yazan bir cümle aramak
    # kapıyı bir yazım denetçisine indirger. Yasanın kendisi üç bool + bir
    # konu adıdır ve üçü de sunucu bildiriminin aynasıdır.
    if b.get("satisCumlesi") is not False:
        ihlaller.append(f"Y7 · menzil.satisCumlesi={b.get('satisCumlesi')} — bildirimde satış cümlesi YASAK")
    if b.get("butonVar") is not False:
        ihlaller.append(f"Y7 · menzil.butonVar={b.get('butonVar')} — bildirimde satın alma düğmesi YASAK")
    if b.get("tekBildirim") is not True:
        ihlaller.append(f"Y7 · menzil.tekBildirim={b.get('tekBildirim')} — bir hedef için ömür boyu EN FAZLA bir haber")
    if b.get("konu") != "SYSTEM" or b.get("yasakKonu") != "MARKETING":
        ihlaller.append(f"Y7 · menzil konusu '{b.get('konu')}' / yasak '{b.get('yasakKonu')}' — SYSTEM olmalı, MARKETING asla")
    oran = b.get("kalanOran")
    if not isinstance(oran, (int, float)) or not (0 < oran <= 0.25):
        ihlaller.append(f"Y7 · menzil.kalanOran={oran} — İLAN EDİLMİŞ sabit bir eşik olmalı (0 < oran ≤ 0.25)")

    # ── Y9 · DİL PARİTESİ + [K] + ANAHTAR CANLI ─────────────────────────
    if not en or not tr:
        ihlaller.append("Y9 · EN/TR dize dosyası OKUNAMADI ya da BOŞ")
    else:
        for k in sorted(set(en) - set(tr)):
            ihlaller.append(f"Y9 · TR'de EKSİK anahtar: {k}")
        for k in sorted(set(tr) - set(en)):
            ihlaller.append(f"Y9 · EN'de EKSİK anahtar: {k}")
        for k in sorted(set(en) & set(tr)):
            en_deger, en_muhur = en[k]
            tr_deger, tr_muhur = tr[k]
            if en_muhur != tr_muhur:
                ihlaller.append(f"Y9 · [K] mührü tek dosyada: {k}")
            elif en_muhur and en_deger != tr_deger:
                ihlaller.append(f"Y9 · [K] damgası TR'de değişmiş: {k}")
            if not k.startswith("hunt."):
                ihlaller.append(f"Y9 · anahtar öneki 'hunt.' değil: {k}")
        muhurlu = [k for k, v in en.items() if v[1]]
        if len(muhurlu) < 2:
            ihlaller.append("Y9 · [K] doktrin damgası en az 2 olmalı (mantralar EN kanonik)")
        for m in veri.get("mantralar", []):
            mid = m.get("id")
            # PARK edilmiş mantranın YÜZEYİ yoktur; yüzeyi olmayan kalemden
            # canlı dize beklemek kapıyı yalancı yapar (yüzeysiz dize ölü
            # dizedir ve `strings_doctor` onu ayrı sayar). Park bittiğinde
            # kalem `durum` alanını değiştirir ve bu yasa kendiliğinden
            # devreye girer — muafiyet KALICI DEĞİL, DURUMA bağlıdır.
            if str(m.get("durum", "")).startswith("PARK"):
                if m.get("yuzey"):
                    ihlaller.append(f"Y9 · mantra '{mid}' PARK ama `yuzey` dolu — ölü varış")
                continue
            if mid not in en or not en[mid][1] or en[mid][0] != m.get("EN"):
                ihlaller.append(f"Y9 · mantra '{mid}' EN dizesinde [K] ile BİREBİR yok")
        if CEKIRDEK.exists():
            kod = yorumsuz_swift(CEKIRDEK.read_text(encoding="utf-8"))
            for k in sorted(set(re.findall(r'"(hunt\.[A-Za-z0-9_.]+)"', kod))):
                if k not in en:
                    ihlaller.append(f"Y9 · çekirdek '{k}' döndürüyor ama EN dizesinde TANIMSIZ (ham anahtar ekrana basar)")

    # ── Y10 · HAREKET KAPISI ────────────────────────────────────────────
    swift_dosyalari = sorted(SWIFT_DIZIN.glob("*.swift")) if SWIFT_DIZIN.exists() else []
    sayac["swift"] = len(swift_dosyalari)
    for yol in swift_dosyalari:
        kod = yorumsuz_swift(yol.read_text(encoding="utf-8"))
        if "withAnimation(" in kod:
            ihlaller.append(f"Y10 · {yol.name}: doğrudan withAnimation( — Reduce Motion kapısını atlar")
        if "repeatForever" in kod and "onDisappear" not in kod:
            ihlaller.append(f"Y10 · {yol.name}: repeatForever var, onDisappear YOK")
    h = veri.get("hareket", {})
    anlar = h.get("anlar", [])
    if not anlar:
        ihlaller.append("Y10 · hareket.anlar BOŞ — hareket sözleşmesi yazılmamış")
    toren = 0
    for an in anlar:
        ad = an.get("an", "?")
        for alan in ("token", "reduce_motion", "yasam_dongusu", "kare_butcesi", "durum"):
            if alan not in an or an[alan] in ("", None):
                ihlaller.append(f"Y10 · hareket/{ad}: `{alan}` YOK")
        # Token ÇIPLAK yazılır (`state`), `RDLMotion.` önekiyle değil — kayıt
        # bir SÖZLÜK ADIDIR, bir Swift çağrısı değil. İki yazım da kabul
        # edilir ki sunucu aynası hangi biçimi yazarsa yazsın kapı çalışsın.
        token = str(an.get("token", "")).replace("RDLMotion.", "")
        if token not in RDL_TOKENLARI and not token.startswith("mevcut host"):
            ihlaller.append(f"Y10 · hareket/{ad}: token '{token}' RDLMotion sözlüğünde değil")
        # Reduce Motion kapısı: `honest` ya da açıkça kapısız olduğu yazılı.
        if an.get("kapi") not in ("honest", "akici", "yok", None):
            ihlaller.append(f"Y10 · hareket/{ad}: kapı '{an.get('kapi')}' — honest/akici dışı")
        if an.get("repeatForever") and not an.get("onDisappear"):
            ihlaller.append(f"Y10 · hareket/{ad}: repeatForever var, onDisappear YOK")
        # SÜREKLİ MALİYET YASAĞI: bütçe cümlesi "0 sürekli" demek ZORUNDA.
        # Eski yasa cümlenin BAŞINDA arıyordu; gerçek bildirimlerde gerekçe
        # önce, ölçü sonra geliyor. Aranan şey bir cümle başı değil bir
        # TAAHHÜTTÜR — nerede durduğu değil, VAR OLUP OLMADIĞI önemli.
        butce = str(an.get("kare_butcesi", ""))
        if an.get("durum") != "PARK-OLCUM" and "0 sürekli" not in butce:
            ihlaller.append(f"Y10 · hareket/{ad}: durum='{an.get('durum')}' ama bütçe '0 sürekli' demiyor — ÖLÇÜLMEMİŞ MALİYET EKLENMEZ")
        if not str(an.get("reduce_motion", "")).strip():
            ihlaller.append(f"Y10 · hareket/{ad}: Reduce Motion hâli boş")
        if token == "ceremony" and an.get("durum") != "PARK-OLCUM":
            toren += 1
    if toren > 1:
        ihlaller.append(f"Y10 · ekran girişinde {toren} ceremony — en fazla 1")
    if "kare_butcesi_dayanak" not in h or "OLCUM.md" not in str(h.get("kare_butcesi_dayanak", "")):
        ihlaller.append("Y10 · hareket.kare_butcesi_dayanak taban ölçümünü (OLCUM.md) adlandırmalı")

    # ── Y11 · UYDURMA MESAFE YOK ────────────────────────────────────────
    # Mesafe dili AYRI bir bölümde değil, her hedef türünün `dil` alanında
    # yaşar — ve kapalı küme odur. Eski yasa olmayan bir `mesafe_dili`
    # bölümünü arıyor, boş bulunca "birimi yazılmamış" diyordu: bakılmayan
    # yeri dolu sanmak, vakumun ters yüzü.
    MESAFE_DILI = {"KADEME", "P1X", "GOLD", "SIRA", "SEANS", "NAKIT"}
    turler = veri.get("hedef_turleri", [])
    if not turler:
        ihlaller.append("Y11 · hedef_turleri BOŞ — mesafe dili ölçülemez (vakum)")
    gorulen_dil = set()
    for t in turler:
        dil = t.get("dil")
        gorulen_dil.add(dil)
        if dil not in MESAFE_DILI:
            ihlaller.append(f"Y11 · hedef_turleri/{t.get('id')}: dil '{dil}' kapalı küme dışı")
        if not str(t.get("mesafe_hesabi", "")).strip():
            ihlaller.append(f"Y11 · hedef_turleri/{t.get('id')}: `mesafe_hesabi` YOK — uydurulmuş mesafe")
        # NAKIT tek istisna: gerçek para kanalının mesafesi ANLATILMAZ.
        if dil == "NAKIT" and t.get("kanal") != "gercek-para":
            ihlaller.append(f"Y11 · hedef_turleri/{t.get('id')}: NAKIT dili yalnız gercek-para kanalına aittir")
    eksik = MESAFE_DILI - gorulen_dil
    if eksik:
        ihlaller.append(f"Y11 · mesafe dili kullanılmayan kayıt(lar): {sorted(eksik)} — kapalı küme ÖLÜ üye taşımaz")
    if CEKIRDEK.exists():
        kod = yorumsuz_swift(CEKIRDEK.read_text(encoding="utf-8"))
        # `: String, CaseIterable {` de geçerli bir bildirimdir — desen
        # yalnız `: String {` görüyordu ve var olan sözlüğü YOK sanıyordu.
        m = re.search(r"enum MesafeDili\s*:\s*String[^{]*\{([^}]*)\}", kod)
        if not m:
            ihlaller.append("Y11 · çekirdekte MesafeDili sözlüğü YOK")
        else:
            ham = set(re.findall(r'case\s+\w+\s*=\s*"([^"]+)"', m.group(1)))
            if ham != MESAFE_DILI:
                ihlaller.append(f"Y11 · çekirdek MesafeDili {sorted(ham)} ≠ içerik {sorted(MESAFE_DILI)}")

    # ── Y12 · EŞİK AYNASI ───────────────────────────────────────────────
    # Eşik SLOTTA değil ANAHTARDA yaşar: bir slot iki anahtarla da açılabilir
    # ("HERHANGI"), o yüzden eşik anahtarın özelliğidir. Nöbetin ilk yazımı
    # tek-eşikli bir slot varsayıyordu ve `slot['seri']` diye hiç var olmayan
    # bir kimliği arıyordu — None ≠ 316 çıkınca da kırmızı yanıyordu.
    anahtar = {a.get("id"): a for a in veri.get("slot_anahtarlari", [])}
    if secilen is not None:
        seri_dosya = secilen / SERI_SABIT[0]
        tahta_dosya = secilen / TAHTA_TABLO[0]
        sm = re.search(SERI_SABIT[1], seri_dosya.read_text(encoding="utf-8", errors="replace")) if seri_dosya.exists() else None
        if not sm:
            ihlaller.append("Y12 · sunucuda STREAK_LEVEL_2 OKUNAMADI")
        else:
            sunucu_seri = int(sm.group(1))
            if anahtar.get("SERI", {}).get("esik") != sunucu_seri:
                ihlaller.append(f"Y12 · slot_anahtarlari/SERI.esik={anahtar.get('SERI', {}).get('esik')} ≠ sunucu STREAK_LEVEL_2={sunucu_seri}")
            if anahtar.get("SERI", {}).get("esik_sembolu") != "STREAK_LEVEL_2":
                ihlaller.append("Y12 · slot_anahtarlari/SERI eşiğinin SEMBOLÜNÜ adlandırmalı (sayı tek başına çürür)")
            if CEKIRDEK.exists():
                cm = re.search(r"seriSeviye2Gun\s*=\s*(\d+)", yorumsuz_swift(CEKIRDEK.read_text(encoding="utf-8")))
                if not cm or int(cm.group(1)) != sunucu_seri:
                    ihlaller.append(f"Y12 · çekirdek seriSeviye2Gun ≠ sunucu {sunucu_seri}")
        tm = re.findall(TAHTA_TABLO[1], tahta_dosya.read_text(encoding="utf-8", errors="replace")) if tahta_dosya.exists() else []
        if not tm:
            ihlaller.append("Y12 · sunucuda REWARD_TABLE eşya kademeleri OKUNAMADI")
        else:
            sunucu_tahta = max(int(x) for x in tm)
            if anahtar.get("TAHTA", {}).get("esik") != sunucu_tahta:
                ihlaller.append(f"Y12 · slot_anahtarlari/TAHTA.esik={anahtar.get('TAHTA', {}).get('esik')} ≠ sunucu eşya kademesi son rankEnd={sunucu_tahta}")
            if not str(anahtar.get("TAHTA", {}).get("esik_sembolu") or "").strip():
                ihlaller.append("Y12 · slot_anahtarlari/TAHTA eşiğinin SEMBOLÜNÜ adlandırmalı (sayı tek başına çürür)")
            if CEKIRDEK.exists():
                cm = re.search(r"tahtaEsyaSiraTavani\s*=\s*(\d+)", yorumsuz_swift(CEKIRDEK.read_text(encoding="utf-8")))
                if not cm or int(cm.group(1)) != sunucu_tahta:
                    ihlaller.append(f"Y12 · çekirdek tahtaEsyaSiraTavani ≠ sunucu {sunucu_tahta}")
    for k in ("hunt.slot.streak.opens", "hunt.slot.board.opens"):
        if k in en and "%d" not in en[k][0]:
            ihlaller.append(f"Y12 · EN/{k}: eşik %d ile alınmalı, elle yazılmaz")
        if k in en and re.search(r"\b(316|25)\b", en[k][0]):
            ihlaller.append(f"Y12 · EN/{k}: eşik sayısı dizeye ELLE yazılmış")

    # ── Y13 · TEK HEDEF ─────────────────────────────────────────────────
    slotlar = veri.get("slotlar", [])
    if len(slotlar) != 3:
        ihlaller.append(f"Y13 · slot sayısı {len(slotlar)} — tam 3 (temel + seri + tahta)")
    # TEK HEDEF: gün 1'de bedelsiz açık olan tam bir slot vardır. Ötekiler
    # ANAHTARLA açılır; anahtarın kipi "HERHANGI" (biri yeter) ya da "HEPSI"
    # (ikisi de) olabilir — bu, eski nöbetin tek-eşikli modeline sığmayan
    # gerçek tasarımdır.
    acik = [s for s in slotlar if s.get("kip") == "ACIK"]
    if len(acik) != 1:
        ihlaller.append(f"Y13 · 'ACIK' kipli slot sayısı {len(acik)} — tam 1 (TEK hedef)")
    for s in slotlar:
        kip = str(s.get("kip", ""))
        if kip not in ("ACIK", "HERHANGI", "HEPSI"):
            ihlaller.append(f"Y13 · slotlar/{s.get('id')}: kip '{kip}' — yalnız ACIK / HERHANGI / HEPSI")
        anahtarlari = s.get("anahtarlar") or []
        if kip == "ACIK" and anahtarlari:
            ihlaller.append(f"Y13 · slotlar/{s.get('id')}: ACIK slot anahtar taşıyamaz ({anahtarlari})")
        if kip != "ACIK" and not anahtarlari:
            ihlaller.append(f"Y13 · slotlar/{s.get('id')}: kilitli slotun anahtarı YOK — neyle açıldığı söylenmiyor")
        for a in anahtarlari:
            if a not in anahtar:
                ihlaller.append(f"Y13 · slotlar/{s.get('id')}: '{a}' anahtarı slot_anahtarlari'nda TANIMSIZ")
        # Açılış PARAYA bağlanamaz — ne slotun kendisinde ne anahtarında.
        govde = json.dumps({"s": s, "a": [anahtar.get(x) for x in anahtarlari]}, ensure_ascii=False).lower()
        for kotu in ("satın al", "satin al", "purchase", "iap", "reklam izle"):
            if kotu in govde:
                ihlaller.append(f"Y13 · slotlar/{s.get('id')}: açılış satın almaya bağlı — '{kotu}'")
    hak = veri.get("hak", {})
    if hak.get("gunlukAdet") != 1:
        ihlaller.append(f"Y13 · hak.gunlukAdet={hak.get('gunlukAdet')} — günde 1")
    if hak.get("satinAlinabilir") is not False:
        ihlaller.append(f"Y13 · hak.satinAlinabilir={hak.get('satinAlinabilir')} — hak SATILMAZ")
    if hak.get("ikinciKaynak") is not None:
        ihlaller.append(f"Y13 · hak.ikinciKaynak='{hak.get('ikinciKaynak')}' — ikinci bir hak musluğu YOK")
    if not str(hak.get("yenilenme", "")).startswith("günde 1"):
        ihlaller.append("Y13 · hak.yenilenme 'günde 1' ile başlamalı")
    if CEKIRDEK.exists():
        cm = re.search(r"gunlukHakSayisi\s*=\s*(\d+)", yorumsuz_swift(CEKIRDEK.read_text(encoding="utf-8")))
        if not cm or int(cm.group(1)) != 1:
            ihlaller.append("Y13 · çekirdek gunlukHakSayisi ≠ 1")

    # ── Y14 · TAP ZONE'A SIFIR TEMAS (Foundation-only çekirdek) ─────────
    for yol in swift_dosyalari:
        kod = yorumsuz_swift(yol.read_text(encoding="utf-8"))
        for jeton in TAP_ZONE_YASAK:
            if jeton in kod:
                ihlaller.append(f"Y14 · {yol.name}: '{jeton}' — çekirdek Foundation-only, LFA'ya sıfır temas")
        if "import Foundation" not in kod:
            ihlaller.append(f"Y14 · {yol.name}: import Foundation yok — dosya çekirdek şeklinde değil")

    # ── Y16 · ÖLÜ VARIŞ YOK ─────────────────────────────────────────────
    def park_gez(dugum, yol):
        if isinstance(dugum, dict):
            durum = str(dugum.get("durum", ""))
            if durum.startswith("PARK") and "yuzey" in dugum and dugum.get("yuzey") is not None:
                ihlaller.append(f"Y16 · {yol}: PARK edilmiş kalem yüzeye bağlı ('{dugum.get('yuzey')}') — ölü varış")
            for k, v in dugum.items():
                if k in ("yuzey", "yuzey_hareket", "okuma_yuzeyi", "hareket_yuzeyleri", "yuzey_plani"):
                    for olu in OLU_YUZEYLER:
                        if olu in json.dumps(v, ensure_ascii=False):
                            ihlaller.append(f"Y16 · {yol}.{k}: mühürlü ölü yüzey '{olu}' yüzey diye adlandırılmış")
                park_gez(v, f"{yol}.{k}")
        elif isinstance(dugum, list):
            for i, v in enumerate(dugum):
                park_gez(v, f"{yol}[{i}]")
    park_gez({k: v for k, v in veri.items() if k not in ("kopyalanmayanlar", "reddedilenler", "kalan")}, "json")
    uc_yok = "PARK-UC" in str(veri.get("durum", ""))
    dis_cagri = 0
    for yol in KAYNAK_DIZIN.rglob("*.swift"):
        if SWIFT_DIZIN in yol.parents:
            continue
        try:
            kod = yorumsuz_swift(yol.read_text(encoding="utf-8"))
        except Exception:
            continue
        if CEKIRDEK_TIPLERI.search(kod):
            dis_cagri += 1
            if uc_yok:
                ihlaller.append(f"Y16 · {yol.relative_to(KOK)}: uç YOKKEN çekirdek tipi çağrılıyor — ölü varış")
    if not uc_yok and dis_cagri == 0:
        ihlaller.append("Y16 · durum 'PARK-UC' değil ama çekirdeği çağıran yüzey 0 — harita yalan söylüyor")

    # ── Y17 · ÇEKİRDEK SINAVI (derle + çalıştır) ────────────────────────
    if not CEKIRDEK.exists() or not SINAV.exists():
        ihlaller.append("Y17 · çekirdek ya da sınav dosyası YOK")
    elif shutil.which("xcrun") is None:
        ihlaller.append("Y17 · xcrun yok — çekirdek DERLENEMEDİ (derlenmeyen çekirdek kanıt değildir)")
    else:
        with tempfile.TemporaryDirectory() as tmp:
            cikti_yolu = os.path.join(tmp, "av_defteri_sinav")
            derle = subprocess.run(
                ["xcrun", "swiftc", "-O", "-o", cikti_yolu, str(CEKIRDEK), str(SINAV)],
                capture_output=True, text=True, cwd=str(KOK),
            )
            if derle.returncode != 0:
                ilk = (derle.stderr or derle.stdout).strip().splitlines()[:3]
                ihlaller.append("Y17 · çekirdek DERLENMEDİ: " + " | ".join(ilk))
            else:
                kos = subprocess.run([cikti_yolu], capture_output=True, text=True, cwd=str(KOK))
                if kos.returncode != 0:
                    dusenler = [s.strip() for s in kos.stdout.splitlines() if s.strip().startswith("✕")][:5]
                    ihlaller.append("Y17 · çekirdek sınavı DÜŞTÜ: " + " | ".join(dusenler))

    # ── Y18 · UX ────────────────────────────────────────────────────────
    ux = veri.get("ux", {})
    try:
        if int(ux.get("hedef_alani_pt", 0)) < 44:
            ihlaller.append(f"Y18 · ux.hedef_alani_pt={ux.get('hedef_alani_pt')} — ≥44 olmalı")
    except (TypeError, ValueError):
        ihlaller.append("Y18 · ux.hedef_alani_pt sayı değil")
    if ux.get("voiceover") != "düğme":
        ihlaller.append("Y18 · ux.voiceover 'düğme' değil — tap jesti VoiceOver'a DÜĞME demeli")
    bos = ux.get("bos_durum", {})
    if not bos.get("metin") or not bos.get("cta"):
        ihlaller.append("Y18 · ux.bos_durum metin+cta taşımalı")
    for cta in (bos.get("cta", ""), ux.get("hak_yok_durumu", {}).get("cta", "")):
        if "purchase" in str(cta).lower() or "pushPurchase" in str(cta):
            ihlaller.append(f"Y18 · boş/haksız durumun CTA'sı satın almaya götürüyor: {cta}")
    if "hunt.empty.cta" not in en:
        ihlaller.append("Y18 · boş durum CTA dizesi (hunt.empty.cta) yok")

    # ── VAKUM ───────────────────────────────────────────────────────────
    for ad in ("kalem", "dize", "swift"):
        if sayac[ad] == 0:
            ihlaller.append(f"VAKUM · {ad} sayımı 0 — 0/0 yeşil DEĞİLDİR")

    return ihlaller, sayac


def main() -> int:
    ihlaller, sayac = kosu()
    print("═" * 74)
    print("THE HUNT (AV DEFTERİ) — içerik nöbeti")
    print(f"  kalem: {sayac.get('kalem', 0)} · dize: {sayac.get('dize', 0)} · swift: {sayac.get('swift', 0)}")
    print(f"  kanal kanıtı okunan sunucu kökü: {sayac.get('sunucu', '—')}")
    print("═" * 74)
    if ihlaller:
        for i in ihlaller:
            print(f"🔴 {i}")
        print(f"\n✕ {len(ihlaller)} ihlal — av defteri kuralı kırık")
        return 1
    print(f"✅ av-defteri: on sekiz yasa tutuyor (kalem {sayac['kalem']} · dize {sayac['dize']} · swift {sayac['swift']})")
    return 0


if __name__ == "__main__":
    sys.exit(main())

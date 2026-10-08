#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""THE INTERCHANGE + THE ATLAS — içerik nöbeti (2026-09-10 · kavsak-haritasi).

═══ NİYE VAR ═══════════════════════════════════════════════════════════════
Otobanda her beşinci gişe büyük çizilir ve ardında hiçbir karar yoktur
(`HighwayPassView.tollMarker` → `isInterchange`, tek kullanım üç görsel
özellik). Bu hat o daireye bir ÇATAL koyar; nöbet çatalın anayasasını çiviler:
gişe parayla değil KAYITLA geçilir · yol GÜÇ vermez · seçim vazgeçiştir ·
sayı ölçülmeden kapı açılmaz · kanalı olmayan içerik üretilmez.

Denetlediği yüzey:
  ContentPacks/kavsak-haritasi/kavsak-haritasi-icerik.json   (tek gerçek kaynak)
  ContentPacks/kavsak-haritasi/Interchange.en.strings.pending
  ContentPacks/kavsak-haritasi/Interchange.tr.strings.pending
  CryptoHighway/Components/HighwayPass/Interchange/InterchangeCore.swift (mühürlü)
  tools/numbers/kavsak_haritasi_probe.swift (derlenir + koşturulur)

═══ ON YEDİ YASA ═══════════════════════════════════════════════════════════
 Y1  KANALSIZ İÇERİK YOK — her kalem `_kanal_kumesi`'nden BİR kanal adı taşır.
 Y2  KANAL KANITI CANLI — kanal adı sunucu/iOS deposunda ROLÜYLE bulunur
     (`tickSeasonXp(` bir ÇAĞRI, `Math.max(progress.bestPeakAps` bir YAZIM,
     `claimable: earned && trackOpen` bir HÜKÜM olarak). Varlık sorgusu kördür;
     depo bulunamazsa yasa KIRMIZI (bakılmayan yer yeşil sayılmaz).
 Y3  KAZANILAN ≠ SATIN ALINAN — `edinim=kazanilan` ⟺ `token=brandGold`;
     `satin-alinan` edinim bu sistemde YASAK (çatalda satılan hiçbir şey yok).
 Y4  ÖLÜ VARIŞ YOK — `durum` PARK ile başlıyorsa `yuzey` null; MUHURLU/CANLI
     ise `yuzey` DOLU (mühürlü çekirdeğin bağlanacağı yer bellidir).
 Y5  LFA DONUK — sınav yalnız üç canlı sütunu OKUR (`bestPeakAps` ·
     `longestChainCount` · `currentStreak`), `yazma=yok`, `lfa_etkisi=yok`;
     çekirdek SwiftUI/LFAViewModel/jest jetonu taşımaz.
 Y6  DALLAR GÜÇ VERMEZ — her yol `guc_etkisi/skora_etkisi/stat = yok`,
     `odul_turu ∈ {GOLD, RELIC, P1X}`, `serit = FREE`, `premium_serit_etkisi =
     yok`; çekirdeğin `InterchangeRoad` case'leri JSON yol kümesiyle BİREBİR
     (enum'a girmeyen yol ekrana da giremez; `identity` case'i YOK).
 Y7  SATILMAZ — sınav ve yollar `satis=satilmaz`; oyuncu metninde satış/atlama
     sözlüğü 0 isabet; çekirdekte `pushPurchase/StoreKit/price/sku` yok.
 Y8  SAHTE ACİLİYET YOK — geri sayım / "son şans" / "hurry" sözlüğü 0 isabet.
 Y9  SAKİNLEŞTİRME YOK — "don't worry / no pressure / coming soon / yakında" 0.
 Y10 DİL PARİTESİ + [K] — EN/TR anahtar kümeleri birebir, [K] değerleri aynı,
     biçim jetonları (`%d` · `%@` · `%%`) anahtar başına aynı çoklu küme.
 Y11 HAREKET KAPISI — `hareket.durum = PARK-OLCUM` ise dayanak dosyası VAR ve
     `BUILD:` taşır; tasarlanan hiçbir token doğrudan `withAnimation`/
     `easeInOut(duration` değildir; çekirdekte `withAnimation(` YOK,
     `repeatForever` varsa `onDisappear` zorunlu.
 Y12 SINAV SAYISI UYDURULMAZ — `esik` null (ölçüm kanıtı dosyası yoksa) ve
     `esik_borcu` dolu; 140 (hile eşiği) hiçbir esik/metinde geçmez; sınav
     dizeleri çubuğu `%d` ile SUNUCUDAN alır.
 Y13 KAVŞAK ARİTMETİĞİ TEK KAYNAK — JSON `adim` == HighwayPassView
     `tier % N == 0` == çekirdek `step`; `hxp_per_tier` == `SEASON_XP_PER_TIER`;
     `max_tier` == `SEASON_MAX_TIER`; kavşak = max/adim; çatal = kavşak−1;
     ilk çatal = adim × hxp.
 Y14 KARANLIK KANAL REKLAM EDİLMEZ — `FIGHTARENA_ENABLED` tohum listesinde
     (kapalı doğar) iken oyuncu metninde kata/arena/dojo 0 isabet ve
     `_cikarilanlar.kata_merdiveni.bayrak` o bayrağı adıyla taşır.
 Y15 MÜHÜR ↔ ÇAĞRI — çekirdekte "MÜHÜRLÜ — ULAŞILAMAZ" mührü ⟺ klasör dışı
     çağrı 0 (yorumlar ayıklanır). Mühür kalkıp çağıran bağlanmazsa ölü kapı
     mühürsüz; çağıran bağlanıp mühür kalkmazsa mühür bayat.
 Y16 İZSİZ TESLİMAT YOK — sunucu `kanal-haritasi.ts` `SEASON_TIER.izYazar`
     UNKNOWN iken RELIC ROAD `CANLI` olamaz ve `onkosul` bunu adıyla söyler;
     EARNED_* olduğunda park cümlesi bayat kalamaz.
 Y17 ÇEKİRDEK DERLENİR VE SINAV GEÇER — swiftc ile probe derlenir ve koşar;
     ✕ = 0, ✓ ≥ 20 (0 iddia = vakum). Derlenmeyen kanıt kanıt değildir.
 VAKUM — 0 kalem / 0 dize taranmışsa yeşil YALAN.

═══ MUTASYON KANITI (karne/kavsak-haritasi/) ═══════════════════════════════
  tools/numbers/kavsak_haritasi_mutasyon.py — 15 mutasyon 🔴 + 2 kontrol 🟢.
"""
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

KOK = Path(__file__).resolve().parents[2]
PAKET = KOK / "ContentPacks/kavsak-haritasi"
ICERIK = PAKET / "kavsak-haritasi-icerik.json"
DIZELER = {
    "EN": PAKET / "Interchange.en.strings.pending",
    "TR": PAKET / "Interchange.tr.strings.pending",
}
CORE = KOK / "CryptoHighway/Components/HighwayPass/Interchange/InterchangeCore.swift"
CORE_DIZIN = CORE.parent
PROBE = KOK / "tools/numbers/kavsak_haritasi_probe.swift"
HIGHWAY = KOK / "CryptoHighway/View/Main/HighwayPassView.swift"
KAYNAK_DIZIN = KOK / "CryptoHighway"

MUHUR_ISARETI = "MÜHÜRLÜ — ULAŞILAMAZ"
CORE_TIPLERI = re.compile(
    r"\b(InterchangeCore|InterchangeRoad|InterchangeGate|InterchangeGateKind|InterchangeRecord|InterchangeState)\b"
)

# Sunucu deposu — iki aday (ana çalışma kopyası + worktree). En az ihlal
# vereni seçilir ve HANGİSİ olduğu basılır (anteroom nöbetiyle aynı gerekçe).
SUNUCU_ADAYLARI = ortak_adaylar("ev")

# Kalem taşıyan bölümler — hepsi `kanal` ZORUNLU.
KALEM_BOLUMLERI = ["mantralar", "sinavlar", "yollar", "atlas_bolumleri"]

# Y2 — kanal → (kök, dosya, ROL deseni). Varlık değil ROL aranır.
KANAL_KANITI = {
    "sezon-hxp": ("sunucu", "src/features/lfa/lfa.socket.ts", r"tickSeasonXp\(\s*userId\s*,\s*['\"]OMEGATSU_COMPLETE['\"]"),
    "sezon-tahsil": ("sunucu", "src/features/season/season.service.ts", r"claimable:\s*earned\s*&&\s*trackOpen\s*&&\s*!claimed"),
    "lfa-kayit-peak": ("sunucu", "src/features/mission/mission.progress.service.ts", r"Math\.max\(\s*progress\.bestPeakAps"),
    "lfa-kayit-zincir": ("sunucu", "prisma/schema.prisma", r"longestChainCount\s+Int"),
    "lfa-kayit-streak": ("sunucu", "prisma/schema.prisma", r"currentStreak\s+Int"),
    "codex-relic": ("ios", "CryptoHighway/Components/Identity/SetCompletionHost.swift", r"enum IdentitySet:\s*String,\s*CaseIterable"),
    "basarim-istemci": ("ios", "CryptoHighway/ViewModel/AchievementsViewModel.swift", r"threshold:\s*365"),
    "acik-herkese": (None, None, None),  # kapı YOK — kanıtı Y3'ün kendisidir
}

CANLI_SUTUNLAR = {"bestPeakAps", "longestChainCount", "currentStreak"}
ODUL_TURLERI = {"GOLD", "RELIC", "P1X"}

# ── sözlükler (regex; kısa sözcükler sınırlı — "atla" ≠ "atlas") ──────────
YASAK_SATIS = [
    r"\bbuy\b", r"\bpurchas", r"\bskip", r"\btokens?\b", r"\bfreeze", r"catch up", r"second chance",
    r"extra (?:attempt|try|tries)", r"pay to", r"unlock premium",
    r"satın al", r"satin al", r"\batla\b", r"\batlama\b", r"\batlat", r"\bjeton", r"telafi", r"dondur",
    r"\bek hak", r"ekstra deneme",
]
YASAK_ACILIYET = [
    r"last chance", r"\bhurry", r"only today", r"don'?t miss", r"running out", r"\bexpires?\b",
    r"limited time", r"countdown",
    r"son şans", r"son sans", r"\bacele", r"kaçırma", r"kacirma", r"sınırlı süre", r"sinirli sure",
    r"kalan süre", r"kalan sure", r"geri sayım", r"geri sayim", r"süre doluyor", r"sure doluyor",
]
YASAK_SAKINLESTIRME = [
    r"don'?t worry", r"no pressure", r"take it easy", r"it'?s okay", r"no rush", r"whenever you'?re ready",
    r"endişelenme", r"endiselenme", r"merak etme", r"acelesi yok", r"sorun değil", r"sorun degil",
    r"rahat ol", r"üzülme", r"uzulme", r"coming soon", r"yakında", r"yakinda",
]
YASAK_KARANLIK = [r"\bkata\b", r"\barena\b", r"\bdojo\b", r"dōjō", r"DŌJŌ"]
YASAK_CORE_SATIS = re.compile(r"\b(pushPurchase|StoreKit|price|sku|displayPrice)\b", re.I)
YASAK_CORE_LFA = re.compile(r"\b(LFAViewModel|LFAStore|onTapGesture|DragGesture|LongPressGesture|TapGesture|SpatialTapGesture)\b")

DIZE_DESENI = re.compile(r'^\s*(?:/\*\s*(?P<muhur>\[K\])\s*\*/\s*)?"(?P<anahtar>[^"]+)"\s*=\s*"(?P<deger>(?:[^"\\]|\\.)*)"\s*;\s*$')
BICIM_JETONU = re.compile(r"%(?:\d+\$)?[@d]|%%")


def dizeleri_oku(yol: Path):
    """`.strings` → anahtar → (değer, [K] mühürlü mü)."""
    sonuc = {}
    for satir in yol.read_text(encoding="utf-8").splitlines():
        m = DIZE_DESENI.match(satir)
        if m:
            sonuc[m.group("anahtar")] = (m.group("deger"), m.group("muhur") is not None)
    return sonuc


def yorumsuz_swift(kaynak: str) -> str:
    kaynak = re.sub(r"/\*[\s\S]*?\*/", " ", kaynak)
    return "\n".join(s for s in kaynak.splitlines() if not s.lstrip().startswith("//"))


def kalemleri_topla(veri):
    for bolum in KALEM_BOLUMLERI:
        for i, kalem in enumerate(veri.get(bolum, [])):
            yield bolum, kalem.get("id") or f"{bolum}[{i}]", kalem


def oyuncu_metinleri(veri):
    """JSON içindeki oyuncuya görünen alanlar (EN/TR ve *_EN/*_TR)."""
    desen = re.compile(r"(?:^|_)(?:EN|TR)$")
    yol = []

    def gez(n, adres):
        if isinstance(n, dict):
            for k, v in n.items():
                if isinstance(v, str) and desen.search(k):
                    yol.append((f"{adres}.{k}", v))
                else:
                    gez(v, f"{adres}.{k}")
        elif isinstance(n, list):
            for i, v in enumerate(n):
                gez(v, f"{adres}[{i}]")

    gez(veri, "json")
    return yol


def sozluk_tara(metin_kaynaklari, sozluk, yasa, etiket, ihlaller):
    for yer, metin in metin_kaynaklari:
        alt = metin.lower()
        for desen in sozluk:
            if re.search(desen, alt):
                ihlaller.append(f"{yasa} · {yer}: {etiket} — /{desen}/")


def sunucu_koku_sec():
    adaylar = [p for p in SUNUCU_ADAYLARI if (p / "src/app.ts").exists()]
    if not adaylar:
        return None

    # ⚠ Skor, nöbetin OKUDUĞU HER sunucu dosyasını sayar — yalnız Y2
    #   reçetelerini değil. Ölçüldü (2026-09-10): iki aday Y2'de berabere
    #   (0-0) kalıyor, ilk aday seçiliyor ve `kanal-haritasi.ts` yalnız
    #   worktree'de olduğu için Y16 "dosya yok" diye YANLIŞ ALARM veriyordu.
    #   Yanlış alarm veren nöbet bir hafta içinde kapatılır.
    EK_DOSYALAR = (
        "src/features/season/season.config.ts",
        "src/features/configuration/feature-flag.service.ts",
        "src/features/user/item/kanal-haritasi.ts",
    )

    def ihlal_sayisi(kok):
        n = 0
        for kanal, (kaynak, dosya, desen) in KANAL_KANITI.items():
            if kaynak != "sunucu":
                continue
            hedef = kok / dosya
            if not hedef.exists() or not re.search(desen, hedef.read_text(encoding="utf-8", errors="replace")):
                n += 1
        for dosya in EK_DOSYALAR:
            if not (kok / dosya).exists():
                n += 1
        return n

    return sorted(adaylar, key=ihlal_sayisi)[0]


def kosu():
    ihlaller = []
    sayac = {"kalem": 0, "dize": 0, "iddia": 0}
    if not ICERIK.exists():
        return [f"Y0 · içerik dosyası YOK: {ICERIK}"], sayac
    veri = json.loads(ICERIK.read_text(encoding="utf-8"))
    kanal_kumesi = {k for k in veri.get("_kanal_kumesi", {}) if k != "aciklama"}

    # ── metin kaynakları (oyuncu metni) ─────────────────────────────────
    metin_kaynaklari = list(oyuncu_metinleri(veri))
    dizeler = {}
    for dil, yol in DIZELER.items():
        if not yol.exists():
            ihlaller.append(f"Y10 · {dil} dize dosyası YOK: {yol}")
            continue
        dizeler[dil] = dizeleri_oku(yol)
        for anahtar, (deger, _) in dizeler[dil].items():
            metin_kaynaklari.append((f"{dil}/{anahtar}", deger))
            sayac["dize"] += 1

    # ── Y1 · KANALSIZ İÇERİK YOK ────────────────────────────────────────
    for bolum, etiket, kalem in kalemleri_topla(veri):
        sayac["kalem"] += 1
        kanal = kalem.get("kanal")
        if not kanal:
            ihlaller.append(f"Y1 · {bolum}/{etiket}: `kanal` YOK — kanalsız içerik üretilmez")
        elif kanal not in kanal_kumesi:
            ihlaller.append(f"Y1 · {bolum}/{etiket}: `kanal`='{kanal}' kapalı kümede YOK")

    # ── Y2 · KANAL KANITI CANLI ─────────────────────────────────────────
    sunucu = sunucu_koku_sec()
    sayac["sunucu"] = sunucu.name if sunucu else "—"   # klasör adı: çıktı (ve karne) kişisel yol taşımaz
    if sunucu is None:
        ihlaller.append("Y2 · sunucu deposu BULUNAMADI — kanal kanıtı OKUNAMADI (bakılmayan yer yeşil sayılmaz)")
    for kanal in sorted(kanal_kumesi):
        if kanal not in KANAL_KANITI:
            ihlaller.append(f"Y2 · '{kanal}' kanalının kanıt reçetesi YOK")
            continue
        kaynak, dosya, desen = KANAL_KANITI[kanal]
        if kaynak is None:
            continue
        kok = sunucu if kaynak == "sunucu" else KOK
        if kok is None:
            continue
        hedef = kok / dosya
        if not hedef.exists():
            ihlaller.append(f"Y2 · '{kanal}': kanıt dosyası yok — {dosya}")
        elif not re.search(desen, hedef.read_text(encoding="utf-8", errors="replace")):
            ihlaller.append(f"Y2 · '{kanal}': ROL bulunamadı — {dosya} içinde /{desen}/")

    # ── Y3 · KAZANILAN ≠ SATIN ALINAN ───────────────────────────────────
    for bolum, etiket, kalem in kalemleri_topla(veri):
        edinim, token = kalem.get("edinim"), kalem.get("token")
        if edinim is None or token is None:
            ihlaller.append(f"Y3 · {bolum}/{etiket}: `edinim`/`token` eksik")
            continue
        if edinim == "satin-alinan":
            ihlaller.append(f"Y3 · {bolum}/{etiket}: bu sistemde `satin-alinan` edinim YASAK")
        if edinim == "kazanilan" and token != "brandGold":
            ihlaller.append(f"Y3 · {bolum}/{etiket}: kazanılan kalem brandGold DEĞİL ('{token}')")
        if edinim != "kazanilan" and token == "brandGold":
            ihlaller.append(f"Y3 · {bolum}/{etiket}: kazanılmayan kalem brandGold TAŞIYOR")

    # ── Y4 · ÖLÜ VARIŞ YOK ──────────────────────────────────────────────
    for bolum, etiket, kalem in kalemleri_topla(veri):
        if "durum" not in kalem:
            continue
        durum = str(kalem["durum"])
        yuzey = kalem.get("yuzey")
        if durum.startswith("PARK") and yuzey is not None:
            ihlaller.append(f"Y4 · {bolum}/{etiket}: PARK edilmiş kalem yüzeye bağlı ('{yuzey}') — ölü varış")
        if durum in ("MUHURLU", "CANLI") and not yuzey:
            ihlaller.append(f"Y4 · {bolum}/{etiket}: {durum} ama yüzeyi yok — sahipsiz kalem")

    # ── Y5 · LFA DONUK ──────────────────────────────────────────────────
    for sinav in veri.get("sinavlar", []):
        etiket = sinav.get("id", "?")
        if sinav.get("okuma") not in CANLI_SUTUNLAR:
            ihlaller.append(f"Y5 · {etiket}: okuma='{sinav.get('okuma')}' üç canlı sütundan biri DEĞİL")
        if sinav.get("yazma") != "yok":
            ihlaller.append(f"Y5 · {etiket}: yazma='{sinav.get('yazma')}' — sınav LFA'ya YAZAMAZ")
        if sinav.get("lfa_etkisi") != "yok":
            ihlaller.append(f"Y5 · {etiket}: lfa_etkisi='{sinav.get('lfa_etkisi')}' — LFA DONUK")
    core_ham = CORE.read_text(encoding="utf-8", errors="replace") if CORE.exists() else ""
    core_kod = yorumsuz_swift(core_ham)
    if not CORE.exists():
        ihlaller.append(f"Y5 · çekirdek YOK: {CORE}")
    else:
        if re.search(r"^\s*import\s+SwiftUI\b", core_kod, flags=re.M):
            ihlaller.append("Y5 · çekirdek SwiftUI import ediyor — saf çekirdek değil")
        for m in YASAK_CORE_LFA.finditer(core_kod):
            ihlaller.append(f"Y5 · çekirdek LFA/jest jetonu taşıyor: `{m.group(0)}`")

    # ── Y6 · DALLAR GÜÇ VERMEZ ──────────────────────────────────────────
    yol_kumesi = set()
    for yol in veri.get("yollar", []):
        etiket = yol.get("id", "?")
        yol_kumesi.add(etiket.rsplit(".", 1)[-1])
        for alan in ("guc_etkisi", "skora_etkisi", "stat"):
            if yol.get(alan) != "yok":
                ihlaller.append(f"Y6 · {etiket}: {alan}='{yol.get(alan)}' — yol GÜÇ VEREMEZ")
        if yol.get("odul_turu") not in ODUL_TURLERI:
            ihlaller.append(f"Y6 · {etiket}: odul_turu='{yol.get('odul_turu')}' kapalı kümede yok")
        if yol.get("serit") != "FREE":
            ihlaller.append(f"Y6 · {etiket}: serit='{yol.get('serit')}' — çatal yalnız ÜCRETSİZ şeritte")
        if yol.get("premium_serit_etkisi") != "yok":
            ihlaller.append(f"Y6 · {etiket}: premium şeride dokunuyor")
    if core_kod:
        m = re.search(r"enum InterchangeRoad\b[^{]*\{(.*?)\n\}", core_kod, flags=re.S)
        if not m:
            ihlaller.append("Y6 · çekirdekte `enum InterchangeRoad` bulunamadı")
        else:
            case_kumesi = set(re.findall(r"^\s*case\s+([a-zA-Z0-9_]+)", m.group(1), flags=re.M))
            if case_kumesi != yol_kumesi:
                ihlaller.append(f"Y6 · yol kümesi ayrışıyor — çekirdek {sorted(case_kumesi)} · JSON {sorted(yol_kumesi)}")
            if any("identity" in c.lower() for c in case_kumesi):
                ihlaller.append("Y6 · çekirdekte IDENTITY yolu var — kanalı yok, üretilmez")

    # ── Y7 · SATILMAZ ───────────────────────────────────────────────────
    for bolum in ("sinavlar", "yollar"):
        for kalem in veri.get(bolum, []):
            etiket = kalem.get("id", "?")
            if kalem.get("satis") != "satilmaz":
                ihlaller.append(f"Y7 · {etiket}: satis='{kalem.get('satis')}' — satılamaz")
            for anahtar in kalem:
                if re.search(r"^(sku|fiyat|price)$", anahtar, flags=re.I):
                    ihlaller.append(f"Y7 · {etiket}: `{anahtar}` alanı — çatalda fiyat alanı olamaz")
    sozluk_tara(metin_kaynaklari, YASAK_SATIS, "Y7", "satış/atlama sözlüğü", ihlaller)
    for m in YASAK_CORE_SATIS.finditer(core_kod):
        ihlaller.append(f"Y7 · çekirdek satış jetonu taşıyor: `{m.group(0)}`")

    # ── Y8 · Y9 · sözlükler ─────────────────────────────────────────────
    sozluk_tara(metin_kaynaklari, YASAK_ACILIYET, "Y8", "sahte aciliyet", ihlaller)
    sozluk_tara(metin_kaynaklari, YASAK_SAKINLESTIRME, "Y9", "sakinleştirme / zımni vaat", ihlaller)

    # ── Y10 · DİL PARİTESİ + [K] ────────────────────────────────────────
    if "EN" in dizeler and "TR" in dizeler:
        en, tr = dizeler["EN"], dizeler["TR"]
        for k in sorted(set(en) - set(tr)):
            ihlaller.append(f"Y10 · TR'de EKSİK anahtar: {k}")
        for k in sorted(set(tr) - set(en)):
            ihlaller.append(f"Y10 · EN'de EKSİK anahtar: {k}")
        for k in sorted(set(en) & set(tr)):
            (ev, ek), (tv, tk) = en[k], tr[k]
            if not ev.strip() or not tv.strip():
                ihlaller.append(f"Y10 · {k}: boş değer")
            if ek != tk:
                ihlaller.append(f"Y10 · {k}: [K] mührü iki dilde farklı")
            if ek and ev != tv:
                ihlaller.append(f"Y10 · {k}: [K] damgası TR'de değişmiş — çevrilmez")
            if sorted(BICIM_JETONU.findall(ev)) != sorted(BICIM_JETONU.findall(tv)):
                ihlaller.append(f"Y10 · {k}: biçim jetonları ayrışıyor ({BICIM_JETONU.findall(ev)} ≠ {BICIM_JETONU.findall(tv)})")

    # ── Y11 · HAREKET KAPISI ────────────────────────────────────────────
    hareket = veri.get("hareket", {})
    if hareket.get("durum") == "PARK-OLCUM":
        dayanak = KOK / str(hareket.get("dayanak", ""))
        if not hareket.get("dayanak") or not dayanak.exists():
            ihlaller.append(f"Y11 · PARK-OLCUM ama dayanak dosyası yok: {hareket.get('dayanak')}")
        elif "BUILD:" not in dayanak.read_text(encoding="utf-8", errors="replace"):
            ihlaller.append("Y11 · dayanak dosyası ölçüm biçiminde değil (BUILD: yok)")
    else:
        ihlaller.append(f"Y11 · hareket.durum='{hareket.get('durum')}' — taban kırmızıyken efekt PARK'tır")
    for t in hareket.get("tasarlanan", []):
        token = str(t.get("token", ""))
        if "withAnimation" in token or "easeInOut(duration" in token:
            ihlaller.append(f"Y11 · tasarlanan '{t.get('ad')}': doğrudan animasyon — RDLMotion kapısını atlar")
    if core_kod:
        if re.search(r"\bwithAnimation\s*\(", core_kod):
            ihlaller.append("Y11 · çekirdekte doğrudan `withAnimation(` — RDLMotion kapısını atlar")
        if "repeatForever" in core_kod and "onDisappear" not in core_kod:
            ihlaller.append("Y11 · çekirdekte `repeatForever` var ama `onDisappear` YOK")

    # ── Y12 · SINAV SAYISI UYDURULMAZ ───────────────────────────────────
    for sinav in veri.get("sinavlar", []):
        etiket = sinav.get("id", "?")
        esik = sinav.get("esik")
        kanit = sinav.get("olcum_kaniti")
        if esik is not None and not (kanit and (KOK / str(kanit)).exists()):
            ihlaller.append(f"Y12 · {etiket}: esik={esik} yazılmış ama ölçüm kanıtı yok — sayı uydurulmaz")
        if esik is None and not str(sinav.get("esik_borcu", "")).strip():
            ihlaller.append(f"Y12 · {etiket}: esik null ama `esik_borcu` boş — borç adsız kalamaz")
        if esik == 140:
            ihlaller.append(f"Y12 · {etiket}: 140 bir HİLE eşiğidir, başarı eşiği değil")
    for yer, metin in metin_kaynaklari:
        if re.search(r"\b140\b", metin):
            ihlaller.append(f"Y12 · {yer}: 140 geçiyor — hile eşiği oyuncu metnine kopyalanamaz")
    for dil, tablo in dizeler.items():
        for k in ("interchange.gate.peak", "interchange.gate.chain", "interchange.gate.streak"):
            if k in tablo and "%d" not in tablo[k][0]:
                ihlaller.append(f"Y12 · {dil}/{k}: çubuk `%d` ile sunucudan gelmeli — elle sayı yok")

    # ── Y13 · KAVŞAK ARİTMETİĞİ TEK KAYNAK ──────────────────────────────
    kav = veri.get("kavsak", {})
    adim = kav.get("adim")
    if not HIGHWAY.exists():
        ihlaller.append("Y13 · HighwayPassView.swift YOK — kavşak literali okunamadı")
    else:
        hp = HIGHWAY.read_text(encoding="utf-8", errors="replace")
        # 2026-09-11 · YASA TERSİNE DÖNDÜ VE GÜÇLENDİ. Eskiden görünümdeki
        # `tier % N == 0` literali ARANIR ve çekirdekle EŞİT tutulurdu; bu,
        # tek kaynak olmanın zayıf hâliydi — sayı yine iki yerde duruyor,
        # nöbet onları her tur barıştırıyordu. Artık literal YASAK: görünüm
        # kararı çekirdeğe SORAR. Barıştırılacak iki sayı kalmadı.
        if re.search(r"let\s+isInterchange\s*=\s*tier\s*%\s*\d+\s*==\s*0", hp):
            ihlaller.append("Y13 · HighwayPassView kavşak adımını KENDİ literaliyle "
                            "hesaplıyor — `InterchangeCore.isInterchange(tier:)` çağrılmalı")
        if "InterchangeCore.isInterchange(" not in hp:
            ihlaller.append("Y13 · HighwayPassView `InterchangeCore.isInterchange(` "
                            "ÇAĞIRMIYOR — kavşak adımı tek kaynaktan okunmuyor")
    if core_kod:
        m = re.search(r"static\s+let\s+step\s*=\s*(\d+)", core_kod)
        if not m:
            ihlaller.append("Y13 · çekirdekte `static let step` yok")
        elif int(m.group(1)) != adim:
            ihlaller.append(f"Y13 · adim={adim} ama çekirdek step={m.group(1)}")
    if sunucu is not None:
        cfg = sunucu / "src/features/season/season.config.ts"
        if not cfg.exists():
            ihlaller.append("Y13 · season.config.ts YOK")
        else:
            metin = cfg.read_text(encoding="utf-8", errors="replace")
            mx = re.search(r"SEASON_XP_PER_TIER\s*=\s*(\d+)", metin)
            mt = re.search(r"SEASON_MAX_TIER\s*=\s*(\d+)", metin)
            if not mx or int(mx.group(1)) != kav.get("hxp_per_tier"):
                ihlaller.append(f"Y13 · hxp_per_tier={kav.get('hxp_per_tier')} ≠ SEASON_XP_PER_TIER={mx.group(1) if mx else '?'}")
            if not mt or int(mt.group(1)) != kav.get("max_tier"):
                ihlaller.append(f"Y13 · max_tier={kav.get('max_tier')} ≠ SEASON_MAX_TIER={mt.group(1) if mt else '?'}")
    if isinstance(adim, int) and adim > 0 and isinstance(kav.get("max_tier"), int):
        if kav.get("kavsak_sayisi") != kav["max_tier"] // adim:
            ihlaller.append(f"Y13 · kavsak_sayisi={kav.get('kavsak_sayisi')} ≠ {kav['max_tier']}//{adim}")
        if kav.get("catal_sayisi") != kav["max_tier"] // adim - 1:
            ihlaller.append(f"Y13 · catal_sayisi={kav.get('catal_sayisi')} ≠ kavşak−1 (sonuncusu bitiş)")
        if kav.get("ilk_kavsak_hxp") != adim * (kav.get("hxp_per_tier") or 0):
            ihlaller.append(f"Y13 · ilk_kavsak_hxp={kav.get('ilk_kavsak_hxp')} ≠ {adim}×{kav.get('hxp_per_tier')}")
    else:
        ihlaller.append("Y13 · kavsak.adim / max_tier sayı değil")

    # ── Y14 · KARANLIK KANAL REKLAM EDİLMEZ ─────────────────────────────
    if sunucu is not None:
        bayrak_dosyasi = sunucu / "src/features/configuration/feature-flag.service.ts"
        if not bayrak_dosyasi.exists():
            ihlaller.append("Y14 · feature-flag.service.ts YOK — arena bayrağı okunamadı")
        else:
            bayraklar = bayrak_dosyasi.read_text(encoding="utf-8", errors="replace")
            karanlik = re.search(r"key:\s*'FIGHTARENA_ENABLED'", bayraklar) is not None
            kata = veri.get("_cikarilanlar", {}).get("kata_merdiveni", {})
            if karanlik:
                sozluk_tara(metin_kaynaklari, YASAK_KARANLIK, "Y14", "karanlık kanal reklamı", ihlaller)
                if kata.get("bayrak") != "FIGHTARENA_ENABLED":
                    ihlaller.append("Y14 · `_cikarilanlar.kata_merdiveni.bayrak` FIGHTARENA_ENABLED demiyor")
            else:
                ihlaller.append("Y14 · FIGHTARENA_ENABLED tohum listesinde YOK — bayrak durumu bilinmiyor (bakılmayan yer yeşil sayılmaz)")

    # ── Y15 · MÜHÜR ↔ ÇAĞRI ─────────────────────────────────────────────
    if CORE.exists():
        muhurlu = MUHUR_ISARETI in core_ham
        disaridan = []
        for swift in KAYNAK_DIZIN.rglob("*.swift"):
            if CORE_DIZIN in swift.parents or swift == CORE:
                continue
            kod = yorumsuz_swift(swift.read_text(encoding="utf-8", errors="replace"))
            if CORE_TIPLERI.search(kod):
                disaridan.append(swift.relative_to(KOK).as_posix())
        sayac["dis_cagri"] = len(disaridan)
        if muhurlu and disaridan:
            ihlaller.append(f"Y15 · mühür duruyor ama dışarıdan {len(disaridan)} çağrı var — mühür bayat ya da çağrı kaçak: {', '.join(disaridan[:3])}")
        if not muhurlu and not disaridan:
            ihlaller.append("Y15 · mühür kalkmış ama InterchangeCore'u hâlâ kimse çağırmıyor — ölü kapı mühürsüz")

    # ── Y16 · İZSİZ TESLİMAT YOK ────────────────────────────────────────
    relic = next((y for y in veri.get("yollar", []) if y.get("odul_turu") == "RELIC"), None)
    if sunucu is not None and relic is not None:
        harita = sunucu / "src/features/user/item/kanal-haritasi.ts"
        if not harita.exists():
            ihlaller.append("Y16 · kanal-haritasi.ts YOK — sezon iz yazarı okunamadı")
        else:
            metin = harita.read_text(encoding="utf-8", errors="replace")
            m = re.search(r"SEASON_TIER:\s*\{.*?izYazar:\s*'([A-Z_]+)'", metin, flags=re.S)
            if not m:
                ihlaller.append("Y16 · SEASON_TIER.izYazar bulunamadı")
            else:
                iz = m.group(1)
                onkosul = str(relic.get("onkosul", ""))
                if iz == "UNKNOWN":
                    if relic.get("durum") == "CANLI":
                        ihlaller.append("Y16 · RELIC ROAD CANLI ama sezon teslimatı UNKNOWN iz yazıyor — parça rozetsiz gelir")
                    if "izYazar" not in onkosul:
                        ihlaller.append("Y16 · RELIC ROAD `onkosul` iz kusurunu adıyla söylemiyor")
                elif "UNKNOWN" in onkosul:
                    ihlaller.append(f"Y16 · sunucu artık {iz} yazıyor ama RELIC ROAD park cümlesi hâlâ UNKNOWN diyor — bayat")

    # ── Y17 · ÇEKİRDEK DERLENİR VE SINAV GEÇER ──────────────────────────
    if CORE.exists() and PROBE.exists():
        dev = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
        with tempfile.TemporaryDirectory(prefix="chw-kavsak-") as d:
            cikti = Path(d) / "probe"
            derle = subprocess.run(
                ["xcrun", "swiftc", "-Onone", "-parse-as-library", str(CORE), str(PROBE), "-o", str(cikti)],
                capture_output=True, text=True, env={**os.environ, "DEVELOPER_DIR": dev}, timeout=300,
            )
            if derle.returncode != 0:
                ihlaller.append("Y17 · çekirdek+probe DERLENMEDİ (derlenmeyen kanıt kanıt değildir):\n" + (derle.stderr or derle.stdout)[-600:])
            else:
                kos = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=60)
                tutan, dusen = kos.stdout.count("✓"), kos.stdout.count("✕")
                sayac["iddia"] = tutan + dusen
                if tutan + dusen == 0:
                    ihlaller.append("Y17 · probe 0 iddia koştu (vakum başarı)")
                elif dusen > 0 or kos.returncode != 0:
                    ihlaller.append(f"Y17 · probe {dusen} iddia düşürdü:\n" + "\n".join(s for s in kos.stdout.splitlines() if "✕" in s)[:600])
                elif tutan < 20:
                    ihlaller.append(f"Y17 · probe yalnız {tutan} iddia — sınav inceldi")
    else:
        ihlaller.append("Y17 · çekirdek ya da probe YOK — derleme kanıtı alınamadı")

    return ihlaller, sayac


def main():
    ihlaller, sayac = kosu()
    print("═" * 74)
    print("THE INTERCHANGE + THE ATLAS — içerik nöbeti (kavsak-haritasi)")
    print(f"  kalem: {sayac.get('kalem', 0)} · dize: {sayac.get('dize', 0)} · probe iddia: {sayac.get('iddia', 0)} · dış çağrı: {sayac.get('dis_cagri', '—')}")
    print(f"  kanal kanıtı okunan sunucu kökü: {sayac.get('sunucu', '—')}")
    print("═" * 74)
    if ihlaller:
        for i in ihlaller:
            print(f"🔴 {i}")
        print(f"\n🔴 {len(ihlaller)} İHLAL")
        return 1
    if sayac.get("kalem", 0) == 0 or sayac.get("dize", 0) == 0:
        print("🔴 VAKUM — hiçbir kalem/dize taranmadı; yeşil bu hâlde anlamsızdır")
        return 1
    print("🟢 TEMİZ — on yedi yasa da tutuyor")
    print("✅ kavsak-haritasi: 17 yasa · mühür ↔ çağrı · aritmetik tek kaynak")
    return 0


if __name__ == "__main__":
    sys.exit(main())

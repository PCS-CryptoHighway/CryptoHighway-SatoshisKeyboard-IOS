#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""THE ANTEROOM — içerik nöbeti (2026-09-10).

═══ NİYE VAR ═══════════════════════════════════════════════════════════════
Bu hattın varoluş sebebi tek cümle: **İÇERİK KAZANIMLA GELİR** ve **KANALI
OLMAYAN İÇERİK ÜRETİLMEZ.** Bir içerik parçası "oyuncu bunu nasıl kazanır"
sorusuna somut bir KANAL ADIYLA cevap veremiyorsa üretilmez; güzel olması
onu kurtarmaz. Kanalsız içerik ölü içeriktir.

Bu nöbet o cümleyi ÇİVİLER. Denetlediği yüzey:
  ContentPacks/anteroom/anteroom-icerik.json      (tek gerçek kaynak)
  ContentPacks/anteroom/Anteroom.en.strings.pending
  ContentPacks/anteroom/Anteroom.tr.strings.pending
  CryptoHighway/Components/LFAGame/Anteroom/*.swift

═══ ON YASA ════════════════════════════════════════════════════════════════
 Y1  KANALSIZ İÇERİK YOK — her kalem `_kanal_kumesi`'nden BİR kanal adı taşır.
 Y2  KANAL KANITI CANLI — kanal adı sunucu deposunda ROLÜYLE bulunur.
     ⚠ "X dosyada geçiyor mu" değil: `recordActivity(` bir ÇAĞRI olarak,
       `app.use('/daily-challenge'` bir MONTAJ olarak aranır. Varlık sorgusu
       kördür; rol sorgusu ısırır. Ve sunucu deposu bulunamazsa yasa
       KIRMIZI yanar — "orada bakmadım"ın rengi yeşil OLAMAZ.
 Y3  KAZANILAN ≠ SATIN ALINAN — `edinim=kazanilan` ⟺ `token=brandGold`.
     Başka hiçbir edinim brandGold kullanamaz; `satin-alinan` edinimi bu
     sistemde YASAK (kesik satılmaz, duruş slotu satılmaz).
 Y4  ÖLÜ VARIŞ YOK — `durum` PARK ile başlıyorsa `yuzey` null OLMAK ZORUNDA.
     (esik_adlandirmasi_guard.py Y4'ün aynısı: depolama yokken kapı ekrana
     konursa 7. günde kilidi açılan oyuncu HİÇBİR ŞEYE varır.)
 Y5  LFA DONUK — kesiğin skora/combo/drop/sıralamaya etkisi "yok" olmak
     zorunda. Zorluğa çarpan vermek hem donuk mekaniği açar hem
     "zorluk = ödül satın alma" kapısını doğurur.
 Y6  SAHTE ACİLİYET YOK — geri sayım / "son şans" / "acele et" sözlüğü RED.
     ⚠ "00:00 UTC'de değişir" İHLAL DEĞİLDİR: bu bir GERİ SAYIM değil bir
       ROTASYON BEYANIDIR ve canlı copy'de emsali var (quest.strip.empty.body).
 Y7  SAKİNLEŞTİRME DİLİ YASAK — "endişelenme / sorun değil / acelesi yok".
     Zorluk bir bedel değil bir MÜLKİYET KANITIDIR; yumuşatan cümle onu çalar.
 Y8  AD ÇAKIŞMASI — bu sistemin oyuncuya görünen metni `vow/oath/sworn/yemin`
     TAŞIYAMAZ. Ölçüldü: SWORN/UNSWORN bu oyunda ZATEN doktrin hattı kuşanmak
     demek (CharacterHeroCard.swift:99 · SideMenuView.swift:88 ·
     dojo.home.unsworn.*). Tek mekaniğe iki ad, iki mekanik gibi okunur.
 Y9  DİL PARİTESİ + [K] MÜHRÜ — EN ve TR anahtar kümeleri BİREBİR aynı;
     [K] işaretli doktrin damgaları iki dosyada da AYNI değeri taşır.
 Y10 HAREKET KAPISI — Anteroom/*.swift içinde doğrudan `withAnimation(`
     YASAK (Reduce Motion kapısını atlar); `repeatForever` varsa aynı dosyada
     `onDisappear` ZORUNLU.

═══ ÜÇ YASA DAHA (2026-09-10 akşam — kısa liste CANLIYA indi) ══════════════
 Y11 UYDURMA UYUM YOK — "bugünün koşuluna / hedefine UYAR" sınıfı rozet ve
     cümle YASAK. Ölçüldü: günün operasyonu yalnız `targetScore` +
     `bonusMultiplier` taşır; modifier id'nin oyun içindeki tek kullanımı bir
     SF Symbol eşlemesi (DailyChallengeView.iconForModifier). Koşulun MEKANİK
     EKSENİ yok ⇒ bir eşyanın ona "uyduğu" hiçbir alandan türetilemez;
     türetilemeyen rozet uydurma sinyaldir (zorluk sahte olamaz).
     ⚠ "matches this CUT" ihlal DEĞİLDİR: kesik ölçülebilir bir hâldir.
 Y12 ÇİP ETİKETİ CANLI — `kisa_liste_suzgeci[].etiket_anahtari` her iki
     Localizable.strings'te (EN+TR) BİR TANIM olarak bulunur. Pending
     anahtarla çizilen çip ekrana HAM ANAHTAR basar; o çip yaşayamaz.
 Y13 MÜHÜR ↔ HARİTA ↔ ÇAĞRI — AnteroomGate.swift'teki "MÜHÜRLÜ — ULAŞILAMAZ"
     mührü, yuzeyler.json'daki `halka: ULASILAMAZ` kaydı ve AnteroomGate
     tiplerinin klasör DIŞI çağrı sayısı (yorumlar ayıklanmış) ÜÇÜ BİRDEN
     aynı şeyi söyler. Mühür kalkıp çağıran bağlanmazsa ölü kapı mühürsüz
     kalır; çağıran bağlanıp mühür kalkmazsa harita yalan söyler. Harita
     okunamazsa yasa KIRMIZI (bakılmayan yer yeşil sayılmaz).

═══ MUTASYON KANITI (karne/anteroom/) ══════════════════════════════════════
  MA1 bir kesikten `kanal` silinir                → 🔴 Y1
  MA2 kesiğe `skora_etkisi: "+%10"` yazılır       → 🔴 Y5
  MA3 `acik` bir kaleme brandGold verilir         → 🔴 Y3
  MA4 park edilmiş duruşa `yuzey` atanır          → 🔴 Y4
  MA5 EN dizesine "LAST CHANCE" konur             → 🔴 Y6
  MA6 EN dizesinde kesik "THE VOW" olur           → 🔴 Y8
  MA7 TR'den bir anahtar silinir                  → 🔴 Y9
  MA8 dedektör körleştirilir (vakum sınavı)       → 🔴 (yeşil DÖNMEMELİ)
  MA9 "MEETS TODAY'S TARGET" iki dile geri konur  → 🔴 Y11
  MA10 çip etiketi olmayan anahtara bağlanır      → 🔴 Y12
  MA11 mühür silinir, çağıran bağlanmaz           → 🔴 Y13
  MA12 dışarıdan çağıran eklenir, mühür kalır     → 🔴 Y13
  MK  KONTROL: meşru bir metin düzeltmesi         → 🟢 KALMALI
"""
import json
import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

KOK = Path(__file__).resolve().parents[2]
ICERIK = KOK / "ContentPacks/anteroom/anteroom-icerik.json"
DIZE_EN = KOK / "ContentPacks/anteroom/Anteroom.en.strings.pending"
DIZE_TR = KOK / "ContentPacks/anteroom/Anteroom.tr.strings.pending"
SWIFT_DIZIN = KOK / "CryptoHighway/Components/LFAGame/Anteroom"
KAYNAK_DIZIN = KOK / "CryptoHighway"
GATE = SWIFT_DIZIN / "AnteroomGate.swift"
LOCALIZABLE = {
    "EN": KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "TR": KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}
# Anatomi haritası — anatomi_omurga_guard.py ile AYNI kaynak (tek gerçek).
YUZEYLER = Path.home() / ".claude/plans/piksel/yuzeyler.json"

# Y13 — mühür işareti ve AnteroomGate'in dışarıdan çağrılabilir tipleri.
MUHUR_ISARETI = "MÜHÜRLÜ — ULAŞILAMAZ"
GATE_TIPLERI = re.compile(
    r"\b(AnteroomCut|AnteroomLoadout|AnteroomCutJudge|AnteroomStanding|AnteroomStandingSource|"
    r"AnteroomStandingGate|AnteroomProgress|AnteroomOperationLine)\b"
)

# Y11 — uydurma uyum sözlüğü (koşulun mekanik ekseni yok).
UYDURMA_UYUM = [
    "meets today", "fits today", "matches today", "suits today", "today's target",
    "meets the condition", "fits the condition", "matches the condition",
    "hedefine uyar", "koşuluna uyar", "kosuluna uyar", "koşula uyar", "kosula uyar",
    "bugüne uyar", "bugune uyar", "bugünün hedefi", "bugunun hedefi",
]

# Sunucu deposu — iki aday (ana çalışma kopyası + worktree'ler).
SUNUCU_ADAYLARI = ortak_adaylar("ev")

# Kalem taşıyan bölümler — hepsi `kanal` ZORUNLU.
KALEM_BOLUMLERI = ["mantralar", "okumalar", "gunun_operasyonu", "kesikler", "durus_slotlari", "kisa_liste_suzgeci"]

# Y2 — kanal adı → (dosya, ROL deseni). Varlık değil ROL aranır.
KANAL_KANITI = {
    "streak": ("src/features/lfa/lfa.socket.ts", r"recordActivity\s*\(\s*userId\s*,\s*['\"]EXECUTE['\"]"),
    "omegatsu-zinciri": ("prisma/schema.prisma", r"longestChainCount\s+Int"),
    "gunluk-gorev": ("src/app.ts", r"app\.use\(\s*['\"]/daily-challenge['\"]"),
    "tanima-user-record": ("src/features/user/user-record.service.ts", r"export const REKOR_ANAHTARLARI"),
    "acik-herkese": (None, None),  # kapı YOK — kanıtı Y3+Y5'in kendisidir
}

ACILIYET = [
    "last chance", "son şans", "son sans", "hurry", "acele",
    "expires", "süre doluyor", "sure doluyor", "geri sayım", "geri sayim",
    "only today", "sadece bugün", "sadece bugun", "time is running out",
    "kalan süre", "kalan sure", "don't miss", "kaçırma", "kacirma",
]

SAKINLESTIRME = [
    "don't worry", "dont worry", "no pressure", "take it easy",
    "it's okay", "its okay", "endişelenme", "endiselenme", "merak etme",
    "acelesi yok", "sorun değil", "sorun degil", "rahat ol", "üzülme", "uzulme",
]

CAKISAN_ADLAR = ["vow", "oath", "sworn", "unsworn", "yemin", "ant iç", "ant ic"]

ETKI_ALANLARI = ["skora_etkisi", "combo_etkisi", "drop_etkisi", "siralama_etkisi"]

DIZE_DESENI = re.compile(r'^\s*(?:/\*\s*(?P<muhur>\[K\])\s*\*/\s*)?"(?P<anahtar>[^"]+)"\s*=\s*"(?P<deger>.*)"\s*;\s*$')


def dizeleri_oku(yol: Path):
    """`.strings` dosyasını (anahtar → (değer, mühürlü mü)) sözlüğüne çevirir."""
    sonuc = {}
    for satir in yol.read_text(encoding="utf-8").splitlines():
        m = DIZE_DESENI.match(satir)
        if m:
            sonuc[m.group("anahtar")] = (m.group("deger"), m.group("muhur") is not None)
    return sonuc


def kalemleri_topla(veri):
    for bolum in KALEM_BOLUMLERI:
        for i, kalem in enumerate(veri.get(bolum, [])):
            etiket = kalem.get("id") or kalem.get("modifierId") or f"{bolum}[{i}]"
            yield bolum, etiket, kalem


def kosu():
    ihlaller = []
    if not ICERIK.exists():
        return [f"Y0 · içerik dosyası YOK: {ICERIK}"], {}

    veri = json.loads(ICERIK.read_text(encoding="utf-8"))
    # `aciklama` bir kanal DEĞİL, kümenin kendi başlığıdır — ayıklanır.
    kanal_kumesi = {k for k in veri.get("_kanal_kumesi", {}) if k != "aciklama"}
    sayac = {"kalem": 0, "dize": 0, "swift": 0}

    # ── Y1 · KANALSIZ İÇERİK YOK ────────────────────────────────────────
    for bolum, etiket, kalem in kalemleri_topla(veri):
        sayac["kalem"] += 1
        kanal = kalem.get("kanal")
        if not kanal:
            ihlaller.append(f"Y1 · {bolum}/{etiket}: `kanal` YOK — kanalsız içerik üretilmez")
        elif kanal not in kanal_kumesi:
            ihlaller.append(f"Y1 · {bolum}/{etiket}: `kanal`='{kanal}' kapalı kümede YOK")

    # ── Y2 · KANAL KANITI CANLI ─────────────────────────────────────────
    #
    # ⚠ ÇOK-ADAY: sunucu deposunun ana kopyası ile worktree'leri AYRI DALLARDA
    #   durabilir ve biri ötekinde olmayan dosyayı taşıyabilir. Ölçüldü
    #   (2026-09-10): ana kopyada `user-record.service.ts` YOK, worktree
    #   `kusak-0`'da VAR. İlk adayı seçip "kanıt yok" demek YANLIŞ ALARM olurdu
    #   ve yanlış alarm veren nöbet bir hafta içinde kapatılır. Bu yüzden her
    #   aday ayrı denenir, EN AZ İHLAL vereni seçilir ve HANGİSİ olduğu BASILIR.
    adaylar = [p for p in SUNUCU_ADAYLARI if (p / "src/app.ts").exists()]
    if not adaylar:
        ihlaller.append(
            "Y2 · sunucu deposu BULUNAMADI — kanal kanıtı OKUNAMADI. "
            "Bakılmayan yer yeşil sayılmaz (vakum başarı yasağı)."
        )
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

        karne = [(len(aday_ihlalleri(k)), k) for k in adaylar]
        karne.sort(key=lambda t: t[0])
        _, secilen = karne[0]
        sayac["sunucu"] = secilen.name   # klasör adı: çıktı (ve karne) kişisel yol taşımaz
        ihlaller.extend(aday_ihlalleri(secilen))

    # ── Y3 · KAZANILAN ≠ SATIN ALINAN ───────────────────────────────────
    for bolum, etiket, kalem in kalemleri_topla(veri):
        edinim = kalem.get("edinim")
        token = kalem.get("token")
        if edinim is None or token is None:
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
        parkli = str(kalem["durum"]).startswith("PARK")
        yuzey = kalem.get("yuzey")
        if parkli and yuzey is not None:
            ihlaller.append(f"Y4 · {bolum}/{etiket}: PARK edilmiş kalem yüzeye bağlı ('{yuzey}') — ölü varış")
        if not parkli and yuzey is None:
            ihlaller.append(f"Y4 · {bolum}/{etiket}: park DEĞİL ama yüzeyi yok — sahipsiz kalem")

    # ── Y5 · LFA DONUK ──────────────────────────────────────────────────
    for kesik in veri.get("kesikler", []):
        etiket = kesik.get("id", "?")
        for alan in ETKI_ALANLARI:
            if kesik.get(alan) != "yok":
                ihlaller.append(f"Y5 · {etiket}: {alan}='{kesik.get(alan)}' — kesik LFA'ya DOKUNAMAZ")
        if kesik.get("satis") != "satilmaz":
            ihlaller.append(f"Y5 · {etiket}: satis='{kesik.get('satis')}' — kesik satılamaz")
        if kesik.get("odul") != "yok":
            ihlaller.append(f"Y5 · {etiket}: odul='{kesik.get('odul')}' — kesiğin karşılığı ödül DEĞİLDİR")

    # ── Y6/Y7/Y8 · metin sözlükleri (JSON oda satırları + iki dize dosyası) ──
    metin_kaynaklari = []
    for op in veri.get("gunun_operasyonu", []):
        for k in ("oda_satiri_EN", "oda_satiri_TR"):
            if op.get(k):
                metin_kaynaklari.append((f"json/{op.get('modifierId')}/{k}", op[k]))
    for kesik in veri.get("kesikler", []):
        for k in ("ad_EN", "ad_TR", "govde_EN", "govde_TR"):
            if kesik.get(k):
                metin_kaynaklari.append((f"json/{kesik.get('id')}/{k}", kesik[k]))

    dize_tablolari = {}
    for etiket, yol in (("EN", DIZE_EN), ("TR", DIZE_TR)):
        if not yol.exists():
            ihlaller.append(f"Y9 · dize dosyası YOK: {yol.name}")
            continue
        tablo = dizeleri_oku(yol)
        dize_tablolari[etiket] = tablo
        sayac["dize"] += len(tablo)
        for anahtar, (deger, _) in tablo.items():
            metin_kaynaklari.append((f"{etiket}/{anahtar}", deger))

    for yer, metin in metin_kaynaklari:
        alt = metin.lower()
        for söz in ACILIYET:
            if söz in alt:
                ihlaller.append(f"Y6 · {yer}: sahte aciliyet sözlüğü — '{söz}'")
        for söz in SAKINLESTIRME:
            if söz in alt:
                ihlaller.append(f"Y7 · {yer}: sakinleştirme dili — '{söz}'")
        for söz in CAKISAN_ADLAR:
            if re.search(r"\b" + re.escape(söz) + r"\b", alt):
                ihlaller.append(f"Y8 · {yer}: ad çakışması — '{söz}' bu oyunda ZATEN doktrin hattı kuşanmak demek")

    # ── Y9 · DİL PARİTESİ + [K] MÜHRÜ ───────────────────────────────────
    if "EN" in dize_tablolari and "TR" in dize_tablolari:
        en, tr = dize_tablolari["EN"], dize_tablolari["TR"]
        for eksik in sorted(set(en) - set(tr)):
            ihlaller.append(f"Y9 · TR'de EKSİK anahtar: {eksik}")
        for fazla in sorted(set(tr) - set(en)):
            ihlaller.append(f"Y9 · EN'de EKSİK anahtar: {fazla}")
        for anahtar in sorted(set(en) & set(tr)):
            en_deger, en_muhur = en[anahtar]
            tr_deger, tr_muhur = tr[anahtar]
            if en_muhur != tr_muhur:
                ihlaller.append(f"Y9 · {anahtar}: [K] mührü iki dosyada AYRIŞIYOR")
            elif en_muhur and en_deger != tr_deger:
                ihlaller.append(f"Y9 · {anahtar}: [K] doktrin damgası TR'de ÇEVRİLMİŞ — damga EN kalır")

    # ── Y10 · HAREKET KAPISI ────────────────────────────────────────────
    if SWIFT_DIZIN.exists():
        for swift in sorted(SWIFT_DIZIN.glob("*.swift")):
            sayac["swift"] += 1
            govde = swift.read_text(encoding="utf-8", errors="replace")
            # Yorum satırlarını AYIKLA — yorum kodu taklit eder.
            kod = "\n".join(s for s in govde.splitlines() if not s.lstrip().startswith("//"))
            if re.search(r"\bwithAnimation\s*\(", kod):
                ihlaller.append(f"Y10 · {swift.name}: doğrudan `withAnimation(` — RDLMotion kapısını atlar")
            if "repeatForever" in kod and "onDisappear" not in kod:
                ihlaller.append(f"Y10 · {swift.name}: `repeatForever` var ama `onDisappear` YOK")

    # ── Y11 · UYDURMA UYUM YOK ──────────────────────────────────────────
    # Koşulun mekanik ekseni yok; "uyar" hükmü türetilemez. Aynı metin
    # kaynakları (JSON oda satırları + kesik alanları + iki dize dosyası).
    for yer, metin in metin_kaynaklari:
        alt = metin.lower()
        for söz in UYDURMA_UYUM:
            if söz in alt:
                ihlaller.append(f"Y11 · {yer}: uydurma uyum — '{söz}' (koşulun mekanik ekseni yok)")

    # ── Y12 · ÇİP ETİKETİ CANLI ─────────────────────────────────────────
    # Varlık değil TANIM aranır: `"anahtar" = "` satır başında.
    cipler = veri.get("kisa_liste_suzgeci", [])
    sayac["cip"] = len(cipler)
    for dil, yol in LOCALIZABLE.items():
        if not yol.exists():
            ihlaller.append(f"Y12 · {dil} Localizable.strings BULUNAMADI — çip etiketi doğrulanamadı")
            continue
        canli = yol.read_text(encoding="utf-8", errors="replace")
        for cip in cipler:
            anahtar = cip.get("etiket_anahtari") or ""
            if not re.search(r'^\s*"' + re.escape(anahtar) + r'"\s*=\s*"', canli, flags=re.M):
                ihlaller.append(f"Y12 · {cip.get('id')}: etiket anahtarı '{anahtar}' {dil} Localizable'da TANIMSIZ — ham anahtar basılır")

    # ── Y13 · MÜHÜR ↔ HARİTA ↔ ÇAĞRI ────────────────────────────────────
    if not GATE.exists():
        ihlaller.append("Y13 · AnteroomGate.swift YOK — mühür okunamadı")
    else:
        muhurlu = MUHUR_ISARETI in GATE.read_text(encoding="utf-8", errors="replace")
        # Klasör DIŞI çağrılar — yorumlar ayıklanır (yorum kodu taklit eder).
        disaridan = []
        for swift in KAYNAK_DIZIN.rglob("*.swift"):
            if SWIFT_DIZIN in swift.parents:
                continue
            govde = swift.read_text(encoding="utf-8", errors="replace")
            govde = re.sub(r"/\*.*?\*/", "", govde, flags=re.S)
            kod = "\n".join(s for s in govde.splitlines() if not s.lstrip().startswith("//"))
            if GATE_TIPLERI.search(kod):
                disaridan.append(swift.relative_to(KOK).as_posix())
        sayac["gate_cagri"] = len(disaridan)

        halka = None
        if YUZEYLER.exists():
            try:
                harita = json.loads(YUZEYLER.read_text(encoding="utf-8"))
                for y in harita.get("yuzeyler", []):
                    if y.get("ad") == "AnteroomGate":
                        halka = y.get("halka")
                        break
            except (OSError, ValueError):
                halka = None
        if halka is None:
            ihlaller.append(f"Y13 · yuzeyler.json OKUNAMADI ya da AnteroomGate kaydı yok ({YUZEYLER}) — bakılmayan yer yeşil sayılmaz")
        else:
            haritada_olu = (halka == "ULASILAMAZ")
            if muhurlu and disaridan:
                ihlaller.append(f"Y13 · mühür duruyor ama dışarıdan {len(disaridan)} çağrı var — mühür bayat ya da çağrı kaçak: {', '.join(disaridan[:3])}")
            if not muhurlu and not disaridan:
                ihlaller.append("Y13 · mühür kalkmış ama AnteroomGate'i hâlâ kimse çağırmıyor — ölü kapı mühürsüz")
            if haritada_olu != (not disaridan):
                ihlaller.append(f"Y13 · harita '{halka}' diyor, kod {len(disaridan)} dış çağrı sayıyor — harita ile kod ayrışıyor")
            if muhurlu != haritada_olu:
                ihlaller.append(f"Y13 · mühür={'var' if muhurlu else 'yok'} ama harita halka='{halka}' — mühür ile harita ayrışıyor")

    return ihlaller, sayac


def main():
    ihlaller, sayac = kosu()
    print("═" * 74)
    print("THE ANTEROOM — içerik nöbeti")
    print(f"  kalem: {sayac.get('kalem', 0)} · dize: {sayac.get('dize', 0)} · swift: {sayac.get('swift', 0)} · canlı çip: {sayac.get('cip', 0)} · gate dış çağrı: {sayac.get('gate_cagri', '—')}")
    print(f"  kanal kanıtı okunan sunucu kökü: {sayac.get('sunucu', '—')}")
    print("═" * 74)
    if ihlaller:
        for i in ihlaller:
            print(f"🔴 {i}")
        print(f"\n🔴 {len(ihlaller)} İHLAL")
        return 1
    if sayac.get("kalem", 0) == 0 or sayac.get("dize", 0) == 0:
        # Vakum kapısı: hiçbir şey taranmadıysa yeşil YALAN olur.
        print("🔴 VAKUM — hiçbir kalem/dize taranmadı; yeşil bu hâlde anlamsızdır")
        return 1
    print("🟢 TEMİZ — on üç yasa da tutuyor")
    return 0


if __name__ == "__main__":
    sys.exit(main())

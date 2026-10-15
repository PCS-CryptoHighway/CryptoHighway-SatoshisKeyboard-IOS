#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
BEDEL YAZILI, GETİRİ DEĞİL — KAZANÇ BEYANI (2026-09-09)

═══ KUSUR (ölçüldü, iddia değil) ══════════════════════════════════════════════
Quantum Reforge ekranı BEDELİ kuruşuna kadar yazıyor: P1X tam
(`formattedP1xCost` — "asla kısaltılmaz"), Gold, taban ve etkin yüzde, bonus
çipleri ve ıskalama hâlinde TAM kayıp cümlesi. Kazanç tarafında yalnız yeni
AD ve "TIER UPGRADE!" rozeti vardı.

En keskin kanıt: `ItemBlueprint.statName` ("Omegatsu Multiplier", "Fire Stack
Limit"…) yorumlar ayıklanmış taramada TEK bir okuyucuya sahip DEĞİLDİ —
tanımının kendisi dışında SIFIR çağrı. `computeStat` ise 3 yerde okunuyordu
ve üçü de motoru besliyordu (`LFAStore.configureEquipmentStats`), hiçbiri bir
View'e gitmiyordu. 7 bölümlük Reforge rehberinde maliyet/kayıp için ~10 satır
vardı, kazanç için 0.

═══ EN AĞIR RİSK BU NÖBETİN KENDİ KONUSU ══════════════════════════════════════
🔴 LFA MEKANİĞİ DONUK. `base` · `standardScaling` · `paragonScaling` ve
`computeStat` MEKANİKTİR. Kazanç görünürlüğü eklerken *"+1 az geliyor,
çarpanı yükseltelim"* refleksi doğrudan anayasa ihlalidir — ve gösterim
eklerken sessizce ayar yapmak, tam da fark edilmeyecek şekilde olur.

Bu yüzden nöbetin BİRİNCİ yasası formülü ÇİVİLER: beş taslağın on beş
sabiti ve `computeStat` gövdesi ölçülmüş hâliyle burada yazılıdır. Biri
değişirse KIRMIZI — sunum tarafı ne yaparsa yapsın.

═══ YASALAR ═══════════════════════════════════════════════════════════════════
  Y1  FORMÜL DONUK: 15 sabit + 1 taban (`minStat`) + `computeStat` gövdesi birebir.
      Tek bilinçli hizalama (Blok 315, KARAR 109): OMEGATSU taban 1 → 0 +
      `minStat` 1 = motorun `max(1, seviye)`ı (Server blueprint `minStats`
      aynası, `omegatsu_gosterim_guard` O2). Motor DEĞİŞMEDİ; eski taslak
      gösterimi motordan +1 yüksekti.
  Y2  `statName` OKUYUCUSUZ KALAMAZ (kusurun ta kendisi).
  Y3  MOTOR ↔ SUNUM AYRIŞMAZ: hangi taslağın statı GÖSTERİLEBİLİR olduğu
      elle yazılmaz, motorun GERÇEK okuyucularından TÜRETİLİR. Bugün beşin
      üçü bağlı (`cpsMaxLimit` · `mugetsuMultiplier` · `cpsPerTrigger`);
      `ULTIMATE_MASTER` ve `ATACK_MASTER` hiçbir yerde okunmuyor ve olmayan
      bir gücü vaat etmek sessizlikten kötüdür. Yarın biri motora bağlanır
      da sunum listesi güncellenmezse (ya da tersi) KIRMIZI.
  Y4  BEDELİ BASAN YÜZEY KAZANCI DA BASAR: Reforge ekranı maliyeti
      yazıyorsa stat deltasını da yazmalı. Ve bedel bloğunun MÜHÜRÜ durur:
      `formattedP1xCost` + `formattedGoldCost` çapaları yerinde kalmalı —
      kazanç satırı o bloğun YANINA eklenir, İÇİNE değil.
  Y5  DİL: motora bağlı her taslağın `stat.<KOD>` anahtarı EN **ve** TR
      tablolarında GEÇERLİ kayıt olarak var (ham İngilizce `statName`
      doğrudan basılamaz — karışık dilli karar yüzeyi yasağı).
  Y6  VAKUM: çapa ayrıştırılamazsa KIRMIZI, yeşil DEĞİL.

Kullanım:  python3 tools/numbers/kazanc_beyani_guard.py
Çıkış   :  0 yeşil · 1 ihlal · 2 vakum
"""

import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "ortak"))
from kaynak import yorumsuz, strings_kayitlari  # noqa: E402

KOK = pathlib.Path(__file__).resolve().parents[2]
UYGULAMA = KOK / "CryptoHighway"
MODEL = UYGULAMA / "Model/LFAEquipment.swift"
MOTOR = UYGULAMA / "ViewModel/LFAViewModel.swift"
FORGE = UYGULAMA / "View/Main/Forge/QuantumForgeView.swift"
TABLOLAR = {
    "EN": UYGULAMA / "Localization/en.lproj/Localizable.strings",
    "TR": UYGULAMA / "Localization/tr.lproj/Localizable.strings",
}

# ═══ ÇİVİ · MEKANİĞİN SABİTLERİ (2026-09-09 ölçümü) ═══════════════════════
# Bu tablo bir TERCİH değil bir ÖLÇÜMÜN kaydıdır. Değiştirmek isteyen önce
# "LFA mekaniği DONUK" hükmünü kaldırmak zorundadır.
CIVI = {
    "base": {"ultimateMaster": 20.0, "apsMaster": 0.0, "omegatsuMaster": 0.0,
             "fireMaster": 0.0, "atackMaster": 0.0},
    "standardScaling": {"ultimateMaster": 5.0, "apsMaster": 1.0,
                        "omegatsuMaster": 1.0, "fireMaster": 1.0,
                        "atackMaster": 1.0},
    "paragonScaling": {"ultimateMaster": 1.0, "apsMaster": 1.0,
                       "omegatsuMaster": 1.0, "fireMaster": 1.0,
                       "atackMaster": 1.0},
}
# Taban (Blok 315, KARAR 109): yalnız OMEGATSU; ötekiler `nil`.
CIVI_TABAN = {"omegatsuMaster": 1.0}
# `computeStat` gövdesi — boşlukları sıkıştırılmış hâliyle. Okunabilir bir
# çivi, opak bir hash'ten iyidir: bir sonraki okuyucu NEYİN sabitlendiğini
# görür.
CIVI_GOVDE = ("let lvl = max(0, level) "
              "let standard = Double(min(lvl, 10)) * standardScaling "
              "let paragon = Double(max(0, lvl - 10)) * paragonScaling "
              "let deger = base + standard + paragon "
              "guard let taban = minStat else { return deger } "
              "return max(taban, deger)")

# Motorun stat okuduğu YER — türetmenin kaynağı (bu dosya DEĞİŞTİRİLMEZ,
# yalnız okunur).
SUNUM_KAPISI = "motoraBagli"


def vakum(mesaj):
    print("🔴 VAKUM: " + mesaj)
    print("   Çapa ayrıştırılamadıysa ölçüm YAPILMAMIŞTIR; yeşil, 'orada")
    print("   bakmadım'ın da rengidir ([[feedback_vakum_basari]]).")
    return 2


def _es(metin, i, ac="{", kapa="}"):
    if i < 0 or i >= len(metin) or metin[i] != ac:
        return -1
    d = 0
    for j in range(i, len(metin)):
        if metin[j] == ac:
            d += 1
        elif metin[j] == kapa:
            d -= 1
            if d == 0:
                return j
    return -1


def _uye_govdesi(kod, desen):
    m = re.search(desen, kod)
    if m is None:
        return None
    ac = kod.find("{", m.end() - 1)
    son = _es(kod, ac)
    return None if son == -1 else kod[ac + 1:son]


def _sik(metin):
    return re.sub(r"\s+", " ", metin).strip()


def main():
    for ad, p in (("stat modeli", MODEL), ("LFA motoru", MOTOR),
                  ("Reforge ekranı", FORGE)):
        if not p.exists():
            return vakum("%s dosyası yok — %s" % (ad, p))

    model = yorumsuz(MODEL.read_text(encoding="utf-8"))
    motor = yorumsuz(MOTOR.read_text(encoding="utf-8"))
    forge = yorumsuz(FORGE.read_text(encoding="utf-8"))
    ihlal = []

    # ═══ Y1 · FORMÜL DONUK ═══════════════════════════════════════════════
    for uye, beklenen in CIVI.items():
        govde = _uye_govdesi(model, r"var\s+" + uye + r"\s*:\s*Double\s*\{")
        if govde is None:
            return vakum("`var %s: Double { … }` çapası YOK — mekaniğin "
                         "sabitleri ölçülemiyor." % uye)
        okunan = {}
        for m in re.finditer(r"case\s+\.(\w+)\s*:\s*return\s+([-\d.]+)", govde):
            okunan[m.group(1)] = float(m.group(2))
        if not okunan:
            return vakum("`%s` içinde HİÇ `case … return <sayı>` bulunamadı."
                         % uye)
        if okunan != beklenen:
            fark = {k: (beklenen.get(k), okunan.get(k))
                    for k in set(beklenen) | set(okunan)
                    if beklenen.get(k) != okunan.get(k)}
            ihlal.append(
                "🔴 MEKANİK DEĞİŞMİŞ — `%s` çivilenmiş değerlerden ayrıştı "
                "(çivi→okunan): %s. LFA mekaniği DONUKTUR: combo/drop/tier/"
                "sıralama/quantum/pasif değiştirilmez. Kazanç GÖRÜNÜRLÜĞÜ "
                "eklerken formüle dokunmak, tam da fark edilmeyecek biçimde "
                "yapılan ihlaldir." % (uye, fark))

    taban_govde = _uye_govdesi(model, r"var\s+minStat\s*:\s*Double\?\s*\{")
    if taban_govde is None:
        return vakum("`var minStat: Double? { … }` çapası YOK — taban ölçülemiyor.")
    okunan_taban = {m.group(1): float(m.group(2)) for m in re.finditer(
        r"case\s+\.(\w+)\s*:\s*return\s+([-\d.]+)", taban_govde)}
    if okunan_taban != CIVI_TABAN:
        ihlal.append(
            "🔴 MEKANİK DEĞİŞMİŞ — `minStat` çividen ayrıştı (çivi %s · okunan %s)."
            % (CIVI_TABAN, okunan_taban))

    govde = _uye_govdesi(model, r"func\s+computeStat\s*\(\s*level\s*:")
    if govde is None:
        return vakum("`func computeStat(level:)` çapası YOK.")
    if _sik(govde) != CIVI_GOVDE:
        ihlal.append(
            "🔴 MEKANİK DEĞİŞMİŞ — `computeStat` gövdesi çividen ayrıştı.\n"
            "        çivi   : %s\n        okunan : %s" % (CIVI_GOVDE, _sik(govde)))

    # ═══ Y2 · `statName` OKUYUCUSUZ KALAMAZ ══════════════════════════════
    okuyucu = 0
    for p in sorted(UYGULAMA.rglob("*.swift")):
        kod = model if p.resolve() == MODEL.resolve() else \
            yorumsuz(p.read_text(encoding="utf-8", errors="replace"))
        for m in re.finditer(r"\bstatName\b", kod):
            # Tanımın KENDİSİ okuyucu değildir.
            if re.match(r"\s*:\s*String\s*\{", kod[m.end():m.end() + 20]):
                continue
            okuyucu += 1
    if okuyucu == 0:
        ihlal.append(
            "`statName` hiçbir yerde OKUNMUYOR (tanımı dışında sıfır çağrı) — "
            "kusurun ta kendisi geri gelmiş: oyuncu bedeli kuruşuna kadar "
            "görüyor, kazandığı şeyi hiç görmüyor.")

    # ═══ Y3 · MOTOR ↔ SUNUM AYRIŞMAZ ═════════════════════════════════════
    motor_kumesi = set(re.findall(
        r"ItemBlueprint\.(\w+)\s*\.\s*computeStat\s*\(", motor))
    if not motor_kumesi:
        return vakum("`LFAViewModel` içinde `ItemBlueprint.X.computeStat(` "
                     "çağrısı YOK — motorun okuduğu taslak kümesi türetilemiyor.")

    sunum_govde = _uye_govdesi(model, r"var\s+" + SUNUM_KAPISI + r"\s*:\s*Bool\s*\{")
    if sunum_govde is None:
        return vakum("`var %s: Bool { … }` çapası YOK — sunum listesi "
                     "okunamıyor." % SUNUM_KAPISI)
    sunum_kumesi = set()
    for m in re.finditer(r"case\s+([^:]+):\s*return\s+true", sunum_govde):
        sunum_kumesi |= set(re.findall(r"\.(\w+)", m.group(1)))
    if not sunum_kumesi:
        return vakum("`%s` içinde `return true` dalı YOK — sunum kümesi boş "
                     "küme; boş kümede her iddia doğrudur." % SUNUM_KAPISI)

    if motor_kumesi != sunum_kumesi:
        ihlal.append(
            "MOTOR ↔ SUNUM AYRIŞTI. Motor gerçekten şunları okuyor: %s. "
            "Sunum şunları gösterilebilir sayıyor: %s. Fazlalık = OLMAYAN bir "
            "gücü vaat etmek; eksik = KAZANILAN gücü gizlemek. Liste elle "
            "yazılmaz, motordan türetilir."
            % (sorted(motor_kumesi), sorted(sunum_kumesi)))

    # ═══ Y4 · BEDELİ BASAN YÜZEY KAZANCI DA BASAR ════════════════════════
    bedel_capalari = [c for c in ("formattedP1xCost", "formattedGoldCost",
                                  'forge.label.cost') if c in forge]
    if len(bedel_capalari) < 2:
        return vakum("Reforge ekranında bedel çapaları bulunamadı (%s) — "
                     "'bedel yazılı mı' sorusu ölçülemiyor." % bedel_capalari)
    if "statDeltaMetni" not in forge:
        ihlal.append(
            "Reforge ekranı bedeli basıyor (%s) ama KAZANCI basmıyor "
            "(`statDeltaMetni` yok). Ödeme kararının bir yarısı ekranda, "
            "öteki yarısı görünmez." % ", ".join(bedel_capalari))
    # Bedel bloğunun mührü: kazanç satırı onun YANINA eklenir, İÇİNE değil.
    bedel_govde = _uye_govdesi(
        forge, r"func\s+costAndChanceSection\s*\(")
    if bedel_govde is None:
        return vakum("`costAndChanceSection` çapası YOK — bedel bloğunun "
                     "mührü ölçülemiyor.")
    for capa in ("formattedP1xCost", "formattedGoldCost"):
        if capa not in bedel_govde:
            ihlal.append(
                "`costAndChanceSection` içinden `%s` KAYBOLMUŞ — o metinler "
                "tarihli düzeltmelerin (kısaltılmış maliyet yalanı · half-up "
                "yuvarlama) mührüdür ve dokunulmaz." % capa)

    # ═══ Y5 · DİL — EN + TR BİRLİKTE ═════════════════════════════════════
    # Kod adı (`omegatsuMaster`) → ham değer (`OMEGATSU_MASTER`) eşlemesi
    # enum'un KENDİSİNDEN okunur; elle yazılan bir tablo ilk yeniden
    # adlandırmada ayrışırdı.
    ham = dict(re.findall(r"case\s+(\w+)\s*=\s*\"([A-Z_]+)\"", model))
    if not ham:
        return vakum("`ItemBlueprint` ham değerleri ayrıştırılamadı.")
    tablo_kayit = {}
    for dil, yol in TABLOLAR.items():
        if not yol.exists():
            return vakum("%s dize tablosu yok — %s" % (dil, yol))
        tablo_kayit[dil] = strings_kayitlari(yol.read_text(encoding="utf-8"))
    for kod_adi in sorted(sunum_kumesi):
        if kod_adi not in ham:
            ihlal.append("`%s` için ham değer bulunamadı — enum ile sunum "
                         "listesi ayrışmış." % kod_adi)
            continue
        anahtar = "stat." + ham[kod_adi]
        for dil in TABLOLAR:
            if anahtar not in tablo_kayit[dil]:
                ihlal.append(
                    "`%s` %s tablosunda GEÇERLİ kayıt olarak YOK — ham "
                    "İngilizce `statName` ekrana düşer ve karar yüzeyi karışık "
                    "dilli olur." % (anahtar, dil))

    if ihlal:
        print("🔴 KAZANÇ BEYANI KIRILDI — %d ihlal:" % len(ihlal))
        for s in ihlal:
            print("   ✕ " + s)
        print("   Bedelin kuruşuna kadar yazıldığı bir ekranda kazancın hiç")
        print("   yazılmaması bir eksiklik değil, bir ASİMETRİDİR.")
        return 1

    print("✅ Kazanç beyanı ayakta: mekanik çivili (15 sabit + 1 taban + computeStat "
          "gövdesi birebir) · `statName` %d okuyucu · motor↔sunum aynı küme "
          "%s · Reforge bedeli VE kazancı basıyor (bedel bloğunun mührü "
          "yerinde) · %d stat adı EN+TR"
          % (okuyucu, sorted(motor_kumesi), len(sunum_kumesi)))
    return 0


sys.exit(main())

#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — I-P14a iskelet: P14 «Valuation pace» kipi YALNIZ sabitlerden, eski build iskelet, P06 dalı bayt bayt aynı

P14 `zamana-yayma`nın ikinci dersidir (P14-PLAN §0 · §3 ders 9 · KARAR 149). Eski iOS (P14'ü bilmeyen) ekranı
sabitlerden kurar: P14 sabitleri P06'nın kurulum anahtarlarını taşırsa P06'nın ekranını açar ve P06 gövdesi yollar
→ Server reddeder → kırık ekran. Kapı: P14 sabitlerinde `PARCALAR` / `KUR_MUM_IV` / `KUR_MUM_N` YOK.

  G1 KİP (swiftc) — `SKP14Kip.p14Mu` (saf blok P14-KIP-SAF) P14 sabit kümesinde `true`; ayırt edici anahtarlardan
     BİRİ eksikse, P06 kurulum anahtarlarından BİRİ eklenirse ve P06 kümesinde `false`.
  G2 ESKİ BUILD — `SKYaymaKurulumu` (P06) `PARCALAR` + `KUR_MUM_IV` + `KUR_MUM_N`i ZORUNLU okur ve P14 kümesi üçünü
     de taşımaz → eski build `nil` → `SKKalipIskeleti()` (dürüst boş); iskelet dalı gövdede.
  G3 DAĞITIM + P06 DİFF 0 — gövde önce `SKP14Kurulumu` sorar, P14 kendi görünümüne gider; eklenen dağıtım satırları
     çıkarılınca `SKKalipZamanaYayma.swift` taban `4c15a766` ile BAYT BAYT aynı (P06 yayında). İki adlı istisna:
     X313 (kilit sebebinin BAĞLANIYOR satırı) · X347 (sayaç ortak geri sayım biçiminde + VoiceOver etiketi).
  G4 RENK YARGISIZ (plan S7) — gösterge rengi UCUZ `veri`, öteki `soluk`; P14 dosyalarında `rdlZarar` / amber yok.
  G5 SUNUCUDAN (T1) — istemci puan/pay hesaplamaz: P14 dosyalarında `HIZ_EGRISI` · `YETIS_KAT` · `GOSTERGE_PENCERE` ·
     `MIN_DOLUM` yalnız kip kümesinde anılır (okunmaz); `log(` / `exp(` / `sqrt(` yok; ibre sunucunun `puan`ından.
  G6 SEÇİM VARSAYILANSIZ (pilot :551) — `secim` opsiyonel doğar, segment `secili: secim`.
  G7 KARE 3 SAF (ders 3) — `SKP14Tablo` / `SKP14Defter` söz taşımaz (etiket çağırandan, `AppLocale` yok); DEĞER ve NET
     yalnız `canliVar`la; not ham değerleri plan §3 kümesi (`nobuy` · `dry` · `void` · `nogauge`); not varsa pay
     hücresi notu yazar, not satırı `soluk`.
  G8 TABLO BAŞLIĞI ÇAĞIRANDAN, P06 ÇİZİMİ AYNEN (orkestra KARAR) — `SKIkiPlanTablosu.basliklar` varsayılanı
     `SKIkiPlan.allCases` (ad + renk); başlık satırı yalnız `basliklar`dan; P06 çağrıları `basliklar:` geçirmez;
     eklenen satırlar geri alınınca `SKP06Parcalari.swift` ca16dc15 ile bayt bayt aynı (özet); P14 başlıkları
     `SKP14Plan.tabloBasliklari` (DÜZ karşılaştırma rolü, HIZLI `veri`).
  G9 BAĞLAMA (S-P14-2a) — önizleme yalnız `SKTrainServisi.p14Onizleme` (sorgu `SKTrainP14Istek.onizlemeSorgusu`),
     tur yalnız `SKTrainP14Istek.turKarari` ile; gösterge ŞİMDİKİ seçimin önizlemesinden; kilit sırası PİLOTLA aynı
     (`P14-Y032` :548-551, denetim I-P14a E1): süren sefer → OFFLINE (besleme · önizleme hatası · canlı fiyat yok) →
     önizleme yok (ara hâl 1: «—», gösterge sözü YOK) → gösterge yok (ara hâl 2) → seçim. SÖZLEŞME PROBU: Server'ın gerçek `p14Onizlemesi` cevapları (tsx) →
     `sk_p14_t9_probe` (swiftc, `SKTrainModelleri.swift` + `SKHamJSON` kesiti) çözer + iOS isteklerini yazar → Server
     Zod'u (`P14OnizlemeSorgusuSemasi` · `TurAcGovdesiSemasi` · `P14KarariSemasi`, strict) geçirir. Server kökü
     `ortak_kok` (yoksa ÖLÇÜLEMEDİ, yeşil sayılmaz).
  G10 KİLİT SEBEBİ KESİLMEZ (orkestra KARAR 2026-11-06, rol kuralı) — `SKPiyasaParcalari.swift`'teki İKİ kilit sebebi
     satırı da (`SKPiyasaBirincilTus` · ikincil tuş) cümle rolüyle (`.satirMetni`, pilot `msg`) en çok 2 satıra sarar
     (`lineLimit(2)` + dikey `fixedSize`), tek satır sözleşmesi (`skTekSatir`) YOK: `.etiket` + tek satır + harf aralığı
     P14 EN «No gauge yet…» cümlesini kesiyordu.
  G11 KART ADIMI (S-P14-2c, K7) — `SKTrainDersKartiDTO.adim` opsiyonel (eski Server'da yok); `SKDersKarti.sureMetni`
     `adim` dalını `yayma`dan ÖNCE sorar (P14'te P06 «SLICE» sözü basılmaz), üç anahtar `sk.train.kart.adim.{1m,1h,1d}`
     dize olarak, çoğul `sayi`da; tanınmayan aralık «satır yok».
  G12 KARE 3/4 SÖZLEŞMESİ (I-P14b-0) — Server'ın GERÇEK P14 motoru (`p14Kalibi` + `p14GorunurDurum` + `p14Karnesi`, kural
     fikstürü gerçek BTC 1d) görünür durum + karne üretir, Server Zod'undan geçer; iOS `SKTrainP14GorunurDurumu` ·
     `SKTrainP14KarnesiDTO` doğrudan ve ham `SKHamJSON` yolundan çözer (pay 0–100 · canlısız nil · VOID'li karne · cümle).
     Statik: `payHucresi` payı çarpmaz (Server zaten yüzde); `SKP14PlanDegeri(_:)` P1X'i `SKTrainPara.dolar`la çevirir;
     `SKKalipKarnesi` `case "P14"` ücret oranı + şablon + sefer hâliyle çağrılır, `varMi` P14'ü SAYAR ve `SKP14Karnesi` kare 4'ü
     S-P14-2d sözleriyle çizer (I-P14b: CASH LEFT · FILLS · CHEAP STEPS · VOID STEPS · karne notu; hesap yok, değerler DTO'dan).
  G13 KARE 3 (I-P14b) — süren tur görünür durumu çözülünce `SKP14KosuYuzeyi` (P14 kalıbı); sayacın evresi saf blok
     P14-KOSU-SAF'tan (swiftc: sıradaki · bitiş · adım anı · bitiş anı · tamam vakaları); defter sözleri `train:p14.defter.*`
     (VOID · not · gösterge), tablo etiketleri CASH LEFT · FILLS · PICK S-P14-2d'den; kare 2 kilit/ret satırları P14 sözleri
     (`kur.aktif` · `kur.cevrimdisi` · `kur.aliniyor` · `kur.alimYok*`, P06'nın `yayma.suruyorSatir` / `yayma.cevrimdisi` değil);
     `SKTrainHatasi.gostergeYok` MARKET_OFFLINE `GOSTERGE_YOK` nedeninden; istemci fiyat/pay çarpmaz (`* 100` yok).

P14 sabit kümesi P14-PLAN §3 «Ders sabitleri»nden; G1 ayrıca Server `src/content/sk/train/dersler/p14.json`un (C-P14)
anahtar kümesinin bu kümeyle BİREBİR aynı olduğunu iddia eder (dosya yoksa ÖLÇÜLEMEDİ).
Kök: `SK_P14_KOK` (mutasyon sınavı geçici kopyayı verir), yoksa repo.
"""
from __future__ import annotations

import hashlib
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

REPO = Path(__file__).resolve().parents[2]
KOK = Path(os.environ.get("SK_P14_KOK") or REPO)
PAR = KOK / "CryptoHighway/SK/Train/SKP14Parcalari.swift"
P14G = KOK / "CryptoHighway/SK/Train/Kalip/SKKalipZamanaYaymaP14.swift"
YAY = KOK / "CryptoHighway/SK/Train/Kalip/SKKalipZamanaYayma.swift"
KARNE_K = KOK / "CryptoHighway/SK/Train/SKKalipKarnesi.swift"
P14K = KOK / "CryptoHighway/SK/Train/SKP14Karnesi.swift"
P14KOSU = KOK / "CryptoHighway/SK/Train/SKP14Kosu.swift"
KART = KOK / "CryptoHighway/SK/Train/SKDersKarti.swift"
PIYASA = KOK / "CryptoHighway/SK/Bilesen/SKPiyasaParcalari.swift"
P06PAR = KOK / "CryptoHighway/SK/Train/SKP06Parcalari.swift"
P06KAR = KOK / "CryptoHighway/SK/Train/SKP06Karnesi.swift"
MODELLER = KOK / "CryptoHighway/SK/Train/SKTrainModelleri.swift"
SERVIS = KOK / "CryptoHighway/SK/Train/SKTrainServisi.swift"
HAM_JSON = KOK / "CryptoHighway/SK/Ekranlar/SKM3KokYoklamasi.swift"
# X44: mutasyon kopyası (`SK_P14_KOK`) bu iki aracı da taşıyorsa kopyadakini okur (prob + üretici mutantları); yoksa depodaki.
def _arac(yol: str) -> Path:
    return KOK / yol if (KOK / yol).is_file() else REPO / yol


P14_PROBE = _arac("tools/numbers/sk_p14_t9_probe.swift")
P14_ZOD = _arac("tools/numbers/sk_p14_sozlesme_zod.ts")
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"

# P14-PLAN §3 · Ders sabitleri (anahtarlar).
P14_SABITLERI = {"FEE", "SEMBOLLER", "TUTARLAR", "ADIMLAR", "ARALIKLAR", "CFG_SYM", "CFG_AMOUNT", "CFG_N", "CFG_IV",
                 "BERABERE", "GOSTERGE_PENCERE", "ALIM_BOLGESI", "HIZ_EGRISI", "YETIS_KAT", "MIN_DOLUM", "BASLANGICLAR"}
AYIRT = {"GOSTERGE_PENCERE", "HIZ_EGRISI", "ALIM_BOLGESI", "YETIS_KAT", "MIN_DOLUM", "BASLANGICLAR", "ADIMLAR"}
P06_KURULUM = {"PARCALAR", "KUR_MUM_IV", "KUR_MUM_N"}
# P06 `dersler/p06.json` sabit anahtarları (SKYaymaKurulumu'nun okudukları + FEE · BERABERE).
P06_SABITLERI = {"FEE", "SEMBOLLER", "TUTARLAR", "PARCALAR", "ARALIKLAR", "CFG_SYM", "CFG_AMOUNT", "CFG_N", "CFG_IV",
                 "KUR_MUM_IV", "KUR_MUM_N", "BERABERE"}
# `git show 4c15a766:CryptoHighway/SK/Train/Kalip/SKKalipZamanaYayma.swift | shasum -a 256`
P06_TABAN_OZET = "f4c953d864c9b634e3222817cda1580919259b35311a095be583597da5ab2196"
DAGITIM = ("        // P14-PLAN §3 ders 9 (KARAR 149): kip YALNIZ sabitlerden — P14 kendi dosyasında, P06 dalı aşağıda aynen.\n"
           "        if let p14 = SKP14Kurulumu(baglam.ders.sabitler) {\n"
           "            SKKalipZamanaYaymaP14(baglam: baglam, kurulum: p14)\n"
           "        } else if let k = SKYaymaKurulumu(baglam.ders.sabitler) {\n")
# X313 P14 (TF 2017 gezdirme 2 · X302 emsali): P06 kilit sebebinin BAĞLANIYOR satırı — taban özetinden önce
# çıkarılan TEK ek (DAGITIM gibi); geri kalan P06 dalı yine 4c15a766 ile bayt bayt aynı.
X313_EK = ("        // X313 P14 (X302 emsali, plan § 0.3): besleme bağlanma süresi içindeyse (`SKTerminalTazelik.baglanmaMs`,\n"
           "        // süre dolunca okuyucu `.cevrimdisi` verir) BAĞLANIYOR — OFFLINE yalnız bağlantı gerçekten yokken.\n"
           "        if durum == .baglaniyor && !onizlemeCevrimdisi(sembol) { return AppLocale.t(\"sk.rozet.baglaniyor\", value: \"CONNECTING\") }\n")
# X347 (TF 2017, bağımsız denetim tur 7 madde 6 · orkestra KARAR 2026-11-16, plan § 0.3 rol kuralı «aynı rol = aynı görünüm»):
# P06 koşusunun SAYACI uygulamanın ortak canlı geri sayım biçimini basar (`SKM3Bicim.geriSayim`: uzakken «23 sa 59 dk»,
# son 5 dakikada «4:59») — eski `SKIkiPlanSunum.sure` 5 dk – 1 sa bandında dakika:saniye basıp 10 sn'lik takvimde onar
# onar atlıyordu. Çivi P06 DALININ GERİ KALANINI korur (ders içeriği, sözler, tablo, grafik, kilit sebepleri): taban
# özetinden önce yalnız bu İKİ ifade eski hâline çevrilir ve sayacın VoiceOver etiketi (TEK ek) çıkarılır; başka her
# bayt 4c15a766 ile aynı kalmalı. İki yeni ifade de tam BİRER kez bulunmalı (sayaç eski biçime dönemez).
X347_SAYAC = (
    ("                        Text(verbatim: kalanMs > 0 ? SKM3Bicim.geriSayim(kalanMs / 1_000)\n",
     "                        Text(verbatim: kalanMs > 0 ? SKIkiPlanSunum.sure(kalanMs)\n"),
    ("                             : SKM3Bicim.geriSayim(kalanMs / 1_000))\n",
     "                             : SKIkiPlanSunum.sure(kalanMs))\n"),
)
X347_EK = ("                            // X347 (plan § 0.3 rol kuralı): sayaç uygulamanın ortak canlı geri sayım biçiminde (`SKM3Bicim.geriSayim`,\n"
           "                            // kadansın çözünürlüğü); VoiceOver kısaltmayı değil süreyi okur, sayaç bitince görünen sözü.\n"
           "                            .accessibilityLabel(kalanMs > 0 ? SKM3Bicim.geriSayimSesli(kalanMs / 1_000)\n"
           "                                                : g.siradakiParcaMs != nil ? AppLocale.t(\"sk.train.ikiplan.fiyatBekleniyor\", value: \"WAITING FOR PRICE\")\n"
           "                                                : g.turBitisMs == nil ? AppLocale.t(\"sk.train.ikiplan.kapaniyor\", value: \"ENDING…\")\n"
           "                                                : SKM3Bicim.geriSayimSesli(0))\n")
# X347b (denetim tur 14 delta 1b, orkestra «UYGULA»): parça geçişinde takvim yeni hedefle kurulur — sayaç takviminin
# kapanışından hemen sonra TEK satır kimlik. Özetten önce çıkarılır; başka her bayt aynı kalır.
X347B_KIMLIK = "                .id(sayac.hedefMs)   // X347b: parça geçişinde hedef değişir — takvim yeni hedefle kurulur (eski yineleyici 60 sn adımda kalmaz)\n"

# #136 · KARAR 169: P06 kilit sırasına eklenen «son işlem» satırı (OFFLINE satırı bayt bayt aynı kalır). Özet hesabında
# çıkarılır; satır yerinde değilse G3 ayrıca kırmızı yakar (eklenti başka yere kaymasın).
X136_ARDI = "        if durum != .canli || onizlemeCevrimdisi(sembol) { return AppLocale.t(\"sk.train.yayma.cevrimdisi\""
X136_EK = ("        // KARAR 169 (#136): akış canlı, sembol sessiz ve önizleme sağlamsa «son işlem»; gerçek kopmada aşağıdaki OFFLINE.\n"
           "        if durum == .sonIslem, SKTerminalTazelik.kilitSonIslem(durumSonIslem: true, veriTamam: !onizlemeCevrimdisi(sembol)) "
           "{ return AppLocale.t(\"sk.train.yayma.sonIslem\", value: \"LAST TRADE: START waits for a fresh price.\") }\n")
# `git show ca16dc15:CryptoHighway/SK/Train/SKP06Parcalari.swift | shasum -a 256`
P06PAR_TABAN_OZET = "fc1ab71827648c0af1e480c6f26880c7c845ebfead26d3f1320abfbb7ebf689d"
BASLIK_EK = ("    /// P14 (orkestra KARAR, I-P14 ayna): sütun başlıkları çağırandan. Varsayılan P06'nın iki planı (ALL NOW · SPREAD,\n"
             "    /// `SKIkiPlan.ad` + `.renk`) — P06 çağrıları geçirmez, çizimi aynen kalır.\n"
             "    var basliklar: [Baslik] = SKIkiPlan.allCases.map { Baslik(ad: $0.ad, renk: $0.renk) }\n"
             "\n"
             "    struct Baslik: Equatable {\n"
             "        let ad: String\n"
             "        let renk: Color\n"
             "    }\n")
# #469: başlık rozeti küçülmez, sığmazsa sözcük arasından sarar (`skSatirSarar()`, sağa yaslı; ref402 AX1 tablo 380 > 356 pt); taban özetine dönerken eski `skTekSatir` satırına çevrilir.
BASLIK_SATIRI = ("                ForEach(Array(basliklar.enumerated()), id: \\.offset) { _, b in\n"
                 "                    Text(verbatim: b.ad).rdlYazi(.rozet).foregroundStyle(b.renk).multilineTextAlignment(.trailing).skSatirSarar()\n")
BASLIK_SATIRI_TABAN = ("                ForEach(SKIkiPlan.allCases) { p in\n"
                       "                    Text(verbatim: p.ad).rdlYazi(.rozet).foregroundStyle(p.renk).skTekSatir()\n")
# I-P14b ekleri (kare 3 PICK sütunu · kare 4 ek tam satırlar · grafik başlıkları): geri alınınca P06 tabanı.
P14B_EKLER = [
    "    /// I-P14b (pilot P14 kare 4 CHEAP STEPS · VOID STEPS): `tamSatir`ın ardından aynı biçimde ek tam satırlar. P06 geçirmez.\n"
    "    var ekTamSatirlar: [TamSatir] = []\n"
    "    /// I-P14b (pilot P14 kare 3 `planTablo` PICK rozeti): seçili sütunun sırası (0 = ilk plan) + rozet sözü çağırandan.\n"
    "    /// P06 `secim` kullanır ve bunu geçirmez — çizimi aynen kalır.\n"
    "    var secimSutunu: Int? = nil\n"
    "    var secimRozeti: String? = nil\n"
    "    /// I-P14b (pilot P14 kare 3 `planTablo` `<span class=\"cizgi\">`): başlık (ve PICK) satırının altında çizgi. P06 geçirmez.\n"
    "    var basliktanSonraCizgi = false\n",
    "            if basliktanSonraCizgi {\n"
    "                Rectangle().fill(Color.rdlCizgi).frame(height: 1)\n"
    "            }\n",
    "            if secim == nil, let i = secimSutunu, let rozet = secimRozeti {\n"
    "                GridRow {\n"
    "                    Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])\n"
    "                    ForEach(basliklar.indices, id: \\.self) { j in\n"
    "                        if j == i {\n"
    "                            SKRozet(metin: rozet, renk: .rdlAmber)\n"
    "                        } else {\n"
    "                            Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])\n"
    "                        }\n"
    "                    }\n"
    "                }\n"
    "            }\n",
    "            ForEach(Array(ekTamSatirlar.enumerated()), id: \\.offset) { _, t in\n"
    "                GridRow {\n"
    "                    Text(verbatim: t.etiket).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk)\n"
    "                        .gridColumnAlignment(.leading).skSatirSarar()\n"
    "                    Text(verbatim: t.deger).rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(t.renk).skSatirSarar(dogalEn: true)\n"
    "                        .gridCellColumns(2)\n"
    "                }\n"
    "            }\n",
    "    /// I-P14b: ortalama çizgilerinin başlıkları çağırandan (P14 FLAT · PACED); `nil` = P06 sözleri (ALL NOW · SPREAD AVG).\n"
    "    var simdiBaslik: String? = nil\n"
    "    var parcaliBaslik: String? = nil\n",
]
P14B_YERINE = [("baslik: simdiBaslik ?? SKIkiPlan.now.ad))", "baslik: SKIkiPlan.now.ad))"),
               ("baslik: parcaliBaslik ?? AppLocale.t(", "baslik: AppLocale.t("),
               # #361 · KARAR 171 N2: seçim rozeti amber (cyan kâr/veri rolü); geri alınınca P06 tabanı.
               ('value: "YOUR PICK"), renk: .rdlAmber)', 'value: "YOUR PICK"), renk: .rdlVurgu)'),
               # #469 (ref402 AX1 «AVG + FEE» %93'e küçülüyordu): satır etiketi küçülmez, sözcük arasından sarar; taban
               # özetine dönerken iki taban satırı (tam satır + satır) eski `skTekSatir`e çevrilir.
               (".gridColumnAlignment(.leading).skSatirSarar()", ".gridColumnAlignment(.leading).skTekSatir()"),
               (".gridColumnAlignment(.leading).skSatirSarar()", ".gridColumnAlignment(.leading).skTekSatir()"),
               # #469: değer hücresi küçülmez (doğal en); ızgara sığmazsa etiket sütunu sarar (ref402 AX1 %94 küçülüyordu).
               ("foregroundStyle(t.renk).skSatirSarar(dogalEn: true)", "foregroundStyle(t.renk).skTekSatir()"),
               ("foregroundStyle(s.simdiRengi).skSatirSarar(dogalEn: true)", "foregroundStyle(s.simdiRengi).skTekSatir()"),
               ("foregroundStyle(s.parcaliRengi).skSatirSarar(dogalEn: true)", "foregroundStyle(s.parcaliRengi).skTekSatir()")]
DAGITIMSIZ = "        if let k = SKYaymaKurulumu(baglam.ders.sabitler) {\n"


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def govde(t: str, imza: str) -> str | None:
    i = t.find(imza)
    if i < 0:
        return None
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        d += {"{": 1, "}": -1}.get(t[k], 0)
        if d == 0:
            return t[j:k + 1]
    return None


def kip_sinavi(yasa: dict[str, list[str]], t: str) -> None:
    m = re.search(r"// P14-KIP-SAF:BAS\n(.*?)// P14-KIP-SAF:SON", t, re.S)
    if not m:
        yasa["G1"].append("saf blok (P14-KIP-SAF) yok")
        return
    saf = m.group(1)
    if re.search(r"^\s*import\s", saf, re.M):
        yasa["G1"].append("saf blok içe aktarma taşıyor")
    vakalar = [("p14", sorted(P14_SABITLERI), True), ("p06", sorted(P06_SABITLERI), False)]
    vakalar += [(f"eksik-{a}", sorted(P14_SABITLERI - {a}), False) for a in sorted(AYIRT)]
    vakalar += [(f"arti-{a}", sorted(P14_SABITLERI | {a}), False) for a in sorted(P06_KURULUM)]
    ana = "let vakalar: [(String, [String], Bool)] = [" + ",".join(
        f'("{ad}", [{",".join(chr(34) + x + chr(34) for x in k)}], {"true" if b else "false"})' for ad, k, b in vakalar) + "]\n"
    ana += 'for (ad, k, b) in vakalar { print(ad, SKP14Kip.p14Mu(Set(k)) == b ? "TAMAM" : "YANLIS") }\n'
    with tempfile.TemporaryDirectory() as td:
        d = Path(td)
        (d / "p.swift").write_text(saf + "\n" + ana, encoding="utf-8")
        r = subprocess.run(["xcrun", "swiftc", str(d / "p.swift"), "-o", str(d / "p")], capture_output=True, text=True,
                           env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR})
        if r.returncode:
            yasa["G1"].append("saf blok derlenmedi: " + r.stderr.strip().splitlines()[0][:160])
            return
        r = subprocess.run([str(d / "p")], capture_output=True, text=True, timeout=30)
    satir = r.stdout.split("\n")
    sonuc = dict(s.split(" ", 1) for s in satir if " " in s)
    if len(sonuc) != len(vakalar):
        yasa["G1"].append(f"probe {len(sonuc)}/{len(vakalar)} vaka döndü")
    for ad, durum in sonuc.items():
        if durum != "TAMAM":
            yasa["G1"].append(f"kip yanlış: {ad}")


def eski_build(yasa: dict[str, list[str]], yay: str) -> None:
    init = govde(yorumsuz(yay), "init?(_ sabitler: [String: SKTrainDersSabitiDTO])")
    if not init:
        yasa["G2"].append("SKYaymaKurulumu.init yok")
        return
    zorunlu = set(re.findall(r'let\s+\w+\s*=\s*(?:liste|metin|tam)\("([A-Z_]+)"\)', init))
    eksik = P06_KURULUM - zorunlu
    if eksik:
        yasa["G2"].append(f"SKYaymaKurulumu {sorted(eksik)} anahtarını ZORUNLU okumuyor — eski build P14'ü açabilir")
    if not (P06_KURULUM & zorunlu) - P14_SABITLERI:
        yasa["G2"].append("P14 sabitleri P06'nın zorunlu kurulum anahtarlarının hepsini taşıyor — eski build P14'ü P06 ekranında açar")
    b = govde(yorumsuz(yay), "var body: some View")
    if not b or "SKKalipIskeleti()" not in b:
        yasa["G2"].append("gövdede iskelet dalı (`SKKalipIskeleti()`) yok — eski build dürüst boşa düşmez")


def dagitim(yasa: dict[str, list[str]], yay: str) -> None:
    if yay.count(DAGITIM) != 1:
        yasa["G3"].append("gövde P14 kipini önce sormuyor ya da P14 kendi görünümüne gitmiyor")
        return
    taban = yay.replace(DAGITIM, DAGITIMSIZ, 1).replace(X313_EK, "", 1)
    # X347: sayaç ortak biçimde (iki ifade birer kez) + VoiceOver etiketi; ikisi geri alınınca P06 tabanı.
    if any(yay.count(yeni) != 1 for yeni, _ in X347_SAYAC) or yay.count(X347_EK) != 1 or "SKIkiPlanSunum.sure(" in yay:
        yasa["G3"].append("P06 sayacı ortak geri sayım biçiminde değil (`SKM3Bicim.geriSayim` × 2 + VoiceOver etiketi; X347)")
    if yay.count(X347B_KIMLIK) != 1 or not re.search(r"\n                }\n" + re.escape(X347B_KIMLIK), yay):
        yasa["G3"].append("P06 sayaç takvimi parça geçişinde yeniden kurulmuyor (takvim kapanışının hemen ardında `.id(sayac.hedefMs)` yok; X347b)")
    for yeni, eski in X347_SAYAC:
        taban = taban.replace(yeni, eski, 1)
    # #414: varlık yetmez, SIRA da — «son işlem» satırının hemen ardında OFFLINE satırı (ilk kilit sözü «son işlem»).
    if X136_EK + X136_ARDI not in taban:
        yasa["G3"].append("#136 «son işlem» satırı P06 kilit sırasında yerinde değil (OFFLINE satırının hemen önü)")
    taban = taban.replace(X347_EK, "", 1).replace(X347B_KIMLIK, "", 1).replace(X136_EK, "", 1)
    if hashlib.sha256(taban.encode("utf-8")).hexdigest() != P06_TABAN_OZET:
        yasa["G3"].append("dağıtım satırları dışında SKKalipZamanaYayma.swift değişmiş — P06 dalı bayt bayt aynı değil")


def renk_ve_sunucu(yasa: dict[str, list[str]], par: str, p14g: str, ekler: str = "") -> None:
    kod = yorumsuz(re.sub(r"// P14-KIP-SAF:BAS.*?// P14-KIP-SAF:SON", "", par, flags=re.S)) + "\n" + yorumsuz(p14g) + "\n" + yorumsuz(ekler)
    rk = govde(yorumsuz(par), "static func renk(")
    if not rk or re.sub(r"\s", "", rk) != "{b==.ucuz?.rdlVeri:.rdlSoluk}":
        yasa["G4"].append("gösterge rengi UCUZ `veri` · öteki `soluk` değil")
    # P06 emsali: tur açma reddinin satırı (`kararHatasi`) zarar renginde — gösterge değil; yalnız bu tam ifade muaf.
    kod_g4 = kod.replace("renk: kararHatasi == nil || mesgul ? .rdlSoluk : .rdlZarar", "")
    # I-P14b kare 3 (P06 kare 3 emsali): karar reddi satırı ve LEAVE CAMPAIGN tuşu zarar rolünde — gösterge değil.
    kod_g4 = kod_g4.replace("SKYuzeyDurumu(metin: h.metin, renk: .rdlZarar)", "")
    kod_g4 = re.sub(r'value: "LEAVE CAMPAIGN"\),\s*renk: \.rdlZarar,', "", kod_g4)
    for yasak in ("rdlZarar", "rdlAmber", ".amber", "Color.red", "Color.orange"):
        if yasak in kod_g4:
            yasa["G4"].append(f"P14 dosyasında `{yasak}` (gösterge yargılı renk)")
    for anahtar in ("HIZ_EGRISI", "YETIS_KAT", "GOSTERGE_PENCERE", "MIN_DOLUM"):
        if anahtar in kod:
            yasa["G5"].append(f"`{anahtar}` kip kümesi dışında okunuyor — istemci pay/puan hesaplıyor olabilir (T1)")
    for islem in ("log(", "exp(", "sqrt(", "erf("):
        if islem in kod:
            yasa["G5"].append(f"`{islem}` — istemci değerleme puanı hesaplıyor (T1)")
    seridi = govde(yorumsuz(par), "struct SKP14GostergeSeridi")
    if not seridi or "gosterge?.puan" not in seridi:
        yasa["G5"].append("ibre sunucunun `puan`ından çizilmiyor")
    if not re.search(r"^\s*@State\s+private\s+var\s+secim:\s*SKP14Plan\?\s*$", yorumsuz(p14g), re.M) \
            or not re.search(r"secili: secim[,)]", p14g):
        yasa["G6"].append("SEÇİM varsayılanlı (pilot :551 varsayılansız)")


def kare3(yasa: dict[str, list[str]], par: str) -> None:
    k = yorumsuz(par)
    i = k.find("enum SKP14Tablo")
    if i < 0:
        yasa["G7"].append("SKP14Tablo yok")
        return
    saf = k[i:]
    if "AppLocale" in saf:
        yasa["G7"].append("kare 3 tablo/defter söz taşıyor (etiket çağırandan olmalı)")
    g = re.sub(r"\s", "", govde(saf, "static func satirlar(") or "")
    for alan in ("a.deger", "b.deger", "a.net", "b.net"):
        if f"canli({alan})" not in g or re.search(rf"(usd|pnl)\({re.escape(alan)}\)", g):
            yasa["G7"].append(f"`{alan}` besleme yokken de yazılıyor (canliVar kapısı yok)")
    m = re.search(r"enum SKP14Not: String \{([^}]*)\}", saf)
    ham = set(re.findall(r'"(\w+)"', m.group(1))) | ({"void"} if m and re.search(r"\bvoid\b(?!\s*=)", m.group(1)) else set()) if m else set()
    if ham != {"nobuy", "dry", "void", "nogauge"}:
        yasa["G7"].append(f"not ham değerleri plan kümesi değil: {sorted(ham)}")
    h = re.sub(r"\s", "", govde(saf, "static func payHucresi(") or "")
    if not h.startswith("{ifletnot{returnnotEtiketi(not)}"):
        yasa["G7"].append("not varken pay hücresi notu yazmıyor")
    r = re.sub(r"\s", "", govde(saf, "static func payRengi(") or "")
    if r != "{not==nil&&pay!=nil?.rdlMetin:.rdlSoluk}":
        yasa["G7"].append("not satırının rengi `soluk` değil")


def baslik(yasa: dict[str, list[str]], p06par: str, p06kar: str, yay: str, p14g: str) -> None:
    if p06par.count(BASLIK_EK) != 1 or p06par.count(BASLIK_SATIRI) != 1:
        yasa["G8"].append("`basliklar` varsayılanı SKIkiPlan.allCases (ad + renk) değil ya da başlık satırı `basliklar`dan çizilmiyor")
    else:
        geri = p06par.replace(BASLIK_EK, "", 1).replace(BASLIK_SATIRI, BASLIK_SATIRI_TABAN, 1)
        for ek in P14B_EKLER:
            if geri.count(ek) != 1:
                yasa["G8"].append("I-P14b tablo/grafik eki taban biçiminde değil (ek blok bulunamadı)")
            geri = geri.replace(ek, "", 1)
        for yeni, eski in P14B_YERINE:
            geri = geri.replace(yeni, eski, 1)
        if hashlib.sha256(geri.encode("utf-8")).hexdigest() != P06PAR_TABAN_OZET:
            yasa["G8"].append("başlık eki dışında SKP06Parcalari.swift değişmiş — P06 tablosu taban ile bayt bayt aynı değil")
    for ad, t in (("SKKalipZamanaYayma.swift", yay), ("SKP06Karnesi.swift", p06kar), ("SKP06Parcalari.swift", p06par)):
        if re.search(r"[(,]\s*(basliklar|secimSutunu|secimRozeti|ekTamSatirlar|simdiBaslik|parcaliBaslik|basliktanSonraCizgi):", yorumsuz(t)):
            yasa["G8"].append(f"{ad} P14 tablo/grafik parametresi geçiriyor — P06 çizimi varsayılandan sapar")
    if not re.search(r"static var tabloBasliklari: \[SKIkiPlanTablosu\.Baslik\] \{ allCases\.map \{ \.init\(ad: \$0\.ad, renk: \$0\.renk\) \} \}", p14g):
        yasa["G8"].append("P14 başlıkları SKP14Plan.ad + rolünden değil")
    if not re.search(r"case \.flat: return SKIkiPlan\.karsilastirmaRengi\s*case \.paced: return \.rdlVeri", p14g):
        yasa["G8"].append("P14 plan rolleri DÜZ karşılaştırma · HIZLI veri değil")


def sebep_satiri(yasa: dict[str, list[str]], piyasa: str) -> None:
    bloklar = re.findall(r"== \.kapali, let sebep \{(.*?)\n        \}", yorumsuz(piyasa), flags=re.S)
    if len(bloklar) != 2:
        yasa["G10"].append(f"kilit sebebi blokları 2 değil ({len(bloklar)})")
    for i, b in enumerate(bloklar, 1):
        if ".lineLimit(2)" not in b or ".fixedSize(horizontal: false, vertical: true)" not in b or "skTekSatir" in b \
                or "lineLimit(1)" in b or ".rdlYazi(.satirMetni)" not in b:
            yasa["G10"].append(f"kilit sebebi #{i} tek satıra kilitli ya da sarmıyor (uzun sebep «…» ile kesilir)")


def kart_adimi(yasa: dict[str, list[str]], kart: str, modeller: str) -> None:
    if not re.search(r"\n    let adim: SKTrainAdimDTO\?\n", modeller):
        yasa["G11"].append("`SKTrainDersKartiDTO.adim` yok ya da zorunlu (eski Server kartı çözülmez)")
    sm = govde(yorumsuz(kart), "static func sureMetni(") or ""
    ia, iy = sm.find("if let a = kart.adim {"), sm.find("if let y = kart.yayma {")
    if ia < 0 or iy < 0 or ia > iy:
        yasa["G11"].append("kart `adim` dalı `yayma`dan önce değil (P14'te P06 «SLICE» sözü basılır)")
    for a in ("1m", "1h", "1d"):
        if f'case "{a}": return AppLocale.plural("sk.train.kart.adim.{a}", p, a.sayi)' not in sm:
            yasa["G11"].append(f"kart adım anahtarı `sk.train.kart.adim.{a}` (çoğul `sayi`) yok")


def kare34(yasa: dict[str, list[str]], par: str, karne_k: str, p14k: str) -> None:
    ph = govde(yorumsuz(par), "static func payHucresi(") or ""
    if "SKSayi.yuzdeIsaretsiz($0, dil: dil, hane: 0...1)" not in ph or re.search(r"\$0\s*\*\s*100", ph):
        yasa["G12"].append("`payHucresi` sunucunun yüzdesini yeniden çarpıyor (pay 0–100)")
    ad = re.search(r"init\(_ s: SKTrainP14GorunurDurumu\.PlanSatiri\) \{(.*?)\n    \}", yorumsuz(par), flags=re.S)
    if not ad or "kalan: SKTrainPara.dolar(s.kalanP1x)" not in ad.group(1) or "ucret: SKTrainPara.dolar(s.ucretP1x)" not in ad.group(1) \
            or "deger: s.deger" not in ad.group(1) or "net: s.net" not in ad.group(1):
        yasa["G12"].append("kare 3 adaptörü sunucunun satırını birebir taşımıyor (P1X → dolar `SKTrainPara.dolar`)")
    kk = yorumsuz(karne_k)
    if 'case "P14": SKP14Karnesi(karne: karne, ucretOrani: ucretOrani, sablonlar: sablonlar, seferAcik: seferAcik)' not in kk:
        yasa["G12"].append("`SKKalipKarnesi` P14 karnesini ücret oranı + şablon + sefer hâliyle çağırmıyor")
    vm = re.search(r"static func varMi\(_ dersId: String\) -> Bool \{ \[([^\]]*)\]", kk)
    if not vm or '"P14"' not in vm.group(1):
        yasa["G12"].append("`varMi` P14'ü saymıyor — çizilen P14 karnesi karne kartına girmez")
    k4 = yorumsuz(p14k)
    for anahtar in ("sk.train.p14.karne.kalanNakit", "sk.train.p14.karne.dolum", "sk.train.p14.karne.ucuzAdim",
                    "sk.train.p14.karne.voidAdim", "sk.train.p14.karne.nakitTukendi", "sk.train.p14.karne.kayittan",
                    "sk.train.p14.karne.not", "sk.train.p14.karne.bos", "sk.train.ikiplan.ondeBitis", "sk.train.ikiplan.berabere",
                    "sk.train.p14.karne.nakitBitis"):
        if f'"{anahtar}"' not in k4:
            yasa["G12"].append(f"kare 4 `{anahtar}` sözünü çizmiyor")
    if "notSatirlari" not in k4 or "metin(sablonlar)" not in k4:
        yasa["G12"].append("karne `not[]` satırları dersin şablonuyla çizilmiyor (VOID notu düşer)")
    if '"sk.train.ikiplan.tutarBitis"' in k4:
        yasa["G12"].append("karne P06'nın «tutar …» satırını basıyor — P14 sözü `p14.karne.nakitBitis` (Onay 233)")
    if "cumleSatirlari" in k4:
        yasa["G12"].append("öğretmen cümlesi karnede ikinci kez çiziliyor (yolu `SKKarne` › `SKOgretmenCumlesi`)")
    if "k.defterFarki.onde" not in k4 or "k.defterFarki.farkP1x" not in k4:
        yasa["G12"].append("önde plan / fark defterden (`defterFarki`) okunmuyor")
    if re.search(r"\bnetP1x\s*-|brutP1x\s*-|\.net\s*-\s*\w+\.net", k4):
        yasa["G12"].append("karne istemcide fark hesaplıyor (T1)")


def kare3_kosu(yasa: dict[str, list[str]], kosu: str, p14g: str, servis: str) -> None:
    m = re.search(r"// P14-KOSU-SAF:BAS\n(.*?)// P14-KOSU-SAF:SON", kosu, re.S)
    if not m:
        yasa["G13"].append("saf blok (P14-KOSU-SAF) yok")
    else:
        saf = m.group(1)
        if re.search(r"^\s*import\s", saf, re.M):
            yasa["G13"].append("sayaç saf bloğu içe aktarma taşıyor")
        ana = saf + """
let vakalar: [(String, Int?, Int, Int?, Double, SKP14KosuSaf.Sayac)] = [
    ("siradaki", 1000, 5000, nil, 400, .siradaki(600)),
    ("adim-ani", 1000, 5000, nil, 1000, .adimAni),
    ("bitis", nil, 5000, nil, 4000, .bitis(1000)),
    ("bitis-ani", nil, 5000, nil, 5000, .bitisAni),
    ("tamam", nil, 5000, 5100, 9000, .tamam),
    ("tamam-adim-varken", 1000, 5000, 5100, 10, .tamam),
]
for (ad, s, p, t, n, b) in vakalar {
    print(ad, SKP14KosuSaf.sayac(siradakiAdimMs: s, planBitisMs: p, turBitisMs: t, simdiMs: n) == b ? "TAMAM" : "YANLIS")
}
// X35: OFFLINE satırı yalnız sunucunun anı geldiyse VE canlı yokken; an yoksa (tur bitti) hiç.
let cd = SKP14KosuSaf.cevrimdisiSatiri
print("cevrimdisi", cd(1000, 1000, false) && cd(1000, 5000, false) && !cd(1000, 999, false) && !cd(1000, 5000, true)
      && !cd(nil, 9_999_999, false) ? "TAMAM" : "YANLIS")
"""
        with tempfile.TemporaryDirectory() as td:
            kaynak = Path(td) / "main.swift"
            kaynak.write_text(ana, encoding="utf-8")
            env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
            d = subprocess.run(["xcrun", "swiftc", "-O", str(kaynak), "-o", str(Path(td) / "k")], capture_output=True, text=True, env=env)
            if d.returncode != 0:
                yasa["G13"].append("ÖLÇÜLEMEDİ: sayaç saf bloğu derlenmedi — " + d.stderr.strip().splitlines()[0][:160]
                                   if d.stderr.strip() else "ÖLÇÜLEMEDİ: sayaç saf bloğu derlenmedi")
            else:
                o = subprocess.run([str(Path(td) / "k")], capture_output=True, text=True).stdout.split("\n")
                tamam = [x for x in o if x.endswith(" TAMAM")]
                for x in o:
                    if x.endswith(" YANLIS"):
                        yasa["G13"].append(f"sayaç evresi yanlış: {x.split()[0]}")
                if len(tamam) != 7:
                    yasa["G13"].append(f"sayaç vakaları eksik koştu ({len(tamam)}/7)")
    k = yorumsuz(kosu)
    for anahtar in ("sk.train.p14.kosu.siradaki", "sk.train.p14.kosu.adimAni", "sk.train.p14.kosu.bitisAni",
                    "sk.train.p14.kosu.cevrimdisiBekliyor", "sk.train.p14.kosu.cevrimdisiAdim", "sk.train.p14.kosu.seferTamam",
                    "sk.train.p14.kosu.karneOk", "sk.train.p14.kosu.adimNN", "sk.train.p14.kosu.fark", "sk.train.p14.defter.baslik",
                    "sk.train.p14.defter.void", "sk.train.p14.defter.adim", "sk.train.p14.defter.gosterge",
                    "sk.train.p14.defter.gostergeYok", "sk.train.p14.defter.not.nobuy", "sk.train.p14.defter.not.dry",
                    "sk.train.p14.defter.not.nogauge", "sk.train.p14.secimRozet", "sk.train.p14.karne.kalanNakit",
                    "sk.train.p14.karne.dolum", "sk.train.p14.gosterge.kisa", "sk.train.ikiplan.fiyatBekleniyor",
                    "sk.train.p14.defter.kayit", "sk.train.p14.defter.sayac"):
        if f'"{anahtar}"' not in k:
            yasa["G13"].append(f"kare 3 `{anahtar}` sözünü çizmiyor")
    # X35 (KARAR 61): defter «kayıt» etiketi · defter sayacı · OFFLINE anı sunucunun alanlarından; istemci türetmez.
    if "if s.kayit { parca.append(" not in k or "hasPrefix(\"aggTrade\")" in k or "aggTrade" in k:
        yasa["G13"].append("defter «kayıt» etiketi sunucunun `kayit` bayrağından değil (istemci `kaynak`ı yorumluyor, X35)")
    if "g.defterSayaci.adim" not in k or "g.defterSayaci.void" not in k or "adimlar.count" in k or re.search(r"adimlar\.filter \{[^}]*void", k):
        yasa["G13"].append("defter sayacı sunucunun `defterSayaci`ndan değil (istemci sayıyor, X35)")
    if ("SKP14KosuSaf.cevrimdisiSatiri(cevrimdisiSatirMs: g.cevrimdisiSatirMs, simdiMs: simdiMs, canliVar: canliVar)" not in k
            or "SKSayacTakvimi(CountdownSchedule(deadline: Date(timeIntervalSince1970: TimeInterval(an) / 1_000)))" not in k
            or "else if let an = g.cevrimdisiSatirMs {" not in k or "bekliyor(" in k):
        yasa["G13"].append("OFFLINE adım satırı sunucunun `cevrimdisiSatirMs` anına ve kendi takvimine bağlı değil (X35)")
    if re.search(r"\*\s*100\b|/\s*100\b(?!_)", k):
        yasa["G13"].append("kare 3 istemcide yüzde/para çarpıyor (sunucu yüzdesi ve `SKTrainPara.dolar` dışında)")
    if "Text(verbatim: canliVar ? g.fark" not in k or "Text(verbatim: canliVar ? g.canli" not in k:
        yasa["G13"].append("kare 3 fark / canlı fiyat besleme yokken de yazılıyor")
    g = yorumsuz(p14g)
    if not re.search(r"if let t = baglam\.tur, suruyor, let g = SKTrainP14GorunurDurumu\(t\.gorunurDurum\.map \{ \.nesne\(\$0\) \}\) \{\s*SKP14KosuYuzeyi\(", g):
        yasa["G13"].append("süren tur kare 3'e (`SKP14KosuYuzeyi`) gitmiyor")
    for eski in ('"sk.train.yayma.suruyorSatir"', '"sk.train.yayma.cevrimdisi"'):
        if eski in g:
            yasa["G13"].append(f"kare 2 P06 sözü {eski} — pilot P14 sözü (`p14.kur.*`) olmalı")
    for anahtar in ("sk.train.p14.kur.aktif", "sk.train.p14.kur.cevrimdisi", "sk.train.p14.kur.aliniyor",
                    "sk.train.p14.kur.alimYokCanli", "sk.train.p14.kur.alimYokGosterge"):
        if f'"{anahtar}"' not in g:
            yasa["G13"].append(f"kare 2 `{anahtar}` sözünü çizmiyor")
    sv = yorumsuz(servis)
    if not re.search(r'case \(409, "MARKET_OFFLINE"\) where ayrinti\(mesaj, "neden"\) == "GOSTERGE_YOK": return \.gostergeYok', sv):
        yasa["G13"].append("`SKTrainHatasi.gostergeYok` MARKET_OFFLINE GOSTERGE_YOK nedeninden doğmuyor")


def sunucu_dersi(yasa: dict[str, list[str]]) -> None:
    try:
        p = ortak_kok("ev") / "src/content/sk/train/dersler/p14.json"
    except SystemExit:
        yasa["G1"].append("ÖLÇÜLEMEDİ: Server kökü çözülemedi (p14.json)")
        return
    if not p.is_file():
        yasa["G1"].append(f"ÖLÇÜLEMEDİ: {p} yok")
        return
    import json
    anahtar = set(json.loads(p.read_text(encoding="utf-8")).get("sabitler", {}))
    if anahtar != P14_SABITLERI:
        yasa["G1"].append(f"Server p14.json sabitleri plan kümesinden farklı: fazla {sorted(anahtar - P14_SABITLERI)} · "
                          f"eksik {sorted(P14_SABITLERI - anahtar)}")


def baglama(yasa: dict[str, list[str]], p14g: str, servis: str, par: str) -> None:
    k = yorumsuz(p14g)
    if k.count("SKTrainServisi.ortak.p14Onizleme(") != 1 or "SKTrainServisi.ortak.zamanaYaymaOnizleme(" in k:
        yasa["G9"].append("P14 önizlemesi tek `p14Onizleme` çağrısından değil")
    sv = govde(yorumsuz(servis), "func p14Onizleme(")
    if not sv or "SKTrainP14Istek.onizlemeSorgusu(plan)" not in sv:
        yasa["G9"].append("servis `p14Onizleme` sorguyu tek kurucudan (`SKTrainP14Istek.onizlemeSorgusu`) kurmuyor")
    if "baglam.turAc(SKTrainP14Istek.turKarari(secilenPlan, secim: secim.rawValue))" not in k or k.count("baglam.turAc(") != 1:
        yasa["G9"].append("tur gövdesi tek kurucudan (`SKTrainP14Istek.turKarari`) değil")
    if re.search(r'"(?:secim|gunler|parca)"\s*:', k):
        yasa["G9"].append("P14 görünümünde elle kurulan gövde anahtarı (tek kurucu dışı)")
    if "let o = onizleme.flatMap { $0.plan == p ? $0 : nil }" not in k or "gosterge: o?.gosterge" not in k:
        yasa["G9"].append("gösterge ŞİMDİKİ seçimin önizlemesinden değil (eşleşmeyen önizleme kullanılıyor)")
    ks = govde(k, "private func kilitSebebi(") or ""
    sira = [ks.find(x) for x in ("if suruyor", "if durum != .canli", "guard let o else", "if o.gosterge == nil", "if secim == nil")]
    if -1 in sira or sira != sorted(sira):
        yasa["G9"].append(f"kilit sırası pilotla aynı değil (süren → OFFLINE → yükleniyor → gösterge yok → seçim; {sira})")
    if "gosterge" in ks[:max(ks.find("if durum != .canli"), 0)]:
        yasa["G9"].append("OFFLINE'dan önce gösterge soruluyor (eski sıra: bağlantı yokken «gösterge yok» der)")
    cevrim = re.search(r"if durum != \.canli([^\n]*)", ks)
    if not cevrim or "onizlemeHatali" not in cevrim.group(1) or "canli[plan.sembol]" not in cevrim.group(1):
        yasa["G9"].append("OFFLINE koşulu önizleme hatasını ya da coinin canlı fiyatının yokluğunu saymıyor (ara hâl 3)")
    yukl = re.search(r"guard let o else \{([^}]*)\}", ks)
    if not yukl or "gostergeYok" in yukl.group(1) or '"—"' not in yukl.group(1):
        yasa["G9"].append("önizleme yokken (ara hâl 1, yükleniyor) kilit «—» değil ya da «gösterge yok» diyor")
    # S-P14-2b: ÜCRET düz toplamı ve şerit payı SUNUCUDAN (T1) — istemci tutar × oran / eğri hesaplamaz.
    if "SKIkiPlanKarneSunum.eksi($0.ucret.duz, dil)" not in k or re.search(r"tutar\)?\s*\*\s*\$0\.ucretOrani|ucretOrani\s*\*\s*Double\(", k):
        yasa["G9"].append("ÜCRET satırı düz toplamı sunucunun `ucret.duz`undan yazmıyor (istemci hesabı)")
    pm = govde(yorumsuz(par), "static func payMetni(") or ""
    if 'case "gentle": pay = g.pay.gentle' not in pm or 'case "catch": pay = g.pay.catch' not in pm:
        yasa["G9"].append("şerit payı sunucunun `gosterge.pay[başlangıç]`ından değil")
    if "baslangic: p.baslangic)" not in k:
        yasa["G9"].append("şerit seçili başlangıcın payını almıyor")
    if "onizlemeHatali = true" not in k or "onizlemeHatali = false" not in k:
        yasa["G9"].append("önizleme hatası OFFLINE'a bağlanmıyor (`onizlemeHatali` hata/başarıda kurulmuyor)")


def sozlesme_probu(yasa: dict[str, list[str]]) -> str:
    try:
        sunucu = ortak_kok("ev")
    except SystemExit:
        yasa["G9"].append("ÖLÇÜLEMEDİ: Server kökü çözülemedi")
        return ""
    tsx = sunucu / "node_modules/.bin/tsx"
    if not tsx.exists():
        yasa["G9"].append(f"ÖLÇÜLEMEDİ: {tsx} yok (Server Zod'u yüklenemedi)")
        return ""
    ham = HAM_JSON.read_text(encoding="utf-8") if HAM_JSON.is_file() else ""
    m = re.search(r"\nenum SKHamJSON: Decodable \{.*?\n\}\n", ham, flags=re.S)
    if not m or not MODELLER.is_file():
        yasa["G9"].append("ÖLÇÜLEMEDİ: `enum SKHamJSON` / modeller bulunamadı")
        return ""
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-p14-sozlesme-") as d:
        fik, ist, kesit, bin_, dur = (Path(d) / x for x in ("fikstur.json", "istekler.json", "Kesit.swift", "probe", "durum.json"))
        ku = subprocess.run([str(tsx), str(P14_ZOD), "uret", str(sunucu), str(fik)], capture_output=True, text=True,
                            timeout=120, cwd=str(sunucu))
        mu = re.search(r"ZOD (\d+) DUSEN (\d+)", ku.stdout)
        if ku.returncode != 0 or not mu or mu.group(2) != "0" or int(mu.group(1)) < 7 or not fik.is_file():
            yasa["G9"].append("Server önizleme fikstürü üretilemedi: " + (ku.stdout + ku.stderr).strip()[-300:])
            return ""
        kd = subprocess.run([str(tsx), str(P14_ZOD), "durum", str(sunucu), str(dur)], capture_output=True, text=True,
                            timeout=180, cwd=str(sunucu))
        md = re.search(r"ZOD (\d+) DUSEN (\d+)", kd.stdout)
        if kd.returncode != 0 or not md or md.group(2) != "0" or int(md.group(1)) < 18 or not dur.is_file():
            yasa["G12"].append("Server kare 3/4 fikstürü (gerçek P14 motoru) üretilemedi: " + (kd.stdout + kd.stderr).strip()[-300:])
            return ""
        kesit.write_text("import Foundation\n" + m.group(0), encoding="utf-8")
        dr = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(MODELLER), str(kesit), str(P14_PROBE), "-o", str(bin_)],
                            capture_output=True, text=True, env=env, timeout=240)
        if dr.returncode != 0:
            yasa["G9"].append("probe derlenmedi: " + "; ".join(l.split("error:", 1)[1].strip() for l in dr.stderr.splitlines()
                                                                 if "error:" in l)[:300])
            return ""
        kp = subprocess.run([str(bin_), str(fik), str(ist), str(dur)], capture_output=True, text=True, timeout=60)
        mp = re.search(r"IDDIA (\d+) DUSEN (\d+)", kp.stdout)
        if kp.returncode != 0 or not mp or mp.group(2) != "0" or int(mp.group(1)) < 120 or not ist.is_file():
            yasa["G9"].append("iOS çözüm probu düştü: " + "; ".join(l.strip() for l in kp.stdout.splitlines() if "✕" in l)[:300])
            return ""
        kz = subprocess.run([str(tsx), str(P14_ZOD), "sina", str(sunucu), str(ist)], capture_output=True, text=True,
                            timeout=120, cwd=str(sunucu))
        mz = re.search(r"ZOD (\d+) DUSEN (\d+)", kz.stdout)
        if kz.returncode != 0 or not mz or mz.group(2) != "0" or int(mz.group(1)) < 150:
            yasa["G9"].append("iOS istekleri Server Zod'undan geçmedi: " + "; ".join(l.strip() for l in kz.stdout.splitlines()
                                                                                  if "✕" in l)[:300])
            return ""
        return (f"Server önizleme {mu.group(1)} Zod + kare 3/4 {md.group(1)} Zod + iOS çözüm {mp.group(1)} iddia + "
                f"istek {mz.group(1)} Zod")


def main() -> int:
    yasa: dict[str, list[str]] = {a: [] for a in ("G1", "G2", "G3", "G4", "G5", "G6", "G7", "G8", "G9", "G10", "G11", "G12", "G13")}
    for p in (PAR, P14G, YAY, P06PAR, P06KAR, SERVIS, PIYASA, KART, MODELLER, KARNE_K, P14K, P14KOSU):
        if not p.is_file():
            print(f"🔴 sk_p14_gosterge: ölçülemedi — {p.relative_to(KOK)} yok")
            return 1
    par, p14g, yay = (p.read_text(encoding="utf-8") for p in (PAR, P14G, YAY))
    kip_sinavi(yasa, par)
    eski_build(yasa, yay)
    dagitim(yasa, yay)
    kosu = P14KOSU.read_text(encoding="utf-8")
    renk_ve_sunucu(yasa, par, p14g, kosu + "\n" + P14K.read_text(encoding="utf-8"))
    kare3(yasa, par)
    baslik(yasa, P06PAR.read_text(encoding="utf-8"), P06KAR.read_text(encoding="utf-8"), yay, p14g)
    baglama(yasa, p14g, SERVIS.read_text(encoding="utf-8"), par)
    sunucu_dersi(yasa)
    sebep_satiri(yasa, PIYASA.read_text(encoding="utf-8"))
    kart_adimi(yasa, KART.read_text(encoding="utf-8"), MODELLER.read_text(encoding="utf-8"))
    kare34(yasa, par, KARNE_K.read_text(encoding="utf-8"), P14K.read_text(encoding="utf-8"))
    kare3_kosu(yasa, kosu, p14g, SERVIS.read_text(encoding="utf-8"))
    probe = sozlesme_probu(yasa) if not os.environ.get("SK_P14_PROBESIZ") else "probe atlandı (mutasyon)"
    hata = [(a, s) for a, l in yasa.items() for s in l]
    if hata:
        for a, s in hata:
            print(f"🔴 {a} · {s}")
        return 1
    print(f"✅ sk_p14_gosterge: kip yalnız sabitlerden ({2 + len(AYIRT) + len(P06_KURULUM)} küme swiftc) · eski build "
          f"iskelet · P06 dalı taban ile bayt bayt aynı · gösterge rengi yargısız · puan/pay yalnız sunucudan · SEÇİM varsayılansız · "
          f"kare 3 tablo/defter sözsüz, canlı kapılı · tablo başlığı çağırandan, P06 tablosu taban ile bayt bayt aynı · "
          f"bağlama tek kurucu · kilit sebebi kesilmez · kart adımı · kare 3/4 DTO · kare 3 canlı sefer (sayaç 7 vaka swiftc) · "
          f"kare 4 karne · sözleşme: {probe}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

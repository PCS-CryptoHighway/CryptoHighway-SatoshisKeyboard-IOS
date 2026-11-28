#!/usr/bin/env python3
"""DEFTER SUNUM NÖBETİ — iOS Blok 534-d6 (S · T · K; orkestra f8fb8079)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Train defterinin satırları (tur başlığı + rozet · P01 · P05 enter/pass/missed · P02) üç iniş denetiminde
 (534-d3 → d5) alt dize nöbetiyle korunmaya çalışıldı; her turda yeni bir sınıf kaçtı (9/12 · 9/16 · 8/17):
 metin taraması anlamı kanıtlayamaz. Bu nöbet DAVRANIŞLA kanıtlar: saf sunum katmanı
 (`SKDefterSunum.swift`, SwiftUI'siz) swiftc'de derlenir, Server biçimli fikstür çözülür, çıktı pilot
 baytı + rol kuralıyla ELLE yazılmış beklenen tabloyla birebir karşılaştırılır (emsal `cuzdan_dto_455_guard` ·
 `klasik_pnl_455_guard`).

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D1 ÇÖZME — probe derlenir ve fikstürün her turu (durum · kalıp · `karar` · `sonuc` ham JSON) çözülür.
  D2 ÇIKTI — her tur için `SKDefterSunum.tur` çıktısı beklenen parça tablosuyla birebir: metin, rol
     (govde/etiket/veri/zarar/vurgu/soluk/amber), rozet biçimi, sayısal kasa, satır sırası. Takas / yanlış
     kaynak / yanlış hane / yanlış rol / yanlış dal → kırmızı.
  F1 FİKSTÜR — Server anahtarlarına çivili: her `sonuc` anahtarı o dersin Server `sonuc` metninde VAR
     (P05 `p05Kaydi` + enter/pass/missed blokları · P01 kapanış · P02 `sinyal-seferi`); `reason`/`mode`/`res`
     kümeleri Server'ın; `durum`/`kalip` Swift enum ham değerleri. Kapsam: ders × mod × dil tablosu (aşağıda)
     eksiksiz — bir hücre düşerse kırmızı (davranış testi daralamaz).
  K  KAPI — `SKDefter.swift` yalnız çizer: `struct`/`extension` kümesi tabloyla birebir; `sonuc`/`karar`/
     `netP1x`/`durum`/`kalip`/`sira`/`sembol`/`aralik` okuyan tek yer `SKDefterTurGirdisi(tur)` + P08 funding
     (`fundingSatirlari`, KARAR 41) + dolum (`SKTrainDolumDTO`); `SKSayi` · `SKSanalDolar` · `SKM3Bicim` ·
     `AppLocale.t(` · `Color.rdl*` · `?:` renk seçimi yalnız izin listesindeki yerlerde; iki defter dosyasında
     `String(format:` 0 ve `"\\(` yalnız `\\(sira)` DEĞİL — hiç yok (sayı metni yalnız `SKSayi`/`SKSanalDolar`/
     `SKM3Bicim`); `SKDefterSunum.swift` `import Foundation` dışında import taşımaz, `Color`/`View` geçmez.
     (g) GÖVDE ÇAPASI (Blok 534-d7 K1, d5 `gerek`/480 emsali): çizen View'lar (`SKDefter` · `SKDefterTuru` ·
     `SKDefterSatirGorunumu` · `SKDefterParcaGorunumu`) + `extension SKDefterSozlugu` · `SKDefterTurGirdisi` ·
     `SKDefterRol`ün yorumsuz, boşluğu düzlenmiş gövdesi aşağıdaki KANON metniyle BÜTÜNÜYLE eşit. Saf çıktıyı
     kesen/süzen/değiştiren, saf dışı satır ekleyen, ikinci sözlük kuran her View değişikliği kırmızı; bilerek
     değişiklik KANON'u da günceller (tablo + kod birlikte = NOT sınıfı). (b) model alanı listesi `SKTrainTurDTO`nun
     BÜTÜN alanları (DTO'dan türetilir). (h) N3: `SKTrainTurDurumu.renk` = `SKDefterSunum.durumRolu(self).renk`
     (tek tablo; ikinci renk kopyası yok).
     Blok 534-d8 K1-s: `yorumsuz()` Swift sözcük çözümleyicisiyle dize-duyarlı (dize içindeki `//` `/*` korunur);
     `blok()` imzayı yalnız KODda (dize/yorum maskeli) satır başında arar; (a) üst düzey `let/var/func` yasak; KANON imzası ve `extension SKTrainTurDurumu`
     dosyada TAM BİR kez (iki bulunuş → kırmızı). KANON'a `SKDolumSatiri` · `SKTrainDolumDTO` · `SKFundingSatiri`
     eklendi (Y3/Y4). (i) çağıran: `SKDefter(` uygulamada tek çağrı (`SKDersOynatici`), iki satırı tam çapalı (Y5/Y9).
  V1 VAKUM — kaynaklar okunur, fikstür ≥ 20 tur, her kesilen yapı bulunur, Server kökü çözülür; yoksa
     ÖLÇÜLEMEDİ (2).
Server kökü `tools/ortak/sunucu_kok` (tek kapı). Koşum: python3 tools/numbers/sk_defter_sunum_534_guard.py
Mutasyon: `sk_defter_sunum_534_mutasyon.py` (nöbet değildir).
"""
from __future__ import annotations

import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

# `SK_TRAIN_KOK`: mutasyon sınavının geçici kopyası (yalnız `*_mutasyon.py`).
KOK = Path(os.environ.get("SK_TRAIN_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
TRAIN = UYG / "SK" / "Train"
SUNUM = TRAIN / "SKDefterSunum.swift"
DEFTER = TRAIN / "SKDefter.swift"
BURASI = Path(__file__).resolve().parent
PROBE = BURASI / "sk_defter_sunum_534_probe.swift"
GORUNUM = TRAIN / "SKTrainRolGorunumu.swift"
# Fikstür: mutasyon kopyasında (`SK_TRAIN_KOK/tools/numbers/…`) varsa o, yoksa buradaki (B14 türü tablo+kod mutantı için).
FIKSTUR = next(p for p in (KOK / "tools/numbers/sk_defter_sunum_534_fikstur.json", BURASI / "sk_defter_sunum_534_fikstur.json") if p.is_file())
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
# Tam derlenen çekirdek (sk_sayi_vektor_guard ile aynı küme + BuyukHarf).
CEKIRDEK = [TRAIN / "SKTrainRolSunum.swift", UYG / "SK/Cekirdek/SKSayi.swift", UYG / "SK/Cekirdek/SKSanalDolar.swift", UYG / "SK/Cekirdek/SKKlavyeMerdiveni.swift",
            UYG / "SK/Uyanis/SKStrikeBicim.swift", UYG / "Extensions&Enums/SymbolFormatting.swift", UYG / "Utils/BuyukHarf.swift"]
# Dosyadan KESİLEN yapılar (dosya SwiftUI/Firebase taşır; yapı kendisi Foundation): (dosya, imza).
KESIM = [(UYG / "SK/Ekranlar/SKM3KokYoklamasi.swift", "enum SKHamJSON: Decodable"),
         (TRAIN / "SKKarne.swift", "extension SKHamJSON"),
         (UYG / "SK/Servis/SKM3Istemci.swift", "enum SKM3Bicim"),
         (TRAIN / "SKTrainModelleri.swift", "protocol SKHosgoruluSayim"),
         (TRAIN / "SKTrainModelleri.swift", "extension SKHosgoruluSayim"),
         (TRAIN / "SKTrainModelleri.swift", "enum SKTrainTurDurumu"),
         (TRAIN / "SKTrainModelleri.swift", "enum SKTrainKalip")]
STRINGS = {d: (UYG / f"Localization/{d}.lproj/Localizable.strings", UYG / f"Localization/{d}.lproj/Localizable.stringsdict") for d in ("en", "tr")}
SRV_TPSL = "src/features/sk-train/kalip/tp-sl-tur.ts"
SRV_SINYAL = "src/features/sk-train/kalip/sinyal-seferi.ts"
SRV_TASFIYE = "src/features/sk-train/kalip/tasfiye.ts"  # I-P08b d1: P08 kapanış `sonuc`u (`kapanisAdimi`)
SRV_SIKISMA = "src/features/sk-train/kalip/sikisma.ts"  # I-P15b: P15 puan `sonuc`u + VOID nodata + akış rozeti
SRV_CAGRI = "src/features/sk-train/kalip/cagri.ts"  # X28: P03 puan `sonuc`u (GEÇ `islem` false)
YASALAR = ("D1", "D2", "F1", "K", "V1")

# F1 kapsam tablosu: (ders, mod/durum) → gereken diller. Fikstür adı `<ders>-<...>-<dil>`.
KAPSAM = {
    ("P05", "enter", "yesil"): {"en", "tr"}, ("P05", "enter", "kirmizi"): {"en", "tr"}, ("P05", "pass", ""): {"en", "tr"},
    ("P05", "missed", "back"): {"en", "tr"}, ("P05", "missed", "expired"): {"en", "tr"}, ("P05", "acik", ""): {"tr"},
    ("P01", "TP", ""): {"en", "tr"}, ("P01", "SL", ""): {"en"}, ("P01", "SURE", ""): {"tr"}, ("P01", "acik", ""): {"en", "tr"},
    ("P02", "KAPANDI", ""): {"en", "tr"}, ("P02", "KACIRILDI", ""): {"en"},
    # I-P08b d1 (iniş denetimi D1): likide edilen pozisyon LIQUIDATED rozeti · oyuncu kapanışı durum rozeti.
    ("P08", "tasfiye", ""): {"en", "tr"}, ("P08", "oyuncu", ""): {"en"},
    # I-P15b: seçim × akış sınıfı (dört seçim, üç sınıf, TUTTU + GERİ DÖNDÜ, artı/eksi/işlemsiz net) + VOID nodata.
    ("P15", "GIT", "on"): {"en", "tr"}, ("P15", "TERS", "off"): {"en"}, ("P15", "TERS", "part"): {"en"},
    ("P15", "GEC", "part"): {"tr"}, ("P15", "YOK", "part"): {"en", "tr"}, ("P15", "VOID", ""): {"en"},
}
# K: SKDefter.swift'in yapı tablosu (ad → gerekçe).
DEFTER_YAPILAR = {
    "struct SKDefter": "kart + VStack (Blok 538: kart içinde LazyVStack yok), turları `SKDefterTuru`ye verir",
    "private struct SKDefterDahaTusu": "#547 «MORE ›» — bir sayfa daha (Activity emsali; `x547_defter_sayfa_guard` E)",
    "private struct SKDefterKacirilanGrup": "#546 ardışık «kaçırıldı · geçerli» turların tek satırı (dokununca açılır; `x546_defter_sayac_guard`)",
    "extension SKDefterSozlugu": "uygulama sözlüğü (AppLocale + buyukHarf(.dil))",
    "extension SKDefterTurGirdisi": "DTO → girdi (tek okuma yeri)",
    "private struct SKDefterTuru": "saf satırları + dolum + funding çizer",
    "struct SKDefterIkiYan": "#453 satır düzeni: parçalar doğal eninde yan yana ya da sol üstte / sağ altta (kesme, küçültme yok)",
    "private struct SKDefterSatirGorunumu": "satır: sütunlar / kotasyon",
    "private struct SKDefterParcaGorunumu": "parça: rozet / yazı",
    "private struct SKDolumSatiri": "dolum satırı (SKTrainDolumDTO; S kapsamı dışı, KARAR 41 öncesi; gövde çapası d8)",
    "extension SKTrainDolumDTO": "adet metni (Blok 534-f)",
    "struct SKFundingSatiri": "P08 funding satırı (KARAR 41; S kapsamı dışı; gövde çapası d8)",
}


# K (g) GÖVDE ÇAPASI — kanonik metin (yorumsuz; karşılaştırmada boşluk düzlenir). Bilerek değişiklik = burası da değişir.
KANON = {
    "struct SKDefter: View": r"""
struct SKDefter: View {
    let turlar: [SKTrainTurDTO]
    var turSuresiMs: Double? = nil
    var kararSuresiMs: Double? = nil
    var grafikAraligi: String? = nil
    var sayacli: Bool = false
    @State private var acikSayfa = 1
    var body: some View {
        SKYuzeyKarti(baslik: "LEDGER", dilAnahtari: "sk.train.etiket.defter", bilgi: "train.lesson") {
            if turlar.isEmpty {
                SKYuzeyDurumu(metin: SKM3KokDurumu.bos.metin)
            } else {
                let sirali = turlar.sorted { $0.sira > $1.sira }
                let ogeler = SKDefterSunum.ogeler(sirali.map { SKDefterTurGirdisi($0) }, sayacli: sayacli)
                let gorunen = Array(ogeler.prefix(SKDefterSunum.gorunenTurSayisi(toplam: ogeler.count, acikSayfa: acikSayfa)))
                VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                    ForEach(Array(gorunen.enumerated()), id: \.offset) { yer, oge in
                        switch oge {
                        case .tur(let i, let numara):
                            SKDefterTuru(tur: sirali[i], turSuresiMs: turSuresiMs, kararSuresiMs: kararSuresiMs, grafikAraligi: grafikAraligi,
                                         numara: numara)
                        case .kacirilan(let indeksler):
                            SKDefterKacirilanGrup(turlar: indeksler.map { sirali[$0] }, turSuresiMs: turSuresiMs,
                                                  kararSuresiMs: kararSuresiMs, grafikAraligi: grafikAraligi)
                        }
                        if yer < ogeler.count - 1 {
                            Rectangle().fill(Color.rdlCizgi).frame(height: 1)
                        }
                    }
                    if gorunen.count < ogeler.count {
                        SKDefterDahaTusu { acikSayfa += 1 }
                    }
                }
            }
        }
    }
}""",
    "extension SKDefterSozlugu": r"""
extension SKDefterSozlugu {
    static var uygulama: SKDefterSozlugu {
        SKDefterSozlugu(dil: AppLocale.paraDili,
                        t: { AppLocale.t($0, value: $1) },
                        cogul: { AppLocale.plural($0, $1, $2) },
                        buyukHarf: { $0.buyukHarf(.dil) })
    }
}""",
    "extension SKDefterTurGirdisi": r"""
extension SKDefterTurGirdisi {
    init(_ tur: SKTrainTurDTO, grafikAraligi: String? = nil, numara: Int? = nil) {
        self.init(sira: tur.sira, sembol: tur.sembol, aralik: grafikAraligi ?? tur.aralik, durum: tur.durum, kalip: tur.kalip,
                  netP1x: tur.netP1x, ucretP1x: tur.ucretP1x, karar: tur.karar, sonuc: tur.sonuc,
                  secimYazili: SKDefterSunum.secimYazili(tur.gorunurDurum), numara: numara, numaraGizli: numara == nil)
    }
}""",
    "private struct SKDefterTuru": r"""
private struct SKDefterTuru: View {
    let tur: SKTrainTurDTO
    let turSuresiMs: Double?
    let kararSuresiMs: Double?
    let grafikAraligi: String?
    var numara: Int? = nil
    var body: some View {
        let satirlar = SKDefterSunum.tur(SKDefterTurGirdisi(tur, grafikAraligi: grafikAraligi, numara: numara), turSuresiMs: turSuresiMs, kararSuresiMs: kararSuresiMs,
                                         sozluk: .uygulama)
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            ForEach(Array(satirlar.enumerated()), id: \.offset) { _, satir in
                SKDefterSatirGorunumu(satir: satir)
            }
            ForEach(Array(tur.dolumlar.enumerated()), id: \.offset) { _, d in
                SKDolumSatiri(dolum: d)
            }
            ForEach(Array(fundingSatirlari.enumerated()), id: \.offset) { _, f in
                SKFundingSatiri(satir: f)
            }
        }
    }
    private var fundingSatirlari: [[String: SKHamJSON]] {
        (tur.sonuc?["funding"]?["satirlar"].dizi ?? []).compactMap(\.nesneDegeri)
    }
}""",
    # #453 (TF 2017 son tarama 9 AX1 «TUR 8 BTC · 1…»): satır düzeni tek bileşen — doğal en yan yana ya da iki satır, kesme yok.
    "struct SKDefterIkiYan": r"""
struct SKDefterIkiYan<Sol: View, Sag: View>: View {
    @ViewBuilder let sol: (_ sarar: Bool) -> Sol
    @ViewBuilder let sag: (_ sarar: Bool) -> Sag
    var bosluk: CGFloat = normalizeWidth(8)
    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: bosluk) {
                sol(false)
                Spacer(minLength: 0)
                sag(false)
            }
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: bosluk) { sol(false) }
                    VStack(alignment: .leading, spacing: normalizeHeight(2)) { sol(true) }
                }
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: bosluk) { sag(false) }
                    VStack(alignment: .trailing, spacing: normalizeHeight(2)) { sag(true) }
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
        .accessibilityElement(children: .combine)
    }
}""",
    "private struct SKDefterSatirGorunumu": r"""
private struct SKDefterSatirGorunumu: View {
    let satir: SKDefterSatiri
    var body: some View {
        switch satir {
        case .sutunlar(let sol, let sag):
            SKDefterIkiYan(sol: { sarar in
                ForEach(Array(sol.enumerated()), id: \.offset) { _, p in SKDefterParcaGorunumu(parca: p, sarar: sarar) }
            }, sag: { sarar in
                ForEach(Array(sag.enumerated()), id: \.offset) { _, p in SKDefterParcaGorunumu(parca: p, sarar: sarar) }
            })
        case .kotasyon(let etiket, let deger, let rol):
            SKKotasyonSatiri(etiket: etiket, deger: deger, degerRengi: rol.renk)
        }
    }
}""",
    "private struct SKDefterParcaGorunumu": r"""
private struct SKDefterParcaGorunumu: View {
    let parca: SKDefterParca
    var sarar = false
    var body: some View {
        if parca.bicim == .rozet {
            SKRozet(metin: parca.metin, renk: parca.rol.renk, bicim: .cerceve)
        } else {
            let yazi = Text(verbatim: parca.metin)
            (parca.sayisal ? yazi.monospacedDigit() : yazi)
                .rdlYazi(parca.rol.yaziRolu)
                .foregroundStyle(parca.rol.renk)
                .skSatirSarar(dogalEn: !sarar)
        }
    }
}""",
    # Blok 534-d8 Y3/Y4: aynı dosyanın iki kanıt satırı (dolum · P08 funding; S kapsamı dışı) da gövde çapasında.
    "private struct SKDolumSatiri": r"""
private struct SKDolumSatiri: View {
    let dolum: SKTrainDolumDTO
    var body: some View {
        SKDefterIkiYan(sol: { sarar in
            Text(verbatim: yon)
                .rdlYazi(.satirMetni)
                .foregroundStyle(Self.yonRengi(dolum.yon))
                .skSatirSarar(dogalEn: !sarar)
            Text(verbatim: fiyat + " × " + adet)
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .foregroundStyle(Color.rdlMetin)
                .skSatirSarar(dogalEn: !sarar)
        }, sag: { sarar in
            Text(verbatim: AppLocale.t("sk.train.etiket.ucret", value: "FEE · %@").replacingOccurrences(of: "%@", with: SKTrainPara.metin(dolum.ucretP1x)))
                .rdlYazi(.etiket)
                .monospacedDigit()
                .foregroundStyle(Color.rdlSoluk)
                .skSatirSarar(dogalEn: !sarar)
        }, bosluk: normalizeWidth(6))
    }
    private var yon: String {
        switch dolum.yon {
        case .alis: return AppLocale.t("sk.m3.piyasa.emir.al", value: "BUY")
        case .satis: return AppLocale.t("sk.m3.piyasa.emir.sat", value: "SELL")
        case .bilinmeyen: return "—"
        }
    }
    static func yonRengi(_ y: SKTrainDolumYonu) -> Color {
        switch y {
        case .alis: return .rdlVeri
        case .satis: return .rdlZarar
        case .bilinmeyen: return .rdlSoluk
        }
    }
    private var fiyat: String {
        guard let p = Double(dolum.fiyat), p.isFinite else { return dolum.fiyat }
        return SKSanalDolar.fiyat(p, dil: AppLocale.paraDili)
    }
    private var adet: String { dolum.adetMetni }
}""",
    "extension SKTrainDolumDTO": r"""
extension SKTrainDolumDTO {
    var adetMetni: String {
        guard let d = SKCoinPara.ondalik(adet) else { return adet }
        return SKCoinPara.adetMetni(d, dil: AppLocale.paraDili)
    }
}""",
    "struct SKFundingSatiri": r"""
struct SKFundingSatiri: View {
    static var etiket: String { AppLocale.t("sk.train.etiket.funding", value: "FUNDING") }
    let satir: [String: SKHamJSON]
    var body: some View {
        SKDefterIkiYan(sol: { sarar in
            Text(verbatim: Self.etiket)
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skSatirSarar(dogalEn: !sarar)
            if let an = anMetni {
                Text(verbatim: an)
                    .rdlYazi(.etiket)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlSoluk)
                    .skSatirSarar(dogalEn: !sarar)
            }
            if let oran = satir["oran"]?.sayi {
                Text(verbatim: SKSanalDolar.yuzde(oran * 100, dil: AppLocale.paraDili))
                    .rdlYazi(.etiket)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlSoluk)
                    .skSatirSarar(dogalEn: !sarar)
            }
        }, sag: { sarar in
            if let tutar = satir.p1x("tutarP1x") {
                Text(verbatim: SKTrainPara.pnl(tutar))
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(SKTrainPara.renk(tutar))
                    .skSatirSarar(dogalEn: !sarar)
            }
        }, bosluk: normalizeWidth(6))
    }
    private var anMetni: String? {
        guard let ms = satir["anMs"]?.sayi, ms.isFinite else { return nil }
        return SKM3Istemci.utc(Date(timeIntervalSince1970: ms / 1000)) + " UTC"
    }
}""",
}
# (i) Blok 534-d8 Y5/Y9: defterin TEK çağıranı — `SKDersOynatici` çağrı satırları tam satır (strip) çapası.
OYNATICI = TRAIN / "SKDersOynatici.swift"
CAGRI_SATIRLARI = ('SKDefter(turlar: sefer.turlar, turSuresiMs: ders.sabitler["ROUND_MS"]?.deger.sayi,',
                   'kararSuresiMs: ders.sabitler["FLAG_MS"]?.deger.sayi,',
                   'grafikAraligi: SKTrainGrafikSunum.seritAraligi(ders.kart.kalip, ders.sabitler),',
                   'sayacli: SKDefterSunum.sayacliMi(ders.kart.kalip))')
# K (b) DTO alanı okuma: izinli satırlar (tablo). Alan listesi `SKTrainTurDTO`dan türer; burada olmayan alan HİÇ okunamaz.
IZINLI_SATIR = {
    "id": {"if tur.id != sirali.last?.id {"},
    # Brif 549 (orkestra rol izni, KARAR 145): girdi satırı `secimYazili:` ile devam eder → satır sonu `)` değil `,`.
    "sonuc": {'netP1x: tur.netP1x, ucretP1x: tur.ucretP1x, karar: tur.karar, sonuc: tur.sonuc,', '(tur.sonuc?["funding"]?["satirlar"].dizi ?? []).compactMap(\\.nesneDegeri)'},
    "karar": {'netP1x: tur.netP1x, ucretP1x: tur.ucretP1x, karar: tur.karar, sonuc: tur.sonuc,'},
    "netP1x": {'netP1x: tur.netP1x, ucretP1x: tur.ucretP1x, karar: tur.karar, sonuc: tur.sonuc,'},
    # Brif 549: seçim yazıldı mı — sunucunun `gorunurDurum.secim`i, tek okuma yeri girdi kurucusu.
    "gorunurDurum": {'secimYazili: SKDefterSunum.secimYazili(tur.gorunurDurum), numara: numara, numaraGizli: numara == nil)'},
    "durum": {'self.init(sira: tur.sira, sembol: tur.sembol, aralik: grafikAraligi ?? tur.aralik, durum: tur.durum, kalip: tur.kalip,'},
    "kalip": {'self.init(sira: tur.sira, sembol: tur.sembol, aralik: grafikAraligi ?? tur.aralik, durum: tur.durum, kalip: tur.kalip,'},
    "sembol": {'self.init(sira: tur.sira, sembol: tur.sembol, aralik: grafikAraligi ?? tur.aralik, durum: tur.durum, kalip: tur.kalip,'},
    "aralik": {'self.init(sira: tur.sira, sembol: tur.sembol, aralik: grafikAraligi ?? tur.aralik, durum: tur.durum, kalip: tur.kalip,'},
    "sira": {'self.init(sira: tur.sira, sembol: tur.sembol, aralik: grafikAraligi ?? tur.aralik, durum: tur.durum, kalip: tur.kalip,',
             "let sirali = turlar.sorted { $0.sira > $1.sira }"},
    "dolumlar": {"ForEach(Array(tur.dolumlar.enumerated()), id: \\.offset) { _, d in"},
    # Dolum satırı `SKTrainDolumDTO.ucretP1x` okur (aynı ad, başka DTO; S kapsamı dışı, KARAR 41).
    # X28: + VOID turun girişte ödenen ücreti (P03 + P15 başlığı) — tek okuma yeri girdi kurucusu.
    "ucretP1x": {'Text(verbatim: AppLocale.t("sk.train.etiket.ucret", value: "FEE · %@").replacingOccurrences(of: "%@", with: SKTrainPara.metin(dolum.ucretP1x)))',
                 'netP1x: tur.netP1x, ucretP1x: tur.ucretP1x, karar: tur.karar, sonuc: tur.sonuc,'},
}


def duz(t: str) -> str:
    return re.sub(r"\s+", " ", yorumsuz(t)).strip()


def dto_alanlari() -> list[str] | None:
    k = (TRAIN / "SKTrainModelleri.swift").read_text(encoding="utf-8") if (TRAIN / "SKTrainModelleri.swift").is_file() else ""
    b = blok(yorumsuz(k), "struct SKTrainTurDTO:")
    return re.findall(r"^\s*(?:let|var) (\w+)\s*:", b, re.M) if b else None


def dengeli(t: str, i: int, ac: str = "{", kapa: str = "}") -> str:
    d = 0
    for k in range(i, len(t)):
        if t[k] == ac:
            d += 1
        elif t[k] == kapa:
            d -= 1
            if d == 0:
                return t[i:k + 1]
    return t[i:]


def blok_ts(kaynak: str, imza: str) -> str | None:
    """TypeScript (Server) kaynakları: ilk bulunuş (Swift sözcük çözümleyicisi TS dizelerini bilmez)."""
    i = kaynak.find(imza)
    if i < 0:
        return None
    j = kaynak.index("{", i)
    return kaynak[i:j] + dengeli(kaynak, j)


# ─── Swift sözcük çözümleyicisi (Blok 534-d8 K1-s) ───────────────────────────────────────────────────────────
# Dize literali (`"…"` · `"""…"""` · `#"…"#`, `\(…)` araya sokma dahil) ve yorum (`//` · iç içe `/* */`) ayrı parça.
# Denetçi Y2: dize içindeki `/*` `*/` yorum sanılıp siliniyordu → gövde KANON'a eşit görünüyordu.
def _dize_basi(t: str, i: int) -> bool:
    while i < len(t) and t[i] == "#":
        i += 1
    return i < len(t) and t[i] == '"'


def _parantez_sonu(t: str, i: int) -> int:
    d = 0
    while i < len(t):
        c = t[i]
        if c == '"' or (c == "#" and _dize_basi(t, i)):
            i = _dize_sonu(t, i)
            continue
        if c == "(":
            d += 1
        elif c == ")":
            d -= 1
            if d == 0:
                return i + 1
        i += 1
    return len(t)


def _dize_sonu(t: str, i: int) -> int:
    h = 0
    while t[i] == "#":
        h += 1
        i += 1
    cok = t.startswith('"""', i)
    i += 3 if cok else 1
    kapa, kacis = ('"""' if cok else '"') + "#" * h, "\\" + "#" * h
    while i < len(t):
        if t.startswith(kacis, i):
            k = i + len(kacis)
            i = _parantez_sonu(t, k) if k < len(t) and t[k] == "(" else k + 1
            continue
        if t.startswith(kapa, i):
            return i + len(kapa)
        if not cok and t[i] == "\n":
            return i
        i += 1
    return len(t)


def swift_parcala(t: str) -> list[tuple[str, str]]:
    """[(tür, metin)] — tür `kod` · `dize` · `yorum`; parçalar birleşince kaynak birebir."""
    out: list[tuple[str, str]] = []
    i = bas = 0
    n = len(t)
    while i < n:
        if t.startswith("//", i):
            j = t.find("\n", i)
            j = n if j < 0 else j
            tur = "yorum"
        elif t.startswith("/*", i):
            d, j = 0, i
            while j < n:
                if t.startswith("/*", j):
                    d, j = d + 1, j + 2
                elif t.startswith("*/", j):
                    d, j = d - 1, j + 2
                    if d == 0:
                        break
                else:
                    j += 1
            tur = "yorum"
        elif t[i] == '"' or (t[i] == "#" and _dize_basi(t, i)):
            j, tur = _dize_sonu(t, i), "dize"
        else:
            i += 1
            continue
        out += [("kod", t[bas:i]), (tur, t[i:j])]
        i = bas = j
    out.append(("kod", t[bas:]))
    return out


def yorumsuz(t: str) -> str:
    """Swift: yorumlar silinir, dize literalleri (içindeki `//` `/*` dahil) korunur."""
    return "".join(m for tur, m in swift_parcala(t) if tur != "yorum")


def yorumsuz_ts(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return "\n".join(re.sub(r"//.*$", "", l) for l in t.splitlines())


def maske(t: str) -> str:
    """Aynı boy: dize ve yorum içeriği boşluk (satır sonları kalır) — imza/küme yalnız KODda aranır."""
    return "".join(m if tur == "kod" else re.sub(r"[^\n]", " ", m) for tur, m in swift_parcala(t))


def _imza_deseni(imza: str) -> re.Pattern:
    return re.compile(r"^[ \t]*" + re.escape(imza.strip()) + (r"(?!\w)" if imza[-1:].isalnum() or imza[-1:] == "_" else ""), re.M)


def bulunus(kaynak: str, imza: str) -> int:
    """İmzanın KODda (dize/yorum dışı) satır başındaki bulunuş sayısı."""
    return len(_imza_deseni(imza).findall(maske(kaynak)))


def blok(kaynak: str, imza: str) -> str | None:
    """Swift: imza satır başında, dize/yorum dışında; süslü parantez dengesi maskede (dize içi `{` sayılmaz)."""
    mk = maske(kaynak)
    m = _imza_deseni(imza).search(mk)
    if not m:
        return None
    i = m.end() - len(imza.strip())
    if imza.startswith((" ", "\t")):
        i = m.start()
    j = mk.find("{", i)
    if j < 0:
        return None
    return kaynak[i:j] + kaynak[j:j + len(dengeli(mk, j))]


def kesim_dosyasi(yasa: dict[str, list[str]]) -> str | None:
    parcalar = ["import Foundation\n"]
    for yol, imza in KESIM:
        k = yol.read_text(encoding="utf-8") if yol.is_file() else ""
        b = blok(k, imza)
        if not b:
            yasa["V1"].append(f"kesim yok: `{imza}` ({yol.name})")
            return None
        parcalar.append(b)
    td = (TRAIN / "SKTurDurumu.swift").read_text(encoding="utf-8")
    ma = blok(td, "    var metinAnahtari")
    coin = [l for l in (UYG / "SK/Coin/SKCoinModel.swift").read_text(encoding="utf-8").splitlines() if "static let p1xDolar" in l]
    if not ma or not coin:
        yasa["V1"].append("kesim yok: `metinAnahtari` / `p1xDolar`")
        return None
    parcalar.append("extension SKTrainTurDurumu {\n" + ma + "\n}")
    parcalar.append("enum SKTrainZaman {}")
    parcalar.append("enum SKCoinPara {\n" + coin[0] + "\n}")
    return "\n\n".join(parcalar) + "\n"


def probe(yasa: dict[str, list[str]]) -> None:
    kesim = kesim_dosyasi(yasa)
    if kesim is None:
        return
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    kaynaklar = [SUNUM, *CEKIRDEK, PROBE]
    eksik = [str(k) for k in kaynaklar + [FIKSTUR] if not k.is_file()]
    if eksik:
        yasa["V1"].append(f"kaynak yok: {eksik}")
        return
    ozet = hashlib.sha256(kesim.encode())
    for k in kaynaklar:
        ozet.update(k.read_bytes())
    onbellek = Path(tempfile.gettempdir()) / f"sk-defter-sunum-534-{ozet.hexdigest()[:16]}"
    if not onbellek.is_file():
        with tempfile.TemporaryDirectory(prefix="sk-defter-534-") as d:
            kes = Path(d) / "kesim.swift"
            kes.write_text(kesim, encoding="utf-8")
            cikti = Path(d) / "probe"
            try:
                derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(kes), *map(str, kaynaklar), "-o", str(cikti)],
                                       capture_output=True, text=True, env=env, timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşmadı: {e}")
                return
            if derle.returncode != 0:
                hata = [l for l in derle.stderr.splitlines() if "error:" in l] or derle.stderr.strip().splitlines() or ["?"]
                yasa["D1"].append(f"probe derlenmedi: {hata[0][-220:]}")
                return
            cikti.replace(onbellek)
    args = [str(onbellek), str(FIKSTUR), str(STRINGS["en"][0]), str(STRINGS["tr"][0]), str(STRINGS["en"][1]), str(STRINGS["tr"][1])]
    kos = subprocess.run(args, capture_output=True, text=True, timeout=120)
    for l in kos.stdout.splitlines():
        mm = re.match(r"\s*(D\d) (.*)", l)
        if mm and mm.group(1) in yasa:
            yasa[mm.group(1)].append(mm.group(2))
    if kos.returncode != 0 and not (yasa["D1"] or yasa["D2"]):
        yasa["D1"].append(f"probe çöktü (çıkış {kos.returncode}): {kos.stderr.strip()[-200:]}")
    elif kos.returncode == 0 and "PROBE ✅" not in kos.stdout:
        yasa["V1"].append("probe hüküm satırı yok")


def anahtarlar(h, out: set[str]) -> None:
    if isinstance(h, dict):
        for k, v in h.items():
            out.add(k)
            anahtarlar(v, out)


def fikstur(yasa: dict[str, list[str]], sunucu: Path) -> None:
    try:
        f = json.loads(FIKSTUR.read_text(encoding="utf-8"))
        turlar = f["turlar"]
    except (OSError, ValueError, KeyError) as e:
        yasa["V1"].append(f"fikstür okunamadı: {e}")
        return
    if len(turlar) < 20:
        yasa["V1"].append(f"fikstür {len(turlar)} tur (< 20)")
    tpsl = yorumsuz_ts((sunucu / SRV_TPSL).read_text(encoding="utf-8"))
    sinyal = yorumsuz_ts((sunucu / SRV_SINYAL).read_text(encoding="utf-8"))
    tasfiye = yorumsuz_ts((sunucu / SRV_TASFIYE).read_text(encoding="utf-8"))
    sikisma = yorumsuz_ts((sunucu / SRV_SIKISMA).read_text(encoding="utf-8"))
    cagri = yorumsuz_ts((sunucu / SRV_CAGRI).read_text(encoding="utf-8"))
    # `kapanisAdimi` parametrelerinde tip nesnesi `{…}` var → gövde dönüş tipinden (`): KalipAdimi<P08Durum> {`) sonra kesilir.
    ka_i = tasfiye.find("function kapanisAdimi(")
    ka_j = tasfiye.find("): KalipAdimi<P08Durum> {", ka_i) if ka_i >= 0 else -1
    ka = dengeli(tasfiye, tasfiye.index("{", ka_j)) if ka_j >= 0 else ""
    p08k = "\n".join(b or "" for b in (ka, blok_ts(tasfiye, "export interface Mesafe "),
                                        blok_ts(tasfiye, "export interface FundingSatiri "), blok_ts(tasfiye, "export function basaBas("),
                                        blok_ts(tasfiye, "P08_KURAL_IZLERI")))  # `kaynakIzleri: P08_KURAL_IZLERI` (kural → kaynak izi)
    p05k = (blok_ts(tpsl, "function p05Kaydi(") or "") + "\n" + (blok_ts(tpsl, "function basaBas(") or "")
    srv = {"P05": p05k + "\n".join(dengeli(tpsl, m.end() - 1) for m in re.finditer(r"\bsonuc:\s*\{", tpsl) if "ders: 'P05'" in dengeli(tpsl, m.end() - 1)),
           "P01": "\n".join(dengeli(tpsl, m.end() - 1) for m in re.finditer(r"\bsonuc:\s*\{", tpsl) if "ders: 'P01'" in dengeli(tpsl, m.end() - 1)),
           "P02": "\n".join(dengeli(sinyal, m.end() - 1) for m in re.finditer(r"\bsonuc:\s*\{", sinyal) if "riskYuzde: g.riskYuzde" in dengeli(sinyal, m.end() - 1)),
           "P08": p08k,
           # P15: puan `sonuc`u (`const sonuc = {`) + VOID nodata dönüşü + akış rozeti (`akisRozeti`, iç içe `akis`).
           "P15": "\n".join(b or "" for b in (dengeli(sikisma, sikisma.index("{", sikisma.find("const sonuc = {"))) if "const sonuc = {" in sikisma else "",
                                               blok_ts(sikisma, "export function akisRozeti("),
                                               next((l for l in sikisma.splitlines() if "void: 'nodata'" in l), ""))),
           # X28: P03 puan `sonuc`u (`const sonuc = {`, iç içe `karsiOlgu`).
           "P03": dengeli(cagri, cagri.index("{", cagri.find("const sonuc = {"))) if "const sonuc = {" in cagri else ""}
    for d, k in srv.items():
        if len(k) < 200:
            yasa["V1"].append(f"Server {d} sonuc bloğu bulunamadı")
    reasons = set(re.findall(r"kacirildi\('(\w+)'", tpsl)) | set(re.findall(r"'(target|stop|time)'", tpsl))
    durumlar = {"BEKLIYOR", "ACIK", "KAPANDI", "KACIRILDI_GECERLI", "KACIRILDI_HATA", "VOID", "SURESI_DOLDU"}
    kaliplar = {"tp-sl-tur", "sinyal-seferi", "cagri", "bolge", "zamana-yayma", "likidite", "tasfiye", "sikisma"}
    kapsam: dict[tuple, set[str]] = {k: set() for k in KAPSAM}
    for t in turlar:
        ad, dil, tur = t.get("ad", "?"), t.get("dil"), t.get("tur", {})
        if dil not in ("en", "tr") or not t.get("pilot") or not t.get("beklenen"):
            yasa["F1"].append(f"{ad}: dil/pilot/beklenen eksik")
        if tur.get("durum") not in durumlar or tur.get("kalip") not in kaliplar:
            yasa["F1"].append(f"{ad}: durum/kalıp Swift ham değeri değil")
        s = tur.get("sonuc")
        ders = (s or {}).get("ders") or ("P02" if tur.get("kalip") == "sinyal-seferi" else "P08" if tur.get("kalip") == "tasfiye"
                                          else "P15" if tur.get("kalip") == "sikisma" else "P03" if tur.get("kalip") == "cagri" else tur.get("karar", {}).get("ders"))
        if s:
            k: set[str] = set()
            anahtarlar(s, k)
            yok = sorted(a for a in k if not re.search(r"(?<![\w$])" + re.escape(a) + r"(?![\w$])", srv.get(ders, "")))
            if ders not in srv or yok:
                yasa["F1"].append(f"{ad}: `sonuc` anahtarları Server {ders} sonuc'unda yok: {yok or ders}")
            if "reason" in s and s["reason"] not in reasons:
                yasa["F1"].append(f"{ad}: reason {s['reason']!r} Server kümesinde değil {sorted(reasons)}")
            if "mode" in s and s["mode"] not in {"enter", "pass", "missed"}:
                yasa["F1"].append(f"{ad}: mode {s['mode']!r}")
            if "res" in s and s["res"] not in {"TP", "SL", "SURE"}:
                yasa["F1"].append(f"{ad}: res {s['res']!r} (Server CikisNedeni)")
        # kapsam hücresi
        if ders == "P05" and s and s.get("mode") == "enter":
            hucre = ("P05", "enter", "yesil" if (tur.get("netP1x") or 0) >= 0 else "kirmizi")
        elif ders == "P05" and s and s.get("mode") == "pass":
            hucre = ("P05", "pass", "")
        elif ders == "P05" and s and s.get("mode") == "missed":
            hucre = ("P05", "missed", s.get("reason"))
        elif ders == "P05" and tur.get("durum") == "ACIK":
            hucre = ("P05", "acik", "")
        elif ders == "P01" and s:
            hucre = ("P01", s.get("res"), "")
        elif ders == "P01" and tur.get("durum") == "ACIK":
            hucre = ("P01", "acik", "")
        elif ders == "P02":
            hucre = ("P02", "KAPANDI" if tur.get("durum") == "KAPANDI" else "KACIRILDI", "")
        elif ders == "P08" and s:
            hucre = ("P08", s.get("kapanis"), "")
        elif ders == "P15" and tur.get("durum") == "VOID":
            hucre = ("P15", "VOID", "")
        elif ders == "P15" and s:
            hucre = ("P15", s.get("secim"), (s.get("akis") or {}).get("sinif"))
        else:
            hucre = None
        if hucre in kapsam:
            kapsam[hucre].add(dil)
    for h, gerek in KAPSAM.items():
        if not gerek <= kapsam[h]:
            yasa["F1"].append(f"kapsam hücresi eksik: {h} diller {sorted(gerek - kapsam[h])}")


def kapi(yasa: dict[str, list[str]]) -> None:
    defter = DEFTER.read_text(encoding="utf-8")
    sunum = SUNUM.read_text(encoding="utf-8")
    dk, sk = yorumsuz(defter), yorumsuz(sunum)
    # (a) yapı kümesi birebir
    #     Blok 534-d8 K1-s: küme KODda (dize/yorum maskeli) aranır; tablo dışı üst düzey `let/var/func/…` (ör. KANON
    #     metnini taşıyan yem dize) de kırmızı — dosya yalnız tablodaki yapıları taşır.
    dmk = maske(dk)
    yapilar = set(re.findall(r"^((?:private )?(?:struct|extension|enum|class|final class) \w+)", dmk, re.M))
    if yapilar != set(DEFTER_YAPILAR):
        yasa["K"].append(f"SKDefter.swift yapıları ≠ tablo: fazla {sorted(yapilar - set(DEFTER_YAPILAR))} eksik {sorted(set(DEFTER_YAPILAR) - yapilar)}")
    ust = re.findall(r"^(?:@\w+\s+)*(?:(?:private|fileprivate|internal|public|static|nonisolated)\s+)*(?:let|var|func|typealias|protocol|actor|macro)\b[^\n]*", dmk, re.M)
    if ust:
        yasa["K"].append(f"SKDefter.swift tablo dışı üst düzey bildirim: {[u.strip()[:60] for u in ust]}")
    # (b) model okuma yerleri — `SKTrainTurDTO`nun BÜTÜN alanları (Blok 534-d7 K1; d6'da 8 alandı). Etiket (`ad:`) sayılmaz.
    alanlar = dto_alanlari()
    if not alanlar or len(alanlar) < 20:
        yasa["V1"].append(f"SKTrainTurDTO alanları okunamadı ({alanlar})")
        alanlar = alanlar or []
    for alan in alanlar:
        izin = IZINLI_SATIR.get(alan, set())
        for l in dk.splitlines():
            if re.search(r"\b" + alan + r"\b(?!\s*:)", l) and l.strip() not in izin:
                yasa["K"].append(f"SKDefter.swift `{alan}` okuyor (izin dışı): {l.strip()[:100]}")
    # (c) biçimleyici / sözlük / renk yalnız izinli yerlerde
    tur_k = blok(dk, "private struct SKDefterTuru") or ""
    satir_k = blok(dk, "private struct SKDefterSatirGorunumu") or ""
    parca_k = blok(dk, "private struct SKDefterParcaGorunumu") or ""
    for ad, k in (("SKDefterTuru", tur_k), ("SKDefterSatirGorunumu", satir_k), ("SKDefterParcaGorunumu", parca_k)):
        if not k:
            yasa["K"].append(f"`{ad}` yok")
            continue
        for yasak in ("SKSayi.", "SKSanalDolar.", "SKM3Bicim.", "AppLocale.", "Color.rdl", "String(format:", ' ? Color', 'buyukHarf', "SKTrainPara."):
            if yasak in k:
                yasa["K"].append(f"`{ad}` kendi hesabını yapıyor: `{yasak}`")
    if "SKDefterSunum.tur(SKDefterTurGirdisi(tur, grafikAraligi: grafikAraligi, numara: numara), turSuresiMs: turSuresiMs, kararSuresiMs: kararSuresiMs," not in tur_k:
        yasa["K"].append("`SKDefterTuru` saf katmanı (`SKDefterSunum.tur`) çağırmıyor")
    if not re.search(r"ForEach\(Array\(satirlar\.enumerated\(\)\), id: \\\.offset\) \{ _, satir in\s*SKDefterSatirGorunumu\(satir: satir\)", tur_k):
        yasa["K"].append("`SKDefterTuru` saf satırları `SKDefterSatirGorunumu` ile çizmiyor")
    # #453: sol · esnek boşluk · sağ düzeni `SKDefterIkiYan`da (doğal en yan yana ya da iki satır; AX1'de kesme yok).
    if not re.search(r"case \.sutunlar\(let sol, let sag\):\s*SKDefterIkiYan\(sol: \{ sarar in\s*ForEach\(Array\(sol\.enumerated\(\)\)[^\n]*\n\s*\}, sag: \{ sarar in\s*ForEach\(Array\(sag\.enumerated\(\)\)", satir_k):
        yasa["K"].append("`SKDefterSatirGorunumu.sutunlar` sol · Spacer · sağ değil")
    if "SKKotasyonSatiri(etiket: etiket, deger: deger, degerRengi: rol.renk)" not in satir_k:
        yasa["K"].append("`SKDefterSatirGorunumu.kotasyon` rolün rengini çizmiyor")
    if not re.search(r"if parca\.bicim == \.rozet \{\s*SKRozet\(metin: parca\.metin, renk: parca\.rol\.renk, bicim: \.cerceve\)", parca_k) \
            or not re.search(r"\(parca\.sayisal \? yazi\.monospacedDigit\(\) : yazi\)\s*\.rdlYazi\(parca\.rol\.yaziRolu\)\s*\.foregroundStyle\(parca\.rol\.renk\)\s*\.skSatirSarar\(dogalEn: !sarar\)", parca_k):
        yasa["K"].append("`SKDefterParcaGorunumu` rozet / yazı çizimi rolden değil")
    # Blok 539 D1: rol → renk · hex · yazı rolü TEK tablo `SKTrainRolGorunumu.swift`te (defterde ikinci tablo yok);
    # her rolün rengi ve grafik hex'i AYNI palet anahtarı (önce `.vurgu` renk camgöbeği / hex amber).
    gk = yorumsuz(GORUNUM.read_text(encoding="utf-8")) if GORUNUM.is_file() else ""
    if bulunus(dk, "extension SKDefterRol"):
        yasa["K"].append("SKDefter.swift'te `extension SKDefterRol` var (renk tablosu yalnız SKTrainRolGorunumu.swift)")
    rol_k = blok(gk, "extension SKDefterRol") or ""
    renk_k = blok(rol_k, "var renk: Color") or ""
    hex_k = blok(rol_k, "@MainActor var hex: String") or ""
    ROL = {"govde": (".rdlMetin", "SKTemaHex.metin"), "etiket, .soluk": (".rdlSoluk", "SKTemaHex.soluk"),
           "veri": (".rdlVeri", "SKTemaHex.veri"), "zarar": (".rdlZarar", "SKTemaHex.zarar"),
           "vurgu": (".rdlVurgu", "SKTemaHex.vurgu"), "amber": (".rdlAmber", "SKTemaHex.amber")}
    if bulunus(gk, "extension SKDefterRol") != 1 or not renk_k or not hex_k \
            or not all(f"case .{r}: return {c}" in renk_k and f"case .{r}: return {h}" in hex_k for r, (c, h) in ROL.items()) \
            or renk_k.count("case .") != len(ROL) or hex_k.count("case .") != len(ROL) \
            or "var yaziRolu: RDLYaziRolu { self == .etiket ? .etiket : .satirMetni }" not in rol_k:
        yasa["K"].append("`SKDefterRol` renk/hex/yazı rolü tablosu ≠ plan §0.3 ya da rol iki renk (govde metin · etiket/soluk soluk · veri · zarar · vurgu · amber; renk = hex)")
    tema = (UYG / "SK/Terminal/SKTerminalDurumu.swift").read_text(encoding="utf-8") if (UYG / "SK/Terminal/SKTerminalDurumu.swift").is_file() else ""
    for ad, palet in (("metin", "metin"), ("soluk", "soluk"), ("veri", "veri"), ("zarar", "zarar"), ("vurgu", "vurgu"), ("amber", "amber")):
        if f"@MainActor static var {ad}: String {{ hex(TemaYonetici.palet.{palet}) }}" not in tema:
            yasa["K"].append(f"SKTemaHex.{ad} palet.{palet} değil")
    renkler = (UYG / "Extensions&Enums/Color.swift").read_text(encoding="utf-8") if (UYG / "Extensions&Enums/Color.swift").is_file() else ""
    if "static var rdlVurgu: Color { brandCyan }" not in renkler or "static var brandCyanHex: String { TemaYonetici.palet.vurgu }" not in renkler:
        yasa["K"].append("rdlVurgu ↛ palet.vurgu (renk ≠ hex)")
    # (d) biçim yasağı: iki defter dosyasında String(format:) 0, dize içi `\(` 0; sunum yalnız Foundation
    for ad, k in (("SKDefter.swift", dk), ("SKDefterSunum.swift", sk)):
        if "String(format:" in k:
            yasa["K"].append(f"{ad}: `String(format:` yasak (sayı metni yalnız SKSayi/SKSanalDolar/SKM3Bicim)")
        if re.search(r'"[^"\n]*\\\(', k):
            yasa["K"].append(f"{ad}: dize içi `\\(` yasak")
    if re.findall(r"^import (?!Foundation$)\w+", sk, re.M) or re.search(r"\b(Color|View|Text|SwiftUI)\b", sk):
        yasa["K"].append("SKDefterSunum.swift Foundation dışına çıkıyor (SwiftUI/Color/View)")
    # (e) sözlük: uygulama sözlüğü AppLocale'e, büyük harf `.dil` kipine bağlı
    soz_k = blok(dk, "extension SKDefterSozlugu") or ""
    if not re.search(r"SKDefterSozlugu\(dil: AppLocale\.paraDili,\s*t: \{ AppLocale\.t\(\$0, value: \$1\) \},\s*cogul: \{ AppLocale\.plural\(\$0, \$1, \$2\) \},\s*buyukHarf: \{ \$0\.buyukHarf\(\.dil\) \}\)", soz_k):
        yasa["K"].append("uygulama sözlüğü AppLocale.t(value:) · plural · buyukHarf(.dil) değil")
    # (f) sunum: her `s.t("K", "V")` anahtarı iki `.strings`te var (uydurma anahtar yok)
    kullanilan = set(re.findall(r'\bsoz\.t\("([\w.]+)"', sk)) | set(re.findall(r'\bsoz\.cogul\("([\w.]+)"', sk))
    for d, (strs, sd) in STRINGS.items():
        m = strs.read_text(encoding="utf-8") if strs.is_file() else ""
        c = sd.read_text(encoding="utf-8") if sd.is_file() else ""
        yok = sorted(a for a in kullanilan if f'"{a}" =' not in m and f"<key>{a}</key>" not in c)
        if yok:
            yasa["K"].append(f"{d} Localizable: sunumun anahtarı yok: {yok}")
    if len(kullanilan) < 20:
        yasa["V1"].append(f"sunum anahtar sayısı {len(kullanilan)} (< 20)")
    # (g) gövde çapası — kanonik metinle bütünüyle eşit (Blok 534-d7 K1)
    for imza, kanon in KANON.items():
        n_imza = bulunus(dk, imza)
        if n_imza > 1:
            yasa["K"].append(f"gövde çapası: `{imza}` dosyada {n_imza} kez (tam bir kez olmalı)")
        b = blok(dk, imza)
        if b is None:
            yasa["K"].append(f"gövde çapası: `{imza}` yok")
            continue
        g, c = duz(b), duz(kanon)
        if g != c:
            n = next((i for i, (x, y) in enumerate(zip(g, c)) if x != y), min(len(g), len(c)))
            yasa["K"].append(f"gövde çapası: `{imza}` kanonik metinden ayrıldı @{n}: «…{g[max(0, n - 30):n + 50]}…»")
    # (h) N3 — durum rozeti rengi tek tablo: `SKTrainTurDurumu.renk` saf `durumRolu`ndan türer
    #     Blok 534-d8 K1-s (Y16): extension dosyada TAM BİR kez; `renk` aranırken dize/yorum maskeli (dize yemi sayılmaz).
    tdk = yorumsuz((TRAIN / "SKTurDurumu.swift").read_text(encoding="utf-8")) if (TRAIN / "SKTurDurumu.swift").is_file() else ""
    td_b = blok(tdk, "extension SKTrainTurDurumu") or ""
    td_m = maske(td_b)
    if not td_b:
        yasa["V1"].append("SKTurDurumu.swift `extension SKTrainTurDurumu` yok")
    elif bulunus(tdk, "extension SKTrainTurDurumu") != 1:
        yasa["K"].append(f"N3: `extension SKTrainTurDurumu` SKTurDurumu.swift'te {bulunus(tdk, 'extension SKTrainTurDurumu')} kez (tam bir kez olmalı)")
    elif "var renk: Color { SKDefterSunum.durumRolu(self).renk }" not in re.sub(r"\s+", " ", td_m) or ".rdl" in td_m \
            or len(re.findall(r"\bvar renk\b", td_m)) != 1:
        yasa["K"].append("N3: `SKTrainTurDurumu.renk` saf `SKDefterSunum.durumRolu(self).renk` değil (ikinci renk tablosu)")
    # (i) Blok 534-d8 Y5/Y9: çağıran — `SKDefter(` uygulamada TEK çağrı, `SKDersOynatici`de, satırları tam çapalı
    #     (turlar süzülmez/kesilmez, sabitler takas edilmez; sarmal yeni dosya ikinci çağrı sayılır).
    cagrilar = []
    for f in sorted(UYG.rglob("*.swift")):
        try:
            m = f.read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError):
            continue
        if "SKDefter" in m:
            n = len(re.findall(r"\bSKDefter\s*(?:\(|\.init\b)", maske(m)))
            # I-P15b: 375 pt ölçümünün parçası (baştan sona `#if DEBUG`, oyuncu yolu görmez) defteri fikstür turlarıyla
            # AYNEN çizer — tek çağrı, süzgeçsiz; dosya DEBUG kabuğundan çıkarsa ya da ikinci çağrı eklenirse istisna düşer.
            if f.name == "SKP15GenislikParcalari.swift" and n == 1 and m.lstrip().startswith("//") and "\n#if DEBUG\n" in m \
                    and m.rstrip().endswith("#endif") and "SKDefter(turlar: turlar)" in m:
                continue
            # I-P16b: P16 görsel kabul vitrini (baştan sona `#if DEBUG`, `-sk_p16_vitrin`) karne hâlinde defteri Server Zod'lu
            # fikstür turlarıyla AYNEN çizer — aynı dar istisna (tek çağrı, süzgeçsiz, DEBUG kabuğu). #462: P03 vitrini aynı
            # istisnayla (tur sonu karnesi hâli, fikstür Server yolundan + Zod'lu; `x462_p03_vitrin_guard` D1).
            if f.name in ("SKP16Vitrini.swift", "SKP17Vitrini.swift", "SKP03Vitrini.swift") and n == 1 and m.lstrip().startswith("//") and "\n#if DEBUG\n" in m \
                    and m.rstrip().endswith("#endif") and "SKDefter(turlar: b.sefer.turlar)" in m:
                continue
            cagrilar += [f.name] * n
    if cagrilar != ["SKDersOynatici.swift"]:
        yasa["K"].append(f"(i) `SKDefter(` çağrısı tam bir kez ve yalnız SKDersOynatici.swift'te olmalı: {cagrilar}")
    oy = [l.strip() for l in yorumsuz(OYNATICI.read_text(encoding="utf-8")).splitlines()] if OYNATICI.is_file() else []
    if not oy:
        yasa["V1"].append("SKDersOynatici.swift yok")
    elif sum(1 for i in range(len(oy) - len(CAGRI_SATIRLARI) + 1) if tuple(oy[i:i + len(CAGRI_SATIRLARI)]) == CAGRI_SATIRLARI) != 1:
        yasa["K"].append(f"(i) SKDersOynatici defter çağrısı tam satır çapasından ayrıldı: {CAGRI_SATIRLARI[0][:60]}…")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    try:
        sunucu = ortak_kok("ev")
        for y in (SRV_TPSL, SRV_SINYAL):
            (sunucu / y).read_text(encoding="utf-8")
    except (OSError, SystemExit) as e:
        print(f"🔴 ÖLÇÜLEMEDİ: Server kökü/dosyası okunamadı: {e}")
        return 2
    if not SUNUM.is_file() or not DEFTER.is_file():
        print("🔴 ÖLÇÜLEMEDİ: SKDefterSunum.swift / SKDefter.swift yok")
        return 2
    fikstur(yasa, sunucu)
    kapi(yasa)
    probe(yasa)
    kirmizi = sum(len(v) for v in yasa.values())
    if kirmizi:
        print(f"🔴 sk_defter_sunum_534: {kirmizi} bulgu")
        for y in YASALAR:
            for b in yasa[y]:
                print(f"  {y} {b}")
        return 1
    n = len(json.loads(FIKSTUR.read_text(encoding="utf-8"))["turlar"])
    print(f"✅ sk_defter_sunum_534: {len(YASALAR)} yasa yeşil · {n} fikstür turu birebir (Server {sunucu.name})")
    return 0


if __name__ == "__main__":
    sys.exit(main())

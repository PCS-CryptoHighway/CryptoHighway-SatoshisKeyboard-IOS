#!/usr/bin/env python3
"""
MUTASYON SINAVI — sk_p17_kabul_ret_guard.py (I-P17a · P17-PLAN §3, 2026-11-08)

Nöbetin yasalarını birer mutasyonla sınar. Server dosyaları bu oturumun değildir: salt okunur, mutasyona uğratılmaz.
Her mutasyon: kaynağı geçici değiştir → nöbeti koş → çıkış 1 + beklenen yasanın satırı → `finally` içinde BAYT BAYT
geri yaz. Sonunda nöbet yeşil, `git status --porcelain` başlangıçtakiyle aynı.

⚠ Bu dosya nöbet DEĞİLDİR: kaynağı YAZAR, süite paralel giremez; koşucunun keşif deseni bilerek tek parça yazılmaz.
"""
from __future__ import annotations

import json
import os
import subprocess
import sys
from pathlib import Path

BURASI = Path(__file__).resolve().parent
KOK = BURASI.parent.parent
NOBET = BURASI / "sk_p17_kabul_ret_guard.py"
TRAIN = KOK / "CryptoHighway" / "SK" / "Train"
PARCA = TRAIN / "SKP17Parcalari.swift"
KARNE = TRAIN / "SKP17Karnesi.swift"
KALIP_KARNESI = TRAIN / "SKKalipKarnesi.swift"
SK_KARNE = TRAIN / "SKKarne.swift"
DEFTER = TRAIN / "SKDefterSunum.swift"
EKRAN = TRAIN / "Kalip" / "SKKalipKabulRet.swift"
OYN = TRAIN / "SKDersOynatici.swift"
SERVIS = TRAIN / "SKTrainServisi.swift"
KART = TRAIN / "SKDersKarti.swift"
GRAFIK = TRAIN / "SKTrainGrafigi.swift"
VITRIN_GOMU = TRAIN / "SKP17VitrinFiksturu.swift"
VITRIN = TRAIN / "SKP17Vitrini.swift"
PROBE = BURASI / "sk_p17_kabul_ret_probe.swift"
FIKSTUR = BURASI / "sk_p17_t9_fikstur.json"
EN = KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings"


def fikstur_degistir(f):
    def uygula(metin: str) -> str:
        d = json.loads(metin)
        f(d)
        return json.dumps(d, ensure_ascii=False, indent=1)
    return uygula


def okunmus_kaybolur(d):
    d["gorunurDurum"] = [v for v in d["gorunurDurum"] if v["ad"] != "okunmus"]


def dogru_ters(d):
    for v in d["gorunurDurum"]:
        if v["ad"] == "okunmus":
            v["yanit"]["bolgeler"][0]["dogru"] = False


MUTASYONLAR = [
    # ── I-P17b · karne + defter
    ("K1 açık sefer VOID der", "D2", KARNE, 'if seferDurumu == "ACIK" {', 'if seferDurumu == "AC" {'),
    ("K2 tur VOID seri verir", "D2", KARNE, 'if turVoid || seferDurumu == "VOID" {', 'if seferDurumu == "VOID" {'),
    ("K3 bekleme puanlanan yerine okunan", "D2", KARNE, "SKSayi.sayi(Double(d.puanlanan), hane: 0, dil: dil)))\n        }", "SKSayi.sayi(Double(d.okunan), hane: 0, dil: dil)))\n        }"),
    ("K4 doğru işareti ters", "D2", KARNE, 'case .mantik(true): isaret = Hucre(metin: soz.t("sk.train.p09.dogru", "RIGHT"), rol: .kazanc)', 'case .mantik(false): isaret = Hucre(metin: soz.t("sk.train.p09.dogru", "RIGHT"), rol: .kazanc)'),
    ("K5 oran b sıfırda basılır", "D2", KARNE, "guard var_, b > 0 else { return \"—\" }", "guard var_ else { return \"—\" }"),
    ("K6 VOID satırı hep çizilir", "D2", KARNE, "if t.voidN > 0 {", "if t.voidN >= 0 {"),
    ("K7 ders hazır değilken sayı", "D2", KARNE, 'bos("sk.train.p17.hicUlasilmadi", "NEVER REACHED")', 'Satir(etiket: soz.t("sk.train.p17.hicUlasilmadi", "NEVER REACHED"), deger: Hucre(metin: "0", rol: .metin))'),
    ("K8 VOID dipnotu tüm bölgeler", "D2", KARNE, 'guard h["st"].metinDegeri == "void", let n', 'guard let n'),
    ("K9 ortZiyaret tam sayı", "D2", KARNE, "SKSayi.sayi($0, hane: 1, dil: dil) } ?? \"—\"", "SKSayi.sayi($0, hane: 0, dil: dil) } ?? \"—\""),
    ("K10 istemci oran hesaplar", "K", KARNE, "        let var_ = t.okunan > 0\n", "        let var_ = t.okunan > 0\n        _ = [t.okunan].filter { $0 > 0 }\n"),
    ("K11 görünüm sayar", "K", KARNE, "        let satirlar = SKP17KarneSunum.bolgeSatirlari(bolgeler, soz: soz)\n", "        let satirlar = SKP17KarneSunum.bolgeSatirlari(bolgeler, soz: soz)\n        _ = satirlar.count\n"),
    ("K12 süre satırı çizilmez", "K", KARNE, "sureSatiri: t.sureSatiri?.metin(sablonlar)", "sureSatiri: nil"),
    ("K13 bekleme bileşeni yok", "K", KARNE, "SKKarakterSatiri(metin: bos)", "Text(verbatim: bos)"),
    ("K14 varsayılan bayt değil", "S", KARNE, '"sk.train.p17.karne.ulasti", "REACHED BY PRICE"', '"sk.train.p17.karne.ulasti", "REACHED"'),
    ("K15 anahtar katalogda yok", "S", KARNE, '"sk.train.p17.karne.okunan", "CALLED"', '"sk.train.p17.karne.okunanX", "CALLED"'),
    ("K16 KalipKarnesi P17 dalı yok", "K", KALIP_KARNESI, 'case "P17": SKP17Karnesi(', 'case "P17x": SKP17Karnesi('),
    ("K17 varMi P17 yok", "K", KALIP_KARNESI, '["P17", "P01",', '["P01",'),
    ("K18 P17 para satırı çizer", "K", SK_KARNE, " || ders?.kart.kalip == .kabulRet }", " }"),
    ("K19 kapanan turda kayıt okunmaz", "K", SK_KARNE, '$0.sonuc?["bolgeKayitlari"]?.dizi ?? $0.gorunurDurum?["bolgeler"]?.dizi ?? []', '$0.gorunurDurum?["bolgeler"]?.dizi ?? []'),
    ("K20 tur VOID geçmez", "K", SK_KARNE, "turVoid: sefer.turlar.last?.durum == .void", "turVoid: false"),
    ("K21 araKarne çizilmez", "K", OYN, "durum.sonKapananTur == nil, SKP17KarneSunum.okunanVar(sefer.araKarne)", "durum.sonKapananTur == nil, false"),
    ("K22 yeni sefer sözü genel", "K", OYN, 'AppLocale.t("sk.train.p17.sonraki", value: "READ THE NEXT LEVEL")', 'AppLocale.t("sk.train.eylem.yeniSefer", value: "START A NEW CAMPAIGN")'),
    ("K23 defter kartı yok", "K", OYN, "ders.kart.kalip == .itki || ders.kart.kalip == .kabulRet {", "ders.kart.kalip == .itki {"),
    ("K24 defter dalı çağrılmaz", "K", DEFTER, "satirlar += p17Satirlari(g.sonuc, sozluk: soz)", "satirlar += []"),
    ("K25 defter başlığı 1m yazar", "K", DEFTER, "kalip == .kabulRet ? nil : okunurAralik(aralik, dil: dil)", "okunurAralik(aralik, dil: dil)"),
    ("K26 defter GEÇTİ veri rengi", "D2", DEFTER, 'soz.t("sk.train.p17.durum.broken", "THROUGH"), rol: .zarar)', 'soz.t("sk.train.p17.durum.broken", "THROUGH"), rol: .veri)'),
    ("K27 defter VOID durumu amber", "D2", DEFTER, 'soz.t("sk.train.p04.durum.void", "VOID · NO DATA"), rol: .soluk)\n            }\n            let isaret', 'soz.t("sk.train.p04.durum.void", "VOID · NO DATA"), rol: .amber)\n            }\n            let isaret'),
    ("K28 defter doğru ters", "D2", DEFTER, 'case .mantik(true): isaret = SKDefterParca(metin: soz.t("sk.train.p09.dogru", "RIGHT"), rol: .veri)', 'case .mantik(false): isaret = SKDefterParca(metin: soz.t("sk.train.p09.dogru", "RIGHT"), rol: .veri)'),
    # ── D2 · saf katman davranışı
    ("M1 fitil iki hane", "D2", PARCA, "return SKSayi.yuzdeIsaretsiz(f * 100, dil: dil, hane: 0)", "return SKSayi.yuzdeIsaretsiz(f * 100, dil: dil, hane: 2)"),
    ("M2 fitil aralık dışı basılır", "D2", PARCA, "guard let f, f.isFinite, f >= 0, f <= 1 else { return \"—\" }", "guard let f, f.isFinite else { return \"—\" }"),
    ("M3 GEÇTİ veri rengi", "D2", PARCA, '        case "broken": return .zarar\n', '        case "broken": return .veri\n'),
    ("M4 DÖNDÜ P04 anahtarı", "D2", PARCA, '        case "held": return ("sk.train.p17.durum.held", "TURNED")', '        case "held": return ("sk.train.p03.tuttu", "HELD")'),
    ("M5 dogru nil'de rozet", "D2", PARCA, "        guard let d = dogru else { return nil }\n        return d ? (\"sk.train.p09.dogru\"",
     "        let d = dogru ?? true\n        return d ? (\"sk.train.p09.dogru\""),
    ("M6 kuyruk nil'de yazılır", "D2", PARCA, "        guard let d = dogru else { return nil }\n        return d ? (\"sk.train.p17.olay.dogru\"",
     "        let d = dogru ?? false\n        return d ? (\"sk.train.p17.olay.dogru\""),
    ("M7 odak sırası ters (bekleyen önce)", "D2", PARCA,
     '        if let e = bolgeler.filter({ $0.st == "eval" }).max(by: { ($0.touchT ?? 0) < ($1.touchT ?? 0) }) { return e }\n',
     '        if let w = bolgeler.first(where: { $0.st == "wait" && $0.uzaklikAtr != nil }) { return w }\n        if let e = bolgeler.filter({ $0.st == "eval" }).max(by: { ($0.touchT ?? 0) < ($1.touchT ?? 0) }) { return e }\n'),
    ("M8 liste 4 satır", "D2", PARCA, "return Array((acik + biten).prefix(3))", "return Array((acik + biten).prefix(4))"),
    ("M9 liste sonuçlananlar eski önce", "D2", PARCA, "sorted { ($0.resT ?? 0) > ($1.resT ?? 0) }", "sorted { ($0.resT ?? 0) < ($1.resT ?? 0) }"),
    ("M10 MUM K'de kıstırılmaz", "D2", PARCA, 'if st == "eval" { return min(max(closes ?? 0, 0) + 1, tavan) }', 'if st == "eval" { return max(closes ?? 0, 0) + 1 }'),
    ("M11 MUM puanlananda +1 yok", "D2", PARCA, 'if st == "eval" { return min(max(closes ?? 0, 0) + 1, tavan) }', 'if st == "eval" { return min(max(closes ?? 0, 0), tavan) }'),
    ("M12 VOID bölgeye MUM", "D2", PARCA, "        if sinanmis(st) { return min(max(closes ?? 0, 0), tavan) }\n        return nil\n",
     "        return min(max(closes ?? 0, 0), tavan)\n"),
    ("M13 N1 önizleme ATR'si önce", "D2", PARCA, "        gorunurAtr ?? onizlemeAtr\n", "        onizlemeAtr ?? gorunurAtr\n"),
    ("M14 bilinmeyen ret MAXZ sözü", "D2", PARCA,
     '["MAXZ", "FIYATI_KAPSIYOR", "FIYATA_YAKIN", "TUR_DOLU", "ZIYARET_YOK"].contains(ret) ? "sk.train.p17.ret." + ret : nil',
     '["MAXZ", "FIYATI_KAPSIYOR", "FIYATA_YAKIN", "TUR_DOLU", "ZIYARET_YOK"].contains(ret) ? "sk.train.p17.ret." + ret : "sk.train.p17.ret.MAXZ"'),
    ("M15 ZIYARET_YOK ret listesinden düştü", "R", PARCA,
     '["MAXZ", "FIYATI_KAPSIYOR", "FIYATA_YAKIN", "TUR_DOLU", "ZIYARET_YOK"].contains(ret)', '["MAXZ", "FIYATI_KAPSIYOR", "FIYATA_YAKIN", "TUR_DOLU"].contains(ret)'),
    ("M16 kilit HAZIR_DEGIL sözü düştü", "R", PARCA, '        case "HAZIR_DEGIL": return "sk.train.p17.kilit.HAZIR_DEGIL"\n', ""),
    ("M17 ÇEVRİMDIŞI taslağı ezmiyor", "D2", PARCA,
     '        if okumaDustu || grafikCevrimdisi || onizlemeNeden == "OFFLINE" { return .cevrimdisi }\n        if kayitBekleniyor { return .kayit }\n        if taslakVar { return .taslak }\n',
     '        if taslakVar { return .taslak }\n        if okumaDustu || grafikCevrimdisi || onizlemeNeden == "OFFLINE" { return .cevrimdisi }\n        if kayitBekleniyor { return .kayit }\n'),
    ("M18 kayıt beklemesi taslaktan sonra", "D2", PARCA,
     "        if kayitBekleniyor { return .kayit }\n        if taslakVar { return .taslak }\n",
     "        if taslakVar { return .taslak }\n        if kayitBekleniyor { return .kayit }\n"),
    ("M19b önizleme yokken boş ipucu", "D2", PARCA, "        if !onizlemeVar { return .yukleniyor }\n", ""),
    ("M19c ekran önizleme varlığını geçmiyor", "K", EKRAN, "onizlemeVar: onizleme != nil,", "onizlemeVar: true,"),
    ("M19 bilinmeyen kilit nedeni boş kabul", "D2", PARCA, "        if let n = onizlemeNeden { return .kilit(neden: n) }\n",
     '        if let n = onizlemeNeden, ["MAXZ", "TUR_DOLU", "HAZIR_DEGIL"].contains(n) { return .kilit(neden: n) }\n'),
    ("M20 ret varken tuş açık", "D2", PARCA, "kilitAcik && ret == nil && !mesgul && !cevrimdisi", "kilitAcik && !mesgul && !cevrimdisi"),
    ("M21 çevrimdışı tuş açık", "D2", PARCA, "kilitAcik && ret == nil && !mesgul && !cevrimdisi", "kilitAcik && ret == nil && !mesgul"),
    ("M22 önizleme yokken çizim açık", "D2", PARCA, "cevrimdisi || kilitAcik != true || !cizimAraligi", "cevrimdisi || kilitAcik == false || !cizimAraligi"),
    ("M23 4SA'da çizim açık", "D2", PARCA, "cevrimdisi || kilitAcik != true || !cizimAraligi", "cevrimdisi || kilitAcik != true"),
    ("M24 tuş sırası RET önce", "D2", PARCA, 'static let tusSirasi = ["KABUL", "RET", "YENIDEN"]', 'static let tusSirasi = ["RET", "KABUL", "YENIDEN"]'),
    ("M25 bant opaklığı P04'ten ayrı", "R", PARCA, "    static let dolguIzlenen = 0.16\n", "    static let dolguIzlenen = 0.2\n"),
    ("M26 sonuçlanan bant penceresiz çizilir", "D2", PARCA, "            guard let bas = pencereBasMs, let r = z.resT, r >= bas else { return nil }\n", ""),
    ("M27 taslak tarafı ters", "D2", PARCA, '        return (bas + son) / 2 > p ? "S" : "R"', '        return (bas + son) / 2 > p ? "R" : "S"'),
    ("M28 geri hareket AWAY'siz uydurur", "D2", PARCA, '(away.map { SKSayi.sayi($0, hane: 2, dil: dil) } ?? "—")', '(away.map { SKSayi.sayi($0, hane: 2, dil: dil) } ?? "1.00")'),
    ("M29 saf blok SwiftUI'ye dokunur", "D1", PARCA, "    static let tusSirasi = [", "    static let renkler = [Color.red]\n    static let tusSirasi = ["),
    ("M30 saf blokta ikinci aritmetik", "K", PARCA, "    static func ziyaret(_ n: Int, dil: SKParaDili) -> String {",
     "    static func oran(_ a: Double, _ b: Double) -> Double { a / Double(b) }\n    static func ziyaret(_ n: Int, dil: SKParaDili) -> String {"),
    ("M31 bilinmeyen okuma KABUL sözü", "D2", PARCA, '        default: return nil\n        }\n    }\n\n    // MARK: Biçim',
     '        default: return ("sk.train.p17.okuma.KABUL", "ACCEPTED")\n        }\n    }\n\n    // MARK: Biçim'),
    ("M32 uzaklıksız bekleyen odak", "D2", PARCA, '        return bolgeler.filter { $0.st == "wait" && $0.uzaklikAtr != nil }', '        return bolgeler.filter { $0.st == "wait" }'),
    # ── K · kablo
    ("M33 ekran iskelete döner", "K", EKRAN, "        VStack(alignment: .leading, spacing: normalizeHeight(12)) {\n            fiyatSatiri\n",
     "        SKKalipIskeleti()\n        VStack(alignment: .leading, spacing: normalizeHeight(12)) {\n            fiyatSatiri\n"),
    ("M34 N1 başlık yalnız önizlemeden", "K", EKRAN, "SKP17Sunum.atrBaslik(gorunurAtr: gorunur?.atr, onizlemeAtr: onizleme?.atr)",
     "SKP17Sunum.atrBaslik(gorunurAtr: nil, onizlemeAtr: onizleme?.atr)"),
    ("M35 tuş haptiği açık", "K", EKRAN,
     '                          boy: .esnek(asgariYukseklik: 44), acik: acik, basisHaptigi: false) {\n                Task { await oku(.RET) }',
     '                          boy: .esnek(asgariYukseklik: 44), acik: acik) {\n                Task { await oku(.RET) }'),
    ("M36 RET tuşu KABUL yollar", "K", EKRAN, "                Task { await oku(.RET) }", "                Task { await oku(.KABUL) }"),
    ("M37 YENİDEN istek atar", "K", EKRAN, "    private func yeniden() {\n        taslak = nil\n",
     "    private func yeniden() {\n        Task { _ = await baglam.turAc([:]) }\n        taslak = nil\n"),
    ("M38 karar gövdesi elle", "K", EKRAN, "let govde = SKTrainKabulRetIstek.karar(a: t.a, b: t.b, dokunus: t.dokunus, okuma: okuma) else { return }",
     'let govde: [String: SKHamJSON]? = ["okuma": .metin(okuma.rawValue)] else { return }'),
    ("M39 önizleme sorgusu elle", "K", EKRAN, "SKTrainKabulRetIstek.onizlemeSorgusu(a: $0.a, b: $0.b, dokunus: $0.dokunus)",
     '[(ad: "a", deger: String($0.a)), (ad: "b", deger: String($0.b)), (ad: "dokunus", deger: $0.dokunus ? "1" : "0")]'),
    ("M40 ritim 5 sn", "K", EKRAN, "                bekle = 15\n", "                bekle = 5\n"),
    ("M41 ikinci grafik (4SA ayrı WKWebView)", "K", EKRAN, "                    .overlay { cizimKatmani }\n",
     "                    .overlay { cizimKatmani }\n                SKTrainGrafigi(sembol: s, aralik: iv4, cizgiler: [], bantlar: [])\n"),
    ("M42 çizim 4SA'da da", "K", EKRAN, "private var cizimAraliginda: Bool { iv != nil && (aralik ?? iv) == iv }", "private var cizimAraliginda: Bool { iv != nil }"),
    ("M43 tost kuyruğu yok", "K", EKRAN, 'let kuyruk = SKP17Sunum.kuyrukAnahtari(z.dogru).map { " " + AppLocale.t($0.0, value: $0.1) } ?? ""', 'let kuyruk = ""'),
    ("M44 ses kendi noktasından", "K", EKRAN, "if let o = SKBolgeSunum.calinacak(olaylar) { SKKalipBolge.cal(o) }",
     "if SKBolgeSunum.calinacak(olaylar) != nil { SFXManager.shared.play(.dismiss, haptic: .light) }"),
    ("M45 geri sayım rengi elle", "K", EKRAN, ".foregroundStyle(SKTrainRolSunum.geriSayimRengi(kalan: bitis.timeIntervalSince(SKTrainZaman.simdi(an.date))))",
     ".foregroundStyle(Color.rdlAmber)"),
    ("M46 serbest yuva istemciden", "K", EKRAN, "serbest: gorunur?.sayac.serbest ?? onizleme?.serbest)", "serbest: 3 - tumBolgeler.count)"),
    ("M47 HAZIR_DEGIL sayısı istemcide", "K", EKRAN, 'onizleme?.kilitMum.map { SKSayi.sayi(Double($0), hane: 0, dil: dil) } ?? "—"', '"14"'),
    ("M47b bant alt kenarı eksen etiketi", "K", EKRAN, 'baslik: "", eksenEtiketi: false', 'baslik: ""'),
    ("M48 tuş kapısı Server kilidinden değil", "K", EKRAN,
     "let acik = SKP17Sunum.tusAcik(kilitAcik: onizleme?.kilitAcik ?? false, ret: ret, mesgul: mesgul, cevrimdisi: cevrimdisi)",
     "let acik = SKP17Sunum.tusAcik(kilitAcik: true, ret: ret, mesgul: mesgul, cevrimdisi: cevrimdisi)"),
    ("M49 2. bölge kararVer ucundan", "K", EKRAN, "        cizimHatasi = await baglam.turAc(govde)\n",
     "        cizimHatasi = surenTur == nil ? await baglam.turAc(govde) : await baglam.kararVer(surenTur!.id, govde)\n"),
    ("M50 ekranda ATR hesabı (T1)", "K", EKRAN, "    private var seferAcik: Bool { baglam.sefer.durum == .acik }\n",
     "    private var yerelAtr: Double? { wilderAtr(baglam.sefer.turlar.count) }\n    private var seferAcik: Bool { baglam.sefer.durum == .acik }\n"),
    ("M51 oynatıcı P17 kilidi sessiz", "K", OYN, "bolgeKilidi: ders.kart.kalip == .bolge || ders.kart.kalip == .kabulRet || ders.kart.kalip == .akis)", "bolgeKilidi: ders.kart.kalip == .bolge || ders.kart.kalip == .akis)"),
    ("M52 ZIYARET_YOK genel 400", "K", SERVIS, "                return .kabulRetReddi(neden: .ZIYARET_YOK, esik: nil)\n", "                return .gecersizKarar\n"),
    ("M53 dersle P04 sözünü bırakır", "K", SERVIS,
     "if ders.kart.kalip == .kabulRet, case .bolgeReddi(let n, _) = self, let k = SKTrainKabulRetReddi(rawValue: n.rawValue) {",
     "if ders.kart.kalip == .kabulRet, case .bolgeReddi(let n, _) = self, let k = SKTrainKabulRetReddi(rawValue: n.rawValue), false {"),
    ("M54 P17 reddi sessiz soluk", "K", SERVIS, "case .gecersizKarar, .bolgeReddi, .kabulRetReddi, .rejimReddi, .ikiliReddi: return true",
     "case .gecersizKarar, .bolgeReddi, .rejimReddi, .ikiliReddi: return true"),
    ("M55 ders kartı bölge satırı kalıba bağlı", "K", KART, "        if let b = kart.bolge {\n            return AppLocale.plural(\"sk.train.kart.bolge\"",
     "        if let b = kart.bolge, kart.kalip == .bolge {\n            return AppLocale.plural(\"sk.train.kart.bolge\""),
    ("M56 ders kartına P17 anahtarı", "K", KART, "        if let b = kart.bolge {\n",
     '        if kart.kalip == .kabulRet { return AppLocale.t("sk.train.kart.kabulRet", value: "1H · 3") }\n        if let b = kart.bolge {\n'),
    ("M57 şerit turun 1m'i", "K", GRAFIK, "        case .kabulRet:\n            return aralik(sabitler)", "        case .kabulRet:\n            return nil"),
    ("M58 vitrin gömüsü bayatladı", "R", VITRIN_GOMU, '"dersId": "P17"', '"dersId": "P16"'),
    ("M59 vitrin Release'e sızar", "R", VITRIN, "#if DEBUG\nimport SwiftUI", "import SwiftUI\n#if DEBUG"),
    # ── S · sözlük
    ("M60 EN anahtarı düştü", "S", EN, '"sk.train.p17.yuva" = "%1$@ OF %2$@ SLOTS FREE";\n', ""),
    ("M61 EN varsayılanı katalogdan ayrı", "S", PARCA, '("sk.train.p17.durum.broken", "THROUGH")', '("sk.train.p17.durum.broken", "BROKEN THROUGH")'),
    # ── V1 · vakum
    ("M62 fikstürden okunmuş vakası düştü", "D1", FIKSTUR, fikstur_degistir(okunmus_kaybolur), None),
    ("M63 fikstür doğru alanı ters", "D2", FIKSTUR, fikstur_degistir(dogru_ters), None),
    ("M64 probe iddiaları yarıya indi", "V1", PROBE, '        if hata == 0 { print("PROBE ✅ \\(iddia) iddia") } else { exit(1) }',
     '        if hata == 0 { print("PROBE ✅ \\(iddia / 2) iddia") } else { exit(1) }'),
]


def git_durumu() -> str:
    return subprocess.run(["git", "status", "--porcelain"], cwd=KOK, capture_output=True, text=True).stdout


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], cwd=KOK, capture_output=True, text=True, env=dict(os.environ), timeout=900)
    return r.returncode, r.stdout + r.stderr


def main() -> int:
    git_once = git_durumu()
    asil = {m[2]: m[2].read_bytes() for m in MUTASYONLAR}
    satirlar, gecen = [], 0
    try:
        for ad, yasa, dosya, eski, yeni in MUTASYONLAR:
            metin = asil[dosya].decode("utf-8")
            if callable(eski):
                degisik = eski(metin)
            else:
                if metin.count(eski) < 1:
                    satirlar.append(f"⚪ {ad}: çapa yok — mutasyon uygulanamadı")
                    continue
                degisik = metin.replace(eski, yeni, 1)
            if degisik == metin:
                satirlar.append(f"⚪ {ad}: değişiklik yok")
                continue
            dosya.write_text(degisik, encoding="utf-8")
            try:
                kod, cikti = kos()
            finally:
                dosya.write_bytes(asil[dosya])
            bulgu = [l.strip() for l in cikti.splitlines() if l.startswith("  ")]
            tuttu = kod == 1 and any(l.split(" ", 1)[0] == yasa for l in bulgu)
            gecen += tuttu
            ilk = next((l for l in bulgu if l.split(" ", 1)[0] == yasa), bulgu[0] if bulgu else (cikti.strip().splitlines() or ["?"])[-1])
            satirlar.append(f"{'✅' if tuttu else '❌'} {ad} → çıkış {kod} · {ilk[:150]}")
    finally:
        for d, b in asil.items():
            d.write_bytes(b)
    for s in satirlar:
        print(s)
    son_kod, _ = kos()
    temiz = git_durumu() == git_once
    print(f"\nmutasyon {gecen}/{len(MUTASYONLAR)} · nöbet sonra çıkış {son_kod} · ağaç {'aynı' if temiz else 'DEĞİŞTİ'}")
    return 0 if gecen == len(MUTASYONLAR) and son_kod == 0 and temiz else 1


if __name__ == "__main__":
    raise SystemExit(main())

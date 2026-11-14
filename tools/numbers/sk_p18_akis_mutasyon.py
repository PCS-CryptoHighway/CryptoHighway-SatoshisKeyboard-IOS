#!/usr/bin/env python3
"""
MUTASYON SINAVI — sk_p18_akis_guard.py (I-P18b · P18-PLAN §3, 2026-11-08)

Nöbetin yasalarını birer mutasyonla sınar. Server dosyaları bu oturumun değildir: salt okunur, mutasyona uğratılmaz.
Her mutasyon: kaynağı geçici değiştir → nöbeti koş → çıkış 1 + beklenen yasanın satırı → `finally` içinde BAYT BAYT
geri yaz. Sonunda nöbet yeşil, `git status --porcelain` başlangıçtakiyle aynı.

⚠ Bu dosya nöbet DEĞİLDİR: kaynağı YAZAR, süite paralel giremez; koşucunun keşif deseni bilerek tek parça yazılmaz.
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

BURASI = Path(__file__).resolve().parent
KOK = BURASI.parent.parent
NOBET = BURASI / "sk_p18_akis_guard.py"
TRAIN = KOK / "CryptoHighway" / "SK" / "Train"
PARCA = TRAIN / "SKP18Parcalari.swift"
EKRAN = TRAIN / "Kalip" / "SKKalipAkis.swift"
OYN = TRAIN / "SKDersOynatici.swift"
SERVIS = TRAIN / "SKTrainServisi.swift"
KARNE = TRAIN / "SKP18Karnesi.swift"
KALIP_KARNE = TRAIN / "SKKalipKarnesi.swift"
SKKARNE = TRAIN / "SKKarne.swift"
PROBE = BURASI / "sk_p18_akis_probe.swift"
SAYI = KOK / "CryptoHighway" / "SK" / "Cekirdek" / "SKSayi.swift"

# (ad, dosya, eski, yeni, beklenen yasa)
MUTANTLAR = [
    ("ritim-sinir-haric", PARCA, "simdiMs - kapanis <= kisaRitimPayiMs ?", "simdiMs - kapanis < kisaRitimPayiMs ?", "D2"),
    ("ritim-adim-3sn", PARCA, "static let kisaRitim: Double = 2", "static let kisaRitim: Double = 3", "D2"),
    ("ritim-kayit-yok", PARCA, "durum == .PENCERE || durum == .KAYIT else", "durum == .PENCERE else", "D2"),
    ("ritim-asgari-0", PARCA, "min(uzunRitim, max(1, Double", "min(uzunRitim, max(0, Double", "D2"),
    ("ritim-kapanisa-uyanmaz", PARCA, "return min(uzunRitim, max(1, Double(kapanis - simdiMs) / 1000))", "return uzunRitim", "D2"),
    ("kapi-denenen-yok", PARCA, " && !denenen.contains(pencere)", "", "D2"),
    ("kapi-etkin-yok", PARCA, "!etkinVar && pencere > 0", "pencere > 0", "D2"),
    ("kapi-pencere-karti-yok", PARCA, " && !kartlarW.contains(pencere)", "", "D2"),
    ("kapi-cevrimdisi-acar", PARCA, "seferAcik && !okumaDustu &&", "seferAcik &&", "D2"),
    ("kapi-saatsiz-acar", PARCA, " && pencere > 0 &&", " &&", "D2"),
    ("eksen-son-dakika", PARCA, "return W...(W + winMs - 60_000)", "return W...(W + winMs)", "D2"),
    ("ekran-denenen-yazilmaz", EKRAN, "        denenen.insert(w)\n", "", "K"),
    ("ekran-sec-kararVer", EKRAN, "        kararHatasi = await baglam.turAc(govde)\n", "        kararHatasi = await baglam.kararVer(\"\", govde)\n", "K"),
    ("ekran-409-tus-kalir", EKRAN, "if kararHatasi == .pencereKapali { kapananW = k.W }", "if kararHatasi == .pencereKapali { }", "K"),
    ("ekran-haptik-acik", EKRAN, "acik: !mesgul, basisHaptigi: false", "acik: !mesgul, basisHaptigi: true", "K"),
    ("ekran-geri-sayim-yerel", EKRAN, "case .CAGRI: return k.sonKararMs.map", "case .CAGRI: return Optional(k.W + 60_000).map", "K"),
    ("ekran-iskelet", EKRAN, "        VStack(alignment: .leading, spacing: normalizeHeight(12)) {\n            baslikSatiri\n",
     "        SKKalipIskeleti()\n        VStack(alignment: .leading, spacing: normalizeHeight(12)) {\n            baslikSatiri\n", "K"),
    ("okuma-adi-yerel", PARCA, "guard let a = o?.anahtar else", "guard let a = o.map({ \"sk.train.p18.okuma.\" + $0.rawValue }) else", "K"),
    ("oyn-kart-basis-sesi", OYN, "        if !akisKarti { SKTrainRolSunum.cal(SKTrainRolSunum.basisSesi) }\n",
     "        SKTrainRolSunum.cal(SKTrainRolSunum.basisSesi)\n", "K"),
    ("oyn-kilit-sesi-yok", OYN, "ders.kart.kalip == .kabulRet || ders.kart.kalip == .akis) }", "ders.kart.kalip == .kabulRet) }", "K"),
    ("oyn-ritim-yok", OYN, "let r = SKP18Kapi.ritim(durum:", "let r = SKP18Kapi.ritimYok(durum:", "K"),
    ("servis-kart-acik-yok", SERVIS, '        case (409, "KART_ACIK"): return .kartAcik\n', "", "K"),
    ("servis-kullanildi-anahtar", SERVIS, 'case .pencereKullanildi: return ("sk.train.hata.PENCERE_KULLANILDI"', 'case .pencereKullanildi: return ("sk.train.p18.red.pencereKullanildi"', "K"),
    ("karne-cizilmez", KALIP_KARNE, '        case "P18": SKP18Karnesi(karne: karne, seferAcik: seferAcik, seferId: seferId)\n', "", "K"),
    ("karne-rozet-yok", KARNE, 'if k?.tur.rozet == "SURESI_DOLDU" {', "if false {", "K"),
    ("karne-sure-satiri-yok", KARNE, "if let s = t.sureSatiri?.metin([:]) {", "if let s = Optional<String>.none {", "K"),
    ("karne-para-satiri", SKKARNE, " || ders?.kart.kalip == .akis ||", " ||", "K"),
    ("karne-ders-cumlesi-once", SKKARNE, 'let tur = k["tur"]?.nesneDegeri?["cumle"]?.dizi', 'let tur = k["ders"]?.nesneDegeri?["cumle"]?.dizi', "K"),
    ("defter-offline-veri-yok", PARCA, "case .VOID: return (k.voidNeden == .nodata ?", "case .VOID: return (true ?", "K"),
    ("x63-void-offline-p16", PARCA, 'case .offline?: return AppLocale.t("sk.train.p18.void.offline"', 'case .offline?: return AppLocale.t("sk.train.p16.void.offline"', "K"),
    ("x63-karne-suzgec-doner", SKKARNE, "return ana.compactMap(SKCumleSatiri.init)", "return ana.compactMap(SKCumleSatiri.init).filter { $0.degerler.isEmpty }", "K"),
    ("idem-anahtar-her-seferinde-yeni", OYN, "let anahtar = bekleyenAnahtarlar[kapsam] ?? SKTrainServisi.yeniAnahtar()", "let anahtar = SKTrainServisi.yeniAnahtar()", "K"),
    ("idem-ag-dususunde-silinir", OYN, "if h != .ulasilamadi { bekleyenAnahtarlar[kapsam] = nil }", "bekleyenAnahtarlar[kapsam] = nil", "K"),
    # N1 (DENETIM-INIS-IP18): kapsam eylem + kart
    ("n1-kapsam-eylemsiz", PARCA, 'case "kart": return "kart:\\(sonW ?? -1)"', 'case "kart": return "sec:\\(sonW ?? -1)"', "D2"),
    ("n1-kart-kapsami-kartsiz", PARCA, 'case "kart": return "kart:\\(sonW ?? -1)"', 'case "kart": return "kart"', "D2"),
    ("n1-secim-kapsami-kartsiz", PARCA, 'case "sec": return "sec:\\(etkinW ?? -1)"', 'case "sec": return "sec"', "D2"),
    ("n1-oynatici-tek-anahtar", OYN, "let kapsam = idemKapsami(ders, karar)", 'let kapsam = ""', "K"),
    ("n1-oynatici-kapsam-son-kartsiz", OYN, "sonW: g?.kartlar.map(\\.W).max())", "sonW: nil)", "K"),
    # N2 (DENETIM-INIS-IP18): kare 1 + kare 4
    ("n2-kart-satiri-yok", TRAIN / "SKDersKarti.swift", "        if let a = kart.akis {\n", "        if let a = kart.akis, false {\n", "K"),
    ("n2-kart-aralik-serbest", TRAIN / "SKDersKarti.swift", '            guard a.aralik == "15m" else { return nil }\n', "", "K"),
    ("n2-tablo-cizilmez", EKRAN, "            SKP18PiyasaTablosu(seferId: baglam.sefer.id, winMs: winMs)\n", "", "K"),
    ("n2-tablo-kesik-sayilmaz", TRAIN / "SKP18PiyasaTablosu.swift", "            case .kesik: k += 1", "            case .kesik: k += 0", "K"),
    # X132: PAY sunucudan
    ("x132-pay-yerel-oran", TRAIN / "SKP18PiyasaTablosu.swift", "SKP18PiyasaSayimi.payMetni(onizleme?.piyasaPayi?.oran(o), dil: dil)", "SKP18PiyasaSayimi.payMetni(n.map { Double($0) / Double(max(1, sayim?.tam ?? 1)) }, dil: dil)", "K"),
    ("x132-pay-aralik-yok", TRAIN / "SKP18PiyasaTablosu.swift", "guard let v, v.isFinite, v >= 0, v <= 1 else", "guard let v, v.isFinite else", "K"),
    ("idem-baslik-yok", SERVIS, 'basliklar: ["Idempotency-Key": anahtar])\n    }\n\n    /// `POST /tur/:id/karar`', 'basliklar: [:])\n    }\n\n    /// `POST /tur/:id/karar`', "K"),
    ("vitrin-release-sizar", TRAIN / "SKP18Vitrini.swift", "#if DEBUG\n", "", "K"),
    ("vitrin-kanca-release", KOK / "CryptoHighway" / "Coordinators" / "AppCoordinator.swift", "        // I-P18b — `-sk_p18_vitrin`", "        #endif\n        // I-P18b — `-sk_p18_vitrin`", "K"),
    ("sozluk-anahtar-yok", EKRAN, '"sk.train.p18.cagriSoru"', '"sk.train.p18.cagriSorusu"', "S"),
    ("probe-durum-kayar", PROBE, "    case PENCERE, KAYIT, CAGRI, KILITLI, SECILMEDI, VOID\n", "    case PENCERE, KAYIT, CAGRI, KILITLI, SECILMEDI, VOID, KAPALI\n", "R"),
    # 566 (P18 açılışta yanlış OFFLINE): istem sınıfı · kapı görevin anahtarından · istek görevden ayrı · geri çekilme
    ("566-iptal-istemde-degil", SERVIS, "        e is CancellationError || (e as? URLError)?.code == .cancelled\n", "        (e as? URLError)?.code == .cancelled\n", "D2"),
    ("566-urlerror-iptal-yok", SERVIS, "        e is CancellationError || (e as? URLError)?.code == .cancelled\n", "        e is CancellationError\n", "D2"),
    ("566-ag-hatasi-istemde", SERVIS, "        e is CancellationError || (e as? URLError)?.code == .cancelled\n", "        e is CancellationError || e is URLError\n", "D2"),
    ("566-istek-istemsiz", SERVIS, "            if SKTrainIstem.cikmadi(error) { throw SKTrainHatasi.istemde }\n", "", "K"),
    ("566-istek-ag-sarmali", SERVIS, "            if case .network(let u)? = error as? APIError, SKTrainIstem.cikmadi(u) { throw SKTrainHatasi.istemde }\n", "", "K"),
    ("566-oturumsuz-offline", SERVIS, "            if SKTrainIstem.oturumYok(error) { throw SKTrainHatasi.hesapGerekli }\n", "", "K"),
    ("566-oturumsuz-alan", SERVIS, 'n.domain == "FirebaseAuthService" && n.code == 401', 'n.domain == "FirebaseAuth" && n.code == 401', "D2"),
    ("566-istemde-offline-satiri", SERVIS, 'case .istemde:       return ("errors.api.requestStopped",', 'case .istemde:       return ("sk.m3.durum.offline",', "K"),
    ("566-istemde-satiri-katalogda-yok", KOK / "CryptoHighway" / "Localization" / "tr.lproj" / "Localizable.strings", '"errors.api.requestStopped" =', '"errors.api.requestStoppd" =', "S"),
    ("566-ilkdeger-iptal-cozulemez", SERVIS, "        try Task.checkCancellation()\n", "", "K"),
    ("566-istemde-yinelenmez", SERVIS, "self == .ulasilamadi || self == .istemde || self == .sinirli", "self == .ulasilamadi || self == .sinirli", "K"),
    ("566-kapi-canli-pencere", EKRAN, "kartlarW: a.kartlarW, pencere: a.pencere, denenen: denenen)", "kartlarW: a.kartlarW, pencere: pencere, denenen: denenen)", "K"),
    ("566-gorev-anahtarsiz", EKRAN, "            await kendiligindenKart(acmaAnahtari)\n", "            await kendiligindenKart(self.acmaAnahtari)\n", "K"),
    ("566-istek-goreve-bagli", EKRAN, "let h = await Task { await baglam.turAc(govde) }.value", "let h = await baglam.turAc(govde)", "K"),
    ("566-yeniden-denemez", EKRAN, "        denenen.remove(w)\n", "", "K"),
    ("566-yeniden-tik-yok", EKRAN, "        yenidenDeneme += 1\n", "", "K"),
    ("566-anahtar-tiksiz", EKRAN, "sembol: acmaSembolu, yeniden: yenidenDeneme)", "sembol: acmaSembolu, yeniden: 0)", "K"),
    ("566-geri-cekilme-yok", EKRAN, "        try? await Task.sleep(for: .seconds(bekle))\n", "", "K"),
    ("566-geri-cekilme-sabit", PARCA, "        return Double(1 << deneme)\n", "        return 2\n", "D2"),
    ("566-tavan-yok", PARCA, "guard yinelenir, deneme >= 1, deneme < kartDenemeTavani else", "guard yinelenir, deneme >= 1 else", "D2"),
    ("566-kalici-yinelenir", PARCA, "guard yinelenir, deneme >= 1,", "guard deneme >= 1,", "D2"),
    ("566-tazele-iptal-offline", OYN, "            if h == .istemde { return false }\n", "", "K"),
    ("566-saat-utc", PARCA, "saatDilimi: TimeZone = .current", 'saatDilimi: TimeZone = TimeZone(identifier: "UTC")!', "K"),
    ("566-saat-dilimi-kullanilmaz", PARCA, "        f.timeZone = saatDilimi\n", "        f.timeZone = .gmt\n", "K"),
    # X195 · X196 (2026-11-13): PENCERE kartında şerit + «This window»; BOUGHT / SOLD aynı sabit hane.
    ("x195-pencere-seri-bos", PARCA, "guard k.seri.isEmpty, k.durum == .PENCERE else { return k.seri }", "return k.seri", "D2"),
    ("x195-onceki-pencere-sizar", PARCA, "n.dakikaMs >= k.W && (winMs", "n.dakikaMs >= 0 && (winMs", "D2"),
    ("x195-pencere-sonu-dahil", PARCA, "n.dakikaMs < k.W + $0", "n.dakikaMs <= k.W + $0", "D2"),
    ("x195-olusan-duser", PARCA, "let nobet = serit + (olusan.map { [$0] } ?? [])", "let nobet = serit", "D2"),
    ("x195-her-durum-nobetten", PARCA, "guard k.seri.isEmpty, k.durum == .PENCERE else", "guard k.seri.isEmpty else", "D2"),
    ("x195-bu-pencere-yalniz-kartsiz", PARCA, "etkinDurum == nil || etkinDurum == .PENCERE", "etkinDurum == nil", "D2"),
    ("x195-ekran-eski-serit", EKRAN, "        let s = izlemeSatiri(sembol)\n        return SKP18Kapi.seritNoktalari(", "        if let k = etkin { return k.seri }\n        let s = izlemeSatiri(sembol)\n        return SKP18Kapi.seritNoktalari(", "K"),
    ("x195-ekran-eski-bu-pencere", EKRAN, "if SKP18Kapi.buPencereGorunur(etkinDurum: etkin?.durum), seferAcik", "if etkin == nil, seferAcik", "K"),
    # X200 (KARAR 155): çip her an seçer; grafik kartta; seçim kalıcı; SIRADAKİ hâli.
    ("x200-eski-kosul", EKRAN, "secili = SKP18Kapi.cipDokunusu(dokunulan: s)", "if etkin == nil { secili = SKP18Kapi.cipDokunusu(dokunulan: s) }", "K"),
    ("x200-geri-cekilir", EKRAN, "secili = SKP18Kapi.cipDokunusu(dokunulan: s)", "secili = SKP18Kapi.cipDokunusu(dokunulan: s); if let k = etkin { secili = k.sym }", "K"),
    ("x200-grafik-secimde", PARCA, "static func grafikSembolu(etkinSym: String?, secili: String?, ilk: String?) -> String? { etkinSym ?? secili ?? ilk }", "static func grafikSembolu(etkinSym: String?, secili: String?, ilk: String?) -> String? { secili ?? etkinSym ?? ilk }", "D2"),
    ("x200-acma-kartta", PARCA, "static func acmaSembolu(secili: String?, ilk: String?) -> String? { secili ?? ilk }", "static func acmaSembolu(secili: String?, ilk: String?) -> String? { ilk ?? secili }", "D2"),
    ("x200-dokunus-yazmaz", PARCA, "static func cipDokunusu(dokunulan: String) -> String { dokunulan }", "static func cipDokunusu(dokunulan: String) -> String { \"BTCUSDT\" }", "D2"),
    ("x200-siradaki-yok", PARCA, "return secili.map { $0 == sembol && $0 != e } == true ? .siradaki : .bos", "return .bos", "D2"),
    ("x200-her-cip-siradaki", PARCA, "return secili.map { $0 == sembol && $0 != e } == true ? .siradaki : .bos", "return secili.map { $0 != e } == true ? .siradaki : .bos", "D2"),
    ("x200-dokunulmaz", EKRAN, "                    secili = SKP18Kapi.cipDokunusu(dokunulan: s)\n                }\n", "                    secili = SKP18Kapi.cipDokunusu(dokunulan: s)\n                }\n                .allowsHitTesting(etkin == nil)\n", "K"),
    ("x200-kart-sembolu-bos", PARCA, "        if sembol == e { return .secili }\n", "", "D2"),
    ("x200-rozet-anahtar", EKRAN, 'AppLocale.t("sk.train.p18.siradaki", value: "NEXT")', 'AppLocale.t("sk.train.p18.sonraki", value: "NEXT")', "K"),
    # X224 (KARAR 158): kısa adet + çift · pencere geçerliliği · FİYAT · BİRİM · çip 2. satırı · üç hücre · «This window» üç satır.
    ("x224-kisa-yarim-yukari", SAYI, "let v = ((n.magnitude / d.bolen) * olcek + 1e-9).rounded(.down) / olcek", "let v = ((n.magnitude / d.bolen) * olcek).rounded() / olcek", "D2"),
    ("x224-kisa-K-hane-2", SAYI, "        case 1e3...: return (1e3, 1, 1)\n", "        case 1e3...: return (1e3, 2, 1)\n", "D2"),
    ("x224-kisa-100-sinir", SAYI, "        case 100...: return (1, 0, 0)\n", "", "D2"),
    ("x224-cift-kucukten", SAYI, "let d = kisaAdetDilimi(max(a.magnitude, b.magnitude))", "let d = kisaAdetDilimi(min(a.magnitude, b.magnitude))", "D2"),
    ("x224-cift-ayri", PARCA, "        let c = SKSayi.kisaAdetCifti(a, s, dil: dil)\n        return c.0 + \" / \" + c.1", "        return SKSayi.kisaAdet(a, dil: dil) + \" / \" + SKSayi.kisaAdet(s, dil: dil)", "D2"),
    ("x224-olcu-eski-hane", PARCA, "alinanSatilan: SKP18Kapi.alinanSatilan(o.alinan, o.satilan, dil: dil),", "alinanSatilan: SKSayi.sayi(o.alinan, hane: 2, dil: dil) + \" / \" + SKSayi.sayi(o.satilan, hane: 2, dil: dil),", "K"),
    ("x224-eski-pencere", PARCA, "static func pencereGecerli(_ W: Int?, simdiW: Int) -> Bool { W != nil && simdiW > 0 && W == simdiW }", "static func pencereGecerli(_ W: Int?, simdiW: Int) -> Bool { W != nil }", "D2"),
    ("x224-fiyat-birim-aralik", PARCA, "        return (pX > 0 ? \"+\" : \"\") + SKSayi.sayi(pX, hane: 2, dil: dil)", "        return (pX > 0 ? \"+\" : \"\") + SKSayi.sayi(pX, hane: 0...2, dil: dil)", "D2"),
    ("x224-cagri-yok", PARCA, "        if let c = cagriSym, c == sembol { return .cagri }\n", "", "D2"),
    ("x224-ucl-yok", EKRAN, "                SKP18Uclusu(atr: izlemeSatiri(s)?.atr, fiyat: canliFiyatlar[SKTerminalBeslemeSaati.temizle(s)],\n                            hacim: gecerliPencere(s)?.hacim)\n", "", "K"),
    ("x224-hacim-ham", PARCA, "hacim.map { SKSayi.kisaAdet($0, dil: dil) }", "hacim.map { SKSayi.sayi($0, hane: 0...2, dil: dil) }", "K"),
    ("x224-cip-alti-yok", EKRAN, ",\n                            altSatir: cipAltSozu(s)) {", ") {", "K"),
    ("x224-cagri-ham-anahtar", EKRAN, 'case .cagri: return AppLocale.t("sk.train.p18.cagri.kisa", value: "CALL")', 'case .cagri: return "CALL"', "K"),
    ("x224-pencere-uydurulur", EKRAN, 'deger: p.map { SKP18Kapi.farkPayi($0.dX, dil: dil) } ?? "—")', 'deger: SKP18Kapi.farkPayi(p?.dX ?? 0, dil: dil))', "K"),
    ("x224-satir-sirasi", EKRAN, '            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p18.olcu.fiyat", value: "PRICE · UNITS"),\n                             deger: SKP18Kapi.fiyatBirimi(p?.pX, dil: dil)) { EmptyView() }\n', "", "K"),
    ("x224-fiyat-canli-degil", EKRAN, "            canliFiyatGuncelle(fiyatlar)\n", "", "K"),
    # X211: DELTA · SHARE sabit hane (pilot `pcS(dX*100,0)`).
    ("x211-hane-1", PARCA, "static let farkHanesi = 0\n", "static let farkHanesi = 1\n", "D2"),
    ("x211-kapi-aralik", PARCA, "SKSayi.yuzde(dX * 100, dil: dil, hane: farkHanesi)", "SKSayi.yuzde(dX * 100, dil: dil, hane: 0...1)", "D2"),
    ("x211-kapi-isaretsiz", PARCA, "SKSayi.yuzde(dX * 100, dil: dil, hane: farkHanesi)", "SKSayi.yuzdeIsaretsiz(dX * 100, dil: dil, hane: farkHanesi)", "D2"),
    ("x211-ekran-eski", PARCA, "fark: SKP18Kapi.farkPayi(o.dX, dil: dil),", "fark: SKSayi.yuzde(o.dX * 100, dil: dil, hane: 0...1),", "K"),
    ("x211-ekran-yerel-sabit", PARCA, "fark: SKP18Kapi.farkPayi(o.dX, dil: dil),", "fark: SKSayi.yuzde(o.dX * 100, dil: dil, hane: 1),", "K"),
    # X210: SIRADAKİ seçimi sefer sürdükçe kalıcı; sefer kapanınca silinir.
    ("x210-kapali-seferde-doner", PARCA, "guard seferAcik, let k = kayit.flatMap(ayir), k.sefer == seferId,", "guard let k = kayit.flatMap(ayir), k.sefer == seferId,", "D2"),
    ("x210-baska-sefer-doner", PARCA, "guard seferAcik, let k = kayit.flatMap(ayir), k.sefer == seferId,", "guard seferAcik, let k = kayit.flatMap(ayir),", "D2"),
    ("x210-sembol-denetimsiz", PARCA, ", semboller.contains(k.sembol) else { return nil }", " else { return nil }", "D2"),
    ("x210-acikken-silinir", PARCA, "return !seferAcik && k.sefer == seferId", "return k.sefer == seferId", "D2"),
    ("x210-baska-seferi-siler", PARCA, "return !seferAcik && k.sefer == seferId", "return !seferAcik", "D2"),
    ("x210-ilk-ayrac", PARCA, "guard let i = kayit.lastIndex(of: \"|\") else { return nil }", "guard let i = kayit.firstIndex(of: \"|\") else { return nil }", "D2"),
    ("x210-init-okumaz", EKRAN, "        _secili = State(initialValue: kayitliSecim(seferId: baglam.sefer.id))\n", "", "K"),
    ("x210-yazmaz", EKRAN, "            SKP18SecimKaydi.yaz(seferId: baglam.sefer.id, sembol: yeni)\n", "", "K"),
    ("x210-ekran-silmez", EKRAN, "            SKP18SecimKaydi.temizle(seferId: baglam.sefer.id, seferAcik: seferAcik)\n", "", "K"),
    ("x210-karne-silmez", KARNE, "            if let seferId { SKP18SecimKaydi.temizle(seferId: seferId, seferAcik: seferAcik) }\n", "", "K"),
    ("x210-karne-kimliksiz", KALIP_KARNE, 'SKP18Karnesi(karne: karne, seferAcik: seferAcik, seferId: seferId)', 'SKP18Karnesi(karne: karne, seferAcik: seferAcik)', "K"),
    ("x210-erisim-kapisiz", PARCA, "        if SKP18Kapi.secimKaydiSilinir(d.string(forKey: SKP18Kapi.secimAnahtari), seferId: seferId, seferAcik: seferAcik) {\n",
     "        if d.string(forKey: SKP18Kapi.secimAnahtari) != nil {\n", "K"),
    ("x210-sefer-degisince-sifir", EKRAN, "            secili = kayitliSecim(seferId: yeni)\n", "            secili = nil\n", "K"),
    ("x210-ekran-dogrudan-depo", EKRAN, "        SKP18SecimKaydi.oku(seferId: seferId, seferAcik: seferAcik, semboller: semboller)",
     "        UserDefaults.standard.string(forKey: SKP18Kapi.secimAnahtari).flatMap { SKP18Kapi.kayitliSecim($0, seferId: seferId, seferAcik: true, semboller: semboller) }", "K"),
    ("x195-probe-alan-kaydi", PROBE, "    let dakikaMs: Int\n    let birikimli: Double?\n}", "    let dakikaMs: Int\n    let birikimli: Double?\n    var x = 0\n}", "R"),
]


def kos() -> subprocess.CompletedProcess:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, timeout=900)


def git_durum() -> str:
    return subprocess.run(["git", "status", "--porcelain"], cwd=KOK, capture_output=True, text=True).stdout


def main() -> int:
    bas = git_durum()
    r = kos()
    if r.returncode != 0:
        print("🔴 bozulmamış ağaçta nöbet yeşil değil:\n" + r.stdout[-800:])
        return 1
    hata = 0
    for ad, dosya, eski, yeni, yasa in MUTANTLAR:
        ham = dosya.read_bytes()
        metin = ham.decode("utf-8")
        if metin.count(eski) != 1:
            print(f"🔴 {ad}: çapa {metin.count(eski)} kez (1 olmalı) — {dosya.name}")
            hata += 1
            continue
        try:
            dosya.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            r = kos()
        finally:
            dosya.write_bytes(ham)
        satir = f"  {yasa} " if yasa else ""
        if r.returncode == 1 and (not yasa or satir in r.stdout):
            print(f"✅ {ad} → çıkış 1" + (f" · {yasa}" if yasa else ""))
        else:
            print(f"🔴 {ad} SAĞ KALDI (çıkış {r.returncode}, beklenen yasa {yasa})\n{r.stdout[-600:]}")
            hata += 1
    r = kos()
    if r.returncode != 0:
        print("🔴 geri yazımdan sonra nöbet yeşil değil")
        hata += 1
    if git_durum() != bas:
        print("🔴 git status başlangıçtakiyle aynı değil")
        hata += 1
    n = len(MUTANTLAR)
    print(f"{'✅' if hata == 0 else '🔴'} MUTASYON {n - hata if hata <= n else 0}/{n}")
    return 0 if hata == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())

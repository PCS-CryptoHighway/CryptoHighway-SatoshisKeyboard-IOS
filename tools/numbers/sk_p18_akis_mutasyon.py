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
    ("ekran-denenen-yazilmaz", EKRAN, "        denenen.insert(pencere)\n", "", "K"),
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
    ("olusan-sessiz-duser", PARCA, 'guard let v = n?.birikimli else { return "—" }', 'guard let v = n?.birikimli else { return "" }', "K"),
    ("olusan-satiri-yok", EKRAN, "deger: SKP18Sunum.olusanSozu(n.olusan, dil: AppLocale.paraDili))", "deger: \"\")", "K"),
    ("karne-cizilmez", KALIP_KARNE, '        case "P18": SKP18Karnesi(karne: karne, seferAcik: seferAcik)\n', "", "K"),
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
    ("idem-baslik-yok", SERVIS, 'basliklar: ["Idempotency-Key": anahtar])\n    }\n\n    /// `POST /tur/:id/karar`', 'basliklar: [:])\n    }\n\n    /// `POST /tur/:id/karar`', "K"),
    ("vitrin-release-sizar", TRAIN / "SKP18Vitrini.swift", "#if DEBUG\n", "", "K"),
    ("vitrin-kanca-release", KOK / "CryptoHighway" / "Coordinators" / "AppCoordinator.swift", "        // I-P18b — `-sk_p18_vitrin`", "        #endif\n        // I-P18b — `-sk_p18_vitrin`", "K"),
    ("sozluk-anahtar-yok", EKRAN, '"sk.train.p18.cagriSoru"', '"sk.train.p18.cagriSorusu"', "S"),
    ("probe-durum-kayar", PROBE, "    case PENCERE, KAYIT, CAGRI, KILITLI, SECILMEDI, VOID\n", "    case PENCERE, KAYIT, CAGRI, KILITLI, SECILMEDI, VOID, KAPALI\n", "R"),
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

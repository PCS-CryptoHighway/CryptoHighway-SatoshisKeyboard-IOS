#!/usr/bin/env python3
"""
MUTASYON SINAVI — sk_p16_itki_guard.py (I-P16a · P16-PLAN §3, 2026-11-07)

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
NOBET = BURASI / "sk_p16_itki_guard.py"
TRAIN = KOK / "CryptoHighway" / "SK" / "Train"
PARCA = TRAIN / "SKP16Parcalari.swift"
EKRAN = TRAIN / "Kalip" / "SKKalipItki.swift"
OYN = TRAIN / "SKDersOynatici.swift"
KARNE = TRAIN / "SKP16Karnesi.swift"
KALIP_KARNE = TRAIN / "SKKalipKarnesi.swift"
SKKARNE = TRAIN / "SKKarne.swift"
DEFTER = TRAIN / "SKDefterSunum.swift"
PROBE = BURASI / "sk_p16_itki_probe.swift"
FIKSTUR = BURASI / "sk_p16_t9_fikstur.json"
EN = KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings"


def fikstur_degistir(f):
    def uygula(metin: str) -> str:
        d = json.loads(metin)
        f(d)
        return json.dumps(d, ensure_ascii=False, indent=1)
    return uygula


def secimsiz_kaybolur(d):
    d["gorunurDurum"] = [v for v in d["gorunurDurum"] if v["ad"] != "secimsiz"]


def kayit_yanlis(d):
    for v in d["gorunurDurum"]:
        if v["ad"] == "secildi":
            v["yanit"]["kayitBekleniyor"] = False


MUTASYONLAR = [
    # ── D2 · saf katman davranışı
    ("M1 kat tek hane", "D2", PARCA, "SKSayi.carpan(x, dil: dil, hane: 2...2)", "SKSayi.carpan(x, dil: dil, hane: 1...1)"),
    ("M2 gövde iki hane", "D2", PARCA, "return SKSayi.yuzdeIsaretsiz(p, dil: dil, hane: 0)", "return SKSayi.yuzdeIsaretsiz(p, dil: dil, hane: 2)"),
    ("M3 ok ters", "D2", PARCA, 'yon > 0 ? "↑" : (yon < 0 ? "↓" : "")', 'yon > 0 ? "↓" : (yon < 0 ? "↑" : "")'),
    ("M4 kip çağrı okuma düşüşünü eziyor", "D2", PARCA,
     "        if okumaDustu { return .cevrimdisi }\n        if cagriVar { return .cagri }\n",
     "        if cagriVar { return .cagri }\n        if okumaDustu { return .cevrimdisi }\n"),
    ("M5 izleme null ısınma sayılır", "D2", PARCA, "        if !izlemeVar { return .cevrimdisi }\n", "        if !izlemeVar { return .isinma }\n"),
    ("M6 sekme kayıt bayrağı yok sayılır", "D2", PARCA, "return p.kayitBekleniyor ? .kayit(sayac: s) : .mum(sayac: s)", "return .mum(sayac: s)"),
    ("M7 sekme mum M'de kıstırılmaz", "D2", PARCA, "let s = sayac(min(p.mumSayisi, m), m, dil: dil)", "let s = sayac(p.mumSayisi, m, dil: dil)"),
    ("M8 sekme ölçü rolü amber", "D2", PARCA, "        case .olcu: return .veri\n", "        case .olcu: return .amber\n"),
    ("M9 hacim eşitlikte ✓ (kesin > değil)", "D2", PARCA, "hacimTik: volK.map { o.hacimKati > $0 } ?? false",
     "hacimTik: volK.map { o.hacimKati >= $0 } ?? false"),
    ("M10 gövde eşiği yüzdeye çevrilmez", "D2", PARCA, "govdeTik: bodyMin.map { o.govdeYuzdesi >= $0 * 100 } ?? false",
     "govdeTik: bodyMin.map { o.govdeYuzdesi >= $0 } ?? false"),
    ("M11 sabitsiz uydurma ✓", "D2", PARCA, "aralikTik: rangeK.map { o.aralikBirim >= $0 } ?? false",
     "aralikTik: rangeK.map { o.aralikBirim >= $0 } ?? true"),
    ("M12 son itkiler eski üstte", "D2", PARCA, "sorted { $0.mumMs > $1.mumMs }.prefix(3)", "sorted { $0.mumMs < $1.mumMs }.prefix(3)"),
    ("M13 son itkiler kesilmez", "D2", PARCA, "sorted { $0.mumMs > $1.mumMs }.prefix(3)", "sorted { $0.mumMs > $1.mumMs }.prefix(4)"),
    ("M14 çağrısız itki metin", "D2", PARCA, "i.cagri && i.yol != nil ? .metin : .soluk", "i.yol != nil ? .metin : .soluk"),
    ("M15 sayaç aşağı yuvarlar", "D2", PARCA, "max(0, k.rounded(.up)) / c", "max(0, k.rounded(.down)) / c"),
    ("M16 sayaç 1'e sıkışmaz", "D2", PARCA, "return min(1, max(0, k.rounded(.up)) / c)", "return max(0, k.rounded(.up)) / c"),
    ("M17 VOID sebepsiz uydurma dipnot", "D2", PARCA, 'voidSebep == "offline" || voidSebep == "nodata" ? voidSebep : nil', "voidSebep"),
    ("M18 seçimsiz kart yol yazar", "D2", PARCA, '        if s == "YOK" { return .secimsiz }\n', ""),
    ("M19 KARARSIZ yol sayılır", "D2", PARCA, 'return y == "KARARSIZ" ? .kararsiz(secim: s) : .yol(secim: s, yol: y, isabet: isabet)',
     "return .yol(secim: s, yol: y, isabet: isabet)"),
    ("M20 alt kayıt bayrağı yok", "D2", PARCA, "return kayitBekleniyor ? .kayit(secim: s) : .puan(secim: s, mum: mumSayisi)",
     "return .puan(secim: s, mum: mumSayisi)"),
    ("M21 ISKA veri", "D2", PARCA, "return h ? .veri : .zarar", "return .veri"),
    ("M22 yol sırası Server'dan ayrı", "R", PARCA, 'static let yollar = ["DOGRUDAN", "GERI_TEST", "DINLENME", "BASARISIZ"]',
     'static let yollar = ["DOGRUDAN", "DINLENME", "GERI_TEST", "BASARISIZ"]'),
    ("M23 tuş işleyen yolu seçimden önce gösterir", "D2", PARCA, "        guard let s = secim else { return .secilebilir }\n",
     '        guard let s = secim else { return sonucYol == yol ? .dogru : .secilebilir }\n'),
    ("M24 saf blok SwiftUI'ye dokunur", "D1", PARCA, "    static let yollar = [", "    static let renkler = [Color.red]\n    static let yollar = ["),
    # ── K · kablo
    ("M25 ekran iskelete döner", "K", EKRAN, "        VStack(alignment: .leading, spacing: normalizeHeight(12)) {\n            baslikSatiri\n",
     "        SKKalipIskeleti()\n        VStack(alignment: .leading, spacing: normalizeHeight(12)) {\n            baslikSatiri\n"),
    ("M26 kip saf katmandan değil", "K", EKRAN, "        SKP16Sunum.kip(okumaDustu:", "        SKP16Sunum.Kip.bekleme; _ = (okumaDustu:"),
    ("M27 tuş haptiği açık", "K", EKRAN,
     '                          acik: acik, basisHaptigi: false) {\n                Task { await karar(t, .GERI_TEST) }',
     '                          acik: acik) {\n                Task { await karar(t, .GERI_TEST) }'),
    ("M28 tuş yanlış yolu yollar", "K", EKRAN, "                Task { await karar(t, .DINLENME) }", "                Task { await karar(t, .DOGRUDAN) }"),
    ("M29 seçimden sonra tuş açık", "K", EKRAN, "let acik = canli && !mesgul && secim == nil", "let acik = canli && !mesgul"),
    ("M30 üç tuş (biri düştü)", "K", EKRAN,
     '            SKAksiyonTusu(etiket: AppLocale.t("sk.train.p16.yol.BASARISIZ", value: "IT FAILS"),',
     '            SKAksiyonTusu(etiket: AppLocale.t("sk.train.p16.basarisiz", value: "IT FAILS"),'),
    ("M31 karar gövdesi elle", "K", EKRAN, "guard !mesgul, let govde = SKTrainItkiIstek.karar(yol) else { return }",
     'guard !mesgul else { return }\n        let govde: [String: SKHamJSON] = ["secim": .metin(yol.rawValue)]'),
    ("M32 409 tuşların yerinde değil", "K", EKRAN, "        if kararHatasi == .pencereKapali { kapananTur = t.id }\n", ""),
    ("M33 geri sayım yerel saatten", "K", EKRAN, "Double($0.sonKararMs) / 1000", "Date().timeIntervalSince1970 + 60"),
    ("M33b sayaç «şimdi» cihaz saatinden", "K", EKRAN, "let simdi = SKTrainZaman.simdi(an.date)", "let simdi = an.date"),
    ("M33c tuş kapısı cihaz saatinden", "K", EKRAN, "SKKalipCagri.pencereKapandi(bitis: bitis, simdi: SKTrainZaman.simdi(Date()))",
     "SKKalipCagri.pencereKapandi(bitis: bitis, simdi: Date())"),
    ("M34 ekranda eşik kıyası (T1)", "K", EKRAN, "    private var m: Int {\n",
     '    private var esik: Double? { baglam.ders.sabitler["RANGE_K"]?.deger.sayi }\n\n    private var m: Int {\n'),
    ("M35 oynatıcı tahmin kilidi sessiz", "K", OYN, "kabulSesi(oncekiDolum: once, tur, bolgeKilidi: ders?.kart.kalip == .itki)",
     "kabulSesi(oncekiDolum: once, tur, bolgeKilidi: false)"),
    ("M36 ✓ ham glif", "K", PARCA, '            Image(systemName: "checkmark")\n', '            Text(verbatim: "✓")\n'),
    ("M37 HESAP İSTİSNASI gerekçesi silindi", "K", PARCA, "**HESAP İSTİSNASI (pilot :713-715 «✓»):**", "**(pilot :713-715 «✓»):**"),
    ("M42 vitrin gömüsü bayatladı", "R", TRAIN / "SKP16VitrinFiksturu.swift", '"dersId": "P16"', '"dersId": "P17"'),
    # ── S · sözlük
    ("M38 EN anahtarı düştü", "S", EN, '"sk.train.p16.cagri.olcu" = "IMPULSE · 3 OF 3";\n', ""),
    # ── V1 · vakum
    ("M39 fikstürden seçimsiz vakası düştü", "D1", FIKSTUR, fikstur_degistir(secimsiz_kaybolur), None),
    ("M40 fikstür kayıt bayrağı yanlış", "D2", FIKSTUR, fikstur_degistir(kayit_yanlis), None),
    ("M41 probe iddiaları yarıya indi", "V1", PROBE, '        if hata == 0 { print("PROBE ✅ \\(iddia) iddia") } else { exit(1) }',
     '        if hata == 0 { print("PROBE ✅ \\(iddia / 2) iddia") } else { exit(1) }'),
    # ── S-P16-1n satırları (I-P16a-2 son dilim): c-kap · c-satir · kart.itki
    ("M43 kap: seçimsiz VOID önce VOID der", "D2", PARCA,
     "        guard secim != nil else { return .kapanis }\n        if voidMu {",
     "        if voidMu && secim != nil {"),
    ("M44 kap: okunan mum +1 yok", "D2", PARCA, "min(max(mumSayisi, 0) + 1, max(m, 1))", "min(max(mumSayisi, 0), max(m, 1))"),
    ("M45 kap: M sınırı yok", "D2", PARCA, "min(max(mumSayisi, 0) + 1, max(m, 1))", "max(mumSayisi, 0) + 1"),
    ("M46 kap: KARARSIZ karar mumu sayılır", "D2", PARCA, 'return y == "KARARSIZ" ? .kararsiz : .karar(j: j)', "return .karar(j: j)"),
    ("M47 kap: kayıt beklemesi okunuyor sayılır", "D2", PARCA, "        if kayitBekleniyor { return .kayit }\n", ""),
    ("M48 aşağı itki aralığı ters değil", "D2", PARCA, "yon > 0 ? (alt, ust) : (ust, alt)", "(alt, ust)"),
    ("M49 çağrı satırı sırasız", "K", PARCA, "let s = aralikSirasi(yon: yon, alt: alt, ust: ust)", "let s = (alt, ust)"),
    ("M50 çağrı satırı fiyatı uydurma", "K", EKRAN, "t.karar[alan]?.sayi ?? t.sonuc?[alan]?.sayi", "t.sonuc?[alan]?.sayi"),
    ("M51 kapanış satırı ölçü bloğundan çıktı", "K", EKRAN, "            Text(verbatim: kap)\n", "            Text(verbatim: \"\")\n"),
    ("M52 kapanış satırı karar mumunu çizmiyor", "K", PARCA, 'AppLocale.t("sk.train.p16.kararMumu", ', 'AppLocale.t("sk.train.p16.kararYok", '),
    ("M53 ekran kapanış satırını çağırmıyor", "K", EKRAN, "SKP16Sunum.kapSozu(kapDurum(t), m: m)", "\"—\""),
    ("M54 kart süresi itki çoğulu değil", "K", TRAIN / "SKDersKarti.swift", 'AppLocale.plural("sk.train.kart.itki", ', 'AppLocale.plural("sk.train.kart.tahmin", '),
    ("M55 kart itki çoğulu coin sayısında", "K", TRAIN / "SKDersKarti.swift", "mumEtiketi(i.aralik), i.sayi)", "mumEtiketi(i.aralik), i.sembol)"),
    # ── I-P16b · karne (kare 4–5) + defter olay satırı
    ("M56 SEÇİLMEDİ satırına isabet/ıska yazılır", "D2", KARNE, 'guard y != "YOK" else {', 'guard true else {'),
    ("M60 kare 5 sürerken sayı gösterir", "K", KARNE, "let bitti = kazandi != nil && puanlanan != nil", "let bitti = true && puanlanan != nil"),
    ("M61 EVET zarar rengiyle", "D2", KARNE, 'return b ? Hucre(metin: soz.t("sk.train.p10.karne.evet", "YES · beat the lazy pick"), rol: .kazanc)',
     'return b ? Hucre(metin: soz.t("sk.train.p10.karne.evet", "YES · beat the lazy pick"), rol: .zarar)'),
    ("M62 offline dipnotu sebepsiz", "D2", KARNE, '            if s.contains("offline") {', '            if true {'),
    ("M63 gri satır dipnotu düşer", "D2", KARNE, 'if (tamsayi(nesne(secim["YOK"])["n"]) ?? 0) > 0 {', 'if false {'),
    ("M64 biten seferde eski piyasa sayısı", "K", KARNE, "piyasa: seferAcik ? piyasa : nil", "piyasa: piyasa"),
    ("M65 P16 paralı karne (VIRTUAL $ · net)", "K", SKKARNE, " || ders?.kart.kalip == .itki ||", " ||"),
    ("M66 varMi P16 taşımaz", "K", KALIP_KARNE, '"P15", "P16", "P18"].contains(dersId)', '"P15", "P18"].contains(dersId)'),
    ("M67 P16 VOID sebepleri yanlış kalıptan", "K", SKKARNE,
     "$0.kalip == .itki && $0.durum == .void ? $0.sonuc", "$0.kalip == .sikisma && $0.durum == .void ? $0.sonuc"),
    ("M68 defter itki dalı yok", "K", DEFTER, "        if g.kalip == .itki {\n            satirlar += p16Satirlari(g.sonuc, sozluk: soz)\n        }\n", ""),
    ("M69 defter KARARSIZ yolda j basar", "D2", DEFTER, 'if yol != "KARARSIZ", let j = s["j"]?.sayi', 'if let j = s["j"]?.sayi'),
    ("M70 defter gri satırda isabet rengi", "D2", DEFTER,
     'sonucParca = SKDefterParca(metin: soz.t("sk.train.p10.isabet", "HIT"), rol: gri ? .soluk : .veri)',
     'sonucParca = SKDefterParca(metin: soz.t("sk.train.p10.isabet", "HIT"), rol: .veri)'),
    ("M71 tur rozeti tur/yer takası", "D2", KARNE, "tam(y.turNo, dil), tam(y.yer, dil)", "tam(y.yer, dil), tam(y.turNo, dil)"),
    ("M72 İSABET h/s ters", "D2", KARNE, 'guard let s = tamsayi(k["puanlanan"]), s > 0, let h = tamsayi(k["isabet"])',
     'guard let h = tamsayi(k["puanlanan"]), h > 0, let s = tamsayi(k["isabet"])'),
    ("M73 istisna dışı aritmetik", "K", KARNE, '        let isabet = tamsayi(k["isabet"])\n        let tembel',
     '        let isabet = tamsayi(k["isabet"])\n        _ = (isabet ?? 0) * 100\n        let tembel'),
    ("M75 SEÇİLMEDİ adı metin rengi", "D2", KARNE, 'rol: y == "YOK" ? .soluk : .metin)', 'rol: .metin)'),
    ("M76 tur rozeti ROUND sabitsiz", "K", SKKARNE, 'ders?.sabitler["ROUND"]', 'ders?.sabitler["M"]'),
    ("M77 önizleme okunmaz", "K", TRAIN / "SKTrainServisi.swift",
     "func itkiOnizleme(seferId: String) async throws -> SKTrainItkiOnizlemeDTO", "func itkiOnizleme_(seferId: String) async throws -> SKTrainItkiOnizlemeDTO"),
    ("M78 P16 defter başlığında $0.00", "D2", DEFTER, "} else if g.kalip.paraliMi, let net = g.netP1x {", "} else if let net = g.netP1x {"),
    ("M79 oynatıcı P16 defterini çizmez", "K", OYN, "if ders.kart.kalip.paraliMi || ders.kart.kalip == .itki || ders.kart.kalip == .kabulRet {", "if ders.kart.kalip.paraliMi || ders.kart.kalip == .kabulRet {"),
    # ── I-P16c · S-P16-3 alanları
    ("M80 PAY sunucudan değil", "D2", KARNE, 'payMetni(nesne(p["piyasaPayi"])[y], dil: dil)', "bos"),
    ("M81 rozet toplamı yanlış alandan", "D2", KARNE, 'tamsayi($0["piyasaToplam"])', 'tamsayi($0["bekleyen"])'),
    ("M82 oran 0–1 sınırı yok", "D2", KARNE, "o >= 0, o <= 1 else", "o >= 0 else"),
    ("M83 bekleme puanlananı sayar", "K", KARNE, 'tamsayi(k["sayilan"])', 'tamsayi(k["puanlanan"])'),
    ("M84 bekleme cümle varken de yazılır", "D2", KARNE, '        if case .dizi? = k["cumle"] { return nil }\n', ""),
    ("M85 SON İTKİLER j uydurur", "D2", PARCA, 'i.j.map { SKSayi.sayi(Double($0), hane: 0, dil: dil) } ?? "—"', 'i.j.map { SKSayi.sayi(Double($0), hane: 0, dil: dil) } ?? "1"'),
    ("M86 SON İTKİLER j taşımaz", "K", PARCA, "cagri: s.cagri, j: s.j)", "cagri: s.cagri)"),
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

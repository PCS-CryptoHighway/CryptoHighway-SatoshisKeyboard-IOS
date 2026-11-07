#!/usr/bin/env python3
"""
MUTASYON SINAVI — sk_p03_parcalari_549_guard.py (Brif 549 · R3 I7, 2026-10-31)

Nöbetin yasalarını birer mutasyonla sınar (brif: izleme hâl tablosu · sayaç oranı · üçlü renkleri · bekliyor iki renk).

  M1  D2 · izleme: puanlanıyor rolü soluk (brif amber)
  M2  D2 · izleme: dışarıda değeri amber (brif veri ok)
  M3  D2 · izleme: izliyor sözü metin (brif soluk)
  M4  D2 · sayaç oranı kalanı aşağı yuvarlıyor (pilot ceil)
  M5  D2 · sayaç oranı 0…1'e sıkışmıyor
  M6  D2 · sayaç CALL_S yokken 60 varsayıyor (uydurma oran)
  M7  D2 · üçlü: HELD rolü zarar
  M8  D2 · üçlü: FELL BACK rolü metin
  M9  D2 · bekliyor iki renk tek renk (karar da soluk)
  M10 D2 · Server 542 K5: puanlanan 0 «—» gibi okunuyor
  M11 D2 · sekme: kırılım yönü dışarı yönünden (sunucunun karar.yon'u değil)
  M12 D2 · grafik: sekme seçimi çağrıyı eziyor
  M13 D2 · seviye: aralık kenarındaki seviye de LVL çiziliyor
  M14 D2 · üçlü: kırılım 0 iken sayılar yazılıyor
  M15 D1 · saf blok SwiftUI'ye dokunuyor
  M16 K  · çağrı kartı amber kenarını kaybetti
  M17 K  · geri sayım çubuğu veri rengi
  M18 K  · aralık bandı .20 opak
  M19 K  · LVL çizgisi veri kesik
  M20 K  · grafik yalnız süren çağrıda (izlemede yok)
  M21 K  · karne üçlüsü sunucunun `kirilim`i yerine başka alan
  M22 K  · bekleyen karakter biten seferde de
  M23 K  · P03 parçalarına ses eklendi
  M24 K  · görünüm uzaklığı kendi hesapladı
  M25 K  · kart rozeti iki rengi tablodan almıyor
  M26 F1 · fikstüre Server'da olmayan alan girdi
  M27 V1 · fikstürden K5 vakası düştü
  M28 D2 · dolar farkının hanesi farkın kendisinden (TR «$164,000» geri döner — canlı pencere 21:52)
  M29 D2 · karar bekleniyor seçimi yok sayıyor (YOK yazılmış tur amber ● — canlı pencere 21:50)
  M30 K  · işaretler boşken de köprüye `x(zamanSn:)` çağrısı (çağrı sayısı değişir)
  M31 K  · işaret ayrı `yler` çağrısıyla ölçülüyor (yeni köprü)
  M32 D2 · ▲ fitilin altına (low) konuyor
  M33 K  · işaret ham hex rengiyle
  M34 D2 · tek rol tablosu seçimi yok sayıyor (şerit + defter amber kalır)
  M35 K  · şerit tur rengini eski yoldan alıyor
  M36 K  · defter girdisi seçimi okumuyor
  M37 K  · seçim alanı boşken «—» yerine boş (pilot `chL(null)`)
  M38 D2 · sıradaki kırılım mod ROUND almıyor (5 sayılanda 6/5)
  M39 D2 · bant başlangıcı son n'in bir fazlasından
  M40 D2 · ▲ etiketten kaçmıyor (K3)
  M41 K  · karakter ikinci satırı yok (tek satıra birleşti)
  M42 K  · bant tam genişliğe döndü (K9 c)
  M43 K  · grafik eski sembolün mumlarını yeni sembole veriyor (canlı 22:47 sekme geçişi)
  M44 D2 · geçiş kuralı anahtara bakmıyor (P02/P03 sembol değişiminde eski mumlar)

Server dosyaları bu oturumun değildir: salt okunur, mutasyona uğratılmaz (F1'in karşı tarafı).
Her mutasyon: kaynağı geçici değiştir → nöbeti koş → çıkış 1 + beklenen yasanın satırı → `finally` içinde BAYT
BAYT geri yaz. Sonunda nöbet yeşil, `git status --porcelain` başlangıçtakiyle aynı.

⚠ Bu dosya nöbet DEĞİLDİR: kaynağı YAZAR, süite paralel giremez; koşucunun keşif deseni bilerek tek parça yazılmaz.
"""
from __future__ import annotations

import json
import os
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("sk_p03_parcalari_549_guard.py")
TRAIN = KOK / "CryptoHighway" / "SK" / "Train"
PARCA = TRAIN / "SKP03Parcalari.swift"
CAGRI = TRAIN / "Kalip" / "SKKalipCagri.swift"
KARNE = TRAIN / "SKKalipKarnesi.swift"
FIKSTUR = Path(__file__).with_name("sk_p03_parcalari_549_fikstur.json")
GRAFIK = TRAIN / "SKTrainGrafigi.swift"
DEFTER_SUNUM = TRAIN / "SKDefterSunum.swift"
DEFTER = TRAIN / "SKDefter.swift"
TUR_DURUMU = TRAIN / "SKTurDurumu.swift"
ISARET = TRAIN / "SKTrainGrafigi+Isaret.swift"


def fikstur_degistir(f):
    def m(metin: str) -> str:
        v = json.loads(metin)
        f(v)
        return json.dumps(v, ensure_ascii=False, indent=1)
    return m


def yabanci_alan(v):
    v["izleme"]["izliyor"][0]["ortHacim"] = 12.5


def k5_dus(v):
    v["izleme"]["k5SifirPuan"] = [r for r in v["izleme"]["k5SifirPuan"] if r["puanlanan"] != 0]
    v["sekme"] = [s for s in v["sekme"] if s["senaryo"] != "k5SifirPuan"]
    v["izlemeBeklenen"] = [s for s in v["izlemeBeklenen"] if s["senaryo"] != "k5SifirPuan"]


MUTASYONLAR = [
    ("M1 puanlanıyor soluk", "D2", PARCA, "case .puanlaniyor: return (.amber, .metin)", "case .puanlaniyor: return (.soluk, .metin)"),
    ("M2 dışarıda değeri amber", "D2", PARCA, "case .disarida: return (.amber, .veri)", "case .disarida: return (.amber, .amber)"),
    ("M3 izliyor metin", "D2", PARCA, "case .izliyor: return (.soluk, .veri)", "case .izliyor: return (.metin, .veri)"),
    ("M4 sayaç aşağı yuvarlı", "D2", PARCA, "max(0, k).rounded(.up) / c", "max(0, k).rounded(.down) / c"),
    ("M5 sayaç sıkışmıyor", "D2", PARCA, "return min(1, max(0, max(0, k).rounded(.up) / c))", "return k.rounded(.up) / c"),
    ("M6 sayaç 60 varsayıyor", "D2", PARCA, "guard let k = kalanSn, let c = cagriSn, k.isFinite", "let c = cagriSn ?? 60\n        guard let k = kalanSn, k.isFinite"),
    ("M7 HELD zarar", "D2", PARCA, "= (.metin, .veri, .zarar)", "= (.metin, .zarar, .zarar)"),
    ("M8 FELL BACK metin", "D2", PARCA, "= (.metin, .veri, .zarar)", "= (.metin, .veri, .metin)"),
    ("M9 bekliyor tek renk", "D2", PARCA, "kararBekliyor ? .amber : .soluk", "kararBekliyor ? .soluk : .soluk"),
    ("M10 K5 sıfır puan «—»", "D2", PARCA, "(n.map { SKSayi.sayi", "(n.flatMap { $0 == 0 ? nil : $0 }.map { SKSayi.sayi"),
    ("M11 kırılım yönü dışarıdan", "D2", PARCA, 'case "kirilim": return .kirilim(ok: ok(tur?.yon))\n        case "puanlaniyor": return .puan(',
     'case "kirilim": return .kirilim(ok: ok(s.disariYon))\n        case "puanlaniyor": return .puan('),
    ("M12 sekme çağrıyı eziyor", "D2", PARCA, "        if let cagri { return cagri }\n        if let secili, semboller.contains(secili) { return secili }",
     "        if let secili, semboller.contains(secili) { return secili }\n        if let cagri { return cagri }"),
    ("M13 kenar seviyesi de LVL", "D2", PARCA, "return (ust.map { abs(s - $0) > 1e-9 } ?? true) && (alt.map { abs(s - $0) > 1e-9 } ?? true)", "return true"),
    ("M14 kırılım 0 sayı yazıyor", "D2", PARCA, "let n = kirilim, n.isFinite, n > 0 else", "let n = kirilim, n.isFinite, n >= 0 else"),
    ("M15 saf blok SwiftUI", "D1", PARCA, "    enum Rol: String, Equatable { case soluk, amber, veri, metin, zarar }",
     "    enum Rol: String, Equatable { case soluk, amber, veri, metin, zarar }\n    static var renk0: Color { .clear }"),
    ("M16 çağrı kartı amber kenarsız", "K", CAGRI, "rozet: rozet(t), vurgu: .rdlAmber)", "rozet: rozet(t))"),
    ("M17 çubuk veri", "K", CAGRI, "rol: .amber, boyut: .ince)", "rol: .veri, boyut: .ince)"),
    ("M18 bant .20", "K", CAGRI, "dolguOpakligi: 0.09,", "dolguOpakligi: 0.20,"),
    ("M19 LVL veri kesik", "K", CAGRI, 'fiyat: seviye, renkHex: SKTemaHex.amber, stil: .noktali,', 'fiyat: seviye, renkHex: SKTemaHex.veri, stil: .kesik,'),
    ("M20 grafik çağrıya kapılı", "K", CAGRI, "            if let s = grafikSembolu {\n                SKTrainGrafigi(sembol: s,",
     "            if let s = kararBekleyen.map({ SKTerminalBeslemeSaati.temizle($0.sembol) }) {\n                SKTrainGrafigi(sembol: s,"),
    ("M21 üçlü yanlış alan", "K", KARNE, 'SKP03Sunum.uclu(kirilim: k.n("kirilim")', 'SKP03Sunum.uclu(kirilim: k.n("geriDondu")'),
    # X29: tur bitene dek kare 5 «—» (pilot `real`).
    ("M21a süren seferde ara üçlü", "D2", PARCA, "guard !seferAcik || cumleVar, let n = kirilim", "guard let n = kirilim"),
    ("M21b cümle gelince de «—»", "D2", PARCA, "guard !seferAcik || cumleVar, let n = kirilim", "guard !seferAcik, let n = kirilim"),
    ("M21c karne cümleyi okumaz", "K", KARNE, 'cumleVar: !(k["cumle"]?.dizi.isEmpty ?? true)', "cumleVar: true"),
    ("M21d P03'e sefer açıklığı geçmez", "K", KARNE, 'case "P03": SKP03Karnesi(k: karne, seferAcik: seferAcik)', 'case "P03": SKP03Karnesi(k: karne, seferAcik: false)'),
    ("M22 karakter her durumda", "K", CAGRI, "if baglam.sefer.durum == .acik, cumle.isEmpty {", "if cumle.isEmpty {"),
    ("M23 ses eklendi", "K", PARCA, "                Button { sec(s.sembol) } label: {", "                Button { SFXManager.shared.play(.tap); sec(s.sembol) } label: {"),
    ("M24 görünüm uzaklık hesaplıyor", "K", PARCA, "uzaklikSatiri(AppLocale.t(\"sk.train.p03.uste\", value: \"TO HIGH ↑\"), s.yukariYuzde, s.yukariFiyat, s.fiyat, dil)",
     "uzaklikSatiri(AppLocale.t(\"sk.train.p03.uste\", value: \"TO HIGH ↑\"), (s.ust - s.alt) / 100, s.yukariFiyat, s.fiyat, dil)"),
    ("M25 rozet tablo dışı", "K", CAGRI, "renk: SKP03Sunum.renk(SKP03Sunum.bekliyorRolu(kararBekliyor: karar)), nokta: karar)", "renk: .rdlAmber, nokta: karar)"),
    ("M28 fark hanesi kendinden", "D2", PARCA, "hane: SKSanalDolar.fiyatBasamagi(referans)", "hane: SKSanalDolar.fiyatBasamagi(f)"),
    ("M29 karar seçime bakmıyor", "D2", PARCA, "{ bekliyor && secim == nil }", "{ bekliyor }"),
    ("M30 boşken x çağrısı", "K", GRAFIK, "        var isaretYeni: [String: CGPoint] = [:]\n",
     "        var isaretYeni: [String: CGPoint] = [:]\n        _ = await aktifCevirici.x(zamanSn: 0)\n"),
    ("M31 ayrı yler", "K", GRAFIK, "+ noktalar.map(\\.fiyat) + olculen.map(\\.1) + kacin\n        let yler = await aktifCevirici.yler(fiyatlar)",
     "+ noktalar.map(\\.fiyat) + kacin\n        let yler = await aktifCevirici.yler(fiyatlar) + (await aktifCevirici.yler(olculen.map(\\.1)))"),
    ("M32 ▲ low", "D2", ISARET, "return yukari ? m.high : m.low", "return yukari ? m.low : m.low"),
    ("M33 ham hex", "K", ISARET, "    let renk: Color\n", "    let renk: Color\n    var renkHex: String = \"#FFC24B\"\n"),
    ("M34 tablo seçimi yok sayıyor", "D2", DEFTER_SUNUM, "case .bekliyor: return secimYazili ? .soluk : .amber", "case .bekliyor: return .amber"),
    ("M35 şerit eski yol", "K", TUR_DURUMU, "return tur.map { SKDefterSunum.durumRolu($0.durum, secimYazili: SKDefterSunum.secimYazili($0.gorunurDurum)).renk } ?? sefer.durum.renk",
     "return tur?.durum.renk ?? sefer.durum.renk"),
    ("M36 defter seçimi okumuyor", "K", DEFTER, "                  secimYazili: SKDefterSunum.secimYazili(tur.gorunurDurum))", "                  secimYazili: false)"),
    ("M37 tire yok", "K", PARCA, 'SKP03Sunum.secimSozu(secim) ?? "—"', 'SKP03Sunum.secimSozu(secim) ?? ""'),
    ("M38 mod yok", "D2", PARCA, "sayac((max(0, sayilan) % t) + 1, t, dil: dil)", "sayac(max(0, sayilan) + 1, t, dil: dil)"),
    ("M39 bant bir fazla", "D2", ISARET, "let i = acilislar.count - son\n", "let i = max(0, acilislar.count - son - 1)\n"),
    ("M40 kaçış yok", "D2", ISARET, "            y = yukari ? c - yari : c + yari\n", "            _ = c; break\n"),
    ("M41 karakter tek satır", "K", CAGRI, "                             ikinci: AppLocale.t(", "                             metin2: AppLocale.t("),
    ("M42 bant tam genişlik", "K", CAGRI, ",\n                             sonMumSayisi: aralikMumu.map { $0 + 1 })]", ")]"),
    ("M43 eski mumlar", "K", GRAFIK, "TradingChart(candles: gorunenMumlar,", "TradingChart(candles: mumlar,"),
    ("M44 geçiş anahtarsız", "D2", ISARET, "        yukluAnahtar == anahtar ? m : []", "        m"),
    ("M26 fikstürde yabancı alan", "F1", FIKSTUR, fikstur_degistir(yabanci_alan), None),
    ("M27 K5 vakası düştü", "V1", FIKSTUR, fikstur_degistir(k5_dus), None),
]


def git_durumu() -> str:
    return subprocess.run(["git", "status", "--porcelain"], cwd=KOK, capture_output=True, text=True).stdout


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], cwd=KOK, capture_output=True, text=True, env=dict(os.environ), timeout=900)
    out = r.stdout + r.stderr
    # Nöbetin bulgu satırları `  <YASA> …` biçiminde; ilk sözcük yasa adı.
    return r.returncode, out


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
            ilk = next((l for l in bulgu if l.split(" ", 1)[0] == yasa), bulgu[0] if bulgu else cikti.strip().splitlines()[-1])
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

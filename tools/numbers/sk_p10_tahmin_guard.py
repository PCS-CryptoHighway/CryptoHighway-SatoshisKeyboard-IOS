#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
P10 TAHMİN NÖBETİ — I-P10a bağlama (P10-PLAN §2 kare 1–3 · §2.1 · §8 K1/K2/K3) · iOS sk-p10a-bag (2026-11-05)

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D  DAVRANIŞ — `SKP10Parcalari.swift` P10-SAF bloğu + `SKTrainModelleri.swift` + kesilen `SKHamJSON` swiftc ile
     derlenir, `sk_p10_tahmin_probe.swift` KOŞAR: ara hâl sırası (çift → aynı coin → OFFLINE → BEKLEYEN_VAR →
     önizleme bu çiftin mi → sunucu nedeni → sürgü) · kilit gövdesi yalnız kapı açıkken, tamsayı adım + önizlemenin
     penceresi, coin kodu · dikeyler 15/30/90 = `t[n − w]`, en uzun pencere yok (K3) · UTC pencere tarihi · yerel saat ·
     ölçek · gecikmeli olay (açılışta yok, anlık ölçümde yok) · ses eşlemesi · şerit çifti (odak → son çift → yok) · rozet coini (çiftin a'sı).
  K  KABLO — kalıp önizlemeyi `SKTrainServisi.ortak.ikiliOnizleme` ile, servis sorguyu `SKTrainIkiliIstek` ile kurar;
     kilit gövdesi `SKP10Saf.kilitGovdesi` (tek kurucu); grafik `SKTrainGrafigi.IkiCizgi` + `SKP10Saf.dikeyler`;
     pencere tarihi (`p10.pencereTarihi`) ve açıldı/kilitlendi (`p10.acildi` · `p10.kilitlendi`) satırları çizilir;
     iki çizgi kipi kendi verisini ÇEKMEZ (klines · MarketService · TradingChart · WebView 0) · oynatıcı şeridi
     (`SKTurDurumu`) ikili turda çifti `SKP10Saf.seritCifti` + `SKP10Sunum.cift` ile yazar (P10 KUYRUK K2) · canlı rozet
     (`SKDersOynatici.canliSembol`) ikili turda `SKP10Saf.rozetCoini` (çiftin a'sı) izler, yer tutucuya düşmez (K14).
  A  AYNA — P10 dosyalarındaki her `sk.train.p10.*` anahtarı EN+TR katalogda (iOS'ta doğan söz 0); P10 dosyalarında
     gömülü «LOCKING» / «KİLİTLENİYOR» yok (K2: söz Server'da doğar) · `USDT` literali yok (coin kodu tek kapıdan).
  V  VAKUM — dosya/blok okunamazsa ya da probe < 25 iddia → ölçülemedi (kırmızı).

Mutasyon: `python3 tools/numbers/sk_p10_tahmin_mutasyon.py`.
"""
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_TRAIN_KOK") or Path(__file__).resolve().parents[2])
TRAIN = KOK / "CryptoHighway/SK/Train"
PARCA = TRAIN / "SKP10Parcalari.swift"
KALIP = TRAIN / "Kalip/SKKalipIkili.swift"
GRAFIK = TRAIN / "SKTrainGrafigi+IkiCizgi.swift"
SERVIS = TRAIN / "SKTrainServisi.swift"
SERIT = TRAIN / "SKTurDurumu.swift"
OYNATICI = TRAIN / "SKDersOynatici.swift"
MODELLER = TRAIN / "SKTrainModelleri.swift"
HAM = KOK / "CryptoHighway/SK/Ekranlar/SKM3KokYoklamasi.swift"
EN = KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR = KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings"
PROBE = Path(__file__).resolve().parent / "sk_p10_tahmin_probe.swift"


def oku(p: Path) -> str:
    return p.read_text(encoding="utf-8") if p.is_file() else ""


def yorumsuz(s: str) -> str:
    return "\n".join(l.split("//", 1)[0] if "//" in l and '"' not in l.split("//", 1)[0][-1:] else l for l in s.splitlines())


def davranis(h: list[str]) -> int:
    parca, ham = oku(PARCA), oku(HAM)
    mb = re.search(r"// P10-SAF:BAS\n(.*?)// P10-SAF:SON", parca, re.S)
    mh = re.search(r"\nenum SKHamJSON: Decodable \{.*?\n\}\n", ham, re.S)
    if not mb or not mh or not PROBE.is_file() or not MODELLER.is_file():
        h.append("V VAKUM: P10-SAF bloğu / SKHamJSON / probe / modeller okunamadı")
        return 0
    env = {**os.environ, "DEVELOPER_DIR": os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")}
    with tempfile.TemporaryDirectory() as d:
        saf = Path(d) / "Saf.swift"
        saf.write_text("import Foundation\n" + mb.group(1), encoding="utf-8")
        hk = Path(d) / "Ham.swift"
        hk.write_text("import Foundation\n" + mh.group(0), encoding="utf-8")
        ikili = Path(d) / "p"
        r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(MODELLER), str(hk), str(saf), str(PROBE), "-o", str(ikili)],
                           capture_output=True, text=True, env=env, timeout=300)
        if r.returncode != 0:
            hatalar = [l.split("error:", 1)[1].strip() for l in r.stderr.splitlines() if "error:" in l]
            h.append("D derlenmedi: " + ("; ".join(hatalar[:3]) or r.stderr[-200:]))
            return 0
        k = subprocess.run([str(ikili)], capture_output=True, text=True, timeout=60)
    m = re.search(r"IDDIA (\d+) DUSEN (\d+)", k.stdout)
    if k.returncode != 0 or not m or m.group(2) != "0":
        h.append("D düştü: " + "; ".join(l.strip() for l in k.stdout.splitlines() if l.strip().startswith("✕"))[:400])
        return 0
    if int(m.group(1)) < 25:
        h.append(f"V VAKUM: probe {m.group(1)} iddia (< 25)")
    return int(m.group(1))


def kablo(h: list[str]) -> None:
    kalip, parca, grafik, servis = yorumsuz(oku(KALIP)), yorumsuz(oku(PARCA)), yorumsuz(oku(GRAFIK)), yorumsuz(oku(SERVIS))
    serit, oyn = yorumsuz(oku(SERIT)), yorumsuz(oku(OYNATICI))
    ms = re.search(r"struct SKP10TahminSatiri: View \{.*?\n\}(?:\n|$)", parca, re.S)
    satir = ms.group(0) if ms else ""
    if not (kalip and parca and grafik and servis and serit and oyn):
        h.append("V VAKUM: P10 dosyaları okunamadı")
        return
    gerek = [
        (kalip, "SKTrainServisi.ortak.ikiliOnizleme(", "kalıp önizlemeyi servis çağrısıyla almıyor"),
        (kalip, "SKP10Saf.kilitGovdesi(", "kilit gövdesi tek kurucudan geçmiyor"),
        (kalip, "await baglam.turAc(govde)", "kilit `turAc` ile gitmiyor"),
        (kalip, "SKTrainGrafigi.IkiCizgi(", "iki çizgi kipi çizilmiyor"),
        (kalip, "SKP10Saf.dikeyler(", "15/30/90 dikey çizgileri sunucunun bar zamanından değil (K3)"),
        (kalip, '"sk.train.p10.pencereTarihi"', "kare 2 pencere tarihi satırı yok"),
        (kalip, '"sk.train.p10.acildi"', "kare 2 «açıldı hh:mm» satırı yok"),
        (parca, '"sk.train.p10.kilitlendi"', "kare 3 «kilitlendi hh:mm» satırı yok"),
        (kalip, "SKP10Saf.sebep(", "ara hâl sırası saf katmandan değil"),
        (kalip, '"sk.train.p10.kilitleniyor"', "ara hâl 5: meşgul tuş «KİLİTLENİYOR…» sözünü katalogdan söylemiyor (K2)"),
        (servis, "SKTrainIkiliIstek.onizlemeSorgusu(", "servis önizleme sorgusunu tek kurucudan kurmuyor"),
        # P10 KUYRUK K2: şerit ikili turda yer tutucu sembolü («BTCUSDT · —») değil oynanan çifti yazar.
        (serit, "if kalip == .ikili {\n            return SKP10Saf.seritCifti(", "oynatıcı şeridi ikili turu ayırmıyor (K2: «BTCUSDT · —»)"),
        (serit, "SKP10Saf.seritCifti(SKTrainIkiliGorunurDurumu(tur.gorunurDurum))", "şerit çifti saf katmandan + turun görünür durumundan değil (K2)"),
        (serit, "SKP10Sunum.cift(", "şerit çifti P10'un tek çift biçiminden değil (K2)"),
        (serit, 'Text(verbatim: "  " + SKOkumaBirimi.bir(etiket))', "şerit etiketi `turEtiketi`nden çizilmiyor (K2)"),
        # P10 KUYRUK K14: canlı rozet ikili turda yer tutucu sembolü değil çiftin ilk bacağını izler (şeritle tek kaynak).
        (oyn, "Self.canliSembol(tur: durum.guncelTur, ders: durum.ders)", "canlı başlık sembolü turdan (DTO) seçmiyor (K14)"),
        (oyn, "if let tur, tur.kalip == .ikili {", "canlı rozet ikili turu ayırmıyor (K14: BTCUSDT yer tutucusu)"),
        (oyn, "SKP10Saf.rozetCoini(SKTrainIkiliGorunurDurumu(tur.gorunurDurum))", "rozet coini şerit çiftiyle tek kaynaktan değil (K14)"),
        (oyn, "} else if let tur {", "ikili turda çift yokken yer tutucu sembole düşüyor (K14: düşüş ders sabiti → BTC)"),
        # TF 2015 T1/T3 (orkestra 11-06).
        (serit, "if kalip == .ikili {\n            let s = SKP10Saf.seritSayaci(SKTrainIkiliGorunurDurumu(tur?.gorunurDurum), turVar: tur != nil, turBoyu: turBoyuSabiti)",
         "şerit ikili sayacı sayaç kartıyla tek kaynaktan değil (T1: «ROUND 1 / 1» ↔ «YOUR ROUND 2/5»)"),
        (oyn, 'turBoyuSabiti: ders.sabitler["ROUND"]?.deger.sayi.flatMap { Int(exactly: $0) })', "şeride ROUND sabiti verilmiyor (T1)"),
        (parca, "SKP10Saf.fiyatSatiri(a: a, b: b, fiyatlar: fiyatlar, bicim:", "çift fiyatı tek satırda değil (T3, pilot :555)"),
        # P10 KUYRUK K19: tahmin sürgüsünün VoiceOver adı/değeri ekrandaki etiket + değer (dokunulmadan «—»), «LEVERAGE, 0x» değil.
        (parca, 'let etiket = AppLocale.t("sk.train.p10.tahminEtiketi")', "tahmin sürgüsünün adı P10 kataloğundan değil (K19)"),
        (parca, "let deger = SKP10Sunum.r(adim.map { Double($0) * step }, dil: dil)", "tahmin sürgüsünün değeri ekrandaki biçimden değil (K19)"),
        (parca, "erisimEtiketi: etiket, erisimDegeri: deger,", "tahmin sürgüsü VoiceOver'a «LEVERAGE, 0x» söylüyor (K19)"),
        # P10 KUYRUK K7: sürgü sınırı STEP'ten (Server `adimSiniri`); K8: önizleme 4xx'i kendi satırıyla (tek sınıflandırıcı).
        # P10 KUYRUK K24: kare 3 «kilitlendi» anı karne defteriyle tek biçimden (bugün değilse gün + saat).
        (parca, "SKP10KarneSunum.saatMetni(t.kilitMs, .current, dil: dil, simdi: SKTrainZaman.simdi(Date()))", "kare 3 kilit anı bugün değilken yalnız saat (K24)"),
        # TF 2015 T2: oyun yüzeyi defter satırı kilit anını karne defteriyle tek biçimden taşır (bugün değilse gün + saat).
        (satir, "Text(verbatim: SKP10KarneSunum.saatMetni(tahmin.kilitMs, .current, dil: dil, simdi: SKTrainZaman.simdi(Date())))\n                    .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk)",
         "defter satırı kilit anını karne defterinin biçimi ve rolüyle (soluk satirMetni) göstermiyor (T2)"),
        (parca, "let sinir = SKP10Saf.adimSiniri(step: step)", "sürgü sınırı STEP'ten türetilmiyor (K7)"),
        (parca, "min: -sinir, max: sinir, adim: 1", "sürgü sınırı `adimSiniri`ne bağlı değil (K7)"),
        (kalip, "onizlemeSunucuHatasi = SKP09Saf.sunucuHatasi(durum: st)", "önizleme HTTP durumu tek sınıflandırıcıdan değil (K8)"),
        (kalip, "Text(verbatim: s.metin)", "önizleme sunucu satırı sınıfın kendi sözünden değil (K8)"),
        # KARAR 97 Ek 1 · X252: çift fiyatı önizlemenin anlık görüntüsü (gün sınırında bir kez) → rozet «SON İŞLEM», «CANLI» değil.
        (kalip, ".preference(key: SKKalipCanliDurumu.self, value: rozetDurumu)", "rozet çift fiyatının hâlini bildirmiyor (X252)"),
        (kalip, "        if cevrimdisi { return .cevrimdisi }\n        guard let a, let b, a != b else { return nil }\n"
                "        return fiyatlar[a] != nil || fiyatlar[b] != nil ? .sonIslem : .baglaniyor\n",
         "anlık görüntü çift fiyatının üstünde rozet CANLI (X252)"),
    ]
    for kaynak, cipa, not_ in gerek:
        if cipa not in kaynak:
            h.append("K " + not_)
    if re.search(r"SKKaldiracKaydirici\([^)]*min:\s*-?\d", parca):
        h.append("K sürgü sınırı gömülü sayı (K7: `1/STEP`)")
    if "errors.backend.internal" in kalip or "429 ?" in kalip:
        h.append("K önizleme satırı kalıpta yerinde seçiliyor (K8: 4xx «internal server error» olur)")
    if "alt: fiyat(" in parca:
        h.append("K coin düğmesinin altında fiyat (T3: seçilmemiş coinde «—»; pilot düğmesi yalnız ad)")
    for yasak in ("klines", "MarketService", "TradingChart", "WKWebView", "RealTimeCenter"):
        if yasak in grafik:
            h.append(f"K iki çizgi kipi kendi verisini çekiyor: `{yasak}`")


def ayna(h: list[str]) -> int:
    en, tr = oku(EN), oku(TR)
    if len(en) < 100_000 or len(tr) < 100_000:
        h.append("V VAKUM: katalog okunamadı")
        return 0
    say = 0
    for p in (KALIP, PARCA, GRAFIK):
        k = oku(p)
        for anahtar in sorted(set(re.findall(r'"(sk\.train\.p10\.[\w.]*\w)"', k))):
            say += 1
            if f'"{anahtar}" =' not in en or f'"{anahtar}" =' not in tr:
                h.append(f"A {p.name}: `{anahtar}` EN/TR katalogda yok (iOS'ta söz doğmaz)")
        govde = yorumsuz(k)
        if re.search(r"LOCKING|KİLİTLENİYOR", govde):
            h.append(f"A {p.name}: gömülü «LOCKING»/«KİLİTLENİYOR» (K2: söz Server kataloğunda doğar)")
        if re.search(r'"[^"]*USDT[^"]*"', govde):
            h.append(f"A {p.name}: `USDT` literali (coin kodu tek kapıdan: SKTrainIkiliIstek)")
    # Ret nedeni anahtarları dinamik (`p10.kilit.<NEDEN>`): sunucunun dört nedeni katalogda olmalı.
    for n in ("AYNI_COIN", "BEKLEYEN_VAR", "TUR_DOLU", "OFFLINE"):
        if f'"sk.train.p10.kilit.{n}" =' not in en or f'"sk.train.p10.kilit.{n}" =' not in tr:
            h.append(f"A `sk.train.p10.kilit.{n}` EN/TR katalogda yok")
    if say < 25:
        h.append(f"V VAKUM: P10 anahtarı {say} (< 25)")
    return say


def main() -> int:
    h: list[str] = []
    d = davranis(h)
    kablo(h)
    a = ayna(h)
    if h:
        print("🔴 sk_p10_tahmin:")
        for x in h:
            print("  " + x)
        return 1
    print(f"✅ sk_p10_tahmin: D swiftc {d} iddia (ara hâl sırası · gövde · dikey 15/30/90 · tarih/saat · ölçek · olay) · "
          f"K servis + tek kurucu + iki çizgi kipi (kendi verisi 0) + tarih/açıldı/kilitlendi · A {a} anahtar EN+TR, gömülü söz 0")
    return 0


if __name__ == "__main__":
    sys.exit(main())

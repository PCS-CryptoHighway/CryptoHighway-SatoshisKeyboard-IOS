#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X321 Ajan T: Train kökleri BAĞLANIYOR'da asılı kalmaz (Y5) (TF 2017 son doğrulama, 2026-11-16)

Ölçüm (`TF-2017-kanit/son-dogrulama-7629847f/tr/18b…18d`, Server günlüğü 11-16 01:15): Patikalar çekmeceden ilk
girişte ≥ 5 sn «BAĞLANIYOR…»; o girişte `GET /sk/train/yollar` günlükte HİÇ yok, ikinci girişte iki kez 200.
Rapordaki `GET /sk/path 404` Patikalar'ın ucu değil (üst çubuk REHBER + Streak okur; bu hesapta bayrak kapalı).
Kök: Train kökünün hâli `.soruluyor`dan yalnız bir cevapla çıkıyordu; istek cihazda durunca (`istemde`, X133)
hâl `.soruluyor` kalır ve «görünüm dönünce yeniden sorar» varsayılır — görünüm ekranda kalırsa kart sonsuza dek
BAĞLANIYOR der. Kural (X302 emsali, plan § 0.3): ilk cevaba dek BAĞLANIYOR; PİYASALAR'ın bağlanma sınırı
(`SKTerminalTazelik.baglanmaMs`) dolarsa OFFLINE; gelen her cevap hâli yine yazar.

  Y  SINIR — `SKTrainBaglanmaSiniri.kur` swiftc'de 4 vakada koşar (cevap yok → OFFLINE · cevap sınırdan önce →
     hâl kalır · cevap hâli yazdı → düşmez · sınırdan önce düşmez); gövde `SKTerminalTazelik.baglanmaMs` bekler.
  R  ROL — `.init(trainHatasi: error)` ile kök hâli yazan HER Train dosyası (beş kök: Train kökü · LESSONS ·
     oynatıcı · PATHS/MASTERCLASS + PROGRESS (`SKTrainVeri`) · iskelet yoklaması) sınırı kurar, OFFLINE'ı yalnız hâl
     `.soruluyor` iken yazar ve sınırı yalnız hâl `.soruluyor`dan çıkınca iptal eder (iptal edilen görevde SÜRER).
  D  X296 «DEVAM» → liste o derse kayar (TF 2017 öncesi; `X280-kare/once/tr-x283-once-liste-TF2017-04`: «DEVAM»ın dersi
     4. sırada ekran dışında). Kökün BUGÜNÜN DERSİ tuşu `SKDersListesi.devamDersi = d.id` yazıp LESSONS çipini açar;
     liste yalnız HEPSİ cevabında okur, siler, ders listedeyse `scrollTo(…, anchor: .top)`; kart `.id(kart.id)`; sıra
     sunucunun (`ForEach(dersler)`, yeniden dizme yok); yeni söz / kart yok.
  K  KARAR 164 (c) — yol ilerleme çubuğu (rol: Train'de `biten / yayindaki` oranını `scaleEffect(x:` ile çizen HER çubuk —
     PATHS satırı `SKYolCubugu` + Train kökü PATHS kartı): kilitli yolda dolgu GERÇEK sayıyla kalır (oran kilide
     bakmaz), rengi satırın kilit rengine (`rdlSoluk`, sıra + ad ile aynı belirteç) iner, açıkta amber; kilit yalnız
     sunucunun `kilitli` alanından okunur (istemci hesaplamaz); `biten/yayindaki` sayısı ve koşul cümlesi durur.
  O  ÖNKOŞUL — Patikalar'ın tek kaynağı `GET /sk/train/yollar` (`SKTrainServisi.ortak.yollar()`), `/sk/path` değil.
  V1 VAKUM — kaynaklar okunur, swiftc koşar; okunamayan / derlenmeyen = 🔴/ÖLÇÜLEMEDİ.

Koşum: python3 tools/numbers/x321_train_basarim_guard.py · Mutasyon: `x321_train_basarim_mutasyon.py` (SK_X321_KOK=<kopya>).
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X321_KOK") or Path(__file__).resolve().parents[2])
TRAIN = KOK / "CryptoHighway" / "SK" / "Train"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

# dosya → hâl değişkeni (sınırın sorduğu ve OFFLINE yazdığı)
KOKLER = {
    "SKTrainIskelet.swift": "durum",
    "SKYollar.swift": "durum",
    "SKTrainKoku.swift": "durum",
    "SKDersListesi.swift": "durum",
    "SKDersOynatici.swift": "yukleme",
}

PROBE = r"""
enum SKTerminalTazelik { static let baglanmaMs = 60 }
@MainActor final class D { var durum = "soruluyor" }
@MainActor func vakalar() async {
    let a = D()
    _ = SKTrainBaglanmaSiniri.kur({ a.durum == "soruluyor" }, { a.durum = "offline" })
    try? await Task.sleep(for: .milliseconds(400))
    print(a.durum == "offline" ? "OK 1 cevap yok → OFFLINE" : "FAIL 1 cevap yokken \(a.durum)")
    let b = D()
    let tb = SKTrainBaglanmaSiniri.kur({ b.durum == "soruluyor" }, { b.durum = "offline" })
    b.durum = "acik"
    if b.durum != "soruluyor" { tb.cancel() }
    try? await Task.sleep(for: .milliseconds(400))
    print(b.durum == "acik" ? "OK 2 cevap sınırdan önce" : "FAIL 2 cevap ezildi: \(b.durum)")
    let c = D()
    _ = SKTrainBaglanmaSiniri.kur({ c.durum == "soruluyor" }, { c.durum = "offline" })
    c.durum = "kapali"
    try? await Task.sleep(for: .milliseconds(400))
    print(c.durum == "kapali" ? "OK 3 yazılmış hâl düşmez" : "FAIL 3 yazılmış hâl ezildi: \(c.durum)")
    let e = D()
    _ = SKTrainBaglanmaSiniri.kur({ e.durum == "soruluyor" }, { e.durum = "offline" })
    try? await Task.sleep(for: .milliseconds(10))
    print(e.durum == "soruluyor" ? "OK 4 sınırdan önce BAĞLANIYOR" : "FAIL 4 erken düştü: \(e.durum)")
}
await vakalar()
"""


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"okunamadı: {p.name} ({e})")
        return ""


def sinir_vakalari(isk: str, yasa: dict[str, list[str]]) -> int:
    m = re.search(r"// TRAIN-BAGLANMA-SINIRI:BAS[^\n]*\n(.*?)// TRAIN-BAGLANMA-SINIRI:SON", isk, re.S)
    if not m:
        yasa["V1"].append("TRAIN-BAGLANMA-SINIRI kesiti bulunamadı")
        return 0
    govde = m.group(1)
    if "try? await Task.sleep(for: .milliseconds(SKTerminalTazelik.baglanmaMs))" not in govde:
        yasa["Y"].append("sınır PİYASALAR'ın bağlanma süresini (`SKTerminalTazelik.baglanmaMs`) beklemiyor")
    if "if !Task.isCancelled, halaSoruluyor() { cevrimdisi() }" not in govde:
        yasa["Y"].append("sınır OFFLINE'ı iptal / hâl denetimi olmadan yazıyor")
    with tempfile.TemporaryDirectory(prefix="x321-sinir-") as t:
        src = Path(t) / "main.swift"
        src.write_text("import Foundation\n" + govde + PROBE, encoding="utf-8")
        env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
        try:
            d = subprocess.run(["xcrun", "swiftc", "-swift-version", "6", str(src), "-o", str(Path(t) / "p")], env=env,
                               capture_output=True, text=True, timeout=300)
            if d.returncode != 0:
                son = d.stderr.strip().splitlines()[-1][:200] if d.stderr.strip() else ""
                yasa["V1"].append(f"sınır swiftc derlenmedi: {son}")
                return 0
            k = subprocess.run([str(Path(t) / "p")], capture_output=True, text=True, timeout=60)
            satir = k.stdout.splitlines()
            ok = [x for x in satir if x.startswith("OK ")]
            if len(ok) != 4:
                kotu = [f"sınır: {x}" for x in satir if not x.startswith("OK ")]
                yasa["Y"].extend(kotu or [f"sınır vakaları eksik koştu ({len(ok)}/4)"])
            return len(ok)
        except (FileNotFoundError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc koşulamadı: {e}")
            return 0


def main() -> int:
    yasa: dict[str, list[str]] = {"Y": [], "R": [], "D": [], "K": [], "O": [], "V1": []}
    metin = {ad: oku(TRAIN / ad, yasa) for ad in KOKLER}
    vaka = sinir_vakalari(metin["SKTrainIskelet.swift"], yasa) if metin["SKTrainIskelet.swift"] else 0

    # R · rol: kök hâlini Train hatasından yazan her dosya tabloda
    try:
        yazanlar = {p.name for p in TRAIN.glob("*.swift") if ".init(trainHatasi: error)" in p.read_text(encoding="utf-8")}
    except OSError as e:
        yazanlar = set()
        yasa["V1"].append(f"Train klasörü okunamadı: {e}")
    if not yazanlar:
        yasa["V1"].append("`.init(trainHatasi: error)` yazan dosya bulunamadı (rol taraması boş)")
    for ad in sorted(yazanlar - set(KOKLER)):
        yasa["R"].append(f"{ad} kök hâlini Train hatasından yazıyor ama bağlanma sınırı tablosunda yok")
    for ad, deg in KOKLER.items():
        t = metin[ad]
        if not t:
            continue
        kur = re.findall(r"SKTrainBaglanmaSiniri\.kur\(\{ (?:\[weak self\] in self\?\.)?" + deg + r" == \.soruluyor \}, "
                         r"\{ (?:\[weak self\] in self\?\.)?" + deg + r" = \.offline \}\)", t)
        if len(kur) != 1:
            yasa["R"].append(f"{ad}: sınır {len(kur)} kez kurulmuş (1 beklenir; soru `{deg} == .soruluyor`, düşüş `{deg} = .offline`)")
        iptal = t.count("sinir.cancel()")
        dogru = t.count(f"if {deg} != .soruluyor {{ sinir.cancel() }}")
        if iptal != 1 or dogru != 1:
            yasa["R"].append(f"{ad}: sınır yalnız hâl `.soruluyor`dan çıkınca iptal edilmiyor (iptal {iptal}, doğru biçim {dogru})")
        i_kur = t.find("SKTrainBaglanmaSiniri.kur(")
        i_iptal = t.find(f"if {deg} != .soruluyor {{ sinir.cancel() }}")
        i_cik = t.find("if Task.isCancelled { return }", i_kur if i_kur >= 0 else 0)
        defer_bicimi = f"defer {{ if {deg} != .soruluyor {{ sinir.cancel() }} }}" in t
        if i_kur >= 0 and i_iptal >= 0 and not defer_bicimi and i_cik >= 0 and i_iptal < i_cik:
            yasa["R"].append(f"{ad}: sınır iptal denetiminden ÖNCE iptal ediliyor (iptal edilen görevde sınır sürmeli)")

    # D · X296 «DEVAM» → liste o derse kayar
    kok, lis = metin["SKTrainKoku.swift"], metin["SKDersListesi.swift"]
    if kok and "                    SKDersListesi.devamDersi = d.id\n                    cipeGit(.trainDersler)\n" not in kok:
        yasa["D"].append("kökün «DEVAM»ı dersin kimliğini yazmadan LESSONS'ı açıyor")
    if kok and kok.count("SKDersListesi.devamDersi = ") != 1:
        yasa["D"].append("`SKDersListesi.devamDersi` kökte tek yerden yazılmıyor")
    if lis:
        if "    @MainActor static var devamDersi: String?\n" not in lis:
            yasa["D"].append("`SKDersListesi.devamDersi` (tek atış kimlik) yok")
        if ("            if secili == nil, let hedef = Self.devamDersi {\n                Self.devamDersi = nil\n"
                "                if d.contains(where: { $0.id == hedef }) { kaydirHedefi = hedef }\n            }\n") not in lis:
            yasa["D"].append("liste «DEVAM»ın dersini yalnız HEPSİ cevabında, bir kez ve listedeyse okumuyor")
        if ".onChange(of: kaydirHedefi) { _, hedef in" not in lis or "kaydirici.scrollTo(hedef, anchor: .top)" not in lis:
            yasa["D"].append("liste hedef derse kaymıyor (`scrollTo(hedef, anchor: .top)`)")
        if "SKDersKarti(kart: kart) { router.pushSkTrainDers(id: kart.id) }\n                                .id(kart.id)" not in lis:
            yasa["D"].append("ders kartı kimliği (`.id(kart.id)`) yok — kayma hedefi bulunmaz")
        if "ForEach(dersler) { kart in" not in lis or re.search(r"dersler\.sort|ForEach\(dersler\.", lis):
            yasa["D"].append("liste sırası sunucunun değil (istemci yeniden diziyor)")

    # K · KARAR 164 (c): kilitli yolda çubuk gerçek sayı + kilit rengi (rol taraması)
    cubuk = 0
    y = metin["SKYollar.swift"]
    try:
        train_dosyalari = sorted(TRAIN.glob("*.swift"))
    except OSError as e:
        train_dosyalari = []
        yasa["V1"].append(f"Train klasörü okunamadı (K): {e}")
    for p in train_dosyalari:
        try:
            s = p.read_text(encoding="utf-8")
        except OSError as e:
            yasa["V1"].append(f"okunamadı (K): {p.name} ({e})")
            continue
        for m in re.finditer(r"\.fill\(([^\n]*)\)\n\s*\.scaleEffect\(x: ([^\n]*)\n", s):
            dolgu, olcek = m.group(1), m.group(2)
            yol_cubugu = "biten" in olcek or (olcek.startswith("oran") and "biten" in s[max(0, m.start() - 600):m.start()])
            if not yol_cubugu:
                continue
            cubuk += 1
            satir = s.count("\n", 0, m.start()) + 1
            if not re.fullmatch(r"(?:yol\.|y\.)?kilitli \? Color\.rdlSoluk : (?:Color)?\.rdlAmber", dolgu.strip()):
                yasa["K"].append(f"{p.name}:{satir} yol çubuğu dolgusu `{dolgu.strip()}` — kilitliyken `rdlSoluk`, açıkken amber olmalı")
            if "kilitli" in olcek:
                yasa["K"].append(f"{p.name}:{satir} çubuğun oranı kilide bakıyor (biten ders gizlenir)")
        if "let oran =" in s and re.search(r"let oran = [^\n]*kilitli", s):
            yasa["K"].append(f"{p.name}: `oran` kilide bakıyor (biten ders gizlenir)")
    if cubuk < 2:
        yasa["V1"].append(f"yol çubuğu rol taraması {cubuk} çubuk buldu (≥ 2 beklenir: PATHS satırı + Train kökü)")
    if y:
        if "SKYolCubugu(biten: yol.biten, yayindaki: yol.yayindaki, kilitli: yol.kilitli)" not in y:
            yasa["K"].append("`SKYolCubugu` kilidi sunucunun `yol.kilitli` alanından almıyor")
        if 'Text("\\(yol.biten)/\\(yol.yayindaki)")' not in y:
            yasa["K"].append("PATHS satırı `biten/yayindaki` sayısını koşulsuz basmıyor")
        if "if yol.kilitli { return yol.kosul ?? SKM3KokDurumu.bos.metin }" not in y:
            yasa["K"].append("kilitli satırda sunucunun koşul cümlesi durmuyor")
    if kok and "if y.kilitli, let k = y.kosul {" not in kok:
        yasa["K"].append("Train kökü PATHS kartında kilitli yolun koşul cümlesi durmuyor")

    # O · Patikalar'ın kaynağı
    if y and "SKTrainVeri(getir: { try await SKTrainServisi.ortak.yollar() }" not in y:
        yasa["O"].append("Patikalar'ın kaynağı `SKTrainServisi.ortak.yollar()` değil")
    if y and re.search(r'"/sk/path', y):
        yasa["O"].append("Patikalar `/sk/path` okuyor")

    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x321_train_basarim:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x321_train_basarim: Y bağlanma sınırı swiftc {vaka} vaka (cevap yok → OFFLINE · cevap/hâl kalır · erken düşmez) · "
          f"R {len(KOKLER)} Train kökü sınırlı, iptalde sürer (rol taraması {len(yazanlar)} dosya) · "
          f"D «DEVAM» → liste o derse kayar (tek atış, sıra sunucunun) · "
          f"K {cubuk} yol çubuğu kilitliyken gerçek sayı + kilit rengi (K164 c) · O Patikalar = /sk/train/yollar")
    return 0


if __name__ == "__main__":
    sys.exit(main())

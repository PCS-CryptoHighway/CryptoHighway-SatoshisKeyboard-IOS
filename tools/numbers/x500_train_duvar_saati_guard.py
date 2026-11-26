#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — #500 · iOS Train geri sayımı ve ortak kapı DUVAR SAATİNDE (`epochMs − saatOfsetMs`, #436 yol 1).

Server Train'i duvar saatinde tutar (karar penceresi borsa tik/mum zamanından doğar; 409 `şimdi ≥ sonKararMs` duvar
saatinde). `/sk/time` sunum ofsetini `epochMs`e ekler ve ayrıca `saatOfsetMs` verir (üretimde 0). Train ofsetli
`epochMs` okursa sunum ofseti ≠ 0 iken kart ofset kadar erken/geç kapanır.

  W1 SÖZLEŞME — `SKSunucuZamaniDTO.saatOfsetMs: Int64?` (eski sunucu göndermez → nil) ve
     `duvarEpochMs = epochMs - (saatOfsetMs ?? 0)`.
  W2 HİZALAMA — `SKOyunSaati.hizala`: `saat` ofsetli `cevap.epochMs` ile, `trainSaat` `cevap.duvarEpochMs` ile, AYNI
     cihaz anı + aynı gidiş-dönüşle hizalanır.
  W3 TRAIN OKUR — `SKTrainZaman.saat` = `SKOyunSaati.ortak.trainSaat`.
  W4 TRAIN DIŞI DOKUNULMAZ — `trainSaat` kodda yalnız `SKOyunSaati.swift` + `SKTurDurumu.swift`te; seri/deneme
     (`SKIlerlemeServisi` · `SKUstBar` · `SKDenemeToreni`) ofsetli `saat`i okumaya devam eder.
  D  DAVRANIŞ (swiftc) — gerçek `SKSaat.swift` + gerçek DTO + gerçek `pencereKapandi` gövdesi; ofset +1 sa / −1 sa /
     0 / alan yok, cihaz saati sapık: geri sayım = `sonKararMs − (epochMs − saatOfsetMs)`; kapı `sonKararMs − 1`de
     açık, `sonKararMs`de kapalı; alan yokken sonuç ofset 0 ile aynı; ofsetli `epochMs` okunsaydı ±1 sa'te kapı
     yanlış ms'de kapanırdı (vaka ayırt edici).
  V  VAKUM — okunamayan dosya / çıkarılamayan gövde = 🔴.

Koşum: python3 tools/numbers/x500_train_duvar_saati_guard.py · Mutasyon: `x500_train_duvar_saati_mutasyon.py`.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X500_KOK") or Path(__file__).resolve().parents[2])
U = KOK / "CryptoHighway"
KURAL = U / "SK/Sunum/SKSunumKurali.swift"
OYUN = U / "SK/Sunum/SKOyunSaati.swift"
TUR = U / "SK/Train/SKTurDurumu.swift"
CAGRI = U / "SK/Train/Kalip/SKKalipCagri.swift"
SAAT = U / "SK/Cekirdek/SKSaat.swift"
VURUS = U / "SK/Cekirdek/SKUyanisVuruslari.swift"
TRAIN_DISI = ["SK/Servis/SKIlerlemeServisi.swift", "SK/Kabuk/SKUstBar.swift", "SK/Rehber/SKDenemeToreni.swift"]

E = 1_795_657_645_666          # canlı yerel `/sk/time` epochMs (11-26)
SAPMA = 12_345                 # cihaz saati sunucudan ileri (ms)
PENCERE = 30_000               # sonKararMs = duvar + 30 sn
SAAT_MS = 3_600_000
# (ad, JSON'daki saatOfsetMs: int | None = alan yok)
VAKALAR = [("ofset +1 sa", SAAT_MS), ("ofset -1 sa", -SAAT_MS), ("ofset 0", 0), ("alan yok", None)]


def govde(s: str, imza: str) -> str:
    i = s.find(imza)
    if i < 0:
        return ""
    j = s.find("{", i + len(imza) - 1)
    d = 0
    for k in range(j, len(s)):
        d += {"{": 1, "}": -1}.get(s[k], 0)
        if d == 0:
            return s[i:k + 1]
    return ""


def kodsuz_yorum(s: str) -> str:
    return "\n".join(l.split("//", 1)[0] for l in s.splitlines())


def tek(s: str) -> str:
    return re.sub(r"\s+", " ", s)


def davranis(dto: str, kapi: str, hata: list[str]) -> int:
    satirlar = []
    for ad, o in VAKALAR:
        js = f'{{"iso":"2026-11-26T01:47:25.666Z","epochMs":{E}' + ("" if o is None else f',"saatOfsetMs":{o}') + "}"
        satirlar.append(f'    ("{ad}", #"{js}"#, {0 if o is None else o})')
    ana = (
        "import Foundation\n" + dto + "\nenum Kapi {\n" + kapi + "\n}\n"
        "func an(_ ms: Int64) -> Date { Date(timeIntervalSince1970: TimeInterval(ms) / 1000) }\n"
        f"let E: Int64 = {E}, SAPMA: Int64 = {SAPMA}, PENCERE: Int64 = {PENCERE}\n"
        "let vakalar: [(String, String, Int64)] = [\n" + ",\n".join(satirlar) + "\n]\n"
        "var kotu = 0, sayi = 0\n"
        "func bekle(_ k: Bool, _ m: String) { sayi += 1; if !k { kotu += 1; print(m) } }\n"
        "var sonuclar: [String: Int64] = [:]\n"
        "for (ad, js, o) in vakalar {\n"
        "    let dto = try! JSONDecoder().decode(SKSunucuZamaniDTO.self, from: Data(js.utf8))\n"
        "    let cihaz = E + 7 + SAPMA   // cevap anında cihaz (rtt 14 → yarısı 7)\n"
        "    var ofsetli = SKSaat(); ofsetli.hizala(sunucuEpochMs: dto.epochMs, cihazEpochMs: cihaz, gidisDonusMs: 14)\n"
        "    var train = SKSaat(); train.hizala(sunucuEpochMs: dto.duvarEpochMs, cihazEpochMs: cihaz, gidisDonusMs: 14)\n"
        "    let duvar = E - o\n"
        "    let sonKararMs = duvar + 7 + PENCERE\n"
        "    let simdi = train.simdiEpochMs(cihazEpochMs: cihaz)\n"
        "    bekle(simdi == duvar + 7, \"\\(ad): simdi \\(simdi) != duvar \\(duvar + 7)\")\n"
        "    bekle(sonKararMs - simdi == PENCERE, \"\\(ad): geri sayım \\(sonKararMs - simdi) != \\(PENCERE)\")\n"
        "    bekle(ofsetli.simdiEpochMs(cihazEpochMs: cihaz) == E + 7, \"\\(ad): Train dışı saat ofsetli epochMs değil\")\n"
        "    let acik = cihaz + PENCERE - 1, kapali = cihaz + PENCERE\n"
        "    bekle(!Kapi.pencereKapandi(bitis: an(sonKararMs), simdi: an(train.simdiEpochMs(cihazEpochMs: acik))),\n"
        "          \"\\(ad): kapı sonKararMs-1'de kapalı\")\n"
        "    bekle(Kapi.pencereKapandi(bitis: an(sonKararMs), simdi: an(train.simdiEpochMs(cihazEpochMs: kapali))),\n"
        "          \"\\(ad): kapı sonKararMs'de açık\")\n"
        "    if o != 0 {   // ayırt edici: ofsetli epochMs ile kapı yanlış ms'de karar verirdi\n"
        "        let yanlis = Kapi.pencereKapandi(bitis: an(sonKararMs), simdi: an(ofsetli.simdiEpochMs(cihazEpochMs: o > 0 ? acik : kapali)))\n"
        "        bekle(yanlis == (o > 0), \"\\(ad): vaka ofsetli saati ayırt etmiyor\")\n"
        "    }\n"
        "    sonuclar[ad] = sonKararMs - simdi\n"
        "}\n"
        "bekle(sonuclar[\"alan yok\"] == sonuclar[\"ofset 0\"], \"alan yokken davranış ofset 0'dan farklı\")\n"
        "print(\"SAYI \\(sayi) KOTU \\(kotu)\")\nexit(kotu == 0 ? 0 : 1)\n")
    env = dict(os.environ, DEVELOPER_DIR=os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer"))
    with tempfile.TemporaryDirectory() as g:
        kaynak, ikili = Path(g) / "main.swift", Path(g) / "duvar"
        kaynak.write_text(ana, encoding="utf-8")
        try:
            c = subprocess.run(["xcrun", "swiftc", "-o", str(ikili), str(SAAT), str(VURUS), str(kaynak)], env=env,
                               capture_output=True, text=True, timeout=180)
            if c.returncode != 0:
                hata.append("D swiftc derlemedi: " + c.stderr.strip()[-400:])
                return 0
            k = subprocess.run([str(ikili)], capture_output=True, text=True, timeout=60)
            if k.returncode != 0:
                hata.append("D davranış yanlış: " + k.stdout.strip().replace("\n", " · ")[-400:])
                return 0
            m = re.search(r"SAYI (\d+) KOTU 0", k.stdout)
            return int(m.group(1)) if m else 0
        except (OSError, subprocess.TimeoutExpired) as e:
            hata.append(f"D swiftc koşmadı: {e}")
            return 0


def main() -> int:
    hata: list[str] = []
    try:
        kural, oyun, tur, cagri = (p.read_text(encoding="utf-8") for p in (KURAL, OYUN, TUR, CAGRI))
    except OSError as e:
        print(f"🔴 V okunamadı: {e}")
        return 1

    dto = govde(kural, "struct SKSunucuZamaniDTO: Decodable, Equatable {")
    if not dto:
        hata.append("V `SKSunucuZamaniDTO` yok")
    else:
        dk = tek(kodsuz_yorum(dto))
        if "let saatOfsetMs: Int64?" not in dk:
            hata.append("W1 `saatOfsetMs` opsiyonel `Int64?` değil (eski sunucu alanı göndermez)")
        if "var duvarEpochMs: Int64 { epochMs - (saatOfsetMs ?? 0) }" not in dk:
            hata.append("W1 `duvarEpochMs` = `epochMs - (saatOfsetMs ?? 0)` değil")

    hz = tek(kodsuz_yorum(govde(oyun, "func hizala() async {")))
    if not hz:
        hata.append("V `SKOyunSaati.hizala` yok")
    else:
        if "let cihaz = kaynak.cihazEpochMs" not in hz:
            hata.append("W2 iki saat aynı cihaz anıyla hizalanmıyor (`let cihaz = kaynak.cihazEpochMs`)")
        if "saat.hizala(sunucuEpochMs: cevap.epochMs, cihazEpochMs: cihaz, gidisDonusMs: rtt)" not in hz:
            hata.append("W2 ofsetli `saat` `cevap.epochMs` ile hizalanmıyor (Train dışı yüzeyler)")
        if "trainSaat.hizala(sunucuEpochMs: cevap.duvarEpochMs, cihazEpochMs: cihaz, gidisDonusMs: rtt)" not in hz:
            hata.append("W2 `trainSaat` duvar anıyla (`cevap.duvarEpochMs`) hizalanmıyor")
    if "private(set) var trainSaat = SKSaat()" not in oyun:
        hata.append("W2 `SKOyunSaati.trainSaat` yok")

    z = govde(tur, "enum SKTrainZaman {")
    if "@MainActor static var saat: SKSaat { SKOyunSaati.ortak.trainSaat }" not in z:
        hata.append("W3 `SKTrainZaman.saat` `SKOyunSaati.ortak.trainSaat` değil (Train ofsetli epochMs okur)")

    okunan = 0
    for f in (U / "SK").rglob("*.swift"):
        okunan += 1
        rel = f.relative_to(U).as_posix()
        if rel in ("SK/Sunum/SKOyunSaati.swift", "SK/Train/SKTurDurumu.swift"):
            continue
        if "trainSaat" in kodsuz_yorum(f.read_text(encoding="utf-8", errors="replace")):
            hata.append(f"W4 {rel} `trainSaat` okuyor (Train dışı yüzey ofsetli `epochMs` ile kalır; Train `SKTrainZaman`dan)")
    if okunan < 100:
        hata.append(f"V SK ağacı az okundu ({okunan})")
    for rel in TRAIN_DISI:
        try:
            k = kodsuz_yorum((U / rel).read_text(encoding="utf-8"))
        except OSError as e:
            hata.append(f"V {rel} okunamadı: {e}")
            continue
        if "SKOyunSaati.ortak.saat" not in k and "SKOyunSaati.ortak.simdiEpochMs" not in k:
            hata.append(f"W4 {rel} artık ofsetli oyun saatini okumuyor (Train dışı yüzeye dokunulmaz)")

    kapi = govde(cagri, "static func pencereKapandi(bitis: Date?, simdi: Date) -> Bool {")
    vaka = 0
    if not kapi or not dto:
        hata.append("V `pencereKapandi` / DTO gövdesi çıkarılamadı")
    elif not hata:
        vaka = davranis(dto, kapi, hata)

    if hata:
        print("🔴 x500_train_duvar_saati_guard")
        for h in hata:
            print("   " + h)
        return 1
    print(f"✅ x500_train_duvar_saati_guard — W1 saatOfsetMs Int64? + duvarEpochMs · W2 trainSaat duvar anıyla, saat "
          f"epochMs ile · W3 SKTrainZaman.saat = trainSaat · W4 Train dışı {len(TRAIN_DISI)} yüzey ofsetli saatte · "
          f"D swiftc {len(VAKALAR)} vaka / {vaka} iddia (±1 sa · 0 · alan yok; geri sayım = sonKararMs − duvar, kapı sonKararMs'de)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

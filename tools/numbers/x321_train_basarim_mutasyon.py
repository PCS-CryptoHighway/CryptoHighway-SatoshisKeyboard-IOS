#!/usr/bin/env python3
"""X321 AJAN T — mutasyon koşusu (2026-11-16) · tools/numbers/x321_train_basarim_guard.py

`CryptoHighway/SK/Train`in GEÇİCİ kopyası bozulur; nöbet `SK_X321_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x321_train_basarim_guard.py"
T = "CryptoHighway/SK/Train/"
ISK, YOL, KOKU, LIS, OYN = (T + "SKTrainIskelet.swift", T + "SKYollar.swift", T + "SKTrainKoku.swift",
                            T + "SKDersListesi.swift", T + "SKDersOynatici.swift")

MUTANTLAR = [
    ("Y1 sınır hâl sormadan düşürür", ISK, "if !Task.isCancelled, halaSoruluyor() { cevrimdisi() }",
     "if !Task.isCancelled { cevrimdisi() }", "Y"),
    ("Y2 sınır beklemez (anında OFFLINE)", ISK, "            try? await Task.sleep(for: .milliseconds(SKTerminalTazelik.baglanmaMs))\n", "", "Y"),
    ("Y3 sınır başka süre bekler", ISK, ".milliseconds(SKTerminalTazelik.baglanmaMs)", ".milliseconds(5_000)", "Y"),
    ("R1 Patikalar sınırsız (eski hâl)", YOL,
     "        let sinir = SKTrainBaglanmaSiniri.kur({ [weak self] in self?.durum == .soruluyor }, { [weak self] in self?.durum = .offline })\n",
     "        let sinir = Task<Void, Never> {}\n", "R"),
    ("R2 Train kökü iptalde sınırı keser", KOKU,
     "        let sinir = SKTrainBaglanmaSiniri.kur({ [weak self] in self?.durum == .soruluyor }, { [weak self] in self?.durum = .offline })\n        do {\n",
     "        let sinir = SKTrainBaglanmaSiniri.kur({ [weak self] in self?.durum == .soruluyor }, { [weak self] in self?.durum = .offline })\n        defer { sinir.cancel() }\n        do {\n", "R"),
    ("R3 liste her durumda iptal eder", LIS, "defer { if durum != .soruluyor { sinir.cancel() } }", "defer { sinir.cancel() }", "R"),
    ("R4 oynatıcı sınırı yanlış hâle yazar", OYN, "{ [weak self] in self?.yukleme = .offline }", "{ [weak self] in self?.yukleme = .bos }", "R"),
    ("R5 iskelet yoklaması sınırsız", ISK,
     "        let sinir = SKTrainBaglanmaSiniri.kur({ [weak self] in self?.durum == .soruluyor }, { [weak self] in self?.durum = .offline })\n",
     "        let sinir = Task<Void, Never> {}\n", "R"),
    ("R6 Patikalar iptal denetiminden önce keser", YOL, "        let s = await sonuc()\n        // X133",
     "        let s = await sonuc()\n        if durum != .soruluyor { sinir.cancel() }\n        // X133", "R"),
    ("O1 Patikalar başka uçtan", YOL, "SKTrainVeri(getir: { try await SKTrainServisi.ortak.yollar() }",
     "SKTrainVeri(getir: { try await SKTrainServisi.ortak.ilerlemeYollari() }", "O"),
    ("D1 DEVAM dersi yazmaz (eski hâl)", KOKU, "                    SKDersListesi.devamDersi = d.id\n", "", "D"),
    ("D2 liste kimliği hiç silmez", LIS, "                Self.devamDersi = nil\n", "", "D"),
    ("D3 listede olmayan derse kayar", LIS, "if d.contains(where: { $0.id == hedef }) { kaydirHedefi = hedef }", "kaydirHedefi = hedef", "D"),
    ("D4 süzgeçli listede de okur", LIS, "if secili == nil, let hedef = Self.devamDersi {", "if let hedef = Self.devamDersi {", "D"),
    ("D5 kayma yok", LIS, "kaydirici.scrollTo(hedef, anchor: .top)", "_ = kaydirici", "D"),
    ("D6 kart kimliksiz", LIS, "\n                                .id(kart.id)", "", "D"),
    ("D7 istemci listeyi dizer", LIS, "ForEach(dersler) { kart in", "ForEach(dersler.sorted { $0.id < $1.id }) { kart in", "D"),
    ("K1 PATHS satırı kilitliyken amber dolu (eski hâl)", YOL, ".fill(kilitli ? Color.rdlSoluk : .rdlAmber)", ".fill(Color.rdlAmber)", "K"),
    ("K2 Train kökü kilitliyken amber dolu (eski hâl)", KOKU, ".fill(y.kilitli ? Color.rdlSoluk : Color.rdlAmber)", ".fill(Color.rdlAmber)", "K"),
    ("K3 kilitli rengi uydurma belirteç", YOL, ".fill(kilitli ? Color.rdlSoluk : .rdlAmber)", ".fill(kilitli ? Color.rdlMetin.opacity(0.3) : .rdlAmber)", "K"),
    ("K4 kilitliyken biten ders gizlenir", YOL, "let oran = yayindaki > 0 ?", "let oran = kilitli ? 0 : yayindaki > 0 ?", "K"),
    ("K5 kökte kilitliyken oran sıfır", KOKU, ".scaleEffect(x: y.yayindaki > 0 ?", ".scaleEffect(x: y.kilitli ? 0 : y.yayindaki > 0 ?", "K"),
    ("K6 istemci kilidi hesaplar", YOL, "kilitli: yol.kilitli)", "kilitli: yol.biten < yol.yayindaki)", "K"),
    ("K7 kilitliyken sayı gizlenir", YOL, 'Text("\\(yol.biten)/\\(yol.yayindaki)")', 'Text(yol.kilitli ? "" : "\\(yol.biten)/\\(yol.yayindaki)")', "K"),
    ("K8 koşul cümlesi düşer", YOL, "if yol.kilitli { return yol.kosul ?? SKM3KokDurumu.bos.metin }", "if yol.kilitli { return SKM3KokDurumu.bos.metin }", "K"),
    ("KONTROL yorum satırı", YOL, "        let s = await sonuc()\n        // X133",
     "        let s = await sonuc()\n        // kontrol\n        // X133", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X321_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=600)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x321-mut-") as d:
        kopya = Path(d)
        (kopya / "CryptoHighway/SK").mkdir(parents=True)
        shutil.copytree(KOK / "CryptoHighway/SK/Train", kopya / "CryptoHighway/SK/Train")
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            p = kopya / dosya
            t = p.read_text(encoding="utf-8")
            if eski not in t:
                print(f"🔴 {ad}: çapa yok ({dosya})")
                continue
            p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            k, c = kos(kopya)
            p.write_text(t, encoding="utf-8")
            son = c.splitlines()[-1][:100] if c else ""
            if beklenen is None:
                ok = k == 0
            else:
                ok = k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines())
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())

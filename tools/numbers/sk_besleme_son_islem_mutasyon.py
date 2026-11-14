#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""SON İŞLEM ≠ OFFLINE · nöbetin MUTASYON SINAVI (X135, 2026-11-13).

Her mutasyon kendi yasasını kırar ve DOĞRU yasada kırmızı yanmalı; iki kontrol
yeşil kalır. Girdiler depo DIŞINDA geçici sahneye kopyalanır, nöbete `SK_X135_*`
örtüleriyle gösterilir; canlı dosyalara yazılmaz (sha önce/sonra basılır).
Çekirdek mutasyonlarını nöbet derler; "DERLENMEDI" basan mutasyon GEÇERSİZ sayılır.
Bu betik nöbet keşfi desenini taşımaz (giriş `raise SystemExit`).

Kullanım: python3 tools/numbers/sk_besleme_son_islem_mutasyon.py
"""
from __future__ import annotations

import hashlib
import os
import shutil
import subprocess
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_besleme_son_islem_guard.py"
DOSYALAR = {
    "CEKIRDEK": "CryptoHighway/SK/Cekirdek/SKTerminalTazelik.swift",
    "SINAV": "tools/besleme/son_islem_sinav.swift",
    "BESLEME": "CryptoHighway/SK/Terminal/SKTerminalBesleme.swift",
    "GRAFIK": "CryptoHighway/SK/Terminal/SKFiyatGrafigi.swift",
    "ROZET": "CryptoHighway/SK/Bilesen/SKCanliRozeti.swift",
    "KOKU": "CryptoHighway/SK/Terminal/SKTerminalKoku.swift",
    "EN": "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "TR": "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}

# (ad, beklenen: "Yn" ya da "YESIL", dosya, eski, yeni)
MUTASYONLAR = [
    ("M1 sessiz sembol yine OFFLINE (eski kural)", "Y1", "CEKIRDEK",
     "            return akis ? .sonIslem : .cevrimdisi\n", "            return .cevrimdisi\n"),
    ("M2 akış sınırı 5000 canlı değil", "Y1", "CEKIRDEK", "return y <= tazeMs", "return y < tazeMs"),
    ("M3 bağlanırken eski akış canlılık sayılır", "Y1", "CEKIRDEK",
     "let akis = soketBagli && akisCanli(", "let akis = akisCanli("),
    ("M4 soket kapalıyken taze tik LIVE", "Y1", "CEKIRDEK",
     "guard adresVar, soketBagli || soketBaglaniyor else", "guard adresVar else"),
    ("M5 8 s dolunca akış canlıyken OFFLINE", "Y1", "CEKIRDEK",
     "baglanmaDoldu(gecenMs: g) { return akis ? .sonIslem : .cevrimdisi }",
     "baglanmaDoldu(gecenMs: g) { return .cevrimdisi }"),
    ("M6 okuyucu akış yaşını geçirmiyor", "Y2", "BESLEME",
     "akisYasiMs: SKTerminalBeslemeSaati.ortak.akisYasiMs(simdi: simdi),", "akisYasiMs: nil,"),
    ("M7 saat akış nabzını yazmıyor", "Y2", "BESLEME",
     "MainActor.assumeIsolated { self?.sonAkisMesaji = simdi }", "MainActor.assumeIsolated { _ = simdi }"),
    ("M8 grafik katmanı sessiz sembolde OFFLINE satırı", "Y3", "GRAFIK",
     # X249: `.sonIslem` dalı yalnız mum varken girilir; grafiğin noktası tikten sonra (başlığın sırası).
     "if let n = SKGrafikSonNokta.ortak.oku(sembol) { return SKGrafikSonNokta.baslikSatiri(n) }",
     "if let n = SKGrafikSonNokta.ortak.oku(sembol) { return SKGrafikSonNokta.cevrimdisiSatiri(n) }"),
    ("M9 grafik sessiz sembolde solar", "Y3", "GRAFIK",
     ".onChange(of: durum == .cevrimdisi, initial: true)",
     ".onChange(of: durum == .cevrimdisi || durum == .sonIslem, initial: true)"),
    ("M10 rozet sessiz sembolde OFFLINE der", "Y4", "ROZET",
     'Text(AppLocale.t("terminal.price.lastKnown", value: "LAST TRADE"))',
     'Text(AppLocale.t("sk.rozet.cevrimdisi", value: "OFFLINE"))'),
    ("M11 başlık sessiz sembolde OFFLINE iz kodu", "Y5", "KOKU",
     '                            SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.sonGorulenKisa", yasMs / 1000))\n',
     '                            SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.sonGorulenKisa", yasMs / 1000))\n'
     '                            SKIzKodu("FK6JTC1W")\n'),
    ("M12 EN başlık sözü OFFLINE'a döner", "Y6", "EN",
     '"sk.terminal.sonGorulenOnce" = "last seen', '"sk.terminal.sonGorulenOnce" = "OFFLINE · last seen'),
    ("M13 TR rozet sözü değişir", "Y6", "TR",
     '"terminal.price.lastKnown" = "SON İŞLEM";', '"terminal.price.lastKnown" = "SON BİLİNEN";'),
    ("K1 kontrol: yorum eklenir", "YESIL", "CEKIRDEK",
     "    /// Terminal okumasının dört hâli", "    // kontrol yorumu\n    /// Terminal okumasının dört hâli"),
    ("K2 kontrol: rozet yorumu", "YESIL", "ROZET",
     "        case .sonIslem:\n", "        case .sonIslem:\n            // kontrol\n"),
]


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()[:16]


def kos(env_ek: dict[str, str]) -> tuple[int, str]:
    env = dict(os.environ, **env_ek)
    p = subprocess.run(["python3", str(NOBET)], capture_output=True, text=True, env=env, cwd=KOK)
    return p.returncode, p.stdout + p.stderr


def main() -> int:
    canli = {ad: KOK / yol for ad, yol in DOSYALAR.items()}
    once = {ad: sha(p) for ad, p in canli.items()}
    sahne = Path(tempfile.mkdtemp(prefix="sk-x135-sahne-"))
    gecen = 0
    try:
        for ad, beklenen, hedef, eski, yeni in MUTASYONLAR:
            env = {}
            for a, p in canli.items():
                kopya = sahne / ad.split()[0] / f"{a}-{Path(DOSYALAR[a]).name}"
                kopya.parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(p, kopya)
                env[f"SK_X135_{a}"] = str(kopya)
            k = Path(env[f"SK_X135_{hedef}"])
            metin = k.read_text(encoding="utf-8")
            if metin.count(eski) != 1:
                print(f"⚠ {ad}: çapa {metin.count(eski)} kez — GEÇERSİZ")
                continue
            k.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            kod, cikti = kos(env)
            if "DERLENMEDI" in cikti:
                print(f"⚠ {ad}: DERLENMEDI — GEÇERSİZ")
                continue
            if beklenen == "YESIL":
                tuttu = kod == 0
            else:
                tuttu = kod != 0 and f"· {beklenen} " in cikti
            gecen += tuttu
            ilk = next((s.strip() for s in cikti.splitlines() if s.strip().startswith("·")), cikti.strip()[:120])
            print(f"{'✅' if tuttu else '❌'} {ad} → beklenen {beklenen} · {ilk}")
    finally:
        shutil.rmtree(sahne, ignore_errors=True)
    sonra = {ad: sha(p) for ad, p in canli.items()}
    print(f"canlı dosyalar değişmedi: {once == sonra}")
    print(f"KARNE {gecen}/{len(MUTASYONLAR)}")
    return 0 if gecen == len(MUTASYONLAR) and once == sonra else 1


raise SystemExit(main())

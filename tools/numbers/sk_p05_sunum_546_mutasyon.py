#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — Brif 546 (R3 I4 · P05 görsel çekirdeği) nöbeti gerçekten görüyor mu

Her mutant bir kuralı bozar (iz nokta seçimi · ölçer eşiği rengi · tekrar başlangıcı · rozet tablosu · kilit ·
sözlük · kablo); `sk_p05_sunum_546_guard` onunla ölmek zorundadır (çıkış 1). Kaynak ağacın GEÇİCİ kopyası
(`sk_train_mutasyon.kopya`) bozulur, nöbet `SK_TRAIN_KOK=<kopya>` ile koşar. Depoya YAZILMAZ.
(Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
"""
from __future__ import annotations

import os
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from sk_train_mutasyon import kopya  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_p05_sunum_546_guard.py"
PAR = "CryptoHighway/SK/Train/SKP05Parcalari.swift"
TPS = "CryptoHighway/SK/Train/Kalip/SKKalipTpSlTur.swift"
PIY = "CryptoHighway/SK/Servis/SKPiyasaServisi.swift"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"

MUTANTLAR = [
    # ── iz nokta seçimi ──
    ("M1 karar varken NOW (YOU yerine)", PAR, "        if let dec {\n", "        if let dec, now == nil {\n"),
    ("M2 iz payı yok", PAR, "dec ?? 0) * izPayi", "dec ?? 0)"),
    ("M3 statik iz PEAK yok", PAR, "        i.append(IzIsareti(tur: .zirve, konum: 1, etiket: .yok))\n", ""),
    ("M4 NOW ATR etiketi uydurma (FLAG'in sayısı)", PAR, "etiket: simdiAtr.map(IzEtiketi.atr) ?? .yok", "etiket: isaretteAtr.map(IzEtiketi.atr) ?? .yok"),
    # ── ölçer ──
    ("M5 eşik rengi istemcinin oranından", PAR, "rol: r.esikteMi ? .amber : .veri", "rol: r.oran >= olcerTavani ? .amber : .veri"),
    ("M6 ölçer 1,5 ölçeği yok", PAR, "r.oran / olcerTavani", "r.oran"),
    ("M7 OFFLINE ölçer sıfır gösterir", PAR, "dolgu: nil, rol: .veri, hareketAtr: nil", "dolgu: 0, rol: .veri, hareketAtr: 0"),
    # ── tekrar ──
    ("M8 tekrar başlangıcı 4 mum önce değil", PAR, " - replayOnMum * aralikMs", ""),
    ("M9 son kapanmış mum sınırı yok", PAR, "let s = max(0, min(bas, sonKapanmis))", "let s = max(0, bas)"),
    ("M10 limit tavanı yok", PAR, "min(klineTavani, max(1, n))", "max(1, n)"),
    # Çapa 4xx satırından (554, 3326dbe4) sonra: 503 dalı ayrı satır.
    ("M11 503 OFFLINE sayılır", PAR, "            if durum == 503 { return .mumYok }\n", ""),
    ("M12 çıkış zararı pass'te de", PAR, 'guard mode == "enter", let netYon else { return .veri }', "guard let netYon else { return .veri }"),
    ("M13 tekrar startTime göndermez", PAR, "limit: istek.limit, baslangicMs: istek.baslangicMs)", "limit: istek.limit)"),
    ("M14 tekrar çıkış sonrası mumu tutar", PAR, "acilisMs <= exitT }", "acilisMs <= exitT + 1e12 }"),
    # ── rozet / tuş tablosu ──
    ("M15 rozet pozisyon LET GO", PAR, "case .pozisyon?: return .islemde", "case .pozisyon?: return .birakildi"),
    ("M16 rozet OFFLINE önce değil", PAR, "        guard seferAcik else { return .yok }\n        if cevrimdisi { return .cevrimdisi }\n",
     "        guard seferAcik else { return .yok }\n"),
    ("M17 bırakış tuşu ENDS IN", PAR, "case .birak?: return .geriGosterim(bitisMs)", "case .birak?: return .bitis(bitisMs)"),
    ("M18 OFFLINE süren turda ölçere bakar", PAR, "faz == nil ? !olcerVar : !canliVar", "!olcerVar"),
    # ── kablo ──
    ("M19 karar tuşu OFFLINE'da açık", TPS, "isaretSatirlari(t, i, kilitli: h.cevrimdisi)", "isaretSatirlari(t, i, kilitli: false)"),
    ("M20 P01 kartı P05 parçası çağırır", TPS, "                    onizlemeSatirlari(izgara)\n",
     "                    onizlemeSatirlari(izgara)\n                    SKP05Olcerleri(olcerler: [], aralik: nil)\n"),
    ("M21 karakter satırı cümle varken de", TPS, '((baglam.sefer.karne ?? baglam.sefer.araKarne)?["cumle"]?.dizi ?? []).isEmpty', "true"),
    ("M30 boş tekrar hâli yok (pilot :630)", TPS, "        } else if baglam.sefer.durum == .acik {\n            SKP05TekrarBos()\n", ""),
    ("M22 klines startTime hep gönderir", PIY,
     'if let baslangicMs { sorgu.append(URLQueryItem(name: "startTime", value: String(baslangicMs))) }',
     'sorgu.append(URLQueryItem(name: "startTime", value: String(baslangicMs ?? 0)))'),
    ("M23 TR anahtarı düştü", TR, '"sk.train.p05.rozet.sakin" = "SAKİN";\n', ""),
    ("M24 tekrar LWC açar", PAR, "        if !mumlar.isEmpty {\n            SKP05TekrarGrafigi(",
     "        if !mumlar.isEmpty {\n            let _ = TradingChart(candles: [], symbol: "", interval: "")\n            SKP05TekrarGrafigi("),
    ("M25 karar dikeyi noktasız", PAR, "rol: .veri, noktaFiyati: iz.decP)", "rol: .veri)"),
    ("M26 dikey mum açılışına oturmaz", "CryptoHighway/SK/Train/SKTrainGrafigi+Dikey.swift",
     "let acilis = (d.zamanSn / d.aralikSn).rounded(.down) * d.aralikSn", "let acilis = d.zamanSn"),
    ("M27 iz ölçeği tepeyi yok sayar (D1)", PAR, "max(fl, tepe ?? now ?? 0, now ?? 0, dec ?? 0)", "max(fl, now ?? 0, dec ?? 0)"),
    # 546-d1 K-b: M28 davranış mutantı — P05 ölçeri geçiş istemez / bileşen geçiş parametresini yok sayar.
    ("M28 ölçer geçişi canlı (K2)", PAR, "esik: SKP05Sunum.esikIsareti, gecis: nil)", "esik: SKP05Sunum.esikIsareti)"),
    ("M28b bileşen geçiş parametresini yok sayar (K-b)", "CryptoHighway/SK/Bilesen/SKOlcekCubugu.swift",
     ".animation(RDLMotion.honest(gecis), value: o)", ".animation(RDLMotion.honest(RDLMotion.state), value: o)"),
    # 546-d1 K-a: bayat enIyiP'de canlı fiyat ölçekten düşerse NOW tavana yapışır.
    ("M32 ölçek canlı fiyatı düşürür (K-a)", PAR, "max(fl, tepe ?? now ?? 0, now ?? 0, dec ?? 0)", "max(fl, tepe ?? now ?? 0, dec ?? 0)"),
    ("M29 dikey boyutta bayat (K1)", "CryptoHighway/SK/Train/SKTrainGrafigi+Dikey.swift",
     "            DispatchQueue.main.async { Task { await olc() } }\n", ""),
    ("M31 iz.enIyiP yanlış adla okunur (542-c)", "CryptoHighway/SK/Train/SKTrainModelleri.swift",
     'enIyiP = h["enIyiP"].sayi', 'enIyiP = h["enIyi"].sayi'),
    ("X198-a çıkış noktası «$0.00» net'te veri (eski kural)", PAR, "return netYon < 0 ? .zarar : (netYon == 0 ? .soluk : .veri)",
     "return netYon < 0 ? .zarar : .veri"),
]


def kos(td: Path) -> int:
    env = {**os.environ, "SK_TRAIN_KOK": str(td)}
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env).returncode


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        kopya(td)
        r = kos(td)
        print(f"{'✅' if r == 0 else '🔴'} kontrol (bozulmamış kopya) → çıkış {r}")
        kotu += r != 0
        for ad, dosya, eski, yeni in MUTANTLAR:
            p = td / dosya
            asil = p.read_text(encoding="utf-8")
            if asil.count(eski) != 1:
                print(f"🔴 {ad}: ÇAPA {asil.count(eski)} (1 olmalı)")
                kotu += 1
                continue
            try:
                p.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
                r = kos(td)
            finally:
                p.write_text(asil, encoding="utf-8")
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {len(MUTANTLAR) + 1 - kotu}/{len(MUTANTLAR) + 1}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())

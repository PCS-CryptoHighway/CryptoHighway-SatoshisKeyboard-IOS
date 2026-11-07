#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — Brif 547 (R3 I5 · P01 görsel çekirdeği) nöbeti gerçekten görüyor mu

Her mutant bir kuralı bozar (iz renk tablosu · açık tur nabız kapısı · tuş metin seçimi · geçen süre
yuvarlaması · bilet ölçeği · kablo · sözlük); `sk_p01_sunum_547_guard` onunla ölmek zorundadır (çıkış 1).
Kaynak ağacın GEÇİCİ kopyası (`sk_train_mutasyon.kopya`) bozulur, nöbet `SK_TRAIN_KOK=<kopya>` ile koşar.
Depoya YAZILMAZ. (Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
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
NOBET = KOK / "tools/numbers/sk_p01_sunum_547_guard.py"
PAR = "CryptoHighway/SK/Train/SKP01Parcalari.swift"
TPS = "CryptoHighway/SK/Train/Kalip/SKKalipTpSlTur.swift"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
ROZ = "CryptoHighway/SK/Bilesen/SKCanliRozeti.swift"
ES = "                    AmbientNabizEsi(surucu: \"train.oynatici.nabiz\", period: SKCanliRozeti.trainNabizPeriyodu, renk: .rdlVeri,\n"

MUTANTLAR = [
    # ── iz renk tablosu ──
    ("M1 net 0 kazanç sayılır", PAR, "kapananNetler[i] > 0 ? .kazanc : .kayip", "kapananNetler[i] >= 0 ? .kazanc : .kayip"),
    ("M2 açık tur her boş yerde", PAR, "acikVar && i == kapananNetler.count", "acikVar"),
    ("M3 açık tur dolgusu %30 değil", PAR, "static let acikDolgu = 0.3", "static let acikDolgu = 1.0"),
    ("M4 kayıp veri rengi", PAR, "case .kayip: return IzGorunumu(dolgu: .zarar, dolguOpakligi: 1, cerceve: .zarar)",
     "case .kayip: return IzGorunumu(dolgu: .veri, dolguOpakligi: 1, cerceve: .veri)"),
    ("M5 boş daire çerçevesiz", PAR, "dolguOpakligi: 0, cerceve: .cizgi)", "dolguOpakligi: 0, cerceve: .soluk)"),
    # ── açık daire LIVE rozetinin eşi: tek sürücü, ortak periyot (547-b) ──
    ("M6 eş yerine ikinci AmbientBreath", PAR, ES,
     '                    AmbientBreath(screenKey: "train.p01.iz.nabiz", period: 1.4) { f in daire(iz).opacity(f) }\n' + ES),
    ("M7 eş kendi sürücüsünü kurar (ikinci AmbientGate)", PAR, ES,
     '                    AmbientNabiz(screenKey: "train.p01.iz.nabiz", period: 1.4, renk: .rdlVeri)\n' + ES),
    ("M8 eş rozetten farklı periyotta", PAR, ES, ES.replace("SKCanliRozeti.trainNabizPeriyodu", "SKCanliRozeti.nabizPeriyodu")),
    ("M9 nabız dibi pilot dışı", PAR, "static let nabizEnAz = 0.25", "static let nabizEnAz = 0.5"),
    ("M10 Train periyodu pilot dışı", ROZ, "static let trainNabizPeriyodu: Double = 1.4", "static let trainNabizPeriyodu: Double = 2.0"),
    ("M11 eş her dairede", PAR, "                if iz == .acik {\n", "                if true {\n"),
    ("M34 eş sürekli kare saatiyle", PAR, ES, "                    TimelineView(.animation) { _ in EmptyView() }\n" + ES),
    ("M36 açık daire repeatForever (iniş Z2 — eski M9)", PAR, "                    daire(iz)\n",
     "                    daire(iz).animation(.easeInOut(duration: 1.4).repeatForever(), value: iz)\n"),
    ("M37 açık daire hareket kapılı opaklık (iniş Z2 — eski M11)", PAR, "                    daire(iz)\n",
     "                    daire(iz).opacity(EffectsSettings.motionOn ? 0.6 : 1)\n"),
    ("M35 eş pilot dibini yok sayar", PAR, "cizgi: 1, dip: SKP01Sunum.nabizEnAz)", "cizgi: 1, dip: 0.5)"),
    # ── bilet ──
    ("M12 fiyat işareti kırpılmaz", PAR, "min(1, max(0, ($0 - sl) / w))", "($0 - sl) / w"),
    ("M13 SL<giriş<TP denetimi yok", PAR, "sl < giris, giris < tp", "tp != sl"),
    ("M14 kapanan bilet çıkışsız", TPS, 'fiyat: s["cikis"]?.sayi)', "fiyat: nil)"),
    # ── tuş metin seçimi ──
    ("M15 kapalı seferde açık tur gizlenir", PAR,
     "        if acikTur { return .acik(sira, girisMs: girisMs) }\n        if !seferAcik { return .seferBitti }\n",
     "        if !seferAcik { return .seferBitti }\n        if acikTur { return .acik(sira, girisMs: girisMs) }\n"),
    ("M16 hedef dolunca bitti yok", PAR, "        if let h = hedefTur, bitenTur >= h { return .seferBitti }\n", ""),
    ("M17 bekleniyor OFFLINE", PAR, "case .bekleniyor: return .baglaniyor", "case .bekleniyor: return .cevrimdisi"),
    ("M18 429 OFFLINE", PAR, "case .fiyatYok, .ulasilamadi: return .cevrimdisi", "case .fiyatYok, .ulasilamadi, .sinirli: return .cevrimdisi"),
    ("M19 sıra bitenTur + 1 değil", PAR, "let sira = bitenTur + 1", "let sira = bitenTur"),
    ("M20 kapalı tuş basılır", PAR, "if case .baslat = self { return true } else { return false }", "true"),
    ("M21 kalıcı hata başlatır", PAR, "case .kalici: return .kapali(sira)", "case .kalici: return .baslat(sira)"),
    # ── geçen süre ──
    ("M22 geçen süre yukarı yuvarlanır", PAR, "return Int(s.rounded(.down))", "return Int(s.rounded(.up))"),
    ("M23 geçen süre negatif", PAR, "guard s.isFinite, s > 0 else { return 0 }", "guard s.isFinite else { return 0 }"),
    # ── kablo ──
    ("M24 iz VOID turu sayar", TPS, ".filter { $0.kalip == .tpSlTur && $0.durum == .kapandi }", ".filter { $0.kalip == .tpSlTur && $0.durum.bittiMi }"),
    ("M25 büyük fiyat OFFLINE soluk değil", TPS, ".foregroundStyle(f == nil ? Color.rdlSoluk : Color.rdlMetin)", ".foregroundStyle(Color.rdlMetin)"),
    ("M26 tuş saf tabloyu yok sayar", PAR, "acik: tus.basilir && !mesgul", "acik: !mesgul"),
    ("M27 geçen süre yukarı biçimleyici", PAR, "SKM3Bicim.gecen(saniye)", "SKM3Bicim.sure(saniye)"),
    ("M28 önizleme fiyatsız başlatır", TPS, "o.canli == nil || o.atr == nil ? .fiyatYok : .canli", "o.atr == nil ? .fiyatYok : .canli"),
    ("M29 karakter satırı cümle varken de", TPS, '(baglam.sefer.karne ?? baglam.sefer.araKarne)?["cumle"]?.dizi.isEmpty ?? true,', "true,"),
    # ── tek nabız sürücüsü (543-T8 dersi) ──
    ("M31 önizleme kartın yanında", TPS, "if SKP01Onizleme.acik { SKP01Onizleme() } else { p01Karti(izgara) }",
     "if SKP01Onizleme.acik { SKP01Onizleme() }\n                p01Karti(izgara)"),
    # I-P12a: iz P01 ve P12 kartının ortak `turIziSatiri`nda (tek kurulum) — çapa yeni girintiyle.
    ("M32 iz iki kez kurulur", TPS, "            SKP01TurIzi(izler: p01Izi)\n",
     "            SKP01TurIzi(izler: p01Izi)\n            SKP01TurIzi(izler: p01Izi)\n"),
    ("M33 açık tur her boş yerde nabız (çok sürücü)", PAR, "return acikVar && i == kapananNetler.count ? .acik : .bos",
     "return acikVar ? .acik : .bos"),
    # ── sözlük ──
    ("M30 TR anahtarı düştü", TR, '"sk.train.p01.tus.bitti" = "SEFER BİTTİ";\n', ""),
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

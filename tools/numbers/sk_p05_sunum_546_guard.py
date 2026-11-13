#!/usr/bin/env python3
"""P05 GÖRSEL ÇEKİRDEK NÖBETİ — iOS Brif 546 (R3 I4 · KARAR 146 · R3-PLAN (d)/(g); orkestra 938ef051)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 P05'in ölçerleri, hareket izi, tur tekrarı, rozet ve kilitli tuş hâlleri saf sunum katmanında
 (`SKP05Parcalari.swift` › `SKP05Sunum`, P05-SAF:BAS…SON, yalnız Foundation) karar verir. Bu nöbet o
 kararları DAVRANIŞLA kanıtlar: blok swiftc'de probe ile derlenir, pilot P05-T030 kuralından ELLE yazılmış
 beklenen tabloyla birebir karşılaştırılır (emsal `sk_defter_sunum_534_guard` · `sk_train_grafik_544_guard`).

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D  DAVRANIŞ (swiftc) — ölçer (oran ÷ 1,5, eşik %66,7, eşikte amber = sunucunun `esikteMi`, null = OFFLINE
     satırı «—», SYMS sırası) · rozet (OFFLINE önce · CALM · MOVE ▲/▼ sembol · IN TRADE · LET GO · kapalı sefer
     yok) · kilitli tuş (OFFLINE · PAUSED her fazda · WAITING FOR A MOVE · ENDS IN / REPLAY IN sunucunun
     `bitisMs`i · işarette karar tuşu) · canlı iz (START 0 · FLAG · karar varsa YOU yoksa NOW, ×1,12 pay,
     kırpma, OFFLINE'da dolgu yok, ATR etiketi yalnız sunucunun sayısı) · K4 statik iz (pct/flagPct, PEAK
     1) · tekrar isteği (originT mumu − 4 mum, son kapanmış mumla sınır, limit 1000) · çıkış sonrası mum
     yok · çizgiler (START soluk kesik · IN veri düz · TP amber kesik · PASS soluk noktalı) · çıkış rolü
     (zarar yalnız girildi + net < 0) · mum konumu (pilot `xAt`) · 503/boş = «henüz mum yok».
  K  KABLO — `SKKalipTpSlTur` P05 kipi saf tabloyu çağırır (rozet · tuş · iz · ölçer · tekrar · kilit ·
     karakter satırı); P01 kartı `SKP05` adını taşımaz (547 sınırı); karar tuşları OFFLINE'da kilitli;
     tekrar `startTime`'ı istekten; tekrar dosyası WKWebView/LWC açmaz (tek WKWebView, M3-MIMARI §6); saf
     blok Foundation dışı tür taşımaz; ölçer `SKOlcekCubugu` + eşik işareti; `SKPiyasaServisi.klines`
     `startTime`ı yalnız doluysa ekler (varsayılan istek birebir).
  S  SÖZLÜK — dosyaların kullandığı her `sk.train.p05.*` anahtarı EN ve TR'de var, TR ≠ EN (yazı birimi).
  R  SUNUCU — Server `klines.schema.ts` `startTime` · `train.schema.ts` P05 ölçer satırı (`oran` ·
     `esikteMi` · `ust` · `hareketAtr`) · `tp-sl-tur.ts` `p05Kaydi` (`pct` · `flagPct` · `exitT` · `origin` ·
     `originT` · `flagT` · `decT` · `decP`) + enter `tp` · `exitP`.
  V1 VAKUM — kaynaklar okunur, blok bulunur, swiftc koşar, Server kökü çözülür; yoksa ÖLÇÜLEMEDİ (2).
Server kökü `tools/ortak/sunucu_kok` (tek kapı). Koşum: python3 tools/numbers/sk_p05_sunum_546_guard.py
Mutasyon: `sk_p05_sunum_546_mutasyon.py` (nöbet değildir).
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

KOK = Path(os.environ.get("SK_TRAIN_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
PARCA = UYG / "SK/Train/SKP05Parcalari.swift"
TPSL = UYG / "SK/Train/Kalip/SKKalipTpSlTur.swift"
PIY = UYG / "SK/Servis/SKPiyasaServisi.swift"
PROBE = Path(__file__).resolve().parent / "sk_p05_sunum_546_probe.swift"
STRINGS = {d: UYG / f"Localization/{d}.lproj/Localizable.strings" for d in ("en", "tr")}
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
YASALAR = ("D", "K", "S", "R", "V1")

IV = 900_000.0
GIRDI = {
    "olcer": [
        dict(semboller=["BTC", "ETH", "SOL"], satirlar=[["BTC", 2.1, 0.84, False, False], ["ETH", 3.0, 1.2, True, True], ["SOL", 0.5, 0.2, False, False]]),
        dict(semboller=["BTC", "ETH", "SOL"], satirlar=None),
        dict(semboller=["BTC", "ETH"], satirlar=[["BTC", 5.0, 2.0, True, True]]),
        dict(semboller=["BTC", "ETH"], satirlar=[["BTC", 2.5, 1.0, True, False], ["ETH", 2.5, 1.0, False, True]]),
    ],
    "rozet": [
        dict(acik=True, faz=None, olcer=True, canli=False, long=True, sembol="BTCUSDT"),
        dict(acik=True, faz=None, olcer=False, canli=True, long=True, sembol="BTCUSDT"),
        dict(acik=True, faz="isaret", olcer=True, canli=True, long=True, sembol="BTCUSDT"),
        dict(acik=True, faz="isaret", olcer=True, canli=False, long=True, sembol="BTCUSDT"),
        dict(acik=True, faz="pozisyon", olcer=False, canli=True, long=True, sembol="BTCUSDT"),
        dict(acik=True, faz="birak", olcer=True, canli=True, long=True, sembol="BTCUSDT"),
        dict(acik=False, faz="isaret", olcer=True, canli=True, long=True, sembol="BTCUSDT"),
        dict(acik=True, faz="isaret", olcer=True, canli=True, long=False, sembol="ETHUSDT"),
        dict(acik=True, faz="bilinmeyen", olcer=True, canli=False, long=True, sembol="BTCUSDT"),
    ],
    "tus": [
        dict(acik=True, faz=None, olcer=True, canli=False, bitisMs=None),
        dict(acik=True, faz=None, olcer=False, canli=True, bitisMs=None),
        dict(acik=True, faz="isaret", olcer=False, canli=True, bitisMs=None),
        dict(acik=True, faz="isaret", olcer=True, canli=False, bitisMs=None),
        dict(acik=True, faz="pozisyon", olcer=True, canli=True, bitisMs=1730000000000.0),
        dict(acik=True, faz="birak", olcer=True, canli=True, bitisMs=1730000000000.0),
        dict(acik=False, faz=None, olcer=True, canli=True, bitisMs=None),
        dict(acik=True, faz="pozisyon", olcer=True, canli=True, bitisMs=None),
        dict(acik=True, faz="birak", olcer=True, canli=False, bitisMs=1730000000000.0),
    ],
    "canliIz": [
        dict(long=True, origin=100.0, flagP=103.0, simdi=104.0, decP=None, isaretteAtr=1.5, simdiAtr=2.0),
        dict(long=False, origin=100.0, flagP=97.0, simdi=98.0, decP=96.0, isaretteAtr=None, simdiAtr=None),
        dict(long=True, origin=100.0, flagP=102.0, simdi=None, decP=None, isaretteAtr=None, simdiAtr=None),
        dict(long=True, origin=100.0, flagP=102.0, simdi=99.0, decP=None, isaretteAtr=None, simdiAtr=None),
        dict(long=True, origin=100.0, flagP=100.0, simdi=100.0, decP=None, isaretteAtr=None, simdiAtr=None),
        dict(long=True, origin=100.0, flagP=102.0, simdi=101.0, decP=103.0, isaretteAtr=None, simdiAtr=2.0),
        # Denetim 546 D1: ölçek hareketin tepesine (sunucunun enIyiP'si) çivili; geri çekilmede NOW sola, FLAG sabit.
        dict(long=True, origin=100.0, flagP=103.0, simdi=104.0, decP=None, enIyiP=106.0, isaretteAtr=None, simdiAtr=None),
        dict(long=True, origin=100.0, flagP=103.0, simdi=103.5, decP=None, enIyiP=106.0, isaretteAtr=None, simdiAtr=None),
        dict(long=False, origin=100.0, flagP=97.0, simdi=96.0, decP=95.0, enIyiP=94.0, isaretteAtr=None, simdiAtr=None),
        # Orkestra eki 546-d1 K-a: bayat enIyiP (now > enIyiP, dto yolu) — ölçek canlı fiyata uzar, NOW tavana yapışmaz.
        dict(long=True, origin=100.0, flagP=103.0, simdi=107.0, decP=None, enIyiP=105.0, isaretteAtr=None, simdiAtr=None),
    ],
    "statikIz": [dict(pct=45.0, flagPct=30.0), dict(pct=None, flagPct=30.0), dict(pct=120.0, flagPct=None), dict(pct=0.0, flagPct=0.0)],
    "replay": [
        [1730000000000.0, 1730007200000.0, IV, 1730010000000.0],
        [1730020000000.0, 1730020000000.0, IV, 1730010000000.0],
        [1700000000000.0, 1730000000000.0, IV, 1730010000000.0],
        [1730007200000.0, 1730000000000.0, IV, 1730010000000.0],
        [1730000000000.0, 1730007200000.0, 0.0, 1730010000000.0],
    ],
    "mumu": [[1000.0, 1000.0], [1001.0, 1000.0], [999.0, 1000.0]],
    "cizgi": [
        dict(mode="enter", origin=100.0, decP=103.0, tp=106.0),
        dict(mode="pass", origin=100.0, decP=103.0, tp=None),
        dict(mode="missed", origin=100.0, decP=None, tp=None),
        dict(mode="enter", origin=100.0, decP=None, tp=None),
        dict(mode="pass", origin=100.0, decP=None, tp=106.0),
    ],
    "cikis": [["enter", -1.0], ["enter", 1.0], ["enter", 0.0], ["pass", -1.0], ["missed", None], ["enter", None]],
    "konum": [dict(t=t, acilislar=a, aralik=900.0) for t, a in
              ((450.0, [0.0, 900.0, 1800.0]), (1800.0, [0.0, 900.0, 1800.0]), (2250.0, [0.0, 900.0, 1800.0]),
               (-5.0, [0.0, 900.0, 1800.0]), (3000.0, [0.0, 900.0, 1800.0]), (10.0, []))],
    "not": [[True, None], [False, None], [True, 503.0], [False, 500.0], [True, 429.0]],
}

B, F, N, Y, Z = "bas", "isaret", "simdi", "sen", "zirve"
BEKLENEN = {
    "esik": 0.6667,
    "olcer": [
        [["BTC", 0.56, "veri", 2.1, False], ["ETH", 0.8, "amber", 3.0, True], ["SOL", 0.1333, "veri", 0.5, False]],
        [["BTC", None, "veri", None, False], ["ETH", None, "veri", None, False], ["SOL", None, "veri", None, False]],
        [["BTC", 1.0, "amber", 5.0, True], ["ETH", None, "veri", None, False]],
        [["BTC", 0.6667, "amber", 2.5, False], ["ETH", 0.6667, "veri", 2.5, True]],
    ],
    "rozet": [["sakin", "soluk"], ["cevrimdisi", "amber"], ["hareket", True, "BTCUSDT", "amber"], ["cevrimdisi", "amber"],
              ["islemde", "veri"], ["birakildi", "soluk"], ["yok", "soluk"], ["hareket", False, "ETHUSDT", "amber"],
              ["sakin", "soluk"]],
    "tus": [["hareketBekleniyor"], ["cevrimdisi"], ["karar"], ["cevrimdisi"], ["bitis", 1730000000000.0],
            ["geriGosterim", 1730000000000.0], None, ["bitis", None], ["cevrimdisi"]],
    "canliIz": [
        {"dolgu": 0.8929, "isaretler": [[B, 0, "yok", "amber"], [F, 0.6696, ["atr", 1.5], "soluk"], [N, 0.8929, ["atr", 2.0], "veri"]]},
        {"dolgu": 0.4464, "isaretler": [[B, 0, "yok", "amber"], [F, 0.6696, "yok", "soluk"], [Y, 0.8929, "yok", "veri"]]},
        {"dolgu": None, "isaretler": [[B, 0, "yok", "amber"], [F, 0.8929, "yok", "soluk"]]},
        {"dolgu": 0, "isaretler": [[B, 0, "yok", "amber"], [F, 0.8929, "yok", "soluk"], [N, 0, "yok", "veri"]]},
        None,
        {"dolgu": 0.2976, "isaretler": [[B, 0, "yok", "amber"], [F, 0.5952, "yok", "soluk"], [Y, 0.8929, "yok", "veri"]]},
        {"dolgu": 0.5952, "isaretler": [[B, 0, "yok", "amber"], [F, 0.4464, "yok", "soluk"], [N, 0.5952, "yok", "veri"]]},
        {"dolgu": 0.5208, "isaretler": [[B, 0, "yok", "amber"], [F, 0.4464, "yok", "soluk"], [N, 0.5208, "yok", "veri"]]},
        {"dolgu": 0.5952, "isaretler": [[B, 0, "yok", "amber"], [F, 0.4464, "yok", "soluk"], [Y, 0.744, "yok", "veri"]]},
        {"dolgu": 0.8929, "isaretler": [[B, 0, "yok", "amber"], [F, 0.3827, "yok", "soluk"], [N, 0.8929, "yok", "veri"]]},
    ],
    "statikIz": [
        {"dolgu": 0.45, "isaretler": [[B, 0, "yok", "amber"], [F, 0.3, "yok", "soluk"], [Y, 0.45, ["yuzde", 45], "veri"], [Z, 1, "yok", "veri"]]},
        None,
        {"dolgu": 1, "isaretler": [[B, 0, "yok", "amber"], [Y, 1, ["yuzde", 100], "veri"], [Z, 1, "yok", "veri"]]},
        {"dolgu": 0, "isaretler": [[B, 0, "yok", "amber"], [F, 0, "yok", "soluk"], [Y, 0, ["yuzde", 0], "veri"], [Z, 1, "yok", "veri"]]},
    ],
    "replay": [[1729996200000, 13], [1730008800000, 13], [1699995600000, 1000], None, None],
    "mumu": [True, False, True],
    "cizgi": [
        [["bas", 100, "soluk", 1], ["giris", 103, "veri", 0], ["tp", 106, "amber", 1]],
        [["bas", 100, "soluk", 1], ["birak", 103, "soluk", 2]],
        [["bas", 100, "soluk", 1]],
        [["bas", 100, "soluk", 1]],
        [["bas", 100, "soluk", 1]],
    ],
    # X198: girilen turda basılan net «$0.00» (yön 0) → soluk (rol kuralı: renk basılan değerden).
    "cikis": ["zarar", "veri", "soluk", "veri", "veri", "veri"],
    "konum": [0.5, 2.0, 2.5, 0, 3, None],
    # 4xx dilimi (sk_4xx_satiri): 429 → sinirli (dürüst satır; «ulaşılamadı» değil).
    "not": ["mumYok", None, "mumYok", "ulasilamadi", "sinirli"],
}


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"{p.name} okunamadı: {e}")
        return ""


def yorumsuz(t: str) -> str:
    return "\n".join(re.sub(r"(^|\s)//.*$", "", s) for s in t.splitlines())


def govde(t: str, imza: str) -> str:
    """`imza`dan başlayan ilk süslü bloğun gövdesi (dengeli)."""
    i = t.find(imza)
    if i < 0:
        return ""
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        d += {"{": 1, "}": -1}.get(t[k], 0)
        if d == 0:
            return t[j:k + 1]
    return ""


def davranis(yasa: dict[str, list[str]], parca: str) -> int:
    m = re.search(r"// P05-SAF:BAS\n(.*?)// P05-SAF:SON", parca, re.S)
    if not m:
        yasa["V1"].append("SKP05Parcalari: P05-SAF:BAS…SON bloğu yok")
        return 0
    blok = m.group(1)
    if re.search(r"\b(Color|View|SwiftUI|CGFloat|some View)\b", yorumsuz(blok)):
        yasa["K"].append("saf blok Foundation dışı tür taşıyor (Color/View/CGFloat)")
    with tempfile.TemporaryDirectory() as d:
        (Path(d) / "saf.swift").write_text("import Foundation\n" + blok, encoding="utf-8")
        (Path(d) / "girdi.json").write_text(json.dumps(GIRDI), encoding="utf-8")
        cikti = Path(d) / "p"
        try:
            r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(Path(d) / "saf.swift"), str(PROBE), "-o", str(cikti)],
                               capture_output=True, text=True, env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR}, timeout=600)
        except (OSError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc koşmadı: {e}")
            return 0
        if r.returncode != 0:
            yasa["D"].append("probe derlenmedi:\n" + r.stderr[-1500:])
            return 0
        k = subprocess.run([str(cikti), str(Path(d) / "girdi.json")], capture_output=True, text=True, timeout=60)
        if k.returncode != 0:
            yasa["D"].append("probe çöktü: " + k.stderr[-800:])
            return 0
        gercek = json.loads(k.stdout)
    vaka = 0
    for ad, bek in BEKLENEN.items():
        g = gercek.get(ad)
        if isinstance(bek, list):
            if not isinstance(g, list) or len(g) != len(bek):
                yasa["D"].append(f"{ad}: {len(bek)} vaka beklendi, {g!r}")
                continue
            for i, (b, x) in enumerate(zip(bek, g)):
                vaka += 1
                if json.dumps(b, sort_keys=True) != json.dumps(x, sort_keys=True) and b != x:
                    yasa["D"].append(f"{ad}[{i}]: beklenen {b!r} · gerçek {x!r}")
        else:
            vaka += 1
            if b_ne(bek, g):
                yasa["D"].append(f"{ad}: beklenen {bek!r} · gerçek {g!r}")
    return vaka


def b_ne(a, b) -> bool:
    return a != b


def kablo(yasa: dict[str, list[str]], tpsl: str, parca: str, piy: str) -> None:
    t = yorumsuz(tpsl)
    zorunlu = {
        "rozet saf tablodan": "rozet: SKP05Sunum.rozet(seferAcik: acik, faz: faz, cevrimdisi: cd,",
        "tuş saf tablodan": "tus: SKP05Sunum.tus(seferAcik: acik, faz: faz, cevrimdisi: cd, bitisMs: g?.bitisMs)",
        "OFFLINE kuralı": "SKP05Sunum.cevrimdisi(faz: faz, olcerVar: baglam.sefer.p05Olcer != nil, canliVar: g?.canli != nil)",
        "rozet kartta": "SKYuzeyKarti(bilgi: SKDersOynatici.bilgiKimligi(baglam.ders.id), rozet: h.rozet.gorunum)",
        "ölçer beklemede": "SKP05Olcerleri(olcerler: olcerler, aralik: SKTrainGrafikSunum.aralik(baglam.ders.sabitler))",
        "ölçer sunucudan": "SKP05Sunum.olcerler(semboller: semboller, satirlar: baglam.sefer.p05Olcer?.map",
        "iz sunucudan": "SKP05Sunum.canliIz(long: g.yon == .long, origin: iz.origin, flagP: iz.flagP, simdi: g.canli?.fiyat,",
        "iz ATR etiketi sunucunun": "isaretteAtr: g.canli?.simdiGirersen?.stopIsaretteAtr,",
        "kilitli tuş": "if let tus = h.tus, tus != .karar {",
        "karar tuşu OFFLINE kilidi": "isaretSatirlari(t, i, kilitli: h.cevrimdisi)",
        "karar tuşları kilit kapısında": "if !kilitli {\n            HStack(spacing: normalizeWidth(8)) {\n                SKAksiyonTusu(etiket: long ?",
        "K4 tekrar": "SKP05Tekrar(tur: son, aralik: SKTrainGrafikSunum.aralik(baglam.ders.sabitler))",
        "bekleyen karakter satırı (KARAR 141 tek bileşen)": 'SKKarakterSatiri(metin: AppLocale.t(n == 1 ? "sk.train.p05.karakter.bekliyorBir" : "sk.train.p05.karakter.bekliyor",',
        "karakter yalnız cümle yokken (K5 karne ?? araKarne)": '((baglam.sefer.karne ?? baglam.sefer.araKarne)?["cumle"]?.dizi ?? []).isEmpty',
        "D1 iz ölçeği sunucunun tepesi": "decP: iz.decP, enIyiP: iz.enIyiP,",
        "K4 boş hâli (pilot :630, katalog)": "} else if baglam.sefer.durum == .acik {\n            SKP05TekrarBos()",
        "K4 tekrar kartı yalnız tam kayıtta": '&& $0.sonuc?["originT"]?.sayi != nil && $0.sonuc?["exitT"]?.sayi != nil',
        "5.3 dikeyler grafiğe": "cizgiler: cizgiler,\n                               dikeyler: p05Dikeyleri)",
        "5.3 dikeyler sunucunun izinden": "return SKTrainDikeyi.p05(SKTrainTpSlGorunurDurumu(t.gorunurDurum)?.iz,",
    }
    for ad, c in zorunlu.items():
        if t.count(c) != 1:
            yasa["K"].append(f"SKKalipTpSlTur {ad}: çapa {t.count(c)} (1 olmalı) — {c[:70]}")
    p01 = govde(t, "private func p01Karti(")
    if not p01:
        yasa["V1"].append("p01Karti gövdesi bulunamadı")
    elif "SKP05" in p01:
        yasa["K"].append("P01 kartı SKP05 parçası çağırıyor (547 sınırı)")
    p = yorumsuz(parca)
    for ad, c in {
        "tekrar startTime istekten": "limit: istek.limit, baslangicMs: istek.baslangicMs)",
        "tekrar mumu çıkışa kadar": "SKP05Sunum.replayMumu(acilisMs: $0.openTime, exitT: exitT)",
        "503 → henüz mum yok": "tekrarNotu = SKP05Sunum.replayNotu(bos: true, durum: durum)",
        "henüz mum yok katalog satırı": 'AppLocale.t("sk.m3.piyasa.grafik.bos", value: "NO CANDLES YET")',
        "ölçer aralığı ders kartının biçimi": "aralik.map(SKTrainZaman.aralik)",
        "kilitli sayaç rengi rol tablosundan": "let renk = SKTrainRolSunum.geriSayimRengi(kalan: bitis.timeIntervalSince(an.date))",
        "ölçer bileşeni + eşik": "esik: SKP05Sunum.esikIsareti,",
        "ölçer rolü": "rol: o.rol == .amber ? .amber : .veri",
        "K2 ölçer geçişi yok (son kapanış; 546-d1 K-b: bileşenin geçiş parametresi)": "esik: SKP05Sunum.esikIsareti, gecis: nil)",
        "K3 çizgi başlığı bold (SKMumGrafigi emsali)": ".font(.caption2.weight(.bold))",
        "K3 TP/PASS başlığı sağda": "let sag = c.baslik == .tp || c.baslik == .birak",
        "K4 kayıt eksikse yanlış sebep yok": "            tekrarNotu = nil\n            return",
        "iz dolgusu veri %45": ".fill(Color.rdlVeri.opacity(0.45))",
        "işaret dikeyi amber": "if let xf = x(flagT) { dikey(xf, .rdlAmber) }",
        "karar noktası veri": "if let decP { nokta(xd, y(decP), .rdlVeri) }",
        "çıkış noktası rolü": "nokta(min(xe, w - 2), y(exitP), cikisRolu.renk)",
        "X198 çıkış yönü BASILAN net'ten": "cikisRolu: SKP05Sunum.cikisRolu(mode: mode, netYon: tur.netP1x.map { SKSanalDolar.yon(SKTrainPara.dolar($0)) }))",
        "5.3 işaret dikeyi amber, sunucunun flagT'si": 'SKTrainDikeyi(id: "p05.isaret", zamanSn: iz.flagT / 1000, aralikSn: sn, rol: .amber)',
        "5.3 karar dikeyi veri + decP noktası": 'SKTrainDikeyi(id: "p05.karar", zamanSn: decT / 1000, aralikSn: sn, rol: .veri, noktaFiyati: iz.decP)',
    }.items():
        if p.count(c) != 1:
            yasa["K"].append(f"SKP05Parcalari {ad}: çapa {p.count(c)} (1 olmalı) — {c[:70]}")
    for yasak in ("TradingChart(", "WKWebView", "LightweightCharts", "SKTrainGrafigi("):
        if yasak in p:
            yasa["K"].append(f"SKP05Parcalari {yasak} taşıyor (tek WKWebView, M3-MIMARI §6)")
    dk = yorumsuz(oku(UYG / "SK/Train/SKTrainGrafigi+Dikey.swift", yasa))
    for ad, c in {"mum açılışına oturur": "let acilis = (d.zamanSn / d.aralikSn).rounded(.down) * d.aralikSn",
                  "kesir komşu mumla": "let x = x1.map { x0 + ($0 - x0) * CGFloat(kesir) } ?? x0",
                  "konum motorun ölçeğinden": "guard let x0 = await cevirici.x(zamanSn: acilis) else { continue }",
                  "K1 boyut değişince yeniden ölç": ".onGeometryChange(for: CGSize.self, of: { $0.size }) { _ in\n            guard !dikeyler.isEmpty else { return }\n            DispatchQueue.main.async { Task { await olc() } }"}.items():
        if dk.count(c) != 1:
            yasa["K"].append(f"SKTrainGrafigi+Dikey {ad}: çapa {dk.count(c)} (1 olmalı)")
    # 546-d1 K-b: «geçiş yok» ancak bileşen geçiş parametresini gerçekten uygularsa doğrudur.
    ol = yorumsuz(oku(UYG / "SK/Bilesen/SKOlcekCubugu.swift", yasa))
    if ol.count(".animation(RDLMotion.honest(gecis), value: o)") != 1 or ol.count("var gecis: Animation? = RDLMotion.state") != 1:
        yasa["K"].append("SKOlcekCubugu geçiş parametresi (K-b) uygulanmıyor / varsayılan bugünkü değil")
    gr = yorumsuz(oku(UYG / "SK/Train/SKTrainGrafigi.swift", yasa))
    if gr.count("SKTrainDikeyKatmani(dikeyler: dikeyler, cevirici: aktifCevirici,") != 1 or gr.count("var dikeyler: [SKTrainDikeyi] = []") != 1:
        yasa["K"].append("SKTrainGrafigi dikey kancası (parametre + tek overlay) yok")
    k = govde(yorumsuz(piy), "func klines(")
    if 'if let baslangicMs { sorgu.append(URLQueryItem(name: "startTime", value: String(baslangicMs))) }' not in k \
            or "baslangicMs: Int? = nil" not in yorumsuz(piy):
        yasa["K"].append("SKPiyasaServisi.klines: startTime yalnız doluysa eklenmiyor / varsayılan nil değil")


def sozluk(yasa: dict[str, list[str]], *kaynaklar: str) -> int:
    anahtarlar = set()
    for k in kaynaklar:
        anahtarlar |= set(re.findall(r'"(sk\.train\.p05\.[A-Za-z.]+)"', k))
    tablo = {}
    for d, p in STRINGS.items():
        t = oku(p, yasa)
        tablo[d] = dict(re.findall(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', t, re.M))
        sd = oku(p.with_suffix(".stringsdict"), yasa)
        for k, ic in re.findall(r"<key>([^<]+)</key>\s*<dict>(.*?)</dict>\s*</dict>", sd, re.S):
            o = re.search(r"<key>other</key>\s*<string>([^<]*)</string>", ic)
            if o:
                tablo[d].setdefault(k, o.group(1))
    for a in sorted(anahtarlar):
        en, tr = tablo["en"].get(a), tablo["tr"].get(a)
        if en is None or tr is None:
            yasa["S"].append(f"{a}: EN {'var' if en is not None else 'YOK'} · TR {'var' if tr is not None else 'YOK'}")
        elif en == tr and not re.fullmatch(r"[%@\s·]*", en):
            yasa["S"].append(f"{a}: TR = EN ({en!r})")
    return len(anahtarlar)


def sunucu(yasa: dict[str, list[str]]) -> None:
    try:
        kok = Path(ortak_kok())
    except Exception as e:  # noqa: BLE001
        yasa["V1"].append(f"Server kökü çözülmedi: {e}")
        return
    kl = oku(kok / "src/features/market/klines.schema.ts", yasa)
    ts = oku(kok / "src/features/sk-train/train.schema.ts", yasa)
    tp = oku(kok / "src/features/sk-train/kalip/tp-sl-tur.ts", yasa)
    if not re.search(r"\bstartTime:\s*z", kl):
        yasa["R"].append("klines.schema.ts startTime yok (Server 541)")
    olc = re.search(r"P05OlcerSatiriSemasi\s*=\s*z\s*\.object\(\{(.*?)\}\)", ts, re.S)
    for a in ("sembol", "hareketAtr", "oran", "esikteMi", "ust"):
        if not olc or not re.search(rf"\b{a}:", olc.group(1)):
            yasa["R"].append(f"train.schema.ts P05OlcerSatiriSemasi.{a} yok")
    # Denetim 546 D1 · Server 542-c: izin ölçeği sunucunun `iz.enIyiP`si (fiyat ya da null) — iOS `h["enIyiP"].sayi` ile okur.
    izs = re.search(r"\biz:\s*z\s*\.object\(\{(.*?)\}\)", ts, re.S)
    if not izs or not re.search(r"\benIyiP:\s*fiyat\.nullable\(\)", izs.group(1)):
        yasa["R"].append("train.schema.ts TpSlGorunurDurum.iz.enIyiP (fiyat, null serbest) yok (Server 542-c)")
    model = oku(UYG / "SK/Train/SKTrainModelleri.swift", yasa)
    if 'enIyiP = h["enIyiP"].sayi' not in model:
        yasa["R"].append("SKTrainModelleri Iz.enIyiP Server alan adıyla okunmuyor")
    kayit = govde(tp, "function p05Kaydi(")
    for a in ("pct", "flagPct", "exitT", "origin", "originT", "flagT", "decT", "decP", "peak"):
        if not re.search(rf"\b{a}:", kayit):
            yasa["R"].append(f"tp-sl-tur.ts p05Kaydi.{a} yok")
    if "mode: 'enter', reason, exitP: c.fiyat," not in tp or "tp: d.tp," not in tp:
        yasa["R"].append("tp-sl-tur.ts enter sonucu exitP/tp taşımıyor")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    parca, tpsl, piy = oku(PARCA, yasa), oku(TPSL, yasa), oku(PIY, yasa)
    vaka = davranis(yasa, parca) if parca else 0
    kablo(yasa, tpsl, parca, piy)
    n = sozluk(yasa, parca, tpsl)
    sunucu(yasa)
    if yasa["V1"]:
        print("⚪ sk_p05_sunum_546: ÖLÇÜLEMEDİ")
        for s in yasa["V1"]:
            print("   V1 · " + s)
        return 2
    kirmizi = [(y, s) for y in YASALAR for s in yasa[y]]
    if kirmizi:
        print(f"🔴 sk_p05_sunum_546: {len(kirmizi)} ihlal")
        for y, s in kirmizi:
            print(f"   {y} · {s}")
        return 1
    print(f"✅ sk_p05_sunum_546: D swiftc {vaka} vaka · K kablo · S {n} anahtar EN+TR · R Server klines startTime + p05Olcer + p05Kaydi + iz.enIyiP")
    return 0


if __name__ == "__main__":
    sys.exit(main())

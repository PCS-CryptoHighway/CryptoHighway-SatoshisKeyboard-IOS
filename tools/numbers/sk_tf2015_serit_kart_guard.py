#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
TF 2015 KAPISI T4–T6 — oynatıcı şeridi ve ders kartı (orkestra 938ef051 · 2026-11-06)

═══ BULGULAR (kök önce) ════════════════════════════════════════════════════
  T4  P02 şeridi «BTCUSDT · 1M»; ders 15 dk mumla oynanır. Kök iOS gösterimi: şerit turun `aralik`'ını yazıyordu —
      Server'da tur aralığı KAYIT aralığıdır (P02 `GAP_IV` 1m boşluk dolumu · P04 dakika fiyatı · P08 `MUM_ARALIK`
      1m); grafik ise dersin sabitinden çizer (P02/P04 `IV` · P08 `ATR_ARALIK` 1h). Brif 545 yalnız P04'ü düzeltmişti.
  T5  P08 şeridi pozisyon açılmadan «ROUND 0». P08'de tur pozisyonla açılır, `hedefTur` yok → biten 0 + açık 0 = 0.
      Pilot kuralı: gerçek tur yoksa kare dürüst boş («—»).
  T6  Ders listesi (LESSONS) açık seferli kartta «START/BAŞLAT», Bugünün Dersi «CONTINUE/DEVAM» — aynı rol iki söz.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  A  ARALIK — şerit `SKDefterSunum.etiket(… aralik: grafikAraligi ?? tur.aralik …)` (X133-b tek kaynak); oynatıcı `SKTrainGrafikSunum.seritAraligi(kalip,
     sabitler)` geçirir; eşleme: IV grubu (tp-sl-tur · sinyal-seferi · çağrı · bölge) + tasfiye `ATR_ARALIK`; rejim
     (15M/1H segmenti) · zamana-yayma · likidite · ikili `nil` → turun aralığı.
     Çapraz: her IV kalıbının yüzeyi grafiği `SKTrainGrafikSunum.aralik(baglam.ders.sabitler)` ile, tasfiye
     `aralik(k.atrAraligi)` ile çizer (şerit = grafik); Server ders içeriğinde o sabit var.
  S  SAYAÇ — tur yokken «—» (`n = s == 0 ? "—" : "\\(s)"`).
  K  KART — ders kartı ve Train kökü giriş tuşunu ve durum sözünü TEK kaynaktan (`SKTrainOyuncuDurumu.girisTusu` ·
     `.durumSozu`) alır; iki dosyada `sk.train.eylem.basla` / `daily.return.cta.continue` literali yok.
  V  VAKUM — dosya okunamazsa / ders içeriği bulunamazsa kırmızı.

Mutasyon: `python3 tools/numbers/sk_tf2015_serit_kart_mutasyon.py`.
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_TRAIN_KOK") or Path(__file__).resolve().parents[2])
T = KOK / "CryptoHighway/SK/Train"
IV_GRUBU = {"tp-sl-tur": "SKKalipTpSlTur", "sinyal-seferi": "SKKalipSinyal", "cagri": "SKKalipCagri",
            "bolge": "SKKalipBolge"}


def oku(p: Path, h: list[str]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError:
        h.append(f"V {p.name} okunamadı")
        return ""


def sunucu_kok() -> Path | None:
    try:
        r = subprocess.run(["bash", str(Path(__file__).resolve().parents[1] / "ortak/sunucu_koprusu.sh"), "--yol"],
                           capture_output=True, text=True, timeout=30)
        p = Path(r.stdout.strip().splitlines()[-1]) if r.stdout.strip() else None
        return p if p and p.is_dir() else None
    except (OSError, subprocess.SubprocessError, IndexError):
        return None


def main() -> int:
    h: list[str] = []
    serit, oyn = oku(T / "SKTurDurumu.swift", h), oku(T / "SKDersOynatici.swift", h)
    grf, kart, kok = oku(T / "SKTrainGrafigi.swift", h), oku(T / "SKDersKarti.swift", h), oku(T / "SKTrainKoku.swift", h)

    # A · aralık
    if "aralik: grafikAraligi ?? tur.aralik, dil: AppLocale.paraDili)" not in serit:
        h.append("A şerit grafiğin aralığını değil turun kayıt aralığını yazıyor (T4: P02 «1M»)")
    if "grafikAraligi: SKTrainGrafikSunum.seritAraligi(ders.kart.kalip, ders.sabitler)," not in oyn:
        h.append("A oynatıcı şeride kalıbın grafik aralığını geçirmiyor")
    m = re.search(r"static func seritAraligi\(_ kalip: SKTrainKalip, _ sabitler: \[String: SKTrainDersSabitiDTO\]\) -> String\? \{(.*?)\n    \}\n", grf, re.S)
    govde = m.group(1) if m else ""
    if not govde:
        h.append("A `SKTrainGrafikSunum.seritAraligi` yok")
    if "case .tpSlTur, .sinyalSeferi, .cagri, .bolge:\n            return aralik(sabitler)" not in govde:
        h.append("A IV grubu (tp-sl-tur · sinyal-seferi · çağrı · bölge) dersin IV'sini vermiyor")
    # P09 rejim: grafik oyuncunun 15M/1H segmentinden (`SKKalipRejim` `aralik(aralik)`) → şerit turun aralığı (= IV).
    if "case .rejim, .zamanaYayma, .likidite, .ikili, .bilinmeyen:\n            return nil" not in govde:
        h.append("A grafiği oyuncu seçiminden/mumsuz kalıplar şerit aralığını sabitten zorluyor")
    if 'case .tasfiye:\n            guard case .metin(let s) = sabitler["ATR_ARALIK"]' not in govde:
        h.append("A P08 tasfiye şeridi grafiğin `ATR_ARALIK`ını vermiyor")
    for kalip, dosya in IV_GRUBU.items():
        k = oku(T / f"Kalip/{dosya}.swift", h)
        if "aralik: SKTrainGrafikSunum.aralik(baglam.ders.sabitler)" not in k:
            h.append(f"A {dosya} grafiği dersin IV'sinden çizmiyor (şerit ≠ grafik)")
    if "aralik: SKTrainGrafikSunum.aralik(k.atrAraligi)" not in oku(T / "Kalip/SKKalipTasfiye.swift", h):
        h.append("A SKKalipTasfiye grafiği `ATR_ARALIK`tan çizmiyor (şerit ≠ grafik)")
    sk = sunucu_kok()
    if sk is None:
        h.append("V Server kökü bulunamadı (ders içeriği çapraz denetimi ölçülemedi)")
    else:
        dersler = sorted((sk / "src/content/sk/train/dersler").glob("p*.json"))
        if not dersler:
            h.append("V Server ders içeriği yok")
        for d in dersler:
            j = json.loads(d.read_text(encoding="utf-8"))
            s = j.get("sabitler", {})
            if j.get("kalip") in IV_GRUBU and "IV" not in s:
                h.append(f"A {d.name}: IV grubu kalıbı ama IV sabiti yok")
            if j.get("kalip") == "tasfiye" and "ATR_ARALIK" not in s:
                h.append(f"A {d.name}: tasfiye ama ATR_ARALIK yok")

    # S · sayaç
    if 'n = s == 0 ? "—" : "\\(s)"' not in serit:
        h.append("S tur başlamadan sayaç «0» yazıyor (T5: P08 «ROUND 0»)")

    # K · kart = kök
    for ad, metin in (("SKDersKarti", kart), ("SKTrainKoku", kok)):
        if ".girisTusu" not in metin:
            h.append(f"K {ad} giriş tuşunu ortak kaynaktan almıyor")
    if "SKAksiyonTusu(etiket: kart.oyuncuDurumu.girisTusu, bicim: .birincil, basildi: ac)" not in kart:
        h.append("K ders kartı tuşu açık seferde «START» diyor (T6)")
    if "d.kalip.oynanirMi ? d.oyuncuDurumu.girisTusu : SKTrainDurumSozu.guncelle" not in kok:
        h.append("K Train kökü tuşu ortak kaynaktan değil")
    if "if let durum = d.oyuncuDurumu.durumSozu {" not in kok or "SKTrainOyuncuDurumu.devam.durumSozu" not in kart:
        h.append("K durum sözü kart ile kökte tek kaynaktan değil")
    ext = re.search(r"extension SKTrainOyuncuDurumu \{(.*?)\n\}\n", kart, re.S)
    eg = ext.group(1) if ext else ""
    if 'case .devam: return AppLocale.t("daily.return.cta.continue", value: "CONTINUE")' not in eg:
        h.append("K süren seferde giriş tuşu CONTINUE/DEVAM değil")
    # Onay 285 (a) · S15: biten ders kartı son seferin karnesini açar → onaylı «SCORECARD → / KARNE →» (START değil).
    if 'case .bitti: return AppLocale.t("sk.train.p14.kosu.karneOk", value: "SCORECARD →")' not in eg:
        h.append("K biten derste giriş tuşu SCORECARD → / KARNE → değil (Onay 285 a)")
    for ad, metin in (("SKDersKarti", kart.replace(eg, "")), ("SKTrainKoku", kok)):
        if re.search(r'"sk\.train\.eylem\.basla"|"daily\.return\.cta\.continue"|"sk\.train\.p14\.kosu\.karneOk"', metin):
            h.append(f"K {ad}: giriş tuşu sözü ortak kaynağın dışında elle yazılmış")

    if h:
        print("🔴 sk_tf2015_serit_kart:")
        for x in h:
            print("  " + x)
        return 1
    print(f"✅ sk_tf2015_serit_kart: A şerit = grafik aralığı ({len(IV_GRUBU)} IV kalıbı + tasfiye ATR · Server içeriği çapraz) · "
          "S tur yokken «—» · K kart = kök (giriş tuşu + durum sözü tek kaynak)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

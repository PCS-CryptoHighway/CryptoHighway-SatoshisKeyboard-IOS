#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `sk_p09_okuma_guard` gerçekten görüyor mu (I-P09a, 2026-11-02)

Kaynakların GEÇİCİ kopyası (`CryptoHighway/SK/Train` + `SKM3KokYoklamasi.swift`) tek tek bozulur, nöbet
`SK_P09_KOK=<kopya>` ile koşar: her mutant KIRMIZI (çıkış 1) olmalı, bozulmamış kopya YEŞİL. Depoya YAZILMAZ
(kesilse de artık kalmaz). (Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_p09_okuma_guard.py"
T = "CryptoHighway/SK/Train/"
K = T + "Kalip/SKKalipRejim.swift"
P = T + "SKP09Parcalari.swift"
G = T + "SKTrainGrafigi.swift"

MUTANTLAR = [
    ("O1-bant-baska-kaynak", P, "b.append(Bant(id: taslakBandi, ust: k.ust,", "b.append(Bant(id: taslakBandi, ust: zs.first?.lockP ?? k.ust,"),
    ("O1-bant-istemci-bolme", P, "baslangicSn: k.baslangic.bar(aralik).map { $0 / 1_000 }", "baslangicSn: k.baslangic.bar(\"15m\").map { $0 / 1_000 / 4 }"),
    ("O1-grafik-secenek-yok", K, ", baslangicSn: b.baslangicSn)", ")"),
    ("O2-govde-kutu-yok", P, '"kutuSonMumMs": .sayi(k.sonMumMs)]', '"kutuSonMumMs": .sayi(k.ilkMumMs)]'),
    ("O2-kapi-kapaliyken-govde", P, "guard let k = o?.kutu, o?.kilitAcik == true else", "guard let k = o?.kutu else"),
    ("O2-tazeleme-yok", K, "        onizlemeTiki += 1\n", ""),
    ("O2-hata-satiri-yok", K, "            if let h = kararHatasi {", "            if let h = Optional<SKTrainHatasi>.none {"),
    ("O3-space-sayimi-yok", K, "if case .kapi(.SPACE, _, let hedef?) = s {", "if case .kapi(.MAXO, _, let hedef?) = s {"),
    ("O3-tur-dolu-sebebi-yok", P, 'AppLocale.t("sk.train.p09.kilit.TUR_DOLU"', 'AppLocale.t("sk.train.p09.kilit.MAXO"'),
    ("O3-kayit-canli-fiyat", P, 'if kayitBekleniyor {\n                    Text(verbatim: "—")', 'if false {\n                    Text(verbatim: "—")'),
    ("O4-arasi-sutunu-yok", P, 'sutun(AppLocale.t("sk.train.p09.kural.arasi", value: "BETWEEN"), SKP09Sunum.durum(.mixed))\n', ""),
    ("O5-arka-planda-sorar", K, "private var onizlemeEtkin: Bool { seferAcik && gorunur && onde }", "private var onizlemeEtkin: Bool { seferAcik && gorunur }"),
    ("O5-sabit-ritim", P, "max(1, (sonrakiKapanisMs - simdiMs) / 1_000) + max(0, gecikmeSn)", "15 + max(0, gecikmeSn)"),
    ("O6-kapi-releasede", K, "        #else\n        return 0\n        #endif",
     "        #else\n        return Double(ProcessInfo.processInfo.arguments.last ?? \"\") ?? 0 // -sk_p09_onizleme_gecikme\n        #endif"),
    ("O7-istemci-yargi", P, 'if a.hasSuffix(".dogru") { return true }', 'if o.rejim == .TREND, o.st == .trend { return true }'),
    ("O7-arka-planda-ses", K, "guard gorunur, onde, let son = SKP09Saf.yeniSonuclar(eski: oncekiIz", "guard let son = SKP09Saf.yeniSonuclar(eski: oncekiIz"),
    ("O8-ios-anahtari", K, '"sk.train.p09.kilitleniyor"', '"sk.train.p09.kilitleniyorYeni"'),
    ("O9-segment-yok", K, '.init(deger: "1h", ad: AppLocale.t("sk.train.p09.segment.1h", value: "1H"))', '.init(deger: "15m", ad: "1H")'),
    ("Z4-sayac-cihaz-saati", K, "SKP09Sunum.kalan(hedef, simdi: SKTrainZaman.simdi(t.date))", "SKP09Sunum.kalan(hedef, simdi: t.date)"),
    ("Z4-cift-ses", K, "        guard baglam.tur?.durum.bittiMi != true else { return }\n", ""),
    ("D1-istemci-yuva", K, "if let m = maxo, let s = g?.sayac.serbest {", "if let m = maxo, let s = g.map({ m - $0.sayac.acik }) {"),
    ("D2-trend-rengi", P, ".monospacedDigit().foregroundStyle(SKP09Rozet.renk(okuma))", ".monospacedDigit().foregroundStyle(okuma.st == .trend ? Color.rdlKazanc : Color.rdlVeri)"),
    ("Z3-429-offline", K, "if case .server(let st, _)? = error as? APIError {\n                    onizlemeOkunamadi = false",
     "if case .server(let st, _)? = error as? APIError {\n                    onizlemeOkunamadi = true"),
    # P10 KUYRUK K8: önizleme 4xx kendi satırı (P09 + P10 tek sınıflandırıcı).
    ("K8-4xx-internal", P, "if (400...499).contains(durum) { return .istekReddi }", ""),
    ("K8-429-ret", P, "if durum == 429 { return .sinirli }", ""),
    ("K8-ret-satiri-internal", P, "case .istekReddi: return SKIstekReddiSatiri.metin",
     'case .istekReddi: return AppLocale.t("errors.backend.internal", value: "An internal server error occurred")'),
    ("K8-rejim-yerinde-secer", K, "onizlemeSunucuHatasi = SKP09Saf.sunucuHatasi(durum: st)", "onizlemeSunucuHatasi = st == 429 ? .sinirli : .sunucu"),
    ("S-liste-sirasi", P, "return Array((suren + biten).prefix(3))", "return Array((biten + suren).prefix(3))"),
    ("S-acilista-eski-olay", P, "guard let eski else { return [] }", "guard let eski else { return yeni.filter { !suruyor($0) } }"),
    ("S-offline-taslak", P, "if !cevrimdisi, let k = o?.kutu {", "if let k = o?.kutu {"),
]


def kopya(td: Path) -> None:
    shutil.copytree(KOK / "CryptoHighway/SK/Train", td / "CryptoHighway/SK/Train")
    (td / "CryptoHighway/SK/Ekranlar").mkdir(parents=True, exist_ok=True)
    shutil.copy2(KOK / "CryptoHighway/SK/Ekranlar/SKM3KokYoklamasi.swift", td / "CryptoHighway/SK/Ekranlar/SKM3KokYoklamasi.swift")


def kos(td: Path) -> int:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True,
                          env={**os.environ, "SK_P09_KOK": str(td)}).returncode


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
            if eski not in asil:
                print(f"🔴 {ad}: ÇAPA YOK")
                kotu += 1
                continue
            p.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
            r = kos(td)
            p.write_text(asil, encoding="utf-8")
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {len(MUTANTLAR) + 1 - kotu}/{len(MUTANTLAR) + 1}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())

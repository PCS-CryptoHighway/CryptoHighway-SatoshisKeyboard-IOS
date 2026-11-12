#!/usr/bin/env python3
"""N2 (Blok 565) vitrin fikstürü: P18 kare 4 «Piyasanın okumaları» satırları.

Kaynak Server vektörü `tests/sk/train/vektorler/p18.json` › `piyasa` (C-P18: gerçek Binance 15m kline'dan, 3 sembol × 672
pencere; Server testi `sk-train-p18-db` (d) aynı satırları `GET /sefer/:id/onizleme` şemasıyla birebir ölçer). Satır biçimi
Server `AkisHukmuSemasi` {W, sym, okuma, dX, pX} (kesik yok bu kesitte). Çıktı `CryptoHighway/SK/Train/SKP18VitrinPiyasa.swift`
(yalnız DEBUG). Kullanım: python3 sk_p18_vitrin_piyasa_uret.py <Server kökü>"""
import json, sys
from pathlib import Path

KOK = Path(__file__).resolve().parent.parent.parent
v = json.loads((Path(sys.argv[1]) / 'tests/sk/train/vektorler/p18.json').read_text(encoding='utf-8'))
satirlar = []
for sym, p in v['piyasa'].items():
    for W, okuma, dX, pX in p:
        satirlar.append({'W': W, 'sym': sym, 'okuma': okuma, 'dX': dX, 'pX': pX} if okuma else {'W': W, 'sym': sym, 'kesik': True})
satirlar.sort(key=lambda s: (s['W'], s['sym']))
# X132 `piyasaPayi`: Server `akisPiyasaPayi` ile aynı tanım (okuma ÷ hükümlü pencere, KESİK paydada değil); Server DB testi
# (`sk-train-p18-db` (d)) aynı vektör satırlarında bu oranı bağımsız sayımla birebir ölçer.
hukum = [x for x in satirlar if 'okuma' in x]
pay = {k: (sum(1 for x in hukum if x['okuma'] == k) / len(hukum) if hukum else None) for k in 'HADB'}
js = json.dumps({'kalip': 'akis', 'piyasa': satirlar, 'piyasaPayi': pay}, separators=(',', ':'), ensure_ascii=False)
bas = ('//\n//  SKP18VitrinPiyasa.swift — ÜRETİLDİ (`tools/numbers/sk_p18_vitrin_piyasa_uret.py`), elle yazılmaz. YALNIZ DEBUG.\n'
       '//  P18 vitrini kare 4 piyasa tablosu: Server vektörü `p18.json` › `piyasa` (gerçek Binance 15m kline, '
       + str(len(satirlar)) + ' satır), `GET /sefer/:id/onizleme` şeklinde.\n//\n\n#if DEBUG\nenum SKP18VitrinPiyasa {\n')
(KOK / 'CryptoHighway/SK/Train/SKP18VitrinPiyasa.swift').write_text(bas + '    static let json = #"' + js + '"#\n}\n#endif\n', encoding='utf-8')
print(len(satirlar), 'satır')

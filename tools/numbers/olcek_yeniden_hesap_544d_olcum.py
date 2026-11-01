#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
ÖLÇÜM — 544-d (denetim D1): `applyOptions(autoscaleInfoProvider)` ölçeği yeniden hesaplatır mı?

Gömülü paketin KENDİ `lightweight-charts.js`i macOS WebKit'te (WKWebView, iOS'la aynı motor) koşar; mumlar
gerçek Binance BTCUSDT 1m (`SK_544D_MUMLAR=<json>` verilirse o dosya), sağlayıcı metni `TradingChart.swift`in saf
bloğundan (OLCEK-KAPSAM-SAF) swiftc ile üretilir. Veri DEĞİŞMEDEN çizgi değişir (TP verinin %1 üstü, SL %1 altı):

  A   yalnız `applyOptions` (544-b), bir kare sonra sorgu       → TP/SL ölçekte mi?
  A'  aynı, SORGUSUZ: çizim kareleri (WKWebView snapshot) B'ninkiyle bire bir mi? (çizim yeniden ölçeklendi mi)
  A0  `applyOptions` ile AYNI JS turunda sorgu                    → TP/SL ölçekte mi? (bant katmanının durumu)
  B0  `applyOptions` + son mum AYNEN `update` (544-d), aynı tur   → TP/SL ölçekte mi?
  B   B0, bir kare sonra
  C   elle ölçek (autoScale kapalı) + B                           → üst/alt değişmez mi? (elle ölçek sıfırlanmaz)
  D   çizgi kalkar (özdeş) + son mum `update`                     → taban ölçeğe döner mi?

Ölçüm (11-01): A EVET · A' EVET · A0 HAYIR · B0 EVET · B EVET · C EVET · D EVET. Denetimin «kapsama ilk veri
olayına kalır» okuması çizim için tutmadı (paket kareyi yeniden ölçekler); tutan yarısı: aralık o kareye dek eski,
araya giren sorgu eski y'yi okur — `update` aralığı eşzamanlı hesaplatır.

Nöbet DEĞİLDİR (kuyruğu `raise SystemExit`; ağ + WebKit ister). Koşum:
  python3 tools/numbers/olcek_yeniden_hesap_544d_olcum.py
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import tempfile
import urllib.request
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
CH = KOK / "CryptoHighway/NewComponents/Crypto/TradingChart.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"

ANA = r'''
import AppKit
import WebKit

let a = CommandLine.arguments
let lwc = try! String(contentsOfFile: a[1], encoding: .utf8)
let mumlar = try! JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: a[2]))) as! [[Double]]
let ust = mumlar.map { $0[2] }.max()!, alt = mumlar.map { $0[3] }.min()!
let tp = (ust * 1.01 * 100).rounded() / 100, sl = (alt * 0.99 * 100).rounded() / 100
let betik = SKOlcekKapsami.betik(SKOlcekKapsami.aralik([tp, sl]))
let veri = mumlar.map { ["time": Int($0[0] / 1000), "value": $0[4]] }

let uyg = NSApplication.shared
uyg.setActivationPolicy(.prohibited)
let pencere = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 420, height: 320), styleMask: [.borderless],
                       backing: .buffered, defer: false)
let web = WKWebView(frame: pencere.contentView!.bounds)
pencere.contentView!.addSubview(web)
pencere.orderFrontRegardless()

final class Yukleyici: NSObject, WKNavigationDelegate {
    func js(_ w: WKWebView, _ kod: String) async throws -> String {
        let r = try await w.callAsyncJavaScript(kod, arguments: [:], in: nil, contentWorld: .page)
        return (r as? String) ?? ""
    }
    func kare(_ w: WKWebView) async throws -> Data {
        let c = WKSnapshotConfiguration(); c.afterScreenUpdates = true
        let g = try await w.takeSnapshot(configuration: c)
        return g.tiffRepresentation ?? Data()
    }
    func webView(_ w: WKWebView, didFinish _: WKNavigation!) {
        Task { @MainActor in
            do {
                let kur = try JSONSerialization.data(withJSONObject: ["veri": veri, "tp": tp, "sl": sl, "betik": betik,
                                                                       "ozdes": SKOlcekKapsami.ozdes])
                _ = try await js(w, """
                window.G = \(String(data: kur, encoding: .utf8)!);
                window.bekle = () => new Promise(r => requestAnimationFrame(() => requestAnimationFrame(() => setTimeout(r, 80))));
                window.kur = async () => {
                  const d = document.createElement('div'); d.style.cssText = 'width:400px;height:300px';
                  document.body.innerHTML = ''; document.body.appendChild(d);
                  window.c = LightweightCharts.createChart(d, {width: 400, height: 300});
                  window.s = c.addAreaSeries(); s.setData(G.veri); await bekle();
                };
                window.olc = () => {
                  const h = 300 - c.timeScale().height();
                  const ic = p => { const y = s.priceToCoordinate(p); return y !== null && y >= 0 && y <= h; };
                  return {ust: s.coordinateToPrice(0), alt: s.coordinateToPrice(h), tp: ic(G.tp), sl: ic(G.sl)};
                };
                window.sag = m => ({autoscaleInfoProvider: eval('(' + m + ')')});
                window.son = () => G.veri[G.veri.length - 1];
                window.o = {};
                return '';
                """)
                // 1 · sorgusuz: yalnız ÇİZİM (kare) — sorgu aralığı tembel hesaplatmasın.
                _ = try await js(w, "await kur(); return '';")
                let k0 = try await kare(w)
                _ = try await js(w, "s.applyOptions(sag(G.betik)); await bekle(); return '';")
                let k1 = try await kare(w)
                _ = try await js(w, "s.update(son()); await bekle(); o.B = olc(); return '';")
                let k2 = try await kare(w)
                // 2 · sorgulu A, D, C (sayısal).
                let v = try await js(w, """
                await kur(); o.taban = olc();
                s.applyOptions(sag(G.betik)); o.A0 = olc(); await bekle(); o.A = olc();
                s.applyOptions(sag(G.ozdes)); s.update(son()); await bekle(); o.D = olc();
                await kur(); s.applyOptions(sag(G.betik)); s.update(son()); o.B0 = olc(); await bekle();
                await kur(); c.priceScale('right').applyOptions({autoScale: false}); await bekle(); o.Celle = olc();
                s.applyOptions(sag(G.betik)); s.update(son()); await bekle(); o.C = olc();
                o.cizim = {tabanDegisti: \(k0 != k2), yalnizApplyOptionsCizdi: \(k1 == k2)};
                return JSON.stringify(o);
                """)
                print("TP \(tp) SL \(sl) veri \(alt)…\(ust)\n\(v)")
                exit(0)
            } catch {
                print("HATA \(error)"); exit(1)
            }
        }
    }
}
let y = Yukleyici()
web.navigationDelegate = y
web.loadHTMLString("<html><body><script>\(lwc)</script></body></html>", baseURL: nil)
DispatchQueue.main.asyncAfter(deadline: .now() + 60) { print("HATA zaman aşımı"); exit(2) }
uyg.run()
'''


def lwc_yolu() -> Path | None:
    for kok in [KOK.parent, Path.home() / "Library/Developer/Xcode/DerivedData"]:
        for p in sorted(kok.glob("**/SourcePackages/checkouts/LightweightChartsIOS/Sources/LightweightCharts/Assets/lightweight-charts.js")):
            return p
    return None


def main() -> int:
    t = CH.read_text(encoding="utf-8")
    m = re.search(r"// OLCEK-KAPSAM-SAF:BAS\n(.*?)// OLCEK-KAPSAM-SAF:SON", t, re.S)
    lwc = Path(os.environ["SK_544D_LWC"]) if os.environ.get("SK_544D_LWC") else lwc_yolu()
    if not m or not lwc or not lwc.is_file():
        print("🔴 ölçülemedi: saf blok ya da lightweight-charts.js yok")
        return 1
    with tempfile.TemporaryDirectory() as td:
        d = Path(td)
        if os.environ.get("SK_544D_MUMLAR"):
            mum = Path(os.environ["SK_544D_MUMLAR"])
        else:
            url = "https://api.binance.com/api/v3/klines?symbol=BTCUSDT&interval=1m&limit=120"
            ham = json.loads(urllib.request.urlopen(url, timeout=10).read())
            mum = d / "mumlar.json"
            mum.write_text(json.dumps([[float(x) for x in k[:5]] for k in ham]))
        (d / "olc.swift").write_text(m.group(1) + ANA, encoding="utf-8")
        env = {**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR}
        r = subprocess.run(["xcrun", "swiftc", "-O", str(d / "olc.swift"), "-o", str(d / "olc")],
                           capture_output=True, text=True, env=env)
        if r.returncode:
            print("🔴 derlenmedi\n" + r.stderr[-2000:])
            return 1
        r = subprocess.run([str(d / "olc"), str(lwc), str(mum)], capture_output=True, text=True, timeout=90)
    print(r.stdout.strip())
    try:
        o = json.loads(r.stdout.strip().splitlines()[-1])
    except (ValueError, IndexError):
        print("🔴 ölçülemedi: çıktı okunamadı\n" + r.stderr[-1000:])
        return 1
    satir = [
        ("A yalnız applyOptions (544-b) · sorgulu", o["A"]["tp"] and o["A"]["sl"]),
        ("A' yalnız applyOptions · ÇİZİM yeniden ölçekli", o["cizim"]["yalnizApplyOptionsCizdi"]),
        ("A0 aynı JS turunda sorgu doğru (bant katmanı)", o["A0"]["tp"] and o["A0"]["sl"]),
        ("B0 + update, aynı JS turunda sorgu doğru", o["B0"]["tp"] and o["B0"]["sl"]),
        ("(kontrol: çizgiler çizimi değiştirdi)", o["cizim"]["tabanDegisti"]),
        ("B + son mum update (544-d)", o["B"]["tp"] and o["B"]["sl"]),
        ("C elle ölçek korunur", o["C"]["ust"] == o["Celle"]["ust"] and o["C"]["alt"] == o["Celle"]["alt"]),
        ("D çizgi kalkınca tabana döner", abs(o["D"]["ust"] - o["taban"]["ust"]) < 1e-6 and abs(o["D"]["alt"] - o["taban"]["alt"]) < 1e-6),
    ]
    for ad, v in satir:
        print(f"  {ad:<34} {'EVET' if v else 'HAYIR'}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

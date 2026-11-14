#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `sk_train_p04_545_guard` gerçekten görüyor mu (Brif 545 · R3 I3 · KARAR 143)

Her mutant bir kuralı bozar (olay farkı: açılışta eski olay / ikinci okumada tekrar / tur kapanışında çift ses ·
ses eşlemesi · Reduce Motion yolu · OFFLINE kilidi · bant · taslak tarafı · ölçek · odak · çağıran köprüsü · katalog)
ve YALNIZ bu nöbetle ölmek zorundadır. Kaynak ağacın GEÇİCİ kopyası (`sk_train_mutasyon.kopya` + TurkceSayiEki +
fikstür) bozulur, nöbet `SK_TRAIN_KOK=<kopya>` ile koşar. Depoya YAZILMAZ. (Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from sk_train_mutasyon import kopya  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_train_p04_545_guard.py"
FX = "tools/numbers/sk_train_p04_545_fikstur.json"
FX536 = "tools/numbers/sk_train_bolge_536i_fikstur.json"
T = "CryptoHighway/SK/Train/"
SUN, BOL, TST = T + "SKBolgeSunum.swift", T + "Kalip/SKKalipBolge.swift", T + "SKTrainToast.swift"
GRF, CHT = T + "SKTrainGrafigi.swift", "CryptoHighway/NewComponents/Crypto/TradingChart.swift"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"

MUTANTLAR = [
    # ── D (swiftc fikstür) ──
    ("D1 açılışta eski olay çalar", SUN, "        guard let eski else { return [] }\n",
     "        guard let eski else { return yeni.compactMap { z in olay(z.st).map { OlayAni(bolgeId: z.id, olay: $0, sesCalar: true) } } }\n"),
    ("D2 ikinci okuma tekrar eder", SUN, "            guard degisti, let ol = olay(z.st) else { continue }",
     "            guard let ol = olay(z.st) else { continue }"),
    ("D3 tur kapanışında çift ses", SUN, "sesCalar: !turKapandi))", "sesCalar: true))"),
    ("D4 yeni bölge olay sayılır", SUN, "            guard let o = once[z.id] else { continue }",
     "            guard let o = once[z.id] ?? Iz(id: z.id, turId: z.turId, st: .wait, touchT: nil, resT: nil, turBitti: false) as Iz? else { continue }"),
    ("D5 okuma başına ilk olay çalar", SUN, "        olaylar.last { $0.sesCalar }?.olay", "        olaylar.first { $0.sesCalar }?.olay"),
    ("D6 kırıldı win sesi", SUN, "        case .kirildi: return (.loss, .warning)", "        case .kirildi: return (.win, .basari)"),
    ("D7 void sessiz değil tradeOpen", SUN, "        case .tepkisiz, .sinanmadi, .void: return (.dismiss, .light)",
     "        case .tepkisiz, .sinanmadi: return (.dismiss, .light)\n        case .void: return (.tradeOpen, .medium)"),
    ("D8 Reduce Motion iki vuruş", SUN, "        hareketAcik && !hareketiAzalt ? .ikiVurus : .tekGecis", "        hareketAcik ? .ikiVurus : .tekGecis"),
    ("D9 tek vuruş", SUN, "    static let vurusTekrari = 2", "    static let vurusTekrari = 1"),
    ("D10 OFFLINE kilit yok", SUN, "        !canliVar || grafikCevrimdisi", "        !canliVar"),
    ("D11 biten bant pencere dışında da", SUN, "            guard let bas = pencereBasMs, let r = z.resT, r >= bas else { return nil }",
     "            guard pencereBasMs != nil else { return nil }"),
    ("D12 biten bant taraf rengi", SUN, "return Bant(id: z.id, ust: ust, alt: alt, rol: .soluk, dolgu: dolguBiten, kesik: false)",
     "return Bant(id: z.id, ust: ust, alt: alt, rol: z.side == .S ? .destek : .direnc, dolgu: dolguBiten, kesik: false)"),
    ("D13 taslak tarafı ters", SUN, "        return (bas + son) / 2 > p ? .S : .R", "        return (bas + son) / 2 < p ? .S : .R"),
    ("D14 yakınlık ters (u/FAR)", SUN, "        return min(1, max(0, 1 - u / f))", "        return min(1, max(0, u / f))"),
    ("D15 odak VOID sınanmış sayar", SUN, "filter({ [.held, .broken, .flat].contains($0.st) })", "filter({ [.held, .broken, .flat, .void].contains($0.st) })"),
    ("D16 tost 3 sn", SUN, "    static let toastSuresi: Double = 4.5", "    static let toastSuresi: Double = 3"),
    # ── C (çağıran) ──
    ("C1 ses her olayda (tek ses kuralı delinir)", BOL, "        if let o = SKBolgeSunum.calinacak(olaylar) { Self.cal(o) }",
     "        for o in olaylar { Self.cal(o.olay) }"),
    ("C2 açılışta iz kurulmaz", BOL, "        .onAppear { oncekiIz = izler }\n", ""),
    ("C3 sürükleme kilidi yok", BOL, "                .onEnded { d in\n                    guard !mesgul, !kilitli else { return }",
     "                .onEnded { d in\n                    guard !mesgul else { return }"),
    ("C4 kilit örtüsü yok", BOL, "            if kilitli {\n                kilitOrtusu\n            }\n", ""),
    ("C5 kırıldı haptiği light", BOL, "case (.loss, .warning): SFXManager.shared.playEnhanced(ActionSound.loss, haptic: .warning)",
     "case (.loss, .warning): SFXManager.shared.playEnhanced(ActionSound.loss, haptic: .light)"),
    ("C6 Reduce Motion okunmaz", BOL, "SKBolgeSunum.vurusKipi(hareketAcik: EffectsSettings.motionOn, hareketiAzalt: hareketiAzalt)",
     "SKBolgeSunum.vurusKipi(hareketAcik: EffectsSettings.motionOn, hareketiAzalt: false)"),
    ("C7 tost ses çalar", TST, "                        RDLMotion.akici(RDLMotion.reveal) { icerik = nil }",
     "                        RDLMotion.akici(RDLMotion.reveal) { icerik = nil }\n                        SFXManager.shared.play(.dismiss)"),
    ("C8 tost metni sabit", BOL, "let metin = z.olay?.metin(baglam.ders.sonucCumleleri)", "let metin = Optional(Self.ad(z))"),
    ("D17 doğrusal ara değer log (X255 doğrusal ölçek yok sayılır)", GRF, "        return yLo + (p - lo) / (hi - lo) * (yHi - yLo)",
     "        return yLo + (log(p) - log(lo)) / (log(hi) - log(lo)) * (yHi - yLo)"),
    ("D18 değme mumu yukarı yuvarlar", SUN, "        return floor(touchTMs / 1000 / a) * a", "        return ceil(touchTMs / 1000 / a) * a"),
    ("D19 değme pencere dışında da", SUN, "touchTMs.isFinite, touchTMs >= bas else { return nil }", "touchTMs.isFinite, bas > 0 else { return nil }"),
    ("D20 ekran dışı kısmi bantta", GRF, "        if k.y + k.yukseklik <= 0 { return .ust }", "        if k.y < 0 { return .ust }"),
    ("D21 taraf kuralı eşitlikte S", SUN, "        return (bas + son) / 2 > p ? .S : .R", "        return (bas + son) / 2 >= p ? .S : .R"),
    # ── C (K1 · paylaşılan grafik) ──
    ("C9 K1 bant başına köprü (eski yol)", GRF, "        let yler = await aktifCevirici.yler(fiyatlar)\n",
     "        var yler: [CGFloat?] = []\n        for f in fiyatlar { yler.append(await aktifCevirici.y(f)) }\n"),
    ("C10 x tzOffset'siz", CHT, "timeToCoordinate(time: .utc(timestamp: zamanSn + tzOffset))", "timeToCoordinate(time: .utc(timestamp: zamanSn))"),
    ("C11 boyut değişiminde ölçüm yok", GRF, "                DispatchQueue.main.async { Task { await bantlariOlc() } }\n", ""),
    ("C12 taslak etiketi canlı yokken eski y", BOL, "if let f = canliFiyat { canliY = await cevirici.y(f) } else { canliY = nil }",
     "if let f = canliFiyat { canliY = await cevirici.y(f) }"),
    ("C13 değme noktası grafiğe gitmez", BOL, "bantlar: bantlar, cevirici: cevirici, noktalar: degmeNoktalari)", "bantlar: bantlar, cevirici: cevirici)"),
    ("C14 arka plan dönüşü eski olayı çalar (d1 K3)", BOL,
     "        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in\n            oncekiIz = nil\n        }\n", ""),
    ("C15 tost saydam (d1 K1)", TST, ".background(Color.rdlZemin, in: RoundedRectangle(cornerRadius: normalize(8)))", ".background(Color.clear, in: RoundedRectangle(cornerRadius: normalize(8)))"),
    ("C17 bant eksen satırına biner (d1 K2)", GRF, "            let alan = max(0, geo.size.height - Self.zamanEkseniPayi)",
     "            let alan = geo.size.height"),
    ("C16 ↓ etiketi eksene biner (d1 K2)", GRF, "                            .padding(.bottom, Self.zamanEkseniPayi)\n", ""),
    # ── K ──
    ("K1 TR kilit satırı yok", TR, '"sk.train.p04.kilit" = "ÇEVRİMDIŞI. Canlı veri dönene kadar çizim kilitli.";\n', ""),
]


def kos(td: Path) -> int:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True,
                          env={**os.environ, "SK_TRAIN_KOK": str(td)}).returncode


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        kopya(td)
        for rel in ("CryptoHighway/Utils/TurkceSayiEki.swift", FX, FX536):
            (td / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(KOK / rel, td / rel)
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

#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — P11 kare 2 iskeleti (I-P11a) nöbeti gerçekten görüyor mu

Her mutant bir yasayı bozar (kip · mum · stop · gövde · I-P11b sınırı · grafik · etiket · tuş); `sk_p11_ucret_guard` onunla
ölmek zorundadır (çıkış 1). Kaynak ağacın GEÇİCİ kopyası bozulur, nöbet `SK_TRAIN_KOK=<kopya>` ile koşar. Depoya YAZILMAZ.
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
NOBET = KOK / "tools/numbers/sk_p11_ucret_guard.py"
KAL = "CryptoHighway/SK/Train/Kalip/SKKalipTpSlTur.swift"
MOD = "CryptoHighway/SK/Train/SKTrainModelleri.swift"

MUTANTLAR = [
    ("M1 P11 kipi P01'den önce", KAL, '        if let enAz = s["TP_SL_MIN"]?.deger.sayi', '        if false, let enAz = s["TP_SL_MIN"]?.deger.sayi'),
    ("M2 TP_KAT okunmuyor", KAL, 'let tpKat = s["TP_KAT"]?.deger.sayi,', 'let tpKat = Optional(2.0),'),
    ("M3 varsayılan mum yedeği yok", KAL, "a.contains(x) { return x }; return a.first }()", "true { return x }; return nil }()"),
    ("M4 mum listesi gömülü", KAL, ".init(deger: $0, ad: Self.p11MumAdi($0)) }", ".init(deger: $0, ad: Self.p11MumAdi($0)) } + [.init(deger: \"1m\", ad: \"1M\")]"),
    ("M5 mum seçici kilitsiz", KAL, "secili: p11Secim?.iv ?? k.varsayilanIv, acik: !kilitli) {", "secili: p11Secim?.iv ?? k.varsayilanIv, acik: true) {"),
    ("M6 tanınmayan mum uydurma ad", KAL, '        default: return "—"\n        }\n    }\n\n    /// Sunucunun 0…1', '        default: return iv.uppercased()\n        }\n    }\n\n    /// Sunucunun 0…1'),
    ("M7 stop ızgarası gömülü", KAL, "izgara: k.stop, sira:", "izgara: Izgara(degerler: [0.5, 1, 3.0], varsayilan: 1, adim: 0.25), sira:"),
    ("M8 stop kilitsiz", KAL, "                              kilitli: kilitli) { p11StopSira = $0 }", "                              kilitli: false) { p11StopSira = $0 }"),
    ("M9 gövdede tpAtr", MOD, '["iv": .metin(iv), "slAtr": .sayi(slAtr)]', '["iv": .metin(iv), "slAtr": .sayi(slAtr), "tpAtr": .sayi(slAtr * 2)]'),
    ("M10 P11 kartı bekleme satırı çizer", KAL, "                hataSatiri\n                SKP01Tusu(tus: p11Tus", "                p01KarakterSatiri\n                hataSatiri\n                SKP01Tusu(tus: p11Tus"),
    ("M11 grafik turun iv'sini okumaz", KAL, "SKTrainTpSlGorunurDurumu(t.gorunurDurum)?.iv { return", "SKTrainTpSlGorunurDurumu(t.gorunurDurum)?.sembol { return"),
    ("M12 VoiceOver adı yok", KAL, '            .accessibilityLabel(Text(verbatim: AppLocale.t("sk.train.p11.mum", value: "CANDLE")))\n', ""),
    ("M13 tuş önizlemesiz hep açık", KAL, "private var p11Tus: SKP01Sunum.Tus { tpSlTus(p11OnizlemeHali) }", "private var p11Tus: SKP01Sunum.Tus { tpSlTus(.canli) }"),
    ("M14 P11 ÜCRET ÷ R çubuğu yok", KAL, "        SKOlcekCubugu(oran: oran, rol: .amber, boyut: .orta)\n", ""),
    # ── I-P11a kalan: ara hâller · veri · Y1 · kopuş · ritim · VOID ──
    # I-P12a: P12 önizleme hâli aynı ifadeyi taşır (`p12OnizlemeHali`) → çapa P11'in öneki ile tekil.
    ("M15 ATR yokken START açık", KAL, "if let o = p11Gecerli { return o.canli == nil ? .fiyatYok : (o.atr == nil || o.plan == nil ? .bekleniyor : .canli) }",
     "if let o = p11Gecerli { return o.canli == nil ? .fiyatYok : .canli }"),
    ("M16 OFFLINE'da START açık", KAL, "if let o = p11Gecerli { return o.canli == nil ? .fiyatYok : (",
     "if let o = p11Gecerli { return o.canli == nil ? .canli : ("),
    ("M17 LOADING sözü P01'in", KAL, 'bekleniyorMetni: AppLocale.t("sk.train.p11.yukleniyor", value: "LOADING")) {', "bekleniyorMetni: nil) {"),
    ("M18 istemci ÜCRET ÷ R hesaplar", KAL, "            p11UcretR(p?.ucretOrani)\n", "            p11UcretR(p.map { Double($0.ucretSlP1x) / 10_000 })\n"),
    ("M19 bilet BREAK-EVEN çizer", KAL, "            p11UcretR(g?.ucretOrani)\n", "            p11UcretR(g?.ucretOrani)\n            if let p = g?.plan { SKTrainPlanSatirlari(rrBrut: p.rrBrut, rrNet: p.rrNet, basaBas: (p.basaBas.d, p.basaBas.p, p.basaBas.x)) }\n"),
    ("M20 kopuşta hep OFFLINE", KAL, "                if d == .canli {\n", "                if false {\n"),
    ("M21 P01 kopuş eşi yok", KAL, '                if g.ders == "P05" {', '                if g.ders != "P11" {'),
    ("M22 önizleme seçimsiz", KAL, "p11Onizleme(seferId: baglam.sefer.id, iv: s.iv, slAtr: s.slAtr)", "p11Onizleme(seferId: baglam.sefer.id, iv: s.iv, slAtr: 1)"),
    ("M23 görev stop'u izlemez", KAL, "iv: p11Secim?.iv, slAtr: p11Secim?.slAtr)) {", "iv: p11Secim?.iv, slAtr: nil)) {"),
    ("M24 arka planda sorar", KAL, "        guard case .p11? = kip, baglam.sefer.durum == .acik else { return false }\n        return gorunur && onde", "        guard case .p11? = kip, baglam.sefer.durum == .acik else { return false }\n        return true"),
    ("M25 açık turda bilet seçimden", KAL, '        if let t = surenTur, let sl = t.karar["slAtr"]?.sayi {', '        if false, let t = surenTur, let sl = t.karar["slAtr"]?.sayi {'),
    ("M26 VOID satırı yok", KAL, "           son.durum == .void {", "           son.durum == .bilinmeyen {"),
    ("M27 tablo hedef net okumaz", KAL, "Text(verbatim: Self.pnl(a.hedefNetP1x, dil)).foregroundStyle(SKTrainPara.renk(a.hedefNetP1x))", 'Text(verbatim: "—").foregroundStyle(SKTrainPara.renk(a.hedefNetP1x))'),
    ("M28 eşik satırı yok", KAL, '            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p11.esik"', '            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p11.esikX"'),
    ("M30 375 fikstürü elle düzenlenir", "CryptoHighway/SK/Train/SKP11aGenislikFiksturu.swift", '"karar":{"iv":"1m","slAtr":0.5}', '"karar":{"iv":"1m","slAtr":3}'),
    ("M30b 375 bileti dolumu elle düzenlenir (X15)", "CryptoHighway/SK/Train/SKP11aGenislikFiksturu.swift", '"adet":"0.562306"', '"adet":"0.5"'),
    ("M31 375 bileti gerçek bileşen değil", "CryptoHighway/SK/Train/SKP11aGenislikParcalari.swift", "AnyView(K.p11Bileti(t))", "AnyView(Text(verbatim: t.id))"),
    ("M32 375 ölçümü kart parçalarını atlar", "CryptoHighway/SK/Train/SKP11GenislikOlcumu.swift", "return p + SKP11aGenislikParcalari.parcalar()", "return p"),
    ("M33 eşik fiyat biçimiyle", KAL, "SKSanalDolar.metin(e.d, dil: dil)", "SKSanalDolar.fiyat(e.d, dil: dil)"),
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


# Mutasyon betiği nöbet DEĞİL (süit keşif desenini taşımaz). Elle koşum: python3 tools/numbers/sk_p11_ucret_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)

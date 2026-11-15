#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — sk_p10_tahmin_guard.py (iOS I-P10a, 2026-11-05). Her mutant kendi yasasını kırmalı; kaynak her
mutanttan sonra bayt bayt geri konur (SHA). Nöbet DEĞİLDİR. Koşarken aynı ağaçta düzenleme yapma.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("sk_p10_tahmin_guard.py")
T = KOK / "CryptoHighway/SK/Train"
P = T / "SKP10Parcalari.swift"
K = T / "Kalip/SKKalipIkili.swift"
G = T / "SKTrainGrafigi+IkiCizgi.swift"
S = T / "SKTurDurumu.swift"
O = T / "SKDersOynatici.swift"

MUTANTLAR = [
    ("M1 bekleyen tahmin kapısı düşer", "D", P, "        if bekleyenVar { return .kapi(.BEKLEYEN_VAR) }\n", ""),
    ("M2 OFFLINE aynı coinden önce", "D", P, "        if a == b { return .kapi(.AYNI_COIN) }\n        if okunamadi { return .kapi(.OFFLINE) }",
     "        if okunamadi { return .kapi(.OFFLINE) }\n        if a == b { return .kapi(.AYNI_COIN) }"),
    ("M3 120 günün çizgisi de çizilir", "D", P, "pencereler.filter { $0 < uzun && $0 < n }", "pencereler.filter { $0 < n }"),
    ("M4 dikey bir bar kayar", "D", P, ".map { ($0, t[n - $0]) }", ".map { ($0, t[n - $0 - 1]) }"),
    ("M5 pencere sonu bugünün açık mumu", "D", P, "(pencereMs - Double(nmax) * ivms, pencereMs - ivms)", "(pencereMs - Double(nmax) * ivms, pencereMs)"),
    ("M6 kapı kapalıyken gövde kurulur", "D", P, "        guard sebep == nil, let a, let b, let o, let adim else { return nil }",
     "        guard let a, let b, let o, let adim else { return nil }"),
    ("M7 anlık ölçüm zil çalar", "D", P, "yeni.filter { eski[$0.id] == .bekliyor && $0.st != .bekliyor }", "yeni.filter { eski[$0.id] != $0.st || $0.st != .bekliyor }"),
    ("M8 ıska kazanç sesi", "D", P, "(t.isabet == true ? .kazanc : .kayip)", "(t.isabet == false ? .kazanc : .kayip)"),
    ("M9 önizleme servis çağrısından geçmez", "K", K, "SKTrainServisi.ortak.ikiliOnizleme(", "SKTrainServisi.ortak.ikiliOnizlemeX("),
    ("M10 açıldı satırı düşer", "K", K, '"sk.train.p10.acildi"', '"sk.train.p10.acildiX"'),
    ("M11 iki çizgi kendi mumunu çeker", "K", G, "        let veri: IkiCizgiVerisi\n", "        let veri: IkiCizgiVerisi\n        let kaynak = MarketService.self\n"),
    ("M12 gömülü LOCKING sözü", "A", K, 'SKPiyasaBirincilTus(metin: AppLocale.t(mesgul ? "sk.train.p10.kilitleniyor" : "sk.train.p10.kilitle"),',
     'SKPiyasaBirincilTus(metin: mesgul ? "LOCKING…" : AppLocale.t("sk.train.p10.kilitle"),'),
    ("M16 yinelenen kimlikte çöker (Q6)", "D", P, "Dictionary(ts.map { ($0.id, $0.st) }, uniquingKeysWith: { _, son in son })",
     "Dictionary(uniqueKeysWithValues: ts.map { ($0.id, $0.st) })"),
    ("M15 meşgul sözü düşer (K2)", "K", K, 'AppLocale.t(mesgul ? "sk.train.p10.kilitleniyor" : "sk.train.p10.kilitle")', 'AppLocale.t("sk.train.p10.kilitle")'),
    ("M13 iOS'ta doğan P10 sözü", "A", P, 'AppLocale.t("sk.train.p10.olcumKapali")', 'AppLocale.t("sk.train.p10.olcumKapaliBaslik")'),
    ("M14 dikeyler sunucu zamanından değil", "K", K, "SKP10Saf.dikeyler(t: s.t, pencereler: pencereler).map", "[(gun: 15, zamanMs: s.t[0])].map"),
    # P10 KUYRUK K2 — oynatıcı şeridinin ikili etiketi.
    ("M17 şerit dizinin ilk tahmininin çifti (odak değil)", "D", P, "        if let t = odak(g.tahminler) { return (t.a, t.b) }",
     "        if let t = g.tahminler.first { return (t.a, t.b) }"),
    ("M18 şerit son çifte düşmez", "D", P, "        return g.sayac.sonCift.map { ($0.a, $0.b) }", "        return nil"),
    ("M19 çift yokken yer tutucu çift uydurulur", "D", P, "        return g.sayac.sonCift.map { ($0.a, $0.b) }",
     '        return g.sayac.sonCift.map { ($0.a, $0.b) } ?? ("BTC", "—")'),
    ("M20 şerit ikiliyi ayırmaz (BTCUSDT · —)", "K", S, "        if kalip == .ikili {\n            return SKP10Saf.seritCifti",
     "        if kalip == .ikili && false {\n            return SKP10Saf.seritCifti"),
    ("M21 şerit kendi çift biçimini kurar", "K", S, ".map { SKP10Sunum.cift($0.a, $0.b) }", '.map { $0.a + " · " + $0.b }'),
    # P10 KUYRUK K14 — canlı rozetin coini.
    ("M22 rozet çiftin ikinci bacağını izler", "D", P, "{ seritCifti(g)?.a }", "{ seritCifti(g)?.b }"),
    ("M23 rozet şeritten ayrı kaynak (yalnız son çift)", "D", P, "{ seritCifti(g)?.a }", "{ g?.sayac.sonCift?.a }"),
    ("M24 rozet ikiliyi ayırmaz (BTCUSDT)", "K", O, "        if let tur, tur.kalip == .ikili {", "        if let tur, tur.kalip == .ikili && false {"),
    ("M25 çift yokken yer tutucuya düşer", "K", O, "        } else if let tur {", "        }\n        if let tur {"),
    # ── P10 KUYRUK K7 (sürgü sınırı 1/STEP) · K8 (önizleme 4xx satırı) ──
    ("M27 sürgü sınırı gömülü ±20", "K", P, "min: -sinir, max: sinir, adim: 1", "min: -20, max: 20, adim: 1"),
    ("M28 sürgü sınırı STEP'ten değil", "K", P, "let sinir = SKP10Saf.adimSiniri(step: step)", "let sinir = 20"),
    ("M29 sınır yuvarlanmaz (1/3 → 2)", "D", P, "return Int((1 / step).rounded())", "return Int(1 / step)"),
    ("M30 geçersiz STEP sınır uydurur", "D", P, "guard step > 0, step.isFinite else { return 0 }", "guard step.isFinite else { return 20 }"),
    ("M31 önizleme 4xx yine internal", "K", K, "onizlemeSunucuHatasi = SKP09Saf.sunucuHatasi(durum: st)", "onizlemeSunucuHatasi = st == 429 ? .sinirli : .sunucu"),
    ("M32 önizleme satırı kalıpta seçilir", "K", K, "Text(verbatim: s.metin)",
     'Text(verbatim: s == .sinirli ? s.metin : AppLocale.t("errors.backend.internal", value: "An internal server error occurred"))'),
    ("M33 kare 3 kilit anı yalnız saat (K24)", "K", P, "SKP10KarneSunum.saatMetni(t.kilitMs, .current, dil: dil, simdi: SKTrainZaman.simdi(Date()))",
     "SKP10Saf.saat(t.kilitMs, dilim: .current)"),
    ("M37 şerit sayacı eski sefer sayacı", "K", S, "        if kalip == .ikili {\n            let s = SKP10Saf.seritSayaci",
     "        if kalip == .ikili && false {\n            let s = SKP10Saf.seritSayaci"),
    ("M38 tur var ama çözülemedi → uydurma 0", "D", P, "        guard !turVar, let turBoyu, turBoyu >= 1 else { return nil }",
     "        guard let turBoyu, turBoyu >= 1 else { return nil }"),
    ("M39 şerit ders sabitini sunucu yerine okur", "D", P, "        if let g { return (g.sayac.olculen, g.sayac.boyu) }",
     "        if let g, let turBoyu { return (g.sayac.olculen, turBoyu) }"),
    ("M40 düğme altına fiyat geri gelir", "K", P, "            SKSegmentSecici(ogeler: birinciler.map { .init(deger: $0, ad: $0) }",
     "            SKSegmentSecici(ogeler: birinciler.map { .init(deger: $0, ad: $0, alt: fiyat($0)) }"),
    ("M41 fiyat satırı seçilmemiş coin de yazar", "D", P, "        return a + \" \" + f(a) + \" · \" + b + \" \" + f(b)",
     "        return fiyatlar.keys.sorted().map { $0 + \" \" + f($0) }.joined(separator: \" · \")"),
    ("M34 defter satırı kilit anı yalnız saat (T2)", "K", P,
     "Text(verbatim: SKP10KarneSunum.saatMetni(tahmin.kilitMs, .current, dil: dil, simdi: SKTrainZaman.simdi(Date())))",
     "Text(verbatim: SKP10Saf.saat(tahmin.kilitMs, dilim: .current))"),
    ("M35 defter satırında kilit anı yok (T2)", "K", P,
     "                Text(verbatim: SKP10KarneSunum.saatMetni(tahmin.kilitMs, .current, dil: dil, simdi: SKTrainZaman.simdi(Date())))\n                    .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()\n", ""),
    ("M36 kilit anı etiket rolünde (karne defterinden ayrı)", "K", P,
     "simdi: SKTrainZaman.simdi(Date())))\n                    .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()\n            }",
     "simdi: SKTrainZaman.simdi(Date())))\n                    .rdlYazi(.etiket).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()\n            }"),
    ("M26 başlık sembolü eski dizeden", "K", O, "Self.canliSembol(tur: durum.guncelTur, ders: durum.ders)",
     "Self.canliSembol(tur: durum.guncelTur.map { _ in nil }, ders: durum.ders)"),
    # P10 KUYRUK K19 — tahmin sürgüsünün VoiceOver adı/değeri.
    ("M42 sürgü «LEVERAGE» der", "K", P, "erisimEtiketi: etiket, erisimDegeri: deger,",
     'erisimEtiketi: AppLocale.t("sk.train.p08.kaldirac"), erisimDegeri: deger,'),
    ("M43 dokunulmadan «0» der", "K", P, "erisimEtiketi: etiket, erisimDegeri: deger,", 'erisimEtiketi: etiket, erisimDegeri: String(adim ?? 0),'),
    ("M44 değer ekrandakinden ayrı biçim", "K", P, "let deger = SKP10Sunum.r(adim.map { Double($0) * step }, dil: dil)",
     "let deger = adim.map { String(Double($0) * step) } ?? \"—\""),
    # KARAR 97 Ek 1 · X252
    ("M45 anlık görüntü CANLI der", "K", K, "fiyatlar[a] != nil || fiyatlar[b] != nil ? .sonIslem : .baglaniyor",
     "fiyatlar[a] != nil || fiyatlar[b] != nil ? .canli : .baglaniyor"),
    ("M46 rozet spot akışa düşer", "K", K, ".preference(key: SKKalipCanliDurumu.self, value: rozetDurumu)",
     ".preference(key: SKKalipCanliDurumu.self, value: cevrimdisi ? .cevrimdisi : nil)"),
]


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return r.returncode, r.stdout


def main():
    rc, c = kos()
    if rc != 0:
        print("🔴 taban kırmızı — mutasyon anlamsız\n" + c)
        return 1
    kotu = 0
    for ad, yasa, yol, eski, yeni in MUTANTLAR:
        once = sha(yol)
        ham = yol.read_text(encoding="utf-8")
        if ham.count(eski) != 1:
            print(f"⚪ {ad}: çapa ({ham.count(eski)})")
            kotu += 1
            continue
        try:
            yol.write_text(ham.replace(eski, yeni), encoding="utf-8")
            rc, c = kos()
        finally:
            yol.write_text(ham, encoding="utf-8")
        assert sha(yol) == once, f"geri konmadı: {yol}"
        tamam = rc == 1 and f"  {yasa}" in c
        print(f"{'✅' if tamam else '🟢 KAÇTI'} · {ad} ({yasa})")
        if not tamam:
            print("   " + c.strip()[:400])
        kotu += 0 if tamam else 1
    if kos()[0] != 0:
        print("🔴 son ağaç yeşil değil")
        kotu += 1
    print(f"{len(MUTANTLAR) - kotu}/{len(MUTANTLAR)} mutasyon tuttu")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())

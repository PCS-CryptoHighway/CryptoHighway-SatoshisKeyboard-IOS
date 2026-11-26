#!/usr/bin/env python3
"""SK KOTASYON SATIRI 362 — mutasyon koşusu (sk-orkestra #362) · tools/numbers/sk_kotasyon_satiri_362_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_K362_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI
olmalı. KONTROL yeşil kalır. Y7 mutantları ayrıca `sk_p03_parcalari_549_guard` (`SK_TRAIN_KOK=<kopya>`) ile koşar
ve sonucu `549:` sütununda basılır: 549 `rol_kapisi` hangisini yakalıyor, hangisini kaçırıyor — kanıt.
Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_kotasyon_satiri_362_guard.py"
N549 = KOK / "tools/numbers/sk_p03_parcalari_549_guard.py"
SATIR = "CryptoHighway/SK/Bilesen/SKKotasyonSatiri.swift"
TUR = "CryptoHighway/SK/Train/SKTurDurumu.swift"

E_TEK = "            Text(verbatim: etiket)\n                .rdlYazi(.satirMetni)\n                .foregroundStyle(Color.rdlSoluk)\n                .skTekSatir()"
D_TEK = "            Text(verbatim: deger)\n                .rdlYazi(.satirMetni)\n                .monospacedDigit()\n                .foregroundStyle(Self.gorunenRenk(deger: deger, renk: degerRengi))\n                .skTekSatir()"
TABLO = "return tur.map { SKDefterSunum.durumRolu($0.durum, secimYazili: SKDefterSunum.secimYazili($0.gorunurDurum)).renk } ?? sefer.durum.renk"
ACIK = "        if sefer.durum != .acik { return sefer.durum.renk }\n"
CAGRI = "SKRozet(metin: rozetMetni, renk: rozetRengi, bicim: .cerceve)"
EXT = "    init(etiket: String, deger: String, bilgi: String? = nil, degerRengi: Color = .rdlMetin, etiketSarar: Bool = false) {\n        self.init("
YENI = "CryptoHighway/SK/Bilesen/SKKotasyonKisa.swift"
SON_INIT = "        self.ek = ek\n    }\n"
YARDIMCI = "SKOkumaBirimi.bir(etiket), deger: deger, bilgi: nil, degerRengi: .rdlMetin, etiketSarar: false"
EXT_HAM = "    init(etiket ham: String, deger: String, bilgi: String? = nil, degerRengi: Color = .rdlMetin, etiketSarar: Bool = false) {\n"

# (ad, dosya, eski, yeni, beklenen yasa | None = kontrol, 549 de koşsun mu)
MUTANTLAR = [
    ("Y8a etiket küçük harf", SATIR, "Text(verbatim: etiket)", "Text(verbatim: etiket.lowercased())", "H", False),
    ("Y8b değer küçük harf", SATIR, "Text(verbatim: deger)", "Text(verbatim: deger.lowercased())", "H", False),
    ("Y8c etiket büyük harf", SATIR, E_TEK, E_TEK.replace("etiket)", "etiket.uppercased())"), "H", False),
    ("Y8d etiket capitalized", SATIR, E_TEK, E_TEK.replace("etiket)", "etiket.capitalized)"), "H", False),
    ("Y8e localizedLowercase değer", SATIR, D_TEK, D_TEK.replace("deger)\n", "deger.localizedLowercase)\n"), "H", False),
    ("Y8f textCase modifier (etiket)", SATIR, E_TEK, E_TEK + "\n                .textCase(.lowercase)", "H", False),
    ("Y8g textCase ortamı (değer)", SATIR, D_TEK, D_TEK + "\n                .environment(\\.textCase, .uppercase)", "H", False),
    ("Y8h smallCaps", SATIR, D_TEK, D_TEK + "\n                .font(Font.body.smallCaps())", "H", False),
    ("Y8i ara değişken", SATIR, "    private var tekSatir: some View {\n        HStack(spacing: normalize(6)) {\n            Text(verbatim: etiket)",
     "    private var tekSatir: some View {\n        let e = etiket.uppercased()\n        return HStack(spacing: normalize(6)) {\n            Text(verbatim: e)", "H", False),
    ("Y8j init'te dönüşüm", SATIR, "        self.etiket = etiket\n", "        self.etiket = etiket.lowercased()\n", "H", False),
    ("Y8k araya sokmada dönüşüm", SATIR, E_TEK, E_TEK.replace("Text(verbatim: etiket)", 'Text(verbatim: "\\(etiket.lowercased())")'), "H", False),
    ("Y8l yardımcı fonksiyon (adsız dönüşüm)", SATIR, E_TEK, E_TEK.replace("Text(verbatim: etiket)", "Text(verbatim: SKOkumaBirimi.bir(etiket))"), "A", False),
    ("Y8m uzantı özelliği", SATIR, D_TEK, D_TEK.replace("Text(verbatim: deger)", "Text(verbatim: deger.kucuk)"), "A", False),
    ("Y8n gölgeleme", SATIR, "    private var tekSatir: some View {\n        HStack(spacing: normalize(6)) {",
     "    private var tekSatir: some View {\n        let etiket = SKOkumaBirimi.bir(self.etiket)\n        return HStack(spacing: normalize(6)) {", "B", False),
    ("Y8o init yardımcıdan geçirir", SATIR, "        self.deger = deger\n", "        self.deger = SKOkumaBirimi.bir(deger)\n", "B", False),
    ("Y8p yerelleştirilen Text", SATIR, "Text(verbatim: deger)", "Text(LocalizedStringKey(deger))", "A", False),
    ("Y8q Kotasyon çiftleri hücresi küçük harf", SATIR, "Text(verbatim: h.etiket)", "Text(verbatim: h.etiket.lowercased())", "H", False),
    ("Y8r EmptyView init değeri düşürür", SATIR, "self.init(etiket: etiket, deger: deger, bilgi: bilgi", "self.init(etiket: etiket, deger: \"\", bilgi: bilgi", "B", False),
    ("Y8s EmptyView uzantısı folding (denetci-3 #362)", SATIR, EXT, EXT_HAM + "        let etiket = ham.folding(options: .caseInsensitive, locale: nil)\n        self.init(", "H", False),
    ("Y8t EmptyView uzantısı yardımcıdan geçirir", SATIR, EXT, EXT_HAM + "        let etiket = SKOkumaBirimi.bir(ham)\n        self.init(", "B", False),
    ("Y8u EmptyView uzantısı applyingTransform Any-Upper", SATIR, EXT, EXT_HAM + '        let etiket = ham.applyingTransform(StringTransform("Any-Upper"), reverse: false) ?? ham\n        self.init(', "H", False),
    ("Y8v EmptyView uzantısı ikinci ifade", SATIR, EXT, EXT.replace("        self.init(", "        _ = SKOkumaBirimi.bir(etiket)\n        self.init("), "B", False),
    ("Y8w EmptyView uzantısında ikinci init", SATIR, "extension SKKotasyonSatiri where Ek == EmptyView {\n",
     "extension SKKotasyonSatiri where Ek == EmptyView {\n    init(ham: String) { self.init(etiket: SKOkumaBirimi.bir(ham), deger: \"\") }\n", "B", False),
    ("Y8x Ciftleri hücresi folding", SATIR, "Text(verbatim: h.etiket)", "Text(verbatim: h.etiket.folding(options: .caseInsensitive, locale: nil))", "H", False),
    ("Y8y Ciftleri hücresi uzantı özelliği", SATIR, "Text(verbatim: h.deger)", "Text(verbatim: h.deger.kucuk)", "A", False),
    ("Y8z Ciftleri alt alta hücreyi dönüştürür", SATIR, "SKKotasyonSatiri(etiket: h.etiket, deger: h.deger,", "SKKotasyonSatiri(etiket: SKOkumaBirimi.bir(h.etiket), deger: h.deger,", "A", False),
    ("Y8α uppercaseMapping skaler", SATIR, "Text(verbatim: h.etiket)", "Text(verbatim: String(h.etiket.unicodeScalars.flatMap { $0.properties.uppercaseMapping }))", "H", False),
    ("Y8β kUpperCaseType font özelliği", SATIR, D_TEK, D_TEK + "\n                .font(Font(UIFont(descriptor: d.addingAttributes([.featureSettings: [[.type: kUpperCaseType]]]), size: 12)))", "H", False),
    ("Y8γ CFStringUppercase", SATIR, "        self.etiket = etiket\n", "        let m = NSMutableString(string: etiket); CFStringUppercase(m, nil)\n        self.etiket = etiket\n", "H", False),
    ("Y8δ tipli kapanış gölgesi", SATIR, "    private var tekSatir: some View {\n", "    private var tekSatir: some View {\n        let _ = { (etiket: String) in etiket }\n", "B", False),
    ("Y7g ikinci renk kaynağı aynı dosyada", TUR, "    private var rozetRengi: Color {", "    var rozetYedek: Color { sefer.durum.renk }\n    private var rozetRengi: Color {", "R", True),
    ("Y7h rozetRengi #if DEBUG kopya", TUR, "    private var rozetRengi: Color {\n", "    private var rozetRengi: Color {\n        #if DEBUG\n        return sefer.durum.renk\n        #endif\n", "R", True),
    ("Y7i çağıran boşluklu durum .renk", TUR, CAGRI, "SKRozet(metin: rozetMetni, renk: (tur?.durum)?.renk ?? sefer.durum .renk, bicim: .cerceve)", "R", True),
    ("Y8ε struct içi bağlamsal-where ikinci init (aşırı yükleme)", SATIR, SON_INIT,
     SON_INIT + "\n    init(etiket: String, deger: String) where Ek == EmptyView {\n        self.init(etiket: " + YARDIMCI + ") { EmptyView() }\n    }\n", "B", False),
    ("Y8ζ struct içi ikinci init (ek'li)", SATIR, SON_INIT,
     SON_INIT + "\n    init(etiket: String, deger: String, @ViewBuilder ek: @escaping () -> Ek) {\n        self.init(etiket: " + YARDIMCI + ", ek: ek)\n    }\n", "B", False),
    ("Y8η statik fabrika .init(etiket: yardımcı)", SATIR, SON_INIT,
     SON_INIT + "\n    static func kisa(_ e: String, _ d: String) -> Self where Ek == EmptyView { .init(etiket: SKOkumaBirimi.bir(e), deger: d) }\n", "B", False),
    ("Y8θ where'siz ikinci extension + init", SATIR, "// SK-KOTASYON-CIFTLERI:BAS",
     "extension SKKotasyonSatiri {\n    init(etiket: String, deger: String, @ViewBuilder ek: @escaping () -> Ek) {\n        self.init(etiket: " + YARDIMCI + ", ek: ek)\n    }\n}\n\n// SK-KOTASYON-CIFTLERI:BAS", "B", False),
    ("Y8ι başka dosyada extension init (lowercased)", YENI, None,
     "import SwiftUI\n\nextension SKKotasyonSatiri where Ek == EmptyView {\n    init(etiket: String, deger: String) {\n        self.init(etiket: etiket.lowercased(), deger: deger, bilgi: nil, degerRengi: .rdlMetin, etiketSarar: false) { EmptyView() }\n    }\n}\n", "B", False),
    ("Y8κ Hucre elle init dönüşümle", SATIR, "        var renk: Color = .rdlMetin\n    }",
     "        var renk: Color = .rdlMetin\n        init(etiket: String, deger: String, bilgi: String? = nil, renk: Color = .rdlMetin) { self.etiket = SKOkumaBirimi.bir(etiket); self.deger = deger; self.bilgi = bilgi; self.renk = renk }\n    }", "B", False),
    ("VAKUM body adı değişti", SATIR, "    var body: some View {\n        if etiketSarar", "    var govde: some View {\n        if etiketSarar", "V", False),
    ("VAKUM bileşen adı değişti", SATIR, "struct SKKotasyonSatiri<Ek: View>: View {", "struct SKKotasyonSatiri2<Ek: View>: View {", "V", False),
    ("VAKUM rozetRengi adı değişti", TUR, "    private var rozetRengi: Color {", "    private var rozetRenk: Color {", "V", True),
    ("Y7a şerit eski yol (549 M35)", TUR, TABLO, "return tur?.durum.renk ?? sefer.durum.renk", "R", True),
    ("Y7b erken dönüş, tablo ölü kod", TUR, ACIK, ACIK + "        if tur != nil { return tur!.durum.renk }\n", "R", True),
    ("Y7c tablo başka özellikte, rozet eski yol", TUR, "        " + TABLO + "\n    }\n",
     "        return tur?.durum.renk ?? sefer.durum.renk\n    }\n    private var oluRenk: Color {\n        " + TABLO + "\n    }\n", "R", True),
    ("Y7d çağıran rozetRengi'ni atlar", TUR, CAGRI, "SKRozet(metin: rozetMetni, renk: tur?.durum.renk ?? sefer.durum.renk, bicim: .cerceve)", "R", True),
    ("Y7e çağıran sefer rengini verir", TUR, CAGRI, "SKRozet(metin: rozetMetni, renk: sefer.durum.renk, bicim: .cerceve)", "R", True),
    ("Y7f açık sefer dalı düştü", TUR, ACIK, "", "R", True),
    ("KONTROL yorumda lowercased", SATIR, "    var body: some View {\n", "    // lowercased() · uppercased() · .textCase(.lowercase) yorumda serbest\n    var body: some View {\n", None, False),
    ("KONTROL boşluksuz Text(verbatim:etiket)", SATIR, "Text(verbatim: etiket)", "Text(verbatim:etiket)", None, False),
    ("KONTROL init atama sırası", SATIR, "        self.etiket = etiket\n        self.deger = deger\n", "        self.deger = deger\n        self.etiket = etiket\n", None, False),
    ("KONTROL renk: self.rozetRengi", TUR, "renk: rozetRengi,", "renk: self.rozetRengi,", None, True),
    ("KONTROL rozetRengi yorumu", TUR, ACIK, "        // tur?.durum.renk yorumda serbest\n" + ACIK, None, True),
]


def kos(betik: Path, env_ad: str, kok: Path) -> tuple[int, str]:
    p = subprocess.run([sys.executable, str(betik)], capture_output=True, text=True, env=dict(os.environ, **{env_ad: str(kok)}), timeout=300)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-k362-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway",
                        ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.ttf", "*.otf", "*.mp3", "*.wav", "*.m4a", "*.caf"))
        k, c = kos(NOBET, "SK_K362_KOK", kopya)
        k5, c5 = kos(N549, "SK_TRAIN_KOK", kopya)
        print(f"M0 temiz kopya 362 exit={k} · 549 exit={k5}")
        if k != 0 or k5 != 0:
            print(c, c5, sep="\n")
            return 1
        for ad, dosya, eski, yeni, beklenen, y549 in MUTANTLAR:
            p = kopya / dosya
            if eski is None:
                if p.exists():
                    print(f"🔴 {ad}: yeni dosya zaten var ({dosya})")
                    continue
                t = None
                p.write_text(yeni, encoding="utf-8")
            else:
                t = p.read_text(encoding="utf-8")
                if eski not in t:
                    print(f"🔴 {ad}: çapa yok ({dosya})")
                    continue
                p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            try:
                k, c = kos(NOBET, "SK_K362_KOK", kopya)
                ek = ""
                if y549:
                    k5, c5 = kos(N549, "SK_TRAIN_KOK", kopya)
                    l5 = next((l for l in c5.splitlines() if "(l)" in l), c5.splitlines()[-1] if c5 else "")
                    ek = f"  │ 549: {'KIRMIZI' if k5 else ('yeşil' if beklenen is None else 'yeşil (KAÇIRDI)')} {l5.strip()[:90]}"
            finally:
                if t is None:
                    p.unlink()
                else:
                    p.write_text(t, encoding="utf-8")
            if beklenen is None:
                ok = k == 0
            else:
                ok = k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines())
            tamam += ok
            ilk = next((l for l in c.splitlines() if beklenen and l.startswith(beklenen + " ")), c.splitlines()[-1] if c else "")
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} ({beklenen or 'kontrol'}) {ilk[:110]}{ek}")
    temiz = subprocess.run(["git", "-C", str(KOK), "status", "--porcelain", "--", "CryptoHighway"], capture_output=True, text=True, timeout=60).stdout.strip()
    print(f"depo CryptoHighway/ git status: {'temiz' if not temiz else temiz}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) and not temiz else 1


raise SystemExit(main())

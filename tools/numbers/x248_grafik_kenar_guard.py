#!/usr/bin/env python3
"""X248 + X249 GRAFİK KENAR ETİKETLERİ · SESSİZ COİNDE TAZELİK (2026-11-14) · mutasyon: x248_grafik_kenar_mutasyon.py

Kök (TF 2017 elle deneme, `TF-2017-kanit/elle-deneme/RAPOR.md` S1 · S2 · S6 · S8 · S9 · S10):
  S1  zaman ekseninde kenardaki etiket kırpılıyordu («13:00» → «3:00»): LWC 4.0 uç etiketi yalnız ilk / son VERİ mumunun
      yakınında içeri kaydırır; X231 görünümü ve her kaydırma ilk mumu ekran dışına alır.
  S6  fiyat ekseninin üst sayısı yarım kesik: `entireTextOnly` kapalıydı.
  S2  coin değişince eksen eski coinin sayılarıyla kalıyordu (LWC boş `setData`da ölçeği sıfırlamaz); sessiz coinde
      (LAST TRADE) mum yokken «Grafik yükleniyor…» hiç çıkmıyordu.
  S8  başlık deponun tikini, grafik satırı grafiğin kendi son noktasını okuyordu — iki ayrı an, iki ayrı fiyat.
  S9b sessizken başlık fiyatı soluk, grafikteki son değer etiketi parlak.
  S10 çip adı tazelik yazısına geçiyor, çip genişleyip şeridi kaydırıyordu.

  E1 FİYAT EKSENİ TAM ETİKET — `TradingChart.makeUIView` sağ ölçeği `entireTextOnly: true` taşır.
  E2 ZAMAN EKSENİ KURULUMU — `SKEksenJS.tamEtiket` yalnız `lightweightChartsDidLoad` içinde, `tickMarkFormatter:
     .javaScript(SKEksenJS.tamEtiket)` ile, dosyada TEK kez yazılır (kurulum seçeneğinde değil: WKErrorDomain 5).
  J1 DAVRANIŞ (jsc) — `tamEtiket` sahte tuvalde: ortalı metin tuvale (1 pt payla) tam sığmıyorsa çizilmez, sığıyorsa
     çizilir (sol · sağ · ölçekli dönüşüm), ortalı olmayan metne dokunmaz, iki kez kurulunca bir kez sarar, biçimleyici
     `null` döner; `bosBicimleyici` her sayıya '' döner.
  E3 BOŞ SERİDE EKSEN — anahtar değişip veri yokken `coordinator.eksenBosalt()` çağrılır; `eksenBosalt` boş
     biçimleyiciyi yazar ve `eksen = nil` yapar; `eksenUygula` `eksenBos = false` yapar.
  K1 SESSİZDE YÜKLENİYOR — katman `satir`ı `.sonIslem` dalına yalnız `mumVar` iken girer (mum yoksa yükleme sözü).
  K2 TEK KAYNAK — katman `satir`ı `tik` + `yasMs` alır; `.sonIslem` ve `.cevrimdisi` dallarında önce tik (başlığın sırası),
     sonra `SKGrafikSonNokta`; başlık (`SKGrafikBasligi`) `.sonIslem`de de önce tik okur; `tikten` yaşı tam saniyeye indirir.
  K3 SOLUK SON DEĞER — `TradingChart.sonDegerSolukHex` var; `SKFiyatGrafigi` ve `SKTrainGrafigi` onu
     `sonIslem && !cevrimdisi ? SKGrafikCanlilikKatmani.solukRenk : nil` ile verir; katman `sonIslem`i yalnız değişince
     yazar (`.onChange(of: durum == .sonIslem`); `updateLast` son değer çizgisine yalnız soluk hâlde dokunur.
  C1 ÇİP ADI YERİNDE — `SKPazarKarti` adı koşulsuz yazar (`Text(ad)`); yaş metni `.frame(width: 0` içinde (genişliğe girmez).
  P1 PERF — değişen dört dosyada yeni `Timer` / `.publish(every` / `TimelineView` yok (X247: açılış ekranına sürekli iş yok).
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, çıpalar bulunur, jsc koşar; değilse ⚪ (çıkış 2).

Kök: `SK_X248_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X248_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
GRAFIK = UYG / "NewComponents" / "Crypto" / "TradingChart.swift"
FIYAT = UYG / "SK" / "Terminal" / "SKFiyatGrafigi.swift"
TRAIN = UYG / "SK" / "Train" / "SKTrainGrafigi.swift"
PAZAR = UYG / "SK" / "Terminal" / "SKPazarListesi.swift"
KOKU = UYG / "SK" / "Terminal" / "SKTerminalKoku.swift"
JSC = Path("/System/Library/Frameworks/JavaScriptCore.framework/Versions/Current/Helpers/jsc")
YASALAR = ("E1", "E2", "J1", "E3", "K1", "K2", "K3", "C1", "P1", "V1")


def yorumsuz(s: str) -> str:
    """`//` ve `/* */` yorumlarını boşlukla örter; dize içi korunur; satır yapısı korunur."""
    out, i, n, dize = [], 0, len(s), False
    while i < n:
        c = s[i]
        if dize:
            out.append(c)
            if c == "\\" and i + 1 < n:
                out.append(s[i + 1]); i += 2; continue
            if c in '"\n':
                dize = False
            i += 1
        elif c == '"':
            dize = True; out.append(c); i += 1
        elif s.startswith("//", i):
            j = s.find("\n", i); j = n if j < 0 else j
            out.append(" " * (j - i)); i = j
        elif s.startswith("/*", i):
            j = s.find("*/", i + 2); j = n if j < 0 else j + 2
            out.append(re.sub(r"[^\n]", " ", s[i:j])); i = j
        else:
            out.append(c); i += 1
    return "".join(out)


def govde(s: str, bas: str) -> str | None:
    """`bas` ile başlayan bildirimin `{ … }` gövdesi (süslü sayımı)."""
    i = s.find(bas)
    if i < 0:
        return None
    j = s.find("{", i)
    if j < 0:
        return None
    d = 0
    for k in range(j, len(s)):
        if s[k] == "{":
            d += 1
        elif s[k] == "}":
            d -= 1
            if d == 0:
                return s[j:k + 1]
    return None


def sabit(s: str, ad: str) -> str | None:
    """`static let <ad> = "…" + "…"` dize birleşimi (kaçışsız dizeler)."""
    m = re.search(rf"static let {ad} = ((?:\s*\+?\s*\"[^\"\\\n]*\")+)", s)
    if not m:
        return None
    return "".join(re.findall(r"\"([^\"\\\n]*)\"", m.group(1)))


JS_SINAV = r"""
var cizilen = [];
function CanvasRenderingContext2D() {}
CanvasRenderingContext2D.prototype.fillText = function (s, x) { cizilen.push(s); };
var olcum = 0;
CanvasRenderingContext2D.prototype.measureText = function (s) { olcum++; return { width: 30 }; };
CanvasRenderingContext2D.prototype.getTransform = function () { return this.T; };
var KUR = %KUR%;
var BOS = %BOS%;
var f1 = KUR, f2 = %KUR%;
function ctx(a, en, hiza) { var c = new CanvasRenderingContext2D(); c.T = { a: a, e: 0 }; c.canvas = { width: en }; c.textAlign = hiza; return c; }
function dene(a, en, hiza, x) { cizilen = []; olcum = 0; ctx(a, en, hiza).fillText('E', x, 5); return cizilen.length; }
var r = [];
r.push(['sol kenarda kesik çizilmez', dene(1, 100, 'center', 10) === 0]);
r.push(['tam sığan çizilir', dene(1, 100, 'center', 50) === 1]);
r.push(['LWC içeri kaydırdığı uç etiket (sol 0) çizilir', dene(1, 100, 'center', 15) === 1]);
r.push(['sağ kenarda kesik çizilmez', dene(1, 100, 'center', 95) === 0]);
r.push(['sağda 1 pt pay içinde çizilir', dene(1, 100, 'center', 86) === 1]);
r.push(['ölçekli tuval (3x) sağ kesik çizilmez', dene(3, 300, 'center', 95) === 0]);
r.push(['ölçekli tuval (3x) tam sığan çizilir', dene(3, 300, 'center', 50) === 1]);
r.push(['ortalı olmayan metne dokunmaz', dene(1, 100, 'left', -50) === 1]);
r.push(['iki kurulum tek sarar', dene(1, 100, 'center', 50) === 1 && olcum === 1]);
r.push(['biçimleyici null döner', typeof f1 === 'function' && f1(0, 3, 'tr-TR') === null && f2(0, 3, 'en-US') === null]);
r.push(['boş biçimleyici boş döner', typeof BOS === 'function' && BOS(1234.5) === '' && BOS(0.258) === '']);
print(JSON.stringify(r));
"""


def jsc_sinavi(yasa: dict[str, list[str]], kur: str, bos: str) -> None:
    if not JSC.is_file():
        yasa["V1"].append(f"ölçülemedi: jsc yok ({JSC})")
        return
    betik = JS_SINAV.replace("%KUR%", kur).replace("%BOS%", bos)
    with tempfile.NamedTemporaryFile("w", suffix=".js", delete=False) as f:
        f.write(betik)
    try:
        r = subprocess.run([str(JSC), f.name], capture_output=True, text=True, timeout=60)
    except (OSError, subprocess.TimeoutExpired) as e:
        yasa["V1"].append(f"jsc koşmadı: {e}")
        return
    finally:
        os.unlink(f.name)
    if r.returncode != 0 or not r.stdout.strip():
        yasa["J1"].append(f"jsc hata: {(r.stderr or r.stdout).strip()[-200:]}")
        return
    import json
    try:
        sonuc = json.loads(r.stdout.strip().splitlines()[-1])
    except ValueError:
        yasa["J1"].append(f"jsc çıktısı okunamadı: {r.stdout.strip()[-200:]}")
        return
    for ad, ok in sonuc:
        if not ok:
            yasa["J1"].append(f"tamEtiket/bosBicimleyici: {ad} TUTMADI")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    metin = {}
    for p in (GRAFIK, FIYAT, TRAIN, PAZAR, KOKU):
        try:
            metin[p] = yorumsuz(p.read_text(encoding="utf-8"))
        except OSError as e:
            yasa["V1"].append(f"okunamadı: {p.relative_to(KOK)} ({e})")
    if yasa["V1"]:
        return rapor(yasa)
    g, fg, tr, pz, kk = (metin[p] for p in (GRAFIK, FIYAT, TRAIN, PAZAR, KOKU))

    # E1
    mk = govde(g, "func makeUIView(")
    if mk is None:
        yasa["V1"].append("makeUIView gövdesi yok")
    else:
        ol = re.search(r"options\.rightPriceScale = LCPriceScaleOpts\((.*?)\)\n", mk, re.S)
        if not ol:
            yasa["V1"].append("makeUIView rightPriceScale çıpası yok")
        elif not re.search(r"entireTextOnly:\s*true", ol.group(1)):
            yasa["E1"].append("sağ fiyat ölçeği `entireTextOnly: true` taşımıyor (üst / alt sayı yarım kesik kalır)")
        if "tamEtiket" in mk:
            yasa["E2"].append("tamEtiket kurulum seçeneğinde (createChart WKErrorDomain 5 → grafik hiç yüklenmez)")

    # E2
    yuk = govde(g, "func lightweightChartsDidLoad(")
    yazim = re.findall(r"tickMarkFormatter:\s*\.javaScript\(SKEksenJS\.tamEtiket\)", g)
    if yuk is None:
        yasa["V1"].append("lightweightChartsDidLoad gövdesi yok")
    elif not re.search(r"tickMarkFormatter:\s*\.javaScript\(SKEksenJS\.tamEtiket\)", yuk):
        yasa["E2"].append("tamEtiket yüklemede (lightweightChartsDidLoad) yazılmıyor")
    if len(yazim) != 1:
        yasa["E2"].append(f"tamEtiket {len(yazim)} yerde yazılıyor (tam 1: yükleme; tik yolunda köprü çağrısı yok)")

    # J1
    kur, bos = sabit(g, "tamEtiket"), sabit(g, "bosBicimleyici")
    if kur is None or bos is None:
        yasa["V1"].append("SKEksenJS.tamEtiket / bosBicimleyici sabiti yok")
    else:
        jsc_sinavi(yasa, kur, bos)

    # E3
    gu = re.search(r"guard !candles\.isEmpty else \{(.*?)\n            \}\n", g, re.S)
    if not gu:
        yasa["V1"].append("keyChanged boş-veri dalı çıpası yok")
    elif "coordinator.eksenBosalt()" not in gu.group(1):
        yasa["E3"].append("anahtar değişip veri yokken eksen boşaltılmıyor (eski coinin sayıları kalır)")
    eb = govde(g, "func eksenBosalt(")
    if eb is None:
        yasa["E3"].append("eksenBosalt yok")
    else:
        if "SKEksenJS.bosBicimleyici" not in eb:
            yasa["E3"].append("eksenBosalt boş biçimleyiciyi yazmıyor")
        if not re.search(r"\beksen = nil\b", eb):
            yasa["E3"].append("eksenBosalt `eksen`i unutmuyor (veri gelince biçimleyici geri yazılmaz)")
    eu = govde(g, "func eksenUygula(")
    if eu is None or not re.search(r"eksenBos = false", eu):
        yasa["E3"].append("eksenUygula `eksenBos = false` yapmıyor")

    # K1 · K2
    st = govde(fg, "private func satir(")
    if st is None:
        yasa["V1"].append("katman satir() yok")
    else:
        if not re.search(r"private func satir\(_ durum: SKBeslemeDurumu, tik: TickerData\?, yasMs: Int\?\)", fg):
            yasa["K2"].append("katman satir() tik + yasMs almıyor (başlıkla ayrı kaynak)")
        si = re.search(r"if durum == \.sonIslem(.*?)\{(.*?)\n        \}", st, re.S)
        if not si:
            yasa["K1"].append(".sonIslem dalı yok")
        else:
            if not re.fullmatch(r",\s*mumVar\s*", si.group(1)):
                yasa["K1"].append(".sonIslem dalı mum yokken de giriliyor (sessiz coinde «Grafik yükleniyor…» çıkmaz)")
            d = si.group(2)
            a, b = d.find("sk.terminal.sonGorulen\""), d.find("SKGrafikSonNokta.ortak.oku")
            if a < 0 or "tik.price" not in d:
                yasa["K2"].append(".sonIslem satırı başlığın tikini (fiyat + yaş) okumuyor")
            elif b >= 0 and b < a:
                yasa["K2"].append(".sonIslem satırı grafiğin noktasını tikten ÖNCE okuyor")
        ci = re.search(r"if durum == \.cevrimdisi \{(.*?)\n        \}", st, re.S)
        if not ci:
            yasa["V1"].append(".cevrimdisi dalı yok")
        else:
            d = ci.group(1)
            a, b = d.find("SKGrafikSonNokta.tikten(tik, yasMs: yasMs"), d.find("SKGrafikSonNokta.ortak.oku")
            if a < 0 or (b >= 0 and b < a):
                yasa["K2"].append(".cevrimdisi satırı önce başlığın tikini okumuyor")
    tk = govde(fg, "static func tikten(")
    if tk is None:
        yasa["K2"].append("SKGrafikSonNokta.tikten yok")
    elif "Double(yasMs / 1000)" not in tk:
        yasa["K2"].append("tikten yaşı tam saniyeye indirmiyor (başlığın `yasMs / 1000`ü ile ayrı sayı yazılabilir)")
    bs = govde(kk, "struct SKGrafikBasligi")
    if bs is None:
        yasa["V1"].append("SKGrafikBasligi yok")
    else:
        so = re.search(r"case \.sonIslem:(.*?)case \.baglaniyor", bs, re.S)
        if not so or so.group(1).find("tik != nil") < 0 or (
                0 <= so.group(1).find("SKGrafikSonNokta") < so.group(1).find("tik != nil")):
            yasa["K2"].append("başlık .sonIslem'de önce tik okumuyor (katmanla sıra ayrıştı)")

    # K3
    if not re.search(r"var sonDegerSolukHex: String\? = nil", g):
        yasa["K3"].append("TradingChart.sonDegerSolukHex yok")
    # X272: Terminal de Train'in saf kuralını çağırır (sessiz hâl · açılışta canlı tik yokluğu; perp yok).
    if "sonDegerSolukHex: SKTrainGrafikSunum.sonDegerSoluk(sonIslem: sonIslem, cevrimdisi: cevrimdisi,\n" \
       "                                                                            perp: false, canliMark: nil,\n" \
       "                                                                            canliTikUygulandi: canliTikUygulandi)\n" \
       "                             ? SKGrafikCanlilikKatmani.solukRenk : nil)" not in fg:
        yasa["K3"].append("SKFiyatGrafigi soluk son değer rengini sessiz hâlden vermiyor")
    # X267 (KARAR 97): Train'de sessiz hâl + perp kaynakta canlı mark yokken (P08 pozisyonsuz, önbellekli mark mumu) soluk.
    if "sonDegerSolukHex: SKTrainGrafikSunum.sonDegerSoluk(sonIslem: sonIslem, cevrimdisi: cevrimdisi,\n" \
       "                                                                            perp: kaynak.perp, canliMark: kaynak.canliMark,\n" \
       "                                                                            canliTikUygulandi: canliTikUygulandi)\n" \
       "                             ? SKGrafikCanlilikKatmani.solukRenk : nil)" not in tr:
        yasa["K3"].append("SKTrainGrafigi soluk son değer rengini sessiz hâlden / perp canlı yokluğundan vermiyor (X267)")
    if "        guard !cevrimdisi else { return false }\n" \
       "        return sonIslem || !canliTikUygulandi || (perp && canliMark == nil)\n" not in tr:
        yasa["K3"].append("SKTrainGrafigi perp canlı mark yokken son değeri canlı renkte bırakıyor (X267)")
    for ad, s in (("SKFiyatGrafigi", fg), ("SKTrainGrafigi", tr)):
        if "sonIslem: $sonIslem" not in s:
            yasa["K3"].append(f"{ad} katmana sonIslem bağı vermiyor")
    if not re.search(r"\.onChange\(of: durum == \.sonIslem, initial: true\)", fg):
        yasa["K3"].append("katman sonIslem'i yalnız değişince yazmıyor")
    ul = govde(g, "func updateLast(")
    if ul is None:
        yasa["V1"].append("updateLast yok")
    elif "sonDegerCizgisiniTasi()" in ul and not re.search(r"if uygulananSonDeger != nil \{ sonDegerCizgisiniTasi\(\) \}", ul):
        yasa["K3"].append("updateLast son değer çizgisine LIVE hâlde de dokunuyor (tik başına köprü çağrısı)")

    # C1
    kart = govde(pz, "struct SKPazarKarti")
    if kart is None:
        yasa["V1"].append("SKPazarKarti yok")
    else:
        if not re.search(r"\n\s*Text\(ad\)\n", kart):
            yasa["C1"].append("çip adı koşulsuz yazılmıyor (tazelik yazısı adın yerine geçer)")
        if re.search(r"sonGorulen \?[^\n]*\n?[^\n]*:\s*ad\)", kart):
            yasa["C1"].append("çip adı tazelik yazısıyla yer değiştiriyor")
        if not re.search(r"\.frame\(width: 0, alignment: \.trailing\)", kart):
            yasa["C1"].append("çip yaşı sıfır genişlikli çerçevede değil (çip genişler, şerit kayar)")

    # P1
    for p, s in ((GRAFIK, g), (FIYAT, fg), (PAZAR, pz), (TRAIN, tr)):
        for desen in (r"\bTimer\.", r"\.publish\(every", r"TimelineView"):
            if re.search(desen, s):
                yasa["P1"].append(f"{p.name}: {desen} (yeni periyodik iş)")

    return rapor(yasa)


def rapor(yasa: dict[str, list[str]]) -> int:
    print("X248 GRAFİK KENAR · SESSİZ COİN TAZELİK")
    for k in YASALAR:
        print(f"  {'✅' if not yasa[k] else ('⚪' if k == 'V1' else '🔴')} {k}" + ("" if not yasa[k] else ": " + " · ".join(yasa[k])))
    if yasa["V1"]:
        print("⚪ ÖLÇÜLEMEDİ")
        return 2
    if any(yasa[k] for k in YASALAR):
        print("🔴 KIRMIZI")
        return 1
    print("✅ YEŞİL")
    return 0


if __name__ == "__main__":
    sys.exit(main())

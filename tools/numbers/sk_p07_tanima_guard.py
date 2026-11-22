#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — P07 TANIMA TURU (P07-PLAN §3 I-P07a Dalga 1, orkestra 938ef051, 2026-11-01)
═══ NEDEN VAR ══════════════════════════════════════════════════════════════
P07 oynatıcısı boş iskeletti. Kare 2 (üç parite, mini merdiven, ▲▼ tahmin, LOCK & SELL, satış sayacı) şimdi çizilir.
Dersin cevabı SIRADADIR (derin · orta · sığ): istemci grup sırasıyla çizerse oyuncu okumadan bilir. Kurallar:
  P1 SIRA      — sütunlar YALNIZ `gorunurDurum.sira`dan; `TurDto.sembol` (grup sırasıyla birleşik) hiçbir yerde
                 okunmaz/bölünmez; kilit gövdesi `g.sira` üstünden.
  P2 HESAP YOK — merdiven noktaları, eksen, hacim ve tutar sunucudan/sabitten; istemci toplamaz, ölçek seçmez
                 (KARAR 61 · `sk_train_guard` T1'in P07 eki): bu alanlara aritmetik işleç değmez, `reduce` yok.
  P3 BASAMAK   — tahmin yalnız sunucunun `merdiven` basamağı: dokunuş `enYakinBasamak`, ▲▼ `adim`; gövde
                 `kilitGovdesi` (eksik/basamak dışıysa gitmez); anahtar yalnız `tahminler` (Server
                 `OyuncuKilitGovdesiSemasi`), tur açılışı `{}` (Server `OyuncuTurGovdesiSemasi`).
  P4 KAPI      — LOCK `bekleme == nil && !mesgul`; bir paritenin defteri yoksa OFFLINE + sebep satırı (KARAR 97).
  P5 SAYAÇ     — hedef `dolumEnErkenMs`, «şimdi» SUNUCU saati; 0'da «READING THE BOOK…» (§4 S5), 00'da donmaz.
  P6 RİTİM     — önizleme `YENILEME_TUR_MS`'de bir, yalnız tahmin aşamasında + ekranda + öndeyken (kilitte durur);
                 IstekGeriCekilme; dolum yoklaması 1 sn × en çok `dolumYoklamaSiniri`, okuma hatasında durur.
  P7 DERİNLİK  — merdiven SwiftUI `Canvas` (§4 S2 · KARAR 142 istisnası); P07 dosyalarında LWC/`SKTrainGrafigi` yok.
  P8 SÖZLÜK    — kullanılan `sk.train.p07.*` anahtarları EN+TR'de, EN değeri koddaki varsayılanla aynı; blok Onay 198.
  D  SAF+DTO   — `SKP07Saf` + `SKTrainLikidite*` + `SKHamJSON` kesitleri swiftc ile derlenir, fikstürle koşar.
"""
from __future__ import annotations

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
KAL = UYG / "SK/Train/Kalip/SKKalipLikidite.swift"
PAR = UYG / "SK/Train/SKP07Parcalari.swift"
MOD = UYG / "SK/Train/SKTrainModelleri.swift"
HAM = UYG / "SK/Ekranlar/SKM3KokYoklamasi.swift"
EN = UYG / "Localization/en.lproj/Localizable.strings"
TR = UYG / "Localization/tr.lproj/Localizable.strings"
PROBE = KOK / "tools/numbers/sk_p07_tanima_probe.swift"
FIKSTUR = KOK / "tools/numbers/sk_p07_tanima_fikstur.json"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

# P2 — sunucunun/sabitin sayıları: istemci bunlara aritmetik işleç değdirmez (yalnız biçim ve yerleştirme).
SUNUCU_SAYILARI = (r"(?:tutar|tutarY|hacimUsd|degisimYuzde|orta|enIyiAlis|enIyiSatis|makasYuzde|alisKademe|satisKademe|"
                   r"kumulatifUsd|mesafeYuzde|alindiMs|yMaxUsd|xMinYuzde|xMaxYuzde|yuzde|x|y)")


def yorumsuz(k: str) -> str:
    return re.sub(r"//[^\n]*", "", k)


def dizesiz(k: str) -> str:
    return re.sub(r'"(?:[^"\\]|\\.)*"', '""', yorumsuz(k))


def probe() -> tuple[bool | None, str]:
    mod = MOD.read_text(encoding="utf-8")
    par = PAR.read_text(encoding="utf-8")
    m_mod = re.search(r"// MARK: - likidite \(P07\).*?(?=// MARK: - )", mod, re.S)
    m_saf = re.search(r"// P07-SAF:BAS\n(.*?)// P07-SAF:SON", par, re.S)
    m_ham = re.search(r"\nenum SKHamJSON: Decodable \{.*?\n\}\n", HAM.read_text(encoding="utf-8"), re.S)
    if not (m_mod and m_saf and m_ham and PROBE.is_file() and FIKSTUR.is_file()):
        return False, "kesit bulunamadı (P07 modelleri · P07-SAF · SKHamJSON · probe · fikstür)"
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-p07-") as d:
        kesit = Path(d) / "Kesit.swift"
        kesit.write_text("import Foundation\n" + m_ham.group(0) + "\n" + m_mod.group(0) + "\n" + m_saf.group(1),
                         encoding="utf-8")
        cikti = Path(d) / "probe"
        try:
            derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(kesit), str(PROBE), "-o", str(cikti)],
                                   capture_output=True, text=True, env=env, timeout=240)
        except (FileNotFoundError, subprocess.TimeoutExpired) as e:
            return None, f"derleyici çalışmadı: {e}"
        if derle.returncode != 0:
            hatalar = [l for l in derle.stderr.splitlines() if "error:" in l]
            return False, "derlenmedi: " + ("; ".join(x.split("error:", 1)[1].strip() for x in hatalar[:3]) or derle.stderr[-200:])
        kos = subprocess.run([str(cikti), str(FIKSTUR)], capture_output=True, text=True, timeout=60)
    mm = re.search(r"IDDIA (\d+) DUSEN (\d+)", kos.stdout)
    if kos.returncode != 0 or not mm or mm.group(2) != "0" or int(mm.group(1)) < 70:
        dusen = [l.strip() for l in kos.stdout.splitlines() if l.strip().startswith("✕")]
        return False, f"fikstür düştü (çıkış {kos.returncode}): " + ("; ".join(dusen[:4]) or kos.stdout[-200:])
    return True, mm.group(1)


def main() -> int:
    y: dict[str, list[str]] = {k: [] for k in ("P1", "P2", "P3", "P4", "P5", "P6", "P7", "P8", "D")}
    try:
        kal, par = KAL.read_text(encoding="utf-8"), PAR.read_text(encoding="utf-8")
        en, tr = EN.read_text(encoding="utf-8"), TR.read_text(encoding="utf-8")
        srv = (ortak_kok() / "src/features/sk-train/kalip/likidite.ts").read_text(encoding="utf-8")
    except OSError as e:
        print(f"🔴 P07 TANIMA TURU ölçülemedi: {e}")
        return 1
    # Saf çekirdeğin eksen yerleştirmesi (log/oran) D'de davranışla sınanır; P1/P2 çağıran kodu tarar.
    kod = dizesiz(kal) + dizesiz(re.sub(r"// P07-SAF:BAS\n.*?// P07-SAF:SON", "", par, flags=re.S))

    # P1 · sıra
    for parca, neden in (
        # #469: sütun dizilişi `SKTahminSutunlari` (yan yana / sığmazsa alt alta); sıra yine `g.sira`.
        ("SKTahminSutunlari(semboller: g.sira) { s in", "sütunlar `g.sira`dan değil"),
        ("parite: onizleme?.pariteler.first { $0.sembol == s }", "önizleme paritesi sembolle değil (dizi sırasıyla) eşleniyor"),
        ("SKP07Saf.kilitGovdesi(sira: g.sira, tahminler: tahminler, merdiven: g.merdiven)", "kilit gövdesi `g.sira` üstünden değil"),
    ):
        if parca not in kal:
            y["P1"].append(neden)
    for desen, neden in (
        (r"\b(?:tur|t)\.sembol\b", "`TurDto.sembol` (grup sırası) okunuyor"),
        (r"\.split\(separator:\s*\"\"\)|components\(separatedBy:", "birleşik sembol bölünüyor"),
        (r"\.sorted\(|\.sort\(", "sıra istemcide yeniden diziliyor"),
    ):
        if re.search(desen, kod):
            y["P1"].append(neden)

    # P2 · hesap yok
    for m in re.finditer(r"(?:[-+*/]\s*(?:[\w$]+\.)*" + SUNUCU_SAYILARI + r"\b(?!\s*[:(])|\b(?:[\w$]+\.)+"
                         + SUNUCU_SAYILARI + r"\s*[-+*/](?!>))", kod):
        if not m.group(0).strip().startswith("v.location."):  # dokunuş konumu ÷ genişlik = ekran oranı, sunucu sayısı değil
            y["P2"].append(f"sunucu sayısına aritmetik: `{m.group(0).strip()}`")
    for m in re.finditer(r"\b(?:tutar|tutarY|hacimUsd|degisimYuzde|orta|enIyiAlis|enIyiSatis|makasYuzde|kumulatifUsd|"
                         r"mesafeYuzde|alindiMs|yMaxUsd)\s*[-+*/](?!>)", kod):
        y["P2"].append(f"sunucu sayısına aritmetik: `{m.group(0).strip()}`")
    if re.search(r"\.reduce\(|\bsum\b|\+=(?!\s*1\b)", kod):
        y["P2"].append("toplama (`reduce` / `+=`) var")
    # D2 (orkestra): ölçek ve çizgi sunucuda yerleşik — istemcide log/üs hesabı yok (saf çekirdek dahil).
    if re.search(r"\blog10?\(|\bpow\(|\bexp\(", dizesiz(kal) + dizesiz(par)):
        y["P2"].append("istemcide log/üs hesabı (ölçek sunucunun, D2)")
    for parca, neden in (
        ("let b = SKP07Saf.yer(x: n.x, y: n.y, genislik: w, yukseklik: h)", "merdiven noktası sunucunun yerleşiminden değil"),
        ("let yT = SKP07Saf.yer(x: 0, y: o.tutarY, genislik: w, yukseklik: h).y", "kesik çizgi sunucunun `tutarY`sinden değil"),
        ("ForEach(secili.map { o.etiketler[$0] }, id: \\.yuzde) { e in", "eksen etiketleri sunucunun değil"),
        ("if let t = tahmin, let tx = SKP07Saf.basamakX(t, basamaklar) {", "tahmin çizgisi sunucunun basamak x'inden değil"),
        ("noktalar: parite?.defter?.cizgi, olcek: olcek,", "merdiven sunucunun `cizgi`sinden değil"),
        ('guard let t = sabitler["TUTAR"]?.deger.sayi, t > 0,', "tutar ders sabitinden değil"),
    ):
        if parca not in kal + par:
            y["P2"].append(neden)

    # P3 · basamak + gövde
    for parca, neden in (
        ("let b = SKP07Saf.enYakinBasamak(oran: v.location.x / w, basamaklar) else { return }", "dokunuş sunucunun basamağına yuvarlanmıyor"),
        ("if merdiven.contains(b) { sec(b) }", "dokunuş merdiven dışı tahmin verebiliyor"),
        ("if let b = SKP07Saf.adim(tahmin, yon: yon, merdiven) { sec(b) }", "▲▼ basamak adımı değil"),
        ('kararHatasi = await baglam.kararVer(tur.id, ["tahminler": .nesne(govde.mapValues { .sayi($0) })])', "kilit gövdesi `{tahminler}` değil"),
        ("kararHatasi = await baglam.turAc([:])", "tur açılışı `{}` değil"),
    ):
        if parca not in kal + par:
            y["P3"].append(neden)
    if len(re.findall(r"\bsec\(", dizesiz(par))) != 2:
        y["P3"].append("`sec(` çağrısı 2 değil (basamaksız tahmin yolu)")
    if "export const OyuncuKilitGovdesiSemasi = z.object({ tahminler: z.record(Sembol, z.number()) }).strict()" not in srv:
        y["P3"].append("Server `OyuncuKilitGovdesiSemasi` değişti — gövde yeniden eşlenmeli")
    if "export const OyuncuTurGovdesiSemasi = z.object({}).strict()" not in srv:
        y["P3"].append("Server `OyuncuTurGovdesiSemasi` değişti — tur açılışı yeniden eşlenmeli")

    # P4 · LOCK kapısı
    for parca, neden in (
        ("acik: bekleme == nil && !mesgul,", "LOCK kapısı `bekleme`ye bağlı değil"),
        ('sebep: bekleme == .cevrimdisi\n                                        ? AppLocale.t("sk.train.p07.cevrimdisi"', "OFFLINE sebep satırı yok"),
        ("let defterVar = Set((onizleme?.pariteler ?? []).filter { $0.defter != nil }.map(\\.sembol))", "OFFLINE önizlemenin defterinden değil"),
        ("if sira.isEmpty || sira.contains(where: { !defterVar.contains($0) }) { return .cevrimdisi }", "OFFLINE kuralı eksik tahminden sonra"),
        ("dokun: degisebilir ? { b in", "defter yokken/kilitte dokunuş açık"),
        (".allowsHitTesting(degisebilir)", "▲▼ kilitte açık"),
        ("private var degisebilir: Bool { acik && defterVar }", "defter yokken tahmin değişebiliyor"),
    ):
        if parca not in kal + par:
            y["P4"].append(neden)

    # P5 · sayaç
    for parca, neden in (
        ("SKP07Saf.sayacEvresi(kalanMs: hedefMs - SKTrainZaman.simdi(an.date).timeIntervalSince1970 * 1_000)", "sayaç cihaz saatiyle"),
        ("if !tahminAsamasi, let hedef = g.dolumEnErkenMs {\n                SKP07SayacOrtusu(hedefMs: hedef)", "sayaç sunucunun `dolumEnErkenMs`inden değil"),
        ('case .okunuyor:\n                    Text(verbatim: AppLocale.t("sk.train.p07.okunuyor"', "0'da ara hâl metni yok (§4 S5)"),
        ("guard kalanMs.isFinite, kalanMs > 0 else { return .okunuyor }", "sayaç 0'da donuyor"),
        ('case .sayiyor(let n):\n                    // d3 N1: «… IN» başlığı yalnız sayarken; ara hâlde «READING THE BOOK…» tek başına (asılı başlık yok).\n'
         '                    Text(verbatim: AppLocale.t("sk.train.p07.sayac"', "ara hâlde «SELLING INTO THE BOOK IN» başlığı asılı (d3 N1)"),
        ("SKSayacTakvimi(CountdownSchedule(deadline: nil, saniyelik: true)) { an in", "sayaç takvimi sunucu anını cihaz bitişi sayıyor (d1 D1)"),
        # d2 B1: sunucu kilidi + KILIT_SN + dolumu tek istekte yapar → istek sürerken sayaç ders sabitiyle.
        ("if let a = kilitAniMs {\n                SKP07SayacOrtusu(hedefMs: SKP07Saf.yerelHedefMs(kilitAniMs: a, kilitSn: k.kilitSn))",
         "kilit isteği sürerken sayaç yok (d2 B1)"),
        ("kilitAniMs = SKTrainZaman.simdi(Date()).timeIntervalSince1970 * 1_000\n        kararHatasi = await baglam.kararVer(",
         "kilit anı sunucu saatiyle değil / istekten önce kurulmuyor (d2 B1)"),
        ('let sn = sabitler["KILIT_SN"]?.deger.sayi, sn >= 0', "kilit sayacı ders sabitinden değil (d2 B1)"),
        ("if tahminAsamasi && kilitAniMs == nil {", "kilit isteği sürerken LOCK yeniden açık (d2 B1)"),
    ):
        if parca not in kal + par:
            y["P5"].append(neden)

    if par.count('AppLocale.t("sk.train.p07.sayac"') != 1:
        y["P5"].append("sayaç başlığı birden çok yerde — ara hâlde asılı kalabilir (d3 N1)")

    # P6 · ritim
    for parca, neden in (
        ("OnizlemeAnahtari(tur: tur.id, etkin: tahminAsamasi && gorunur && onde && kilitAniMs == nil)", "önizleme kilitte/arka planda sürüyor"),
        ('let ms = sabitler["YENILEME_TUR_MS"]?.deger.sayi, ms > 0', "önizleme aralığı ders sabitinden değil"),
        ("try await SKTrainServisi.ortak.likiditeOnizleme(seferId: seferId)", "önizleme sunucunun ucundan değil"),
        ("let bekle = deneme == 0 ? k.yenilemeSn : max(k.yenilemeSn, IstekGeriCekilme.gecikme(", "önizleme hata seyrelmesi yok"),
        ("while !Task.isCancelled, n < SKP07Saf.dolumYoklamaSiniri {", "dolum yoklaması sınırsız"),
        ("hata: baglam.okumaHatasi != nil", "dolum yoklaması okuma hatasında durmuyor"),
        ("if hata == .pencereKapali { return }\n                onizleme = nil", "409 defteri siliyor / OFFLINE diyor (d2 B1 · d1 Z2)"),
        ("etkin: tahminAsamasi && gorunur && onde && kilitAniMs == nil)) {", "önizleme kilit isteği sürerken sürüyor (d2 B1)"),
        # d2 B4: üst canlı rozeti P07'de önizlemenin defter durumunu okur (KARAR 97).
        (".preference(key: SKKalipCanliDurumu.self, value: rozetDurumu)", "kalıp canlı durumu oynatıcıya bildirilmiyor (d2 B4)"),
        # KARAR 97 Ek 1 · X252: rozet ekrandaki defterin hâli — donmuş defter «SON İŞLEM», defter yokken eski «CANLI» yok.
        ("        if t.durum == .bekliyor && g.asama == .tahmin && kilitAniMs == nil { return defterDurumu ?? .baglaniyor }\n"
         "        return defterDurumu == .canli && onizleme != nil ? .sonIslem : defterDurumu\n",
         "kilitten sonra donmuş defterin üstünde rozet CANLI (X252)"),
        ("              let g = SKTrainLikiditeGorunurDurumu(t.gorunurDurum) else { return nil }\n        if t.durum == .bekliyor",
         "defter ekranda yokken rozet eski turun hâlini taşıyor (X252)"),
        ("            onizleme = nil\n            defterDurumu = nil  // X252", "yeni turda eski defter hâli rozette kalıyor (X252)"),
        ("sira: o.pariteler.map(\\.sembol)) ? .canli : .cevrimdisi", "defter durumu önizlemeden değil (d2 B4)"),
        ("                onizleme = nil\n                defterDurumu = .cevrimdisi\n", "önizleme hatasında rozet OFFLINE değil (d2 B4)"),
        ("            tahminler = SKP07TahminHafizasi.oku(tur: tur.id)\n            onizleme = nil\n", "yeni turda eski önizleme kalıyor (d1 Z1)"),
        ("try? await Task.sleep(for: .seconds(1))\n            if Task.isCancelled { return }\n            n += 1\n            baglam.yenidenSor()",
         "dolum yoklaması 1 sn'de bir oynatıcıya sormuyor"),
        (".onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in\n            onde = false",
         "arka plan kapısı yok"),
    ):
        if parca not in kal:
            y["P6"].append(neden)

    oyn = (UYG / "SK/Train/SKDersOynatici.swift").read_text(encoding="utf-8")
    for parca, neden in (
        ("SKCanliRozeti(durum: kalipCanli ?? d, nabiz: true,", "oynatıcı rozeti kalıbın canlı durumunu okumuyor (d2 B4)"),
        (".onPreferenceChange(SKKalipCanliDurumu.self) { kalipCanli = $0 }", "oynatıcı kalıp canlı tercihini dinlemiyor (d2 B4)"),
    ):
        if parca not in oyn:
            y["P6"].append(neden)
    # d2 B2: eksen etiketi pilot kısa biçimi, küçük rol (`.satir`), işaretsiz.
    for parca, neden in (
        ("Text(verbatim: SKP07Sunum.eksenEtiketi(e.yuzde, son: e.yuzde == o.etiketler.last?.yuzde, dil: AppLocale.paraDili))\n"
         "                            .rdlYazi(.satir)", "eksen etiketi pilot kısa biçimi / küçük rol değil (d2 B2)"),
        ("let tam = SKSayi.bps(yuzde * 100, dil: dil)\n        guard dil == .en else { return tam }", "TR eksen etiketi «%0,01» değil (d2 B2)"),
        ('let kisa = tam.hasPrefix("0.") ? String(tam.dropFirst()) : tam\n        return son ? kisa : String(kisa.dropLast())',
         "EN eksen etiketi «.01 · .1 · 1%» değil (d2 B2)"),
        ("let secili = SKP07Saf.eksenEtiketSecimi(adet: o.etiketler.count, genislik: w, esik: Self.uclarEsigi)\n"
         "                    ForEach(secili.map { o.etiketler[$0] }, id: \\.yuzde) { e in", "dar merdivende etiketlerin hepsi (d3 W1)"),
        ("            .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))\n"
         "            // d3 W2: kart opak", "sayaç kartı opak değil (d3 W2)"),
        ("            .background(Color.rdlZemin, in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))\n        }\n"
         "        .frame(maxWidth: .infinity, maxHeight: .infinity)", "sayaç kartı opak değil (d3 W2)"),
    ):
        if parca not in par:
            y["P7"].append(neden)

    # d3 W1 (orkestra): kare 4 izi de aynı uç-etiket kuralı ve rolle (kare 2 ile tek görünüş).
    karnesi = (UYG / "SK/Train/SKP07Karnesi.swift").read_text(encoding="utf-8")
    if ("let secili = SKP07Saf.eksenEtiketSecimi(adet: olcek.count, genislik: w, esik: SKDefterMerdiveni.uclarEsigi)" not in karnesi
            or "Text(verbatim: o.metin).rdlYazi(.satir)" not in karnesi):
        y["P7"].append("kare 4 izi uç-etiket kuralı / küçük rol dışında (d3 W1)")

    # P7 · derinlik çizimi
    m = re.search(r"struct SKDefterMerdiveni: View \{.*?\n\}\n", par, re.S)
    if not m or "Canvas { ctx, _ in" not in m.group(0):
        y["P7"].append("merdiven `Canvas` değil")
    if re.search(r"SKTrainGrafigi\(|TradingChart|LightweightCharts|import Charts", kod):
        y["P7"].append("P07 dosyasında LWC / fiyat grafiği")

    # P8 · sözlük
    kullanilan = dict(re.findall(r'AppLocale\.t\("(sk\.train\.p07\.\w+)", value: "((?:[^"\\]|\\.)*)"\)', kal + par))
    for a, deger in sorted(kullanilan.items()):
        me = re.search(rf'^"{re.escape(a)}" = "((?:[^"\\]|\\.)*)";', en, re.M)
        if not me:
            y["P8"].append(f"{a} EN'de yok")
        elif me.group(1) != deger:
            y["P8"].append(f"{a} EN «{me.group(1)}» ≠ kod «{deger}»")
        if not re.search(rf'^"{re.escape(a)}" = "', tr, re.M):
            y["P8"].append(f"{a} TR'de yok")
    if len(kullanilan) < 19:
        y["P8"].append(f"anahtar sayısı {len(kullanilan)} < 19")
    # Çoğul (en_cogul E8): parite sayısıyla «SET n GUESS(ES)» stringsdict'te, `.strings` satırı = `other`.
    if 'AppLocale.plural("sk.train.p07.tahminGir", String(g.sira.count), g.sira.count)' not in kal:
        y["P8"].append("tahmin sayısı çoğulu stringsdict'ten değil")
    for ad, yol in (("EN", EN), ("TR", TR)):
        sd = yol.with_suffix(".stringsdict").read_text(encoding="utf-8") if yol.with_suffix(".stringsdict").is_file() else ""
        if "<key>sk.train.p07.tahminGir</key>" not in sd:
            y["P8"].append(f"{ad} stringsdict `sk.train.p07.tahminGir` yok")
    for ad, k in (("EN", en), ("TR", tr)):
        if not re.search(r"/\* P07-PLAN §3 I-P07a[^\n]*TR Onay 198[^\n]*\*/\n\"sk\.train\.p07\.", k):
            y["P8"].append(f"{ad} bloğu Onay 198 notuyla başlamıyor")

    # D · saf çekirdek + DTO (swiftc)
    gecti, notu = probe()
    if gecti is None:
        y["D"].append(f"ÖLÇÜLEMEDİ: {notu}")
    elif not gecti:
        y["D"].append(notu)

    kirmizi = [f"   · {k} · {m}" for k, v in y.items() for m in v]
    if kirmizi:
        print("🔴 P07 TANIMA TURU (I-P07a)")
        print("\n".join(kirmizi))
        return 1
    print(f"✅ sk_p07_tanima: P1 sıra yalnız gorunurDurum.sira · P2 hesap 0 · P3 basamak + gövde = Server · P4 LOCK kapısı + OFFLINE · "
          f"P5 sayaç sunucu saati + ara hâl · P6 ritim (önizleme · dolum ≤ 15) · P7 Canvas · P8 sözlük {len(kullanilan)} × EN/TR · "
          f"D {notu} iddia")
    return 0


if __name__ == "__main__":
    sys.exit(main())

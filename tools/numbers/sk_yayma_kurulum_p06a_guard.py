#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — ZAMANA-YAYMA KURULUMU (P06-PLAN §3 I-P06a Dalga 1, orkestra 938ef051, 2026-11-01)
═══ NEDEN VAR ══════════════════════════════════════════════════════════════
P06 oynatıcısı boş iskeletti. Kare 2 (plan kurulumu) şimdi çizilir; kurallar kod okumasıyla tutulur:
  Y1 SABİT     — segmentler YALNIZ ders sabitlerinden (`SEMBOLLER` · `TUTARLAR` · `PARCALAR` · `ARALIKLAR`,
                 varsayılan `CFG_*`, kurulum grafiği `KUR_MUM_IV`/`_N`); iki dosyada liste/değer gömülmez.
  Y2 SEÇİM     — `secim` varsayılansız; seçilmeden START kilitli + sebep satırı; gövde `secim`siz gitmez.
  Y3 OFFLINE   — besleme `.canli` değilse START kilitli + sebep satırı (KARAR 97).
  Y4 HESAP YOK — özet satırlarının değeri «—» (sunucunun önizleme ucu S-P06'da); tutar/parça/aralık/FEE'ye
                 aritmetik işleç değmez (KARAR 61 · `sk_train_guard` T1'in P06 eki).
  Y5 GÖVDE     — `turAc` anahtarları = Server `ZamanaYaymaKarariSemasi` alanları (birebir).
  Y6 GRAFİK    — kurulum grafiği `mumSayisi: k.kurulumMumSayisi`; koşu grafiği `seri: .cizgi`; TradingChart
                 `.cizgi` → `addLineSeries`; `SKTrainGrafigi` varsayılanları `.mum` + `SKTrainGrafigi.mumSayisi`
                 (beş ders birebir).
  Y7 ORTAK AD  — `SKP06Parcalari.swift` tip adları P06'ya gömülmez (P14 ortak payı); plan anahtarları
                 `now`/`spread`, rol rengi now = `rdlMenekse`, spread = `rdlVeri` (§4 S3).
  Y8 SÖZLÜK    — kullanılan `sk.train.yayma.*` / `sk.train.ikiplan.*` anahtarları EN ve TR'de (Onay 188).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

KOK = Path(os.environ.get("SK_TRAIN_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
KAL = UYG / "SK/Train/Kalip/SKKalipZamanaYayma.swift"
PAR = UYG / "SK/Train/SKP06Parcalari.swift"
GRA = UYG / "SK/Train/SKTrainGrafigi.swift"
TCH = UYG / "NewComponents/Crypto/TradingChart.swift"
EN = UYG / "Localization/en.lproj/Localizable.strings"
TR = UYG / "Localization/tr.lproj/Localizable.strings"

SABITLER = ("SEMBOLLER", "TUTARLAR", "PARCALAR", "ARALIKLAR", "CFG_SYM", "CFG_AMOUNT", "CFG_N", "CFG_IV",
            "KUR_MUM_IV", "KUR_MUM_N")
GOMULU = (r'"BTCUSDT"', r'"ETHUSDT"', r'"SOLUSDT"', r'"1m"', r'"1h"', r'"4h"', r'"1d"', r"\b1000\b", r"\b5000\b",
          r"\b10000\b", r"\[\s*4\s*,\s*7", r"\b0\.001\b")


def dizesiz(k: str) -> str:
    return re.sub(r'"(?:[^"\\]|\\.)*"', '""', re.sub(r"//[^\n]*", "", k))


def main() -> int:
    y: dict[str, list[str]] = {k: [] for k in ("Y1", "Y2", "Y3", "Y4", "Y5", "Y6", "Y7", "Y8", "Y9", "Y10")}
    try:
        kal, par, gra, tch = (p.read_text(encoding="utf-8") for p in (KAL, PAR, GRA, TCH))
        en, tr = EN.read_text(encoding="utf-8"), TR.read_text(encoding="utf-8")
    except OSError as e:
        print(f"🔴 ZAMANA-YAYMA KURULUMU ölçülemedi: {e}")
        return 1
    kod = re.sub(r"//[^\n]*", "", kal) + re.sub(r"//[^\n]*", "", par)

    # Y1 · sabit
    for a in SABITLER:
        if f'"{a}"' not in kal:
            y["Y1"].append(f"sabit `{a}` okunmuyor")
    for d in GOMULU:
        if re.search(d, kod):
            y["Y1"].append(f"gömülü değer `{d}`")
    for s in ("k.semboller.map", "k.tutarlar.map", "k.parcalar.map", "k.araliklar.map"):
        if s not in kal:
            y["Y1"].append(f"segment `{s}` yok")

    # Y2 · seçim zorunlu
    if not re.search(r"@State private var secim: SKIkiPlan\?\n", kal):
        y["Y2"].append("`secim` varsayılansız değil")
    if 'if secim == nil { return AppLocale.t("sk.train.yayma.secimYok"' not in kal:
        y["Y2"].append("seçim yokken kilit sebebi yok")
    if "guard !mesgul, let secim else { return }" not in kal:
        y["Y2"].append("başlat seçimsiz gidebiliyor")

    # Y3 · OFFLINE
    # d1 Z1: OFFLINE şimdiki seçimin sembolüne bakar (önizlemenin kendi planına değil).
    if ('if durum != .canli || onizlemeCevrimdisi(sembol) { return AppLocale.t("sk.train.yayma.cevrimdisi"' not in kal
            or "guard let o = onizleme, o.canli.keys.contains(sembol) else { return false }" not in kal
            or "return (o.canli[sembol] ?? nil) == nil" not in kal
            or "sebep: kilitSebebi(durum, sembol: s)," not in kal):
        y["Y3"].append("besleme canlı değilken kilit yok")
    if "acik: kilitSebebi(durum, sembol: s) == nil && !mesgul," not in kal or "sebep: kilitSebebi(durum, sembol: s)," not in kal:
        y["Y3"].append("START kilidi kilit sebebine bağlı değil")

    # Y4 · hesap yok
    # Dalga 2 başı: özet değerleri sunucunun önizlemesinden (S-P06), şimdiki seçimle eşleşmeyen önizleme «—».
    m = re.search(r"private func ozet\(_ k: SKYaymaKurulumu, dil: SKParaDili\) -> some View \{(.*?)\n    \}\n", kal, re.S)
    if not m:
        y["Y4"].append("özet bloğu yok")
    else:
        if "let o = onizleme.flatMap { $0.plan == secilenPlan(k) ? $0 : nil }" not in m.group(1):
            y["Y4"].append("özet bayat önizlemeyi gösterebilir (seçimle eşleşme yok)")
        if m.group(1).count("SKKotasyonSatiri(") != 5 or m.group(1).count('} ?? "—")') != 5:
            y["Y4"].append("özet 5 satır `o.map { … } ?? «—»` değil")
        # d1 D1: ücret eşitliği gösterilen metinde (ham Double eşitliği kayan nokta yüzünden yalan söyler).
        if "return simdi == parcali ? simdi : [simdi, parcali].joined(" not in m.group(1) or "ucret.now ==" in m.group(1):
            y["Y4"].append("ücret eşitliği biçimlenmiş metinde değil (ham Double)")
        # d1 Z4: TAKVİM pilot :442 uzun biçimi.
        if "Self.aralikUzun($0.plan.aralik, dil: dil)" not in m.group(1):
            y["Y4"].append("TAKVİM aralığı uzun biçimde değil (pilot ivAd)")
    # Dize süzgeci interpolasyonu da siler; `\\( … )` içleri ayrıca taranır (hesap dizeye saklanamaz).
    d = dizesiz(kal) + dizesiz(par) + "\n" + "\n".join(re.findall(r"\\\((.*?)\)\s*(?:[^\\\n]*?)\"", kal + par))
    # d1 Z1: operand kökü genişledi (`Double(tutar ?? 0) * x` · `(parca ?? 1) * x` · `k.varsayilanTutar / x`) +
    # ücret çarpanı ayrı yasa (`* fee` · `* FEE` · `0.001 *` — `tutarlar.map { Double($0) * fee }`).
    KOK_AD = r"(?:tutar|parca|aralik|ucret|tutarlar|parcalar|varsayilanTutar|varsayilanParca)"
    for desen in (rf"\b{KOK_AD}\b(?:\s*\?\?\s*[\w.]+)?\s*\)?\s*[-+*/%]=?(?!>)\s*[\w(.]",
                  rf"[\w)]\s*[-+*/%]\s*(?:\w+\.)?\b{KOK_AD}\b",
                  r"[*/]\s*(?:0\.001\b|fee\b|FEE\b)|\b(?:0\.001|fee|FEE)\s*[*/]"):
        for m2 in re.finditer(desen, d):
            y["Y4"].append(f"aritmetik `{m2.group(0)}`")

    # Y5 · gövde = Server şeması
    govde = set(re.findall(r'^\s*"(\w+)": \.(?:metin|sayi)\(', kal, re.M))
    try:
        srv = (ortak_kok() / "src/features/sk-train/kalip/zamana-yayma.ts").read_text(encoding="utf-8")
        ms = re.search(r"export const ZamanaYaymaKarariSemasi = z\s*\.object\(\{(.*?)\}\)", srv, re.S)
        alanlar = set(re.findall(r"^\s*(\w+):", re.sub(r"/\*\*.*?\*/", "", ms.group(1), flags=re.S), re.M)) if ms else set()
    except OSError:
        alanlar = set()
    if not alanlar:
        y["Y5"].append("Server `ZamanaYaymaKarariSemasi` okunamadı (ölçülemedi)")
    elif govde != alanlar:
        y["Y5"].append(f"gövde {sorted(govde)} ≠ Server {sorted(alanlar)}")
    # S-P06 önizleme sorgusu: iOS sorgu adları = Server `ZamanaYaymaOnizlemeSorgusuSemasi`.
    try:
        srv2 = (ortak_kok() / "src/features/sk-train/train.schema.ts").read_text(encoding="utf-8")
        ms2 = re.search(r"export const ZamanaYaymaOnizlemeSorgusuSemasi = z\s*\.object\(\{(.*?)\}\)", srv2, re.S)
        sorgu_srv = set(re.findall(r"^\s*(\w+):", ms2.group(1), re.M)) if ms2 else set()
    except OSError:
        sorgu_srv = set()
    svc = (UYG / "SK/Train/SKTrainServisi.swift").read_text(encoding="utf-8")
    mf = re.search(r"func zamanaYaymaOnizleme\(.*?\n    \}\n", svc, re.S)
    sorgu_ios = set(re.findall(r'URLQueryItem\(name: "(\w+)"', mf.group(0))) if mf else set()
    if not sorgu_srv:
        y["Y5"].append("Server `ZamanaYaymaOnizlemeSorgusuSemasi` okunamadı (ölçülemedi)")
    elif sorgu_ios != sorgu_srv:
        y["Y5"].append(f"önizleme sorgusu {sorted(sorgu_ios)} ≠ Server {sorted(sorgu_srv)}")

    # Y6 · grafik
    if "mumSayisi: k.kurulumMumSayisi)" not in kal or "SKTrainGrafikSunum.aralik(k.kurulumAraligi)" not in kal:
        y["Y6"].append("kurulum grafiği sunucu sabitine bağlı değil")
    if "noktalar: parcalar, seri: .cizgi," not in par:
        y["Y6"].append("koşu grafiği `.cizgi` değil")
    if "case cizgi(hex: String)" not in tch or not re.search(r"case \.cizgi\(let hex\):\n\s*cizgiSerisi = lightweightCharts\.addLineSeries\(", tch):
        y["Y6"].append("TradingChart `.cizgi` LineSeries kurmuyor")
    if "var seri: Seri = .mum\n" not in gra or "var mumSayisi: Int = SKTrainGrafigi.mumSayisi\n" not in gra:
        y["Y6"].append("SKTrainGrafigi varsayılanları beş dersle birebir değil")
    # d1 D1 (KARAR 97): `.cizgi` rengi değişince (OFFLINE soluk) köprüye yazılır.
    if ("if case .cizgi = seriTuru, seriTuru != coordinator.seriTuru {" not in tch or "coordinator.applyCizgiRengi()" not in tch
            or not re.search(r"func applyCizgiRengi\(\) \{\n\s*guard let cizgiSerisi, case \.cizgi\(let hex\) = seriTuru else \{ return \}\n\s*var opts = LineSeriesOptions\(\)\n\s*opts\.color = ChartColor\(rawValue: hex\)\n\s*cizgiSerisi\.applyOptions", tch)):
        y["Y6"].append("`.cizgi` OFFLINE rengi köprüye yazılmıyor (KARAR 97)")
    if "seriTuru: seri == .cizgi ? .cizgi(hex: renk.yukselen) : .mum(" not in gra:
        y["Y6"].append("SKTrainGrafigi `seri`yi TradingChart'a geçirmiyor")

    # Y7 · ortak ad + rol
    for t in re.findall(r"^(?:struct|enum|final class|class)\s+(\w+)", par, re.M):
        if "P06" in t:
            y["Y7"].append(f"tip adı P06'ya gömülü: {t}")
    if 'case now\n    case spread\n' not in par:
        y["Y7"].append("plan anahtarları now/spread değil")
    if ("static var karsilastirmaRengi: Color { .rdlMenekse }" not in par or "case .now: return Self.karsilastirmaRengi" not in par
            or "case .spread: return .rdlVeri" not in par):
        y["Y7"].append("rol rengi now=karşılaştırma (menekşe) / spread=veri değil")
    # d1 D2: kilitli segment görünür biçimde kilitli (pilot opacity .55), bileşen düzeyinde.
    if ".opacity(acik ? 1 : Self.kilitliOpaklik)" not in par or "static var kilitliOpaklik: Double { 0.55 }" not in par:
        y["Y7"].append("kilitli segment görsel kilit taşımıyor (pilot .55)")

    # Y10 · önizleme yoklaması (d1 Z2 · Z3 · Z5): ekranda + önde · erteleme · 15 sn · geri çekilme · kalıcı hatada biter.
    for parca, neden in (
        ("baglam.sefer.durum == .acik && !suruyor && gorunur && onde", "yoklama ekran/önde kapısız"),
        ("etkin: onizlemeEtkin)", "görev kimliği kapıya bağlı değil"),
        ("while !Task.isCancelled, onizlemeEtkin {", "döngü kapı kapanınca sürmekte"),
        ("try? await Task.sleep(for: Self.onizlemeErtelemesi)\n", "segment dokunuşu ertelemesiz (her dokunuş istek)"),
        ("static let onizlemeAraligi: TimeInterval = 15\n", "yoklama aralığı 15 sn değil"),
        ("max(Self.onizlemeAraligi, IstekGeriCekilme.gecikme(", "geri çekilme aralığın altına inebilir"),
        ("case .modulKapali, .hesapGerekli, .bulunamadi, .seferKapali: return", "kalıcı hatada döngü bitmiyor"),
        ("if Task.isCancelled { return }\n                onizleme = o", "iptal edilen görev eski önizlemeyi yazıyor"),
        ("onde = false", "arka plana geçiş dinlenmiyor"),
    ):
        if parca not in kal:
            y["Y10"].append(neden)
    # Y9 · kare 3 (Dalga 2): yalnız `gorunurDurum`; grafik aralığı/başlangıcı sunucudan (S1); BIRAK çift dokunuş.
    for parca, neden in (
        ("let g = SKTrainZamanaYaymaGorunurDurumu(t.gorunurDurum)", "kare 3 görünür durumdan doğmuyor"),
        ("SKIkiPlanTablosu(satirlar: SKIkiPlanSunum.satirlar(g, canliVar: canliVar, ucretEtiketi: ucretEtiketi, dil: dil),", "tablo sunucunun satırlarından değil"),
        ("Text(verbatim: canliVar ? g.fark.map { SKSanalDolar.pnl($0, dil: dil) } ?? \"—\" : \"—\")", "fark sunucunun `fark`ından değil / çevrimdışında «—» değil"),
        # kare 3 d1 D1 · D2 · TR D1
        ("SKTrainZaman.simdi(an.date).timeIntervalSince1970", "sayaç cihaz saatiyle (sunucu farkı yok)"),
        ("let canliVar = g.canli != nil && baglam.okumaHatasi == nil", "istemci çevrimdışıyken canlı hücreler yanıyor (KARAR 97)"),
        ("Text(verbatim: canliVar ? g.canli.map { SKSanalDolar.fiyat($0.fiyat, dil: dil) } ?? \"—\" : \"—\")", "CANLI fiyat çevrimdışında «—» değil"),
        ('AppLocale.t("sk.train.etiket.ucret", value: "FEE · %@")', "ücret etiketi tek anahtar (`sk.train.etiket.ucret`) değil"),
        ("String(g.parca), String(g.toplamParca)", "PARÇA n/N sunucudan değil"),
        ("SKIkiPlanKosuGrafigi(sembol: sembol, aralik: g.grafik.aralik,", "koşu grafiği aralığı sunucudan değil (S1)"),
        ("baslangicMs: Int(g.grafik.baslangicMs))", "koşu grafiği başlangıcı sunucudan değil (S1)"),
        ('kararHatasi = await baglam.kararVer(tur.id, ["eylem": .metin("birak")])', "BIRAK `eylem: birak` göndermiyor"),
        ("        guard birakOnay else {\n            birakOnay = true\n", "BIRAK tek dokunuşla gidiyor"),
        ("renk: .rdlZarar, yukleniyor: mesgul) { Task { await birak(tur) } }\n                    .fixedSize()", "BIRAK pilot hayalet tuşu değil (d2 bulgu 4)"),
    ):
        if parca not in kal:
            y["Y9"].append(neden)
    for parca, neden in (
        ("simdi: usd(canli(a.deger)), parcali: usd(canli(b.deger))", "DEĞER satırı sunucunun `deger`i değil / çevrimdışı kapısız"),
        ("simdi: pnl(canli(a.net)), parcali: pnl(canli(b.net))", "NET satırı sunucunun `net`i değil / çevrimdışı kapısız"),
        ("func canli(_ x: Double?) -> Double? { canliVar ? x : nil }", "canlı kapısı yok"),
        ("let q = SKIkiPlanSaf.adetHanesi(g.plan.sembol)", "adet hanesi sembole göre değil (pilot SYMS.q)"),
        ("// IKIPLAN-SAF:BAS\nenum SKIkiPlanSaf {", "saf çekirdek işaretli blokta değil (I-P06b keser)"),
        ('case "ETH": return 5\n        case "SOL": return 3', "adet hanesi tablosu pilottan farklı"),
        ("guard s >= 3_600 else { return String(format: \"%02d:%02d\", dk, sn) }", "1 sa üstünde saniye basılıyor (ritimle uyumsuz)"),
    ):
        if parca not in par:
            y["Y9"].append(neden)
    if '"sk.train.ikiplan.ucret"' in par + en + tr:
        y["Y9"].append("`sk.train.ikiplan.ucret` silinmedi (TR D1: tek ücret etiketi)")
    # d3: 0'da parça bekleniyorsa FİYAT BEKLENİYOR, sefer bitişinde (parça kalmadı) tur kapanana dek BİTİYOR.
    if (": g.siradakiParcaMs != nil ? AppLocale.t(\"sk.train.ikiplan.fiyatBekleniyor\"" not in kal
            or ": g.turBitisMs == nil ? AppLocale.t(\"sk.train.ikiplan.kapaniyor\"" not in kal
            or "Text(verbatim: kalanMs > 0 ? SKM3Bicim.geriSayim(kalanMs / 1_000)" not in kal):  # X347: ortak geri sayım biçimi
        y["Y9"].append("sayaç 0'da: parça beklemesi / sefer bitişi ayrımı yok (d3 D1)")
    if "let simdi = SKIkiPlanKarneSunum.eksi($0.ucret.now, dil), parcali = SKIkiPlanKarneSunum.eksi($0.ucret.spread, dil)" not in kal:
        y["Y4"].append("kurulum ücreti işaretli değil (d3 Z2)")
    oynatici = (UYG / "SK/Train/SKDersOynatici.swift").read_text(encoding="utf-8")
    if "let h = await d.turAc(karar)\n                                  if h == nil { ritim += 1 }" not in oynatici:
        y["Y9"].append("tur açılınca tazeleme ritmi yeniden kurulmuyor (d3: oyuncunun açtığı tur tazelenmiyordu)")
    if ".accessibilityLabel(Text(verbatim: o.ad))" not in par:
        y["Y9"].append("segment çipi a11y etiketi fiyatla birleşiyor (d2 bulgu 5)")
    seridim = (UYG / "SK/Train/SKTurDurumu.swift").read_text(encoding="utf-8")
    if "if sefer.durum == .acik, kalip != .zamanaYayma, let bitis = SKM3Istemci.an(sefer.siradakiTur) {" not in seridim:
        y["Y9"].append("tur şeridi zamana-yaymada mum takvimine sayıyor (d2: «0:43» bayat sayaç)")
    if "let s = g.siradakiParcaMs {" not in par or "return (AppLocale.t(\"sk.train.ikiplan.bitiseKalan\", value: \"CAMPAIGN ENDS IN\"), g.planBitisMs)" not in par:
        y["Y9"].append("sayaç sunucunun `siradakiParcaMs`/`planBitisMs` anından değil")
    if "var baslangicMs: Int? = nil\n" not in gra or "limit: mumSayisi, baslangicMs: baslangicMs)" not in gra:
        y["Y9"].append("SKTrainGrafigi başlangıcı klines'a geçmiyor (varsayılan nil = beş ders birebir)")

    # Y8 · sözlük
    anahtarlar = set(re.findall(r'"(sk\.train\.(?:yayma|ikiplan)\.\w+)"', kal + par))
    for a in sorted(anahtarlar):
        for ad, k in (("EN", en), ("TR", tr)):
            if not re.search(rf'^"{re.escape(a)}" = "', k, re.M):
                y["Y8"].append(f"{a} {ad}'de yok")
    if len(anahtarlar) < 36:
        y["Y8"].append(f"anahtar sayısı {len(anahtarlar)} < 36")

    kirmizi = [f"   · {k} · {m}" for k, v in y.items() for m in v]
    if kirmizi:
        print("🔴 ZAMANA-YAYMA KURULUMU (P06 I-P06a)")
        print("\n".join(kirmizi))
        return 1
    print(f"✅ sk_yayma_kurulum_p06a: Y1 {len(SABITLER)} sabit · 4 segment · gömülü 0 · Y2 seçim zorunlu · Y3 OFFLINE kilit · "
          f"Y4 özet 5 satır önizlemeden · bayat 0 · hesap 0 · Y5 gövde {len(govde)} = Server · Y6 kurulum KUR_MUM · koşu .cizgi · varsayılan birebir · "
          f"Y7 ortak ad · rol · Y8 sözlük {len(anahtarlar)} × EN/TR · Y9 kare 3 sunucudan · S1 · BIRAK çift dokunuş")
    return 0


if __name__ == "__main__":
    sys.exit(main())

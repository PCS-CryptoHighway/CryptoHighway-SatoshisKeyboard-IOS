#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — P08 POZİSYON (P08-PLAN §3 I-P08a Dalga 1, orkestra 938ef051, 2026-11-02)
═══ NEDEN VAR ══════════════════════════════════════════════════════════════
P08 oynatıcısı boş iskeletti. Kare 1–3 (YENİ POZİSYON kutusu, açık pozisyon satırı, mesafe göstergesi, kaldıraç
kaydırıcısı) şimdi çizilir. Dersin anı «kaldıraç değişince çizgi aynı satırda yer değiştirir»: çizgi, mesafe, ücret ve
K/Z SUNUCUNUN sayısıdır (KARAR 61). Kurallar:
  T1 SEÇENEK   — yön · kaldıraç · teminat yalnız ders sabitlerinden (`TEMINATLAR` · `KALDIRAC_*` · `*_VARSAYILAN`);
                 P08 dosyalarında gömülü liste ya da aralık yok.
  T2 HESAP YOK — sunucunun sayılarına aritmetik işleç değmez (yalnız biçim + yerleştirme); `reduce`/`+=` yok; formül
                 (1/L, MMR, FEE çarpımı) yok.
  T3 GÖVDE     — açılış `{yon, kaldirac, teminat}` = Server `P08IstemciAcisSemasi`; karar `{islem:'kapat'}` ·
                 `{islem:'kaldirac', kaldirac}` = `P08IstemciKararSemasi` (katı).
  T4 KAPI      — OPEN `bekleme == nil && !mesgul` + tek sebep satırı (KARAR 97); önizleme ŞİMDİKİ seçimle eşleşmiyorsa
                 «—»; RED'de karar gitmez.
  T5 ARA HÂL   — §3 ders 4 baştan: «LIQUIDATING…» (`tasfiyeBekliyor`, CLOSE + kaydırıcı kilitli) · funding kaydı
                 bekleniyor (sunucu saati, sessiz donma yok) · saat başı 409 (`SAAT_OTURUYOR` → OPEN `MUM_GECIKME_MS`
                 bekler + satır) · tuş meşgul (yükleniyor + kilit).
  T6 RİTİM     — pozisyon açıkken `GET /sefer` 1 sn (ekranda + öndeyken, okuma hatasında durur); satırın tazelemesi
                 ANİMASYONSUZ (`.transaction` — 554 K1: animasyonlu tazeleme DisplayLink 15–20 ms/s); açılış önizlemesi
                 yalnız seçim değişince (erteleme); kaydırıcı önizlemesi ≤ 4/sn yalnız sürüklerken; öne dönünce okunur.
  T7 GRAFİK    — 1h mum PERP MARK (§4 S3): P08 `kaynak: .perpMark(canli: markFiyat)`; `SKTrainGrafigi` varsayılanı
                 `.spot` (altı ders birebir); perp kaynakta spot WS tiki uygulanmaz, spot «son nokta»ya yazılmaz.
  T8 SÖZLÜK    — kullanılan `sk.train.p08.*` anahtarları EN+TR'de, EN değeri koddaki varsayılanla aynı; blok Onay 208.
  T9 ROZET     — üst canlı rozeti P08'de sunucunun perp alanlarından (`SKKalipCanliDurumu`).
                 KARAR 97 Ek 1 · X252: rozet EKRANDAKİ sayıyı anlatır — pozisyon yokken anlık görüntü «SON İŞLEM»
                 (nabızsız), önizleme yolda «bağlanıyor», okunamadı / perp canlısız «çevrimdışı»; spot akışa düşüş yok.
  T10 BAĞ      — DTO alanları Server S-P08 Zod'uyla birebir: `TasfiyeGorunurDurumSemasi` (+ iç atr · esikAtr · funding ·
                 FundingSatiri) ve `TasfiyeOnizlemeDtoSemasi` iki dalı (kalip/dal ayıracı hariç); ders kartı `bitis`
                 (`KART_BITISLERI`) → `sk.train.kart.bitis.pozisyon` ilk dal; 409 `neden` adları Server'da.
  T11 ⓘ İKİNCİ KATMAN (I-P08c, pilot `sheetHTML` :296-318 · `posHead` :258) — YENİ POZİSYON başlığında ve pozisyon
                 başlığında ⓘ (`train.ders.p08`); satırlar `SKP08Sunum.ikinciKatman` (P08-IKINCI-KATMAN bloğu) yalnız
                 sunucu alanlarını YERLEŞTİRİR: blokta `-` `/` yok, `*` yalnız oran biçimi (`o * 10_000`), `+` yalnız metin
                 birleştirme. «IF YOU OPEN NOW» başlığı yalnız eşleşen önizleme varken; canlı yoksa satır yok. `m` = `MMR`
                 ders sabiti (gömülü 0.004/0.005 yok). Pilotun `fo/M` · kapanış ücreti · «1/L - m» sonucu · tasfiye dökümü
                 S-P08 önizlemesinde yok → satırı yok. Sayfa başlığı `canliBasligi`ndan. İniş d1: sıra pilot (SENİNKİ →
                 ücret formülü, Z1) · iki ⓘ VoiceOver ipucunda ayrışır (Z2) · pozisyon OFFLINE'da bölüm yok (Z3, KARAR 97) ·
                 K-A/Z6: iki anahtar `train` grubunda Server'da doğar (Onay 213) — DEFTER Server aynasıdır
                 (`src/content/sk/i18n/{en,tr}/train.json` › `p08.simdiAcarsan` · `p08.seninki`): aynada yoksa iOS `.strings`te
                 de YOK ve satır/başlık `katalogda` kapısıyla çizilmez; aynada varsa iOS iki dilde bayt bayt aynı.
  D  SAF+DTO   — `SKP08Saf` + `SKTrainTasfiye*` + `SKHamJSON` kesitleri swiftc ile derlenir, fikstürle koşar.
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
KAL = UYG / "SK/Train/Kalip/SKKalipTasfiye.swift"
PAR = UYG / "SK/Train/SKP08Parcalari.swift"
MOD = UYG / "SK/Train/SKTrainModelleri.swift"
SRV = UYG / "SK/Train/SKTrainServisi.swift"
GRF = UYG / "SK/Train/SKTrainGrafigi.swift"
PYS = UYG / "SK/Servis/SKPiyasaServisi.swift"
HAM = UYG / "SK/Ekranlar/SKM3KokYoklamasi.swift"
BES = UYG / "SK/Uyanis/SKUyanisRoot.swift"
EN = UYG / "Localization/en.lproj/Localizable.strings"
TR = UYG / "Localization/tr.lproj/Localizable.strings"
ENV = KOK / "tools/numbers/istek_seli_envanter.tsv"
PROBE = KOK / "tools/numbers/sk_p08_pozisyon_probe.swift"
FIKSTUR = KOK / "tools/numbers/sk_p08_pozisyon_fikstur.json"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

# T2 — sunucunun sayıları (gorunurDurum · önizleme): istemci bunlara aritmetik işleç değdirmez.
SUNUCU_SAYILARI = (r"(?:tasfiyeFiyati|giris|adet|markAcilis|markFiyat|sonIslem|kzNetP1x|ucretP1x|"
                   r"teminatP1x|buyuklukP1x|acilisUcretiP1x|ekTeminatP1x|bakiyeP1x|netP1x|teminattanP1x|tutarP1x|enYakinAtr|"
                   r"olcekAtr|olcek|markPrice|mark|oran|fiyat|deger|teminat|yuzde|atr|mesafe|sonrakiMs|uyari|veri)")
# İniş d1 Z5 · AÇIK MUAFİYET (yerleşim/biçim, para hesabı değil): funding geri sayımı = sunucunun anı − sunucu saati
# (plan «sunucu saati»). Tarama bu tam ifadeyi atlar; başka her aritmetik kırmızı.
# X347: sayaç metni tek kapıdan (`SKM3Bicim.geriSayim` + VoiceOver `geriSayimSesli`, sn) — muaf ifade ms farkının sn'ye çevrimi.
T2_MUAF = ("(g.funding.sonrakiMs - simdiMs) / 1_000",
           # 554 K1: sayaç TAKVİMİ funding anından (ms → Date; P06 `sayac.hedefMs / 1_000` emsali) — yerleşim, para değil.
           "CountdownSchedule(deadline: Date(timeIntervalSince1970: g.funding.sonrakiMs / 1_000))",
           # X347: kartın iki anlık takvimi (funding anı, cihaz ekseninde) — yerleşim, para değil.
           "Date(timeIntervalSince1970: sonrakiMs / 1_000)")


# T11 — `MMR` sabiti ⓘ formülüne yalnız bu satırlarla taşınır (okuma + iki çağrı); başka `mmr` T2'de kırmızı.
T11_MMR_TASIMA = ("    let mmr: Double?\n",
                  'mmr = sabitler["MMR"]?.deger.sayi.flatMap { $0 > 0 && $0 < 1 ? $0 : nil }',
                  "SKP08Sunum.ikinciKatman(acilis: $0, mmr: k.mmr, fee: k.fee,",
                  "SKP08Sunum.ikinciKatman(pozisyon: g, canliVar: canliVar, mmr: k.mmr,")


def yorumsuz(k: str) -> str:
    return re.sub(r"//[^\n]*", "", k)


def dizesiz(k: str) -> str:
    return re.sub(r'"(?:[^"\\]|\\.)*"', '""', yorumsuz(k))


def probe() -> tuple[bool | None, str]:
    mod = MOD.read_text(encoding="utf-8")
    par = PAR.read_text(encoding="utf-8")
    m_mod = re.search(r"// MARK: - tasfiye \(P08\).*?(?=// MARK: - )", mod, re.S)
    m_ek = re.search(r"// MARK: - SKHamJSON · Train ekleri.*", mod, re.S)
    m_saf = re.search(r"// P08-SAF:BAS\n(.*?)// P08-SAF:SON", par, re.S)
    m_ham = re.search(r"\nenum SKHamJSON: Decodable \{.*?\n\}\n", HAM.read_text(encoding="utf-8"), re.S)
    # KARAR 97 Ek 1 · X252: `SKP08Saf.canli` rozet hâlini `SKBeslemeDurumu` olarak döner. Enum'un gövdesi uygulama
    # bağımlı (PriceStore · RealTimeCenter) → kesite yalnız GERÇEK vaka satırları alınır (ilk `static func`a dek).
    m_bes = re.search(r"\nenum SKBeslemeDurumu: Equatable \{\n(.*?)\n    static func", BES.read_text(encoding="utf-8"), re.S)
    vakalar = re.findall(r"^    case (\w+)$", m_bes.group(1), re.M) if m_bes else []
    bes = "enum SKBeslemeDurumu: Equatable {\n" + "".join(f"    case {v}\n" for v in vakalar) + "}\n"
    if not (m_mod and m_ek and m_saf and m_ham and PROBE.is_file() and FIKSTUR.is_file()) or len(vakalar) < 4:
        return False, "kesit bulunamadı (P08 modelleri · SKHamJSON ekleri · P08-SAF · SKHamJSON · SKBeslemeDurumu · probe · fikstür)"
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-p08-") as d:
        kesit = Path(d) / "Kesit.swift"
        kesit.write_text("import Foundation\n" + m_ham.group(0) + "\n" + m_ek.group(0) + "\n" + m_mod.group(0) + "\n"
                         + bes + "\n" + m_saf.group(1), encoding="utf-8")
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
    if kos.returncode != 0 or not mm or mm.group(2) != "0" or int(mm.group(1)) < 100:
        dusen = [l.strip() for l in kos.stdout.splitlines() if l.strip().startswith("✕")]
        return False, f"fikstür düştü (çıkış {kos.returncode}): " + ("; ".join(dusen[:4]) or kos.stdout[-200:])
    return True, mm.group(1)


def main() -> int:
    y: dict[str, list[str]] = {k: [] for k in ("T1", "T2", "T3", "T4", "T5", "T6", "T7", "T8", "T9", "T10", "T11", "T12", "D")}
    try:
        kal, par = KAL.read_text(encoding="utf-8"), PAR.read_text(encoding="utf-8")
        srv, grf, pys = SRV.read_text(encoding="utf-8"), GRF.read_text(encoding="utf-8"), PYS.read_text(encoding="utf-8")
        en, tr, env = EN.read_text(encoding="utf-8"), TR.read_text(encoding="utf-8"), ENV.read_text(encoding="utf-8")
        sunucu = (ortak_kok() / "src/features/sk-train/kalip/tasfiye.ts").read_text(encoding="utf-8")
        sema = (ortak_kok() / "src/features/sk-train/train.schema.ts").read_text(encoding="utf-8")
        kayit = (ortak_kok() / "src/features/sk-train/kalip.kayit.ts").read_text(encoding="utf-8")
        kart = (UYG / "SK/Train/SKDersKarti.swift").read_text(encoding="utf-8")
        mod = MOD.read_text(encoding="utf-8")
    except OSError as e:
        print(f"🔴 P08 POZİSYON ölçülemedi: {e}")
        return 1
    # Saf çekirdeğin yerleşimi (oran/çentik/adım) D'de davranışla sınanır; T1/T2 çağıran kodu tarar.
    # I-P08c: ⓘ bloğu T2'nin genel taramasından çıkar, T11'in sıkı kuralına girer (aşağıda).
    m_ik = re.search(r"// P08-IKINCI-KATMAN:BAS[^\n]*\n(.*?)// P08-IKINCI-KATMAN:SON", par, re.S)
    ik = m_ik.group(1) if m_ik else ""
    kod = dizesiz(kal) + dizesiz(re.sub(r"// P08-SAF:BAS\n.*?// P08-SAF:SON|// P08-IKINCI-KATMAN:BAS.*?// P08-IKINCI-KATMAN:SON",
                                        "", par, flags=re.S))
    for muaf in T2_MUAF:
        if muaf not in kod:
            y["T2"].append(f"muafiyet ifadesi yok (bayat muafiyet): `{muaf}`")
        kod = kod.replace(muaf, "MUAF")

    # T1 · seçenekler sabitten
    for parca, neden in (
        ('let tl = metin("TEMINATLAR").flatMap(SKP08Saf.teminatlar), let tv = tam("TEMINAT_VARSAYILAN"), tl.contains(tv),',
         "teminatlar/varsayılan ders sabitinden değil"),
        ('guard let sym = metin("SYM"), let lmin = tam("KALDIRAC_MIN"), let lmax = tam("KALDIRAC_MAX"),', "kaldıraç aralığı sabitten değil"),
        ('let adim = tam("KALDIRAC_ADIM"), adim > 0, let lv = tam("KALDIRAC_VARSAYILAN"), lmin <= lv, lv <= lmax,',
         "kaldıraç adımı/varsayılanı sabitten değil"),
        ("let y = yon ?? .long, l = kaldirac ?? k.kaldiracVarsayilan, m = teminat ?? k.teminatVarsayilan",
         "seçimsiz değerler varsayılan sabitten değil"),
        ("SKSegmentSecici(ogeler: SKTrainTasfiyeYonu.allCases.map", "yön seçenekleri Server enum'undan değil"),
        ("SKSegmentSecici(ogeler: teminatlar.map", "teminat çipleri sabitten değil"),
    ):
        if parca not in kal + par:
            y["T1"].append(neden)
    for desen, neden in (
        (r"\[\s*50\s*,\s*100\s*,\s*250\s*\]", "gömülü teminat listesi"),
        (r"\b1\s*\.\.\.\s*50\b|\b(?:in|min:)\s*1\s*,\s*(?:max:)?\s*50\b", "gömülü kaldıraç aralığı"),
        (r"\bdeger:\s*25\b|\bkaldirac:\s*25\b|\bteminat:\s*100\b", "gömülü varsayılan"),
        (r"\?\?\s*\d+\b", "gömülü varsayılan (`?? sayı`)"),
    ):
        if re.search(desen, kod):
            y["T1"].append(neden)

    # T2 · hesap yok
    for m in re.finditer(r"(?:[-+*/]\s*(?:[\w$]+\.)*" + SUNUCU_SAYILARI + r"\b(?!\s*[:(])|\b(?:[\w$]+\.)+"
                         + SUNUCU_SAYILARI + r"\s*[-+*/](?!>))", kod):
        y["T2"].append(f"sunucu sayısına aritmetik: `{m.group(0).strip()}`")
    if re.search(r"\.reduce\(|\bsum\b|\+=(?!\s*1\b)", kod):
        y["T2"].append("toplama (`reduce` / `+=`) var")
    # T11 açık muafiyet: `mmr` yalnız sabitten okunup ⓘ bloğuna YERLEŞTİRMEK için taşınır (aşağıdaki tam satırlar).
    kod_f = kod
    for muaf in T11_MMR_TASIMA:
        kod_f = kod_f.replace(dizesiz(muaf), "")
    if re.search(r"1\s*/\s*Double\(|\bMMR\b|\bmmr\b|1\s*-\s*1\s*/|\*\s*(?:k\.)?fee\b(?!\s*\*\s*10_000)", kod_f):
        y["T2"].append("istemcide tasfiye/ücret formülü (1/L · MMR · FEE çarpımı)")
    for parca, neden in (
        ("SKSayi.bps(p * 100, dil: dil, hane: 2...2)", "yüzde biçimi tek biçimleyiciden değil (K6 Y3)"),
        ("        SKSanalDolar.metin(-SKTrainPara.dolar(p1x), dil: dil)\n", "ücret satırı sunucunun ücretinden değil"),
        ("deger: canliVar ? g.ucretP1x.map { SKP08Sunum.ucret(p1x: $0, dil: dil) } ?? \"—\" : \"—\",", "pozisyon ücreti `ucretP1x`ten değil"),
        ("let kz = canliVar ? g.kzNetP1x.map(SKTrainPara.dolar) : nil", "K/Z sunucunun `kzNetP1x`inden değil"),
        ("SKTasfiyeGostergesi(mesafeAtr: m?.atr, bant: canliVar ? g.bant : nil, olcek: g.olcekAtr,\n"
         "                                    centikler: [g.esikAtr.uyari, g.esikAtr.veri])", "gösterge sunucunun mesafe/bant/ölçek/eşiğinden değil"),
        ("Capsule().fill(SKP08Sunum.renk(bant))", "bant rengi sunucunun `bant`ından değil"),
    ):
        if parca not in kal + par:
            y["T2"].append(neden)

    # T3 · gövdeler = Server
    for parca, neden in (
        ('["yon": .metin(yon.rawValue), "kaldirac": .sayi(Double(kaldirac)), "teminat": .sayi(Double(teminat))]', "açılış gövdesi"),
        ('["islem": .metin("kaldirac"), "kaldirac": .sayi(Double(l))]', "kaldıraç gövdesi"),
        ('static var kapatGovdesi: [String: SKHamJSON] { ["islem": .metin("kapat")] }', "kapat gövdesi"),
        ("let h = await baglam.turAc(SKP08Saf.acilisGovdesi(yon: y, kaldirac: l, teminat: m))", "OPEN açılış gövdesiyle değil"),
        ("kararHatasi = await baglam.kararVer(tur.id, SKP08Saf.kapatGovdesi)", "CLOSE kapat gövdesiyle değil"),
        ("kararHatasi = await baglam.kararVer(tur.id, SKP08Saf.kaldiracGovdesi(l))", "kaydırıcı kaldıraç gövdesiyle değil"),
    ):
        if parca not in kal + par:
            y["T3"].append(neden)
    for parca, neden in (
        (".object({ yon: z.enum(['long', 'short']), kaldirac: z.number().int(), teminat: z.number() })",
         "Server `P08IstemciAcisSemasi` değişti — açılış gövdesi yeniden eşlenmeli"),
        ("z.object({ islem: z.literal('kapat') }).strict(),", "Server kapat kararı değişti"),
        ("z.object({ islem: z.literal('kaldirac'), kaldirac: z.number().int() }).strict(),", "Server kaldıraç kararı değişti"),
    ):
        if parca not in sunucu:
            y["T3"].append(neden)

    # T4 · OPEN kapısı + eşleşme + RED
    for parca, neden in (
        ("acik: bekleme == nil && !mesgul,", "OPEN kapısı `bekleme`ye bağlı değil"),
        ("sebep: Self.sebep(bekleme),", "OPEN sebep satırı yok"),
        ("let o = onizleme.flatMap { SKP08Saf.eslesir($0, yon: y, kaldirac: l, teminat: m) ? $0 : nil }", "bayat önizleme gösteriliyor"),
        ("bekleme: SKP08Saf.acilisBeklemesi(o, saatOturuyor: saatOturuyor)", "kapı eşleşen önizlemeden değil"),
        ("guard !mesgul, SKP08Saf.kaldiracGonderilir(kaldiracOnizleme, hedef: l, simdiki: g.kaldirac) else {", "RED'de karar gidiyor"),
    ):
        if parca not in kal + par:
            y["T4"].append(neden)

    # T5 · ara hâller
    for parca, neden in (
        ("let ara = SKP08Saf.araHal(g, simdiMs: simdiMs)", "ara hâl sunucu saatiyle değil"),
        ("let simdiMs = SKTrainZaman.simdi(max(an.date, Date())).timeIntervalSince1970 * 1_000", "ara hâl/sayaç cihaz saatiyle (ya da geçmiş anı okuyor; X347b)"),
        ("SKSayacTakvimi(CountdownSchedule(deadline: Date(timeIntervalSince1970: g.funding.sonrakiMs / 1_000))) { an in",
         "sayaç takvimi funding anına göre değil (sabit saniyelik takvim satırı her saniye yeniden kurar — 554 K1; P06 d1 D1 emsali)"),
        ("let kilitli = mesgul || ara == .tasfiyeEdiliyor", "tasfiye beklerken / meşgulken kilit yok"),
        ('? AppLocale.t("sk.train.tasfiye.tasfiyeEdiliyor", value: "LIQUIDATING…")', "CLOSE «LIQUIDATING…» (Server aynası) değil"),
        ('if ara == .tasfiyeEdiliyor {\n            SKYuzeyDurumu(metin: AppLocale.t("sk.train.p08.tasfiyeEdiliyorSatir",', "tasfiye satırı yok"),
        ('if ara == .fundingBekliyor {\n                Text(verbatim: AppLocale.t("sk.train.tasfiye.fundingBekliyor"', "funding bekleme satırı (Server aynası) yok"),
        ("adim: kaldiracAraligi.adim, acik: !kilitli && canliVar,", "kaydırıcı ara hâlde/OFFLINE açık"),
        ("                                   yukleniyor: mesgul, bas: kapat)", "CLOSE meşgul değil"),
        ("yukleniyor: mesgul, bas: ac)", "OPEN meşgul değil"),
        ("if h == .saatOturuyor {\n            saatOturuyor = true", "saat başı 409 OPEN'ı bekletmiyor"),
        ("try? await Task.sleep(for: .seconds(SKP08Saf.saatOturmaSn))\n            saatOturuyor = false", "saat başı beklemesi süresiz"),
        ('case (409, "MARKET_OFFLINE") where ayrinti(mesaj, "neden") == "SAAT_OTURUYOR": return .saatOturuyor', "409 SAAT_OTURUYOR ayrılmıyor"),
        ('case (409, "MARKET_OFFLINE") where ayrinti(mesaj, "neden") == "FUNDING_BEKLIYOR": return .fundingBekliyor', "409 FUNDING_BEKLIYOR ayrılmıyor"),
    ):
        if parca not in kal + par + srv:
            y["T5"].append(neden)
    i_ozel = srv.find('"SAAT_OTURUYOR": return .saatOturuyor')
    i_genel = srv.find('case (409, "MARKET_OFFLINE"): return .fiyatYok')
    if i_ozel < 0 or i_genel < 0 or i_ozel > i_genel:
        y["T5"].append("genel MARKET_OFFLINE ara hâllerden önce eşleşiyor (OFFLINE der)")
    if "MUM_GECIKME_MS" not in (ortak_kok() / "src/features/sk-train/mum.service.ts").read_text(encoding="utf-8"):
        y["T5"].append("Server `MUM_GECIKME_MS` bulunamadı — `saatOturmaSn` aynası doğrulanamadı")

    # T6 · ritim
    for parca, neden in (
        ("TazelemeAnahtari(tur: tur.id, etkin: gorunur && onde && baglam.okumaHatasi == nil)", "1 sn tazeleme ekran/ön/okuma hatasına bağlı değil"),
        ("            .transaction { t in t.animation = nil }\n            .task(id: TazelemeAnahtari",
         "pozisyon satırının 1 sn tazelemesi animasyonlu (oynatıcının reveal geçişi tur kapanışı → karne içindir; satırda her saniye "
         "0,22 sn animasyon = DisplayLink 15–20 ms/s — 554 K1)"),
        ("try? await Task.sleep(for: .seconds(SKP08Saf.pozisyonTazelemeSn))\n            if Task.isCancelled { return }\n            baglam.yenidenSor()",
         "pozisyon açıkken 1 sn GET /sefer yok"),
        ("KaydiriciAnahtari(tur: tur.id, surukleniyor: surukleniyor)", "kaydırıcı önizlemesi sürüklemeye bağlı değil"),
        ("if let l = kaldiracTaslak, l != sorulan {", "kaydırıcı aynı değeri yeniden soruyor"),
        ("let bekle = deneme == 0 ? SKP08Saf.kaydiriciOnizlemeSn : max(SKP08Saf.kaydiriciOnizlemeSn, IstekGeriCekilme.gecikme(",
         "kaydırıcı önizlemesi ≤ 4/sn / geri çekilmeli değil"),
        ("try? await Task.sleep(for: Self.onizlemeErtelemesi)", "açılış önizlemesi ertelemesiz"),
        ("etkin: baglam.sefer.durum == .acik && gorunur && onde)) {", "açılış önizlemesi arka planda / ekran dışında"),
        ("onde = true\n            // §3 ders 5: arka plandan dönünce yeniden okunur (K/Z · mesafe · funding).\n            baglam.yenidenSor()",
         "öne dönünce yeniden okunmuyor"),
        ("try await SKTrainServisi.ortak.tasfiyeAcilisOnizleme(", "açılış önizlemesi sunucunun ucundan değil"),
        ("try await SKTrainServisi.ortak.tasfiyeKaldiracOnizleme(", "kaldıraç önizlemesi sunucunun ucundan değil"),
    ):
        if parca not in kal:
            y["T6"].append(neden)
    if kal.count("while !Task.isCancelled") != 2:
        y["T6"].append("yoklama döngüsü sayısı 2 değil (envanter satırıyla eşleşmeli)")
    if not re.search(r"^SK/Train/Kalip/SKKalipTasfiye\.swift\t2\tgeri-cekilmeli\t", env, re.M):
        y["T6"].append("istek_seli envanterinde P08 satırı yok / sayı 2 değil")

    # T7 · grafik perp mark
    for parca, neden in (
        ("kaynak: .perpMark(canli: g?.markFiyat))", "P08 grafiği perp mark kaynağıyla değil"),
        ("SKTrainGrafigi(sembol: k.taban, aralik: SKTrainGrafikSunum.aralik(k.atrAraligi),", "grafik aralığı `ATR_ARALIK`tan değil (1h)"),
        ('stil: .kesik, baslik: liq))', "LIQ çizgisi zarar kesik değil (KARAR 145)"),
        ("SKTrainRolSunum.fiyatCizgisi(SKTrainRolSunum.seviyeCizgisi(.giris, g.giris))", "ENTRY ortak seviye rolünden değil"),
    ):
        if parca not in kal:
            y["T7"].append(neden)
    for parca, neden in (
        ("    var kaynak: Kaynak = .spot\n", "`SKTrainGrafigi` varsayılanı spot değil (altı ders birebir)"),
        ("guard !kaynak.perp, gorunur, yukluAnahtar == anahtar,", "perp kaynakta spot WS tiki uygulanıyor"),
        ("? try await SKPiyasaServisi.ortak.markKlines(sembol: sembol, aralik: aralik, limit: mumSayisi)", "perp mumlar mark ucundan değil"),
        ('+ (kaynak.perp ? "|perp" : "")', "perp/spot yükleme anahtarı ayrı değil"),
        ("if !kaynak.perp { SKGrafikSonNokta.ortak.yaz(sembol, fiyat: fiyat, an: simdi) }", "perp tik spot son noktaya yazılıyor"),
        # 578 (X150): geçmişten «son görülen» `sonGorulen` ile seçilir; perp kapısı aynı (çapa tazelendi).
        ("if !kaynak.perp {\n                // X150 (KARAR 97", "perp mum spot son noktaya yazılıyor"),
        (".onChange(of: kaynak.canliMark) { _, f in\n                guard kaynak.perp,", "perp canlı tik sunucunun mark'ından değil"),
    ):
        if parca not in grf:
            y["T7"].append(neden)
    if 'Endpoint(path: "/market/mark-klines", method: .GET' not in pys:
        y["T7"].append("mark mum ucu `/market/mark-klines` değil (S-P08g)")
    for diger in sorted((UYG / "SK/Train/Kalip").glob("SKKalip*.swift")):
        if diger.name != KAL.name and "kaynak: .perpMark" in diger.read_text(encoding="utf-8"):
            y["T7"].append(f"{diger.name} perp kaynak kullanıyor (yalnız P08)")

    # T8 · sözlük
    kullanilan = dict(re.findall(r'AppLocale\.t\("(sk\.train\.p08\.\w+)",\s*value: "((?:[^"\\]|\\.)*)"\)', kal + par))
    # Server aynası (`train:tasfiye.*` · `kart.bitis.*`, Onay 207): ikinci anahtar yok; EN değeri kodla aynı, iki evde.
    ayna = dict(re.findall(r'AppLocale\.t\("(sk\.train\.(?:tasfiye|kart\.bitis)\.\w+)",\s*value: "((?:[^"\\]|\\.)*)"\)', kal + par + kart))
    ayna.update(re.findall(r'\("(sk\.train\.tasfiye\.\w+)", "((?:[^"\\]|\\.)*)"\)', srv))
    if len(ayna) < 7:
        y["T8"].append(f"Server aynası anahtarı {len(ayna)} < 7 (tasfiye ×6 + kart.bitis)")
    if re.search(r'"sk\.train\.p08\.(?:tasfiyeEdiliyor|fundingKaydi|saatOturuyor|uyari|red|kisildi)"', en + tr + kal + par + srv):
        y["T8"].append("ara hâl metni hem aynada hem `sk.train.p08.*`ta (aynı rol iki anahtar)")
    kullanilan.update(ayna)
    for a, deger in sorted(kullanilan.items()):
        me = re.search(rf'^"{re.escape(a)}" = "((?:[^"\\]|\\.)*)";', en, re.M)
        if not me:
            y["T8"].append(f"{a} EN'de yok")
        elif me.group(1) != deger:
            y["T8"].append(f"{a} EN «{me.group(1)}» ≠ kod «{deger}»")
        if not re.search(rf'^"{re.escape(a)}" = "', tr, re.M):
            y["T8"].append(f"{a} TR'de yok")
    if len(kullanilan) < 29:
        y["T8"].append(f"anahtar sayısı {len(kullanilan)} < 29 (22 P08 + 7 ayna)")
    for ad, k in (("EN", en), ("TR", tr)):
        if not re.search(r"/\* P08-PLAN §3 I-P08a[^\n]*TR Onay 208[^\n]*\*/\n\"sk\.train\.p08\.", k):
            y["T8"].append(f"{ad} bloğu Onay 208 notuyla başlamıyor")

    # T9 · canlı rozet + şerit (iniş d1 D1 · KARAR 97): pozisyon yokken önizleme anlık görüntüsü canlı sayılmaz
    for parca, neden in (
        # KARAR 97 Ek 1 · X252: rozet ekrandaki sayının hâli; pozisyon yokken spot akışa düşmez (`nil` yok), anlık görüntü
        # «SON İŞLEM» (canlı değil), önizleme şeridin okuduğu aynı eşleşen önizleme.
        (".preference(key: SKKalipCanliDurumu.self,\n                    value: SKP08Saf.canli(pozisyon: pozisyon, okumaDustu: baglam.okumaHatasi != nil,\n"
         "                                          eslesen: SKTasfiyeKurulumu(baglam.ders.sabitler).flatMap { eslesenOnizleme($0) },\n"
         "                                          onizlemeOkunamadi: onizlemeHatasi != nil, istenebilir: SKTrainServisi.istenebilir))",
         "kalıp canlı durumu ekrandaki sayıdan bildirilmiyor (X252)"),
        ("                      onizlemeOkunamadi: Bool, istenebilir: Bool) -> SKBeslemeDurumu {\n"
         "        if let g { return g.canliVar && !okumaDustu ? .canli : .cevrimdisi }\n"
         "        if eslesen?.canli != nil { return .sonIslem }\n"
         "        if eslesen != nil || onizlemeOkunamadi || !istenebilir { return .cevrimdisi }\n"
         "        return .baglaniyor\n    }", "rozet pozisyon yokken ekrandaki sayıyı anlatmıyor (X252 · D1)"),
        ("let son = g == nil ? eslesen?.canli?.sonIslem : canliSon", "şerit eşleşmeyen önizlemeden okuyor (D1)"),
        ("let canliSon = g.flatMap { $0.canliVar && baglam.okumaHatasi == nil ? $0.sonIslem : nil }",
         "okuma düşünce şeritteki son değer canlı renkte (X252)"),
        ("let atr = g?.atr.deger ?? eslesen?.atr", "şerit ATR'si eşleşmeyen önizlemeden (D1)"),
        ("foregroundStyle(canliSon == nil ? Color.rdlSoluk : Color.rdlVeri)", "önizleme anlık görüntüsü canlı renkte (D1)"),
        ("serit(k, g: g, eslesen: eslesenOnizleme(k))", "şerit eşleşen önizlemeyle beslenmiyor (D1)"),
    ):
        if parca not in kal + par:
            y["T9"].append(neden)
    # İniş d1 Z1 · Z3 · Z4
    for parca, neden in (
        ("                if let g {\n                    pozisyonSatiri(k, tur: t, g: g, karar: karar)\n                } else {\n", "açık turda durum çözülemezse kutu çiziliyor (Z1)"),
        ("                } else {\n                    // İniş d1 Z1", "çözülemeyen durumda iskelet yok (Z1)"),
        ("(535a H).\n                    SKKalipIskeleti()\n", "çözülemeyen durumda iskelet yok (Z1)"),
        ('h == .fiyatYok ? AppLocale.t("sk.train.p08.akisYok", value: "Price feed offline. Distance paused.") : h.metin',
         "P08 OFFLINE 409 genel «no round opens» diyor (Z3)"),
        ("let karar = kararHatasi.map { (metin: Self.hataMetni($0), renk: Self.hataRengi($0)) }", "karar hatası P08 metninden geçmiyor (Z3)"),
        # 554 · rol 5: karar cevabı tuşun ÜSTÜNDE — satırda (CLOSE) ve kutuda (OPEN) tuştan önce çizilir.
        ("                notSatiri\n                if let karar {\n                    SKYuzeyDurumu(metin: karar.metin, renk: karar.renk)\n                }\n                SKPiyasaIkincilTus(",
         "CLOSE cevabı tuşun üstünde değil (554 rol 5)"),
        ("            if let karar {\n                SKYuzeyDurumu(metin: karar.metin, renk: karar.renk)\n            }\n            SKPiyasaBirincilTus(metin: String(format: AppLocale.t(\"sk.train.p08.ac\"",
         "OPEN cevabı tuşun üstünde değil (554 rol 5)"),
        ("renk: .rdlMetin, acik: !kilitli && canliVar,", "OFFLINE'da CLOSE açık (Z3)"),
        ('case .long: return AppLocale.t("sk.terminal.long", value: "LONG")', "LONG literal (Z4)"),
        ('case .short: return AppLocale.t("sk.terminal.short", value: "SHORT")', "SHORT literal (Z4)"),
    ):
        if parca not in kal + par:
            y["T9"].append(neden)
    if re.search(r'return "(?:LONG|SHORT)"', kal + par):
        y["T9"].append("yön metni literal (Z4)")

    # T10 · bağ: Swift alanları = Server Zod alanları
    def zod(govde: str) -> list[str]:
        alan, d, k = [], 0, 0
        while k < len(govde):
            c = govde[k]
            if c in "({[":
                d += 1
            elif c in ")}]":
                d -= 1
            elif d == 0:
                m = re.match(r"(\w+)\s*:", govde[k:])
                if m and (k == 0 or govde[k - 1] in " \n\t,{"):
                    alan.append(m.group(1))
                    k += m.end()
                    continue
            k += 1
        return alan

    def nesne_govdesi(metin: str, bas: int) -> str:
        i = metin.index("{", bas)
        d = 0
        for j in range(i, len(metin)):
            d += {"{": 1, "}": -1}.get(metin[j], 0)
            if d == 0:
                return metin[i + 1:j]
        return ""

    def swift(yol: str) -> list[str] | None:
        govde = mod
        for ad in yol.split("."):
            m = re.search(r"\b(?:struct|enum)\s+" + re.escape(ad) + r"\b[^{]*\{", govde)
            if not m:
                return None
            govde = nesne_govdesi(govde, m.end() - 1)
        govde = re.sub(r"\b(?:struct|enum)\s+\w+[^{]*\{", "\x00", govde)
        duz, d = [], 0
        for c in govde:  # iç gövdeleri at
            if c == "\x00":
                d += 1
                continue
            if d:
                d += {"{": 1, "}": -1}.get(c, 0) if c in "{}" else 0
                continue
            duz.append(c)
        return re.findall(r"^\s*let (\w+):", "".join(duz), re.M)

    ts = re.sub(r"/\*.*?\*/|//[^\n]*", "", sema, flags=re.S)
    m_g = re.search(r"export const TasfiyeGorunurDurumSemasi = z\s*\.object\(", ts)
    m_o = re.search(r"export const TasfiyeOnizlemeDtoSemasi = z\.discriminatedUnion\('dal', \[", ts)
    m_f = re.search(r"const FundingSatiriSemasi = z\s*\.object\(", ts)
    if not (m_g and m_o and m_f):
        y["T10"].append("Server S-P08 şemaları bulunamadı (TasfiyeGorunurDurum · TasfiyeOnizlemeDto · FundingSatiri)")
    else:
        g_govde = nesne_govdesi(ts, m_g.end())
        ic = {a: nesne_govdesi(g_govde, g_govde.index(a + ": z.object(")) for a in ("funding", "atr", "esikAtr")}
        dallar = [nesne_govdesi(ts[m_o.end():], m.start()) for m in re.finditer(r"z\s*\.object\(\s*\{\s*kalip:", ts[m_o.end():])][:2]
        for z_alan, s_yol in (
            (zod(g_govde), "SKTrainTasfiyeGorunurDurumu"),
            (zod(ic["funding"]), "SKTrainTasfiyeGorunurDurumu.Funding"),
            (zod(ic["atr"]), "SKTrainTasfiyeGorunurDurumu.Atr"),
            (zod(ic["esikAtr"]), "SKTrainTasfiyeGorunurDurumu.EsikAtr"),
            (zod(nesne_govdesi(ts, m_f.end())), "SKTrainTasfiyeFundingSatiri"),
            ([a for a in zod(dallar[0]) if a not in ("kalip", "dal")] if dallar else [], "SKTrainTasfiyeOnizlemesi.Acilis"),
            ([a for a in zod(dallar[1]) if a not in ("kalip", "dal")] if len(dallar) > 1 else [], "SKTrainTasfiyeOnizlemesi.Kaldirac"),
        ):
            s_alan = swift(s_yol)
            if not z_alan or s_alan is None or sorted(z_alan) != sorted(s_alan):
                y["T10"].append(f"{s_yol} ↔ Zod: eksik {sorted(set(z_alan) - set(s_alan or []))} · fazla {sorted(set(s_alan or []) - set(z_alan))}")
    if "export const KART_BITISLERI = ['pozisyon'] as const;" not in sema or "bitis: z.enum(KART_BITISLERI).nullable()," not in sema:
        y["T10"].append("Server ders kartı `bitis` (KART_BITISLERI) değişti")
    if "    let bitis: String?\n" not in mod:
        y["T10"].append("`SKTrainDersKartiDTO.bitis` yok")
    sm = re.search(r"static func sureMetni\(_ kart: SKTrainDersKartiDTO\) -> String\? \{(.*?)\n    \}", kart, re.S)
    smk = sm.group(1) if sm else ""
    if not (0 <= smk.find("kart.bitis") < smk.find("kart.turSuresi")) or \
            'return b == "pozisyon"\n                ? AppLocale.t("sk.train.kart.bitis.pozisyon"' not in smk:
        y["T10"].append("kart süresi `bitis` dalı ilk değil / `kart.bitis.pozisyon` anahtarıyla değil («— CANDLES» basılır)")
    for neden in ("SAAT_OTURUYOR", "FUNDING_BEKLIYOR"):
        if f"neden: '{neden}'" not in kayit + sunucu:
            y["T10"].append(f"Server 409 `neden: '{neden}'` yok — istemci sınıfı boşa düşer")

    # T11 · ⓘ ikinci katman
    try:
        bilgi = (UYG / "SK/Bilgi/SKBilgiSayfasi.swift").read_text(encoding="utf-8")
    except OSError as e:
        bilgi = ""
        y["T11"].append(f"ölçülemedi: {e}")
    if not ik:
        y["T11"].append("P08-IKINCI-KATMAN bloğu yok")
    else:
        ikd = dizesiz(ik)
        # `-` ve `/` hiç; `*` yalnız oran biçimi; `+` yalnız bir metin ("") ya da biçimleyici çağrısının yanında.
        if re.search(r"(?<![-=])-(?![>\d])|/", ikd.replace("->", "")):
            y["T11"].append("blokta `-` ya da `/` (istemci hesabı)")
        if len(re.findall(r"\*", ikd)) != 1 or "o * 10_000" not in ikd:
            y["T11"].append("blokta `*` oran biçiminden başka yerde")
        for m in re.finditer(r"\+(?!=)", ikd):
            sol, sag = ikd[:m.start()].rstrip(), ikd[m.end():m.end() + 40].strip()
            if not (sol.endswith('""') or sag.startswith('""')):
                y["T11"].append(f"blokta metin olmayan `+`: `{ikd[max(0, m.start() - 20):m.end() + 20].strip()}`")
        if re.search(r"0\.00[45]\b|0\.001\b", ikd):
            y["T11"].append("blokta gömülü oran (MMR/FEE sabitten değil)")
        if "guard o.canli != nil, let f = o.tasfiyeFiyati, simdiAcarsan != nil else { return [] }" not in ik:
            y["T11"].append("açılış satırları canlı/çizgi/başlık anahtarı yokken boş değil (uydurma satır · K-A kapısı)")
        if 'guard let mmr, liq > 0, let etiket = katalogda("sk.train.p08.seninki") else { return nil }' not in ik:
            y["T11"].append("formül satırı MMR yokken / 1x LONG'da / anahtar aynada yokken düşmüyor")
        if "        guard canliVar else { return [] }\n" not in ik:
            y["T11"].append("pozisyon ⓘ'si OFFLINE'da «LIVE VALUES» basıyor (Z3, KARAR 97)")
        if "        return v == anahtar || v.isEmpty ? nil : v\n" not in ik:
            y["T11"].append("`katalogda` kapısı anahtar yokken EN varsayılanını geçiriyor")
        if re.search(r'AppLocale\.t\("sk\.train\.p08\.(?:simdiAcarsan|seninki)"', ik):
            y["T11"].append("kapılı anahtar `AppLocale.t(_:value:)` ile basılıyor (EN varsayılanı TR'ye düşer)")
        ac = re.search(r"static func ikinciKatman\(acilis.*?\n    \}\n", ik, re.S)
        ac = ac.group(0) if ac else ""
        if not (0 <= ac.find("liqFormulu(") < ac.find("ucretFormulu(")):
            y["T11"].append("hesap satırı sırası pilot değil (SENİNKİ → ücret formülü, sheetHTML :309-312 · Z1)")
    for parca, neden in (
        ('static let bilgiKimligi = "train.ders.p08"', "ⓘ kimliği ders sayfası değil"),
        ("                SKBilgiDugmesi(kimlik: SKP08Sunum.bilgiKimligi, canli: bilgiCanli,\n"
         "                               canliBasligi: bilgiCanli.isEmpty ? nil : SKP08Sunum.simdiAcarsan)",
         "YENİ POZİSYON ⓘ yok ya da «IF YOU OPEN NOW» boşken de basılıyor"),
        ("                    SKBilgiDugmesi(kimlik: SKP08Sunum.bilgiKimligi, canli: bilgiCanli)", "pozisyon başlığında ⓘ yok (pilot posHead)"),
    ):
        if parca not in par:
            y["T11"].append(neden)
    for parca, neden in (
        ("bilgiCanli: o.map { SKP08Sunum.ikinciKatman(acilis: $0,", "kutunun ⓘ satırları eşleşen önizlemeden değil"),
        ("bilgiCanli: SKP08Sunum.ikinciKatman(pozisyon: g, canliVar: canliVar,", "pozisyon ⓘ satırları gorunurDurum'dan değil"),
        (T11_MMR_TASIMA[1], "m `MMR` ders sabitinden değil"),
    ):
        if parca not in kal:
            y["T11"].append(neden)
    if 'bolumBasligi(canliBasligi?.ingilizce ?? "LIVE VALUES", canliBasligi?.anahtar ?? "sk.bilgi.canli")' not in bilgi:
        y["T11"].append("ⓘ sayfası canlı bölüm başlığını istekten almıyor")
    try:
        dugme = (UYG / "SK/Bilgi/SKBilgiDugmesi.swift").read_text(encoding="utf-8")
    except OSError:
        dugme = ""
    if "canliBasligi.map { AppLocale.t($0.anahtar, value: $0.ingilizce) }" not in dugme:
        y["T11"].append("iki ⓘ VoiceOver'da ayrışmıyor (ipucu canlı bölüm başlığını söylemiyor · Z2)")
    # K-A · Z6: defter = Server aynası (yorum değil).
    import json
    try:
        ayna_dil = {d: json.loads((ortak_kok() / f"src/content/sk/i18n/{d}/train.json").read_text(encoding="utf-8")) for d in ("en", "tr")}
    except (OSError, ValueError) as e:
        ayna_dil = None
        y["T11"].append(f"Server `train.json` aynası ölçülemedi: {e}")
    if ayna_dil is not None:
        for kisa in ("p08.simdiAcarsan", "p08.seninki"):
            a = "sk.train." + kisa
            ios = {d: re.search(rf'^"{re.escape(a)}" = "((?:[^"\\]|\\.)*)";', t, re.M) for d, t in (("en", en), ("tr", tr))}
            sv = {d: ayna_dil[d].get(kisa) for d in ("en", "tr")}
            if sv["en"] is None and sv["tr"] is None:
                if ios["en"] or ios["tr"]:
                    y["T11"].append(f"`{a}` iOS'ta doğdu, Server aynasında yok (train Server'da doğar · K-A)")
            elif not all(ios[d] and ios[d].group(1) == sv[d] for d in ("en", "tr")):
                y["T11"].append(f"`{a}` Server aynasıyla iOS iki dilde bayt bayt değil")

    # T12 · P10 KUYRUK K1 (S-P10-3) + K4 elle test (11-06): kaydırıcı sayfanın dikey kaydırmasını yutmaz. SwiftUI
    # `DragGesture` (eşzamanlı bile) sürgü üstünden dikey çekişte sayfayı kaydırmıyordu (sim: satırdan −319 pt, sürgüden 0 pt);
    # hareket UIKit'te: pan YALNIZ YATAY BASKINSA başlar (delegate), dokunuş tap'le anında tek karar.
    for parca, neden in (
        (".overlay(SKYatayHareketYakalayici(", "kaydırıcı hareketi UIKit yakalayıcısından değil"),
        ("pan.delegate = context.coordinator", "pan'ın başlama kapısı (delegate) bağlı değil — dikey çekişi yutar"),
        ("func gestureRecognizerShouldBegin(_ g: UIGestureRecognizer) -> Bool {", "pan başlama kapısı yok"),
        ("return SKP08Saf.yatayBaskin(dx: Double(h.x), dy: Double(h.y))", "pan dikey çekişte de başlıyor (yatay baskınlık koşulu yok)"),
        ("v.addGestureRecognizer(UITapGestureRecognizer(target: context.coordinator, action: #selector(Koordinator.tap(_:))))",
         "dokunarak adım yolu yok"),
        ("                    degisiyor(l)\n                    birakildi(l)\n                }))", "dokunuş anında karar vermiyor"),
    ):
        if parca not in par:
            y["T12"].append(neden)
    mk0 = re.search(r"\nstruct SKKaldiracKaydirici: View \{\n(.*?)\n\}\n", par, re.S)
    if mk0 and re.search(r"DragGesture\(|SpatialTapGesture\(|\.onTapGesture", mk0.group(1)):
        y["T12"].append("kaydırıcıda SwiftUI hareketi (sürgü üstünden dikey çekişte sayfayı tutar — K4)")
    # P10 KUYRUK K19: VoiceOver adı/değeri çağırandan — bileşen kendi sözünü söylemez (P10 sürgüsü «LEVERAGE, 0x» okunuyordu).
    mk = re.search(r"\nstruct SKKaldiracKaydirici: View \{\n(.*?)\n\}\n", par, re.S)
    govde_k = mk.group(1) if mk else ""
    if not govde_k:
        y["T12"].append("`SKKaldiracKaydirici` gövdesi bulunamadı (K19 ölçülemedi)")
    for parca, neden in (
        (".accessibilityLabel(Text(verbatim: erisimEtiketi))", "kaydırıcının VoiceOver adı çağırandan değil (K19)"),
        (".accessibilityValue(Text(verbatim: erisimDegeri))", "kaydırıcının VoiceOver değeri çağırandan değil (K19)"),
    ):
        if parca not in govde_k:
            y["T12"].append(neden)
    if re.search(r"AppLocale\.t\(|SKP08Sunum\.", govde_k):
        y["T12"].append("kaydırıcı bileşeni kendi sözünü/biçimini söylüyor (K19: P10'da «LEVERAGE»)")
    if par.count('erisimEtiketi: AppLocale.t("sk.train.p08.kaldirac", value: "LEVERAGE")') != 2:
        y["T12"].append("P08'in iki kaydırıcısı VoiceOver adını «LEVERAGE» vermiyor (K19: P08 davranışı aynı kalır)")
    for parca, neden in (
        ("erisimDegeri: SKP08Sunum.kaldirac(kaldirac, dil: AppLocale.paraDili),", "YENİ POZİSYON kaydırıcısının VoiceOver değeri kaldıraç değil"),
        ("erisimDegeri: SKP08Sunum.kaldirac(kaldiracTaslak ?? g.kaldirac, dil: AppLocale.paraDili),",
         "pozisyon kaydırıcısının VoiceOver değeri gösterilen kaldıraç değil"),
    ):
        if parca not in par:
            y["T12"].append(neden)

    # D · saf çekirdek + DTO (swiftc)
    gecti, notu = probe()
    if gecti is None:
        y["D"].append(f"ÖLÇÜLEMEDİ: {notu}")
    elif not gecti:
        y["D"].append(notu)

    kirmizi = [f"   · {k} · {m}" for k, v in y.items() for m in v]
    if kirmizi:
        print("🔴 P08 POZİSYON (I-P08a)")
        print("\n".join(kirmizi))
        return 1
    print(f"✅ sk_p08_pozisyon: T1 seçenek sabitten · T2 hesap 0 · T3 gövde = Server · T4 OPEN kapısı + RED · T5 dört ara hâl · "
          f"T6 ritim (1 sn · ≤ 4/sn · erteleme) · T7 perp mark grafik · T8 sözlük {len(kullanilan)} × EN/TR · T9 rozet · T10 bağ = S-P08 · "
          f"T11 ⓘ ikinci katman (iki başlık · 0 hesap · 2 anahtar ayna kapılı) · T12 kaydırıcı yalnız yatay + VoiceOver çağırandan · D {notu} iddia")
    return 0


if __name__ == "__main__":
    sys.exit(main())

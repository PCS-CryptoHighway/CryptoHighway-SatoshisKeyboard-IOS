#!/usr/bin/env python3
"""P03 PARÇALARI NÖBETİ — iOS Brif 549 (R3 I7 · orkestra 938ef051)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 P03 sembol sekmeleri, izleme ızgarası, bekleme kartı, geri sayım çubuğu ve tur sonu üçlüsü sunucunun sayılarını
 çizer (`p03Izleme` · `cagriKarnesi`; §3.11 · KARAR 61 · KARAR 146); renk rolleri KARAR 145. Alt dize taraması anlamı
 kanıtlayamaz (534-d6 dersi): bu nöbet saf katmanı (`SKP03Sunum`, `SKP03Parcalari.swift` `P03-SAF:BAS…SON`) swiftc'de
 derler ve Server fonksiyonlarının GERÇEK çıktısıyla (fikstür tsx ile üretildi) elle yazılmış beklenen tabloyu karşılaştırır.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D1 ÇÖZME — probe derlenir, fikstür çözülür.
  D2 ÇIKTI — sekme sözü + rolü (BREAK ↑ · SCORING n/5 · OUTSIDE ↑ · ↑a ↓b; Server 542 K5 puanlanan 0 → «0/5») ·
     izleme hâl tablosu (izliyor soluk/veri · kırılım amber · puanlanıyor amber/metin + seçim · dışarıda amber/veri) ·
     uzaklık (içeride % + $, dışarıda yalnız %) · sayaç oranı (ceil(kalan) ÷ CALL_S, 0…1, eksik → nil) · bekliyor iki
     renk (karar amber · piyasa soluk) · bekleme başı/metni · grafik sembolü önceliği · seviye ayrı mı · olay işareti ·
     üçlü (sunucunun sayıları; 0/yok → «—») + roller metin/veri/zarar · kısa sembol.
  F1 FİKSTÜR — `izleme` satırlarının anahtarları Server `P03IzlemeSatiri` alanlarıyla birebir; karnelerde `kirilim` ·
     `tuttu` · `geriDondu` Server `cagriKarnesi` dönüşünde VAR; iOS modeli `SKTrainP03IzlemeSatiri` aynı alanları taşır.
  K  KAPI — (a) saf blok dışında uzaklık/aralık aritmetiği yok (`SKP03Parcalari` + `SKKalipCagri`); (b) saf blok yalnız
     Foundation; (c) P03 parçalarında ses/animasyon yok; (d) çağrı kartı `vurgu: .rdlAmber` + `SKOlcekCubugu` amber ince,
     oran `SKP03Sunum.sayacOrani` + `CALL_S`; eşik rengi metinde (`geriSayimRengi`) aynen; (e) grafik katmanları: aralık
     bandı veri .09 · sınır veri kesik · LVL amber noktalı yalnız `seviyeAyri` ile · hacim şeridi açık; grafik süren
     tura kapılı değil (`if let s = grafikSembolu`); (f) sekmeler + bekleme gövdesi bağlı, izleme `p03Izleme`den;
     (g) karne üçlüsü P03 bölümünde sunucunun `kirilim`/`tuttu`/`geriDondu`su, `.buyukDeger`, roller tablodan;
     (h) bekleyen karakter satırı `SKKarakterSatiri` ile, yalnız ACIK + cümle yokken; (i) kart rozeti iki renk
     `bekliyorRolu`ndan; (j) yeni anahtarlar EN+TR katalogda, `%@` sayısı eşit; (k) olay mumu ▲/▼ (orkestra ONAY 549):
     `isaretler` parametresi varsayılanı boş, fiyat bantların TEK `yler` çağrısında, `x(zamanSn:)` yalnız ölçülen
     işaret döngüsünde (boşken köprü çağrısı sayısı bugünküyle birebir), erken çıkış işaretleri sayar, çizim ayrı
     dosyada, ham hex yok, çağıran amber rol rengi verir; saf kural (`TRAIN-ISARET-SAF`) probe'da; (l) rol kuralı
     (orkestra izni, KARAR 145): «seçim yazıldı ama BEKLIYOR» şerit (`SKTurDurumu`) ve defterde de soluk — tek tablo
     `SKDefterSunum.durumRolu(_:secimYazili:)` (varsayılan false → öteki dersler birebir), ayrım sunucunun
     `gorunurDurum.secim`inden; probe tabloyu ve ayrıştırıcıyı sınar.
  V1 VAKUM — kaynaklar okunur, fikstür kapsamı (dört hal + K5 + offline null + üçlü boş), Server kökü çözülür; yoksa ÖLÇÜLEMEDİ (2).
Koşum: python3 tools/numbers/sk_p03_parcalari_549_guard.py · Mutasyon: `sk_p03_parcalari_549_mutasyon.py` (nöbet değildir).
"""
from __future__ import annotations

import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

BURASI = Path(__file__).resolve().parent
sys.path.insert(0, str(BURASI))
sys.path.insert(0, str(BURASI.parent / "ortak"))
import sk_defter_sunum_534_guard as d534  # noqa: E402  (Swift sözcük çözümleyicisi + kesim kümesi tek yerde)
from sunucu_kok import ortak_kok  # noqa: E402

KOK = d534.KOK
UYG = KOK / "CryptoHighway"
TRAIN = UYG / "SK" / "Train"
PARCA = TRAIN / "SKP03Parcalari.swift"
CAGRI = TRAIN / "Kalip" / "SKKalipCagri.swift"
KARNE = TRAIN / "SKKalipKarnesi.swift"
MODEL = TRAIN / "SKTrainModelleri.swift"
GRAFIK = TRAIN / "SKTrainGrafigi.swift"
ISARET = TRAIN / "SKTrainGrafigi+Isaret.swift"
PROBE = BURASI / "sk_p03_parcalari_549_probe.swift"
FIKSTUR = next(p for p in (KOK / "tools/numbers/sk_p03_parcalari_549_fikstur.json", BURASI / "sk_p03_parcalari_549_fikstur.json") if p.is_file())
STRINGS = {d: UYG / f"Localization/{d}.lproj/Localizable.strings" for d in ("en", "tr")}
SRV_CAGRI = "src/features/sk-train/kalip/cagri.ts"
YASALAR = ("D1", "D2", "F1", "K", "V1")
BAS, SON = "// P03-SAF:BAS", "// P03-SAF:SON"
YENI_ANAHTARLAR = ("sekme.kirilim", "sekme.puan", "sekme.disarida", "izle.izliyor", "izle.puanlaniyor", "izle.disarida",
                   "bekleniyor", "uste", "alta", "disaridaFark", "seviyeKisa", "uclu.kirilim", "karakter.bekliyor",
                   "hacim", "ortHacimDeger", "izle.siradaki", "karakter.sayilan")


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError:
        yasa["V1"].append(f"okunamadı: {p.name}")
        return ""


def saf_blok(t: str) -> str | None:
    i, j = t.find(BAS), t.find(SON)
    return t[i + len(BAS):j] if 0 <= i < j else None


def probe(yasa: dict[str, list[str]], saf: str) -> None:
    kesim = d534.kesim_dosyasi(yasa)
    if kesim is None:
        return
    kaynaklar = [d534.SUNUM, *d534.CEKIRDEK, PROBE]
    eksik = [str(k) for k in kaynaklar if not k.is_file()]
    if eksik:
        yasa["V1"].append(f"kaynak yok: {eksik}")
        return
    it = ISARET.read_text(encoding="utf-8") if ISARET.is_file() else ""
    i0, i1 = it.find("// TRAIN-ISARET-SAF:BAS"), it.find("// TRAIN-ISARET-SAF:SON")
    if not 0 <= i0 < i1:
        yasa["V1"].append("TRAIN-ISARET-SAF bloğu yok")
        return
    kesim += "\n" + saf + "\n" + it[i0:i1]
    ozet = hashlib.sha256(kesim.encode())
    for k in kaynaklar:
        ozet.update(k.read_bytes())
    onbellek = Path(tempfile.gettempdir()) / f"sk-p03-parcalari-549-{ozet.hexdigest()[:16]}"
    if not onbellek.is_file():
        with tempfile.TemporaryDirectory(prefix="sk-p03-549-") as d:
            kes = Path(d) / "kesim.swift"
            kes.write_text(kesim, encoding="utf-8")
            cikti = Path(d) / "probe"
            try:
                derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(kes), *map(str, kaynaklar), "-o", str(cikti)],
                                       capture_output=True, text=True, env=dict(os.environ, DEVELOPER_DIR=d534.DEVELOPER_DIR), timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşmadı: {e}")
                return
            if derle.returncode != 0:
                h = [l for l in derle.stderr.splitlines() if "error:" in l] or derle.stderr.strip().splitlines() or ["?"]
                yasa["D1"].append(f"probe derlenmedi: {h[0][-220:]}")
                return
            cikti.replace(onbellek)
    kos = subprocess.run([str(onbellek), str(FIKSTUR)], capture_output=True, text=True, timeout=120)
    for l in kos.stdout.splitlines():
        m = re.match(r"\s*(D\d) (.*)", l)
        if m and m.group(1) in yasa:
            yasa[m.group(1)].append(m.group(2))
    if kos.returncode != 0 and not (yasa["D1"] or yasa["D2"]):
        yasa["D1"].append(f"probe çöktü (çıkış {kos.returncode}): {kos.stderr.strip()[-200:]}")
    elif kos.returncode == 0 and "PROBE ✅" not in kos.stdout:
        yasa["V1"].append("probe hüküm satırı yok")


def fikstur(yasa: dict[str, list[str]], sunucu: Path) -> None:
    f = json.loads(FIKSTUR.read_text(encoding="utf-8"))
    ts = d534.yorumsuz_ts((sunucu / SRV_CAGRI).read_text(encoding="utf-8"))
    i = ts.find("export interface P03IzlemeSatiri {")
    arayuz = d534.dengeli(ts, ts.index("{", i)) if i >= 0 else ""
    alanlar = set(re.findall(r"^  (\w+):", arayuz, re.M))
    if len(alanlar) < 10:
        yasa["V1"].append(f"Server `P03IzlemeSatiri` alanları okunamadı ({sorted(alanlar)})")
        return
    for sen, rows in f["izleme"].items():
        for r in rows or []:
            if set(r) != alanlar:
                yasa["F1"].append(f"izleme/{sen}: satır anahtarları {sorted(set(r) ^ alanlar)} Server'la farklı")
    m = d534.yorumsuz(oku(MODEL, yasa))
    ios = d534.blok(m, "struct SKTrainP03IzlemeSatiri: Decodable, Equatable") or ""
    ios_alan = set(re.findall(r"^    let (\w+):", ios, re.M))
    if ios_alan != alanlar:
        yasa["F1"].append(f"iOS `SKTrainP03IzlemeSatiri` alanları Server'la farklı: {sorted(ios_alan ^ alanlar)}")
    j = ts.find("export function cagriKarnesi(")
    k = ts.find("\n  return {", j) + 1
    don = d534.dengeli(ts, ts.index("{", k)) if j >= 0 and k > j else ""
    anahtarlar = set(re.findall(r"^    (\w+)[:,]", don, re.M))
    for a in ("kirilim", "tuttu", "geriDondu"):
        if a not in anahtarlar:
            yasa["F1"].append(f"Server cagriKarnesi `{a}` vermiyor")
    for ad, kr in f["karneler"].items():
        for a in kr:
            if a not in anahtarlar:
                yasa["F1"].append(f"karne {ad}: `{a}` Server cagriKarnesi dönüşünde yok")
    # V1 kapsam
    haller = {r["hal"] for rows in f["izleme"].values() for r in rows or []}
    if haller != {"izliyor", "kirilim", "puanlaniyor", "disarida"}:
        yasa["V1"].append(f"fikstür dört hali kapsamıyor: {sorted(haller)}")
    if not any(r["hal"] == "puanlaniyor" and r["puanlanan"] == 0 for rows in f["izleme"].values() for r in rows or []):
        yasa["V1"].append("Server 542 K5 vakası (puanlanıyor, puanlanan 0) yok")
    if f["izleme"].get("offline", "yok") is not None:
        yasa["V1"].append("OFFLINE (null) senaryosu yok")
    if not (any(u.get("seferAcik") and not u.get("cumleVar") and u["beklenen"] == ["—", "—", "—"] for u in f["uclu"])
            and any(u.get("seferAcik") and u.get("cumleVar") and u["beklenen"] != ["—", "—", "—"] for u in f["uclu"])):
        yasa["V1"].append("üçlü X29 vakaları (süren sefer cümlesiz «—» · cümleli dolu) yok")
    if not any(u["beklenen"] == ["—", "—", "—"] and u["karne"] for u in f["uclu"]):
        yasa["V1"].append("üçlü boş karne vakası yok")
    if {b["dil"] for b in f["sekme"]} != {"en", "tr"}:
        yasa["V1"].append("sekme vakaları EN+TR değil")


def kapi(yasa: dict[str, list[str]], ham: str, saf: str) -> None:
    disari = d534.maske(d534.yorumsuz(ham.replace(saf, "")))
    c = d534.yorumsuz(oku(CAGRI, yasa))
    cm = d534.maske(c)
    # (a)
    for ad, metin in (("SKP03Parcalari", disari), ("SKKalipCagri", cm)):
        for desen, ne in ((r"(Yuzde|Fiyat|\.ust|\.alt|\.fiyat)\s*[-+*/]\s*[\w(]", "uzaklık/aralık aritmetiği"), (r"/\s*100\b", "yüzde bölmesi")):
            if re.search(desen, metin):
                yasa["K"].append(f"(a) {ad}: saf blok dışında {ne} (sayılar sunucunun; yalnız `SKP03Sunum` biçimler)")
    # (b)
    sm = d534.maske(saf)
    for yasak in ("SwiftUI", "Color", "View", "AppLocale"):
        if re.search(rf"\b{yasak}\b", sm):
            yasa["K"].append(f"(b) saf blokta `{yasak}` (Foundation dışı)")
    # (c)
    for yasak in ("SFXManager", "Haptic", "withAnimation", "playEnhanced"):
        if yasak in d534.maske(ham):
            yasa["K"].append(f"(c) P03 parçalarında `{yasak}` (pilotta ses yok)")
    # (d)
    body = d534.blok(c, "    private var p03Govdesi: some View") or ""  # I-P15a-0: P03 ekranı kapının arkasında (T7c)
    if not re.search(r"if let t = kararBekleyen \{\s*SKYuzeyKarti\(bilgi: [^\n]*, rozet: rozet\(t\), vurgu: \.rdlAmber\)", body):
        yasa["K"].append("(d) çağrı kartı amber kenarlı değil (`vurgu: .rdlAmber`, yalnız karar bekleyen çağrıda)")
    cs = d534.blok(c, "    private func cagriSatirlari(") or ""
    if not re.search(r"let kalan = bitis\?\.timeIntervalSince\(simdi\).*SKOlcekCubugu\(oran: SKP03Sunum\.sayacOrani\(kalanSn: kalan,\s*"
                     r"cagriSn: baglam\.ders\.sabitler\[\"CALL_S\"\]\?\.deger\.sayi\),\s*rol: \.amber, boyut: \.ince\)", cs, re.S):
        yasa["K"].append("(d) geri sayım çubuğu amber/ince değil ya da oranı `sayacOrani` + `CALL_S` değil")
    if ".foregroundStyle(SKTrainRolSunum.geriSayimRengi(kalan: kalan))" not in cs:
        yasa["K"].append("(d) geri sayım metni 535-a eşik rengini kaybetti")
    # (e)
    if not re.search(r"if let s = grafikSembolu \{\s*SKTrainGrafigi\(sembol: s, aralik: SKTrainGrafikSunum\.aralik\(baglam\.ders\.sabitler\), "
                     r"cizgiler: cizgiler\(s\),\s*bantlar: bantlar\(s\), hacim: true,", body):
        yasa["K"].append("(e) grafik `grafikSembolu`yla kurulmuyor / bant ya da hacim şeridi bağlı değil")
    bt = d534.blok(c, "    private func bantlar(") or ""
    if 'SKTrainBandi(id: "train.p03.aralik", ust: a.ust, alt: a.alt, renkHex: SKTemaHex.veri, dolguOpakligi: 0.09,' not in bt:
        yasa["K"].append("(e) aralık bandı veri .09 değil (pilot `rgba(glow,.09)`)")
    cz = d534.blok(c, "    private func cizgiler(") or ""
    if cz.count("renkHex: SKTemaHex.veri, stil: .kesik") != 2:
        yasa["K"].append("(e) aralık sınırları veri kesik değil (KARAR 145)")
    if not re.search(r"SKP03Sunum\.seviyeAyri\(seviye, ust: a\?\.ust, alt: a\?\.alt\) \{\s*c\.append\(SKFiyatCizgisi\(id: \"train\.seviye\", "
                     r"fiyat: seviye, renkHex: SKTemaHex\.amber, stil: \.noktali,", cz):
        yasa["K"].append("(e) kırılan seviye amber noktalı «LVL» değil ya da `seviyeAyri`ya kapılı değil")
    # (f)
    if "SKP03SembolSekmeleri(satirlar: satirlar, turlar: izlemeTurlari, gosterilen: grafikSembolu)" not in body:
        yasa["K"].append("(f) sembol sekmeleri bağlı değil")
    if "SKP03BeklemeGovdesi(satirlar: izlemeSatirlari, turlar: izlemeTurlari, gosterilen: grafikSembolu," not in body:
        yasa["K"].append("(f) bekleme gövdesi bağlı değil")
    iz = d534.blok(c, "    private var izlemeSatirlari: [SKP03Sunum.Satir]?") or ""
    if "baglam.sefer.p03Izleme?.map(SKP03Sunum.satir)" not in iz:
        yasa["K"].append("(f) izleme satırları sunucunun `p03Izleme`sinden değil")
    # (g)
    k = d534.yorumsuz(oku(KARNE, yasa))
    p3 = d534.blok(k, "private struct SKP03Karnesi: View") or ""
    if not re.search(r'SKP03Uclusu\(uclu: SKP03Sunum\.uclu\(kirilim: k\.n\("kirilim"\), tuttu: k\.n\("tuttu"\), geriDondu: k\.n\("geriDondu"\),\s*'
                     r'seferAcik: seferAcik, cumleVar: !\(k\["cumle"\]\?\.dizi\.isEmpty \?\? true\), dil: KB\.dil\)\)', p3):
        yasa["K"].append("(g) P03 karnesinde tur sonu üçlüsü sunucunun `kirilim`/`tuttu`/`geriDondu`sundan, seferin açıklığından ve cümleden değil (X29)")
    if 'case "P03": SKP03Karnesi(k: karne, seferAcik: seferAcik)' not in k:
        yasa["K"].append("(g) SKKalipKarnesi P03'e sefer açıklığını geçirmiyor (X29: tur bitene dek kare 5 «—»)")
    uc = d534.blok(ham, "struct SKP03Uclusu: View") or ""
    # #451: üçlü ortak `SKBuyukUclu` (değer orada `.buyukDeger`; x443 R8).
    if "SKBuyukUclu(kolonlar:" not in uc or "let r = SKP03Sunum.ucluRolleri" not in uc:
        yasa["K"].append("(g) üçlü `.buyukDeger` değil ya da roller tablodan değil")
    # (h)
    bk = d534.blok(c, "    private var bekleyenKarakter: some View") or ""
    if not re.search(r'if baglam\.sefer\.durum == \.acik, cumle\.isEmpty \{.*?SKKarakterSatiri\(metin: AppLocale\.t\("sk\.train\.p03\.karakter\.bekliyor"', bk, re.S):
        yasa["K"].append("(h) bekleyen `.karakter` satırı `SKKarakterSatiri` ile, ACIK + cümle yokken değil")
    if "bekleyenKarakter" not in body:
        yasa["K"].append("(h) bekleyen karakter satırı gövdeye bağlı değil")
    # (i)
    rz = d534.blok(c, "    private func rozet(") or ""
    if rz.count("SKP03Sunum.bekliyorRolu(kararBekliyor: false)") != 1 or "SKP03Sunum.bekliyorRolu(kararBekliyor: karar)" not in rz \
            or "let karar = SKP03Sunum.kararBekliyorMu(bekliyor: true, secim: gorunur(t).secim)" not in rz or "nokta: karar)" not in rz:
        yasa["K"].append("(i) kart rozeti iki rengi `bekliyorRolu`ndan almıyor (KARAR 145)")
    bg = d534.blok(ham, "struct SKP03BeklemeGovdesi: View") or ""
    if "SKP03Sunum.bekliyorRolu(kararBekliyor: false)" not in bg:
        yasa["K"].append("(i) bekleme süresi rozeti soluk değil (piyasa bekleniyor)")
    # (j)
    kat = {}
    for d, p in STRINGS.items():
        t = oku(p, yasa)
        kat[d] = dict(re.findall(r'^"(sk\.train\.p03\.[\w.]+)" = "((?:[^"\\]|\\.)*)";', t, re.M))
    for a in YENI_ANAHTARLAR:
        tam = "sk.train.p03." + a
        en, tr = kat["en"].get(tam), kat["tr"].get(tam)
        if en is None or tr is None:
            yasa["K"].append(f"(j) `{tam}` EN/TR katalogda yok")
        elif en.count("%@") != tr.count("%@"):
            yasa["K"].append(f"(j) `{tam}` %@ sayısı EN {en.count('%@')} ≠ TR {tr.count('%@')}")
    if 'SKP03Sunum.secimSozu(secim) ?? "—"' not in (d534.blok(ham, "struct SKP03IzlemeIzgarasi: View") or ""):
        yasa["K"].append("(j) puanlanan satırda seçim alanı boşken pilot `chL(null)` «—» yok")
    for a in YENI_ANAHTARLAR:
        if f'"sk.train.p03.{a}"' not in ham + c + k:
            yasa["K"].append(f"(j) `sk.train.p03.{a}` katalogda var ama çağıran yok")


def isaret_kapisi(yasa: dict[str, list[str]]) -> None:
    g = d534.yorumsuz(oku(GRAFIK, yasa))
    it = d534.yorumsuz(oku(ISARET, yasa))
    c = d534.yorumsuz(oku(CAGRI, yasa))
    # d5 (canlı 22:47): sekme geçişinde eski sembolün mumları yeni sembole yazılmaz.
    if "private var gorunenMumlar: [Candle] { SKTrainSembolGecisi.mumlar(mumlar, yukluAnahtar: yukluAnahtar, anahtar: anahtar) }" not in g \
            or "TradingChart(candles: gorunenMumlar," not in g or "mumVar: !gorunenMumlar.isEmpty" not in g:
        yasa["K"].append("(k) grafik eski sembolün mumlarını yeni sembole veriyor (sekme geçişi: `gorunenMumlar` kapısı yok)")
    if "    var isaretler: [SKTrainIsareti] = []" not in g:
        yasa["K"].append("(k) `isaretler` parametresi yok ya da varsayılanı boş değil (P02/P04/P05 değişir)")
    ol = d534.blok(g, "    @MainActor private func bantlariOlc() async") or ""
    if ol.count("aktifCevirici.yler(") != 1 or "+ olculen.map(\\.1)" not in ol:
        yasa["K"].append("(k) işaret fiyatı bantların tek `yler` çağrısında değil (yeni köprü)")
    # d4: 2 nokta/işaret + 2 bant başlangıcı (yalnız `sonMumSayisi` verilen bantta; P04 nil → çağrı yok).
    # I-P09a (O6): ya da `baslangicSn` (sunucunun bar zamanı) verilen bantta — ikisi de yoksa `m` nil, çağrı yok.
    if ol.count("aktifCevirici.x(zamanSn:") != 4 or not ("b.sonMumSayisi.flatMap { SKTrainIsaretSunum.baslangicMumlari(son: $0" in ol
                                                          and "let m = b.baslangicSn.flatMap { SKTrainIsaretSunum.barMumlari(" in ol
                                                          and "guard let m, let onceki = m.onceki," in ol) or "let kacin = olculen.isEmpty ? [] : cizgiler.map(\\.fiyat)" not in ol or not re.search(r"for \(i, o\) in olculen\.enumerated\(\) \{\s*guard let y = [^\n]*aktifCevirici\.x\(zamanSn: o\.0\.zamanSn\)", ol):
        yasa["K"].append("(k) `x(zamanSn:)` yalnız ölçülen işaret döngüsünde değil (boşken köprü çağrısı sayısı değişir)")
    if "guard !bantlar.isEmpty || !noktalar.isEmpty || !isaretler.isEmpty else {" not in ol:
        yasa["K"].append("(k) erken çıkış işaretleri saymıyor")
    if "SKTrainIsaretKatmani(isaretler: isaretler, konumlar: isaretKonumlari, alan: alan, cizgiYleri: cizgiYleri)" not in g or "Text(verbatim: s.yukari ?" in g:
        yasa["K"].append("(k) işaret çizimi ayrı dosyada (`SKTrainIsaretKatmani`) değil")
    if re.search(r"renkHex|Color\(hex", it):
        yasa["K"].append("(k) işaret dosyasında ham hex (rol rengi olmalı)")
    if 'renk: .rdlAmber)]' not in (d534.blok(c, "    private func isaretler(") or "") or "isaretler: isaretler(s))" not in c:
        yasa["K"].append("(k) çağıran işareti amber rol rengiyle ve grafiğin sembolüyle vermiyor")


def k9_kapisi(yasa: dict[str, list[str]]) -> None:
    """Denetim K9 (pilot kare 2 birebir): ROUND satırı · fiyat üçlüsü + hacim satırı · bant son N+1 mum · iki satırlı karakter."""
    c = d534.yorumsuz(oku(CAGRI, yasa))
    p = d534.yorumsuz(oku(PARCA, yasa))
    body = d534.blok(c, "    private var p03Govdesi: some View") or ""  # I-P15a-0: P03 ekranı kapının arkasında (T7c)
    if not re.search(r"SKP03SembolSekmeleri\([^\n]*\n\s*SKP03FiyatUclusu\(satir: satirlar\.first \{ \$0\.sembol == grafikSembolu \}\)", body):
        yasa["K"].append("(K9 b) fiyat üçlüsü sekmelerin altında, grafiğin üstünde değil")
    if "SKP03HacimSatiri(sembol: s, ortHacim: turu(s)?.karar[\"ortHacim\"]?.sayi, mumSayisi: aralikMumu)" not in body:
        yasa["K"].append("(K9 b) VOLUME/AVG satırı grafiğin altında değil")
    if "sonMumSayisi: aralikMumu.map { $0 + 1 })" not in (d534.blok(c, "    private func bantlar(") or ""):
        yasa["K"].append("(K9 c) aralık dolgusu son N+1 mumla sınırlı değil")
    bk = d534.blok(c, "    private var bekleyenKarakter: some View") or ""
    if 'ikinci: AppLocale.t("sk.train.p03.karakter.sayilan"' not in bk:
        yasa["K"].append("(K9 d) karakter ikinci soluk satırı yok")
    k = d534.yorumsuz(oku(UYG / "SK/Bilesen/SKKarakterSatiri.swift", yasa))
    if "    var ikinci: String? = nil" not in k or "Text(verbatim: ikinci).foregroundStyle(Color.rdlSoluk)" not in k:
        yasa["K"].append("(K9 d) `SKKarakterSatiri.ikinci` varsayılanı nil değil ya da soluk değil")
    if "SKP03Sunum.siradaki(sayilan: sayilan, tur: turBoyu, dil: dil)" not in (d534.blok(p, "struct SKP03IzlemeIzgarasi: View") or ""):
        yasa["K"].append("(K9 a) ızgarada ROUND · next break satırı yok")


def rol_kapisi(yasa: dict[str, list[str]]) -> None:
    s = d534.yorumsuz(oku(TRAIN / "SKDefterSunum.swift", yasa))
    d = d534.yorumsuz(oku(TRAIN / "SKDefter.swift", yasa))
    t = d534.yorumsuz(oku(TRAIN / "SKTurDurumu.swift", yasa))
    if "static func durumRolu(_ d: SKTrainTurDurumu, secimYazili: Bool = false) -> SKDefterRol {" not in s \
            or "case .bekliyor: return secimYazili ? .soluk : .amber" not in s:
        yasa["K"].append("(l) tek rol tablosu seçimi yazılmış BEKLIYOR'u soluk yapmıyor / varsayılan false değil")
    if "durumRolu(g.durum, secimYazili: g.secimYazili)" not in s or "    var secimYazili: Bool = false" not in s:
        yasa["K"].append("(l) defter başlık rozeti seçim bilgisini tabloya vermiyor")
    if "secimYazili: SKDefterSunum.secimYazili(tur.gorunurDurum)," not in d:
        yasa["K"].append("(l) defter girdisi sunucunun `gorunurDurum.secim`ini okumuyor")
    if "tur.map { SKDefterSunum.durumRolu($0.durum, secimYazili: SKDefterSunum.secimYazili($0.gorunurDurum)).renk }" not in t:
        yasa["K"].append("(l) oynatıcı tur şeridi seçimi yazılmış BEKLIYOR'u tablodan boyamıyor")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    try:
        sunucu = ortak_kok("ev")
        (sunucu / SRV_CAGRI).read_text(encoding="utf-8")
    except (OSError, SystemExit) as e:
        print(f"🔴 ÖLÇÜLEMEDİ: Server kökü/dosyası okunamadı: {e}")
        return 2
    ham = oku(PARCA, yasa)
    saf = saf_blok(ham) if ham else None
    if not saf:
        print("🔴 ÖLÇÜLEMEDİ: SKP03Parcalari.swift / P03-SAF bloğu yok")
        return 2
    fikstur(yasa, sunucu)
    kapi(yasa, ham, saf)
    isaret_kapisi(yasa)
    rol_kapisi(yasa)
    k9_kapisi(yasa)
    probe(yasa, saf)
    kirmizi = sum(len(v) for v in yasa.values())
    if kirmizi:
        print(f"🔴 sk_p03_parcalari_549: {kirmizi} bulgu")
        for y in YASALAR:
            for b in yasa[y]:
                print(f"  {y} {b}")
        return 1
    f = json.loads(FIKSTUR.read_text(encoding="utf-8"))
    print(f"✅ sk_p03_parcalari_549: {len(YASALAR)} yasa yeşil · {sum(len(r or []) for r in f['izleme'].values())} Server izleme satırı · "
          f"{len(f['karneler'])} karne · {len(f['sekme'])} sekme · {len(f['izlemeBeklenen'])} izleme vakası EN+TR (Server {sunucu.name})")
    return 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""sk_p16_itki_guard — I-P16a (P16-PLAN §3 · kabul I-P16a) P16 «Impulse: four paths» nöbet + çağrı ekranı.

Kaynak kodda «doğru görünen» satır davranışı kanıtlamaz (534-d6 dersi): bu nöbet saf katmanı (`SKP16Sunum`,
`SKP16Parcalari.swift` `P16-SAF:BAS…SON`) swiftc'de derleyip Server'ın Zod şemasıyla doğrulanmış (I-P16a-1
`sk_p16_sozlesme_zod.ts`) `p16Izleme` · `gorunurDurum` · `sonuc` yanıtlarıyla (fikstür `sk_p16_t9_fikstur.json`) sınar.

Yasalar:
  D1 · probe derlenir ve fikstür çözülür.
  D2 · davranış: biçim (kat · gövde · ok) EN+TR · kip önceliği (okuma düştü › çağrı › izleme null › ısınma › bekleme) ·
       sekme sözü (çağrı ↑ · kayıt n/12 · mum n/12 M'de kıstırılır · ölçü · yok) ve rolü · bu mum ✓ (≥ RANGE_K ·
       > VOL_K kesin · ≥ BODY_MIN; sabitsiz ✓ yok) · son itkiler (üç sembol, en yeni üstte, ≤ 3) · sayaç oranı (ceil,
       0…1) · alt satır (talimat · seçimsiz · kayıt · puan · İSABET/ISKA · KARARSIZ · VOID sebebe göre) · tuş rolü.
  K  · kablo: kalıp iskelet değil; kip/sekme/üçlü/bu mum/çağrı saf katmandan; dört yol tuşu literal anahtarla, alt alta,
       bileşen haptiği kapalı (4); karar gövdesi `SKTrainItkiIstek.karar`; 409 `WINDOW_CLOSED` tuşların yerinde;
       geri sayım `sonKararMs`ten; ekranda itki/yol hesabı yok (T1: eşik sabiti yalnız saf katmanda, HESAP İSTİSNASI
       başlıkta yazılı); oynatıcı `kararVer` P16 tahmin kilidi (`bolgeKilidi: ders?.kart.kalip == .itki`, §4 S8).
  S  · sözlük: ekranın çağırdığı her anahtar EN + TR `Localizable.strings`te.
  R  · Server: `ITKI_YOLLARI` sırası = `SKP16Sunum.yollar`; `ItkiGorunurDurumSemasi` alanları ekranın okuduğu alanları
       taşır; VOID sebepleri (`nodata` kalıpta, `offline` motor kopuşu) Server'da.
  V1 · vakum: dosya/blok/kaynak yoksa ölçülemedi.

Koşum: python3 tools/numbers/sk_p16_itki_guard.py · Mutasyon: `sk_p16_itki_mutasyon.py` (nöbet değildir).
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
PARCA = TRAIN / "SKP16Parcalari.swift"
EKRAN = TRAIN / "Kalip" / "SKKalipItki.swift"
KARNE = TRAIN / "SKP16Karnesi.swift"
KALIP_KARNE = TRAIN / "SKKalipKarnesi.swift"
SKKARNE = TRAIN / "SKKarne.swift"
SERVIS = TRAIN / "SKTrainServisi.swift"
OYN = TRAIN / "SKDersOynatici.swift"
PROBE = BURASI / "sk_p16_itki_probe.swift"
FIKSTUR = BURASI / "sk_p16_t9_fikstur.json"
STRINGS = {d: UYG / f"Localization/{d}.lproj/Localizable.strings" for d in ("en", "tr")}
SRV_SEMA = "src/features/sk-train/train.schema.ts"
SRV_ITKI = "src/features/sk-train/kalip/itki.ts"
SRV_MOTOR = "src/features/sk-train/tur.service.ts"
YASALAR = ("D1", "D2", "K", "S", "R", "V1")
BAS, SON = "// P16-SAF:BAS", "// P16-SAF:SON"
KBAS, KSON = "// P16K-SAF:BAS", "// P16K-SAF:SON"
YOLLAR = ("DOGRUDAN", "GERI_TEST", "DINLENME", "BASARISIZ")
ASGARI_IDDIA = 120


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError:
        yasa["V1"].append(f"okunamadı: {p.name}")
        return ""


def saf_blok(t: str, bas: str = BAS, son: str = SON) -> str | None:
    i, j = t.find(bas), t.find(son)
    return t[i + len(bas):j] if 0 <= i < j else None


def islev(t: str, imza: str) -> str:
    """`imza` ile başlayan işlevin gövdesi (ilk `\n    }\n`e kadar); yoksa boş."""
    i = t.find(imza)
    if i < 0:
        return ""
    j = t.find("\n    }\n", i)
    return t[i:j] if j > 0 else t[i:]


def kablo_karne(yasa: dict[str, list[str]], karne: str) -> None:
    """I-P16b: karne + defter kabloları, parasız bayrak, iki gerekçeli hesap istisnası, önizlemenin açık sefer kapısı."""
    kk = d534.yorumsuz(oku(KALIP_KARNE, yasa))
    ka = d534.yorumsuz(oku(SKKARNE, yasa))
    sv = d534.yorumsuz(oku(SERVIS, yasa))
    df = d534.yorumsuz(oku(d534.SUNUM, yasa))
    k = d534.yorumsuz(karne)
    ksaf = saf_blok(karne, KBAS, KSON) or ""
    if not re.search(r'case "P16":\s*SKP16Karnesi\(karne: karne, seferId: seferId, seferAcik: seferAcik, gold: odulGold, '
                     r'turYeri: p16TurYeri,\s*turBoyu: p16TurBoyu, voidSebepleri: p16VoidSebepleri\)', kk):
        yasa["K"].append("SKKalipKarnesi `case \"P16\"` SKP16Karnesi'ni bağlamıyla çizmiyor")
    if not re.search(r'static func varMi\(_ dersId: String\) -> Bool \{ \[[^\]]*"P16"[^\]]*\]\.contains\(dersId\) \}', kk):
        yasa["K"].append("SKKalipKarnesi.varMi P16 taşımıyor (karne bölümü çizilmez)")
    # I-P18b: P18 `akis` bayrağa itki'den sonra eklendi — itki tek satırda kalır, sonda olması gerekmez.
    if not __import__("re").search(r"ders\?\.kart\.kalip == \.itki( \}| \|\|)", ka.split("private var rejim: Bool", 1)[-1].split("\n", 1)[0]):
        yasa["K"].append("SKKarne parasız bayrağı `itki`yi taşımıyor (VIRTUAL $ · brüt/ücret/net P16'da çizilir)")
    if 'sefer.turlar.compactMap { $0.kalip == .itki && $0.durum == .void ? $0.sonuc?["void"]?.metinDegeri : nil }' not in ka:
        yasa["K"].append("SKKarne P16 VOID sebeplerini turların `sonuc.void`undan okumuyor")
    if not re.search(r"seferId: sefer\.id, p16TurYeri: p16TurYeri,\s*p16TurBoyu: p16TurBoyu, p16VoidSebepleri: p16VoidSebepleri\)", ka):
        yasa["K"].append("SKKarne P16 bağlamını (sefer · tur yeri · ROUND · VOID sebepleri) kalıp karnesine geçirmiyor")
    if 'SKTrainTurYeri($0.gorunurDurum?["turYeri"])' not in ka or 'ders?.sabitler["ROUND"]' not in ka:
        yasa["K"].append("«Your calls» rozeti sunucunun tur yeri + ROUND sabitinden değil")
    if "func itkiOnizleme(seferId: String) async throws -> SKTrainItkiOnizlemeDTO" not in sv:
        yasa["K"].append("SKTrainServisi itki önizlemesini okumuyor (piyasa yolları)")
    if "piyasa: seferAcik ? piyasa : nil" not in k or "guard seferAcik, let id = seferId" not in k:
        yasa["K"].append("piyasa tablosu açık sefer kapısından geçmiyor (biten seferde eski sayı görünür)")
    oy = d534.yorumsuz(oku(OYN, yasa))
    if not re.search(r"if ders\.kart\.kalip\.paraliMi \|\| ders\.kart\.kalip == \.itki(?: \|\| ders\.kart\.kalip == \.kabulRet)? \{\s*SKDefter\(turlar: sefer\.turlar,", oy):
        yasa["K"].append("oynatıcı P16 defter kartını çizmiyor (olay listesi defterin kendisi, plan §3)")
    if "if g.kalip == .itki {\n            satirlar += p16Satirlari(g.sonuc, sozluk: soz)" not in df:
        yasa["K"].append("defter `tur()` itki turunda `p16Satirlari` çağırmıyor")
    # Orkestra 11-07: HESAP İSTİSNASI yok — PAY (`piyasaPayi` 0–1) ve rozet toplamı (`piyasaToplam`) Server alanı (S-P16-3).
    # Karne saf bloğunda aritmetik yok; tek birim çevirisi oran → % yalnız `payMetni`de (P10 `isabetOrani` emsali).
    kod = d534.yorumsuz(ksaf)
    pm = islev(kod, "static func payMetni(")
    if re.search(r"reduce\(|/\s*Double\(", kod) or kod.count("* 100") != 1 or pm.count("o * 100") != 1:
        yasa["K"].append("karne saf bloğunda aritmetik (PAY/toplam Server alanıdır, S-P16-3 — KARAR 61; % yalnız `payMetni`)")
    if 'payMetni(nesne(p["piyasaPayi"])[y], dil: dil)' not in ksaf or 'tamsayi($0["piyasaToplam"])' not in ksaf:
        yasa["K"].append("PAY / rozet toplamı sunucunun `piyasaPayi` / `piyasaToplam`ından değil")
    if "cagri: s.cagri, j: s.j)" not in d534.yorumsuz(oku(PARCA, yasa)):
        yasa["K"].append("SON İTKİLER satırı sunucunun `j`'sini taşımıyor (S-P16-3)")
    if 'tamsayi(k["sayilan"])' not in islev(ksaf, "static func bekleme(") or "SKP16KarneSunum.bekleme(seferAcik: seferAcik" not in karne:
        yasa["K"].append("bekleme satırı karnenin `sayilan`ından değil ya da çizilmiyor")
    if re.search(r"[^\w](isabet|puanlanan|n)\s*[-+/]\s*\w", islev(ksaf, "static func kare5(") + islev(ksaf, "static func kare4(")):
        yasa["K"].append("kare 4/5 sayı türetiyor (sunucunun değeri değil)")
    if "kazandi != nil" not in islev(ksaf, "static func kare5("):
        yasa["K"].append("kare 5 «bitti» sunucunun `kazandi`ından değil")


def probe(yasa: dict[str, list[str]], saf: str) -> int:
    kesim = d534.kesim_dosyasi(yasa)
    if kesim is None:
        return 0
    kaynaklar = [d534.SUNUM, *d534.CEKIRDEK, PROBE]
    eksik = [str(k) for k in kaynaklar if not k.is_file()]
    if eksik:
        yasa["V1"].append(f"kaynak yok: {eksik}")
        return 0
    kesim += "\n" + saf + "\n"
    ozet = hashlib.sha256(kesim.encode())
    for k in kaynaklar:
        ozet.update(k.read_bytes())
    onbellek = Path(tempfile.gettempdir()) / f"sk-p16-itki-{ozet.hexdigest()[:16]}"
    if not onbellek.is_file():
        with tempfile.TemporaryDirectory(prefix="sk-p16-itki-") as d:
            kes = Path(d) / "kesim.swift"
            kes.write_text(kesim, encoding="utf-8")
            cikti = Path(d) / "probe"
            try:
                derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(kes), *map(str, kaynaklar), "-o", str(cikti)],
                                       capture_output=True, text=True, env=dict(os.environ, DEVELOPER_DIR=d534.DEVELOPER_DIR), timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşmadı: {e}")
                return 0
            if derle.returncode != 0:
                h = [l for l in derle.stderr.splitlines() if "error:" in l] or derle.stderr.strip().splitlines() or ["?"]
                yasa["D1"].append(f"probe derlenmedi: {h[0][-220:]}")
                return 0
            cikti.replace(onbellek)
    kos = subprocess.run([str(onbellek), str(FIKSTUR)], capture_output=True, text=True, timeout=120)
    for l in kos.stdout.splitlines():
        m = re.match(r"\s*(D\d) (.*)", l)
        if m and m.group(1) in yasa:
            yasa[m.group(1)].append(m.group(2))
    m = re.search(r"PROBE ✅ (\d+) iddia", kos.stdout)
    if kos.returncode != 0 and not (yasa["D1"] or yasa["D2"]):
        yasa["D1"].append(f"probe çöktü (çıkış {kos.returncode}): {kos.stderr.strip()[-200:]}")
    elif kos.returncode == 0 and not m:
        yasa["V1"].append("probe hüküm satırı yok")
    n = int(m.group(1)) if m else 0
    if m and n < ASGARI_IDDIA:
        yasa["V1"].append(f"probe {n} iddia < {ASGARI_IDDIA} (vakum)")
    return n


def kablo(yasa: dict[str, list[str]], ekran: str, parca: str, oyn: str) -> None:
    e = d534.yorumsuz(ekran)
    p = d534.yorumsuz(parca)
    o = d534.yorumsuz(oyn)
    if "SKKalipIskeleti()" in e:
        yasa["K"].append("SKKalipItki iskelet çiziyor")
    for imza in ("SKP16Sunum.kip(", "SKP16SembolSekmeleri(", "SKP16Uclusu(", "SKP16BuMumGovdesi(", "SKP16Sunum.altSozu(",
                 "SKP16Sunum.tusRolu(", "SKP16Sunum.sayacOrani(", "SKP16Sunum.cagriOlculeri(", "SKP16Sunum.cagriSatiri(",
                 "SKP16Sunum.kapSozu(kapDurum(t), m: m)", "SKP16Sunum.kap("):
        if imza not in e:
            yasa["K"].append(f"ekran `{imza}` çağırmıyor (saf katman atlandı)")
    for imza in ("SKP16Sunum.sekme(", "SKP16Sunum.olcuSatirlari(", "SKP16Sunum.sonItkiler(", "SKP16Sunum.sekmeRolu("):
        if imza not in p + e:
            yasa["K"].append(f"`{imza}` çağrısı yok")
    tuslar = [m for m in re.finditer(r"SKAksiyonTusu\(", e)]
    yol_tusu = 0
    for m in tuslar:
        c = d534.dengeli(e, m.end() - 1, "(", ")")
        for y in YOLLAR:
            if f'AppLocale.t("sk.train.p16.yol.{y}"' in c:
                yol_tusu += 1
                if "basisHaptigi: false" not in c:
                    yasa["K"].append(f"{y} tuşu bileşen haptiği açık")
                if "acik: acik" not in c:
                    yasa["K"].append(f"{y} tuşu kilit kapısından geçmiyor (`acik: acik`)")
    if yol_tusu != 4:
        yasa["K"].append(f"dört yol tuşu {yol_tusu} (4 olmalı)")
    for y in YOLLAR:
        if f"await karar(t, .{y})" not in e:
            yasa["K"].append(f"{y} tuşu kendi yolunu yollamıyor")
    if "let acik = canli && !mesgul && secim == nil" not in e:
        yasa["K"].append("tuş kilidi: canlı + meşgul değil + seçimsiz değil")
    if "SKTrainItkiIstek.karar(yol)" not in e or "baglam.kararVer(t.id, govde)" not in e:
        yasa["K"].append("karar gövdesi SKTrainItkiIstek.karar değil")
    if "if kararHatasi == .pencereKapali { kapananTur = t.id }" not in e or "SKTrainHatasi.pencereKapali.metin" not in e:
        yasa["K"].append("409 WINDOW_CLOSED tuşların yerinde söylenmiyor")
    if "Double($0.sonKararMs) / 1000" not in e or "SKSayacTakvimi(CountdownSchedule(deadline: bitis)) { an in" not in e:
        yasa["K"].append("geri sayım sunucunun sonKararMs'inden değil")
    # #452 (M33) · #434/#500 (#436 yol 1): geri sayımın İKİ ucu da Train duvar saatinde — bitiş sunucunun `sonKararMs`i
    # (çağrı kartının kendi `bitis`i), «şimdi» `SKTrainZaman.simdi(…)`. Çıplak `Date()` / `an.date` = cihaz saati (kırmızı).
    cg = islev(e, "private func cagriGovdesi")
    if "let bitis = g.map { Date(timeIntervalSince1970: Double($0.sonKararMs) / 1000) }" not in cg \
            or "timeIntervalSince1970 +" in e:
        yasa["K"].append("çağrı kartının geri sayım bitişi sunucunun sonKararMs'inden değil (cihaz saatinden)")
    if (e.count("Date()") != e.count("SKTrainZaman.simdi(Date())") or cg.count("an.date") < 2
            or cg.count("an.date") != cg.count("SKTrainZaman.simdi(an.date)")):
        yasa["K"].append("P16 geri sayımı ortak Train saatinden (SKTrainZaman.simdi) değil — cihaz Date()'i")
    if "SKTrainRolSunum.geriSayimRengi(kalan: kalan)" not in e:
        yasa["K"].append("geri sayım 535-a rengi değil")
    for yasak in ("RANGE_K", "VOL_K", "BODY_MIN", "wilder", "Atr(", "atr("):
        if yasak in e:
            yasa["K"].append(f"T1: ekranda itki hesabı izi `{yasak}` (eşik yalnız saf katmanda)")
    if "**HESAP İSTİSNASI (pilot :713-715 «✓»):**" not in parca[:parca.find(BAS)]:
        yasa["K"].append("SKP16Parcalari başlığında ✓ HESAP İSTİSNASI gerekçesi yok")
    kv = o[o.find("func kararVer("):]
    kv = kv[:kv.find("\n    }\n")]
    if "kabulSesi(oncekiDolum: once, tur, bolgeKilidi: ders?.kart.kalip == .itki)" not in kv:
        yasa["K"].append("oynatıcı kararVer P16 tahmin kilidi sesine bağlı değil (§4 S8)")
    # S-P16-1n: çağrı satırı aralığı yönle sıralar (pilot :668-669), fiyatlar sunucunun `tur.karar`ı; kapanış satırı ölçü bloğunda.
    cs = p[p.find("static func cagriSatiri("):]
    cs = cs[:cs.find("\n    }\n")]
    if "aralikSirasi(yon: yon, alt: alt, ust: ust)" not in cs or 'AppLocale.t("sk.train.p16.cagri.satir"' not in cs:
        yasa["K"].append("çağrı satırı aralığı yönle sıralamıyor ya da `p16.cagri.satir` değil")
    if 't.karar[alan]?.sayi' not in e:
        yasa["K"].append("çağrı satırı fiyatı sunucunun `tur.karar`ından değil")
    ob = e[e.find("private func olcuBlogu("):]
    ob = ob[:ob.find("\n    }\n")]
    if "Text(verbatim: kap)" not in ob:
        yasa["K"].append("kapanış satırı (`c-kap`) ölçü bloğunda değil")
    ks = p[p.find("static func kapSozu("):]
    ks = ks[:ks.find("\n    }\n")]
    for k in ("kapanisNotu", "okunuyor", "kararYok", "kararMumu", "kayitBorsa"):
        if f'"sk.train.p16.{k}"' not in ks:
            yasa["K"].append(f"kapanış satırı `p16.{k}` çizmiyor")
    dk = d534.yorumsuz((TRAIN / "SKDersKarti.swift").read_text(encoding="utf-8"))
    if 'AppLocale.plural("sk.train.kart.itki"' not in dk or "mumEtiketi(i.aralik), i.sayi)" not in dk:
        yasa["K"].append("ders kartı süre satırı `kart.itki` çoğulundan değil (p3 = `p11.mum.<aralik>`, çoğul `sayi`da)")
    if 'Image(systemName: "checkmark")' not in p:
        yasa["K"].append("✓ SF Symbol değil")


def sozluk(yasa: dict[str, list[str]], ekran: str, parca: str) -> int:
    anahtarlar = set(re.findall(r'"(sk\.[A-Za-z0-9_.]+)"', d534.yorumsuz(ekran) + d534.yorumsuz(parca)))
    if len(anahtarlar) < 30:
        yasa["V1"].append(f"yalnız {len(anahtarlar)} anahtar (vakum)")
    for d, yol in STRINGS.items():
        t = oku(yol, yasa)
        var = set(re.findall(r'^"([^"]+)"\s*=', t, re.M))
        for a in sorted(anahtarlar - var):
            yasa["S"].append(f"{d}: `{a}` yok")
    return len(anahtarlar)


def varsayilan(yasa: dict[str, list[str]], kod: str) -> None:
    """Probe EN varsayılanla koşar → her `t("sk.…", "varsayılan")` varsayılanı EN kataloğun baytı olmalı (A4)."""
    en = {m.group(1): m.group(2).replace('\\"', '"') for m in re.finditer(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', oku(STRINGS["en"], yasa), re.M)}
    for m in re.finditer(r'\bt\("(sk\.[A-Za-z0-9_.]+)",\s*"((?:[^"\\]|\\.)*)"\)', kod):
        a, v = m.group(1), m.group(2).replace('\\"', '"')
        if a in en and en[a] != v:
            yasa["S"].append(f"`{a}` varsayılanı EN baytı değil: «{v}» ≠ «{en[a]}»")


def sunucu(yasa: dict[str, list[str]], kok: Path, parca: str) -> None:
    sema = d534.yorumsuz_ts((kok / SRV_SEMA).read_text(encoding="utf-8"))
    m = re.search(r"export const ITKI_YOLLARI = \[([^\]]*)\]", sema)
    srv = re.findall(r"'([A-Z_]+)'", m.group(1)) if m else []
    m2 = re.search(r'static let yollar = \[([^\]]*)\]', parca)
    ios = re.findall(r'"([A-Z_]+)"', m2.group(1)) if m2 else []
    if not srv or srv != ios:
        yasa["R"].append(f"ITKI_YOLLARI {srv} ≠ SKP16Sunum.yollar {ios}")
    g = sema[sema.find("ItkiGorunurDurumSemasi"):]
    g = g[:g.find(".strict()")]
    for alan in ("sym", "yon", "itkiMumMs", "ol", "sonKararMs", "yol", "mumSayisi", "kayitBekleniyor"):
        if not re.search(rf"\b{alan}\s*:", g):
            yasa["R"].append(f"ItkiGorunurDurumSemasi `{alan}` alanı yok")
    itki = (kok / SRV_ITKI).read_text(encoding="utf-8")
    if "void: 'nodata'" not in itki:
        yasa["R"].append("itki.ts VOID `nodata` yok")
    # Vitrin (YALNIZ DEBUG): Swift gömüsü JSON fikstürüyle bayt bayt (fikstür Server şemalarıyla `sk_p16_vitrin_zod.ts`).
    vj = BURASI / "sk_p16_vitrin_fikstur.json"
    vs = TRAIN / "SKP16VitrinFiksturu.swift"
    if not vj.is_file() or not vs.is_file() or ('#"""\n' + vj.read_text(encoding="utf-8") + '\n"""#') not in vs.read_text(encoding="utf-8"):
        yasa["R"].append("vitrin gömüsü sk_p16_vitrin_fikstur.json ile bayt bayt değil")
    motor = (kok / SRV_MOTOR).read_text(encoding="utf-8")
    if "'offline'" not in motor:
        yasa["R"].append("tur.service.ts kopuş VOID `offline` yok")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    try:
        kok = ortak_kok("ev")
        (kok / SRV_SEMA).read_text(encoding="utf-8")
    except (OSError, SystemExit) as e:
        print(f"🔴 ÖLÇÜLEMEDİ: Server kökü/dosyası okunamadı: {e}")
        return 2
    parca = oku(PARCA, yasa)
    saf = saf_blok(parca) if parca else None
    if not saf:
        print("🔴 ÖLÇÜLEMEDİ: SKP16Parcalari.swift / P16-SAF bloğu yok")
        return 2
    ekran = oku(EKRAN, yasa)
    oyn = oku(OYN, yasa)
    karne = oku(KARNE, yasa)
    ksaf = saf_blok(karne, KBAS, KSON) if karne else None
    if not ksaf:
        print("🔴 ÖLÇÜLEMEDİ: SKP16Karnesi.swift / P16K-SAF bloğu yok")
        return 2
    kablo(yasa, ekran, parca, oyn)
    kablo_karne(yasa, karne)
    defter16 = islev(d534.yorumsuz(oku(d534.SUNUM, yasa)), "static func p16Satirlari(")
    n_anahtar = sozluk(yasa, ekran, parca + "\n" + karne + "\n" + defter16)
    varsayilan(yasa, karne + "\n" + defter16)
    sunucu(yasa, kok, parca)
    n_iddia = probe(yasa, saf + "\n" + ksaf)
    kirmizi = sum(len(v) for v in yasa.values())
    if kirmizi:
        print(f"🔴 sk_p16_itki_guard: {kirmizi} bulgu")
        for y in YASALAR:
            for b in yasa[y]:
                print(f"  {y} {b}")
        return 1
    f = json.loads(FIKSTUR.read_text(encoding="utf-8"))
    print(f"✅ sk_p16_itki_guard: {len(YASALAR)} yasa yeşil · probe {n_iddia} iddia · Server fikstürü "
          f"{len(f['izleme'])} izleme + {len(f['gorunurDurum'])} görünür + {len(f['sonuc'])} sonuç · {n_anahtar} anahtar EN+TR "
          f"(Server {kok.name})")
    return 0


if __name__ == "__main__":
    sys.exit(main())

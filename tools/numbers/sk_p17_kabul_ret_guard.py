#!/usr/bin/env python3
"""sk_p17_kabul_ret_guard — I-P17a (P17-PLAN §3 · kabul I-P17a) P17 «Accept or reject / Kabul ve ret» oyun ekranı (kare 1–3 + ⓘ).

Kaynak kodda «doğru görünen» satır davranışı kanıtlamaz (534-d6 dersi): bu nöbet saf katmanı (`SKP17Sunum`,
`SKP17Parcalari.swift` `P17-SAF:BAS…SON`) swiftc'de derleyip Server'ın Zod şemasıyla doğrulanmış (I-P17a-1
`sk_p17_sozlesme_zod.ts`) `gorunurDurum` · `onizleme` yanıtlarıyla (fikstür `sk_p17_t9_fikstur.json`) sınar.

Yasalar:
  D1 · probe derlenir ve fikstür çözülür.
  D2 · davranış: durum sözü + rolü (DÖNDÜ veri · GEÇTİ zarar · P04 ortak beşi) · DOĞRU/YANLIŞ yalnız `dogru` doluyken · tost
       kuyruğu · biçim EN+TR (fitil % tek birim çevirisi · gövde · uzaklık · geri hareket · yükseklik) · MUM n/K (closes+1,
       K'de kıstır) · N1 ATR başlığı (`gorunurDurum.atr` → önizleme `atr`) · liste (açıklar önce, ≤ 3) · odak · bant (P04
       opaklıkları) · panel önceliği (ÇEVRİMDIŞI › kayıt › taslak › kilit › boş) · kilit/ret sözleri · tuş kapısı · çizim kilidi.
  K  · kablo: kalıp iskelet değil; panel/liste/odak/bant/ATR saf katmandan; üç tuş KABUL · RET · YENİDEN alt alta literal
       anahtarla, bileşen haptiği kapalı, KABUL/RET aynı `acik` kapısından, YENİDEN istek atmaz; karar gövdesi
       `SKTrainKabulRetIstek.karar` → `baglam.turAc` (2.–3. bölge aynı uç, d2); önizleme `kabulRetOnizleme` TEK kurucu sorguyla;
       N1 başlık `SKP17Sunum.atrBaslik(gorunurAtr: gorunur?.atr, onizlemeAtr: onizleme?.atr)`; ekranda ATR/hist/right hesabı yok
       (T1); 15 sn ritim; grafik `SKTrainGrafigi` tek örnek + 1SA/4SA seçici; oynatıcı `turAc` P17 kilit sesi
       (`bolgeKilidi: … || ders.kart.kalip == .kabulRet`); `ZIYARET_YOK` 400 `kabulRetReddi`; `dersle` P04 dördünü P17'ye çevirir;
       ders kartı `kart.bolge` satırı kalıpsız (P17 d2: `DersKartiDto.bolge`, yeni anahtar yok); şerit aralığı IV.
  S  · sözlük: ekranın çağırdığı her anahtar EN + TR `Localizable.strings`te; `t("…", "varsayılan")` varsayılanı EN baytı.
  R  · Server: `KABUL_RET_KILIT_NEDENLERI` = saf katman kilit sözleri · `KABUL_RET_RET_NEDENLERI` = ret sözleri · `BOLGE_DURUMLARI`
       = durum tablosu · `kabulRetEki.kartBolge` var · vitrin gömüsü JSON ile bayt bayt ve Server Zod'undan geçer · P04 bant
       opaklıkları `SKBolgeSunum` ile aynı.
  V1 · vakum: dosya/blok/kaynak yoksa ölçülemedi; probe ≥ ASGARI_IDDIA.

Koşum: python3 tools/numbers/sk_p17_kabul_ret_guard.py · Mutasyon: `sk_p17_kabul_ret_mutasyon.py` (nöbet değildir).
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
PARCA = TRAIN / "SKP17Parcalari.swift"
KARNE = TRAIN / "SKP17Karnesi.swift"
KALIP_KARNESI = TRAIN / "SKKalipKarnesi.swift"
SK_KARNE = TRAIN / "SKKarne.swift"
DEFTER = TRAIN / "SKDefterSunum.swift"
EKRAN = TRAIN / "Kalip" / "SKKalipKabulRet.swift"
BOLGE_SUNUM = TRAIN / "SKBolgeSunum.swift"
SERVIS = TRAIN / "SKTrainServisi.swift"
OYN = TRAIN / "SKDersOynatici.swift"
KART = TRAIN / "SKDersKarti.swift"
GRAFIK = TRAIN / "SKTrainGrafigi.swift"
VITRIN = TRAIN / "SKP17Vitrini.swift"
VITRIN_GOMU = TRAIN / "SKP17VitrinFiksturu.swift"
PROBE = BURASI / "sk_p17_kabul_ret_probe.swift"
FIKSTUR = BURASI / "sk_p17_t9_fikstur.json"
VITRIN_FIKSTUR = BURASI / "sk_p17_vitrin_fikstur.json"
VITRIN_ZOD = BURASI / "sk_p17_vitrin_zod.ts"
STRINGS = {d: UYG / f"Localization/{d}.lproj/Localizable.strings" for d in ("en", "tr")}
SRV_SEMA = "src/features/sk-train/train.schema.ts"
SRV_KAYIT = "src/features/sk-train/kalip.kayit.ts"
YASALAR = ("D1", "D2", "K", "S", "R", "V1")
BAS, SON = "// P17-SAF:BAS", "// P17-SAF:SON"
K_BAS, K_SON = "// P17K-SAF:BAS", "// P17K-SAF:SON"
ASGARI_IDDIA = 170


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError:
        yasa["V1"].append(f"okunamadı: {p.name}")
        return ""


def saf_blok(t: str) -> str | None:
    i, j = t.find(BAS), t.find(SON)
    return t[i + len(BAS):j] if 0 <= i < j else None


def islev(t: str, imza: str) -> str:
    """`imza` ile başlayan işlevin gövdesi (ilk `\n    }\n`e kadar); yoksa boş."""
    i = t.find(imza)
    if i < 0:
        return ""
    j = t.find("\n    }\n", i)
    return t[i:j] if j > 0 else t[i:]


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
    onbellek = Path(tempfile.gettempdir()) / f"sk-p17-kabul-ret-{ozet.hexdigest()[:16]}"
    if not onbellek.is_file():
        with tempfile.TemporaryDirectory(prefix="sk-p17-kabul-ret-") as d:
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


def kablo(yasa: dict[str, list[str]], ekran: str, parca: str) -> None:
    e = d534.yorumsuz(ekran)
    p = d534.yorumsuz(parca)
    saf = d534.yorumsuz(saf_blok(parca) or "")
    if "SKKalipIskeleti()" in e:
        yasa["K"].append("SKKalipKabulRet iskelet çiziyor")
    for imza in ("SKP17Sunum.panel(okumaDustu: baglam.okumaHatasi != nil, grafikCevrimdisi: soket != .connected || onizlemeOkunamadi,\n                         onizlemeVar: onizleme != nil,", "SKP17Sunum.liste(", "SKP17Sunum.odak(", "SKP17Sunum.bantlar(", "SKP17Sunum.taslakBandi(",
                 "SKP17Sunum.tusAcik(", "SKP17Sunum.cizimKilitli(", "SKP17Sunum.retAnahtari(", "SKP17Sunum.kilitAnahtari(",
                 "SKP17Sunum.kuyrukAnahtari(", "SKP17Sunum.durumMetni(", "SKP17Sunum.durumRolu(", "SKP17Sunum.taslakTarafi(",
                 "SKP17OkumaSatirlari(", "SKP17DegmeSatirlari("):
        if imza not in e:
            yasa["K"].append(f"ekran `{imza}` çağırmıyor (saf katman atlandı)")
    for imza in ("SKP17Sunum.mum(", "SKP17Sunum.fitil(", "SKP17Sunum.govde(", "SKP17Sunum.uzaklik(", "SKP17Sunum.geriHareket(",
                 "SKP17Sunum.dogruAnahtari(", "SKP17Sunum.anVeFiyat("):
        if imza not in p:
            yasa["K"].append(f"parçalar `{imza}` çağırmıyor")
    # Orkestra N1 (bağlayıcı): «ATR(14)» başlığı `gorunurDurum.atr`, null ise önizlemenin `atr`ı — yalnız okuma.
    if "SKP17Sunum.atrBaslik(gorunurAtr: gorunur?.atr, onizlemeAtr: onizleme?.atr)" not in e:
        yasa["K"].append("N1: ATR(14) başlığı `atrBaslik(gorunurAtr: gorunur?.atr, onizlemeAtr: onizleme?.atr)` değil")
    if "gorunurAtr ?? onizlemeAtr" not in saf:
        yasa["K"].append("N1: `atrBaslik` görünür durumu önce okumuyor")
    if 'AppLocale.t("sk.train.p17.atrBaslik"' not in e:
        yasa["K"].append("ATR(14) başlığı `p17.atrBaslik` değil")
    # T1: ekranda ve saf katmanda ATR/ölçü hesabı yok; tek `* 100` fitilde.
    for yasak in ("wilder", "Atr(", "atr(", "kabulHist", "fitil:", r"\.high\b", r"\.low\b"):
        if re.search(yasak if yasak.startswith("\\") else re.escape(yasak), e):
            yasa["K"].append(f"T1: ekranda hesap izi `{yasak}`")
    fit = islev(saf, "static func fitil(")
    if saf.count("* 100") != 1 or fit.count("f * 100") != 1 or re.search(r"reduce\(|/\s*Double\(|\.high|\.low", saf):
        yasa["K"].append("saf katmanda aritmetik (tek birim çevirisi fitil → %; ölçü Server'ın — KARAR 61)")
    # Üç tuş: literal anahtar, alt alta, bileşen haptiği kapalı, KABUL/RET aynı kapı, YENİDEN yerel.
    tuslar: dict[str, str] = {}
    for m in re.finditer(r"SKAksiyonTusu\(", e):
        c = d534.dengeli(e, m.end() - 1, "(", ")")
        for a in ("sk.train.p17.okuma.KABUL", "sk.train.p17.okuma.RET", "sk.train.p17.yeniden"):
            if f'AppLocale.t("{a}"' in c:
                tuslar[a] = c
    if sorted(tuslar) != ["sk.train.p17.okuma.KABUL", "sk.train.p17.okuma.RET", "sk.train.p17.yeniden"]:
        yasa["K"].append(f"üç tuş (KABUL · RET · YENİDEN) literal anahtarla değil: {sorted(tuslar)}")
    for a, c in tuslar.items():
        if "basisHaptigi: false" not in c:
            yasa["K"].append(f"{a} tuşu bileşen haptiği açık")
    for a in ("sk.train.p17.okuma.KABUL", "sk.train.p17.okuma.RET"):
        if "acik: acik" not in tuslar.get(a, ""):
            yasa["K"].append(f"{a} tuşu `acik` kapısından geçmiyor")
    kabul, ret, yeniden = (e.find(f'AppLocale.t("{a}"') for a in ("sk.train.p17.okuma.KABUL", "sk.train.p17.okuma.RET", "sk.train.p17.yeniden"))
    if not (0 <= kabul < ret < yeniden):
        yasa["K"].append("tuş sırası KABUL · RET · YENİDEN değil")
    if "Task { await oku(.KABUL) }" not in e or "Task { await oku(.RET) }" not in e:
        yasa["K"].append("KABUL/RET tuşu kendi okumasını yollamıyor")
    yen = islev(e, "private func yeniden()")
    if "taslak = nil" not in yen or "turAc" in yen or "kabulRetOnizleme" in yen:
        yasa["K"].append("YENİDEN yerel değil (taslağı düşürmüyor ya da istek atıyor)")
    if "let acik = SKP17Sunum.tusAcik(kilitAcik: onizleme?.kilitAcik ?? false, ret: ret, mesgul: mesgul, cevrimdisi: cevrimdisi)" not in e:
        yasa["K"].append("tuş kapısı Server `kilitAcik` + taslak `ret` + meşgul + çevrimdışı değil")
    # Karar gövdesi TEK kurucudan, P04 ile aynı uç (`turAc`); 2.–3. bölge de (d2).
    if "SKTrainKabulRetIstek.karar(a: t.a, b: t.b, dokunus: t.dokunus, okuma: okuma)" not in e or "cizimHatasi = await baglam.turAc(govde)" not in e:
        yasa["K"].append("karar gövdesi `SKTrainKabulRetIstek.karar` → `baglam.turAc` değil")
    if "baglam.kararVer(" in e:
        yasa["K"].append("P17 `/tur/:id/karar` ucunu kullanıyor (oyuncuya kapalı; d2 tek uç)")
    # Önizleme: TEK kurucu sorgu, 15 sn ritim, taslak varken taslağın sorgusu.
    if "SKTrainKabulRetIstek.onizlemeSorgusu(a: $0.a, b: $0.b, dokunus: $0.dokunus)" not in e or "SKTrainKabulRetIstek.taslaksizSorgu" not in e:
        yasa["K"].append("önizleme sorgusu TEK kurucudan değil")
    if "SKTrainServisi.ortak.kabulRetOnizleme(seferId: baglam.sefer.id, sorgu: sorgu)" not in e:
        yasa["K"].append("önizleme `kabulRetOnizleme` ile okunmuyor")
    if "bekle = 15" not in islev(e, "private func onizlemeDongusu("):
        yasa["K"].append("önizleme ritmi 15 sn değil (plan §3 ders 8)")
    if "guard etkin, SKTrainServisi.istenebilir else { return }" not in e or "private var onizlemeEtkin: Bool { seferAcik && gorunurMu && onde }" not in e:
        yasa["K"].append("önizleme yalnız sefer açık + görünür + öndeyken değil")
    # Grafik: tek örnek, 1SA/4SA seçici, çizim yalnız IV'de.
    if e.count("SKTrainGrafigi(") != 1:
        yasa["K"].append(f"SKTrainGrafigi {e.count('SKTrainGrafigi(')} örnek (tek WKWebView, plan §4 S8)")
    if 'AppLocale.t("sk.train.p09.segment.1h"' not in e or 'AppLocale.t("sk.train.p17.segment.4h"' not in e or "SKSegmentSecici(" not in e:
        yasa["K"].append("1SA/4SA seçici yok ya da ortak segment sözü değil")
    if "private var cizimAraliginda: Bool { iv != nil && (aralik ?? iv) == iv }" not in e:
        yasa["K"].append("çizim aralığı dersin IV'si değil")
    # Olay geri bildirimi P04 kuralı; tost kuyruğu `dogru`dan; ses tek nokta.
    if "SKBolgeSunum.yeniOlaylar(eski: oncekiIz, yeni: yeni)" not in e or "SKKalipBolge.cal(o)" not in e:
        yasa["K"].append("olay geri bildirimi P04 kuralından (yeniOlaylar · cal) değil")
    if 'SKP17Sunum.kuyrukAnahtari(z.dogru).map { " " + AppLocale.t($0.0, value: $0.1) }' not in e:
        yasa["K"].append("tost kuyruğu («Okuman doğru/yanlış») sunucunun `dogru`sundan değil")
    # Bölge satırı ve odak: sayılar sunucunun; geri sayım P04 anahtarı + 535-a rengi.
    if "SKBolgeSunum.yakinlik(uzaklikAtr: z.uzaklikAtr, far: sabit(\"FAR\"))" not in e or "SKBolgeSunum.uzaklasma(bestAtr: z.bestAtr, away: sabit(\"AWAY\"))" not in e:
        yasa["K"].append("ölçek çubukları sunucunun uzaklık/bestAtr'ı + ders sabiti FAR/AWAY'den değil")
    if 'AppLocale.t("sk.train.p04.kalanSure"' not in e or "SKTrainRolSunum.geriSayimRengi(kalan:" not in e:
        yasa["K"].append("geri sayım P04 ortak anahtarı / 535-a rengi değil")
    if 'AppLocale.t("sk.train.p17.yuva"' not in e or 'sabit("MAXZ")' not in e:
        yasa["K"].append("«n OF 3 SLOTS FREE» serbest + MAXZ sabitiyle değil")
    if 'gorunur?.sayac.serbest ?? onizleme?.serbest' not in e:
        yasa["K"].append("boş yuva sunucunun `sayac.serbest` / önizleme `serbest`inden değil")
    if 'onizleme?.kilitMum.map' not in e or 'sabit("ATRN")' in e:
        yasa["K"].append("HAZIR_DEGIL sayısı sunucunun `kilitMum`undan değil (KARAR 61: sayı istemcide yazılmaz)")
    if 'baslik: "", eksenEtiketi: false' not in e:
        yasa["K"].append("bant alt kenarı eksen etiketi çiziyor (dar aralıkta etiketler bandından kayar)")
    # Oynatıcı: P17 kilidi P04 ile aynı ses rolü.
    oy = d534.yorumsuz(oku(OYN, yasa))
    if "kabulSesi(oncekiDolum: 0, tur, bolgeKilidi: ders.kart.kalip == .bolge || ders.kart.kalip == .kabulRet || ders.kart.kalip == .akis)" not in oy:
        yasa["K"].append("oynatıcı turAc P17 kilidinde `tradeOpen` çalmıyor (tek ses profili, rol tablosu)")
    # Servis: ZIYARET_YOK sınıflandırması + `dersle` P04 dördünü P17'ye çevirir.
    sv = d534.yorumsuz(oku(SERVIS, yasa))
    if 'if ayrinti(mesaj, "neden") == SKTrainKabulRetReddi.ZIYARET_YOK.rawValue {' not in sv or "return .kabulRetReddi(neden: .ZIYARET_YOK, esik: nil)" not in sv:
        yasa["K"].append("400 ZIYARET_YOK `kabulRetReddi` olarak sınıflanmıyor")
    if "if ders.kart.kalip == .kabulRet, case .bolgeReddi(let n, _) = self, let k = SKTrainKabulRetReddi(rawValue: n.rawValue) {" not in sv:
        yasa["K"].append("`dersle` P04 adlı dört reddi P17'nin satırına çevirmiyor")
    if 'case .kabulRetReddi(.bilinmeyen, _): return SKTrainHatasi.gecersizKarar.metinAnahtari' not in sv:
        yasa["K"].append("bilinmeyen P17 ret adı genel 400 satırına düşmüyor (KARAR 149)")
    if "case .gecersizKarar, .bolgeReddi, .kabulRetReddi, .rejimReddi, .ikiliReddi: return true" not in sv:
        yasa["K"].append("P17 reddi kırmızı satır + hata sesi değil (`kararReddi`)")
    if "func kabulRetOnizleme(seferId: String, sorgu: [(ad: String, deger: String)]) async throws -> SKTrainKabulRetOnizlemeDTO" not in sv:
        yasa["K"].append("SKTrainServisi `kabulRetOnizleme` yok")
    # Ders kartı (orkestra 11-08): P17 `DersKartiDto.bolge` + `train:kart.bolge` — P04 satırı kalıpsız, yeni anahtar yok.
    dk = d534.yorumsuz(oku(KART, yasa))
    sm = dk[dk.find("if let b = kart.bolge {"):]
    sm = sm[:sm.find("\n        }\n") if sm.find("\n        }\n") > 0 else len(sm)]
    if "if let b = kart.bolge {" not in dk or 'AppLocale.plural("sk.train.kart.bolge"' not in sm or ".kalip" in sm \
            or "kart.kalip == .bolge" in dk[max(0, dk.find("if let b = kart.bolge {") - 400):dk.find("if let b = kart.bolge {")]:
        yasa["K"].append("ders kartı `kart.bolge` satırı kalıba bağlı ya da `kart.bolge` çoğulu değil (P17 aynı satırı okur)")
    if "kart.kabulRet" in dk or '"sk.train.kart.kabulRet"' in dk:
        yasa["K"].append("ders kartına P17 için ayrı alan/anahtar açılmış (d2: `bolge` ortak)")
    # Şerit aralığı (TF 2015 T4): P17 grafiği IV; turun `1m` kayıt aralığı şeride yazılmaz.
    gr = d534.yorumsuz(oku(GRAFIK, yasa))
    if "case .kabulRet:\n            return aralik(sabitler)" not in gr:
        yasa["K"].append("şerit aralığı P17'de dersin IV'si değil (turun 1m'i yazılır — T4)")


def karne_kablo(yasa: dict[str, list[str]], karne: str) -> None:
    """I-P17b (P17-PLAN §3): karne yolu tek sahip; öteki derslerin yolu birebir; istemci sayı türetmez (KARAR 61)."""
    ka = d534.yorumsuz(karne)
    kk = d534.yorumsuz(oku(KALIP_KARNESI, yasa))
    sk = d534.yorumsuz(oku(SK_KARNE, yasa))
    oy = d534.yorumsuz(oku(OYN, yasa))
    df = d534.yorumsuz(oku(DEFTER, yasa))
    if 'case "P17": SKP17Karnesi(karne: karne, bolgeler: p17Bolgeler, seferDurumu: seferDurumu, turVoid: p17TurVoid, gold: odulGold' not in kk:
        yasa["K"].append("SKKalipKarnesi `case \"P17\"` SKP17Karnesi'ni bölge, durum ve gold ile çizmiyor")
    if not re.search(r'static func varMi\(_ dersId: String\) -> Bool \{ \[[^\]]*"P17"[^\]]*\]\.contains\(dersId\) \}', kk):
        yasa["K"].append("SKKalipKarnesi.varMi P17 taşımıyor (karne bölümü çizilmez)")
    if "ders?.kart.kalip == .kabulRet" not in islev(sk, "private var rejim: Bool"):
        yasa["K"].append("SKKarne parasız bayrağı `kabulRet`i taşımıyor (VIRTUAL $ · brüt/ücret/net P17'de çizilir)")
    if '$0.sonuc?["bolgeKayitlari"]?.dizi ?? $0.gorunurDurum?["bolgeler"]?.dizi ?? []' not in sk:
        yasa["K"].append("SKKarne P17 satırlarını `sonuc.bolgeKayitlari` → `gorunurDurum.bolgeler` sırasıyla okumuyor")
    if "turVoid: sefer.turlar.last?.durum == .void" not in sk or "seferDurumu: sefer.durum.rawValue" not in sk:
        yasa["K"].append("SKKarne «Round close» rozetine sunucunun sefer/tur durumunu geçmiyor")
    if "ders.kart.kalip == .kabulRet, sefer.durum == .acik, durum.sonKapananTur == nil, SKP17KarneSunum.okunanVar(sefer.araKarne)" not in oy:
        yasa["K"].append("SKDersOynatici: P17 sefer sürerken karne okuma varken çizilmiyor")
    if not re.search(r': ders\.kart\.kalip == \.kabulRet\s*\? AppLocale\.t\("sk\.train\.p17\.sonraki"', oy):
        yasa["K"].append("SKDersOynatici: P17 yeni sefer tuşu `p17.sonraki` değil")
    if "ders.kart.kalip == .itki || ders.kart.kalip == .kabulRet {" not in oy:
        yasa["K"].append("SKDersOynatici: P17 defter kartı çizilmiyor")
    if "if g.kalip == .kabulRet {\n            satirlar += p17Satirlari(g.sonuc, sozluk: soz)" not in df:
        yasa["K"].append("SKDefterSunum.tur P17 dalını çağırmıyor")
    if "kalip == .kabulRet ? nil : okunurAralik(aralik, dil: dil)" not in df:
        yasa["K"].append("defter başlığı P17 turunun `1m` kayıt aralığını yazıyor (T4)")
    for ad in ("SKTrainKabulRetTurKarnesi(karne[\"tur\"])", "SKTrainKabulRetDersKarnesi(karne[\"ders\"])", "t.sureSatiri?.metin(sablonlar)", "t.cumle?.compactMap", "SKKarakterSatiri(metin: bos)", "SKParaCipi("):
        if ad not in ka:
            yasa["K"].append(f"SKP17Karnesi `{ad}` yolu yok")
    # KARAR 61: tek çeviri oran → % (`SKP17Sunum.fitil`); karnede bölme, toplama, ortalama, filtreli sayım yok.
    gorunum = ka[ka.find("struct SKP17Karnesi: View"):]
    saf_k = d534.yorumsuz(karne[karne.find(K_BAS):karne.find(K_SON)])
    for kod, metin in ((saf_k, "saf"), (gorunum, "görünüm")):
        for yasak in (r"\.reduce\(", r"\.filter\b", r"\.count\b", r"[A-Za-z0-9_)\]] / [A-Za-z0-9_(]", r"\* 100"):
            if re.search(yasak, kod):
                yasa["K"].append(f"SKP17Karnesi {metin} katmanında hesap: `{yasak}` (KARAR 61)")
    if "if g.kalip == .kabulRet" in df and re.search(r"func p17Satirlari[\s\S]*?\.(?:reduce|filter)\b[\s\S]*?// MARK: Ortak", df):
        yasa["K"].append("p17Satirlari hesap yapıyor (KARAR 61)")


def sozluk(yasa: dict[str, list[str]], ekran: str, parca: str) -> int:
    anahtarlar = {a for a in re.findall(r'"(sk\.[A-Za-z0-9_.]+)"', d534.yorumsuz(ekran) + d534.yorumsuz(parca)) if not a.endswith(".")}
    anahtarlar |= {"sk.train.p17.ret." + r for r in ("MAXZ", "FIYATI_KAPSIYOR", "FIYATA_YAKIN", "TUR_DOLU", "ZIYARET_YOK")}
    if len(anahtarlar) < 30:
        yasa["V1"].append(f"yalnız {len(anahtarlar)} anahtar (vakum)")
    for d, yol in STRINGS.items():
        t = oku(yol, yasa)
        var = set(re.findall(r'^"([^"]+)"\s*=', t, re.M))
        for a in sorted(anahtarlar - var):
            yasa["S"].append(f"{d}: `{a}` yok")
    return len(anahtarlar)


def varsayilan(yasa: dict[str, list[str]], kod: str) -> None:
    """Her `t("sk.…", value: "varsayılan")` varsayılanı EN kataloğun baytı olmalı (A4)."""
    en = {m.group(1): m.group(2).replace('\\"', '"') for m in re.finditer(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', oku(STRINGS["en"], yasa), re.M)}
    for m in re.finditer(r'\bt\("(sk\.[A-Za-z0-9_.]+)",\s*value:\s*"((?:[^"\\]|\\.)*)"\)', kod):
        a, v = m.group(1), m.group(2).replace('\\"', '"')
        if a in en and en[a] != v:
            yasa["S"].append(f"`{a}` varsayılanı EN baytı değil: «{v}» ≠ «{en[a]}»")
    for m in re.finditer(r'[(]"(sk\.[A-Za-z0-9_.]+)", "((?:[^"\\]|\\.)*)"[,)]', kod):
        a, v = m.group(1), m.group(2).replace('\\"', '"')
        if a in en and en[a] != v:
            yasa["S"].append(f"`{a}` varsayılanı EN baytı değil: «{v}» ≠ «{en[a]}»")


def sunucu(yasa: dict[str, list[str]], kok: Path, saf: str, parca: str) -> None:
    sema = d534.yorumsuz_ts((kok / SRV_SEMA).read_text(encoding="utf-8"))

    def ts_dizi(ad: str) -> list[str]:
        m = re.search(rf"export const {ad} = \[([^\]]*)\]", sema)
        return re.findall(r"'([A-Za-z_]+)'", m.group(1)) if m else []

    kilit = ts_dizi("KABUL_RET_KILIT_NEDENLERI")
    ios_kilit = re.findall(r'case "([A-Z_]+)": return "sk\.train\.p17\.(?:ret|kilit)\.', islev(saf, "static func kilitAnahtari("))
    if not kilit or sorted(kilit) != sorted(ios_kilit):
        yasa["R"].append(f"KABUL_RET_KILIT_NEDENLERI {kilit} ≠ saf katman {ios_kilit}")
    ret = ts_dizi("BOLGE_RET_NEDENLERI") + ["ZIYARET_YOK"] if "KABUL_RET_RET_NEDENLERI = [...BOLGE_RET_NEDENLERI, 'ZIYARET_YOK']" in sema else ts_dizi("KABUL_RET_RET_NEDENLERI")
    m2 = re.search(r'\[((?:"[A-Z_]+",?\s*)+)\]\.contains\(ret\)', saf)
    ios_ret = re.findall(r'"([A-Z_]+)"', m2.group(1)) if m2 else []
    if not ret or sorted(ret) != sorted(ios_ret):
        yasa["R"].append(f"KABUL_RET_RET_NEDENLERI {ret} ≠ saf katman {ios_ret}")
    durumlar = ts_dizi("BOLGE_DURUMLARI")
    ios_durum = re.findall(r'case "([a-z]+)": return \("sk\.train\.', islev(saf, "static func durumAnahtari("))
    if not durumlar or set(durumlar) - set(ios_durum) - {"void"}:
        yasa["R"].append(f"BOLGE_DURUMLARI {durumlar} saf katman durum tablosunda eksik ({ios_durum} + void varsayılan)")
    kayit = (kok / SRV_KAYIT).read_text(encoding="utf-8")
    if "kartBolge: (s) => {" not in kayit[kayit.find("const kabulRetEki"):] if "const kabulRetEki" in kayit else True:
        yasa["R"].append("kalip.kayit.ts `kabulRetEki.kartBolge` yok (P17 ders kartı `bolge` alanı)")
    # P04 bant opaklıkları aynı (SKBolgeSunum ile).
    bs = oku(BOLGE_SUNUM, yasa)
    for ad in ("dolguIzlenen", "dolguBiten", "dolguTaslak"):
        a = re.search(rf"static let {ad} = ([0-9.]+)", bs)
        b = re.search(rf"static let {ad} = ([0-9.]+)", saf)
        if not a or not b or a.group(1) != b.group(1):
            yasa["R"].append(f"bant opaklığı `{ad}` P04 (`SKBolgeSunum`) ile aynı değil")
    # Vitrin (YALNIZ DEBUG): gömü JSON ile bayt bayt; JSON Server Zod'undan geçer.
    vs = oku(VITRIN_GOMU, yasa)
    vj = oku(VITRIN_FIKSTUR, yasa)
    if not vj or ('#"""\n' + vj + '\n"""#') not in vs:
        yasa["R"].append("vitrin gömüsü sk_p17_vitrin_fikstur.json ile bayt bayt değil")
    vit = oku(VITRIN, yasa)

    def ilk_kod(t: str) -> str:
        return next((l.strip() for l in t.splitlines() if l.strip() and not l.lstrip().startswith("//")), "")

    if ilk_kod(vit) != "#if DEBUG" or not vit.rstrip().endswith("#endif") or ilk_kod(vs) != "#if DEBUG" or not vs.rstrip().endswith("#endif"):
        yasa["R"].append("vitrin dosyaları baştan sona `#if DEBUG` değil (Release'e sızar)")
    tsx = kok / "node_modules/.bin/tsx"
    if not tsx.exists() or not VITRIN_ZOD.is_file():
        yasa["V1"].append(f"vitrin Zod ölçülemedi: {tsx} / {VITRIN_ZOD.name} yok")
        return
    try:
        z = subprocess.run([str(tsx), str(VITRIN_ZOD), str(kok), str(VITRIN_FIKSTUR)], capture_output=True, text=True, cwd=kok, timeout=120)
    except (OSError, subprocess.TimeoutExpired) as e:
        yasa["V1"].append(f"vitrin Zod koşmadı: {e}")
        return
    m = re.search(r"ZOD (\d+) DUSEN (\d+)", z.stdout)
    if not m or z.returncode != 0:
        yasa["R"].append(f"vitrin Zod betiği hüküm vermedi: {(z.stdout + z.stderr).strip()[-200:]}")
    elif int(m.group(2)) != 0 or int(m.group(1)) < 20:
        yasa["R"].append(f"vitrin fikstürü Server Zod'undan geçmedi: ZOD {m.group(1)} DUSEN {m.group(2)}")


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
        print("🔴 ÖLÇÜLEMEDİ: SKP17Parcalari.swift / P17-SAF bloğu yok")
        return 2
    if re.search(r"\b(Color|SwiftUI|View)\b", d534.yorumsuz(saf)):
        yasa["D1"].append("P17-SAF bloğu SwiftUI'ye dokunuyor (saf katman Foundation)")
    karne = oku(KARNE, yasa)
    i_k, j_k = karne.find(K_BAS), karne.find(K_SON)
    if not 0 <= i_k < j_k:
        print("🔴 ÖLÇÜLEMEDİ: SKP17Karnesi.swift / P17K-SAF bloğu yok")
        return 2
    saf_k = karne[i_k + len(K_BAS):j_k]
    if re.search(r"\b(Color|SwiftUI|View)\b", d534.yorumsuz(saf_k)):
        yasa["D1"].append("P17K-SAF bloğu SwiftUI'ye dokunuyor (saf katman Foundation)")
    ekran = oku(EKRAN, yasa)
    kablo(yasa, ekran, parca)
    karne_kablo(yasa, karne)
    n_anahtar = sozluk(yasa, ekran, parca + "\n" + karne)
    varsayilan(yasa, ekran + "\n" + parca + "\n" + karne)
    sunucu(yasa, kok, saf, parca)
    n_iddia = probe(yasa, saf + "\n" + saf_k)
    kirmizi = sum(len(v) for v in yasa.values())
    if kirmizi:
        print(f"🔴 sk_p17_kabul_ret_guard: {kirmizi} bulgu")
        for y in YASALAR:
            for b in yasa[y]:
                print(f"  {y} {b}")
        return 1
    f = json.loads(FIKSTUR.read_text(encoding="utf-8"))
    v = json.loads(VITRIN_FIKSTUR.read_text(encoding="utf-8"))
    print(f"✅ sk_p17_kabul_ret_guard: {len(YASALAR)} yasa yeşil · probe {n_iddia} iddia · Server fikstürü "
          f"{len(f['gorunurDurum'])} görünür + {len(f['onizleme'])} önizleme · vitrin {len(v['haller'])} hâl · {n_anahtar} anahtar EN+TR "
          f"(Server {kok.name})")
    return 0


if __name__ == "__main__":
    sys.exit(main())

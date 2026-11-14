#!/usr/bin/env python3
"""TRAIN P04 OLAY GERİ BİLDİRİMİ NÖBETİ — iOS Brif 545 (R3 I3 · KARAR 143; orkestra 938ef051)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 R3-PLAN (c) · KARAR 143: P04 bölgesinin her olayı (değdi · tuttu · kırıldı · tepkisiz · sınanmadı · void) ekrandaysa
 tost + satır vuruşu + katalog sesi, BİR KEZ; bant (izlenen .16 · biten .10), taslak (kesik [4,3] + «DESTEK?»),
 OFFLINE çizim kilidi (sessiz yutma biter), yakınlık çubuğu (sunucunun ATR sayısı, ölçek dersin FAR/AWAY'i), K3 odak.
 Kurallar saf katmanda (`SKBolgeSunum`); bu nöbet onları swiftc'de fikstürle KOŞAR (alt dize yetmez, DEVIR-534).

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D  DAVRANIŞ — probe derlenir (536-i kesimi + `SKBolgeSunum.swift`), Server biçimli fikstür çözülür; olay tablosu,
     ses eşlemesi, olay farkı (açılış/tekrar/yeni bölge/tur kapanışı çift ses/tek ses), vuruş (kip + amber eğrisi),
     bant, taslak tarafı, ölçek, odak, kilit — hepsi ELLE yazılmış beklenenle birebir.
  C  ÇAĞIRAN — `SKKalipBolge` kuralları saf katmandan alır: olay farkı `SKBolgeSunum.yeniOlaylar`, ses yalnız
     `calinacak`tan ve `cal` eşlemesi tablonun aynısı, tost metni sunucunun `olay` cümlesi, bant `SKBolgeSunum.bantlar`,
     sürükleme `!kilitli` kapısı + kilit örtüsü, vuruş kipi Reduce Motion'la; `SKTrainToast` süresi `toastSuresi`,
     sesi yok; vuruş/tost hareketi RDLMotion kapısından.
  K  KATALOG — yeni anahtarlar EN+TR var ve belirteç sayısı eşit (`sk.train.p04.kilit` · `bos.*` · `karakter.bekliyor` ·
     `tablo.*`).
  V1 VAKUM — kaynaklar bulunur, kesimler çıkar; yoksa ÖLÇÜLEMEDİ (2).
Koşum: python3 tools/numbers/sk_train_p04_545_guard.py · Mutasyon: `sk_train_p04_545_mutasyon.py` (nöbet değildir).
"""
from __future__ import annotations

import hashlib
import importlib.util
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

BURASI = Path(__file__).resolve().parent
# 536-i kesimi (durum/taraf/görünür durum + çekirdek) tek evde; ikinci kopya yazılmaz.
_spec = importlib.util.spec_from_file_location("sk_train_bolge_536i_guard", BURASI / "sk_train_bolge_536i_guard.py")
B536 = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(B536)  # type: ignore[union-attr]
D534 = B536.D534

KOK = D534.KOK
UYG = KOK / "CryptoHighway"
TRAIN = UYG / "SK" / "Train"
BOLGE_SUNUM = TRAIN / "SKBolgeSunum.swift"
KALIP = TRAIN / "Kalip" / "SKKalipBolge.swift"
TOAST = TRAIN / "SKTrainToast.swift"
GRAFIK = TRAIN / "SKTrainGrafigi.swift"
CHART = UYG / "NewComponents" / "Crypto" / "TradingChart.swift"
TUR_DURUMU = TRAIN / "SKTurDurumu.swift"
PROBE = BURASI / "sk_train_p04_545_probe.swift"
FIKSTUR = next(p for p in (KOK / "tools/numbers/sk_train_p04_545_fikstur.json", BURASI / "sk_train_p04_545_fikstur.json") if p.is_file())
STRINGS = {d: UYG / f"Localization/{d}.lproj/Localizable.strings" for d in ("en", "tr")}
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
YASALAR = ("D", "C", "K", "V1")
YENI_ANAHTARLAR = ("sk.train.p04.kilit", "sk.train.p04.bos.baslik", "sk.train.p04.bos.metin", "sk.train.p04.karakter.bekliyor",
                   "sk.train.p04.tablo.bolge", "sk.train.p04.tablo.boy", "sk.train.p04.tablo.ara", "sk.train.p04.tablo.donus",
                   "sk.train.p04.tablo.sonuc", "sk.train.p04.tablo.not")


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    if not p.is_file():
        yasa["V1"].append(f"kaynak yok: {p}")
        return ""
    return p.read_text(encoding="utf-8")


# ── D ───────────────────────────────────────────────────────────────────────────────────────────
def probe(yasa: dict[str, list[str]]) -> str:
    alt = {y: [] for y in B536.YASALAR}
    kes = B536.kesim(alt)
    if kes is None:
        yasa["V1"].extend(alt["V1"] or ["536-i kesimi çıkmadı"])
        return ""
    g = oku(GRAFIK, yasa)
    m = re.search(r"// TRAIN-GRAFIK-SAF:BAS\n(.*?)// TRAIN-GRAFIK-SAF:SON", g, re.S)
    if not m:
        yasa["V1"].append("SKTrainGrafigi saf blok (TRAIN-GRAFIK-SAF) yok")
        return ""
    kes += "\n" + m.group(1)
    kaynaklar = [D534.SUNUM, *D534.CEKIRDEK, *([] if B536.ROL_SUNUM in D534.CEKIRDEK else [B536.ROL_SUNUM]), BOLGE_SUNUM, B536.EK, PROBE]
    eksik = [str(k) for k in kaynaklar if not k.is_file()]
    if eksik:
        yasa["V1"].append(f"kaynak yok: {eksik}")
        return ""
    ozet = hashlib.sha256(kes.encode())
    for k in kaynaklar:
        ozet.update(k.read_bytes())
    onbellek = Path(tempfile.gettempdir()) / f"sk-train-p04-545-{ozet.hexdigest()[:16]}"
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    if not onbellek.is_file():
        with tempfile.TemporaryDirectory(prefix="sk-p04-545-") as d:
            kk = Path(d) / "kesim.swift"
            kk.write_text(kes, encoding="utf-8")
            cikti = Path(d) / "probe"
            try:
                r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(kk), *map(str, kaynaklar), "-o", str(cikti)],
                                   capture_output=True, text=True, env=env, timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşmadı: {e}")
                return ""
            if r.returncode != 0:
                h = [l for l in r.stderr.splitlines() if "error:" in l] or r.stderr.strip().splitlines() or ["?"]
                yasa["D"].append(f"probe derlenmedi: {h[0][-220:]}")
                return ""
            cikti.replace(onbellek)
    kos = subprocess.run([str(onbellek), str(FIKSTUR)], capture_output=True, text=True, timeout=120)
    for l in kos.stdout.splitlines():
        if re.match(r"D\d ", l):
            yasa["D"].append(l)
    son = [l for l in kos.stdout.splitlines() if l.startswith("PROBE ✅")]
    if kos.returncode != 0 and not yasa["D"]:
        yasa["D"].append(f"probe çöktü ({kos.returncode}): {kos.stderr.strip()[-200:]}")
    elif kos.returncode == 0 and not son:
        yasa["V1"].append("probe hüküm satırı yok")
    return son[0] if son else ""


# ── C ───────────────────────────────────────────────────────────────────────────────────────────
def duz(s: str | None) -> str:
    return " ".join((s or "").split())


def caginan(yasa: dict[str, list[str]]) -> None:
    b = D534.yorumsuz(oku(KALIP, yasa))
    bd = duz(b)
    olay = duz(D534.blok(b, "    private func olaylariSoyle("))
    for parca, neden in (
        ("let olaylar = SKBolgeSunum.yeniOlaylar(eski: oncekiIz, yeni: yeni) oncekiIz = yeni", "olay farkı saf katmandan + önceki okuma güncellenir"),
        ("guard let son = SKBolgeSunum.toastOlayi(olaylar) else { return }", "tost son olaydan"),
        ("let metin = z.olay?.metin(baglam.ders.sonucCumleleri)", "tost metni sunucunun olay cümlesi"),
        ("if let o = SKBolgeSunum.calinacak(olaylar) { Self.cal(o) }", "ses yalnız `calinacak`tan (tek ses, çift yok)"),
    ):
        if parca not in olay:
            yasa["C"].append(f"olaylariSoyle: {neden} değil")
    if bd.count("Self.cal(") != 1:
        yasa["C"].append(f"olay sesi tek noktadan çalmıyor (`Self.cal(` {bd.count('Self.cal(')})")
    cal = duz(D534.blok(b, "    @MainActor static func cal("))
    for parca in ("switch SKBolgeSunum.ses(o) {", "case (.tradeOpen, .medium): SKTrainRolSunum.cal(.islemAcildi)",
                  "case (.win, .basari): SFXManager.shared.playEnhanced(ActionSound.win, haptic: .successPop)",
                  "case (.loss, .warning): SFXManager.shared.playEnhanced(ActionSound.loss, haptic: .warning)",
                  "case (.dismiss, .light): SFXManager.shared.play(.dismiss, haptic: .light)"):
        if parca not in cal:
            yasa["C"].append(f"`cal` ses köprüsü: `{parca}` yok")
    if ".onAppear { oncekiIz = izler }" not in bd or ".onChange(of: izler) { _, yeni in olaylariSoyle(yeni) }" not in bd:
        yasa["C"].append("açılışta önceki iz kurulmuyor ya da fark okumada koşmuyor (eski olay çalar)")
    if ".onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in oncekiIz = nil }" not in bd:
        yasa["C"].append("arka plandan dönüş yeniden açılış sayılmıyor (eski olay tost/ses çalar — 545 d1 K3)")
    if "oncekiIz = nil" not in duz(D534.blok(b, "        .onChange(of: baglam.sefer.id)")):
        yasa["C"].append("sefer değişince önceki iz düşmüyor")
    if "SKBolgeSunum.bantlar(tumBolgeler, pencereBasMs: pencereBas)" not in bd:
        yasa["C"].append("bant kümesi `SKBolgeSunum.bantlar`tan değil")
    if bd.count("guard !mesgul, !kilitli else { return }") != 2 or "guard !kilitli else { return }" not in bd:
        yasa["C"].append("sürükleme/istek OFFLINE kilidinden geçmiyor (sessiz yutma)")
    if "if kilitli { kilitOrtusu }" not in bd:
        yasa["C"].append("kilitliyken örtü + satır çizilmiyor")
    if "return SKBolgeSunum.cizimKilitli(" not in bd:
        yasa["C"].append("kilit kuralı saf katmandan değil")
    if "SKBolgeSunum.vurusKipi(hareketAcik: EffectsSettings.motionOn, hareketiAzalt: hareketiAzalt)" not in bd:
        yasa["C"].append("vuruş kipi oyuncunun hareket düğmesi + Reduce Motion'la seçilmiyor")
    if "SKBolgeSunum.vurusAmberi(gecen:" not in bd:
        yasa["C"].append("iki vuruş amber eğrisi saf katmandan değil")
    if "SKBolgeSunum.taslakTarafiY(" not in bd:
        yasa["C"].append("taslak tarafı saf katmandan değil")
    if bd.count("SKBolgeSunum.yakinlik(") < 1 or bd.count("SKBolgeSunum.uzaklasma(") < 1 or 'sabit("FAR")' not in bd or 'sabit("AWAY")' not in bd:
        yasa["C"].append("yakınlık/uzaklaşma çubuğu saf katman + ders sabiti FAR/AWAY ile değil")
    if "if let z = SKBolgeSunum.odak(acikBolgeler) {" not in bd:
        yasa["C"].append("K3 odak kartı saf katmandan değil")
    if re.search(r"\.(easeIn|easeOut|easeInOut|spring|linear)\(", b):
        yasa["C"].append("SKKalipBolge'de ham animasyon (RDLMotion dışı)")
    if "bantlar: bantlar, cevirici: cevirici, noktalar: degmeNoktalari)" not in bd or "SKBolgeSunum.degmeMumu(" not in bd:
        yasa["C"].append("değme noktası grafiğe bağlı değil ya da mum oturtması saf katmandan değil")
    if "etiket: adlar[$0.id])" not in bd:
        yasa["C"].append("bant etiketi (ekran dışı ↑/↓) verilmiyor")
    if "if let f = canliFiyat { canliY = await cevirici.y(f) } else { canliY = nil }" not in bd:
        yasa["C"].append("taslak etiketi sunucunun `canli`sı yokken düşmüyor")
    gr = duz(D534.yorumsuz(oku(GRAFIK, yasa)))
    olc = duz(D534.blok(D534.yorumsuz(oku(GRAFIK, yasa)), "    @MainActor private func bantlariOlc("))
    if "let yler = await aktifCevirici.yler(fiyatlar)" not in olc or "aktifCevirici.y(" in olc:
        yasa["C"].append("K1: bant ölçümü toplu `yler` değil (bant başına köprü çağrısı)")
    if ".padding(.bottom, Self.zamanEkseniPayi)" not in gr:
        yasa["C"].append("ekran dışı «↓» etiketi zaman ekseninin üstünde değil (545 d1 K2)")
    if "let alan = max(0, geo.size.height - Self.zamanEkseniPayi)" not in gr or "SKTrainGrafikSunum.kirp(k, yukseklik: alan)" not in gr \
            or "p.y <= alan {" not in gr:
        yasa["C"].append("bant/nokta zaman ekseni satırına biniyor (çizim alanı eksenin üstü değil — 545 d1 K2)")
    if "SKTrainGrafikSunum.ekranDisi(k, yukseklik: alan)" not in gr:
        yasa["C"].append("ekran dışı ↑/↓ etiketi saf kuraldan değil")
    ch = duz(D534.yorumsuz(oku(CHART, yasa)))
    yl = duz(D534.blok(D534.yorumsuz(oku(CHART, yasa)), "    func yler("))
    if "SKTrainGrafikSunum.dogrusalAra(" not in yl or yl.count("await y(") != 2:
        yasa["C"].append("`yler` iki uç ölçümü + doğrusal ara değer değil")
    if "mode: SKEksenJS.logaritmikMi(aralik: interval) ? .logarithmic : .normal," not in ch:
        yasa["C"].append("fiyat ekseni doğrusal değil (X255) — `yler` doğrusal ara değeri geçersiz")
    if "func x(zamanSn: TimeInterval) async -> CGFloat?" not in ch or "timeToCoordinate(time: .utc(timestamp: zamanSn + tzOffset))" not in ch:
        yasa["C"].append("`x(zamanSn:)` imzası/tzOffset (546 ile ortak imza) değil")
    # Brif 549 (orkestra ONAY): P03 olay işaretleri de aynı yeniden ölçüme girer (`|| !isaretler.isEmpty`); bant yolu aynı.
    if not any(f".onGeometryChange(for: CGSize.self, of: {{ $0.size }}) {{ _ in guard !bantlar.isEmpty || !noktalar.isEmpty{ek} else {{ return }} DispatchQueue.main.async {{ Task {{ await bantlariOlc() }} }} }}" in gr
               for ek in ("", " || !isaretler.isEmpty")):
        yasa["C"].append("döndürme/boyut değişiminde bant yeniden ölçülmüyor")
    t = D534.yorumsuz(oku(TOAST, yasa))
    td = duz(t)
    if ".background(RoundedRectangle(cornerRadius: normalize(8)).fill(Color.rdlKart)) .background(Color.rdlZemin, in: RoundedRectangle(cornerRadius: normalize(8)))" not in td:
        yasa["C"].append("tost yüzeyi opak değil (sayfa zemini + kart; 545 d1 K1)")
    if "try? await Task.sleep(for: .seconds(SKBolgeSunum.toastSuresi))" not in td:
        yasa["C"].append("tost süresi `toastSuresi` değil")
    if "SFXManager" in t or "playEnhanced" in t:
        yasa["C"].append("tost ses çalıyor (ses tek noktada olmalı)")
    if ".stroke(Color.rdlAmber, lineWidth: 1)" not in td:
        yasa["C"].append("tost amber kenarlı değil")
    if re.search(r"\.(easeIn|easeOut|easeInOut|spring|linear)\(", t):
        yasa["C"].append("SKTrainToast'ta ham animasyon (RDLMotion dışı)")


# ── K ───────────────────────────────────────────────────────────────────────────────────────────
def katalog(yasa: dict[str, list[str]]) -> None:
    t = {d: B536.strings(d, yasa) for d in ("en", "tr")}
    for k in YENI_ANAHTARLAR:
        en, tr = t["en"].get(k), t["tr"].get(k)
        if en is None or tr is None:
            yasa["K"].append(f"`{k}` EN/TR eksik")
        elif len(re.findall(r"%(?:\d+\$)?@", en)) != len(re.findall(r"%(?:\d+\$)?@", tr)):
            yasa["K"].append(f"`{k}` belirteç sayısı EN ≠ TR")


SRV_BOLGE = "src/features/sk-train/kalip/bolge.ts"
SRV_KURAL = "const side: BolgeTarafi = (d.y0 + d.y1) / 2 < fiyatAn ? 'S' : 'R'"


def sunucu_kurali(yasa: dict[str, list[str]]) -> None:
    """Taslak etiketinin kuralı Server `bolgeYargisi` ile aynı (orkestra 3): Server satırı birebir durmalı."""
    try:
        kok = B536.ortak_kok("ev")
        b = (kok / SRV_BOLGE).read_text(encoding="utf-8")
    except (OSError, SystemExit) as e:
        yasa["V1"].append(f"Server bolge.ts okunamadı: {e}")
        return
    if SRV_KURAL not in b:
        yasa["K"].append("Server `bolgeYargisi` taraf kuralı değişti — `SKBolgeSunum.taslakTarafiY` yeniden doğrulanmalı")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    katalog(yasa)
    sunucu_kurali(yasa)
    caginan(yasa)
    hukum = probe(yasa)
    if yasa["V1"]:
        print("🔴 ÖLÇÜLEMEDİ: sk_train_p04_545")
        for b in yasa["V1"]:
            print(f"  V1 {b}")
        return 2
    kirmizi = sum(len(v) for v in yasa.values())
    if kirmizi:
        print(f"🔴 sk_train_p04_545: {kirmizi} bulgu")
        for y in YASALAR:
            for b in yasa[y]:
                print(f"  {y} {b}")
        return 1
    print(f"✅ sk_train_p04_545: {len(YASALAR)} yasa yeşil · {hukum}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

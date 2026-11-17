#!/usr/bin/env python3
"""X414 TARAMA 2 — TF 2017 son tarama 2 (aday ae87f5b3) ✗A · ✗D · mutasyon: x414_tarama2_mutasyon.py

✗A Piyasa «Tümünü Kapat» / «Close All»: yazının ALT yarısına dokununca onay sayfası açılmıyor, beyan şeridinin iz
   kodunun (FKEZ4MKK) balonu açılıyordu; üst yarı sayfayı açıyordu (`son-tarama-ae87f5b3/en/w4-close-all-tap-539-opens-
   strip-tooltip.png` ↔ `en/w4-close-all-sheet.png`). Kök: (1) `CloseBearBullButton` dokunma alanı yalnız yazının
   kutusu (10 pt, iki satır ≈ 24 pt; ≥ 44 hücre yok); (2) `SKIzKodu` hücresi simetrik 16 + 16 pt taşar, kod şeridin
   TEPESİNDE durur → üst 16 pt şeridin dışına, hemen üstteki yapışkan başlığa (Kapat tuşlarının alt yarısı) biner;
   `safeAreaInset` şeridi kaydırmanın ÜSTÜNDE çizildiği için dokunuşu o alır. Onarım (DERSLER KARAR 163 a + b, emsal
   `SKDokunmaHucresi` / `LimitMarketPicker`): tuşun hücresi ≥ 44 × 44, yalnız başlığın kendi üst boşluğuna taşar,
   alta taşmaz (yetmeyen pay satırı büyütür); şeridin iz kodu yalnız şeridin İÇİNE taşar (üst 0, alt sütun) ve şerit en
   az bir hücre boyundadır. Short / Long Kapat aynı bileşen (aynı rol) — üçü birlikte.
✗D AX1 Fun grafik başlığı «BTC / USDT · …» kesik (`tr/w3-AX1-canli-fun.png`): etiket (`skTekSatir`, 0,76'ya dek) ile
   üç rozet aynı satırda yarışıyordu. Onarım X412 emsali (`SignalStreakBar`): `SKSigmaMerdiveni` (satır ortak oranla
   küçülür); tabanda da sığmazsa başlık kendi satırında TAM, rozetler altında aynı sırayla. Eksiltme yok.

  A1 TUŞ HÜCRESİ — `CloseBearBullButton`: yazı boyu ölçülür (`onGeometryChange` → `yaziBoyu`), taşma
              `SKDokunmaHucresi.tasma(cizilen: yaziBoyu, ustPay: ustPay, altPay: altPay)`; etiket `.padding(.top,
              tasma.ust + tasma.buyume / 2)` · `.padding(.bottom, tasma.alt + tasma.buyume / 2)` · `.frame(minWidth: SKDokunmaHucresi.taban)`
              · `.contentShape(Rectangle())` (bu sırayla); düğmenin dışında `.padding(.top, -tasma.ust)` +
              `.padding(.bottom, -tasma.alt)` (yerleşim geri alınır); yetmeyen pay İKİ YANA eşit (`buyume / 2`):
              yazı satırın ortasında, sekme adlarıyla aynı çizgide (yalnız alta büyüme yazıyı ≈ 5 pt kaldırıyordu,
              cihazda ölçüldü; `alignmentGuide` iç içe yığından geçmedi → yasak).
  A2 KOMŞU   — `PiyasaKapatTuslari`: kardeşler bitişik `HStack(spacing: 0)` (aralık ölü alan olmaz); her tuşa
              `ustPay: Self.basUstBoslugu`, `altPay` VERİLMEZ (altta şerit var); `Market.stickyHeader` üst boşluğu aynı
              değer (`.padding(.top, PiyasaKapatTuslari.basUstBoslugu)`, tek kaynak).
  A3 ŞERİT   — `TradingDisclaimerFooter`: `SKIzKodu("FKEZ4MKK")` ortamla `skIzKomsuPayi` = `AralikKomsuPayi(ust: 0,
              alt: SKDokunmaHucresi.taban)` alır; şerit içeriği `.frame(minHeight: SKDokunmaHucresi.taban, alignment:
              .top)`.
  A4 İZ KODU — `SKIzKodu`: ortam anahtarı `skIzKomsuPayi` (varsayılan nil = simetrik `dikeyTasma`); pay varsa taşma
              `SKDokunmaHucresi.tasma(cizilen: kodBoyu, ...)`; etiket üst / alt taşmayı AYRI yazar ve geri alır
              (simetrik `.padding(.vertical, Self.dikeyTasma)` kalmadı); balon katmanı ikinci dokunuşu kodun KENDİ
              taşmasıyla tanır (`dokunmaAlani(cerceve.rect, ust: cerceve.tasma.0, alt: cerceve.tasma.1)`), `dokun`
              taşmayı yazar, `yinele` aynısını geçirir.
  A5 GEOMETRİ (swiftc, `SKDokunmaHucresi.swift` saf) — şerit kodu (10–20 pt, ust 0, alt 44) hücresi şeridin
              içinde (üst ≥ şerit tepesi, alt ≤ şerit dibi); Kapat tuşu (24 pt yazı, başlık boşluğu 16) hücresi ≥ 44,
              üstte ≤ 16, altta 0 taşma (şeride inmez); AX1 boyunda (40 pt) taşma 2 pt.
  D1 BAŞLIK  — `SKGrafikBasligi`: başlık satırı `SKSigmaMerdiveni { … } tasarsa: { … }`; başlık iki basamakta da
              (`AppLocale.t("sk.terminal.grafik.baslik", sembol)` × 2); `tasarsa` dikey (`VStack`); rozetler tek
              yardımcıdan (`grafikRozetleri(durum)` × 2: LIVE · VIRTUAL $ · ⓘ terminal.chart, eksiltme yok); merdivenin
              dışında başlık + rozet yan yana çıplak satır yok.
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, gövdeler bulunur, swiftc koşar; okunamayan = ⚪ (rc 2).

Kök: `SK_X414_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X414_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
TUS = UYG / "Components/CryptoMarket/CloseBearBullButton.swift"
TUSLAR = UYG / "View/Main/Market/PiyasaKapatTuslari.swift"
PIYASA = UYG / "View/Main/Market/Market.swift"
SERIT = UYG / "Components/Common/TradingDisclaimerFooter.swift"
IZ = UYG / "SK/KaynakIzi/SKIzKodu.swift"
HUCRE = UYG / "Components/CryptoMarket/SKDokunmaHucresi.swift"
TERMINAL = UYG / "SK/Terminal/SKTerminalKoku.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"

YASALAR = {"A1": "Kapat tuşu hücresi ≥ 44 (K163 a)",
           "A2": "tuş hücresi yalnız başlık boşluğuna taşar (K163 b)",
           "A3": "beyan şeridi kodunu kendi içinde tutar",
           "A4": "iz kodu komşu payıyla taşar, katman aynı alanı tanır",
           "A5": "geometri (swiftc)",
           "D1": "Fun grafik başlığı merdivenle sığar, kesilmez",
           "V1": "ölçülebilirlik"}


def kodsuz(s: str) -> str:
    """Satır yorumlarını atar (dize içi `//` korunur)."""
    out = []
    for satir in s.split("\n"):
        i, tirnak = 0, False
        while i < len(satir):
            c = satir[i]
            if c == '"' and (i == 0 or satir[i - 1] != "\\"):
                tirnak = not tirnak
            if not tirnak and satir.startswith("//", i):
                satir = satir[:i]
                break
            i += 1
        out.append(satir)
    return "\n".join(out)


def kapanis(s: str, ac: int) -> int:
    d = 0
    for k in range(ac, len(s)):
        if s[k] == "{":
            d += 1
        elif s[k] == "}":
            d -= 1
            if d == 0:
                return k
    return -1


def govde(s: str, imza: str) -> str | None:
    i = s.find(imza)
    if i < 0:
        return None
    a = s.find("{", i + len(imza) - 1 if imza.endswith("{") else i)
    b = kapanis(s, a)
    return s[a:b + 1] if b > 0 else None


def oku(p: Path, yasa: dict) -> str | None:
    try:
        return kodsuz(p.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"{p.name} okunamadı: {e}")
        return None


def sirali(s: str, parcalar: list[str]) -> bool:
    i = 0
    for p in parcalar:
        j = s.find(p, i)
        if j < 0:
            return False
        i = j + len(p)
    return True


def tus(yasa: dict) -> None:
    s = oku(TUS, yasa)
    if s is None:
        return
    b = govde(s, "var body: some View {")
    if b is None:
        yasa["V1"].append("CloseBearBullButton.body bulunamadı")
        return
    if not re.search(r"\.onGeometryChange\(for: CGFloat\.self\) \{ \$0\.size\.height \} action: \{ yaziBoyu = \$0 \}", b):
        yasa["A1"].append("yazının boyu ölçülmüyor (`yaziBoyu`)")
    if "SKDokunmaHucresi.tasma(cizilen: yaziBoyu, ustPay: ustPay, altPay: altPay)" not in s:
        yasa["A1"].append("taşma `SKDokunmaHucresi.tasma(cizilen: yaziBoyu, …)` ile hesaplanmıyor")
    lab = b[b.find("} label: {"):]
    if not sirali(lab, [".padding(.top, tasma.ust + tasma.buyume / 2)", ".padding(.bottom, tasma.alt + tasma.buyume / 2)",
                        ".frame(minWidth: SKDokunmaHucresi.taban)", ".contentShape(Rectangle())",
                        ".buttonStyle(", ".padding(.top, -tasma.ust)", ".padding(.bottom, -tasma.alt)"]):
        yasa["A1"].append("hücre sırası bozuk: üst/alt taşma → minWidth 44 → contentShape → (düğme) → yerleşim geri alma")
    if "alignmentGuide" in b:
        yasa["A1"].append("hiza kılavuzu iç içe yığından geçmiyor (cihazda ölçüldü); büyüme iki yana eşit olmalı")
    if re.search(r"minimumScaleFactor|lineLimit\(1\)", b):
        yasa["A1"].append("yazı küçültülüyor / tek satıra zorlanıyor (çizilen yazı AYNI kalmalı)")


def komsu(yasa: dict) -> None:
    t = oku(TUSLAR, yasa)
    p = oku(PIYASA, yasa)
    if t is None or p is None:
        return
    b = govde(t, "var body: some View {")
    if b is None or "HStack(spacing: 0) {" not in b:
        yasa["A2"].append("Kapat tuşları bitişik değil (`HStack(spacing: 0)`): aralık ölü alan")
    cb = govde(t, "private func closeButton(direction: TradeDirection?, text: String) -> some View {")
    if cb is None:
        yasa["V1"].append("closeButton bulunamadı")
        return
    if "ustPay: Self.basUstBoslugu" not in cb:
        yasa["A2"].append("tuşa başlığın üst boşluğu (`ustPay: Self.basUstBoslugu`) verilmiyor")
    if "altPay:" in cb:
        yasa["A2"].append("tuşa alt pay veriliyor — altta beyan şeridi var, hücre şeride inmez")
    if not re.search(r"static var basUstBoslugu: CGFloat \{ normalizeHeight\(16\) \}", t):
        yasa["A2"].append("`PiyasaKapatTuslari.basUstBoslugu` tanımı yok")
    sh = govde(p, "private var stickyHeader: some View {")
    if sh is None:
        yasa["V1"].append("Market.stickyHeader bulunamadı")
        return
    if ".padding(.top, PiyasaKapatTuslari.basUstBoslugu)" not in sh:
        yasa["A2"].append("yapışkan başlığın üst boşluğu tuşların payıyla aynı kaynaktan değil")


def serit(yasa: dict) -> None:
    s = oku(SERIT, yasa)
    if s is None:
        return
    if not re.search(r'SKIzKodu\("FKEZ4MKK"\)\s*\.environment\(\\\.skIzKomsuPayi, AralikKomsuPayi\(ust: 0, '
                     r'alt: SKDokunmaHucresi\.taban\)\)', s):
        yasa["A3"].append("şeridin iz kodu komşu payını almıyor (`skIzKomsuPayi` ust 0 · alt taban): hücre şeridin "
                          "üstüne taşar")
    if ".frame(minHeight: SKDokunmaHucresi.taban, alignment: .top)" not in s:
        yasa["A3"].append("şerit en az bir hücre boyunda değil (kodun hücresi şeridin dibinden taşar)")


def iz(yasa: dict) -> None:
    s = oku(IZ, yasa)
    if s is None:
        return
    if not re.search(r"var skIzKomsuPayi: AralikKomsuPayi\? \{", s) or \
            "static let defaultValue: AralikKomsuPayi? = nil" not in s:
        yasa["A4"].append("ortam anahtarı `skIzKomsuPayi` (varsayılan nil) yok")
    k = govde(s, "struct SKIzKodu: View {")
    if k is None:
        yasa["V1"].append("SKIzKodu bulunamadı")
        return
    if "@Environment(\\.skIzKomsuPayi) private var komsuPayi" not in k:
        yasa["A4"].append("SKIzKodu komşu payını ortamdan okumuyor")
    t = govde(k, "private var tasma: SKDokunmaHucresi.Tasma {")
    if t is None or "SKDokunmaHucresi.tasma(cizilen: kodBoyu, ustPay: komsuPayi.ust, altPay: komsuPayi.alt)" not in t \
            or "Tasma(ust: Self.dikeyTasma, alt: Self.dikeyTasma, buyume: 0)" not in t:
        yasa["A4"].append("taşma hesabı: pay yoksa simetrik `dikeyTasma`, varsa `SKDokunmaHucresi.tasma(kodBoyu…)` değil")
    if ".padding(.vertical, Self.dikeyTasma)" in k or ".padding(.vertical, -Self.dikeyTasma)" in k:
        yasa["A4"].append("etiket hâlâ simetrik taşıyor (`.padding(.vertical, ±dikeyTasma)`)")
    if not sirali(k, [".padding(.top, tasma.ust)", ".padding(.bottom, tasma.alt + tasma.buyume)",
                      ".contentShape(Rectangle())", ".padding(.top, -tasma.ust)", ".padding(.bottom, -tasma.alt)"]):
        yasa["A4"].append("iz kodu hücre sırası bozuk (üst/alt taşma → contentShape → geri alma)")
    if "tasma: (tasma.ust, tasma.alt))" not in k:
        yasa["A4"].append("dokunuş kodun taşmasını balona geçirmiyor")
    if not re.search(r"SKIzKodu\.dokunmaAlani\(cerceve\.rect, ust: cerceve\.tasma\.0, alt: cerceve\.tasma\.1\)", s):
        yasa["A4"].append("balon katmanı ikinci dokunuşu kodun kendi taşmasıyla tanımıyor")
    d = govde(s, "func dokun(kod: String, yer: UUID, sahne: String, sayfa: String?, cerceve yeni: CGRect,")
    if d is None or "cerceve.tasma = tasma" not in d:
        yasa["A4"].append("`dokun` taşmayı çerçeveyle birlikte yazmıyor")
    y = govde(s, "func yinele() {")
    if y is None or "tasma: cerceve.tasma)" not in y:
        yasa["A4"].append("`yinele` kodun taşmasını geçirmiyor (ikinci dokunuş varsayılana düşer)")
    da = govde(s, "static func dokunmaAlani(")
    if da is None or "CGRect(x: r.minX, y: r.minY - ust, width: r.width, height: r.height + ust + alt)" not in da:
        yasa["A4"].append("`dokunmaAlani` üst / alt taşmayı ayrı uygulamıyor")


PROBE = r'''
var hata = 0
func vaka(_ n: Int, _ ad: String, _ ok: Bool) { print("\(ok ? "OK" : "FAIL") A5\(n) \(ad)"); if !ok { hata += 1 } }
// Şerit: dolgu 2, kod tepesi metin tepesinden en çok 1 pt yukarıda (etiket 10 ↔ mantra 9, ilk taban çizgisi),
// içerik en az taban. Hücre şeridin içinde kalmalı.
for kod in [CGFloat(12), 14, 20] {
    let t = SKDokunmaHucresi.tasma(cizilen: kod, ustPay: 0, altPay: SKDokunmaHucresi.taban)
    let seritTepe: CGFloat = 0, dolgu: CGFloat = 2, icerik = max(SKDokunmaHucresi.taban, 4 * 11)
    let kodTepe = seritTepe + dolgu - 1
    let hucreUst = kodTepe - t.ust, hucreAlt = kodTepe + kod + t.alt + t.buyume
    let seritDip = seritTepe + dolgu + icerik + dolgu
    vaka(Int(kod), "şerit kodu \(kod) pt: hücre \(hucreAlt - hucreUst) ≥ 44, [\(hucreUst), \(hucreAlt)] ⊂ [0, \(seritDip)]",
         hucreAlt - hucreUst >= 44 && hucreUst >= seritTepe && hucreAlt <= seritDip && t.ust == 0 && t.buyume == 0)
}
// Kapat tuşu: yazı 24 pt (iki satır 10 pt), başlık üst boşluğu 16, alt pay 0.
let k = SKDokunmaHucresi.tasma(cizilen: 24, ustPay: 16, altPay: 0)
vaka(30, "tuş 24 pt: hücre \(24 + k.ust + k.alt + k.buyume) ≥ 44", 24 + k.ust + k.alt + k.buyume >= 44)
vaka(31, "tuş 24 pt: üst taşma \(k.ust) ≤ başlık boşluğu 16", k.ust <= 16)
vaka(32, "tuş 24 pt: alt taşma 0 (şeride inmez), kalan satırı iki yana büyütür (\(k.buyume)); hücre üstü başlık tepesinin altında",
     k.alt == 0 && k.buyume > 0 && k.ust + k.buyume / 2 <= 16)
let ax = SKDokunmaHucresi.tasma(cizilen: 40, ustPay: 16, altPay: 0)
vaka(33, "tuş AX1 40 pt: hücre 44, alt 0", 40 + ax.ust + ax.alt + ax.buyume == 44 && ax.alt == 0)
let kontrol = SKDokunmaHucresi.tasma(cizilen: 12, ustPay: 16, altPay: 16)
vaka(34, "kontrol: eski simetrik pay (16/16) kodu şeridin 14 pt üstüne taşırdı", 2 - 1 - kontrol.ust < 0)
exit(hata == 0 ? 0 : 1)
'''


def geometri(yasa: dict) -> None:
    try:
        kaynak = HUCRE.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"SKDokunmaHucresi.swift okunamadı: {e}")
        return
    with tempfile.TemporaryDirectory(prefix="x414-") as t:
        src = Path(t) / "main.swift"
        src.write_text(kaynak + "\nimport Foundation\n" + PROBE, encoding="utf-8")
        env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
        try:
            d = subprocess.run(["xcrun", "swiftc", "-swift-version", "5", str(src), "-o", str(Path(t) / "p")],
                               env=env, capture_output=True, text=True, timeout=300)
            if d.returncode != 0:
                h = [x for x in d.stderr.splitlines() if "error:" in x][:1]
                yasa["V1"].append(f"probe derlenmedi: {h[0][-200:] if h else d.stderr.strip()[-200:]}")
                return
            k = subprocess.run([str(Path(t) / "p")], capture_output=True, text=True, timeout=60)
        except (FileNotFoundError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc koşulamadı: {e}")
            return
    n = 0
    for s in k.stdout.splitlines():
        m = re.match(r"(OK|FAIL) A5(\d+) (.*)", s)
        if not m:
            continue
        n += 1
        if m.group(1) == "FAIL":
            yasa["A5"].append(f"A5.{m.group(2)} {m.group(3)[:200]}")
    if n != 8:
        yasa["V1"].append(f"probe {n} vaka bastı (8 beklenir)")


def baslik(yasa: dict) -> None:
    s = oku(TERMINAL, yasa)
    if s is None:
        return
    g = govde(s, "struct SKGrafikBasligi: View {")
    if g is None:
        yasa["V1"].append("SKGrafikBasligi bulunamadı")
        return
    b = govde(g, "var body: some View {")
    if b is None:
        yasa["V1"].append("SKGrafikBasligi.body bulunamadı")
        return
    m = b.find("SKSigmaMerdiveni {")
    if m < 0:
        yasa["D1"].append("başlık satırı `SKSigmaMerdiveni` ile kurulmuyor (etiket rozetlerle yarışıp kesilir)")
        return
    ilk_b = kapanis(b, b.find("{", m))
    kalan = b[ilk_b + 1:]
    tm = re.match(r"\s*tasarsa:\s*\{", kalan)
    if not tm:
        yasa["D1"].append("merdivenin `tasarsa` basamağı yok")
        return
    ta = ilk_b + 1 + tm.end() - 1
    tb = kapanis(b, ta)
    ilk, tasar = b[m:ilk_b + 1], b[ta:tb + 1]
    anahtar = 'AppLocale.t("sk.terminal.grafik.baslik", sembol)'
    if ilk.count(anahtar) != 1 or tasar.count(anahtar) != 1:
        yasa["D1"].append("başlık iki basamakta birer kez çizilmiyor")
    if not tasar.lstrip("{ \n").startswith("VStack("):
        yasa["D1"].append("`tasarsa` dikey değil (başlık kendi satırında TAM olmalı)")
    if ilk.count("grafikRozetleri(durum)") != 1 or tasar.count("grafikRozetleri(durum)") != 1:
        yasa["D1"].append("rozetler iki basamakta aynı yardımcıdan değil")
    if b.count(anahtar) != 2:
        yasa["D1"].append(f"başlık merdiven dışında da çiziliyor ({b.count(anahtar)} kez)")
    r = govde(g, "private func grafikRozetleri(_ durum: SKBeslemeDurumu) -> some View {")
    if r is None:
        yasa["D1"].append("`grafikRozetleri` yok")
        return
    for parca in ("SKCanliRozeti(durum: durum, nabiz: true)", "SKSanalDolarRozeti()",
                  'SKBilgiDugmesi(kimlik: "terminal.chart")'):
        if r.count(parca) != 1:
            yasa["D1"].append(f"rozet eksik / çift: {parca} (eksiltme yok)")
    if g.count("SKCanliRozeti(") != 1:
        yasa["D1"].append("LIVE rozeti yardımcının dışında da çiziliyor")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    tus(yasa)
    komsu(yasa)
    serit(yasa)
    iz(yasa)
    geometri(yasa)
    baslik(yasa)
    kirmizi = False
    for k, ad in YASALAR.items():
        if yasa[k]:
            print(f"{'⚪' if k == 'V1' else '🔴'} {k} {ad}:")
            for h in yasa[k]:
                print(f"     · {h}")
            kirmizi = True
        else:
            print(f"✅ {k} {ad}")
    if yasa["V1"]:
        print("x414_tarama2: ÖLÇÜLEMEDİ")
        return 2
    print("x414_tarama2: " + ("KIRMIZI" if kirmizi else "yeşil"))
    return 1 if kirmizi else 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""P08 KARNE NÖBETİ — iOS I-P08b (P08-PLAN §3 · kare 5 son kapanış + karne; orkestra 938ef051)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 P08 son kapanış kartının her satırı saf sunum katmanında (`SKP08Karnesi.swift` › `SKP08KarneSunum`, P08-SAF:BAS…SON)
 kurulur. Bu nöbet onu DAVRANIŞLA kanıtlar: blok, defter sınavının çekirdek kümesi + ortak cümle biçimi (`SKKarne.swift`
 CUMLE-BICIM) ile swiftc'de probe ile derlenir; girdi Server S-P08 kalıbının KENDİ uçtan uca çıktısıdır
 (`sk_p08_karne_fikstur.json`: gerçek USDⓈ-M perp mark mumları + funding → BellekTurMotoru · tasfiye kalıbı ·
 `tasfiyeKarnesi`); beklenen pilot `resultHTML(o, deep)` (P08-T004 :267-289) kuralının BAĞIMSIZ Python kâhini (EN,
 10 pozisyon) + ELLE yazılmış TR tablosu.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D  DAVRANIŞ (swiftc) — rozet LIQUIDATED/zarar · CLOSED/soluk · özet `LONG 50x · $100.00` · tasfiye dökümü pilot
     sırasıyla PRICE LOSS · EXIT FEE · 0.1% · MAINTENANCE LEFT · = MARGIN · OPEN FEE · 0.1% (hepsi zarar; fiyat kaybı +
     çıkış ücreti + kalan bakım = teminat, LKQGRXRH) · oyuncu kapanışında döküm YOK (GROSS · FEE genel tur bölümünde) ·
     BREAK-EVEN MOVE `±$d · p% · a ATR` · ATR AT OPEN · 1H (veri) · süre `SKM3Bicim.gecen` (cümle `sure` ile aynı) ·
     karne POSITIONS + IFLAS «Campaign over» · cümle EN/TR · eksik alan «—» · bilinmeyen kapanış → nil.
  K  KABLO — `SKKalipKarnesi` `case "P08"` → `SKP08Karnesi` · `varMi` P08 · `SKKarne` `tur.kalip == .tasfiye` →
     `SKP08SonKapanis` (ders `FEE`) · tasfiyede genel GROSS RESULT gizli (aynı sayı) · saf blok Foundation dışı tür
     taşımaz · ücret/kayıp işareti METNE eklenir (sayı çevrilmez: tekli eksi / `abs` / `magnitude` yok) · rozet
     (`rozetId`) yok (§4 S5).
  S  SÖZLÜK — dosyanın her `sk.train.*` / `sk.m3.*` anahtarı EN ve TR'de; yeni `sk.train.p08.karne.*` TR ≠ EN.
  R  SUNUCU — `kapanisAdimi` `sonuc` okunan alanları · `basaBas` {hareket, yuzde, atr} · `atr` {acilis, aralik} ·
     `tasfiyeKarnesi` {pozisyon, seferSonu, cumle} · `tasfiyeCumleleri` değer türleri (fiyat · yuzde · kat · sure · para).
  V1 VAKUM — kaynaklar okunur, bloklar bulunur, swiftc koşar, Server kökü çözülür; yoksa ÖLÇÜLEMEDİ (2).
Koşum: python3 tools/numbers/sk_p08_karne_guard.py · Mutasyon: `sk_p08_karne_mutasyon.py`.
"""
from __future__ import annotations

import json
import math
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

BURASI = Path(__file__).resolve().parent
sys.path.insert(0, str(BURASI.parent / "ortak"))
sys.path.insert(0, str(BURASI))
from sunucu_kok import ortak_kok  # noqa: E402
import sk_defter_sunum_534_guard as DEFTER  # noqa: E402  (aynı `SK_TRAIN_KOK`; çekirdek kümesi + kesim)

KOK = Path(os.environ.get("SK_TRAIN_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
TRAIN = UYG / "SK/Train"
KARNE8 = TRAIN / "SKP08Karnesi.swift"
KALIP_KARNE = TRAIN / "SKKalipKarnesi.swift"
KARNE = TRAIN / "SKKarne.swift"
PROBE = BURASI / "sk_p08_karne_probe.swift"
FIKSTUR = next(p for p in (KOK / "tools/numbers/sk_p08_karne_fikstur.json", BURASI / "sk_p08_karne_fikstur.json") if p.is_file())
STRINGS = {d: UYG / f"Localization/{d}.lproj/Localizable.strings" for d in ("en", "tr")}
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
YASALAR = ("D", "K", "S", "R", "V1")

# ── Pilot kâhini (EN): `usd` · `pctS` · `fmt` · `CK.kx` (P08-T004 :217-222) — Swift'ten BAĞIMSIZ.
def usd(p1x: int) -> str:
    v = p1x / 100
    return ("-" if p1x < 0 else "") + f"${abs(v):,.2f}"


def eksi(p1x: int) -> str:
    return usd(p1x) if p1x == 0 else "-" + usd(p1x)


def sure(ms: float) -> str:
    s = max(0, math.floor(ms / 1000))
    return f"{s // 3600}:{(s % 3600) // 60:02d}:{s % 60:02d}" if s >= 3600 else f"{s // 60}:{s % 60:02d}"


def kahin(s: dict) -> dict:
    tasfiye = s["kapanis"] == "tasfiye"
    sat = []
    if tasfiye:
        # X198: rol BASILAN değerden — «$0.00» soluk, öteki zarar.
        def r(p1x: int) -> str:
            return "soluk" if p1x == 0 else "zarar"
        sat += [["PRICE LOSS", usd(s["brutP1x"]), r(s["brutP1x"]), ""],
                ["EXIT FEE", eksi(s["cikisUcretiP1x"]) + " · 0.1%", r(s["cikisUcretiP1x"]), ""],
                ["MAINTENANCE LEFT", eksi(s["kalanBakimP1x"]), r(s["kalanBakimP1x"]), ""],
                ["= MARGIN", eksi(s["teminatP1x"]), r(s["teminatP1x"]), ""],
                ["OPEN FEE", eksi(s["acilisUcretiP1x"]) + " · 0.1%", r(s["acilisUcretiP1x"]), ""]]
    b = s["basaBas"]
    # Z1: pilot :285 ATR parçası `.veri` (ayrı alan); ekranda değere ` · ` ile eklenir.
    ek = f"{b['atr']:,.2f} ATR" if b["atr"] is not None else ""
    be = ("+" if s["yon"] == "long" else "-") + f"${b['hareket']:,.2f} · {b['yuzde']:.2f}%" + (f" · {ek}" if ek else "")
    sat += [["BREAK-EVEN MOVE", be, "metin", ek], ["ATR AT OPEN · 1H", f"${s['atr']['acilis']:,.2f}", "veri", ""]]
    return {"baslik": "LAST CLOSE", "sure": sure(s["sureMs"]),
            "rozet": ["LIQUIDATED", "zarar"] if tasfiye else ["CLOSED", "soluk"],
            "ozet": f"{s['yon'].upper()} {s['kaldirac']}x · {usd(s['teminatP1x'])}", "satirlar": sat}


# ── TR elle (vektör 0 `long-50x-100-tasfiye` · 3 `long-25x-250-kapat-kar`).
TR_ELLE = {
    0: {"sure": "15:35:59", "rozet": ["LİKİDE EDİLDİ", "zarar"], "ozet": "LONG 50x · $100,00", "satirlar": [
        ["FİYAT KAYBI", "-$80,32", "zarar", ""], ["ÇIKIŞ ÜCRETİ", "-$4,92 · %0,1", "zarar", ""], ["KALAN BAKIM", "-$14,76", "zarar", ""],
        ["= TEMİNAT", "-$100,00", "zarar", ""], ["AÇILIŞ ÜCRETİ", "-$5,00 · %0,1", "zarar", ""],
        ["BAŞA BAŞ HAREKETİ", "+$170,65 · %0,20 · 0,41 ATR", "metin", "0,41 ATR"], ["AÇILIŞTA ATR · 1SA", "$421,28", "veri", ""]],
        "cumle": ["Borsa $83.870,58 fiyatından kapattı.", "Açılışta çizgin %1,61 uzaktaydı.", "Bu, 3,3 saatlik aralıktı.",
                  "Fiyat onu 15:35:59 içinde geçti."], "karne": [["POZİSYON", "1", "metin", ""]]},
    3: {"sure": "1:30:00", "rozet": ["KAPANDI", "soluk"], "ozet": "LONG 25x · $250,00", "satirlar": [
        ["BAŞA BAŞ HAREKETİ", "+$167,10 · %0,20 · 0,37 ATR", "metin", "0,37 ATR"], ["AÇILIŞTA ATR · 1SA", "$451,82", "veri", ""]],
        "cumle": ["$83.800,80 fiyatından kapattın.", "+$12,59 ile kapattın.", "Çizgin en yakın anında 6,0 saatlik aralıktı."],
        "karne": [["POZİSYON", "1", "metin", ""]]},
}
EN_CUMLE = {0: ["Closed by the exchange at $83,870.58.", "At open your line was 1.61% away.", "That was 3.3 hourly ranges.",
                "Price crossed it in 15:35:59."],
            3: ["You closed at $83,800.80.", "Closed at +$12.59.", "Your line at its closest: 6.0 hourly ranges."]}


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"{p.name} okunamadı: {e}")
        return ""


def yorumsuz(t: str) -> str:
    return "\n".join(re.sub(r"(^|\s)//.*$", "", s) for s in t.splitlines())


def blok(k: str, ad: str) -> str | None:
    m = re.search(r"// " + ad + r":BAS\n(.*?)// " + ad + r":SON", k, re.S)
    return m.group(1) if m else None


def davranis(yasa: dict[str, list[str]], k8: str, ka: str) -> int:
    saf, bic = blok(k8, "P08-SAF"), blok(ka, "CUMLE-BICIM")
    if saf is None or bic is None:
        yasa["V1"].append("P08-SAF (SKP08Karnesi) ya da CUMLE-BICIM (SKKarne) bloğu yok")
        return 0
    if re.search(r"\b(Color|View|SwiftUI|CGFloat|AppLocale)\b", yorumsuz(saf)):
        yasa["K"].append("P08-SAF bloğu Foundation dışı tür taşıyor (Color/View/CGFloat/AppLocale)")
    kd: dict[str, list[str]] = {"V1": []}
    kesim = DEFTER.kesim_dosyasi(kd)
    if kesim is None:
        yasa["V1"] += kd["V1"]
        return 0
    with tempfile.TemporaryDirectory(prefix="sk-p08b-") as d:
        (Path(d) / "kesim.swift").write_text(kesim, encoding="utf-8")
        (Path(d) / "saf.swift").write_text("import Foundation\n" + saf + "\n" + bic, encoding="utf-8")
        cikti = Path(d) / "p"
        kaynaklar = [Path(d) / "kesim.swift", DEFTER.SUNUM, *DEFTER.CEKIRDEK, Path(d) / "saf.swift", PROBE]
        try:
            r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", *map(str, kaynaklar), "-o", str(cikti)],
                               capture_output=True, text=True, env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR}, timeout=600)
        except (OSError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc koşmadı: {e}")
            return 0
        if r.returncode != 0:
            hata = [l for l in r.stderr.splitlines() if "error:" in l] or [r.stderr[-400:]]
            yasa["D"].append("probe derlenmedi: " + " | ".join(h[-220:] for h in hata[:3]))
            return 0
        k = subprocess.run([str(cikti), str(FIKSTUR), str(STRINGS["en"]), str(STRINGS["tr"])], capture_output=True, text=True, timeout=60)
        if k.returncode != 0:
            yasa["D"].append("probe çöktü: " + k.stderr[-600:])
            return 0
        g = json.loads(k.stdout)
    f = json.loads(FIKSTUR.read_text(encoding="utf-8"))
    vaka = 0

    def esit(ad: str, bek, ger) -> None:
        nonlocal vaka
        vaka += 1
        if bek != ger:
            yasa["D"].append(f"{ad}: beklenen {bek!r} · gerçek {ger!r}"[:500])

    tekil = f["tekil"]
    if len(g["tekil_en"]) != len(tekil) or len(tekil) < 10:
        yasa["D"].append(f"{len(tekil)} pozisyon (≥ 10) · probe {len(g['tekil_en'])}")
        return vaka
    turler = set()
    for i, (v, x) in enumerate(zip(tekil, g["tekil_en"])):
        s = v["sonuc"]
        turler.add(s["kapanis"])
        if x is None:
            yasa["D"].append(f"{v['ad']}: sunum nil")
            continue
        b = kahin(s)
        for alan in ("baslik", "sure", "rozet", "ozet", "satirlar"):
            esit(f"{v['ad']} EN {alan}", b[alan], x[alan])
        if s["kapanis"] == "tasfiye":
            # Pilot kanıtı (LKQGRXRH): fiyat kaybı + çıkış ücreti + kalan bakım = teminat (defter cent'i).
            esit(f"{v['ad']} döküm toplamı = teminat", s["teminatP1x"], -s["brutP1x"] + s["cikisUcretiP1x"] + s["kalanBakimP1x"])
        esit(f"{v['ad']} EN karne", [["POSITIONS", "1", "metin", ""]] + ([["Campaign over", "", "zarar", ""]] if s.get("seferSonu") == "IFLAS" else []), x["karne"])
    esit("vektörler iki kapanış türünü kapsar", {"tasfiye", "oyuncu"}, turler)
    for i, bek in EN_CUMLE.items():
        esit(f"{tekil[i]['ad']} EN cümle", bek, g["tekil_en"][i]["cumle"])
    for i, bek in TR_ELLE.items():
        x = g["tekil_tr"][i]
        for alan in ("sure", "rozet", "ozet", "satirlar", "cumle", "karne"):
            esit(f"{tekil[i]['ad']} TR {alan}", bek[alan], x[alan])
    esit("iflas karnesi EN (gerçek zincir, IFLAS)", [["POSITIONS", "5", "metin", ""], ["Campaign over", "", "zarar", ""]], g["iflas_en"])
    esit("iflas karnesi TR", [["POZİSYON", "5", "metin", ""], ["Sefer bitti", "", "zarar", ""]], g["iflas_tr"])
    esit("iflas zinciri sefer durumu", "IFLAS", f["iflasSeferDurum"])
    esit("eksik alanlar «—» (oran yok, sayı yok)", {"sure": "—", "ozet": "— — · —",
         "satirlar": [["BREAK-EVEN MOVE", "—", "metin", ""], ["ATR AT OPEN · —", "—", "veri", ""]]}, g["eksik_en"])
    esit("bilinmeyen kapanış → nil", True, g["bilinmeyen_en"])
    # X198 · tasfiye dökümü rolü BASILAN değerden: «$0.00» (kalan bakım/ücret sıfır) soluk · alan yok «—» soluk.
    esit("X198 sıfır döküm satırı soluk", [["PRICE LOSS", "-$90.00", "zarar", ""], ["EXIT FEE", "$0.00 · 0.1%", "soluk", ""],
         ["MAINTENANCE LEFT", "$0.00", "soluk", ""], ["= MARGIN", "-$90.00", "zarar", ""], ["OPEN FEE", "$0.00 · 0.1%", "soluk", ""]],
         g["sifirTasfiye_en"])
    esit("X198 eksik döküm alanı «—» soluk", [[e, "—", "soluk", ""] for e in ("PRICE LOSS", "EXIT FEE", "MAINTENANCE LEFT", "= MARGIN", "OPEN FEE")],
         g["eksikTasfiye_en"])
    return vaka


def kablo(yasa: dict[str, list[str]], k8: str, kk: str, ka: str) -> None:
    kkk, kak, k8k = yorumsuz(kk), yorumsuz(ka), yorumsuz(k8)
    if not re.search(r'case "P08":\s*SKP08Karnesi\(karne: karne\)', kkk):
        yasa["K"].append('SKKalipKarnesi `case "P08"` → SKP08Karnesi(karne:) yok')
    if not re.search(r'static func varMi\(_ dersId: String\) -> Bool \{ \[[^\]]*"P08"[^\]]*\]\.contains\(dersId\) \}', kkk):
        yasa["K"].append("SKKalipKarnesi.varMi P08 taşımıyor (karne bölümü çizilmez)")
    if not re.search(r'if tur\.kalip == \.tasfiye \{\s*SKP08SonKapanis\(tur: tur, ucretOrani: ders\?\.sabitler\["FEE"\]\?\.deger\.sayi\)', kak):
        yasa["K"].append("SKKarne tur bölümünde `tur.kalip == .tasfiye` → SKP08SonKapanis (ders FEE) yok")
    if not re.search(r'if tur\.sonuc\?\["kapanis"\]\?\.metinDegeri != "tasfiye" \{\s*SKKarneSatiri\(etiket: SKUcretSatiri\.etiket\(oran: ucretOrani\)', kak):   # X261 S18 çapası
        yasa["K"].append("tasfiyede genel FEE toplamı gizlenmiyor (kartın EXIT/OPEN FEE'sinin altında üçüncü ücret satırı, d1 Z2)")
    k8g = k8k[k8k.find("struct SKP08SonKapanis"):]
    if "+ Text(verbatim: ek).foregroundColor(Self.renk(.veri)))" not in k8g:
        yasa["K"].append("BAŞA BAŞ ATR parçası veri rolünde çizilmiyor (d1 Z1, pilot :285)")
    if 'if let brut = tur.sonuc?.p1x("brutP1x"), tur.sonuc?["kapanis"]?.metinDegeri != "tasfiye" {' not in kak:
        yasa["K"].append("tasfiyede genel GROSS RESULT gizlenmiyor (PRICE LOSS ile aynı sayı iki kez)")
    saf = yorumsuz(blok(k8, "P08-SAF") or "")
    if re.search(r"\babs\(|\.magnitude\b|[(=,:?]\s*-\s*[\w$(]", re.sub(r'"(?:[^"\\\n]|\\.)*"', '""', saf)):
        yasa["K"].append("saf blokta sayı çevriliyor (tekli eksi / abs / magnitude) — işaret yalnız metne eklenir")
    if 'return SKSanalDolar.yon(usd) == 0 ? m : "-" + m' not in saf:
        yasa["K"].append("`eksi` işareti metne eklemiyor (P06 emsali)")
    if "rozetId" in k8k:
        yasa["K"].append("SKP08Karnesi rozet (`rozetId`) çiziyor (§4 S5)")


def strings(p: Path) -> dict[str, str]:
    return dict(re.findall(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', p.read_text(encoding="utf-8"), re.M))


def sozluk(yasa: dict[str, list[str]], k8: str) -> int:
    en, tr = strings(STRINGS["en"]), strings(STRINGS["tr"])
    anahtarlar = set(re.findall(r'"((?:sk\.train|sk\.m3)\.[A-Za-z0-9.]+)"', k8))
    for a in sorted(anahtarlar):
        if a not in en or a not in tr:
            yasa["S"].append(f"{a} EN/TR'de yok")
        elif a.startswith("sk.train.p08.karne.") and en[a] == tr[a]:
            yasa["S"].append(f"{a} TR = EN («{en[a]}»)")
    return len(anahtarlar)


def sunucu(yasa: dict[str, list[str]]) -> None:
    kok = ortak_kok()
    if kok is None:
        yasa["V1"].append("Server kökü çözülmedi")
        return
    tf = oku(kok / "src/features/sk-train/kalip/tasfiye.ts", yasa)
    kay = oku(kok / "src/features/sk-train/kalip.kayit.ts", yasa)
    cum = oku(kok / "src/features/sk-train/sonuc.cumlesi.ts", yasa)
    if not (tf and kay and cum):
        return
    ka = re.search(r"function kapanisAdimi\(.*?\n\}", tf, re.S)
    ks = ka.group(0) if ka else ""
    for a in ("kapanis:", "yon: d.yon", "kaldirac: d.kaldirac", "teminatP1x,", "brutP1x,", "acilisUcretiP1x:", "cikisUcretiP1x,",
              "kalanBakimP1x:", "basaBas: basaBas(", "atr: { acilis: d.atrAcilis", "aralik: metinSabiti(sabitler, 'ATR_ARALIK')", "sureMs:"):
        if a not in ks:
            yasa["R"].append(f"kapanisAdimi sonuc `{a}` yok")
    if "return { fiyat: x, hareket: d, yuzde: (d / giris) * 100, atr: atr ? d / atr : null }" not in tf:
        yasa["R"].append("basaBas {fiyat, hareket, yuzde, atr} değil")
    tk = re.search(r"export function tasfiyeKarnesi\(.*?\n\}", kay, re.S)
    tks = tk.group(0) if tk else ""
    for a in ("pozisyon: kapanan.length", "seferSonu: son.seferSonu ?? null", "cumle: acik ? null : tasfiyeCumleleri("):
        if a not in tks:
            yasa["R"].append(f"tasfiyeKarnesi `{a}` yok")
    tc = re.search(r"export function tasfiyeCumleleri\(.*?\n\}", cum, re.S)
    tcs = tc.group(0) if tc else ""
    for a in ("d('fiyat', r.cikis, 2)", "d('yuzde', r.acilisMesafesi.pct, 2)", "d('sure', r.sureMs, 0)", "para(r.netP1x)"):
        if a not in tcs:
            yasa["R"].append(f"tasfiyeCumleleri değer `{a}` yok")
    if "const atrDegeri = (a: number | null): CumleDegeri => d('kat', a, a !== null && a >= 100 ? 0 : 1);" not in cum:
        yasa["R"].append("tasfiye ATR değeri `kat` (≥ 100 → 0, altı 1 hane) değil")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    k8, kk, ka = (oku(p, yasa) for p in (KARNE8, KALIP_KARNE, KARNE))
    vaka = davranis(yasa, k8, ka) if k8 and ka else 0
    kablo(yasa, k8, kk, ka)
    n = sozluk(yasa, k8)
    sunucu(yasa)
    if yasa["V1"]:
        print("⚪ sk_p08_karne ÖLÇÜLEMEDİ:\n  " + "\n  ".join(yasa["V1"]))
        return 2
    kirmizi = [f"{y}: {m}" for y in YASALAR for m in yasa[y]]
    if kirmizi:
        print("🔴 sk_p08_karne:\n  " + "\n  ".join(kirmizi[:40]) + (f"\n  … +{len(kirmizi) - 40}" if len(kirmizi) > 40 else ""))
        return 1
    print(f"✅ sk_p08_karne: D swiftc {vaka} vaka (pilot kâhini EN 10 pozisyon · TR elle · iflas zinciri) · K kablo · S {n} anahtar · R Server S-P08")
    return 0


if __name__ == "__main__":
    sys.exit(main())

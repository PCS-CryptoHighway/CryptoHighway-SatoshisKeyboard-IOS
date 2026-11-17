#!/usr/bin/env python3
"""X404 · SK·AI komutunda yazılan miktarın ondalık ayracı (2026-11-17, iOS onarım ajanı)
· mutasyon: x404_ajan_ondalik_mutasyon.py

BULGU (26. denetim, DENETIM-TUR26-X394 § A.2 «YENİ»): `SKAjanKomut.swift:62-63` `sayi()` virgülü SİLİYORDU
(binlik sayıyordu). «swap 1,5 sol to usdc» → miktar 15: TR oyuncu virgülle yazınca on kat para. Aynı tür
`SKAjan.swift` `sayi` (tp · sl · trail · marj · kaldıraç) ve `fiyatOku` (koşul fiyatı): ikisi de virgülü atıyordu.
KURAL (tek kaynak `SKAjanKomut.miktarOku`, X386 emsali «1,5» ve «1.5» aynı değer):
  iki ayraç birlikte → sondaki ondalık, öteki binlik (gruplar üçlü) · aynı ayraç ≥2 → binlik (üçlü) ·
  tek nokta → ondalık · tek virgül + 3 hane DEĞİL → ondalık · tek virgül + tam 3 hane («1,500») → uygulama
  dili (KARAR 52 b, `SKParaDili`): EN binlik 1500 (bugünkü kural, prototip `parseRealTx`) · TR ondalık 1,5.

  K1 KÖK — ajan ayrıştırıcılarında (`SKAjanKomut.swift`, `SKAjan.swift`) virgülü silen kod yok
     (`replacingOccurrences(of: ",", with: "")` ya da silme listesinde `","`).
  K2 TEK KURAL — `SKAjanKomut.sayi`, `SKAjan.sayi`, `SKAjan.fiyatOku` sayıyı `miktarOku(…, dil:)` ile okur;
     `Double(` ile doğrudan değil.
  K3 DİL — `takasAyristir(_:dil:)`; `SKAjanBaglam.dil` varsayılansız; `SKAjan.komut` her ayrıştırıcıya `b.dil`
     verir; uygulamadaki tek kurucu (`SKAjanDurumu`) `dil: AppLocale.paraDili` (cihaz bölgesi değil).
  P  swiftc (gerçek `SK/Cekirdek` + kanonik geçit): `miktarOku` EN + TR 13 girdi · `takasAyristir` 4 cümle ·
     `SKAjan.komut` TR 4 cümle (tp · marj · koşul · gerçek takas) — VAKA sayısı tam olmalı.
  V  ÖLÇÜLEBİLİRLİK — dosyalar okunur, swiftc koşar, `SKAjanKomut` / `SKAjan` gövdeleri bulunur; değilse 🔴.

Kök: `SK_X404_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import hashlib
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X404_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
CEKIRDEK = UYG / "SK/Cekirdek"
KOMUT = CEKIRDEK / "SKAjanKomut.swift"
AJAN = CEKIRDEK / "SKAjan.swift"
DURUM = UYG / "SK/Terminal/SKAjanDurumu.swift"
EK = [UYG / "Extensions&Enums/SymbolFormatting.swift", UYG / "Utils/BuyukHarf.swift"]
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

PROBE = r'''
import Foundation
func g(_ v: Double?) -> String { v.map { "\($0)" } ?? "nil" }
func vaka(_ ad: String, _ s: String, _ b: String) { print(s == b ? "OK \(ad)" : "FAIL \(ad): «\(s)» ≠ «\(b)»") }
@main enum X404Probe { static func main() {
  // (girdi, EN, TR)
  let tablo: [(String, String, String)] = [
    ("1,5", "1.5", "1.5"), ("1.5", "1.5", "1.5"), ("1,500", "1500.0", "1.5"), ("0,05", "0.05", "0.05"),
    ("15", "15.0", "15.0"), ("1.500", "1.5", "1.5"), ("1,250.5", "1250.5", "1250.5"),
    ("1.250,5", "1250.5", "1250.5"), ("1,250,000", "1250000.0", "1250000.0"), ("0,500", "0.5", "0.5"),
    ("1,2,3", "nil", "nil"), ("1.", "nil", "nil"), ("1,250.5.0", "nil", "nil"),
  ]
  for (girdi, en, tr) in tablo {
    vaka("miktarOku EN «\(girdi)»", g(SKAjanKomut.miktarOku(girdi, dil: .en)), en)
    vaka("miktarOku TR «\(girdi)»", g(SKAjanKomut.miktarOku(girdi, dil: .tr)), tr)
  }
  let tx: [(String, SKParaDili, String)] = [
    ("swap 1,5 sol to usdc", .tr, "1.5"), ("swap 1,5 sol to usdc", .en, "1.5"),
    ("swap $1,250.5 usdc for keys", .en, "1250.5"), ("sell 0,05 sol", .tr, "0.05"),
  ]
  for (c, d, b) in tx { vaka("takasAyristir \(d) «\(c)»", g(SKAjanKomut.takasAyristir(c, dil: d)?.miktar), b) }
  let bg = SKAjanBaglam(kaldirac: 2, klavyeAdi: nil, kademe: .paragon, mod: .fun, sembol: "BTC",
                        fiyatlar: ["BTC": 84_000, "SOL": 200], izlenen: ["SOL"], dil: .tr)
  func eylem(_ t: String) -> SKAjanEylem? { SKAjan.komut(t, bg).eylem }
  if case .tetikler(let tp, _, _)? = eylem("tp 1,5") { vaka("komut TR «tp 1,5»", g(tp), "1.5") } else { vaka("komut TR «tp 1,5»", "eylem yok", "1.5") }
  if case .onDoldur(_, _, let m)? = eylem("long sol 1,5") { vaka("komut TR «long sol 1,5»", g(m), "1.5") } else { vaka("komut TR «long sol 1,5»", "eylem yok", "1.5") }
  if case .kosul(let k)? = eylem("alert sol above 82,5") { vaka("komut TR «alert sol above 82,5»", g(k.fiyat), "82.5") } else { vaka("komut TR «alert sol above 82,5»", "eylem yok", "82.5") }
  if case .gercekTakas(let t)? = eylem("swap 1,5 sol to usdc on jupiter") { vaka("komut TR gerçek takas «1,5»", g(t.miktar), "1.5") } else { vaka("komut TR gerçek takas «1,5»", "eylem yok", "1.5") }
}}
'''
VAKA = 13 * 2 + 4 + 4


def kodsuz(s: str) -> str:
    out = []
    for l in s.split("\n"):
        if l.strip().startswith("//"):
            continue
        i = l.find("//")
        if i >= 0 and l[:i].count('"') % 2 == 0:
            l = l[:i]
        out.append(l)
    return "\n".join(out)


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V"].append(f"okunamadı: {p.name} ({e})")
        return ""


def govde(s: str, imza: str) -> str:
    """`imza` ile başlayan işlevin gövdesi (süslü parantez dengesi)."""
    i = s.find(imza)
    if i < 0:
        return ""
    j = s.find("{", i)
    if j < 0:
        return ""
    d = 0
    for k in range(j, len(s)):
        d += {"{": 1, "}": -1}.get(s[k], 0)
        if d == 0:
            return s[i:k + 1]
    return ""


def yurut(yasa: dict[str, list[str]]) -> int:
    kaynaklar = sorted(CEKIRDEK.glob("*.swift")) + EK
    eksik = [p.name for p in kaynaklar if not p.is_file()]
    if eksik or len(kaynaklar) < 20:
        yasa["V"].append(f"çekirdek eksik ({len(kaynaklar)} dosya; yok: {eksik})")
        return 0
    swiftc = ["xcrun", "swiftc"]
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    ozet = hashlib.sha256(PROBE.encode())
    for k in kaynaklar:
        ozet.update(k.read_bytes())
    try:
        ozet.update(subprocess.run([*swiftc, "--version"], env=env, capture_output=True, text=True, timeout=60).stdout.encode())
    except (FileNotFoundError, subprocess.TimeoutExpired) as e:
        yasa["V"].append(f"swiftc koşulamadı: {e}")
        return 0
    # Önbellek DERLEMEYİ atlar, DENETİMİ değil: anahtar bütün kaynakların özeti; ikili her koşuda çalışır.
    ikili = Path(tempfile.gettempdir()) / f"sk-x404-{ozet.hexdigest()[:16]}"
    if not ikili.is_file():
        with tempfile.TemporaryDirectory(prefix="x404-") as t:
            src = Path(t) / "probe.swift"
            src.write_text(PROBE, encoding="utf-8")
            try:
                d = subprocess.run([*swiftc, "-parse-as-library", *map(str, kaynaklar), str(src), "-o", str(Path(t) / "p")],
                                   env=env, capture_output=True, text=True, timeout=900)
            except (FileNotFoundError, subprocess.TimeoutExpired) as e:
                yasa["V"].append(f"swiftc koşulamadı: {e}")
                return 0
            if d.returncode != 0:
                hata = [x for x in d.stderr.splitlines() if "error:" in x][:1] or d.stderr.strip().splitlines()[-1:]
                yasa["P"].append(f"swiftc derlenmedi: {hata[0][:200] if hata else ''}")
                return 0
            for eski in Path(tempfile.gettempdir()).glob("sk-x404-*"):
                try:
                    eski.unlink()
                except OSError:
                    pass
            shutil.copy2(Path(t) / "p", ikili)
            ikili.chmod(0o755)
    try:
        k = subprocess.run([str(ikili)], capture_output=True, text=True, timeout=60)
    except (OSError, subprocess.TimeoutExpired) as e:
        yasa["V"].append(f"probe koşulamadı: {e}")
        return 0
    satir = k.stdout.splitlines()
    ok = [x for x in satir if x.startswith("OK ")]
    yasa["P"].extend(x for x in satir if not x.startswith("OK "))
    if k.returncode != 0:
        yasa["P"].append(f"probe çıkış kodu {k.returncode}")
    if len(ok) != VAKA and not yasa["P"]:
        yasa["V"].append(f"vakalar eksik ({len(ok)}/{VAKA})")
    return len(ok)


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("K1", "K2", "K3", "P", "V")}
    komut = kodsuz(oku(KOMUT, yasa))
    ajan = kodsuz(oku(AJAN, yasa))
    durum = kodsuz(oku(DURUM, yasa))
    k_sayi = govde(komut, "private static func sayi(")
    a_sayi = govde(ajan, "static func sayi(")
    a_fiyat = govde(ajan, "static func fiyatOku(")
    a_komut = govde(ajan, "public static func komut(")
    a_kosul = govde(ajan, "static func kosulCevabi(")
    for ad, g in (("SKAjanKomut.sayi", k_sayi), ("SKAjan.sayi", a_sayi), ("SKAjan.fiyatOku", a_fiyat),
                  ("SKAjan.komut", a_komut), ("SKAjan.kosulCevabi", a_kosul),
                  ("SKAjanKomut.miktarOku", govde(komut, "static func miktarOku("))):
        if not g:
            yasa["V"].append(f"{ad} gövdesi bulunamadı (nöbet neyi sınıyor?)")
    for ad, s in (("SKAjanKomut.swift", komut), ("SKAjan.swift", ajan)):
        for i, l in enumerate(s.split("\n"), 1):
            if re.search(r'replacingOccurrences\(of:\s*",",\s*with:\s*""\)', l) or re.search(r'for c in \[[^\]]*","', l):
                yasa["K1"].append(f"{ad}:{i} virgül siliniyor (binlik sayılıyor): {l.strip()[:90]}")
    for ad, g in (("SKAjanKomut.sayi", k_sayi), ("SKAjan.sayi", a_sayi), ("SKAjan.fiyatOku", a_fiyat)):
        if g and not re.search(r"miktarOku\([^\n]*dil: dil\)", g):
            yasa["K2"].append(f"{ad}: sayı `miktarOku(…, dil: dil)` ile okunmuyor")
        if g and re.search(r"\bDouble\(", g):
            yasa["K2"].append(f"{ad}: `Double(` ile doğrudan ayrıştırma (kural atlanıyor)")
    if not re.search(r"public static func takasAyristir\(_ metin: String, dil: SKParaDili\)", komut):
        yasa["K3"].append("SKAjanKomut.takasAyristir dili almıyor (`dil: SKParaDili`, varsayılansız)")
    if len(re.findall(r"let miktar = sayi\(g\[1\], dil: dil\)", komut)) != 3:
        yasa["K3"].append("takasAyristir: swap / buy / sell üç dalı da `sayi(g[1], dil: dil)` değil")
    if not re.search(r"public var dil: SKParaDili\s*\n", ajan) or re.search(r"\bdil: SKParaDili\s*=", ajan):
        yasa["K3"].append("SKAjanBaglam.dil yok ya da varsayılanlı (her çağıran dilini yazar)")
    if a_komut:
        if "SKAjanKomut.takasAyristir(text, dil: b.dil)" not in a_komut:
            yasa["K3"].append("SKAjan.komut: gerçek takas `takasAyristir(text, dil: b.dil)` değil")
        n = len(re.findall(r"\bsayi\([^\n]*?dil: b\.dil\)", a_komut))
        ciplak = re.findall(r"\bsayi\((?![^\n]*dil:)[^\n]*", a_komut)
        if n < 4 or ciplak:
            yasa["K3"].append(f"SKAjan.komut: `sayi(…, dil: b.dil)` {n} yerde (≥4: tp · marj seçimi · marj · kaldıraç); dilsiz: {ciplak[:1]}")
    if a_kosul and "fiyatOku($0, dil: b.dil)" not in a_kosul:
        yasa["K3"].append("SKAjan.kosulCevabi: koşul fiyatı `fiyatOku($0, dil: b.dil)` değil")
    kurucu = [f for f in UYG.rglob("*.swift") if "SKAjanBaglam(" in kodsuz(f.read_text(encoding="utf-8")) and f != AJAN]
    if [f.name for f in kurucu] != ["SKAjanDurumu.swift"]:
        yasa["K3"].append(f"SKAjanBaglam kurucusu beklenmedik yerde: {[f.name for f in kurucu]}")
    if durum and not re.search(r"SKAjanBaglam\((?:(?!SKAjan\.komut).)*?dil: AppLocale\.paraDili\)\s*\n\s*let c = SKAjan\.komut\(temiz, b\)", durum, re.S):
        yasa["K3"].append("SKAjanDurumu: bağlamın dili `AppLocale.paraDili` değil (uygulama dili, KARAR 52 b)")
    vaka = yurut(yasa)
    kirmizi = [f"{k} · {m}" for k, v in yasa.items() for m in v]
    if kirmizi:
        for m in kirmizi:
            print("  🔴", m)
        print(f"🔴 x404_ajan_ondalik: {len(kirmizi)} ihlal")
        return 1
    print(f"✅ x404_ajan_ondalik: K1 virgül silen 0 · K2 üç ayrıştırıcı tek kural · K3 dil bağlamdan (AppLocale.paraDili) · "
          f"P swiftc {vaka}/{VAKA} vaka (EN+TR «1,5» «1.5» «1,500» «0,05» «15» …)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

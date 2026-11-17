#!/usr/bin/env python3
"""X404 · oyuncunun yazdığı miktarın tek kuralı + belirsiz girdiden istek çıkmaz (2026-11-17, iOS onarım ajanı)
· mutasyon: x404_ajan_ondalik_mutasyon.py

BULGU (26. denetim X394 § A.2 «YENİ»): `SKAjanKomut.swift:62-63` `sayi()` virgülü SİLİYORDU: «swap 1,5 sol to usdc»
→ 15. Aynı tür `SKAjan` `sayi` (tp · sl · trail · marj · kaldıraç) + `fiyatOku` (koşul). 28. denetim B1: Terminal
formu `SKTerminalDurumu.sayi` aynı rolde İKİNCİ kural (son virgül ondalık: EN `10,000` → 10, `1,250,000` → 1250).
KARAR (B) (28. denetim soru 5; AI Automation «Retell Agents» 690–720 sn + Strategic Marketing FORCE SUCCESS 70–145 sn):
tek ayraç + ardından tam 3 hane (`1,500` · `1.500`) iki dilde BELİRSİZ → istek çıkmaz, yeniden sorulur.

  K1 KÖK — `SKAjanKomut.swift` · `SKAjan.swift` · `SKTerminalDurumu.swift`'te virgülü silen kod yok.
  K2 TEK KURAL — `SKAjanKomut.sayi`, `SKAjan.sayiOkuma`, `SKAjan.fiyatOkuma`, `SKTerminalDurumu.okuma` sayıyı
     `SKAjanKomut.miktarOkuma` ile okur; gövdelerinde `Double(` yok. Ayrıştırıcıda dil parametresi yok (kural dilsiz).
  K3 BELİRSİZ — marj yolu belirsiz ya da okunamayan sayıda `SKAjanCevap(.marjSayiIste)` → `sk.ajan.tetikSayiIste`
     «long sol» «250» (Onay 296 kalem 1 (a) + Ş1; ön dolum yok), koşul yolu `.kosulPiyasaFiyatIste`;
     form (Onay 296 Ş2): dolu ama okunamayan teminat ve TP/SL/TRAIL → `.sayiOkunamadi` bandı (`teminatYok` yalnız
     boş / 0), pozisyon kartı okunamayan alanla istek atmaz (`satir = .sayiOkunamadi`); `.sayiOkunamadi` →
     `sk.terminal.hata.sayi`, Localizable EN `c5fdbe99337f` · TR `5b9311ecc38a` (Server aynası);
     form açılışı okunamayan tetikle gitmez; `girdiMetni` belirsiz biçim yazmaz (dolgu).
  P  swiftc (gerçek `SK/Cekirdek` + formun üç işlevinin kaynaktan kesilmiş kopyası): okuma tablosu · takas ·
     `SKAjan.komut` (tp · marj · kaldıraç · koşul · gerçek takas; değer ve belirsiz) · form + `girdiMetni` gidiş-dönüş.
  E  PROTOTİP EŞLİĞİ (`agent.ts` `parseRealTx`, node ile KOŞULUR): AYNI listesi prototiple birebir; ISTISNA listesi
     (DURUM «açık istisnalar», KARAR ile sapma) prototipten FARKLI olmalı — fark kapanırsa istisna bayat (🔴).
  V  ÖLÇÜLEBİLİRLİK — dosyalar · gövdeler · swiftc · node · prototip; değilse 🔴. VAKA sayısı tam olmalı.

Kök: `SK_X404_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import hashlib
import json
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
FORM = UYG / "SK/Terminal/SKTerminalDurumu.swift"
EMIR = UYG / "SK/Terminal/SKEmirPaneli.swift"
POZ = UYG / "SK/Terminal/SKPozisyonPaneli.swift"
SERVIS = UYG / "SK/Terminal/SKTerminalServisi.swift"
AJAN_DURUM = UYG / "SK/Terminal/SKAjanDurumu.swift"
LZ = {"EN": (UYG / "Localization/en.lproj/Localizable.strings", "c5fdbe99337f"),
      "TR": (UYG / "Localization/tr.lproj/Localizable.strings", "5b9311ecc38a")}
EK = [UYG / "Extensions&Enums/SymbolFormatting.swift", UYG / "Utils/BuyukHarf.swift"]
PROTOTIP = KOK / "tools/numbers/x404_prototip_takas.mjs"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

# (girdi, beklenen okuma) — dilden bağımsız.
OKUMA = [
    ("1,5", "1.5"), ("1.5", "1.5"), ("1,500", "belirsiz"), ("1.500", "belirsiz"), ("0,05", "0.05"), ("15", "15.0"),
    ("10,000", "belirsiz"), ("187.125", "belirsiz"), ("12,50", "12.5"), ("0,500", "0.5"), ("1234,567", "1234.567"),
    ("1,250.5", "1250.5"), ("1.250,5", "1250.5"), ("1,250,000", "1250000.0"), ("1.250.000", "1250000.0"),
    ("1,2,3", "gecersiz"), ("1.", "gecersiz"), ("1,250.5.0", "gecersiz"), ("", "gecersiz"),
]
# Prototiple BİREBİR kalan takas cümleleri.
AYNI = ["swap 2 sol to usdc", "swap 1.5 sol to usdc", "sell 0.05 sol", "buy 2.5 sol",
        "swap $1,250.5 usdc for keys", "swap 1,250,000 usdc for keys", "swap 1.25 sol to jup"]
# KARAR ile sapma (DURUM açık istisnalar · X404): prototip virgülü siler.
ISTISNA = {
    "swap 1,5 sol to usdc": "1.5",        # prototip 15
    "sell 0,05 sol": "0.05",              # prototip 5
    "swap 1,500 sol to usdc": "nil",      # prototip 1500 — (B) belirsiz
    "swap 1.500 sol to usdc": "nil",      # prototip 1.5 — (B) belirsiz
    "swap 1.250,5 usdc for keys": "1250.5",  # prototip 1.2505
}
KOMUT_VAKA = 13
FORM_VAKA = 5 + 12 + 4


def swift_dizi(xs: list[str]) -> str:
    return "[" + ", ".join(json.dumps(x, ensure_ascii=False) for x in xs) + "]"


def probe(form_kopya: str) -> str:
    okuma = ", ".join(f"({json.dumps(g, ensure_ascii=False)}, {json.dumps(b)})" for g, b in OKUMA)
    return r'''
import Foundation
func g(_ v: Double?) -> String { v.map { "\($0)" } ?? "nil" }
func o(_ x: SKMiktarOkuma) -> String {
  switch x { case .deger(let v): return "\(v)"; case .belirsiz: return "belirsiz"; case .gecersiz: return "gecersiz" }
}
func vaka(_ ad: String, _ s: String, _ b: String) { print(s == b ? "OK \(ad)" : "FAIL \(ad): «\(s)» ≠ «\(b)»") }
enum SKTerminalDurumuKopya {
''' + form_kopya + r'''
}
@main enum X404Probe { static func main() {
  for (girdi, b) in [''' + okuma + r'''] as [(String, String)] { vaka("okuma «\(girdi)»", o(SKAjanKomut.miktarOkuma(girdi)), b) }
  for t in ''' + swift_dizi(AYNI + list(ISTISNA)) + r''' { print("TX\t\(t)\t\(g(SKAjanKomut.takasAyristir(t)?.miktar))") }
  let bg = SKAjanBaglam(kaldirac: 2, klavyeAdi: nil, kademe: .paragon, mod: .fun, sembol: "BTC",
                        fiyatlar: ["BTC": 84_000, "SOL": 200], izlenen: ["SOL"])
  func c(_ t: String) -> SKAjanCevap { SKAjan.komut(t, bg) }
  func k(_ ad: String, _ t: String, _ b: String, _ f: (SKAjanCevap) -> String) { vaka("komut «\(t)» \(ad)", f(c(t)), b) }
  k("tp", "tp 1,5", "1.5") { if case .tetikler(let tp, _, _)? = $0.eylem { return g(tp) }; return "eylem yok" }
  k("belirsiz tp yeniden sorar", "tp 1,500", "evet") { $0.eylem == nil && $0.soz == .tetikSayiIste(alan: "tp") ? "evet" : "\($0.soz)" }
  k("marj", "long sol 1,5", "1.5") { if case .onDoldur(_, _, let m)? = $0.eylem { return g(m) }; return "eylem yok" }
  k("marj binlik", "long sol 1,250,000", "1250000.0") { if case .onDoldur(_, _, let m)? = $0.eylem { return g(m) }; return "eylem yok" }
  k("belirsiz marj sorar", "long sol 1,500", "evet") { $0.eylem == nil && $0.soz == .marjSayiIste ? "evet" : "\($0.soz)" }
  k("belirsiz marj (nokta) sorar", "long sol 1.500", "evet") { $0.eylem == nil && $0.soz == .marjSayiIste ? "evet" : "\($0.soz)" }
  k("okunamayan marj sorar (Ş1)", "long sol 1,2,3", "evet") { $0.eylem == nil && $0.soz == .marjSayiIste ? "evet" : "\($0.soz)" }
  k("okunamayan tp sorar", "tp 1,2,3", "evet") { $0.eylem == nil && $0.soz == .tetikSayiIste(alan: "tp") ? "evet" : "\($0.soz)" }
  k("belirsiz kaldıraç notu yok", "long sol 250 2.500x", "250.0 · not yok") {
    if case .emirHazir(_, _, let m, let n) = $0.soz { return "\(g(m)) · \(n == nil ? "not yok" : "not var")" }; return "\($0.soz)" }
  k("koşul", "alert sol above 82,5", "82.5") { if case .kosul(let x)? = $0.eylem { return g(x.fiyat) }; return "eylem yok" }
  k("belirsiz koşul yeniden sorar", "alert sol above 82,500", "evet") { $0.eylem == nil && $0.soz == .kosulPiyasaFiyatIste ? "evet" : "\($0.soz)" }
  k("gerçek takas", "swap 1,5 sol to usdc on jupiter", "1.5") { if case .gercekTakas(let x)? = $0.eylem { return g(x.miktar) }; return "eylem yok" }
  k("belirsiz takas yeniden sorar", "swap 1,500 sol to usdc on jupiter", "evet") { $0.eylem == nil && $0.soz == .gercekTakasSoyle ? "evet" : "\($0.soz)" }
  for (t, b) in [("10,000", "nil"), ("1,250,000", "1250000.0"), ("1 250,5", "1250.5"), ("1,5", "1.5"), ("1.500", "nil")] {
    vaka("form «\(t)»", g(SKTerminalDurumuKopya.sayi(t)), b)
  }
  // Onay 296 Ş2 form bandı: yazılı ama okunamayan alan varken açılış / tetik isteği yok.
  for (m, b) in [(["", "95,000"], "false"), (["95000", ""], "true"), (["1,2,3"], "false"), (["  ", "0"], "true")] as [([String], String)] {
    vaka("form bandı okunur(\(m))", "\(SKTerminalDurumuKopya.okunur(m))", b)
  }
  for v in [187.125, 1.5, 1500, 0.125, 12.345, 82000.5] {
    for d in [SKParaDili.en, .tr] {
      let m = SKTerminalDurumuKopya.girdiMetni(v, dil: d)
      vaka("girdiMetni \(v) \(d) «\(m)» geri okunur", g(SKTerminalDurumuKopya.sayi(m)), g(v))
    }
  }
}}
'''


VAKA = 53   # okuma 19 + komut 13 + form 21 — literal: tablodan satır düşerse vakum yakalar
if len(OKUMA) + KOMUT_VAKA + FORM_VAKA != VAKA:
    print(f"🔴 VAKUM: vaka tablosu {len(OKUMA) + KOMUT_VAKA + FORM_VAKA} ≠ {VAKA} (V · tablo kısaldı)")
    sys.exit(1)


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
    i = s.find(imza)
    if i < 0:
        return ""
    j = s.find("{", i)
    d = 0
    for k in range(j, len(s)):
        d += {"{": 1, "}": -1}.get(s[k], 0)
        if d == 0:
            return s[i:k + 1]
    return ""


def yurut(form_kopya: str, yasa: dict[str, list[str]]) -> tuple[int, dict[str, str]]:
    kaynaklar = sorted(CEKIRDEK.glob("*.swift")) + EK
    eksik = [p.name for p in kaynaklar if not p.is_file()]
    if eksik or len(kaynaklar) < 20:
        yasa["V"].append(f"çekirdek eksik ({len(kaynaklar)} dosya; yok: {eksik})")
        return 0, {}
    kod = probe(form_kopya)
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    ozet = hashlib.sha256(kod.encode())
    for k in kaynaklar:
        ozet.update(k.read_bytes())
    try:
        ozet.update(subprocess.run(["xcrun", "swiftc", "--version"], env=env, capture_output=True, text=True,
                                   timeout=60).stdout.encode())
    except (FileNotFoundError, subprocess.TimeoutExpired) as e:
        yasa["V"].append(f"swiftc koşulamadı: {e}")
        return 0, {}
    # Önbellek DERLEMEYİ atlar, DENETİMİ değil: anahtar bütün kaynakların özeti; ikili her koşuda çalışır.
    ikili = Path(tempfile.gettempdir()) / f"sk-x404-{ozet.hexdigest()[:16]}"
    if not ikili.is_file():
        with tempfile.TemporaryDirectory(prefix="x404-") as t:
            src = Path(t) / "probe.swift"
            src.write_text(kod, encoding="utf-8")
            try:
                d = subprocess.run(["xcrun", "swiftc", "-parse-as-library", *map(str, kaynaklar), str(src),
                                    "-o", str(Path(t) / "p")], env=env, capture_output=True, text=True, timeout=900)
            except (FileNotFoundError, subprocess.TimeoutExpired) as e:
                yasa["V"].append(f"swiftc koşulamadı: {e}")
                return 0, {}
            if d.returncode != 0:
                hata = [x for x in d.stderr.splitlines() if "error:" in x][:1] or d.stderr.strip().splitlines()[-1:]
                yasa["P"].append(f"swiftc derlenmedi: {hata[0][:200] if hata else ''}")
                return 0, {}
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
        return 0, {}
    satir = k.stdout.splitlines()
    tx = {p[1]: p[2] for p in (x.split("\t") for x in satir if x.startswith("TX\t")) if len(p) == 3}
    ok = [x for x in satir if x.startswith("OK ")]
    yasa["P"].extend(x for x in satir if not x.startswith("OK ") and not x.startswith("TX\t"))
    if k.returncode != 0:
        yasa["P"].append(f"probe çıkış kodu {k.returncode}")
    if len(ok) != VAKA and not yasa["P"]:
        yasa["V"].append(f"vakalar eksik ({len(ok)}/{VAKA})")
    return len(ok), tx


def esles(tx: dict[str, str], yasa: dict[str, list[str]]) -> int:
    """E · prototipin kendi `parseRealTx`i ile karşılaştırma."""
    node = shutil.which("node")
    if not node or not PROTOTIP.is_file():
        yasa["V"].append("node ya da prototip ölçeri yok — prototip eşliği ÖLÇÜLEMEDİ")
        return 0
    cumleler = AYNI + list(ISTISNA)
    try:
        p = subprocess.run([node, str(PROTOTIP)], input="\n".join(cumleler) + "\n", capture_output=True, text=True,
                           timeout=120, cwd=str(KOK))
    except subprocess.TimeoutExpired:
        yasa["V"].append("prototip ölçeri zaman aşımı")
        return 0
    if p.returncode != 0:
        yasa["V"].append(f"prototip ölçülemedi: {(p.stderr.strip().splitlines() or ['?'])[-1][:160]}")
        return 0
    proto = {r["metin"]: ("nil" if r["miktar"] is None else str(float(r["miktar"]))) for r in json.loads(p.stdout)["sonuc"]}
    n = 0
    for t in cumleler:
        if t not in tx or t not in proto:
            yasa["V"].append(f"E: «{t}» bir tarafta ölçülmedi")
            continue
        n += 1
        if t in ISTISNA:
            if tx[t] != ISTISNA[t]:
                yasa["E"].append(f"istisna «{t}»: Swift {tx[t]} ≠ beklenen {ISTISNA[t]}")
            if proto[t] == tx[t]:
                yasa["E"].append(f"istisna «{t}» bayat: prototip de {proto[t]} (DURUM istisnası kapanmalı)")
        elif tx[t] != proto[t]:
            yasa["E"].append(f"«{t}»: Swift {tx[t]} ≠ prototip {proto[t]} (adsız sapma)")
    return n


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("K1", "K2", "K3", "P", "E", "V")}
    komut, ajan, form, emir = (kodsuz(oku(p, yasa)) for p in (KOMUT, AJAN, FORM, EMIR))
    g = {
        "SKAjanKomut.sayi": govde(komut, "private static func sayi("),
        "SKAjanKomut.miktarOkuma": govde(komut, "static func miktarOkuma("),
        "SKAjan.sayiOkuma": govde(ajan, "static func sayiOkuma("),
        "SKAjan.fiyatOkuma": govde(ajan, "static func fiyatOkuma("),
        "SKAjan.komut": govde(ajan, "public static func komut("),
        "SKAjan.kosulCevabi": govde(ajan, "static func kosulCevabi("),
        "SKTerminalDurumu.girdiMetni": govde(form, "nonisolated static func girdiMetni("),
        "SKTerminalDurumu.sayi": govde(form, "static func sayi("),
        "SKTerminalDurumu.okuma": govde(form, "static func okuma("),
        "SKEmirPaneli.ac": govde(emir, "private func ac("),
        "SKTerminalDurumu.okunur": govde(form, "static func okunur("),
        "SKPozisyonPaneli.tetikleriUygula": govde(kodsuz(oku(POZ, yasa)), "private func tetikleriUygula("),
    }
    for ad, v in g.items():
        if not v:
            yasa["V"].append(f"{ad} gövdesi bulunamadı (nöbet neyi sınıyor?)")
    for ad, s in (("SKAjanKomut.swift", komut), ("SKAjan.swift", ajan), ("SKTerminalDurumu.swift", form)):
        for i, l in enumerate(s.split("\n"), 1):
            if re.search(r'replacingOccurrences\(of:\s*",",\s*with:\s*""\)', l) or re.search(r'for c in \[[^\]]*","', l):
                yasa["K1"].append(f"{ad}:{i} virgül siliniyor (binlik sayılıyor): {l.strip()[:90]}")
    for ad in ("SKAjanKomut.sayi", "SKAjan.sayiOkuma", "SKAjan.fiyatOkuma", "SKTerminalDurumu.okuma"):
        v = g[ad]
        if v and not re.search(r"\b(SKAjanKomut\.)?miktarOku(ma)?\(", v):
            yasa["K2"].append(f"{ad}: sayı `SKAjanKomut.miktarOkuma` ile okunmuyor")
        if v and re.search(r"\bDouble\(", v):
            yasa["K2"].append(f"{ad}: `Double(` ile doğrudan ayrıştırma (kural atlanıyor)")
    if g["SKTerminalDurumu.sayi"] and "okuma(s).deger" not in g["SKTerminalDurumu.sayi"]:
        yasa["K2"].append("SKTerminalDurumu.sayi: formun okunuşu `okuma(s).deger` değil (ikinci kural)")
    if re.search(r"func (miktarOkuma|miktarOku|takasAyristir|sayi|sayiOkuma|fiyatOkuma)\([^)]*dil:", komut + ajan):
        yasa["K2"].append("ayrıştırıcı dil alıyor: KARAR (B) kuralı dilsizdir (belirsiz iki dilde de belirsiz)")
    m = g["SKAjan.komut"]
    if m and not re.search(r"sayiKelimeleri\.contains\(where: \{ sayiOkuma\(\$0\)\.deger == nil \}\) \{ return SKAjanCevap\(\.marjSayiIste\) \}", m):
        yasa["K3"].append("SKAjan.komut: belirsiz / okunamayan marj `SKAjanCevap(.marjSayiIste)` dönmüyor (ön dolum çıkabilir)")
    if 'case .marjSayiIste: return t("sk.ajan.tetikSayiIste", "long sol", "250")' not in kodsuz(oku(AJAN_DURUM, yasa)):
        yasa["K3"].append("SKAjanDurumu: `.marjSayiIste` sözü `sk.ajan.tetikSayiIste` «long sol» «250» değil (Onay 296 kalem 1 a)")
    if g["SKAjan.kosulCevabi"] and not re.search(r"if okumalar\.contains\(\.belirsiz\) \{ return SKAjanCevap\(\.kosulPiyasaFiyatIste\) \}", g["SKAjan.kosulCevabi"]):
        yasa["K3"].append("SKAjan.kosulCevabi: belirsiz fiyat yeniden sorulmuyor")
    ac = g["SKEmirPaneli.ac"]
    if ac:
        teminat_sayi = ac.find("guard SKTerminalDurumu.okunur([durum.marjMetni]) else { durum.durum(.sayiOkunamadi, kaynak: .acilis); return }")
        teminat_yok = ac.find("durum.durum(.teminatYok, kaynak: .acilis)")
        tetik = re.search(r"guard SKTerminalDurumu\.okunur\(\[durum\.tpMetni, durum\.slMetni, durum\.trailMetni\]\) else \{\s*durum\.durum\(\.sayiOkunamadi, kaynak: \.acilis\); return", ac)
        istek = ac.find("SKAcilisIstegi(")
        if teminat_sayi < 0 or not (0 <= teminat_sayi < teminat_yok):
            yasa["K3"].append("SKEmirPaneli.ac: dolu ama okunamayan teminat `.sayiOkunamadi` bandını `teminatYok`tan ÖNCE yazmıyor (Ş2-2)")
        if not tetik:
            yasa["K3"].append("SKEmirPaneli.ac: okunamayan / belirsiz tetikle açılış gidiyor ya da bant yok (Ş2-1)")
        elif not (0 <= tetik.start() < istek):
            yasa["K3"].append("SKEmirPaneli.ac: tetik denetimi istekten SONRA")
    pz = g["SKPozisyonPaneli.tetikleriUygula"]
    if pz and not (0 <= pz.find("guard SKTerminalDurumu.okunur([tpMetni, slMetni, trailMetni]) else { satir = .sayiOkunamadi; return }") < pz.find("SKTetikIstegi(")):
        yasa["K3"].append("SKPozisyonPaneli.tetikleriUygula: okunamayan alanla istek gidiyor ya da söz yok (Ş2-3)")
    if 'case .sayiOkunamadi: return "sk.terminal.hata.sayi"' not in kodsuz(oku(SERVIS, yasa)):
        yasa["K3"].append("SKTerminalHatasi.sayiOkunamadi → `sk.terminal.hata.sayi` yok")
    for dil, (lz, beklenen) in LZ.items():
        mm = re.search(r'^"sk\.terminal\.hata\.sayi" = "((?:[^"\\]|\\.)*)";$', oku(lz, yasa), re.M)
        if not mm or hashlib.sha256(mm.group(1).encode()).hexdigest()[:12] != beklenen:
            yasa["K3"].append(f"Localizable {dil}: `sk.terminal.hata.sayi` yok ya da bayt Onay 296'dan farklı (beklenen {beklenen})")
    if g["SKTerminalDurumu.girdiMetni"] and "== .belirsiz" not in g["SKTerminalDurumu.girdiMetni"]:
        yasa["K3"].append("girdiMetni: uygulama belirsiz biçim yazabiliyor (`187.125` ön dolumu okunmaz)")
    kopya = "\n".join(g[k].replace("nonisolated ", "") for k in ("SKTerminalDurumu.girdiMetni", "SKTerminalDurumu.sayi",
                                                                  "SKTerminalDurumu.okuma", "SKTerminalDurumu.okunur") if g[k])
    vaka, tx = yurut(kopya, yasa) if kopya.count("static func") == 4 else (0, {})
    n_e = esles(tx, yasa) if tx else 0
    if tx == {} and not yasa["P"] and not yasa["V"]:
        yasa["V"].append("takas çıktısı yok (E ölçülemedi)")
    kirmizi = [f"{k} · {m}" for k, v in yasa.items() for m in v]
    if kirmizi:
        for m in kirmizi:
            print("  🔴", m)
        print(f"🔴 x404_ajan_ondalik: {len(kirmizi)} ihlal")
        return 1
    print(f"✅ x404_ajan_ondalik: K1 virgül silen 0 · K2 ajan + form tek kural (dilsiz) · K3 belirsizden istek yok · "
          f"P swiftc {vaka}/{VAKA} vaka · E prototip {n_e} cümle ({len(AYNI)} aynı · {len(ISTISNA)} adlı istisna)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

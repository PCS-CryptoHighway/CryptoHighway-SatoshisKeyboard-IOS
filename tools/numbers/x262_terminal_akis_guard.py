#!/usr/bin/env python3
"""X262 TERMİNAL AKIŞ NÖBETİ — TF 2017 pozisyon aç / kapat denemesinin kusurları (2026-11-15)

Kanıt: `TF-2017-kanit/pozisyon-akisi/AYRISTIRMA-S1-S8.md` (S1 · S3 · S4 · S6) ve DERSLER KARAR 160
(c)(d)(e) + Onay 284. Her yasa bir kusurun geri dönmesini yakalar. (c) — kâr-zarar yüzdesi kendi
değerinden — `sk_pnl_renk_guard` R4'tedir (tek kapı `SKSanalDolar.pnlYuzdesi`).

  Q · Kotasyon tarafı (S4 · KARAR 160 e): kotasyon SON BASILAN tarafla istenir (`durum.secilenYon`),
      sabit `SKYon.long` değil; kotasyon anahtarı tarafı içerir; basış tarafı guard'lardan ÖNCE yazar
      (pilot `patch({ side })`); iki tuşun SEÇİLİ görünümü `secilenYon`dan; SK·AI önerisi tarafı seçer.
  M · Teminat boş (S1 · Onay 284): `ac(_:)` teminat yok / ≤ 0 iken sessiz dönmez → `.teminatYok`
      bandı; anahtar `sk.terminal.hata.teminat`, EN/TR baytı web `order.enterMargin` ile birebir.
  B · Başa baş ekseni (S6 · KARAR 160 d): karnede «Başa baş hareketi» `SKKarneEkseni.basaBas` ile
      ham fiyat yönünde — LONG +, SHORT − (swiftc probe vektörleri). «Fiyat hareketi» ham `movePct`.
  Z · Sıfırın işareti: Terminal dosyalarında para metnine elle «-» / «+» yapıştırılmaz
      (`"-" + SKSanalDolar…`); karnenin «Ücretler» satırı `SKSanalDolar.pnl(-abs(…))`.
  T · Tahta satırı (eksiltme): satır DTO'su sunucunun `side` + `position {entryPrice, ageMs, pnlPct}`
      alanlarını çözer (probe: yeni ve ESKİ gövde); ana satırın oku ve rengi taraftan; ayrıntı
      `SKTahtaSatiriBicim.pozisyon` (mevcut sözler `sk.terminal.long/short` · `sk.terminal.poz.entryCumle` (KARAR 172),
      yaş `SKGecenSure.kisa`, yüzde `SKSanalDolar.yuzde`); kopya tarafı forma yazar.
  V · Vakum: dosyalar okunur, swiftc derler; bakamadım ≠ ihlal yok (çıkış 2).

`SK_X262_KOK=<kök>` ile depo başka kökten okunur.
"""
from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X262_KOK") or Path(__file__).resolve().parents[2])
SK = KOK / "CryptoHighway/SK"
EMIR = SK / "Terminal/SKEmirPaneli.swift"
DURUM = SK / "Terminal/SKTerminalDurumu.swift"
SERVIS = SK / "Terminal/SKTerminalServisi.swift"
POZ = SK / "Terminal/SKPozisyonPaneli.swift"
TAHTA = SK / "Terminal/SKTahtaPaneli.swift"
EN = KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR = KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings"
WEB = KOK.parent / "CryptoHighwayApp/src/i18n"
ONAY284 = {"en": "Enter a margin first", "tr": "Önce teminat gir"}
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def govde(t: str, imza: str) -> str:
    i = t.find(imza)
    if i < 0:
        return ""
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        d += t[k] == "{"
        d -= t[k] == "}"
        if d == 0:
            return t[i:k + 1]
    return ""


def swiftc() -> str | None:
    s = shutil.which("swiftc")
    if s:
        return s
    p = subprocess.run(["xcrun", "-f", "swiftc"], capture_output=True, text=True,
                       env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR}, timeout=60)
    return p.stdout.strip() if p.returncode == 0 else None


PROBE = r'''
import Foundation
__KARNE__
__DTO__
var hata = 0
func bak(_ ad: String, _ a: Double, _ b: Double) { if a != b { print("🔴 B \(ad): \(a) ≠ \(b)"); hata += 1 } }
bak("long 0.22", SKKarneEkseni.basaBas(0.22, long: true), 0.22)
bak("short 0.22", SKKarneEkseni.basaBas(0.22, long: false), -0.22)
bak("short -0.22", SKKarneEkseni.basaBas(-0.22, long: false), -0.22)
bak("long -0.22", SKKarneEkseni.basaBas(-0.22, long: true), 0.22)
bak("short 0", SKKarneEkseni.basaBas(0, long: false), 0)
if !SKKarneEkseni.basaBas(.nan, long: false).isNaN { print("🔴 B nan"); hata += 1 }
let yeni = #"{"id":"u1","handle":"a","pnlPct":1.5,"marketId":"BTC","rank":1,"side":"short","state":"live","position":{"marketId":"BTC","side":"short","entryPrice":64480.12,"leverage":2,"keyboard":{"tier":"standard","plus":0,"name":"Standard"},"openedAt":"2026-11-15T00:00:00Z","ageMs":185000,"pnlPct":-0.4},"copyable":true,"keyboard":null}"#
let eski = #"{"id":"u2","handle":"b","pnlPct":-2,"marketId":null,"rank":2}"#
let pnlsiz = #"{"id":"u3","handle":"c","pnlPct":0,"marketId":"ETH","rank":3,"side":"long","position":{"entryPrice":1900.5,"ageMs":1000,"pnlPct":null}}"#
do {
    let d = JSONDecoder()
    let y = try d.decode(SKTahtaSatiriDTO.self, from: Data(yeni.utf8))
    if y.side != "short" || y.position?.entryPrice != 64480.12 || y.position?.ageMs != 185000 || y.position?.pnlPct != -0.4 {
        print("🔴 T yeni gövde çözülmedi: \(y)"); hata += 1
    }
    let e = try d.decode(SKTahtaSatiriDTO.self, from: Data(eski.utf8))
    if e.side != nil || e.position != nil { print("🔴 T eski gövde: \(e)"); hata += 1 }
    let p = try d.decode(SKTahtaSatiriDTO.self, from: Data(pnlsiz.utf8))
    if p.position == nil || p.position?.pnlPct != nil { print("🔴 T pnlPct null: \(p)"); hata += 1 }
} catch { print("🔴 T çözme hatası: \(error)"); hata += 1 }
print(hata == 0 ? "PROBE_OK" : "PROBE_KIRMIZI \(hata)")
'''


def probe(kirmizi: list[str]) -> bool | None:
    poz = POZ.read_text(encoding="utf-8")
    srv = SERVIS.read_text(encoding="utf-8")
    karne = govde(poz, "enum SKKarneEkseni")
    dto = govde(srv, "struct SKTahtaSatiriDTO") + "\n" + govde(srv, "struct SKTahtaPozisyonuDTO")
    if not karne or "struct SKTahtaPozisyonuDTO" not in dto:
        kirmizi.append("B/T PROBE: `SKKarneEkseni` ya da tahta DTO'ları kesilemedi")
        return False
    sc = swiftc()
    if not sc:
        return None
    with tempfile.TemporaryDirectory() as td:
        kaynak = Path(td) / "p.swift"
        kaynak.write_text(PROBE.replace("__KARNE__", karne).replace("__DTO__", dto), encoding="utf-8")
        cikti = Path(td) / "p"
        d = subprocess.run([sc, str(kaynak), "-o", str(cikti)], capture_output=True, text=True,
                           env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR}, timeout=300)
        if d.returncode != 0:
            kirmizi.append("B/T PROBE derlenmedi: " + (d.stderr.strip().splitlines() or [""])[-1][:200])
            return False
        r = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=60)
    if "PROBE_OK" not in r.stdout:
        kirmizi.extend(s.strip("🔴 ").strip() for s in r.stdout.splitlines() if s.startswith("🔴"))
        if not any(s.startswith("🔴") for s in r.stdout.splitlines()):
            kirmizi.append("B/T PROBE: çıktı yok " + r.stderr[-200:])
        return False
    return True


def main() -> int:
    for p in (EMIR, DURUM, SERVIS, POZ, TAHTA, EN, TR):
        if not p.is_file():
            print(f"🔴 VAKUM: {p} yok")
            return 2
    k: list[str] = []
    emir = yorumsuz(EMIR.read_text(encoding="utf-8"))
    durum = yorumsuz(DURUM.read_text(encoding="utf-8"))
    servis = yorumsuz(SERVIS.read_text(encoding="utf-8"))
    poz = yorumsuz(POZ.read_text(encoding="utf-8"))
    tahta = yorumsuz(TAHTA.read_text(encoding="utf-8"))

    # Q · kotasyon tarafı
    kot = govde(emir, "private func kotasyonIste()")
    if not kot:
        k.append("Q: `kotasyonIste()` bulunamadı")
    elif "side: durum.secilenYon.rawValue" not in kot or "SKYon.long" in kot or "SKYon.short" in kot:
        k.append("Q KOTASYON: istek tarafı `durum.secilenYon` değil (S4: SHORT'a basan formda LONG likidasyonunu görür)")
    if not re.search(r"var\s+secilenYon\s*:\s*SKYon\s*=\s*\.long", durum):
        k.append("Q DURUM: `secilenYon: SKYon = .long` yok (pilot varsayılanı `long`)")
    anahtar = re.search(r"var\s+kotasyonAnahtari\s*:\s*String\s*\{([^}]*)\}", durum)
    if not anahtar or "secilenYon" not in anahtar.group(1):
        k.append("Q ANAHTAR: kotasyon anahtarı tarafı içermiyor (taraf değişince yeni kotasyon gelmez)")
    if not re.search(r"var\s+onerilenYon\s*:\s*SKYon\?\s*\{\s*didSet\s*\{[^}]*secilenYon\s*=", durum):
        k.append("Q AJAN: SK·AI önerisi formun tarafını seçmiyor (pilot `fill` `side` yazar)")
    ac = govde(emir, "private func ac(_ yon: SKYon)")
    if not ac:
        k.append("Q/M: `ac(_:)` bulunamadı")
    else:
        i_yaz = ac.find("durum.secilenYon = yon")
        i_guard = ac.find("guard ")
        if i_yaz < 0 or (i_guard >= 0 and i_yaz > i_guard):
            k.append("Q BASIŞ: `ac(_:)` tarafı guard'lardan ÖNCE yazmıyor (pilot `patch({ side })` önce)")
        # M · teminat boş
        if not re.search(r"guard\s+let\s+m\s*=\s*durum\.marj\s*,\s*m\s*>\s*0\s+else\s*\{\s*durum\.durum\(\.teminatYok,\s*kaynak:\s*\.acilis\)\s*;?\s*return", ac):
            k.append("M SESSİZ: teminat boş / 0 iken `ac(_:)` `.teminatYok` bandı yazmadan dönüyor (S1)")
        if re.search(r"guard[^\n{]*durum\.marj[^\n{]*else\s*\{\s*return\s*\}", ac):
            k.append("M SESSİZ: teminat guard'ı sessiz `return` taşıyor")
        # M · X404 Onay 296 Ş2: dolu ama okunamayan teminat «Önce teminat gir» değil, `.sayiOkunamadi` (KARAR 61)
        i_sayi = ac.find("guard SKTerminalDurumu.okunur([durum.marjMetni]) else { durum.durum(.sayiOkunamadi, kaynak: .acilis); return }")
        i_yok = ac.find("durum.durum(.teminatYok, kaynak: .acilis)")
        if i_sayi < 0 or not (i_sayi < i_yok):
            k.append("M OKUNAMAZ: dolu ama okunamayan teminat `.sayiOkunamadi` bandı `teminatYok`tan önce yazılmıyor (Onay 296 Ş2)")
    for yan in ("long", "short"):
        if f"secili: acik && durum.secilenYon == .{yan}" not in emir:
            k.append(f"Q VURGU: {yan.upper()} tuşunun SEÇİLİ görünümü `secilenYon`dan değil")
    if "case teminatYok" not in servis or 'case .teminatYok: return "sk.terminal.hata.teminat"' not in servis:
        k.append("M ENUM: `SKTerminalHatasi.teminatYok` → `sk.terminal.hata.teminat` yok")
    if "case sayiOkunamadi" not in servis or 'case .sayiOkunamadi: return "sk.terminal.hata.sayi"' not in servis:
        k.append("M OKUNAMAZ: `SKTerminalHatasi.sayiOkunamadi` → `sk.terminal.hata.sayi` yok (Onay 296 Ş2)")
    for dil, yol in (("en", EN), ("tr", TR)):
        satir = re.findall(r'^"sk\.terminal\.hata\.teminat" = "(.*)";$', yol.read_text(encoding="utf-8"), re.M)
        if satir != [ONAY284[dil]]:
            k.append(f"M SÖZ {dil.upper()}: `sk.terminal.hata.teminat` = {satir!r}, Onay 284 baytı {ONAY284[dil]!r}")
        w = WEB / dil / "terminalScreen.json"
        if w.is_file():
            webv = json.loads(w.read_text(encoding="utf-8")).get("order.enterMargin")
            if webv != ONAY284[dil]:
                k.append(f"M WEB {dil.upper()}: web `order.enterMargin` = {webv!r} — Onay 284 baytı değişti, iOS'u yeniden eşle")

    # B · başa baş ekseni
    if "SKKarneEkseni.basaBas(kayit.breakEvenMovePct, long: long)" not in poz:
        k.append("B KARNE: «Başa baş hareketi» `SKKarneEkseni.basaBas` ile basılmıyor (SHORT'ta artı kalır)")
    if re.search(r"yuzde\(\s*kayit\.breakEvenMovePct\s*,", poz):
        k.append("B KARNE: ham `breakEvenMovePct` doğrudan basılıyor")
    if "SKSanalDolar.yuzde(kayit.movePct, dil:" not in poz:
        k.append("B FİYAT: «Fiyat hareketi» sunucunun ham `movePct` değeri değil")

    # Z · sıfırın işareti
    for p in sorted((SK / "Terminal").glob("*.swift")):
        for no, s in enumerate(yorumsuz(p.read_text(encoding="utf-8")).splitlines(), 1):
            if re.search(r'"[-+−]"\s*\+\s*SKSanalDolar\.', s):
                k.append(f"Z ELLE İŞARET: {p.name}:{no} para metnine elle işaret (sıfırda «−$0,00»)")
    if "SKSanalDolar.pnl(-abs(kayit.costs.total), dil:" not in poz:
        k.append("Z ÜCRETLER: karnenin «Ücretler» satırı `SKSanalDolar.pnl(-abs(…))` değil")

    # T · tahta satırı
    if not re.search(r"var\s+side\s*:\s*String\?", govde(servis, "struct SKTahtaSatiriDTO")) or \
            "var position: SKTahtaPozisyonuDTO?" not in govde(servis, "struct SKTahtaSatiriDTO"):
        k.append("T DTO: tahta satırı `side` / `position` çözmüyor (sunucu yolluyor; eksiltme)")
    bicim = govde(tahta, "enum SKTahtaSatiriBicim")
    for parca, ad in (('"sk.terminal.long"', "LONG sözü"), ('"sk.terminal.short"', "SHORT sözü"),
                      ('"sk.terminal.poz.entryCumle"', "cümle içi giriş sözü (KARAR 172: etiket anahtarı `poz.entry` değil)"), ("SKGecenSure.kisa(", "yaş biçimi"),
                      ("SKSanalDolar.fiyat(", "fiyat biçimi"), ("SKSanalDolar.yuzde(", "yüzde biçimi")):
        if parca not in bicim:
            k.append(f"T AYRINTI: `SKTahtaSatiriBicim.pozisyon` {ad} ({parca}) taşımıyor")
    if "SKTahtaSatiriBicim.pozisyon(satir" not in tahta:
        k.append("T AYRINTI: satır ayrıntısı pozisyon özetini basmıyor")
    if '"↑ " + $0' in tahta or "SKTahtaSatiriBicim.short(satir) ? \"↓ \" : \"↑ \"" not in tahta:
        k.append("T OK: ana satırın oku taraftan değil (SHORT da «↑» basar)")
    if "SKTahtaSatiriBicim.short(satir) ? Color.rdlZarar : Color.rdlVeri" not in tahta:
        k.append("T RENK: ana satırın rengi taraftan değil")
    kop = govde(tahta, "private func kopyala(")
    if "durum.secilenYon" not in kop:
        k.append("T KOPYA: kopya tarafı forma yazmıyor (pilot `fillForm({ marketId, side })`)")

    p = probe(k)
    if p is None:
        print("🔴 VAKUM: swiftc bulunamadı (DEVELOPER_DIR?) — B/T davranışı ÖLÇÜLEMEDİ")
        return 2
    if k:
        for s in k:
            print(f"🔴 {s}")
        return 1
    terminal = len(list((SK / "Terminal").glob("*.swift")))
    vektor = PROBE.count('bak("') + PROBE.count(".isNaN")
    govdeler = PROBE.count("d.decode(SKTahtaSatiriDTO.self")
    print(f"✅ X262 TERMİNAL AKIŞ: kotasyon son basılan taraftan + vurgu · boş teminat bantta (Onay 284, {len(ONAY284)} dil) · "
          f"başa baş ham fiyat ekseninde ({vektor} vektör) · {terminal} Terminal dosyasında elle işaret yok · "
          f"tahta satırı taraf + giriş · yaş · PnL% ({govdeler} gövde çözüldü)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

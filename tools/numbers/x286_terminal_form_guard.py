#!/usr/bin/env python3
"""X286 TERMİNAL FORM NÖBETİ — TF 2017 pozisyon akışı 2 kusurları + KARAR 161 (2026-11-15)

Kanıt: `TF-2017-kanit/pozisyon-akisi-2/AYRISTIRMA-B92-B108.md` (B108 · B99-a · B89 · B93-a · B104),
`TF-2017-kanit/AYRISTIRMA-SAHIPSIZ-KABUK-TRAIN-2026-11-15.md` § B18 ve DERSLER KARAR 161 (a)(b)(d).
Her yasa bir kusurun geri dönmesini yakalar.

  R · Ret bandının kaynağı (B108): kotasyon döngüsü bandı koşulsuz silmez (`durum.durum(nil` yok),
      yalnız `kotasyonBandiniSil()`; döngünün hatası `.kotasyon`, açılışın reddi `.acilis` kaynaklı;
      formun her girdisi (teminat · TP · SL · TRAIL · taraf · pazar) açılış reddini siler. Davranış
      `SKTekSatirBant` swiftc probe'unda (açılış reddi kotasyon tazelemesinde KALIR).
  K · Kaldıraç tek kaynak (B99-a): NEW POSITION başlığı ve EQUIPPED KEYBOARD yuvası (değer + sanatın
      kademesi) `SKTerminalDurumu.kusanilanKaldirac` okur — kotasyon, yoksa açık SK_1 pozisyonu.
  T · Tahta ayrıntısında klavye (B89, eksiltme): `SKTahtaPozisyonuDTO` sunucunun `leverage` +
      `keyboard.name` alanlarını çözer (probe: yeni ve ESKİ gövde); ayrıntının ilk satırı
      `SKTahtaSatiriBicim.klavye` = «{ad} · {kaldıraç}» (`SKKlavyeMerdiveni.kaldiracYazisi`), yeni söz yok.
  I · SK·AI çip satırında ⓘ ortalı (B18): `agent.reading` ⓘ çiple aynı boy çerçevede
      (`.frame(minHeight: RDLOlcu.dokunmaTabani)`, çip `minHeight: 44`); paylaşılan `SKAkisDuzeni` aynen.
  D · Toplam maliyet dipnotu (KARAR 161 b · B93-a eksiltme · Onay 286 A1): kotasyon listesinin dibinde
      `sk.terminal.k.toplamDipnot` (Server kataloğundan aynalı; iOS'ta elle doğan anahtar yok); EN/TR bayt web
      `order.jupiterCompare`ın AYNI ({{cost}} → %@);
      tutar `SKKotasyonToplami.acipKapama` = açılış maliyetleri + kapanış ücreti (probe; 2 hane SKSanalDolar).
  S · Kayma satırı çıkışı da söyler (KARAR 161 a): «Kayma (tahmini)» = `SKKotasyonToplami.kayma` (giriş +
      `exitSlippageUsd`), dipnot toplamı da çıkışı içerir; alan YOKSA bugünkü davranış aynen (probe: iki hâl).
  H · Tetik kapanışı duyulur (KARAR 161 d · B104): gözcü kapanışı (WS ya da 409 → kayıt; manuel `kapat`
      cevabı DEĞİL) ses çalar — tasfiye `clang`, net ≥ 0 `chime`, net < 0 `hiss` (probe 9 vaka), yalnız tetik
      sebeplerinde, kayıt başına bir kez, ses ayarı `SFXManager.sfxEnabled`; karne kendi tek satırını yalnız var
      olan etiketlerden dizer (sebep · coin yön · net). Push eklenmez.
  V · Vakum: dosyalar okunur, swiftc derler; bakamadım ≠ ihlal yok (çıkış 2).

`SK_X286_KOK=<kök>` ile depo başka kökten okunur.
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

KOK = Path(os.environ.get("SK_X286_KOK") or Path(__file__).resolve().parents[2])
SK = KOK / "CryptoHighway/SK"
EMIR = SK / "Terminal/SKEmirPaneli.swift"
DURUM = SK / "Terminal/SKTerminalDurumu.swift"
YUVA = SK / "Terminal/SKKlavyeYuvasi.swift"
SERVIS = SK / "Terminal/SKTerminalServisi.swift"
TAHTA = SK / "Terminal/SKTahtaPaneli.swift"
AJAN = SK / "Terminal/SKAjanPaneli.swift"
AKIS = SK / "KaynakIzi/SKIzKodu.swift"
RDL_OLCU = KOK / "CryptoHighway/Extensions&Enums/RDLOlcu.swift"
EN = KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR = KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings"
WEB = [KOK.parent / "CryptoHighwayApp-inis-tmp/src/i18n", KOK.parent / "CryptoHighwayApp/src/i18n"]
# Onay 286 · web `CryptoHighwayApp-inis-tmp` 6148e2e `terminalScreen.json` › `order.jupiterCompare` (yer tutucu `{{cost}}`).
POZ = SK / "Terminal/SKPozisyonPaneli.swift"
SESCALAR = SK / "Klavye/SKSesCalar.swift"
ONAY286 = {
    "en": "On an on-chain perps exchange this position would cost about {{cost}} to open and close, plus borrow. In-game parameters.",
    "tr": "Zincir üstü kaldıraçlı borsada bu pozisyonu açıp kapatmak yaklaşık {{cost}} tutardı, artı borçlanma. Oyun içi parametreler.",   # Onay 287 (2c) 8dd2db2d6a75
}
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
__BANT__
__TAHTA__
public enum SKKademe: String { case standard, paragon }
__KOTASYON__
enum SKSes { case chime, hiss, clang, tick }
__TETIK__
enum H: Equatable { case tetik, ag }
var hata = 0
func bak(_ ad: String, _ a: H?, _ b: H?) { if a != b { print("🔴 \(ad): \(String(describing: a)) ≠ \(String(describing: b))"); hata += 1 } }
var b = SKTekSatirBant<H>()
b.yaz(.tetik, kaynak: .acilis); b.kotasyonGeldi()
bak("R açılış reddi kotasyon tazelemesinde silindi", b.satir, .tetik)
b.girdiDegisti()
bak("R açılış reddi girdi değişince kalıyor", b.satir, nil)
b.yaz(.ag, kaynak: .kotasyon); b.girdiDegisti()
bak("R kotasyon bandı girdiyle silindi", b.satir, .ag)
b.kotasyonGeldi()
bak("R kotasyon bandı başarılı kotasyonda kalıyor", b.satir, nil)
b.yaz(.tetik, kaynak: .acilis); b.yaz(nil, kaynak: .acilis)
bak("R yeni basış bandı silmiyor", b.satir, nil)
if b.kaynak != nil { print("🔴 R boş bandın kaynağı kaldı"); hata += 1 }
let yeni = #"{"entryPrice":64480.12,"leverage":2.5,"keyboard":{"tier":"paragon","plus":3,"name":"Satoshi's Keyboard Paragon +3"},"openedAt":"2026-11-15T00:00:00Z","ageMs":185000,"pnlPct":-0.4}"#
let eski = #"{"entryPrice":1900.5,"ageMs":1000,"pnlPct":null}"#
do {
    let y = try JSONDecoder().decode(SKTahtaPozisyonuDTO.self, from: Data(yeni.utf8))
    if y.leverage != 2.5 || y.keyboard?.name != "Satoshi's Keyboard Paragon +3" { print("🔴 T yeni gövdede klavye çözülmedi: \(y)"); hata += 1 }
    let e = try JSONDecoder().decode(SKTahtaPozisyonuDTO.self, from: Data(eski.utf8))
    if e.leverage != nil || e.keyboard != nil { print("🔴 T eski gövde: \(e)"); hata += 1 }
} catch { print("🔴 T çözme hatası: \(error)"); hata += 1 }
func kotasyon(_ ek: String) throws -> SKKotasyonDTO {
    let g = #"{"size":50,"qty":0.000776,"entryPrice":64433.4,"openFee":0.05,"impactFee":0.0000001,"slippageUsd":0.0049995,"closeFee":0.05,"borrowPerHour":0.0006,"collateral":49.95,"liqPrice":0.0,"openCosts":0.0549996,"leverage":1"#
    return try JSONDecoder().decode(SKKotasyonDTO.self, from: Data((g + ek + "}").utf8))
}
func yakin(_ ad: String, _ a: Double, _ b: Double) { if abs(a - b) > 1e-12 { print("🔴 \(ad): \(a) ≠ \(b)"); hata += 1 } }
do {
    let k = try kotasyon("")
    yakin("D dipnot açılış maliyetleri + kapanış ücreti", SKKotasyonToplami.acipKapama(k), 0.0549996 + 0.05)
    yakin("S alan yokken kayma yalnız giriş", SKKotasyonToplami.kayma(k), 0.0049995)
    if k.exitSlippageUsd != nil { print("🔴 S alan yokken exitSlippageUsd dolu"); hata += 1 }
    let c = try kotasyon(#","exitSlippageUsd":0.0050047"#)
    yakin("S kayma giriş + çıkış", SKKotasyonToplami.kayma(c), 0.0049995 + 0.0050047)
    yakin("S dipnot çıkış kaymasını içerir", SKKotasyonToplami.acipKapama(c), 0.0549996 + 0.05 + 0.0050047)
} catch { print("🔴 D/S kotasyon çözülmedi: \(error)"); hata += 1 }
func ses(_ ad: String, _ sebep: String, _ net: Double, _ beklenen: SKSes?, _ kazanc: Float? = nil, _ perde: Double? = nil) {
    let s = SKTetikKapanisi.ses(sebep: sebep, net: net)
    if s?.ses != beklenen || (kazanc != nil && s?.kazanc != kazanc) || s?.perde != perde {
        print("🔴 H \(ad): \(String(describing: s))"); hata += 1
    }
}
ses("zarar durdur zararda hiss", "stop-loss", -0.05, .hiss, 0.45)
ses("kâr al kârda chime", "take-profit", 0.12, .chime, 0.45)
ses("izleyen stop başa başta chime", "trailing-stop", 0, .chime)
ses("izleyen stop zararda hiss", "trailing-stop", -1.2, .hiss)
ses("zarar durdur kârda chime", "stop-loss", 0.3, .chime)
ses("tasfiye clang", "liquidation", -50, .clang, 0.5, 0.8)
ses("manuel kapanış sessiz", "manual", -0.05, nil)
ses("deneme bitti sessiz", "trial-ended", 1, nil)
ses("bilinmeyen sebep sessiz", "timeout", 1, nil)
print(hata == 0 ? "PROBE_OK" : "PROBE_KIRMIZI \(hata)")
'''


def probe(kirmizi: list[str]) -> bool | None:
    durum = DURUM.read_text(encoding="utf-8")
    bant = govde(durum, "enum SKBantKaynagi") + "\n" + govde(durum, "struct SKTekSatirBant")
    srv = SERVIS.read_text(encoding="utf-8")
    tahta = govde(srv, "struct SKTahtaPozisyonuDTO")
    kot = "\n".join(govde(srv, imza) for imza in ("struct SKBataryaDTO", "struct SKKlavyeOzetiDTO",
                                                  "struct SKKotasyonDTO", "enum SKKotasyonToplami"))
    poz_h = POZ.read_text(encoding="utf-8")
    tetik = govde(poz_h, "enum SKKapanisSebebi") + "\n" + govde(poz_h, "enum SKTetikKapanisi")
    if "enum SKTetikKapanisi" not in tetik:
        kirmizi.append("H PROBE: `SKTetikKapanisi` kesilemedi")
        return False
    if "enum SKKotasyonToplami" not in kot or "struct SKKotasyonDTO" not in kot:
        kirmizi.append("D PROBE: `SKKotasyonDTO` / `SKKotasyonToplami` kesilemedi")
        return False
    if "struct SKTahtaPozisyonuDTO" not in tahta:
        kirmizi.append("T PROBE: `SKTahtaPozisyonuDTO` kesilemedi")
        return False
    if "struct SKTekSatirBant" not in bant or "enum SKBantKaynagi" not in bant:
        kirmizi.append("R PROBE: `SKBantKaynagi` / `SKTekSatirBant` kesilemedi")
        return False
    sc = swiftc()
    if not sc:
        return None
    with tempfile.TemporaryDirectory() as td:
        kaynak = Path(td) / "p.swift"
        kaynak.write_text(PROBE.replace("__BANT__", bant).replace("__TAHTA__", tahta).replace("__KOTASYON__", kot).replace("__TETIK__", tetik), encoding="utf-8")
        cikti = Path(td) / "p"
        d = subprocess.run([sc, str(kaynak), "-o", str(cikti)], capture_output=True, text=True,
                           env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR}, timeout=300)
        if d.returncode != 0:
            kirmizi.append("PROBE derlenmedi: " + (d.stderr.strip().splitlines() or [""])[-1][:200])
            return False
        r = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=60)
    if "PROBE_OK" not in r.stdout:
        kirmizi.extend(s.strip("🔴 ").strip() for s in r.stdout.splitlines() if s.startswith("🔴"))
        if not any(s.startswith("🔴") for s in r.stdout.splitlines()):
            kirmizi.append("PROBE: çıktı yok " + r.stderr[-200:])
        return False
    return True


def main() -> int:
    for p in (EMIR, DURUM, YUVA, SERVIS, TAHTA, AJAN, AKIS, RDL_OLCU, EN, TR, POZ, SESCALAR):
        if not p.is_file():
            print(f"🔴 VAKUM: {p} yok")
            return 2
    k: list[str] = []
    emir = yorumsuz(EMIR.read_text(encoding="utf-8"))
    durum = yorumsuz(DURUM.read_text(encoding="utf-8"))

    # R · ret bandının kaynağı (B108)
    kot = govde(emir, "private func kotasyonIste()")
    ac = govde(emir, "private func ac(_ yon: SKYon)")
    if not kot or not ac:
        k.append("R: `kotasyonIste()` / `ac(_:)` bulunamadı")
    else:
        if re.search(r"\.durum\(\s*nil", kot):
            k.append("R TAZELEME: kotasyon döngüsü bandı koşulsuz siliyor (B108: açılış reddi 0–5 sn yaşar)")
        if "durum.kotasyonBandiniSil()" not in kot:
            k.append("R TAZELEME: başarılı kotasyon `kotasyonBandiniSil()` çağırmıyor (kotasyon bandı hiç düşmez)")
        if "durum.hataGoster(error, kaynak: .kotasyon)" not in kot:
            k.append("R KAYNAK: kotasyon döngüsünün hatası `.kotasyon` kaynaklı yazılmıyor")
        if "durum.hataGoster(error, kaynak: .acilis)" not in ac:
            k.append("R KAYNAK: açılışın reddi `.acilis` kaynaklı yazılmıyor (tazeleme onu siler)")
        if "durum.durum(.teminatYok, kaynak: .acilis)" not in ac:
            k.append("R KAYNAK: «Önce teminat gir» `.acilis` kaynaklı değil")
        if ac.count("durum.durum(.sayiOkunamadi, kaynak: .acilis)") != 2:
            k.append("R KAYNAK: «Düz bir sayı gir» bandı (teminat + tetik, Onay 296 Ş2) iki yerde `.acilis` kaynaklı değil")
        if "durum.durum(nil, kaynak: .acilis)" not in ac:
            k.append("R BASIŞ: yeni basış eski bandı silmiyor")
        if re.search(r"kaynak:\s*\.kotasyon", ac):
            k.append("R KAYNAK: açılış yolunda `.kotasyon` kaynaklı yazım var")
    for alan in ("marjMetni", "tpMetni", "slMetni", "trailMetni", "secilenYon"):
        m = re.search(r"var\s+" + alan + r"\b[^\n]*didSet\s*\{([^\n]*)", durum)
        if not m or "bant.girdiDegisti()" not in m.group(1):
            k.append(f"R GİRDİ: `{alan}` değişince açılış reddi silinmiyor (`bant.girdiDegisti()`)")
    if "bant.girdiDegisti()" not in govde(durum, "private func pazarDegisti()"):
        k.append("R GİRDİ: pazar değişince açılış reddi silinmiyor")
    if re.search(r"durumSatiri\s*=", durum):
        k.append("R TEK KAPI: `durumSatiri` doğrudan yazılıyor (kaynak kaybolur; yalnız `bant.yaz`)")
    for p in sorted((SK / "Terminal").glob("*.swift")):
        if p.name == "SKEmirPaneli.swift":
            continue
        if re.search(r"SKTerminalDurumu\.ortak\.(durum|hataGoster)\(|\bdurum\.(durum|hataGoster)\(",
                     yorumsuz(p.read_text(encoding="utf-8"))):
            k.append(f"R TEK YAZAR: {p.name} emir formunun bandını yazıyor (kaynak kuralı yalnız formda ölçülü)")

    # K · kaldıraç tek kaynak (B99-a)
    yuva = yorumsuz(YUVA.read_text(encoding="utf-8"))
    servis_y = yorumsuz(SERVIS.read_text(encoding="utf-8"))
    tek = "durum.kusanilanKaldirac(servis.acikPozisyonlar)"
    if tek not in govde(emir, "private var baslik"):
        k.append("K BAŞLIK: NEW POSITION kaldıracı yuvayla aynı kaynaktan değil (açık pozisyonda başlık «—», yuva «1,0x»)")
    if re.search(r"durum\.kaldirac\b", emir) or re.search(r"durum\.kaldirac\b", yuva):
        k.append("K İKİ KAYNAK: başlık ya da yuva `durum.kaldirac`ı doğrudan okuyor")
    if not re.search(r"private\s+var\s+kaldirac\s*:\s*Double\?\s*\{\s*" + re.escape(tek) + r"\s*\}", yuva):
        k.append("K YUVA: yuvanın kaldıracı `kusanilanKaldirac` değil")
    if "SKAjan.kademe(kaldirac: kaldirac)" not in yuva:
        k.append("K KADEME: yuvanın sanat kademesi değerle aynı kaldıraçtan değil")
    if not re.search(r"func\s+kusanilanKaldirac\([^)]*\)\s*->\s*Double\?\s*\{\s*kaldirac\s*\?\?\s*Self\.sk1Pozisyonu\(acikPozisyonlar\)\?\.leverage\s*\}", durum):
        k.append("K SIRA: `kusanilanKaldirac` önce kotasyon, sonra açık SK_1 pozisyonu okumuyor")

    # T · tahta ayrıntısında klavye (B89)
    tahta = yorumsuz(TAHTA.read_text(encoding="utf-8"))
    bicim = govde(tahta, "static func klavye(")
    if "p.keyboard?.name" not in bicim or "SKKlavyeMerdiveni.kaldiracYazisi(" not in bicim:
        k.append("T BİÇİM: `SKTahtaSatiriBicim.klavye` sunucunun adı + `kaldiracYazisi` değil")
    if re.search(r'AppLocale\.t\(', bicim):
        k.append("T SÖZ: klavye satırına söz eklenmiş (pilot satırında sabit söz yok; önek Onay ister)")
    ayr = govde(tahta, "private func ayrinti(")
    i_k, i_p = ayr.find("SKTahtaSatiriBicim.klavye(satir"), ayr.find("SKTahtaSatiriBicim.pozisyon(satir")
    if i_k < 0:
        k.append("T AYRINTI: ayrıntı klavye satırını basmıyor (eksiltme)")
    elif i_p >= 0 and i_k > i_p:
        k.append("T SIRA: klavye satırı ayrıntının ilk satırı değil (pilot `BoardPanel.tsx:122`)")

    # I · SK·AI ⓘ ortalı (B18)
    ajan = yorumsuz(AJAN.read_text(encoding="utf-8"))
    cip = govde(ajan, "private var cipler: some View")
    if not re.search(r'SKBilgiDugmesi\(kimlik:\s*"agent\.reading"\)\s*\.frame\(minHeight:\s*RDLOlcu\.dokunmaTabani\)', cip):
        k.append("I ORTA: SK·AI ⓘ çiple aynı boy çerçevede değil — satırın tepesinde durur (M0 `items-center`)")
    if "SKAkisSatiri(" not in cip:
        k.append("I SARMA: SK·AI çipleri akış satırında değil (M0 `flex-wrap`, sarma BİLEREK)")
    if not re.search(r"static\s+let\s+dokunmaTabani\s*:\s*CGFloat\s*=\s*44\b", RDL_OLCU.read_text(encoding="utf-8")):
        k.append("I ÖLÇÜ: `RDLOlcu.dokunmaTabani` 44 değil (çip `minHeight: 44` ile eşit olmalı)")
    if "minHeight: 44" not in govde(yorumsuz(EMIR.read_text(encoding="utf-8")), "struct SKYuzdeCipi"):
        k.append("I ÖLÇÜ: `SKYuzdeCipi` boyu 44 değil — ⓘ çerçevesi çipten ayrıştı")

    # D · toplam maliyet dipnotu (KARAR 161 b)
    liste = govde(emir, "struct SKKotasyonListesi")
    i_d, i_b = liste.find('"sk.terminal.k.toplamDipnot"'), liste.find('"sk.terminal.k.battery"')
    if i_d < 0:
        k.append("D EKSİLTME: kotasyon listesinde «toplam maliyet» dipnotu yok (prototip + web var)")
    elif i_d < i_b:
        k.append("D YER: dipnot listenin dibinde değil (web: Battery satırından sonra)")
    if "SKKotasyonToplami.acipKapama(k)" not in liste:
        k.append("D TUTAR: dipnotun tutarı `SKKotasyonToplami.acipKapama` değil")
    if not re.search(r'SKYuzeyDurumu\(metin:\s*AppLocale\.t\("sk\.terminal\.k\.toplamDipnot"', liste):
        k.append("D ROL: dipnot formun öteki dipnotunun rolünde (`SKYuzeyDurumu`) değil")
    for dil, yol in (("en", EN), ("tr", TR)):
        metin = yol.read_text(encoding="utf-8")
        satir = re.findall(r'^"sk\.terminal\.k\.toplamDipnot" = "(.*)";$', metin, re.M)
        beklenen = ONAY286[dil].replace("{{cost}}", "%@")
        if satir != [beklenen]:
            k.append(f"D SÖZ {dil.upper()}: `sk.terminal.k.toplamDipnot` = {satir!r}, Onay 286 baytı {beklenen!r}")
        if "jupiterCompare" in metin:
            k.append(f"D AYNA {dil.upper()}: iOS'ta elle doğmuş dipnot anahtarı kaldı (söz Server kataloğundan aynalanır)")
        for w in WEB:
            f = w / dil / "terminalScreen.json"
            if f.is_file():
                webv = json.loads(f.read_text(encoding="utf-8")).get("order.jupiterCompare")
                if webv != ONAY286[dil]:
                    k.append(f"D WEB {dil.upper()}: {f.parent.parent.parent.parent.name} `order.jupiterCompare` = {webv!r} — "
                             "Onay 286 baytı değişti, iOS'u yeniden eşle")
                break

    # S · kayma satırı giriş + çıkış (KARAR 161 a)
    if not re.search(r'"sk\.terminal\.k\.slippage"[^\n]*deger:\s*d\(k\.map\(SKKotasyonToplami\.kayma\)\)', liste):
        k.append("S SATIR: «Kayma (tahmini)» giriş + çıkış tahmini değil (`SKKotasyonToplami.kayma`)")
    if re.search(r"k\?\.slippageUsd", liste):
        k.append("S SATIR: kotasyon listesi ham giriş kaymasını basıyor")
    if not re.search(r"var\s+exitSlippageUsd\s*:\s*Double\?\s*=\s*nil", govde(servis_y, "struct SKKotasyonDTO")):
        k.append("S DTO: `exitSlippageUsd` isteğe bağlı çözülmüyor (eski sunucu gövdesi kırılır)")

    # H · tetik kapanışı duyulur (KARAR 161 d)
    poz = yorumsuz(POZ.read_text(encoding="utf-8"))
    ws = govde(servis_y, "private func wsKapanis(")
    if not re.search(r"karneGoster\(k\)\s*tetikKapanisiniDuyur\(k\)", ws):
        k.append("H WS: gözcünün WS kapanışı duyurulmuyor (B104: ne ses ne satır)")
    if "tetikKapanisiniDuyur(k)" not in govde(servis_y, "func karneyiKayittanAl("):
        k.append("H 409: gözcü önce kapatınca (409 → kayıt) kapanış duyurulmuyor")
    if "tetikKapanisiniDuyur" in govde(servis_y, "func kapat(") or "tetikKapanisiniDuyur" in govde(poz, "private func kapat()"):
        k.append("H MANUEL: oyuncunun kendi CLOSE cevabı tetik haberi gibi duyuruluyor")
    duy = govde(servis_y, "private func tetikKapanisiniDuyur(")
    if "SKTetikKapanisi.ses(sebep: k.reason, net: k.pnlNetUsd)" not in duy or "SKSesCalar.ortak.cal(s.ses" not in duy:
        k.append("H SES: duyuru sesi `SKTetikKapanisi.ses` + `SKSesCalar` değil")
    if "tetikHaberiId != k.id" not in duy:
        k.append("H BİR KEZ: aynı kayıt iki yoldan gelince ses iki kez çalar")
    if "guard SFXManager.shared.sfxEnabled" not in govde(yorumsuz(SESCALAR.read_text(encoding="utf-8")), "func cal("):
        k.append("H AYAR: `SKSesCalar.cal` ses ayarını okumuyor (ses kapalıyken çalar)")
    haber = govde(poz, "private var tetikHaberi: String?")
    if "servis.tetikHaberiId == kayit.id" not in haber:
        k.append("H SATIR: karnenin haberi gözcü kaydına bağlı değil (manuel kapanış da haber basar)")
    for parca, ad in (("SKIslemSebebi.metin(kayit.reason)", "sebep etiketi"), ("kayit.marketId", "coin"),
                      ('"sk.terminal.long"', "yön"), ("SKSanalDolar.pnl(kayit.pnlNetUsd", "net tutar")):
        if parca not in haber:
            k.append(f"H SATIR: haber {ad} taşımıyor ({parca})")
    anahtarlar = set(re.findall(r'AppLocale\.t\("([^"]+)"', haber))
    if anahtarlar - {"sk.terminal.long", "sk.terminal.short"}:
        k.append(f"H SÖZ: haber yeni söz kullanıyor {sorted(anahtarlar)} (yalnız var olan etiketler)")
    if not re.search(r"if\s+let\s+h\s*=\s*tetikHaberi\s*\{\s*SKYuzeyDurumu\(metin:\s*h", govde(poz, "struct SKKapanisKarnesi")):
        k.append("H SATIR: karne haberi kendi tek satırında (`SKYuzeyDurumu`) basmıyor")
    for p in sorted((SK / "Terminal").glob("*.swift")):
        if re.search(r"UNUserNotificationCenter|UNMutableNotificationContent", yorumsuz(p.read_text(encoding="utf-8"))):
            k.append(f"H PUSH: {p.name} bildirim kuruyor (SK push politikası «üç an»)")

    p = probe(k)
    if p is None:
        print("🔴 VAKUM: swiftc bulunamadı (DEVELOPER_DIR?) — R davranışı ÖLÇÜLEMEDİ")
        return 2
    if k:
        for s in k:
            print(f"🔴 {s}")
        return 1
    vektor = PROBE.count('bak("')
    print(f"✅ X286 TERMİNAL FORM: ret bandı kaynağını bilir — tazeleme yalnız kotasyon bandını siler, "
          f"açılış reddi basışa / girdiye dek kalır ({vektor} vektör) · "
          f"başlık = yuva kaldıracı (tek kaynak) · tahta ayrıntısı «ad · kaldıraç» (yeni + eski gövde) · "
          f"SK·AI ⓘ çip boyunda ortalı · tetik kapanışı ses + tek satır (9 vaka, push yok) · kayma giriş + çıkış (alanlı / alansız) · toplam maliyet dipnotu Onay 286 baytı "
          + " ".join(f"{d.upper()} {hashlib.sha256(v.encode()).hexdigest()[:12]}" for d, v in ONAY286.items()))
    return 0


if __name__ == "__main__":
    sys.exit(main())

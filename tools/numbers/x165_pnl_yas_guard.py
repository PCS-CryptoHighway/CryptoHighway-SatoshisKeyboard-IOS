#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X165 (KARAR 153 K3): SK_1 pozisyon PnL'i ve üst bar uPnL'i canlı ve YAŞLI

Server SK_1 net PnL'ini gözcüden WS `pnlUpdate` ile yayar (`pcs`, fiyat anı `asOf`), listeye `pnlAsOf` koyar
(`X165-S-SOZLESME.md`). iOS çözücüsü `pnl` istiyordu → her yayın sessizce düşüyor, satır 30 sn önbelleğe dek donuk
duruyordu. Kural: istemci yalnız YAZAR ve yaşı söyler (hesaplamaz, 455); `şimdi − asOf > 5 sn` → soluk + «son görülen
· N sn»; an yoksa sayı aynen, katman yok.

  D  DAVRANIŞ (swiftc probe) — `PnlYas.hal`: taze → düz · sınır 5 sn taze · 5,001 sn → soluk 5 · 6 sn → soluk 6 ·
     an yok / boş / bozuk → yasYok · kesirsiz ISO okunur · ileri an (saat kayması) taze; `an` ms hassas;
     `sonrakiUyanis` takvimi: an yok →
     hiç · taze → yalnız eşik anı · soluk → sonraki tam saniye (sabit 1 sn kadans yok).
  R  SÖZLEŞME — `pnlUpdate` alanı `pcs` (`pnl` değil) ve `asOf` taşınır; `equityUpdate` `asOf` taşınır.
     KAPI (orkestra kapsam kararı): kare YALNIZ `rulesVersion == "SK_1"` ise yayılır — etiketsiz (CH_13) kare
     satıra yazmaz (Classic yerel kural yolu ölçülmeden değişmez; CH_13 canlı yolu X185).
  P  POZİSYON — `applyPnL` YALNIZ satırı yazar (PnL + yaş): `.uPnlUpdated` yaymaz, üst bar toplamına dokunmaz
     (KARAR 153 K2 / KARAR 61: toplamı Server kurar); `setPositions` yaşı seçilen değerle seçer (X159 kuralı);
     `Position.pnlAsOf` add-only; X189: istemci satır toplamı yayını (`.uPnlUpdated`) HİÇ yok.
  U  ÜST BAR — `unrealizedPnlAn`ı YALNIZ başlığın tek yazıcısı `basligiYaz()` yazar, Server'ın son equity `asOf`'undan
     (`PnlYas.baslikAni` ile: açık pozisyon 0 iken an yok — B1); equity yayını ve pozisyon sayısı ikisi de
     `basligiYaz()`a gider (X189: REST yolu kalktı, değer ile an aynı yayından); sayı uygulamanın tek `positionsVM`'inden
     bağlanır; `rulesVersion` seçimi YOK. Değerin tek kaynaklılığı: `x189_ust_bar_guard`.
  G  GÖRÜNÜM (rol süpürmesi) — katman `PnlYas.hal` + 0.6 + `sk.terminal.sonGorulenKisa` + hareket kanonu
     (`RDLMotion.state`), an yoksa katman yok; Classic kart + liste çekirdeği; Pro'da ve Wallet'ta HER uPnL
     `Text(pnlString)` katmanlı; başlık uPnL parası katmanlı.
  V1 VAKUM — kaynaklar okunur, probe derlenir; okunamayan = 🔴.

Koşum: python3 tools/numbers/x165_pnl_yas_guard.py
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

# `SK_X165_KOK`: mutasyon sınavının geçici kopyası (yalnız `*_mutasyon.py`).
KOK = Path(os.environ.get("SK_X165_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
YAS = UYG / "ViewModel" / "PnlYas.swift"
TAZELIK = UYG / "SK" / "Cekirdek" / "SKTerminalTazelik.swift"
RTS = UYG / "Service" / "RealTime" / "RealTimeService.swift"
POZ = UYG / "ViewModel" / "PositionsViewModel.swift"
MODEL = UYG / "Model" / "Position.swift"
RTVM = UYG / "ViewModel" / "RealTimeViewModel.swift"
KATMAN = UYG / "Components" / "Common" / "SKPnlYasi.swift"
KART = UYG / "Components" / "CryptoMarket" / "Positions" / "PositionsCard.swift"
CEKIRDEK = UYG / "Components" / "Common" / "PositionsListCore.swift"
PRO = UYG / "View" / "Main" / "Terminal" / "CryptoView.swift"
WALLET = UYG / "View" / "Main" / "Profile" / "ProfileSubViews" / "Wallet.swift"
BASLIK = UYG / "NewComponents" / "Activity" / "HeaderView.swift"
KOORD = UYG / "Coordinators" / "AppCoordinator.swift"
SAYFA = UYG / "View" / "Main" / "Terminal" / "SKKapatOnaySayfasi.swift"
SAYFA_AN = {"realTimeVM.unrealizedPnlAn", "ozet.an"}   # ozet = Market.yonPnl (Onay 295 Ş3 kapı 3)
PROBE = Path(__file__).resolve().parent / "x165_pnl_yas_probe.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"

T0 = 1_794_571_200.5
ISO = "2026-11-13T12:00:00.500Z"
HAL = [
    dict(asOf=ISO, simdi=T0 + 1),                       # taze → düz
    dict(asOf=ISO, simdi=T0 + 5.0),                     # sınır dahil taze
    dict(asOf=ISO, simdi=T0 + 5.001),                   # bayat → soluk, tam saniye 5
    dict(asOf=ISO, simdi=T0 + 6),                       # 6. sn → soluk + yaş
    dict(asOf=ISO, simdi=T0 + 36.4),                    # X159 donukluğu kadar → soluk 36
    dict(asOf=None, simdi=T0),                          # an yok → sayı aynen
    dict(asOf="", simdi=T0),                            # boş an → an yok
    dict(asOf="bozuk", simdi=T0),                       # okunamayan an → an yok («—» yok)
    dict(asOf="2026-11-13T12:00:00Z", simdi=T0 + 6.5),  # kesirsiz ISO okunur → 7 sn
    dict(asOf=ISO, simdi=T0 - 2),                       # ileri an (saat kayması) → taze
]
HAL_BEKLENEN = ["taze", "taze", "soluk:5", "soluk:6", "soluk:36", "yasYok", "yasYok", "yasYok", "soluk:7", "taze"]
AN = [ISO, None, "2026-11-13T12:00:03.250Z"]
AN_BEKLENEN = [T0, None, T0 + 2.75]
# Takvim (sabit 1 sn kadans yok — `countdown_kadans`): an yok → hiç · taze → yalnız eşik anı · soluk → sonraki tam saniye.
UYANIS = [dict(an=None, simdi=T0), dict(an=T0, simdi=T0 + 1), dict(an=T0, simdi=T0 + 5.001), dict(an=T0, simdi=T0 + 6.4)]
UYANIS_BEKLENEN = [None, T0 + 5.001, T0 + 6, T0 + 7]
# Başlık anı (B1): açık pozisyon 0 → an yok (equity anı olsa da) · > 0 → equity anı · equity anı yoksa yok.
BASLIK_AN = [dict(an=T0, acik=0), dict(an=T0, acik=1), dict(an=None, acik=2), dict(an=T0, acik=3), dict(an=None, acik=0)]
BASLIK_AN_BEKLENEN = [None, T0, None, T0, None]


def yorumsuz(t: str) -> str:
    return re.sub(r"//[^\n]*", "", t)


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"{p.name} okunamadı: {e}")
        return ""


def govde(t: str, imza: str) -> str | None:
    i = t.find(imza)
    if i < 0:
        return None
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[j:k + 1]
    return None


def esit(a, b) -> bool:
    if a is None or b is None:
        return a is None and b is None
    return abs(float(a) - float(b)) < 1e-6


def davranis(yasa: dict[str, list[str]], yas: str, tazelik: str) -> None:
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    ozet = hashlib.sha256(yas.encode() + tazelik.encode() + PROBE.read_bytes()).hexdigest()[:16]
    onbellek = Path(tempfile.gettempdir()) / f"sk-x165-{ozet}"
    with tempfile.TemporaryDirectory(prefix="sk-x165-") as d:
        if not onbellek.is_file():
            (Path(d) / "a.swift").write_text(yas, encoding="utf-8")
            (Path(d) / "b.swift").write_text(tazelik, encoding="utf-8")
            cikti = Path(d) / "probe"
            try:
                r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(Path(d) / "a.swift"), str(Path(d) / "b.swift"),
                                    str(PROBE), "-o", str(cikti)], capture_output=True, text=True, env=env, timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşmadı: {e}")
                return
            if r.returncode != 0:
                h = [l for l in r.stderr.splitlines() if "error:" in l] or r.stderr.strip().splitlines() or ["?"]
                yasa["D"].append(f"probe derlenmedi: {h[0][-220:]}")
                return
            cikti.replace(onbellek)
        g = Path(d) / "girdi.json"
        g.write_text(json.dumps({"hal": HAL, "an": AN, "uyanis": UYANIS, "baslik": BASLIK_AN}), encoding="utf-8")
        k = subprocess.run([str(onbellek), str(g)], capture_output=True, text=True, timeout=120)
    if k.returncode != 0:
        yasa["D"].append(f"probe çöktü ({k.returncode}): {k.stderr.strip()[-200:]}")
        return
    c = json.loads(k.stdout)
    for ad, cikan, beklenen, kiyas in (("hal", c.get("hal", []), HAL_BEKLENEN, lambda a, b: a == b),
                                       ("an", c.get("an", []), AN_BEKLENEN, esit),
                                       ("uyanis", c.get("uyanis", []), UYANIS_BEKLENEN, esit),
                                       ("baslik", c.get("baslik", []), BASLIK_AN_BEKLENEN, esit)):
        if len(cikan) != len(beklenen):
            yasa["D"].append(f"{ad}: {len(cikan)} cevap · {len(beklenen)} vaka")
            continue
        for i, (a, b) in enumerate(zip(cikan, beklenen)):
            if not kiyas(a, b):
                yasa["D"].append(f"{ad} vaka {i}: çıkan {a} · beklenen {b}")


def sozlesme(yasa: dict[str, list[str]], t: str) -> None:
    t = yorumsuz(t)
    p = govde(t, "private struct PnlUpdatePayload")
    if p is None or not re.search(r"\blet\s+pcs\s*:\s*String\b", p) or re.search(r"\blet\s+pnl\s*:", p):
        yasa["R"].append("`pnlUpdate` çözücüsü Server alanı `pcs`'i okumuyor (`pnl` hiç gönderilmez → yayın düşer)")
    if p is None or not re.search(r"\blet\s+asOf\s*:\s*String\?", p) or "Decimal(string: pcs," not in p:
        yasa["R"].append("`pnlUpdate` çözücüsü `asOf`'u almıyor ya da değeri `pcs`'ten okumuyor")
    if p is None or not re.search(r"\blet\s+rulesVersion\s*:\s*String\?", p) or not re.search(
            r"PnlUpdateEnvelope\.self,\s*from:\s*data\s*\),\s*env\.payload\.rulesVersion\s*==\s*\"SK_1\"\s*\{", t):
        yasa["R"].append("etiketsiz (CH_13) `pnlUpdate` karesi de satıra yayılıyor — kapı `rulesVersion == \"SK_1\"` yok")
    if not re.search(r"PnlUpdate\([\s\S]{0,200}?asOf:\s*env\.payload\.asOf", t):
        yasa["R"].append("`PnlUpdate` yayının `asOf`'unu taşımıyor")
    e = govde(t, "private struct EquityUpdatePayload")
    if e is None or not re.search(r"\blet\s+asOf\s*:\s*String\?", e) or not re.search(r"asOf:\s*asOf\s*\)", e):
        yasa["R"].append("`equityUpdate` çözücüsü `asOf`'u almıyor ya da domaine taşımıyor")


def pozisyon(yasa: dict[str, list[str]], t: str, model: str) -> None:
    t = yorumsuz(t)
    if not re.search(r"\bvar\s+pnlAsOf\s*:\s*String\?\s*=\s*nil", yorumsuz(model)):
        yasa["P"].append("`Position.pnlAsOf` (add-only, opsiyonel) yok")
    a = govde(t, "func applyPnL(")
    if a is None or "p.pnlAsOf = update.asOf" not in a or not re.search(r"canliPnl\[update\.positionId\]\s*=\s*\(pnlString,\s*Date\(\)\.timeIntervalSince1970,\s*update\.asOf\)", a):
        yasa["P"].append("`applyPnL` yaşı yayından yazmıyor (satır ya da canlı kayıt)")
    if a is None or re.search(r"uPnlUpdated|totalPnl|projectedUsd|unrealizedPnl|NotificationCenter", a):
        yasa["P"].append("`applyPnL` üst bar toplamını yazıyor/yayıyor (KARAR 153 K2: toplamı Server kurar, istemci toplamaz)")
    s = govde(t, "private func setPositions(")
    if s is None or not re.search(r"p\.pnlAsOf\s*=\s*CanliOncelik\.secim\(yanit:\s*pos\.pnlAsOf,\s*canli:\s*c\.map\s*\{\s*\$0\.asOf\s*\},\s*canliAn:\s*c\?\.an", s):
        yasa["P"].append("`setPositions(OPEN)`: yaş, seçilen değerle (X159 kuralı) seçilmiyor")
    if re.search(r"uPnlUpdated|\"totalPnl\"", t):
        yasa["P"].append("istemci satır toplamı yayını (`.uPnlUpdated` / `totalPnl`) geri geldi (X189: başlığın tek kaynağı Server)")


def ust_bar(yasa: dict[str, list[str]], t: str, koord: str) -> None:
    t = yorumsuz(t)
    if not re.search(r"@Published\s+var\s+unrealizedPnlAn\s*:\s*TimeInterval\?\s*=\s*nil", t):
        yasa["U"].append("`RealTimeViewModel.unrealizedPnlAn` yok")
    yaz = govde(t, "private func basligiYaz(")
    if yaz is None or not re.search(r"let\s+an\s*=\s*PnlYas\.baslikAni\(equityAn:\s*PnlYas\.an\(sonEquity\?\.asOf\),\s*acikPozisyon:\s*n\)"
                                    r"[\s\S]{0,80}?unrealizedPnlAn\s*=\s*an", yaz) or "let n = acikPozisyonSayisi" not in yaz:
        yasa["U"].append("başlığın yazıcısı uPnL yaşını `PnlYas.baslikAni(Server asOf, açık pozisyon)`'la yazmıyor")
    eq = re.search(r"equityUpdates[\s\S]*?\.store\(in:", t)
    if not eq or not re.search(r"self\.sonEquity\s*=\s*update\s*self\.basligiYaz\(\)", eq.group(0)):
        yasa["U"].append("equity yayını başlığın tek yazıcısına (`sonEquity` + `basligiYaz()`) gitmiyor")
    if "uPnlUpdated" in t:
        yasa["U"].append("REST `.uPnlUpdated` sink'i geri geldi (X189: başlığın tek kaynağı Server)")
    bag = govde(t, "func baglaAcikPozisyonlar(")
    if bag is None or not re.search(r"self\.acikPozisyonSayisi\s*=\s*n\s*self\.basligiYaz\(\)", bag):
        yasa["U"].append("pozisyon sayısı değişince başlık yeniden yazılmıyor (`baglaAcikPozisyonlar` → `basligiYaz()`; 0'da an yok)")
    yazicilar = re.findall(r"(?:self\.)?\bunrealizedPnlAn\s*=\s*(\w+)", t)
    if yazicilar != ["an"]:
        yasa["U"].append(f"uPnL yaşının yazıcıları {yazicilar} (beklenen: yalnız `basligiYaz()` içindeki `an`)")
    if not re.search(r"realTimeVM\.baglaAcikPozisyonlar\(positionsVM\.\$openPositions\.map\(\\\.count\)", yorumsuz(koord)):
        yasa["U"].append("`AppCoordinator` başlığa açık pozisyon sayısını bağlamıyor (tek `positionsVM`)")
    if "rulesVersion" in t:
        yasa["U"].append("`RealTimeViewModel` `rulesVersion`'a göre seçiyor (KARAR 153 Ek: istemci seçmez, toplamaz)")

def gorunum(yasa: dict[str, list[str]], katman: str, kart: str, cekirdek: str, pro: str, wallet: str, baslik: str) -> None:
    k = yorumsuz(katman)
    if re.search(r"\.periodic\(", k) or re.search(r"if\s+let\s+an\s*\{", k):
        yasa["G"].append("`SKPnlYasi`: sabit kadans ya da an'a göre iki dallı ağaç (kimlik yeniden kurulur) geri geldi")
    for parca, neden in ((r"TimelineView\(PnlYasTakvimi\(an:\s*an\)\)", "takvim `PnlYasTakvimi` değil"),
                         (r"PnlYas\.sonrakiUyanis\(an:\s*an,", "takvim uyanışı `PnlYas.sonrakiUyanis`ten değil"),
                         (r"case\s+\.lowFrequency\s*=\s*mode[\s\S]{0,160}?CountdownCadence\.coarse", "düşük frekans kipi seyrekleşmiyor"),
                         (r"PnlYas\.hal\(an:\s*an,\s*simdi:\s*ctx\.date\.timeIntervalSince1970\)", "hâl `PnlYas.hal`'den değil"),
                         (r"\.opacity\(hal\.solukMu\s*\?\s*PnlYas\.solukGorunurluk\s*:\s*1\)", "soluk oran 0.6 kanonundan değil"),
                         (r"SKYuzeyDurumu\(metin:\s*AppLocale\.t\(\"sk\.terminal\.sonGorulenKisa\",\s*saniye\)\)", "yaş satırı X150 rolü/sözü değil"),
                         (r"\.animation\(RDLMotion\.honest\(RDLMotion\.state\),\s*value:\s*hal\.solukMu\)", "soluklaşma geçişi hareket kanonunda değil")):
        if not re.search(parca, k):
            yasa["G"].append(f"`SKPnlYasi`: {neden}")
    if ".skPnlYasi(an: PnlYas.an(pnlAsOf))" not in yorumsuz(kart):
        yasa["G"].append("Classic pozisyon kartının PnL'i yaş katmanı taşımıyor")
    if "pnlAsOf: position.pnlAsOf" not in yorumsuz(cekirdek):
        yasa["G"].append("liste çekirdeği satırın anını karta vermiyor")
    for ad, t in (("Pro (CryptoView)", pro), ("Wallet", wallet)):
        t = yorumsuz(t)
        metin = len(re.findall(r"Text\(pnlString\)", t))
        katmanli = len(re.findall(r"Text\(pnlString\)(?:\s*\.[^\n]*\n){1,8}?\s*\.skPnlYasi\(an:\s*realTimeVM\.unrealizedPnlAn", t))
        if metin == 0 or katmanli != metin:
            yasa["G"].append(f"{ad}: uPnL değeri {metin} yerde, yaş katmanlı {katmanli}")
    # X403 · Onay 294 3.a: Pro'nun «hepsini kapat» sayfası paylaşılan görünüme taşındı; an çağırandan gelir.
    try:
        sayfa = yorumsuz(SAYFA.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"SKKapatOnaySayfasi okunamadı: {e}")
        sayfa = ""
    if sayfa:
        metin = len(re.findall(r"Text\(pnlString\)", sayfa))
        katmanli = len(re.findall(r"Text\(pnlString\)(?:\s*\.[^\n]*\n){1,8}?\s*\.skPnlYasi\(an:\s*pnlAn,", sayfa))
        if metin == 0 or katmanli != metin:
            yasa["G"].append(f"paylaşılan kapatma sayfası: uPnL değeri {metin} yerde, yaş katmanlı {katmanli}")
        cagri = []
        for c in UYG.rglob("*.swift"):
            cs = yorumsuz(c.read_text(encoding="utf-8", errors="replace"))
            cagri += [(c.name, a_.strip()) for a_ in re.findall(r"SKKapatOnaySayfasi\([\s\S]*?\bpnlAn:\s*([^,\n]+),", cs)]
        if not cagri:
            yasa["G"].append("paylaşılan kapatma sayfasını çağıran yok")
        if any(a_ == "ozet.an" for _, a_ in cagri):
            try:
                piy = yorumsuz((UYG / "View" / "Main" / "Market" / "PiyasaKapatTuslari.swift").read_text(encoding="utf-8"))
            except OSError as e:
                piy = ""
                yasa["V1"].append(f"PiyasaKapatTuslari okunamadı: {e}")
            yp = govde(piy, "static func yonPnl(") or ""
            if "let ozet = Self.yonPnl(kume)" not in piy or "kume.compactMap { PnlYas.an($0.pnlAsOf) }" not in yp \
                    or "anlar.min()" not in yp or "guard let kume else { return (0, false, nil) }" not in yp:
                yasa["G"].append("Piyasa yön sayfasının anı satırların EN ESKİ anından değil (Onay 295 Ş3 kapı 3)")
        for ad, a_ in cagri:
            if a_ not in SAYFA_AN:
                yasa["G"].append(f"{ad}: paylaşılan sayfaya an olarak `{a_}` geçiyor (izinli: {sorted(SAYFA_AN)})")
    u = govde(yorumsuz(baslik), "struct HeaderUPNL")
    if u is None or ".skPnlYasi(an: realTimeVM.unrealizedPnlAn" not in u:
        yasa["G"].append("başlık uPnL parası yaş katmanı taşımıyor")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("D", "R", "P", "U", "G", "V1")}
    yas, tazelik = oku(YAS, yasa), oku(TAZELIK, yasa)
    rts, poz, model, rtvm, koord = oku(RTS, yasa), oku(POZ, yasa), oku(MODEL, yasa), oku(RTVM, yasa), oku(KOORD, yasa)
    katman, kart, cekirdek = oku(KATMAN, yasa), oku(KART, yasa), oku(CEKIRDEK, yasa)
    pro, wallet, baslik = oku(PRO, yasa), oku(WALLET, yasa), oku(BASLIK, yasa)
    if yas and tazelik:
        davranis(yasa, yas, tazelik)
    if rts:
        sozlesme(yasa, rts)
    if poz and model:
        pozisyon(yasa, poz, model)
    if rtvm and koord:
        ust_bar(yasa, rtvm, koord)
    if all((katman, kart, cekirdek, pro, wallet, baslik)):
        gorunum(yasa, katman, kart, cekirdek, pro, wallet, baslik)
    if any(yasa.values()):
        print("🔴 X165 PNL YAŞI")
        for k, l in yasa.items():
            for h in l:
                print(f"   · {k} · {h}")
        return 1
    print(f"✅ x165_pnl_yas: D swiftc {len(HAL) + len(AN) + len(UYANIS) + len(BASLIK_AN)} vaka · R `pcs` + `asOf` + yalnız SK_1 karesi · P yalnız satır (toplam yaymaz), yaş X159 "
          "seçimiyle · U tek yazıcı Server `asOf`'u (0 pozisyonda yok), REST toplamı yok, rulesVersion seçimi yok · G kart + Pro ×2 + Wallet ×2 + başlık")
    return 0


if __name__ == "__main__":
    sys.exit(main())

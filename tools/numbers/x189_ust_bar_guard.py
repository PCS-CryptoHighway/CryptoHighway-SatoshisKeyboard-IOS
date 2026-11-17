#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X189 (KARAR 153 K2 + Ek): üst bar toplamının TEK kaynağı Server

X165-i canlı karesi (B3, 11-13): başlıktaki «uPNL» hücresi açılışta ve her REST yenilemesinde iki anlam arasında
oynuyordu — REST yolu (`PositionsViewModel` → `.uPnlUpdated`) `projectedUsd`'ye istemcinin SATIR PnL TOPLAMINI
(−1,22), equity yolu Server'ın `projectedP1x`'ini (bakiye + teminat + PnL = 6.995) yazıyordu. 1.3 (RN + Server)
ölçümü: hücre öngörülen varlığı gösterir (`hasPositions ? projectedUsd : '-'`), renk gerçekleşmemiş PnL'den.
Kural: istemci toplamaz, seçmez; başlık yalnız Server'ın son `equityUpdate`'inden.

  T  TEK YAZICI — `projectedUsd` · `unrealizedPnl` · `unrealizedPnlAn` uygulamada YALNIZ `RealTimeViewModel.basligiYaz()`
     içinde yazılır (her biri bir kez), kaynakları `sonEquity` (`projected` → `PnlYas.baslikDegeri`, `unrealizedPnl`,
     `asOf`); `sonEquity`yi yalnız equity yayını (`= update`) ve sıfıra düşüş (`= nil`) yazar.
  Y  TOPLAM YOK — uygulamada `.uPnlUpdated` / `"totalPnl"` yok; `PositionsViewModel` satır PnL'ini toplamaz
     (`openPositions.reduce`/`pnlUsd` toplamı yok); `rulesVersion` seçimi yok.
  S  SIFIR — pozisyon sayısı sink'i `PnlYas.equitySilinir(onceki:simdi:)` ile (bilinen > 0 → 0 düşüşü) `sonEquity`yi
     siler, sonra `basligiYaz()`; başlık «"0" → "-"» kuralını korur (1.3 eşi).
  D  DAVRANIŞ (swiftc probe) — `baslikDegeri`: yok → "0" · 0 → "0" · Server metni aynen (6995.12 · -1.22 · 12.5);
     `equitySilinir`: 1→0 ve 7→0 evet · 0→0 · 0→3 · 2→1 · 3→3 hayır.
  E  ETİKET (X213 · DERSLER KARAR 157 b, Onay 281) — başlık hücresi (`HeaderUPNL`) TOPLAMDIR: etiketi «EQUITY»
     (`header.coin.equity`, EN = TR), değeri `projectedUsd` aynen, rengi NÖTR (`HeaderCoin` varsayılanı; `valueColor`
     yok, kâr/zarar rengi yok — `renk_rolu`); «uPNL» etiketi yalnız gerçekleşmemiş PnL'i (`realTimeVM.unrealizedPnl`)
     gösteren dosyalarda, toplamı (`projectedUsd`) okuyan dosyada asla.
  K  KAYNAK (X214 ölçümü, orkestra 206fb836 onayı) — S'nin «bilinen düşüş»ü açık pozisyon SAYISININ ekrandan bağımsız
     bilinmesine dayanır: Server her bağlantıyı `{pcs, activeMissions, presence}` aboneliğiyle başlatır, her abonelikte
     `positionsReady`, her açılış/kapanışta (`activeMissions:change` CREATED/CLOSED) `positionsDirty` yollar; iOS
     `RealTimeService` ikisini yayınlara geçirir, `PositionsViewModel.subscribeToPositionUpdates` İKİSİNDE de
     `refreshPositions(targetStatus: "OPEN", forceRefresh: true)` koşar. Server kökü `tools/ortak/sunucu_kok` (tek
     kapı), okunamazsa ÖLÇÜLEMEDİ. ⓘ Hedefsiz (`targetStatus`suz) `refreshPositions` çağrısı ÖLÜ koddur
     (`guard let status = targetStatus else { return }`): kırmızı değil, dosya:satır bilgi satırında görünür (kuyruk).
  V1 VAKUM — kaynaklar okunur, probe derlenir; okunamayan = 🔴/ÖLÇÜLEMEDİ.

Koşum: python3 tools/numbers/x189_ust_bar_guard.py · Mutasyon: `x189_ust_bar_mutasyon.py`.
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

KOK = Path(os.environ.get("SK_X189_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
YAS = UYG / "ViewModel" / "PnlYas.swift"
TAZELIK = UYG / "SK" / "Cekirdek" / "SKTerminalTazelik.swift"
RTVM = UYG / "ViewModel" / "RealTimeViewModel.swift"
POZ = UYG / "ViewModel" / "PositionsViewModel.swift"
BASLIK = UYG / "NewComponents" / "Activity" / "HeaderView.swift"
RTS = UYG / "Service" / "RealTime" / "RealTimeService.swift"
SRV_WSS = "src/sockets/wssOnline.ts"
SOZ = {d: UYG / "Localization" / f"{d}.lproj" / "Localizable.strings" for d in ("en", "tr")}
# «uPNL» etiketinin uygulamadaki biçimleri (Localizable değeri «uPNL…» olan anahtarlar + düz metin).
UPNL_ETIKETLERI = (r'"header\.coin\.upnl"', r'"pro\.hud\.upnlSim"', r'AppLocale\.t\("uPNL"\)', r'Text\("uPNL"\)')
PROBE = Path(__file__).resolve().parent / "x189_ust_bar_probe.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
YASALAR = ("T", "Y", "S", "D", "E", "K", "V1")

DEGER = [None, "0", "6995.12", "-1.22", "12.50"]
DEGER_BEKLENEN = ["0", "0", "6995.12", "-1.22", "12.5"]
SIL = [[1, 0], [7, 0], [0, 0], [0, 3], [2, 1], [3, 3]]
SIL_BEKLENEN = [True, True, False, False, False, False]


# Onay 294 · 3.a — paylaşılan «hepsini kapat» sayfası; uPNL değeri çağırandan gelir (izinli argümanlar).
PAYLASILAN_SAYFA = "SKKapatOnaySayfasi.swift"
PAYLASILAN_PNL = {"realTimeVM.unrealizedPnl", "ozet.pnl"}   # ozet = Market.yonPnl: süzülen satırların pnlUsd toplamı (Onay 295)


def yorumsuz(s: str) -> str:
    return re.sub(r"//[^\n]*", "", s)


def govde(t: str, imza: str) -> str | None:
    i = t.find(imza)
    if i < 0:
        return None
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        d += {"{": 1, "}": -1}.get(t[k], 0)
        if d == 0:
            return t[j:k + 1]
    return None


def davranis(yasa: dict[str, list[str]]) -> int:
    with tempfile.TemporaryDirectory(prefix="sk-x189-") as d:
        (Path(d) / "a.swift").write_text(YAS.read_text(encoding="utf-8"), encoding="utf-8")
        (Path(d) / "b.swift").write_text(TAZELIK.read_text(encoding="utf-8"), encoding="utf-8")
        cikti = Path(d) / "probe"
        try:
            r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(Path(d) / "a.swift"), str(Path(d) / "b.swift"), str(PROBE),
                                "-o", str(cikti)], capture_output=True, text=True, env=dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR), timeout=600)
        except (OSError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc koşmadı: {e}")
            return 0
        if r.returncode != 0:
            h = [l for l in r.stderr.splitlines() if "error:" in l] or ["?"]
            yasa["D"].append(f"probe derlenmedi: {h[0][-220:]}")
            return 0
        g = Path(d) / "g.json"
        g.write_text(json.dumps({"deger": DEGER, "sil": SIL}), encoding="utf-8")
        k = subprocess.run([str(cikti), str(g)], capture_output=True, text=True, timeout=60)
        if k.returncode != 0:
            yasa["D"].append("probe çöktü: " + k.stderr[-300:])
            return 0
        c = json.loads(k.stdout)
    for ad, gercek, beklenen, girdi in (("baslikDegeri", c["deger"], DEGER_BEKLENEN, DEGER), ("equitySilinir", c["sil"], SIL_BEKLENEN, SIL)):
        for i, (x, y) in enumerate(zip(gercek, beklenen)):
            if x != y:
                yasa["D"].append(f"{ad}({girdi[i]}): beklenen {y!r} · gerçek {x!r}")
        if len(gercek) != len(beklenen):
            yasa["D"].append(f"{ad}: {len(gercek)} cevap ({len(beklenen)} beklenir)")
    return len(DEGER) + len(SIL)


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    metin = {}
    for p in (YAS, TAZELIK, RTVM, POZ, BASLIK, PROBE):
        try:
            metin[p] = yorumsuz(p.read_text(encoding="utf-8"))
        except OSError as e:
            yasa["V1"].append(f"{p.name} okunamadı: {e}")
    vaka = 0
    if not yasa["V1"]:
        t, poz, bas = metin[RTVM], metin[POZ], metin[BASLIK]
        yaz = govde(t, "private func basligiYaz(") or ""
        if not yaz:
            yasa["T"].append("`RealTimeViewModel.basligiYaz()` yok")
        for alan, kaynak in (("projectedUsd", r"PnlYas\.baslikDegeri\(projected:\s*sonEquity\?\.projected\)"),
                             ("unrealizedPnl", r"sonEquity\?\.unrealizedPnl\s*\?\?\s*0"),
                             ("unrealizedPnlAn", r"PnlYas\.an\(sonEquity\?\.asOf\)")):
            if len(re.findall(rf"\b{alan}\s*=(?!=)", t)) != 1 or len(re.findall(rf"\b{alan}\s*=(?!=)", yaz)) != 1:
                yasa["T"].append(f"`{alan}` başlığın tek yazıcısı dışında da yazılıyor ya da hiç yazılmıyor (beklenen: yalnız `basligiYaz` içinde 1)")
            if not re.search(kaynak, yaz):
                yasa["T"].append(f"`{alan}` Server'ın son toplamından (`sonEquity`) okunmuyor")
        for dosya in UYG.rglob("*.swift"):
            if dosya == RTVM:
                continue
            s = dosya.read_text(encoding="utf-8", errors="replace")
            if re.search(r"\.(projectedUsd|unrealizedPnlAn)\s*=(?!=)|realTimeVM\.unrealizedPnl\s*=(?!=)", s):
                yasa["T"].append(f"{dosya.relative_to(KOK)} başlık değerini yazıyor (tek yazıcı `basligiYaz`)")
        sonEq = re.findall(r"\bsonEquity\s*=(?!=)\s*(\w+)", t)
        if sorted(sonEq) != ["nil", "update"]:
            yasa["T"].append(f"`sonEquity` yazıcıları {sonEq} (beklenen: equity `update` + sıfıra düşüş `nil`)")
        eq = re.search(r"equityUpdates[\s\S]*?\.store\(in:", t)
        if not eq or not re.search(r"self\.sonEquity\s*=\s*update\s*self\.basligiYaz\(\)", eq.group(0)):
            yasa["T"].append("equity yayını `sonEquity` + `basligiYaz()` yolunda değil")
        for dosya in UYG.rglob("*.swift"):
            s = yorumsuz(dosya.read_text(encoding="utf-8", errors="replace"))
            if re.search(r"uPnlUpdated|\"totalPnl\"", s):
                yasa["Y"].append(f"{dosya.relative_to(KOK)} istemci toplamı yayınını (`.uPnlUpdated`/`totalPnl`) taşıyor")
        if re.search(r"openPositions\.reduce|pnlUsd\)\s*\?\?\s*0\)\s*\}", poz):
            yasa["Y"].append("`PositionsViewModel` satır PnL'ini topluyor (KARAR 153 K2: toplamı Server kurar)")
        if "rulesVersion" in t:
            yasa["Y"].append("`RealTimeViewModel` `rulesVersion`'a göre seçiyor")
        bag = govde(t, "func baglaAcikPozisyonlar(") or ""
        if not re.search(r"if\s+PnlYas\.equitySilinir\(onceki:\s*self\.acikPozisyonSayisi,\s*simdi:\s*n\)\s*\{\s*self\.sonEquity\s*=\s*nil\s*\}"
                         r"\s*self\.acikPozisyonSayisi\s*=\s*n\s*self\.basligiYaz\(\)", bag):
            yasa["S"].append("pozisyon sayısı sink'i sıfıra düşüşte Server toplamını silip başlığı yeniden yazmıyor")
        u = govde(bas, "struct HeaderUPNL") or ""
        if not re.search(r'realTimeVM\.projectedUsd\s*==\s*"0"\s*\?\s*"-"', u):
            yasa["S"].append("başlık «\"0\" → \"-\"» kuralı (1.3 eşi: pozisyon yokken «-») yok")
        # E · etiket = değer (KARAR 157 b)
        if 'AppLocale.t("header.coin.equity")' not in u:
            yasa["E"].append("başlık toplam hücresinin etiketi «EQUITY» (`header.coin.equity`) değil")
        if any(re.search(e, u) for e in UPNL_ETIKETLERI):
            yasa["E"].append("başlık toplam hücresi «uPNL» etiketini taşıyor (toplam ≠ gerçekleşmemiş PnL)")
        if re.search(r"valueColor\s*:|brandRed|rdlKazanc|rdlZarar|pnlColor", u):
            yasa["E"].append("başlık toplam hücresinin rengi nötr değil (kâr/zarar rengi yalnız kâr/zarar sayısında — `renk_rolu`)")
        for d, yol in SOZ.items():
            try:
                sz = yol.read_text(encoding="utf-8")
            except OSError as e:
                yasa["V1"].append(f"{d} Localizable okunamadı: {e}")
                continue
            if len(re.findall(r'^"header\.coin\.equity" = "EQUITY";$', sz, re.M)) != 1:
                yasa["E"].append(f"{d}: `header.coin.equity` = «EQUITY» tek kez yok (Onay 281: EN = TR)")
        for dosya in UYG.rglob("*.swift"):
            s2 = yorumsuz(dosya.read_text(encoding="utf-8", errors="replace"))
            if not any(re.search(e, s2) for e in UPNL_ETIKETLERI):
                continue
            rel = dosya.relative_to(KOK)
            if "projectedUsd" in s2:
                yasa["E"].append(f"{rel} «uPNL» etiketi toplamı (`projectedUsd`) okuyan dosyada")
            if dosya.name == PAYLASILAN_SAYFA:
                # Onay 294 · 3.a: paylaşılan onay sayfası değeri ÇAĞIRANDAN alır → her çağıranın `pnl:` argümanı
                # gerçekleşmemiş PnL olmalı (toplam / projected değil).
                cagri = []
                for c in UYG.rglob("*.swift"):
                    cs = yorumsuz(c.read_text(encoding="utf-8", errors="replace"))
                    cagri += [(c.name, a.strip()) for a in re.findall(r"SKKapatOnaySayfasi\([\s\S]*?\bpnl:\s*([^,\n]+),", cs)]
                if not cagri:
                    yasa["E"].append(f"{rel} paylaşılan «uPNL» sayfasını çağıran yok (değer ölçülemez)")
                if any(a == "ozet.pnl" for _, a in cagri):
                    piy = yorumsuz((UYG / "View/Main/Market/PiyasaKapatTuslari.swift").read_text(encoding="utf-8"))
                    yp = govde(piy, "static func yonPnl(") or ""
                    if "guard let d = Double(p.pnlUsd) else { return (0, false, nil) }" not in yp or "projectedUsd" in yp:
                        yasa["E"].append("Piyasa yön sayfasının uPNL'i satır PnL toplamı değil (Onay 295 Ş3)")
                for ad, a in cagri:
                    if a not in PAYLASILAN_PNL:
                        yasa["E"].append(f"{ad}: paylaşılan sayfaya «uPNL» olarak `{a}` geçiyor (izinli: {sorted(PAYLASILAN_PNL)})")
                continue
            if not re.search(r"realTimeVM\.unrealizedPnl\b", s2):
                yasa["E"].append(f"{rel} «uPNL» etiketi var ama gerçekleşmemiş PnL'i (`realTimeVM.unrealizedPnl`) göstermiyor")
        # K · sayının kaynağı ekrandan bağımsız (X214)
        abone = govde(poz, "private func subscribeToPositionUpdates(") or ""
        for olay in ("positionsReadyUpdates", "positionsDirtyUpdates"):
            m = re.search(rf"service\.{olay}[\s\S]*?\.store\(in:", abone)
            if not m or 'refreshPositions(targetStatus: "OPEN", forceRefresh: true)' not in m.group(0):
                yasa["K"].append(f"`PositionsViewModel` `{olay}` gelince açık listeyi (OPEN) yenilemiyor — sayı ekrana bağımlı olur")
        try:
            rts = yorumsuz(RTS.read_text(encoding="utf-8"))
        except OSError as e:
            yasa["V1"].append(f"RealTimeService okunamadı: {e}")
            rts = ""
        for tur, yayin in (("positionsReady", "positionsReadyUpdates"), ("positionsDirty", "positionsDirtyUpdates")):
            if rts and not re.search(rf'case "{tur}":\s*{yayin}\.send\(\)', rts):
                yasa["K"].append(f"`RealTimeService` `{tur}` karesini `{yayin}`e geçirmiyor")
        sunucu = ortak_kok("ev")
        try:
            wss = (sunucu / SRV_WSS).read_text(encoding="utf-8")
        except OSError as e:
            yasa["V1"].append(f"Server `{SRV_WSS}` okunamadı ({sunucu.name}): {e}")
            wss = ""
        if wss:
            v = re.search(r"ws\.subscriptions = new Set\(\[([^\]]*)\]\)", wss)
            if not v or "'activeMissions'" not in v.group(1):
                yasa["K"].append("Server bağlantıyı `activeMissions` aboneliğiyle başlatmıyor (`positionsReady`/`positionsDirty` gelmez)")
            if not re.search(r"if \(ws\.subscriptions!\.has\('activeMissions'\)\) \{\s*sendToClient\(userId, \{ type: 'positionsReady' \}\);", wss):
                yasa["K"].append("Server abonelikte `positionsReady` yollamıyor")
            if not re.search(r"evt\.type === 'CREATED' \|\| evt\.payload\.status === 'CLOSED'", wss) or "type: 'positionsDirty'" not in wss:
                yasa["K"].append("Server açılış/kapanışta `positionsDirty` yollamıyor")
        for dosya in sorted(UYG.rglob("*.swift")):
            for i, satir in enumerate(dosya.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
                if re.search(r"\.refreshPositions\((?![^)]*targetStatus)[^)]*\)", satir) and not satir.lstrip().startswith("//"):
                    print(f"  ⓘ K · ölü çağrı (hedefsiz `refreshPositions`, hiç yüklemez): {dosya.relative_to(KOK)}:{i}")
        vaka = davranis(yasa)
    kirmizi = [(y, m) for y in YASALAR for m in yasa[y]]
    if kirmizi:
        for y, m in kirmizi:
            print(f"  ✕ {y} · {m}")
        vakum = any(y == "V1" for y, _ in kirmizi)
        print(f"{'⚪ ÖLÇÜLEMEDİ' if vakum else '🔴'} x189_ust_bar: {len(kirmizi)} ihlal")
        return 2 if vakum else 1
    print(f"✅ x189_ust_bar: T tek yazıcı (`basligiYaz` ← Server `sonEquity`) · Y istemci toplamı yok · S sıfıra düşüşte silinir, «-» · E başlık «EQUITY» nötr, «uPNL» yalnız PnL'de · K sayı ekrandan bağımsız (Server {sunucu.name}) · D swiftc {vaka} vaka")
    return 0


if __name__ == "__main__":
    sys.exit(main())

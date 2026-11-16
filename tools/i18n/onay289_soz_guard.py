#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — Onay 289 · iOS söz dilimi + X294 iOS (Barbell kısmi kapanış), 2026-11-16

Kaynak: `DENETIM-TR-ONAY-289.md` «Kesin baytlar» + «Uygulama» · kuyruk X294 (Server `89f90e60`: MISSION_FOLLOW
cevabına EKLEME `data.closedCount` + `data.stillOpen: [{id, symbol}]`; satır açık kalırsa mod BARBELL kalır).

  B  BAYT — anahtarın TR ve EN değeri okurun kesin baytı (sha256[:12]); (2) ekranda birleşen iki satır n = 1 · 2
     için okurun «ekranda» sha'sı (başlık `.strings` + LF + stringsdict biçimi `one` / `other`).
  K  KOD — X294: `StrategyModeWallet` iki alanı İSTEĞE BAĞLI taşır; bildirim cevaptan seçilir (`BarbellBildirimi`),
     açık kalan satırda `held` + `AppLocale.plural(heldReason)`; iki çağrı yeri (Classic · SK) çözümleyiciyi okur;
     `UserViewModel.updateStrategyMode` `stillOpen` sayısını bildirime taşır.
  D  ÇÖZÜMLEME — `StrategyModeWallet` kaynaktan alınıp swiftc ile derlenir; alansız (eski Server) · boş `stillOpen` ·
     dolu `stillOpen` (id dize ya da sayı) JSON'ları çözülür, açık kalan sayısı beklenenle aynı.
  V1 VAKUM — kaynaklar okunur; okunamayan / derlenemeyen = 🔴 (bakamadım ≠ temiz).

Koşum: python3 tools/i18n/onay289_soz_guard.py · Mutasyon: `onay289_soz_mutasyon.py` (SK_ONAY289_KOK=<kopya>).
"""
from __future__ import annotations

import hashlib
import os
import plistlib
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from kaynak import strings_kayitlari  # noqa: E402

KOK = Path(os.environ.get("SK_ONAY289_KOK") or Path(__file__).resolve().parents[2])
LOC = KOK / "CryptoHighway" / "Localization"
UYG = KOK / "CryptoHighway"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

# (kalem, tablo, anahtar, EN kesin, TR kesin, TR sha256[:12])
BAYTLAR = [
    ("1a", "KeyNetwork", "wayin.gate.slot.how", "Items fall in LFA. The Caravan lists them for Gold.",
     "Eşyalar LFA'da düşer. Caravan onları Gold karşılığı listeler.", "f2e4ed032020"),
    ("1b", "Localizable", "trade.success.toCaravan", "TO THE CARAVAN", "KERVANA", "ce14b779704e"),
    ("2a", "Localizable", "signal.barbell.toast.held", "Barbell Still ON", "Barbell Hâlâ AÇIK", "397c54eb2b7c"),
    ("4", "SKUyanis", "uyanis.cuzdan.hareket.IAP_GRANT", "Store purchase", "Mağaza alımı", "c1f1b8276cbc"),
    # (1c) iOS aynası elle (üreteç yok); Server `envanter-haritasi.icerik.ts` + YASA-13 aynı bayta bağlı
    ("1c-T", "Harita", "harita.a11y.opens.TERMINAL", "Opens the Terminal caravan", "Terminal Caravan'ı açar", "35888f127b06"),
    ("1c-S", "Harita", "harita.a11y.opens.STORE", "Opens the Terminal caravan's cash shelf",
     "Terminal Caravan'ın nakit rafını açar", "36fca14d3776"),
]
# (3c) ⓘ aynası — `SK/Bilgi/icerik-tr/manip.icerik.tr.json` › manip.position › nasil[0]
MANIP_TR = UYG / "SK" / "Bilgi" / "icerik-tr" / "manip.icerik.tr.json"
MANIP_SHA = "2a6e66bb7361"
# (2) ekranda: (dil, n) → sha256[:12]
EKRAN = {("en", 1): "59d428401738", ("en", 2): "9481b7af8a5b", ("tr", 1): "b9350feafd3b", ("tr", 2): "f45b21e63df7"}
HELD_REASON = "signal.barbell.toast.heldReason"

SERVIS = UYG / "Service" / "BackendService" / "WalletService.swift"
UVM = UYG / "ViewModel" / "UserViewModel.swift"
CAGRI = [(UYG / "View" / "MainTabView.swift", "private func handleBarbellToggled("),
         (UYG / "SK" / "Kabuk" / "SKKokKatmani.swift", "private func barbellGeldi(")]

PROBE = r'''
import Foundation
__MODEL__
struct StrategyModeResponse: Decodable { let data: StrategyModeWallet }
let ornekler: [(String, Int)] = [
    (#"{"data":{"id":"w1","strategyMode":"BARBELL"}}"#, 0),
    (#"{"data":{"id":"w1","strategyMode":"MISSION_FOLLOW","closedCount":3,"stillOpen":[]}}"#, 0),
    (#"{"data":{"id":"w1","strategyMode":"BARBELL","closedCount":1,"stillOpen":[{"id":"p1","symbol":"BTC"},{"id":7,"symbol":null}]}}"#, 2),
]
var hata = 0
for (i, (j, beklenen)) in ornekler.enumerated() {
    do {
        let r = try JSONDecoder().decode(StrategyModeResponse.self, from: Data(j.utf8))
        if r.data.acikKalanSayisi != beklenen { print("FARK \(i) \(r.data.acikKalanSayisi) != \(beklenen)"); hata += 1 }
    } catch { print("COZULEMEDI \(i) \(error)"); hata += 1 }
}
print(hata == 0 ? "TAMAM \(ornekler.count)" : "HATA \(hata)")
'''


def sha(s: str) -> str:
    return hashlib.sha256(s.encode("utf-8")).hexdigest()[:12]


def kodsuz(s: str) -> str:
    return "\n".join(l for l in s.split("\n") if not l.strip().startswith("//"))


def govde(t: str, imza: str) -> str | None:
    i = t.find(imza)
    if i < 0:
        return None
    j = t.find("{", i)
    d, k = 0, j
    while k < len(t):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[i:k + 1]
        k += 1
    return None


def swiftc() -> str | None:
    s = shutil.which("swiftc")
    if s:
        return s
    p = subprocess.run(["xcrun", "-f", "swiftc"], capture_output=True, text=True,
                       env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR}, timeout=60)
    return p.stdout.strip() if p.returncode == 0 else None


def main() -> int:
    yasa: dict[str, list[str]] = {"B": [], "K": [], "D": [], "V1": []}

    def oku(p: Path) -> str:
        try:
            return p.read_text(encoding="utf-8")
        except OSError as e:
            yasa["V1"].append(f"okunamadı: {p.name} ({e})")
            return ""

    tablolar: dict = {}

    def tablo(dil: str, ad: str) -> dict:
        if (dil, ad) not in tablolar:
            t = oku(LOC / f"{dil}.lproj" / f"{ad}.strings")
            tablolar[(dil, ad)] = strings_kayitlari(t) if t else {}
        return tablolar[(dil, ad)]

    for kalem, ad, anahtar, en_k, tr_k, tr_sha in BAYTLAR:
        if sha(tr_k) != tr_sha:
            yasa["B"].append(f"({kalem}) {anahtar}: nöbetin TR sabiti tablo sha'sını tutmuyor")
        en, tr = tablo("en", ad), tablo("tr", ad)
        if anahtar not in en or anahtar not in tr:
            yasa["V1"].append(f"({kalem}) {ad}.strings: `{anahtar}` EN/TR tablosunda yok")
            continue
        if en[anahtar] != en_k:
            yasa["B"].append(f"({kalem}) {ad}/{anahtar}: EN «{en[anahtar]}» ≠ kesin «{en_k}»")
        if tr[anahtar] != tr_k:
            yasa["B"].append(f"({kalem}) {ad}/{anahtar}: TR «{tr[anahtar]}» ({sha(tr[anahtar])}) ≠ kesin «{tr_k}» ({tr_sha})")

    # ── B · (2) ekranda: başlık + LF + stringsdict biçimi ───────────────────
    for dil in ("en", "tr"):
        try:
            sd = plistlib.loads((LOC / f"{dil}.lproj" / "Localizable.stringsdict").read_bytes())
        except Exception as e:  # noqa: BLE001
            yasa["V1"].append(f"{dil} Localizable.stringsdict okunamadı ({e})")
            continue
        g = sd.get(HELD_REASON)
        if not isinstance(g, dict):
            yasa["V1"].append(f"{dil} stringsdict: `{HELD_REASON}` yok")
            continue
        bicim = g.get("NSStringLocalizedFormatKey", "")
        p = g.get("p", {})
        if p.get("NSStringFormatValueTypeKey") != "d":
            yasa["B"].append(f"{dil} {HELD_REASON}: değişken `p` türü `d` değil")
        if "\\n" in str(g) or "\n" in bicim:
            yasa["B"].append(f"{dil} {HELD_REASON}: stringsdict'te satır sonu (NOT-8: `\\n` orada kaçış değil)")
        baslik = tablo(dil, "Localizable").get("signal.barbell.toast.held", "")
        for n in (1, 2):
            bicim_n = p.get("one" if (n == 1 and dil == "en") else "other", p.get("other", ""))
            satir = bicim.replace("%#@p@", bicim_n.replace("%d", str(n)))
            ekran = baslik + "\n" + satir
            if sha(ekran) != EKRAN[(dil, n)]:
                yasa["B"].append(f"{dil} n={n} ekranda «{ekran!r}» ({sha(ekran)}) ≠ {EKRAN[(dil, n)]}")
        if dil == "en" and "one" not in p:
            yasa["B"].append("en heldReason: `one` biçimi yok (EN tekil «Position»)")

    # ── K · X294 kod ────────────────────────────────────────────────────────
    sv = kodsuz(oku(SERVIS))
    model = govde(sv, "struct StrategyModeWallet: Decodable {") if sv else None
    if sv and not model:
        yasa["V1"].append("WalletService: `struct StrategyModeWallet` bulunamadı")
    if model:
        for need in ("let closedCount: Int?", "let stillOpen: [StillOpenRow]?", "var acikKalanSayisi: Int { stillOpen?.count ?? 0 }"):
            if need not in model:
                yasa["K"].append(f"StrategyModeWallet: `{need}` yok (alan İSTEĞE BAĞLI olmalı; eski Server göndermez)")
    coz = govde(sv, "static func cozumle(") if sv else None
    if sv and not coz:
        yasa["V1"].append("WalletService: `BarbellBildirimi.cozumle` bulunamadı")
    if coz:
        if not re.search(r'if kalan > 0 \{.*?AppLocale\.t\("signal\.barbell\.toast\.held"\) \+ "\\n"\s*\+ AppLocale\.plural\("signal\.barbell\.toast\.heldReason", kalan\), true\)', coz, flags=re.S):
            yasa["K"].append("cozumle: açık kalan satırda `held` + LF + `AppLocale.plural(heldReason, kalan)` (anahtar AÇIK) yok")
        if 'AppLocale.t("signal.barbell.toast.heldReason"' in coz:
            yasa["K"].append("cozumle: çoğul satır `AppLocale.t` ile çözülüyor (ham `%#@p@` basar)")
        if 'return (AppLocale.t("signal.barbell.toast.off"), false)' not in coz:
            yasa["K"].append("cozumle: açık kalan yokken bugünkü `toast.off` (KAPALI) dalı yok")
    uvm = kodsuz(oku(UVM))
    if uvm:
        g = govde(uvm, "func updateStrategyMode(")
        if not g:
            yasa["V1"].append("UserViewModel: `updateStrategyMode` bulunamadı")
        else:
            if "acikKalan = response.data.acikKalanSayisi" not in g:
                yasa["K"].append("updateStrategyMode: cevabın açık kalan sayısı okunmuyor")
            if 'if !isActivated && acikKalan > 0 { bilgi["stillOpen"] = acikKalan }' not in g:
                yasa["K"].append("updateStrategyMode: bildirim `stillOpen` taşımıyor (istenen moddan basılır)")
    for p, imza in CAGRI:
        t = kodsuz(oku(p))
        if not t:
            continue
        g = govde(t, imza)
        if not g:
            yasa["V1"].append(f"{p.name}: `{imza}` bulunamadı")
        elif "BarbellBildirimi.cozumle(" not in g:
            yasa["K"].append(f"{p.name}: Barbell bildirimi çözümleyiciden okunmuyor")

    # ── D · çözümleme sınavı (alansız / boş / dolu JSON) ────────────────────
    if model:
        sc = swiftc()
        if not sc:
            yasa["V1"].append("swiftc bulunamadı — çözümleme ÖLÇÜLEMEDİ")
        else:
            with tempfile.TemporaryDirectory(prefix="sk-o289-") as d:
                kaynak = Path(d) / "p.swift"
                kaynak.write_text(PROBE.replace("__MODEL__", model), encoding="utf-8")
                cikti = Path(d) / "p"
                r = subprocess.run([sc, str(kaynak), "-o", str(cikti)], capture_output=True, text=True,
                                   env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR}, timeout=600)
                if r.returncode != 0:
                    yasa["V1"].append(f"probe derlenmedi: {(r.stderr or r.stdout).strip()[:200]}")
                else:
                    k = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=60)
                    if not k.stdout.strip().startswith("TAMAM"):
                        yasa["D"].append(f"çözümleme: {k.stdout.strip()[:200]}")

    import json
    try:
        nasil = json.loads(MANIP_TR.read_text(encoding="utf-8")).get("sayfalar", {}).get("manip.position", {}).get("nasil", [])
        if not nasil:
            yasa["V1"].append("(3c) manip.position.nasil okunamadı")
        elif sha(nasil[0]) != MANIP_SHA:
            yasa["B"].append(f"(3c) manip.position.nasil[0] sha {sha(nasil[0])} ≠ {MANIP_SHA} («Bedel:»)")
    except (OSError, ValueError) as e:
        yasa["V1"].append(f"okunamadı: {MANIP_TR.name} ({e})")

    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 onay289_soz:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ onay289_soz: B {len(BAYTLAR)} anahtar kesin baytta + Barbell kısmi bildirimi ekranda 4/4 sha (EN/TR · n=1/2) · "
          f"K X294 alanlar isteğe bağlı, bildirim cevaptan, 2 çağrı yeri çözümleyicide · D 3 JSON çözüldü (alansız · boş · dolu)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

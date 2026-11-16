#!/usr/bin/env python3
"""X335 PİYASA ARAMASI «NEW» SEKMESİ DOLAR — TF 2017 akış doğrulaması N2 (2026-11-16) · mutasyon: x335_piyasa_arama_mutasyon.py

Piyasa › büyüteç › «New»: arama kutusu boşken sayfa `symbolSearchVM.topCoins`u okur; liste boşsa «Loading markets…»
yazar. 276b12c62 ağdan hacim sıralı listeyi (`fetchTopCoins`, `loadIfNeeded`in zinciri) sabit desteklenen listeye
çevirdi; `topCoins`un tek yazıcısı `loadTopCoins()` hiçbir yerden çağrılmadı → liste hep boş, yazı sonsuz (istek yok:
günlükteki `GET /market/tickers` fiyat deposunun). Onarım: `loadIfNeeded` aynı açılışta `loadTopCoins()`u çağırır.

  Y  YÜRÜTME — gerçek `SymbolSearchViewModel.swift` + gerçek `ExchangeInfo` (MarketModels.swift) swiftc'de koşar:
     `loadIfNeeded()` sonrası `topCoins` dolu, `results` ile aynı semboller, `isLoadingTopCoins` false; ikinci
     `loadIfNeeded()` listeyi değiştirmez; arama süzer ve boş arama listeyi geri verir (6 vaka).
  K  KÖPRÜ — sayfa `.onAppear`ta `symbolSearchVM.loadIfNeeded()`i çağırır; «New» sekmesi arama boşken
     `symbolSearchVM.topCoins`u okur (okuduğu liste yüklemenin doldurduğu liste).
  R  ROL TARAMASI — VM'de `topCoins`u yazan her fonksiyon VM içinden çağrılır (çağrısız yazıcı = bu kusurun biçimi);
     `symbolSearchVM.` okuyan canlı dosya yalnız arama sayfası (11-16 ölçüldü: 1 dosya, 5 okuma; `CryptoMarket.swift`
     çağrısı yorum). Sınıflanmamış yeni okuyucu 🔴.
  F  FAVORİLER BOŞ HÂLİ DÜRÜST — «Favorites» sekmesinde liste boşken sıra: `favoritesVM.isLoading` → `yuklemeCarki`
     (sayfanın tek çarkı, «New» ile ortak; `tek_yukleme_dili` yeni çark istemez) · `favoritesVM.errorMessage` → hatanın kendi yerelleşmiş sözü · ancak sonra
     `market.empty.noFavorites`. Önceden istek sürerken ve düşmüşken de «Henüz favori yok!» yazıyordu. Yeni söz yok.
  S  SÖZ · Onay 290 kalem 1 (`DENETIM-TR-ONAY-290.md` «Kesin baytlar», okurun sha256[:12]'si çivili) — sekmeler
     `["market.tab.favorites", "All"]` (EN «New» düştü; `"All"` var olan anahtar «Tümü»; ilk sekme noktalı anahtar:
     okurun yeni `"Favorites"` anahtarı `strings_doctor` C4 cümle-anahtar mandalını 579 → 580 kırar, emsal
     `lfa.mode.title.information`; bayt aynı) · Favoriler dalı: favori var + arama
     eşleşmedi → `market.empty.noMatch` («Henüz favori yok!» yalnız `allFavCoins.isEmpty`) · «All» sekmesinin boş hâli iki
     anahtarla `AppLocale.t` (`market.search.loading` · `market.empty.noMatch`; `EmptySearch` `Text(String)`
     yerelleştirmez) · sayfada İngilizce literal («New» · «Loading markets...» · «No results!») 0 · tablo baytları EN + TR
     okurunkiyle aynı (`market.tab.favorites` · `"All"` · `market.empty.noMatch` · `market.search.loading` · `market.empty.noFavorites`).
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, swiftc koşar; okunamayan / derlenmeyen = 🔴.

Kök: `SK_X335_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X335_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
VM = UYG / "ViewModel" / "SymbolSearchViewModel.swift"
MODEL = UYG / "Model" / "MarketModels.swift"
SAYFA = UYG / "Components" / "CryptoMarket" / "SearchAndFavoritesSheet" / "SearchAndFavoritesSheet.swift"
TABLO = {d: UYG / "Localization" / f"{d}.lproj" / "Localizable.strings" for d in ("en", "tr")}
# Onay 290 kalem 1 — okurun kesin baytları (sha256(UTF-8)[:12]); `DENETIM-TR-ONAY-290.md` «Kesin baytlar».
ONAY290 = {
    "market.tab.favorites": {"en": "7a1f2a83aca9", "tr": "13e9f8c058c9"},
    "All": {"en": "a52ace420f21", "tr": "f43a65ad8268"},
    "market.empty.noMatch": {"en": "d33a83834ad2", "tr": "45df5b510687"},
    "market.search.loading": {"en": "79c70115e7b0", "tr": "cdeb5b30185d"},
    "market.empty.noFavorites": {"en": "5ab0a7c31750", "tr": "a143dcdee823"},
}
OKUYUCU_ONAYLI = {"Components/CryptoMarket/SearchAndFavoritesSheet/SearchAndFavoritesSheet.swift"}
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

PROBE = """
@MainActor func vakalar() {
    let vm = SymbolSearchViewModel()
    print(vm.topCoins.isEmpty ? "OK 0 yüklemeden önce boş" : "OK 0 yüklemeden önce dolu")
    vm.loadIfNeeded()
    print(!vm.topCoins.isEmpty ? "OK 1 topCoins dolu (\\(vm.topCoins.count))" : "FAIL 1 loadIfNeeded sonrası topCoins boş")
    print(vm.topCoins.map(\\.symbol) == vm.results.map(\\.symbol) ? "OK 2 topCoins = results"
          : "FAIL 2 topCoins \\(vm.topCoins.map(\\.symbol)) ≠ results \\(vm.results.map(\\.symbol))")
    print(!vm.isLoadingTopCoins ? "OK 3 yükleme bayrağı inik" : "FAIL 3 isLoadingTopCoins true kaldı")
    let once = vm.topCoins.map(\\.symbol)
    vm.loadIfNeeded()
    print(vm.topCoins.map(\\.symbol) == once ? "OK 4 ikinci yükleme aynı" : "FAIL 4 ikinci yükleme listeyi değiştirdi")
    vm.search("eth")
    let s = vm.results.map(\\.symbol)
    print(s == ["ETHUSDT"] ? "OK 5 arama süzer" : "FAIL 5 arama «eth» → \\(s)")
    vm.search("")
    print(vm.results.map(\\.symbol) == once && vm.topCoins.map(\\.symbol) == once ? "OK 6 boş arama listeyi geri verir"
          : "FAIL 6 boş arama \\(vm.results.map(\\.symbol))")
}
vakalar()
"""


def kodsuz(s: str) -> str:
    return "\n".join(l.split("//")[0] if "//" in l and '"' not in l.split("//")[0] else l for l in s.split("\n")
                     if not l.strip().startswith("//"))


def govde(t: str, bas: str) -> str:
    i = t.find(bas)
    if i < 0:
        return ""
    j = t.find("{", i)
    if j < 0:
        return ""
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[j:k + 1]
    return ""


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"okunamadı: {p.name} ({e})")
        return ""


def yurut(vm: str, model: str, yasa: dict[str, list[str]]) -> int:
    i = model.find("enum ExchangeInfo")
    ex = govde(model, "enum ExchangeInfo")
    if i < 0 or not ex:
        yasa["V1"].append("MarketModels.swift: `enum ExchangeInfo` bulunamadı")
        return 0
    with tempfile.TemporaryDirectory(prefix="x335-arama-") as t:
        src = Path(t) / "main.swift"
        src.write_text("import Foundation\n" + "enum ExchangeInfo " + ex + "\n" + vm + "\n" + PROBE, encoding="utf-8")
        env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
        try:
            d = subprocess.run(["xcrun", "swiftc", "-swift-version", "6", str(src), "-o", str(Path(t) / "p")], env=env,
                               capture_output=True, text=True, timeout=300)
            if d.returncode != 0:
                son = d.stderr.strip().splitlines()[-1][:200] if d.stderr.strip() else ""
                yasa["V1"].append(f"swiftc derlenmedi: {son}")
                return 0
            k = subprocess.run([str(Path(t) / "p")], capture_output=True, text=True, timeout=60)
        except (FileNotFoundError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc koşulamadı: {e}")
            return 0
    satir = k.stdout.splitlines()
    ok = [x for x in satir if x.startswith("OK ") and not x.startswith("OK 0")]
    if len(ok) != 6:
        kotu = [x for x in satir if not x.startswith("OK ")]
        yasa["Y"].extend(kotu or [f"vakalar eksik koştu ({len(ok)}/6, exit {k.returncode})"])
    return len(ok)


def main() -> int:
    yasa: dict[str, list[str]] = {"Y": [], "K": [], "R": [], "F": [], "S": [], "V1": []}
    vm_ham = oku(VM, yasa)
    model = oku(MODEL, yasa)
    sayfa = kodsuz(oku(SAYFA, yasa))
    if yasa["V1"]:
        print("🔴 x335_piyasa_arama:")
        for s in yasa["V1"]:
            print(f"   V1  {s}")
        return 1

    vaka = yurut(vm_ham, model, yasa)

    sinif = govde(kodsuz(vm_ham), "final class SymbolSearchViewModel")
    if not sinif:
        yasa["V1"].append("`final class SymbolSearchViewModel` gövdesi yok")
    else:
        fonk = {m.group(1): govde(sinif, m.group(0)) for m in re.finditer(r"func\s+(\w+)\s*\([^)]*\)", sinif)}
        yazicilar = [ad for ad, g in fonk.items() if re.search(r"\btopCoins\s*=", g)]
        if not yazicilar:
            yasa["R"].append("VM'de `topCoins`u yazan fonksiyon yok (liste hep boş)")
        for ad in yazicilar:
            cagiran = [o for o, g in fonk.items() if o != ad and re.search(rf"\b{ad}\s*\(", g)]
            if not cagiran:
                yasa["R"].append(f"`topCoins` yazıcısı `{ad}()` VM içinden çağrılmıyor (çağrısız yazıcı)")
            elif ad != "loadIfNeeded" and "loadIfNeeded" not in cagiran:
                yasa["R"].append(f"`{ad}()` `loadIfNeeded()`den çağrılmıyor (sayfanın açılış yükleyicisi listeyi doldurmuyor)")

    acilis = govde(sayfa, ".onAppear")
    if "symbolSearchVM.loadIfNeeded()" not in acilis:
        yasa["K"].append("sayfa `.onAppear`ta `symbolSearchVM.loadIfNeeded()`i çağırmıyor")
    if not re.search(r"let displayList = isSearchEmpty \? symbolSearchVM\.topCoins : symbolSearchVM\.results", sayfa):
        yasa["K"].append("«All» sekmesi arama boşken `symbolSearchVM.topCoins`u okumuyor (köprü değişti, nöbeti güncelle)")

    fav = govde(sayfa, "if searchSelection == 0")
    zincir = re.search(r"if allFavCoins\.isEmpty && favoritesVM\.isLoading \{\s*yuklemeCarki\b"
                       r".*?\} else if allFavCoins\.isEmpty, let hata = favoritesVM\.errorMessage \{\s*EmptySearch\(text: hata\)"
                       r".*?\} else if allFavCoins\.isEmpty \{\s*EmptySearch\(text: AppLocale\.t\(\"market\.empty\.noFavorites\"\)\)",
                       fav, re.S)
    if not fav:
        yasa["V1"].append("«Favorites» dalı (`if searchSelection == 0`) bulunamadı")
    elif not zincir:
        yasa["F"].append("«Favorites» boş hâli yükleniyor → çark · hata → hata sözü · yok → noFavorites sırasında değil")

    if 'items: ["market.tab.favorites", "All"]' not in sayfa:
        yasa["S"].append('sekmeler `["market.tab.favorites", "All"]` değil (Onay 290 1a/1b)')
    if not re.search(r"\} else if backendCoins\.isEmpty \{\s*EmptySearch\(text: AppLocale\.t\(\"market\.empty\.noMatch\"\)\)", fav or ""):
        yasa["S"].append("Favoriler'de eşleşmeyen arama `market.empty.noMatch` demiyor (1c)")
    if not re.search(r'EmptySearch\(text: isSearchEmpty \? AppLocale\.t\("market\.search\.loading"\) : AppLocale\.t\("market\.empty\.noMatch"\)\)', sayfa):
        yasa["S"].append("«All» sekmesinin boş hâli iki anahtarla `AppLocale.t` değil (1c/1d)")
    for lit in ('"New"', '"Favorites"', '"Loading markets..."', '"No results!"'):
        if lit in sayfa:
            yasa["S"].append(f"sayfada İngilizce literal {lit}")
    import hashlib
    for d, yol in TABLO.items():
        try:
            tab = yol.read_text(encoding="utf-8")
        except OSError as e:
            yasa["V1"].append(f"okunamadı: {yol.name} ({e})")
            continue
        for k, beklenen in ONAY290.items():
            m = re.findall(r'^"' + re.escape(k) + r'" = "((?:[^"\\]|\\.)*)";', tab, re.M)
            if len(m) != 1:
                yasa["S"].append(f"{d}: `{k}` tabloda {len(m)} kez (1 beklenir)")
                continue
            h = hashlib.sha256(m[0].encode("utf-8")).hexdigest()[:12]
            if h != beklenen[d]:
                yasa["S"].append(f"{d}: `{k}` baytı okurunki değil ({h} ≠ {beklenen[d]})")

    okuma = 0
    for p in sorted(UYG.rglob("*.swift")):
        try:
            s = kodsuz(p.read_text(encoding="utf-8"))
        except OSError:
            continue
        n = len(re.findall(r"\bsymbolSearchVM\.\w+", s))
        if not n:
            continue
        rel = p.relative_to(UYG).as_posix()
        okuma += n
        if rel not in OKUYUCU_ONAYLI:
            yasa["R"].append(f"{rel}: `symbolSearchVM.` {n} okuma — yükleme yolu ölçülüp sınıflanmadı")
    if okuma == 0:
        yasa["V1"].append("rol taraması `symbolSearchVM.` okumasını hiç bulmadı")

    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x335_piyasa_arama:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x335_piyasa_arama: Y swiftc {vaka} vaka (loadIfNeeded → topCoins dolu = results, bayrak inik, arama) · "
          f"K onAppear yükler, «All» topCoins okur · R topCoins yazıcısı loadIfNeeded'den, {okuma} okuma 1 dosyada · "
          f"F Favoriler boş hâli yükleniyor / hata / yok ayrı · S Onay 290 sekmeler Favorites · All, eşleşme / yükleme "
          f"anahtarlı, {len(ONAY290) * 2} bayt okurunkiyle aynı")
    return 0


if __name__ == "__main__":
    sys.exit(main())

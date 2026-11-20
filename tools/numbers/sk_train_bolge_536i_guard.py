#!/usr/bin/env python3
"""TRAIN P04 BÖLGE VOID NÖBETİ — iOS Blok 536-i (Server Blok 536 · KARAR 140 aynası; orkestra 938ef051)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Server KARAR 140 (`DERSLER.md` satır 331): P04'te bir dakikanın fiyat kaydı alınamazsa bütün tur değil, yalnız o
 dakikaya uzanan bölge VOID olur (`st: 'void'`), puanlanan/VOID bölge pilotun tostunu `olay` cümlesi olarak taşır
 (`train:p04.olay.degdi` · `train:p04.olay.void` — i18n kataloğu, ders JSON'u değil). iOS `void`ı tanımazken
 `compactMap` bölgeyi SESSİZCE düşürüyordu (kayıp) ve `train:` anahtarını ders şablonunda arayıp satırı çizmiyordu.
 Bu nöbet davranışı swiftc'de ölçer (alt dize yetmez, DEVIR-534 «Ders 10-29»).

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D  DAVRANIŞ — probe derlenir; Server biçimli fikstür (1 void + eval + wait · 2 void + 1 expired · 3 void) çözülür:
     hiçbir bölge düşmez, durumlar sırasıyla aynı; olay cümlesi uygulamanın EN+TR `Localizable.strings`inden kurulur
     ve ELLE yazılmış beklenen cümleyle birebir (fiyat `SKSayi.fiyat`, sayı); durum sözü/rolü elle tabloyla (VOID =
     turun VOID rozetiyle aynı rol, `SKDefterSunum.durumRolu(.void)`); karşı örnek: katalogda olmayan `train:` anahtarı,
     kesintili `pN`, şablonsuz ders anahtarı → satır YOK.
  S  SAF — `SKBolgeSunum.swift` yalnız `import Foundation`; `Color`/`SwiftUI`/`View` geçmez.
  K  KATALOG — Server `bolgeOlayCumlesi`nin `train:` anahtarları (≥ 2) iOS'ta `sk.train.*` EN+TR var, belirteç sayısı
     Server'ın `{{pN}}` sayısına eşit; `p04.durum.void` EN/TR Server baytıyla aynı; ⓘ `train.ders.p04` EN+TR Server
     sayfasıyla birebir ve VOID satırını («VOID, no points» · «VOID, puan yok») taşır; fikstürün bölge alanları Server
     `BolgeGorunurDurumSemasi` iç nesnesinin alanlarıyla birebir; Server `BOLGE_DURUMLARI` `void`ı taşır.
  C  ÇAĞIRAN — P04 kartı söz/renk tek tablodan (`durumMetni` = `metinAnahtari`, `durumRengi` = `d.rol.renk`); olay
     satırı `z.olay?.metin(baglam.ders.sonucCumleleri)` (varsayılan katalog yolu); karne satırı `SKTrainBolgeDurumu(rawValue:)`
     + aynı iki tablo; `katalogdan` anahtarın kendisini basmaz; görünür durum `compactMap(Bolge.init)`.
  V1 VAKUM — kaynaklar/Server kökü bulunur, kesimler çıkar; yoksa ÖLÇÜLEMEDİ (2).
Koşum: python3 tools/numbers/sk_train_bolge_536i_guard.py · Mutasyon: `sk_train_bolge_536i_mutasyon.py` (nöbet değildir).
"""
from __future__ import annotations

import hashlib
import importlib.util
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

BURASI = Path(__file__).resolve().parent
sys.path.insert(0, str(BURASI.parent / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

# Swift kesim/sözcük çözümleyicisi ve 534 kesimi tek evde (`sk_defter_sunum_534_guard`); ikinci kopya yazılmaz.
_spec = importlib.util.spec_from_file_location("sk_defter_sunum_534_guard", BURASI / "sk_defter_sunum_534_guard.py")
D534 = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(D534)  # type: ignore[union-attr]

KOK = D534.KOK
UYG = KOK / "CryptoHighway"
TRAIN = UYG / "SK" / "Train"
MODELLER = TRAIN / "SKTrainModelleri.swift"
KARNE = TRAIN / "SKKarne.swift"
BOLGE_SUNUM = TRAIN / "SKBolgeSunum.swift"
ROL_SUNUM = TRAIN / "SKTrainRolSunum.swift"
KALIP = TRAIN / "Kalip" / "SKKalipBolge.swift"
EK = UYG / "Utils" / "TurkceSayiEki.swift"
PROBE = BURASI / "sk_train_bolge_536i_probe.swift"
FIKSTUR = next(p for p in (KOK / "tools/numbers/sk_train_bolge_536i_fikstur.json", BURASI / "sk_train_bolge_536i_fikstur.json") if p.is_file())
STRINGS = {d: UYG / f"Localization/{d}.lproj/Localizable.strings" for d in ("en", "tr")}
BILGI = {"en": UYG / "SK/Bilgi/icerik/train.icerik.json", "tr": UYG / "SK/Bilgi/icerik-tr/train.icerik.tr.json"}
SRV_BILGI = {"en": "src/content/sk/info/train.icerik.json", "tr": "src/content/sk/info-tr/train.icerik.tr.json"}
SRV_I18N = {d: f"src/content/sk/i18n/{d}/train.json" for d in ("en", "tr")}
SRV_KAYIT = "src/features/sk-train/kalip.kayit.ts"
SRV_SEMA = "src/features/sk-train/train.schema.ts"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
YASALAR = ("D", "S", "K", "C", "V1")
# Kesilen yapılar (dosyası SwiftUI taşır ya da probe'a gereksiz bağımlılık çeker): (dosya, imza).
KESIM = [(MODELLER, "enum SKTrainBolgeTarafi"), (MODELLER, "enum SKTrainBolgeDurumu"), (MODELLER, "struct SKTrainBolgeGorunurDurumu"),
         (MODELLER, "struct SKTrainTurYeri"), (MODELLER, "struct SKCumleSatiri"), (MODELLER, "struct SKTrainCanliFiyat"),
         (MODELLER, "extension SKHamJSON: Encodable, Equatable"), (KARNE, "extension SKCumleSatiri"), (KARNE, "enum SKCumleBicimi")]


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    if not p.is_file():
        yasa["V1"].append(f"kaynak yok: {p}")
        return ""
    return p.read_text(encoding="utf-8")


def strings(dil: str, yasa: dict[str, list[str]]) -> dict[str, str]:
    t = oku(STRINGS[dil], yasa)
    return {m.group(1): m.group(2) for m in re.finditer(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', t, re.M)}


# ── D · S ───────────────────────────────────────────────────────────────────────────────────────
def kesim(yasa: dict[str, list[str]]) -> str | None:
    taban = D534.kesim_dosyasi(yasa)
    if taban is None:
        return None
    parcalar = [taban]
    for yol, imza in KESIM:
        b = D534.blok(oku(yol, yasa), imza)
        if not b:
            yasa["V1"].append(f"kesim yok: `{imza}` ({yol.name})")
            return None
        parcalar.append(b)
    k = oku(KARNE, yasa)
    para = [D534.blok(k, "    static func metin(_ p1x: Int)"), D534.blok(k, "    static func pnl(_ p1x: Int)")]
    if not all(para):
        yasa["V1"].append("kesim yok: `SKTrainPara.metin/pnl` (SKKarne.swift)")
        return None
    parcalar.append("extension SKTrainPara {\n" + "\n".join(para) + "\n}")
    return "\n\n".join(parcalar) + "\n"


def probe(yasa: dict[str, list[str]]) -> str:
    saf = oku(BOLGE_SUNUM, yasa)
    if saf:
        if re.findall(r"^\s*import\s+(\w+)", saf, re.M) != ["Foundation"]:
            yasa["S"].append("SKBolgeSunum import'ları yalnız Foundation değil")
        if re.search(r"\b(Color|SwiftUI|View)\b", D534.yorumsuz(saf)):
            yasa["S"].append("SKBolgeSunum'da Color/SwiftUI/View geçiyor")
    kes = kesim(yasa)
    if kes is None:
        return ""
    # Blok 539: `SKDefterSunum` artık `SKTrainRolSunum`u çağırır → 534 çekirdeği onu taşır; iki kez derlenmez.
    kaynaklar = [D534.SUNUM, *D534.CEKIRDEK, *([] if ROL_SUNUM in D534.CEKIRDEK else [ROL_SUNUM]), BOLGE_SUNUM, EK, PROBE]
    eksik = [str(k) for k in kaynaklar if not k.is_file()]
    if eksik:
        yasa["V1"].append(f"kaynak yok: {eksik}")
        return ""
    ozet = hashlib.sha256(kes.encode())
    for k in kaynaklar:
        ozet.update(k.read_bytes())
    onbellek = Path(tempfile.gettempdir()) / f"sk-train-bolge-536i-{ozet.hexdigest()[:16]}"
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    if not onbellek.is_file():
        with tempfile.TemporaryDirectory(prefix="sk-bolge-536i-") as d:
            kk = Path(d) / "kesim.swift"
            kk.write_text(kes, encoding="utf-8")
            cikti = Path(d) / "probe"
            try:
                r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(kk), *map(str, kaynaklar), "-o", str(cikti)],
                                   capture_output=True, text=True, env=env, timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşmadı: {e}")
                return ""
            if r.returncode != 0:
                h = [l for l in r.stderr.splitlines() if "error:" in l] or r.stderr.strip().splitlines() or ["?"]
                yasa["D"].append(f"probe derlenmedi: {h[0][-220:]}")
                return ""
            cikti.replace(onbellek)
    kos = subprocess.run([str(onbellek), str(FIKSTUR), str(STRINGS["en"]), str(STRINGS["tr"])], capture_output=True, text=True, timeout=120)
    for l in kos.stdout.splitlines():
        if re.match(r"D\d ", l):
            yasa["D"].append(l)
    son = [l for l in kos.stdout.splitlines() if l.startswith("PROBE ✅")]
    if kos.returncode != 0 and not yasa["D"]:
        yasa["D"].append(f"probe çöktü ({kos.returncode}): {kos.stderr.strip()[-200:]}")
    elif kos.returncode == 0 and not son:
        yasa["V1"].append("probe hüküm satırı yok")
    return son[0] if son else ""


# ── K ───────────────────────────────────────────────────────────────────────────────────────────
def katalog(yasa: dict[str, list[str]], sunucu: Path) -> None:
    kayit = D534.yorumsuz_ts(oku(sunucu / SRV_KAYIT, yasa))
    f = D534.blok_ts(kayit, "export function bolgeOlayCumlesi(") or ""
    anahtarlar = sorted(set(re.findall(r"anahtar:\s*'train:([\w.]+)'", f)))
    if len(anahtarlar) < 2:
        yasa["V1"].append(f"Server bolgeOlayCumlesi `train:` anahtarı {len(anahtarlar)} (< 2)")
    ios = {d: strings(d, yasa) for d in ("en", "tr")}
    try:
        srv = {d: json.loads((sunucu / SRV_I18N[d]).read_text(encoding="utf-8")) for d in ("en", "tr")}
    except (OSError, ValueError) as e:
        yasa["V1"].append(f"Server train.json okunamadı: {e}")
        return
    for a in anahtarlar + ["p04.durum.void"]:
        for d in ("en", "tr"):
            s, i = srv[d].get(a), ios[d].get("sk.train." + a)
            if s is None:
                yasa["K"].append(f"Server {d} train.json `{a}` yok")
            elif i is None:
                yasa["K"].append(f"iOS {d} `sk.train.{a}` yok (ayna.py --i18n)")
            elif len(re.findall(r"\{\{p\d+\}\}", s)) != len(re.findall(r"%(?:\d+\$)?@", i)):
                yasa["K"].append(f"`{a}` {d} belirteç sayısı Server {s!r} ↔ iOS {i!r}")
            elif "{{" not in s and s != i:
                yasa["K"].append(f"`{a}` {d} Server {s!r} ≠ iOS {i!r}")
    for d, iz in (("en", "VOID, no points"), ("tr", "VOID, puan yok")):
        try:
            sayfa_i = json.loads(BILGI[d].read_text(encoding="utf-8"))["sayfalar"]["train.ders.p04"]
            sayfa_s = json.loads((sunucu / SRV_BILGI[d]).read_text(encoding="utf-8"))["sayfalar"]["train.ders.p04"]
        except (OSError, ValueError, KeyError) as e:
            yasa["V1"].append(f"ⓘ train.ders.p04 {d} okunamadı: {e}")
            continue
        if sayfa_i != sayfa_s:
            yasa["K"].append(f"ⓘ train.ders.p04 {d} Server sayfasıyla birebir değil (ayna.py --yaz)")
        if not any(iz in x for x in sayfa_i.get("nasil", [])):
            yasa["K"].append(f"ⓘ train.ders.p04 {d} `nasil` VOID satırını («{iz}») taşımıyor")
    sema = D534.yorumsuz_ts(oku(sunucu / SRV_SEMA, yasa))
    m = re.search(r"export const BOLGE_DURUMLARI\s*=\s*\[([^\]]*)\]", sema)
    if not m or "'void'" not in m.group(1):
        yasa["K"].append("Server BOLGE_DURUMLARI `void` taşımıyor")
    gm = re.search(r"export const BolgeGorunurDurumSemasi[\s\S]*?bolgeler:\s*z\.array\(\s*z\s*\.object\(\{", sema)
    if not gm:
        yasa["V1"].append("Server BolgeGorunurDurumSemasi iç nesnesi bulunamadı")
        return
    ic = D534.dengeli(sema, gm.end() - 1)
    alanlar = set()
    derinlik = 0
    for satir in ic[1:-1].splitlines():
        mm = re.match(r"\s*(\w+):", satir)
        if mm and derinlik == 0:
            alanlar.add(mm.group(1))
        derinlik += satir.count("(") + satir.count("{") - satir.count(")") - satir.count("}")
    fx = json.loads(FIKSTUR.read_text(encoding="utf-8"))
    for o in fx["ornekler"]:
        for z in o["gorunur"]["bolgeler"]:
            if set(z) != alanlar:
                yasa["K"].append(f"fikstür {o['ad']} {z['id']} alanları Server'la birebir değil: "
                                 f"fazla {sorted(set(z) - alanlar)} eksik {sorted(alanlar - set(z))}")


# ── C ───────────────────────────────────────────────────────────────────────────────────────────
def caginan(yasa: dict[str, list[str]]) -> None:
    b = D534.yorumsuz(oku(KALIP, yasa))
    duz = lambda s: " ".join((s or "").split())  # noqa: E731
    if duz(D534.blok(b, "    static func durumMetni(")) != duz(
            "static func durumMetni(_ d: SKTrainBolgeDurumu) -> String { AppLocale.t(d.metinAnahtari.0, value: d.metinAnahtari.1) }"):
        yasa["C"].append("P04 durumMetni tek tablodan (`metinAnahtari`) değil")
    if duz(D534.blok(b, "    static func durumRengi(")) != duz("static func durumRengi(_ d: SKTrainBolgeDurumu) -> Color { d.rol.renk }"):
        yasa["C"].append("P04 durumRengi tek tablodan (`d.rol.renk`) değil")
    if b.count("if let olay = z.olay?.metin(baglam.ders.sonucCumleleri) {") != 1:
        yasa["C"].append("P04 olay satırı `z.olay?.metin(baglam.ders.sonucCumleleri)` değil (katalog yolu varsayılanı)")
    for ç in ('case .metin(let d) = h["st"], let st = SKTrainBolgeDurumu(rawValue: d), let turns = h["turns"].sayi else { return nil }',
              # Brif 545: karne K4 ızgarası (BÖLGE · BOY · ARA · DÖN. · SONUÇ) — söz ve renk yine iki tablodan; #446 ek: ortak
              # `SKDefterIzgarasi` rozet hücresi (x443 R11).
              "SKDefterIzgarasi.Hucre(metin: SKKalipBolge.durumMetni(s.st), renk: SKKalipBolge.durumRengi(s.st), rozet: .cerceve)"):
        if ç not in b:
            yasa["C"].append(f"P04 karne satırı: `{ç[:70]}…` yok")
    k = D534.yorumsuz(oku(KARNE, yasa))
    kd = duz(D534.blok(k, "    static func katalogdan("))
    if "let sablon = AppLocale.t(anahtar) guard sablon != anahtar else { return nil }" not in kd \
            or "TurkceSayiEki.bicimle(sablon, args, dil: AppLocale.code)" not in kd:
        yasa["C"].append("`katalogdan` anahtarın kendisini basmayı engellemiyor ya da TR ek yolu yok")
    if "katalog: (String, [CVarArg]) -> String? = Self.katalogdan) -> String? {" not in k:
        yasa["C"].append("`SKCumleSatiri.metin` varsayılan katalogu `katalogdan` değil")
    m = D534.yorumsuz(oku(MODELLER, yasa))
    if "bolgeler = dizi.compactMap(Bolge.init)" not in m or "case wait, eval, held, broken, flat, expired, void" not in m:
        yasa["C"].append("SKTrainBolgeGorunurDurumu `compactMap(Bolge.init)` ya da durum `void` yok")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    try:
        sunucu = ortak_kok("ev")
        (sunucu / SRV_KAYIT).read_text(encoding="utf-8")
    except (OSError, SystemExit) as e:
        print(f"🔴 ÖLÇÜLEMEDİ: Server kökü/dosyası okunamadı: {e}")
        return 2
    katalog(yasa, sunucu)
    caginan(yasa)
    hukum = probe(yasa)
    if yasa["V1"]:
        print("🔴 ÖLÇÜLEMEDİ: sk_train_bolge_536i")
        for b in yasa["V1"]:
            print(f"  V1 {b}")
        return 2
    kirmizi = sum(len(v) for v in yasa.values())
    if kirmizi:
        print(f"🔴 sk_train_bolge_536i: {kirmizi} bulgu")
        for y in YASALAR:
            for b in yasa[y]:
                print(f"  {y} {b}")
        return 1
    print(f"✅ sk_train_bolge_536i: {len(YASALAR)} yasa yeşil · {hukum} (Server {sunucu.name})")
    return 0


if __name__ == "__main__":
    sys.exit(main())

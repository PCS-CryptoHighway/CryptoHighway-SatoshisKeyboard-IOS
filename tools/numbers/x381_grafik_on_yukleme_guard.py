#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X381: SK Terminal grafiği soğuk açılışta geç geliyordu (TF 2017 aday 638736ea, 2026-11-19)

Ölçüm `TF-2017-kanit/x381-ilk-acilis/` (e/ üç soğuk açılış, 1 sn kadans kare + konsol saati): açılış videosu ≈ 6,5 sn;
Terminal ve BTC fiyatı 7,4. saniyede, grafik 10,4 · 10,4 · 11,4. saniyede. Kök: grafiğin mum isteği Terminal kurulunca
gidiyordu ve sunucunun önbelleksiz `GET /market/klines` okuması 2,6–3,7 sn sürüyordu. Onarım: okuma video sürerken başlar
(`SKGrafikOnYukleme`), grafik kurulunca aynı görevi bekler.

  D  ÖMÜR KURALI (swiftc) — `SKFiyatGrafikSunum.onYuklemeGecerli` KOŞAR: aynı piyasa + yaş 0 … 30 sn (sınır dahil) geçerli;
     30 sn üstü, eksi yaş, NaN, sonsuz ve başka piyasa geçersiz. Ömür = aralık / 2 (sunucunun 1m önbelleğiyle aynı sayı).
  B  BAŞLATMA — `AppCoordinator.startPrefetchingData` ön yüklemeyi yalnız SK kabuğunda, Terminal'in seçili piyasasıyla
     başlatır ve grubu bekletmez (`await` yok). `baslat`: açılış başına bir kez (`tutulan == nil`), oturum + adres şart,
     istek grafiğin isteğiyle AYNI (`"1m"` · `SKFiyatGrafikSunum.mumSayisi`).
  E  ERKEN DİNLEME — `SKTerminalBesleme.erkenDinle` fiyat deposunu VE tik saatini kurar (ilk karede BTC «—» kalmasın:
     soket 2. saniyeden beri tik alıyor, dinleyen yoktu). Çağrı B'deki aynı blokta, yalnız SK kabuğunda.
  A  ÖMÜRLE BIRAKMA — `al` görevi yalnız `onYuklemeGecerli` ise verir; geçersiz tutulanı bırakır, geçerli olanı BIRAKMAZ
     (ölçüldü: görünüm kurulurken görev yeniden başlıyor; okuyan tüketirse ikinci istek gidiyor). `birak` tutulanı bırakır.
  Y  GRAFİK — `yukle()` görevi `try? await` ile bekler (hata → bugünkü istek), iptali yoklar, BIRAKMAZ; kendi `klines`
     isteği yerinde. X287 düzeltmesi doğunca `birak` (düzeltme okuması ağdan; x287 nöbetinin görev çapası aynen). `al(` · `birak(` · `baslat(`
     uygulamada birer yerde çağrılır.
  V1 VAKUM — dosyalar okunur, swiftc koşar; okunamayan = 🔴.

Koşum: python3 tools/numbers/x381_grafik_on_yukleme_guard.py · Mutasyon: `x381_grafik_on_yukleme_mutasyon.py`.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
U = KOK / "CryptoHighway"
GRAFIK = U / "SK/Terminal/SKFiyatGrafigi.swift"
BESLEME = U / "SK/Terminal/SKTerminalBesleme.swift"
KOORDINATOR = U / "Coordinators/AppCoordinator.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"

# (istenen, tutulan, yaş ifadesi, beklenen)
VAKALAR = [
    ("BTC", "BTC", "0", True),
    ("BTC", "BTC", "12.5", True),
    ("BTC", "BTC", "30", True),
    ("BTC", "BTC", "30.001", False),
    ("BTC", "BTC", "60", False),
    ("BTC", "BTC", "-0.5", False),
    ("BTC", "BTC", "Double.nan", False),
    ("BTC", "BTC", "Double.infinity", False),
    ("ETH", "BTC", "1", False),
    ("BTC", "ETH", "1", False),
]


def yorumsuz(t: str) -> str:
    return "\n".join(s.split("//", 1)[0] for s in t.splitlines())


def govde(t: str, imza: str) -> str | None:
    """`imza`dan sonraki ilk `{ … }` gövdesi (süslü dengeli)."""
    i = t.find(imza)
    if i < 0:
        return None
    j = t.find("{", i)
    if j < 0:
        return None
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[j:k + 1]
    return None


def davranis(yasa, g: str) -> None:
    omur = re.search(r"static let onYuklemeOmruSn: Double = [^\n]+", g)
    aralik = re.search(r"static let aralikSn: Double = [^\n]+", g)
    imza = "static func onYuklemeGecerli(istenen: String, tutulan: String, yasSn: Double) -> Bool"
    fn = govde(g, imza)
    if not (omur and aralik and fn):
        yasa["V1"].append("onYuklemeOmruSn / aralikSn / onYuklemeGecerli bulunamadı")
        return
    satirlar = "\n".join(
        f'    print("{i}", S.onYuklemeGecerli(istenen: "{a}", tutulan: "{b}", yasSn: {y}))' for i, (a, b, y, _) in enumerate(VAKALAR))
    kaynak = (f"enum S {{\n    {aralik.group(0)}\n    {omur.group(0)}\n    {imza} {fn}\n}}\n"
              f"@main struct P {{ static func main() {{\n    print(\"omur\", S.onYuklemeOmruSn, S.aralikSn)\n{satirlar}\n}} }}\n")
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="x381-") as d:
        (Path(d) / "p.swift").write_text(kaynak, encoding="utf-8")
        try:
            r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(Path(d) / "p.swift"), "-o", str(Path(d) / "p")],
                               capture_output=True, text=True, env=env, timeout=600)
            if r.returncode != 0:
                yasa["V1"].append(f"swiftc derlemedi: {r.stderr.strip()[:300]}")
                return
            c = subprocess.run([str(Path(d) / "p")], capture_output=True, text=True, timeout=60)
        except (OSError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc koşmadı: {e}")
            return
    cikti = dict(s.split(" ", 1) for s in c.stdout.strip().splitlines() if " " in s)
    if cikti.get("omur") != "30.0 60.0":
        yasa["D"].append(f"ömür aralık / 2 = 30 sn değil: {cikti.get('omur')}")
    for i, (a, b, y, bekle) in enumerate(VAKALAR):
        if cikti.get(str(i)) != ("true" if bekle else "false"):
            yasa["D"].append(f"istenen {a} · tutulan {b} · yaş {y}: beklenen {bekle}, çıkan {cikti.get(str(i))}")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("D", "B", "E", "A", "Y", "V1")}
    try:
        g = yorumsuz(GRAFIK.read_text(encoding="utf-8"))
        k = yorumsuz(KOORDINATOR.read_text(encoding="utf-8"))
    except OSError as e:
        print(f"🔴 x381_grafik_on_yukleme: V1 · dosya okunamadı: {e}")
        return 1

    davranis(yasa, g)

    # B — başlatma
    on = govde(k, "private func startPrefetchingData()") or ""
    if not re.search(r"group\.addTask \{ @MainActor in\s*guard SKKabukSecimi\.ortak\.mod == \.sk else \{ return \}\s*"
                     r"SKTerminalBesleme\.erkenDinle\(\)\s*"
                     r"SKGrafikOnYukleme\.baslat\(sembol: SKTerminalDurumu\.ortak\.sembol\)\s*\}", on):
        yasa["B"].append("startPrefetchingData: erken dinleme + ön yükleme yalnız SK kabuğunda ve Terminal'in seçili piyasasıyla başlamıyor")
    if re.search(r"await\s+SKGrafikOnYukleme|SKGrafikOnYukleme\.al\(", on):
        yasa["B"].append("startPrefetchingData: ön yükleme beklenmemeli (ateşle-unut)")
    b = govde(g, "static func baslat(sembol: String)") or ""
    if "guard tutulan == nil, Auth.auth().currentUser != nil, APIConfig.adres != nil else { return }" not in b:
        yasa["B"].append("baslat: bir kez · oturum · adres koşulu yok")
    if 'SKPiyasaServisi.ortak.klines(sembol: sembol, aralik: "1m", limit: SKFiyatGrafikSunum.mumSayisi)' not in b:
        yasa["B"].append("baslat: istek grafiğin isteğiyle aynı değil (1m · mumSayisi)")
    if "tutulan = (sembol, Date().timeIntervalSince1970, gorev)" not in b:
        yasa["B"].append("baslat: görev başlangıç anıyla tutulmuyor")

    # E — erken dinleme
    e = govde(yorumsuz(BESLEME.read_text(encoding="utf-8")), "@MainActor static func erkenDinle()") or ""
    if "_ = PriceStore.shared" not in e or "_ = SKTerminalBeslemeSaati.ortak" not in e:
        yasa["E"].append("erkenDinle: fiyat deposu ve tik saati birlikte kurulmalı")

    # A — ömürle bırakma
    a = govde(g, "static func al(sembol: String)") or ""
    if not re.search(r"guard let t = tutulan else \{ return nil \}\s*let yas = Date\(\)\.timeIntervalSince1970 - t\.an\s*"
                     r"guard SKFiyatGrafikSunum\.onYuklemeGecerli\(istenen: sembol, tutulan: t\.sembol, yasSn: yas\) else \{\s*"
                     r"tutulan = nil\s*return nil\s*\}\s*return t\.gorev\s*\}$", a):
        yasa["A"].append("al: görev yalnız `onYuklemeGecerli` ise verilmeli; geçersiz tutulan bırakılmalı; geçerli olan `al`da bırakılmamalı")
    if (govde(g, "static func birak()") or "").replace(" ", "") != "{tutulan=nil}":
        yasa["A"].append("birak: tutulanı bırakmıyor")

    # Y — grafik
    y = govde(g, "private func yukle() async -> IstekGeriCekilme.Sonuc") or ""
    if not re.search(r"var hazir: \[SKKlineMumDTO\]\?\s*if let on = SKGrafikOnYukleme\.al\(sembol: sembol\) \{\s*"
                     r"hazir = try\? await on\.value\s*try Task\.checkCancellation\(\)\s*\}\s*"
                     r"let ham: \[SKKlineMumDTO\]\s*if let hazir \{\s*ham = hazir\s*\} else \{\s*"
                     r"ham = try await SKPiyasaServisi\.ortak\.klines\(sembol: sembol, aralik: \"1m\", "
                     r"limit: SKFiyatGrafikSunum\.mumSayisi\)\s*\}", y):
        yasa["Y"].append("yukle: ön yükleme `try?` ile beklenmeli, iptal yoklanmalı, okuyan BIRAKMAMALI, kendi isteği yerinde kalmalı")
    if "SKGrafikOnYukleme.birak" in y:
        yasa["Y"].append("yukle: okuyan ön yüklemeyi bırakmamalı (yeniden başlayan görev ikinci isteği atar)")
    if ".onChange(of: duzeltme) { _, d in if d != nil { SKGrafikOnYukleme.birak() } }" not in g:
        yasa["Y"].append("X287 düzeltmesi doğunca ön yükleme bırakılmıyor (düzeltme okuması ağdan gelmeli)")
    tum = ""
    for p in sorted(U.rglob("*.swift")):
        try:
            tum += yorumsuz(p.read_text(encoding="utf-8")) + "\n"
        except OSError as e:
            yasa["V1"].append(f"okunamadı {p.name}: {e}")
    if tum.count("SKGrafikOnYukleme.al(") != 1:
        yasa["Y"].append(f"`SKGrafikOnYukleme.al(` tek yerde çağrılmalı: {tum.count('SKGrafikOnYukleme.al(')}")
    if tum.count("SKGrafikOnYukleme.birak(") != 1:
        yasa["Y"].append(f"`SKGrafikOnYukleme.birak(` tek yerde çağrılmalı: {tum.count('SKGrafikOnYukleme.birak(')}")
    if tum.count("SKGrafikOnYukleme.baslat(") != 1:
        yasa["Y"].append(f"`SKGrafikOnYukleme.baslat(` tek yerde çağrılmalı: {tum.count('SKGrafikOnYukleme.baslat(')}")

    kirmizi = [(h, m) for h, l in yasa.items() for m in l]
    if kirmizi:
        print("🔴 x381_grafik_on_yukleme")
        for h, m in kirmizi:
            print(f"  {h} · {m}")
        return 1
    print(f"✅ x381_grafik_on_yukleme: D swiftc {len(VAKALAR)} vaka + ömür 30 sn · B yalnız SK kabuğu, beklenmez, istek aynı · "
          "E depo + tik saati erken · A ömürle bırakma · Y hata → kendi isteği, çağrı tek")
    return 0


if __name__ == "__main__":
    sys.exit(main())

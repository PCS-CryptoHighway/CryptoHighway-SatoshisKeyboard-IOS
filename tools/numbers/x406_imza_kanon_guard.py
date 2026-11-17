#!/usr/bin/env python3
"""X406 · imzalı işlem kaydının kanonu: Classic satırı istemcide sunucunun imzaladığı modla kurulur (2026-11-17)
· mutasyon: x406_imza_kanon_mutasyon.py

BULGU (son doğrulama a1b7d5ad RAPOR-AKIS-2B Y-B1): Fun › Terminal › İMZALI İŞLEM KAYDI › DOĞRULA — FUN satırları
GEÇERLİ, CLASSIC (Pro) satırlarının hepsi GEÇERSİZ. Kök: sunucu Classic satırını (`skMode` null) kanonda `mode=play`
imzalar (`terminal.adapter.ts` `skdenMod`), DTO ekrana `mode: "classic"` yazar (`terminal.service.ts` `modAdi`);
istemci `SKMod(rawValue:)?.prototipAdi ?? t.mode` ile `classic`i olduğu gibi bıraktı → kanon `mode=classic` → imza
tutmadı. İstemcinin kendi DEBUG harness'i kanonu kendisi kurup kendisi imzaladığı için (döngüsel) bunu göremezdi;
bu nöbetin vektörü SUNUCUNUN fonksiyonlarından (gerçek dev DB satırı, test anahtarı) gelir.

  K1 İSTEMCİ — `SKIslemDogrulama.kanonikKayit` modu tek kapıdan kurar (`SKIslemKaydi.kanonModu(t.mode)`);
     `kanonModu` Classic'i `play`e eşler; uygulamada `prototipAdi ?? ` ile elle eşleme yok.
  S  SUNUCU SÖZLEŞMESİ — `skdenMod` RANKED → craft, öteki → play; `satirdanPozisyon` modu `skdenMod(r.skMode)`dan
     alır; `modAdi` null'u `classic` yazar. Sunucu değişirse (ör. Classic'i `classic` imzalarsa) bu nöbet kırmızı:
     iki uç birlikte değişir, eski kayıtların akıbeti yazılır.
  P  swiftc (gerçek `SKIslemDogrulama.swift` + `SKIslemKaydi.swift` + DTO blokları `SKTerminalServisi.swift`ten,
     tarih çözücü `SKAkisPaneli.swift`ten): sunucu vektörü (Classic aeb300a1 · FUN 9627c3b4) → kanon bayt bayt
     sunucununki, Ed25519 test imzası GEÇERLİ; kurcalanmış sayı GEÇERSİZ; bilinmeyen mod GEÇERSİZ; ranked → craft.
  V  ÖLÇÜLEBİLİRLİK — dosyalar okunur, swiftc koşar; değilse 🔴.

Kök: `SK_X406_KOK` (mutasyon kopyası) yoksa depo kökü. Sunucu: `tools/ortak/sunucu_kok.py` (`SK_SUNUCU_WORKTREE`).
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X406_KOK") or Path(__file__).resolve().parents[2])
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "tools/ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

UYG = KOK / "CryptoHighway"
DOGRULAMA = UYG / "SK/Terminal/SKIslemDogrulama.swift"
KAYIT = UYG / "SK/Cekirdek/SKIslemKaydi.swift"
SERVIS = UYG / "SK/Terminal/SKTerminalServisi.swift"
AKIS = UYG / "SK/Terminal/SKAkisPaneli.swift"
CEKIRDEK = [KAYIT, UYG / "SK/Cekirdek/SKZar.swift", UYG / "SK/Cekirdek/SKKlavyeMerdiveni.swift",
            UYG / "SK/Cekirdek/SKSayi.swift", UYG / "Extensions&Enums/P1XSymbol.swift",
            UYG / "Extensions&Enums/TrueScale.swift", UYG / "SK/Cekirdek/SKSanalDolar.swift",
            UYG / "SK/Uyanis/SKStrikeBicim.swift", UYG / "Extensions&Enums/SymbolFormatting.swift",
            UYG / "Utils/BuyukHarf.swift"]
DTO_BLOKLARI = ["struct SKImzaAnahtariDTO", "struct SKMaliyetDokumuDTO", "struct SKKapaliIslemDTO"]
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

# Sunucu vektörü — X406 (2026-11-17): dev DB `ActiveMission` satırları (SELECT) → Server eec40cce
# `satirdanKapanis` → `imzaliKayit` → `canonicalTrade`; imza sabit tohumlu TEST anahtarıyla
# (sha256("x406-test-anahtari-uretimde-yok"), üretimde yok). Üretici: TF-2017-kanit/x406-imza/vektor-uret.ts.
TEST_ACIK = "T9HVvWGPp8zuoq/Z/sj3VI0ACof3WJ53VGZjULLOcvg="
VEKTOR = [
    dict(ad="Classic aeb300a1", id="aeb300a1-9551-4d39-bf15-8a1129757a9e", mode="classic", entry="64388.928249",
         exit="64364.602896000004", acilis="2026-11-17T08:53:17.268Z", kapanis="2026-11-17T08:53:51.156Z",
         margin="5", payout="4.98", net="-0.02", pct="-0.4", maliyet="0.01099848",
         kanon="id=aeb300a1-9551-4d39-bf15-8a1129757a9e|marketId=BTC|side=long|leverage=1.00000000|margin=5.00000000|"
               "size=5.00000000|entryPrice=64388.92824900|exitPrice=64364.60289600|openedAt=1794905597268.00000000|"
               "closedAt=1794905631156.00000000|reason=manual|payout=4.98000000|pnlNet=-0.02000000|mode=play|"
               "waived=false|pnlPct=-0.40000000|costs=0.01099848",
         imza="wrVVHHKmaF2J8MDNvXjfRXLtBRtHaSaJIXNQjmBf456TF/SOyx5zx4J3XjmoBU4/dd3G2rDnnnnzT2lEK5tuCg=="),
    dict(ad="FUN 9627c3b4", id="9627c3b4-f15c-4245-9b11-99df92fe7f3b", mode="fun", entry="64447.954151",
         exit="64423.417014", acilis="2026-11-17T08:45:55.679Z", kapanis="2026-11-17T08:46:46.804Z",
         margin="10", payout="9.97", net="-0.03", pct="-0.3", maliyet="0.02199751",
         kanon="id=9627c3b4-f15c-4245-9b11-99df92fe7f3b|marketId=BTC|side=long|leverage=1.00000000|margin=10.00000000|"
               "size=10.00000000|entryPrice=64447.95415100|exitPrice=64423.41701400|openedAt=1794905155679.00000000|"
               "closedAt=1794905206804.00000000|reason=manual|payout=9.97000000|pnlNet=-0.03000000|mode=play|"
               "waived=false|pnlPct=-0.30000000|costs=0.02199751",
         imza="8z1+L7SqWFEVUKvi21IsorS+7RF035bnQ3Jqesjvw+3R7WBr12Li5R+0IdI0b/lssunZnJgK0yf5B6QBq3FaBg=="),
]


def probe_kaynagi() -> tuple[str, int]:
    satir = ["import Foundation",
             'func vaka(_ n: Int, _ ad: String, _ s: String, _ b: String) { print(s == b ? "OK \\(n) \\(ad)" : "FAIL \\(n) \\(ad): «\\(s)» ≠ «\\(b)»") }',
             'let anahtar = SKImzaAnahtariDTO(keyId: "x406", publicKey: "%s", alg: "ed25519")' % TEST_ACIK,
             "func dto(_ id: String, _ mode: String, _ entry: Double, _ exit: Double, _ ac: String, _ kp: String, _ m: Double,"
             " _ pay: Double, _ net: Double, _ pct: Double, _ mt: Double, _ imza: String?) -> SKKapaliIslemDTO {",
             '  SKKapaliIslemDTO(id: id, marketId: "BTC", side: "long", mode: mode, leverage: 1, marginUsd: m, sizeUsd: m,'
             ' entryPrice: entry, exitPrice: exit, openedAt: ac, closedAt: kp, reason: "manual", payoutUsd: pay,'
             " pnlNetUsd: net, pnlPct: pct, gross: 0, costs: SKMaliyetDokumuDTO(open: 0, impact: 0, slippage: 0, borrow: 0,"
             ' close: 0, total: mt), breakEvenMovePct: 0, movePct: 0, atr15m: nil, signature: imza, signatureKeyId: imza == nil ? nil : "x406",'
             ' signatureVersion: imza == nil ? nil : "v2-ed25519")',
             "}",
             "func sonuc(_ s: SKIslemDogrulama.Sonuc?) -> String { s.map { $0 == .gecerli ? \"gecerli\" : \"gecersiz\" } ?? \"denenmedi\" }",
             "@main enum P { static func main() {"]
    n = 0
    for v in VEKTOR:
        args = (f'"{v["id"]}", "{{M}}", {v["entry"]}, {v["exit"]}, "{v["acilis"]}", "{v["kapanis"]}", {v["margin"]},'
                f' {v["payout"]}, {{NET}}, {v["pct"]}, {v["maliyet"]}, "{v["imza"]}"')
        asil = args.replace("{M}", v["mode"]).replace("{NET}", v["net"])
        n += 1
        satir.append(f'  vaka({n}, "{v["ad"]} kanon = sunucu baytı", SKIslemDogrulama.kanonikKayit(dto({asil})).map {{ SKIslemKaydi.kanonik($0) }} ?? "nil", "{v["kanon"]}")')
        n += 1
        satir.append(f'  vaka({n}, "{v["ad"]} DOĞRULA → GEÇERLİ", sonuc(SKIslemDogrulama.dogrula(dto({asil}), anahtar: anahtar)), "gecerli")')
        n += 1
        kurcali = args.replace("{M}", v["mode"]).replace("{NET}", "0.5")
        satir.append(f'  vaka({n}, "{v["ad"]} kurcalanmış pnlNet → GEÇERSİZ", sonuc(SKIslemDogrulama.dogrula(dto({kurcali}), anahtar: anahtar)), "gecersiz")')
    v = VEKTOR[0]
    bilinmeyen = (f'"{v["id"]}", "pro", {v["entry"]}, {v["exit"]}, "{v["acilis"]}", "{v["kapanis"]}", {v["margin"]},'
                  f' {v["payout"]}, {v["net"]}, {v["pct"]}, {v["maliyet"]}, "{v["imza"]}"')
    n += 1
    satir.append(f'  vaka({n}, "bilinmeyen mod eşlenmez → GEÇERSİZ", sonuc(SKIslemDogrulama.dogrula(dto({bilinmeyen}), anahtar: anahtar)), "gecersiz")')
    for dm, km in (("fun", "play"), ("ranked", "craft"), ("classic", "play"), ("pro", "pro")):
        n += 1
        satir.append(f'  vaka({n}, "kanonModu {dm} → {km}", SKIslemKaydi.kanonModu("{dm}"), "{km}")')
    imzasiz = bilinmeyen.replace('"pro"', '"classic"').replace(f'"{v["imza"]}"', "nil")
    n += 1
    satir.append(f'  vaka({n}, "imzasız Classic denenmez", sonuc(SKIslemDogrulama.dogrula(dto({imzasiz}), anahtar: anahtar)), "denenmedi")')
    satir.append("}}")
    return "\n".join(satir) + "\n", n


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
        yasa["V"].append(f"okunamadı: {p} ({e})")
        return ""


def blok(metin: str, baslik: str) -> str | None:
    """`baslik` satırından eşleşen kapanış parantezine kadar (dahil)."""
    i = metin.find(baslik)
    if i < 0:
        return None
    j = metin.find("{", i)
    derinlik = 0
    for k in range(j, len(metin)):
        if metin[k] == "{":
            derinlik += 1
        elif metin[k] == "}":
            derinlik -= 1
            if derinlik == 0:
                return metin[i:k + 1]
    return None


def yurut(yasa: dict[str, list[str]]) -> tuple[int, int]:
    servis = oku(SERVIS, yasa)
    akis = oku(AKIS, yasa)
    parcalar = []
    for b in DTO_BLOKLARI:
        x = blok(servis, b)
        if x is None:
            yasa["V"].append(f"SKTerminalServisi: `{b}` bloğu bulunamadı")
        parcalar.append(x or "")
    zaman = blok(akis, "enum SKZamanYazisi")
    once = blok(zaman or "", "static func once")
    if zaman is None or once is None:
        yasa["V"].append("SKAkisPaneli: `SKZamanYazisi` (ya da `once`) bloğu bulunamadı")
    else:
        parcalar.append(zaman.replace(once, ""))
    kaynak, vaka_sayisi = probe_kaynagi()
    if yasa["V"]:
        return 0, vaka_sayisi
    with tempfile.TemporaryDirectory(prefix="x406-") as t:
        ek = Path(t) / "dto.swift"
        ek.write_text("import Foundation\n\n" + "\n\n".join(parcalar) + "\n", encoding="utf-8")
        src = Path(t) / "probe.swift"
        src.write_text(kaynak, encoding="utf-8")
        env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
        try:
            d = subprocess.run(["xcrun", "swiftc", "-parse-as-library", *map(str, CEKIRDEK), str(DOGRULAMA), str(ek), str(src),
                                "-o", str(Path(t) / "p")], env=env, capture_output=True, text=True, timeout=600)
            if d.returncode != 0:
                hata = [x for x in d.stderr.splitlines() if "error:" in x][:1] or d.stderr.strip().splitlines()[-1:]
                yasa["P"].append(f"swiftc derlenmedi: {hata[0][:240] if hata else ''}")
                return 0, vaka_sayisi
            k = subprocess.run([str(Path(t) / "p")], capture_output=True, text=True, timeout=60)
        except (FileNotFoundError, subprocess.TimeoutExpired) as e:
            yasa["V"].append(f"swiftc koşulamadı: {e}")
            return 0, vaka_sayisi
    satir = k.stdout.splitlines()
    ok = [x for x in satir if x.startswith("OK ")]
    yasa["P"].extend(x for x in satir if not x.startswith("OK "))
    if len(ok) != vaka_sayisi and not yasa["P"]:
        yasa["V"].append(f"vakalar eksik ({len(ok)}/{vaka_sayisi}) · rc={k.returncode}")
    return len(ok), vaka_sayisi


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("K1", "S", "P", "V")}
    dg = kodsuz(oku(DOGRULAMA, yasa))
    if dg:
        kk = blok(dg, "static func kanonikKayit") or ""
        if "let mod = SKIslemKaydi.kanonModu(t.mode)" not in kk or "mode: mod," not in kk:
            yasa["K1"].append("SKIslemDogrulama.kanonikKayit: mod `SKIslemKaydi.kanonModu(t.mode)` tek kapısından kurulmuyor")
    kd = kodsuz(oku(KAYIT, yasa))
    if kd:
        km = blok(kd, "public static func kanonModu(_ dtoModu: String) -> String") or ""
        if not re.search(r'if dtoModu == "classic" \{ return SKMod\.fun\.prototipAdi \}', km):
            yasa["K1"].append("SKIslemKaydi.kanonModu: Classic satırı `play`e (SKMod.fun.prototipAdi) eşlenmiyor — sunucu `play` imzalar")
        if "return SKMod(rawValue: dtoModu)?.prototipAdi ?? dtoModu" not in km:
            yasa["K1"].append("SKIslemKaydi.kanonModu: fun/ranked eşlemesi (`SKMod.prototipAdi`, bilinmeyen aynen) yok")
    taranan = 0
    for f in sorted(UYG.rglob("*.swift")):
        taranan += 1
        for i, l in enumerate(kodsuz(f.read_text(encoding="utf-8")).split("\n"), 1):
            if re.search(r"\.prototipAdi\s*\?\?", l) and not (f == KAYIT and "return SKMod(rawValue: dtoModu)?.prototipAdi ?? dtoModu" in l):
                yasa["K1"].append(f"{f.relative_to(KOK)}:{i} elle mod eşlemesi (`prototipAdi ?? …`): {l.strip()[:90]}")
    if taranan < 100:
        yasa["V"].append(f"tarama kör ({taranan} Swift dosyası)")

    sunucu = ortak_kok()
    adapter = kodsuz(oku(sunucu / "src/features/sk-terminal/terminal.adapter.ts", yasa))
    servis = kodsuz(oku(sunucu / "src/features/sk-terminal/terminal.service.ts", yasa))
    if adapter:
        if not re.search(r"export const skdenMod = \(m: SkMod \| null\): Mode => \(m === 'RANKED' \? 'craft' : 'play'\)", adapter):
            yasa["S"].append("Server terminal.adapter.ts `skdenMod` değişti (RANKED → craft, öteki → play değil) — istemci kanonu yeniden sına")
        pz = blok(adapter, "export function satirdanPozisyon") or ""
        if "mode: skdenMod(r.skMode)," not in pz:
            yasa["S"].append("Server satirdanPozisyon: imzalanan mod `skdenMod(r.skMode)`dan gelmiyor")
    if servis:
        if not re.search(r"const modAdi = \(m: string \| null\): TerminalModu \| 'classic' => \(m === 'RANKED' \? 'ranked' : m === 'FUN' \? 'fun' : 'classic'\)", servis):
            yasa["S"].append("Server terminal.service.ts `modAdi` değişti (DTO modu: ranked · fun · classic değil)")
        if "kaydiImzalaVarsa(imzaliKayit(satirdanKapanis(" not in servis:
            yasa["S"].append("Server kapanış imzası `imzaliKayit(satirdanKapanis(…))` yolundan atılmıyor")

    vaka, toplam = yurut(yasa)
    kirmizi = [f"{k} · {m}" for k, v in yasa.items() for m in v]
    if kirmizi:
        for m in kirmizi:
            print("  🔴", m)
        print(f"🔴 x406_imza_kanon: {len(kirmizi)} ihlal")
        return 1
    print(f"✅ x406_imza_kanon: K1 mod tek kapıdan (classic → play) · {taranan} dosyada elle eşleme 0 · "
          f"S sunucu skdenMod / modAdi sözleşmesi · P swiftc {vaka}/{toplam} vaka (Classic + FUN sunucu vektörü GEÇERLİ)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

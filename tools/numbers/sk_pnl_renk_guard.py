#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
PNL RENK NÖBETİ — renk metnin yuvarlanmış değerinden okunur (TF 2009 K3, 2026-10-03)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
TF 2009 ön kontrolü: açık pozisyon kartı -0,004 $ zararı "+$0,00" yazıp
KIRMIZI boyadı. Metin `SKSanalDolar.isaretli` (cent'e yuvarlar, sıfırda `+`
— Server KARAR 52 sanal $ kuralı) ama renk ham `pnlNet < 0`dan okunuyordu.
Yüzde de aynı sınıftaydı: -0,001 → "-0.00%", 0 → "+0.00%" (Server
`sayi.rules.ts › yuzdeMetni` sıfırı işaretsiz yazar).

═══ YASALAR ══════════════════════════════════════════════════════════════════
  R1 · HAM RENK  — SK ekranlarında `x < 0 ? .rdlZarar : .rdlVeri` (ve `>=`,
                   `>`, `<=` biçimleri) YOK; renk `skParaYonRengi` /
                   `skYuzdeYonRengi` geçidinden. İstisnalar: tam sayı Elo
                   farkı (`eloDelta`, yuvarlama yok) ve değeri bir üst
                   satırda `let y = SKStrikeBicim.yuvarla(…)` ile YUVARLANMIŞ
                   `y` (skPiyasaRengi ailesi — zaten metnin değeri).
  R2 · DAVRANIŞ  — derlenmiş `SKSanalDolar`: sabit vektörler + 40.000 rastgele
                   değerde metin işareti ile `yon`/`yuzdeYonu` birebir.
  R3 · GEÇİT     — `skParaYonRengi` `SKSanalDolar.yon`, `skYuzdeYonRengi`
                   `SKSanalDolar.yuzdeYonu` okur; `yuzde` işaretini
                   `yuzdeYonu`ndan alır.
  R4 · PnL ÇİFTİ — (dil-rol dilimi, TF 2009 K3 kalıntısı: kart gri "+$0,00"
                   altına kırmızı "-0.12%" basıyordu). Tutar, işaret ve
                   yüzde TUTARIN yuvarlanmış değerinden — KARAR 160 c · X262:
                   yüzde artık kendi değerinden (tutar sıfırda sıfırlanmaz):
                   R4a uygulamada `SKSanalDolar.isaretli(` yalnız
                       `SKSanalDolar.swift`te (yüzeyler `pnl` okur: sıfırda
                       işaretsiz) · `pnl` gövdesi `yon(` okur;
                   R4b aynı satırda PnL tutarı + `yuzde(` → `pnlYuzdesi(`;
                       tutardan sonraki 8 satırda `yuzde(…pnlPct…)` →
                       `pnlYuzdesi(`; bilinen çift yüzeyleri (CIFT_YUZEYLERI)
                       en az o kadar `pnlYuzdesi` taşır;
                   R4c derlenmiş probe: vektörler + 40.000 değerde tutar
                       işareti = yön ve yanındaki yüzde = yüzdenin kendi
                       biçimi (KARAR 160 c · X262: tutar $0,00 olsa da
                       yüzde sıfırlanmaz; önce «sıfır tutarın yüzdesi 0.00%»).
VAKUM: dosyalar yoksa ya da swiftc yoksa YEŞİL DEMEZ (2).
Mutasyon: `python3 tools/numbers/sk_pnl_renk_mutasyon.py`.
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

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
SK = UYG / "SK"
DOLAR = SK / "Cekirdek/SKSanalDolar.swift"
PARCALAR = SK / "Bilesen/SKPiyasaParcalari.swift"
SAYI = SK / "Cekirdek/SKSayi.swift"
# K6 · I-K6-1: `yuzde(…, dil:)` ve `yuzdeYonu` tek biçimleyici `SKSayi`ye devreder.
KAYNAKLAR = [DOLAR, SAYI, UYG / "Extensions&Enums/SymbolFormatting.swift", UYG / "Utils/BuyukHarf.swift"]
HARNESS = KOK / "tools/numbers/pnl-renk/main.swift"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
HAM = re.compile(r"(<=|>=|<|>)\s*0(\.0)?\s*\)?\s*\?\s*(Color)?\.rdl(Zarar|Veri)\b")
ISTISNA = ("eloDelta",)
TUTAR = re.compile(r"SKSanalDolar\.pnl\(|isaretliDolar\(")
# Tutar + yüzde yan yana duran PnL yüzeyleri (dosya → en az `pnlYuzdesi(` sayısı).
CIFT_YUZEYLERI = {
    "SK/Terminal/SKPozisyonPaneli.swift": 4,   # açık kart başlığı ×2 · kapanış karnesi ×2
    "SK/Terminal/SKIslemGecmisi.swift": 1,
    "SK/Lsa/SKLsaEkrani.swift": 1,
    "SK/Uyanis/SKUyanisStrikeSahnesi.swift": 2,  # canlı kart · sonuç
}
BEKLENEN = {
    "yon(-0.004)": 0, "yon(-0.005)": -1, "yon(0.004)": 0, "yon(0.006)": 1, "yon(-0.0)": 0,
    "isaretli(-0.004,tr)": "+$0,00",
    "yuzde(-0.001)": "0.00%", "yuzde(0)": "0.00%", "yuzde(-0.12)": "-0.12%", "yuzde(0.12)": "+0.12%",
    "yuzde(-0.001,tr)": "%0,00", "yuzde(-0.12,tr)": "-%0,12", "yuzde(0.12,tr)": "+%0,12",
    "yuzde(pnlYuzdesi(-0.12,-0.004),tr)": "-%0,12",   # KARAR 160 c · X262: yüzde kendi değerinden
    "yuzdeYonu(-0.004)": 0, "yuzdeYonu(-0.006)": -1,
    "pnl(-0.004,tr)": "$0,00", "pnl(0.004,en)": "$0.00", "pnl(0.75,en)": "+$0.75", "pnl(-0.75,tr)": "-$0,75",
    "yuzde(pnlYuzdesi(-0.12,-0.004))": "-0.12%", "yuzde(pnlYuzdesi(-0.12,-0.01))": "-0.12%",   # KARAR 160 c · X262
}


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
            return t[j:k + 1]
    return ""


def olc() -> tuple[dict | None, str]:
    swiftc = shutil.which("swiftc")
    if not swiftc:
        p = subprocess.run(["xcrun", "-f", "swiftc"], capture_output=True, text=True,
                           env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR})
        swiftc = p.stdout.strip() if p.returncode == 0 else None
    if not swiftc:
        return None, "swiftc bulunamadı (DEVELOPER_DIR?)"
    ozet = hashlib.sha256()
    for k in KAYNAKLAR + [HARNESS]:
        ozet.update(k.read_bytes())
    ozet.update(subprocess.run([swiftc, "--version"], capture_output=True, text=True).stdout.encode())
    onbellek = Path(tempfile.gettempdir()) / f"sk-pnl-renk-{ozet.hexdigest()[:16]}"
    if not onbellek.is_file():
        with tempfile.TemporaryDirectory() as td:
            gecici = Path(td) / "pr"
            d = subprocess.run([swiftc, *map(str, KAYNAKLAR), str(HARNESS), "-o", str(gecici)],
                               capture_output=True, text=True,
                               env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR})
            if d.returncode != 0:
                return None, "swiftc derlemedi: " + (d.stderr.strip().splitlines() or [""])[-1]
            for eski in Path(tempfile.gettempdir()).glob("sk-pnl-renk-*"):
                try:
                    eski.unlink()
                except OSError:
                    pass
            shutil.copy2(gecici, onbellek)
            onbellek.chmod(0o755)
    r = subprocess.run([str(onbellek)], capture_output=True, text=True)
    if r.returncode != 0:
        return None, "harness çöktü: " + (r.stderr.strip().splitlines() or [""])[-1]
    try:
        return json.loads(r.stdout), ""
    except json.JSONDecodeError as e:
        return None, f"harness çıktısı JSON değil: {e}"


def main() -> int:
    for p in KAYNAKLAR + [PARCALAR, HARNESS]:
        if not p.is_file():
            print(f"🔴 VAKUM: {p.relative_to(KOK)} yok")
            return 2
    kirmizi: list[str] = []

    taranan = 0
    for p in sorted(SK.rglob("*.swift")):
        taranan += 1
        satirlar = yorumsuz(p.read_text(encoding="utf-8")).splitlines()
        for no, satir in enumerate(satirlar, 1):
            yuvarli = re.search(r"\by\s*(<=|>=|<|>)\s*0\b", satir) and any(
                re.search(r"let\s+y\s*=\s*SKStrikeBicim\.yuvarla\(", s) for s in satirlar[max(0, no - 3):no - 1])
            if HAM.search(satir) and not yuvarli and not any(i in satir for i in ISTISNA):
                kirmizi.append(f"R1 HAM RENK: {p.relative_to(UYG)}:{no} renk ham değerden — "
                               "`skParaYonRengi`/`skYuzdeYonRengi` gerekir")

    # R4a · R4b
    for p in sorted(UYG.rglob("*.swift")):
        if p == DOLAR:
            continue
        satirlar = yorumsuz(p.read_text(encoding="utf-8")).splitlines()
        goreli = str(p.relative_to(UYG))
        for no, satir in enumerate(satirlar, 1):
            if "SKSanalDolar.isaretli(" in satir:
                kirmizi.append(f"R4a İŞARETLİ: {goreli}:{no} `SKSanalDolar.isaretli` sıfırda `+` basar — "
                               "PnL yüzeyi `SKSanalDolar.pnl` okur")
            if "yuzde(" in satir and TUTAR.search(satir) and "pnlYuzdesi(" not in satir:
                kirmizi.append(f"R4b ÇİFT: {goreli}:{no} tutar + yüzde aynı satırda, yüzde `pnlYuzdesi`nden değil")
            if re.search(r"yuzde\([^\n]*pnlPct", satir) and "pnlYuzdesi(" not in satir and any(
                    TUTAR.search(s) for s in satirlar[max(0, no - 9):no - 1]):
                kirmizi.append(f"R4b ÇİFT: {goreli}:{no} tutarın altındaki yüzde `pnlYuzdesi`nden değil")
    for goreli, alt in CIFT_YUZEYLERI.items():
        p = UYG / goreli
        if not p.is_file():
            kirmizi.append(f"R4b ÇİFT: {goreli} yok (çift yüzeyi taşındıysa tablo güncellenir)")
            continue
        n = yorumsuz(p.read_text(encoding="utf-8")).count("pnlYuzdesi(")
        if n < alt:
            kirmizi.append(f"R4b ÇİFT: {goreli} `pnlYuzdesi` {n} < {alt}")

    dolar = yorumsuz(DOLAR.read_text(encoding="utf-8"))
    if "yon(" not in govde(dolar, "public static func pnl("):
        kirmizi.append("R4a GEÇİT: `pnl` tutarın yuvarlanmış yönünü (`yon`) okumuyor")
    # KARAR 160 c · X262: `pnlYuzdesi` yüzdeyi tutardan SIFIRLAMAZ (TF 2009 K3'ün fazlası geri alındı).
    py = govde(dolar, "public static func pnlYuzdesi(")
    if not py or "yon(" in py or "? 0" in py or "return pct" not in py:
        kirmizi.append("R4a GEÇİT: `pnlYuzdesi` yüzdeyi kendi değerinden döndürmüyor (KARAR 160 c · X262)")
    parca = yorumsuz(PARCALAR.read_text(encoding="utf-8"))
    if "SKSanalDolar.yon(" not in govde(parca, "func skParaYonRengi("):
        kirmizi.append("R3 GEÇİT: `skParaYonRengi` `SKSanalDolar.yon` okumuyor")
    if "SKSanalDolar.yuzdeYonu(" not in govde(parca, "func skYuzdeYonRengi("):
        kirmizi.append("R3 GEÇİT: `skYuzdeYonRengi` `SKSanalDolar.yuzdeYonu` okumuyor")
    # K6 · I-K6-1: dilli `yuzde` `SKSayi.yuzde`ye, `yuzdeYonu` `SKSayi.yuzdeYonu`na devreder
    # (ikisi aynı kesin yuvarlamadan); dilsiz eski `yuzde` (geçişte) `yuzdeYonu`nu okur.
    sayi = yorumsuz(SAYI.read_text(encoding="utf-8"))
    if "SKSayi.yuzde(" not in govde(dolar, "public static func yuzde(_ pct: Double, dil:"):
        kirmizi.append("R3 GEÇİT: `SKSanalDolar.yuzde(_:dil:)` `SKSayi.yuzde`ye devretmiyor")
    if "SKSayi.yuzdeYonu(" not in govde(dolar, "public static func yuzdeYonu("):
        kirmizi.append("R3 GEÇİT: `SKSanalDolar.yuzdeYonu` `SKSayi.yuzdeYonu`na devretmiyor")
    if "public static func yuzde(_ pct: Double) " in dolar and \
            "yuzdeYonu(" not in govde(dolar, "public static func yuzde(_ pct: Double) "):
        kirmizi.append("R3 GEÇİT: dilsiz `SKSanalDolar.yuzde` işaretini `yuzdeYonu`ndan almıyor")
    if "govdeSifir(" not in govde(sayi, "public static func yuzdeYonu(") or \
            "govdeSifir(" not in govde(sayi, "public static func yuzde(_ p: Double, dil: SKParaDili, hane: ClosedRange<Int>)"):
        kirmizi.append("R3 GEÇİT: `SKSayi.yuzde` ile `SKSayi.yuzdeYonu` sıfırı aynı gövde ölçüsüyle (`govdeSifir`) okumuyor")

    olcum, neden = olc()
    if olcum is None:
        print(f"🔴 VAKUM: R2 ÖLÇÜLEMEDİ — {neden}")
        return 2
    for ad, bek in BEKLENEN.items():
        gor = olcum["sabit"].get(ad)
        if gor != bek:
            kirmizi.append(f"R2 DAVRANIŞ: `{ad}` = {gor!r}, beklenen {bek!r}")
    t = olcum["tarama"]
    if t["sayi"] < 40_000:
        print(f"🔴 VAKUM: tarama {t['sayi']} < 40000")
        return 2
    if t["paraUyusmaz"] or t["yuzdeUyusmaz"]:
        kirmizi.append(f"R2 DAVRANIŞ: metin işareti ↔ yön uyuşmazlığı para {t['paraUyusmaz']} · "
                       f"yüzde {t['yuzdeUyusmaz']} — örnek {t['ornek']}")
    if t.get("ciftUyusmaz", -1) != 0:
        kirmizi.append(f"R4c PnL ÇİFTİ: tutar işareti/sıfır yüzde uyuşmazlığı {t.get('ciftUyusmaz')} — örnek {t['ornek']}")

    if taranan < 100:
        print(f"🔴 VAKUM: SK altında {taranan} Swift dosyası")
        return 2
    if kirmizi:
        for k in kirmizi:
            print(f"🔴 {k}")
        return 1
    print(f"✅ PNL RENK: {taranan} SK dosyasında ham renk yok · {len(BEKLENEN)} vektör + "
          f"{t['sayi']} rastgele değerde metin işareti = renk yönü · PnL çifti tek değerden "
          f"({len(CIFT_YUZEYLERI)} çift yüzeyi)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

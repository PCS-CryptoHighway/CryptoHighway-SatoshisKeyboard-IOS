#!/usr/bin/env python3
"""CÜZDAN DTO NÖBETİ — iOS Blok 455 (S2-e' · K4-27 · ISTEMCI-SOZLESME-BORCU-PLAN I-1)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Server `GET /sk/wallet` (`sk-cuzdan/cuzdan.service.ts` @467339cd) gövdesi
 `CuzdanDurumu` + `CuzdanGovdesi`dir. iOS `SKCuzdanDurumuDTO` bunların dördünü
 çözmüyordu: `starterPack` · `connectPrompt` · `keyboard.equipped` · `starterKit`.
 İkinci okuyucu (`SKPaketServisi`) aynı gövdeyi kendi dar DTO'suyla okuyordu —
 iki ayna, iki sapma yeri.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D1 GÖVDE — `SKCuzdanDurumuDTO` alanları = Server `CuzdanDurumu` + `CuzdanGovdesi`
     üst düzey alanları, AYNI SIRA; iOS'un tek adlı fazlası `created` (yalnız
     `POST /sk/wallet/link` cevabı). Bu bloğun dört alanı opsiyonel (add-only:
     eski Server göndermezse durum yine okunur, değer uydurulmaz).
  D2 İÇ NESNE — `starterPack` · `connectPrompt` · `keyboard` · `starterKit`
     satır içi tipleri ve `SkKeyboardDTO` (`sk-klavye/klavye.service.ts`) iOS
     yapılarında birebir, aynı sıra, tip eşlemesi tablodan (`null` → `?`).
  C1–C5 ÇÖZME — `SKCuzdan*DTO` yapıları dosyadan kesilip swiftc'de derlenir ve
     Server biçimli fikstür (`cuzdan_dto_455_ornek.json`: bağlı+kit+klavye ·
     misafir boş · eski sunucu alansız) GERÇEKTEN çözülür.
  F1 FİKSTÜR — fikstür gövdelerinin anahtar kümesi Server arayüzleriyle aynı
     (eski-sunucu gövdesi yalnız `CuzdanDurumu`nun ilk altı alanı): fikstür
     Server'dan ayrışırsa 🔴 — C yasaları bayat örnekle yeşil olamaz.
  P1 İKİNCİ OKUYUCU — `SKPaketServisi` `/sk/wallet`ı `SKCuzdanDurumuDTO` ile
     okur; ayrı `SKPaketCuzdanDTO` 0.
  V1 VAKUM — Server dosyaları okunur, arayüzler bulunur, fikstür ≥ 3 gövde.
Server kökü `tools/ortak/sunucu_kok` (tek kapı); çözülemezse ÖLÇÜLEMEDİ (2).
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

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
SERVIS = UYG / "SK" / "Uyanis" / "SKUyanisCuzdanServisi.swift"
PAKET = UYG / "SK" / "Paket" / "SKPaketServisi.swift"
PROBE = Path(__file__).resolve().parent / "cuzdan_dto_455_probe.swift"
ORNEK = Path(__file__).resolve().parent / "cuzdan_dto_455_ornek.json"
SRV_CUZDAN = "src/features/sk-cuzdan/cuzdan.service.ts"
SRV_KLAVYE = "src/features/sk-klavye/klavye.service.ts"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"

IOS_FAZLA = ("created",)
YENI = ("starterPack", "connectPrompt", "keyboard", "starterKit")
# Server satır içi nesne alanı → iOS yapısı.
IC = {"starterPack": "SKCuzdanBaslangicPaketiDTO", "connectPrompt": "SKCuzdanSoruHakkiDTO",
      "keyboard": "SKCuzdanKlavyeYuvasiDTO", "starterKit": "SKCuzdanKitDTO"}
KLAVYE_SW = "SKCuzdanKlavyeDTO"
# TS `number` kesirli olabilen alanlar (Sanal $ · kaldıraç); öteki `number` Int.
KESIRLI = {"usd", "leverage"}
DIZE_TIPLER = {"string", "SkForgeKind", "Tier", "SkKeyboardStatus", "SkWalletProvider"}
YASALAR = ("D1", "D2", "C1", "C2", "C3", "C4", "C5", "F1", "P1", "V1")


def ts_ust_alanlar(ts: str, ad: str) -> list[tuple[str, str]] | None:
    """`export interface <ad>` gövdesinin 2 boşluk girintili alanları: (ad, tip metni)."""
    m = re.search(r"export interface " + ad + r"\b[^{]*\{(.*?)\n\}", ts, re.S)
    if not m:
        return None
    return [(a, t.strip().rstrip(";")) for a, t in re.findall(r"^  (\w+)\??: (.+)$", m.group(1), re.M)]


def ts_satir_ici(tip: str) -> list[tuple[str, str]]:
    m = re.fullmatch(r"\{ (.*) \}", tip)
    return [(a, t.strip()) for a, t in re.findall(r"(\w+)\??: ([^;]+)", m.group(1))] if m else []


def sw_alanlar(sw: str, ad: str) -> list[tuple[str, str]] | None:
    m = re.search(r"struct " + ad + r"\b[^{]*\{(.*?)\n\}", sw, re.S)
    if not m:
        return None
    return [(a, t.strip()) for a, t in re.findall(r"^    let (\w+): ([^=\n/]+)", m.group(1), re.M)]


def beklenen_sw(ad: str, ts_tip: str, ic_ad: str | None = None) -> str:
    """TS tipi → beklenen Swift tipi."""
    parca = [p.strip() for p in ts_tip.split("|")]
    bos = "null" in parca
    cekirdek = [p for p in parca if p != "null"]
    t = cekirdek[0] if len(cekirdek) == 1 else "?"
    if ic_ad:
        sw = ic_ad
    elif t == "boolean":
        sw = "Bool"
    elif t == "number":
        sw = "Double" if ad in KESIRLI else "Int"
    elif t in DIZE_TIPLER:
        sw = "String"
    elif t == "SkKeyboardDTO":
        sw = KLAVYE_SW
    else:
        sw = f"<{ts_tip}>"
    return sw + ("?" if bos else "")


def yapilari_kes(sw: str) -> str:
    """`struct SKCuzdan…DTO` bloklarını süslü parantez dengesiyle keser."""
    parcalar = []
    for m in re.finditer(r"^struct SKCuzdan\w*DTO\b", sw, re.M):
        derinlik = 0
        for k in range(sw.index("{", m.start()), len(sw)):
            if sw[k] == "{":
                derinlik += 1
            elif sw[k] == "}":
                derinlik -= 1
                if derinlik == 0:
                    parcalar.append(sw[m.start():k + 1])
                    break
    return "import Foundation\n\n" + "\n\n".join(parcalar) + "\n"


def cozme(yasa: dict[str, list[str]], sw: str) -> None:
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-cuzdan-455-") as d:
        dto = Path(d) / "dto.swift"
        dto.write_text(yapilari_kes(sw), encoding="utf-8")
        cikti = Path(d) / "probe"
        try:
            derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(dto), str(PROBE), "-o", str(cikti)],
                                   capture_output=True, text=True, env=env, timeout=300)
        except (OSError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc koşmadı: {e}")
            return
        if derle.returncode != 0:
            hata = [l for l in derle.stderr.splitlines() if "error:" in l] or derle.stderr.strip().splitlines() or ["?"]
            yasa["C1"].append(f"probe derlenmedi: {hata[0][-200:]}")
            return
        kos = subprocess.run([str(cikti), str(ORNEK)], capture_output=True, text=True, timeout=60)
    for l in kos.stdout.splitlines():
        mm = re.match(r"(C\d) (.*)", l)
        if mm and mm.group(1) in yasa:
            yasa[mm.group(1)].append(mm.group(2))
    if kos.returncode != 0 and not any(yasa[y] for y in ("C1", "C2", "C3", "C4", "C5")):
        yasa["C1"].append(f"probe çöktü (çıkış {kos.returncode}): {kos.stderr.strip()[-200:]}")
    elif kos.returncode == 0 and "PROBE ✅" not in kos.stdout:
        yasa["V1"].append("probe hüküm satırı yok")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    sunucu = ortak_kok("ev")
    try:
        cuz = (sunucu / SRV_CUZDAN).read_text(encoding="utf-8")
        kla = (sunucu / SRV_KLAVYE).read_text(encoding="utf-8")
    except OSError as e:
        print(f"🔴 ÖLÇÜLEMEDİ: Server dosyası okunamadı ({sunucu.name}): {e}")
        return 2
    sw = SERVIS.read_text(encoding="utf-8")
    paket = PAKET.read_text(encoding="utf-8")

    durum = ts_ust_alanlar(cuz, "CuzdanDurumu")
    govde = ts_ust_alanlar(cuz, "CuzdanGovdesi")
    klavye = ts_ust_alanlar(kla, "SkKeyboardDTO")
    if not durum or not govde or not klavye:
        yasa["V1"].append(f"Server arayüzü yok: CuzdanDurumu={bool(durum)} CuzdanGovdesi={bool(govde)} SkKeyboardDTO={bool(klavye)}")
    else:
        srv = durum + govde
        srv_tip = dict(srv)
        if len(srv) < 13:
            yasa["V1"].append(f"Server gövdesi {len(srv)} alan (< 13): ayrıştırma bozuk")
        # D1
        dto = sw_alanlar(sw, "SKCuzdanDurumuDTO")
        if dto is None:
            yasa["D1"].append("`struct SKCuzdanDurumuDTO` yok")
        else:
            adlar = [a for a, _ in dto if a not in IOS_FAZLA]
            bek = [a for a, _ in srv]
            if adlar != bek:
                yasa["D1"].append(f"`SKCuzdanDurumuDTO` alanları {adlar} ≠ Server {bek} (birebir, aynı sıra; fazla yalnız {IOS_FAZLA})")
            dto_tip = dict(dto)
            for a in YENI:
                b = beklenen_sw(a, srv_tip.get(a, ""), IC[a]) + "?"
                if a in dto_tip and dto_tip[a] != b:
                    yasa["D1"].append(f"`SKCuzdanDurumuDTO.{a}: {dto_tip[a]}` ≠ `{b}` (add-only → opsiyonel)")
            # D2 satır içi nesneler
            for a, sw_ad in IC.items():
                ic = ts_satir_ici(srv_tip.get(a, ""))
                got = sw_alanlar(sw, sw_ad)
                if not ic:
                    yasa["V1"].append(f"Server `{a}` satır içi tipi ayrışmadı: {srv_tip.get(a)!r}")
                elif got is None:
                    yasa["D2"].append(f"`struct {sw_ad}` yok (Server `{a}`)")
                else:
                    bek2 = [(n, beklenen_sw(n, t)) for n, t in ic]
                    if got != bek2:
                        yasa["D2"].append(f"`{sw_ad}` {got} ≠ Server `{a}` {bek2}")
        got_k = sw_alanlar(sw, KLAVYE_SW)
        bek_k = [(n, beklenen_sw(n, t)) for n, t in klavye]
        if len(klavye) < 15:
            yasa["V1"].append(f"SkKeyboardDTO {len(klavye)} alan (< 15): ayrıştırma bozuk")
        if got_k is None:
            yasa["D2"].append(f"`struct {KLAVYE_SW}` yok (Server `SkKeyboardDTO`)")
        elif got_k != bek_k:
            yasa["D2"].append(f"`{KLAVYE_SW}` {got_k} ≠ Server `SkKeyboardDTO` {bek_k}")

        # F1 fikstür ↔ Server
        try:
            ornek = json.loads(ORNEK.read_text(encoding="utf-8"))
            govdeler = ornek["govdeler"]
        except (OSError, ValueError, KeyError) as e:
            yasa["V1"].append(f"fikstür okunamadı: {e}")
            govdeler = []
        if len(govdeler) < 3:
            yasa["V1"].append(f"fikstür {len(govdeler)} gövde (< 3)")
        tam = [a for a, _ in srv]
        eski = [a for a, _ in durum][:6]
        klavye_ad = [a for a, _ in klavye]
        for g in govdeler:
            anah = list(g["govde"])
            if anah not in (tam, eski):
                yasa["F1"].append(f"{g['ad']}: anahtarlar {anah} ne tam Server gövdesi ne eski sunucu ilk altı")
            for a in YENI:
                ic_ad = [n for n, _ in ts_satir_ici(srv_tip.get(a, ""))]
                if a in g["govde"] and list(g["govde"][a]) != ic_ad:
                    yasa["F1"].append(f"{g['ad']}: `{a}` anahtarları {list(g['govde'][a])} ≠ Server {ic_ad}")
            eq = (g["govde"].get("keyboard") or {}).get("equipped")
            if eq is not None and list(eq) != klavye_ad:
                yasa["F1"].append(f"{g['ad']}: `keyboard.equipped` anahtarları ≠ Server SkKeyboardDTO")
        if not any((g["govde"].get("keyboard") or {}).get("equipped") for g in govdeler):
            yasa["F1"].append("fikstürde dolu `keyboard.equipped` yok (C4 boş geçer)")

    # C1–C5
    cozme(yasa, sw)

    # P1 ikinci okuyucu
    if "SKPaketCuzdanDTO" in paket:
        yasa["P1"].append("`SKPaketCuzdanDTO` hâlâ var (ikinci ayna)")
    if not re.search(r"SKCuzdanDurumuDTO\?\s*=\s*try\? await istek\(Endpoint\(path: \"/sk/wallet\"", paket):
        yasa["P1"].append("`SKPaketServisi` `/sk/wallet`ı `SKCuzdanDurumuDTO` ile okumuyor")

    kirmizi = sum(len(v) for v in yasa.values())
    if kirmizi:
        print(f"🔴 cuzdan_dto_455: {kirmizi} bulgu")
        for y in YASALAR:
            for b in yasa[y]:
                print(f"  {y} {b}")
        return 1
    print(f"✅ cuzdan_dto_455: {len(YASALAR)} yasa yeşil (Server {sunucu.name})")
    return 0


if __name__ == "__main__":
    sys.exit(main())

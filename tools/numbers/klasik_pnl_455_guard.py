#!/usr/bin/env python3
"""CLASSIC NET PnL NÖBETİ — iOS Blok 455 (K19-1 c · ISTEMCI-SOZLESME-BORCU-PLAN I-2)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Classic pozisyon listesinin `pnlUsd`'si Server'da SATIRIN kuralıyla hesaplanır
 (`activeMission.service` › `getActiveMissionsWithPnl`): SK_1 satırı NET
 (`terminal.klasik.rules` › `sk1NetP1x` — açılış/kapanış ücreti, etki, kayma,
 ödünç düşülmüş, @e8487268), CH_13 satırı ÖDENECEK tutar (`payablePnl`: brüt −
 `settledP1x`). `PositionsViewModel.recalculatePnL` her fiyat tikinde ikisini de
 brüt `priceDiff * margin * leverage` ile eziyordu: ücret ekranda yok oluyordu
 (DERSLER KARAR 10: ücret yumuşatılmaz), harvest edilmiş kâr iki kez görünüyordu.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  K1 ÇÖZME — `Position` telin `rulesVersion` ve `settledP1x` alanlarını çözer
     (add-only, opsiyonel; eski sunucu göndermez).
  K2 SK_1 — `KlasikPnlKurali.canliPnl` SK_1 satırında nil döner: istemci yazmaz,
     Server'ın net değeri korunur (istemcide ücret/ödünç girdisi yok — uydurma
     net hesap yok). Karşı örnek: brüt +50, Server net 38.71 → 38.71 kalır.
  K3 CH_13 — canlı tikte CH_13 (ve `rulesVersion`suz eski) satır Server worker'ının
     gösterdiği sayıyı yazar: `calculatePnL` brütü − `settledP1x`, 2 hane.
     Vektör swiftc'de GERÇEKTEN koşar (`klasik_pnl_455_vektor.json`).
  K4 KAPI (DERSLER KARAR 156 a · X185, ürün kuralı — geçici değil) — WS `pnlUpdate` karesi
     `rulesVersion`suz / `CH_13` ise Classic satırını YAZMAZ (satırın tek yazarı K3 kural yolu);
     `SK_1` karesi yazar. `RealTimeService`in GERÇEK zarf/yük yapıları ve `case "pnlUpdate"`
     koşulu kaynaktan alınıp swiftc'de derlenir, Server biçimli kareler koşar; yazma yolu
     (`pnlUpdates.send(upd)`) kapının İÇİNDE ve dosyada tek.
  R1 TEK YAZAR — `PositionsViewModel.recalculatePnL` `pnlUsd`'yi yalnız
     `KlasikPnlKurali.canliPnl(` sonucuyla yazar; gövdede `* margin * leverage` 0.
  R2 ROL TARAMASI — uygulamada `pnlUsd =` ataması yalnız adlı yerlerde: kural
     yolu (`recalculatePnL`) + Server WS yayını (`applyPnL`, iki VM) + X159 seçimi (`setPositions`,
     yanıt ↔ taze canlı). Yeni bir istemci ezmesi 🔴.
  S1 SERVER ÇAPASI — Server kökünde: worker SK_1 satırını atlar (`rulesVersion:
     'CH_13'`), liste SK_1'i `sk1NetP1x` ile yazar, `payablePnl` = brüt −
     `settledP1x`, `calculatePnL` boyut = `baseEnergy·powerMultiplier/deploymentIndex`,
     `sanitizeMission` `settledP1x`/`rulesVersion`'ı silmez. Biri değişirse kural
     bayattır → 🔴.
  V1 VAKUM — dosyalar okunur, vektör ≥ 6 durum (≥ 2 SK_1, ≥ 3 CH_13).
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
POZISYON = UYG / "Model" / "Position.swift"
YON = UYG / "Components" / "Common" / "SideFormatter.swift"
HARF = UYG / "Utils" / "BuyukHarf.swift"
KURAL = UYG / "ViewModel" / "KlasikPnlKurali.swift"
VM = UYG / "ViewModel" / "PositionsViewModel.swift"
PROBE = Path(__file__).resolve().parent / "klasik_pnl_455_probe.swift"
RTS = UYG / "Service" / "RealTime" / "RealTimeService.swift"
VEKTOR = Path(__file__).resolve().parent / "klasik_pnl_455_vektor.json"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"

SRV_SERVIS = "src/features/leverage/activeMission/activeMission.service.ts"
SRV_KONTROL = "src/features/leverage/activeMission/activeMission.controller.ts"
SRV_WORKER = "src/workers/activeMission.worker.ts"
SRV_SKOR = "src/utils/p1xelScore.ts"

# R2: `pnlUsd =` atamasının adlı evleri (dosya → izinli fonksiyon imzası).
ATAMA_EVLERI = {
    # X159: `setPositions` yanıtla canlı arasında SEÇER (`CanliOncelik.secim`) — yeni sayı üretmez, Server'ın yanıtı ya da
    # yukarıdaki iki evin taze değeri; `x159_pozisyon_pnl_guard` seçimin kendisini çiviler.
    "CryptoHighway/ViewModel/PositionsViewModel.swift": ("private func recalculatePnL(", "func applyPnL(update: PnlUpdate)",
                                                        "private func setPositions("),
    "CryptoHighway/ViewModel/SignalViewModel.swift": ("func applyPnL(update: PnlUpdate)",),
    # Kutlama kartının kendi alanı (kapanmış işlemin Server sayısı) — Position ezmesi değil.
    "CryptoHighway/Components/Animations/PnLCelebrationOverlay.swift": ("    init(\n        pnlUsd: Double,",),
}
YASALAR = ("K1", "K2", "K3", "K4", "R1", "R2", "S1", "V1")


def blok(kaynak: str, imza: str) -> str:
    i = kaynak.find(imza)
    if i < 0:
        return ""
    derinlik = 0
    for k in range(kaynak.find("{", i), len(kaynak)):
        if kaynak[k] == "{":
            derinlik += 1
        elif kaynak[k] == "}":
            derinlik -= 1
            if derinlik == 0:
                return kaynak[i:k + 1]
    return kaynak[i:]


# K4: Server biçimli `pnlUpdate` kareleri (worker CH_13 `{positionId,userId,pcs}` · gözcü SK_1 `+asOf,rulesVersion`).
KAPI_KARELERI = [
    ("CH_13 worker karesi (rulesVersion yok)", {"positionId": "p1", "userId": "u1", "pcs": "60.00"}, False),
    ("açık CH_13 etiketi", {"positionId": "p1", "userId": "u1", "pcs": "60.00", "rulesVersion": "CH_13"}, False),
    ("boş etiket", {"positionId": "p1", "userId": "u1", "pcs": "60.00", "rulesVersion": ""}, False),
    ("küçük harf sk_1", {"positionId": "p1", "userId": "u1", "pcs": "60.00", "asOf": "2026-11-13T12:00:00.000Z",
                         "rulesVersion": "sk_1"}, False),
    ("SK_1 gözcü karesi", {"positionId": "p2", "userId": "u1", "pcs": "-1.46", "asOf": "2026-11-13T12:00:00.000Z",
                           "rulesVersion": "SK_1"}, True),
    ("SK_1 asOf'suz", {"positionId": "p2", "userId": "u1", "pcs": "-1.46", "rulesVersion": "SK_1"}, True),
]


def kapi_probu(yasa: dict[str, list[str]]) -> None:
    try:
        rts = RTS.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"`RealTimeService.swift` okunamadı: {e}")
        return
    yapilar = [blok(rts, i) for i in ("public struct PnlUpdate: Equatable", "private struct PnlUpdateEnvelope: Decodable",
                                      "private struct PnlUpdatePayload: Decodable")]
    if not all(yapilar):
        yasa["V1"].append("`PnlUpdate` / zarf / yük yapısı bulunamadı")
        return
    dal = blok(rts, 'case "pnlUpdate":')
    m = re.search(r"if let env = try\? JSONDecoder\(\)\.decode\(\s*PnlUpdateEnvelope\.self,\s*from: data\s*\)(.*?)\{", dal, re.S)
    if not m:
        yasa["K4"].append("`case \"pnlUpdate\"` kare çözümü bulunamadı (kapı okunamaz)")
        return
    if "pnlUpdates.send(upd)" not in dal or len(re.findall(r"pnlUpdates\.send\(", rts)) != 1:
        yasa["K4"].append("SK_1 karesinin yazma yolu (`pnlUpdates.send(upd)`) kapının içinde ve dosyada tek değil")
    kosul = m.group(1).strip()
    kaynak = "import Foundation\n\n" + "\n".join(yapilar) + f"""

func yazar(_ data: Data) -> Bool {{
    if let env = try? JSONDecoder().decode(PnlUpdateEnvelope.self, from: data) {kosul} {{
        _ = env
        return true
    }}
    return false
}}

@main
struct KapiProbu {{
    static func main() throws {{
        let kareler = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [[String: Any]]
        let sonuc = try kareler.map {{ yazar(try JSONSerialization.data(withJSONObject: ["type": "pnlUpdate", "payload": $0])) }}
        FileHandle.standardOutput.write(try JSONSerialization.data(withJSONObject: sonuc))
    }}
}}
"""
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-pnl-455-kapi-") as d:
        (Path(d) / "kapi.swift").write_text(kaynak, encoding="utf-8")
        (Path(d) / "kareler.json").write_text(json.dumps([k for _, k, _ in KAPI_KARELERI]), encoding="utf-8")
        try:
            derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(Path(d) / "kapi.swift"), "-o", str(Path(d) / "kapi")],
                                   capture_output=True, text=True, env=env, timeout=300)
        except (OSError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"kapı probe'u swiftc koşmadı: {e}")
            return
        if derle.returncode != 0:
            hata = [l for l in derle.stderr.splitlines() if "error:" in l] or ["?"]
            yasa["K4"].append(f"kapı probe'u derlenmedi: {hata[0][-220:]}")
            return
        kos = subprocess.run([str(Path(d) / "kapi"), str(Path(d) / "kareler.json")], capture_output=True, text=True, timeout=60)
    try:
        cikan = json.loads(kos.stdout)
    except ValueError:
        yasa["K4"].append(f"kapı probe'u çıktı vermedi (çıkış {kos.returncode}): {kos.stderr.strip()[-200:]}")
        return
    for (ad, _, bek), got in zip(KAPI_KARELERI, cikan):
        if got != bek:
            yasa["K4"].append(f"{ad}: satıra {'yazdı' if got else 'yazmadı'} — beklenen {'yazar' if bek else 'YAZMAZ'}")


def kos_probe(yasa: dict[str, list[str]]) -> None:
    if not KURAL.is_file():
        yasa["K2"].append("`ViewModel/KlasikPnlKurali.swift` yok")
        yasa["K3"].append("`ViewModel/KlasikPnlKurali.swift` yok")
        return
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-pnl-455-") as d:
        cikti = Path(d) / "probe"
        try:
            derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(POZISYON), str(YON), str(HARF),
                                    str(KURAL), str(PROBE), "-o", str(cikti)],
                                   capture_output=True, text=True, env=env, timeout=300)
        except (OSError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc koşmadı: {e}")
            return
        if derle.returncode != 0:
            hata = [l for l in derle.stderr.splitlines() if "error:" in l] or ["?"]
            yasa["K1"].append(f"probe derlenmedi: {hata[0][-220:]}")
            return
        kos = subprocess.run([str(cikti), str(VEKTOR)], capture_output=True, text=True, timeout=60)
    for l in kos.stdout.splitlines():
        mm = re.match(r"(K\d) (.*)", l)
        if mm and mm.group(1) in yasa:
            yasa[mm.group(1)].append(mm.group(2))
    if kos.returncode != 0 and not any(yasa[y] for y in ("K1", "K2", "K3")):
        yasa["K1"].append(f"probe çöktü (çıkış {kos.returncode}): {kos.stderr.strip()[-200:]}")
    elif kos.returncode == 0 and "PROBE ✅" not in kos.stdout:
        yasa["V1"].append("probe hüküm satırı yok")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    sunucu = ortak_kok("ev")
    try:
        servis = (sunucu / SRV_SERVIS).read_text(encoding="utf-8")
        kontrol = (sunucu / SRV_KONTROL).read_text(encoding="utf-8")
        worker = (sunucu / SRV_WORKER).read_text(encoding="utf-8")
        skor = (sunucu / SRV_SKOR).read_text(encoding="utf-8")
    except OSError as e:
        print(f"🔴 ÖLÇÜLEMEDİ: Server dosyası okunamadı ({sunucu.name}): {e}")
        return 2

    # S1 Server çapası
    if "where: { status: 'OPEN', rulesVersion: 'CH_13' }" not in worker:
        yasa["S1"].append("worker SK_1 satırını artık atlamıyor (`rulesVersion: 'CH_13'` yükleme) — WS pnlUpdate SK_1'e de gelir")
    if "pcs: displayPnl.toFixed(2)" not in worker or "this.payable(pos, pnl)" not in worker:
        yasa["S1"].append("worker gösterim PnL'i `payable(brüt).toFixed(2)` değil")
    if "sk1NetP1x(p, f.price, now)" not in servis:
        yasa["S1"].append("liste SK_1 satırını `sk1NetP1x` ile yazmıyor")
    if not re.search(r"const payablePnl = \(\s*pos: \{ settledP1x\?: Decimal \| null \},\s*grossPnl: Decimal,\s*\): Decimal => "
                     r"grossPnl\.minus\(pos\.settledP1x \?\? new Decimal\(0\)\);", servis):
        yasa["S1"].append("`payablePnl` = brüt − settledP1x değil")
    if "pos.baseEnergy.times(pos.powerMultiplier).div(pos.deploymentIndex)" not in skor:
        yasa["S1"].append("`calculatePnL` boyutu değişti")
    ic = re.search(r"const INTERNAL_FIELDS = \[(.*?)\] as const", kontrol, re.S)
    if not ic:
        yasa["V1"].append("`INTERNAL_FIELDS` bulunamadı")
    elif "'settledP1x'" in ic.group(1) or "'rulesVersion'" in ic.group(1):
        yasa["S1"].append("`sanitizeMission` settledP1x/rulesVersion'ı siliyor — istemci kuralı ayırt edemez")
    if "result.pnlUsd = String(result.craftedP1x ?? '0');" not in kontrol:
        yasa["S1"].append("`pnlUsd` artık `craftedP1x`ten değil")

    # K1 alanlar
    poz = POZISYON.read_text(encoding="utf-8")
    for alan in ("rulesVersion", "settledP1x"):
        if not re.search(r"^\s*var " + alan + r": String\? = nil", poz, re.M):
            yasa["K1"].append(f"`Position.{alan}: String? = nil` yok (add-only, opsiyonel)")

    # R1
    vm = VM.read_text(encoding="utf-8")
    rec = blok(vm, "private func recalculatePnL(")
    if not rec:
        yasa["V1"].append("`recalculatePnL` bulunamadı")
    else:
        if "KlasikPnlKurali.canliPnl(" not in rec:
            yasa["R1"].append("`recalculatePnL` `KlasikPnlKurali.canliPnl(` sormuyor")
        if re.search(r"\*\s*margin\s*\*\s*leverage", rec):
            yasa["R1"].append("`recalculatePnL` gövdesinde brüt `* margin * leverage` hâlâ var")

    # R2 rol taraması
    for p in sorted(UYG.rglob("*.swift")):
        metin = p.read_text(encoding="utf-8", errors="replace")
        if not re.search(r"\.pnlUsd\s*=[^=]", metin):
            continue
        rel = str(p.relative_to(KOK))
        evler = ATAMA_EVLERI.get(rel, ())
        izinli = "".join(blok(metin, e) for e in evler)
        n_tum = len(re.findall(r"\.pnlUsd\s*=[^=]", metin))
        n_izin = len(re.findall(r"\.pnlUsd\s*=[^=]", izinli))
        if n_tum != n_izin:
            yasa["R2"].append(f"{rel}: {n_tum - n_izin} `pnlUsd =` ataması adlı evlerin dışında")

    # V1 vektör
    try:
        durumlar = json.loads(VEKTOR.read_text(encoding="utf-8"))["durumlar"]
    except (OSError, ValueError, KeyError) as e:
        yasa["V1"].append(f"vektör okunamadı: {e}")
        durumlar = []
    sk1 = sum(1 for d in durumlar if d["pozisyon"].get("rulesVersion") == "SK_1")
    ch = sum(1 for d in durumlar if d["pozisyon"].get("rulesVersion") != "SK_1")
    if len(durumlar) < 6 or sk1 < 2 or ch < 3:
        yasa["V1"].append(f"vektör {len(durumlar)} durum (SK_1 {sk1}, CH_13/eski {ch}) — en az 6 · 2 · 3")

    kos_probe(yasa)
    kapi_probu(yasa)

    kirmizi = sum(len(v) for v in yasa.values())
    if kirmizi:
        print(f"🔴 klasik_pnl_455: {kirmizi} bulgu")
        for y in YASALAR:
            for b in yasa[y]:
                print(f"  {y} {b}")
        return 1
    print(f"✅ klasik_pnl_455: {len(YASALAR)} yasa yeşil (Server {sunucu.name} · vektör {len(durumlar)} · kapı {len(KAPI_KARELERI)} kare)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

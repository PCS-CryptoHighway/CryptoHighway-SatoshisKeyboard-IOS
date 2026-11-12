#!/usr/bin/env python3
"""SON SEFER NÖBETİ — Brif 537 (orkestra 938ef051, 2026-10-30)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 TF 2013 öncesi ölçüm: biten seferin karnesi oynatıcı yeniden açılınca görünmüyordu (P01 TR · P03 EN kare).
 `SKDersOynatici.yukle()` seferi yalnız kart `devam` iken getiriyordu; kart `bitti` iken yalnız START çizildi.
 Düzeltme: açılış kararı + son biten sefer seçimi saf katmanda (`SKSonSefer.swift`); oynatıcı `bitti` kartta
 `GET /ilerleme` → kimlik → `GET /sefer/:id` ile karne + defter + YENİ SEFER çizer. Bu nöbet DAVRANIŞLA kanıtlar
 (alt dize değil): saf katman swiftc'de derlenir, gerçek `/ilerleme` biçimli fikstür çözülür, çıktı elle yazılmış
 beklenenle birebir.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D1 ÇÖZME — probe derlenir; fikstürün her `ilerleme` gövdesi uygulamanın `SKTrainIlerlemeDTO`suyla çözülür.
  D2 ÇIKTI — her örnekte `SKSonSefer.acilis` + `SKSonSefer.kimlik` beklenenle birebir (ISO çözücü uygulamanınki).
  F1 FİKSTÜR — Server'a çivili: sefer satırı anahtarları = Server `IlerlemeDtoSemasi.seferler` anahtarları;
     `durum` ⊂ Server enum'u; Server son-sefer kuralı (`seferAc`: ACIK değil · `bitti` azalan · `nulls: 'last'`)
     ve `/ilerleme` sırası (`acildi` azalan) yerinde. Kapsam: P01 · P02 · P03 · P05 her biri en az bir
     `sonBitenSefer` örneği; dört kart durumu + `seferVar` her iki değer.
  K  KAPI — `SKSonSefer.swift` yalnız `import Foundation`; uygulamada `SKSonSefer.` yalnız `SKDersOynatici.swift`te,
     `acilis(` ve `kimlik(` birer kez; `yukle()` açılış kararını `SKSonSefer.acilis` ile verir (gövdede `oyuncuDurumu ==` ·
     `.devam` · `.bitti` 0); `sonBitenSeferiGetir` tam satır çapalı (ilerleme → kimlik → sefer → yalnız boşsa yaz).
  V1 VAKUM — kaynaklar okunur, kesimler bulunur, Server kökü çözülür, fikstür ≥ 15 örnek; yoksa ÖLÇÜLEMEDİ (2).
Koşum: python3 tools/numbers/sk_son_sefer_537_guard.py · Mutasyon: `sk_son_sefer_537_mutasyon.py` (nöbet değildir).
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

BURASI = Path(__file__).resolve().parent
sys.path.insert(0, str(BURASI.parent / "ortak"))
sys.path.insert(0, str(BURASI))
from sunucu_kok import ortak_kok  # noqa: E402
from sk_defter_sunum_534_guard import blok, bulunus, maske  # noqa: E402  (dize/yorum duyarlı Swift kesici)

KOK = Path(os.environ.get("SK_TRAIN_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
TRAIN = UYG / "SK" / "Train"
SAF = TRAIN / "SKSonSefer.swift"
OYNATICI = TRAIN / "SKDersOynatici.swift"
MODEL = TRAIN / "SKTrainModelleri.swift"
ISTEMCI = UYG / "SK/Servis/SKM3Istemci.swift"
PROBE = BURASI / "sk_son_sefer_537_probe.swift"
FIKSTUR = next(p for p in (KOK / "tools/numbers/sk_son_sefer_537_fikstur.json", BURASI / "sk_son_sefer_537_fikstur.json") if p.is_file())
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
KESIM = [(UYG / "SK/Ekranlar/SKM3KokYoklamasi.swift", "enum SKHamJSON: Decodable"),
         (MODEL, "extension SKHamJSON: Encodable, Equatable"),
         # I-P09c: ağ sayımları `SKHosgoruluSayim`ı benimser — protokol ve çözücüsü kesimle gelir.
         (MODEL, "protocol SKHosgoruluSayim"), (MODEL, "extension SKHosgoruluSayim"), (MODEL, "enum SKTrainOyuncuDurumu"),
         (MODEL, "enum SKTrainSeferDurumu"),
         (MODEL, "struct SKTrainIlerlemeDTO"),
         (MODEL, "struct SKTrainKisiselSureDTO"),
         # I-P12a-1: `/ilerleme` üst düzey `kayipAynasi` (S-P12-1) — tip kesimle gelir.
         (MODEL, "struct SKTrainKayipAynasiDTO")]
SRV_SEMA = "src/features/sk-train/train.schema.ts"
SRV_TUR = "src/features/sk-train/tur.service.ts"
SRV_ILERLEME = "src/features/sk-train/ilerleme.service.ts"
YASALAR = ("D1", "D2", "F1", "K", "V1")

# K: `yukle()` açılış dalı ve `sonBitenSeferiGetir` gövdesi — tam satır (strip) çapaları, sırayla.
YUKLE_SATIRLARI = [
    "switch SKSonSefer.acilis(d.kart.oyuncuDurumu, seferVar: sefer != nil) {",
    "case .acikSefer: await seferiGetir()",
    "case .sonBitenSefer: await sonBitenSeferiGetir()",
    "case .baslat: break",
    "case nil: if let s = sefer { await tazele(s.id) }",
]
GETIR_SATIRLARI = [
    "let i = try await SKTrainServisi.ortak.ilerleme()",
    "guard let id = SKSonSefer.kimlik(i.seferler, dersId: dersId, an: SKM3Istemci.an) else { return }",
    "let s = try await SKTrainServisi.ortak.sefer(id)",
    "guard sefer == nil else { return }",
    "RDLMotion.akici(RDLMotion.reveal) { sefer = s }",
    "let h = SKTrainHatasi.sinifla(error)",
    "if h == .istemde { return }",  # X133: iptal edilen okuma düşüş değil — şerit satırı açılmaz (566 `tazele` emsali)
    "hataYaz(h, .okuma)",  # Blok 535-a: şerit satırı rol tablosundan (okuma düşüşü)
]


def oku(p: Path) -> str:
    return p.read_text(encoding="utf-8") if p.is_file() else ""


def sirali_satirlar(govde: str, beklenen: list[str]) -> str | None:
    """Beklenen satırlar gövdede (yorum/dize maskeli kodda) bu sırayla, birebir (strip) var mı; yoksa ilk eksik."""
    kod = [s.strip() for s in govde.splitlines()]
    mk = [s.strip() for s in maske(govde).splitlines()]
    i = 0
    for b in beklenen:
        while i < len(kod) and not (kod[i] == b and mk[i]):
            i += 1
        if i == len(kod):
            return b
        i += 1
    return None


def kesim_dosyasi(yasa: dict[str, list[str]]) -> str | None:
    parcalar = ["import Foundation\n"]
    for yol, imza in KESIM:
        b = blok(oku(yol), imza)
        if not b:
            yasa["V1"].append(f"kesim yok: `{imza}` ({yol.name})")
            return None
        parcalar.append(b)
    ist = oku(ISTEMCI)
    bas = ist.find("    private static let isoKesirli")
    an = blok(ist, "    static func an(")
    son = ist.find(an) + len(an) if an else -1
    if bas < 0 or not an or son < bas:
        yasa["V1"].append("kesim yok: `SKM3Istemci.an` + ISO biçimleyicileri")
        return None
    parcalar.append("enum SKM3Istemci {\n" + ist[bas:son] + "\n}")
    return "\n\n".join(parcalar) + "\n"


def probe(yasa: dict[str, list[str]]) -> None:
    kesim = kesim_dosyasi(yasa)
    if kesim is None:
        return
    for k in (SAF, PROBE):
        if not k.is_file():
            yasa["V1"].append(f"kaynak yok: {k}")
            return
    ozet = hashlib.sha256(kesim.encode())
    for k in (SAF, PROBE):
        ozet.update(k.read_bytes())
    onbellek = Path(tempfile.gettempdir()) / f"sk-son-sefer-537-{ozet.hexdigest()[:16]}"
    if not onbellek.is_file():
        with tempfile.TemporaryDirectory(prefix="sk-son-sefer-537-") as d:
            kes = Path(d) / "kesim.swift"
            kes.write_text(kesim, encoding="utf-8")
            cikti = Path(d) / "probe"
            try:
                derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(kes), str(SAF), str(PROBE), "-o", str(cikti)],
                                       capture_output=True, text=True, env=dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR), timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşmadı: {e}")
                return
            if derle.returncode != 0:
                hata = [l for l in derle.stderr.splitlines() if "error:" in l] or derle.stderr.strip().splitlines() or ["?"]
                yasa["D1"].append(f"probe derlenmedi: {hata[0][-220:]}")
                return
            cikti.replace(onbellek)
    kos = subprocess.run([str(onbellek), str(FIKSTUR)], capture_output=True, text=True, timeout=120)
    for l in kos.stdout.splitlines():
        mm = re.match(r"\s*(D\d) (.*)", l)
        if mm and mm.group(1) in yasa:
            yasa[mm.group(1)].append(mm.group(2))
    if kos.returncode != 0 and not (yasa["D1"] or yasa["D2"]):
        yasa["D1"].append(f"probe çöktü (çıkış {kos.returncode}): {kos.stderr.strip()[-200:]}")
    elif kos.returncode == 0 and "PROBE ✅" not in kos.stdout:
        yasa["V1"].append("probe hüküm satırı yok")


def fikstur(yasa: dict[str, list[str]], sunucu: Path) -> None:
    sema, tur, ilerleme = (oku(sunucu / p) for p in (SRV_SEMA, SRV_TUR, SRV_ILERLEME))
    if not (sema and tur and ilerleme):
        yasa["V1"].append(f"Server kaynağı okunamadı ({sunucu})")
        return
    m = re.search(r"export const IlerlemeDtoSemasi\b.*?seferler: z\.array\(\s*z\s*\.object\(\{(.*?)\}\)", sema, re.S)
    if not m:
        yasa["V1"].append("Server `IlerlemeDtoSemasi.seferler` bulunamadı")
        return
    anahtar = set(re.findall(r"(\w+):", m.group(1)))
    durumlar = set(re.findall(r"'(\w+)'", re.search(r"durum: z\.enum\(\[(.*?)\]\)", m.group(1)).group(1))) if "durum: z.enum" in m.group(1) else set()
    if not durumlar:
        yasa["V1"].append("Server sefer durum enum'u bulunamadı")
        return
    if "durum: { not: 'ACIK' } }, orderBy: { bitti: { sort: 'desc', nulls: 'last' } }" not in tur:
        yasa["F1"].append("Server son-sefer kuralı (`seferAc`: ACIK değil · bitti azalan · nulls last) değişti — `SKSonSefer.kimlik` yeniden eşlenmeli")
    if not re.search(r"skTrainSefer\.findMany\(\{ where: \{ userId: uid \}, orderBy: \{ acildi: 'desc' \}", ilerleme):
        yasa["F1"].append("Server `/ilerleme` sırası (`acildi` azalan) değişti — eşitlik kuralının dayanağı")
    try:
        ornekler = json.loads(FIKSTUR.read_text(encoding="utf-8"))["ornekler"]
    except (OSError, ValueError, KeyError) as e:
        yasa["V1"].append(f"fikstür okunamadı: {e}")
        return
    if len(ornekler) < 15:
        yasa["V1"].append(f"fikstür {len(ornekler)} örnek (< 15)")
    for o in ornekler:
        for s in o["ilerleme"]["seferler"]:
            if set(s) != anahtar:
                yasa["F1"].append(f"{o['ad']}: sefer anahtarları {sorted(s)} ≠ Server {sorted(anahtar)}")
            if s["durum"] not in durumlar:
                yasa["F1"].append(f"{o['ad']}: durum {s['durum']} Server enum'unda yok")
    for d in ("P01", "P02", "P03", "P05"):
        if not any(o["dersId"] == d and o["acilis"] == "sonBitenSefer" for o in ornekler):
            yasa["F1"].append(f"kapsam: {d} için `sonBitenSefer` örneği yok")
    for k in ("devam", "bitti", "acik", "kilitli"):
        if not any(o["kart"] == k for o in ornekler):
            yasa["F1"].append(f"kapsam: kart `{k}` örneği yok")
    if {o["seferVar"] for o in ornekler} != {True, False}:
        yasa["F1"].append("kapsam: `seferVar` iki değeri yok")


def kapi(yasa: dict[str, list[str]]) -> None:
    saf, oyn = oku(SAF), oku(OYNATICI)
    if not saf or not oyn:
        yasa["V1"].append("SKSonSefer.swift / SKDersOynatici.swift okunamadı")
        return
    importlar = re.findall(r"^\s*import\s+(\w+)", maske(saf), re.M)
    if importlar != ["Foundation"]:
        yasa["K"].append(f"SKSonSefer.swift importları {importlar} (yalnız Foundation)")
    disarida = []
    for p in sorted(UYG.rglob("*.swift")):
        if p in (SAF, OYNATICI):
            continue
        if "SKSonSefer." in maske(oku(p)):
            disarida.append(p.name)
    if disarida:
        yasa["K"].append(f"`SKSonSefer.` oynatıcı dışında: {disarida}")
    mk = maske(oyn)
    for c in ("SKSonSefer.acilis(", "SKSonSefer.kimlik("):
        if mk.count(c) != 1:
            yasa["K"].append(f"SKDersOynatici: `{c}` {mk.count(c)} kez (1 olmalı)")
    yukle = blok(oyn, "    func yukle() async")
    getir = blok(oyn, "    private func sonBitenSeferiGetir() async")
    if not yukle or not getir:
        yasa["K"].append("SKDersOynatici: `yukle()` / `sonBitenSeferiGetir()` bulunamadı")
        return
    if re.search(r"oyuncuDurumu\s*[!=]=|\.devam\b|\.bitti\b", maske(yukle)):
        yasa["K"].append("SKDersOynatici.yukle: ikinci açılış kararı (`oyuncuDurumu ==` · `.devam` · `.bitti`; karar yalnız `SKSonSefer.acilis`)")
    if bulunus(oyn, "    private func sonBitenSeferiGetir() async") != 1:
        yasa["K"].append("SKDersOynatici: `sonBitenSeferiGetir` tam bir kez olmalı")
    for ad, govde, satirlar in (("yukle", yukle, YUKLE_SATIRLARI), ("sonBitenSeferiGetir", getir, GETIR_SATIRLARI)):
        eksik = sirali_satirlar(govde, satirlar)
        if eksik:
            yasa["K"].append(f"`{ad}` çapası yok ya da sırası bozuk: `{eksik}`")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    try:
        sunucu = ortak_kok("ev")
    except SystemExit:
        print("⚪ ÖLÇÜLEMEDİ — Server kökü çözülemedi")
        return 2
    probe(yasa)
    fikstur(yasa, sunucu)
    kapi(yasa)
    if yasa["V1"]:
        for s in yasa["V1"]:
            print(f"⚪ V1 {s}")
        print("⚪ ÖLÇÜLEMEDİ — sk_son_sefer_537_guard")
        return 2
    kirmizi = [(y, s) for y in YASALAR for s in yasa[y]]
    if kirmizi:
        for y, s in kirmizi:
            print(f"🔴 {y} {s}")
        print(f"🔴 sk_son_sefer_537_guard — {len(kirmizi)} ihlal")
        return 1
    ornekler = json.loads(FIKSTUR.read_text(encoding="utf-8"))["ornekler"]
    ders = sorted({o["dersId"] for o in ornekler})
    sefer = sum(len(o["ilerleme"]["seferler"]) for o in ornekler)
    cap = len(YUKLE_SATIRLARI) + len(GETIR_SATIRLARI)
    print(f"✅ sk_son_sefer_537_guard — {len(ornekler)} örnek · {len(ders)} ders · {sefer} sefer satırı · {cap} çapa (D1 D2 F1 K V1)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

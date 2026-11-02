#!/usr/bin/env python3
"""SEFER YAPISI NÖBETİ — 554 K1 (orkestra 938ef051, 2026-11-02)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 P08 K1 ölçümü (sim, Time Profiler, kaydırma sürücüsü): P08 91–119 ms/s, P07 75–91; P08 sabit 63, P07 sabit 13.
 Atıf: SwiftUI ViewGraphDisplayLink P08'de 12–20 ms/s (P07 0,6). Kök `SKDersOynaticiDurumu.tazele`: her `GET /sefer`
 cevabı `RDLMotion.akici(.reveal)` ile yazılıyordu; P08'de cevap saniyede bir (`gorunurDurum`) → her saniye 0,22 sn
 animasyonlu transaction + 120 Hz pompası bütün oynatıcı ağacını güncelliyordu. Reveal «tur kapanışı → karne TEK geçiş»
 içindir. Düzeltme: yapı izi (`SKSeferYapisi`, saf) değişince reveal, yalnız sayılar değişince animasyonsuz yazım.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D  DAVRANIŞ — `SKSeferYapisi.swift` + probe swiftc'de derlenir; reveal anları (ilk okuma · tur kapanışı · yeni tur ·
     sunucu turu · kaçırma · VOID · BITTI · IFLAS · iniş d1 Z1: P09 ara karnesi · P09 okuma sayısı · P06 dolum sayısı) `true`,
     saf veri tazelemesi `false`; iz biçimi durum + araKarne + id:durum:anlar.
  K  KAPI — saf dosya yalnız `import Foundation`; oynatıcıda `tazele` izi `durum.rawValue` + `araKarne != nil` + turların
     `(id, durum.rawValue, anSayisi(gorunurDurum))` (okumalar + dolumlar dizileri)
     ile kurar; reveal dalı `if SKSeferYapisi.degisti(...)` → `RDLMotion.akici(RDLMotion.reveal) { sefer = yeni }`, else dalı
     `sefer = yeni` (animasyonsuz, pompasız); animasyonlu `sefer = yeni` tam bir yerde; ilk okuma reveal'leri
     (`sefer = s`, 2 yer) aynen; `SKSeferYapisi.` yalnız oynatıcıda.
  V1 VAKUM — kaynaklar okunur, swiftc koşar; yoksa ÖLÇÜLEMEDİ (2).
Koşum: python3 tools/numbers/sk_sefer_yapisi_554_guard.py · Mutasyon: `sk_sefer_yapisi_554_mutasyon.py` (nöbet değildir).
"""
from __future__ import annotations

import hashlib
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

BURASI = Path(__file__).resolve().parent
KOK = Path(os.environ.get("SK_TRAIN_KOK") or Path(__file__).resolve().parents[2])
TRAIN = KOK / "CryptoHighway" / "SK" / "Train"
SAF = TRAIN / "SKSeferYapisi.swift"
OYN = TRAIN / "SKDersOynatici.swift"
PROBE = next(p for p in (KOK / "tools/numbers/sk_sefer_yapisi_554_probe.swift", BURASI / "sk_sefer_yapisi_554_probe.swift") if p.is_file())
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
YASALAR = ("D", "K", "V1")

IZ = ("SKSeferYapisi.iz(durum: s.durum.rawValue, araKarne: s.araKarne != nil,\n"
      "                         turlar: s.turlar.map { ($0.id, $0.durum.rawValue, anSayisi($0.gorunurDurum)) })")
AN = ("        if case .nesne(let d)? = g[\"dolumlar\"] { dolumlar = d.values.flatMap { $0.dizi } }\n"
      "        return [g[\"okumalar\"]?.dizi ?? [], dolumlar].flatMap { $0 }.count\n")
DAL = ("            if SKSeferYapisi.degisti(eski: sefer.map(Self.yapiIzi), yeni: Self.yapiIzi(yeni)) {\n"
       "                RDLMotion.akici(RDLMotion.reveal) { sefer = yeni }\n"
       "            } else {\n"
       "                sefer = yeni\n"
       "            }\n")


def oku(p: Path) -> str:
    return p.read_text(encoding="utf-8") if p.is_file() else ""


def yorumsuz(k: str) -> str:
    return re.sub(r"//[^\n]*", "", k)


def probe(yasa: dict[str, list[str]]) -> int:
    for k in (SAF, PROBE):
        if not k.is_file():
            yasa["V1"].append(f"kaynak yok: {k}")
            return 0
    ozet = hashlib.sha256(SAF.read_bytes() + PROBE.read_bytes()).hexdigest()[:16]
    onbellek = Path(tempfile.gettempdir()) / f"sk-sefer-yapisi-554-{ozet}"
    if not onbellek.is_file():
        with tempfile.TemporaryDirectory(prefix="sk-sefer-yapisi-554-") as d:
            cikti = Path(d) / "probe"
            try:
                derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(SAF), str(PROBE), "-o", str(cikti)],
                                       capture_output=True, text=True, env=dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR), timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşmadı: {e}")
                return 0
            if derle.returncode != 0:
                h = [l for l in derle.stderr.splitlines() if "error:" in l] or ["?"]
                yasa["D"].append(f"probe derlenmedi: {h[0][-200:]}")
                return 0
            kos = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=120)
            onbellek.write_text(f"{kos.returncode}\n{kos.stdout}", encoding="utf-8")
    satirlar = onbellek.read_text(encoding="utf-8").splitlines()
    kod = int(satirlar[0]) if satirlar and satirlar[0].strip().lstrip("-").isdigit() else 1
    if kod != 0:
        for s in satirlar[1:]:
            if s.startswith("🔴"):
                yasa["D"].append(s[2:].strip())
        if not yasa["D"]:
            yasa["D"].append("probe kırmızı, satır yok")
    return sum(1 for s in satirlar[1:] if s.startswith("✅"))


def kapi(yasa: dict[str, list[str]]) -> None:
    saf, oyn = oku(SAF), oku(OYN)
    if not saf or not oyn:
        yasa["V1"].append("kaynak okunamadı")
        return
    if re.search(r"^\s*import\s+(?!Foundation\b)", saf, re.M):
        yasa["K"].append("saf dosya Foundation dışında bir şey içe aktarıyor")
    if re.search(r"\b(SwiftUI|View|Animation|Color)\b", yorumsuz(saf)):
        yasa["K"].append("saf dosyada SwiftUI/görünüm izi")
    kod = yorumsuz(oyn)
    if IZ not in kod:
        yasa["K"].append("`yapiIzi` seferin durumu + ara karne + turların (id, durum, an sayısı) ile kurulmuyor")
    if AN not in kod:
        yasa["K"].append("`anSayisi` P09 `okumalar` + P06 `dolumlar` dizilerini saymıyor (iniş d1 Z1)")
    if DAL not in oyn:
        yasa["K"].append("`tazele` reveal dalı çapaya uymuyor (yalnız yapı değişince reveal, else animasyonsuz)")
    if kod.count("RDLMotion.akici(RDLMotion.reveal) { sefer = yeni }") != 1:
        yasa["K"].append("animasyonlu `sefer = yeni` tam bir yerde olmalı")
    if kod.count("sefer = yeni") != 2:
        yasa["K"].append(f"`sefer = yeni` {kod.count('sefer = yeni')} yerde (2: reveal dalı + animasyonsuz dal)")
    if kod.count("RDLMotion.akici(RDLMotion.reveal) { sefer = s }") != 2:
        yasa["K"].append("ilk okuma reveal'leri (`sefer = s`, seferiGetir + sonBitenSeferiGetir) 2 yerde olmalı")
    if re.search(r"\bwithAnimation\b", kod):
        yasa["K"].append("oynatıcıda çıplak `withAnimation` (RDLMotion kapısı dışında)")
    baska = [p for p in TRAIN.rglob("*.swift") if p not in (SAF, OYN) and "SKSeferYapisi." in yorumsuz(oku(p))]
    if baska:
        yasa["K"].append("`SKSeferYapisi.` oynatıcı dışında: " + ", ".join(p.name for p in baska))


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    vaka = probe(yasa)
    kapi(yasa)
    if yasa["V1"]:
        for s in yasa["V1"]:
            print(f"⚪ V1 {s}")
        print("⚪ ÖLÇÜLEMEDİ — sk_sefer_yapisi_554_guard")
        return 2
    kirmizi = [(y, s) for y in YASALAR for s in yasa[y]]
    if kirmizi:
        for y, s in kirmizi:
            print(f"🔴 {y} {s}")
        print(f"🔴 sk_sefer_yapisi_554_guard — {len(kirmizi)} ihlal")
        return 1
    print(f"✅ sk_sefer_yapisi_554_guard — {vaka} vaka (reveal yalnız yapı değişince) · tazele dalı + iz çapalı (D K V1)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

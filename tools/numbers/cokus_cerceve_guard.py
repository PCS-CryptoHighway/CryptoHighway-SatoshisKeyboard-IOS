#!/usr/bin/env python3
"""ÇÖKÜŞ ÇERÇEVESİ NÖBETİ — CrashFrames sözleşmesi (2026-09-05, F20 · 20.17)

Ne korur: MetricKit çağrı ağacından YALNIZ kendi binary'mizin ofsetleri (sayılar,
≤5) + UUID gider; sistem kütüphanesi adı/ofseti, sembol, dosya adı GİTMEZ;
`CrashDiagnostics.emit` bu ayrıştırıcıyı GERÇEKTEN çağırır (yazılıp bağlanmamış
kod = yok hükmünde).

Üç katman:
  1. FİKSTÜR SINAVI: `tools/numbers/cokus_cerceve_probe.swift` swiftc ile derlenip
     koşturulur (6 iddia). Derlenmiyorsa ya da bir iddia düşerse 🔴.
  2. YAPISAL: CrashDiagnostics.swift `CrashFrames.ozetle(` + `CrashFrames.props(`
     çağırır; CrashFrames.swift `appBinary = "CryptoHighway"`, `maxFrames = 5`,
     `binaryName` süzgeci `== appBinary`, props anahtarları yalnız f0..f4/fuuid/ftop/fn.
  3. SIZINTI: CrashFrames.swift'te sistem binary adı geçen bir değer üretimi YOK
     (yorum ayıklanmış kaynakta `binaryName` yalnız karşılaştırmada).

Mutasyon reçetesi: `for f in tepedenAsagi where (f["binaryName"] as? String) == appBinary`
süzgeci kaldırılır → fikstür ✕ (sistem adı props'a sızar) · `maxFrames = 5` → 50 → fikstür ✕ ·
`CrashDiagnostics`teki `CrashFrames.ozetle(` çağrısı silinir → yapısal ✕.
"""
import os, re, subprocess, sys, tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
FRAMES = KOK / "CryptoHighway/Service/CrashFrames.swift"
DIAG = KOK / "CryptoHighway/Service/CrashDiagnostics.swift"
PROBE = KOK / "tools/numbers/cokus_cerceve_probe.swift"


def yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^\s*//.*$", "", s, flags=re.M)


def main() -> int:
    hata = []
    for p in (FRAMES, DIAG, PROBE):
        if not p.exists():
            print(f"🔴 dosya yok: {p.relative_to(KOK)}")
            return 1
    frames = yorumsuz(FRAMES.read_text(encoding="utf-8"))
    diag = yorumsuz(DIAG.read_text(encoding="utf-8"))

    # 2) yapısal
    if "CrashFrames.ozetle(" not in diag or "crash.callStackTree.jsonRepresentation()" not in diag:
        hata.append("CrashDiagnostics `CrashFrames.ozetle(json: crash.callStackTree.jsonRepresentation())` ÇAĞIRMIYOR — yer hiç gitmiyor")
    if "CrashFrames.props(" not in diag:
        hata.append("CrashDiagnostics `CrashFrames.props(` ile props'a yazmıyor")
    if 'static let appBinary = "CryptoHighway"' not in frames:
        hata.append('CrashFrames `appBinary = "CryptoHighway"` değil — kapalı küme bozuldu')
    if "static let maxFrames = 5" not in frames:
        hata.append("CrashFrames `maxFrames = 5` değil")
    if '(f["binaryName"] as? String) == appBinary' not in frames:
        hata.append("CrashFrames uygulama-binary süzgeci (`binaryName == appBinary`) YOK — sistem çerçeveleri sızar")
    anahtarlar = set(re.findall(r'p\["(f\\\(i\\\)|f[a-z]*)"\]', frames))
    izinli = {"ftop", "fn", "fuuid", "f\\(i)"}
    yabanci = anahtarlar - izinli
    if yabanci:
        hata.append(f"CrashFrames.props kapalı küme dışı anahtar: {sorted(yabanci)}")

    # 3) sızıntı: binaryName yalnız karşılaştırmada (== appBinary), değer olarak props'a girmez
    for m in re.finditer(r'f\["binaryName"\][^\n]*', frames):
        satir = m.group(0)
        if "== appBinary" not in satir:
            hata.append(f"`binaryName` karşılaştırma dışında kullanılıyor (sızıntı riski): {satir.strip()[:80]}")

    # 1) fikstür sınavı (swiftc)
    dev = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
    with tempfile.TemporaryDirectory(prefix="chw-cokus-") as d:
        cikti = Path(d) / "probe"
        derle = subprocess.run(
            ["xcrun", "swiftc", "-O", "-parse-as-library", str(FRAMES), str(PROBE), "-o", str(cikti)],
            capture_output=True, text=True, env={**os.environ, "DEVELOPER_DIR": dev}, timeout=300,
        )
        if derle.returncode != 0:
            hata.append("fikstür sınavı DERLENMEDİ (derlenmeyen kanıt kanıt değildir):\n" + (derle.stderr or derle.stdout)[-600:])
        else:
            kos = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=60)
            if kos.returncode != 0:
                hata.append("fikstür sınavı KIRMIZI:\n" + (kos.stdout + kos.stderr)[-800:])

    if hata:
        print(f"🔴 ÇÖKÜŞ ÇERÇEVESİ NÖBETİ: {len(hata)} ihlal")
        for h in hata:
            print("   ✕ " + h)
        return 1
    print("✅ ÇÖKÜŞ ÇERÇEVESİ NÖBETİ TEMİZ — yalnız kendi binary ofsetleri (≤5) + UUID; fikstür 6/6; emit bağlı")
    return 0


if __name__ == "__main__":
    sys.exit(main())

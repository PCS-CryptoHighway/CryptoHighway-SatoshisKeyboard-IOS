#!/usr/bin/env python3
"""
DİNAMİK TİP MANDALI — mutasyon koşusu (anayasa 'Dynamic Type' kuralı, 2026-09-10) · tools/numbers/dinamik_tip_guard.py

  MD1 · bir View'a YENİ sabit punto (`.font(.system(size: 12))`) eklenir    → Y1 kırmızı (taban aşıldı)
  MD2 · taban dosyası bozulur (sayı satırı silinir)                         → VAKUM (exit 2)
  KONTROL · YORUM içine `.font(.system(size: 99))` yazılır                   → yeşil (yorum sökülür)
Yedek DİSKTE (`.orijinal`); SHA karşılaştırması. Kaynağı DEĞİŞTİRİR — nobetler.sh ile eşzamanlı koşulmaz.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
HEDEF_SWIFT = IOS / "CryptoHighway/View/Main/Streak/StreakHubView.swift"
TABAN = IOS / "tools/numbers/dinamik_tip_taban.txt"
NOBET = IOS / "tools/numbers/dinamik_tip_guard.py"
YEDEK = IOS / "tools/numbers/.mutasyon-dinamik-tip"
YEDEK.mkdir(parents=True, exist_ok=True)
HEDEF = {HEDEF_SWIFT: YEDEK / "StreakHubView.swift.orijinal", TABAN: YEDEK / "dinamik_tip_taban.txt.orijinal"}


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def geri():
    for c, y in HEDEF.items():
        shutil.copyfile(y, c)


def nobet():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def degis(p, eski, yeni):
    s = p.read_text(encoding="utf-8")
    assert s.count(eski) >= 1, "çıpa %s: %r" % (p.name, eski[:60])
    p.write_text(s.replace(eski, yeni, 1), encoding="utf-8")


def main():
    for c, y in HEDEF.items():
        shutil.copyfile(c, y)
    ilk = {c: sha(c) for c in HEDEF}
    kod, cikti = nobet()
    print("M0 (temiz)                                         exit=%d  %s" % (kod, cikti.splitlines()[0][:100]))
    if kod != 0:
        print("🔴 M0 yeşil değil"); print(cikti); return 1
    # M0 tabanı kilitlemiş olabilir (sayı düştüyse) — yedeği TAZE al ki geri dönüş bire bir olsun.
    for c, y in HEDEF.items():
        shutil.copyfile(c, y)
    ilk = {c: sha(c) for c in HEDEF}
    sonuc = []

    def adim(ad, bekle, uygula):
        geri(); uygula()
        kod, cikti = nobet(); geri()
        ok = kod == bekle
        print("%s %-52s exit=%d (beklenen %d)" % ("✅" if ok else "🔴", ad, kod, bekle))
        for l in cikti.splitlines():
            if l.startswith("🔴"):
                print("      " + l.strip()[:150])
        sonuc.append(ok)

    adim("MD1 · yeni sabit punto eklenir", 1, lambda: degis(
        HEDEF_SWIFT, "    @State private var streakPulse: Bool = false\n",
        "    @State private var streakPulse: Bool = false\n    private var mutasyonEtiketi: some View { Text(\"x\").font(.system(size: 12)) }\n"))
    def md2():
        satirlar = TABAN.read_text(encoding="utf-8").splitlines()
        kalan = [s for s in satirlar if not (s.strip() and not s.strip().startswith("#"))]
        TABAN.write_text("\n".join(kalan) + "\n", encoding="utf-8")
    adim("MD2 · taban sayı satırı silinir (VAKUM)", 2, md2)
    adim("KONTROL · yorumda sabit punto", 0, lambda: degis(
        HEDEF_SWIFT, "    @State private var streakPulse: Bool = false\n",
        "    @State private var streakPulse: Bool = false\n    // kontrol: .font(.system(size: 99)) yorumda — sayılmaz\n"))

    geri()
    kod, _ = nobet()
    ayni = all(sha(c) == ilk[c] for c in HEDEF)
    print("\nGERİ → M0 exit=%d · iki dosya bire bir: %s" % (kod, ayni))
    return 0 if all(sonuc) and kod == 0 and ayni else 1


# ⚠ Nöbet keşif deseni (exit çağrısı doğrudan main üstünde) TEK PARÇA yazılmaz —
#   yorumda bile: nobetler.sh metne bakar (odul_seridi emsali — yorum kodu taklit eder).
# Elle koşum:  python3 tools/numbers/dinamik_tip_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)

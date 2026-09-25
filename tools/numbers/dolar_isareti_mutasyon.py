#!/usr/bin/env python3
"""
DOLAR İŞARETİ — mutasyon koşusu (2026-09-10) · tools/numbers/dolar_isareti_guard.py

  MD1 · beyaz liste dışı bir View'a `Text("$\\(x) P1X")` girer   → Y1 + Y2
  MD2 · EN'e "$12K P1X" değeri girer                             → Y1
  MD3 · beyaz liste dışı bir View'a `"$"` literali girer          → Y2
  MD4 · beyaz liste boşaltılır                                    → VAKUM (exit 2)
  MD5 · satır izinli dosyaya (SKUyanisRoot) bakiye "$" satırı girer → Y2b
  MD6 · izinli satır kopyalanır (imza 2 satırda)                  → Y2b
  KONTROL · yorumda "$ P1X" yazılır                               → YEŞİL
Yedek DİSKTE (`.orijinal`); SHA karşılaştırması. Kaynağı DEĞİŞTİRİR — nobetler.sh ile eşzamanlı koşulmaz.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
VIEW = IOS / "CryptoHighway/View/Main/Streak/StreakHubView.swift"
EN = IOS / "CryptoHighway/Localization/en.lproj/Localizable.strings"
ALLOW = IOS / "tools/numbers/dolar_isareti_allow.txt"
ROOT = IOS / "CryptoHighway/SK/Uyanis/SKUyanisRoot.swift"
NOBET = IOS / "tools/numbers/dolar_isareti_guard.py"
YEDEK = IOS / "tools/numbers/.mutasyon-dolar-isareti"
YEDEK.mkdir(parents=True, exist_ok=True)
HEDEF = {VIEW: YEDEK / "StreakHubView.swift.orijinal", EN: YEDEK / "en.strings.orijinal", ALLOW: YEDEK / "allow.txt.orijinal", ROOT: YEDEK / "SKUyanisRoot.swift.orijinal"}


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
    print("M0 (temiz)                                       exit=%d  %s" % (kod, cikti.splitlines()[0][:100]))
    if kod != 0:
        print("🔴 M0 yeşil değil"); print(cikti); return 1
    sonuc = []

    def adim(ad, bekle, imza, uygula):
        geri(); uygula()
        kod, cikti = nobet(); geri()
        ok = kod == bekle and (imza is None or imza in cikti)
        print("%s %-50s exit=%d (beklenen %d)" % ("✅" if ok else "🔴", ad, kod, bekle))
        for l in cikti.splitlines():
            if l.strip().startswith("✕") or l.startswith("🔴"):
                print("      " + l.strip()[:150])
        sonuc.append(ok)

    CAPA = "    @State private var streakPulse: Bool = false\n"
    adim("MD1 · View'a Text(\"$12 P1X\")", 1, "Y1", lambda: degis(VIEW, CAPA, CAPA + '    private var mutP1x: some View { Text("$12 P1X") }\n'))
    adim("MD2 · EN '$12K P1X'", 1, "Y1", lambda: degis(EN, '"streak.stat.longest" = "LONGEST";', '"streak.stat.longest" = "LONGEST";\n"mut.p1x" = "You hold $12K P1X";'))
    adim("MD3 · View'a \"$\" literali", 1, "Y2", lambda: degis(VIEW, CAPA, CAPA + '    private let mutDolar = "$"\n'))
    adim("MD4 · beyaz liste boşalır", 2, None, lambda: ALLOW.write_text("# boş\n", encoding="utf-8"))
    RCAPA = '        return "$" + s\n'
    adim("MD5 · Root'a bakiye \"$\" satırı", 1, "Y2b", lambda: degis(ROOT, RCAPA, RCAPA.replace('return "$" + s', 'let mutBakiye = "$\\(fiyat)"') + RCAPA))
    adim("MD6 · izinli satır iki kez", 1, "Y2b", lambda: degis(ROOT, RCAPA, '        _ = { return "$" + s }()\n' + RCAPA))
    adim("KONTROL · yorumda $ P1X", 0, None, lambda: degis(VIEW, CAPA, CAPA + "    // kontrol: $12 P1X yorumda — sayılmaz\n"))

    geri()
    kod, _ = nobet()
    ayni = all(sha(c) == ilk[c] for c in HEDEF)
    print("\nGERİ → M0 exit=%d · dört dosya bire bir: %s" % (kod, ayni))
    return 0 if all(sonuc) and kod == 0 and ayni else 1


# ⚠ Nöbet keşif deseni (exit çağrısı doğrudan main üstünde) TEK PARÇA yazılmaz —
#   yorumda bile: nobetler.sh metne bakar (odul_seridi emsali — yorum kodu taklit eder).
# Elle koşum:  python3 tools/numbers/dolar_isareti_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)

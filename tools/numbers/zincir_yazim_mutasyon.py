#!/usr/bin/env python3
"""
CHAIN ÇİFT-YAZIM — mutasyon koşusu (İÇ-B6 · indeks:2.6, 2026-09-10) · tools/numbers/zincir_yazim_guard.py

  MZ1 · TR `streak.tut.chains.1` değeri "= 1 Chain" olur (çevrilmemiş)   → Y1 + Y2
  MZ2 · TR `lfa.tut.mech.attempt.t` satırı silinir                        → Y2
  MZ3 · EN `streak.how.title` değerine "tap-chain" sızar                   → Y3
  MZ4 · EN `lfa.tut.mech.attempt.t` "Each chain = Attempt" (küçük c)        → Y2
  MZ5 · TR `sk.ajan.gercekTakasSoyle` tırnak DIŞINA "on-chain" (ajan istisnası delinmez) → Y1
  MZ6 · TR `streak.stat.longest` tırnaklı "chain" (istisna yalnız sk.ajan.*)  → Y1
  KONTROL · EN'de ilgisiz bir değer değişir                                 → YEŞİL
  (M0 temiz ağaçta tırnaklı ajan komutu "buy 10 H2O on-chain" → YEŞİL, muaf ≥ 1)
Yedek DİSKTE (`.orijinal`); SHA karşılaştırması. Kaynağı DEĞİŞTİRİR — nobetler.sh ile eşzamanlı koşulmaz.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
EN = IOS / "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR = IOS / "CryptoHighway/Localization/tr.lproj/Localizable.strings"
NOBET = IOS / "tools/numbers/zincir_yazim_guard.py"
YEDEK = IOS / "tools/numbers/.mutasyon-zincir-yazim"
YEDEK.mkdir(parents=True, exist_ok=True)
HEDEF = {EN: YEDEK / "en.strings.orijinal", TR: YEDEK / "tr.strings.orijinal"}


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
    assert s.count(eski) == 1, "çıpa %s: %r" % (p.name, eski[:60])
    p.write_text(s.replace(eski, yeni, 1), encoding="utf-8")


def main():
    for c, y in HEDEF.items():
        shutil.copyfile(c, y)
    ilk = {c: sha(c) for c in HEDEF}
    kod, cikti = nobet()
    print("M0 (temiz)                                     exit=%d  %s" % (kod, cikti.splitlines()[0][:100]))
    if kod != 0:
        print("🔴 M0 yeşil değil"); print(cikti); return 1
    if "muaf 0" in cikti:
        print("🔴 M0 ajan komut alıntısını görmüyor (muaf 0) — MZ5/MZ6 vakumda"); return 1
    sonuc = []

    def adim(ad, imza, uygula):
        geri(); uygula()
        kod, cikti = nobet(); geri()
        bekle = 0 if imza is None else 1
        ok = kod == bekle and (imza is None or imza in cikti)
        print("%s %-48s exit=%d (beklenen %d)" % ("✅" if ok else "🔴", ad, kod, bekle))
        for l in cikti.splitlines():
            if l.strip().startswith("✕") or l.startswith("🔴"):
                print("      " + l.strip()[:150])
        sonuc.append(ok)

    adim("MZ1 · TR chains.1 çevrilmemiş 'Chain'", "Y1", lambda: degis(
        TR, '"streak.tut.chains.1" = "Her Omegatsu tamamlaması = 1 zincir";', '"streak.tut.chains.1" = "Her Omegatsu tamamlaması = 1 Chain";'))
    adim("MZ2 · TR tanım satırı silinir", "Y2", lambda: degis(
        TR, '"lfa.tut.mech.attempt.t" = "Her Zincir = Deneme";\n', ""))
    adim("MZ3 · EN'e 'tap-chain' sızar", "Y3", lambda: degis(
        EN, '"streak.how.title" = "HOW STREAKS WORK";', '"streak.how.title" = "HOW TAP-CHAIN STREAKS WORK";'))
    adim("MZ4 · EN tanım küçük c", "Y2", lambda: degis(
        EN, '"lfa.tut.mech.attempt.t" = "Each Chain = Attempt";', '"lfa.tut.mech.attempt.t" = "Each chain = Attempt";'))
    adim("MZ5 · TR ajan tırnak dışı 'on-chain'", "Y1", lambda: degis(
        TR, '"sk.ajan.gercekTakasSoyle" = "Miktarı ve token adlarını söyle,',
        '"sk.ajan.gercekTakasSoyle" = "On-chain miktarı ve token adlarını söyle,'))
    adim("MZ6 · TR ajan dışı anahtarda tırnaklı 'chain'", "Y1", lambda: degis(
        TR, '"streak.stat.longest" = "EN UZUN";', '"streak.stat.longest" = "EN UZUN \\"chain\\"";'))
    adim("KONTROL · ilgisiz EN değer değişir", None, lambda: degis(
        EN, '"streak.stat.longest" = "LONGEST";', '"streak.stat.longest" = "LONGEST RUN";'))

    geri()
    kod, _ = nobet()
    ayni = all(sha(c) == ilk[c] for c in HEDEF)
    print("\nGERİ → M0 exit=%d · iki tablo bire bir: %s" % (kod, ayni))
    return 0 if all(sonuc) and kod == 0 and ayni else 1


# ⚠ Nöbet keşif deseni (exit çağrısı doğrudan main üstünde) TEK PARÇA yazılmaz —
#   yorumda bile: nobetler.sh metne bakar (odul_seridi emsali — yorum kodu taklit eder).
# Elle koşum:  python3 tools/numbers/zincir_yazim_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)

#!/usr/bin/env python3
"""
HAPTİK AYARI — mutasyon koşusu (`haptik_ayari_guard` gerçekten ısırıyor mu)

  MH1 · TerminalNumpad kapısı sökülür (`if hapticEnabled {` → `if true {`)       → Y1 (1 > 0)
  MH2 · LFAButton'da bir çağrı kapıdan çıkar                                      → Y1
  MH3 · yardımcı `HapticManager.fire` kapısını düşürür                              → Y2 (dedektör sınavı)
  KONTROL · TerminalNumpad yerel `generator` → `uretec`                            → YEŞİL
Yedek DİSKTE; her adım geri yazar; sonda SHA karşılaştırması. Kaynağı değiştirir —
keşif deseni tek parça yazılmaz (nobetler.sh `*_mutasyon.py` yasası).
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
YEDEK = IOS / 'tools' / 'numbers' / '.mutasyon-haptik-ayari'
NUMPAD = IOS / 'CryptoHighway/NewComponents/Terminal/TerminalNumpad.swift'
LFAB = IOS / 'CryptoHighway/Components/Signal/LFAButton.swift'
HM = IOS / 'CryptoHighway/Utils/HapticManager.swift'
NOBET = IOS / 'tools/numbers/haptik_ayari_guard.py'
TABAN = IOS / 'tools/numbers/haptik_ayari_taban.txt'
YEDEK.mkdir(parents=True, exist_ok=True)
HEDEF = {NUMPAD: YEDEK / 'TerminalNumpad.swift', LFAB: YEDEK / 'LFAButton.swift',
         HM: YEDEK / 'HapticManager.swift', TABAN: YEDEK / 'taban.txt'}


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def yedekle():
    for c, y in HEDEF.items():
        shutil.copyfile(c, y)


def geri_yaz():
    for c, y in HEDEF.items():
        if y.exists():
            shutil.copyfile(y, c)


def nobet():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


MUTASYONLAR = [
    ("MH1 · Numpad kapısı sökülür", NUMPAD,
     "        if SFXManager.shared.hapticEnabled {\n            let generator = UIImpactFeedbackGenerator(style: .light)",
     "        if true {\n            let generator = UIImpactFeedbackGenerator(style: .light)", "Y1"),
    ("MH2 · LFAButton'da bir çağrı kapıdan çıkar", LFAB,
     "        case .center:\n            if SFXManager.shared.hapticEnabled { haptic.impactOccurred() }\n            lfaStore.sendNormal()",
     "        case .center:\n            haptic.impactOccurred()\n            lfaStore.sendNormal()", "Y1"),
    ("MH3 · yardımcı fire kapısını düşürür", HM,
     "        guard SFXManager.shared.hapticEnabled else { return }",
     "        guard true else { return }", "Y2"),
    ("KONTROL · Numpad yerel `generator` → `uretec`", NUMPAD,
     "generator", "uretec", "YEŞİL"),
]


def main():
    yedekle()
    ilk = {c: sha(c) for c in HEDEF}
    kod, cikti = nobet()
    print(f"M0 (temiz)                                   exit={kod}  {cikti.splitlines()[-1] if cikti else ''}")
    if kod != 0:
        print("🔴 M0 yeşil değil — mutasyon koşusu anlamsız"); return 1
    sonuc = []
    for ad, dosya, eski, yeni, yasa in MUTASYONLAR:
        geri_yaz()
        s = dosya.read_text(encoding='utf-8')
        n = s.count(eski)
        if n < 1 or (yasa != "YEŞİL" and n != 1):
            print(f"🔴 {ad}: çıpa {n} isabet — mutasyon UYGULANMADI, kanıt değil"); geri_yaz(); return 1
        dosya.write_text(s.replace(eski, yeni), encoding='utf-8')
        kod, cikti = nobet()
        geri_yaz()
        bekle = 0 if yasa == "YEŞİL" else 1
        ok = kod == bekle and (yasa == "YEŞİL" or any(l.strip().startswith("✕ " + yasa) for l in cikti.splitlines()))
        print(f"{'✅' if ok else '🔴'} {ad:<45} exit={kod} (beklenen {bekle})")
        for l in cikti.splitlines():
            if l.strip().startswith("✕"):
                print(f"    {l.strip()}")
        sonuc.append(ok)
    geri_yaz()
    kod, cikti = nobet()
    ayni = all(sha(c) == ilk[c] for c in HEDEF)
    print(f"\nGERİ YAZILDI → M0 exit={kod} · dosyalar yedekle bire bir: {ayni}")
    return 0 if all(sonuc) and kod == 0 and ayni else 1


# ⚠ KEŞİF DESENİ BİLEREK TEK PARÇA YAZILMADI: bu betik KAYNAĞI DEĞİŞTİRİR (nobetler.sh yasası).
# Elle koşum:  python3 tools/numbers/haptik_ayari_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)

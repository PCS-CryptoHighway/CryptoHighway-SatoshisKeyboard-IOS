#!/usr/bin/env python3
"""
SİNYAL BORUSU — mutasyon koşusu (`sinyal_borusu_guard` gerçekten ısırıyor mu)

Emsal: `tools/numbers/odul_seridi_mutasyon.py`. Her mutasyon KENDİ yasasını kırar;
KONTROL yalnız bir yerel adı değiştirir ve nöbet YEŞİL kalmalıdır (ada değil
role çapalı). Yedek DİSKTE: `finally` öldürülen süreçte koşmaz; her adım
mutasyondan hemen sonra yedekten geri yazar, sonda SHA karşılaştırması basılır.

  MB1 · sheet `onExecute()` argümansız (dağıtım yüzeyde ölür)   → Y1
  MB2 · VM servise `allocations: nil` verir                      → Y2
  MB3 · servis gövdeyi atar (yalnız EmptyRequestBody)            → Y3
  MB4 · yüzey kapanışı dağıtımı yutar (`_ in` + allocations: nil) → Y5
  KONTROL · sheet yerel `dagitim` → `pay`                         → YEŞİL
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
YEDEK = IOS / 'tools' / 'numbers' / '.mutasyon-sinyal-borusu'
SHEET = IOS / 'CryptoHighway/NewComponents/Sheets/ApplySignalSheet.swift'
VM = IOS / 'CryptoHighway/ViewModel/SignalViewModel.swift'
SERVIS = IOS / 'CryptoHighway/Service/BackendService/SignalService.swift'
YUZEY = IOS / 'CryptoHighway/View/Main/Signal/Signal.swift'
NOBET = IOS / 'tools/numbers/sinyal_borusu_guard.py'
YEDEK.mkdir(parents=True, exist_ok=True)
HEDEF = {SHEET: YEDEK / 'ApplySignalSheet.swift', VM: YEDEK / 'SignalViewModel.swift',
         SERVIS: YEDEK / 'SignalService.swift', YUZEY: YEDEK / 'Signal.swift'}


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def yedekle():
    for canli, yedek in HEDEF.items():
        shutil.copyfile(canli, yedek)


def geri_yaz():
    for canli, yedek in HEDEF.items():
        if yedek.exists():
            shutil.copyfile(yedek, canli)


def nobet():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


MUTASYONLAR = [
    ("MB1 · sheet onExecute() ARGÜMANSIZ", SHEET,
     "                        guard isValid else { return }\n                        onExecute(dagitim)\n",
     "                        guard isValid else { return }\n                        onExecute([:])\n",
     "Y1"),
    ("MB2 · VM servise allocations: nil", VM,
     "SignalService.shared.executeSignal(bearerToken: token, allocations: allocations)",
     "SignalService.shared.executeSignal(bearerToken: token, allocations: nil)",
     "Y2"),
    ("MB3 · servis gövdeyi ATAR", SERVIS,
     "            return client.send(endpoint, body: body, additionalHeaders: headers)\n",
     "            _ = body\n            return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: headers)\n",
     "Y3"),
    ("MB4 · yüzey kapanışı dağıtımı YUTAR", YUZEY,
     "                    onExecute: { dagitim in\n                        signalVM.executeSignal(allocations: dagitim) {",
     "                    onExecute: { _ in\n                        signalVM.executeSignal(allocations: nil) {",
     "Y5"),
    ("KONTROL · sheet yerel `dagitim` → `pay`", SHEET,
     "dagitim", "pay", "YEŞİL"),
]


def main():
    yedekle()
    ilk = {c: sha(c) for c in HEDEF}
    kod, cikti = nobet()
    print(f"M0 (temiz)                                   exit={kod}  {cikti.splitlines()[0] if cikti else ''}")
    if kod != 0:
        print("🔴 M0 yeşil değil — mutasyon koşusu anlamsız")
        return 1
    sonuc = []
    for ad, dosya, eski, yeni, yasa in MUTASYONLAR:
        geri_yaz()
        s = dosya.read_text(encoding='utf-8')
        n = s.count(eski)
        if n < 1 or (yasa != "YEŞİL" and n != 1):
            print(f"🔴 {ad}: çıpa {n} isabet — mutasyon UYGULANMADI, kanıt değil")
            geri_yaz()
            return 1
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
    print(f"\nGERİ YAZILDI → M0 exit={kod} · dört dosya yedekle bire bir: {ayni}")
    return 0 if all(sonuc) and kod == 0 and ayni else 1


# ⚠ KEŞİF DESENİ BİLEREK TEK PARÇA YAZILMADI: bu betik KAYNAĞI DEĞİŞTİRİR;
# `tools/nobetler.sh` `*_mutasyon.py` deseni taşırsa KIRMIZI yanar (2026-09-10 yasası).
# Elle koşum:  python3 tools/numbers/sinyal_borusu_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)

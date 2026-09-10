#!/usr/bin/env python3
"""
F19 ÜÇ NÖBET — mutasyon koşusu (2026-09-10)

  ws_sozlugu_guard
    MW1 · iOS Topic enum'unda `case pcs` → `case pnl`                       → Y1 (sunucuda yok)
    MW2 · `--sunucu` sahte kök: wssOnline.ts'de Set birliği yok             → VAKUM
  gun_siniri_guard
    MG1 · DayClock `TimeZone(identifier: "UTC")!` → `TimeZone.current`       → Y1
    MG2 · ActivityView (lastChainTs taşır) içine `Calendar.current.isDateInToday(Date())` → Y2
  analytics_zehir_guard
    MZ1 · `Self.kaliciRet(err)` → `false` (sınıflandırma gider)             → Y1
    MZ2 · `(400..<500)` → `(500..<600)`                                       → Y2 şekil
  KONTROL · her nöbette bir yorum değişir                                   → YEŞİL
Yedek DİSKTE (`.orijinal`); SHA karşılaştırması. Kaynağı DEĞİŞTİRİR — nobetler.sh ile eşzamanlı koşulmaz.
"""
import hashlib
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
RT = IOS / 'CryptoHighway/Service/RealTime/RealTimeService.swift'
DC = IOS / 'CryptoHighway/Utils/DayClock.swift'
AV = IOS / 'CryptoHighway/View/Main/Activity/ActivityView.swift'
AM = IOS / 'CryptoHighway/Service/AnalyticsManager.swift'
YEDEK = IOS / 'tools/numbers/.mutasyon-f19'
YEDEK.mkdir(parents=True, exist_ok=True)
HEDEF = {p: YEDEK / (p.name + '.orijinal') for p in (RT, DC, AV, AM)}
N = {k: IOS / 'tools/numbers' / f'{k}_guard.py' for k in ('ws_sozlugu', 'gun_siniri', 'analytics_zehir')}


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def geri():
    for c, y in HEDEF.items():
        shutil.copyfile(y, c)


def nobet(ad, *ek):
    p = subprocess.run([sys.executable, str(N[ad]), *ek], capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def main():
    for c, y in HEDEF.items():
        shutil.copyfile(c, y)
    ilk = {c: sha(c) for c in HEDEF}
    for ad in N:
        kod, cikti = nobet(ad)
        print(f"M0 {ad:<16}                            exit={kod}  {cikti.splitlines()[0][:70]}")
        if kod != 0:
            print("🔴 M0 yeşil değil"); return 1
    sonuc = []

    def adim(ad, nobet_adi, imza, uygula, ek=()):
        geri(); uygula()
        kod, cikti = nobet(nobet_adi, *ek); geri()
        bekle = 0 if imza is None else 1
        ok = kod == bekle and (imza is None or imza in cikti)
        print(f"{'✅' if ok else '🔴'} {ad:<50} exit={kod} (beklenen {bekle})")
        for l in cikti.splitlines():
            if l.strip().startswith("✕") or l.startswith("🔴"):
                print(f"    {l.strip()[:110]}")
        sonuc.append(ok)

    def mw1():
        s = RT.read_text(encoding='utf-8'); eski = "    case pcs "
        assert eski in s, "MW1 çıpa"; RT.write_text(s.replace(eski, "    case pnl ", 1), encoding='utf-8')
    adim("MW1 · iOS `case pcs` → `case pnl`", 'ws_sozlugu', "Y1 `pnl`", mw1)

    sahte = tempfile.mkdtemp(prefix="sahte-sunucu-")
    os.makedirs(os.path.join(sahte, "src", "sockets"))
    open(os.path.join(sahte, "src", "sockets", "wssOnline.ts"), "w").write("export const x = 1;\n")
    adim("MW2 · sahte sunucu: Set birliği yok", 'ws_sozlugu', "VAKUM", lambda: None, ("--sunucu", sahte))
    shutil.rmtree(sahte)

    def mg1():
        s = DC.read_text(encoding='utf-8'); eski = 'utc.timeZone = TimeZone(identifier: "UTC")!'
        assert eski in s, "MG1 çıpa"; DC.write_text(s.replace(eski, "utc.timeZone = TimeZone.current", 1), encoding='utf-8')
    adim("MG1 · DayClock kesimi cihaz saatine kayar", 'gun_siniri', "Y1", mg1)

    def mg2():
        s = AV.read_text(encoding='utf-8')
        i = s.find("var body: some View {")
        assert i > 0, "MG2 çıpa"
        AV.write_text(s[:i] + "var _mut: Bool { Calendar.current.isDateInToday(Date()) }\n    " + s[i:], encoding='utf-8')
    adim("MG2 · streak dosyasında yerel gün API'si", 'gun_siniri', "Y2", mg2)

    def mz1():
        s = AM.read_text(encoding='utf-8'); eski = "if Self.kaliciRet(err) {"
        assert eski in s, "MZ1 çıpa"; AM.write_text(s.replace(eski, "if false {", 1), encoding='utf-8')
    adim("MZ1 · sınıflandırma gider (`if false`)", 'analytics_zehir', "Y1", mz1)

    def mz2():
        s = AM.read_text(encoding='utf-8'); eski = "(400..<500).contains(status)"
        assert eski in s, "MZ2 çıpa"; AM.write_text(s.replace(eski, "(500..<600).contains(status)", 1), encoding='utf-8')
    adim("MZ2 · 4xx şekli 5xx olur", 'analytics_zehir', "Y2", mz2)

    def kontrol():
        s = AM.read_text(encoding='utf-8')
        AM.write_text(s.replace("// Geçici: kaybetme, batch'i kuyruğun önüne geri koy.", "// Gecici: kaybetme (kontrol).", 1), encoding='utf-8')
    adim("KONTROL · yorum değişir", 'analytics_zehir', None, kontrol)

    geri()
    kodlar = [nobet(ad)[0] for ad in N]
    ayni = all(sha(c) == ilk[c] for c in HEDEF)
    print(f"\nGERİ → M0 exit={kodlar} · dosyalar bire bir: {ayni}")
    return 0 if all(sonuc) and all(k == 0 for k in kodlar) and ayni else 1


# ⚠ KEŞİF DESENİ BİLEREK TEK PARÇA YAZILMADI: bu betik KAYNAĞI DEĞİŞTİRİR (nobetler.sh yasası).
# Elle koşum:  python3 tools/numbers/f19_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)

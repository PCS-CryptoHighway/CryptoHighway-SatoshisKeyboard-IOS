#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — #136 · KARAR 169: sessiz sembolde kilit cümlesi OFFLINE demez.

Akış canlıyken sembol sessizse (`SKBeslemeDurumu.sonIslem`) üç kilit satırı «çevrimdışı» diyordu. Kilit doğruydu,
söz yanlıştı. Server üç YENİ anahtar doğurdu (uç 6bae07d9); eski OFFLINE sözleri gerçek kopma için aynen kalır.

  S1 BAYT — `Localizable.strings` EN + TR: `sk.terminal.poz.sonIslem` · `sk.train.yayma.sonIslem` ·
     `sk.train.p14.kur.sonIslem` Server baytıyla aynı (üçü de sabit; Server'da poz/yayma yalnız sayımla korunuyordu).
  S2 EKSİLTME YOK — üç eski `*.cevrimdisi` anahtarı EN + TR yerinde.
  S3 KAPI — üç kapı (`SKPozisyonPaneli` · `SKKalipZamanaYayma` · `SKKalipZamanaYaymaP14`) sözü
     `SKTerminalTazelik.kilitSonIslem(durumSonIslem: … == .sonIslem, …)` ile seçer, iki anahtarı da taşır; Swift yedeği
     (`value:`) EN baytıyla aynı.
  S4 VERİ — Train kapıları önizleme eksikken OFFLINE'da kalır: `veriTamam` sabit `true` değil.
  D  swiftc `x136_son_islem_probe.swift` + `SKTerminalTazelik.swift` 9 vaka (gerçek `hal` kararı → söz).
  V  VAKUM — okunamayan dosya / derlenmeyen vaka = 🔴.

Koşum: python3 tools/numbers/x136_son_islem_guard.py · Mutasyon: `x136_son_islem_mutasyon.py`.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X136_KOK") or Path(__file__).resolve().parents[2])
U = KOK / "CryptoHighway"
EN = U / "Localization/en.lproj/Localizable.strings"
TR = U / "Localization/tr.lproj/Localizable.strings"
CEKIRDEK = U / "SK/Cekirdek/SKTerminalTazelik.swift"
PROBE = KOK / "tools/numbers/x136_son_islem_probe.swift"

BAYT = {
    "sk.terminal.poz.sonIslem": ("Last trade · CLOSE waits for a fresh price", "Son işlem · KAPAT taze fiyatı bekliyor"),
    "sk.train.yayma.sonIslem": ("LAST TRADE: START waits for a fresh price.", "SON İŞLEM: BAŞLAT taze fiyatı bekliyor."),
    "sk.train.p14.kur.sonIslem": ("LAST TRADE: waiting for a fresh price, START is locked.",
                                  "SON İŞLEM: taze fiyat bekleniyor, BAŞLAT kilitli."),
}
ESKI = ("sk.terminal.poz.cevrimdisi", "sk.train.yayma.cevrimdisi", "sk.train.p14.kur.cevrimdisi")
KAPILAR = {
    "SK/Terminal/SKPozisyonPaneli.swift": ("sk.terminal.poz.sonIslem", "sk.terminal.poz.cevrimdisi", "d", None),
    "SK/Train/Kalip/SKKalipZamanaYayma.swift": ("sk.train.yayma.sonIslem", "sk.train.yayma.cevrimdisi", "durum",
                                                ("!onizlemeCevrimdisi(sembol)",)),
    "SK/Train/Kalip/SKKalipZamanaYaymaP14.swift": ("sk.train.p14.kur.sonIslem", "sk.train.p14.kur.cevrimdisi", "durum",
                                                   ("!onizlemeHatali", "canli[plan.sembol]")),
}


def strings(p: Path) -> dict[str, str]:
    return dict(re.findall(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', p.read_text(encoding="utf-8"), flags=re.M))


def main() -> int:
    hata: list[str] = []
    try:
        en, tr = strings(EN), strings(TR)
        kaynak = {rel: (U / rel).read_text(encoding="utf-8") for rel in KAPILAR}
    except OSError as e:
        print(f"🔴 V okunamadı: {e}")
        return 1
    if len(en) < 1000 or len(tr) < 1000:
        hata.append(f"V strings az okundu (EN {len(en)} · TR {len(tr)})")

    for k, (e, t) in BAYT.items():
        if en.get(k) != e:
            hata.append(f"S1 EN `{k}` = «{en.get(k)}» — Server baytı «{e}»")
        if tr.get(k) != t:
            hata.append(f"S1 TR `{k}` = «{tr.get(k)}» — Server baytı «{t}»")
    for k in ESKI:
        if not en.get(k) or not tr.get(k):
            hata.append(f"S2 eski OFFLINE anahtarı `{k}` silinmiş (eksiltme yasak)")

    for rel, (yeni, eski, deg, veri) in KAPILAR.items():
        s = kaynak[rel]
        if veri is None:  # pozisyon kartı: tek ifade, iki söz
            m = re.search(r"SKTerminalTazelik\.kilitSonIslem\(durumSonIslem:\s*(\w+)\s*==\s*\.sonIslem,\s*veriTamam:\s*true\)\s*"
                          r"\?\s*AppLocale\.t\(\"" + re.escape(yeni) + r"\",\s*value:\s*\"([^\"]*)\"\)\s*"
                          r":\s*AppLocale\.t\(\"" + re.escape(eski) + r"\"", s)
            if not m:
                hata.append(f"S3 {rel}: söz `kilitSonIslem(d == .sonIslem …) ? {yeni} : {eski}` ile seçilmiyor")
                continue
            if m.group(1) != deg:
                hata.append(f"S3 {rel}: kapı `{m.group(1)}` okuyor, beklenen `{deg}`")
            if m.group(2) != BAYT[yeni][0]:
                hata.append(f"S3 {rel}: Swift yedeği «{m.group(2)}» EN baytı değil")
            continue
        # Train kapıları: «son işlem» satırı OFFLINE satırından ÖNCE, eski OFFLINE satırı bayt bayt yerinde.
        m = re.search(r"if (\w+) == \.sonIslem, SKTerminalTazelik\.kilitSonIslem\(durumSonIslem: true, veriTamam: (.+?)\) \{\s*"
                      r"return AppLocale\.t\(\"" + re.escape(yeni) + r"\", value: \"([^\"]*)\"\)", s)
        offline = s.find('if durum != .canli')
        if not m:
            hata.append(f"S3 {rel}: `if {deg} == .sonIslem, kilitSonIslem(…) {{ return {yeni} }}` yok")
            continue
        if m.group(1) != deg:
            hata.append(f"S3 {rel}: kapı `{m.group(1)}` okuyor, beklenen `{deg}`")
        if m.group(3) != BAYT[yeni][0]:
            hata.append(f"S3 {rel}: Swift yedeği «{m.group(3)}» EN baytı değil")
        if offline < 0 or m.start() > offline or f'"{eski}"' not in s[offline:offline + 400]:
            hata.append(f"S3 {rel}: «son işlem» satırı OFFLINE satırından önce değil ya da OFFLINE satırı (`{eski}`) yerinde değil")
        v = m.group(2)
        if not all(t in v for t in veri):
            hata.append(f"S4 {rel}: `veriTamam: {v}` — önizleme eksikken OFFLINE'da kalmalı ({' + '.join(veri)})")
    if "public static func kilitSonIslem(durumSonIslem: Bool, veriTamam: Bool) -> Bool" not in CEKIRDEK.read_text(encoding="utf-8"):
        hata.append("S3 `SKTerminalTazelik.kilitSonIslem` yok")

    vaka = "?"
    env = dict(os.environ, DEVELOPER_DIR=os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer"))
    with tempfile.TemporaryDirectory() as d:
        ikili = Path(d) / "x136p"
        ana = Path(d) / "main.swift"  # çok dosyalı derlemede üst düzey kod yalnız main.swift'te
        try:
            ana.write_text(PROBE.read_text(encoding="utf-8"), encoding="utf-8")
            c = subprocess.run(["xcrun", "swiftc", "-O", "-o", str(ikili), str(CEKIRDEK), str(ana)], env=env,
                               capture_output=True, text=True, timeout=240)
            if c.returncode != 0:
                hata.append("D swiftc derlemedi: " + c.stderr.strip()[-300:])
            else:
                k = subprocess.run([str(ikili)], capture_output=True, text=True, timeout=60)
                m = re.search(r"vakalari (\d+)/(\d+)", k.stdout)
                vaka = m.group(0).split()[-1] if m else "?"
                if k.returncode != 0 or not m or m.group(1) != m.group(2) or int(m.group(2)) < 9:
                    hata.append("D vaka: " + k.stdout.strip()[-400:])
        except (OSError, subprocess.TimeoutExpired) as e:
            hata.append(f"D swiftc koşmadı: {e}")

    if hata:
        print("🔴 x136_son_islem_guard")
        for h in hata:
            print("   " + h)
        return 1
    print(f"✅ x136_son_islem_guard — S1 {len(BAYT) * 2} bayt Server'la aynı · S2 {len(ESKI)} OFFLINE anahtarı yerinde · "
          f"S3 {len(KAPILAR)} kapı `kilitSonIslem` · S4 önizleme kuralı · D swiftc {vaka}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""
MUTASYON SINAVI — `sk_defter_kirpma_538_guard` gerçekten görüyor mu (Blok 538 · Brif 538)

Her mutasyon kaynağı tek yerde bozar, nöbeti koşar, BAYT geri yazar; beklenen yasa öneki (`🔴 K1` …)
çıkmazsa ❌. `None` beklentili satır KONTROLdür: nöbet yeşil kalmalı (yorumdaki desen kod sayılmaz).
M1 = 10-30 hâli (0be12f46 `SKDefter`). Sonunda nöbet yeşil, `git status --porcelain` başlangıçtakiyle aynı.

⚠ Bu dosya nöbet DEĞİLDİR: kaynağı YAZAR, süite paralel giremez; koşucunun keşif deseni bilerek tek parça yazılmaz.
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("sk_defter_kirpma_538_guard.py")
SK = KOK / "CryptoHighway" / "SK"
DEFTER = SK / "Train" / "SKDefter.swift"
KARNE = SK / "Train" / "SKKarne.swift"
KULVAR = SK / "Ekranlar" / "SKKulvarTahtasi.swift"
KART = SK / "Bilesen" / "SKYuzeyKarti.swift"
OYN = SK / "Train" / "SKDersOynatici.swift"
SINYAL = SK / "Train" / "Kalip" / "SKKalipSinyal.swift"

YIGIN = "                VStack(alignment: .leading, spacing: normalizeHeight(8)) {\n                    ForEach(gorunen)"
CAGRI = "grafikAraligi: SKTrainGrafikSunum.seritAraligi(ders.kart.kalip, ders.sabitler))\n"  # #539: çağrının son satırı

# (ad, beklenen yasa öneki ya da None = yeşil kalmalı, dosya, eski, yeni)
MUTASYONLAR = [
    ("M1 10-30 hâli: defter LazyVStack", "K1", DEFTER, YIGIN,
     YIGIN.replace("VStack(", "LazyVStack(")),
    ("M2 tur yığını değişti (ForEach çocuk değil)", "K1", DEFTER, YIGIN,
     YIGIN.replace("{\n                    ForEach", "{\n                    Color.clear.frame(width: 0)\n                    ForEach")),
    ("M3 defterde ScrollView+LazyVStack", "K1", DEFTER, YIGIN,
     "                ScrollView {\n                LazyVStack(alignment: .leading, spacing: normalizeHeight(8)) {\n"
     "                    ForEach(gorunen)"),
    ("M4 karne kartına iç içe LazyVStack", "K2", KARNE,
     "            VStack(alignment: .leading, spacing: normalizeHeight(6)) {",
     "            LazyVStack(alignment: .leading, spacing: normalizeHeight(6)) {"),
    ("M5 istisna bayat (kulvar düzeldi)", "K2", KULVAR,
     "LazyVStack(spacing: normalize(4)) {", "VStack(spacing: normalize(4)) {"),
    ("M6 kart yüksekliği sabit", "K3", KART,
     "        .frame(maxWidth: .infinity, alignment: .leading)\n",
     "        .frame(maxWidth: .infinity, alignment: .leading)\n        .frame(maxHeight: 900)\n"),
    ("M7 kart kırpıyor", "K3", KART,
     "        .frame(maxWidth: .infinity, alignment: .leading)\n",
     "        .frame(maxWidth: .infinity, alignment: .leading)\n        .clipped()\n"),
    ("M8 çağrıya sabit yükseklik", "K3", OYN, CAGRI, CAGRI + "            .frame(height: 600)\n"),
    ("M9 defter vakum (ForEach adı)", "K0", DEFTER, "ForEach(gorunen)", "ForEach(turlar)"),
    ("M11 P02 kaçırma defteri eski hâli (538 d1)", "K2", SINYAL,
     "        VStack(alignment: .leading, spacing: normalizeHeight(6)) {\n            ForEach(kacanlar)",
     "        LazyVStack(alignment: .leading, spacing: normalizeHeight(6)) {\n            ForEach(kacanlar)"),
    ("M10 KONTROL: yorumdaki LazyVStack", None, DEFTER, YIGIN,
     "                // LazyVStack(alignment: .leading) — eski hâl\n" + YIGIN),
]


def git_durumu() -> str:
    return subprocess.run(["git", "status", "--porcelain"], cwd=KOK, capture_output=True, text=True).stdout


def kos() -> tuple[int, str]:
    p = subprocess.run([sys.executable, str(NOBET)], cwd=KOK, capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    git_once = git_durumu()
    asil = {m[2]: m[2].read_bytes() for m in MUTASYONLAR}
    satirlar, gecen = [], 0
    try:
        for ad, yasa, dosya, eski, yeni in MUTASYONLAR:
            metin = asil[dosya].decode("utf-8")
            if metin.count(eski) < 1:
                satirlar.append(f"⚪ {ad}: çapa yok — mutasyon uygulanamadı")
                continue
            dosya.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            try:
                kod, cikti = kos()
            finally:
                dosya.write_bytes(asil[dosya])
            if yasa is None:
                tuttu = kod == 0
            else:
                tuttu = kod == 1 and any(l.startswith(f"🔴 {yasa}") for l in cikti.splitlines())
            gecen += tuttu
            ilk = next((l for l in cikti.splitlines() if l.startswith("🔴 ")), cikti.splitlines()[-1] if cikti else "")
            satirlar.append(f"{'✅' if tuttu else '❌'} {ad} → çıkış {kod} · {ilk[:150]}")
    finally:
        for d, b in asil.items():
            d.write_bytes(b)
    for s in satirlar:
        print(s)
    son_kod, _ = kos()
    temiz = git_durumu() == git_once
    print(f"\nmutasyon {gecen}/{len(MUTASYONLAR)} · nöbet sonra çıkış {son_kod} · ağaç {'aynı' if temiz else 'DEĞİŞTİ'}")
    return 0 if gecen == len(MUTASYONLAR) and son_kod == 0 and temiz else 1


if __name__ == "__main__":
    raise SystemExit(main())

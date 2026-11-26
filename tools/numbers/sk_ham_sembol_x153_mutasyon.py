#!/usr/bin/env python3
"""sk_ham_sembol_x153_guard mutasyonu (X153, 2026-11-13). Her mutant gerçek dosyayı bir kez bozar, nöbeti koşar, baytı geri
yazar. Mutant yalnız beklenen yasa satırıyla (çıkış 1) ölü sayılır. Sonda nöbet yeniden yeşil ve `git status` başlangıçtaki."""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

BURASI = Path(__file__).resolve().parent
KOK = BURASI.parent.parent
NOBET = BURASI / "sk_ham_sembol_x153_guard.py"
SK = KOK / "CryptoHighway/SK"
T = SK / "Train"
KA = "SKDefterSunum.kisaAd"

MUTANTLAR = [
    ("M1 P02 sinyal satırı ham", T / "Kalip/SKKalipSinyal.swift", f"Text(verbatim: {KA}(t.sinyal.sembol))", "Text(verbatim: t.sinyal.sembol)", "K1"),
    ("M2 P02 tur satırı ham", T / "Kalip/SKKalipSinyal.swift", f"Text(verbatim: {KA}(tur.sembol))", "Text(verbatim: tur.sembol)", "K1"),
    ("M3 P02 dize içi değer", T / "Kalip/SKKalipSinyal.swift", f"Text(verbatim: {KA}(tur.sembol))", 'Text(verbatim: "\\(tur.sembol)")', "K1"),
    # #518: 1cf7c7e7c (x347b) iki P03 hücresi aynı girintiye indi (biri 20 → 16) → iki çapa tpSlTur (M5/M5b) gibi
    # hücrenin kendi yığın aralığıyla tekil: 8 = açık çağrı, 6 = defter.
    ("M4 P03 çağrı hücresi ham", T / "Kalip/SKKalipCagri.swift", f"spacing: normalizeHeight(8)) {{\n            HStack(spacing: normalizeWidth(8)) {{\n                yonRozeti(t)\n                Text(verbatim: {KA}(t.sembol))",
     "spacing: normalizeHeight(8)) {\n            HStack(spacing: normalizeWidth(8)) {\n                yonRozeti(t)\n                Text(verbatim: t.sembol)", "K1"),
    ("M5 tpSlTur açık işlem hücresi ham", T / "Kalip/SKKalipTpSlTur.swift", f"spacing: normalizeHeight(8)) {{\n            HStack(spacing: normalizeWidth(8)) {{\n                yonRozeti(long: long)\n                Text(verbatim: {KA}(t.sembol))",
     "spacing: normalizeHeight(8)) {\n            HStack(spacing: normalizeWidth(8)) {\n                yonRozeti(long: long)\n                Text(verbatim: t.sembol)", "K1"),
    ("M5b tpSlTur defter hücresi ham", T / "Kalip/SKKalipTpSlTur.swift", f"spacing: normalizeHeight(6)) {{\n            HStack(spacing: normalizeWidth(8)) {{\n                yonRozeti(long: long)\n                Text(verbatim: {KA}(t.sembol))",
     "spacing: normalizeHeight(6)) {\n            HStack(spacing: normalizeWidth(8)) {\n                yonRozeti(long: long)\n                Text(verbatim: t.sembol)", "K1"),
    ("M4b P03 ikinci çağrı hücresi ham", T / "Kalip/SKKalipCagri.swift", f"spacing: normalizeHeight(6)) {{\n            HStack(spacing: normalizeWidth(8)) {{\n                yonRozeti(t)\n                Text(verbatim: {KA}(t.sembol))",
     "spacing: normalizeHeight(6)) {\n            HStack(spacing: normalizeWidth(8)) {\n                yonRozeti(t)\n                Text(verbatim: t.sembol)", "K1"),
    ("M8b P07 karne soluk etiketi ham", T / "SKP07Karnesi.swift", f"Text(verbatim: {KA}(p.sembol)).rdlYazi(.etiket)", "Text(verbatim: p.sembol).rdlYazi(.etiket)", "K1"),
    ("M6 P08 «son» biçim argümanı ham", T / "Kalip/SKKalipTasfiye.swift", f"{KA}(k.sembol)))", "k.sembol))", "K1"),
    ("M7 P08 pozisyon başlığı ham", T / "SKP08Parcalari.swift", f"[{KA}(sembol), SKP08Sunum.kaldirac", "[sembol, SKP08Sunum.kaldirac", "K1"),
    ("M8 P07 karne satırı ham", T / "SKP07Karnesi.swift", f"Text(verbatim: {KA}(p.sembol)).rdlYazi(.satirMetni)", "Text(verbatim: p.sembol).rdlYazi(.satirMetni)", "K1"),
    ("M9 Events kart sorusu (çok satır)", SK / "Ekranlar/Events/SKEventKarti.swift", f"{KA}(piyasa.symbol)", "piyasa.symbol", "K1"),
    ("M10 Events çözülenler (ForEach içi)", SK / "Ekranlar/Events/SKEventKarti.swift", f"{KA}(s.symbol)", "s.symbol", "K1"),
    ("M11 Events kapanış (kapanış içi)", SK / "Ekranlar/Events/SKEventKarti.swift", f"baslik({KA}($0.symbol)", "baslik($0.symbol", "K1"),
    ("M12 yeni ham yol (P14 karne rozeti)", T / "SKP14Karnesi.swift", "SKRozet(metin: SKIkiPlanSaf.tabanSembol(s.plan.sembol)", "SKRozet(metin: s.plan.sembol", "K1"),
    ("M13 bayat istisna (pazar kartı yolu değişti)", SK / "Terminal/SKPazarListesi.swift", "                        Text(verbatim: sembol)", "                        Text(verbatim: ad)", "K1"),
    ("M14 kisaAd USD de düşürür", T / "SKDefterSunum.swift", 'sembol.hasSuffix("USDT") && sembol.count > 4 ? String(sembol.dropLast(4))', 'sembol.hasSuffix("USD") && sembol.count > 3 ? String(sembol.dropLast(3))', "D1"),
    ("M15 kisaAd çıplak USDT'yi siler", T / "SKDefterSunum.swift", "sembol.hasSuffix(\"USDT\") && sembol.count > 4 ?", "sembol.hasSuffix(\"USDT\") ?", "D1"),
]


def kos() -> subprocess.CompletedProcess:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, timeout=900)


def git_durum() -> str:
    return subprocess.run(["git", "status", "--porcelain"], cwd=KOK, capture_output=True, text=True).stdout


def main() -> int:
    bas = git_durum()
    r = kos()
    if r.returncode != 0:
        print("🔴 bozulmamış ağaçta nöbet yeşil değil:\n" + r.stdout[-800:])
        return 1
    hata = 0
    for ad, dosya, eski, yeni, yasa in MUTANTLAR:
        ham = dosya.read_bytes()
        metin = ham.decode("utf-8")
        if metin.count(eski) != 1:
            print(f"🔴 {ad}: çapa {metin.count(eski)} kez (1 olmalı) — {dosya.name}")
            hata += 1
            continue
        try:
            dosya.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            r = kos()
        finally:
            dosya.write_bytes(ham)
        if r.returncode == 1 and f"  {yasa} " in r.stdout:
            print(f"✅ {ad} → çıkış 1 · {yasa}")
        else:
            print(f"🔴 {ad} SAĞ KALDI (çıkış {r.returncode}, beklenen yasa {yasa})\n{r.stdout[-600:]}")
            hata += 1
    r = kos()
    if r.returncode != 0:
        print("🔴 geri yazımdan sonra nöbet yeşil değil")
        hata += 1
    if git_durum() != bas:
        print("🔴 git status başlangıçtakiyle aynı değil")
        hata += 1
    n = len(MUTANTLAR)
    print(f"{'✅' if hata == 0 else '🔴'} MUTASYON {max(0, n - hata)}/{n}")
    return 0 if hata == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())

#!/usr/bin/env python3
"""sk_fiyat_farki_x156_guard mutasyonu (X156, 2026-11-13). Her mutant gerçek dosyayı bir kez bozar, nöbeti koşar, baytı geri
yazar. Mutant yalnız beklenen yasa satırıyla (çıkış 1) ölü sayılır. Sonda nöbet yeniden yeşil ve `git status` başlangıçtaki."""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

BURASI = Path(__file__).resolve().parent
KOK = BURASI.parent.parent
NOBET = BURASI / "sk_fiyat_farki_x156_guard.py"
SK = KOK / "CryptoHighway/SK"
T = SK / "Train"
SAYI = SK / "Cekirdek/SKSayi.swift"
B = T / "Kalip/SKKalipBolge.swift"
TS = T / "Kalip/SKKalipTpSlTur.swift"

MUTANTLAR = [
    ("M1 P04 uzaklık satırı eski biçime", B, "SKSayi.fark(u.fiyat, referans: z.y0, dil: dil)", "SKSanalDolar.fiyat(u.fiyat, dil: dil)", "K1"),
    ("M2 P04 odak kartı eski biçime", B, "SKSayi.fark($0.fiyat, referans: z.y0, dil: dil)", "SKSanalDolar.fiyat($0.fiyat, dil: dil)", "K1"),
    ("M3 likidasyona uzaklık çıplak", SK / "Terminal/SKPozisyonPaneli.swift", "SKSayi.fark(abs(m.fiyat - pozisyon.liqPrice), referans: m.fiyat,", "SKSanalDolar.fiyat(abs(m.fiyat - pozisyon.liqPrice),", "K2"),
    ("M4 P16 aralık birimi çıplak", T / "SKP16Parcalari.swift", "SKSayi.fark($0.aralikBirim, referans: $0.fiyat, dil: dil)", "SKSanalDolar.fiyat($0.aralikBirim, dil: dil)", "K2"),
    ("M5 işaret ATR çıplak", TS, 'SKSayi.fark(olcu, referans: i["flagP"].sayi, dil: dil)', "SKSanalDolar.fiyat(olcu, dil: dil)", "K2"),
    ("M6 açık işlem ATR referanssız", TS, "SKSayi.fark(olcu, referans: t.dolumlar.first.flatMap { Double($0.fiyat) } ?? isaret(t)?[\"flagP\"].sayi, dil: dil)", "SKSayi.fark(olcu, referans: nil, dil: dil)", "K1"),
    ("M7 önizleme ATR çıplak", TS, "SKSayi.fark(a.deger, referans: o.canli?.fiyat ?? o.plan?.giris, dil: dil)", "SKSanalDolar.fiyat(a.deger, dil: dil)", "K1"),
    ("M8 P02 kural ATR çıplak", T / "Kalip/SKKalipSinyal.swift", "SKSayi.fark(atrDegeri, referans: Self.kuralGirdileri.lazy.compactMap { k[$0.alan]?.sayi }.first, dil: AppLocale.paraDili)", "SKSanalDolar.fiyat(atrDegeri, dil: AppLocale.paraDili)", "K2"),
    ("M9 P01 karne ATR eski biçime", T / "SKKalipKarnesi.swift", "SKSayi.fark($0, referans: nil, dil: KB.dil)", "SKSanalDolar.fiyat($0, dil: KB.dil)", "K1"),
    ("M10 P12 ATR eski biçime", T / "SKP12Parcalari.swift", "onizleme?.atr.map { SKSayi.fark($0.deger, referans: onizleme?.canli?.fiyat ?? p?.giris, dil: dil) } ?? \"—\"", "SKP12Bicim.fiyat(onizleme?.atr?.deger)", "K2"),
    ("M11 Classic değişim çıplak", KOK / "CryptoHighway/NewComponents/Crypto/CoinValue.swift", "SKSayi.fark(change, referans: price,", "SKSayi.fiyat(change,", "K2"),
    ("M12 P03 fark kendi hanesiyle", T / "SKP03Parcalari.swift", "hane: SKSanalDolar.fiyatBasamagi(referans), dil: dil))", "hane: SKSanalDolar.fiyatBasamagi(f), dil: dil))", "K1"),
    ("M13 yeni fark yeri (P02 stop−hedef)", T / "Kalip/SKKalipSinyal.swift", "deger: SKSanalDolar.fiyat(gi.sl, dil: dil)", "deger: SKSanalDolar.fiyat(gi.sl - gi.tp, dil: dil)", "K2"),
    ("M14 yardımcı hane farktan", SAYI, "? SKSanalDolar.fiyatBasamagi($0) : nil } ?? 2\n        return fiyat(f, dil: dil, hane: hane)", "? SKSanalDolar.fiyatBasamagi($0) : nil } ?? 2\n        return fiyat(f, dil: dil, hane: SKSanalDolar.fiyatBasamagi(f))", "D1"),
    ("M15 yedek hane 3", SAYI, "SKSanalDolar.fiyatBasamagi($0) : nil } ?? 2", "SKSanalDolar.fiyatBasamagi($0) : nil } ?? 3", "D1"),
    ("M16 sıfır referans elenmez", SAYI, "$0.isFinite && $0 != 0 ? SKSanalDolar.fiyatBasamagi($0)", "$0.isFinite ? SKSanalDolar.fiyatBasamagi($0)", "D1"),
    ("M17 eksi işaret düşer", SAYI, "return fiyat(f, dil: dil, hane: hane)", "return fiyat(abs(f), dil: dil, hane: hane)", "D1"),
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

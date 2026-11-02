#!/usr/bin/env python3
"""
MUTASYON SINAVI — 543-T9 · `sk_train_guard` T9 (sefer bekleme aynası) + T10 ek çözüm koşusu (2026-10-31)

  M1  p05 satırında alan adı bozuk (`hareketAtr` → `hareketATR`)        Server-542 → T9
  M2  p03 satırında alan adı bozuk (`puanMumu` → `puanMum`)             Server-542 → T9
  M3  p03 iç uzaklık alan adı bozuk (`yuzde` → `yuzdesi`)                Server-542 → T9
  M4  sefer aynasından `p03Izleme` düştü                                 Server-542 → T9
  M5  sefer aynasında `p05Olcer` adı bozuk (`p05Olcum`)                  Server-542 → T9
  M6  ileri ayna istisnası tablo dışı alana genişledi (`p07Bekleme`)     Server-536 → T9
  M7  `p05Olcer` zorunlu (opsiyonel değil) — eski/null yanıt çözülmez    Server-542 → T10
  M8  P03 hali eksik (`disarida` yok) — gerçek ETHUSDT satırı çözülmez   Server-542 → T10

Her mutasyon: kaynağı geçici değiştir → nöbeti koş → çıkış 1 + beklenen yasa satırı → `finally` içinde BAYT BAYT
geri yaz. Sonunda iki Server'la nöbet yeşil, `git status --porcelain` başlangıçtakiyle aynı.

⚠ Bu dosya nöbet DEĞİLDİR: kaynağı YAZAR, süite paralel giremez; koşucunun keşif deseni bilerek tek parça yazılmaz.
"""
from __future__ import annotations

import os
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("sk_train_guard.py")
MOD = KOK / "CryptoHighway" / "SK" / "Train" / "SKTrainModelleri.swift"

MUTASYONLAR = [
    ("M1 p05 alan adı bozuk", "Server-542", "T9", "    let hareketAtr: Double\n", "    let hareketATR: Double\n"),
    ("M2 p03 alan adı bozuk", "Server-542", "T9", "    let puanlanan: Int?\n    let puanMumu: Int\n",
     "    let puanlanan: Int?\n    let puanMum: Int\n"),
    # Çapa P03 `Uzaklik`ın iki alanı birlikte: `let yuzde: Double` modelde artık birden çok (P07 · P08 · P09 DTO'ları).
    ("M3 p03 uzaklık alan adı bozuk", "Server-542", "T9", "        let yuzde: Double\n        let fiyat: Double\n",
     "        let yuzdesi: Double\n        let fiyat: Double\n"),
    ("M4 p03Izleme düştü", "Server-542", "T9", "    let p03Izleme: [SKTrainP03IzlemeSatiri]?\n", ""),
    ("M5 p05Olcer adı bozuk", "Server-542", "T9", "    let p05Olcer: [SKTrainP05OlcerSatiri]?\n",
     "    let p05Olcum: [SKTrainP05OlcerSatiri]?\n"),
    ("M6 ileri ayna tablo dışı", "Server-536", "T9", "    let p03Izleme: [SKTrainP03IzlemeSatiri]?\n",
     "    let p03Izleme: [SKTrainP03IzlemeSatiri]?\n    let p07Bekleme: [SKTrainP05OlcerSatiri]?\n"),
    ("M7 p05Olcer zorunlu", "Server-542", "T10", "    let p05Olcer: [SKTrainP05OlcerSatiri]?\n",
     "    let p05Olcer: [SKTrainP05OlcerSatiri]\n"),
    ("M8 P03 hali eksik", "Server-542", "T10", "    case izliyor, kirilim, puanlaniyor, disarida\n",
     "    case izliyor, kirilim, puanlaniyor\n"),
]


def git_durumu() -> str:
    return subprocess.run(["git", "status", "--porcelain"], cwd=KOK, capture_output=True, text=True).stdout


def kos(sunucu: str) -> tuple[int, str]:
    p = subprocess.run([sys.executable, str(NOBET)], cwd=KOK, capture_output=True, text=True,
                       env=dict(os.environ, SK_SUNUCU_WORKTREE=sunucu))
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    git_once = git_durumu()
    asil = MOD.read_bytes()
    metin = asil.decode("utf-8")
    satirlar, gecen = [], 0
    try:
        for ad, sunucu, yasa, eski, yeni in MUTASYONLAR:
            if metin.count(eski) != 1:
                satirlar.append(f"⚪ {ad}: çapa {metin.count(eski)} kez — mutasyon uygulanamadı")
                continue
            MOD.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            try:
                kod, cikti = kos(sunucu)
            finally:
                MOD.write_bytes(asil)
            ilgili = [l for l in cikti.splitlines() if (yasa + " ") in l and ("🔴" in l or "✕" in l)]
            tuttu = kod == 1 and bool(ilgili)
            gecen += tuttu
            satirlar.append(f"{'✅' if tuttu else '❌'} {ad} [{sunucu}] → çıkış {kod} · {(ilgili or [cikti[-150:]])[0].strip()[:170]}")
    finally:
        MOD.write_bytes(asil)
    for s in satirlar:
        print(s)
    sonlar = {s: kos(s)[0] for s in ("Server-542", "Server-536")}
    temiz = git_durumu() == git_once
    print(f"\nmutasyon {gecen}/{len(MUTASYONLAR)} · nöbet sonra {sonlar} · ağaç {'aynı' if temiz else 'DEĞİŞTİ'}")
    return 0 if gecen == len(MUTASYONLAR) and not any(sonlar.values()) and temiz else 1


if __name__ == "__main__":
    raise SystemExit(main())

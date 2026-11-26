#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — sk_kok_durum_guard.py (TF 2009 K1, 2026-10-03)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Mutasyon YORUMA yazılmaz.
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
EKR = KOK / "CryptoHighway/SK/Ekranlar"
ISKELET = EKR / "SKM3KokIskeleti.swift"
YOKLAMA = EKR / "SKM3KokYoklamasi.swift"
NOBET = Path(__file__).with_name("sk_kok_durum_guard.py")

MUTASYONLAR = [
    ("M1 varsayılan .offline geri gelir", "D1", ISKELET,
     "    let durum: SKM3KokDurumu\n", "    var durum: SKM3KokDurumu = .offline\n"),
    ("M2 Legend durum vermez", "D2", EKR / "SKLegendKoku.swift",
     ', durum: yoklama.durum, itilen: false)', ', itilen: false)'),
    ("M3 Vote sabit .offline verir", "D2", EKR / "SKVoteKoku.swift",
     # #518: d69bec9ec (KARAR 167) çağrıya `yol: .vote` (kapalı kökten açık yere düğme) eklendi → çapa `durum:` argümanı.
     'durum: yoklama.durum, yol: .vote)', 'durum: .offline, yol: .vote)'),
    ("M4 Boards hiç sormaz", "D3", EKR / "SKBoardsKoku.swift",
     "        .task { await yoklama.yokla() }\n", ""),
    ("M5 yoklama .offline doğar", "D4", YOKLAMA,
     "private(set) var durum: SKM3KokDurumu = .soruluyor", "private(set) var durum: SKM3KokDurumu = .offline"),
    ("M6 404 çevrimdışı sayılır", "D4", YOKLAMA,
     "where status == 404: return .kapali", "where status == 404: return .offline"),
    ("M7 her hata offline (200 de)", "D4", YOKLAMA,
     "case .success(let j): return uc.kayitVar(j) ? .acik : .bos",
     "case .success(let j): return uc.kayitVar(j) ? .acik : .offline"),
    ("M8 uydurma uç", "D5", YOKLAMA, 'return ["/sk/hall"]', 'return ["/sk/halls"]'),
    ("M9 Envanter başka yoklamaya bakar", "D3", EKR / "SKEnvanterKoku.swift",
     "@State private var yoklama = SKM3KokYoklamasi(.envanter)", "@State private var yoklama = SKM3KokYoklamasi.self"),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=KOK)
    return r.returncode, r.stdout


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def main():
    rc, cikti = kos()
    if rc != 0:
        print("🔴 KONTROL: nöbet mutasyonsuz ağaçta yeşil değil —\n" + cikti)
        return 1
    gecen = 0
    for ad, yasa, dosya, eski, yeni in MUTASYONLAR:
        once = sha(dosya)
        metin = dosya.read_text(encoding="utf-8")
        if eski not in metin:
            print("🔴 %s: bozulacak metin kaynakta YOK — sınav bayat." % ad)
            continue
        try:
            dosya.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            rc, cikti = kos()
        finally:
            dosya.write_text(metin, encoding="utf-8")
        if sha(dosya) != once:
            print("🔴 %s: kaynak geri konamadı!" % ad)
            return 1
        if rc == 1 and (yasa + " ") in cikti:
            gecen += 1
            print("✅ %s → KIRMIZI (%s)" % (ad, yasa))
        else:
            print("🔴 %s → nöbet %s yasasını YAKALAMADI (rc=%d)\n%s" % (ad, yasa, rc, cikti))
    rc, _ = kos()
    print("── %d/%d mutasyon kırmızı · geri yüklemede nöbet %s"
          % (gecen, len(MUTASYONLAR), "YEŞİL" if rc == 0 else "KIRMIZI"))
    return 0 if gecen == len(MUTASYONLAR) and rc == 0 else 1


# Keşif deseni bilerek tek parça yazılmaz (kaynağı yazan betik nöbet değildir;
# emsal `tools/numbers/history_para_mutasyon.py`).
_kod = main()
sys.exit(_kod)

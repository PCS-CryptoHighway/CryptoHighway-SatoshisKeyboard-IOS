#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — sfx_asamali_478_guard.py (#478, 2026-11-23)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Mutasyonlar eski (açılışta hepsini hazırlayan)
davranışa ya da sessiz düşüşe geri dönüşün tür-doğru biçimleridir.
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
SFX = KOK / "CryptoHighway/Service/SFXManager.swift"
NOBET = Path(__file__).with_name("sfx_asamali_478_guard.py")

MUTASYONLAR = [
    ("M1 açılışta bütün sesler hazırlanır (eski döngü)", "S1", SFX,
     [("            guard let p = Self.hazirla(url, volume) else { return nil }\n            players = [p]\n",
       "            var built: [AVAudioPlayer] = []\n            for _ in 0..<hedef { if let p = Self.hazirla(url, volume) { built.append(p) } }\n            guard !built.isEmpty else { return nil }\n            players = built\n")]),
    ("M2 hedef ses sayısı 1'e iner (eksiltme)", "S1", SFX,
     [("            hedef = max(1, voices)\n", "            hedef = 1\n")]),
    ("M3 büyütme ana iş parçacığında", "S2", SFX,
     [("        kurucu.async(qos: .utility) { pool.buyut() }", "        pool.buyut()")]),
    ("M4 kurulmamış ses sessiz düşer", "S3", SFX,
     [("            if pool.play(scale: scale) { self.buyut(pool) }\n        }\n    }", "            _ = pool\n        }\n    }")]),
    ("M5 açılış kurulumu eşzamanlı (ana iş parçacığı)", "S4", SFX,
     [("            kurucu.async { [weak self] in self?.aksiyonKur(sound, kusak: k) }", "            _ = aksiyonKur(sound, kusak: k)")]),
    ("M6 kurucu kuyruk yüksek öncelik", "S4", SFX,
     [('DispatchQueue(label: "cryptohighway.sfx.havuz", qos: .utility)', 'DispatchQueue(label: "cryptohighway.sfx.havuz", qos: .userInteractive)')]),
    ("M7 öncelik listesinden sık ses düşer (select)", "S5", SFX,
     [("        .select, .tab, .action,", "        .tab, .action,")]),
    ("M8 açılış öncelik dışını kurmaz (eksiltme)", "S5", SFX,
     [("let sira = Self.oncelik + ActionSound.allCases.filter { !Self.oncelik.contains($0) }", "let sira = Self.oncelik")]),
    ("M9 medya sıfırlaması kuşağı ilerletmez", "S6", SFX,
     [("        kusak += 1\n", "")]),
    ("M10 çalma ana iş parçacığında (eşzamanlı)", "S7", SFX,
     [("            Self.calici.async {\n                p.volume = ses", "            do {\n                p.volume = ses")]),
    ("M11 her çalışta koşulsuz yeniden hazırlık", "S7", SFX,
     [("                if p.isPlaying || p.currentTime != 0 { p.currentTime = 0 }\n", "                p.currentTime = 0\n")]),
    ("M12 çalma kuyruğu düşük öncelik", "S7", SFX,
     [('DispatchQueue(label: "cryptohighway.sfx.cal", qos: .userInteractive)', 'DispatchQueue(label: "cryptohighway.sfx.cal", qos: .background)')]),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=KOK, timeout=600)
    return r.returncode, r.stdout


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def main():
    rc, cikti = kos()
    if rc != 0:
        print("🔴 KONTROL: nöbet mutasyonsuz ağaçta yeşil değil —\n" + cikti)
        return 1
    gecen = 0
    for ad, yasa, dosya, degisimler in MUTASYONLAR:
        once = sha(dosya)
        metin = dosya.read_text(encoding="utf-8")
        yeni = metin
        bayat = False
        for eski, ye in degisimler:
            if yeni.count(eski) < 1:
                bayat = True
                break
            yeni = yeni.replace(eski, ye)
        if bayat:
            print("🔴 %s: bozulacak metin kaynakta yok — sınav bayat." % ad)
            continue
        try:
            dosya.write_text(yeni, encoding="utf-8")
            rc, cikti = kos()
        finally:
            dosya.write_text(metin, encoding="utf-8")
        if sha(dosya) != once:
            print("🔴 %s: kaynak geri konamadı!" % ad)
            return 1
        if rc == 1 and ("🔴 %s " % yasa) in cikti:
            gecen += 1
            print("✅ %s → KIRMIZI (%s)" % (ad, yasa))
        else:
            print("🔴 %s → nöbet %s yasasını YAKALAMADI (rc=%d)\n%s" % (ad, yasa, rc, cikti))
    rc, _ = kos()
    print("── %d/%d mutasyon kırmızı · geri yüklemede nöbet %s"
          % (gecen, len(MUTASYONLAR), "YEŞİL" if rc == 0 else "KIRMIZI"))
    return 0 if gecen == len(MUTASYONLAR) and rc == 0 else 1


# Keşif deseni bilerek tek parça yazılmaz (kaynağı yazan betik nöbet değildir).
_kod = main()
sys.exit(_kod)

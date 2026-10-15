#!/usr/bin/env python3
"""
MUTASYON SINAVI — sk_uyanis_kayit_guard.py (Blok 245 · T1)

  M1  `vurusYaz` eski `guard durum != .bilinmiyor` kapısına döndü      → K1 🔴
  M2  `tamamlaYaz` eski kapıya döndü                                    → K1 🔴
  M3  kural `yayinda`ya bağlandı (yazilir = false, yayın kapalı)         → K1 🔴
  M4  kural oturumu sormuyor (uid yokken de yazıyor)                     → K2 🔴
  M5  probe yalıtımı söküldü                                             → K2 🔴
  M6  kapı uid'ye bağlandı (`yayinda: yayinda || oturum`)                → K3 🔴
  M7  kapı sorgusu uid'ye bağlandı (`sorguGerekli`)                      → K3 🔴
  M8  vuruş önbelleği `bilinmiyor` iken de ilerletiyor                    → K3 🔴
  M9  kural `bilinmiyor`u vuruşta `basladi` yapıyor                       → K3 🔴
  M10 garanti çağrısı prefetch'ten silindi                               → K4 🔴
  M11 garanti sunucu düşünce (nil) de complete yolluyor                   → K4 🔴
  M12 garanti iki complete yolluyor                                       → K4 🔴
  M13 garanti süreç kilidi söküldü                                        → K4 🔴
  M14 garanti beat'i düşürdü (yalnız complete)                            → K5 🔴
  M15 garanti sırası ters (complete → beat)                               → K5 🔴
  M16 garanti ateşle-unut'a döndü (sıra beklenmiyor)                      → K5 🔴
  M17 son vuruş adı SKVurus'tan ayrıştı                                   → K5 🔴
  M18 garanti uid karşılaştırmasını yok sayıyor                           → K7 🔴
  M19 tamamla bitiren uid'yi yazmıyor                                     → K7 🔴
  M20 kural probe bitişinde de uid yazıyor                                → K7 🔴

Dosyalar geçici bozulur, nöbet koşar, bayt bayt geri yazılır.
Koşum: python3 tools/numbers/sk_uyanis_kayit_mutasyon.py
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("sk_uyanis_kayit_guard.py")
KAYIT = KOK / "CryptoHighway/SK/Uyanis/SKUyanisHesapKaydi.swift"
KAPI = KOK / "CryptoHighway/SK/Uyanis/SKUyanisKapisi.swift"
KURAL = KOK / "CryptoHighway/SK/Cekirdek/SKUyanisKayitKurali.swift"
KOORD = KOK / "CryptoHighway/Coordinators/AppCoordinator.swift"

MUTASYONLAR = [
    ("M1 vurusYaz eski kapı", "K1", KAYIT,
     "    static func vurusYaz(_ v: SKVurus) {\n",
     "    static func vurusYaz(_ v: SKVurus) {\n        guard durum != .bilinmiyor else { return }\n"),
    ("M2 tamamlaYaz eski kapı", "K1", KAYIT,
     "    static func tamamlaYaz() {\n",
     "    static func tamamlaYaz() {\n        guard durum != .bilinmiyor else { return }\n"),
    ("M3 kural yayına bağlı", "K1", KURAL,
     "        uid != nil && !probe\n", "        let yayinda = false\n        return yayinda && uid != nil && !probe\n"),
    ("M4 kural oturum sormuyor", "K2", KURAL,
     "        uid != nil && !probe\n", "        !probe\n"),
    ("M5 probe yalıtımı yok", "K2", KURAL,
     "        uid != nil && !probe\n", "        uid != nil\n"),
    ("M6 kapı uid'ye bağlı", "K3", KAPI,
     "            yayinda: yayinda,\n",
     "            yayinda: yayinda || SKUyanisHesapKaydi.oturumVar,\n"),
    ("M7 kapı sorgusu uid'ye bağlı", "K3", KAPI,
     "    static var sorguGerekli: Bool { yayinda }\n",
     "    static var sorguGerekli: Bool { yayinda || SKUyanisHesapKaydi.oturumVar }\n"),
    ("M8 vuruş bilinmiyorken önbellek yazar", "K3", KAYIT,
     "        if durum != .bilinmiyor, let o = onbellek { onbellek = (o.uid, SKUyanisKayitKurali.vurusSonrasi(o.durum)) }\n",
     "        if let uid = Auth.auth().currentUser?.uid { onbellek = (uid, .basladi) }\n"),
    ("M9 kural bilinmiyoru başlatır", "K3", KURAL,
     "        d == .yok ? .basladi : d\n", "        d == .yok || d == .bilinmiyor ? .basladi : d\n"),
    ("M10 garanti çağrısı silindi", "K4", KOORD,
     "                group.addTask { @MainActor in SKUyanisHesapKaydi.bitisiGarantile() }\n", ""),
    ("M11 garanti düşüşte yollar", "K4", KURAL,
     "&& sunucuTamamlandi == false\n", "&& sunucuTamamlandi != true\n"),
    ("M12 garanti iki complete", "K4", KURAL,
     "? [.vurus(sonVurus), .tamamla] : []", "? [.vurus(sonVurus), .tamamla, .tamamla] : []"),
    ("M13 garanti kilidi yok", "K4", KAYIT,
     "        guard !garantiKostu else { return }\n", ""),
    ("M14 garanti beat'i düşürdü", "K5", KURAL,
     "? [.vurus(sonVurus), .tamamla] : []", "? [.tamamla] : []"),
    ("M15 garanti sırası ters", "K5", KURAL,
     "? [.vurus(sonVurus), .tamamla] : []", "? [.tamamla, .vurus(sonVurus)] : []"),
    ("M16 garanti ateşle-unut", "K5", KAYIT,
     "            for i in istekler { await yazBekle(i) }\n", "            istekler.forEach(yolla)\n"),
    ("M17 son vuruş adı ayrıştı", "K5", KURAL,
     'static let sonVurus = "arcade-result"', 'static let sonVurus = "arcade-call"'),
    ("M18 uid karşılaştırması yok", "K7", KURAL,
     " && bitirenUid != nil && bitirenUid == uid\n", "\n"),
    ("M19 tamamla uid yazmıyor", "K7", KAPI,
     "            UserDefaults.standard.set(uid, forKey: SKUyanisKapisi.uidAnahtari)\n", "            _ = uid\n"),
    ("M20 probe bitişi uid yazar", "K7", KURAL,
     "        yazilir(uid: uid, probe: probe) ? uid : nil\n", "        uid\n"),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return r.returncode, r.stdout + r.stderr


def main() -> int:
    asil = {p: p.read_bytes() for p in (KAYIT, KAPI, KURAL, KOORD)}
    if kos()[0] != 0:
        print("🔴 ÖN KOŞUL — nöbet mutasyondan ÖNCE kırmızı; sınav anlamsız.")
        return 1
    gecen = 0
    try:
        for ad, yasa, hedef, eski, yeni in MUTASYONLAR:
            metin = asil[hedef].decode("utf-8")
            if metin.count(eski) != 1:
                print(f"🔴 {ad:38s} → ÇAPA TUTMADI ({metin.count(eski)})")
                continue
            hedef.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            try:
                kod, cikti = kos()
            finally:
                hedef.write_bytes(asil[hedef])
            if kod == 1 and f"✕ {yasa} " in cikti:
                gecen += 1
                print(f"🟢 {ad:38s} → {yasa} kırıldı")
            else:
                print(f"🔴 {ad:38s} → {yasa} KIRILMADI (çıkış {kod})")
    finally:
        for p, b in asil.items():
            p.write_bytes(b)
    geri = all(p.read_bytes() == b for p, b in asil.items())
    print(f"\n{gecen}/{len(MUTASYONLAR)} mutasyon kendi yasasını kırdı · geri yazım "
          f"{'✅' if geri else '🔴'}")
    return 0 if gecen == len(MUTASYONLAR) and geri else 1


# Keşif deseni tek parça YAZILMAZ (nobetler.sh onu nöbet sayar).
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)

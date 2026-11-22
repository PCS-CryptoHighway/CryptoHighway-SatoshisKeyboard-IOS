#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
WS GERİ ÇEKİLME — MUTASYON KOŞUCUSU (M1-D onarım A1, 2026-09-28)

⚠ BU BİR NÖBET DEĞİLDİR, KOŞUCUDUR — keşif desenini bilerek taşımaz
(kuyruk `raise SystemExit`; emsal `anteroom_kisa_liste_mutasyon.py`).
⚠ CANLI AĞACA DOKUNULMAZ: her mutasyon `WSGeriCekilme.swift` ya da
`RealTimeService.swift`in GEÇİCİ gölge kopyasına uygulanır; nöbet `--politika`
/ `--servis` ile o kopyayı ölçer.
⚠ SIFIRINCI SORU: mutasyon metni gerçekten değiştirdi mi? Değişmediyse adım
UYGULANMADI ve başarısızdır.

Kullanım:  python3 tools/numbers/ws_geri_cekilme_mutasyon.py
"""
from __future__ import annotations

import subprocess
import tempfile
from pathlib import Path

BURASI = Path(__file__).resolve().parent
GUARD = BURASI / "ws_geri_cekilme_guard.py"
KOK = BURASI.parents[1]
POLITIKA = KOK / "CryptoHighway/Service/RealTime/WSGeriCekilme.swift"
SERVIS = KOK / "CryptoHighway/Service/RealTime/RealTimeService.swift"
TERMINAL = KOK / "CryptoHighway/SK/Terminal/SKTerminalServisi.swift"
EMIR = KOK / "CryptoHighway/SK/Terminal/SKEmirPaneli.swift"
HEDEFLER = {"politika": (POLITIKA, "--politika"), "servis": (SERVIS, "--servis"),
            "terminal": (TERMINAL, "--terminal"), "emir": (EMIR, "--emir")}

# (ad, hedef, eski, yeni, beklenen kırmızı işaret, anlam)
MUTASYONLAR = [
    ("M1", "servis", "cfg.maxReconnectAttempts = WSGeriCekilme.azamiDeneme", "cfg.maxReconnectAttempts = 5",
     "W1", "E2E'deki hâl: 5 denemede durur → 31 s'den uzun kesinti sonsuz OFFLINE"),
    ("M2", "politika", "static let azamiDeneme: Int? = nil", "static let azamiDeneme: Int? = 5",
     "W4", "politika sınır koyar → fikstür 60 s kesintide ASLA der"),
    ("M3", "politika", "static let tavan: TimeInterval = 30", "static let tavan: TimeInterval = 120",
     "W4", "tavan 120 s → dönüş 35 s'yi aşar"),
    ("M4", "servis", "        reconnectAttempt = 0\n        connectInternal()\n    }",
     "        connectInternal()\n    }", "W3", "ön planda sayaç sıfırlanmaz → bekleyen uzun geri çekilme sürer"),
    ("M5", "servis", "            forName: UIApplication.willEnterForegroundNotification,",
     "            forName: UIApplication.didReceiveMemoryWarningNotification,", "W3",
     "ön plana geliş dinlenmez → E2E'deki gibi ön plan kurtarmaz"),
    ("M6", "servis", "return WSGeriCekilme.gecikme(deneme: reconnectAttempt, tavan: config.maxReconnectDelay)",
     "return min(config.maxReconnectDelay, pow(2, Double(reconnectAttempt - 1)))", "W2",
     "ikinci formül — nöbetin ölçtüğü politika serviste koşmaz"),
    ("M7", "terminal", "                    guard let self, self.acik != true else { return }\n                    Task { await self.yenile() }",
     "                    guard let self, self.acik != true else { return }", "W5",
     "soket bağlanınca servis yeniden yüklenmez → kotasyon '—' kalır (06:04 ölçümü)"),
    ("M8", "emir", '.task(id: "\\(durum.kotasyonAnahtari)|\\(mod.rawValue)|\\(servis.acik == true)")', '.task(id: durum.kotasyonAnahtari)',
     "W6", "servis açılınca yazılı teminat kotasyon almaz"),
]
KONTROL = ("K1", "politika", "//  M1-D onarım A1", "//  M1-D onarım A1 [kontrol]", None, "yorum — YEŞİL kalmalı")


def kos(ad, hedef, eski, yeni):
    kaynak, bayrak = HEDEFLER[hedef]
    metin = kaynak.read_text(encoding="utf-8")
    yeni_metin = metin.replace(eski, yeni, 1)
    if yeni_metin == metin:
        return None, "UYGULANMADI"
    with tempfile.TemporaryDirectory(prefix="sk-ws-golge-") as d:
        golge = Path(d) / kaynak.name
        golge.write_text(yeni_metin, encoding="utf-8")
        r = subprocess.run(["python3", str(GUARD), bayrak, str(golge)], capture_output=True, text=True, timeout=600)
    return r.returncode, r.stdout


def main() -> int:
    once = tuple(p.read_bytes() for p, _ in HEDEFLER.values())
    basarisiz = 0
    for ad, hedef, eski, yeni, isaret, anlam in [KONTROL, *MUTASYONLAR]:
        kod, cikti = kos(ad, hedef, eski, yeni)
        if isaret is None:
            iyi = kod == 0
        else:
            iyi = kod == 1 and f"✕ {isaret}" in cikti
        basarisiz += 0 if iyi else 1
        satir = next((l.strip() for l in cikti.splitlines() if isaret and f"✕ {isaret}" in l), cikti.strip().splitlines()[0] if cikti.strip() else cikti)
        print(f"{'✓' if iyi else '✕'} {ad} ({anlam}) → çıkış {kod} · {satir[:160]}")
    if tuple(p.read_bytes() for p, _ in HEDEFLER.values()) != once:
        print("🔴 CANLI AĞAÇ DEĞİŞTİ — koşucu kusurlu")
        return 1
    print(f"{'✅' if basarisiz == 0 else '🔴'} WS GERİ ÇEKİLME MUTASYONU: {len(MUTASYONLAR)} mutasyon + 1 kontrol, {basarisiz} başarısız · canlı ağaç aynı")
    return 1 if basarisiz else 0


if __name__ == "__main__":
    raise SystemExit(main())

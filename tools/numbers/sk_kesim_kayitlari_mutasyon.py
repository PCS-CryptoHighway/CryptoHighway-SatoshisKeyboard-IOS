#!/usr/bin/env python3
"""
MUTASYON SINAVI — sk_kesim_kayitlari_guard.py (birlesim-6 tur 19, 2026-10-08)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Server ağacına YAZILMAZ: K6'nın mutasyonu yok —
`/sk/cutoff/history` M3'ten beri her kökte aynı şekilde; uçsuz kök bugün
diskte yok (K6 mutasyonu ÖLÇÜLEMEDİ, sözleşme okuması yalnız).
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
from __future__ import annotations

import hashlib
import os
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
SERVIS = UYG / "SK/Servis/SKKesimKayitlariServisi.swift"
KART = UYG / "SK/Ekranlar/SKKesimKayitlari.swift"
TAHTA = UYG / "SK/Ekranlar/SKKulvarTahtasi.swift"
KOK_EKRAN = UYG / "SK/Ekranlar/SKBoardsKoku.swift"
EN_LOC = UYG / "Localization/en.lproj/Localizable.strings"
TR_LOC = UYG / "Localization/tr.lproj/Localizable.strings"
NOBET = Path(__file__).with_name("sk_kesim_kayitlari_guard.py")

MUTASYONLAR = [
    ("M1 uç /sk/cutoff/next'e kayar", "K1", SERVIS,
     'SKM3Istemci.al("/sk/cutoff/history", ', 'SKM3Istemci.al("/sk/cutoff/next", '),
    ("M2 kök kartı çizmez", "K1", KOK_EKRAN,
     "            SKKesimKayitlari(hal: kesimler.hal)\n", ""),
    ("M3 tabloya bayrak verilmez", "K1", KOK_EKRAN,
     "cerceve(SKKulvarTahtasi(sonKayitVar: kesimler.hal.sonKayitVar))", "cerceve(SKKulvarTahtasi())"),
    ("M4 goldPaid yerine goldQty", "K2", SERVIS,
     "    let goldPaid: Int\n", "    let goldQty: Int\n    var goldPaid: Int { goldQty }\n"),
    ("M5 satır sunucunun EN summary'si", "K2", KART,
     "Text(verbatim: SKKesimMetni.satir(k, dil: dil))", "Text(verbatim: k.summary)"),
    ("M6 KEYS String(format:) ile", "K2", SERVIS,
     'parcalar.append("+" + SKKeysBicim.metin(k.keyUnits, dil: dil))',
     'parcalar.append(String(format: "+%.2f KEYS", Double(k.keyUnits) / 1e8))'),
    ("M7 toplam yerel ödül hesabından", "K2", SERVIS,
     "keyUnits = kayitlar.reduce(0) { $0 + $1.keyUnits }",
     "keyUnits = kayitlar.reduce(0) { $0 + $1.keyUnits } + SKOdul.ilk100Toplami"),
    ("M8 satır ⓘ'siz", "K3", TAHTA,
     '                        SKBilgiDugmesi(kimlik: "boards.records")\n', ""),
    ("M9 satır her kulvarda", "K3", TAHTA,
     "siradaSatiri(d.players, kayitlar: sonKayitVar && kulvar?.donemli == true)",
     "siradaSatiri(d.players, kayitlar: sonKayitVar)"),
    ("M10 satır kayıtsız da yazılır", "K3", TAHTA,
     "siradaSatiri(d.players, kayitlar: sonKayitVar && kulvar?.donemli == true)",
     "siradaSatiri(d.players, kayitlar: kulvar?.donemli == true)"),
    ("M11 okunamayan cevap OFFLINE der", "K4", SERVIS,
     "if case APIError.decoding = e { return .okunamadi }", "if case APIError.decoding = e { return .offline }"),
    ("M12 404 OFFLINE der", "K4", SERVIS,
     "status == 404 { return .kapali }", "status == 404 { return .offline }"),
    ("M13 örnek kayıt tarihi", "K4", KART,
     "Text(verbatim: SKKesimMetni.gun(k.cutoffAt))", 'Text(verbatim: k.cutoffAt.isEmpty ? "2026-09-18" : SKKesimMetni.gun(k.cutoffAt))'),
    ("M14 TR kesim satırı = tahta", "K5", TR_LOC,
     '"sk.kesimKayit.yok" = "henüz kesim yok";', '"sk.kesimKayit.yok" = "henüz tahta kesimi yok";'),
    ("M15 TR anahtar eksik", "K5", TR_LOC,
     '"sk.kesimKayit.enIyi" = "EN İYİ SIRA";\n', ""),
    ("M16 kulvar adı eksik", "K5", EN_LOC,
     '"sk.kesimKayit.kulvar.monthlyAccount" = "Monthly · account %";\n', ""),
    ("M17 iOS doğumlu damgası silinir", "K5", TR_LOC,
     "   iOS doğumlu · Server i18n kataloğunda karşılığı YOK (ayna FAZLA raporlar, silmez) ·\n   söz kaynağı web `src/i18n/tr/` boards.json",
     "   Server i18n kataloğunda karşılığı YOK (ayna FAZLA raporlar, silmez) ·\n   söz kaynağı web `src/i18n/tr/` boards.json"),
    ("M18 ölü EN anahtar", "K5", EN_LOC,
     '"sk.kesimKayit.yok" = "no cutoff yet";\n', '"sk.kesimKayit.yok" = "no cutoff yet";\n"sk.kesimKayit.olu" = "x";\n'),
]


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos(sunucu: str | None = None) -> tuple[int, str]:
    env = dict(os.environ)
    if sunucu:
        env["SK_SUNUCU_WORKTREE"] = sunucu
        env.pop("CHW_SERVER", None)
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env)
    return r.returncode, r.stdout


def calis() -> int:
    rc, cikti = kos()
    if rc != 0:
        print("🔴 taban kırmızı — mutasyon anlamsız\n" + cikti)
        return 1
    kotu = 0
    for ad, yasa, yol, eski, yeni in MUTASYONLAR:
        once = sha(yol)
        ham = yol.read_text(encoding="utf-8")
        if ham.count(eski) != 1:
            print(f"⚪ {ad}: çapa bulunamadı ({ham.count(eski)}) — mutasyon kurulamadı")
            kotu += 1
            continue
        try:
            yol.write_text(ham.replace(eski, yeni), encoding="utf-8")
            rc, cikti = kos()
        finally:
            yol.write_text(ham, encoding="utf-8")
        assert sha(yol) == once, f"geri konmadı: {yol}"
        tamam = rc != 0 and f"🔴 {yasa} " in cikti
        print(f"{'🔴 yakalandı' if tamam else '🟢 KAÇTI'} · {ad} ({yasa})")
        kotu += 0 if tamam else 1
    toplam = len(MUTASYONLAR)
    print(f"{toplam - kotu}/{toplam} mutasyon tuttu")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(calis())

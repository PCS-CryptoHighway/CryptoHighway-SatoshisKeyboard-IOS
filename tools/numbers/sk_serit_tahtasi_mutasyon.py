#!/usr/bin/env python3
"""
MUTASYON SINAVI — sk_serit_tahtasi_guard.py (birlesim-6 tur 18, 2026-10-08)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Server ağacına YAZILMAZ: T6 sunucu kökünü değiştirerek
sınanır (`Server-birlesim-7` — Blok 87 `reward` alanından önceki kök).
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
SERVIS = UYG / "SK/Servis/SKKulvarTahtasiServisi.swift"
GORUNUM = UYG / "SK/Ekranlar/SKKulvarTahtasi.swift"
KOK_EKRAN = UYG / "SK/Ekranlar/SKBoardsKoku.swift"
EN_LOC = UYG / "Localization/en.lproj/Localizable.strings"
TR_LOC = UYG / "Localization/tr.lproj/Localizable.strings"
NOBET = Path(__file__).with_name("sk_serit_tahtasi_guard.py")
ESKI_SUNUCU = "Server-birlesim-7"

MUTASYONLAR = [
    ("M1 uç /me'ye kayar", "T1", SERVIS,
     'SKM3Istemci.al("/sk/boards", ', 'SKM3Istemci.al("/sk/boards/me", '),
    ("M2 lane sorgusu düşer", "T1", SERVIS,
     'URLQueryItem(name: "lane", value: $0)', 'URLQueryItem(name: "kulvar", value: $0)'),
    ("M3 DTO reward alanını okumaz", "T2", SERVIS,
     "    let reward: SKKulvarOdulDTO?\n", "    var reward: SKKulvarOdulDTO? { nil }\n"),
    ("M4 KEYS ödülü yerel havuzdan", "T2", SERVIS,
     "if r.key > 0 { return SKKeysBicim.metin(r.key, dil: dil) }",
     "if r.key > 0 { return SKKeysBicim.metin(Int(SKOdul.seritHavuzuKeys), dil: dil) }"),
    ("M5 hücre reward'ı okumaz", "T2", GORUNUM,
     "SKTahtaOdulu.metin(satir.reward, dil: dil)", "SKTahtaOdulu.metin(nil, dil: dil)"),
    ("M6 KEYS String(format:) ile", "T3", SERVIS,
     "if r.key > 0 { return SKKeysBicim.metin(r.key, dil: dil) }",
     'if r.key > 0 { return String(format: "%.2f KEYS", Double(r.key) / 1e8) }'),
    ("M7 sıfır ödül çizilir", "T3", SERVIS,
     "        guard r.h2o > 0 || r.gold > 0 else { return nil }\n", ""),
    ("M8 LANE_NOT_INSTALLED dalı düşer", "T4", SERVIS,
     '            if (e as? APIError)?.backendCode == "LANE_NOT_INSTALLED" { return .kurulmamis }\n', ""),
    ("M9 okunamayan cevap OFFLINE der", "T4", SERVIS,
     "if case APIError.decoding = e { return .okunamadi }", "if case APIError.decoding = e { return .offline }"),
    ("M10 örnek oyuncu adı", "T4", GORUNUM,
     "Text(verbatim: satir.handle)", 'Text(verbatim: satir.handle.isEmpty ? "@amber_block385" : satir.handle)'),
    ("M11 boş liste kendi cümlesine kayar", "T4", GORUNUM,
     'AppLocale.t("sk.m3.durum.bos", value: "EMPTY · NO ENTRIES YET")', 'AppLocale.t("sk.boards.tahtaYok")'),
    ("M12 TR board = pano", "T5", TR_LOC,
     '"sk.boards.tahtaYok" = "SUNUCU BU KULVAR İÇİN TABLO TUTMUYOR";',
     '"sk.boards.tahtaYok" = "SUNUCU BU KULVAR İÇİN PANO TUTMUYOR";'),
    ("M13 TR anahtar eksik", "T5", TR_LOC,
     '"sk.boards.puan" = "%@ puan";\n', ""),
    ("M14 iOS doğumlu damgası silinir", "T5", TR_LOC,
     "   iOS doğumlu · Server i18n", "   Server i18n"),
    ("M15 ölü EN anahtar", "T5", EN_LOC,
     '"sk.boards.puan" = "%@ pts";\n', '"sk.boards.puan" = "%@ pts";\n"sk.boards.olu" = "x";\n'),
    ("M16 tablo kapalı modülde de çizilir", "T7", KOK_EKRAN,
     "case .acik, .bos:", "case .acik, .bos, .kapali, .offline, .soruluyor:"),
    ("M17 kapı yoklaması düşer", "T7", KOK_EKRAN,
     "        .task { await yoklama.yokla() }\n", ""),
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
    # M18 — Server ağacına yazmadan: reward alanından önceki kök.
    if (KOK.parent / ESKI_SUNUCU).is_dir():
        rc, cikti = kos(ESKI_SUNUCU)
        tamam = rc != 0 and "🔴 T6 " in cikti
        print(f"{'🔴 yakalandı' if tamam else '🟢 KAÇTI'} · M18 reward'sız Server kökü {ESKI_SUNUCU} (T6)")
        kotu += 0 if tamam else 1
        toplam = len(MUTASYONLAR) + 1
    else:
        print(f"⚪ M18: {ESKI_SUNUCU} yok — T6 mutasyonu ÖLÇÜLEMEDİ")
        kotu += 1
        toplam = len(MUTASYONLAR) + 1
    print(f"{toplam - kotu}/{toplam} mutasyon tuttu")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(calis())

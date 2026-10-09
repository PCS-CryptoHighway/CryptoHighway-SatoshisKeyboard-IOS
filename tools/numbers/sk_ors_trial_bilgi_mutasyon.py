#!/usr/bin/env python3
"""
MUTASYON SINAVI — sk_ors_trial_bilgi_guard.py (iOS Blok 175, 2026-10-09)

Her mutasyon KENDİ yasasını kırmalıdır; kontrol mutasyonu (yasa None) nöbeti
yeşil bırakmalıdır. Kaynak her mutasyondan sonra baytı baytına geri konur (SHA).
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
TR = UYG / "Localization" / "tr.lproj" / "Localizable.strings"
SECICI = UYG / "SK" / "Ors" / "SKOrsKlavyeSecici.swift"
TARIF = UYG / "SK" / "Ors" / "SKOrsTarif.swift"
TR_SAYFA = UYG / "SK" / "Bilgi" / "icerik-tr" / "forge.icerik.tr.json"
ULASILMAZ = KOK / "tools" / "kaynak-izi" / "ulasilmaz.tsv"
NOBET = Path(__file__).with_name("sk_ors_trial_bilgi_guard.py")

DUGME = '                SKBilgiDugmesi(kimlik: "forge.trial")\n'

MUTASYONLAR = [
    ("M1 ⓘ düğmesi silindi", "T1", SECICI, DUGME, ""),
    ("M2 ⓘ başka sayfa açıyor", "T1", SECICI,
     'SKBilgiDugmesi(kimlik: "forge.trial")', 'SKBilgiDugmesi(kimlik: "forge.master")'),
    ("M3 koşul her zaman doğru", "T2", SECICI,
     "denemeBilgisi: e.keyboards.contains(where: \\.trial))", "denemeBilgisi: true)"),
    ("M4 bayrak MASTER bölümüne de taşındı", "T2", SECICI,
     'bos: AppLocale.t("sk.ors.secici.masteryok", value: "No Master yet."))',
     'bos: AppLocale.t("sk.ors.secici.masteryok", value: "No Master yet."), denemeBilgisi: true)'),
    ("M5 ⓘ koşulun dışına çıktı", "T2", SECICI,
     DUGME + "            }\n", "            }\n" + DUGME),
    ("M6 etiket çıplak TRIAL sabiti", "T3", SECICI,
     'Text(verbatim: AppLocale.t("sk.ors.rozet.trial", value: "TRIAL"))', 'Text(verbatim: "TRIAL")'),
    ("M7 TR rozet sözü kaydı", "T3", TR,
     '"sk.ors.rozet.trial" = "DENEME";', '"sk.ors.rozet.trial" = "TRIAL";'),
    ("M8 TR sayfası anahtarı kayboldu", "T4", TR_SAYFA,
     '"forge.trial":', '"forge.trial.yok":'),
    ("M9 forge.nft bağlandı", "T5", TARIF,
     'SKBilgiDugmesi(kimlik: "forge.copy")', 'SKBilgiDugmesi(kimlik: "forge.nft")'),
    ("M10 ulasilmaz forge.nft satırı düştü", "T5", ULASILMAZ,
     "forge.nft\t", "#forge.nft\t"),
    ("M11 KEYBOARDS bölüm çağrısı gitti", "V1", SECICI,
     'bolum(AppLocale.t("sk.ors.secici.klavyeler"', 'bolumX(AppLocale.t("sk.ors.secici.klavyeler"'),
    ("C1 KONTROL yorumda forge.nft düğmesi", None, TARIF,
     'SKBilgiDugmesi(kimlik: "forge.copy")',
     'SKBilgiDugmesi(kimlik: "forge.copy")  // SKBilgiDugmesi(kimlik: "forge.nft")'),
    ("C2 KONTROL seçicide yorumda TRIAL sabiti", None, SECICI,
     DUGME, DUGME + '                // eski: Text(verbatim: "TRIAL")\n'),
]


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return r.returncode, r.stdout


def calis() -> int:
    rc, _ = kos()
    if rc != 0:
        print("🔴 taban kırmızı — mutasyon anlamsız")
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
        if yasa is None:
            ok = rc == 0
            print(f"{'✅ yeşil kaldı' if ok else '🔴 YANLIŞ KIRMIZI'} · {ad}")
        else:
            ok = rc != 0 and f"   {yasa} " in cikti
            print(f"{'🔴 yakalandı' if ok else '🟢 KAÇTI'} · {ad} ({yasa})")
        kotu += 0 if ok else 1
    rc, _ = kos()
    print(f"{len(MUTASYONLAR) - kotu}/{len(MUTASYONLAR)} · geri alma sonrası nöbet {'✅' if rc == 0 else '🔴'}")
    return 1 if kotu or rc else 0


if __name__ == "__main__":
    sys.exit(calis())


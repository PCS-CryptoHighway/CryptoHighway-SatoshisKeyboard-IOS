#!/usr/bin/env python3
"""
MUTASYON SINAVI — sk_details_sozu_guard.py (iOS Blok 137, 2026-10-09)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Server ağacına YAZILMAZ. Sunucu kökü
`SK_SUNUCU_WORKTREE` ile (nöbetle aynı). Kontroller (K*) yeşil kalmalıdır.
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
from __future__ import annotations

import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
API = UYG / "Service/Core/APIClient.swift"
ORS = UYG / "SK/Ors/SKOrsServisi.swift"
VURUS = UYG / "SK/Ors/SKOrsVurusu.swift"
APPERR = UYG / "Model/AppError.swift"
MAPPER = UYG / "Utils/ErrorMapper.swift"
PAKET = UYG / "SK/Paket/SKPaketServisi.swift"
REFINE = UYG / "ViewModel/RefinementViewModel.swift"
NOBET = Path(__file__).with_name("sk_details_sozu_guard.py")

MUTASYONLAR = [
    ("M1 details yerine kök gövde okunur", "S1", API,
     'return json["details"] as? [String: Any]', "return json"),
    ("M2 dil cihazdan değil hep EN", "S1", API,
     'return AppLocale.code == "tr" ? (tr ?? en) : en', "return en"),
    ("M3 TR okunmaz", "S1", API,
     'let tr = (d["tr"] as? String)', 'let tr = (d["en"] as? String)'),
    ("M4 blocker sınaması düşer", "S2", ORS,
     '(d?["blocker"] as? String) == kod', "true"),
    ("M5 sunucu cümlesi engele bağlanmaz (409)", "S2", ORS,
     "case 409: return .engel(kod, sunucu: sunucu)", "case 409: return .engel(kod)"),
    ("M5b sunucu cümlesi engele bağlanmaz (402)", "S2", ORS,
     'case 402: return .engel(kod.isEmpty ? "NO_FUNDS" : kod, sunucu: sunucu)',
     'case 402: return .engel(kod.isEmpty ? "NO_FUNDS" : kod)'),
    ("M6 engel sunucu cümlesi taşımaz", "S2", ORS,
     "case engel(String, sunucu: SKOrsEngelMetniDTO? = nil)", "case engel(String, sunucu: String? = nil)"),
    ("M7 hata metni yalnız katalog", "S2", ORS,
     "case .engel(let kod, let sunucu): return SKOrsEngelMetni.metin(kod: kod, sunucu: sunucu)",
     "case .engel(let kod, _): return AppLocale.t(SKOrsEngelMetni.anahtar(kod))"),
    ("M8 vuruş ekranı anahtarı kendisi çözer", "S2", VURUS,
     "if let h = hata { return h.metin }", "if let h = hata { return AppLocale.t(h.metinAnahtari) }"),
    ("M9 sunucu sözü katalogdan SONRA", "S3", APPERR,
     """        if let sunucuSozu, !sunucuSozu.isEmpty {
            return sunucuSozu
        }
        let localized = AppLocale.t(key)
        if localized != key {
            return localized
        }
""", """        let localized = AppLocale.t(key)
        if localized != key {
            return localized
        }
        if let sunucuSozu, !sunucuSozu.isEmpty {
            return sunucuSozu
        }
"""),
    ("M10 eşlenen kodda sunucu sözü verilmez", "S3", MAPPER,
     """                        original: apiError,
                        sunucuSozu: apiError.sunucuSozu
                    )""", """                        original: apiError
                    )"""),
    ("M11 aktarım yedek eşlemesi düşer", "S3", MAPPER,
     '            "SK_ITEM_NOT_TRANSFERABLE": (code: .conflict, key: "errors.sk.notTransferable"),\n', ""),
    ("M12 forge tüketicisi details okumaz", "S4", ORS,
     "let d = api.backendDetails", "let d: [String: Any]? = nil"),
    ("M13 paket tüketicisi TR okumaz", "S4", PAKET,
     'tr: d?["tr"] as? String)', "tr: nil)"),
    ("M14 legend claim iOS'ta çağrılır, beyan yok", "S4", ORS,
     'Endpoint(path: "/sk/forge/strike", method: .POST)',
     'Endpoint(path: "/sk/forge/strike", method: .POST); _ = "/sk/legend/claim"'),
    ("M16 Reforge yedeği sunucu sözünü atlar (425b)", "S4", REFINE,
     """        if let soz = error.sunucuSozu, !soz.isEmpty {
            return soz
        }
""", ""),
    ("M15 bayat yorum geri gelir", "S5", PAKET,
     "Server Blok 125). Gövde `details` taşımazsa TR tablodan.",
     "Server Blok 125). Hata ara katmanı bugün `details`i cevaba yazmıyor."),
]

# Kontroller: yasayı bozmayan değişiklik nöbeti kırmızı yakmamalı.
KONTROLLER = [
    ("K1 yorumda eski çağrı adı geçer", ORS,
     "    /// Oyuncunun okuduğu satır.", "    /// Oyuncunun okuduğu satır (eskisi AppLocale.t(h.metinAnahtari)).\n    ///"),
    ("K2 404 KEYBOARD_NOT_FOUND sunucu cümlesisiz kalır", ORS,
     'case 404 where kod == "KEYBOARD_NOT_FOUND": return .engel(kod)',
     'case 404 where kod == "KEYBOARD_NOT_FOUND": return .engel(kod, sunucu: nil)'),
]


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return r.returncode, r.stdout


def uygula(yol: Path, eski: str, yeni: str) -> tuple[int, str] | None:
    once = sha(yol)
    ham = yol.read_text(encoding="utf-8")
    if ham.count(eski) != 1:
        return None
    try:
        yol.write_text(ham.replace(eski, yeni), encoding="utf-8")
        sonuc = kos()
    finally:
        yol.write_text(ham, encoding="utf-8")
    assert sha(yol) == once, f"geri konmadı: {yol}"
    return sonuc


def calis() -> int:
    rc, cikti = kos()
    if rc != 0:
        print("🔴 taban kırmızı — mutasyon anlamsız\n" + cikti)
        return 1
    kotu = 0
    for ad, yasa, yol, eski, yeni in MUTASYONLAR:
        s = uygula(yol, eski, yeni)
        if s is None:
            print(f"⚪ {ad}: çapa bulunamadı — mutasyon kurulamadı")
            kotu += 1
            continue
        tamam = s[0] == 1 and f"🔴 {yasa} " in s[1]
        print(f"{'🔴 yakalandı' if tamam else '🟢 KAÇTI'} · {ad} ({yasa})")
        kotu += 0 if tamam else 1
    for ad, yol, eski, yeni in KONTROLLER:
        s = uygula(yol, eski, yeni)
        if s is None:
            print(f"⚪ {ad}: çapa bulunamadı — kontrol kurulamadı")
            kotu += 1
            continue
        tamam = s[0] == 0
        print(f"{'✅ yeşil kaldı' if tamam else '🔴 YANLIŞ KIRMIZI'} · {ad}")
        kotu += 0 if tamam else 1
    rc, _ = kos()
    top = len(MUTASYONLAR) + len(KONTROLLER)
    print(f"{top - kotu}/{top} tuttu ({len(MUTASYONLAR)} mutasyon + {len(KONTROLLER)} kontrol) · "
          f"geri alma sonrası nöbet {'✅' if rc == 0 else '🔴'}")
    return 1 if kotu or rc else 0


if __name__ == "__main__":
    raise SystemExit(calis())

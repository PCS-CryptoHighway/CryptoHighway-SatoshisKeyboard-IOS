"""
MUTASYON SINAVI — `lfa_rozet_hali_guard.py` (Blok 375, 2026-10-22)

  M1  · rozet hata dalı yeniden `/* silent */`                 → R1 + R2b
  M2  · yuva hata dalı yeniden `/* silent */`                  → R1 + R2b
  M3  · istisnadaki `fetchEquippedItems` sessizliği bırakır     → R1 (istisna BAYAT)
  M4  · oturumsuz kapı söner (rozet)                            → R2a
  M5  · cevap gelince rozet hâli temizlenmez                    → R2c
  M6  · 404 → OFFLINE                                           → R3
  M7  · Firebase oturum hatası → OFFLINE                        → R3
  M8  · hesapIster dalı silinir                                 → R3
  M9  · rozet kartı hâl dalını kaybeder                         → R4
  M10 · EQUIPMENT hâl satırını kaybeder                         → R4
  M11 · THE WAY IN `bilinmeyen` dalını kaybeder (terminal kapısı) → R4
  M12 · rozet kartında hâl satırı yeni EN dize basar            → R5
  KONTROL · hâl satırına yalnız boşluk değişikliği → yeşil (yanlış alarm yok)

Her mutasyon dosyayı GERÇEKTEN değiştirmeli; her koşudan sonra bayt bayt geri konur.
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/lfa_rozet_hali_guard.py"
VM = KOK / "CryptoHighway/ViewModel/LFAViewModel.swift"
ROZET = KOK / "CryptoHighway/NewComponents/Activity/LFABadgeSection.swift"
YUVA = KOK / "CryptoHighway/NewComponents/Activity/LFAEquipmentSection.swift"
SERIT = KOK / "CryptoHighway/Components/KeyNetwork/KeyNetworkSerit.swift"
KORUNAN = [NOBET, VM, ROZET, YUVA, SERIT]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK))
    return r.returncode, (r.stdout + r.stderr)


def degis(p, eski, yeni):
    t = p.read_text(encoding="utf-8")
    assert eski in t, f"çıpa yok ({p.name}): {eski[:60]}"
    p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")


ROZET_HATA = """                if case .failure(let hata) = completion {
                    self?.badgeHali = LFARozetHali.hatadan(hata)
                }"""
YUVA_HATA = """                if case .failure(let hata) = completion {
                    self?.badgeSlotsHali = LFARozetHali.hatadan(hata)
                }"""
SESSIZ = "                if case .failure = completion { /* silent */ }"

MUT = [
    ("M1 rozet sessiz", VM, ROZET_HATA, SESSIZ, "R2b"),
    ("M2 yuva sessiz", VM, YUVA_HATA, SESSIZ, "R2b"),
    ("M3 istisna bayat", VM,
     """                self?.isEquipmentLoading = false
                if case .failure = completion { /* silent */ }""",
     """                self?.isEquipmentLoading = false
                if case .failure = completion { return }""", "BAYAT"),
    ("M4 oturumsuz kapı", VM,
     "        guard !LFARozetHali.oturumsuz else { badgeHali = .hesap; return }\n", "", "R2a"),
    ("M5 hâl temizlenmez", VM,
     "                self?.badgeHali = nil\n", "", "R2c"),
    ("M6 404 offline", VM,
     "status == 404 { return .kapali }", "status == 404 { return .offline }", "R3"),
    ("M7 firebase offline", VM,
     'ns.code == 401 { return .hesap }', 'ns.code == 401 { return .offline }', "R3"),
    ("M8 hesapIster yok", VM,
     "        if SKM3KokSiniflama.hesapIster(e) { return .hesap }\n", "", "R3"),
    ("M9 kart hâl dalı yok", ROZET,
     "            } else if let hal = lfaVM.badgeHali {", "            } else if let hal = Optional(SKM3KokDurumu.offline) {", "R4"),
    ("M10 EQUIPMENT hâl yok", YUVA,
     "            if lfaVM.badgeSlots.isEmpty, let hal = lfaVM.badgeSlotsHali {",
     "            if lfaVM.badgeSlots.isEmpty, let hal = Optional(SKM3KokDurumu.offline) {", "R4"),
    ("M11 THE WAY IN terminal kör", SERIT,
     "        case .terminal: return lfaVM.badgeSlots.isEmpty ? lfaVM.badgeSlotsHali : nil",
     "        case .terminal: return nil", "R4"),
    ("M12 yeni dize", ROZET,
     "                SKYuzeyDurumu(metin: hal.metin)",
     '                SKYuzeyDurumu(metin: lfaVM.badgeHali == nil ? "" : "Badge unavailable")', "R5"),
]


def main():
    yedek = {p: p.read_bytes() for p in KORUNAN}

    def geri():
        for p, b in yedek.items():
            p.write_bytes(b)

    sonuc = []
    try:
        rc, _ = kos()
        print(f"TABAN rc={rc} {'🟢' if rc == 0 else '🔴 taban kırmızı — mutasyon anlamsız'}")
        if rc != 0:
            return 1
        for ad, p, eski, yeni, iz in MUT:
            once = p.read_bytes()
            degis(p, eski, yeni)
            if p.read_bytes() == once:
                print(f"✕ {ad}: KOŞUCU HATASI — dosya değişmedi")
                sonuc.append(False)
                continue
            rc, cikti = kos()
            geri()
            yakaladi = rc != 0 and iz in cikti
            print(f"{'✓' if yakaladi else '✕'} {ad}: rc={rc} iz={iz} {'yakalandı' if yakaladi else 'KAÇTI'}")
            sonuc.append(yakaladi)
        degis(ROZET, "                SKYuzeyDurumu(metin: hal.metin)", "                SKYuzeyDurumu(metin:  hal.metin)")
        rc, _ = kos()
        geri()
        print(f"{'✓' if rc == 0 else '✕'} KONTROL boşluk: rc={rc} {'yeşil kaldı' if rc == 0 else 'YANLIŞ ALARM'}")
        sonuc.append(rc == 0)
    finally:
        geri()
    n = sum(sonuc)
    print(f"{'✅' if all(sonuc) else '🔴'} LFA ROZET HÂLİ MUTASYON {n}/{len(sonuc)}")
    return 0 if all(sonuc) else 1


if __name__ == "__main__":
    raise SystemExit(main())

"""DERLEYİCİ MODÜLÜNÜN MUTASYON SINAVI — ARAÇ YOK ↔ KOD DÜŞTÜ ayrımı.

⚠ Bu bir NÖBET DEĞİLDİR, bir SINAVDIR: keşif deseni (main çağrısının
  doğrudan çıkış olarak sarılması) kasten taşınmaz, yoksa `nobetler.sh`
  bunu nöbet sanar.

Sınadığı iddia: `teshis()` aracın yokluğunu KODUN kusurundan ayırır, ve
`derleyici_hazir_mi()` aracın VARLIĞINA değil ÇIKTISINA bakar.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))
from tools.ortak.derleyici import ARAC_YOK, KOD_DUSTU, derleyici_hazir_mi, teshis

# (returncode, stderr, beklenen, ne sınıyor)
ORNEKLER = [
    (1, "error: You have not agreed to the Xcode license agreements", ARAC_YOK,
     "2026-09-15'te 4 nöbeti kırmızı yapan gerçek metin"),
    (1, "error: cannot execute tool 'metal' due to missing Metal Toolchain", ARAC_YOK,
     "Xcode 27'nin ayırdığı Metal araç zinciri"),
    (1, "xcrun: error: unable to find utility \"swiftc\"", ARAC_YOK,
     "araç hiç yok"),
    (1, "xcode-select: error: tool 'xcodebuild' requires Xcode", ARAC_YOK,
     "CLT var, Xcode yok"),
    (127, "", ARAC_YOK,
     "kabuk 'komut bulunamadı' dedi — metin bile yok"),
    (126, "permission denied", ARAC_YOK,
     "çalıştırılamıyor"),
    (1, "xcrun: error: missing DEVELOPER_DIR path: /tmp/yok", ARAC_YOK,
     "sahte DEVELOPER_DIR — 2026-09-15 mutasyonunda canlı görüldü"),
    (1, "unable to find utility: [Errno 2] No such file or directory: '/tmp/yok'", ARAC_YOK,
     "derleyici ikilisi hiç yok (FileNotFoundError yolu)"),
    (1, "Fikstur.swift:12:5: error: cannot find 'kapiAc' in scope", KOD_DUSTU,
     "GERÇEK kod kusuru — araç sağlam"),
    (1, "error: type 'RDLTus' has no member 'dorduncul'", KOD_DUSTU,
     "gerçek kusur: olmayan üye"),
    (1, "Fikstur.swift:3:1: error: expected '}'", KOD_DUSTU,
     "gerçek kusur: sözdizimi"),
]


def main() -> int:
    print("── DERLEYİCİ TEŞHİSİ — mutasyon sınavı")
    hata = 0
    for rc, err, beklenen, ne in ORNEKLER:
        c = teshis(rc, err)
        ok = c == beklenen
        if not ok:
            hata += 1
        print(f"   {'✓' if ok else '🔴'} {c:<10} (beklenen {beklenen:<10}) · {ne}")

    # KONTROL: sınıflandırma kör olmasın — her iki sınıf da gerçekten çıkmalı
    ciktilar = {teshis(rc, err) for rc, err, _, _ in ORNEKLER}
    if ciktilar != {ARAC_YOK, KOD_DUSTU}:
        print(f"   🔴 VAKUM: sınıflandırıcı yalnız {ciktilar} üretiyor — kör olabilir")
        hata += 1
    else:
        print("   ✓ KONTROL — her iki sınıf da üretiliyor (tek tarafa yapışmıyor)")

    # Gerçek derleyicinin BUGÜNKÜ durumu (iddia değil ölçüm)
    hazir, sebep = derleyici_hazir_mi()
    print(f"\n   ⓘ bu makinede şu an: {'DERLİYOR' if hazir else 'DERLEMİYOR'} — {sebep}")

    if hata:
        print(f"\n🔴 {hata} sapma")
        return 1
    print(f"\n✅ {len(ORNEKLER)}/{len(ORNEKLER)} + kontrol — araç yokluğu kod kusurundan ayrılıyor")
    return 0


_kod = main()
sys.exit(_kod)

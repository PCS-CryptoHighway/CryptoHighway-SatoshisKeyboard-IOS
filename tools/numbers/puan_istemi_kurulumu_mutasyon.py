#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""PUAN İSTEMİ KURULUMU — mutasyon koşusu (2026-09-17 · hüküm 21.290).

  MK1 · AppDelegate'ten `ReviewPrompt.begin()` silinir      → Y1 (kurulum yok)
  MK2 · `guard !started` bozulur                            → Y3 (idempotent değil)
  MK3 · `.achievementCelebrationEnded` post'u silinir        → Y2 (boş kapı)
  KONTROL · yalnız yorum değişir                             → YEŞİL

Nöbetin kendisi bir SATIRI koruyor; o satır silinince dosya sessizce ölüyor.
"Kapı kondu" demek yetmez — kapının ISIRDIĞI gösterilmelidir, yoksa yazılı
ama sınanmayan bir yasa olur (bu oturumda bir mutasyon tam bu yüzden yeşil
kalmıştı).

Yedek DİSKTE (`.orijinal`), SHA karşılaştırmasıyla geri yüklenir. Kaynağı
DEĞİŞTİRİR — `nobetler.sh` ile eşzamanlı koşulmaz.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]  # `tools/numbers/<dosya>` → kök
APPDELEGATE = IOS / "CryptoHighway/AppDelegate.swift"
REVIEWPROMPT = IOS / "CryptoHighway/Utils/ReviewPrompt.swift"
TOREN = IOS / "CryptoHighway/Components/Animations/AchievementCelebrationOverlay.swift"
NOBET = IOS / "tools/numbers/puan_istemi_kurulumu_guard.py"
YEDEK = IOS / "tools/numbers/.mutasyon-puan-istemi"
YEDEK.mkdir(parents=True, exist_ok=True)

HEDEF = {
    APPDELEGATE: YEDEK / "AppDelegate.swift.orijinal",
    REVIEWPROMPT: YEDEK / "ReviewPrompt.swift.orijinal",
    TOREN: YEDEK / "AchievementCelebrationOverlay.swift.orijinal",
}


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def geri() -> None:
    for canli, yedek in HEDEF.items():
        shutil.copyfile(yedek, canli)


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    ilk = (r.stdout + r.stderr).strip().splitlines()
    return r.returncode, (ilk[0][:110] if ilk else "(çıktı yok)")


def degis(p: Path, eski: str, yeni: str) -> None:
    s = p.read_text(encoding="utf-8")
    n = s.count(eski)
    # ÇIPA TEKLİĞİ: 0 ya da >1 eşleşme mutasyonu NİYET EDİLMEYEN yere düşürür
    # ve karne onu "uygulandı" sanır. Belirsiz çıpa kanıt üretemez.
    assert n == 1, "çıpa %s: %d eşleşme (1 bekleniyordu): %r" % (p.name, n, eski[:60])
    p.write_text(s.replace(eski, yeni, 1), encoding="utf-8")


def main() -> int:
    for canli, yedek in HEDEF.items():
        if not canli.is_file():
            print(f"🔴 {canli} yok — mutasyon koşulamaz")
            return 1
        shutil.copyfile(canli, yedek)
    ilk = {c: sha(c) for c in HEDEF}

    kod, ozet = kos()
    print("M0 (temiz)                                       exit=%d  %s" % (kod, ozet))
    if kod != 0:
        print("🔴 M0 yeşil değil — mutasyonlar anlamsız, sınav durduruldu.")
        geri()
        return 1

    sonuc: list[bool] = []

    def adim(ad: str, yasa: str, uygula, bekle_kirmizi: bool = True) -> None:
        geri()
        try:
            uygula()
        except AssertionError as e:
            print("🔴 %-46s ÇIPA TUTMADI — %s" % (ad, e))
            sonuc.append(False)
            geri()
            return
        kod, ozet = kos()
        ok = (kod != 0) if bekle_kirmizi else (kod == 0)
        print("%s %-46s exit=%d (beklenen %s) %s"
              % ("✅" if ok else "🔴", ad, kod, "1" if bekle_kirmizi else "0", yasa))
        print("      %s" % ozet)
        sonuc.append(ok)
        geri()

    adim("MK1 · begin() satırı silinir", "Y1", lambda: degis(
        APPDELEGATE, "        ReviewPrompt.begin()\n", ""))

    adim("MK2 · guard !started bozulur", "Y3", lambda: degis(
        REVIEWPROMPT, "guard !started else { return }", "if false { return }"))

    adim("MK3 · tören post'u silinir", "Y2", lambda: degis(
        TOREN, "NotificationCenter.default.post(name: .achievementCelebrationEnded, object: nil)",
        "_ = 0 // post silindi (mutasyon)"))

    adim("KONTROL · yalnız yorum", "—", lambda: degis(
        APPDELEGATE, "        // 🔴 PUAN İSTEMİ GÖZLEMCİLERİ — TEK SATIR",
        "        // 🔴 PUAN İSTEMİ GÖZLEMCİLERİ — TEK SATIR (kontrol mutasyonu)"),
        bekle_kirmizi=False)

    geri()
    ayni = all(sha(c) == ilk[c] for c in HEDEF)
    print("\nGERİ → üç dosya bire bir: %s" % ayni)
    return 0 if all(sonuc) and ayni else 1


# ⚠ NÖBET KEŞİF DESENİ TEK PARÇA YAZILMAZ (2026-09-17'de bu dosya tam bundan
#   kırmızı yaktı): `tools/nobetler.sh` deseni taşıyan her `tools/**/*.py`yi
#   nöbet sanar ve mutasyon koşucuları KAYNAĞI DEĞİŞTİRDİĞİ için paralel
#   suitte öteki nöbetlerin okuduğu ağacı oyar. Koşucu bunu adıyla reddediyor:
#   "MUTASYON KOŞUSU NÖBET SANILDI". Komşu 113 mutasyon dosyası deseni bu
#   şekilde parçalıyor; kural yorumla değil biçimle korunuyor.
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)

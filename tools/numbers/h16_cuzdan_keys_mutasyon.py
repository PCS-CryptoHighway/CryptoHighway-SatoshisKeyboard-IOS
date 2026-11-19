"""
H16 MUTASYONU — `h16_cuzdan_keys_guard` her yasanın geri alınışını yakalıyor mu?

Kaynağa YAZMAZ: nöbetin okuduğu dosyalar geçici ağaca kopyalanır, mutasyon orada uygulanır, nöbet `SK_H16_KOK` ile
oraya bakar. Beklenen: kontrol yeşil (0), her mutasyon kırmızı (1), yorum mutasyonu (K) yeşil. 2 yakalandı SAYILMAZ.

Koşu: `python3 tools/numbers/h16_cuzdan_keys_mutasyon.py`
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

BURASI = Path(__file__).resolve().parent
NOBET = BURASI / "h16_cuzdan_keys_guard.py"
KAYNAK = BURASI.parents[1] / "CryptoHighway"
sys.path.insert(0, str(BURASI))
from h16_cuzdan_keys_guard import DOSYA  # noqa: E402

MUTASYONLAR = [
    ("M1 KEYS satırı yok (K1)", "sahne", "            SKUyanisCuzdanKeysSatiri()\n", "", 1),
    ("M2 KEYS ACTIVITY altında (K1)", "sahne",
     "            SKUyanisCuzdanKeysSatiri()\n", "            Color.clear.frame(height: 0)\n", 1),
    ("M3 ⓘ kimliği farklı (K1)", "sahne", 'SKBilgiDugmesi(kimlik: "craft.lanes")', 'SKBilgiDugmesi(kimlik: "wallet.keys")', 1),
    ("M4 ham sayı biçimi (K1)", "sahne", "return SKKeysBicim.metin(keyUnits, dil: dil)", 'return "\\(keyUnits) KEYS"', 1),
    ("M5 kapalıda sıfır uydurur (K2)", "sahne", "guard acik == true, let keyUnits else { return nil }",
     "guard let keyUnits else { return SKKeysBicim.metin(0, dil: dil) }", 1),
    ("M6 OFFLINE yerine boş (K2)", "sahne", 'Text(verbatim: miktar ?? SKUyanisMetin.t("uyanis.rozet.cevrimdisi"))',
     'Text(verbatim: miktar ?? "")', 1),
    ("M7 sınıflama ağa düşer (K3)", "servis", "            case .providerAlreadyLinked:\n                return .zatenBagli\n", "", 1),
    ("M8 bağlama hatayı fırlatır (K4)", "servis", "            guard hata == .zatenBagli else { throw hata }", "            throw hata", 1),
    ("M9 soru hakkı okunmaz (K5)", "akis", "{ !bagli && canAsk != false }", "{ !bagli }", 1),
    ("M10 söz web'den sapar (K6)", "tr", '"uyanis.cuzdan.keys.not" = "oyun içi bakiye · KEYS asla satılmaz";',
     '"uyanis.cuzdan.keys.not" = "oyun içi bakiye";', 1),
    ("M11 enYedek sapar (K6)", "metin", '"uyanis.cuzdan.keys.not": "in-game balance · KEYS are never sold",',
     '"uyanis.cuzdan.keys.not": "in-game balance",', 1),
    ("K yorum değişir (yeşil kalmalı)", "sahne",
     "            // M0 `frag.wallet` › KEYS satırı (#95 h16 · web `Wallet.tsx:146`): oyun içi bakiye.\n",
     "            // KEYS satırı.\n", 0),
]


def kos(kok: Path) -> int:
    env = dict(os.environ, SK_H16_KOK=str(kok))
    return subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True).returncode


def main() -> int:
    sonuc: list[bool] = []
    with tempfile.TemporaryDirectory(prefix="sk-h16-mut-") as d:
        kok = Path(d) / "CryptoHighway"
        for rel in DOSYA.values():
            (kok / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(KAYNAK / rel, kok / rel)
        kontrol = kos(kok)
        print(f"kontrol (değişmemiş kopya): çıkış {kontrol} {'✅' if kontrol == 0 else '🔴'}")
        for ad, dosya, eski, yeni, bek in MUTASYONLAR:
            yol = kok / DOSYA[dosya]
            ham = yol.read_text(encoding="utf-8")
            if ham.count(eski) != 1:
                print(f"{ad}: ÇIPA {ham.count(eski)} kez — uygulanamadı 🔴")
                sonuc.append(False)
                continue
            yol.write_text(ham.replace(eski, yeni, 1), encoding="utf-8")
            c = kos(kok)
            yol.write_text(ham, encoding="utf-8")
            print(f"{ad}: çıkış {c} {'✅' if c == bek else '🔴'}")
            sonuc.append(c == bek)
    print(f"MUTASYON {sum(sonuc)}/{len(MUTASYONLAR)} · kontrol {'yeşil' if kontrol == 0 else 'KIRMIZI'}")
    return 0 if kontrol == 0 and all(sonuc) else 1


# Filo bu dosyayı `sys.exit(main())` deseniyle nöbet sanar; mutasyon kaynağı kopyada oyar,
# filoda koşmaz (emsal `tools/numbers/odul_seridi_mutasyon.py`).
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)

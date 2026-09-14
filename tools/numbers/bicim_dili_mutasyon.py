#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — bicim_dili_guard.py

Her mutasyon KENDİ yasasını kırmalıdır. Yeşil kalan bir mutasyon üç şeyden
birini söyler: kural iki yerde yaşıyor · iddia yanlış bloğu eşleştiriyor ·
ya da nöbet o yasayı hiç aramıyor.

⚠ GÖZLENEBİLİRLİK KAPISI: bir mutasyon dosyayı GERÇEKTEN değiştirmediyse bu
bir nöbet kaçırması değil, KOŞUCU HATASIDIR. Sessizce "yeşil" diye
raporlanırsa sınavın kendisi yalan söyler.
⚠ Ve mutasyon YORUMA yazılmaz: nöbet yorumları ayıklar, yoruma yazılan sahte
ihlal görünmez ve sınav nöbeti haksız yere suçlar (bu ders 21.195 turunda
alındı).
"""
import hashlib
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
NOBET = Path(__file__).with_name("bicim_dili_guard.py")
TABAN = Path(__file__).with_name("bicim_dili_taban.txt")

TIER = KAYNAK / "Model/ItemTier.swift"
EQUIP = KAYNAK / "Components/LFAGame/LFAItemEquipSection.swift"
OYUN = KAYNAK / "View/Main/Game/LFAGame.swift"
SKOR = KAYNAK / "Components/LFAGame/LFAScoreView.swift"
FOOT = KAYNAK / "Components/Footing/FootingSerit.swift"

MUTASYONLAR = [
    ("M1 hata rengi kademeye döndü", "B1", TIER,
     "        case .primalAncient: return Color.brandRed\n        }\n    }\n\n    var frameBorderColor",
     "        case .primalAncient: return Color.statusAlarm\n        }\n    }\n\n    var frameBorderColor"),

    ("M2 kademe rengi oyun yazısına", "B2", OYUN,
     '                    Text("PARAGON \\(slot.paragon)")\n'
     '                        .font(.inter(normalize(11), weight: .bold))\n'
     '                        .foregroundStyle(.colorTextDark.opacity(0.55))',
     '                    Text("PARAGON \\(slot.paragon)")\n'
     '                        .font(.inter(normalize(11), weight: .bold))\n'
     '                        .foregroundStyle(Color(hex: slot.frameColor))'),

    ("M3 yuva tavanı aşıldı", "B2", EQUIP,
     "                        Text(item.name)\n"
     "                            .font(.inter(normalize(11), weight: .semibold))\n"
     "                            .foregroundStyle(.colorTextDark)",
     "                        Text(item.name)\n"
     "                            .font(.inter(normalize(11), weight: .semibold))\n"
     "                            .foregroundStyle(item.tierInfo.tier.nameColor)"),

    ("M4 altın dolu buton geri geldi", "B3", FOOT,
     "                    Text(FootingMetin.t(\"footing.write\"))\n"
     "                        .rdlTus(.ikincil)\n"
     "                }\n"
     "                .buttonStyle(LFAPressStyle())\n"
     "            }\n"
     "            Spacer(minLength: 0)",
     "                    Text(FootingMetin.t(\"footing.write\"))\n"
     "                        .rdlYazi(.eylem)\n"
     "                        .frame(minHeight: 44)\n"
     "                        .background(Capsule().fill(Color.brandGold))\n"
     "                }\n"
     "                .buttonStyle(LFAPressStyle())\n"
     "            }\n"
     "            Spacer(minLength: 0)"),

    ("M5 bileşen parametresini yalanladı", "B4", SKOR,
     ".stroke(vurgu, lineWidth: normalize(0.5))",
     ".stroke(.lfaFirstBlue, lineWidth: normalize(0.5))"),

    ("M6 tarama daraltıldı", "V1", NOBET,
     'KAYNAK = KOK / "CryptoHighway"',
     'KAYNAK = KOK / "CryptoHighway/Components"'),

    ("M7 kademe merdiveni söküldü", "V2", NOBET,
     "TIER_SATIR_TABANI = 100",
     "TIER_SATIR_TABANI = 100000"),

    ("M8 desen körleşti", "V2", NOBET,
     'TIER = KAYNAK / "Model/ItemTier.swift"',
     'TIER = KAYNAK / "Model/OLMAYAN_DOSYA.swift"'),
]


def sağlama(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()[:12] if p.exists() else "YOK"


def koş():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return r.returncode, (r.stdout + r.stderr).strip()


def main() -> int:
    kasa = Path(tempfile.mkdtemp(prefix="bicim-mutasyon-"))
    taban_yedek = TABAN.read_text(encoding="utf-8") if TABAN.exists() else None
    satirlar = []

    kod, cikti = koş()
    if kod != 0:
        print("🔴 M0 ZATEN KIRMIZI — mutasyon sınavı anlamsız.\n" + cikti)
        return 1
    satirlar.append("M0  temiz ağaç                        → 🟢 yeşil (beklenen)")

    gecen = 0
    for ad, yasa, dosya, eski, yeni in MUTASYONLAR:
        yedek = kasa / (dosya.name + "." + ad.split()[0])
        shutil.copy2(dosya, yedek)
        once = sağlama(dosya)

        t = dosya.read_text(encoding="utf-8")
        if eski not in t:
            satirlar.append(f"{ad:37s} ⚠ ÇAPA ÇÜRÜDÜ — uygulanamadı ({yasa})")
            shutil.copy2(yedek, dosya)
            continue
        dosya.write_text(t.replace(eski, yeni, 1), encoding="utf-8")

        if sağlama(dosya) == once:
            satirlar.append(f"{ad:37s} ⚠ DOSYA DEĞİŞMEDİ — koşucu hatası ({yasa})")
            shutil.copy2(yedek, dosya)
            continue

        kod, cikti = koş()
        shutil.copy2(yedek, dosya)
        if taban_yedek is not None:
            TABAN.write_text(taban_yedek, encoding="utf-8")

        if kod != 0:
            ilk = next((s for s in cikti.splitlines() if s.startswith("🔴")), "")
            satirlar.append(f"{ad:37s} → 🔴 {yasa}  {ilk[:56]}")
            gecen += 1
        else:
            satirlar.append(f"{ad:37s} → 🟢 YEŞİL KALDI — {yasa} KÖRlük!")

    # ── KONTROLLER ───────────────────────────────────────────────────────
    kod, _ = koş()
    satirlar.append(f"K1  geri yükleme sonrası             → {'🟢 yeşil' if kod == 0 else '🔴 KIRMIZI — ağaç bozuk!'}")

    yedek = kasa / "K2.swift"
    shutil.copy2(SKOR, yedek)
    SKOR.write_text(SKOR.read_text(encoding="utf-8") + "\n// zararsız yorum\n", encoding="utf-8")
    kod, _ = koş()
    shutil.copy2(yedek, SKOR)
    satirlar.append(f"K2  zararsız yorum                   → {'🟢 yeşil (doğru)' if kod == 0 else '🔴 yanlış alarm'}")

    # K3 — YORUMA yazılan sahte ihlal GÖRÜNMEMELİ (nöbet yorumu ayıklar).
    yedek = kasa / "K3.swift"
    shutil.copy2(OYUN, yedek)
    OYUN.write_text(
        OYUN.read_text(encoding="utf-8")
        + "\n// sahte: .foregroundStyle(item.tierInfo.tier.nameColor)\n",
        encoding="utf-8")
    kod, _ = koş()
    shutil.copy2(yedek, OYUN)
    satirlar.append(f"K3  yoruma yazılan sahte ihlal       → {'🟢 görünmedi (doğru)' if kod == 0 else '🔴 yorumu kod sandı'}")

    kod, son = koş()
    satirlar.append(f"K4  kapanış ölçümü                   → {'🟢' if kod == 0 else '🔴'} {son.splitlines()[0] if son else ''}")

    print("═══ MUTASYON KARNESİ — bicim_dili_guard ═══\n")
    print("\n".join(satirlar))
    print(f"\n{gecen}/{len(MUTASYONLAR)} mutasyon kendi yasasını kırdı.")
    shutil.rmtree(kasa, ignore_errors=True)
    return 0 if gecen == len(MUTASYONLAR) else 1


_kod = main()
sys.exit(_kod)

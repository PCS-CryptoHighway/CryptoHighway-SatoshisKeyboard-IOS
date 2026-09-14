#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — hareket_dili_guard.py

Her mutasyon KENDİ yasasını kırmalıdır. Yeşil kalan bir mutasyon üç şeyden
birini söyler: kural iki yerde yaşıyor · iddia yanlış bloğu eşleştiriyor ·
ya da nöbet o yasayı hiç aramıyor.

GÖZLENEBİLİRLİK KAPISI: bir mutasyon dosyayı GERÇEKTEN değiştirmediyse bu
bir nöbet kaçırması değil, KOŞUCU HATASIDIR — ve sessizce "yeşil" diye
raporlanırsa sınavın kendisi yalan söyler. Her adım önce/sonra sağlamasıyla
doğrulanır.
"""
import hashlib
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
NOBET = Path(__file__).with_name("hareket_dili_guard.py")
TABAN = Path(__file__).with_name("hareket_dili_taban.txt")

VM = KAYNAK / "ViewModel/LFAViewModel.swift"
TOREN = KAYNAK / "Components/Common/TorenVurusu.swift"
EQUIP = KAYNAK / "Components/LFAGame/LFAItemEquipSection.swift"

# (ad, yasa, dosya, eski, yeni)  — `yeni is None` ⇒ dosyayı sil
MUTASYONLAR = [
    ("M1 ham hareket eklendi", "H1", EQUIP,
     "        .buttonStyle(ScaleButtonStyle())",
     "        .buttonStyle(ScaleButtonStyle())\n        .onAppear { withAnimation(.easeOut(duration: 0.33)) { } }"),

    ("M2 yeni süre harfi", "H2", EQUIP,
     "                .tracking(1.5)",
     "                .tracking(1.5)\n                .animation(.easeInOut(duration: 0.37), value: vardi)"),

    ("M3 elle ikinci vuruş", "H3", EQUIP,
     "        .onAppear {\n            lfaVM.fetchEquippedItems()",
     "        .onAppear {\n            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {\n                withAnimation(RDLMotion.state) { }\n            }\n            lfaVM.fetchEquippedItems()"),

    # ⚠ İLK DENEMESİ YEŞİL KALDI ve suç NÖBETTE DEĞİLDİ: mutasyon sahte
    #   süreyi YORUM satırına yazıyordu, nöbet ise yorumları ayıklıyor
    #   ([[feedback_yorum_kodu_taklit_eder]]). Yani nöbet doğru davrandı,
    #   SINAV yanlış soruyordu. Artık gerçek koda yazılıyor: 0.3 zaten
    #   yaşıyor, 0.30 onun ikinci yazımıdır — H4 tek başına yanar
    #   (küme büyümediği için H2 susar).
    ("M4 aynı süre iki yazım", "H4", EQUIP,
     "                        value: vardi\n                    )",
     "                        value: vardi\n                    )\n                    .animation(.easeInOut(duration: 0.30), value: vardi)"),

    ("M5 kuşanma titreşimi söküldü", "H5", VM,
     "                HapticManager.fire(.success)\n                self?.kusanmaDamgala(slot: slot)",
     "                self?.kusanmaDamgala(slot: slot)"),

    ("M6 çıkarma sesi söküldü", "H5", VM,
     "                SFXManager.shared.playEnhanced(ActionSound.unequip)\n                HapticManager.fire(.rigid)",
     "                HapticManager.fire(.rigid)"),

    ("M7 çıkarma damgası söküldü", "H5", VM,
     "                HapticManager.fire(.rigid)\n                self?.kusanmaDamgala(slot: slot)",
     "                HapticManager.fire(.rigid)"),

    ("M8 tören süresi elle yazıldı", "H6", TOREN,
     "CubicKeyframe(1.04, duration: RDLMotion.vurusCarpma)",
     "CubicKeyframe(1.04, duration: 0.08)"),

    ("M9 tören dosyası silindi", "H6", TOREN, None, None),

    ("M10 tarama daraltıldı", "V1", NOBET,
     'KAYNAK = KOK / "CryptoHighway"',
     'KAYNAK = KOK / "CryptoHighway/Components"'),

    ("M11 kanon deseni körleşti", "V2", NOBET,
     'KANON = re.compile(r"RDLMotion\\.|\\bhonest\\(|\\bakici\\(")',
     'KANON = re.compile(r"ZZZ_OLMAYAN_DESEN")'),
]


def sağlama(p: Path) -> str:
    if not p.exists():
        return "YOK"
    return hashlib.sha256(p.read_bytes()).hexdigest()[:12]


def koş() -> int:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return r.returncode, (r.stdout + r.stderr).strip()


def main() -> int:
    kasa = Path(tempfile.mkdtemp(prefix="hareket-mutasyon-"))
    taban_yedek = TABAN.read_text(encoding="utf-8") if TABAN.exists() else None
    satirlar = []

    kod, cikti = koş()
    if kod != 0:
        print("🔴 M0 ZATEN KIRMIZI — mutasyon sınavı anlamsız.\n" + cikti)
        return 1
    satirlar.append("M0  temiz ağaç                     → 🟢 yeşil (beklenen)")

    gecen = 0
    for ad, yasa, dosya, eski, yeni in MUTASYONLAR:
        yedek = kasa / (dosya.name + "." + ad.split()[0])
        shutil.copy2(dosya, yedek)
        once = sağlama(dosya)

        if eski is None:
            dosya.unlink()
        else:
            t = dosya.read_text(encoding="utf-8")
            if eski not in t:
                satirlar.append(f"{ad:34s} ⚠ ÇAPA ÇÜRÜDÜ — mutasyon uygulanamadı ({yasa})")
                shutil.copy2(yedek, dosya)
                continue
            dosya.write_text(t.replace(eski, yeni, 1), encoding="utf-8")

        sonra = sağlama(dosya)
        if once == sonra:
            # GÖZLENEBİLİRLİK: mutasyon dosyayı değiştirmediyse bu bir
            # koşucu hatasıdır, nöbet kaçırması DEĞİL.
            satirlar.append(f"{ad:34s} ⚠ DOSYA DEĞİŞMEDİ — koşucu hatası ({yasa})")
            shutil.copy2(yedek, dosya)
            continue

        kod, cikti = koş()
        shutil.copy2(yedek, dosya)
        if taban_yedek is not None:
            TABAN.write_text(taban_yedek, encoding="utf-8")

        if kod != 0:
            ilk = next((s for s in cikti.splitlines() if s.startswith("🔴")), "")
            satirlar.append(f"{ad:34s} → 🔴 {yasa} kırıldı  {ilk[:60]}")
            gecen += 1
        else:
            satirlar.append(f"{ad:34s} → 🟢 YEŞİL KALDI — {yasa} KÖRlük!")

    # ── KONTROLLER ───────────────────────────────────────────────────────
    kod, _ = koş()
    satirlar.append(f"K1  geri yükleme sonrası          → {'🟢 yeşil' if kod == 0 else '🔴 KIRMIZI — ağaç bozuk!'}")

    # K2 — zararsız değişiklik nöbeti kızdırmamalı (nöbet 'her değişikliğe'
    #      değil, YASAYA tepki veriyor mu?)
    yedek = kasa / "K2.swift"
    shutil.copy2(TOREN, yedek)
    TOREN.write_text(TOREN.read_text(encoding="utf-8") + "\n// zararsız yorum\n", encoding="utf-8")
    kod, _ = koş()
    shutil.copy2(yedek, TOREN)
    satirlar.append(f"K2  zararsız yorum                → {'🟢 yeşil (doğru)' if kod == 0 else '🔴 yanlış alarm'}")

    # K3 — mandal DÜŞERSE kapı yeşil kalmalı (mandal 'sıfır' değil 'taban')
    satirlar.append("K3  mandal anlamı                 → 'N'den kötü değil' (sıfır DEĞİL) — tasarım gereği")

    kod, son = koş()
    satirlar.append(f"K4  kapanış ölçümü                → {'🟢' if kod == 0 else '🔴'} {son.splitlines()[0] if son else ''}")

    karne = "\n".join(satirlar)
    print("═══ MUTASYON KARNESİ — hareket_dili_guard ═══\n")
    print(karne)
    print(f"\n{gecen}/{len(MUTASYONLAR)} mutasyon kendi yasasını kırdı.")
    shutil.rmtree(kasa, ignore_errors=True)
    return 0 if gecen == len(MUTASYONLAR) else 1


_kod = main()
sys.exit(_kod)

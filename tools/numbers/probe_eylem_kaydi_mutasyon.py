#!/usr/bin/env python3
"""EYLEM KAYDI NÖBETİ · MUTASYON SINAVI (2026-09-18 · 21.298)

Nöbet (`probe_eylem_kaydi_guard.py`) tek düğmeden ÜÇ kayda genişletildi. Yeşil
vermesi, yeni kayıtlarda da ISIRDIĞINI kanıtlamaz — bu sınav onu sorar.

  M1  paket kaydının `etkin:` koşulu düğmeden AYRIŞIR  → Y3 kırmızı olmalı
      (kapalı düğme kayda girer ⇒ oyuncunun görmediği hâlden sahte KOF)
  M2  abonelik kaydına ödeme akışı KOPYALANIR (Task)   → Y2 kırmızı olmalı
  M3  bir kayıt SİLİNİR                                → Y6 vakum olmalı
  KONTROL  yalnız yorum değişir                        → yeşil KALMALI

⚠ Kaynağı YERİNDE bozar; ÖNCE yedekler, her koşumda geri koyar. Derleme ya da
  simülatör koşumu sürerken çalıştırılmaz (bozuk dosyayı derleyebilir).

Koşum:  python3 tools/numbers/probe_eylem_kaydi_mutasyon.py
Karne:  tools/numbers/probe-eylem-kaydi-mutasyon-karnesi.txt
"""
import shutil
import subprocess
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
HEDEF = KOK / "CryptoHighway/View/Main/Purchase/PurchaseScreen.swift"
NOBET = KOK / "tools/numbers/probe_eylem_kaydi_guard.py"
KARNE = Path(__file__).resolve().parent / "probe-eylem-kaydi-mutasyon-karnesi.txt"

# (ad, beklenen çıkış kodu kümesi, eski, yeni)
MUTASYONLAR = [
    (
        "M1 · PARİTE AYRIŞIR: paket kaydı `packOwned`ı unutsun",
        {1},
        '.probeEylem("purchase.pack." + pack.key, etkin: !(purchasingPackKey != nil || packOwned)) {',
        '.probeEylem("purchase.pack." + pack.key, etkin: !(purchasingPackKey != nil)) {',
    ),
    (
        "M2 · KOPYA: abonelik kaydına asenkron akış yazılsın",
        {1},
        # ⚠ Çapa kaydın KENDİ satırına bağlı: "haptic + onSubscribe + }" üçlüsü
        #   asıl düğmenin eyleminde de geçiyor; ilk koşumda 2 eşleşme verdi ve
        #   koşucu uygulamayı reddetti (belirsiz çapa sessizce yanlış yeri bozmaz).
        '.probeEylem("purchase.sub." + tier, etkin: !(isActive || isPurchaseBlocked)) {\n                hapticFeedback()',
        '.probeEylem("purchase.sub." + tier, etkin: !(isActive || isPurchaseBlocked)) {\n                Task { await Task.yield() }',
    ),
    (
        "M3 · KAYIT KAYBI: paket kaydı silinsin",
        {2},
        '            .probeEylem("purchase.pack." + pack.key, etkin: !(purchasingPackKey != nil || packOwned)) {\n                buyDynamicPack(pack)\n            }',
        "",
    ),
    (
        "KONTROL · yalnız yorum (yeşil KALMALI)",
        {0},
        "// ÖLÇÜM KAYDI (DEBUG-only, 21.298) — `-probeAction purchase.pack.<key>`.",
        "// ÖLÇÜM KAYDI (DEBUG-only, 21.298, kontrol) — `-probeAction purchase.pack.<key>`.",
    ),
]


def kos() -> tuple[int, str]:
    r = subprocess.run(["python3", str(NOBET)], cwd=KOK, capture_output=True, text=True)
    son = (r.stdout + r.stderr).strip().splitlines()
    return r.returncode, (son[0] if son else "ÇIKTI YOK")


def main() -> int:
    yedek = HEDEF.with_suffix(".swift.MUTASYON_YEDEK")
    shutil.copy2(HEDEF, yedek)
    satirlar = []
    basarisiz = 0
    try:
        kod, ozet = kos()
        satirlar.append(f"M0 · dokunulmamış ağaç → çıkış {kod}  ({ozet})")
        print(satirlar[-1])
        if kod != 0:
            satirlar.append("🔴 M0 YEŞİL DEĞİL — sınav durduruldu.")
            print(satirlar[-1])
            return 1
        for ad, beklenen, eski, yeni in MUTASYONLAR:
            metin = yedek.read_text(encoding="utf-8")
            if metin.count(eski) != 1:
                satirlar.append(f"{ad}\n    🔴 ÇAPA TUTMADI ({metin.count(eski)} eşleşme) — UYGULANMADI")
                print(satirlar[-1])
                basarisiz += 1
                continue
            HEDEF.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            kod, ozet = kos()
            ok = kod in beklenen
            basarisiz += 0 if ok else 1
            satirlar.append(f"{ad}\n    {'✓' if ok else '🔴'} çıkış {kod} (beklenen {sorted(beklenen)}) — {ozet}")
            print(satirlar[-1])
    finally:
        shutil.copy2(yedek, HEDEF)
        yedek.unlink()

    KARNE.write_text(
        "EYLEM KAYDI NÖBETİ · MUTASYON KARNESİ (2026-09-18 · 21.298)\n"
        f"hedef: {HEDEF.relative_to(KOK)}\nnöbet: {NOBET.relative_to(KOK)}\n\n"
        + "\n".join(satirlar) + "\n",
        encoding="utf-8",
    )
    print(f"\n{'✓' if basarisiz == 0 else '🔴'} karne → {KARNE.relative_to(KOK)}")
    return 0 if basarisiz == 0 else 1


if __name__ == "__main__":
    _kod = main()
    raise SystemExit(_kod)

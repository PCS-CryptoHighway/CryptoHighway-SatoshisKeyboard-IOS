#!/usr/bin/env python3
"""
TEK ATIŞ HESAP NÖBETİ — geç gelen veri, kazanılmışı kilitli gösteremez.

═══ NİYE VAR ════════════════════════════════════════════════════════════════
Bir yüzey, İKİ ayrı ASENKRON kaynaktan (`userVM` + `signalVM`) türetilmiş bir
durum hesaplıyorsa, o hesabı YALNIZ `onAppear`da koşmak bir kusurdur: hangi
kaynağın ne zaman geleceği garanti değildir. Geç gelen kaynak için hesap BİR
DAHA koşmaz ve ekran, oyuncunun KAZANDIĞI şeyi kilitli gösterir.

ÖLÇÜLEN (2026-09-13, `karne/probe/achievements.png`):
    661 zinciri ve 23 günlük rekoru olan hesapta ZİNCİR ve SERİ rozetlerinin
    HEPSİ kilitliydi — 9/22. Tetikler eklenince 16/22. YEDİ kazanılmış rozet
    görünmüyordu.
    İmza temizdi: açılan dokuz rozetin dokuzu da `userVM`den, kilitli
    kalanların hepsi `signalVM`den besleniyordu.

⚠ KUSUR İKİNCİ KEZ ÇIKTI. Aynı şey profildeki ÖZET KARTINDA build 206'da
  bulunmuş ve kapatılmıştı (`AchievementsTeaserCard`: *"async veri gelince
  yeniden hesapla (soğuk açılışta sayaç 0 kalmasın)"*). Kapatılan kusur
  İKİZİNDE yaşadı ve ikizi, oyuncunun rozetlerine BAKTIĞI asıl ekrandı.
  [[feedback_ikiz_ekran]] · [[feedback_hatirlamak_mekanizma_degil]]

═══ NE YAPAR ════════════════════════════════════════════════════════════════
YASA-1 · İKİ KAYNAKLI HESAP TETİKSİZ OLAMAZ: `userVM:` VE `signalVM:`
         argümanlarını birlikte alan bir çağrı geçen her dosyada en az bir
         `.onChange(of:` bulunmalı. Yoksa hesap tek atıştır.

YASA-2 · VAKUM: çağrı hiç bulunamazsa tarama KÖR sayılır — sembol yeniden
         adlandırılmışsa nöbet "temiz" değil kördür. [[feedback_vakum_basari]]

Yorumlar sökülür ([[feedback_yorum_kodu_taklit_eder]]).
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from ortak.kaynak import yorumsuz  # noqa: E402

KOK = Path(__file__).resolve().parents[2] / "CryptoHighway"

# İki asenkron kaynaktan türeyen hesap çağrısı — argüman etiketleri çapa.
IKI_KAYNAKLI = re.compile(r"\buserVM:\s*userVM\s*,\s*signalVM:\s*signalVM\b")
TETIK = re.compile(r"\.onChange\(of:")

# Bu kuralın konusu GÖRÜNÜM dosyalarıdır; hesabın kendi TANIMI (`func
# recompute(userVM:signalVM:)`) tetik taşımaz ve taşımamalıdır.
TANIM = re.compile(r"\bfunc\s+\w+\s*\([^)]*userVM\s*:")


def main() -> int:
    ihlal: list[str] = []
    dosya = 0
    capa = 0

    for yol in sorted(KOK.rglob("*.swift")):
        try:
            ham = yol.read_text(encoding="utf-8")
        except OSError:
            continue
        dosya += 1
        kod = yorumsuz(ham)
        if not IKI_KAYNAKLI.search(kod):
            continue
        bagil = str(yol.relative_to(KOK.parent))
        sayi = len(IKI_KAYNAKLI.findall(kod))
        capa += sayi

        # Yalnız tanımı taşıyan dosya (ViewModel) kuralın konusu değildir.
        if TANIM.search(kod) and not TETIK.search(kod):
            cagri_disi = sayi <= 1
            if cagri_disi:
                continue

        if not TETIK.search(kod):
            ihlal.append(
                f"Y1 · {bagil} — iki kaynaklı hesap {sayi} kez çağrılıyor ama "
                f"dosyada HİÇ `.onChange(of:` yok: geç gelen veri için hesap "
                f"bir daha koşmaz, kazanılmış olan kilitli görünür")

    EN_AZ_DOSYA, EN_AZ_CAPA = 400, 4
    if dosya < EN_AZ_DOSYA or capa < EN_AZ_CAPA:
        print(f"🔴 Y2 · VAKUM: {dosya} dosya / {capa} iki-kaynaklı çağrı görüldü "
              f"(en az {EN_AZ_DOSYA} / {EN_AZ_CAPA}). Tarama KÖR — yeşil sayılmaz.")
        return 1

    if ihlal:
        print(f"🔴 TEK ATIŞ HESAP — {len(ihlal)} ihlal:")
        for i in ihlal:
            print("   " + i)
        return 1

    print(f"✅ tek atış hesap yok — {dosya} dosya · {capa} iki-kaynaklı çağrı, "
          f"hepsi tetikli")
    return 0


sys.exit(main())

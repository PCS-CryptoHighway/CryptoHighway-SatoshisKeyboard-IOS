#!/usr/bin/env python3
"""EYLEM KAYDI NÖBETİ — `-probeAction` ölçüm hattı dürüst mü (2026-09-18 · 21.297)

`ProbeActions.swift` + `.probeEylem(...)` kof avının BASACAK YERİdir. Bu hat
sessizce bozulursa alet "ölçtüm" demeye devam eder ve YANLIŞ hüküm üretir —
kof avının kendisi kof olur. Bu nöbet o hattın yasalarını metinden sınar.

YASALAR
  Y1  RELEASE'DE YOK        `probeEylem` Release dalında `self` döndürür ve
                            `ProbeActions` gövdesi `#if DEBUG` içindedir.
                            Ölçüm altyapısı yayına SIZAMAZ.
  Y2  KOPYA DEĞİL REFERANS  Kayıt gövdesi üretimin eylemini ÇAĞIRIR
                            (`action()`); gövdeyi yeniden yazan bir kayıt
                            zamanla üretimden ayrışır ve sonda gerçekte
                            olmayanı ölçer.
  Y3  ETKİN PARİTESİ        Kaydın `etkin:` koşulu, düğmenin `disabled`
                            koşuluyla BİREBİR aynı olmalı. Ayrışırsa sonda
                            oyuncunun basamadığı bir düğmeyi tetikler ve
                            "ekran değişmedi ⇒ KOF" der — oyuncunun görmediği
                            bir hâlden çıkarılmış sahte bulgu.
  Y4  İKİ HÂL AYRI          `calistir` bulunamayınca `false` döner ve sonda
                            bunu `TANIMSIZ` diye basar — "eylem hiçbir şey
                            yapmadı" ile "böyle bir ad yok" karışmaz.
  Y5  LİSTELEME VAR         `-probeActionList` kayıtlı adları basar; "bulunamadı"
                            denirken kayıtta NE OLDUĞU görünür (vakum kapısı).

VAKUM: dosyalar bulunamazsa ya da hiç yasa sınanamazsa nöbet YEŞİL DEMEZ.

Koşum: python3 tools/numbers/probe_eylem_kaydi_guard.py
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYIT = KOK / "CryptoHighway/Utils/ProbeActions.swift"
SONDA = KOK / "CryptoHighway/Utils/ProbeGestures.swift"
EKRAN = KOK / "CryptoHighway/View/Main/Purchase/PurchaseScreen.swift"


def oku(p: Path) -> str:
    if not p.exists():
        print(f"🔴 VAKUM: dosya yok → {p.relative_to(KOK)}")
        sys.exit(2)
    return p.read_text(encoding="utf-8")


def main() -> int:
    kayit, sonda, ekran = oku(KAYIT), oku(SONDA), oku(EKRAN)
    kirmizi = []
    sinanan = 0

    # ── Y1 · Release'de yok ────────────────────────────────────────────────
    sinanan += 1
    if "#if DEBUG" not in kayit or "#else" not in kayit:
        kirmizi.append("Y1 · `probeEylem` Release dalı (#else → self) YOK — ölçüm yayına sızar")
    if not re.search(r"#else\s*\n\s*return self", kayit):
        kirmizi.append("Y1 · Release dalı `return self` değil")

    # 🔴 ÖNCE BÖLGEYİ İZOLE ET — İLK KOŞUMDA BU EKSİKTİ (2026-09-18).
    #   Y2'nin çapası `[^)]*` idi ve `etkin: !(...)` içeren çağrıda ilk
    #   parantezde duruyordu; Y3 ise DOSYANIN İLK `disabled`ını (başka bir
    #   bileşenin `isRestoring`i) alıp benimkiyle karşılaştırıyordu. İkisi de
    #   KIRMIZI verdi ama YANLIŞ SEBEPLE — bir nöbetin doğru soruyu yanlış
    #   yere sorması, hiç sormamasından beterdir: bulgu sanılır.
    #   ⇒ Her kaydın KENDİ komşuluğu sınanır: kaydın hemen ÖNCESİNDEKİ en yakın
    #     `.disabled(...)` (≤ 14 satır) o kaydın düğmesinindir. (2026-09-18 ·
    #     21.298: kayıt tek düğmeden üçe genişleyince nöbet de TÜM kayıtlara
    #     genişledi — yalnız ilkini sınayan nöbet, sonrakiler için süstür.)
    satirlar = ekran.splitlines()
    kayitlar = []
    for i, s in enumerate(satirlar):
        if ".probeEylem(" not in s or s.strip().startswith("//"):
            continue
        m = re.search(r"\.probeEylem\((.+?),\s*etkin:\s*!\((.+?)\)\)\s*\{", s)
        # gövde: kapanan `}` satırına kadar
        govde = []
        for t in satirlar[i + 1:i + 8]:
            if t.strip() == "}":
                break
            govde.append(t.strip())
        kapali = None
        for t in reversed(satirlar[max(0, i - 14):i]):
            k = re.search(r"\.disabled\((.+?)\)\s*$", t.strip())
            if k:
                kapali = k.group(1)
                break
        kayitlar.append((i + 1, m, govde, kapali))

    # ── Y6 · KAYIT VAKUMU ─────────────────────────────────────────────────
    #   Kayıt sayısı sessizce düşerse (biri silinir/yeniden adlandırılır) kof
    #   avı o düğmeyi "TANIMSIZ" der ve kimse fark etmez. Taban cırcırdır.
    KAYIT_TABANI = 3
    if len(kayitlar) < KAYIT_TABANI:
        print(f"🔴 VAKUM: PurchaseScreen'de {len(kayitlar)} kayıt (taban {KAYIT_TABANI}) — kayıt kaybı")
        return 2

    # ── Y2 · kopya değil referans (HER kayıt) ──────────────────────────────
    sinanan += 1
    for satir, m, govde, _ in kayitlar:
        metin = " ".join(govde)
        if m is None:
            kirmizi.append(f"Y2 · satır {satir}: `.probeEylem(ad, etkin: !(…)) {{` biçimi okunamadı")
        elif not govde or len(govde) > 3 or "Task" in metin or "await" in metin:
            # Gövde ≤3 satır ve ASENKRON AKIŞ İÇERMEZ: üretimin eylemi ÇAĞRILIR,
            # ödeme akışı kayda KOPYALANMAZ.
            kirmizi.append(f"Y2 · satır {satir}: kayıt gövdesi kopya kokuyor ({len(govde)} satır) — {metin[:60]}")

    # ── Y3 · etkin paritesi (HER kayıt, kendi komşuluğunda) ────────────────
    sinanan += 1
    for satir, m, _, kapali in kayitlar:
        if m is None or kapali is None:
            kirmizi.append(f"Y3 · satır {satir}: `disabled` ya da `etkin:` okunamadı")
            continue
        a = kapali.replace(" ", "")
        b = m.group(2).replace(" ", "")
        if a != b:
            kirmizi.append(f"Y3 · satır {satir}: PARİTE KIRIK — disabled({a}) ≠ etkin(!({b}))")

    # ── Y4 · iki hâl ayrı ──────────────────────────────────────────────────
    sinanan += 1
    if "TANIMSIZ" not in sonda:
        kirmizi.append("Y4 · sonda `TANIMSIZ` hâlini basmıyor — körlük bulguya karışır")
    if not re.search(r"guard let .* = kayit\[ad\] else \{ return false \}", kayit):
        kirmizi.append("Y4 · `calistir` bulunamayanda `false` dönmüyor")

    # ── Y5 · listeleme ─────────────────────────────────────────────────────
    sinanan += 1
    if "-probeActionList" not in sonda or "KAYIT YOK" not in sonda:
        kirmizi.append("Y5 · `-probeActionList` ya da boş-kayıt bildirimi YOK (vakum kapısı)")

    # ── VAKUM ──────────────────────────────────────────────────────────────
    if sinanan < 5:
        print(f"🔴 VAKUM: yalnız {sinanan}/5 yasa sınandı — 'temiz' denemez")
        return 2

    if kirmizi:
        print(f"🔴 EYLEM KAYDI NÖBETİ — {len(kirmizi)} ihlal ({sinanan} yasa sınandı)")
        for k in kirmizi:
            print(f"   · {k}")
        return 1

    print(f"✅ EYLEM KAYDI NÖBETİ TEMİZ — {sinanan}/5 yasa sınandı, ihlal yok")
    return 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""
THE ANTEROOM ② — KISA LİSTE FİKSTÜR MUTASYON KOŞUCUSU (2026-09-10, üçüncü dalga)

⚠ BU BİR NÖBET DEĞİLDİR, KOŞUCUDUR — keşif desenini BİLEREK taşımaz
(`nobetler.sh` kuralı: kaynağı değiştiren betik nöbet değildir; deseni
taşısaydı her süpürmede koşar, 8 çekirdekli paralel süpürmede başka nöbetin
okuduğu ağacı kirletirdi — 2026-09-09/10'da iki kez yaşanmış kusur sınıfı).

⚠ CANLI AĞACA DOKUNULMAZ. Her mutasyon `AnteroomShortlist.swift`in GEÇİCİ bir
kopyası üstünde uygulanır; `anteroom_kisa_liste_guard.py` `--shortlist` ile o
kopyayı derler ve KOŞTURUR. Geri yazma diye bir adım yoktur — başka hatların
aynı anda yazdığı bir ağaçta bu tek güvenli yol.

⚠ DERLENMEYEN MUTASYON KANIT DEĞİLDİR: mutasyon derlenmezse adım BAŞARISIZ
sayılır (kural kırılmadı, dosya bozuldu).
⚠ SIFIRINCI SORU: mutasyon gerçekten uygulandı mı (metin değişti mi)?
Değişmediyse adım `UYGULANMADI`dır ve başarısızdır.
⚠ SONUÇ HER ADIMDA DİSKE YAZILIR — `finally` öldürülen süreçte koşmaz.

Kullanım:  python3 tools/numbers/anteroom_kisa_liste_mutasyon.py
Rapor:     karne/anteroom/kisa-liste-mutasyon-<tarih>.txt
"""
from __future__ import annotations

import sys
import tempfile
from datetime import date
from pathlib import Path

BURASI = Path(__file__).resolve().parent
sys.path.insert(0, str(BURASI))
from anteroom_kisa_liste_guard import SHORTLIST, derle_ve_kos, iddia_say  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
KARNE = KOK / "karne/anteroom"
RAPOR = KARNE / f"kisa-liste-mutasyon-{date.today().isoformat()}.txt"

# (ad, aranan, yerine, kırması beklenen yasa, açıklama)
MUTASYONLAR = [
    (
        "MS1",
        "ItemBlueprint.allCases.filter { $0.motoraBagli }",
        "ItemBlueprint.allCases",
        "MOTOR AYNASI",
        "tür icat edilir — ULTIMATE/ATACK çip olur, olmayan güç yazılır",
    ),
    (
        "MS2",
        ".sorted { kind.computeStat(level: $0.level ?? 0) > kind.computeStat(level: $1.level ?? 0) }",
        ".sorted { kind.computeStat(level: $0.level ?? 0) < kind.computeStat(level: $1.level ?? 0) }",
        "BÜYÜKTEN",
        "sıra tersine döner — en zayıf aday başa gelir",
    ),
    (
        "MS3",
        "guard let kind else { return items }",
        "guard let kind else { return [] }",
        "KİMLİK",
        "nil süzgeç listeyi BOŞALTIR — seçici açılır açılmaz 'eşyan yok' yalanı",
    ),
    (
        "MS4",
        "items.contains { ItemBlueprint.from(itemCode: $0.itemCode) == kind }",
        "true",
        "MEVCUT TÜR",
        "adayı olmayan tür de çip olur — süzgeç boş liste üretebilir",
    ),
    (
        "MS5",
        "            .filter { ItemBlueprint.from(itemCode: $0.itemCode) == kind }\n",
        "",
        "TEK BİRİM",
        "süzgeç süzmez, yalnız sıralar — adet ile çarpan tek sıraya dizilir",
    ),
    (
        "MS6",
        "kind.computeStat(level: $0.level ?? 0) > kind.computeStat(level: $1.level ?? 0)",
        "kind.computeStat(level: $0.level ?? 10) > kind.computeStat(level: $1.level ?? 10)",
        "NİL SEVİYE",
        "bilinmeyen seviye 10 okunur — nil eşya sessizce 'yüksek' olur",
    ),
]

KONTROLLER = [
    (
        "K1",
        "//  THE ANTEROOM ② — THE SHORTLIST süzgeci (2026-09-10).",
        "//  THE ANTEROOM ② — THE SHORTLIST süzgeci (2026-09-10). [kontrol: yorum eki]",
        "yorum değişimi — derlenir, YEŞİL kalmalı",
    ),
    (
        "K2",
        "readableKinds.filter { kind in\n            items.contains { ItemBlueprint.from(itemCode: $0.itemCode) == kind }",
        "readableKinds.filter { tur in\n            items.contains { ItemBlueprint.from(itemCode: $0.itemCode) == tur }",
        "yerel ad değişimi — derlenir, YEŞİL kalmalı",
    ),
]


def yaz(satir: str) -> None:
    with RAPOR.open("a", encoding="utf-8") as f:
        f.write(satir + "\n")
    print(satir)


def golge_ile_kos(metin: str) -> tuple[str, int, str]:
    with tempfile.TemporaryDirectory(prefix="chw-anteroom-golge-") as d:
        golge = Path(d) / "AnteroomShortlist.swift"
        golge.write_text(metin, encoding="utf-8")
        return derle_ve_kos(golge)


def main() -> int:
    KARNE.mkdir(parents=True, exist_ok=True)
    if RAPOR.exists():
        RAPOR.unlink()
    yaz(f"THE ANTEROOM ② — kısa liste fikstür mutasyon sınavı · {date.today().isoformat()}")
    yaz(f"kaynak (SALT-OKUR): {SHORTLIST.relative_to(KOK)}")   # depo-göreli: karne kişisel yol taşımaz
    yaz("her adım GEÇİCİ gölge kopyada; canlı ağaca yazılmaz")
    yaz("=" * 74)

    if not SHORTLIST.is_file():
        yaz(f"🔴 kaynak YOK: {SHORTLIST} — sınav anlamsız")
        return 1
    kaynak = SHORTLIST.read_text(encoding="utf-8")

    asama, rc, cikti = derle_ve_kos(SHORTLIST)
    y, k = iddia_say(cikti)
    yaz(f"M0  taban                                        → {asama} rc={rc} ✓{y} ✕{k}  {'🟢' if asama == 'KOSTU' and rc == 0 and k == 0 else '🔴'}")
    if asama != "KOSTU" or rc != 0 or k:
        yaz("🔴 TABAN KIRMIZI — mutasyon sınavı ANLAMSIZ, durduruldu.")
        for s in cikti.strip().splitlines()[-12:]:
            yaz(f"      | {s}")
        return 1

    basarisiz = 0
    for ad, aranan, yerine, yasa, aciklama in MUTASYONLAR:
        if aranan not in kaynak:
            yaz(f"{ad}  {aciklama[:44]:<44} UYGULANMADI — aranan metin kaynakta YOK ❌")
            basarisiz += 1
            continue
        mutant = kaynak.replace(aranan, yerine, 1)
        if mutant == kaynak:
            yaz(f"{ad}  {aciklama[:44]:<44} UYGULANMADI — metin değişmedi ❌")
            basarisiz += 1
            continue
        asama, rc, cikti = golge_ile_kos(mutant)
        if asama == "DERLENMEDI":
            yaz(f"{ad}  {aciklama[:44]:<44} DERLENMEDİ — kanıt değil ❌")
            for s in cikti.strip().splitlines()[-4:]:
                yaz(f"      | {s}")
            basarisiz += 1
            continue
        y, k = iddia_say(cikti)
        dusenler = [s.strip() for s in cikti.splitlines() if s.startswith("  ✕ ")]
        yasayi_kirdi = any(yasa in s for s in dusenler)
        tuttu = (k > 0) and yasayi_kirdi
        if not tuttu:
            basarisiz += 1
        yaz(f"{ad}  {aciklama[:44]:<44} beklenen={yasa:<13} ✓{y} ✕{k}  {'✅' if tuttu else '❌'}")
        for s in dusenler[:3]:
            yaz(f"      | {s}")
        if k > 0 and not yasayi_kirdi:
            yaz(f"      | ⚠ KIRMIZI ama '{yasa}' DEĞİL — mutasyon YANLIŞ yasayı kırdı")

    for ad, aranan, yerine, aciklama in KONTROLLER:
        if aranan not in kaynak:
            yaz(f"{ad}  {aciklama[:44]:<44} UYGULANMADI — aranan metin kaynakta YOK ❌")
            basarisiz += 1
            continue
        mutant = kaynak.replace(aranan, yerine)
        asama, rc, cikti = golge_ile_kos(mutant)
        y, k = iddia_say(cikti)
        tuttu = (asama == "KOSTU" and rc == 0 and k == 0)
        if not tuttu:
            basarisiz += 1
        yaz(f"{ad}  {aciklama[:44]:<44} beklenen=YEŞİL        {asama} ✓{y} ✕{k}  {'✅' if tuttu else '❌'}")

    yaz("=" * 74)
    toplam = len(MUTASYONLAR) + len(KONTROLLER)
    yaz(f"SONUÇ: {toplam - basarisiz}/{toplam} adım beklendiği gibi.")
    yaz(f"kaynak koşum sonunda değişmedi mi: {'evet' if SHORTLIST.read_text(encoding='utf-8') == kaynak else 'HAYIR — başka hat yazdı, sınav yinelenmeli'}")
    return 0 if basarisiz == 0 else 1


# ⚠ Giriş noktası KASTEN koşucu deseninde değil (nobetler.sh keşfi) — elle koşulur.
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)

#!/usr/bin/env python3
"""
GÖRÜNÜM SLOTU — FİKSTÜR MUTASYON KOŞUCUSU (Swift mantığı; indeks:21.6, 2026-09-10)

⚠ BU BİR NÖBET DEĞİLDİR, KOŞUCUDUR — keşif desenini BİLEREK taşımaz
(`nobetler.sh` kuralı: kaynağı değiştiren betik nöbet değildir).

⚠ CANLI AĞACA DOKUNULMAZ. Her mutasyon `IdentityAppearanceSlot.swift`in
GEÇİCİ bir kopyası üstünde uygulanır; `gorunum_slotu_fikstur_guard.py`
`--slot` ile o kopyayı derler ve KOŞTURUR. Geri yazma diye bir adım yoktur.

⚠ DERLENMEYEN MUTASYON KANIT DEĞİLDİR: mutasyon derlenmezse adım BAŞARISIZ
sayılır (kural kırılmadı, dosya bozuldu). Kırmızı sayılmak için mutasyonun
DERLENMESİ ve fikstürün DÜŞMESİ gerekir.

⚠ SIFIRINCI SORU: mutasyon gerçekten uygulandı mı (metin değişti mi)?
Değişmediyse adım `UYGULANMADI`dır ve başarısızdır.

⚠ SONUÇ HER ADIMDA DİSKE YAZILIR — `finally` öldürülen süreçte koşmaz.

Kullanım:  python3 tools/numbers/gorunum_slotu_fikstur_mutasyon.py
"""
from __future__ import annotations

import sys
import tempfile
from datetime import date
from pathlib import Path

BURASI = Path(__file__).resolve().parent
sys.path.insert(0, str(BURASI))
from gorunum_slotu_fikstur_guard import SLOT, derle_ve_kos, iddia_say  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
RAPOR = KOK / "reports" / f"gorunum-slotu-fikstur-mutasyon-{date.today().isoformat()}.txt"

# (ad, aranan, yerine, kırması beklenen yasa, açıklama)
MUTASYONLAR = [
    (
        "MS1",
        "        guard sahiplenilen >= acikEsik else {",
        "        guard sahiplenilen > acikEsik else {",
        "EŞİK",
        "eşik bir kaydırılır — 3/5 artık açmaz",
    ),
    (
        "MS2",
        'hattinkiler.allSatisfy { $0.origin == "EARNED" }',
        'hattinkiler.allSatisfy { $0.origin != "PURCHASE" }',
        "KANIT",
        "bilinmeyen köken (nil) kanıt sayılır — hak edilmemiş altın",
    ),
    (
        "MS3",
        "        guard sahiplenilen >= acikEsik else {",
        '        if hattinkiler.contains(where: { $0.origin != "EARNED" }) {\n'
        "            return HatDurumu(set: set, sahiplenilen: sahiplenilen, rutbe: .kilitli, zincir: zincir)\n"
        "        }\n"
        "        guard sahiplenilen >= acikEsik else {",
        "EŞİK",
        "açılış köken SORAR — Gold'la parça almış oyuncu bir gecede hâlsiz kalır",
    ),
    (
        "MS4",
        "        if !secim.isEmpty, acikHatlar.contains(secim), IdentitySet(rawValue: secim) != nil {",
        "        if !secim.isEmpty, IdentitySet(rawValue: secim) != nil {",
        "ÇÖZÜM",
        "KAPALI seçim yürürlüğe geçer — açılmamış dünya kuşanılır",
    ),
    (
        "MS5",
        "        if hattinkiler.contains(where: { $0.isGilded }) {",
        "        if sahiplenilen == set.codes.count {",
        "USTA",
        "usta = 5/5 olur — para (Gold → 5 relic) usta hâli üretebilir",
    ),
    (
        "MS6",
        '            kullanicilar.set("", forKey: otomatikAnahtari)',
        "            kullanicilar.removeObject(forKey: otomatikAnahtari)",
        "DURUM",
        "ilk turun kusuru geri konur — eşya yokken 'HÂLİ BIRAK' sessizce yutulur",
    ),
    (
        "MS7",
        "        yururlugeYaz(cozumle(secim: secim, otomatik: hat, acikHatlar: acikHatlar), toren: toren)",
        "        yururlugeYaz(hat, toren: toren)",
        "DURUM",
        "ekipman yolu seçimi EZER — görünüm yeniden gücün yan ürünü",
    ),
    (
        "MS8",
        "        IdentitySet.refreshSetCompleteBridge(items: items)\n        return true",
        "        return true",
        "DURUM",
        "5/5 köprüsü seçimden sonra tazelenmez — unvan altını bir sonraki fetch'e kalır",
    ),
    (
        "MS9",
        "        guard toren, !yeni.isEmpty else { return }",
        "        guard !yeni.isEmpty else { return }",
        "DURUM",
        "sessiz reconcile de tören yayınlar — çift tören",
    ),
    (
        "MS10",
        '        kullanicilar.set(set?.rawValue ?? "", forKey: secimAnahtari)',
        '        kullanicilar.set(set?.rawValue ?? "", forKey: secimAnahtari)\n'
        '        if set == nil { kullanicilar.set("", forKey: otomatikAnahtari) }',
        "DURUM",
        "bırakmak nötre DÜŞER — geri dönüş bir kayba döner",
    ),
]

KONTROLLER = [
    (
        "K1",
        "hattinkiler",
        "hattinParcalari",
        "yerel ad değişimi (tüm geçişler) — derlenir, YEŞİL kalmalı",
        True,   # replace_all
    ),
    (
        "K2",
        "Kimse fakirleşmez",
        "Kimse yoksullaşmaz",
        "yorum metni değişimi — YEŞİL kalmalı",
        False,
    ),
]


def yaz(satir: str) -> None:
    RAPOR.parent.mkdir(parents=True, exist_ok=True)
    with RAPOR.open("a", encoding="utf-8") as f:
        f.write(satir + "\n")
    print(satir)


def golge_slot(icerik: str) -> Path:
    d = Path(tempfile.mkdtemp(prefix="gorunum-slot-mut-"))
    yol = d / "IdentityAppearanceSlot.swift"
    yol.write_text(icerik, encoding="utf-8")
    return yol


def main() -> int:
    RAPOR.parent.mkdir(parents=True, exist_ok=True)
    if RAPOR.exists():
        RAPOR.unlink()
    yaz(f"GÖRÜNÜM SLOTU — FİKSTÜR MUTASYON KARNESİ · {date.today().isoformat()}")
    yaz(f"fikstür: tools/numbers/gorunum_slotu_probe.swift · nöbet: gorunum_slotu_fikstur_guard.py")
    yaz("=" * 78)

    ham = SLOT.read_text(encoding="utf-8")

    # ── M0 — canlı slot temiz mi ────────────────────────────────────────────
    asama, rc, cikti = derle_ve_kos(SLOT)
    yesil, kirmizi = iddia_say(cikti)
    if asama != "KOSTU" or rc != 0:
        yaz(f"M0   🔴 taban bozuk · {asama} · rc={rc}")
        yaz(cikti[-1200:])
        return 1
    yaz(f"M0   canlı slot · DERLENDİ ve KOŞTU · {yesil} iddia yeşil · rc=0")

    basarisiz = 0
    for ad, aranan, yerine, yasa, aciklama in MUTASYONLAR:
        if ham.count(aranan) < 1:
            yaz(f"{ad:<4} 🔴 UYGULANMADI — çapa bulunamadı: {aranan[:60]!r}")
            basarisiz += 1
            continue
        mut = ham.replace(aranan, yerine, 1)
        if mut == ham:
            yaz(f"{ad:<4} 🔴 UYGULANMADI — metin değişmedi")
            basarisiz += 1
            continue
        yol = golge_slot(mut)
        asama, rc, cikti = derle_ve_kos(yol)
        if asama == "DERLENMEDI":
            yaz(f"{ad:<4} 🔴 DERLENMEDİ — KANIT DEĞİL · yasa={yasa}")
            yaz("     " + cikti[-600:].replace("\n", "\n     "))
            basarisiz += 1
            continue
        yesil, kirmizi = iddia_say(cikti)
        dusenler = [s.strip() for s in cikti.splitlines() if s.strip().startswith("✕ ") and yasa in s]
        yakalandi = rc != 0 and kirmizi > 0 and len(dusenler) > 0
        durum = "🔴 KIRMIZI (beklenen)" if yakalandi else "🟢 YEŞİL KALDI — KANIT DEĞİL"
        if not yakalandi:
            basarisiz += 1
        yaz(f"{ad:<4} {durum} · yasa={yasa} · derlendi · {kirmizi} iddia düştü · rc={rc}")
        yaz(f"     kırdığı kural: {aciklama}")
        for s in dusenler[:3]:
            yaz(f"     {s}")

    # ── KONTROLLER ──────────────────────────────────────────────────────────
    for ad, aranan, yerine, aciklama, hepsi in KONTROLLER:
        if aranan not in ham:
            yaz(f"{ad:<4} 🔴 UYGULANMADI — çapa bulunamadı")
            basarisiz += 1
            continue
        mut = ham.replace(aranan, yerine) if hepsi else ham.replace(aranan, yerine, 1)
        yol = golge_slot(mut)
        asama, rc, cikti = derle_ve_kos(yol)
        yesil, kirmizi = iddia_say(cikti)
        if asama == "KOSTU" and rc == 0 and kirmizi == 0:
            yaz(f"{ad:<4} 🟢 YEŞİL (beklenen) · {aciklama} · {yesil} iddia")
        else:
            yaz(f"{ad:<4} 🔴 KIRMIZI — kontrol örneği kırıldı ({asama}, rc={rc}) · fikstür FAZLA hassas ya da derlenmedi")
            yaz("     " + cikti[-600:].replace("\n", "\n     "))
            basarisiz += 1

    yaz("=" * 78)
    yaz(f"SONUÇ · mutasyon {len(MUTASYONLAR)} · kontrol {len(KONTROLLER)} · başarısız {basarisiz}")
    return 0 if basarisiz == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())

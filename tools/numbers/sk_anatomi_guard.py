#!/usr/bin/env python3
"""
SK ANATOMİ NÖBETİ — uyanışın çizelgesi (İSKELET, M1-C'de tamamlanır)
══════════════════════════════════════════════════════════════════════════════

═══ NE OLACAK (M1-C) ════════════════════════════════════════════════════════
Plan §0.5: *"SKUyanisRoot … 13 beat + zamanlamalar (sk_anatomi_guard) … Kabul:
`-skBeat` 13 kare."* Yani bu nöbetin OLGUN hâli iki şeyi birden ölçecek:
çizelgenin SÖZLEŞMESİNİ ve ekrandaki 13 KAREYİ.

═══ NE BUGÜN (iskelet) ══════════════════════════════════════════════════════
Kareler henüz doğmadı — uyanış ekranı M1-C'nin işi ve bu oturumda arayüz
yazılmadı. Ama çizelgenin kendisi BUGÜN var ve bugünden ölçülebilir. İskelet
üç yasayı şimdiden tutuyor:

  A1 SIRA — Swift'teki 13 vuruş, prototipin `Landing.tsx` `ORDER` dizisiyle
     AYNI ADLARDA ve AYNI SIRADA. (Kaynak okunur; kopya değil, ölçüm.)
  A2 TABLO — Sunum panelinin 12 satırı (`onboarding-beats.ts`) Swift'te
     kimliğiyle ve saniyesiyle duruyor (ETİKET METNİ taşınmadı — o cümle
     dil katmanıyla M1-C'de doğar); 13'ten 12'ye düşen fark TAM OLARAK
     `waking` — yani oyuncu-tetikli geçiş. Fark başka bir vuruş olursa
     kırmızı: bu ayrım uyanışın tek gerçek oyuncu anıdır.
  A3 ZAMAN — Adlandırılmış zamanlamalar (`T_PROMPT`, `WAKE_MS` …) Swift'te
     aynı sayıyı taşıyor ve tablo saniyeleri ARTAN sırada.

  ⏸ A4 KARELER — `-skBeat` ile 13 kare. **Bugün koşmuyor** ve bunu SÖYLÜYOR;
     "ölçmedim" ile "temiz" aynı şekle sahip olmasın. Kendiliğinden açılır:
     kareler doğduğu an ölçmeye başlar.

═══ NEDEN AYRI NÖBET (sk_cekirdek_guard varken) ══════════════════════════════
`sk_cekirdek_guard` sayı EŞLİĞİNİ ölçer: iki taraf aynı sayıyı mı veriyor.
Bu nöbet ANATOMİYİ ölçer: çizelgenin kendi iç tutarlılığını (sıra artıyor mu,
tablo ile sıra arasındaki fark doğru mu, kareler doğdu mu). Biri "port doğru
mu", öteki "uyanış hâlâ uyanış mı" diye sorar. Sayı eşitken anatomi bozulabilir.

⚠ ÖLÇÜLEMEDİ ≠ TEMİZ: prototip kaynağı yoksa 2 döner.
"""
from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
CEKIRDEK = KOK / "CryptoHighway/SK/Cekirdek"
VURUS_SWIFT = CEKIRDEK / "SKUyanisVuruslari.swift"
URETICI = KOK / "tools/sk-cekirdek/referans-uret.mjs"

# A4'ün açılacağı yer: kareler buraya düşecek (M1-C).
KARE_DIZINI = KOK / "karne/skbeat"
# Kareler doğmazsa bu nöbet sonsuza kadar sessiz kalmasın.
# 🔴 SIKILDI (2026-09-22, orkestra denetimi #32): pencere 2026-12-31'e
#   kadar açıktı ve Reader'ın açık istisnalar tablosunda YOKTU — 100 gün
#   boyunca 13 kare ölçülmeden yeşil dönüyordu. Muafiyet genişletilmez,
#   yalnız sıkılır: son gün artık `kare_uyumu_guard`ın M1-B5 penceresiyle
#   AYNI (2026-10-05, 14 gün). O gün dahil muaf, ERTESİ GÜN kırmızı ve
#   hiçbir şey onu susturmaz. Uzatmak isteyen, uzatmayı BURAYA gerekçesiyle
#   ve istisnalar tablosuna satırıyla yazmak zorunda.
#   Tarihin geçtiği gün kırmızı yandığı `sk_anatomi_mutasyon.py` M4'te ölçülür.
KARE_SON_TARIH = "2026-10-05"

# `waking` — tabloda olmayan tek vuruş. Bu fark bir kusur değil, bir KARAR.
TABLO_DISI = {"waking"}


def olculemedi(m: str) -> int:
    print(f"🔴 ÖLÇÜLEMEDİ: {m}")
    return 2


def prototip_vuruslari() -> tuple[dict | None, str]:
    nd = shutil.which("node")
    if not nd:
        return None, "node yok"
    if not URETICI.is_file():
        return None, f"üretici yok: {URETICI}"
    p = subprocess.run([nd, str(URETICI), "--bolum", "vuruslar"],
                       capture_output=True, text=True, cwd=KOK)
    if p.returncode != 0:
        return None, (p.stderr.strip().splitlines() or ["üretici 0 dışı döndü"])[0]
    try:
        return json.loads(p.stdout)["vuruslar"], ""
    except Exception as e:  # noqa: BLE001
        return None, f"üretici çıktısı okunamadı: {e}"


def swift_tablo_saniyeleri() -> dict[str, float]:
    """`tabloSaniyesi` switch'inden vuruş → saniye. Yorumlar sökülür."""
    ham = VURUS_SWIFT.read_text(encoding="utf-8")
    kod = re.sub(r"^\s*//.*$", "", ham, flags=re.M)
    bolum = kod.split("var tabloSaniyesi", 1)
    if len(bolum) < 2:
        return {}
    govde = bolum[1].split("\n    }", 1)[0]
    out: dict[str, float] = {}
    for m in re.finditer(r"case \.(\w+):\s*return\s+([\d.]+)", govde):
        out[m.group(1)] = float(m.group(2))
    return out


def swift_vuruslari() -> tuple[list[str], dict[str, int], str]:
    """Swift kaynağından sıra ve zamanlamalar — yorumlar SÖKÜLEREK."""
    if not VURUS_SWIFT.is_file():
        return [], {}, f"kaynak yok: {VURUS_SWIFT}"
    ham = VURUS_SWIFT.read_text(encoding="utf-8")
    kod = re.sub(r"^\s*//.*$", "", ham, flags=re.M)

    # `case intro` · `case strikeOffer = "strike-offer"`
    sira: list[str] = []
    govde = kod.split("public enum SKVurus", 1)
    if len(govde) < 2:
        return [], {}, "SKVurus enum'u bulunamadı"
    gövde_metni = govde[1].split("\n}", 1)[0]
    for m in re.finditer(r"^\s*case\s+(\w+)(?:\s*=\s*\"([^\"]+)\")?", gövde_metni, re.M):
        sira.append(m.group(2) or m.group(1))

    zaman: dict[str, int] = {}
    for m in re.finditer(r"public static let (\w+): Int = ([\d_]+)\s*//\s*(\w+)", kod):
        zaman[m.group(3)] = int(m.group(2).replace("_", ""))
    return sira, zaman, ""


def main() -> int:
    ref, hata = prototip_vuruslari()
    if ref is None:
        return olculemedi(hata)
    sira, zaman, hata = swift_vuruslari()
    if hata:
        return olculemedi(hata)

    kirmizi: list[str] = []

    # ── VAKUM: araç gerçekten okuyor mu ───────────────────────────────────
    if len(sira) < 5 or len(zaman) < 5:
        return olculemedi(
            f"Swift kaynağından yalnız {len(sira)} vuruş / {len(zaman)} zaman okundu — "
            "ayrıştırıcı bayat, 'temiz' demek anlamsız")

    # ── A1 SIRA ───────────────────────────────────────────────────────────
    if sira != ref["sira"]:
        kirmizi.append(f"A1 SIRA: Swift {sira}\n        prototip {ref['sira']}")

    # ── A2 TABLO ──────────────────────────────────────────────────────────
    tablo_idler = [b["id"] for b in ref["beats"]]
    fark = [v for v in ref["sira"] if v not in tablo_idler]
    if set(fark) != TABLO_DISI:
        kirmizi.append(f"A2 TABLO: sıradan tabloya düşen vuruş(lar) {fark}, beklenen {sorted(TABLO_DISI)}")
    # ⚠ ETİKET METNİ DENETLENMEZ, ÇÜNKÜ TAŞINMADI: sunum panelinin cümlesi
    #   dil katmanıyla M1-C'de doğar (gerekçe `SKUyanisVuruslari.swift`te).
    #   Ölçülen şey cümle değil, cümlenin söylediği AN — ve o an Swift'te
    #   `tabloSaniyesi` olarak duruyor.
    for b in ref["beats"]:
        if b["id"] not in sira:
            kirmizi.append(f"A2 TABLO: `{b['id']}` Swift sırasında YOK")

    # Saniyeler: prototipin etiketinden çıkan sayı ↔ Swift'in `tabloSaniyesi`.
    swift_sn = swift_tablo_saniyeleri()
    if len(swift_sn) < len(ref["beats"]):
        kirmizi.append(f"A2 TABLO: Swift'te {len(swift_sn)} saniye okundu, "
                       f"prototipte {len(ref['beats'])} satır var")
    for b in ref["beats"]:
        # `strike-offer` → `strikeOffer`
        parcalar = b["id"].split("-")
        swift_adi = parcalar[0] + "".join(x.capitalize() for x in parcalar[1:])
        if swift_adi not in swift_sn:
            kirmizi.append(f"A2 TABLO: `{swift_adi}` için `tabloSaniyesi` yok")
        elif abs(swift_sn[swift_adi] - b["saniye"]) > 1e-9:
            kirmizi.append(f"A2 TABLO: `{swift_adi}` saniyesi Swift {swift_sn[swift_adi]} "
                           f"≠ prototip {b['saniye']}")

    # ── A3 ZAMAN ──────────────────────────────────────────────────────────
    for ad, deger in ref["zamanlar"].items():
        if ad not in zaman:
            kirmizi.append(f"A3 ZAMAN: `{ad}` Swift'te adlandırılmamış")
        elif zaman[ad] != deger:
            kirmizi.append(f"A3 ZAMAN: `{ad}` Swift {zaman[ad]} ≠ prototip {deger}")
    saniyeler = [b["saniye"] for b in ref["beats"]]
    if saniyeler != sorted(saniyeler):
        kirmizi.append(f"A3 ZAMAN: tablo saniyeleri artan değil: {saniyeler}")

    print(f"ⓘ SK ANATOMİ: {len(sira)} vuruş · {len(tablo_idler)} tablo satırı · "
          f"{len(zaman)} adlandırılmış zamanlama")

    # ── A4 KARELER (bugün kapalı, kendiliğinden açılır) ────────────────────
    a4_muaf = False
    kareler = sorted(KARE_DIZINI.glob("*.png")) if KARE_DIZINI.is_dir() else []
    # ── A4 KISMİ (M1-C3, 2026-09-24) ─────────────────────────────────────
    # Kareler vuruş vuruş doğuyor (C3: ilk dört). Önceki hâl "bir kare bile
    # varsa 13'ü iste" diyordu; ilk dört kareyi eklemek nöbeti son günden
    # ÖNCE kırmızıya düşürür ve kareleri eklememeye TEŞVİK ederdi. Artık:
    #   · her kare ÖLÇÜLÜR — adı bir vuruş olmalı, gerçek PNG olmalı, boş
    #     olmamalı (bozuk kare "var" sayılmaz, kırmızı);
    #   · eksikler ADIYLA basılır; son güne kadar ⏸ KISMİ, ertesi gün 🔴.
    # İstisna genişlemedi: son gün aynı (`KARE_SON_TARIH`).
    if kareler:
        from datetime import date
        gecerli_ad = set(sira)
        bozuk = []
        for k in kareler:
            if k.stem not in gecerli_ad:
                bozuk.append(f"{k.name} (vuruş adı değil)")
                continue
            bas = k.read_bytes()[:8]
            if bas != b"\x89PNG\r\n\x1a\n" or k.stat().st_size < 20_000:
                bozuk.append(f"{k.name} (PNG değil ya da {k.stat().st_size} bayt)")
        # 🔴 TEKRAR KARE (orkestra denetimi D, 2026-09-25): aynı PNG'yi 13
        #   ada kopyalamak "13 kare" saydırırdı ve 5 Ekim kabulünü boşaltırdı.
        #   Her vuruşun karesi bayt olarak FARKLI olmalı (md5).
        import hashlib
        ozet = {}
        for k in kareler:
            if k.stem in gecerli_ad and k.read_bytes()[:8] == b"\x89PNG\r\n\x1a\n":
                ozet.setdefault(hashlib.md5(k.read_bytes()).hexdigest(), []).append(k.name)
        for adlar in ozet.values():
            if len(adlar) > 1:
                bozuk.append(f"{' = '.join(adlar)} (aynı kare — tekrar sayılmaz)")
        if bozuk:
            kirmizi.append(f"A4 KARE BOZUK: {bozuk[:5]}")
        eksik = [v for v in sira if not (KARE_DIZINI / f"{v}.png").is_file()]
        if eksik:
            kalan = (date.fromisoformat(KARE_SON_TARIH) - date.today()).days
            if kalan < 0:
                kirmizi.append(f"A4 KARE: {len(eksik)} vuruşun karesi yok ve son tarih "
                               f"({KARE_SON_TARIH}) geçti: {eksik}")
            else:
                a4_muaf = True
                print(f"   ⏸ A4 KISMİ — {13 - len(eksik)}/13 kare ölçüldü; eksik: {eksik}")
                print(f"     {KARE_SON_TARIH}'ten sonra kırmızı. Kalan {kalan} gün. "
                      "Eksik kare ÖLÇÜLMEDİ, temiz DEĞİL.")
        elif not bozuk:
            print(f"   ✅ A4 KARE: {len(kareler)} kare, 13 vuruşun hepsi")
    else:
        # 🔴 MUAF GEÇİŞ HER KOŞUDA KENDİNİ SÖYLER (2026-09-22, #32): önceki
        #   hâl tek bir ⏸ satırı basıp "✅ SK ANATOMİ" ile bitiyordu; koşucu
        #   yalnız ✅ satırını gösterdiği için süit özeti "A4 ölçüldü" diye
        #   okunuyordu. Artık gerekçe + kapanma koşulu + son gün her koşuda
        #   basılır VE yeşil satırın kendisi "A4 ÖLÇÜLMEDİ" der.
        from datetime import date
        son = date.fromisoformat(KARE_SON_TARIH)
        kalan = (son - date.today()).days
        if kalan < 0:
            kirmizi.append(
                f"A4 KARE: `{KARE_DIZINI.relative_to(KOK)}` hâlâ boş ve son tarih "
                f"({KARE_SON_TARIH}) geçti — uyanış karesiz kaldı")
        else:
            a4_muaf = True
            print(f"   ⏸ A4 ÖLÇÜLMEDİ — istisna, {KARE_SON_TARIH}'ten sonra kırmızı; "
                  f"kapanma: 13 kare doğunca (`-skBeat` → `{KARE_DIZINI.relative_to(KOK)}`)")
            print(f"     Gerekçe: uyanış ekranı M1-C'nin işi, kareler henüz üretilmedi. "
                  f"Kalan {kalan} gün. ÖLÇÜLMEDİ, temiz DEĞİL.")

    if kirmizi:
        print(f"🔴 SK ANATOMİ: {len(kirmizi)} ihlal")
        for k in kirmizi:
            print(f"   ✕ {k}")
        return 1

    if a4_muaf:
        print(f"✅ SK ANATOMİ (iskelet): A1-A3 tutuyor · A4 EKSİK (istisna, son {KARE_SON_TARIH})")
    else:
        print("✅ SK ANATOMİ: A1-A3 tutuyor · A4 13 kare ölçüldü")
    return 0


if __name__ == "__main__":
    sys.exit(main())

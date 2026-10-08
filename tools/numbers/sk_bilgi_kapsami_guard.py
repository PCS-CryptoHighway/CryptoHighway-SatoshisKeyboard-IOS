#!/usr/bin/env python3
"""
SK BİLGİ KAPSAMI NÖBETİ — ekranda duran her ⓘ'nin sayfası var mı
(M1-B3, 2026-09-22)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
M1-B2 ray satırını kurduğunda ⓘ düğmeleri kimliklerini taşıyordu ama
AÇACAKLARI SAYFA YOKTU. Beş pil kimliğinden dördünün (`pill.mid`, `pill.kb`,
`pill.sig`, `pro.market`) katalogda karşılığı olmadığı B3'ün ilk ölçümünde
görüldü — ve bu tam olarak sessiz kusur sınıfıdır: düğme çizilir, dokunulur,
hiçbir şey olmaz. Çalışmayan bir düğme çalışan bir düğmeyle aynı görünmemeli.

═══ TEK YÖN ÖLÇÜLÜR (Reader kararı 2026-09-22, K2) ═══════════════════════════
  ÖLÇÜLEN   : ekranda duran her ⓘ kimliğinin katalogda sayfası VAR.
  ÖLÇÜLMEYEN: her sayfanın bir düğmesi var mı.
İkincisi bugün sağlanamaz — 195 sayfanın büyük kısmı henüz doğmamış
ekranlara ait. Ters yön M1-E'nin BORCU olarak `DURUM.md`de yazılıdır;
burada yeşil yanması onun yapıldığı anlamına GELMEZ.

═══ ÜÇ YASA ═════════════════════════════════════════════════════════════════
  Y1 · SARKAN ⓘ YOK   — koddaki her ⓘ kimliği katalogda bulunur.
  Y2 · SÖZLEŞME       — her sayfa `baslik` + `nedir` taşır ve boş değildir;
                        `nasil`/`dengeler` varsa liste ve boş eleman yok.
  Y3 · İNŞAATÇI NOTU  — `SKBilgiSayfa` modeli `urun`/`urunKarari`/`kararRef`
                        alanlarını OKUMAZ (plan §0.3: *"oyuncu ekranında
                        inşaatçı notu bulunmaz"*). Okunmayan bir alan ekrana
                        yanlışlıkla düşemez; bu yasa o kapıyı çivili tutar.
  + AYNA              — `tools/sk-bilgi/ayna.py --denetle` yeşil olmalı:
                        katalog kopyası kaynağıyla aynı.

═══ VAKUM ÇAPASI ════════════════════════════════════════════════════════════
Bir kapsam nöbetinin en sessiz ölüm biçimi HİÇBİR KİMLİK BULAMAMAKTIR:
tarama boşa koşar, "sarkan yok" der, yeşil yanar. Bu yüzden:
  · sökücü main()'den önce iki yönden sınanır (yorumu kod sayarsa / gerçek
    kodu yutarsa nöbet kendini düşürür),
  · HER DESEN kendi tabanı kadar kimlik bulmalı (`KIMLIK_DESENLERI`), toplam
    en az `ASGARI_KIMLIK` — tek toplam taban yetmez: bir desen körleşince
    öbürleri toplamı tabanın üstünde tutar ve o desenin kimlikleri Y1'den
    sessizce düşer (2026-10-01 ölçümü: taban 5 iken `bilgiKimligi:` kör →
    toplam 102 ≥ 5, YEŞİL; mutasyon K5),
  · katalog en az `ASGARI_SAYFA` sayfa taşımalı.
Tabanlar bugünkü sayının ~%90'ıdır (aşağı yuvarlanır): ⓘ eksilmez (eksiltme
yasak), desenler arası taşınma ya da ⓘ kaldırma tabanı düşürecekse taban aynı
commit'te gerekçesiyle indirilir — tabanı aşan kayıp kör desen demektir.
"""
from __future__ import annotations

import json
import re
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
SK = KOK / "CryptoHighway" / "SK"
KATALOG = SK / "Bilgi" / "icerik"
MODEL = SK / "Bilgi" / "SKBilgiKatalog.swift"
AYNA = KOK / "tools" / "sk-bilgi" / "ayna.py"

# 2026-10-02 ölçümü (origin/sk @ 92cf0053): 5 · 63 · 71 desen, 119 ayrı kimlik.
ASGARI_KIMLIK = 107        # toplam ayrı kimlik; bugün 119
ASGARI_SAYFA = 150
YASAK_ALAN = ("urun", "urunKarari", "kararRef")

# Kimliğin koda giriş biçimleri. Yeni bir biçim doğarsa BURAYA, kendi
# tabanıyla (≥ 1) yazılır — yazılmazsa nöbet onu görmez ve bu dosya o gün
# yalan söyler. (desen, taban) — taban o desenin bulduğu AYRI kimlik sayısı.
KIMLIK_DESENLERI = (
    # SKDunya pil satırı: tasarımca beş pil, taban tam
    (re.compile(r'bilgiKimligi:\s*"([^"]+)"'), 5),            # bugün 5
    (re.compile(r'SKBilgiDugmesi\(\s*kimlik:\s*"([^"]+)"'), 56),  # bugün 63
    (re.compile(r'\bbilgi:\s*"([^"]+)"'), 63),                # bugün 71
)

sys.path.insert(0, str(KOK / "tools" / "ortak"))
try:
    from kaynak import yorumsuz  # type: ignore
except Exception:  # pragma: no cover
    yorumsuz = None


def sokucu_sinavi() -> str | None:
    ornek = (
        'let a = bilgiKimligi: "GERCEK"\n'
        '// let b = bilgiKimligi: "HAYALET"\n'
        'let c = "https://x/y" // bilgiKimligi: "HAYALET2"\n'
        '/* bilgiKimligi: "HAYALET3" */\n'
    )
    cikti = yorumsuz(ornek)
    for h in ("HAYALET", "HAYALET2", "HAYALET3"):
        if h in cikti:
            return f"körlük — yorumdaki {h} kod sayıldı"
    for g in ("GERCEK", "https://x/y"):
        if g not in cikti:
            return f"aşırı sökme — gerçek içerik yutuldu: {g}"
    return None


def katalog_oku() -> tuple[dict[str, dict], list[str]]:
    sayfalar: dict[str, dict] = {}
    hata: list[str] = []
    if not KATALOG.is_dir():
        return sayfalar, [f"katalog klasörü yok: {KATALOG.relative_to(KOK)}"]
    # DENETIM-M1B #38 (M1-E · E-0): sayfalar KLASÖR GLOB'undan değil,
    # uygulamanın okuduğu kümeden — `AYNA.json` manifesti (`aynali` + `yerli`)
    # — okunur. Klasörde olup manifestte olmayan dosya uygulamaya girmez;
    # nöbet onu sayarsa kapsamı sahte büyütür → kırmızı.
    manifest = KATALOG / "AYNA.json"
    try:
        m = json.loads(manifest.read_text(encoding="utf-8"))
        adlar = sorted(set(m.get("aynali") or {}) | set(m.get("yerli") or {}))
    except Exception as e:
        return sayfalar, [f"AYNA.json okunamadı: {e}"]
    if not adlar:
        return sayfalar, ["AYNA.json boş — manifest VAKUM"]
    fazla = sorted(p.name for p in KATALOG.glob("*.icerik.json") if p.name not in adlar)
    if fazla:
        hata.append("klasörde olup manifestte OLMAYAN dosya (uygulama okumaz): " + ", ".join(fazla))
    for p in (KATALOG / ad for ad in adlar):
        if not p.exists():
            hata.append(f"manifestteki {p.name} diskte YOK")
            continue
        try:
            d = json.loads(p.read_text(encoding="utf-8"))
        except Exception as e:
            hata.append(f"{p.name} okunamadı: {e}")
            continue
        for k, v in (d.get("sayfalar") or {}).items():
            sayfalar[k] = v
    return sayfalar, hata


def kimlikleri_topla() -> tuple[dict[str, list[str]], dict[str, set[str]]]:
    """(kimlik → onu yazan dosyalar, desen → bulduğu ayrı kimlikler)."""
    bulunan: dict[str, list[str]] = {}
    desen_basina: dict[str, set[str]] = {d.pattern: set() for d, _ in KIMLIK_DESENLERI}
    for p in sorted(SK.rglob("*.swift")):
        kod = yorumsuz(p.read_text(encoding="utf-8"))
        for desen, _ in KIMLIK_DESENLERI:
            for k in desen.findall(kod):
                bulunan.setdefault(k, []).append(str(p.relative_to(KOK)))
                desen_basina[desen.pattern].add(k)
    return bulunan, desen_basina


def main() -> int:
    if yorumsuz is None:
        print("🔴 ÖLÇÜLEMEDİ: tools/ortak/kaynak.py yüklenemedi")
        return 2
    sinav = sokucu_sinavi()
    if sinav:
        print(f"🔴 VAKUM — sökücü kendi sınavını geçemedi: {sinav}")
        return 1

    hata: list[str] = []
    sayfalar, okuma_hatasi = katalog_oku()
    hata += okuma_hatasi

    if len(sayfalar) < ASGARI_SAYFA:
        print(f"🔴 VAKUM — katalog {len(sayfalar)} sayfa (< {ASGARI_SAYFA}); "
              "tarama boşa koştu")
        return 1

    # ── Y1 · SARKAN ⓘ YOK ────────────────────────────────────────────────
    kimlikler, desen_basina = kimlikleri_topla()
    kor: list[str] = []
    for desen, taban in KIMLIK_DESENLERI:
        n = len(desen_basina[desen.pattern])
        if taban < 1 or n < taban:
            kor.append(f"🔴 VAKUM — kodda `{desen.pattern}` deseni {n} ⓘ kimliği "
                       f"buldu (< taban {taban}); desen kör")
    if len(kimlikler) < ASGARI_KIMLIK:
        kor.append(f"🔴 VAKUM — kodda {len(kimlikler)} ⓘ kimliği bulundu "
                   f"(< {ASGARI_KIMLIK}); tarama kör")
    if kor:
        print("\n".join(kor))
        return 1
    for k, yerler in sorted(kimlikler.items()):
        if k not in sayfalar:
            hata.append(f"Y1 SARKAN ⓘ — '{k}' katalogda yok · {yerler[0]}")

    # ── Y2 · SÖZLEŞME ────────────────────────────────────────────────────
    for k, s in sorted(sayfalar.items()):
        if not isinstance(s, dict):
            hata.append(f"Y2 — '{k}' sayfa nesnesi değil")
            continue
        for alan in ("baslik", "nedir"):
            deger = s.get(alan)
            if not isinstance(deger, str) or not deger.strip():
                hata.append(f"Y2 — '{k}' sayfasında '{alan}' yok ya da boş")
        for alan in ("nasil", "dengeler"):
            if alan not in s:
                continue
            liste = s[alan]
            if not isinstance(liste, list):
                hata.append(f"Y2 — '{k}' sayfasında '{alan}' liste değil")
                continue
            for i, satir in enumerate(liste):
                if not isinstance(satir, str) or not satir.strip():
                    hata.append(f"Y2 — '{k}' · {alan}[{i}] boş")

    # ── Y3 · İNŞAATÇI NOTU OKUNMAZ ───────────────────────────────────────
    if not MODEL.is_file():
        hata.append(f"Y3 — model dosyası yok: {MODEL.relative_to(KOK)}")
    else:
        model_kod = yorumsuz(MODEL.read_text(encoding="utf-8"))
        govde = re.search(r"struct SKBilgiSayfa:\s*Decodable\s*\{(.*?)\n\}",
                          model_kod, re.S)
        if not govde:
            hata.append("Y3 — `struct SKBilgiSayfa` bulunamadı (model değişmiş)")
        else:
            for alan in YASAK_ALAN:
                if re.search(r"\blet\s+" + re.escape(alan) + r"\b", govde.group(1)):
                    hata.append(
                        f"Y3 İNŞAATÇI NOTU — model '{alan}' alanını okuyor; "
                        "plan §0.3: oyuncu ekranında inşaatçı notu bulunmaz")

    # ── AYNA ─────────────────────────────────────────────────────────────
    if not AYNA.is_file():
        hata.append(f"ayna betiği yok: {AYNA.relative_to(KOK)}")
    else:
        sonuc = subprocess.run([sys.executable, str(AYNA), "--denetle"],
                               capture_output=True, text=True)
        if sonuc.returncode == 2:
            print("🔴 ÖLÇÜLEMEDİ: " + (sonuc.stdout or sonuc.stderr).strip())
            return 2
        if sonuc.returncode != 0:
            for satir in (sonuc.stdout or "").strip().split("\n"):
                hata.append("AYNA " + satir.strip())

    if hata:
        print("🔴 SK BİLGİ KAPSAMI")
        for h in hata:
            print(f"   · {h}")
        return 1

    desenler = " · ".join(f"{len(desen_basina[d.pattern])}≥{t}" for d, t in KIMLIK_DESENLERI)
    print(f"✅ sk_bilgi_kapsami: {len(kimlikler)} ⓘ kimliği (≥{ASGARI_KIMLIK}; "
          f"desen {desenler}) · {len(sayfalar)} sayfa · sarkan yok · ayna taze")
    return 0


if __name__ == "__main__":
    sys.exit(main())

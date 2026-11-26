#!/usr/bin/env python3
"""X261 GÖRÜNÜM NÖBETİ — TF 2017 elle denemesinin küçük görünüm / mantık kusurları (2026-11-15)

Kanıt: `TF-2017-kanit/elle-deneme/RAPOR.md` (S11 · S15 · S18 · S20 · S21 · S23) ve
`elle-deneme-yeni-aday/EN-TURU.md` (S-2 · S-6 · zil 62 ↔ çekmece 9). Her yasa bir kusurun
geri dönmesini yakalar; rol kuralı gereği aynı roldeki BÜTÜN yerleri tarar, tek yeri değil.

  F · Terminal formu (S11): terminal bu sunucuda kapalı (404) ya da hesap yokken %10 · %25 · %50 ·
      MAKS çipleri ve dört girdi LONG/SHORT ile birlikte kapanır — KAPALI TUŞ kuralı (%40, basılmaz).
  B · Başarım töreni (S23): opak panel törenin TAMAMINI (CONTINUE + söz satırı dahil) taşır;
      yalnız başlık bloğunun altında değil.
  D · Ders kartı (S15): BİTTİ ile SEFER · AÇIK aynı rol → ikisi de çerçeveli rozet.
  U · Ücret satırı (S18): Train'de ücret tutarı etikette değil DEĞER sütununda (pilot P01-T024
      kare 4 `<dt>FEE · 0.1%</dt><dd class="dn">`); boş değerli «ÜCRET · $x» satırı kalmaz.
  R · Boş değer (S-2): «—» anlamsal renk (zarar / veri / amber / vurgu) taşımaz.
  L · Lisans sayfası (S20 · S21): başlık temanın ailesiyle; sayfa `--aile` alır; AYNEN bloklar eş aralıklı.
  K · Kilit koşulu (S-6): sunucunun koşul cümlesi «…» ile kesilmez, sarılır (Train'de her koşul yeri).
  S · Rozet sayısı: tavanı aşan sayı «9+» / «99+»; hiçbir sayaç rozeti `min(n, 9|99)` ile küçük sayı basmaz.
  V · Vakum: dosyalar okunur, sayılar asgarinin altına düşmez (bakamadım ≠ ihlal yok).

`SK_X261_KOK=<kök>` ile `CryptoHighway` başka kökten okunur (mutasyon koşusu).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
CH = Path(os.environ.get("SK_X261_KOK", str(KOK))) / "CryptoHighway"

EMIR = "SK/Terminal/SKEmirPaneli.swift"
TOREN = "Components/Animations/AchievementCelebrationOverlay.swift"
DERS = "SK/Train/SKDersKarti.swift"
KARNE = "SK/Train/SKKarne.swift"
SATIR = "SK/Bilesen/SKKotasyonSatiri.swift"
LISANS = "NewComponents/Sheets/OpenSourceLicensesSheet.swift"
HTML = "Resources/Lisanslar/lisanslar.html"
IKI = "SK/Bilgi/SKIkiKatman.swift"
PULSE = "NewComponents/Common/PulseMark.swift"


def oku(rel: str) -> str:
    p = CH / rel
    return p.read_text(encoding="utf-8") if p.exists() else ""


def main() -> int:
    hata: list[str] = []
    def yasa(harf: str, kosul: bool, ileti: str) -> None:
        if not kosul:
            hata.append(f"{harf} {ileti}")

    dosyalar = {r: oku(r) for r in (EMIR, TOREN, DERS, KARNE, SATIR, LISANS, HTML, IKI, PULSE)}
    for r, t in dosyalar.items():
        yasa("V", bool(t), f"dosya okunamadı: {r}")
    if any(not t for t in dosyalar.values()):
        print("\n".join(hata)); print(f"🔴 x261_gorunum: {len(hata)} ihlal (vakum)"); return 1

    # ── F · Terminal formu ────────────────────────────────────────────────
    e = dosyalar[EMIR]
    m = re.search(r"var formKapali: Bool \{\s*(.*?)\n    \}", e, re.S)
    govde = m.group(1) if m else ""
    yasa("F", "servis.acik == false" in govde and ".modulKapali" in govde and ".hesapGerekli" in govde,
         "formKapali: kapalı modül (404) + hesap yok koşulu yok")
    yasa("F", ".ulasilamadi" not in govde, "formKapali `ulasilamadi`yı da kapatıyor (sunucu dönünce yazılan teminat kotasyon almalı)")
    cip = re.search(r"SKYuzdeCipi\(etiket: oran == 1.*?\) \{", e, re.S)
    yasa("F", bool(cip) and "acik: !formKapali" in cip.group(0), "% çipleri formKapali ile kapanmıyor")
    girdiler = re.findall(r"SKGirdiAlani\(metin: Binding\(get: \{ durum\.(\w+)Metni \}.*?\)\n", e, re.S)
    kapanan = re.findall(r"SKGirdiAlani\(metin: Binding\(get: \{ durum\.\w+Metni \}[^\n]*\n[^\n]*acik: !formKapali\)", e)
    yasa("V", len(girdiler) >= 4, f"emir panelinde 4 girdi bekleniyordu, {len(girdiler)} bulundu")
    yasa("F", len(kapanan) == len(girdiler) and len(girdiler) >= 4, f"girdilerin {len(kapanan)}/{len(girdiler)}'i formKapali ile kapanıyor")
    for ad in ("struct SKYuzdeCipi", "struct SKGirdiAlani"):
        b = e[e.find(ad):]
        b = b[:b.find("\n}\n")]
        yasa("F", ".disabled(!acik)" in b and ".opacity(acik ? 1 : 0.4)" in b and "var acik = true" in b,
             f"{ad.split()[1]}: KAPALI TUŞ kuralı yok (%40 + disabled)")

    # ── B · Başarım töreni ────────────────────────────────────────────────
    t = dosyalar[TOREN]
    ov = t[t.find("private struct AchievementCelebrationOverlay"):]
    i_soz, i_eris = ov.find("Text(displayTagline)"), ov.find(".accessibilityAddTraits(.isButton)")
    i_aciklama, i_bosluk = ov.find("Text(payload.description)"), ov.find("Spacer().frame(height: normalizeHeight(20))")
    yasa("V", min(i_soz, i_eris, i_aciklama, i_bosluk) > 0, "tören çapaları (söz · açıklama · boşluk · erişilebilirlik) bulunamadı")
    if min(i_soz, i_eris, i_aciklama, i_bosluk) > 0:
        yasa("B", ".fill(Color.rdlDerinlik)" in ov[i_soz:i_eris], "opak panel CONTINUE + söz satırını kapsamıyor (S23)")
        yasa("B", ".fill(Color.rdlDerinlik)" not in ov[i_aciklama:i_bosluk], "panel yine yalnız başlık bloğunun altında (S23)")
        yasa("B", ".clipShape(" not in ov[i_soz:i_eris], "panel rozetin halkasını kırpıyor (ölçek AYNEN)")
    yasa("B", t.count("rdlOrtu.opacity(0.55)") == 1, "tören örtüsü 0,55 rolünden çıktı (SKYeniKabukKarti emsali)")

    # ── D · Ders kartı durum rozeti ───────────────────────────────────────
    d = dosyalar[DERS]
    dr = d[d.find("private var durumRozeti"):]
    dr = dr[:dr.find("\n    }\n")]
    yasa("V", "case .bitti" in dr and "case .devam" in dr, "durumRozeti çapası yok")
    yasa("D", ".ciplak" not in dr and dr.count("bicim: .cerceve") >= 2, "BİTTİ ile SEFER · AÇIK aynı (çerçeveli) rozet değil (S15)")

    # ── U · Ücret satırı ──────────────────────────────────────────────────
    train = sorted((CH / "SK/Train").rglob("*.swift"))
    yasa("V", len(train) >= 60, f"Train dosyası {len(train)} < 60")
    bos = []
    for p in train:
        for n, s in enumerate(p.read_text(encoding="utf-8").splitlines(), 1):
            if re.search(r'(etiket\.ucret|KB\.ucret\()[^\n]*deger: ""', s) or re.search(r'etiket\.ucret"[^\n]*\n?[^\n]*deger: nil', s):
                bos.append(f"{p.relative_to(CH)}:{n}")
    k = dosyalar[KARNE]
    if re.search(r'etiket\.ucret[^\n]*\n\s*deger: nil', k):
        bos.append(f"{KARNE} (etiket.ucret + deger: nil)")
    yasa("U", not bos, "ücret tutarı etikette, değer sütunu boş: " + ", ".join(bos))
    yasa("U", "enum SKUcretSatiri" in k and "SKP08KarneSunum.eksi(" in k and "SKP08KarneSunum.kayipRolu(" in k,
         "SKUcretSatiri tek yolu (değer «−$x» + zarar rengi) yok")
    yasa("U", 'SKTurSonucu(tur: tur, net: net, ucretOrani: ders?.sabitler["FEE"]?.deger.sayi)' in k,
         "karneye dersin FEE oranı geçmiyor (pilot etiketi «ÜCRET · %0,1»)")
    kullanan = sum(p.read_text(encoding="utf-8").count("SKUcretSatiri.etiket(") for p in train)
    yasa("V", kullanan >= 10, f"SKUcretSatiri.etiket( {kullanan} yerde (≥ 10: karne · canlı sonuç ×2 · P05 · kalıp karnesi ×3 · P02/P03/P05 dolum ×6)")

    # ── R · Boş değer rengi ───────────────────────────────────────────────
    s = dosyalar[SATIR]
    yasa("R", ".foregroundStyle(Self.gorunenRenk(deger: deger, renk: degerRengi))" in s, "SKKotasyonSatiri değer rengi boş değer süzgecinden geçmiyor (S-2)")
    # #518: #443'ten beri değer üç dizilim dalında (yatay · sarar · dikey) basılır; biri ham `degerRengi`ne dönerse
    # «in» denetimi öteki ikisiyle yeşil kalıyordu (M16 kördü). Rol kuralı: hiçbir dal süzgeci atlamaz.
    ham = len(re.findall(r"\.foregroundStyle\(\s*degerRengi\s*\)", s))
    yasa("R", ham == 0, f"SKKotasyonSatiri değer rengi {ham} dalda süzgeçsiz (`.foregroundStyle(degerRengi)`; S-2)")
    g = re.search(r"static func gorunenRenk\(deger: String, renk: Color\) -> Color \{(.*?)\n    \}", s, re.S)
    gg = g.group(1) if g else ""
    yasa("R", 'deger == "—"' in gg and all(c in gg for c in (".rdlZarar", ".rdlVeri", ".rdlAmber", ".rdlVurgu")) and "return .rdlMetin" in gg,
         "gorunenRenk: «—» dört anlamsal rengi gövde rengine indirmiyor")

    # ── L · Lisans sayfası ────────────────────────────────────────────────
    lv, h = dosyalar[LISANS], dosyalar[HTML]
    yasa("L", ".interOlcekli(" not in lv and ".rdlBaslik(" in lv and ".rdlGovde(" in lv, "lisans başlığı temanın ailesiyle değil (S20)")
    yasa("L", "Self.aileBetigi(aile)" in lv and "aile: TemaYonetici.yazi.govde" in lv, "sayfaya temanın gövde ailesi (`--aile`) yazılmıyor (S20)")
    yasa("L", "font:14px/1.45 var(--aile," in h and "font:12px/1.5 var(--aile," in h, "lisanslar.html gövdesi `--aile` okumuyor (S20)")
    yasa("L", re.search(r"\.l pre\{[^}]*font-family:ui-monospace", h) is not None, "AYNEN bloklar eş aralıklı değil (S21 Apache başlığı)")

    # ── K · Kilit koşulu sarılır ──────────────────────────────────────────
    iki = dosyalar[IKI]
    yasa("K", "var sarar = false" in iki and "yazi.fixedSize(horizontal: false, vertical: true)" in iki, "SKYuzeyDurumu sarma kipi yok")
    kesik, sayi = [], 0
    for p in train:
        for n, s2 in enumerate(p.read_text(encoding="utf-8").splitlines(), 1):
            if re.search(r"SKYuzeyDurumu\(metin: (k|kosul|kart\.kosul)\b", s2):
                sayi += 1
                if "sarar: true" not in s2:
                    kesik.append(f"{p.relative_to(CH)}:{n}")
    yasa("V", sayi >= 5, f"kilit koşulu yeri {sayi} < 5")
    yasa("K", not kesik, "kilit koşulu tek satırda kesiliyor: " + ", ".join(kesik))

    # ── S · Rozet sayısı ──────────────────────────────────────────────────
    pm = dosyalar[PULSE]
    yasa("S", 'n > tavan ? "\\(tavan)+" : "\\(n)"' in pm, "RozetSayisi tavanı «+» ile yazmıyor")
    kucuk = []
    for p in sorted(CH.rglob("*.swift")):
        for n, s3 in enumerate(p.read_text(encoding="utf-8", errors="ignore").splitlines(), 1):
            if re.search(r'"\\\(min\([^)]*,\s*(9|99)\)\)"', s3):
                kucuk.append(f"{p.relative_to(CH)}:{n}")
    yasa("S", not kucuk, "sayaç rozeti tavanda «+»sız küçük sayı basıyor: " + ", ".join(kucuk))
    yasa("V", sum(p.read_text(encoding="utf-8", errors="ignore").count("RozetSayisi.metin(") for p in CH.rglob("*.swift")) >= 4,
         "RozetSayisi.metin( 4 yerden az (PulseMark · zil · Activity sekmesi · DM)")

    if hata:
        print("\n".join(hata))
        print(f"🔴 x261_gorunum: {len(hata)} ihlal")
        return 1
    print(f"✅ x261_gorunum: F form kapanır · B tek panel · D rozet · U ücret {kullanan} yer · R boş değer · L lisans · K koşul {sayi} yer · S rozet")
    return 0


if __name__ == "__main__":
    sys.exit(main())

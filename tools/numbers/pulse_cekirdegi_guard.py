#!/usr/bin/env python3
"""
PULSE ÇEKİRDEĞİ NÖBETİ — İLK VAY'ın bekçisi (2026-08-29, K18).

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
Görsel Devrim'in dört hüküm turunda (K15→K18) yönetmenin "vay be" dediği İLK
ve TEK şey Terminal'deki RAKAM DENEYİMİ oldu. Hüküm parafrazsız
(HUKUM-DEFTERI.md K18): "vay be dedirten tek bir sey var terminaldeki
rakamlarin yasattigi deneyim … eksik ya da fazla anlamani istemiyorum
yarin obur gun bozulmasin".

"Bozulmasın" bir DİLEK olarak kalsaydı, bu depoda kayıtlı ölüm biçimiyle
ölürdü: yazılı ama ÖLÇÜLMEYEN sözleşme çürür (rdl_token_guard başlığındaki
248/149 dersi). Bu nöbet o hükmü ölçülür kılar: dokunulmaz dört maddenin
kod izleri her push'ta yoklanır; biri kaybolursa push KIRMIZI yanar ve
hangi HÜKÜM maddesinin bozulduğu adıyla söylenir.

═══ NE KORUNUR (K18-a teyidi: yalnız 1, 3, 5, 6) ════════════════════════════
  (1) SAYININ CANLANMASI — ısınma/soğuma boyası, ışıma, mikro kabarma,
      yuvarlanan rakam geçişi; renk kanunu amber→köz / buz (brandRed ASLA)
  (3) UÇAN RAKAM GLİFLERİ — basılan/silinen rakamın kendisinin kopup uçması
  (5) PARMAK TIKLARI — şiddet parametreli titreşim + 80ms boğulma önleyici
  (6) ŞİDDET MATEMATİĞİ — log10 köprüsü; küçük değişim küçük, dev sert vurur

KORUNMAZ (bilerek — K18-a: "2 ve 4 vay be değil"): kıymık parçacığın ŞEKLİ
ve spawn-yeri hesabı. Onlar evrilebilir; bu nöbet onları ÇİVİLEMEZ. Kapsamı
büyütmek hükmün kendisini çiğnemek olurdu ("eksik ya da fazla anlamanı
istemiyorum").

═══ NASIL KORUNUR ═══════════════════════════════════════════════════════════
Varlık nöbeti: iki çekirdek dosyada, YORUMLARI SÖKÜLMÜŞ kodda (kanonik
`kodu_ayikla` — ikiz yazılmaz, `muhur_envanter_guard`dan alınır) madde madde
iz aranır. Yorum sökme pazarlıksızdır: çekirdek satırı silip YORUMA taşımak
ham grep'i kandırır ama kodu öldürür — bu nöbet o kaçışı görür (S-YORUM
sınavı bunu her koşuda kanıtlar). Sabitler (0.08 throttle, 0.03 kabarma)
BİLEREK tam haliyle çivilidir: rakam hissinin ince ayarı ancak GÖRÜNÜR bir
kararla (bu dosya + HUKUM-DEFTERI birlikte, yönetmen hükmüyle) değişebilir.

Bir de YASAK izi vardır: `brandRed` çekirdek KODDA geçemez (K15 renk kanunu:
kırmızı yalnız kayıp dilidir; pulse'ta ASLA). Yorumda anılması serbesttir —
PulseKit başlığı zaten "brandRed ASLA" diye anıyor; yorum sökücü bu yüzden
yasak için de şarttır, yoksa nöbet kendi gerekçesini ihlal sayardı.

═══ VAKUM KORUMASI ══════════════════════════════════════════════════════════
Bu nöbetin başarısızlığı başarısıyla aynı şekle sahip olabilirdi:
  · dosya taşınsa/silinse "aranan yok" kırmızısı yerine sessiz çökme
  · dosya boşaltılsa (0 bayt) desen listesi "hepsi eksik" der ama kök sebep
    başkadır — ikisi ayrı çıkış-2 dalıdır, karışmaz
  · desen araması ya da yorum sökücü çürüse yeşil YALAN olurdu — her koşu
    taramadan önce `_kendini_sina` ile sentetik metinde iki yönlü sınanır
    (var→bulur, yok→eksik der, yorumdaki iz→KOD SAYILMAZ, yasak kodda→
    yakalar, yasak yorumda→dokunmaz)

Kullanım:  python3 tools/numbers/pulse_cekirdegi_guard.py
Çıkış   :  0 çekirdek mühürlü · 1 hüküm maddesi bozulmuş · 2 vakum/sınav
"""

from __future__ import annotations

import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]

# Kanonik yorum sökücü — rdl_token_guard ile AYNI kaynaktan (ikiz yazılmaz).
sys.path.insert(0, str(Path(__file__).resolve().parent))
from muhur_envanter_guard import kodu_ayikla  # noqa: E402

# TAZE PLAN v2 / KADEME 1 (2026-08-29) — SAHNE KISMEN GERİ: yönetmenin
# kademeli kürasyonu başladı. Kademe 1 = SAYININ CANLANMASI sahnede
# (TVC izleri geri, YÖNLÜ yuvarlanma biçimiyle); glifler kademe 2'ye dek
# motor modunda bekler. Her kademe bağlandıkça izler buraya büyür.
TVC = "CryptoHighway/NewComponents/Terminal/TerminalValueCard.swift"
PK = "CryptoHighway/NewComponents/Pulse/PulseKit.swift"

# Madde → (dosya, iz listesi). İzler AYIKLANMIŞ (yorumsuz) kodda aranır.
MUHUR: dict[str, list[tuple[str, list[str]]]] = {
    "1 · SAYININ CANLANMASI (KADEME 1 SAHNEDE)": [
        (TVC, [
            "contentTransition(.numericText(countsDown:", # YÖNLÜ yuvarlanma (K25)
            ".foregroundStyle(pulseTint ?? .colorTextDark)",  # ısınma boyası
            "radius: pulseGlow",                          # ışıma
            "pulseScale = 1.0 + 0.03 * hit.magnitude",    # mikro kabarma
            "ValueHeat.measure(",                         # ısı ölçüm köprüsü
        ]),
        (PK, [
            "case heat", "case frost",                    # iki ton kanunu
            ".pulseEmber",                                # amber→köz ucu
            "pulseIceLight", "pulseIceDeep",              # buz çifti
        ]),
    ],
    "3 · UÇAN RAKAM GLİFLERİ (K28 SAHNEDE)": [
        (TVC, [
            "new.last.map(String.init)",                  # uçan rakamın kaynağı
            "glyph: glyph)",                              # burst'e glif geçişi
        ]),
        (PK, [
            "var glyph: String? = nil",                   # parçacık glif taşır
            "carriesGlyph ? glyph : nil",                 # taşıyıcı seçimi
            "shard.draw(shard.resolve(glyphText",         # glifin çizimi
        ]),
    ],
    "5 · PARMAK TIKLARI (KADEME 1 SAHNEDE)": [
        (TVC, ["PulseHaptics.shared.tick(magnitude: hit.magnitude)"]),
        (PK, [
            "func tick(magnitude: Double)",
            "timeIntervalSince(lastTick) > 0.08",         # 80ms boğulma önleyici
        ]),
    ],
    "6 · ŞİDDET MATEMATİĞİ (KADEME 1 SAHNEDE)": [
        (PK, ["log10(1 + abs(delta))"]),                  # log köprüsü
        (TVC, ["magnitude: hit.magnitude"]),              # şiddetin taşınması
    ],
}

# Çekirdek KODDA geçmesi yasak izler (yorumda anılması serbest).
YASAK: dict[str, list[str]] = {
    TVC: ["brandRed"],
    PK: ["brandRed"],
}


def _eksikler(ayiklanmis: str, izler: list[str]) -> list[str]:
    return [iz for iz in izler if iz not in ayiklanmis]


def _ihlaller(ayiklanmis: str, izler: list[str]) -> list[str]:
    return [iz for iz in izler if iz in ayiklanmis]


def _kendini_sina() -> list[str]:
    """Arama + yorum sökme zinciri sentetik metinle iki yönlü sınanır."""
    hatalar: list[str] = []
    sentetik = (
        'let a = contentTransition(.numericText())\n'
        '// yorumda iz: pulseScale = 1.0 + 0.03 * hit.magnitude\n'
        '// brandRed ASLA — yorumda anmak serbest\n'
        'let b = log10(1 + abs(delta))\n'
    )
    kod = kodu_ayikla(sentetik)

    # S-VAR: koddaki iz bulunmalı.
    if _eksikler(kod, ["contentTransition(.numericText())"]):
        hatalar.append("S-VAR: koddaki iz bulunamadı — arama kör")
    # S-YOK: olmayan iz eksik sayılmalı.
    if not _eksikler(kod, ["PulseHaptics.shared.tick(magnitude: hit.magnitude)"]):
        hatalar.append("S-YOK: olmayan iz 'var' sayıldı — nöbet her şeye yeşil")
    # S-YORUM: yoruma taşınmış iz KOD SAYILMAMALI (sessiz kaçış kapısı).
    if not _eksikler(kod, ["pulseScale = 1.0 + 0.03 * hit.magnitude"]):
        hatalar.append("S-YORUM: yorumdaki iz kod sayıldı — yorum kaçışı açık")
    # S-YASAK-KOD: koddaki yasak yakalanmalı.
    if not _ihlaller(kodu_ayikla('let c = Color.brandRed\n'), ["brandRed"]):
        hatalar.append("S-YASAK-KOD: koddaki brandRed yakalanmadı")
    # S-YASAK-YORUM: yorumdaki anma ihlal SAYILMAMALI.
    if _ihlaller(kod, ["brandRed"]):
        hatalar.append("S-YASAK-YORUM: yorumdaki brandRed ihlal sayıldı — "
                       "PulseKit başlığı her push'u kırardı")
    return hatalar


def main() -> int:
    hatalar = _kendini_sina()
    if hatalar:
        print("🔴 VAKUM: dedektör sentetik sınavı geçemedi — sonuç GÜVENİLMEZ.")
        for h in hatalar:
            print(f"   ✕ {h}")
        return 2

    # Dosyaları bir kez oku, bir kez ayıkla.
    ayiklanmis: dict[str, str] = {}
    for rel in (TVC, PK):
        yol = KOK / rel
        if not yol.is_file():
            print(f"🔴 VAKUM: çekirdek dosya diskte yok → {rel}")
            print("   Taşındıysa bu nöbet BİRLİKTE güncellenmeli; sessiz "
                  "yeşil yasak.")
            return 2
        icerik = kodu_ayikla(yol.read_text(encoding="utf-8", errors="replace"))
        if len(icerik) < 200:
            print(f"🔴 VAKUM: çekirdek dosya boşal(tıl)mış → {rel} "
                  f"({len(icerik)} karakter kod)")
            return 2
        ayiklanmis[rel] = icerik

    kirmizi = False
    iz_sayisi = 0
    for madde, hedefler in MUHUR.items():
        for rel, izler in hedefler:
            iz_sayisi += len(izler)
            eksik = _eksikler(ayiklanmis[rel], izler)
            if eksik:
                kirmizi = True
                print(f"🔴 İLK VAY BOZULDU — K18 madde {madde} → {rel}:")
                for iz in eksik:
                    print(f"   ✕ kayıp iz: {iz}")
    for rel, izler in YASAK.items():
        ihlal = _ihlaller(ayiklanmis[rel], izler)
        if ihlal:
            kirmizi = True
            print(f"🔴 RENK KANUNU İHLALİ (K15/K18) → {rel} KODUNDA: "
                  f"{', '.join(ihlal)} — kırmızı yalnız kayıp dilidir.")

    if kirmizi:
        print("   Bu izler yönetmenin İLK 'vay be' hükmünün gövdesidir "
              "(HUKUM-DEFTERI.md K18).")
        print("   Bilerek değişiyorsa: önce hüküm, sonra bu nöbet + defter "
              "BİRLİKTE güncellenir.")
        return 1

    print(f"✅ PULSE çekirdeği mühürlü: 4 hüküm maddesi · {iz_sayisi} iz · "
          f"{len(ayiklanmis)} dosya (K18/K26 motor modu)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — HUB ANATOMİSİ (iniş sayfasının hedef kartları tek inşa konuşur)

═══ NEDEN VAR — SÖZLEŞME VARDI, KAPI YOKTU ════════════════════════════════
Reader: *"VIP'te her hangi ne içerikse İNŞAAT OLARAK GEOMETRİK İNŞA EDİLMİŞ
ANATOMİK NİZAM VAR."* Yani tek inşa, değişen tek şey KİMLİK.

Ve bu oyun o sözleşmeyi ZATEN YAZMIŞ — `ActivityExtrasNavSection` kendi
yorumunda:

    "Üçü de aynı HUD anatomisinde (HoloFrame + hero glyph + monospace
     tracker + gradient CTA), accent'ler farklı:
       • Daily Challenge — .orange · Crypto Market — .cyan · LFA — .purple"

🔴 AMA BİR YORUM KURAL DEĞİLDİR ([[feedback_hatirlamak_mekanizma_degil]]).
   Sözleşme 2026-05-03'te yazıldı; o günden beri hub'a iki kart daha girdi
   (`GameModulesCard`, `DailyReturnActivityCard`) ve hiçbir kapı yeni
   gelenin aynı dili konuşup konuşmadığını sormadı.

⚠ VE ÖLÇÜM BENİ DÜZELTTİ, BUNU YAZIYORUM: kareye bakıp *"dört kart aynı işi
  dört ayrı görsel dilde yapıyor"* dedim ve hub'ı yeniden tasarlamaya
  gidiyordum. Ölçüm tersini söyledi — HoloFrame 4/4, hero glyph 4/4, kalan
  iki sapmanın İKİSİ DE tarihli ve gerekçeli:
      LFA          `compact: true`  — "LFA zaten ekranın üstünde LFACore
                   olarak yaşıyor; üçüz kart tekrarı kırıldı" (Dalga 3)
      GameModules  çip, kapsül değil — "LFA kalp statüsü korunur ... LFA'dan
                   daha sessiz bir dilde (tek satır + çip; hero yarışı yok)"
  İkisi de kusur değil KARAR. Bu nöbet onları SUSTURMAZ, ADIYLA TAŞIR.

═══ YASALAR ════════════════════════════════════════════════════════════════
  H1  ORTAK İNŞA. Hub'ın her hedef kartı HoloFrame (köşe ayracı) ve hero
      glyph taşır. Bu ikisinin istisnası YOKTUR — kartı kart yapan onlar.
  H2  ADLANDIRILMIŞ SAPMA. `monospace tracker` ve `giriş çağrısı` da her
      kartta beklenir; taşımayan kart `SAPMALAR` sözlüğünde TARİHİ ve
      GEREKÇESİYLE kayıtlı olmalıdır. Kayıtsız sapma = kırmızı.
      ⚠ Sapma SESSİZ DEĞİL: her koşuda adıyla basılır.
  H3  HUB SESSİZCE BÜYÜMEZ. Kart listesi `ActivityExtrasNavSection`den
      OKUNUR, elle yazılmaz. Hub'a yeni bir kart girerse bu nöbet onu
      kendiliğinden ölçer; kimse listeyi güncellemeyi unutamaz.

═══ VAKUM — ARACIN BAŞARISIZLIĞI BAŞARISI GİBİ GÖRÜNEMEZ ═══════════════════
  V1  BÖLÜM OKUNABİLMELİ. `ActivityExtrasNavSection` bulunamazsa araç düşer;
      "kart yok, hepsi temiz" DEMEZ.
  V2  KART SAYISI ZEMİNİ. Hub'da en az `TABAN_KART` kart görülmeli. Sıfır
      kart bir temizlik değil bir KÖRLÜKTÜR.
  V3  ÇIPA. Bilerek eksik bir kart metni (HoloFrame'siz) YAKALANMALI, ve
      tam bir kart metni AKLANMALI. İki ayrı kapı.

═══ KÖR NOKTA — ÖLÇÜLDÜ, YAZILDI, GİZLENMEDİ ═══════════════════════════════
Bu araç PARÇANIN VARLIĞINI sayar, DOĞRULUĞUNU değil:
  · HoloFrame'in köşe ayracı doğru yarıçapta mı — ölçmez.
  · Hero glyph'in puntosu/hizası — ölçmez.
  · Kimlik renginin O HEDEFE ait olup olmadığı — ölçmez (ayrı yasa).
  · Kartların BİRBİRİNE göre dikey ritmi — `kap_dili_guard`ın işi.
Bu nöbetin yeşili "hub güzel" demek DEĞİLDİR; "hub'ın bildirdiği anatomi
hâlâ ayakta ve her sapmanın bir adı var" demektir.

Koşum:
    python3 tools/numbers/hub_anatomisi_guard.py
    python3 tools/numbers/hub_anatomisi_guard.py --rapor
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
BOLUM = KAYNAK / "View/Main/Activity/ActivityView.swift"
BOLUM_ADI = "ActivityExtrasNavSection"

TABAN_KART = 4

# Hub'a giren bileşenin adı `…Card(` ya da `…ActivityCard(` biçiminde.
KART_CAGRISI = re.compile(r'^\s*([A-Z]\w*Card)\s*\(')

PARCALAR = {
    "HoloFrame":        re.compile(r'HoloFrame|holoFrame', re.I),
    "hero glyph":       re.compile(r'Image\(systemName:'),
    # X415: ölçekli mono katmanı (`Font.monoOlcekli`) da monospace izleyicidir (kardeş ölçek süpürmesi).
    "monospace izleyici": re.compile(r'design:\s*\.monospaced|monospacedDigit|\.monoOlcekli\('),
    # 🔴 YASA DARALTILDI, SESSİZCE DEĞİL (2026-09-15 · aynı gün, aynı elden)
    #    İlk yazımda bu ölçü "gradyan CTA" idi — bölümün 2026-05-03 yorumu
    #    öyle diyordu. Ama AYNI GÜN yazdığım hüküm 21.213 şunu söylüyor:
    #    *"anlam taşımayan ikinci renk kutbu süslemedir ve sayfaya bir renk
    #    ailesine mal olur."* Her karta GRADYAN zorunlu kılmak, tam da o
    #    süslemeyi KURAL hâline getirirdi. İki hüküm çelişemez.
    #
    #    ⇒ Ölçülen şey artık ANATOMİ: kartın görünür bir GİRİŞ ÇAĞRISI var mı
    #      (kapsül ya da açık chevron) — kaç renk kutbu taşıdığı değil.
    #      `DailyReturn` kapsülü TEK renkte ("READY" · gold): kusur değil,
    #      21.213'e göre daha disiplinli biçim. `OrderPresence` chevron
    #      taşıyor ve kendi belgesi onu "presence" diye tarif ediyor —
    #      eylem çağrısı değil aidiyet göstergesi; chevron doğru affordans.
    #
    #    ⚠ DARALTMA YEŞİL ALMAK İÇİN DEĞİL: iki kartı kırmızıdan çıkarıyor,
    #      ama sebebi kayıtta ve daraltmanın kendisi bir HÜKME dayanıyor.
    #      Teeth kalıyor: giriş çağrısı HİÇ yoksa kart kırmızı yanar.
    "giriş çağrısı":    re.compile(r'Capsule\(\)|chevron\.'),
}
ZORUNLU = ("HoloFrame", "hero glyph")          # H1 — istisnası yok

# H2 — ADLANDIRILMIŞ SAPMALAR: (kart, parça) → (tarih, gerekçe)
# Her biri kodun KENDİ yorumundan alınmıştır; burada özetlenmez, ALINTILANIR.
SAPMALAR = {
    ("LFAActivityCard", "monospace izleyici"): (
        "2026 · Dalga 3",
        "LFA zaten ekranın üstünde LFACore olarak yaşıyor; üçüz kart tekrarı "
        "kırıldı. Kart `compact: true` — tam kart değil kompakt satır.",
    ),
    ("GameModulesCard", "giriş çağrısı"): (
        "Faz A",
        "LFA kalp statüsü korunur: kart LFA kartının ALTINDA yaşar, LFA'dan "
        "daha sessiz bir dilde (tek satır + çip; hero yarışı yok). Çip bir "
        "kapsül değildir — giriş çağrısı VAR ama sessiz biçimde.",
    ),
}

CIPA_TAM = """
struct CipaTamCard: View {
    var body: some View {
        HoloFrame {
            Image(systemName: "star.fill")
            Text("X").font(.system(size: 12, design: .monospaced))
            Capsule().fill(LinearGradient(colors: [Color.brandAmber, Color.brandGold],
                                          startPoint: .leading, endPoint: .trailing))
        }
    }
}
"""
CIPA_EKSIK = """
struct CipaEksikCard: View {
    var body: some View {
        VStack {
            Image(systemName: "star.fill")
            Text("X").font(.system(size: 12, design: .monospaced))
            Capsule().fill(LinearGradient(colors: [Color.brandAmber, Color.brandGold],
                                          startPoint: .leading, endPoint: .trailing))
        }
    }
}
"""


def kod_suz(metin: str) -> str:
    """Yorumları ayıkla — yorum kodu taklit eder (bu depoda dört kez ısırdı)."""
    return "\n".join(s for s in metin.split("\n")
                     if not s.strip().startswith(("//", "///", "*")))


def parcalari_oku(kod: str) -> dict[str, bool]:
    return {ad: bool(desen.search(kod)) for ad, desen in PARCALAR.items()}


def bolum_kartlari() -> list[str]:
    """H3 — hub'ın kart listesi KAYNAKTAN okunur, elle yazılmaz."""
    if not BOLUM.exists():
        raise ValueError(f"bölüm dosyası yok: {BOLUM}")
    metin = BOLUM.read_text(encoding="utf-8")
    i = metin.find(f"struct {BOLUM_ADI}")
    if i < 0:
        raise ValueError(f"`{BOLUM_ADI}` bulunamadı — desen çürümüş olabilir")
    govde = kod_suz(metin[i:])
    adlar: list[str] = []
    for satir in govde.split("\n"):
        m = KART_CAGRISI.match(satir)
        if m and m.group(1) not in adlar:
            adlar.append(m.group(1))
    return adlar


def kart_dosyasi(ad: str) -> Path | None:
    for yol in KAYNAK.rglob(f"{ad}.swift"):
        return yol
    for yol in KAYNAK.rglob("*.swift"):
        if f"struct {ad}" in yol.read_text(encoding="utf-8", errors="ignore"):
            return yol
    return None


def main() -> int:
    rapor = "--rapor" in sys.argv

    # V3 — çıpa: eksik olanı görmeli, tam olanı aklamalı
    if parcalari_oku(kod_suz(CIPA_EKSIK))["HoloFrame"]:
        print("🔴 VAKUM V3a — ÇIPADAKİ EKSİK HoloFrame GÖRÜLMEDİ. Araç kör.")
        return 1
    if not all(parcalari_oku(kod_suz(CIPA_TAM)).values()):
        print("🔴 VAKUM V3b — TAM ÇIPA EKSİK SAYILDI. Araç ayırt etmiyor.")
        return 1

    try:
        kartlar = bolum_kartlari()
    except ValueError as e:
        print(f"🔴 VAKUM V1 — {e}")
        return 1

    if len(kartlar) < TABAN_KART:
        print(f"🔴 VAKUM V2 — hub'da yalnız {len(kartlar)} kart görüldü "
              f"(zemin {TABAN_KART}). '0 ihlal' bir temizlik değil KÖRLÜK olurdu.")
        return 1

    print(f"ⓘ HUB ANATOMİSİ: {len(kartlar)} hedef kartı `{BOLUM_ADI}`den okundu")

    hata = 0
    for ad in kartlar:
        yol = kart_dosyasi(ad)
        if yol is None:
            print(f"🔴 H3 — `{ad}` hub'da çağrılıyor ama dosyası bulunamadı.")
            hata = 1
            continue
        var = parcalari_oku(kod_suz(yol.read_text(encoding="utf-8")))
        if rapor:
            print(f"   {ad:<28}" + "  ".join(
                f"{p}={'✓' if var[p] else '—'}" for p in PARCALAR))
        for parca, tasiyor in var.items():
            if tasiyor:
                continue
            if parca in ZORUNLU:
                print(f"🔴 H1 ORTAK İNŞA — `{ad}` `{parca}` taşımıyor. "
                      f"Bu parçanın istisnası yoktur: kartı kart yapan odur.")
                hata = 1
            elif (ad, parca) in SAPMALAR:
                tarih, gerekce = SAPMALAR[(ad, parca)]
                print(f"   ⚖ ADLANDIRILMIŞ SAPMA ({tarih}) — `{ad}` `{parca}` taşımıyor.")
                print(f'     "{gerekce}"')
            else:
                print(f"🔴 H2 KAYITSIZ SAPMA — `{ad}` `{parca}` taşımıyor ve "
                      f"bunun yazılı bir gerekçesi YOK.")
                print("   Sözleşme: HoloFrame + hero glyph + monospace izleyici + giriş çağrısı.")
                print("   Sapmak serbesttir; SESSİZCE sapmak değil — `SAPMALAR`a tarih+gerekçe yaz.")
                hata = 1

    if not hata:
        print("🟢 H1/H2/H3 — hub tek inşa konuşuyor; her sapmanın adı ve tarihi var.")
        print("   ⚠ Bu yeşil 'hub güzel' demek DEĞİL: parçanın VARLIĞI sayıldı,")
        print("     doğruluğu (yarıçap · punto · hiza · kimlik rengi) ÖLÇÜLMEDİ.")
    return hata


sys.exit(main())

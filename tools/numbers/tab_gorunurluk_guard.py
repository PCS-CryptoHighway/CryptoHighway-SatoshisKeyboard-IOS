#!/usr/bin/env python3
"""
SEKME GÖRÜNÜRLÜĞÜ + KAYITSIZ ANCHOR NÖBETİ (2026-08-22, PK-doktrin-13)

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
İKİ AYRI SESSİZ KAYIP, tek yüzeyde: Main-Navigator.

  ── A · SEKME SAYISI GERİ DÖNEBİLİR, KİMSE DUYMAZ
  `0d55508` Main-Navigator'ı 3 → 5 butona çıkardı ve GERİ ALINDI (TALEP-50).
  Bugün iki sekme `private let showActivityTab = false` / `showLfaTab = false`
  ile bar'dan gizli. Bu iki sabit tek karakterlik bir düzenlemeyle `true`
  olur ve hiçbir şey kırılmaz: derleme geçer, testler yeşil kalır, oyun
  açılır — yalnız Reader'ın devirdiği karar geri gelmiş olur. Bir kararın
  koda `= false` sabiti olarak park edilmesi onu KORUMAZ; koruyan şey o
  sabiti ÇİVİLEYEN ölçümdür.

  ── B · KAYITSIZ ANCHOR: TUR ÇALIŞIR AMA HEDEFİ YOKTUR
  `CoachmarkStep(anchorID:)` bir dizedir; `.coachmarkAnchor("...")` ile
  KAYIT EDİLMEZSE `coachmark.anchorFrames[id]` nil döner. Sonuç sessizdir:
  overlay çizilir, kart görünür, ama spotlight halkası ve dim deliği ATLANIR
  (`if let r = rect { glowRing }`). Yani tur "çalışıyor" gibi görünür —
  eksikliğin şekli çalışmanın şekliyle aynıdır. Yazım hatası yapan bir
  anchorID de tam olarak böyle görünür.

  ⚠ AMA "kayıtsız" HER ZAMAN KUSUR DEĞİLDİR. Native tab bar İŞARETLENEMEZ:
  `.tabItem { }` gövdesi UITabBarItem'a çevrilir, içindeki GeometryReader
  SwiftUI ağacına mount edilmez → preference hiç yayılmaz. Bu yüzden tab
  bar'ı hedefleyen kapsüller (chain.badge · secondtap.*) BİLEREK nil-rect
  yolunu kullanır: tam-dim + kart alt kenarda, rozetlerin dibinde.
  O yüzden bu nöbet "kayıtsız = kırmızı" DEMEZ. Der ki: kayıtsız bir anchor
  ya KAYIT EDİLMİŞ olacak, ya da SEBEBİ KAYNAKTA YAZILI olacak.
  İzin listesi burada, gerekçesi de burada yaşar — ve her kalem ayrıca
  CoachmarkEngine'deki kendi `case` bloğunda "Anchor'sız" kaydını taşımak
  ZORUNDADIR. Kayıt silinirse nöbet kırmızı yanar.

═══ KENDİ KURULUMUNU ÖLÇMEZ ════════════════════════════════════════════════
İki AYRI dosyadan okur ve birini ötekine karşı doğrular:
  · MainTabView.swift        → sekme bayraklarının DEĞERİ
  · CoachmarkEngine.swift    → anchorID'ler + "Anchor'sız" kaydı
  · CryptoHighway/**/*.swift → gerçek `.coachmarkAnchor(...)` kayıtları
Hiçbir iddia, iddianın yazıldığı dosyadan doğrulanmaz.

Çıkış kodu: ihlal varsa 1. Ölçüm yapılamadıysa da 1 — "bakamadım" ile
"temiz" bu depoda asla aynı şekle sahip olmaz ([[feedback-vakum-basari]]).
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
TAB = IOS_KOK / "CryptoHighway" / "View" / "MainTabView.swift"
COACH = IOS_KOK / "CryptoHighway" / "Components" / "Tutorial" / "CoachmarkEngine.swift"
KAYNAK_KOK = IOS_KOK / "CryptoHighway"

# ── ALTIN DEĞER (TALEP-50 · 2026-08-14 C-15 mührü) ────────────────────────
# HAM SAYI DEĞİL, ADLAR: "3 sekme" demek yetmez — HANGİ üçü olduğu yazılır,
# yoksa bir sekme çıkıp yerine başkası girdiğinde sayı yine 3 kalır.
GIZLI_OLMALI = {
    "showActivityTab": "Activity bar'dan kalktı (2026-05-02 direktifi); "
                       "canlı yolu LFA sekmesine ikinci dokunuş + Side-Navigator.",
    "showLfaTab": "Ayrı LFA tap sekmesi Plan §44'te kaldırıldı; "
                  "LFA adı sol-en-sol sekmede yaşıyor.",
}
GORUNUR_OLMALI = {"showProTab", "showStreakTab"}

# ── ANCHOR'SIZ KAPSÜLLER — gerekçe metniyle yaşar ─────────────────────────
# Hepsi native tab bar'ı hedefler; tab bar işaretlenemez (bkz. başlık).
ANCHORSUZ = {
    "chain.badge": "LFA sekmesindeki '!' rozeti — native tab bar item.",
    "secondtap.lfa": "LFA sekmesine ikinci dokunuş — native tab bar item.",
    "secondtap.terminal": "Terminal sekmesine ikinci dokunuş — native tab bar item.",
    "secondtap.pro": "Pro sekmesine ikinci dokunuş — native tab bar item.",
}
# Anchor'sız kapsülün `case` bloğunda BULUNMASI ZORUNLU kayıt.
KAYIT_IZI = "Anchor'sız"


def satir_yorumlarini_sok(kaynak: str) -> str:
    """Yalnız TAM SATIR yorumlarını düşürür.

    Satır-içi `//` kesilmez: bu depoda `https://` içeren satırlar var ve
    körlemesine kesmek kodu bozup nöbeti YANLIŞ ALARM makinesine çevirir
    (bu depoda yanlış alarm bir kapıyı iki kez öldürdü). Aradığımız
    ihlaller — `private let showXTab = true` — zaten satır başındadır.
    """
    return "\n".join(s for s in kaynak.split("\n") if not s.lstrip().startswith("//"))


def case_bloklari(kaynak: str) -> list[tuple[str, int, int]]:
    """`case .X:` bloklarını (ad, başlangıç, bitiş) olarak döndürür."""
    isabetler = [(m.group(1), m.start()) for m in re.finditer(r"case\s+\.(\w+)\s*:", kaynak)]
    bloklar: list[tuple[str, int, int]] = []
    for i, (ad, bas) in enumerate(isabetler):
        son = isabetler[i + 1][1] if i + 1 < len(isabetler) else len(kaynak)
        bloklar.append((ad, bas, son))
    return bloklar


def main() -> int:
    for y in (TAB, COACH):
        if not y.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: {y.name} yok — 'bakamadım' ile 'temiz' aynı değildir.")
            return 1

    ihlaller: list[str] = []
    tab_ham = TAB.read_text(encoding="utf-8")
    tab_kod = satir_yorumlarini_sok(tab_ham)
    coach_ham = COACH.read_text(encoding="utf-8")

    # ══ A · SEKME BAYRAKLARI ═══════════════════════════════════════════════
    bayraklar = {
        m.group(1): m.group(2)
        for m in re.finditer(r"private\s+let\s+(show\w*Tab)\s*=\s*(true|false)\b", tab_kod)
    }

    # 🔴 VAKUM: sembol kaybolduysa "ihlal yok" DEĞİL, "artık ölçemiyorum".
    # Bayrak yeniden adlandırılırsa ya da bloğun tamamı silinirse bu nöbet
    # sessizce yeşil kalırdı — TALEP-50'yi çiviyen tek ölçüm o an ölürdü.
    if len(bayraklar) < 4:
        print(f"🔴 VAKUM: MainTabView'da yalnız {len(bayraklar)} sekme bayrağı bulundu "
              f"(beklenen 4+): {sorted(bayraklar) or '—'}")
        print("   Sembol kaybolduysa denetim anlamsızdır; bu 'ihlal yok' DEĞİLDİR.")
        return 1

    for ad, gerekce in GIZLI_OLMALI.items():
        if ad not in bayraklar:
            ihlaller.append(f"SEMBOL KAYBOLDU: `{ad}` MainTabView'da yok — {gerekce}")
        elif bayraklar[ad] != "false":
            ihlaller.append(
                f"`{ad} = {bayraklar[ad]}` — altın değer `false`. {gerekce} "
                "5-buton denemesi (`0d55508`) Reader kararıyla GERİ ALINDI (TALEP-50); "
                "sekme sayısı bu nöbet devrilmeden değişmez."
            )

    acik = {a for a, d in bayraklar.items() if d == "true"}
    if acik != GORUNUR_OLMALI:
        fazla = sorted(acik - GORUNUR_OLMALI)
        eksik = sorted(GORUNUR_OLMALI - acik)
        ihlaller.append(
            "GÖRÜNÜR SEKME KÜMESİ DEĞİŞTİ — altın küme "
            f"{sorted(GORUNUR_OLMALI)} (+ bayraksız Terminal = 3 buton). "
            f"Fazladan açık: {fazla or '—'} · kapanmış: {eksik or '—'}"
        )

    # ══ B · ANCHOR KAYIT DEFTERİ ═══════════════════════════════════════════
    anchor_idler = [
        (m.group(1), m.start()) for m in re.finditer(r'anchorID:\s*"([^"]+)"', coach_ham)
    ]
    if not anchor_idler:
        print("🔴 VAKUM: CoachmarkEngine'de tek bir `anchorID:` bulunamadı — "
              "kayıt defteri denetimi anlamsız (motor yeniden yazılmış olabilir).")
        return 1

    kayitli: set[str] = set()
    swift_sayisi = 0
    for sw in KAYNAK_KOK.rglob("*.swift"):
        swift_sayisi += 1
        for m in re.finditer(r'\.coachmarkAnchor\(\s*"([^"]+)"\s*\)', sw.read_text(encoding="utf-8")):
            kayitli.add(m.group(1))

    # 🔴 VAKUM: hiç Swift okunamadıysa ya da tek kayıt bile yoksa "hepsi
    # kayıtsız" hükmü de, "hepsi kayıtlı" hükmü de yalandır.
    if swift_sayisi == 0 or not kayitli:
        print(f"🔴 VAKUM: {swift_sayisi} Swift dosyası tarandı, "
              f"{len(kayitli)} `.coachmarkAnchor(` kaydı bulundu — tarama kırık.")
        return 1

    bloklar = case_bloklari(coach_ham)

    def blok_adi(konum: int) -> str:
        for ad, bas, son in bloklar:
            if bas <= konum < son:
                return ad
        return "?"

    gorulen_anchorsuz: set[str] = set()
    for aid, konum in anchor_idler:
        if aid in kayitli:
            continue
        ad = blok_adi(konum)
        if aid not in ANCHORSUZ:
            ihlaller.append(
                f"KAYITSIZ ANCHOR: `{aid}` (case .{ad}) hiçbir yerde "
                "`.coachmarkAnchor(...)` ile kaydedilmemiş → `anchorFrames[id]` nil, "
                "spotlight halkası ve dim deliği ATLANIR. Tur yine de çizilir; "
                "eksikliğin şekli çalışmanın şekliyle aynıdır. Ya anchor kaydedilecek "
                "ya da izin listesine gerekçesiyle yazılacak (bkz. bu dosyanın başlığı)."
            )
            continue
        gorulen_anchorsuz.add(aid)
        # Gerekçe İZİN LİSTESİNDE yeterli değil — KAYNAKTA da yazılı olmalı,
        # yoksa bir sonraki denetim aynı yanlış teşhisi yeniden koyar.
        blok = next((coach_ham[b:s] for a, b, s in bloklar if a == ad), "")
        if KAYIT_IZI not in blok:
            ihlaller.append(
                f"KAYIT SİLİNMİŞ: `{aid}` anchor'sız çalışıyor ama `case .{ad}` bloğunda "
                f"\"{KAYIT_IZI}\" kaydı yok. Kayıtsızlığın SEBEBİ kaynakta durmazsa "
                "bir sonraki okuyucu bunu kusur sanıp anchor'ı `.tabItem` içine koyar — "
                "orada GeometryReader mount edilmez, hiçbir şey değişmez, nöbet yeşil yanar."
            )

    curuk = sorted(set(ANCHORSUZ) - gorulen_anchorsuz)
    if curuk:
        ihlaller.append(
            f"İZİN LİSTESİ ÇÜRÜDÜ: {curuk} artık CoachmarkEngine'de kayıtsız değil "
            "(kaydedildi ya da adım silindi). İzin listesi kalabalıklaşırsa gerçek "
            "kayıtsız anchor'ı örter — kalem bu dosyadan çıkarılmalı."
        )

    if ihlaller:
        print(f"🔴 SEKME/ANCHOR İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ SEKME GÖRÜNÜRLÜĞÜ + ANCHOR DEFTERİ TEMİZ")
    print(f"   · gizli sabitler false: {sorted(GIZLI_OLMALI)} (TALEP-50 çivili)")
    print(f"   · görünür küme {sorted(acik)} + bayraksız Terminal = 3 buton")
    print(f"   · {len(anchor_idler)} anchorID, {len(kayitli)} kayıt, "
          f"{len(gorulen_anchorsuz)} gerekçeli anchor'sız kapsül")
    return 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""
YOKLUK SIFIR GİBİ GÖRÜNEMEZ — ekran nöbeti.

═══ NİYE VAR (2026-09-14, Authenticity avı) ═══════════════════════════════

Reader sordu: *"Authenticity olmayan görsel deneyim var mı?"* Sözlük avı
(3013 EN + 3013 TR kayıt) temiz çıktı — sahte kıtlık, sahte aciliyet, şans
dili YOK. Kusur kelimelerde değil, **sayıların yokluğunda** çıktı.

ÜÇ YERDE AYNI ŞEKİL bulundu ve üçünün de KURALI ZATEN DOSYADA YAZILIYDI:

  ① DŌJŌ ödül kartı — başlığı *"REWARD TABLE — FIXED, NO CHANCE"*.
     Kuşak listesi istemcide elle yazılmıştı (`ForEach(["S","A","B","C"])`,
     oysa sunucuda BEŞ kuşak var) ve değer `table[band] ?? 0` ile basılıyordu.
     ⇒ "bilmiyoruz" ile "sana hiç ödenmez" ekranda AYNI görünüyordu — hem de
       `brandGold` ile, yani KANIT rengiyle.

  ② CLASH kart rozeti — iki satır üstünde *"🔴 SAYILAR SUNUCUDAN — istemcide
     kart tablosu YOK"* yazıyor. `vm.kart(key)` bir sözlük araması; ıskalarsa
     `nil`. `?? 0` onu "⚡0 · 0" yapıyordu.
     ⇒ Bir kart oyununda **bedava** ve **güçsüz** iddiası, kartı oynamadan
       önce okunan tek yerde.

  ③ CLASH kuyruk kartı — üstünde *"⚠ ÖLÇÜLEN SAYI, TAHMİN DEĞİL"* yazıyor.
     `waitedSeconds` ve `windowPoints` modelde `Int?`. `?? 0` oyuncuya
     kuyrukta **"0s · ±0"** okutuyordu — *hiç beklemedin, eşleşme penceresi
     sıfır* — ve `monospacedDigit()` yüzünden ÖLÇÜLMÜŞ gibi duruyordu.

⇒ YASA: bir sayı SUNUCUDAN geliyorsa ve gelmeyebiliyorsa, yokluğu `0` ile
  doldurulamaz. Yokluğun kendi kelimesi vardır (`ZeroLaw.unknown` /
  `unknownTight` / `reported`) ya da satır HİÇ ÇİZİLMEZ.

⚠ SIFIR YASAK DEĞİL: sunucu "0" DEDİYSE 0 basılır — söylenmiş sıfır
  dürüsttür. Yasak olan, SÖYLENMEMİŞİ sıfır diye basmak.

⚠ YORUM KODU TAKLİT EDER: bu dosyadaki kusur anlatımları kusurun metnini
  ALINTILIYOR. Nöbet önce yorumu ayıklar; ayıklamanın çalıştığı VAKUM
  sınavıyla ayrıca kanıtlanır.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
AGAC = KOK / "CryptoHighway"

# ── Yorum ayıklama ───────────────────────────────────────────────────────
BLOK_YORUM = re.compile(r"/\*[\s\S]*?\*/")
SATIR_YORUM = re.compile(r"(^|[^:])//[^\n]*")


def yorumsuz(kod: str) -> str:
    return SATIR_YORUM.sub(r"\1", BLOK_YORUM.sub("", kod))


def swift_dosyalar() -> list[Path]:
    return sorted(AGAC.rglob("*.swift"))


# ── Y1 · Ekranda basılan bir sayı `?? 0` ile uydurulamaz ─────────────────
#
# Yalnız GÖRÜNEN metinde arar: `Text(...)` içindeki string interpolasyonu.
# Hesap kodundaki `?? 0` (matematik) bu yasanın konusu DEĞİL.
EKRANDA_UYDURMA = re.compile(
    r"Text\(\s*(?:verbatim:\s*)?\"[^\"]*\\\([^)]*\?\?\s*0[^)]*\)"
)


def y1_ekranda_uydurma(dosyalar: list[Path]) -> list[str]:
    bulgular: list[str] = []
    for p in dosyalar:
        govde = yorumsuz(p.read_text(encoding="utf-8"))
        for i, satir in enumerate(govde.splitlines(), 1):
            if EKRANDA_UYDURMA.search(satir):
                bulgular.append(f"{p.relative_to(KOK)}:{i}  {satir.strip()[:90]}")
    return bulgular


# ── Y2 · Sunucu sözlüğü, istemcide elle yazılmış anahtar listesiyle gezilemez ─
#
# `ForEach(["S","A","B","C"]) { band in ... table[band] ... }` deseni: iki
# liste (istemcinin · sunucunun) birbirinden habersiz. Kayarlarsa ekran
# "kaydık" demez, uydurma bir değer basar.
ELLE_ANAHTAR = re.compile(r"ForEach\(\s*\[\s*\"")


def y2_elle_anahtar(dosyalar: list[Path]) -> list[str]:
    bulgular: list[str] = []
    for p in dosyalar:
        govde = yorumsuz(p.read_text(encoding="utf-8"))
        for i, satir in enumerate(govde.splitlines(), 1):
            if ELLE_ANAHTAR.search(satir):
                bulgular.append(f"{p.relative_to(KOK)}:{i}  {satir.strip()[:90]}")
    return bulgular


# ── Y3 · Yokluğun kelimesi SÖZLÜKTE durur, yüzeyde icat edilmez ──────────
ZEROLAW = AGAC / "Extensions&Enums" / "ZeroLaw.swift"
GEREKLI_SOZCUKLER = ("unknown", "unknownTight", "reported")


def y3_sozluk_tam() -> list[str]:
    govde = yorumsuz(ZEROLAW.read_text(encoding="utf-8"))
    # dil-rol 10-07: ZeroLaw sözcükleri seçili dilde → `static var unknown: String { … }`
    # biçimi de bildirimdir (`unknown:`), sözcüğün varlığı aynen aranır.
    eksik = [s for s in GEREKLI_SOZCUKLER
             if f"{s} " not in govde and f"{s}(" not in govde and f"static var {s}:" not in govde]
    return [f"ZeroLaw.swift içinde yok: {s}" for s in eksik]


# ── Y4 · DŌJŌ ödül tablosu sunucunun ANAHTARLARINDAN türer ──────────────
DOJO = AGAC / "View" / "Main" / "Games" / "FightArena" / "DojoGateView.swift"


def y4_dojo_turetme() -> list[str]:
    """⚠ VARLIK SORGUSU KÖRDÜR (defter hükmü) — bu blok SAYAR, "geçiyor mu"
    diye sormaz. İlk hâli soruyordu ve bir mutasyon onu yakaladı: bildirimin
    ADI değiştirildiğinde kullanım yerleri aynı metni taşıdığı için nöbet
    YEŞİL kalıyordu. Bildirim 1 kez, kullanım ≥2 kez aranıyor."""
    govde = yorumsuz(DOJO.read_text(encoding="utf-8"))
    hatalar: list[str] = []

    # ⚠ ÇIPA "rewardTable" METNİ DEĞİL, SUNUCU YÜKÜNÜN OKUNMASI. İlk hâlde
    #   yalın metin sayılıyordu ve 4 isabet veriyordu: kartın adı (`
    #   rewardTableCard`, 2×) ve dil anahtarı (`fight.gate.rewardTable`).
    #   Yasanın konusu onlar değil — yükü KAÇ YERDEN okuduğumuz.
    okuma = govde.count("vm.home?.rewardTable")
    if okuma != 1:
        hatalar.append(
            f"DojoGateView: sunucu ödül tablosu {okuma} yerden okunuyor "
            "(beklenen 1 — tek okuma noktası)"
        )

    bildirim = govde.count("static let kusakSirasi")
    kullanim = govde.count("Self.kusakSirasi")
    if bildirim != 1:
        hatalar.append(f"DojoGateView: kuşak sırası bildirimi {bildirim} kez (beklenen 1)")
    if kullanim < 2:
        hatalar.append(
            f"DojoGateView: kuşak sırası {kullanim} yerde okunuyor (beklenen ≥2: "
            "bilinen kuşaklar + bilinmeyenlerin ayıklanması)"
        )

    # Boş tablo kart AÇMAZ — boş bir şeffaflık kartı, kartın yokluğundan kötüdür.
    if govde.count("kusaklar.isEmpty") != 1:
        hatalar.append("DojoGateView: boş ödül tablosu kartı kapatan dal yok")
    return hatalar


# ── VAKUM SINAVLARI ──────────────────────────────────────────────────────
def vakum() -> list[str]:
    hatalar: list[str] = []

    # V1 — ağaç gerçekten bulundu mu? (yanlış kök → sıfır bulgu → sahte yeşil)
    n = len(swift_dosyalar())
    if n < 400:
        hatalar.append(f"VAKUM: yalnız {n} Swift dosyası görüldü — kök yanlış olabilir")

    # V2 — yorum ayıklama ÇALIŞIYOR mu?
    #
    # ⚠ ÇIPA YALNIZ YORUMDA GEÇEN BİR CÜMLE. Önceki hâl `?? 0` arıyordu ve o
    #   YASA-1'in işi — mutasyon ikisini birden kırınca hangisinin ölçtüğü
    #   belirsizleşiyordu. Yasalar birbirinin kanıtını bulandırmamalı.
    ham = DOJO.read_text(encoding="utf-8")
    NISAN = "YOKLUK SIFIR GİBİ GÖRÜNEMEZ"
    if NISAN not in ham:
        hatalar.append("VAKUM: DojoGateView'daki doktrin cümlesi kayboldu — çıpa çürüdü")
    if NISAN in yorumsuz(ham):
        hatalar.append("VAKUM: yorum ayıklama çalışmıyor (yorum metni kod sayılıyor)")

    # V3 — Y1'in kalıbı GERÇEKTEN yakalıyor mu? Bilinen bir örnekle sınanır.
    ornek = 'Text(verbatim: "\\(k?.cost ?? 0)")'
    if not EKRANDA_UYDURMA.search(ornek):
        hatalar.append("VAKUM: Y1 kalıbı bilinen kusuru yakalamıyor")
    # …ve masum satırda susuyor mu?
    masum = 'let toplam = (a ?? 0) + (b ?? 0)'
    if EKRANDA_UYDURMA.search(masum):
        hatalar.append("VAKUM: Y1 kalıbı hesap kodunu da yakalıyor (fazla geniş)")

    # V4 — Y2'nin kalıbı sınanır.
    if not ELLE_ANAHTAR.search('ForEach(["S", "A"], id: \\.self) { b in'):
        hatalar.append("VAKUM: Y2 kalıbı bilinen kusuru yakalamıyor")
    if ELLE_ANAHTAR.search("ForEach(kusaklar, id: \\.ad) { k in"):
        hatalar.append("VAKUM: Y2 kalıbı türetilmiş listeyi de yakalıyor")

    return hatalar


def main() -> int:
    dosyalar = swift_dosyalar()
    bloklar = [
        ("YASA-1 · ekranda basılan sayı `?? 0` ile uydurulamaz", y1_ekranda_uydurma(dosyalar)),
        ("YASA-2 · sunucu sözlüğü elle yazılmış anahtarla gezilemez", y2_elle_anahtar(dosyalar)),
        ("YASA-3 · yokluğun kelimesi ZeroLaw'da durur", y3_sozluk_tam()),
        ("YASA-4 · DŌJŌ ödül tablosu sunucu anahtarlarından türer", y4_dojo_turetme()),
        ("VAKUM · nöbetin kendisi ölçüyor mu", vakum()),
    ]

    kirmizi = 0
    for ad, bulgular in bloklar:
        if bulgular:
            kirmizi += len(bulgular)
            print(f"❌ {ad} — {len(bulgular)} bulgu")
            for b in bulgular:
                print(f"     · {b}")
        else:
            print(f"✅ {ad}")

    print(f"\n── taranan Swift dosyası: {len(dosyalar)}")
    if kirmizi:
        print(f"🔴 YOKLUK SIFIR GİBİ GÖRÜNÜYOR — {kirmizi} bulgu")
        return 1
    print("🟢 yokluk ile sıfır ayrı — temiz")
    return 0


# ⚠ KEŞİF DESENİ — BU SATIR AYNEN KALMALI. `tools/nobetler.sh` bir dosyanın
#   nöbet olup olmadığını `sys.exit(main())` metnini arayarak anlar. İlk hâlde
#   burada `_kod = main(); sys.exit(_kod)` yazıyordu (mutasyon koşucularının
#   deseni) ve nöbet M0 yeşil + mutasyon 12/12 olmasına rağmen HATTA HİÇ
#   BAĞLANMAMIŞTI. Koşmayan nöbet, nöbet değildir.
sys.exit(main())

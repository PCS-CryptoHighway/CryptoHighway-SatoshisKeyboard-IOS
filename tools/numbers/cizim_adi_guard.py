#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — ÇİZİM ADI (rengin adı ÇİZİLDİĞİ YERDE söylenir)

═══ NEDEN VAR — BİR KÖR NOKTA BENİ YANLIŞ ADRESE GÖNDERDİ ══════════════════
`kare_uyumu_guard` kendi başlığında kör noktasını YAZMIŞTI:

    "⚠ KÖR NOKTA, YAZILI: yerel değişkenle kurulan gradyanlar
     (`[accent, Color.brandGold]`) çözülemez — `accent` bir isim değil bir
     ifadedir. ... Bu taraf hatası KASITLI: aracın şüpheci kalması, sessizce
     aklamasından iyidir."

2026-09-15'te o kör nokta ÖLÇÜLDÜ ve "şüpheci kalmak"tan daha kötü davrandığı
görüldü: **şüphesini söylemedi, yerine OLMAYAN BİR ŞEY SÖYLEDİ.**

  · `kare_uyumu_guard` `pro` karesinde `statusAlarm` (HATA rengi) bildirdi.
  · Kaynakta Pro ekranına bağlı TEK BİR `statusAlarm` çağrısı YOK.
  · Gerçek: `ProActionPanel` gradyanı `[attackRed, actionCyan,
    reinforceGreen]` — üç YEREL TAKMA AD. Çift çözücü hiçbir çift göremedi,
    ara renkler en yakın BAŞKA token'a yazıldı.

Yani araç "okuyamıyorum" demedi, "hata rengi var" dedi. Ben de hata rengini
aramaya gittim. **Bir aracın körlüğü, yanlış bir ADRES üretiyorsa artık
şüphecilik değil YANLIŞ TANIKLIKTIR.**

⇒ Çözüm aracı gevşetmek DEĞİL: kör noktanın BESLENDİĞİ deseni kaynaktan
  kaldırmak ve bir daha doğmasını yasaklamak. 16 gradyan listesi · 6 dosya
  düzeltildi; bu nöbet o boşluğu bekler.

═══ YASALAR ════════════════════════════════════════════════════════════════
  C1  ÇİPLAK TAKMA AD YOK. Bir RENK LİSTESİNİN içinde — `colors:` ·
      `stops:` · ve içinde kanon adı geçen her köşeli parantez — aynı
      dosyada `let x = Color.token` ile kurulmuş ÇIPLAK bir takma ad
      geçemez. Rengin adı, çizildiği yerde okunabilir olmalıdır.
      ⚠ YASAK OLAN TAKMA AD DEĞİL, ADIN LİSTEDE SAKLANMASIDIR: değişken
        bildirimi serbest; yalnız renk listesinin içinde kanon adı görünür
        durmalı.
      ⚠ KAPSAM KARDEŞİNİN KAPSAMIDIR: `kare_uyumu_guard.RENK_LISTESI` neyi
        okuyorsa bu yasa da onu bekler. Dar tutulursa, kapatmak için doğduğu
        deliğin yanından geçer (mutasyon M1 bunu bir kez yakaladı).

═══ VAKUM — ARACIN BAŞARISIZLIĞI BAŞARISI GİBİ GÖRÜNEMEZ ═══════════════════
"0 ihlal" diyebilmek için önce şunlar kanıtlanır ([[feedback_vakum_basari]]):

  V1  KANON BOŞ OLAMAZ. `Color.swift` okunamazsa/deseni çürürse hiçbir
      takma ad "kanon token'ına" çözülemez ve araç her şeyi aklar.
  V2  TARANAN GRADYAN BOŞ OLAMAZ. Depoda renk listesi bulunamadıysa
      "ihlal yok" bir temizlik değil bir KÖRLÜKTÜR. Taban: `TABAN_LISTE`.
  V3  ÇIPA: bilerek bozuk bir kaynak parçası (takma adla kurulmuş gradyan)
      YAKALANMALI, ve yanındaki DÜRÜST parça (kanon adıyla kurulmuş gradyan)
      YAKALANMAMALI. İki ayrı kapı: görmezse kör, ikisini de görürse ayırt
      etmiyor demektir.

═══ KÖR NOKTA — ÖLÇÜLDÜ, YAZILDI, GİZLENMEDİ ═══════════════════════════════
Bu araç ŞUNLARI GÖRMEZ ve yeşili onları aklamaz:
  · Köşeli parantez DIŞINDA kurulan renk (`.fill(accent)`,
    `.stroke(accent)`) — tek renk; gradyan çifti üretmez, kardeş nöbetin
    çift çözücüsünü yanıltmaz. Bu yasanın konusu değil.
  · Hesaplanan renk (`badgeSlot?.frameColor`, `Color(hex: değişken)`) —
    çalışma zamanında doğar, kaynakta adı yoktur.

Koşum:
    python3 tools/numbers/cizim_adi_guard.py
    python3 tools/numbers/cizim_adi_guard.py --rapor
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
KANON_DOSYASI = KAYNAK / "Extensions&Enums/Color.swift"

# V2 zemini: depoda en az bu kadar gradyan listesi görülmeli. Bugünün
# ölçümü 100+; zemin KASTEN düşük tutuldu — amaç "hiç taramadım"ı
# yakalamak, sayıyı dondurmak değil.
TABAN_LISTE = 40

# M1-B1 (2026-09-21): token'lar tema-indeksli olunca `static let X = Color(`
# şekli `static var X: Color { … }` ile ikiye çıktı; desen ikisini de tanır.
# (Tek şekli tanıyan hâl bu nöbeti VAKUM V3a ile durdurmuştu — doğru
#  davranış: kanonu göremeyen araç koşmaz.)
KANON_TOKEN = re.compile(r'static (?:let|var)\s+(\w+)\s*(?::\s*Color\b|=\s*Color\()')
# Kuyruk yorumu desenin PARÇASI: `let accent = Color.brandCyan  // ...`
# satırını atlayan ilk sürüm, beş dosyanın beşincisini sessizce kaçırdı.
TAKMA = re.compile(
    r'^[ \t]*(?:private\s+)?(?:static\s+)?let\s+(\w+)\s*(?::\s*Color\s*)?'
    r'=\s*(?:Color|SwiftUI\.Color)\.(\w+)\s*(?://.*)?$'
)
# 🔴 KAPSAM, KARDEŞ NÖBETİN KAPSAMIYLA AYNI OLMAK ZORUNDA (mutasyon M1'in
#    bulduğu boşluk): `kare_uyumu_guard.RENK_LISTESI` `colors:` aramaz —
#    İÇİNDE `Color.x` geçen HER köşeli parantezi okur. Bu nöbet ilk yazımda
#    yalnız `colors:` sayıyordu; `stops: [.init(color: accent, ...)]` biçimi
#    dışarıda kalıyordu ve tam da o biçim `ProActionPanel`in yeni hâli.
#    Yani nöbet, kapatmak için doğduğu deliğin yanından geçiyordu.
#    ⇒ Üç kapı: `colors:` · `stops:` · içinde kanon adı geçen her liste.
LISTE = re.compile(
    r'(?:colors|stops)\s*:\s*\[([^\[\]]*)\]'
    r'|\[([^\[\]]{0,400}?Color\.[A-Za-z]\w+[^\[\]]{0,400}?)\]',
    re.S,
)


def liste_govdeleri(metin: str) -> list[str]:
    """Her eşleşmenin DOLU olan grubunu döndürür (iki alternatiften biri)."""
    return [(a or b) for a, b in LISTE.findall(metin)]

CIPA_BOZUK = """
struct Cipa: View {
    private let cipaAmber = Color.brandAmber
    var body: some View {
        Rectangle().fill(LinearGradient(colors: [cipaAmber, Color.brandGold],
                                        startPoint: .leading, endPoint: .trailing))
    }
}
"""
CIPA_DURUST = """
struct CipaDurust: View {
    private let cipaAmber = Color.brandAmber
    var body: some View {
        Rectangle().fill(LinearGradient(colors: [Color.brandAmber, Color.brandGold],
                                        startPoint: .leading, endPoint: .trailing))
    }
}
"""


def kanon_oku() -> set[str]:
    if not KANON_DOSYASI.exists():
        raise ValueError(f"kanon dosyası yok: {KANON_DOSYASI}")
    adlar = set(KANON_TOKEN.findall(KANON_DOSYASI.read_text(encoding="utf-8")))
    if not adlar:
        raise ValueError("kanonda TEK token bulunamadı — desen çürümüş")
    return adlar


def dosya_tara(metin: str, kanon: set[str]) -> tuple[list[tuple[str, str, str]], int]:
    """(ihlaller, taranan liste sayısı) döner."""
    takma = {}
    for satir in metin.split("\n"):
        m = TAKMA.match(satir)
        if m and m.group(2) in kanon:
            takma[m.group(1)] = m.group(2)

    ihlaller: list[tuple[str, str, str]] = []
    listeler = liste_govdeleri(metin)
    if takma:
        for govde in listeler:
            for ad, tok in takma.items():
                # ÇIPLAK ad: önünde nokta ya da harf YOK. `Color.brandAmber`
                # ve `colorAmberX` eşleşmez; yalnız `amber` eşleşir.
                if re.search(rf'(?<![\w.]){re.escape(ad)}\b', govde):
                    ihlaller.append((ad, tok, govde.strip().replace("\n", " ")[:70]))
    return ihlaller, len(listeler)


def main() -> int:
    rapor = "--rapor" in sys.argv

    try:
        kanon = kanon_oku()
    except ValueError as e:
        print(f"🔴 VAKUM V1 — {e}")
        return 1

    # V3 — ÇIPA: bozuğu görmeli, dürüstü görmemeli
    c_bozuk, _ = dosya_tara(CIPA_BOZUK, kanon)
    if not c_bozuk:
        print("🔴 VAKUM V3a — ÇIPADAKİ TAKMA AD GÖRÜLMEDİ. Araç kör.")
        return 1
    c_durust, _ = dosya_tara(CIPA_DURUST, kanon)
    if c_durust:
        print("🔴 VAKUM V3b — DÜRÜST GRADYAN İHLAL SAYILDI. Araç ayırt etmiyor.")
        return 1

    toplam_liste = 0
    bulgular: list[tuple[str, list]] = []
    for yol in sorted(KAYNAK.rglob("*.swift")):
        try:
            metin = yol.read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError):
            continue
        # 🔴 SÜZGEÇ DE DAR OLAMAZ: ilk yazımda burası `"colors:" not in metin`
        #    diyordu — yani `stops:` ya da çıplak `[Color.x, Color.y]` kullanan
        #    dosya HİÇ AÇILMIYORDU. Yasayı genişletip süzgeci unutmak, yasayı
        #    hiç genişletmemekle aynı kapıya çıkardı.
        if ("colors:" not in metin and "stops:" not in metin
                and "Color." not in metin):
            continue
        ihlaller, n = dosya_tara(metin, kanon)
        toplam_liste += n
        if ihlaller:
            bulgular.append((str(yol.relative_to(KOK)), ihlaller))

    if toplam_liste < TABAN_LISTE:
        print(f"🔴 VAKUM V2 — yalnız {toplam_liste} gradyan listesi tarandı "
              f"(zemin {TABAN_LISTE}). '0 ihlal' bir temizlik değil KÖRLÜK olurdu.")
        return 1

    print(f"ⓘ ÇİZİM ADI: {len(kanon)} kanon token · {toplam_liste} gradyan listesi tarandı")
    print("ⓘ ÇIPA: takma adlı gradyan görüldü ✓ · dürüst gradyan aklandı ✓")
    if rapor and not bulgular:
        print("   (her gradyan rengini adıyla çağırıyor)")

    if not bulgular:
        print("🟢 C1 — her renk listesi rengini ADIYLA çağırıyor.")
        return 0

    print(f"🔴 C1 ÇIPLAK TAKMA AD: {sum(len(v) for _, v in bulgular)} yerde "
          f"({len(bulgular)} dosya)")
    print("   Rengin adı çizildiği yerde okunmuyor; `kare_uyumu_guard`ın çift")
    print("   çözücüsü bu gradyanı GÖREMEZ ve ara renkleri YANLIŞ token'a yazar.")
    for yol, ihlaller in bulgular:
        print(f"   · {yol}")
        for ad, tok, govde in ihlaller:
            print(f"       `{ad}` → Color.{tok}   içinde: [{govde}]")
    return 1


sys.exit(main())

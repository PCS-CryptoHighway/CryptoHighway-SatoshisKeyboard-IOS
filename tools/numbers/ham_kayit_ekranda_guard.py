#!/usr/bin/env python3
"""
HAM KAYIT EKRANDA — makine kimliği, dönüştürülmeden ekrana (A5, 2026-09-15).

═══ ALET SÖZLEŞMESİ (AUTHENTICITY-KATMAN-0 §3) ═════════════════════════════

① NE ARIYOR
   Adı MAKİNE KİMLİĞİ ilan eden bir alanın (`code` · `key` · `id` · `uuid` ·
   `slug` · `type` · `kind` · `status` · `state` · `rawValue` · `identifier`)
   DOĞRUDAN `Text(...)` içine konması. Aradaki dönüştürücü yoksa ekranda
   sunucunun/veritabanının kendi kelimesi görünür — oyuncunun dili değil.

② NEREDE ARIYOR — VE NİYE BU KARDEŞİN İKİZİ DEĞİL
   `ham_kod_guard` VAR ve KAPSAMI `.strings` TABLOLARIDIR; kendi gövdesinde
   sınırı yazıyor: *"Kod adları (Swift sembolleri…) TARANMAZ."* O nöbet
   YAZILMIŞ metni ölçer. Bu nöbet KOŞARKEN BAĞLANAN değeri ölçer — aynı
   kusurun `.strings`ten geçmeyen ikinci yolu. Bir dosya orada yeşil olup
   burada kırmızı olabilir: sunucudan gelen `PARTIALLY_FILLED` hiçbir
   tabloda yazmaz.
   Ağaç: `CryptoHighway/**.swift`, yorumlar ayıklanmış.

③ NASIL YANILIR — adıyla, gizlemeden
   · **`rawValue` ÇOĞU ZAMAN MASUMDUR.** `enum Tab: String { case all =
     "All" }` biçiminde ham değer ZATEN ekran metnidir. Bu yüzden nöbet
     "ihlal" demez; ADAY der, mandalı bugünkü sayıya çakar ve YENİSİNİ
     reddeder. Bugünkü yedisinin sınıflandırması aşağıda, tek tek.
   · **Dönüştürücüsü olan çağrı KAÇAR** — `Text(görünen(x.status))`,
     `Text(AppLocale.t(x.key))`. Doğru: orada bir çeviri VAR.
   · **Dizgeleme ile kaçar** — `Text("\\(x.code)")`. Bilinçli sınır;
     dizgeleme bir dönüştürücü DEĞİLDİR ama kalıbı genişletmek `Text("…")`
     içindeki her şeyi yakalar ve nöbet gürültüye boğulur. Ayrı kalem.
   · **Ekran DİLİ borcu bu nöbetin ekseni DEĞİLDİR.** Çevrilmemiş metin
     *yalan* değil *okunmaz*; onun kendi mandalı (C14) ve tarihli hedefi var.
     Buradaki eksen: metnin KAYNAĞI oyuncunun dili mi, makinenin mi.

🔴 ÖLÇÜLMÜŞ KÖR NOKTA — BU NÖBET TEK BAŞINA A5'İ KAPATMAZ (2026-09-15)

   Ekran turu (`karne/probe/equip-alt.png`) bu nöbetin GÖREMEDİĞİ iki
   gerçek A5 kusuru buldu — LFA Ekipman ekranının rozet kartında:

       OMEGATSU_MASTER                ← Text(passive), passive bir YEREL
       omegatsuMultiplier: 34031      ← "\($0.key): …" sözlük ANAHTARI

   İkisi de `Text(<şey>.<makineAlanı>)` kalıbına UYMUYOR: biri yerel bir
   değişken, öteki dizge içine gömülmüş bir anahtar.

   ⚠ KURALI GENİŞLETMEYİ DENEDİM VE ÖLÇÜM REDDETTİ: "sözlük anahtarı
     dizgeye gömülmüş" kuralı ağaçta 3 isabet verdi ve ÜÇÜ DE MASUM
     (ikisi `t("…\(key).desc")` ile SÖZLÜK ARIYOR, biri iç `id` üretiyor).
     0 gerçek / 3 yanlış ⇒ ayırt etmeyen alet süstür (hüküm 21.143).
     `Text(yerel)` hâli ise yerel VERİ AKIŞI ister; metin taramasıyla
     çözülmez.

   ⇒ BU YÜZDEN "6 aday, hepsi sınıflı" cümlesi **"A5 tamamen ölçüldü"
     DEMEK DEĞİLDİR.** A5'in ikinci katmanı EKRAN TURUDUR (hüküm 21.147:
     metin nöbeti YAZILANI ölçer, kare GÖRÜNENİ). İkisi birlikte koşar.

④ VAKUM SINAVI
   Ağaç küçükse kırmızı · kalıp bilinen bir GERÇEK çağrıyı yakalamıyorsa
   kırmızı (çıpa: `ItemStageView` künye damgası) · dönüştürücülü masum
   biçimde susmuyorsa kırmızı.

⑤ SINIFLANDIRMA — BUGÜNKÜ YEDİ ADAY, TEK TEK ÖLÇÜLDÜ
   ① `SignalLeaderboardSheet:81  Text(tab.rawValue)`      sekme etiketi  ✅
   ② `LongShortSheet:567/576    Text(option/orderType.rawValue)` ✅ ×2
   ③ `ThresholdBackdrop:135     Text(gate.rawValue)`      eşik adı      ✅
   ④ `Inventory:317             Text(filter.rawValue)`    süzgeç adı    ✅
     — beşi de `enum … : String` ham değeri ZATEN oyuncu metni.
   ⑤ `ItemStageView:443         Text(item.itemCode)`      KÜNYE DAMGASI
     — 8pt monospace, %25 opaklık, harf aralıklı: bir SERİ NUMARASI olarak
       tasarlanmış. Kusur DEĞİL; niyetin kendisi.
   ⑥ `SignalHistorySection:219  Text(card.status)`        ✅ ÖDENDİ
     — model `// OPEN, CLOSED` diyordu; değer SUNUCUDAN ham geliyordu.
       Bugün okunabilirdi, yarın `PARTIALLY_FILLED` gelse rozet onu
       basardı. `SignalCard.statusLabel` eklendi: tanınan iki durum
       sözlükten okunur, TANINMAYAN durumda `ZeroLaw.unknown`.
   ⇒ 🔴 canlı ihlal 0 · 🟡 borç 0 · mandal 7 → **6** (ödendiği an sıkıldı).

⚠ MANDAL AYNI TURDA SIKILDI. "Cırcır ancak sıkılırsa cırcırdır": borç
  ödendiği hâlde taban 7'de bırakılsaydı, yerine yeni bir ham bağlama
  sessizce girebilirdi.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
AGAC = KOK / "CryptoHighway"

BLOK_YORUM = re.compile(r"/\*[\s\S]*?\*/")
SATIR_YORUM = re.compile(r"(^|[^:])//[^\n]*")

# 🔴 MANDAL — ölçüldü 2026-09-15, 715 dosya. Yedisi de başlıkta sınıflı.
#
# ⚠ 6 → 8 (2026-09-14) — VE BU BİR GEVŞETME DEĞİL, BİR KÖRLÜK KAPANIŞI:
#   İki saha `Text(set.rawValue.uppercased())` ve
#   `Text(line.rawValue.uppercased())` biçimindeydi; bu nöbet
#   `Text(<ifade>.rawValue)` ararken sondaki `.uppercased()` zincirini
#   EŞLEŞTİREMİYORDU, yani iki ham kimlik ekranda BAŞTAN BERİ vardı ve
#   sayıma GİRMİYORDU. Rol dili turunda `.uppercased()` söküldü (yerele
#   duyarsızdı) ve ikisi görünür oldu.
#   ⇒ Nüfus ARTMADI, GÖRÜNÜRLÜK arttı. Mandalı 6'da tutmak, var olan bir
#     borcu "yok" saymak olurdu. İkisi de mevcut kabul sınıfıyla aynı:
#     bir kimlik hattı/set adı (BUSHIDO · TEMPEST) zaten oyuncu metnidir.
#
# ⚠ 8 → 4 (2026-10-15 · iOS Blok 306, KARAR 105 b): künye damgası
#   (`ItemStageView` `Text(item.itemCode)`, ⑤) oyuncuya ham eşya kodu
#   ("ITM_001") basıyordu → artık `EsyaAdi.goster(item.name, kod:)`.
#   Aday 5 → 4 ölçüldü; mandal aynı turda sıkıldı. Vakum çıpası
#   `LongShortSheet` `Text(option.rawValue)`a (②) taşındı.
TABAN = 4

MAKINE = (r"(?:itemCode|code|key|id|uuid|slug|type|kind|status|state"
          r"|enumName|rawValue|identifier)")
HAM = re.compile(r"Text\(\s*([A-Za-z_][\w.?!\[\]]*\." + MAKINE + r")\s*\)",
                 re.IGNORECASE)

# Bilinen GERÇEK çağrı — vakum çıpası (uydurma örnek değil).
CIPA = AGAC / "NewComponents/Terminal/LongShortSheet/LongShortSheet.swift"


def yorumsuz(k: str) -> str:
    return SATIR_YORUM.sub(r"\1", BLOK_YORUM.sub("", k))


def tara() -> tuple[list[str], int]:
    dosyalar = sorted(AGAC.rglob("*.swift"))
    bulgu: list[str] = []
    for p in dosyalar:
        g = yorumsuz(p.read_text(encoding="utf-8"))
        rel = str(p.relative_to(KOK))
        for m in HAM.finditer(g):
            satir = g[:m.start()].count("\n") + 1
            bulgu.append(f"{rel}:{satir}  Text({m.group(1)})")
    return bulgu, len(dosyalar)


def vakum(bulgu: list[str], n: int) -> list[str]:
    h: list[str] = []
    if n < 400:
        h.append(f"yalnız {n} dosya görüldü — kök yanlış olabilir.")
    # YAKALAR mı? — gerçek dosyadan
    if CIPA.exists():
        g = yorumsuz(CIPA.read_text(encoding="utf-8"))
        if not HAM.search(g):
            h.append(f"bilinen ham bağlama {CIPA.name} içinde yakalanmıyor — "
                     "kalıp gerçeğe değil kendine uyuyor olabilir.")
    else:
        h.append(f"vakum çıpası düştü: {CIPA.name} yok.")
    # SUSAR mı? — dönüştürücülü biçimler aday OLMAMALI
    for masum in ('Text(gorunen(card.status))',
                  'Text(AppLocale.t(item.key))',
                  'Text(rozet(order.state))'):
        if HAM.search(masum):
            h.append(f"dönüştürücülü çağrıyı ham sayıyor (fazla geniş) — {masum}")
    return h


def main() -> int:
    bulgu, n = tara()
    vh = vakum(bulgu, n)

    print("═══ HAM KAYIT EKRANDA (A5) ═══")
    print()
    print(f"   taranan dosya : {n}")
    print(f"   aday          : {len(bulgu)}   (mandal {TABAN})")
    print()

    if vh:
        print("🔴 VAKUM SINAVI DÜŞTÜ — alet kendi kusurunu ölçemiyor:")
        for x in vh:
            print(f"   ✕ {x}")
        return 1

    for x in bulgu[:20]:
        print(f"   🔎 {x}")
    if len(bulgu) > 20:
        print(f"   … ve {len(bulgu) - 20} tane daha")

    if len(bulgu) > TABAN:
        print(f"\n🔴 HAM KAYIT MANDALI KIRILDI — {TABAN} → {len(bulgu)}.")
        print("   Yeni bir makine kimliği dönüştürülmeden ekrana bağlandı.")
        print("   Ya bir dönüştürücüden geçir (`Text(gorunen(x.status))`),")
        print("   ya sözlükten oku (`AppLocale.t(...)`), ya da niyetse")
        print("   BAŞLIKTA sınıflandır — sayı sessizce büyüyemez.")
        return 1

    print(f"\n🟢 MANDAL TUTUYOR — aday {len(bulgu)} ≤ {TABAN}")
    print("   ⚠ VE BU 'A5 ÖLÇÜLDÜ' DEMEK DEĞİL: bu nöbetin ölçülmüş bir KÖR")
    print("     NOKTASI var (başlıkta) — `Text(yerel)` ve dizgeye gömülü")
    print("     anahtar kalıba uymaz. A5'in ikinci katmanı EKRAN TURUDUR.")
    print("   ⚠ BU 'SIFIR' DEĞİL: altısı da başlıkta tek tek sınıflı —")
    print("     beşi masum `rawValue` (ham değer ZATEN oyuncu metni),")
    print("     biri künye damgası (seri numarası, niyetin kendisi).")
    return 0


sys.exit(main())

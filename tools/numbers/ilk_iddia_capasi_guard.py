#!/usr/bin/env python3
"""
İLK-İDDİA ÇAPASI NÖBETİ — çapasız bir "İLK" beyanı ÜÇÜNCÜ KEZ doğmasın
(2026-08-22, envanter PK-doktrin-18)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Oyun oyuncuya iki yerde AÇIK BİR "İLK" BEYANI yapıyor:
    `pnl.first.fall`  → "THE FIRST FALL" / "İLK DÜŞÜŞ"
    `pnl.first.edge`  → "THE FIRST EDGE" / "İLK ÜSTÜNLÜK"
Tören süresi bile buna bağlı (`(firstHurt || firstTriumph) ? 2.6 : …`).

Beyan KİMLİĞE aittir; çapası ise CİHAZA — `UserDefaults`:
    `hasSeenFirstLiquidation` · `hasSeenFirstTriumph`
Ölçüldü (2026-08-22): sunucuda kullanıcı-başına monotonik bir karşılık YOK
(`UserRingState|deepestIndex|crossedNow|getRingState` = 0 isabet; VAKUM:
`grep -c '^model ' prisma/schema.prisma` = 129, tarama gerçekten koştu).
Sonuç iki yönde de yanlış:
  A · FAZLA-İDDİA  — sil/yeniden kur ya da ikinci cihaz, AYNI hesap →
      oyuncuya "İLK DÜŞÜŞ" İKİNCİ KEZ denir.
      ✅ 2026-09-06 (20.48) KAPANDI: çapa artık SUNUCUDA da yaşıyor —
      `UserRecord` üzerinde `ceremony.firstFall` · `ceremony.firstEdge`
      (monotonik `GREATEST`, 0→1, geri dönmez). `firstFall`in geçiş anını
      SUNUCU üretir (gerçek LIQUIDATION kapanışı); iOS girişte yerel aynayı
      TOHUMLAR ve tören yereli okumaya DEVAM eder (çevrimdışı susmaz).
      ⇒ Bu nöbetin "çapasız iddia" tabanı artık YALNIZ `firstEdge`in geçiş
      anı için geçerli (eşik bir görüntü ölçeğidir, iOS'ta tek yerde yaşar).
  B · EKSİK-İDDİA  — aynı cihazda ikinci hesap (bu depoda çıkışta bu iki
      anahtarı silen tek satır yok, `removePersistentDomain` da yok) →
      GERÇEKTEN ilk düşüşünü yaşayan oyuncu töreni HİÇ görmez.
      ✅ 2026-09-06 (20.33) KAPANDI: `Service/HesapKapsami.swift` cihazdaki
      hesap DEĞİŞİNCE hesap-kapsamlı anahtarları siler (çıkışta değil — kendi
      hesabına dönen oyuncu kaybetmez; misafir→hesap bağlama uid'i korur).
      A ŞIKKI HÂLÂ AÇIK: sunucuda kullanıcı-başına monotonik halka yok.

Karar (mühürlü): halka BUGÜN kurulmuyor — zincirin yarısı hiç yoktan kötüdür.
Ama karar METİN olarak yaşarsa buharlaşır. Bu nöbet mührü ve KAPSAMI çivi ler:
kusur bilinerek AÇIK bırakıldı, o yüzden BÜYÜMESİ yasak.

⚠ HAM SAYI YANILTIR: `hasSeenFirst*` deseni bugün ÜÇ anahtar döndürür ama
üçü aynı şey değildir. `hasSeenFirstLaunchDisclaimer` bir yasal AÇILIŞ
kapısıdır — oyuncuya "ilk" diye bir şey SÖYLEMEZ, bir töreni tüketmez.
Sayıyı sınıflandırmadan çivilemek, yanlış tabanı korumak olurdu.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
1. 🔴 "İLK" İDDİA ÇAPASI kümesi TAM OLARAK ikidir: `hasSeenFirstLiquidation`,
   `hasSeenFirstTriumph`. Üçüncü bir `hasSeenFirst…` anahtarı, sınıflandırılmış
   muafiyet listesinde GEREKÇESİYLE yoksa → kırmızı.
2. 🔴 Bu iki çapa YALNIZ `PnLCelebrationOverlay.swift`te durur. İkinci bir
   yüzeye yayılması, çapasız iddiayı iki yerde söylemektir.
3. 🔴 Oyuncuya "ilk" diyen dize kümesi de TAM: `pnl.first.fall|edge` ve onları
   besleyen `pnl.lesson.firstFall|firstEdge`. Yeni bir tanesi → kırmızı.
   Hepsi EN+TR lock-step (eksik anahtar SwiftUI'da anahtarın ADINI basar).
4. 🔴 İki mühür metni YERİNDE durur — silinirse karar kaybolur ve kalem
   "hiç düşünülmemiş" diye yeniden açılır.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"
OVERLAY = KAYNAK / "Components" / "Animations" / "PnLCelebrationOverlay.swift"
DOJO = KAYNAK / "Components" / "DojoReturn" / "DojoReturnCardHost.swift"
EN = KAYNAK / "Localization" / "en.lproj" / "Localizable.strings"
TR = KAYNAK / "Localization" / "tr.lproj" / "Localizable.strings"

# ── 1. Çapalı "İLK" iddiaları (mühürlü taban — büyümesi yasak).
CAPALI_IDDIA = {"hasSeenFirstLiquidation", "hasSeenFirstTriumph"}

# ── `hasSeenFirst…` deseni taşıyan AMA "ilk" iddiası OLMAYAN anahtarlar.
#    Her giriş GEREKÇELİ; gerekçesiz muafiyet kuralın sessizce delinmesidir.
IDDIA_DEGIL: dict[str, str] = {
    "hasSeenFirstLaunchDisclaimer": (
        "Yasal açılış kapısı (risk uyarısı). Oyuncuya 'ilk' diye bir şey "
        "söylemez, tek-sefer bir TÖREN tüketmez; yanlış çapalansa en fazla "
        "uyarı tekrar gösterilir — bir iddia yalan olmaz."
    ),
}

# ── 3. Oyuncuya "ilk" diyen dizeler (tören + onu besleyen ders satırı).
ILK_DIZELER = {
    "pnl.first.fall",
    "pnl.first.edge",
    "pnl.lesson.firstFall",
    "pnl.lesson.firstEdge",
}

# ── 4. Mühür damgaları (metin kaybolursa karar kaybolur).
MUHURLER = {
    OVERLAY: "MÜHÜR — İLK-İDDİA ÇAPASI CİHAZ YERELİ",
    DOJO: 'MÜHÜR — BU HOST BİR "İLK" İDDİASI TAŞIMAZ',
}

ANAHTAR = re.compile(r"hasSeenFirst[A-Za-z]*")
ILK_CAGRI = re.compile(r'AppLocale\.t\(\s*"(pnl\.(?:first|lesson\.first)[A-Za-z.]*)"')


def kodu_ayikla(src: str) -> str:
    """Yorumları DÜŞÜR. Mühür metinleri anahtarların ADINI içerir; ayıklamayan
    bir tarayıcı mührün kendisini 'yeni bir iddia doğmuş' sanır."""
    src = re.sub(r"/\*[\s\S]*?\*/", "", src)
    cikti = []
    for satir in src.split("\n"):
        i = satir.find("//")
        if i < 0:
            cikti.append(satir)
            continue
        once = satir[:i]
        cikti.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(cikti)


def swift_dosyalari() -> list[Path]:
    return [
        y
        for y in KAYNAK.rglob("*.swift")
        if not any(p in str(y) for p in ("/build/", "DerivedData", "/Pods/"))
    ]


def dize_var(dosya: Path, anahtar: str) -> bool:
    ham = dosya.read_text(encoding="utf-8")
    return re.search(r'^"' + re.escape(anahtar) + r'" = "', ham, re.M) is not None


def main() -> int:
    ihlaller: list[str] = []

    # ═══ 🔴 VAKUM — "temiz" ile "bakamadım" aynı şekle sahiptir ═══
    for y in (OVERLAY, DOJO, EN, TR):
        if not y.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: {y.name} yok — 'bakamadım' ile 'temiz' aynı değildir.")
            return 1
    dosyalar = swift_dosyalari()
    if len(dosyalar) < 200:
        print(f"🔴 VAKUM: yalnız {len(dosyalar)} Swift dosyası görüldü — tarama kör.")
        return 1
    # Dedektör kendini sınar: bilineni YAKALAR, tuzağı yakalamaz.
    if not ANAHTAR.search('d.bool(forKey: "hasSeenFirstLiquidation")'):
        print("🔴 DEDEKTÖR KÖR: anahtar deseni bilinen örneği eşleştiremiyor.")
        return 1
    if ANAHTAR.search('d.bool(forKey: "hasSeenLastFirst")'):
        print("🔴 DEDEKTÖR GEVŞEK: desen alakasız anahtarı da yakalıyor.")
        return 1
    if not ILK_CAGRI.search('AppLocale.t("pnl.first.fall")'):
        print("🔴 DEDEKTÖR KÖR: `pnl.first.*` çağrı deseni eşleşmiyor.")
        return 1
    # Yorum ayıklayıcı gerçekten ayıklıyor mu (mühür metni koda karışmasın)?
    if "hasSeenFirstX" in kodu_ayikla('    /// örnek: hasSeenFirstX\n    let a = 1'):
        print("🔴 VAKUM: yorum ayıklayıcı çalışmıyor — mühür metni kod sayılıyor.")
        return 1

    # ═══ 1. ÇAPA KÜMESİ — sınıflandırılmış, ham sayı değil ═══
    bulunan: dict[str, list[str]] = {}
    for y in dosyalar:
        kod = kodu_ayikla(y.read_text(encoding="utf-8", errors="replace"))
        for a in set(ANAHTAR.findall(kod)):
            bulunan.setdefault(a, []).append(str(y.relative_to(IOS_KOK)))

    if not bulunan:
        print("🔴 VAKUM: HİÇ `hasSeenFirst…` anahtarı bulunamadı — desen bozulmuş "
              "ya da yol yanlış. 'Sıfır' burada iyi haber DEĞİLDİR.")
        return 1

    yeni = sorted(set(bulunan) - CAPALI_IDDIA - set(IDDIA_DEGIL))
    for a in yeni:
        ihlaller.append(
            f"`{a}` — YENİ bir tek-sefer bayrağı ({', '.join(sorted(bulunan[a]))}). "
            "Oyuncuya 'ilk' diyorsa çapası CİHAZ YERELİ olur ve yeniden kurulumda "
            "İKİNCİ KEZ söylenir; demiyorsa `IDDIA_DEGIL`e GEREKÇESİYLE yazılır. "
            "Mühürlü taban bilerek açık bırakılmış bir kusurdur — büyütülemez."
        )

    kayip = sorted(CAPALI_IDDIA - set(bulunan))
    if kayip:
        # Anahtar adı değiştiyse tören her oyuncu için SIFIRLANIR: bir sonraki
        # likidasyonda herkese toplu "THE FIRST FALL" denir.
        ihlaller.append(
            f"Çapa kaybolmuş/adı değişmiş: {', '.join(kayip)}. Anahtarı yeniden "
            "adlandırmak, MEVCUT HER OYUNCUNUN bayrağını sıfırlar → toplu sahte 'İLK'."
        )

    # ═══ 2. ÇAPA TEK YÜZEYDE DURUR ═══
    #
    # 🔴 2026-09-06 · 20.33 — B ŞIKKI KAPANDI, MÜHÜR DARALDI.
    # Bu nöbetin başlığı kusuru iki şıkta yazmıştı: A (sil/yeniden kur ya da
    # ikinci cihaz → FAZLA-iddia) ve B (*"aynı cihazda ikinci hesap … çıkışta
    # bu iki anahtarı silen tek satır yok"* → EKSİK-iddia). B artık kapalı:
    # `Service/HesapKapsami.swift` cihazdaki hesap DEĞİŞİNCE hesap-kapsamlı
    # anahtarları siler, yani ikinci hesap kendi "İLK"ini GERÇEKTEN yaşar.
    # A hâlâ AÇIK (sunucuda monotonik halka yok) — mühür orada aynen durur.
    #
    # Muafiyet bir AF DEĞİL bir ÇİVİdir (kapsam TİPTİR): kayıt dosyası çapayı
    # ancak SINIFLANDIRMA listesinde taşıyabilir; oradan çıkarsa ya da başka
    # bir yerinde geçerse nöbet yine kırmızı yanar. Böylece 20.33 düzeltmesi
    # sessizce geri alınamaz.
    # 🔴 2026-09-06 · 20.48 — A ŞIKKI DA KAPANDI. Çapa artık SUNUCUDA yaşıyor
    # (`UserRecord`: `ceremony.firstFall` · `ceremony.firstEdge`, monotonik).
    # Kapsam yine AF ile değil ÇİVİ ile genişler: çapa iki KAYIT yüzeyinde
    # geçebilir ve HER İKİSİNDE de geçmek ZORUNDADIR —
    #   · `HesapKapsami.hesapAnahtarlari`  (B şıkkı: hesap değişince silinir)
    #   · `RekorDefteri.esleme`            (A şıkkı: cihazlar arası taşınır)
    # Biri düşerse ilgili şık sessizce geri alınmış olur ⇒ kırmızı.
    KAYITLAR = {
        "HesapKapsami.swift": (KAYNAK / "Service" / "HesapKapsami.swift",
                               r"hesapAnahtarlari\s*:\s*Set<String>\s*=\s*\[(.*?)\n    \]",
                               "20.33'ün B şıkkı"),
        "RekorDefteri.swift": (KAYNAK / "Service" / "RekorDefteri.swift",
                               r"esleme\s*:\s*\[String: String\]\s*=\s*\[(.*?)\n    \]",
                               "20.48'in A şıkkı"),
    }
    kayit_metni = {}
    kayit_listesi = {}
    for ad, (yol, desen, _) in KAYITLAR.items():
        metin = yol.read_text(encoding="utf-8") if yol.exists() else ""
        kayit_metni[ad] = metin
        m = re.search(desen, metin, re.S)
        kayit_listesi[ad] = m.group(1) if m else ""

    for a in sorted(CAPALI_IDDIA & set(bulunan)):
        yabanci = []
        for d in bulunan[a]:
            if d.endswith("PnLCelebrationOverlay.swift"):
                continue
            kayit = next((ad for ad in KAYITLAR if d.endswith(ad)), None)
            if kayit:
                # yalnız SINIFLANDIRMA/EŞLEME listesinde ve TEK KEZ geçebilir
                if f'"{a}"' in kayit_listesi[kayit] and kayit_metni[kayit].count(f'"{a}"') == 1:
                    continue
                ihlaller.append(
                    f"`{a}` {kayit} içinde kayıt listesi DIŞINDA geçiyor (ya da listeden düşmüş): "
                    f"{KAYITLAR[kayit][2]} sessizce geri alınamaz."
                )
                continue
            yabanci.append(d)
        if yabanci:
            ihlaller.append(
                f"`{a}` ÜÇÜNCÜ bir yüzeye yayılmış: {', '.join(sorted(yabanci))}. "
                "Çapa yalnız törende OKUNUR ve iki KAYIT yüzeyinde adı geçer."
            )
        # ÇİVİ: her iki kayıtta da BULUNMAK zorunda.
        for kayit, (_, _, sik) in KAYITLAR.items():
            if f'"{a}"' not in kayit_listesi[kayit]:
                ihlaller.append(f"`{a}` {kayit} kaydında YOK — {sik} sessizce geri alınmış olur.")

    # ═══ 3. "İLK" DİZELERİ — küme tam + EN/TR lock-step ═══
    cagrilan: dict[str, list[str]] = {}
    for y in dosyalar:
        kod = kodu_ayikla(y.read_text(encoding="utf-8", errors="replace"))
        for k in set(ILK_CAGRI.findall(kod)):
            cagrilan.setdefault(k, []).append(str(y.relative_to(IOS_KOK)))

    for k in sorted(set(cagrilan) - ILK_DIZELER):
        ihlaller.append(
            f"`{k}` — kayıtlı olmayan bir 'ilk' beyanı ({', '.join(sorted(cagrilan[k]))}). "
            "Her 'ilk' cümlesi bir çapa iddia eder; çapa bugün cihaz yerelidir."
        )
    for k in sorted(ILK_DIZELER - set(cagrilan)):
        ihlaller.append(f"`{k}` artık hiçbir yerden çağrılmıyor — küme bayatladı, mühür güncellenmeli.")
    for k in sorted(ILK_DIZELER):
        for d, ad in ((EN, "EN"), (TR, "TR")):
            if not dize_var(d, k):
                ihlaller.append(
                    f"`{k}` {ad} tarafında YOK — eksik anahtar hata vermez, "
                    "ekrana anahtarın ADINI basar (tören ortasında)."
                )

    # ═══ 4. MÜHÜRLER YERİNDE ═══
    for y, damga in MUHURLER.items():
        if damga not in y.read_text(encoding="utf-8", errors="replace"):
            ihlaller.append(
                f"{y.name}: mühür silinmiş ('{damga[:34]}…'). Karar yalnız metin olarak "
                "yaşıyordu; silinince kusur 'hiç düşünülmemiş' gibi görünür."
            )

    if ihlaller:
        print(f"🔴 İLK-İDDİA ÇAPASI İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    ham = len(bulunan)
    print("✅ İLK-İDDİA ÇAPASI MÜHÜRLÜ")
    print(f"   · ham `hasSeenFirst…` = {ham} → SINIFLANDIRILMIŞ: "
          f"{len(CAPALI_IDDIA)} iddia çapası + {len(IDDIA_DEGIL)} iddia değil")
    print("   · iki çapa yalnız PnLCelebrationOverlay.swift'te")
    print(f"   · {len(ILK_DIZELER)} 'ilk' dizesi kayıtlı, EN+TR lock-step")
    print("   · iki mühür yerinde · A şıkkı 20.48'de KAPANDI (çapa sunucuda: ceremony.firstFall/Edge)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

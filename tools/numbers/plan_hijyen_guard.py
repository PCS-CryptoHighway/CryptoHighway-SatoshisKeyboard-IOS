#!/usr/bin/env python3
"""
PLAN HİJYEN NÖBETİ — belge koda karşı BAYATLAYAMAZ (2026-08-21, envanter [212])

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`docs/uzlastirilmis-plan-2026-08-11.md` §10 ("[ARAŞTIRILMADI] KALANLAR")
2026-08-11'de donmuştu. Kod 08-12 → 08-21 dalgalarıyla ilerledi ve 22 kalemin
10'u kapandı — ama belge hâlâ "araştırılmadı" diyordu. Yani belge her okuyanı
BİTMİŞ İŞE gönderiyordu; planın kendi kayıtlı en pahalı kusuru budur:
*"plan beni sürekli BİTMİŞ işe gönderiyordu."*

🔴 TEK SEFERLİK TEMİZLİK YETMEZ. Belge bir kez ayıklandı ve İKİ HAFTA sonra
yeniden bayatlar — çünkü onu bayatlatan şey kodun ilerlemesidir ve kod
ilerlemeye devam eder. Bu nöbet, belgedeki ÖLÇÜLEBİLİR iddiaları koda karşı
YENİDEN ÖLÇER: kod değişip belge değişmediyse KIRILIR ve hangi satırın
güncelleneceğini söyler.

⚠ Nöbetin işi belgeyi DOĞRU YAZMAK değil; belgenin SESSİZCE yanlışlaşmasını
önlemek. Kalemin kapanması iyi haberdir — ama yazıya geçmeden iyi haber değil.

═══ ÇİVİLENEN İDDİALAR (§10'da yazılı olanlar) ══════════════════════════════
Her biri belgede bir HÜKÜM olarak duruyor; burada karşılığı ölçülür.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"

SUNUCU_ADAYLARI = [
    IOS_KOK.parent / "CryptoH1" / "CryptoHighwayServer",
    IOS_KOK.parent / "CryptoHighwayServer",
]
PLAN_REL = Path("docs/uzlastirilmis-plan-2026-08-11.md")


def swift_dosyalari() -> list[Path]:
    return [
        y
        for y in KAYNAK.rglob("*.swift")
        if not any(p in str(y) for p in ("/build/", "DerivedData", "/Pods/"))
    ]


def kodu_ayikla(src: str) -> str:
    """Yorumları söker.

    ⚠ BU NÖBET İLK YAZIMDA HAM SAYIYORDU ve bu, deponun KAYITLI dersinin
    ihlaliydi: *"`grep -c repeatForever` yalancıdır; bu depo yasağı yorumda
    tekrar tekrar yazdığı için sayım şişer."* Aynı tuzak burada da patladı —
    `NSLocalizedString` için 19 isabet çıktı ve **19'unun 19'u YORUMDU**
    (çoğu *"NSLocalizedString KULLANILMAZ"* diyen kurallardı). Gerçek çağrı: 0.
    """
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


def isabet(desen: str, dosyalar: list[Path] | None = None, kod_only: bool = True) -> int:
    d = re.compile(desen)
    n = 0
    for y in dosyalar if dosyalar is not None else swift_dosyalari():
        g = y.read_text(encoding="utf-8", errors="replace")
        n += len(d.findall(kodu_ayikla(g) if kod_only else g))
    return n


def dosya(ad: str) -> Path | None:
    for y in swift_dosyalari():
        if y.name == ad:
            return y
    return None


def main() -> int:
    hepsi = swift_dosyalari()

    # ── 🔴 VAKUM 1: kaynak ağacı gerçekten okundu mu?
    # (Bu nöbetin ilk ölçümünde `grep --include=*.swift` zsh'te tırnaksız
    #  yazıldı, `no matches found` verdi ve HER KALEM 0 döndü. "0" o an
    #  "temiz" ile "bakamadım"ın aynı şekle sahip olduğu andı.)
    if len(hepsi) < 400:
        print(f"🔴 VAKUM: yalnız {len(hepsi)} swift dosyası görüldü (beklenen 500+) — yol yanlış.")
        return 1

    # ── 🔴 VAKUM 2: sayaç gerçekten sayıyor mu?
    if isabet(r"\bstruct\b") < 100:
        print("🔴 DEDEKTÖR KÖR: `struct` bile sayılamıyor.")
        return 1
    # 🔴 VAKUM 3: yorum ayıklayıcı gerçekten söküyor mu?
    if kodu_ayikla('// NSLocalizedString("x")').strip():
        print("🔴 DEDEKTÖR KÖR: yorum ayıklayıcı bozuk — sayımlar yorumla şişer.")
        return 1

    sunucu = next((a for a in SUNUCU_ADAYLARI if (a / PLAN_REL).exists()), None)
    if sunucu is None:
        print("🔴 ÖLÇÜLEMEDİ: sunucu deposundaki plan dosyası bulunamadı.")
        return 1
    plan = (sunucu / PLAN_REL).read_text(encoding="utf-8")

    b10 = plan[plan.index("## §10"):] if "## §10" in plan else ""
    if len(b10) < 2000:
        print("🔴 VAKUM: §10 bölümü bulunamadı ya da çok kısa — belge yeniden düzenlenmiş.")
        return 1

    ihlaller: list[str] = []

    def kural(no: str, kosul: bool, mesaj: str) -> None:
        if not kosul:
            ihlaller.append(f"§10 madde {no}: {mesaj}")

    # ── 6 · v3.mp4 gözlemci sızıntısı KAPALI kalmalı
    sv = dosya("SplashVideoView.swift")
    if sv is None:
        ihlaller.append("§10 madde 6: `SplashVideoView.swift` YOK — belge onu KAPANDI sayıyor.")
    else:
        g = sv.read_text(encoding="utf-8")
        # ⚠ "dosyada `removeObserver` GEÇİYOR MU" YETMEZ — mutasyon kaçtı:
        # `removeObserverXX` de o alt-dizeyi taşır. Kural, gözlemcinin
        # GERÇEKTEN kaldırıldığını görmeli: kurulan token ile kaldırılan
        # token EŞLEŞMELİ. (Aynı sınıf bu programda defalarca çıktı —
        # "gölgelenen kural = sınanmamış kural".)
        kurulan = re.search(r"(\w+)\s*=\s*NotificationCenter\.default\.addObserver", g)
        kural("6", kurulan is not None,
              "`addObserver` sonucu bir token'a atanmıyor — kaldırılacak bir tutamak kalmaz.")
        if kurulan:
            token = kurulan.group(1)
            kural("6", re.search(r"NotificationCenter\.default\.removeObserver\(\s*" + re.escape(token), g) is not None,
                  f"`{token}` gözlemcisi `removeObserver({token})` ile KALDIRILMIYOR → "
                  "sızıntı geri geldi, belge hâlâ '✅ KAPANDI' diyor.")
        kural("6", "object: nil" not in g,
              "joker `object: nil` gözlemcisi geri geldi; belge '✅ KAPANDI' diyor.")

    # ── 7 · `pushMaintenance` rotası ÖLÜ (çağıran 0). Çağıran doğarsa belge yanlışlaşır.
    cagri = isabet(r"pushMaintenance\(") - isabet(r"func pushMaintenance\(")
    kural("7", cagri == 0,
          f"`pushMaintenance` artık {cagri} yerden çağrılıyor — belge 'rota ÖLÜ' diyor. "
          "Rota canlandıysa N-11'in düzeltmesi de artık ulaşılabilir demektir; ikisi de güncellenmeli.")

    # ── 8 · SE taşma turu: belge iki sheet'i AÇIK sayıyor. Düzeltilirlerse belge güncellenmeli.
    for ad, yuk in (("SwitchAccountSheet.swift", "280"), ("DeleteItemSheet.swift", "380")):
        y = dosya(ad)
        if y is None:
            continue
        varmi = yuk in y.read_text(encoding="utf-8")
        kural("8", not varmi,
              f"{ad} artık {yuk}pt taşıyor — SE taşma kalemi kapanmış ama belge hâlâ '🔴 AÇIK' diyor.")

    # ── 13 · "IN 14 DAYS" rozeti SÖKÜLÜ kalmalı
    kural("13", isabet(r"IN 14 DAYS") == 0,
          "`IN 14 DAYS` rozeti geri geldi — belge '✅ KAPANDI' diyor. "
          "Rozet, oyunda karşılığı olmayan bir rampayı vaat ediyordu.")

    # ── 15 · RelicLore [K] mührü YERİNDE kalmalı
    rl = dosya("RelicLore.swift")
    if rl is None:
        ihlaller.append("§10 madde 15: `RelicLore.swift` YOK — belge [K] mührünü KAPANDI sayıyor.")
    else:
        g = rl.read_text(encoding="utf-8")
        kural("15", ("ÇEVRİLMEZ" in g) or ("[K]" in g),
              "`RelicLore` [K] mührü silinmiş — sınıflandırma kaydı yoksa kalem yeniden açılır.")

    # ── 17 · `lfa:state_update` TAP BAŞINA gidiyor (batch/throttle YOK).
    #    Bir throttle eklenirse 120Hz hesabı DEĞİŞİR ve belge yanlışlaşır.
    sock = sunucu / "src/features/lfa/lfa.socket.ts"
    if not sock.exists():
        ihlaller.append("§10 madde 17: `lfa.socket.ts` YOK — frekans iddiası doğrulanamıyor.")
    else:
        g = sock.read_text(encoding="utf-8")
        kural("17", "lfa:state_update" in g,
              "`lfa:state_update` yayını `lfa.socket.ts`ten kalkmış — frekans iddiası bayat.")
        kural("17", not re.search(r"\bthrottle\b|\bdebounce\b|setInterval", g),
              "`lfa.socket.ts`e throttle/debounce/interval girmiş — belge 'TAP BAŞINA, batch yok' diyor. "
              "120Hz bütçesinin girdisi değişti, sayı güncellenmeli.")

    # ── 18 · ScrollView + non-lazy ForEach: KRİTERİ AŞAN YOK.
    #
    # Kalemin ölçütü ">20 elemanlı non-lazy ForEach LazyVStack'e". Ölçüldü:
    # 25 blok var, hiçbirinin kaynağı 20'yi aşmıyor (allCases 3 · prefix(3) ·
    # yasal sections 12-15 · games.count+1 · sabit çip dizileri).
    #
    # Bu kural kapanışı KALICI kılar: sabit boyutu 20'yi AŞAN bir dizi üstünde
    # non-lazy ForEach doğarsa yakalanır. (Dinamik kaynakları statik olarak
    # sayamayız — orayı kural KAPSAMAZ ve bunu açıkça söylüyoruz; kapsamadığını
    # bilmek, kapsadığını sanmaktan iyidir.)
    buyuk_sabit = []
    for y in hepsi:
        kod = kodu_ayikla(y.read_text(encoding="utf-8", errors="replace"))
        if "ScrollView" not in kod:
            continue
        for m in re.finditer(r"ScrollView", kod):
            blok = kod[m.start() : m.start() + 2500]
            if not re.search(r"\bForEach\s*[({]", blok):
                continue
            if re.search(r"\bLazy(VStack|HStack|VGrid|HGrid)\b", blok):
                continue
            # `ForEach(0..<N` ya da `ForEach(1...N` — sabit üst sınır.
            for r2 in re.finditer(r"ForEach\s*\(\s*\d+\s*\.\.[.<]\s*(\d+)", blok):
                if int(r2.group(1)) > 20:
                    buyuk_sabit.append(f"{y.name}(0..<{r2.group(1)})")
    kural("18", not buyuk_sabit,
          f"20'den büyük SABİT aralıklı non-lazy `ForEach` doğmuş ({', '.join(buyuk_sabit)}) — "
          "belge '25 blok var, kriteri aşan YOK' diyor. `LazyVStack`e alınmalı ya da belge güncellenmeli.")

    # ── 19 · `TransparentBlurView` canlı site sayısı = 3 (belge bu sayıyı yazıyor)
    #
    # ⚠ İLK YAZIMDA ÇIKARMA YANLIŞTI ve nöbet TABANDA KIRMIZI verdi:
    # `TransparentBlurView(` sayısından `struct TransparentBlurView` sayısını
    # düşüyordum — ama BİLDİRİM SATIRINDA PAREN YOK, yani hiç sayılmamıştı.
    # Fazla düşürüp 3'ü 2 gösteriyordu. (`func pushMaintenance(` çıkarması
    # AYNI ŞEKLİ taşır ama DOĞRUDUR: orada paren var.) Doğrusu: bildiren
    # dosyayı kapsam dışı bırakmak.
    tanim = dosya("TransparentBlurView.swift")
    kullanim = isabet(r"TransparentBlurView\(", [y for y in hepsi if y != tanim])
    kural("19", kullanim == 3,
          f"`TransparentBlurView` artık {kullanim} yerde (belge 3 diyor). "
          "Sayı değiştiyse hitch ölçümünün kapsamı da değişti.")

    # ── 20 · `Text(AttributedString)+strokeWidth` kullanımı YOK (premis askıda)
    kural("20", isabet(r"AttributedString[\s\S]{0,80}strokeWidth") == 0,
          "`Text(AttributedString)+strokeWidth` kullanılmaya başlanmış — "
          "belge 'premis askıda' diyor; R5-B yeniden açıldıysa kalem de açılmalı.")

    # ── 10 · DİL DEĞİŞİMİ TAM — "yeniden açılana kadar bayat kalır" ARTIK YOK.
    #
    # §7.3 *"`NSLocalizedString` `Bundle.main` tablosunu önbelleğe alır →
    # 135 çağrı yeniden açılana kadar BAYAT kalır"* diyordu. ÖLÇÜLDÜ
    # (yorumlar sökülerek): gerçek `NSLocalizedString(` çağrısı **0**,
    # `Bundle.main.localizedString` **0**, `AppLocale.t(` **1509**.
    # `AppLocale.code` her erişimde `UserDefaults`tan OKUNUYOR ve bundle
    # önbelleği DİL KODUYLA anahtarlı → bayat kalamaz. Yani mekanizma
    # iddiası tümüyle geçersiz ve dil değişimi TAM.
    #
    # Bu kural o kazanımı çivileyip geri gidişi yakalar.
    kural("10", isabet(r"NSLocalizedString\s*\(") == 0,
          "`NSLocalizedString(` geri gelmiş — o çağrı `Bundle.main` tablosunu önbelleğe alır ve "
          "dil değişince YENİDEN AÇILANA KADAR bayat kalır. Belge dil değişiminin TAM olduğunu "
          "söylüyor; tek bir çağrı bile o cümleyi yalanlar. Yerine `AppLocale.t` kullanılır.")
    kural("10", isabet(r"Bundle\.main\.localizedString") == 0,
          "`Bundle.main.localizedString` doğrudan çağrılmış — aynı bayatlama, farklı kapı.")
    al = dosya("AppLocale.swift")
    if al is None:
        ihlaller.append("§10 madde 10: `AppLocale.swift` YOK — dil çözümünün tek kaynağı kaybolmuş.")
    else:
        g = al.read_text(encoding="utf-8")
        kural("10", re.search(r"static var code: String\s*\{", g) is not None,
              "`AppLocale.code` artık HESAPLANAN bir özellik değil — depolanmış olursa dil "
              "değişimi o değeri güncellemez ve çözüm bayat kalır.")
        kural("10", re.search(r"cache\[code\]", g) is not None,
              "`AppLocale` bundle önbelleği artık DİL KODUYLA anahtarlı değil — anahtarsız "
              "önbellek ilk dili sonsuza dek döndürür.")

    # ── SAYIM SATIRI: VARLIĞI + KENDİ İÇİNDE TUTARLILIĞI
    #
    # ⚠ İLK YAZIMDA SAYIYI DONDURUYORDU (`✅ 10 kapandı` birebir aranıyordu) ve
    # kalem kapanır kapanmaz TABANDA KIRMIZI verdi. Yanlış çivi: ilerleme
    # meşrudur, ONU yakalamak nöbetin işi değil. Doğru çivi, satırın VAR olması
    # ve dört hükmün TOPLAMININ kalem sayısını tutmasıdır — böylece bir kalem
    # sessizce düşürülürse ya da iki kez sayılırsa yakalanır, ilerleme ise geçer.
    m = re.search(r"(\d+) kalem → ✅ \*\*(\d+) kapandı\*\* · 🔴 \*\*(\d+) açık\*\* · "
                  r"⚪ \*\*(\d+) premisi[^*]*\*\* · 👤 \*\*(\d+) Reader", b10)
    if m is None:
        ihlaller.append("§10 madde sayım: sayım satırı bulunamadı ya da biçimi değişmiş — "
                        "hüküm dağılımı belgeden okunamıyor.")
    else:
        toplam, *dagitim = (int(x) for x in m.groups())
        kural("sayım", sum(dagitim) == toplam,
              f"§10 sayımı KENDİ İÇİNDE tutmuyor: {'+'.join(map(str, dagitim))} = {sum(dagitim)} "
              f"ama toplam {toplam} deniyor. Bir kalem düşürülmüş ya da iki kez sayılmış.")

    if ihlaller:
        print(f"🔴 PLAN HİJYENİ İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        print("\n   YAPILACAK: `docs/uzlastirilmis-plan-2026-08-11.md` §10'daki ilgili")
        print("   maddeyi ÖLÇÜLEN gerçeğe göre güncelle. Belge kodun gerisinde kalamaz.")
        return 1

    print("✅ PLAN HİJYENİ TEMİZ")
    print(f"   · {len(hepsi)} swift dosyası okundu (vakum korumalı)")
    print("   · §10'un ölçülebilir 8 iddiası koda karşı doğrulandı")
    print("   · kapanan kalemler kapalı, açık kalemler açık — belge kodla aynı şeyi söylüyor")
    return 0


if __name__ == "__main__":
    sys.exit(main())

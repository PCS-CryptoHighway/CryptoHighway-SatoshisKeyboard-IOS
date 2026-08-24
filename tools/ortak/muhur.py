#!/usr/bin/env python3
"""
MÜHÜR SÖZLÜĞÜ — tek kaynak (2026-08-25)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Bu depoda mühür YEDİ ayrı lehçede yazılmış (ölçüldü 2026-08-25):

    42  his:[YOK]                     ← tetik başına muafiyet
    12  MÜHÜR (<tarih>) — ÇAĞRISIZ    ← bileşen mührü
     8  i18n:[ÖLÜ]                    ← yüzey mührü (strings_doctor kanonu)
     3  🗄 ÖLÜ YÜZEY / ÖLÜ AİLE MÜHÜRÜ
     1  MÜHÜRLÜ — ÇAĞRISIZ YÜZEY
     1  MÜHÜRLÜ ÜYE — ÇAĞRISIZ
     1  MÜHÜRLÜ SLOT — ÇAĞRISIZ

Ve üç nöbet, üç ayrı sözlük kullanıyordu:
  · `muhur_envanter_guard`  → `MÜHÜR` + ISO tarih (DOĞRU, lehçeden bağımsız)
  · `dokunus_hissi_guard`   → yalnız `i18n:\\[ÖLÜ\\]`
  · `olu_bilesen_muafiyeti_guard` → `MÜHÜR \\(tarih\\) — ÇAĞRISIZ` + `i18n:\\[ÖLÜ\\]`

🔴 İKİ ÖLÇÜLMÜŞ SONUÇ:
  1. `dokunus_hissi_guard` **12 tetiği** belgelenmiş ölü yüzeylerde borç
     sayıyordu (`Market` ve altındaki 6 bileşen + `PassiveHarvestSheet`).
     Yani "130 hissiz" sayısının içinde ULAŞILAMAYAN kod vardı.
  2. `olu_bilesen_muafiyeti_guard` deponun mühürlü dosyalarının yalnız
     20'sini izliyordu; `🗄 ÖLÜ YÜZEY MÜHÜRÜ` lehçesindeki 3 dosya (`Market`,
     `CryptoMarket`, `LivePriceText`) HİÇBİR nöbetin kapsamında değildi.
     `Market` yarın canlansa 9 sessiz dokunuş geri gelirdi ve hiçbir şey
     kırmızı yanmazdı.

Bu, bu deponun kayıtlı kusur ailesidir: aynı kavram her nöbette ELDE
yeniden yazılınca lehçeler ayrışır ve nöbetler aynı gerçeği farklı okur
([[feedback_ikiz_ekran]] · [[feedback_hatirlamak_mekanizma_degil]]).
Emsal `tools/ortak/kaynak.py`: 51 ayrı `kodu_ayikla` tanımı tek kaynağa
indirilmişti — bu modül aynı işi MÜHÜR için yapar.

═══ 🔴 EN ÖNEMLİ AYRIM: MÜHÜR BİR ÖLÜM BELGESİ DEĞİLDİR ════════════════════
[[glossary_muhur]]: SEALED'ın ÜÇ anlamı var —
    A · KAZANILDI   (`SetCompletionHost`: "REJECTED-by-design")
    B · KAPI        (kilitli içerik, "Sealed.")
    C · YOK         (ölü kod)
Yalnız **C** bir ölüm belgesidir. İlk yazımım bu ayrımı yapmadı ve greedy
tarama `SetCompletionHost` ile `DojoReturnCardHost`u — ikisi de CANLI —
"ölü" ilan etti. O yüzden bu modül ölüm sözcüğü ARAR, mühür sözcüğü değil.

═══ VE İDDİA ≠ ÖLÇÜM ═══════════════════════════════════════════════════════
Mühür bir İDDİADIR; ölü olmak bir ÖLÇÜMDÜR. Bu modül ikisini AYRI tutar ve
çeliştiklerinde bunu bir BULGU olarak döndürür (`bayat`) — çünkü sessizce
bayatlayan bir muafiyet, muafiyetin en kötü hâlidir.

⚠ Ve iddianın metni okunur, lehçesi değil: `LivePriceText` "ÖLÜ AİLE MÜHÜRÜ"
taşıyor ve DÖRT çağıranı var — ilk bakışta "yalan mühür" görünür. Değil:
mühür sıfır DOĞRUDAN çağrı iddia etmiyor, dört çağıranın da tek bir ölü köke
indiğini yazıyor ve zinciri satır satır sayıyor. Ölçüm onu doğruladı.
*Bir mührü lehçesinden yargılamak, cümlesini okumamaktır.*

═══ SINIR DÜRÜSTLÜĞÜ ════════════════════════════════════════════════════════
Bu modül mührün DOĞRU olup olmadığını denetlemez — yalnız (a) hangi biçimde
yazıldığını, (b) ölüm iddia edip etmediğini, (c) iddianın ölçümle tutup
tutmadığını söyler. Gerekçenin KALİTESİ (neden ölü, diriliş şartı ne)
insan denetimidir.
"""

from __future__ import annotations

import re

# ── SÖZLÜK ───────────────────────────────────────────────────────────────────
# Damga = `MÜHÜR` sözcüğü + ISO tarih, AYNI yorum bloğunda.
# Tarih ŞART: bu deponun kayıtlı kusuru tam olarak TARİHSİZLİKTİ — "bilerek
# boşaltıldı" ile "unutuldu" aynı şekle sahipti ([[feedback_vakum_basari]]).
MUHUR_SOZ = re.compile(r'MÜHÜR')
ISO_TARIH = re.compile(r'\d{4}-\d{2}-\d{2}')

# Ölüm sözcüğü — C anlamının imzası. Bunlar olmadan mühür A ya da B'dir.
OLUM_SOZ = re.compile(
    r'ÇAĞRISIZ|ÖLÜ YÜZEY|ÖLÜ AİLE|ÖLÜ KOD|ROTA YOK|rota yok|'
    r'üretimde SIFIR|SIFIR kez doğ|SIFIR çağrı|CANLI ÇAĞRI SIFIR'
)

# YÜZEY sınıfı — dosyanın TAMAMI ulaşılamaz demektir (rota yok).
# Bileşen sınıfından (yalnız `ÇAĞRISIZ`) ayrılır çünkü İKİ FARKLI KURAL
# uygulanır: yüzey komple dışlanır, bileşen tetik başına mühürlenir.
# Ayrım keyfi değil ölçülü: bir yüzeyde 11 tetik olabilir ve her birine
# muafiyet yazmak 11 gereksiz yorum satırı üretir; bir bileşende 1-3 tetik
# vardır ve tetik başına mühür BORCU GÖRÜNÜR tutar.
YUZEY_SOZ = re.compile(r'YÜZEY|ROTA YOK|rota yok|i18n:\[ÖLÜ\]')

# `i18n:[ÖLÜ]` kendi başına dosya-düzeyi yüzey mührüdür (strings_doctor
# sözleşmesi: ilk 40 satırda, yorumda, tarihli). `MÜHÜR` sözcüğü aramaz.
I18N_OLU = re.compile(r'i18n:\[ÖLÜ\]')

# Tetik başına muafiyet — dokunuş cırcırının mührü.
HIS_YOK = re.compile(r'his:\[YOK\]')

BASLIK_SATIR = 40  # mühür ilk N satırda aranır (strings_doctor kanonu)


def damgali(blok: str) -> str | None:
    """Blok tarihli bir damga taşıyorsa özeti, taşımıyorsa None."""
    if not MUHUR_SOZ.search(blok):
        return None
    t = ISO_TARIH.search(blok)
    return f'MÜHÜR {t.group(0)}' if t else None


def muhur_bloklari(metin: str) -> list[str]:
    """Ardışık `//` satırlarından oluşan, tarihli damga taşıyan bloklar.

    Blok mantığı bilinçli: dosyanın HERHANGİ bir yerinde `MÜHÜR` görmek
    yetseydi, tek bir damga o dosyadaki alakasız sembolleri de kapatırdı —
    muafiyet MESAFEYE göre verilmiş olurdu, KARARA göre değil.
    """
    bloklar: list[str] = []
    kova: list[str] = []

    def kapat() -> None:
        if kova and damgali('\n'.join(kova)):
            bloklar.append('\n'.join(kova))

    for satir in metin.split('\n'):
        if satir.lstrip().startswith('//'):
            kova.append(satir)
            continue
        kapat()
        kova = []
    kapat()
    return bloklar


def olum_iddiasi(ham: str, stem: str) -> tuple[str, str] | None:
    """(sinif, ozet) — dosya ÖLÜ olduğunu iddia ediyorsa; yoksa None.

    sinif ∈ {'YUZEY', 'BILESEN'}:
      · YUZEY   → rota yok; dosyanın TAMAMI ulaşılamaz
      · BILESEN → çağrısız tip; dosya sayılmaya devam eder

    ⚠ `MÜHÜR`li bloklar dosyanın ADINI ANMALI. Sebep: damga dosyanın ortasında
    bir ÜYE için yazılmış olabilir (`MÜHÜRLÜ ÜYE — ÇAĞRISIZ`), ve tek bir üye
    mührü bütün dosyayı ölü ilan edemez. `i18n:[ÖLÜ]` bu şartı aramaz çünkü
    o marker'ın KAPSAMI zaten dosyadır (strings_doctor sözleşmesi).
    """
    bas = '\n'.join(ham.split('\n')[:BASLIK_SATIR])
    if I18N_OLU.search(bas):
        return 'YUZEY', 'i18n:[ÖLÜ]'
    for blok in muhur_bloklari(ham):
        if stem not in blok or not OLUM_SOZ.search(blok):
            continue
        sinif = 'YUZEY' if YUZEY_SOZ.search(blok) else 'BILESEN'
        return sinif, (damgali(blok) or 'MÜHÜR')
    return None


_ONIZLEME = re.compile(r'#Preview\b[^{]*\{.*?\n\}', re.S)
_BILDIRIM = re.compile(
    r'^\s*(?:@\w+\s+)*(?:public|private|fileprivate|internal|open)?\s*'
    r'(?:final\s+)?(?:struct|class|enum)\s+(\w+)', re.M
)


def bildirilen_tipler(kod_metni: str) -> set:
    """Dosyanın bildirdiği tip adları.

    🔴 DOSYA ADI BİR SEMBOL DEĞİLDİR — ve bu bir YANLIŞ ÖLÇÜMDEN öğrenildi
    (2026-08-25). Ulaşılabilirliği `yol.stem` ile ölçüyordum;
    `CandleStickGraph.swift` `PriceLineChart` ve `OverlayGestureView`
    bildiriyor, `CandleStickGraph` diye bir tip YOK. Motor onu "çağrısız"
    sanıp kayıtsız ölü kod ilan etti ve komşu bir mührü "yalan" gösterdi.
    Ölçüldü: **582 dosyanın 39'unda** ad ile tip ayrışıyor
    (`BuyItemSheet.swift` → `BuyItemModal`, `CustomTabBar.swift` →
    `NewCustomTabBar`, `Image+TextSheet.swift` → `Image_TextSheet` …).
    Yani stem'le ölçen bir motor 39 dosyayı SESSİZCE yanlış sınıflar.
    [[feedback_satir_referansi_curur]] ailesi: bulgu SEMBOLLE çapalanır.

    ⚠ Hiç tip bildirmeyen dosya (uzantı/`Color.swift` gibi) boş küme döner —
    ve boş küme "çağrısız" DEĞİL "ölçülemez"dir; türev genişlemesi onları
    atlar, çünkü bir uzantı üyeleriyle kullanılır, adıyla değil.
    """
    return set(_BILDIRIM.findall(kod_metni))


_CAGRI = re.compile(r'\b([A-Z]\w*)\s*\(')


def indeksle(kod: dict) -> dict:
    """Dosya başına (önizlemesiz gövde, bildirilen tipler, çağrılan adlar).

    ⚠ Bu indeks bir hız ayarı DEĞİL, bir KAPI ŞARTI — ve iki kez ölçülerek
    öğrenildi (2026-08-25):
      1. İndekssiz sürüm `bildirilen_tipler`i her çağrıda yeniden koşturdu ve
         582 dosyalık ağaçta ölçüm **10 dakikada bitmedi**.
      2. Yalnız gövdeyi önbelleğe alan ikinci sürüm bitti ama **133 saniye**
         sürdü ve pre-push bütçesini (30s) tek başına dört katına çıkardı.
         Koşucunun kendi uyarısı: *"yavaş kapı, atlanan kapıya dönüşür."*
    Bitmeyen nöbet koşmayan nöbettir; koşmayan nöbet kırmızı vermediği için
    TEMİZ görünür ([[feedback_vakum_basari]]). O yüzden çağrı taraması
    dosya başına TEK geçişe indirildi ve ulaşılabilirlik regex yerine
    KÜME ARAMASI oldu: O(n²) → O(n).
    """
    ix = {}
    for yol, k in kod.items():
        govde = _ONIZLEME.sub('', k)
        ix[yol] = (govde, bildirilen_tipler(k), set(_CAGRI.findall(govde)))
    return ix


def satir_tipleri(kod_metni: str) -> list:
    """Satır indeksi → o satırın içinde bulunduğu tip adı (yoksa None).

    Basit ve bilerek basit: Swift'te tipler dosya düzeyinde ve ardışık
    bildirilir; "üstteki en son bildirim" kuralı bu depoda ölçülerek
    doğrulandı. Süslü parantez saymak iç içe tiplerde daha doğru olurdu ama
    dize/karakter literali ve `\\{` kaçışları yüzünden yeni bir yanılma
    sınıfı açar — bu nöbetin sorduğu soru için gereğinden karmaşık.
    ⚠ SINIR: iç içe (nested) tipte en içteki değil en son bildirilen ad döner.
    """
    out, cur = [], None
    for satir in kod_metni.split('\n'):
        m = _BILDIRIM.match(satir)
        if m:
            cur = m.group(1)
        out.append(cur)
    return out


def cagiranlar(hedef, kod: dict, haric: set | None = None,
               indeks: dict | None = None) -> list:
    """`hedef` tiplerinden herhangi birini `Tip(` biçiminde çağıran dosyalar.

    `hedef` bir ad ya da ad kümesi olabilir. `#Preview` bir KULLANIM DEĞİLDİR:
    bu ayrım `SignInWithButton` mührünün kayıtlı dersi — düz "çağrı sayısı"
    ölçümü onu 1 sayıp tipi CANLI göstermişti; ölü ile canlı aynı şekle
    sahipti. Kanvas çizimi oyuncuya varmaz.

    🔴 KAPSAM SINIRI — YAZILI DURUYOR ÇÜNKÜ NEREDEYSE YANLIŞ BİR İDDİA ÜRETTİ
    (2026-08-25): bu fonksiyon YALNIZ `Tip(` biçimindeki KURUCU kullanımını
    görür. Görmedikleri:
      · singleton   `SFXManager.shared.play(...)`
      · statik üye  `ZeroLaw.dayOne` · `Normalize.scale`
      · tip anotasyonu / decode `let x: UserItem` · `[Position].self`
      · uzantı üzerinden kullanım
    Bu sınır bilinmeden "çağrısı 0 ⇒ ölü" denirse **187 dosya ölü ilan
    edilirdi** — ve o listenin neredeyse tamamı `Model/`, `Service/`,
    `ViewModel/`, `Utils/` yani deponun CANLI omurgasıydı
    ([[feedback_ham_sayi_yaniltir]]: N'i önce SINIFLANDIR).
    ⇒ Bu fonksiyon **View tipleri** için anlamlıdır; başka bir sınıf için
      kullanılacaksa kapsamı ÖNCE genişletilir.
    ⚠ Ama `olu_yuzeyler` bu sınırdan ZARAR GÖRMEZ: türev genişlemesi "hiç
    çağrısı olmayan" dosyayı zaten ATLIYOR (`if not hepsi: continue`), yani
    singleton'lar ölü kümeye asla giremez. Sınır ölçümü daraltır, yanlış
    dışlama üretmez — ve doğru başarısızlık yönü budur.
    """
    haric = haric or set()
    adlar = {hedef} if isinstance(hedef, str) else set(hedef)
    if not adlar:
        return []
    ix = indeks if indeks is not None else indeksle(kod)
    out = []
    for yol, (_govde, tipler, cagirilan) in ix.items():
        if yol in haric:
            continue
        # Sahibi kendini "çağırmış" sayılmaz: dosya-düzeyi ulaşılabilirlik
        # ölçüyoruz, ve kendi içinde sunulan bir yüzey (ör. `PurchaseScreen`
        # içindeki `StoreGuideModal`) zaten kabının ulaşılabilirliğini paylaşır.
        if yol.stem in adlar or (tipler & adlar):
            continue
        if cagirilan & adlar:
            out.append(yol)
    return out


class Sonuc:
    """`olu_yuzeyler` çıktısı — dört kova, hiçbiri sessiz değil.

    · `yuzeyler` : YÜZEY mührü taşıyan, ölçümle de ulaşılamaz dosyalar
    · `bilesenler`: BİLEŞEN mührü taşıyanlar (ulaşılamaz ama SAYILMAYA devam)
    · `turev`    : mühürsüz, yalnız ölü zincirden ulaşılan dosyalar
    · `bayat`    : mühür 'ölü' diyor ama ölçüm CANLI çağıran buluyor ← BULGU

    🔴 İKİ KÜME, İKİ SORU — ve karıştırmak sessiz bir delik açar:
      · `ulasilmaz` = "oyuncuya varır mı" (hepsi). Bayatlık hükmü buna bakar.
      · `dislanan`  = "cırcır saymalı mı" (yüzey + türev, BİLEŞEN HARİÇ).

    Bileşen mühürleri neden hâlâ sayılır: `MÜHÜR (tarih) — ÇAĞRISIZ` bir
    İNSANIN o dosyaya yazdığı karardır ve tetik başına `his:[YOK]` istemek
    borcu GÖRÜNÜR tutar. Blanket muafiyet verirsek mühür yazmak, mührün
    aradığı borcu gizler. Mühürsüz türevde ise gizlenecek bir karar yoktur —
    ulaşılamayan dokunuş hiç yaşanmaz, onu borç saymak sayıyı şişirir.
    """

    def __init__(self) -> None:
        self.yuzeyler: dict = {}
        self.bilesenler: dict = {}
        self.turev: dict = {}
        self.bayat: dict = {}

    @property
    def ulasilmaz(self) -> set:
        """Oyuncuya varmayan her şey — bayatlık hükmünün ölçüsü."""
        return set(self.yuzeyler) | set(self.bilesenler) | set(self.turev)

    @property
    def dislanan(self) -> set:
        """Cırcırın saymayacağı küme — bileşen mührü HARİÇ."""
        return set(self.yuzeyler) | set(self.turev)


def olu_yuzeyler(ham: dict, kod: dict, tur: int = 6) -> Sonuc:
    """Ölü YÜZEY kümesi + transitif türevleri + bayat mühürler.

    ⚠ ULAŞILABİLİRLİK GEÇİŞLİDİR: ölü bir yüzeyden çağrılan bileşen de
    ulaşılamaz. Ama transitif genişleme SADECE yüzey mühürlerinden başlar —
    BİLEŞEN mühürleri (`MÜHÜR (tarih) — ÇAĞRISIZ`) dışlanmaz, onların kuralı
    tetik başına muafiyettir ve o kural borcu GÖRÜNÜR tutar.

    ⚠ Ve hiç çağrısı olmayan mühürsüz dosya türev SAYILMAZ: 'çağrısız' ile
    'ölüden çağrılıyor' aynı şey değildir; ilki kayıtsız ölü koddur ve onu
    sessizce muaf tutmak bu modülün kapattığı deliğin ta kendisi olur.
    """
    s = Sonuc()

    # 🔴 SIRA ŞART — VE BU BİR YANLIŞ SUÇLAMADAN ÖĞRENİLDİ (2026-08-25).
    # İlk yazım bayatlığı ÖNCE ölçtü: her mühürlü dosyanın çağıranlarına
    # hariç tutmasız baktı ve BEŞ mührü "yalan" ilan etti. Beşi de doğruydu:
    # `MineRiftFirstPage` ← `MineRift`, o da `i18n:[ÖLÜ]`. Yani ölü bir yüzey
    # ölü bir yüzeyden çağrılıyordu.
    # Ulaşılabilirlik GEÇİŞLİDİR: ölüden ölüye giden çağrı oyuncuya varmaz —
    # ve bu ders bu depoda ZATEN kayıtlı (`olu_bilesen_muafiyeti_guard` M0'ı
    # tam bu dosyada yaşamıştı). Aynı kusur ikinci kez doğduysa ilk çözüm
    # YORUMDU ([[feedback_hatirlamak_mekanizma_degil]]) — bu kez sıranın
    # kendisi mekanizma: önce SABİT NOKTA, sonra hüküm.
    ix = indeksle(kod)
    tipler = {yol: t for yol, (_, t, _c) in ix.items()}

    for yol, h in ham.items():
        iddia = olum_iddiasi(h, yol.stem)
        if not iddia:
            continue
        (s.yuzeyler if iddia[0] == 'YUZEY' else s.bilesenler)[yol] = iddia[1]

    for _ in range(tur):
        yeni = {}
        for yol in kod:
            if yol in s.ulasilmaz or not tipler[yol]:
                continue  # tip bildirmeyen dosya (uzantı) ölçülemez
            hepsi = cagiranlar(tipler[yol], kod, indeks=ix)
            if not hepsi:
                continue  # çağrısız ≠ ölüden çağrılan
            if not cagiranlar(tipler[yol], kod, s.ulasilmaz, indeks=ix):
                yeni[yol] = 'ölü zincir'
        if not yeni:
            break
        s.turev.update(yeni)

    # ── HÜKÜM: sabit nokta kurulduktan SONRA bayatlık ölçülür.
    # Bir mühür ancak ölü kümenin DIŞINDAN çağrılıyorsa yalan söylüyordur.
    # Döngü riski yok: çekirdek yalnız İNSANIN yazdığı iddialardan kurulur,
    # türev ise "canlı çağıranı olmayan" tanımıyla eklenir — yani sabit nokta
    # tam olarak "canlı koddan ulaşılamayan" kümesidir.
    for yol, h in ham.items():
        iddia = olum_iddiasi(h, yol.stem)
        if not iddia:
            continue
        # 🔴 BAYATLIK MÜHRÜN KAPSAMINDA ÖLÇÜLÜR — dosyanın tamamında değil.
        # `SignInWithButton.swift` iki tip bildiriyor: mühürlü ölü namesake ve
        # CANLI `SignInWithCircleButton`. Dosya kümesiyle ölçen ilk sürüm
        # doğru bir mührü "yalan" ilan etti. `i18n:[ÖLÜ]` istisnadır: onun
        # kapsamı zaten DOSYADIR (strings_doctor sözleşmesi), o yüzden tüm
        # tipleriyle ölçülür.
        kapsam = (tipler[yol] or {yol.stem}) if iddia[1] == 'i18n:[ÖLÜ]' else {yol.stem}
        dis = cagiranlar(kapsam, kod, s.ulasilmaz, indeks=ix)
        if not dis:
            continue
        s.bayat[yol] = (
            f'{iddia[1]} ({iddia[0]}) — ama ölü kümenin DIŞINDAN {len(dis)} '
            f'çağıran: {", ".join(q.stem for q in dis[:4])}'
        )
        s.yuzeyler.pop(yol, None)
        s.bilesenler.pop(yol, None)
    return s


# ── KENDİNİ SINAMA (import anında) ───────────────────────────────────────────
def _kendini_sina() -> None:
    """İki yönlü: KÖR de olmamalı GEVŞEK de.

    Bu deponun kayıtlı dersi: bir aracın BAŞARISIZLIĞI başarısıyla aynı şekle
    sahip olabilir ([[feedback_vakum_basari]]). Sözlük sessizce daralırsa
    nöbetler yine yeşil basar — o yüzden sınama import'u DÜŞÜRÜR.
    """
    h = []

    # 1 · YEDİ LEHÇENİN YEDİSİ DE TANINMALI (kör olmama)
    lehce = [
        ('//  ═══ MÜHÜR (2026-08-22) — ÇAĞRISIZ · kalem PK-13 ═══\n//  Zzz', 'BILESEN'),
        ('//  ⚠️ MÜHÜRLÜ — ÇAĞRISIZ YÜZEY (2026-08-17, V26)\n//  Zzz açıklama', 'YUZEY'),
        ('//  🗄 ÖLÜ YÜZEY MÜHÜRÜ (ADIM-6, 2026-08-14) — Zzz üretimde SIFIR', 'YUZEY'),
        ('//  🗄 ÖLÜ AİLE MÜHÜRÜ (MÜHÜR 2026-08-22) — Zzz CANLI ÇAĞRI SIFIR', 'BILESEN'),
        ('//  MÜHÜRLÜ ÜYE — ÇAĞRISIZ (2026-08-24) — Zzz', 'BILESEN'),
        ('//  MÜHÜRLÜ SLOT — ÇAĞRISIZ (2026-08-24) — Zzz', 'BILESEN'),
        ('// i18n:[ÖLÜ] — 2026-08-16, ROTA YOK', 'YUZEY'),
    ]
    for metin, bek in lehce:
        got = olum_iddiasi(metin, 'Zzz')
        if got is None:
            h.append(f'SÖZLÜK KÖR: tanınmayan lehçe → {metin.splitlines()[0][:52]}')
        elif got[0] != bek:
            h.append(f'SINIF YANLIŞ: {metin.splitlines()[0][:40]} → {got[0]}, beklenen {bek}')

    # 2 · A ve B ANLAMLARI ÖLÜM SAYILMAMALI (gevşek olmama)
    #     Bu, ilk yazımın `SetCompletionHost`u ölü ilan etmesinin panzehiri.
    for metin in (
        '//  MÜHÜR (2026-08-13) — REJECTED-by-design: Zzz kararı korunur.',
        '//  MÜHÜR (2026-08-20) — Zzz kapısı: içerik kilitli, "Sealed."',
    ):
        if olum_iddiasi(metin, 'Zzz') is not None:
            h.append(f'SÖZLÜK GEVŞEK: ölüm SÖZCÜĞÜ olmadan mühür ölüm sayıldı → {metin[:52]}')

    # 3 · TARİHSİZ MÜHÜR REDDEDİLMELİ (kayıtlı kusur: tarihsizlik)
    if olum_iddiasi('//  MÜHÜR — ÇAĞRISIZ, tarih yok\n// Zzz', 'Zzz') is not None:
        h.append('SÖZLÜK GEVŞEK: tarihsiz mühür kabul edildi.')

    # 4 · BAŞKA SEMBOLÜN MÜHRÜ BU DOSYAYI KAPATAMAZ
    if olum_iddiasi('//  MÜHÜR (2026-08-22) — ÇAĞRISIZ: Baska tipi ölü.', 'Zzz') is not None:
        h.append('SÖZLÜK GEVŞEK: adı anılmayan dosya mühürlü sayıldı.')

    # 5 · BLOK SINIRI — kod satırı bloğu KESMELİ
    if len(muhur_bloklari('// MÜHÜR 2026-08-22 a\nlet x = 1\n// MÜHÜR 2026-08-23 b')) != 2:
        h.append('BLOK SINIRI KIRIK: kod satırı yorum bloğunu kesmiyor.')

    # 6 · `#Preview` KULLANIM DEĞİLDİR (SignInWithButton dersi)
    class _Y:
        def __init__(self, s): self.stem = s
    if cagiranlar('Zzz', {_Y('a'): '#Preview {\n    Zzz()\n}\n'}):
        h.append('ÖNİZLEME SAYILDI: kanvas çizimi "çağrı" sayılıyor.')
    if not cagiranlar('Zzz', {_Y('a'): 'let v = Zzz()'}):
        h.append('ÇAĞRI GÖRÜLMEDİ: gerçek kullanım sayılmıyor.')

    # 7b · SATIR → TİP eşlemesi (mühür kapsamı bunun üstünde durur)
    st = satir_tipleri('import S\nstruct A: View {\n  var b = 1\n}\nstruct B: View {\n  var c = 2\n}')
    if st[2] != 'A' or st[5] != 'B' or st[0] is not None:
        h.append(f'SATIR→TİP KIRIK: {st}')

    # 7 · DOSYA ADI ≠ TİP (39/582 dosyada ayrışıyor — sessiz yanlış sınıflama)
    if bildirilen_tipler('struct PriceLineChart: View {}') != {'PriceLineChart'}:
        h.append('BİLDİRİM OKUNMUYOR: struct adı çıkarılamıyor.')
    if bildirilen_tipler('final class FooVM: ObservableObject {}') != {'FooVM'}:
        h.append('BİLDİRİM DAR: `final class` tanınmıyor.')
    # Sahibi kendi kullanımıyla "çağrılmış" görünmemeli.
    if cagiranlar('Zzz', {_Y('baskaAd'): 'struct Zzz: View {}\nlet a = Zzz()'}):
        h.append('SAHİP SAYILDI: tipi bildiren dosya kendi çağıranı sayılıyor.')
    # Ters yön: stem tutmasa da bildirilen tip üzerinden çağrı görülmeli.
    if not cagiranlar({'Zzz'}, {_Y('baskaDosya'): 'let a = Zzz()'}):
        h.append('TİP KÜMESİ KÖR: küme biçimindeki hedef aranmıyor.')

    if h:
        raise AssertionError(
            'muhur.py KENDİNİ SINAMADA DÜŞTÜ — sözlük bozuk, hiçbir nöbet '
            'güvenilir değil:\n  · ' + '\n  · '.join(h)
        )


_kendini_sina()

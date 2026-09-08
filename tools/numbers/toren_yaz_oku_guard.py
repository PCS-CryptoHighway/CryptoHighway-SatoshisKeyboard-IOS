#!/usr/bin/env python3
"""
TÖREN BAYRAĞI NÖBETİ — exclusion protokolü YARIM kalamaz (2026-08-22)

═══ 🔴 ÖNCE: BU NÖBETİN İSTENEN HÂLİ VAKUMDU ════════════════════════════════
Sipariş şuydu: *"`CelebrationExclusion.<X>Active =` ATAMASI yapan HER dosyada
en az bir OKUMA aranır; yaz-ama-okuma varsa exit 1."*

ÖLÇTÜM, ÇÜRÜDÜ. Temiz ağaçta yaz-ama-okuma **7 dosyada** var ve altısı
kusursuz:

    LFAStore · FounderPeakViewModel      → `didSet` türetilmiş AYNA
    DisclaimerModal · NewTerminalView ·
    ItemStageView · FightBoutView        → `.onAppear`/`.onDisappear` FENERİ
    PurchaseScreen                       → para-yüzeyi feneri (gerekçesi yazılı)

Bunlar tören SUNMAZ; sadece "buradayım" der. Sormaları gereken bir şey yok.
O kapı ilk koşuşunda 7 kırmızı basar, altısı düzeltilemez (kusur değil ki),
ve nöbet doğduğu gün susturulurdu.

⚠ DAHA KÖTÜSÜ: istenen kapı deponun KENDİ YAZILI YASASINA ters. Kayıt dosyası
`Utils/CelebrationExclusion.swift` mekanizma 3(a)'yı tanımlarken emsal olarak
`PurchaseAscensionHost`u ADIYLA anıyor: *"SORMA — Kullanıcının kendi tetiklediği
SONUÇ ekranı (satın alma tacı, Omegatsu sonucu). Bekleyecek olan taraf
DİĞERLERİDİR."* Ve aynı blok bu yanılgıyı önceden bildiriyor: *"2026-08-11
denetimi — katman temiz çıktı, ama AYRIM YAZILI DEĞİLDİ; o yüzden 'boşluk'
gibi görünüyordu."*

Okun yönü tersine çevrilmiş. Canlı hataya yol açan desen (build 205,
DojoHandoffHost) **BEKLEYİP KENDİNİ İLAN ETMEMEK**tir — ilan edip beklememek
değil. Bu nöbet gerçek yasaları çiviler.

═══ ÇİVİLENEN ÜÇ YASA ═══════════════════════════════════════════════════════
1. SET/CLEAR EŞLEŞMESİ — bir bayrağı literal `true` yapan dosya onu literal
   `false` da yapmalı. Kayıt dosyasının kendi uyarısı: *"bu bayrak `true` kalıp
   temizlenmezse TÜM auto-present törenler sessizce ölür — kapsam kaybının en
   pahalı biçimi."* Türetilmiş atama (`= y != nil`, `= isPresented`, `= open`)
   MUAF: iki kenar tek ifadeden doğar, kaçak yapısal olarak imkânsız.

2. MEKANİZMA-3 GEREKÇESİ YAZILI — tören SUNAN (imperatif `present` yolunda
   bayrak yakan) ama hiçbir bayrak OKUMAYAN host, sormama gerekçesini YAZMAK
   zorunda. Doktrinin kendi şartı: *"SORMA — ama YALNIZ şu üç gerekçeden biriyle
   ve YAZARAK."* Fener (`.onAppear`/`.onDisappear`/`didSet` kapanışı) bu yasanın
   DIŞINDA — o seçim yapmıyor, sadece durum aynası.

3. GEREKÇE GERÇEĞE BAĞLI — mekanizma-3 host'unun ilan ettiği bayrağı en az bir
   BAŞKA dosya okumalı. "Bekleyecek olan diğerleridir" bir prose iddiasıdır;
   diğerleri gerçekten bekliyor mu, ÖLÇÜLÜR. Okuyucular yok olursa gerekçe
   çürür ve host yeniden ele alınmalıdır. (Yasa 2'yi salt yorum-arama
   olmaktan çıkaran madde budur.)

═══ KAPSAM ══════════════════════════════════════════════════════════════════
Dosya-agnostik: `./CryptoHighway` altındaki HER `.swift`. Elle liste YOK —
yeni tören host'u eklendiği an kapsama girer.

Kullanım: python3 tools/numbers/toren_yaz_oku_guard.py [--kok DIZIN]
Çıkış   : ihlal 1 · vakum/altyapı hatası 2 · temiz 0
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
VARSAYILAN_KOK = IOS_KOK / "CryptoHighway"
KAYIT_ADI = "CelebrationExclusion.swift"

# Fener bağlamları — bunlar tören SUNMAZ, durum aynasıdır (yasa 2 dışı).
FENER_KAPANIS = ("onappear", "ondisappear", "didset", "onchange", "willset")

# Gerekçe yorumunun gerçekten mekanizmayı işaret ettiğine dair çapa.
GEREKCE_CAPA = ("celebrationexclusion", "mekanizma", "exclusion", "quietforautopresent")
GEREKCE_ASGARI_SATIR = 3   # etiket değil, GEREKÇE — tek satırlık başlık yetmez
GEREKCE_PENCERE = 40       # atamanın kaç satır üstüne kadar bakılır


def maskele(src: str) -> str:
    """Yorum ve dize içeriğini AYNI UZUNLUKTA boşluğa çevirir.

    Uzunluk korunur ki offset'ler kaymasın — ham metinle maskeli metin aynı
    koordinat sisteminde kalsın (parantez eşlemesi buna dayanıyor).
    Bir kusuru ANLATAN yorum, kusurun kendisi sayılmasın diye şart.
    """
    out = list(src)
    i, n = 0, len(src)
    while i < n:
        c = src[i]
        if c == "/" and i + 1 < n and src[i + 1] == "/":
            while i < n and src[i] != "\n":
                out[i] = " "
                i += 1
        elif c == "/" and i + 1 < n and src[i + 1] == "*":
            while i < n and not (src[i] == "*" and i + 1 < n and src[i + 1] == "/"):
                if src[i] != "\n":
                    out[i] = " "
                i += 1
            for j in range(i, min(i + 2, n)):
                out[j] = " "
            i += 2
        elif c == '"':
            out[i] = " "
            i += 1
            while i < n and src[i] != '"' and src[i] != "\n":
                if src[i] == "\\" and i + 1 < n:
                    out[i] = " "
                    i += 1
                if i < n:
                    out[i] = " "
                    i += 1
            if i < n and src[i] == '"':
                out[i] = " "
                i += 1
        else:
            i += 1
    return "".join(out)


def kapsayan_kapanis(maskeli: str, offset: int) -> str:
    """Atamayı saran EN İÇTEKİ açık `{`in etiketini döndürür.

    Satır yakınlığıyla değil PARANTEZ EŞLEMESİYLE bulur: `.onAppear {` ile
    atama arasına sekiz satır girse de bağlam doğru kalır (ItemStageView'de
    fiilen sekiz satır var — yakınlık sezgisi orada yanılıyordu).
    """
    derinlik = 0
    i = offset - 1
    while i >= 0:
        c = maskeli[i]
        if c == "}":
            derinlik += 1
        elif c == "{":
            if derinlik == 0:
                bas = maskeli.rfind("\n", 0, i)
                return maskeli[bas + 1:i].strip().lower()
            derinlik -= 1
        i -= 1
    return ""


def gerekce_var(ham: str, satir_no: int) -> bool:
    """Atamanın üstünde GERÇEK bir gerekçe bloğu var mı?

    Şart iki katlı: (a) mekanizmayı adıyla anan bir çapa, (b) en az üç yorum
    satırı. Tek satırlık `// exclusion` etiketi gerekçe DEĞİLDİR.
    """
    satirlar = ham.splitlines()
    bas = max(0, satir_no - 1 - GEREKCE_PENCERE)
    pencere = satirlar[bas:satir_no - 1]
    yorumlar = [s.strip() for s in pencere if s.strip().startswith("//")]
    if len(yorumlar) < GEREKCE_ASGARI_SATIR:
        return False
    return any(capa in " ".join(yorumlar).lower() for capa in GEREKCE_CAPA)


HIT = re.compile(r"CelebrationExclusion\.([A-Za-z_]\w*)[ \t]*(==?)?")


def dosyayi_coz(yol: Path):
    ham = yol.read_text(encoding="utf-8", errors="replace")
    maskeli = maskele(ham)
    yazma: dict[str, list[tuple[str, int, int]]] = {}   # bayrak -> [(deger, satir, offset)]
    okuma: set[str] = set()
    for m in HIT.finditer(maskeli):
        ad, op = m.group(1), m.group(2)
        if op == "=":                      # ATAMA ('==' karşılaştırmadır, okuma sayılır)
            kuyruk = maskeli[m.end():m.end() + 24].strip()
            deger = kuyruk.split()[0].rstrip("}").strip() if kuyruk else "?"
            satir = maskeli.count("\n", 0, m.start()) + 1
            yazma.setdefault(ad, []).append((deger, satir, m.start()))
        else:                              # OKUMA
            okuma.add(ad)
    return ham, maskeli, yazma, okuma


def main() -> int:
    argv = sys.argv[1:]
    kok = VARSAYILAN_KOK
    if "--kok" in argv:
        kok = Path(argv[argv.index("--kok") + 1]).resolve()

    dosyalar = sorted(p for p in kok.rglob("*.swift") if "/build/" not in str(p))

    # ═══ VAKUM KORUMASI — aracın BAŞARISIZLIĞI başarısıyla aynı şekle sahip
    # olmasın. Boş tarama `all([])` ile YEŞİL yanar; burada 2 ile ölür.
    if not dosyalar:
        print(f"🔴 VAKUM: `{kok}` altında hiç .swift yok — nöbet hiçbir şey ölçmedi.")
        return 2

    kayit = next((p for p in dosyalar if p.name == KAYIT_ADI), None)

    yazanlar = []
    tum_okuma: dict[str, set[Path]] = {}
    for f in dosyalar:
        ham, maskeli, yazma, okuma = dosyayi_coz(f)
        for ad in okuma:
            tum_okuma.setdefault(ad, set()).add(f)
        if yazma:
            yazanlar.append((f, ham, maskeli, yazma, okuma))

    if not yazanlar:
        print(f"🔴 VAKUM: `{kok}` altında `CelebrationExclusion` yazan TEK dosya yok — "
              "konu buharlaşmış ya da sembol yeniden adlandırılmış; nöbet körleşti.")
        return 2

    ihlaller: list[str] = []

    # ── YASA 0 (ön koşul): doktrin bloğu duruyor mu? Yasa 2 ona dayanıyor.
    if kayit is not None:
        kayit_ham = kayit.read_text(encoding="utf-8", errors="replace")
        if "SORMA" not in kayit_ham or "quietForAutoPresent" not in kayit_ham:
            ihlaller.append(
                f"{KAYIT_ADI}: mekanizma doktrini (3 mekanizma / `quietForAutoPresent`) "
                "kaybolmuş — bu nöbetin dayandığı yasa silinmiş, yeniden yazılmadan "
                "muafiyetlerin hiçbiri geçerli değil."
            )

    mekanizma3 = []   # (dosya, bayrak, satir)

    for f, ham, maskeli, yazma, okuma in yazanlar:
        ad_kisa = str(f.relative_to(kok)) if f.is_relative_to(kok) else f.name

        # ── YASA 1: set/clear eşleşmesi
        for bayrak, kayitlar in yazma.items():
            degerler = {d for d, _, _ in kayitlar}
            if "true" in degerler and "false" not in degerler:
                turetilmis = [d for d in degerler if d not in ("true", "false")]
                if turetilmis:
                    continue  # türetilmiş ifade iki kenarı birden taşır
                satir = next(s for d, s, _ in kayitlar if d == "true")
                ihlaller.append(
                    f"{ad_kisa}:{satir}: `{bayrak}` literal `true` yapılıyor ama bu dosyada "
                    "HİÇ `false` yok — bayrak asılı kalırsa TÜM auto-present törenler "
                    "sessizce ölür (kayıt dosyasının kendi uyarısı)."
                )

        # ── YASA 2: tören SUNAN + hiç okumayan → gerekçe YAZILI olmalı
        if okuma:
            continue
        for bayrak, kayitlar in yazma.items():
            for deger, satir, offset in kayitlar:
                if deger != "true":
                    continue
                kapanis = kapsayan_kapanis(maskeli, offset)
                if any(fk in kapanis.replace(" ", "") for fk in FENER_KAPANIS):
                    continue  # FENER — tören sunmuyor, durum aynası
                mekanizma3.append((ad_kisa, bayrak, satir))
                if not gerekce_var(ham, satir):
                    ihlaller.append(
                        f"{ad_kisa}:{satir}: tören SUNAN host `{bayrak}`i yakıyor, hiçbir "
                        "bayrak OKUMUYOR ve sormama gerekçesi YAZILI DEĞİL. Doktrin şartı: "
                        "\"SORMA — ama YALNIZ şu üç gerekçeden biriyle ve YAZARAK.\""
                    )

    # ── YASA 3: mekanizma-3 gerekçesi GERÇEĞE bağlı mı? (dış okuyucu var mı)
    for ad_kisa, bayrak, satir in mekanizma3:
        disaridan = {p for p in tum_okuma.get(bayrak, set()) if p.name != Path(ad_kisa).name}
        if not disaridan:
            ihlaller.append(
                f"{ad_kisa}:{satir}: `{bayrak}` ilan ediliyor ama BAŞKA HİÇBİR DOSYA okumuyor — "
                "\"bekleyecek olan diğerleridir\" gerekçesi ÇÜRÜK; host ya okumalı ya da "
                "bayrağı kaldırmalı (boşluğa ilan)."
            )

    # ══ YASA 4 · KAFESİN TEPESİ MANDALLI (2026-09-08, PK-gorsel-16) ═══════
    #
    # 🔴 KUSUR NEYDİ — VE İDDİA KORUNAN DOSYANIN İÇİNDE YAZILIYDI.
    # `PurchaseAscensionHost` bayrağı YAZIYOR ama OKUMUYOR; bu bilinçli ve
    # gerekçesi ölçülerek yazılmış (okuma eklemek töreni HİÇ İNDİRMEZ:
    # `moneySurfaceActive` ekran açıkken yanıyor, `.purchaseAscension` o
    # sırada post ediliyor; ayrıca karşılıklı bekleme ÇEVRİM kurardı).
    # Ve o gerekçe şunu İDDİA EDİYORDU:
    #     "KAPI: toren_yaz_oku_guard.py bu gerekçenin silinmesini VE bize yol
    #      veren okuyucuların yok olmasını kırmızıya çevirir."
    #
    # 2026-09-08'de MUTASYONLA ÖLÇÜLDÜ: çevirmiyordu. Gerekçe silindi → yeşil.
    # Yol veren okuyucu 6'dan 5'e düştü → yeşil. Yazma tamamen kalktı → yeşil.
    # Yani korunan dosya, kendisini koruduğu söylenen kapı hakkında YANLIŞ bir
    # şey söylüyordu ([[feedback_dolu_alan_dogru_deger_degil]]: alan dolu,
    # değer bozuk). Bu blok o iddiayı DOĞRU hâle getirir.
    TEPE_DOSYA = IOS_KOK / "CryptoHighway/Components/Animations/PurchaseAscensionHost.swift"
    TEPE_BAYRAK = "purchaseAscensionActive"
    TEPE_CAPA = "NEDEN OKUMUYOR"
    TEPE_TABAN = Path(__file__).with_name("toren_tepe_taban.json")

    if not TEPE_DOSYA.exists():
        ihlaller.append(
            f"YASA 4 · kafesin tepesi ({TEPE_DOSYA.name}) DİSKTE YOK — muafiyetin öznesi "
            "kayboldu; bu blok kaldırılmalı ya da dosya geri gelmeli.")
    else:
        tepe_ham = TEPE_DOSYA.read_text(encoding="utf-8", errors="replace")
        if TEPE_CAPA not in tepe_ham:
            ihlaller.append(
                f"YASA 4 · GEREKÇE KAYIP: {TEPE_DOSYA.name} artık `{TEPE_CAPA}` çapasını "
                "taşımıyor. Yaz-ama-okuma muafiyeti YALNIZ yazılı gerekçeyle yaşar.")
        if f"{TEPE_BAYRAK} = true" not in tepe_ham:
            ihlaller.append(
                f"YASA 4 · TEPE İLAN ETMİYOR: {TEPE_DOSYA.name} `{TEPE_BAYRAK} = true` "
                "yazmıyor. Kafesin tepesi ilan etmezse altı okuyucu boşluğa bakar.")
        okuyanlar = {p for p in tum_okuma.get(TEPE_BAYRAK, set())
                     if p.name != TEPE_DOSYA.name}
        n_okur = len(okuyanlar)
        taban = json.loads(TEPE_TABAN.read_text(encoding="utf-8")) if TEPE_TABAN.exists() else None
        if taban is None:
            TEPE_TABAN.write_text(json.dumps({"yolVerenOkuyucu": n_okur}, ensure_ascii=False,
                                             indent=1) + "\n", encoding="utf-8")
            print(f"ⓘ YASA 4 TABANI DOĞDU: yol veren okuyucu {n_okur}")
        elif n_okur < taban["yolVerenOkuyucu"]:
            ihlaller.append(
                f"YASA 4 · YOL VEREN OKUYUCU AZALDI: taban {taban['yolVerenOkuyucu']}, "
                f"şimdi {n_okur}. Tek yönlü kafesin tepesi, kendisine yol verenler "
                "eridikçe anlamını kaybeder — muafiyetin DAYANAĞI budur.")

    if ihlaller:
        print(f"🔴 TÖREN BAYRAĞI PROTOKOLÜ KIRIK: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    n_yaz = len(yazanlar)
    n_bayrak = len({b for _, _, _, y, _ in yazanlar for b in y})
    print("✅ TÖREN BAYRAĞI PROTOKOLÜ TAM")
    print(f"   · {len(dosyalar)} swift tarandı · {n_yaz} yazan dosya · {n_bayrak} bayrak")
    print("   · yasa 1 set/clear: literal `true` yapan her dosya `false` da yapıyor")
    print(f"   · yasa 2 mekanizma-3 gerekçesi yazılı: {len(mekanizma3)} sunan-host")
    for ad_kisa, bayrak, satir in mekanizma3:
        okur = len({p for p in tum_okuma.get(bayrak, set()) if p.name != Path(ad_kisa).name})
        print(f"       – {ad_kisa}:{satir} `{bayrak}` → {okur} dış okuyucu yol veriyor")
    print("   · yasa 3 ilan boşluğa gitmiyor (her mekanizma-3 bayrağının dış okuyucusu var)")
    print("   ⚠ KAPSAM: fener (`onAppear`/`didSet`) yasa 2 dışında — durum aynası, tören sunmaz.")
    return 0


if __name__ == "__main__":
    sys.exit(main())

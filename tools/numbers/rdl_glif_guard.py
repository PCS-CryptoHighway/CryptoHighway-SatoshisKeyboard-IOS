#!/usr/bin/env python3
"""
RDL GLİF NÖBETİ — ham emoji/dingbat OYUNCUNUN EKRANINDA YAŞAMAZ.
(2026-08-22, PK-gorsel-20)

═══ KUSUR NEYDİ ═══════════════════════════════════════════════════════════════
Ölçüldü: `CryptoHighway/` altında, YORUM DIŞI string literallerinde 19 piktograf
isabeti vardı. Bunların 11'i oyuncunun gördüğü SÜS glifiydi:

  · `Components/Signal/SignalReactionsBar.swift` — `["⚡️", "🪖", "🔥"]` dizisi
    `Text(emoji)` ile DOĞRUDAN basılıyordu; oyuncu sistem emoji fontunu
    görüyordu, RDL yüzeyini değil.
  · `View/Main/Streak/StreakTutorialSheet.swift` — 8 madde işareti ham glifti
    (`⚙` ×3, `⚠` ×2, `✦` ×3) ve `Text(marker)` ile basılıyordu.

RDL "SF Symbol veya RDL token" der. Ve bu kozmetik DEĞİL: `⚙` (U+2699) ile
`⚠` (U+26A0) Unicode'da `Emoji=Yes` taşır — metin fontunda glif bulunmazsa iOS
RENKLİ EMOJİ sunumuna düşer ve 11pt cyan bir madde işareti aniden renkli bir
emojiye dönüşür. Aynı ekran iki cihazda iki türlü görünür.

Bu sayının artmasını engelleyen HİÇBİR ŞEY yoktu: `tools/` altında onlarca
nöbet vardı, EKRANA BASILAN GLİFE bakan SIFIRDI.

═══ NEDEN İZİN LİSTESİ DOSYA-KAPSAMLI — GLİF-GENELİ DEĞİL ═════════════════════
🔴 Bu nöbetin İLK tasarımı "seremoni glifleri `✦`/`◇` muaftır" diyordu. O
tasarım DOĞUŞTAN ÖLÜYDÜ: `StreakTutorialSheet`teki 3 adet `("✦", …)` isabeti —
yani nöbetin yakalamak için var olduğu kusurun dörtte biri — glif-geneli bir
muafiyetle SESSİZCE beyaza alınırdı. Kapı, yakaladığını iddia ettiği kusur
dururken de yeşil kalırdı.

Bu yüzden muafiyet GLİFE değil, (DOSYA + ÇAPA SEMBOLÜ) çiftine verilir. Aynı
glif bir dosyada meşru, diğerinde ihlaldir; izin listesi bunu ayırt edebilmek
ZORUNDADIR. Çapa satır numarası DEĞİL sembolüdür — satır sessizce kayar ve
muafiyeti yanlış isabete taşırdı ([[feedback-satir-referansi-curur]]).

═══ TEL SÖZLEŞMESİ — EMOJİ BURADA SÜS DEĞİL, KİMLİK ═══════════════════════════
`SignalReactionsBar`in üç emojisi yalnız görsel değil, SUNUCU SÖZLEŞMESİDİR:
`CryptoHighwayServer/src/features/mission/mission.schema.ts` SEMBOL
`VALID_EMOJIS`, `POST /intel/{id}/react` gövdesini bu üç değere karşı doğrular;
başka bir değer 400 döner. Yani "emojiyi SF Symbol'e çevirmek" düzeltme değil,
REGRESYON olurdu.

Düzeltme TEL ile RENDER'ı ayırdı: `wire` sunucuya AYNEN gider, `symbol` yalnız
çizilir. Bu ayrım tek başına SESSİZCE çürüyebilir (iki depo, iki ajan, tek
sözleşme) — bu yüzden nöbetin ikinci ayağı İKİ DEPOYU AYRI AYRI OKUYUP
karşılaştırır. Üçüncü bir kopya TUTULMAZ: nöbetin içine "beklenen liste"
yazmak, kaçınılmaz olarak üçüncü bir gerçeğe ayrışacak üçüncü bir sözlük
olurdu. Karşılaştırma iki KAYNAĞIN kendisi arasındadır.

═══ VAKUM KORUMASI — ÇAPA GÜNÜN DURUMUNA DEĞİL, DEDEKTÖRE ATILIR ══════════════
Bu aracın BAŞARISIZLIĞI başarısıyla aynı şekle sahip olabilirdi: yol yanlışsa
ya da lexer kırılırsa tarama 0 isabet döner ve "hiç ham glif yok, tebrikler"
derdi ([[feedback-vakum-basari]]).

Ama "bugün 11 isabet olmalı" diye çapalamak da YANLIŞTIR: o çapa, kusur
düzeltildiği gün KIRILIR — düzeltmeyi CEZALANDIRAN bir kapı olurdu. Bu oturumda
tam olarak bu hata ölçüldü (bir nöbet `expect(MOUNT_KONUMU).toBe(-1)` yazmıştı
ve mount inince kırıldı).

Bu yüzden vakum çapası SENTETİK GİRDİYLE atılır: dedektöre, diskteki ağaçtan
BAĞIMSIZ, elde yazılmış kaynak parçaları verilir ve hem YAKALAMASI hem de
YAKALAMAMASI gerekenler tek tek sınanır (`_kendini_sina`). Bu, "bugün ağaç
temiz" ile "dedektör ölü"yü ayırır — ağaç tamamen temizlendiğinde bile
sentetik sınav çalışmaya devam eder.

═══ NEDEN KENDİ YORUM SOYUCUSU ════════════════════════════════════════════════
Bir yorum KODU TAKLİT EDEBİLİR: bu dosyanın kendi başlığı bile `"⚡️"` ve `"✦"`
dizelerini onlarca kez geçiriyor. Yorum ayıklanmazsa nöbet kendi
dokümantasyonunu "ihlal" sayardı — kapının kendi kurulumunu ölçmesi.

`rdl_alert_guard.py` · `sheet_zinciri_guard.py` · `izin_istemi_guard.py`
soyucularının hepsi dosya sonunda `sys.exit(main())` çağırır; `import` etmek o
nöbeti ÇALIŞTIRIP süreci öldürür (`rdl_alert_guard` ayrıca taban dosyasını
YAZAR). `izin_istemi_guard.py` bu kararı zaten kayda geçirmiş; aynı emsal
izlendi. Buradaki lexer ayrıca farklı bir iş yapar: yerinde boşaltmaz,
literalleri ÇIKARIR.

Kullanım:  python3 tools/numbers/rdl_glif_guard.py
Çıkış   :  0 yeşil · 1 ihlal/sözleşme kırılması · 2 vakum (araç kırık)
"""

import os
import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar, ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

KOK = Path(__file__).resolve().parents[2]
TARAMA_KOKU = "CryptoHighway"

# Tarama eşiği: bu depoda 500+ .swift var. Bunun çok altı = yol yanlış.
EN_AZ_DOSYA = 300

AYRAC = " · "

# ── Günlük/hata ayıklama satırları oyuncunun ekranı DEĞİLDİR.
LOG_DESENI = re.compile(r"(?:^|[^A-Za-z0-9_.])(?:print|debugPrint|NSLog|os_log)\s*\(")


# ═══ 1. PİKTOGRAF TANIMI ═══════════════════════════════════════════════════════
#
# Yalnız RESİM-GLİF aralıkları. Düz TİPOGRAFİK karakterler KASITLA dışarıda:
#   `•` U+2022 · `◦` U+25E6 · `◇` U+25C7 · `→` U+2192 · `=` U+003D
# Bunlar `Emoji=No` taşır, emoji sunumuna düşemezler ve metin dizgisinin
# parçasıdır. Onları da ihlal saymak nöbeti gürültüye boğar ve — daha kötüsü —
# gerçek isabetleri 2000 yanlış isabetin içinde görünmez kılardı (ilk ölçümde
# tam olarak bu oldu: geniş aralıklarla 2057 "isabet", daraltınca 19).
def _piktograf_mi(ch: str) -> bool:
    o = ord(ch)
    return (
        0x2600 <= o <= 0x27BF        # Misc Symbols + Dingbats: ⚙ ⚠ ✦ ⚡ ★
        or 0x2B00 <= o <= 0x2BFF     # Misc Symbols & Arrows
        or 0x1F000 <= o <= 0x1FAFF   # emoji düzlemleri (bayraklar dâhil)
        or o == 0xFE0F               # VS16 — emoji sunumunu ZORLAYAN seçici
    )


def _piktograflar(metin: str) -> str:
    """Metindeki piktografları, GÖRÜLDÜĞÜ SIRAYLA ve tekrarsız döner."""
    gorulen = []
    for ch in metin:
        if _piktograf_mi(ch) and ch not in gorulen:
            gorulen.append(ch)
    return "".join(gorulen)


# ═══ 2. LEXER — YORUM DIŞI STRING LİTERALLERİ ══════════════════════════════════
def _string_literalleri(kaynak: str):
    """Yorumların DIŞINDAKİ her string literalini `(satir_no, govde)` verir.

    Tek geçişli; `//`, `/* */` (iç içe), üç-tırnaklı literal ve `\\` kaçışlarını
    bilir.
    `\\(...)` interpolasyonunun gövdesi metne dâhil olur — piktograf aramak
    için zararsızdır (tanımlayıcı adları piktograf içeremez).
    """
    sonuc = []
    i, n = 0, len(kaynak)
    satir = 1
    while i < n:
        ch = kaynak[i]
        ikili = kaynak[i:i + 2]
        ucler = kaynak[i:i + 3]

        if ch == "\n":
            satir += 1
            i += 1
            continue

        if ikili == "//":
            while i < n and kaynak[i] != "\n":
                i += 1
            continue

        if ikili == "/*":
            derinlik = 1
            i += 2
            while i < n and derinlik:
                if kaynak[i:i + 2] == "/*":
                    derinlik += 1
                    i += 2
                    continue
                if kaynak[i:i + 2] == "*/":
                    derinlik -= 1
                    i += 2
                    continue
                if kaynak[i] == "\n":
                    satir += 1
                i += 1
            continue

        if ucler == '"""':
            bas = satir
            i += 3
            govde = []
            while i < n and kaynak[i:i + 3] != '"""':
                if kaynak[i] == "\n":
                    satir += 1
                govde.append(kaynak[i])
                i += 1
            i += 3
            sonuc.append((bas, "".join(govde)))
            continue

        if ch == '"':
            bas = satir
            i += 1
            govde = []
            while i < n and kaynak[i] != '"':
                if kaynak[i] == "\\":
                    i += 2
                    continue
                if kaynak[i] == "\n":       # kapanmamış literal — kaynak bozuk
                    break
                govde.append(kaynak[i])
                i += 1
            if i < n and kaynak[i] == '"':
                i += 1
            sonuc.append((bas, "".join(govde)))
            continue

        i += 1

    return sonuc


def _dosya_isabetleri(kaynak: str):
    """SAF fonksiyon: kaynak metninden `(satir_no, glifler, satir_metni)` üretir.

    Diskten bağımsız olması KASITLIDIR — vakum sınavı (`_kendini_sina`) bu
    fonksiyonu SENTETİK kaynakla çağırır, böylece çapa günün ağaç durumuna
    değil DEDEKTÖRÜN KENDİSİNE atılır.
    """
    satirlar = kaynak.split("\n")
    isabetler = []
    for satir_no, govde in _string_literalleri(kaynak):
        ham_satir = satirlar[satir_no - 1] if satir_no - 1 < len(satirlar) else ""
        if LOG_DESENI.search(ham_satir):
            continue
        glifler = _piktograflar(govde)
        if glifler:
            isabetler.append((satir_no, glifler, ham_satir.strip()))
    return isabetler


# ═══ 3. İZİN LİSTESİ — (DOSYA, ÇAPA SEMBOLÜ, GEREKÇE) ══════════════════════════
#
# 🔴 GLİF-GENELİ MUAFİYET YOKTUR. Her satır TEK bir dosyadaki TEK bir sembolü
# beyaza alır; aynı glif başka dosyada hâlâ ihlaldir.
IZIN = [
    (
        "CryptoHighway/Model/CountryCode.swift",
        "flag:",
        "Ülke BAYRAĞI süs değil VERİDİR: `+90 🇹🇷` satırında bayrak ülkeyi "
        "TANIMLAR ve SF Symbol karşılığı YOKTUR — Apple bayrak sembolü vermez. "
        "ÖLÇÜM NOTU: bu 4 isabet kalemin izin listesinde HİÇ yoktu; liste "
        "yalnız LFAPlayView + ItemStageView diyordu. Ölçmeden yazılan muafiyet "
        "listesi eksik çıktı.",
    ),
    (
        "CryptoHighway/View/Main/Game/LFAPlayView.swift",
        "trimmingCharacters",
        "Tier etiketinin süs gliflerini SÖKEN karakter kümesi (`\"◇✦ \"`). "
        "Burada glif çizilmez, TEMİZLENİR — Sensei satırına ham tier adı "
        "girsin diye. Silinirse etiket süsüyle birlikte cümleye kaçar.",
    ),
    (
        "CryptoHighway/View/Main/Game/LFAPlayView.swift",
        "TRANSCENDENT",
        "LFA tier etiketi TÖREN DAMGASIDIR ve LFA mekanikleri DONUK "
        "([[feedback-lfa-locked]]). Etiket bir madde işareti değil, kazanılan "
        "basamağın adıdır; `◇`→`✦` geçişi merdivenin son iki basamağını "
        "GÖRSEL olarak ayırır. SF Symbol'e çevrilmesi tören dilini bozar.",
    ),
    (
        "CryptoHighway/View/Main/Game/LFAPlayView.swift",
        "ABSOLUTE",
        "Yukarıdakinin ikizi — merdivenin en üst basamağı. Aynı gerekçe.",
    ),
    (
        "CryptoHighway/View/Main/Profile/ProfileSubViews/ItemStageView.swift",
        '"item.band.gilded") + " ★"',
        "`GILDED ★` (TR `YALDIZLI ★`, Blok 139'dan beri anahtarlı) KAZANILMIŞ bir damganın adıdır (brandGold aksanıyla "
        "basılır). Yıldız burada ikon değil, etiketin kendi metnidir.",
    ),
    (
        "CryptoHighway/Components/Signal/SignalReactionsBar.swift",
        "wire:",
        "🔴 TEL DEĞERİ — süs değil KİMLİK. Sunucu `mission.schema.ts` SEMBOL "
        "`VALID_EMOJIS` ile `POST /intel/{id}/react` gövdesini bu üç değere "
        "karşı doğrular; değiştirilirse 400 döner. Muafiyet YALNIZ `wire:` "
        "alanınadır: aynı dosyada `Text(...)` ile basılan bir glif hâlâ "
        "ihlaldir. Sözleşmenin kendisi aşağıdaki ÇAPRAZ-DEPO ayağında ölçülür.",
    ),
]


def _muaf_mi(rel_yol: str, satir_metni: str):
    """Muafiyet (DOSYA + ÇAPA) çiftine bakar. Eşleşen izin satırının indeksi
    ya da None döner."""
    for idx, (yol, capa, _ger) in enumerate(IZIN):
        if yol == rel_yol and capa in satir_metni:
            return idx
    return None


# ═══ 4. TARAMA ═════════════════════════════════════════════════════════════════
def tarama(kok_adi: str = TARAMA_KOKU):
    """Döner: `(isabetler, taranan_dosya)`; isabet = (rel, satir, glif, metin).

    Kök parametreli olmasının sebebi ölçülebilirlik: vakum dalı sahte bir kökle
    GERÇEKTEN sınanabilir (kapı kendi kurulumunu ölçmesin).
    """
    kok = KOK / kok_adi
    isabetler = []
    taranan = 0
    if not kok.is_dir():
        return isabetler, taranan
    for yol in sorted(kok.rglob("*.swift")):
        taranan += 1
        try:
            ham = yol.read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError):
            continue
        rel = str(yol.relative_to(KOK))
        for satir_no, glifler, metin in _dosya_isabetleri(ham):
            isabetler.append((rel, satir_no, glifler, metin))
    return isabetler, taranan


# ═══ 5. ÇAPRAZ-DEPO TEL SÖZLEŞMESİ ═════════════════════════════════════════════
IOS_TEL_DOSYA = "CryptoHighway/Components/Signal/SignalReactionsBar.swift"
SUNUCU_TEL_DOSYA = "src/features/mission/mission.schema.ts"

TEL_DESENI = re.compile(r'wire:\s*"((?:[^"\\]|\\.)*)"')
SUNUCU_DESENI = re.compile(r"VALID_EMOJIS\s*(?::[^=]*)?=\s*\[([^\]]*)\]")
SUNUCU_OGE = re.compile(r"""['"]([^'"]+)['"]""")


def _sunucu_koku():
    """Sunucu deposunu ARAR. Bulunamazsa None — çağıran VAKUM ilan eder.

    Sessizce geçmek YASAK: ölçülemeyen bir sözleşme kapısının yeşil dönmesi,
    tam olarak aracın başarısızlığının başarısıyla aynı şekle sahip olması
    demektir. Makine düzeni farklıysa `CHW_SERVER_ROOT` ile bildirilir.
    """
    adaylar = []
    env = os.environ.get("CHW_SERVER_ROOT")
    if env:
        adaylar.append(Path(env))
    adaylar += [
        *ortak_adaylar("kardes", "kok"),
        ortak_kok("ev"),
    ]
    for a in adaylar:
        if (a / SUNUCU_TEL_DOSYA).is_file():
            return a, adaylar
    return None, adaylar


def _ios_tel_kumesi():
    """iOS tarafındaki `wire:` değerlerini YORUM SOYULMUŞ kaynaktan çıkarır.

    Yorumdan okumak bu dosyada gerçek bir tuzaktır: düzeltmenin gerekçe yorumu
    tel değerlerini adıyla anıyor. Bu yüzden literaller lexer'dan geçirilir,
    ham metinden `grep`lenmez ([[feedback-vakum-basari]]: bir yorum, kodu
    taklit edebilir).
    """
    yol = KOK / IOS_TEL_DOSYA
    if not yol.is_file():
        return None
    ham = yol.read_text(encoding="utf-8")
    # Yorumları at: literal listesini lexer verir, `wire:` etiketini ise
    # literalin BULUNDUĞU satırdan okuruz — satır yorum içindeyse lexer o
    # literali zaten hiç üretmez.
    satirlar = ham.split("\n")
    kume = []
    for satir_no, govde in _string_literalleri(ham):
        satir = satirlar[satir_no - 1] if satir_no - 1 < len(satirlar) else ""
        for m in TEL_DESENI.finditer(satir):
            if m.group(1) == govde and govde not in kume:
                kume.append(govde)
    return kume


def _sunucu_tel_kumesi(sunucu_kok: Path):
    ham = (sunucu_kok / SUNUCU_TEL_DOSYA).read_text(encoding="utf-8")
    # `//` yorumlarını at — sunucu şeması da yorumlarında listeyi anabilir.
    temiz = re.sub(r"//[^\n]*", "", ham)
    temiz = re.sub(r"/\*.*?\*/", "", temiz, flags=re.S)
    m = SUNUCU_DESENI.search(temiz)
    if not m:
        return None
    return [o for o in SUNUCU_OGE.findall(m.group(1))]


# ═══ 6. VAKUM SINAVI — SENTETİK GİRDİ ══════════════════════════════════════════
#
# Her madde DEDEKTÖRÜN DAVRANIŞINI kanıtlar, ağacın bugünkü hâlini DEĞİL.
# `(ad, kaynak, beklenen_glif_sayisi)`
SENTETIK = [
    ("kod içindeki emoji YAKALANIR",
     'let a = "🔥"\n', 1),
    ("kod içindeki dingbat YAKALANIR",
     'Text("✦")\n', 1),
    ("satır yorumundaki emoji YAKALANMAZ",
     '// burada bir "🔥" yazıyor ama YORUM\nlet a = 1\n', 0),
    ("blok yorumundaki emoji YAKALANMAZ",
     '/* let a = "🔥" */\nlet b = 2\n', 0),
    ("iç içe blok yorumu YAKALANMAZ",
     '/* dış /* iç "⚙" */ hâlâ yorum "⚠" */\nlet c = 3\n', 0),
    ("print satırı YAKALANMAZ",
     'print("🔥 hata")\n', 0),
    ("düz tipografik işaretler YANLIŞ İSABET VERMEZ",
     'Text("•")\nText("→")\nText("=")\nText("◦")\nText("◇")\n', 0),
    ("çok satırlı literaldeki emoji YAKALANIR",
     'let s = """\nbir "🪖" satırı\n"""\n', 1),
    ("kaçışlı tırnak lexer\'ı KAYDIRMAZ",
     'let a = "kaçış \\" içinde"\nlet b = "⚡️"\n', 1),
]


def _kendini_sina():
    """Dedektörü sentetik girdiyle sınar. Döner: hata mesajları listesi."""
    hatalar = []
    for ad, kaynak, beklenen in SENTETIK:
        bulunan = len(_dosya_isabetleri(kaynak))
        if bulunan != beklenen:
            hatalar.append(f"{ad}: beklenen {beklenen}, bulunan {bulunan}")

    # İzin listesi DOSYA-KAPSAMLI mı? Doğru çapa + YANLIŞ dosya muaf OLMAMALI.
    # Bu, nöbetin ilk tasarımındaki glif-geneli muafiyetin geri sızmasını
    # engelleyen çapadır.
    if _muaf_mi("CryptoHighway/Model/CountryCode.swift", 'flag: "🇹🇷"') is None:
        hatalar.append("izin listesi doğru (dosya+çapa) çiftini muaf etmiyor")
    if _muaf_mi("CryptoHighway/Uydurma/Sahte.swift", 'flag: "🇹🇷"') is not None:
        hatalar.append("izin listesi YANLIŞ dosyayı muaf etti — glif-geneli sızıntı")
    if _muaf_mi("CryptoHighway/Model/CountryCode.swift", 'Text("🇹🇷")') is not None:
        hatalar.append("izin listesi ÇAPASIZ satırı muaf etti — dosya-geneli sızıntı")

    # Gerekçesiz muafiyet kabul edilmez: muafiyet bir KARARDIR, kaydı olmadan
    # verilmez.
    for yol, capa, ger in IZIN:
        if not yol or not capa or len(ger.strip()) < 40:
            hatalar.append(f"izin satırı gerekçesiz/eksik: {yol}{AYRAC}{capa}")

    return hatalar


# ═══ 7. HÜKÜM ══════════════════════════════════════════════════════════════════
def main():
    # ── 7a. ÖNCE DEDEKTÖR SINANIR. Ağaç temiz olsa da bu sınav koşar.
    hatalar = _kendini_sina()
    if hatalar:
        print("🔴 VAKUM: dedektör SENTETİK sınavı geçemedi — tarama sonucu")
        print("   ne olursa olsun GÜVENİLMEZ.")
        for h in hatalar:
            print(f"   ✕ {h}")
        return 2

    isabetler, taranan = tarama()

    # ── 7b. Tarama kökü doğru mu? 500+ .swift'li bir depoda 12 dosya taramak
    # "temizlik" değil, yolun yanlış olduğunun işaretidir.
    if taranan < EN_AZ_DOSYA:
        print(f"🔴 VAKUM: yalnız {taranan} .swift tarandı (en az {EN_AZ_DOSYA} "
              f"bekleniyor) — tarama kökü yanlış: {KOK / TARAMA_KOKU}")
        return 2

    # ── 7c. İzin listesindeki isabetler MUAF, kalanlar SERBEST (= ihlal).
    kullanilan = set()
    serbest = []
    muaf = 0
    for rel, satir_no, glifler, metin in isabetler:
        idx = _muaf_mi(rel, metin)
        if idx is not None:
            kullanilan.add(idx)
            muaf += 1
        else:
            serbest.append((rel, satir_no, glifler, metin))

    print(f"ⓘ TARAMA: {len(isabetler)} piktograf isabeti / {taranan} dosya "
          f"(muaf {muaf} · serbest {len(serbest)})")

    # 🔴 İKİ AYAK BAĞIMSIZ KOŞAR, HÜKÜM TEK YERDE VERİLİR.
    #
    # İlk yazımda tel ayağı ÖNCE `return` ediyordu ve glif ayağının 11 gerçek
    # isabeti HİÇ BASILMIYORDU — bir ayağın arızası diğerinin bulgusunu
    # yutuyordu. Kırmızının SEBEBİ görünmezse rapor "kırmızı" der ama neyin
    # kırıldığını söylemez; bu da bir vakum biçimidir.
    kirmizi = False

    # ── 7d. AYAK A — serbest isabet = ihlal.
    if serbest:
        kirmizi = True
        print(f"🔴 RDL GLİF İHLALİ — {len(serbest)} ham piktograf oyuncunun ekranında:")
        for rel, satir_no, glifler, metin in serbest:
            print(f"   ✕ {rel}:{satir_no}{AYRAC}[{glifler}]{AYRAC}{metin[:96]}")
        print("   RDL: SF Symbol ya da RDL token kullan. Glif bir SÖZLEŞME")
        print("   değeriyse tel/render ayrımı yap ve izin listesine GEREKÇESİYLE")
        print("   (dosya + çapa sembolü) yaz — glif-geneli muafiyet YOKTUR.")

    # ── 7e. AYAK B — ÇAPRAZ-DEPO TEL SÖZLEŞMESİ; iki kaynak AYRI okunur.
    ios_tel = _ios_tel_kumesi()
    if ios_tel is None:
        print(f"🔴 VAKUM: {IOS_TEL_DOSYA} bulunamadı — tel ayağı ölçülemedi.")
        return 2

    if not ios_tel:
        # `wire:` YOK. İki ayrı dünya, iki ayrı hüküm:
        reaksiyon_ihlali = [s for s in serbest if s[0] == IOS_TEL_DOSYA]
        if reaksiyon_ihlali:
            # Tel/render ayrımı HENÜZ yapılmamış — ham emoji hâlâ orada ve
            # AYAK A onu zaten kırmızıya yazdı. Tel ayağı UYGULANAMAZ; bunu
            # sessizce geçmek yerine adıyla bildiririz.
            print("ⓘ TEL AYAĞI UYGULANAMADI: tel/render ayrımı henüz yok "
                  f"({len(reaksiyon_ihlali)} ham glif yukarıda listelendi).")
        else:
            # Ham emoji de YOK, `wire:` de yok → üç değer izsiz buharlaşmış.
            # Bu "temizlik" değil, reaksiyon barının ya da dedektörün kırık
            # olmasıdır.
            print(f"🔴 VAKUM: {IOS_TEL_DOSYA} içinde ne ham glif ne `wire:` var.")
            print("   Üç tepki değeri izsiz kaybolmuş; 'sıfır tel' iyi haber")
            print("   DEĞİLDİR — reaksiyon barı ya da dedektör kırık.")
            return 2
    else:
        sunucu_kok, adaylar = _sunucu_koku()
        if sunucu_kok is None:
            print("🔴 VAKUM: sunucu deposu bulunamadı — TEL SÖZLEŞMESİ ÖLÇÜLEMEDİ.")
            print("   Ölçülemeyen bir sözleşme kapısının yeşil dönmesi, aracın")
            print("   kırık olmasıyla aynı şekle sahiptir. Denenen yollar:")
            for a in adaylar:
                print(f"     - {a / SUNUCU_TEL_DOSYA}")
            print("   Farklı düzende: CHW_SERVER_ROOT=/yol/Server")
            return 2

        sunucu_tel = _sunucu_tel_kumesi(sunucu_kok)
        if not sunucu_tel:
            print(f"🔴 VAKUM: {SUNUCU_TEL_DOSYA} içinde `VALID_EMOJIS` okunamadı.")
            return 2

        if set(ios_tel) != set(sunucu_tel):
            kirmizi = True
            print("🔴 TEL SÖZLEŞMESİ KIRILDI — iOS gönderdiğini sunucu REDDEDER (400):")
            print(f"   iOS    ({IOS_TEL_DOSYA}): {ios_tel}")
            print(f"   sunucu ({SUNUCU_TEL_DOSYA}): {sunucu_tel}")
            yalniz_ios = [e for e in ios_tel if e not in sunucu_tel]
            yalniz_srv = [e for e in sunucu_tel if e not in ios_tel]
            if yalniz_ios:
                print(f"   ✕ yalnız iOS'ta: {yalniz_ios} → POST /intel/{{id}}/react = 400")
            if yalniz_srv:
                print(f"   ✕ yalnız sunucuda: {yalniz_srv} → oyuncu bu tepkiyi HİÇ göremez")
        else:
            print(f"ⓘ TEL SÖZLEŞMESİ: {len(ios_tel)} değer, iki depo AYNI "
                  f"({sunucu_kok.name} ↔ iOS)")

    if kirmizi:
        return 1

    # ── 7f. Bayat muafiyet: kırmızı DEĞİL (aynı turda 19 ajan bu ağaca
    # dokunuyor; biri yüzeyi çevirince satır doğal olarak boşa düşer), ama
    # SESSİZ de değil — çürüyen muafiyet GÖRÜNÜR kalır.
    for i, (yol, capa, _ger) in enumerate(IZIN):
        if i not in kullanilan:
            print(f"ⓘ BAYAT muafiyet (hiçbir isabeti karşılamıyor): {yol}{AYRAC}{capa}")

    print(f"✅ RDL glif nöbeti temiz: {muaf} muaf, 0 serbest piktograf "
          f"({taranan} dosya · {len(SENTETIK)} sentetik sınav geçti)")
    return 0


sys.exit(main())

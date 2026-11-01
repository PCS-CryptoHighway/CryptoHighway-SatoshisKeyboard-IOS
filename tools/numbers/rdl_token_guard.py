#!/usr/bin/env python3
"""
RDL TOKEN MANDALI — "renk token'dan gelir" yasası ÖLÇÜLÜR hâle geliyor.
(2026-08-22, PK-gorsel-13)

═══ KUSUR NEYDİ ═══════════════════════════════════════════════════════════════
Yasa YAZILIYDI ama ÖLÇÜLMÜYORDU. `CryptoHighway/Extensions&Enums/Color.swift`
kendi başlığında şunu diyor:

    "Yeni feature/element eklenirken hardcoded `Color(hex:)` YASAK; aşağıdaki
     semantic token'lardan birini kullan (`.brandCyan`, `.brandRed`, …)."

Bu bir SÖZLEŞMEYDİ, bir KAPI değil. Ölçüldüğünde (2026-08-22, yorumlar
sökülerek): 248 çağrı yaşıyor ve token dosyasının DIŞINDA 156 tanesi ham
literal hex. `tools/` ağacındaki 61 nöbetin HİÇBİRİ renk okumuyordu.

Sözleşmenin ölçülmediğinin kanıtı dosyanın KENDİ İÇİNDEYDİ: Color.swift'in bir
yorum satırı "Mevcut 149 adet `Color(hex: …)` çağrısı" diyordu. Gerçek 248.
Sayı sessizce çürümüştü, kimse fark etmemişti — ölçülmeyen sözleşme tam olarak
böyle ölür. O satır artık nöbeti işaret ediyor (elle sayı yazılmıyor); bu nöbet
sayıyı her koşuda KENDİSİ basar, böylece bir daha çürüyecek bir kopya kalmaz.

⚠ O yorum aynı zamanda yaşayan bir tuzaktı: içindeki `Color(hex: …)` metni KOD
DEĞİL YORUMDU. Ham grep 250 der, bu araç 248 — aradaki 2, Color.swift'in İKİ
yorum satırıdır (SEMBOL: "hardcoded `Color(hex:)` YASAK" başlık cümlesi ve onu
anan not). Satır numarası VERİLMEZ: bu satırlardan biri düzeltilirken 42'den
53'e kaydı; satırla çapalanmış bir not aynı gün yalan söylerdi.
Bir yorum kodu taklit edebilir — bu yüzden tarama `kodu_ayikla` ile yorumları
SÖKEREK sayar.

═══ NEDEN DÖRT SINIF (tek sayı YALAN SÖYLERDİ) ════════════════════════════════
Ham "248 kusur" demek yanlış olurdu (ham sayı yanıltır):

  TOKEN_DOSYASI  Color.swift içindekiler. Hex'in YAŞAMASI GEREKEN yer burası;
                 kusur değil, kanonun ta kendisi. Mandala GİRMEZ.
  LITERAL        Kanon dışında, `Color(hex:` sonrası ilk anlamlı karakter `"`.
                 GERÇEK borç. MANDALA GİRER.
  KARMA          Kanon dışında, çağrı literalle BAŞLAMIYOR ama argümanının
                 içinde literal VAR:  Color(hex: cond ? "AAA" : "BBB")
                 Bu sınıf ayrılmasaydı `Color(hex: true ? "FF00FF" : "FF00FF")`
                 mandaldan SESSİZ KAÇIŞ YOLU olurdu. AYRI MANDALA GİRER.
  DINAMIK        Kanon dışında, argümanda hiç literal yok (`item.color`,
                 `tier.color`, `entry.accentHex`). Veri/token güdümlü renk —
                 GEREK-2659 istisnası. SERBEST, mandala girmez.

Dört sınıf AYRIKTIR ve toplamları TOPLAM'a eşit olmak ZORUNDADIR; eşit değilse
sınıflandırma kaçak veriyordur ve araç çıkış 2 ile durur.

═══ NEDEN MANDAL (sabit eşik değil) ═══════════════════════════════════════════
Sabit "156" yazsaydı, dönüşüm ilerledikçe eşik yalan söylerdi: 140'a inmiş bir
depoda "156'ya kadar serbestsin" demek, 16 literalin SESSİZCE geri gelmesine
izin vermektir. Mandal tek yönlüdür — taban ancak DÜŞER, ve düşüşü araç
kendisi yazar.

Taban DOSYA BAZINDA tutulur, çünkü toplam tek başına kördür: bir dosyada +1,
başkasında -1 olsa toplam AYNI kalır ve regresyon görünmez olurdu.

═══ NEDEN TABAN AYRI DOSYADA ══════════════════════════════════════════════════
Sayı koda gömülseydi, gevşetme bir KOD değişikliği olurdu ve diff içinde
kaynardı. Ayrı dosyada (emsal: `rdl_alert_baseline.txt`, `c8_baseline.txt`)
gevşetme TEK BAŞINA görünür bir satırdır. Üstelik bu araç elle yukarı
çekilmiş bir tabanı KALICI OLAMAZ hâle getirir: ölçüm tabandan küçükse
uyarı basılır VE taban ölçüme indirilir. Gevşetme bir sonraki koşuya kalmaz.

═══ İKİNCİ DERECE TOKEN DOSYALARI ═════════════════════════════════════════════
Üç dosya kanon DEĞİL ama yapısı kanonla AYNI: girdi→renk tablosu.
  Model/ItemTier.swift                      tier → renk (7)
  Components/LFAGame/DoctrineAtmosphere.swift  doktrin → palet (9)
  NewComponents/Common/StarfieldBackdrop.swift varsayılan zemin (2)
Bunlar mandalın İÇİNDEDİR (büyümemeliler), ama AYRICA raporlanır ki "gerçek
ad-hoc" borç (156 − 18 = 138) elle hesaplanmasın.

═══ VAKUM KORUMASI ════════════════════════════════════════════════════════════
Bu aracın BAŞARISIZLIĞI başarısıyla aynı şekle sahip olabilirdi:
  · yol yanlışsa tarama 0 isabet döner ve "hiç literal yok, tebrikler" derdi
  · iOS deposunda build/ altında ~20.900 TÜRETİLMİŞ .swift kopyası var; yanlış
    kök seçilirse sayı ONLARCA KATINA çıkar ve mandal anlamsızlaşır
  · kanon dosyası bulunamazsa kanonun KENDİ 25 token'ı "kanon dışı literal"
    sayılır ve mandal bir gecede 156 → 181'e şişerdi
Üçü de ayrı çıkış-2 dalıdır. "Sıfır isabet" bu depoda iyi haber DEĞİLDİR.

Ama asıl vakum daha sinsiydi: YEŞİL YANMAK. Yeşil iki şeyden gelebilir —
(a) regresyon yok, (b) sınıflandırıcı her şeyi DINAMIK sayıyor ve mandal BOŞ.
İkisi diskte AYNI GÖRÜNÜR. Bu yüzden her koşu, taramadan ÖNCE `_kendini_sina`
ile kendi dedektörünü SENTETİK bir ağaçta sınar (/tmp'de doğar, ölçülür, ölür):
literal ekle → KIRMIZI, dinamik ekle → YEŞİL, ternary'ye gizlenmiş literal →
KIRMIZI, kanona token ekle → YEŞİL, toplam sabitken dosya kayması → KIRMIZI.
Tek yönlü sınav yetmez: yalnız "literal → kırmızı" koşulsaydı, HER ŞEYİ kırmızı
sayan bozuk bir araç da o sınavı geçerdi.

Kullanım:  python3 tools/numbers/rdl_token_guard.py
Çıkış   :  0 yeşil (gerekirse mandal indi) · 1 regresyon · 2 vakum/sınav düştü
"""

from __future__ import annotations

import contextlib
import io
import re
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]

# Yorum sökücü İKİZ YAZILMAZ: depoda YAŞAYAN kanonik ayıklayıcı budur ve
# `auth_saglayici_esitlik_guard` / `olu_yuzey_muhur_guard` da onu buradan
# alıyor. İkinci bir kopya kaçınılmaz olarak ikinci bir gerçeğe ayrışırdı.
sys.path.insert(0, str(Path(__file__).resolve().parent))
from muhur_envanter_guard import kodu_ayikla  # noqa: E402

TABAN_DOSYA = "tools/numbers/rdl_token_baseline.txt"

TARAMA_KOKU = "CryptoHighway"
# build/ · DerivedData · Pods altında TÜRETİLMİŞ kopyalar yaşıyor. Taranırlarsa
# her çağrı defalarca sayılır; mandal bir gecede anlamını kaybeder.
DISLANAN = ("/build/", "DerivedData", "/Pods/", "/.build/")

# M1-E E-1 süpürme (d) ①: KANON bir LİSTE — Color.swift (rol → renk) + RenkHex.swift
# (Foundation-only hex taşıyıcı; ViewModel/Service SwiftUI'siz kalsın diye).
# ② ancak bundan SONRA gelir: hex'ler taşıyıcıya, altı `import SwiftUI` düşer
# (`import_swiftui_guard` + mutasyonu). Ters sıra kırmızı.
KANON = ("CryptoHighway/Extensions&Enums/Color.swift",
         "CryptoHighway/Extensions&Enums/RenkHex.swift")

# Kanon DEĞİL ama yapısı kanonla aynı (girdi→renk tablosu). Mandalın içinde
# kalırlar; yalnız raporda ayrı gösterilirler.
IKINCI_DERECE = (
    "CryptoHighway/Model/ItemTier.swift",
    "CryptoHighway/Components/LFAGame/DoctrineAtmosphere.swift",
    "CryptoHighway/NewComponents/Common/StarfieldBackdrop.swift",
)

# Tek biçim ölçüldü: `Color(hex :` · `Color.init(hex:` · `Color( hex:` → 0 isabet.
# `init(hex: String)` (Color.swift'teki BİLDİRİM) bu desene TAKILMAZ: önünde
# `Color(` yok. Bildirimi çağrı saymak kanonu bir fazla gösterirdi.
CAGRI = re.compile(r"Color\(hex:")

# Argüman taramasının üst sınırı. Sınırsız bırakılsaydı, dengesiz paranteze
# sahip tek bir bozuk dosya taramayı dosya SONUNA kadar sürükler ve orada
# rastladığı ilk tırnak yüzünden çağrıyı YANLIŞLIKLA "karma" ilan ederdi.
ARG_TAVAN = 600

AYRAC = " · "

TOKEN_DOSYASI, LITERAL, KARMA, DINAMIK = "TOKEN", "LITERAL", "KARMA", "DINAMIK"

# Mandala giren sınıflar. DINAMIK bilerek dışarıda (GEREK-2659), TOKEN de öyle.
MANDALLI = (LITERAL, KARMA)


def _arg_bolgesi(kod: str, bas: int) -> str | None:
    """`Color(...)` çağrısının argüman metni; parantez kapanmazsa None.

    Tırnak gövdeleri KARAKTER KARAKTER atlanır (kaçış `\\` dâhil): bir string
    içindeki `)` parantez dengesini bozmamalı, ve Swift'in `\\(...)` string
    interpolasyonu argüman sonu sanılmamalı.
    """
    try:
        i = kod.index("(", bas)
    except ValueError:
        return None
    derinlik = 0
    j = i
    son = min(len(kod), i + ARG_TAVAN)
    while j < son:
        c = kod[j]
        if c == '"':
            j += 1
            while j < son and kod[j] != '"':
                if kod[j] == "\\":
                    j += 1
                j += 1
            j += 1
            continue
        if c == "(":
            derinlik += 1
        elif c == ")":
            derinlik -= 1
            if derinlik == 0:
                return kod[i + 1:j]
        j += 1
    return None


def _sinifla(govde: str) -> str:
    """Argüman gövdesini LITERAL / KARMA / DINAMIK diye ayırır.

    Ayrım anahtarı sadedir ve KASITLIDIR: `Color(hex:` sonrası ilk ANLAMLI
    karakter `"` ise literal. Aksi hâlde argümanın içinde bir tırnak KALMIŞSA
    çağrı karmadır (ternary / `??` ile gizlenmiş literal) — bu ayrım olmasaydı
    literal borcu ternary'nin arkasına saklanarak mandaldan kaçardı.
    """
    s = govde.lstrip()
    if s.startswith('"'):
        return LITERAL
    return KARMA if '"' in govde else DINAMIK


def sayim(kok_adi: str | None = None):
    """Taramanın TEK kaynağı.

    Döner: (siniflar, taranan_dosya, kanon_isabet, cozulemeyen)
      siniflar — {sinif: {rel_yol: adet}}

    Parametreli olmasının sebebi ÖLÇÜLEBİLİRLİK: mutasyon ve vakum dalları
    sentetik bir kökle GERÇEKTEN sınanabilsin diye. Kapı kendi kurulumunu
    ölçmemeli — dedektörün çalıştığı, günün durumundan bağımsız kanıtlanmalı.
    """
    kok_adi = kok_adi or TARAMA_KOKU
    kok = KOK / kok_adi

    siniflar: dict[str, dict[str, int]] = {
        TOKEN_DOSYASI: {}, LITERAL: {}, KARMA: {}, DINAMIK: {}
    }
    taranan = 0
    kanon_isabet = 0
    cozulemeyen: list[tuple[str, int]] = []

    if not kok.is_dir():
        return siniflar, 0, 0, cozulemeyen

    for yol in sorted(kok.rglob("*.swift")):
        if any(p in str(yol) for p in DISLANAN):
            continue
        taranan += 1
        try:
            ham = yol.read_text(encoding="utf-8", errors="replace")
        except OSError:
            continue
        kod = kodu_ayikla(ham)
        # Yol TARAMA KÖKÜNE göre üretilir, depo köküne göre DEĞİL. Sebep
        # ölçülebilirlik: sentetik bir kopya (mutasyon sınaması) böylece
        # GERÇEK taban dosyasıyla aynı yolları üretir ve mutasyon, kapının
        # kendi kurulumuna değil YAŞAYAN tabana karşı kanıtlanır.
        rel = yol.relative_to(kok.parent).as_posix()
        kanon_mu = rel in KANON
        for m in CAGRI.finditer(kod):
            govde = _arg_bolgesi(kod, m.start())
            if govde is None:
                cozulemeyen.append((rel, kod.count("\n", 0, m.start()) + 1))
                continue
            if govde.startswith("hex"):
                govde = govde.split(":", 1)[1]
            if kanon_mu:
                kanon_isabet += 1
                sinif = TOKEN_DOSYASI
            else:
                sinif = _sinifla(govde)
            siniflar[sinif][rel] = siniflar[sinif].get(rel, 0) + 1

    return siniflar, taranan, kanon_isabet, cozulemeyen


def _taban_oku(yol: Path):
    """Taban dosyasını GİDİŞ-DÖNÜŞ korunacak biçimde parçalar."""
    if not yol.exists():
        return None
    bas: list[str] = []
    toplam: dict[str, int] = {}
    taban: dict[str, dict[str, int]] = {LITERAL: {}, KARMA: {}}
    bolum = None
    for ham in yol.read_text(encoding="utf-8").splitlines():
        s = ham.strip()
        if s.startswith("[") and s.endswith("]"):
            bolum = s[1:-1]
            continue
        if bolum is None:
            bas.append(ham)
            continue
        if not s or s.startswith("#"):
            continue
        if bolum.endswith("_TOPLAM"):
            toplam[bolum[:-7]] = int(s)
        elif bolum.endswith("_TABAN"):
            parca = [p.strip() for p in s.split(AYRAC)]
            if len(parca) == 2:
                taban[bolum[:-6]][parca[0]] = int(parca[1])
    return {"bas": bas, "toplam": toplam, "taban": taban}


def _taban_yaz(yol: Path, cfg, olculen):
    """Mandalı İNDİRİR. Başlık AYNEN korunur — gerekçe bir kayıttır, araç onu
    ezmez. Yalnız sayılar yeniden yazılır."""
    satirlar = list(cfg["bas"])
    for sinif in MANDALLI:
        dagilim = olculen[sinif]
        satirlar += [f"[{sinif}_TOPLAM]", str(sum(dagilim.values())), ""]
        satirlar += [f"[{sinif}_TABAN]"]
        satirlar += [f"{p}{AYRAC}{n}" for p, n in sorted(dagilim.items()) if n > 0]
        satirlar += [""]
    yol.write_text("\n".join(satirlar).rstrip("\n") + "\n", encoding="utf-8")


# ═══ SENTETİK MUTASYON SINAVI ══════════════════════════════════════════════════
# KUSUR NEYDİ: nöbet yazıldı, DİSKTE YEŞİL YANDI ve land etti — ama yeşilin
# ANLAMLI olduğu hiç kanıtlanmadı. Yeşil iki şeyden gelebilirdi: (a) depoda
# gerçekten regresyon yok, (b) sınıflandırıcı her şeyi DINAMIK sayıyor ve mandal
# BOŞ. İkisi diskte AYNI GÖRÜNÜR — aracın başarısızlığı başarısıyla aynı şekle
# sahip. Yalnız "literal ekle → kırmızı" koşmak da yetmez: o, sınıflandırıcının
# AYIRDIĞINI kanıtlamaz; hepsini kırmızı sayan bozuk bir araç da o sınavı geçer.
#
# NEDEN SENTETİK: sınav GÜNÜN DEPOSUNU değil DEDEKTÖRÜN ÇALIŞTIĞINI kanıtlamalı.
# Gerçek dosyalara mutasyon yazan bir sınav, depo yarın değişince ya çürür ya da
# 19 ajanın aynı anda yazdığı bir ağaçta başkasının işini ezer. Bu ağaç /tmp'de
# doğar, ölçülür ve ölür; depoya bir bayt bile düşmez.
#
# Ayrım İKİ YÖNLÜ sınanır: eklenen literal KIRMIZI vermeli VE eklenen dinamik
# YEŞİL kalmalı. Tek yön, ayrımın var olduğunu göstermez.
_SINAV_KANON = 'let a = Color(hex: "111111")\nlet b = Color(hex: "222222")\n'
_SINAV_SAHNE = 'let c = Color(hex: "333333")\n'

_SINAV_TABAN = """# sentetik taban — yalnız `_kendini_sina` içindir
[LITERAL_TOPLAM]
1

[LITERAL_TABAN]
CryptoHighway/View/Sahne.swift · 1

[KARMA_TOPLAM]
0

[KARMA_TABAN]
"""

# Toplam KÖR, dosya-bazı GÖRÜR: bir dosyada +1 / başkasında -1 toplamı
# değiştirmez. Bu taban o körlüğü sınamak içindir (toplam 2 = ölçülen 2).
_SINAV_TABAN_KOR = """# sentetik taban — toplam körlüğü sınavı
[LITERAL_TOPLAM]
2

[LITERAL_TABAN]
CryptoHighway/View/Sahne.swift · 2

[KARMA_TOPLAM]
0

[KARMA_TABAN]
"""


def _sinav_agaci(d: str, *, kanon_govde: str = _SINAV_KANON,
                 sahne_govde: str = _SINAV_SAHNE, sahne_ek: str = "",
                 kanon_ek: str = "", kanon: bool = True, ikinci_dosya: str = "",
                 dolgu: int = 205) -> Path:
    """Sentetik depo. `dolgu` VAKUM-1 eşiğini (200 dosya) aşmak içindir —
    eşiği sınav için gevşetmek, sınanan korumayı sınav uğruna sökmek olurdu."""
    kok = Path(d) / "CryptoHighway"
    (kok / "View").mkdir(parents=True, exist_ok=True)
    (kok / "Extensions&Enums").mkdir(parents=True, exist_ok=True)
    if kanon:
        (kok / "Extensions&Enums" / "Color.swift").write_text(
            kanon_govde + kanon_ek, encoding="utf-8")
    (kok / "View" / "Sahne.swift").write_text(
        sahne_govde + sahne_ek, encoding="utf-8")
    if ikinci_dosya:
        (kok / "View" / "Diger.swift").write_text(ikinci_dosya, encoding="utf-8")
    for i in range(dolgu):
        (kok / "View" / f"Dolgu{i:03d}.swift").write_text("", encoding="utf-8")
    return kok


def _sinav_kos(taban_metni: str = _SINAV_TABAN, **agac):
    """Sentetik ağacı GERÇEK `main` hükmünden geçirir. Döner: (çıkış, çıktı, taban).

    `sinav=False` ZORUNLU: aksi hâlde main kendi sınavını yeniden çağırır ve
    özyineleme sonsuza gider.
    """
    with tempfile.TemporaryDirectory() as d:
        kok = _sinav_agaci(d, **agac)
        taban = Path(d) / "taban.txt"
        taban.write_text(taban_metni, encoding="utf-8")
        yakala = io.StringIO()
        with contextlib.redirect_stdout(yakala):
            kod = main(str(kok), str(taban), sinav=False)
        return kod, yakala.getvalue(), taban.read_text(encoding="utf-8")


def _kendini_sina() -> list[str]:
    """Dedektörü sentetik girdiyle sınar. Döner: hata mesajları listesi."""
    hatalar: list[str] = []

    def bekle(ad: str, beklenen: int, **kw):
        kod, cikti, taban = _sinav_kos(**kw)
        if kod != beklenen:
            hatalar.append(f"{ad}: beklenen çıkış {beklenen}, alınan {kod}")
        return cikti, taban

    # ── TEMİZ: mutasyonsuz ağaç yeşil. Bu sınav diğerlerinin ZEMİNİDİR —
    # zemin kırmızıysa aşağıdaki "kırmızı" sonuçları hiçbir şey kanıtlamaz.
    cikti, _ = bekle("TEMİZ ağaç", 0)
    if "TABAN ÖLÇÜMDEN BÜYÜK" in cikti:
        hatalar.append("TEMİZ ağaçta gevşetme uyarısı çıktı — uyarı gürültü olur")

    # ── M1: kanon DIŞINDA ham literal → mandal kırılmalı.
    bekle("M1 kanon dışı LİTERAL", 1, sahne_ek='let x = Color(hex: "FF00FF")\n')

    # ── M2: dinamik çağrı → YEŞİL KALMALI (GEREK-2659). M1 olmadan M2 anlamsız,
    # M2 olmadan M1 yanıltıcı: ikisi birlikte "ayrım GERÇEKTEN var" demektir.
    bekle("M2 DİNAMİK çağrı", 0, sahne_ek='let x = Color(hex: tema.accentHex)\n')

    # ── M2K: ternary arkasına gizlenmiş literal. Bu sınav olmasaydı her literal
    # `cond ? "AAA" : "AAA"` sarmalıyla mandaldan SESSİZCE kaçabilirdi.
    bekle("M2K KARMA (ternary içinde literal)", 1,
          sahne_ek='let x = Color(hex: aktif ? "AAAAAA" : "BBBBBB")\n')

    # ── M3: KANONUN kendi token tanımı borç değildir; hex'in yaşaması gereken
    # yer orasıdır. Kırmızı verirse nöbet doğru davranışı cezalandırıyor demektir.
    bekle("M3 kanona token ekleme", 0, kanon_ek='let t = Color(hex: "444444")\n')

    # ── M4: TABANDA HİÇ YAZMAYAN yeni dosyada literal. `taban.get(p, 0)`
    # varsayılanı 0 olmasaydı yeni dosyalar mandalın kör noktası olurdu.
    cikti, _ = bekle("M4 yeni dosyada literal", 1,
                     ikinci_dosya='let z = Color(hex: "ABCDEF")\n')
    if "Diger.swift" not in cikti:
        hatalar.append("M4 ihlali DOSYA ADIYLA raporlanmadı — sayı verip yer "
                       "vermeyen mandal onarılamaz")

    # ── M5: TOPLAM KÖRLÜĞÜ. Ölçülen toplam (2) tabanla (2) BİREBİR aynı; yalnız
    # toplama bakan bir mandal bu regresyonu GÖREMEZDİ. Dosya bazlı olduğu için
    # görür. Nöbetin başlığındaki "toplam tek başına kördür" iddiasının kanıtı.
    cikti, _ = bekle("M5 toplam sabit, dosya kaymış", 1,
                     taban_metni=_SINAV_TABAN_KOR,
                     ikinci_dosya='let z = Color(hex: "ABCDEF")\n')
    if "Diger.swift" not in cikti:
        hatalar.append("M5 kayan dosyayı göstermedi — toplam körlüğü sızıyor")

    # ── V1: kök yanlış/ağaç yok → VAKUM. "0 literal" bu depoda iyi haber değil.
    bekle("V1 vakum: tarama kökü sığ", 2, dolgu=0)

    # ── V2: hiç isabet yok → VAKUM. Desen çürüseydi (`Color(hex:` yeniden
    # adlandırılsa) araç sessizce "tebrikler, sıfır literal" derdi.
    bekle("V2 vakum: sıfır isabet", 2, kanon_govde="", sahne_govde="")

    # ── V3: kanon bulunamıyor → VAKUM. Bulunamazsa kanonun KENDİ token'ları
    # "kanon dışı literal" sayılır ve mandal bir gecede 25 kalem şişerdi.
    bekle("V3 vakum: kanon yok", 2, kanon=False)

    # ── V4: parantezi kapanmayan çağrı → VAKUM. Sınıflandırılamayan çağrı
    # sessizce DÜŞSEYDİ sayı eksik kalır, mandal gerçeğin altını ölçerdi.
    bekle("V4 vakum: çözülemeyen argüman", 2,
          sahne_ek='let x = Color(hex: "AAA"\n')

    # ── GEVŞETME: taban ölçümden BÜYÜK. Araç yeşil kalır (kazanım olabilir) ama
    # SUSMAZ ve tabanı ölçüme İNDİRİR — elle yukarı çekilmiş bir taban bir
    # sonraki koşuya sağ çıkamaz. Bu depoda kayıtlı kapı-ölüm biçimi tam olarak
    # "geçici gevşetme kalıcı oldu"dur; sınav o yolu kapalı tutar.
    gevsek = _SINAV_TABAN.replace("[LITERAL_TOPLAM]\n1", "[LITERAL_TOPLAM]\n200")
    cikti, yeni_taban = bekle("GEVŞETME uyarısı", 0, taban_metni=gevsek)
    if "TABAN ÖLÇÜMDEN BÜYÜK" not in cikti:
        hatalar.append("gevşetilmiş taban SESSİZ geçti — uyarı basılmadı")
    if "200" in yeni_taban or "[LITERAL_TOPLAM]\n1" not in yeni_taban:
        hatalar.append("gevşetilmiş taban ölçüme İNDİRİLMEDİ — gevşetme kalıcı")

    return hatalar


# Mandal/taban yazımı yalnız `--yaz` ile; `--ilk-olcum` yalnız olmayan tabanı kurar — süit salt-okur (tools/ortak/yazim_kapisi.py, 2026-11-01).
import os as _os, sys as _sys  # noqa: E401,E402
_sys.path.insert(0, _os.path.join(_os.path.dirname(_os.path.abspath(__file__)), "..", "ortak"))
import yazim_kapisi  # noqa: E402
yazim_kapisi.kur()


def main(kok_adi: str | None = None, taban_adi: str | None = None,
         sinav: bool = True) -> int:
    # ── ÖNCE DEDEKTÖR SINANIR. Ağaç temiz olsa bile koşar: bu nöbetin yeşili,
    # ancak ayrımın çalıştığı kanıtlandıktan sonra bir şey ifade eder.
    if sinav:
        hatalar = _kendini_sina()
        if hatalar:
            print("🔴 VAKUM: dedektör SENTETİK mutasyon sınavını geçemedi —")
            print("   tarama sonucu ne olursa olsun GÜVENİLMEZ.")
            for h in hatalar:
                print(f"   ✕ {h}")
            return 2

    siniflar, taranan, kanon_isabet, cozulemeyen = sayim(kok_adi)
    taban_yolu = KOK / (taban_adi or TABAN_DOSYA)

    sayilar = {k: sum(v.values()) for k, v in siniflar.items()}
    toplam = sum(sayilar.values())

    # ── 🔴 VAKUM 1: kök yanlış. 574 .swift'lik bir depoda 40 dosya görmek
    # "küçük depo" değil, YANLIŞ YOL demektir.
    if taranan < 200:
        print(f"🔴 VAKUM: yalnız {taranan} .swift tarandı — tarama kökü yanlış.")
        print(f"   kök: {KOK / (kok_adi or TARAMA_KOKU)}")
        return 2

    # ── 🔴 VAKUM 2: hiç isabet yok. Bu depoda 'sıfır Color(hex:' iyi haber
    # değil, desenin çürüdüğünün işaretidir.
    if toplam == 0:
        print("🔴 VAKUM: HİÇ `Color(hex:` isabeti yok. Bu depoda bu sonuç aracın")
        print("   kırıldığını gösterir; 'sıfır literal' iyi haber DEĞİLDİR.")
        return 2

    # ── 🔴 VAKUM 3: kanon bulunamadı. Bulunmazsa kanonun kendi token
    # tanımları "kanon dışı literal" sayılır ve mandal 21 kalem şişer.
    if kanon_isabet == 0:
        print(f"🔴 VAKUM: kanon dosyasında hiç isabet yok → {KANON[0]}")
        print("   Kanon görülmeden 'kanon dışı' sayılamaz.")
        return 2

    # ── 🔴 VAKUM 4: sınıflandırma kaçağı. Dört sınıf AYRIK; toplamları
    # TOPLAM'a eşit değilse ayrım güvenilmez ve mandal ölçüsüz kalır.
    if cozulemeyen:
        print(f"🔴 VAKUM: {len(cozulemeyen)} çağrının argümanı çözülemedi "
              f"(parantez {ARG_TAVAN} karakterde kapanmadı):")
        for rel, satir in cozulemeyen[:5]:
            print(f"   ✕ {rel}:{satir}")
        print("   Çözülemeyen çağrı sınıflandırılamaz; sayı eksik olurdu.")
        return 2

    print(f"ⓘ TARAMA: {toplam} `Color(hex:` / {taranan} dosya")
    print(f"   TOKEN_DOSYASI {sayilar[TOKEN_DOSYASI]:3d}  (kanon — mandal DIŞI)")
    print(f"   LITERAL       {sayilar[LITERAL]:3d}  (kanon dışı ham hex — MANDALLI)")
    print(f"   KARMA         {sayilar[KARMA]:3d}  (ternary/?? içinde gizli hex — MANDALLI)")
    print(f"   DINAMIK       {sayilar[DINAMIK]:3d}  (veri güdümlü — SERBEST, GEREK-2659)")

    ikinci = sum(siniflar[LITERAL].get(p, 0) for p in IKINCI_DERECE)
    print(f"   ↳ ikinci-derece token tablosu {ikinci} → GERÇEK AD-HOC "
          f"{sayilar[LITERAL] - ikinci}")

    cfg = _taban_oku(taban_yolu)
    if cfg is None or any(s not in cfg["toplam"] for s in MANDALLI):
        print(f"🔴 taban dosyası okunamadı ya da eksik bölüm var: {taban_yolu}")
        return 1

    # ── DOSYA BAZINDA regresyon. Toplam tek başına kördür: bir dosyada +1,
    # başkasında -1 toplamı DEĞİŞTİRMEZ ve regresyonu gizlerdi.
    kirmizi = False
    for sinif in MANDALLI:
        olculen = siniflar[sinif]
        taban = cfg["taban"][sinif]
        asanlar = [(p, n, taban.get(p, 0)) for p, n in sorted(olculen.items())
                   if n > taban.get(p, 0)]
        if asanlar:
            kirmizi = True
            print(f"🔴 RDL TOKEN MANDALI KIRILDI — {sinif}: {len(asanlar)} dosya tabanını AŞTI:")
            for p, n, t in asanlar:
                print(f"   ✕ {p}{AYRAC}{n} (taban {t})")
        if sayilar[sinif] > cfg["toplam"][sinif]:
            kirmizi = True
            print(f"🔴 {sinif} toplamı taşıyor: {sayilar[sinif]} > taban {cfg['toplam'][sinif]}")
    if kirmizi:
        print(f"   Renk token'dan gelir: {KANON[0]} içindeki token'ı kullan.")
        print("   Veri güdümlü renk gerekiyorsa hex'i literal DEĞİL değişken geçir.")
        return 1

    # ── SESSİZ GEVŞETME KAPISI. Taban ölçümden BÜYÜKSE bu ya kazanımdır
    # (biri literalleri token'a çevirmiş) ya da tabanın ELLE yukarı
    # çekilmesidir. İkisi sayıdan ayırt EDİLEMEZ, o yüzden araç ikisini de
    # aynı biçimde ele alır: UYARIYI BASAR ve tabanı ölçüme İNDİRİR.
    # İndirme, elle çekilmiş bir tabanın bir sonraki koşuya SAĞ ÇIKMASINI
    # imkânsız kılar — bu depoda kayıtlı kapı-ölüm biçimi tam olarak
    # "geçici gevşetme kalıcı oldu"dur.
    indi = False
    for sinif in MANDALLI:
        if sayilar[sinif] < cfg["toplam"][sinif]:
            print(f"⚠ TABAN ÖLÇÜMDEN BÜYÜK — {sinif}: taban {cfg['toplam'][sinif]} "
                  f"> ölçülen {sayilar[sinif]}")
            indi = True
    if indi:
        _taban_yaz(taban_yolu, cfg, siniflar)
        print(f"✅ MANDAL İNDİ ({taban_yolu.name} güncellendi) — gevşetme kalıcı olamaz.")
        return 0

    print(f"✅ RDL token mandalı sağlam: LITERAL {sayilar[LITERAL]} = taban "
          f"{cfg['toplam'][LITERAL]} · KARMA {sayilar[KARMA]} = taban "
          f"{cfg['toplam'][KARMA]}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""
MÜHÜR ENVANTERİ NÖBETİ — "sayılıyor ama doğmuyor" yüzeyi görünür kılar
(2026-08-22, kalem PK-surec-14)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`~/.claude/plans/piksel/yuzeyler.json` oyunun 131 yüzeyini SAYIYOR. Sayılmak
bir iddiadır: "bu yüzey var". Ama bir yüzey envanterde durup koddan HİÇ
doğmayabilir — `StoreItemMarketBuyModal` tam olarak buydu: gövdesi
`EmptyView()`, tek geçtiği yer kendi bildirimi.

O dosyada nedeni yazan iki satır ZATEN vardı ("kept to satisfy Xcode project
references" / "removed to comply with Apple anti-fraud guidelines"). Yani
sorun "kayıt yok" değildi; kayıt TARİHSİZDİ, dolayısıyla MAKİNE OKUNUR
DEĞİLDİ. "Bilerek boşaltıldı" ile "unutulmuş ölü kod" aynı şekle sahipti
([[feedback_vakum_basari]]). Bir sonraki denetim bunu ya "bug" diye açar ya
da silmeye kalkar — ikisi de yanlış.

═══ 🔴 ÖNCE SINIFLANDIR: HAM SAYI YANILTTI ══════════════════════════════════
İlk ölçüm "dış referansı 0 olan yüzey" saydı ve **10** verdi. Onu nöbete
çevirmek [[feedback_ham_sayi_yaniltir]] tekrarı olurdu. Çünkü bir yüzey KENDİ
dosyasında da doğabilir: `StoreGuideModal` `PurchaseScreen.swift` içinde
bildirilir VE orada sunulur; `CoinSelectSheet` `ProView.swift` içinde yaşar.
"Dış referans 0" bunları ÖLÜ sanıyordu.

Doğru ölçüm: BİLDİRİM DIŞINDA herhangi bir kullanım (dış dosya ya da kendi
dosyası fark etmez). Aynı 131 yüzey, düzeltilmiş ölçümle:

    ham "dış referansı 0"        : 10
    gerçekten hiç doğmayan       :  2   ← StoreItemMarketBuyModal, pushMaintenance

Sekizi yanlış alarmdı. Nöbet bu yüzden bildirim satırlarını sayımdan DÜŞER.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
Envanterdeki HER yüzey şu üçünden biri olmalı:
  1. CANLI   — bildirimi dışında en az bir kullanımı var.
  2. MÜHÜRLÜ — KENDİ dosyasında, yüzeyin ADINI anan bir yorum bloğunda hem
               `MÜHÜR` sözcüğü hem ISO tarih var. İki canlı biçim de geçerli:
               `// MÜHÜR 2026-08-22 — …` ve `// ⚠️ MÜHÜRLÜ — … (2026-08-17, V26)`.
               (Damga bloğu ≠ dosyanın tamamı: tek bir mühür, dosyadaki alakasız
               sembolleri kapatamaz. Ve damga KENDİ dosyasında olmalı — gerekçe
               başka dosyada durursa yüzey mühürlü sayılmaz; `CryptoMarketEquipSection`
               tam olarak bu yüzden BORÇ kütüğünde.)
  3. BORÇ    — aşağıdaki kütükte, TARİHLİ ve GEREKÇELİ olarak kayıtlı.

Üçüne de girmeyen yüzey → çıkış 1, AD AD listelenir.

Kütük BEDAVA DEĞİL: gerekçesiz kayıt reddedilir, ve kayıt ÇÖZÜLDÜĞÜNDE
(yüzey canlanır ya da mühürlenirse) nöbet YİNE kırmızı yanar — "bu satırı
sil" der. Yani muafiyet sessizce yaşayamaz ([[glossary_muhur]] disiplini).

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"
ENVANTER = Path.home() / ".claude" / "plans" / "piksel" / "yuzeyler.json"

# Damga = MÜHÜR sözcüğü + ISO tarih, AYNI yorum bloğunda.
#
# ⚠ PLAN BİÇİMİ DAR ÇIKTI (2026-08-22'de ölçüldü): kalem `MÜHÜR <tarih>`
# bitişik biçimini şart koşuyordu. Nöbet o biçimle koşunca `PassiveHarvestSheet`
# ÇIPLAK yandı — oysa o dosya ZATEN mühürlü: başlığı
# `⚠️ MÜHÜRLÜ — ÇAĞRISIZ YÜZEY (2026-08-17, V26)` diyor ve 20 satır gerekçe
# taşıyor. Depoda YAŞAYAN sözleşme bu; nöbet onu "eksik" ilan etseydi, doğru
# yapılmış bir işi bozmak için yeniden yazdırırdı.
# Sıkı kalan iki şey korunuyor: (1) MÜHÜR sözcüğü, (2) ISO tarih. Tarihsiz
# "MÜHÜR" hâlâ REDDEDİLİR — bu kalemin kapattığı kusur tam olarak tarihsizlikti.
MUHUR_SOZ = re.compile(r"MÜHÜR")
MUHUR_TARIH = re.compile(r"\d{4}-\d{2}-\d{2}")


def damgali(blok: str) -> str | None:
    """Blok mühürlüyse damganın okunabilir özeti, değilse None."""
    if not MUHUR_SOZ.search(blok):
        return None
    t = MUHUR_TARIH.search(blok)
    return f"MÜHÜR {t.group(0)}" if t else None

# ── BORÇ KÜTÜĞÜ ──────────────────────────────────────────────────────────────
# Envanterde duran ama koddan doğmayan, ve BU turda düzeltilemeyen yüzeyler.
# Her kayıt tarihli + gerekçeli. Kayıt çözülünce nöbet "sil" diye kırmızı yanar.
BORC: dict[str, dict[str, str]] = {
    "pushMaintenance": {
        "tarih": "2026-08-22",
        "kalem": "PK-surec-14",
        "neden": (
            "Ölçüldü: `MainFlowRouter.swift` içinde `func pushMaintenance` bildiriliyor "
            "ve `.maintenance` rotasını üretiyor, ama bu fonksiyonu ÇAĞIRAN yok — rota "
            "router üzerinden erişilemez. Hedef ölü DEĞİL: `MaintenanceView` hem router "
            "destination'ında hem `AppCoordinator` içinde (internet kesintisinde) "
            "çiziliyor; ölü olan yalnız push yardımcısı. MÜHÜRLENMEDİ çünkü "
            "`Routing/MainFlowRouter.swift` bu dalganın yazma kapsamı DIŞINDA (eşzamanlı "
            "dalga o dosyaya dokunuyor olabilir); kapsam dışına çıkmak başkasının işini "
            "ezerdi. Kapsam açıldığında ya çağıran bağlanır ya damga yazılır."
        ),
    },
    # Anahtar envanterdeki `ad` alanıdır (sembol DEĞİL) — `#dialog` soneki dahil.
    "CryptoMarketEquipSection#dialog": {
        "tarih": "2026-08-22",
        "kalem": "PK-surec-14",
        "neden": (
            "Ölçüldü: 187 satırlık `struct CryptoMarketEquipSection: View` yalnız kendi "
            "dosyasında bildiriliyor; koddaki başka her geçiş YORUM içinde. Sökülme kararı "
            "kayıtlı ama YANLIŞ DOSYADA: gerekçe `CryptoEquipmentView.swift` başlığında "
            "duruyor (\"2026-05-02: Eski sheet (`CryptoMarketEquipSection`) yerine bağımsız "
            "sayfa\") ve `MainFlowRouter` rota yorumunda tekrarlanıyor — yüzeyin KENDİ "
            "dosyasında tek satır bile yok. Bu, `PassiveHarvestSheet`in doğru yaptığı şeyin "
            "tersi: orada damga sökülen dosyanın başında. MÜHÜRLENMEDİ çünkü "
            "`Components/LFAGame/CryptoMarketEquipSection.swift` bu dalganın yazma kapsamı "
            "DIŞINDA. Kapsam açıldığında damga o dosyanın başına 2026-05-02 tarihiyle yazılır."
        ),
    },
}


def bildirim_deseni(sym: str) -> re.Pattern[str]:
    """Sembolün BİLDİRİM satırları — sayımdan düşülür.

    Neden gerekli: bir yüzeyin adı kendi dosyasında en az bir kez geçer (bildirimi).
    O geçişi "kullanım" saymak HER yüzeyi canlı gösterirdi; hiç saymamak ise
    kendi dosyasında sunulan yüzeyleri ölü gösterirdi (ilk ölçümün 8 yanlış
    alarmı buradan geldi).
    """
    return re.compile(
        r"^[ \t]*(?:@\w+[ \t]+)*(?:public|private|fileprivate|internal|open)?[ \t]*"
        r"(?:final[ \t]+)?(?:struct|class|enum|extension|func|typealias)[ \t]+"
        + re.escape(sym)
        + r"\b",
        re.M,
    )


def kodu_ayikla(src: str) -> str:
    """Yorumları söker — referans sayımı YALNIZ koda bakmalı.

    🔴 BU NÖBET İLK YAZILDIĞINDA KENDİ KURULUMUNU ÖLÇTÜ. Damga yorumu yüzeyin
    ADINI anıyor ("… `StoreItemMarketBuyModal` (P2P Buy Modal) …"); ham metinde
    sayınca bu geçiş "kullanım" sayıldı ve MÜHÜRLENEN yüzey CANLI göründü.
    Yani damgayı yazmak, damganın aradığı kusuru gizliyordu. Bir yorumda adı
    geçmek bir yüzeyi DOĞURMAZ; sayım kodu görür, sözü değil.
    Satır içi `//`, dize literalinin içindeyse kesilmez (tek tırnak sayımı).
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


PREVIEW_BASI = re.compile(r"#Preview\b[^{]*\{")
OLU_ILAN = re.compile(r"ÖLÜ YÜZEY MÜHÜRÜ")


def preview_disi(kod: str) -> str:
    """`#Preview { … }` bloklarını KESER — önizleme bir ÜRETİM kullanımı değildir.

    🔴 NİYE EKLENDİ (2026-09-08, PK-surec-15 turunda): sınıflandırma bir
    yüzeyi "CANLI" saymak için KENDİ `#Preview`ındaki çağrıyı yeterli
    buluyordu. Ama PK-surec-15'in `Market.swift`i ölü ilan etme ÖLÇÜTÜ tam
    olarak buydu — *"yalnız kendi #Preview'larından doğuyor"*. Yani nöbet,
    hizmet ettiği doktrinin ölçütünü kendi sayımında ihlal ediyordu.
    Önizleme derleyiciye görünür, OYUNCUYA görünmez.

    🔴 VE BU DÜZELTMENİN BEDELİ BİR DERSTİ. Değişikliği yapmadan önce "kaç
    yüzey kayar" diye AYRI bir ölçüm betiği yazdım; **0/131** dedi ve ben
    ona inanıp bu satıra "sıfır kaydırıyor" diye yazdım. Betik yalan
    söylüyordu: `yuzeyler.json`daki `dosya` alanı `CryptoHighway/`e GÖRELİ,
    ben ise depo köküne ekliyordum — her yüzey `own not in dosyalar` ile
    SESSİZCE atlandı ve döngü hiç dönmedi. **Aracın başarısızlığı
    başarısıyla aynı şekle sahipti** ([[feedback_vakum_basari]]).
    Gerçek sayı nöbetin kendi koşumundan geldi: **4 yüzey** — hepsi yalnız
    ölü ilan edilmiş `Market.swift`ten ve kendi `#Preview`larından "canlı"
    görünüyordu (InfoCloseSheet · IntervalsSheet · SearchAndFavoritesSheet ·
    LeverageWarningSheet). Dördü de bu turda mühürlendi.
    """
    out, i = [], 0
    while True:
        m = PREVIEW_BASI.search(kod, i)
        if not m:
            out.append(kod[i:])
            break
        out.append(kod[i:m.start()])
        derinlik, j = 1, m.end()
        while j < len(kod) and derinlik:
            if kod[j] == "{":
                derinlik += 1
            elif kod[j] == "}":
                derinlik -= 1
            j += 1
        i = j
    return "".join(out)


def muhur_bloklari(metin: str) -> list[str]:
    """Ardışık `//` yorum satırlarından oluşan, içinde tarihli damga geçen bloklar.

    Blok mantığı bilinçli: dosyanın HERHANGİ bir yerinde `MÜHÜR` görmek yetseydi,
    tek bir damga o dosyadaki alakasız sembolleri de kapatırdı — muafiyet
    mesafeye göre verilmiş olurdu, KARARA göre değil.
    """
    bloklar: list[str] = []
    kovada: list[str] = []

    def kapat() -> None:
        if kovada and damgali("\n".join(kovada)):
            bloklar.append("\n".join(kovada))

    for satir in metin.split("\n"):
        if satir.lstrip().startswith("//"):
            kovada.append(satir)
            continue
        kapat()
        kovada = []
    kapat()
    return bloklar


def swift_oku() -> dict[Path, tuple[str, str]]:
    """Her dosya için (ham, kod) — ham damga blokları için, kod referans sayımı için."""
    icerik: dict[Path, tuple[str, str]] = {}
    for yol in KAYNAK.rglob("*.swift"):
        if any(p in str(yol) for p in ("/build/", "DerivedData", "/Pods/")):
            continue
        ham = yol.read_text(encoding="utf-8", errors="replace")
        icerik[yol] = (ham, preview_disi(kodu_ayikla(ham)))
    return icerik


def olu_ilan_edilenler(dosyalar: dict[Path, tuple[str, str]]) -> set[Path]:
    """Başlığında `ÖLÜ YÜZEY MÜHÜRÜ` taşıyan dosyalar.

    🔴 CANLILIK GEÇİŞLİ DEĞİLDİR. Sınıflandırma "bir dış dosyada geçiyorsa
    CANLI" diyordu — ama o dış dosyanın KENDİSİ ölü ilan edilmiş olabilir.
    O zaman yüzey canlı değil, ÖLÜ BİR EBEVEYNDEN canlıdır
    ([[feedback_var_olmak_anlamli_degil]]: bulmak, anlamlı olmak değildir).
    Ölü ilan bir ÇIKARIM değil, insanın YAZDIĞI tarihli bir olgudur — o
    yüzden bu süzgeç tahmin yürütmez, kaydı okur.

    ⚠ Bugün 3 dosya ölü ilan edilmiş: `Market.swift` (2026-08-14) ·
      `CryptoMarket.swift` (2026-08-22, PK-surec-15) · `LivePriceText.swift`.
      Bu süzgeç + `preview_disi` birlikte **4 yüzeyi** CANLI kovasından
      çıkardı; dördü de `Market.swift`in sheet'leriydi ve dördü de aynı
      turda mühürlendi. Yani kusur teorik değildi: ölü bir ekranın dört
      sheet'i, ölü ebeveynleri sayesinde denetimden geçiyordu.
    """
    return {y for y, (ham, _) in dosyalar.items() if OLU_ILAN.search(ham[:4000])}


def siniflandir(yuzey: dict, dosyalar: dict[Path, tuple[str, str]]) -> tuple[str, str]:
    """(kova, ayrinti) döndürür. Kova: CANLI | MUHURLU | CIPLAK | OLCULEMEDI."""
    ad = yuzey["ad"]
    # `AccountInfo#alert` gibi bileşik adlarda ölçülecek sembol, kabı olan
    # görünümdür — alert'in kendi adı yoktur.
    sym = ad.split("#")[0]
    own = KAYNAK / yuzey["dosya"]
    if own not in dosyalar:
        return "OLCULEMEDI", f"dosya okunamadı: {yuzey['dosya']}"

    ham, kod = dosyalar[own]
    pat = re.compile(r"\b" + re.escape(sym) + r"\b")
    # ÖLÜ İLAN EDİLMİŞ dosyalar canlılık BAĞIŞLAMAZ (bkz. olu_ilan_edilenler).
    olu = olu_ilan_edilenler(dosyalar)
    dis = sum(1 for y, (_, k) in dosyalar.items()
              if y != own and y not in olu and pat.search(k))
    dis_olu = sum(1 for y, (_, k) in dosyalar.items()
                  if y != own and y in olu and pat.search(k))
    ic_ham = len(pat.findall(kod))
    bildirim = len(bildirim_deseni(sym).findall(kod))
    ic_kullanim = ic_ham - bildirim
    if dis > 0 or ic_kullanim > 0:
        ek = f" (ölü ebeveynden {dis_olu} — SAYILMADI)" if dis_olu else ""
        return "CANLI", f"dış={dis} içKullanım={ic_kullanim}{ek}"

    for blok in muhur_bloklari(ham):
        # Damga bloğu yüzeyin ADINI anmalı — tek mühür, dosyadaki alakasız
        # sembolleri kapatamaz.
        if sym in blok:
            return "MUHURLU", (damgali(blok) or "MÜHÜR")
    return "CIPLAK", f"dış=0 içKullanım=0 damga yok → {yuzey['dosya']}"


def vakum_kapilari(dosyalar: dict[Path, tuple[str, str]], envanter: dict) -> list[str]:
    """Aracın BAŞARISIZLIĞI başarısıyla aynı şekle sahip olmasın diye."""
    hata: list[str] = []

    # V1 — kaynak ağacı gerçekten okundu mu? Boş okuma "hiç ihlal yok" üretirdi.
    if len(dosyalar) < 400:
        hata.append(
            f"kaynak ağacından yalnız {len(dosyalar)} .swift okundu (beklenen 400+). "
            f"Yol yanlış olabilir: {KAYNAK}"
        )

    # V2 — damga dedektörü hem KÖR hem GEVŞEK olmamalı. İki canlı biçim de
    # tanınmalı (bitişik ve parantezli), tarihsiz olan REDDEDİLMELİ.
    if not damgali("// MÜHÜR 2026-08-22 — x"):
        hata.append("DEDEKTÖR KÖR: `MÜHÜR <tarih>` biçimi tanınmıyor.")
    if not damgali("//  ⚠️ MÜHÜRLÜ — ÇAĞRISIZ YÜZEY (2026-08-17, V26)"):
        hata.append("DEDEKTÖR KÖR: depoda yaşayan `MÜHÜRLÜ … (tarih)` biçimi tanınmıyor.")
    if damgali("// MÜHÜR yakında yazılacak"):
        hata.append("DEDEKTÖR GEVŞEK: tarihsiz 'MÜHÜR' de kabul ediliyor.")
    if damgali("// 2026-08-17 tarihinde dokunuldu"):
        hata.append("DEDEKTÖR GEVŞEK: MÜHÜR sözcüğü olmadan salt tarih kabul ediliyor.")

    # V2b — YORUMDAKİ AD KULLANIM DEĞİLDİR. Bu nöbetin ilk sürümü tam burada
    # yanıldı ve mühürlenen yüzeyi CANLI gösterdi; damga kendi kusurunu gizledi.
    if re.search(r"\bZZYorumSonda\b", kodu_ayikla("// yorumda: ZZYorumSonda\nlet a = 1")):
        hata.append(
            "DEDEKTÖR GEVŞEK: yorumda geçen ad 'kullanım' sayılıyor — "
            "damga yazmak kusuru gizler."
        )
    # Ters yön: gerçek kod satırı KESİLMEMELİ, yoksa her şey ölü görünür.
    if not re.search(r"\bZZKodSonda\b", kodu_ayikla("let x = ZZKodSonda() // yorum")):
        hata.append("DEDEKTÖR AŞIRI: yorum sökücü gerçek kodu da siliyor.")

    # V3 — `all([])` tuzağı: var olmayan bir ad CIPLAK kovasına DÜŞMELİ.
    # Sentetik sonda bilerek envantere YAZILMAZ (envantere sahte kalem yazmak
    # kaydı kirletir); bellekte üretilir ve gerçek bir dosyaya nişan alır.
    sonda_dosya = next(iter(sorted(dosyalar)), None)
    if sonda_dosya is None:
        hata.append("VAKUM: hiç .swift okunamadı, sonda çalıştırılamadı.")
    else:
        kova, _ = siniflandir(
            {"ad": "ZZTestYuzey", "dosya": str(sonda_dosya.relative_to(KAYNAK))},
            dosyalar,
        )
        if kova != "CIPLAK":
            hata.append(
                f"DEDEKTÖR KÖR: var olmayan `ZZTestYuzey` '{kova}' kovasına atandı — "
                "sınıflandırıcı hiçbir zaman ihlal göremez."
            )
        # Ters yön: gerçekten kullanılan bir sembol CANLI olmalı, yoksa
        # sınıflandırıcı her şeyi 'ciplak' gösterip kütüğü şişirir.
        kova2, ayr = siniflandir(
            {"ad": "SelectPairSheet", "dosya": "NewComponents/Sheets/SelectPairSheet.swift"},
            dosyalar,
        )
        if kova2 != "CANLI":
            hata.append(
                f"DEDEKTÖR TERS: bilinen canlı yüzey `SelectPairSheet` '{kova2}' ({ayr}) — "
                "kontrol ölçümü çöktü."
            )

    # V4 — envanter kendi içinde tutarlı mı?
    ys = envanter.get("yuzeyler", [])
    if envanter.get("toplam") != len(ys):
        hata.append(
            f"ENVANTER TUTARSIZ: `toplam`={envanter.get('toplam')} ama liste {len(ys)} kalem."
        )
    if len(ys) < 100:
        hata.append(f"ENVANTER KÜÇÜLMÜŞ: yalnız {len(ys)} yüzey — sessizce budanmış olabilir.")

    # V5 — kütük gerekçesiz olamaz.
    for ad, kayit in BORC.items():
        if not re.fullmatch(r"\d{4}-\d{2}-\d{2}", kayit.get("tarih", "")):
            hata.append(f"BORÇ `{ad}` tarihsiz — kayıt değil, niyet beyanı.")
        if len(kayit.get("neden", "")) < 60:
            hata.append(f"BORÇ `{ad}` gerekçesiz — gerekçesiz muafiyet kuralı sessizce deler.")

    return hata


def main() -> int:
    if not ENVANTER.exists():
        print(f"🔴 ÖLÇÜLEMEDİ: {ENVANTER} yok — 'bakamadım' ile 'temiz' aynı değildir.")
        return 1
    envanter = json.loads(ENVANTER.read_text(encoding="utf-8"))
    dosyalar = swift_oku()

    vakum = vakum_kapilari(dosyalar, envanter)
    if vakum:
        print(f"🔴 VAKUM KAPISI: {len(vakum)}\n")
        for v in vakum:
            print(f"   ✕ {v}")
        return 1

    ys = envanter["yuzeyler"]
    kovalar: dict[str, list[tuple[str, str]]] = {
        "CANLI": [], "MUHURLU": [], "CIPLAK": [], "OLCULEMEDI": []
    }
    for y in ys:
        kova, ayrinti = siniflandir(y, dosyalar)
        kovalar[kova].append((y["ad"], ayrinti))

    # 🔴 HER kalem bir kovaya atanmalı. Atanan ≠ toplam ise ölçüm RET.
    atanan = sum(len(v) for v in kovalar.values())
    if atanan != len(ys):
        print(f"🔴 ÖLÇÜM RET: {len(ys)} yüzeyin yalnız {atanan} tanesi kovaya atandı.")
        return 1

    ihlaller: list[str] = []
    for ad, ayrinti in kovalar["OLCULEMEDI"]:
        ihlaller.append(f"`{ad}` ÖLÇÜLEMEDİ — {ayrinti}. Envanter kodla ayrışmış.")

    ciplak_adlar = {ad for ad, _ in kovalar["CIPLAK"]}
    for ad, ayrinti in kovalar["CIPLAK"]:
        if ad in BORC:
            continue
        ihlaller.append(
            f"`{ad}` envanterde SAYILIYOR ama koddan DOĞMUYOR ({ayrinti}) ve KENDİ "
            "dosyasında tarihli damgası yok. Silme ([[feedback_transform_dont_delete]]) — "
            "ya çağıranını bağla ya adını anan tarihli bir damga yaz: "
            "`// MÜHÜR <YYYY-AA-GG> — …` veya `// ⚠️ MÜHÜRLÜ — … (<YYYY-AA-GG>, …)`."
        )

    # Kütük BAYATLAMAZ: çözülen borç silinmek zorunda, yoksa muafiyet ölümsüzleşir.
    for ad in BORC:
        if ad in ciplak_adlar:
            continue
        if not any(y["ad"] == ad for y in ys):
            ihlaller.append(f"BORÇ `{ad}` envanterde YOK — kütük satırı BAYAT, sil.")
        else:
            ihlaller.append(
                f"BORÇ `{ad}` artık çıplak değil (canlandı ya da mühürlendi) — "
                "kütük satırı BAYAT, sil."
            )

    if ihlaller:
        print(f"🔴 MÜHÜR ENVANTERİ İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        print(
            f"\n   (kovalar: canlı {len(kovalar['CANLI'])} · mühürlü "
            f"{len(kovalar['MUHURLU'])} · çıplak {len(kovalar['CIPLAK'])} / {len(ys)})"
        )
        return 1

    print(f"✅ MÜHÜR ENVANTERİ TEMİZ — {len(ys)} yüzeyin hepsi hesaplı")
    print(
        f"   · canlı {len(kovalar['CANLI'])} (bildirimi dışında kullanımı var)"
        f" · mühürlü {len(kovalar['MUHURLU'])} · borç {len(BORC)}"
    )
    for ad, ayrinti in kovalar["MUHURLU"]:
        print(f"   · MÜHÜRLÜ {ad} — {ayrinti}")
    # Borç GÖRÜNÜR kalır: sessiz muafiyet, muafiyetin en kötü hâlidir.
    for ad, kayit in BORC.items():
        print(f"   · ⚠ BORÇ {ad} ({kayit['tarih']}, {kayit['kalem']}) — henüz mühürsüz")
    return 0


if __name__ == "__main__":
    sys.exit(main())

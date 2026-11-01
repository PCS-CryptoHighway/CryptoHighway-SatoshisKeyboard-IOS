#!/usr/bin/env python3
"""
RDL ALERT MANDALI — sistem `alert`i tek yönlü geri çekilir, asla geri gelmez.
(2026-08-22, PK-gorsel-05)

═══ KUSUR NEYDİ ═══════════════════════════════════════════════════════════════
Ölçüldü: `View/` · `Components/` · `NewComponents/` altında 17 sistem alert'i
canlıydı (15 `.alert(` + `PurchaseAlerts.swift`te 2 nokta-öneksiz `alert(`).
Bunların 5'i KAYIT HUNİSİNİN tamamı, 2'si oyunun en güvenlik-kritik para
yüzeyi. Oyuncu hata anında MARKASIZ iOS kutusu görüyordu.

Ve bu sayının artmasını engelleyen HİÇBİR ŞEY yoktu: `tools/numbers/` altında
17 nöbet vardı, alert'e bakan SIFIRDI. Yeni bir ekran bir alert daha eklese
kimse fark etmezdi — tıpkı bugün 17'ye çıkmasını kimsenin fark etmediği gibi.

═══ NEDEN MANDAL (sabit eşik değil) ═══════════════════════════════════════════
Sabit eşik "17" yazsaydı, dönüşüm ilerledikçe eşik yalan söylemeye başlardı:
15'e inen bir depoda "17'ye kadar serbestsin" demek, iki alert'in SESSİZCE
geri gelmesine izin vermektir. Mandal tek yönlüdür — taban ancak DÜŞER.

DOSYA BAZINDA de tutulur, çünkü toplam tek başına kördür: bir dosyada +1,
başkasında -1 olsa toplam AYNI kalır ve regresyon görünmez olurdu.

═══ NEDEN `confirmationDialog(` AYRI SAYILIR ══════════════════════════════════
`confirmationDialog` bu mandalın konusu DEĞİLDİR ve olamaz: aynı turda kayıtlı
bir dal (PK-guvenlik-11) yeni bir `confirmationDialog` EKLEMEK zorunda. Tek
sayaç kullanılsaydı bu nöbet, DOĞRU YAPILMIŞ bir işin üstüne kırmızı yakardı.
Sayılır ve BASILIR (görünürlük), ama mandala girmez.

═══ VAKUM KORUMASI ════════════════════════════════════════════════════════════
Bu aracın BAŞARISIZLIĞI başarısıyla aynı şekle sahip olabilirdi: yol yanlışsa
tarama 0 isabet döner ve "hiç alert yok, tebrikler" derdi. 17 isabetli bir
depoda 0 bulmak TEMİZLİK DEĞİL, aracın kırıldığının işaretidir → çıkış 2.
Aynı gerekçeyle taranan dosya sayısı da eşik altındaysa çıkış 2.

Kullanım:  python3 tools/numbers/rdl_alert_guard.py
Çıkış   :  0 yeşil (gerekirse mandal indi) · 1 regresyon · 2 vakum
"""

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
TABAN_DOSYA = "tools/numbers/rdl_alert_baseline.txt"

TARAMA_KOKLERI = [
    "CryptoHighway/View",
    "CryptoHighway/Components",
    "CryptoHighway/NewComponents",
]

# Nokta-öneksiz `alert(` (View uzantısı gövdesi) DE sayılır — `PurchaseAlerts`
# oradan doğuyordu ve `.alert(` arayan bir tarama onu HİÇ görmezdi.
# Öndeki negatif bakış `purchaseFaultAlert(` / `restoreOutcomeAlert(` gibi
# BÜYÜK A'lı adları dışarıda tutar (büyük/küçük harf duyarlı arama).
ALERT_DESENI = re.compile(r"(?<![A-Za-z0-9_])alert\s*\(")
DIYALOG_DESENI = re.compile(r"(?<![A-Za-z0-9_])confirmationDialog\s*\(")

# Bir isabetin "kapsamı": alert satırı + izleyen 8 KOD satırı. İzin listesi
# sembolü bu pencerede aranır — çünkü `.alert(` çok satırlı yazıldığında
# tetikleyici (`isPresented: $x`) alert satırında DEĞİL, altındadır.
PENCERE = 8

AYRAC = " · "


def _yorumlari_soy(kaynak: str):
    """Yorumları ve string gövdelerini SATIR YAPISI BOZULMADAN boşaltır.

    İki çıktı döner:
      kod   — yorumlar boşaltılmış (string'ler DURUR; sembol penceresi bunu okur)
      sayim — yorumlar + string gövdeleri boşaltılmış (isabet sayımı bunu okur)

    Neden gerekli: bu depoda yorum bir KAYITTIR ve bu dosyanın kendi başlığı
    bile `alert(` kelimesini onlarca kez geçirir. Yorum soyulmazsa nöbet kendi
    dokümantasyonunu "isabet" sayardı — kapının kendi kurulumunu ölçmesi.
    Satır numarası KORUNUR: silinen her karakter boşlukla değiştirilir, çünkü
    bulgu satırla değil sembolle çapalanır ama rapor satırı basar.
    """
    kod = []
    sayim = []
    i = 0
    n = len(kaynak)
    durum = "normal"  # normal | satir_yorum | blok_yorum | string | uc_string
    blok_derinlik = 0
    k_satir = []
    s_satir = []

    def yaz(ch, kod_ch, sayim_ch):
        if ch == "\n":
            kod.append("".join(k_satir))
            sayim.append("".join(s_satir))
            k_satir.clear()
            s_satir.clear()
        else:
            k_satir.append(kod_ch)
            s_satir.append(sayim_ch)

    while i < n:
        ch = kaynak[i]
        ikili = kaynak[i:i + 2]
        ucler = kaynak[i:i + 3]

        if durum == "normal":
            if ikili == "//":
                durum = "satir_yorum"
                yaz(" ", " ", " ")
                yaz(" ", " ", " ")
                i += 2
                continue
            if ikili == "/*":
                durum = "blok_yorum"
                blok_derinlik = 1
                yaz(" ", " ", " ")
                yaz(" ", " ", " ")
                i += 2
                continue
            if ucler == '"""':
                durum = "uc_string"
                for _ in range(3):
                    yaz('"', '"', " ")
                i += 3
                continue
            if ch == '"':
                durum = "string"
                yaz('"', '"', '"')
                i += 1
                continue
            yaz(ch, ch, ch)
            i += 1
            continue

        if durum == "satir_yorum":
            if ch == "\n":
                durum = "normal"
                yaz("\n", "", "")
            else:
                yaz(" ", " ", " ")
            i += 1
            continue

        if durum == "blok_yorum":
            if ikili == "/*":
                blok_derinlik += 1
                yaz(" ", " ", " ")
                yaz(" ", " ", " ")
                i += 2
                continue
            if ikili == "*/":
                blok_derinlik -= 1
                yaz(" ", " ", " ")
                yaz(" ", " ", " ")
                i += 2
                if blok_derinlik == 0:
                    durum = "normal"
                continue
            yaz("\n" if ch == "\n" else " ", " ", " ")
            i += 1
            continue

        if durum == "uc_string":
            if ucler == '"""':
                durum = "normal"
                for _ in range(3):
                    yaz('"', '"', " ")
                i += 3
                continue
            yaz(ch, ch, " " if ch != "\n" else "\n")
            i += 1
            continue

        # durum == "string"
        if ch == "\\" and i + 1 < n:
            yaz(kaynak[i], kaynak[i], " ")
            yaz(kaynak[i + 1], kaynak[i + 1], " ")
            i += 2
            continue
        if ch == '"':
            durum = "normal"
            yaz('"', '"', '"')
            i += 1
            continue
        if ch == "\n":
            # Kapanmamış string — kaynak bozuk; satırı kapat, durumu sıfırla.
            durum = "normal"
            yaz("\n", "", "")
            i += 1
            continue
        yaz(ch, ch, " ")
        i += 1

    kod.append("".join(k_satir))
    sayim.append("".join(s_satir))
    return kod, sayim


def sayim(kokler=None):
    """Taramanın TEK kaynağı. Döner: (isabetler, diyaloglar, taranan_dosya).

    `isabetler` = [(rel_yol, satir_no, pencere_metni)]
    Parametreli olmasının sebebi ölçülebilirlik: vakum dalı, sahte bir kökle
    çağrılarak GERÇEKTEN sınanabilir (kapı kendi kurulumunu ölçmesin).
    """
    if kokler is None:
        kokler = TARAMA_KOKLERI

    isabetler = []
    diyaloglar = []
    taranan = 0

    for kok_adi in kokler:
        kok = KOK / kok_adi
        if not kok.is_dir():
            continue
        for yol in sorted(kok.rglob("*.swift")):
            taranan += 1
            try:
                ham = yol.read_text(encoding="utf-8")
            except (OSError, UnicodeDecodeError):
                continue
            kod, say = _yorumlari_soy(ham)
            rel = str(yol.relative_to(KOK))
            for idx, satir in enumerate(say):
                if ALERT_DESENI.search(satir):
                    pencere = "\n".join(kod[idx:idx + PENCERE + 1])
                    isabetler.append((rel, idx + 1, pencere))
                if DIYALOG_DESENI.search(satir):
                    diyaloglar.append((rel, idx + 1))

    return isabetler, diyaloglar, taranan


def _taban_oku():
    """Taban dosyasını GİDİŞ-DÖNÜŞ korunacak biçimde parçalar."""
    yol = KOK / TABAN_DOSYA
    if not yol.exists():
        return None
    bas, izin_ham = [], []
    toplam = None
    taban = {}
    izinler = []
    bolum = None
    for ham in yol.read_text(encoding="utf-8").splitlines():
        s = ham.strip()
        if s in ("[TOPLAM]", "[TABAN]", "[IZIN]"):
            bolum = s
            continue
        if bolum is None:
            bas.append(ham)
            continue
        if bolum == "[IZIN]":
            izin_ham.append(ham)
        if not s or s.startswith("#"):
            continue
        if bolum == "[TOPLAM]":
            toplam = int(s)
        elif bolum == "[TABAN]":
            parca = [p.strip() for p in s.split(AYRAC)]
            if len(parca) == 2:
                taban[parca[0]] = int(parca[1])
        elif bolum == "[IZIN]":
            parca = [p.strip() for p in s.split(AYRAC)]
            izinler.append(parca)
    return {
        "bas": bas,
        "toplam": toplam,
        "taban": taban,
        "izinler": izinler,
        "izin_ham": izin_ham,
    }


def _taban_yaz(cfg, yeni_toplam, yeni_taban):
    """Mandalı İNDİRİR. Yalnız [TOPLAM] ve [TABAN] yeniden yazılır; başlık ve
    [IZIN] bölümü (gerekçeleriyle birlikte) AYNEN korunur — gerekçe bir
    kayıttır, araç onu ezmez."""
    satirlar = list(cfg["bas"])
    satirlar += ["[TOPLAM]", str(yeni_toplam), ""]
    satirlar += ["[TABAN]"]
    satirlar += [f"{p}{AYRAC}{n}" for p, n in sorted(yeni_taban.items()) if n > 0]
    satirlar += ["", "[IZIN]"]
    satirlar += cfg["izin_ham"]
    (KOK / TABAN_DOSYA).write_text("\n".join(satirlar).rstrip("\n") + "\n", encoding="utf-8")


# Mandal/taban yazımı yalnız `--yaz` ile; `--ilk-olcum` yalnız olmayan tabanı kurar — süit salt-okur (tools/ortak/yazim_kapisi.py, 2026-11-01).
import os as _os, sys as _sys  # noqa: E401,E402
_sys.path.insert(0, _os.path.join(_os.path.dirname(_os.path.abspath(__file__)), "..", "ortak"))
import yazim_kapisi  # noqa: E402
yazim_kapisi.kur()


def main(kokler=None):
    isabetler, diyaloglar, taranan = sayim(kokler)

    # ── 🔴 VAKUM: 17 isabetli bir depoda 0 bulmak "temiz" değil, KIRIK araçtır.
    if taranan < 20:
        print(f"🔴 VAKUM: yalnız {taranan} .swift tarandı — tarama kökü yanlış.")
        print(f"   kökler: {kokler or TARAMA_KOKLERI}")
        return 2
    if not isabetler:
        print("🔴 VAKUM: HİÇ alert isabeti yok. Bu depoda bu sonuç aracın")
        print("   kırıldığını gösterir; 'sıfır alert' iyi haber DEĞİLDİR.")
        return 2

    cfg = _taban_oku()
    if cfg is None or cfg["toplam"] is None:
        print(f"🔴 taban dosyası okunamadı: {TABAN_DOSYA}")
        return 1

    # ── İzin listesi hijyeni: GEREKÇESİZ muafiyet kabul edilmez.
    for parca in cfg["izinler"]:
        if len(parca) != 3 or not parca[2]:
            print("🔴 izin listesinde GEREKÇESİZ satır:")
            print(f"   {AYRAC.join(parca)}")
            print("   Muafiyet bir karardır; kaydı olmadan verilmez.")
            return 1

    # ── İsabetleri muaf / serbest diye ayır.
    kullanilan = set()
    serbest = {}
    muaf = 0
    for rel, satir_no, pencere in isabetler:
        eslesme = None
        for i, (yol, sembol, _ger) in enumerate(cfg["izinler"]):
            if yol == rel and sembol in pencere:
                eslesme = i
                break
        if eslesme is not None:
            kullanilan.add(eslesme)
            muaf += 1
        else:
            serbest[rel] = serbest.get(rel, 0) + 1

    serbest_toplam = sum(serbest.values())
    taban = cfg["taban"]

    print(f"ⓘ TARAMA: {len(isabetler)} alert isabeti / {taranan} dosya "
          f"(muaf {muaf} · serbest {serbest_toplam} · taban {cfg['toplam']})")
    if diyaloglar:
        # Mandala GİRMEZ — yalnız görünürlük.
        print(f"ⓘ confirmationDialog: {len(diyaloglar)} isabet (mandal DIŞI, kasıtlı)")

    # ── DOSYA BAZINDA regresyon. Toplam tek başına kördür.
    asanlar = [(p, n, taban.get(p, 0)) for p, n in sorted(serbest.items())
               if n > taban.get(p, 0)]
    if asanlar:
        print(f"🔴 RDL MANDALI KIRILDI — {len(asanlar)} dosya tabanını AŞTI:")
        for p, n, t in asanlar:
            print(f"   ✕ {p}{AYRAC}{n} serbest alert (taban {t})")
        print("   Sistem alert'i GERİ GELMEZ: yüzeyi RDL kart/overlay diline çevir,")
        print(f"   ya da gerekçesiyle {TABAN_DOSYA} [IZIN] listesine yaz.")
        return 1

    if serbest_toplam > cfg["toplam"]:
        print(f"🔴 RDL MANDALI KIRILDI — serbest {serbest_toplam} > taban {cfg['toplam']}")
        return 1

    # ── Bayat izin satırı: hiçbir isabeti muaf etmiyor. Kırmızı DEĞİL (aynı
    # turda 19 ajan bu dosyalara dokunuyor; biri yüzeyi çevirince satır doğal
    # olarak boşa düşer), ama SESSİZ de değil — çürüyen muafiyet görünür kalır.
    bayat = [cfg["izinler"][i] for i in range(len(cfg["izinler"])) if i not in kullanilan]
    for parca in bayat:
        print(f"ⓘ BAYAT muafiyet (artık hiçbir isabeti karşılamıyor): {AYRAC.join(parca[:2])}")

    # ── MANDAL İNER: taban altına düşüldüyse taban OTOMATİK güncellenir.
    # Bu dal olmadan bu araç bir mandal değil SABİT EŞİK olurdu: 13'e inmiş bir
    # depoda "15'e kadar serbestsin" demek, iki alert'in sessizce geri
    # gelmesine izin vermektir. Kazanılan zemin aynı turda kilitlenir.
    #
    # Toplam eşitse dağılım da eşittir: hiçbir dosya tabanını aşmadıysa
    # (yukarıda ölçüldü) her dosya ≤ tabanıdır, toplamları eşitse hepsi eşittir.
    if serbest_toplam < cfg["toplam"]:
        _taban_yaz(cfg, serbest_toplam, serbest)
        print(f"✅ MANDAL İNDİ: taban {cfg['toplam']} → {serbest_toplam} "
              f"({TABAN_DOSYA} güncellendi)")
        return 0

    print(f"✅ RDL mandalı sağlam: serbest {serbest_toplam} = taban {cfg['toplam']}")
    return 0


sys.exit(main())

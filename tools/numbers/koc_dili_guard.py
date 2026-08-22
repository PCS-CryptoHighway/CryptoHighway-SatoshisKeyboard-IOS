#!/usr/bin/env python3
"""
KOÇ DİLİ NÖBETİ — ustanın sesi DOKTRİN CÜMLESİDİR, kural kitabı değil (2026-08-22)

`LFAPlayView.coachHardPrompts` havuzu K4 hükmüyle "USTANIN SESİ" sınıfına
konmuştu. İki elemanı bu sınıfa ait DEĞİLDİ ve V27'de çıkarıldı:

  🔴 "RULE 1: IT WILL HURT MORE." — kural-kitabı alıntısı VE eleman 0'ın
     ikizi. Tek tüketici `coachHardPrompts.randomElement()` (`coachTick`)
     olduğu için oyuncu aynı cümleyi bir kez çıplak doktrin, bir kez
     "uyulacak madde" olarak görüyordu. Önek gitti, cümle KALDI.
  🔴 "LISTEN TO ME." — saf dikkat emri; hiçbir mekanizmayı isimlendirmiyor.
     Kardeş havuz `coachOmegatsuPrompts` V10'da (2026-08-17) tam bu
     sınıftan çıkarılmıştı → [[feedback_ikiz_ekran]]: kardeşte kapatılan
     kusur burada yaşayamaz.

Bu nöbet İKİSİNİN DE geri gelmesini kırmızıya çevirir.

═══ 🔴 VAKUM — bu nöbet yazılırken ÖLÇÜLEN üç tuzak ═══════════════════════

1) YORUM KODU TAKLİT EDER. Naif `grep -i` bu dosyada ZATEN 2 yanlış isabet
   üretiyor ve düzeltmeden SONRA daha da fazlasını üretecekti:
     · `// amber — rule 1`                  (`coachColor`, bir YORUM)
     · `// omegatsu result listener`        (bir YORUM)
     · K4 tarihçesi: `("BENİ DİNLE."→"LISTEN TO ME.",`  (bir YORUM)
     · V27 gerekçe bloğu — kusuru ANLATIYOR, işlemiyor
   Yani yorum sökücü olmadan bu nöbet, YASAYI YAZMAYI cezalandırırdı.
   [[feedback_vakum_basari]] · "bir yorum, kodu taklit edebilir".

2) SIFIR İSABET = TEMİZ DEĞİL. Yol yanlışsa / sembol yeniden adlandırılmışsa
   tarama 0 isabet bulur ve YEŞİL yanar — kusur DURURKEN. Bu yüzden her
   koşuda `private let coachHardPrompts` sembolünün BULUNDUĞU, havuzların
   ayrıştırıldığı ve doktrin cümlesinin YERİNDE olduğu ayrıca iddia edilir.

3) ÇAPA GÜNÜN DURUMUNA DEĞİL, DEDEKTÖRE ATILIR. Nöbet kendi kurulumunu
   ölçmez: dedektör her koşuda SENTETİK girdilerle sınanır (kirli havuz →
   isabet · temiz havuz → sıfır ama AYRIŞTIRILMIŞ · yalnız-yorum → sıfır
   ama naif tarama pozitif · izin listesi → gerekçesiz muafiyet REDDEDİLİR).
   Böylece "bugün mount yok" tipi bir çapa düzeltmeyi cezalandıramaz.

İKİZ YARATMA YASAĞI: yorum sökücü YENİDEN YAZILMADI — emsal
`altin_yasasi_guard.kodu_ayikla` import edilir ("dört kopya kaçınılmaz
olarak dört farklı gerçeğe ayrışır").

⚠ LFA MEKANİĞİ DONUK: bu nöbet yalnız COPY havuzlarının DİLİNE bakar.
   Tap zone / combo / drop / tören zamanlaması kapsam DIŞIDIR.

Çıkış kodu: ihlal ya da vakum varsa 1.
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
HEDEF = IOS_KOK / "CryptoHighway" / "View" / "Main" / "Game" / "LFAPlayView.swift"

# Nöbetin YANLIŞ ŞEYİ ölçmediğinin kanıtı: bu sembol bulunamazsa 0 isabet
# "temiz" değil ÖLÇÜLEMEDİ demektir.
ZORUNLU_SEMBOL = "coachHardPrompts"
# Reader'ın kendi doktrin cümlesi. Havuzdan DÜŞERSE ya ayrıştırma yanlış
# yerdedir ya da doktrin silinmiştir — ikisi de kırmızıdır.
DOKTRIN_CUMLESI = "IT WILL HURT MORE."

# İKİZ YARATMA YASAĞI — sökücü kopyalanmaz, emsalden alınır. Başarısız
# import'u burada YUTMUYORUZ; vakum kapısı KIRMIZI raporlar (sessiz fallback
# tam olarak "aracın başarısızlığı başarısıyla aynı şekle sahip" olurdu).
sys.path.insert(0, str(Path(__file__).resolve().parent))
try:
    from altin_yasasi_guard import kodu_ayikla  # type: ignore
except Exception:  # pragma: no cover - vakum kapısı bildirir
    kodu_ayikla = None  # type: ignore[assignment]

DIZE = re.compile(r'"((?:[^"\\]|\\.)*)"')
HAVUZ = re.compile(
    r"private\s+let\s+(coach\w*Prompts)\s*:\s*\[String\]\s*=\s*\[([^\]]*)\]", re.S
)

# Emir kipi sınıfı. Büyük/küçük harf AYRIMSIZ: havuzların yarısı küçük harf
# yazılıyor (`coachIdlePrompts`), sınıf DİLDİR yazım biçimi değil.
YASAKLAR: tuple[tuple[str, re.Pattern[str], str], ...] = (
    ("RULE \\d", re.compile(r"\bRULE\s*\d", re.I),
     "kural-kitabı alıntısı — doktrin cümlesi uyulacak MADDE değildir"),
    ("LISTEN", re.compile(r"\bLISTEN\b", re.I),
     "saf dikkat emri — mekanizmayı isimlendirmiyor (referans/24 §3.3)"),
    ("OBEY", re.compile(r"\bOBEY\b", re.I),
     "itaat emri — usta itaat istemez, açılan şeyi gösterir"),
)

# ── İZİN LİSTESİ (GEREKÇEYLE) ───────────────────────────────────────────────
# Bilerek bırakılan literal buraya YAZILIR ve gerekçesi AYRICA kodun yanına
# yorum olarak düşer. İki koşul birden aranır — muafiyet blank-check değildir:
#   (a) gerekçe >= IZIN_ASGARI_GEREKCE karakter
#   (b) aynı literal LFAPlayView'in YORUM metninde de geçiyor
# Bugün BOŞ. Yol sentetik olarak sınanır (vakum 5) — kullanılmayan bir kapı,
# kırık bir kapıdan ayırt edilemez olmasın diye.
IZIN: dict[str, str] = {}
IZIN_ASGARI_GEREKCE = 40


# ═══ SAF ANALİZ — dosyasız, sentetik girdilerle sınanabilir ═════════════════

def havuzlari_ayikla(kod: str) -> dict[str, list[str]]:
    """`private let coach*Prompts: [String] = [...]` → {ad: [dizeler]}.

    Girdi YORUMU SÖKÜLMÜŞ kaynaktır; tarihçe anlatan yorumlar havuz sanılmaz.
    """
    havuzlar: dict[str, list[str]] = {}
    for m in HAVUZ.finditer(kod):
        havuzlar[m.group(1)] = [d.group(1) for d in DIZE.finditer(m.group(2))]
    return havuzlar


def _muafiyet(literal: str, yorum: str) -> tuple[bool, str | None]:
    """(muaf mı, RED gerekçesi). Kayıt yoksa sessizce muaf DEĞİL."""
    gerekce = IZIN.get(literal)
    if gerekce is None:
        return False, None
    if len(gerekce.strip()) < IZIN_ASGARI_GEREKCE:
        return False, (
            f"izin kaydı VAR ama gerekçe {len(gerekce.strip())} karakter "
            f"(asgari {IZIN_ASGARI_GEREKCE}) — muafiyet blank-check değildir"
        )
    if literal not in yorum:
        return False, (
            "izin kaydı VAR ama LFAPlayView'de bu literali ANLATAN yorum YOK — "
            "gerekçe kodun yanında da durmalı ([[feedback_ikiz_ekran]])"
        )
    return True, None


def ihlalleri_bul(kod: str, yorum: str, genis: bool) -> list[str]:
    """kod = YORUMU SÖKÜLMÜŞ kaynak · yorum = SÖKÜLEN yorum metni.

    genis=False → dosya geneli yalnız `RULE \\d`; havuzlar tam tarama.
    genis=True  → dosya genelindeki HER dize tam taranır.
    """
    ihlaller: list[str] = []
    havuzlar = havuzlari_ayikla(kod)

    def bak(kaynak_ad: str, metin: str) -> None:
        for etiket, desen, neden in YASAKLAR:
            if not desen.search(metin):
                continue
            muaf, red = _muafiyet(metin, yorum)
            if muaf:
                continue
            satir = f"{kaynak_ad}: “{metin}” — [{etiket}] {neden}"
            if red:
                satir += f"\n      ↳ İZİN REDDEDİLDİ: {red}"
            ihlaller.append(satir)

    for ad, elemanlar in havuzlar.items():
        for eleman in elemanlar:
            bak(ad, eleman)

    havuz_dizeleri = {e for lst in havuzlar.values() for e in lst}
    for m in DIZE.finditer(kod):
        dize = m.group(1)
        if dize in havuz_dizeleri:
            continue  # havuz taramasında zaten görüldü, ikinci kez sayma
        for etiket, desen, neden in YASAKLAR:
            if etiket != "RULE \\d" and not genis:
                continue
            if not desen.search(dize):
                continue
            muaf, red = _muafiyet(dize, yorum)
            if muaf:
                continue
            satir = f"<dosya geneli>: “{dize}” — [{etiket}] {neden}"
            if red:
                satir += f"\n      ↳ İZİN REDDEDİLDİ: {red}"
            ihlaller.append(satir)

    return ihlaller


def yorum_metni(kaynak: str) -> str:
    """Sökülen yorumları GERİ toplar (izin listesi gerekçesi orada aranır).

    `kodu_ayikla` satır sayısını KORUDUĞU için ham/sökülmüş satırlar birebir
    eşleşir; farkı almak yorum metnini verir.
    """
    yorumsuz = kodu_ayikla(kaynak)  # type: ignore[misc]
    parcalar: list[str] = []
    for ham, kod in zip(kaynak.split("\n"), yorumsuz.split("\n")):
        parcalar.append(ham[len(kod):] if ham.startswith(kod) else ham)
    return "\n".join(parcalar)


# ═══ 🔴 VAKUM — nöbet kendini SENTETİK girdilerle sınar ═════════════════════

_S_KIRLI = '''
/// Bu bir YORUM ve "RULE 1: IT WILL HURT MORE." ile "LISTEN TO ME."
/// literallerini yalnız ANLATIYOR — kod taklidi, ihlal DEĞİL.
private let coachSentetikPrompts: [String] = [
    "RULE 1: IT WILL HURT MORE.",
    "LISTEN TO ME.",
    "OBEY.",
    "COMFORT = LOSS.",
]
'''

_S_TEMIZ = '''
private let coachSentetikPrompts: [String] = [
    "IT WILL HURT MORE.",
    "COMFORT = LOSS.",
]
'''

_S_YALNIZ_YORUM = '''
// amber — rule 1
// omegatsu result listener
/* blok yorum: "RULE 1: X" ve "LISTEN TO ME." */
private let coachSentetikPrompts: [String] = [
    "IT WILL HURT MORE.",
]
'''

_S_IZIN = '''
/// Gerekçe kodun yanında: "LISTEN TO ME." bilerek bırakıldı.
private let coachSentetikPrompts: [String] = [
    "LISTEN TO ME.",
]
'''


def _sentetik_ihlal(kaynak: str) -> list[str]:
    return ihlalleri_bul(kodu_ayikla(kaynak), yorum_metni(kaynak), genis=True)  # type: ignore[misc]


def vakum_kontrolu() -> list[str]:
    """Dedektörün ÇALIŞTIĞINI kanıtlar — günün durumunu değil."""
    hatalar: list[str] = []

    if kodu_ayikla is None:
        return [
            "YORUM SÖKÜCÜ YOK: `altin_yasasi_guard.kodu_ayikla` import "
            "edilemedi. Emsal taşınmış/silinmiş olabilir — 'bakamadım' ile "
            "'temiz' aynı değildir."
        ]

    # 1) Sökücü gerçekten söküyor mu? (emsalin kendi sınavının kardeşi)
    if kodu_ayikla('// RULE 1: yorum\nlet a = "RULE 1: kod"').count("RULE 1") != 1:
        hatalar.append("YORUM SÖKÜCÜ BOZUK: satır yorumu sökülmedi.")
    if 'RULE 2' not in kodu_ayikla('let u = "http://x/RULE 2"'):
        hatalar.append("YORUM SÖKÜCÜ BOZUK: string içindeki '//' yorum sanıldı.")

    # 2) KİRLİ girdi → dedektör ATEŞ ETMELİ (tam 3: RULE/LISTEN/OBEY).
    kirli = _sentetik_ihlal(_S_KIRLI)
    if len(kirli) != 3:
        hatalar.append(
            f"DEDEKTÖR SAĞIR: sentetik KİRLİ havuzda {len(kirli)} isabet "
            "bulundu, 3 bekleniyordu — bu nöbet gerçek kusuru da kaçırır."
        )

    # 3) TEMİZ girdi → sıfır isabet, AMA ayrıştırma gerçekten olmuş olmalı.
    #    (Sessizlik 'baktım, yok' demek; 'bakamadım' demek değil.)
    if _sentetik_ihlal(_S_TEMIZ):
        hatalar.append("YANLIŞ POZİTİF: sentetik TEMİZ havuz ihlal sayıldı.")
    if len(havuzlari_ayikla(kodu_ayikla(_S_TEMIZ)).get("coachSentetikPrompts", [])) != 2:
        hatalar.append(
            "AYRIŞTIRICI BOZUK: sentetik TEMİZ havuzdan 2 eleman "
            "okunamadı — 'sıfır ihlal' burada boşluğa bakmak olurdu."
        )

    # 4) YALNIZ-YORUM girdi → sıfır isabet; ama NAİF tarama pozitif olmalı.
    #    Sökücü etkisizse ikisi eşitlenir ve yasayı yazmak cezalandırılır.
    if _sentetik_ihlal(_S_YALNIZ_YORUM):
        hatalar.append(
            "YORUM KODU TAKLİT ETTİ: yalnız yorumda geçen literaller ihlal "
            "sayıldı — bu dosyada `// amber — rule 1` GERÇEKTEN var."
        )
    naif = ihlalleri_bul(_S_YALNIZ_YORUM, "", genis=True)
    if not naif:
        hatalar.append(
            "SÖKÜCÜ ETKİSİZLİK SINAVI ÇÖKTÜ: yorumu SÖKÜLMEMİŞ girdide de "
            "0 isabet çıktı — dedektör hiçbir şey ölçmüyor olabilir."
        )

    # 5) İZİN LİSTESİ — gerekçesiz muafiyet REDDEDİLMELİ.
    kayit = IZIN.copy()
    try:
        IZIN.clear()
        IZIN["LISTEN TO ME."] = "x" * IZIN_ASGARI_GEREKCE
        if _sentetik_ihlal(_S_IZIN):
            hatalar.append("İZİN LİSTESİ ETKİSİZ: geçerli gerekçe muafiyet vermedi.")
        IZIN["LISTEN TO ME."] = "kısa"
        if not _sentetik_ihlal(_S_IZIN):
            hatalar.append("İZİN LİSTESİ BLANK-CHECK: kısa gerekçe muafiyet verdi.")
        IZIN["LISTEN TO ME."] = "x" * IZIN_ASGARI_GEREKCE
        if not ihlalleri_bul(kodu_ayikla(_S_IZIN), "", genis=True):  # type: ignore[misc]
            hatalar.append(
                "İZİN LİSTESİ BLANK-CHECK: kodun yanında gerekçe yorumu "
                "olmadan muafiyet verildi."
            )
    finally:
        IZIN.clear()
        IZIN.update(kayit)

    return hatalar


def gercek_dosya_kapisi(kod: str, havuzlar: dict[str, list[str]]) -> list[str]:
    """'Sıfır isabet' ile 'yanlış dosyaya baktım' aynı görünmesin."""
    hatalar: list[str] = []
    if f"private let {ZORUNLU_SEMBOL}" not in kod:
        hatalar.append(
            f"SEMBOL KAYBOLDU: `private let {ZORUNLU_SEMBOL}` {HEDEF.name} "
            "içinde YOK — yeniden adlandırılmış olabilir; bu nöbet artık "
            "YANLIŞ ŞEYİ ölçüyor. 0 isabet burada iyi haber DEĞİL."
        )
        return hatalar
    if len(havuzlar) < 3:
        hatalar.append(
            f"AYRIŞTIRMA ÇÖKTÜ: yalnız {len(havuzlar)} koç havuzu okundu "
            "(taban 3) — `[String]` bildirimi biçim değiştirmiş olabilir."
        )
    toplam = sum(len(v) for v in havuzlar.values())
    if toplam < 20:
        hatalar.append(
            f"AYRIŞTIRMA ÇÖKTÜ: havuzlardan toplam {toplam} dize okundu "
            "(taban 20) — tarama boşluğa bakıyor olabilir."
        )
    if DOKTRIN_CUMLESI not in havuzlar.get(ZORUNLU_SEMBOL, []):
        hatalar.append(
            f"DOKTRİN CÜMLESİ DÜŞTÜ: `{DOKTRIN_CUMLESI}` artık "
            f"`{ZORUNLU_SEMBOL}` içinde değil. V27 hükmü: önek gider, CÜMLE "
            "KALIR. Ya ayrıştırma yanlış yerde ya doktrin silindi."
        )
    return hatalar


def main() -> int:
    ap = argparse.ArgumentParser(add_help=True)
    ap.add_argument(
        "--strict",
        action="store_true",
        help="emir kipi taraması havuzlarla sınırlı kalmaz, dosyadaki HER "
             "dizeye uygulanır (nobetler.sh bu kipte koşar)",
    )
    args = ap.parse_args()

    # ── 🔴 VAKUM ÖNCE: dedektör çalışmıyorsa 'temiz' hükmü verilmez.
    vakum = vakum_kontrolu()
    if vakum:
        print(f"🔴 VAKUM KAPISI: {len(vakum)}")
        for v in vakum:
            print(f"   · {v}")
        return 1

    if not HEDEF.exists():
        print(f"🔴 ÖLÇÜLEMEDİ: {HEDEF} yok — 'bakamadım' ile 'temiz' aynı değildir.")
        return 1

    kaynak = HEDEF.read_text(encoding="utf-8", errors="replace")
    kod = kodu_ayikla(kaynak)  # type: ignore[misc]
    yorum = yorum_metni(kaynak)
    havuzlar = havuzlari_ayikla(kod)

    kapi = gercek_dosya_kapisi(kod, havuzlar)
    if kapi:
        print(f"🔴 VAKUM (gerçek dosya): {len(kapi)}")
        for k in kapi:
            print(f"   · {k}")
        return 1

    ihlaller = ihlalleri_bul(kod, yorum, genis=args.strict)
    if ihlaller:
        print(f"🔴 KOÇ DİLİ İHLALİ: {len(ihlaller)}")
        for i in ihlaller:
            print(f"   · {i}")
        print()
        print("   Koç havuzu DOKTRİN CÜMLESİ taşır: ne kural maddesi, ne itaat")
        print("   emri. Bilerek bırakılacaksa `IZIN` kaydı + kodun yanında")
        print("   gerekçe yorumu ZORUNLU (ikisi birden).")
        return 1

    toplam = sum(len(v) for v in havuzlar.values())
    print(
        f"✅ KOÇ DİLİ TEMİZ — {len(havuzlar)} havuz / {toplam} dize tarandı "
        f"(yorumlar söküldü), `{ZORUNLU_SEMBOL}` yerinde, "
        f"“{DOKTRIN_CUMLESI}” duruyor."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())

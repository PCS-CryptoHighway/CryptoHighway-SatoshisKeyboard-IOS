#!/usr/bin/env python3
"""
TEK YÜKLEME DİLİ NÖBETİ — merkezî perde kuruldu ama benimsenmedi (2026-08-22)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`ReaderLoadingView` markanın imza bekleme perdesidir: Matrix yağmuru, Reader
silüeti, kuşanılan doktrinin rengi. Kurulmuş, cilalanmış, 120Hz bütçesine
oturtulmuş — ve ölçüldüğünde View/ + Components/ + NewComponents/ altında
YALNIZ ÜÇ gerçek çağrı yeri vardı:

    Components/Common/GlobalLoadingOverlayHost.swift  loading.firstMaster
    View/Auth/GuestEntryView.swift                    auth.loading.openingGate
    View/Auth/CreateAccount/StartView.swift           auth.loading.forgingRecord

Aynı ağaçta ham `ProgressView()` **77** kez geçiyordu. Yani oyuncu markanın
perdesini kayıt akışında BİR kez görüyor, sonra oyunun geri kalanında her
ekranda sistem çarkını görüyordu. Bu bir bug değildi — hiçbir test düşmedi,
hiçbir şey kırmızı değildi, her ekran tek başına DOĞRUYDU. Sessiz kayıp:
kurulan dil benimsenmedi ve benimsenmediği hiçbir yerde ÖLÇÜLMÜYORDU.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
Bu bir RATCHET'tir, bir temizlik emri değil. İki sayıyı birden çivileriz:

  1. BELİRSİZ spinner sayısı tabandan ARTAMAZ.  (yeni ad-hoc çark eklenemez)
  2. `ReaderLoadingView(` çağrı sayısı tabandan DÜŞEMEZ.  (dil terk edilemez)

İkisi birlikte olmak zorunda. Tek başına (1) şu kaçağı bırakır: bir ajan
spinner'ı ÇEVİRMEK yerine SİLER, sayı düşer, nöbet yeşil kalır — ve oyuncu bu
kez HİÇBİR bekleme işareti görmez. Bu yüzden spinner sayısı düştüğü hâlde
kanon sayısı artmadıysa nöbet KIRMIZI yanar ve "silindi mi, çevrildi mi?"
diye sorar.

═══ İKİ SINIFLANDIRMA — ham sayı yanıltır ═══════════════════════════════════
`ProgressView(` ham isabeti bu ağaçta 80'dir. 80 ölçülecek şey DEĞİLDİR:

  · 3'ü BELİRLENİMLİ çubuk — `ProgressView(value:)`. VIPStatusView `into/band`,
    AchievementsView `totalUnlocked/totalCount`, PurchaseScreen `pointsIntoTier`.
    Bunlar YÜKLEME DİLİ DEĞİL, ilerleme göstergesidir. MUAF — ve muafiyet
    sayılarak BASILIR, sessizce düşürülmez.
  · `TimerProgressView(` bir YANLIŞ POZİTİFTİR (NewComponents/Terminal/
    TerminalCashCardInfo.swift). Deseni tırnaksız/sınırsız `ProgressView\\(`
    yazan bir nöbet bunu spinner sayardı. Bu yüzden desen kelime-sınırlıdır.

Geriye ölçülen sayı kalır: BELİRSİZ spinner.

⚠ KAPSAM: yalnız `View/` + `Components/` + `NewComponents/` altındaki .swift.
Yorumlar ve `#Preview` blokları düşürülür — yorumdaki bir çark oyuncuya
çizilmez, önizlemedeki de gönderilmez. Bu ağacın DIŞINDA kalan bir spinner bu
nöbetin GÖRÜŞ ALANINDA DEĞİLDİR — ve bu bir mazeret değil, kapatılacak borçtur.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"
KAPSAM = ("View", "Components", "NewComponents")
TABAN_DOSYA = Path(__file__).with_name("tek_yukleme_dili_taban.txt")

# 🔴 Kelime sınırı ŞART. `(?<![A-Za-z0-9_])` olmadan `TimerProgressView(`
# spinner sayılır ve nöbet ilk günden bir yalan taşır.
SPINNER = re.compile(r"(?<![A-Za-z0-9_])ProgressView\(")
KANON = re.compile(r"(?<![A-Za-z0-9_])ReaderLoadingView\(")
# Belirlenimli çubuk — `ProgressView(value: …)`. Açılış parantezinden sonra
# boşluk/satır atlanabilir, o yüzden `\s*` ile bakılır.
BELIRLENIMLI = re.compile(r"\s*value\s*:")


def kodu_ayikla(src: str) -> str:
    """Yorumları düşür — bir kusuru ANLATAN yorum, onu İŞLEMİŞ sayılmasın."""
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


def onizlemeyi_dus(src: str) -> str:
    """`#Preview { … }` bloklarını süz — önizleme oyuncuya gönderilmez."""
    while True:
        m = re.search(r"#Preview\b[^{]*\{", src)
        if not m:
            return src
        derinlik = 0
        for j in range(m.end() - 1, len(src)):
            if src[j] == "{":
                derinlik += 1
            elif src[j] == "}":
                derinlik -= 1
                if derinlik == 0:
                    src = src[: m.start()] + src[j + 1 :]
                    break
        else:
            # Kapanmayan blok — sonsuz döngüye girmektense olduğu gibi bırak.
            return src


def taban_oku() -> tuple[int, int] | None:
    if not TABAN_DOSYA.is_file():
        return None
    degerler: dict[str, int] = {}
    for satir in TABAN_DOSYA.read_text(encoding="utf-8").splitlines():
        satir = satir.strip()
        if not satir or satir.startswith("#") or "=" not in satir:
            continue
        anahtar, _, ham = satir.partition("=")
        try:
            degerler[anahtar.strip()] = int(ham.strip())
        except ValueError:
            continue
    if "spinner" not in degerler or "kanon" not in degerler:
        return None
    return degerler["spinner"], degerler["kanon"]


def kendini_sina() -> str | None:
    """🔴 DEDEKTÖR KÖRLÜĞÜ — nöbet ölçmeden ÖNCE kendi duyularını sınar."""
    if SPINNER.search(kodu_ayikla("// ProgressView()")):
        return "yorum içindeki çark kod sayılıyor"
    if SPINNER.search(onizlemeyi_dus("#Preview {\n    ProgressView()\n}\n")):
        return "#Preview içindeki çark gönderilen kod sayılıyor"
    if SPINNER.search("TimerProgressView(value: x)"):
        return "`TimerProgressView(` spinner sayılıyor (kelime sınırı yok)"
    if not SPINNER.search("if vm.isLoading { ProgressView() }"):
        return "gerçek spinner deseni yakalanamıyor"
    if not SPINNER.search("SwiftUI.ProgressView()"):
        return "nitelenmiş `SwiftUI.ProgressView(` kaçıyor"
    m = SPINNER.search("ProgressView(value: 0.5)")
    if not (m and BELIRLENIMLI.match("ProgressView(value: 0.5)", m.end())):
        return "belirlenimli çubuk muafiyeti çalışmıyor"
    m = SPINNER.search("ProgressView()")
    if m and BELIRLENIMLI.match("ProgressView()", m.end()):
        return "belirsiz çark yanlışlıkla muaf sayılıyor"
    if not KANON.search('ReaderLoadingView(note: AppLocale.t("loading.x"))'):
        return "kanon çağrı deseni yakalanamıyor"
    return None


def main() -> int:
    strict = "--strict" in sys.argv

    kor = kendini_sina()
    if kor:
        print(f"🔴 DEDEKTÖR KÖR: {kor}.")
        return 1

    kokler = [KAYNAK / d for d in KAPSAM]
    eksik = [k for k in kokler if not k.is_dir()]
    if eksik:
        print(f"🔴 ÖLÇÜLEMEDİ: {[str(k) for k in eksik]} yok — yol yanlış.")
        return 1

    dosyalar = [
        y
        for k in kokler
        for y in k.rglob("*.swift")
        if not any(p in str(y) for p in ("/build/", "DerivedData", "/Pods/"))
    ]
    # 🔴 VAKUM: tarama boşsa "ihlal yok" iyi haber DEĞİLDİR. Ölçüldüğünde 354
    # dosya vardı; 200'ün altı yolun kaydığını söyler, temizlik yapıldığını değil.
    if len(dosyalar) < 200:
        print(f"🔴 VAKUM: yalnız {len(dosyalar)} .swift bulundu — yol şüpheli.")
        return 1

    belirsiz = 0
    muaf = 0
    kanon = 0
    dagilim: dict[Path, int] = {}
    kanon_yerleri: list[Path] = []

    for y in dosyalar:
        kod = onizlemeyi_dus(kodu_ayikla(y.read_text(encoding="utf-8", errors="replace")))
        yerel = 0
        for m in SPINNER.finditer(kod):
            if BELIRLENIMLI.match(kod, m.end()):
                muaf += 1
            else:
                yerel += 1
        if yerel:
            dagilim[y] = yerel
            belirsiz += yerel
        k = len(KANON.findall(kod))
        if k:
            kanon += k
            kanon_yerleri.append(y)

    # 🔴 VAKUM: hiç spinner VE hiç kanon bulunmadıysa desen bozulmuştur —
    # "her şey temiz" ile "hiçbir şey okunmadı" aynı şekle sahiptir.
    if belirsiz == 0 and kanon == 0:
        print("🔴 VAKUM: ne spinner ne kanon bulundu — desen bozuk.")
        return 1

    taban = taban_oku()
    if taban is None:
        print(f"🔴 TABAN OKUNAMADI: {TABAN_DOSYA} yok ya da bozuk.")
        print(f"   Ölçülen: spinner={belirsiz} kanon={kanon}")
        return 1
    taban_spinner, taban_kanon = taban

    print("══ TEK YÜKLEME DİLİ ══")
    print(f"   · taranan .swift        : {len(dosyalar)}")
    print(f"   · BELİRSİZ spinner      : {belirsiz}  (taban {taban_spinner})")
    print(f"   · ReaderLoadingView(    : {kanon}  (taban {taban_kanon})")
    print(f"   · MUAF belirlenimli çubuk: {muaf}  (`ProgressView(value:)` — yükleme dili değil)")

    hata = False

    # ── 1. RATCHET: yeni ad-hoc çark eklenemez.
    if belirsiz > taban_spinner:
        hata = True
        print(f"\n🔴 YENİ AD-HOC SPINNER: {belirsiz} > taban {taban_spinner}")
        print("   Merkezî perde varken yeni bir sistem çarkı eklendi. Bekleme")
        print("   anı markanın imzasıdır; her ekranda başka bir çark = dil yok.")
        print("   Çözüm: `ReaderLoadingView(note: AppLocale.t(\"loading.<ekran>\"))`")
        print("   — ya da gerçekten satır-içi bir beklemeyse tabanı BİLEREK yükselt.")
        print("\n   En yoğun dosyalar:")
        for y, n in sorted(dagilim.items(), key=lambda kv: -kv[1])[:12]:
            print(f"     · {n:>2}×  {y.relative_to(IOS_KOK)}")

    # ── 2. KANON RATCHET: dil terk edilemez.
    if kanon < taban_kanon:
        hata = True
        print(f"\n🔴 KANON KAYBI: {kanon} < taban {taban_kanon}")
        print("   `ReaderLoadingView` çağrı yeri AZALDI — merkezî yükleme dili")
        print("   benimsenmek yerine sökülüyor. Bugünkü yerleri:")
        for y in kanon_yerleri:
            print(f"     · {y.relative_to(IOS_KOK)}")

    # ── 3. SİLİNDİ Mİ, ÇEVRİLDİ Mİ? — ratchet'in en sinsi kaçağı.
    #    Spinner düştüyse ya kanona ÇEVRİLMİŞTİR (kanon artar) ya da
    #    SİLİNMİŞTİR (kanon sabit) — ikincisinde oyuncu artık hiçbir bekleme
    #    işareti görmez ve sayıya bakan nöbet bunu İYİLEŞME sanır.
    if belirsiz < taban_spinner:
        dusus = taban_spinner - belirsiz
        artis = kanon - taban_kanon
        print(f"\n   ⓘ spinner {dusus} düştü, kanon {artis:+d} hareket etti.")
        if artis <= 0:
            hata = True
            print("🔴 SİLİNDİ Mİ, ÇEVRİLDİ Mİ? Spinner azaldı ama kanon ARTMADI.")
            print("   Bekleme işareti çevrilmiş değil KALDIRILMIŞ olabilir —")
            print("   bu durumda oyuncu yükleme sırasında ölü bir ekran görür.")
            print("   Çeviri yapıldıysa kanon aynı miktarda artmalıydı.")
        elif strict:
            hata = True
            print("🔴 TABAN BAYAT (--strict): çeviri işlendi, ratchet sıkılmadı.")
            print(f"   {TABAN_DOSYA.name} → spinner={belirsiz} kanon={kanon} yaz.")
        else:
            print(f"   ⚠ TABANI SIKIŞTIR: spinner={belirsiz} kanon={kanon}")

    if hata:
        return 1

    print("\n✅ TEK YÜKLEME DİLİ RATCHET TUTUYOR")
    print("   ⚠ KAPSAM: yalnız View/ + Components/ + NewComponents/ altı.")
    print("     Bu ağacın dışındaki bir spinner GÖRÜLMEZ — borçtur, mazeret değil.")
    print(f"   ⚠ Benimseme bugün {kanon}/{kanon + belirsiz} — ratchet bunu")
    print("     KÖTÜLEŞTİRMEMEYİ çiviler, İYİ olduğunu iddia etmez.")
    return 0


if __name__ == "__main__":
    sys.exit(main())

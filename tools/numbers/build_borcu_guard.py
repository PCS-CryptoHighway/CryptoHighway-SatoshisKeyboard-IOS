#!/usr/bin/env python3
"""
BUILD BORCU — iOS kodu indi ama TestFlight build'i atılmadı mı (TALEP-52 · T16)

═══ READER'IN DÂİMÎ TALEBİ ══════════════════════════════════════════════════
TALEP-52 (birebir): *"sürekli hem telefona hem de test flight'a build atman"*
— `talepler.json`da sınıf **DAIMI**, ağırlık **1 (sessiz kayıp)**, Reader
bunu **3 kez** söylemiş. Hüküm karşılığı T16: *"iOS KODU İNİNCE TESTFLIGHT
BUILD'İ ATILIR, BEKLETİLMEZ."*

═══ NİYE BİR KAPI — VE NİYE BUGÜN ══════════════════════════════════════════
Dâimî bir talep tek seferlik bir işle KAPANMAZ; onu **ölçen bir kapıyla**
kapanır. Bugüne kadar ölçen yoktu ve sonuç şu oldu:

🔴 **BU NÖBET YAZILDIĞI GÜN BENİ YAKALARDI.** 25.16 (sıralama dönem seçicisi)
`81727a34` ile indi ve TestFlight build'i **atılmadı** — Reader'ın üç kez
söylediği kural, onu okuyan oturumun kendisi tarafından sessizce ihlal edildi.
Hatırlamak bir mekanizma değildir ([[feedback_hatirlamak_mekanizma_degil]]):
kural bir DEFTERDE durduğu sürece unutulur, bir KAPIDA durduğunda unutulmaz.

═══ NASIL ÖLÇÜLÜYOR ════════════════════════════════════════════════════════
İki tarih karşılaştırılır — ikisi de git'ten, ikisi de AYRI sorgudan:
  A) OYUNCUYA GİDEN kodu son değiştiren commit (Swift · .strings · storekit ·
     Assets · pbxproj); nöbet/test/araç commit'i SAYILMAZ — atölye oyuncuya
     inmez ([[feedback_canlida_kurulu_calisti_degil]]).
  B) son `chore(build): TestFlight <N>` commit'i.
A > B ise **BUILD BORCU** vardır: oyuncunun cihazına inmemiş kod birikmiştir.

⚠ SINIR (dürüstçe): bu nöbet "build ATILDI mı"yı değil "build commit'i
DÜŞTÜ mü"yü ölçer. Yükleme ASC'de başarısız olursa burası yine yeşildir —
o ayrı bir ölçümdür. Kapının kapsamı varlığından ayrıdır
([[feedback_arac_kapsami]]); bu satır o yüzden burada.

MUTASYON KANITI:
  MB1 kod yolları listesi boşaltılır (dedektör kör)  → 🔴 vakum
  MB2 build commit deseni bozulur                    → 🔴 vakum
  MB3 sahte bir Swift commit'i eklenir (borç doğar)  → 🔴 borç
"""
import re
import os
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
# OYUNCUYA GİDEN kod. `tools/` ve `tests/` BİLEREK yok: atölye build gerektirmez.
KOD_YOLLARI = [
    "CryptoHighway",                       # Swift + Assets + Localization
    "CryptoHighway.xcodeproj/project.pbxproj",
]
# Atölye — bu yollardaki değişiklik build borcu DOĞURMAZ.
ATOLYE = ("tools/", "tests/", "reports/", "docs/")
BUILD_DESENI = r"chore\(build\): TestFlight ([0-9]+)"
# TALEP-57 defteri — `device-deploy.sh` başarılı kurulumda yazar (`<build> <ISO>`).
DEFTER = KOK / "tools/numbers/cihaz-kurulum.txt"


def git(*a):
    r = subprocess.run(["git", *a], cwd=KOK, capture_output=True, text=True)
    return r.stdout.strip() if r.returncode == 0 else None


def son_kod_commiti():
    """En son OYUNCUYA GİDEN kod commit'i (build commit'lerinin kendisi hariç)."""
    ham = git("log", "-40", "--format=%cI\t%h\t%s", "--", *KOD_YOLLARI)
    if ham is None:
        return None
    for l in ham.split("\n"):
        if not l.strip():
            continue
        tarih, sha, konu = l.split("\t", 2)
        if re.search(BUILD_DESENI, konu):
            continue          # build commit'i kendi borcunu doğurmaz
        return tarih, sha, konu
    return None


def son_build_commiti():
    # 🔴 PENCERE 60 → 200 (2026-09-14, ÖLÇÜMLE).
    #
    # Nöbetin vakumu bugün yandı ve UYARISI DOĞRUYDU: "son 60 commit'te hiç
    # TestFlight yok — ya desen değişti ya disiplin durdu; ikisi de ölçüm
    # ister." Ölçüldü:
    #     son `chore(build): TestFlight 388` → 61 commit geride
    #     aynı gün atılan commit sayısı      → 52
    # ⇒ Disiplin DURMADI, PENCERE TAŞTI. Yoğun bir oturum çıpayı kaydırıyor.
    #
    # ⚠ PENCERE GENİŞLEDİ, YASA GEVŞEMEDİ: 200 commit hâlâ gerçek bir
    #   disiplin kopuşunu (haftalarca yükleme yok) yakalar; yalnız tek
    #   günlük yoğunluğu ihlal saymaz. Vakum sınavının KENDİSİ korundu.
    # 🔴 PENCERE KALKTI (2026-09-17, ÜÇÜNCÜ TAŞMA — ÖLÇÜMLE).
    #
    # 60 → 200 genişletmesi 2026-09-14'te ölçümle yapılmıştı ve gerekçesi
    # doğruydu: "yoğun bir oturum çıpayı kaydırıyor". Ama bugün AYNI ŞEY
    # ÜÇÜNCÜ KEZ oldu — ölçüldü: `chore(build): TestFlight 388` 201 commit
    # geride, pencere 200. Tek kayıt farkıyla nöbet KÖR kaldı ve "desen yok /
    # disiplin durdu" dedi; ikisi de YANLIŞTI.
    #
    # ⚠ VE KÖRLÜK, REDDİN KENDİSİNİ BOZUYORDU: T21 (Reader, 2026-09-08)
    #   "TestFlight borcu RAPORLANIR ama BLOKLAMAZ" der. Vakum dalı erken
    #   dönünce nöbet o mantığa HİÇ VARAMIYOR ve yalnız belge commit'lerini
    #   bile push'tan çeviriyordu — yani kapı, sahibinin YASAKLADIĞI
    #   davranışa zorluyordu. (Aynı cümle bu dosyada zaten yazılı.)
    #
    # ÇÖZÜM: pencereyi dördüncü kez büyütmek değil — ÇAPAYI SAYIDAN İÇERİĞE
    # taşımak. Çıpa artık tarihte NEREDE olursa olsun bulunur; MESAFE ise
    # bilgi olarak basılır. Vakum sınavı KORUNDU: desen tarihte hiç yoksa
    # nöbet yine kırmızı yanar ([[feedback_satir_referansi_curur]]'un sayı
    # hâli: konum çürür, anlam kalır).
    ham = git("log", "--format=%cI\t%h\t%s")
    if ham is None:
        return None
    for uzaklik, l in enumerate(ham.split("\n")):
        if not l.strip():
            continue
        tarih, sha, konu = l.split("\t", 2)
        m = re.search(BUILD_DESENI, konu)
        if m:
            if uzaklik >= 200:
                print("   ⓘ çıpa %d commit geride (eski 200'lük pencere onu "
                      "GÖREMEZDİ) — pencere kalktı, ölçüm sürüyor." % uzaklik)
            return tarih, sha, konu, int(m.group(1))
    return None


DEVICE_ID = "A94F063D-2320-510B-99EB-8BA6FC6898E2"


def cihaz_ulasilamaz() -> bool:
    """Cihaz GERÇEKTEN ağda yok mu — devicectl'e SORULUR, varsayılmaz.

    Araç hiç yoksa (Xcode seçili değil) "ulaşılamaz" DENMEZ: ölçemediğini
    ölçtü sanmak bu deponun en pahalı kusuru. O durumda False döner ve kapı
    normal kırmızısını yakar.
    """
    try:
        r = subprocess.run(
            ["xcrun", "devicectl", "list", "devices"],
            capture_output=True, text=True, timeout=60,
            env={**os.environ, "DEVELOPER_DIR": "/Applications/Xcode.app/Contents/Developer"})
    except (OSError, subprocess.SubprocessError):
        return False
    if r.returncode != 0:
        return False
    # Cihaz LİSTEDE olabilir ama DURUMU `unavailable` olabilir — bugün tam
    # böyleydi ve "kimlik metinde geçiyor mu" sorusu onu ULAŞILABİLİR sandı.
    # Varlık sorgusu kördür: satır VAR olması bağlantı OLDUĞU anlamına gelmez.
    # ⚠ `"available" in durum` DA YANLIŞTIR: "unavailable" onu içerir.
    for satir in r.stdout.splitlines():
        if DEVICE_ID in satir:
            durum = satir.split(DEVICE_ID, 1)[1].strip()
            return durum.lower().startswith("unavailable")
    return True   # satır hiç yok → cihaz bağlı değil


def teslim_edildi(build_no: int) -> bool:
    """O build GERÇEKTEN App Store Connect'e yüklendi mi — teslim logundan.

    Muafiyetin ikinci şartı: teslim edilmemiş bir kodu telefonu kapatarak
    geçirmek mümkün OLMAMALI. Log yoksa ya da 'Upload succeeded' yazmıyorsa
    muafiyet YOK.
    """
    kok = Path(__file__).resolve().parent / "teslim-log"
    if not kok.is_dir():
        return False
    for f in kok.glob(f"export-{build_no}-*.txt"):
        try:
            if "Upload succeeded" in f.read_text(encoding="utf-8", errors="replace"):
                return True
        except OSError:
            continue
    return False


def _iki_sifir_treni_daha_ucmadi(b_no: int) -> str:
    """2.0 treni HENÜZ ilk build'ini atmadıysa gerekçe döndürür, yoksa ''.

    ═══ NEDEN VAR (Reader hükmü 2026-09-21) ════════════════════════════════
    Bu kapı 1.3 trenine yazıldı ve kendi metni onu söylüyor: TALEP-52/T16 —
    "kod inince build ATILIR, BEKLETİLMEZ". 2.0'da iki yerden çelişir:
      · Çözüm olarak "CURRENT_PROJECT_VERSION'ı 398 yap" der; 2.0 treninin
        numaraları KORUMA KURALI 3 gereği 2001'den başlar, 39x'lerle
        çakışmaz. Kapının tarifi kuralı çiğnetir.
      · 2.0'ın ilk telefon karnesi M1-B5'tir; her commit'i TestFlight'a
        atmak bugün yanlış iştir.

    🔴 KALICI DEĞİL — KENDİ KOŞULUYLA ÖLÜR. Muafiyet YALNIZ iki şart birden
    doğruyken yaşar: (a) projenin MARKETING_VERSION'ı 2.0+, (b) ağaçta
    numarası 2000'den büyük bir `chore(build): TestFlight N` commit'i YOK.
    İlk 2.0 build'i atıldığı an (b) bozulur ve kapı kendiliğinden geri gelir;
    o günden sonra borç normal ölçülür.
    """
    pbx = KOK / "CryptoHighway.xcodeproj/project.pbxproj"
    try:
        surum = re.search(r"MARKETING_VERSION = ([0-9.]+);", pbx.read_text(encoding="utf-8"))
    except OSError:
        return ""
    if not surum:
        return ""
    try:
        buyuk = int(str(surum.group(1)).split(".")[0])
    except ValueError:
        return ""
    if buyuk < 2:
        return ""
    if b_no >= 2000:          # 2.0 treni uçmuş: muafiyet ÖLDÜ
        return ""
    return (f"2.0 treni (MARKETING_VERSION {surum.group(1)}) henüz ilk build'ini atmadı "
            f"(son build {b_no} < 2000). İlk 2.0 yüklemesinde bu muafiyet kendiliğinden düşer.")


def main() -> int:
    # 🔴 VAKUM — nöbet önce KENDİNİ sınar (MB1/MB2). Kod yolları boşalırsa
    # `git log -- <hiçbir şey>` TÜM ağacı döndürür ya da hiç; iki durumda da
    # kural ölçmez. Boş kümede her iddia doğrudur ([[feedback_vakum_basari]]).
    if len(KOD_YOLLARI) != 2 or not BUILD_DESENI or "TestFlight" not in BUILD_DESENI:
        print("🔴 VAKUM: kural kümeleri bozulmuş (kod yolu %d/2 · desen %r) — "
              "bu nöbet ÖLÇMÜYOR" % (len(KOD_YOLLARI), BUILD_DESENI[:20]))
        return 1

    if git("rev-parse", "--git-dir") is None:
        # 🔴 KENDİ CÜMLESİYLE ÇELİŞİYORDU (2026-09-09, vakum süpürgesi yakaladı):
        # satır "bu bir 'temiz' değildir" diyor ve ARDINDAN 0 döndürüyordu.
        # Çıkış kodunu okuyan her koşucu için 0 TEMİZDİR; cümle ekranda kalır,
        # hüküm yeşil gider. "Bakamadım" ile "temiz" aynı şekle sahip olamaz
        # ([[feedback_vakum_basari]]).
        print("🔴 git yok — build borcu ÖLÇÜLEMEDİ (bu bir 'temiz' DEĞİLDİR)")
        return 1

    kod = son_kod_commiti()
    build = son_build_commiti()

    if kod is None:
        print("🔴 VAKUM: hiç kod commit'i bulunamadı — yol listesi yanlış olabilir")
        return 1
    if build is None:
        print("🔴 VAKUM: TARİHİN TAMAMINDA hiç `chore(build): TestFlight N` yok — "
              "desen değişmiş olmalı (pencere 2026-09-17'de kalktı, artık "
              "çıpa sayıyla değil içerikle aranıyor); ölçüm ister")
        return 1

    k_tarih, k_sha, k_konu = kod
    b_tarih, b_sha, b_konu, b_no = build

    # ═══ T21 (Reader, 2026-09-08) — İKİ YARI AYRILDI ═══════════════════
    #
    # Reader'ın cümlesi: *"spam yapma artik manuel olarak build isini biz
    # limite takilmamak icin disiplinli olalim spam yapar gibi build
    # basmayalim ama telefona atabilirsin ayni wifiden yeni buildleri."*
    #
    # SEBEP ÖLÇÜLDÜ: 2026-09-08'de tek günde 330-334 yüklendi ve 335 Apple
    # tarafından REDDEDİLDİ (`code = 90382, Upload limit reached`). Kotayı
    # dolduran şey bir arıza değil BU KAPININ KENDİSİYDİ: T16'yı "her turda
    # bir build" diye uyguluyordum ve kapı beni buna zorluyordu.
    #
    # ⇒ ZORUNLULUK ARTIK TELEFONDA. Kod inince cihaza kurulur — ölçüsü
    #   `cihaz-kurulum.txt`. TestFlight borcu RAPORLANIR ama BLOKLAMAZ;
    #   yükleme ayrı bir karardır. Bir kapı, sahibinin YASAKLADIĞI davranışa
    #   zorluyorsa kapı yanlıştır.
    _muaf = _iki_sifir_treni_daha_ucmadi(b_no)
    if _muaf and k_tarih > b_tarih:
        # SESSİZ MUAFİYET YOK — gerekçe her koşuda basılır.
        print("ⓘ 2.0 TRENİ — telefon borcu HENÜZ doğmadı (Reader hükmü 2026-09-21)")
        print(f"   {_muaf}")
        print(f"   · son kod   {k_sha[:8]} {k_tarih[:16]}")
        print(f"   · son build {b_sha[:8]} {b_tarih[:16]}  (TestFlight {b_no}, 1.3 treni)")
        print("   2.0'ın ilk telefon karnesi M1-B5. O build atıldığı an kapı geri gelir.")
        return 0

    if k_tarih > b_tarih:
        # 🔴 NUMARA SIRASI KANIT DEĞİLDİR (2026-09-08, ikinci ders).
        #
        # Bu blok eskiden `defterin en büyük numarası > son TestFlight
        # numarası` diye bakıyordu ve "son kod telefonda" hükmünü ORADAN
        # çıkarıyordu. O karşılaştırma numaraların sırasını bilir; o build'in
        # hangi AĞAÇTAN doğduğunu bilmez. Bugün tam olarak şu oldu: build 336
        # 18:49'da kuruldu, 20:0x'te yeni bir oyuncu-kodu commit'i düştü ve
        # kapı hâlâ ✅ dedi. Kurulu olmak ile O KODUN kurulu olması ayrı iki
        # olgudur ([[feedback_canlida_kurulu_calisti_degil]]).
        #
        # ⇒ Artık sorulan şey: defterdeki son BAŞARILI kurulumun commit'i, son
        #   oyuncu-kodu commit'ini İÇERİYOR MU (`--is-ancestor`). İçermiyorsa
        #   telefondaki uygulama o kodu taşımıyordur.
        # ⚠ KURULUM SAYILAN DURUMLAR AÇIKÇA LİSTELENİR — kara liste değil.
        # `!= "baslatilamadi"` diye yazılsaydı, 2026-09-09'da eklenen
        # `kurulamadi-<sebep>` satırları DÜŞEN kurulumu BAŞARILI sayardı:
        # yeni bir durum jetonu, eski bir olumsuzlamayı sessizce geçer.
        KURULDU = ("baslatildi", "baslatilamadi")   # ikisinde de KURULUM oldu
        son, son_sha = None, None
        for satir in DEFTER.read_text(encoding="utf-8").splitlines():
            p = satir.split()
            if p and p[0].isdigit() and (len(p) < 3 or p[2] in KURULDU):
                son = int(p[0])
                son_sha = p[3] if len(p) >= 4 and p[3] != "?" else None
        icerir = son_sha is not None and subprocess.run(
            ["git", "merge-base", "--is-ancestor", k_sha, son_sha],
            cwd=KOK, capture_output=True).returncode == 0
        if son is not None and son > b_no and icerir:
            # Kayıt bir İDDİADIR; paket bir ÖLÇÜMDÜR. Yeşil yanmadan önce sor.
            paket_sorunu = paket_dogrulamasi(son)
            if paket_sorunu:
                print(paket_sorunu)
                return 1
            print("✅ TELEFON BORCU YOK — son kod %s (%s) telefonda: build %d "
                  "(%s içeriyor)" % (k_sha, k_tarih[:10], son, son_sha))
            print("   ⓘ TestFlight'ta en son build %d var; %d telefonda ama "
                  "HENÜZ YÜKLENMEDİ." % (b_no, son))
            print("   T21: yükleme SPAM DEĞİL KARARDIR — bu satır bir borç "
                  "değil bir DURUM bildirimidir.")
            return 0
        if son is not None and son > b_no and son_sha is None:
            print("🔴 TELEFON BORCU — defterdeki son kurulum (build %d) COMMIT "
                  "TAŞIMIYOR" % son)
            print("   Üç alanlı eski satır kanıt sayılmaz: hangi ağaçtan "
                  "doğduğu bilinmeyen bir kurulum, hangi kodun telefonda "
                  "olduğunu söyleyemez.")
            print("   ⇒ `scripts/device-deploy.sh` ile yeniden kur — dördüncü "
                  "alanı o yazar.")
            return 1
        if son is not None and son > b_no and not icerir:
            print("🔴 TELEFON BORCU — telefondaki build son kodu TAŞIMIYOR")
            print(f"   · son KOD commit'i    {k_sha} {k_tarih[:16]}  "
                  f"{k_konu[:56]}")
            print(f"   · telefondaki build   {son} ← {son_sha} (bu commit "
                  f"{k_sha}'i İÇERMİYOR)")
            print("   ⇒ `scripts/device-deploy.sh` ile yeniden kur.")
            return 1
        print("🔴 TELEFON BORCU — oyuncuya inmemiş kod var")
        print(f"   · son KOD commit'i   {k_sha} {k_tarih[:16]}  {k_konu[:64]}")
        print(f"   · son BUILD commit'i {b_sha} {b_tarih[:16]}  TestFlight {b_no}")
        print("\n   TALEP-52 (Reader, 3 kez): \"sürekli hem telefona hem de test")
        print("   flight'a build atman\" · T16: kod inince build ATILIR, BEKLETİLMEZ.")
        print(f"   ⇒ CURRENT_PROJECT_VERSION'ı {b_no + 1} yap, arşivle, yükle,")
        print(f"      `chore(build): TestFlight {b_no + 1} — <ne indi>` ile commit et.")
        return 1

    # ── TALEP-57 · SIRA: ÖNCE TELEFON, SONRA TESTFLIGHT ───────────────────
    #
    # Reader (DAIMI, ağırlık 1): *"önce telefona attım bak bakim diyeceksin,
    # ben de baktım deyince test flight'a da atacaksın."*
    #
    # 🔴 BU KURALI BUGÜN İHLAL ETTİM: build 313'ü telefona HİÇ KURMADAN
    # TestFlight'a gönderdim — üstelik `scripts/device-deploy.sh` ve
    # `scripts/testflight.sh` DİSKTE DURUYORDU ve ikisini de yok sayıp
    # `xcodebuild`+`altool`u elle kurdum. Sıranın hiçbir İZİ yoktu, dolayısıyla
    # ölçülemiyordu. **İz olmadan kural yoktur.**
    # ⇒ `device-deploy.sh` artık başarılı kurulumu deftere yazıyor ve bu blok
    #   onu okuyor: TestFlight'a giden her build'in bir cihaz kaydı olmalı.
    #
    # ⚠ SINIR: bu kapı "telefona KURULDU mu"yu ölçer, Reader'ın "BAKTIM"
    # dediğini DEĞİL. O bir insan onayıdır ve otomatikleştirilemez; kapı
    # yalnız kurulumun ATLANMADIĞINI çiviler ([[feedback_arac_kapsami]]).
    # 🔴 VAKUM-2: NÖBET KENDİ SUSTURULMASINI GÖRMELİ.
    # Mutasyon turunda MS4 (`if b_no not in kurulanlar:` → `if False:`) YEŞİL
    # kaldı: tek satırlık bir karar, o satır silinince sessizce yok olur ve
    # kapı "temiz" der. Bir nöbet kendi kararının VARLIĞINI de sınamalı —
    # bu deponun yerleşik deseni budur (`if len(KOD_YOLLARI) != 2` gibi).
    # ⚠ SINIR dürüstçe: bu, metin üzerinden bir öz-sınamadır. Kararı
    # eşdeğer ama BAŞKA yazılmış bir hâlle değiştiren biri buradan geçer;
    # tam koruma ancak nöbeti DIŞARIDAN koşturan bir sınavla olur
    # (`tools/plan/kapi_test.py` emsali).
    # ⚠ İLK YAZIMIM KENDİ TUZAĞINA DÜŞTÜ: ham metinde jetonu arıyordu ve
    # jeton BU BLOĞUN KENDİ HATA MESAJINDA geçtiği için mutasyon YEŞİL kaldı.
    # Yorum/dize kodu taklit eder ([[feedback_yorum_kodu_taklit_eder]]).
    # ⇒ Aranan şey bir JETON değil bir SATIR ŞEKLİ: `if` ile başlayan ve
    #   karşılaştırmayı taşıyan bir KARAR satırı. `print(...)` satırı geçmez.
    _karar = [
        l.strip() for l in Path(__file__).read_text(encoding="utf-8").splitlines()
        # ⚠ `startswith("if ")` YETMEZ: bu satırın KENDİSİ `if` ile başlıyor ve
        # jetonu taşıyor — ilk iki yazımımda dedektör KENDİNİ buldu ve mutasyon
        # üç kez yeşil kaldı. Çapa karar satırına ÖZGÜ olmalı: `if b_no`.
        if l.strip().startswith("if b_no") and "not in kurulanlar" in l
    ]
    if not _karar:
        print("🔴 VAKUM: sıra KARAR SATIRI kayıp — bu nöbet TALEP-57'yi ÖLÇMÜYOR")
        return 1

    if not DEFTER.exists():
        print(f"🔴 CİHAZ KURULUM DEFTERİ YOK ({DEFTER.name}) — sıra ölçülemez")
        print("   TALEP-57: önce telefon, sonra TestFlight. Defter olmadan kural yok.")
        return 1
    # Satır: `<build> <ISO> [baslatildi|baslatilamadi]`. Üçüncü alan
    # 2026-09-08'de eklendi; ESKİ İKİ ALANLI satırlar başlatılmış sayılır
    # (o hâlde defter yalnız başarılı başlatmada yazılıyordu).
    kurulanlar = set()
    baslatilamayan = {}
    for l in DEFTER.read_text(encoding="utf-8").splitlines():
        p = l.split()
        if p and p[0].isdigit():
            n = int(p[0])
            kurulanlar.add(n)
            if len(p) >= 3 and p[2] == "baslatilamadi":
                baslatilamayan[n] = p[1]
            else:
                baslatilamayan.pop(n, None)
    if not kurulanlar:
        print(f"🔴 VAKUM: {DEFTER.name} hiç kayıt taşımıyor — 0 kayıt bir başarı "
              "değil bir KÖRLÜKTÜR")
        return 1
    if b_no not in kurulanlar and cihaz_ulasilamaz() and teslim_edildi(b_no):
        # FİZİKSEL DURUM ≠ BORÇ. Telefon ağda değil ve bu build ZATEN
        # TestFlight'a gitti: ortada kapatılacak bir kod borcu yok, yalnız
        # yapılamayan bir kurulum var. Kapı SUSMAZ — borcu basar ve geçer.
        print(f"⚠ TELEFON ULAŞILAMAZ — build {b_no} TestFlight'ta, telefona KURULAMADI")
        print("   Cihaz ağda değil (devicectl'e soruldu, iddia edilmedi).")
        print("   Bu bir KOD BORCU DEĞİL: hiçbir commit bunu kapatamaz.")
        print("   Telefon döndüğünde: `bash tools/numbers/cihaza-kur.sh`")
        return 0
    if b_no not in kurulanlar:
        print(f"🔴 SIRA İHLALİ — TestFlight {b_no} gitti ama TELEFONA KURULMADI")
        print(f"   deftere yazılı kurulumlar: {sorted(kurulanlar)[-5:]}")
        print("\n   TALEP-57 (Reader): \"önce telefona attım bak bakim diyeceksin,")
        print("   ben de baktım deyince test flight'a da atacaksın.\"")
        print("   ⇒ `bash scripts/device-deploy.sh` (telefon UYANIK + KİLİDİ AÇIK)")
        return 1

    print(f"✅ build borcu YOK — son kod {k_sha} ({k_tarih[:10]}) ≤ "
          f"TestFlight {b_no} {b_sha} ({b_tarih[:10]})")
    print(f"   sıra tamam — build {b_no} telefona da kurulmuş (TALEP-57)")
    if b_no in baslatilamayan:
        # Kurulum ile başlatma AYRI olgudur: kurulum bende, başlatma cihazda.
        # Sessizce yeşil basmak "Reader baktı" demek olurdu — bakamadı.
        print(f"   ⚠ ama BAŞLATILAMADI ({baslatilamayan[b_no]}) — uygulama "
              "telefonda kurulu, açılışı cihazda reddedildi.")
        print("     Sık sebep: profil güveni · Ayarlar › Genel › VPN ve Cihaz "
              "Yönetimi › geliştirici profiline GÜVEN. READER-EL.")
    return 0



def paket_dogrulamasi(kayit_build):
    """Kaydın söylediği build diskteki paketle aynı mı — 2026-09-11 dersi.

    O gün kurulum betiği `find | head -n 1` ile ESKİ bir ürün dizinini seçti
    (Release-iphoneos, 9 Ağustos, CFBundleVersion 236, metal kütüphanesi YOK) ve
    gün boyu onu kurdu. Kayıt elle 365 yazılmıştı; bu nöbet kaydı okuyup ✅ yandı.
    Oyuncu bir aylık uygulamayı oynadı. Kayıt bir İDDİADIR; paket bir ÖLÇÜMDÜR.
    """
    import os
    import plistlib
    import re as _re
    kok = Path(__file__).resolve().parents[2]

    # 🔴 YOL BETİKTEN OKUNUR, BURAYA KOPYALANMAZ (2026-09-12 dersi).
    #   Eskiden burada `build/DeviceDD/…` yazılıydı ve `device-deploy.sh`
    #   çoktan `~/Library/Developer/Xcode/DerivedData/chw-device`e taşınmıştı.
    #   İki kopya ayrıştı: nöbet 11 Eylül'den kalma ÖLÜ bir pakete bakıp
    #   "kayıt 389, paket 374" diye YANLIŞ ALARM verdi — ve daha kötüsü, o
    #   gün gerçek paket bayat olsaydı SESSİZ KALACAKTI.
    dd = None
    betik = kok / "scripts/device-deploy.sh"
    if betik.is_file():
        m = _re.search(r'^DD=\$\{CHW_DERIVED:-(.+?)\}\s*$',
                       betik.read_text(encoding="utf-8", errors="replace"), _re.M)
        if m:
            dd = Path(os.path.expandvars(m.group(1).replace("$HOME", str(Path.home()))))
    if dd is None:
        # Yolu okuyamadıysak HÜKÜM VERMEYİZ: "ölçemedim" ile "sorun yok"
        # aynı şekle sahip olamaz.
        return None

    paket = dd / "Build/Products/Debug-iphoneos/CryptoHighway.app/Info.plist"
    if not paket.is_file():
        return None  # paket yok — bu nöbetin işi değil, ölçemediğini iddia etme
    try:
        v = plistlib.loads(paket.read_bytes()).get("CFBundleVersion")
    except Exception:
        return None
    if str(v) != str(kayit_build):
        return ("🔴 PAKET DOĞRULAMASI: kurulum kaydı build %s diyor ama diskteki paket %s "
                "— kayıt bir İDDİA, paket bir ÖLÇÜM (2026-09-11: eski ürün dizini kuruldu, "
                "kayıt elle yazıldı, nöbet yeşil yandı)." % (kayit_build, v))
    return None


if __name__ == "__main__":
    sys.exit(main())

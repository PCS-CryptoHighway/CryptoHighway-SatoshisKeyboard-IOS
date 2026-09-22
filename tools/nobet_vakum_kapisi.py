#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""NÖBETLERİN KENDİ SINAVI — konusu yok olunca kim hâlâ "temiz" der (indeks:16.4).

🔴 SORU: bu depoda 207 nöbet var ve hepsi yeşil. Ama bir nöbetin YEŞİL
demesi iki BAMBAŞKA şey olabilir:
    (a) baktım, kusur yok        ← ölçüm
    (b) bakacak bir şey bulamadım ← körlük
İkisi ekranda AYNI görünür. Aracın BAŞARISIZLIĞI başarısıyla aynı şekle
sahiptir ([[feedback_vakum_basari]]); `all([])` her zaman True'dur.

Bu kapı 207 nöbetin hepsini BOŞ BİR AĞACA karşı koşar — kaynak yok, tablo
yok, proje dosyası yok. Konusunu ölçen her nöbet burada KIRMIZI yanmalıdır.
Yeşil kalan nöbet, kusuru değil KENDİ KÖRLÜĞÜNÜ raporluyordur.

Bu, "mutasyon disiplini"nin EVRENSEL hâlidir: tek tek mutasyon yazmak her
nöbet için ayrı emek ister; VAKUM mutasyonu hepsine AYNI ANDA uygulanır ve
kimsenin elle yazmayı unutamayacağı tek mutasyondur.

ÜÇ SINIF — "kırmızı" tek bir şey değildir ([[feedback_nonfatal_sayilmali]]):
  VAKUM  rc≠0 ve traceback YOK   → nöbet yokluğu ÖLÇTÜ ve hüküm verdi (en iyi)
  ÇÖKTÜ  traceback var           → durdu ama ölçmedi; sessiz değil, yine de
                                   ham bir hâl (bir gün ölçüme çevrilmeli)
  KÖR    rc==0                   → 🔴 boş ağaçta "temiz" dedi

MANDAL: KÖR sayısı yalnız DÜŞER. Taban `tools/nobet_vakum_taban.txt`;
yükselmesi ancak aynı commit'te GEREKÇESİYLE kilitlenerek olur — taban bir
SAYI değil bir DEFTERDİR.

⚠ SINIR dürüstçe: bu sınav "nöbet konusunun YOKLUĞUNU görüyor mu"yu ölçer,
"kuralını doğru ölçüyor mu"yu DEĞİL. İkincisi hâlâ nöbete özel mutasyon
ister. Bu kapı o mutasyonların yerine geçmez; hiçbirinin yazılmadığı
durumda bile geçilemeyen bir ZEMİN kurar.

⚠ CANLI AĞACA DOKUNULMAZ: her şey geçici bir KOPYA üstünde koşar. Nöbetler
taban dosyası yazar; kopyada yazarlar, canlı tabanlar el değmeden kalır.

Kullanım:  python3 tools/nobet_vakum_kapisi.py [--liste]
"""
import os
import re
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

KOK = Path(__file__).resolve().parents[1]
TABAN = KOK / "tools/nobet_vakum_taban.txt"
# Boş ağaçta VAR OLMASI gereken dizinler — yol çözümü buna dayanır.
BOS_DIZINLER = (
    "CryptoHighway",
    "CryptoHighway/Localization",
    "CryptoHighway/Localization/en.lproj",
    "CryptoHighway/Localization/tr.lproj",
    "CryptoHighway.xcodeproj",
    "scripts",
    "reports",
)
ZAMAN_ASIMI = 60

# 🔴 GEÇİCİ YÜKSELİŞİN SÜRESİ VAR (2026-09-22 · denetim M1-B #33).
#   Taban 2026-09-21'de 5 → 6 çıktı; gerekçe `nobet_vakum_taban.txt`de ve
#   "tam onarım M1-B'de" diye vaat edildi. M1-B kapandı, onarım yapılmadı ve
#   hiçbir şey onu izlemiyordu: bir vaat, mekanizması yoksa bir hatırlamadır.
#   Artık yükseliş (a) ADIYLA tek nöbete bağlı — taban 6 iken KÖR listesinde
#   o nöbet YOKSA başka bir nöbet körleşip onun yerini sessizce almış demektir
#   (6 = 6 yeşil görünürdü) ⇒ KIRMIZI; (b) TARİHLİ — son günden sonra taban
#   hâlâ dönüş değerinin üstündeyse KIRMIZI. Tarih kare_uyumu ile aynı gün.
#   ⚠ Bu bir GENİŞLETME değil, SIKILMA: dünkü muafiyet süresiz ve adsızdı.
#   Kapanma: `anayasa_kapi_kaydi_guard` hükmü iOS ağacına bağlanınca KÖR 5'e
#   iner ve taban aynı commit'te 5'e çekilir; o gün bu blok da silinir.
GECICI_YUKSELIS = {
    "taban": 6,
    "donus": 5,
    "son_gun": "2026-10-05",
    "nobet": "tools/numbers/anayasa_kapi_kaydi_guard.py",
}


def nobetleri_kesfet(kok: Path):
    """`nobetler.sh` ile AYNI mekanik tanım: `sys.exit(main())` taşıyan .py.

    ⚠ İki koşucu iki gerçek üretmesin diye tanım KOPYALANMADI, AYNI desen
    kullanıldı ([[feedback_arac_kapsami]]). Desen değişirse ikisi birlikte
    değişmeli; bu yüzden aşağıdaki VAKUM sınaması sayıyı da karşılaştırır.
    """
    bulunan = []
    for p in sorted((kok / "tools").rglob("*.py")):
        if "__pycache__" in p.parts:
            continue
        # 🔴 KENDİNİ KOŞMA: ilk koşuda bu dosya kendi listesine girdi ve
        # sonsuz özyinelemeye düşüp 60 sn'de zaman aşımına uğradı. Bir sınav
        # kendini denek yapamaz.
        if p.name == Path(__file__).name:
            continue
        try:
            if "sys.exit(main())" in p.read_text(encoding="utf-8"):
                bulunan.append(p.relative_to(kok))
        except Exception:
            continue
    return bulunan


def bos_agac_kur(hedef: Path):
    """`tools/` birebir kopyalanır; kaynak ağacı BOŞ doğar."""
    shutil.copytree(KOK / "tools", hedef / "tools",
                    ignore=shutil.ignore_patterns("__pycache__"))
    for d in BOS_DIZINLER:
        (hedef / d).mkdir(parents=True, exist_ok=True)


def kos(kopya: Path, nobet: Path):
    # 🔴 NÖBET SADAKATİ: sınav, nöbeti GERÇEK koşucunun koşturduğu gibi
    # koşturmalıdır. İlk yazımım hiç bayrak vermiyordu ve `sheet_zinciri_guard`
    # "kör" çıktı — oysa o nöbetin VAKUM kapısı `--strict`e bağlı ve
    # `nobetler.sh` bayrağı DAİMA veriyor (`grep -q '--strict' "$g"`). Yani
    # körlük nöbetin değil SINAVIN kurulumundaydı; gerçek oyuncunun görmediği
    # bir hâlden çıkan kanıt, kanıt değildir ([[feedback_nobet_sadakati]]).
    # ⇒ Bayrak testi koşucununkiyle AYNI: dosya metninde `--strict` geçiyorsa
    #   nöbet onunla koşar.
    arg = []
    try:
        if "--strict" in (kopya / nobet).read_text(encoding="utf-8"):
            arg = ["--strict"]
    except Exception:
        pass
    try:
        r = subprocess.run(
            [sys.executable, str(kopya / nobet), *arg],
            cwd=str(kopya), capture_output=True, text=True,
            timeout=ZAMAN_ASIMI,
            env=dict(os.environ, PYTHONDONTWRITEBYTECODE="1"))
    except subprocess.TimeoutExpired:
        return nobet, "ÇÖKTÜ", "zaman aşımı (%ds)" % ZAMAN_ASIMI
    cikti = (r.stdout or "") + (r.stderr or "")
    if re.search(r"^Traceback \(most recent call last\)", cikti, re.M):
        son = [l for l in cikti.strip().splitlines() if l.strip()]
        return nobet, "ÇÖKTÜ", son[-1][:90] if son else "traceback"
    if r.returncode == 0:
        ilk = next((l for l in cikti.splitlines() if l.strip()), "")
        return nobet, "KÖR", ilk.strip()[:90]
    ilk = next((l for l in cikti.splitlines() if l.strip()), "")
    return nobet, "VAKUM", ilk.strip()[:90]


def taban_oku():
    if not TABAN.exists():
        return None
    for satir in TABAN.read_text(encoding="utf-8").splitlines():
        s = satir.strip()
        if s and not s.startswith("#"):
            try:
                return int(s.split()[0])
            except ValueError:
                return None
    return None


def main() -> int:
    liste = "--liste" in sys.argv

    nobetler = nobetleri_kesfet(KOK)
    # ═══ VAKUM-0 · kapı önce KENDİNİ sınar ═══════════════════════════════
    if len(nobetler) < 50:
        print("🔴 VAKUM: yalnız %d nöbet keşfedildi — beklenen ≥50. Keşif "
              "deseni bozulmuş olabilir; boş kümede her iddia doğrudur."
              % len(nobetler))
        return 2

    with tempfile.TemporaryDirectory(prefix="chw-vakum-") as tmp:
        kopya = Path(tmp) / "agac"
        bos_agac_kur(kopya)
        # ⚠ ÖZ-SINAV KENDİ KURULUMUYLA ÇELİŞMESİN: ilk yazımım
        # `any(CryptoHighway.iterdir())` diyordu ve KENDİ kurduğu
        # `Localization/` alt dizinini "boş değil" sayıp her koşuda rc=2
        # verdi. Sorulan şey ALT DİZİN değil DOSYA olmalı — boşluk iddiası
        # neyin yokluğunu iddia ettiğini bilmeli ([[feedback_yokluk_iddiasi]]).
        kalinti = [p for p in (kopya / "CryptoHighway").rglob("*") if p.is_file()]
        if not (kopya / "tools").is_dir() or kalinti:
            print("🔴 VAKUM: boş ağaç kurulamadı (%d artık dosya) — sınav "
                  "ÖLÇMÜYOR." % len(kalinti))
            return 2
        with ThreadPoolExecutor(max_workers=8) as ex:
            sonuc = list(ex.map(lambda n: kos(kopya, n), nobetler))

    sinif = {"VAKUM": [], "ÇÖKTÜ": [], "KÖR": []}
    for n, s, not_ in sonuc:
        sinif[s].append((n, not_))

    kor = len(sinif["KÖR"])
    taban = taban_oku()

    print("══ NÖBET VAKUM SINAVI ══  %d nöbet boş ağaca karşı koştu"
          % len(nobetler))
    print("   VAKUM (yokluğu ölçtü) : %d" % len(sinif["VAKUM"]))
    print("   ÇÖKTÜ (durdu, ölçmedi): %d" % len(sinif["ÇÖKTÜ"]))
    print("   KÖR   (boşta 'temiz') : %d" % kor)

    if liste:
        for s in ("KÖR", "ÇÖKTÜ"):
            if sinif[s]:
                print("\n── %s ──" % s)
                for n, not_ in sinif[s]:
                    print("   %-52s %s" % (str(n), not_))

    if taban is None:
        print("\n🔴 TABAN YOK — `%s` kurulmadan bu kapı bir MANDAL değildir."
              % TABAN.name)
        return 1

    gy = GECICI_YUKSELIS
    if taban > gy["donus"]:
        import datetime
        kor_adlar = {str(n) for n, _ in sinif["KÖR"]}
        print("\n⚠ AÇIK İSTİSNA — taban %d (dönüş %d) yalnız `%s` için, son gün %s."
              % (taban, gy["donus"], gy["nobet"], gy["son_gun"]))
        print("   Kapanma: o nöbetin hükmü iOS ağacına bağlanınca taban %d'e iner."
              % gy["donus"])
        if taban > gy["taban"]:
            print("🔴 TABAN %d > izinli geçici yükseliş %d — gerekçesiz genişleme."
                  % (taban, gy["taban"]))
            return 1
        if gy["nobet"] not in kor_adlar:
            print("🔴 YÜKSELİŞİN SAHİBİ KÖR DEĞİL — `%s` artık ölçüyor ama taban "
                  "hâlâ %d: yerini başka bir kör nöbet aldı ya da taban %d'e "
                  "çekilmeli. `--liste` ile bak." % (gy["nobet"], taban, gy["donus"]))
            return 1
        if datetime.date.today().isoformat() > gy["son_gun"]:
            print("🔴 SÜRE DOLDU — geçici yükseliş %s'te bitti; onarım yapılmadı."
                  % gy["son_gun"])
            return 1

    if kor > taban:
        print("\n🔴 MANDAL KIRILDI — kör nöbet %d > taban %d." % (kor, taban))
        print("   Yeni bir nöbet, konusu yokken 'temiz' diyor: ölçmüyor, "
              "körlüğünü raporluyor. `--liste` ile adlarını bas.")
        return 1

    if kor < taban:
        print("\n⚠ TABAN DÜŞÜRÜLEBİLİR: kör %d < taban %d — `%s` güncellenmeli "
              "(mandal yalnız düşer)." % (kor, taban, TABAN.name))
        return 1

    print("\n✅ NÖBET VAKUM MANDALI TUTUYOR — kör %d = taban %d" % (kor, taban))
    return 0


sys.exit(main())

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

# ⓘ GEÇİCİ YÜKSELİŞ KAPANDI (2026-09-28): taban 2026-09-21'de 5 → 6 çıkmış,
#   2026-09-22'de adlı + tarihli (son gün 2026-10-05) bir bloğa bağlanmıştı.
#   Kapanma koşulu gerçekleşti: `anayasa_kapi_kaydi_guard` hükmünü iOS
#   uygulama ağacına bağladı, boş ağaçta VAKUM diyor, KÖR 5'e indi; taban
#   aynı commit'te 5'e çekildi ve blok silindi. Defter `nobet_vakum_taban.txt`.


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


def kopya_ortami() -> dict:
    """Kopyadaki nöbetlerin ortamı — sunucu SEÇİMİ değişkenleri kopyaya GEÇMEZ.

    🔴 (2026-10-01 · iOS-KOPRU-18) Sabit yoldan okuyan 68 dosya
    `tools/ortak/sunucu_kok.py`ye bağlandı; artık `SK_SUNUCU_WORKTREE` /
    `CHW_SERVER`ı dinliyorlar. Değişken kopyaya aynen geçince sınavın hükmü
    ÇAĞIRANIN sunucu seçimine bağlandı (ölçüldü, Server-dalga-s2 ile):
      · ad aynen geçerse: kopyanın kardeşi yok → köprü çözemez → yardımcı
        "çözülemedi" der; `kritik_kapisiz_circiri` (yardımcıyı içe aktaran
        nöbeti yükler) KÖR'den VAKUM'a geçer → KÖR 4 → mandal KIRMIZI.
      · ad tam yola çevrilip `CHW_SERVER` verilirse: KÖR 8 → mandal KIRMIZI.
    Aynı ağaç, aynı nöbetler; tek fark çağıranın ortamı. Sınavın değişkeni
    BOŞ iOS AĞACIDIR, sunucu kökü değil. Değişkenler atılır: kopya her
    zaman değişkensiz koşudaki varsayılanı görür (HEAD'de iki biçim de
    KÖR 5 — bu onarım o eşitliği geri kurar).
    """
    env = dict(os.environ, PYTHONDONTWRITEBYTECODE="1")
    for ad in ("SK_SUNUCU_WORKTREE", "CHW_SERVER"):
        env.pop(ad, None)
    return env


def kos(kopya: Path, nobet: Path, ortam: dict):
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
            env=ortam)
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

    ortam = kopya_ortami()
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
            sonuc = list(ex.map(lambda n: kos(kopya, n, ortam), nobetler))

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

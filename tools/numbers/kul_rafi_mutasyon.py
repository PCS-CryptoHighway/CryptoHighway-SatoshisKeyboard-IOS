#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""KÜL RAFI iOS nöbetinin MUTASYON SINAVI (2026-09-10).

Her mutasyon KENDİ yasasını kırar; iki KONTROL örneği yeşil KALMAK zorundadır.

⚠ YEDEK ÖNCE DİSKE: `finally` öldürülen süreçte KOŞMAZ. Yedekler mutasyondan
  ÖNCE `karne/kul-rafi/yedek/` altına yazılır; nöbet dosyası yalnız VAKUM
  adımında yerinde değişir ve her adım sonunda yedekten geri yüklenir.
⚠ AĞACA DOKUNMA İLKESİ: girdiler (kaynak kopyası, ayna kopyası, canlı tablo
  kopyası, Swift sondası) `karne/kul-rafi/yedek/mut-*/` altına yazılır ve
  nöbete ÖRTÜ değişkenleriyle gösterilir. Sunucu deposundaki bildirime ASLA
  yazılmaz. Örtü çalışmıyorsa mutasyon yeşil kalır ve karne "KAÇIRDI" der —
  bozuk örtü saklanmaz, görünür.
⚠ SONUÇ ARTIMLI YAZILIR: rapor her adımdan sonra diske eklenir, sonda değil.
⚠ `karne/*` git'te değil; karnenin kalıcı kopyası pakete de yazılır:
  ContentPacks/kul-rafi/mutasyon-karnesi-<tarih>.txt
⚠ 2026-09-15 (21.268): Y8 MANTRA KAPISI için MA10 · MA11 · MK3 · MK4 eklendi.
  Kasa kopyaları da `karne/kul-rafi/yedek/mut-*/` altına yazılır — canlı
  `MantraVault.swift`e ASLA yazılmaz.
⚠ 2026-09-15: MA2 · MA5 · MA8 kaynak değişikliğinden (b24ee52, 2026-09-11 · SPLIT
  parkı kalktı) beri UYGULANAMIYORDU — çıpaları CÜMLEYE bağlıydı, cümle değişti ve
  koşucu o günden sonra hiç koşulmadı (karne yalnız 2026-09-10 tarihli, 11/11).
  Çıpalar artık ANAHTARA / KİMLİĞE bağlı.
"""
import importlib.util
import os
import re
import shutil
import subprocess
import sys
from datetime import date
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/kul_rafi_icerik_guard.py"
PAKET = KOK / "ContentPacks/kul-rafi"
URETEC_YOLU = PAKET / "gen_kul_rafi_strings.py"
CANLI_EN = KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings"
KASA = KOK / "CryptoHighway/Utils/MantraVault.swift"

KARNE = KOK / "karne/kul-rafi"
YEDEK = KARNE / "yedek"
RAPOR = KARNE / f"mutasyon-{date.today().isoformat()}.txt"
KALICI_KARNE = PAKET / f"mutasyon-karnesi-{date.today().isoformat()}.txt"


def _gorunen_yol(p):
    """Depo kökünün adı + göreli yol: karne ve çıktı kişisel yol (ev dizini) taşımaz."""
    p = Path(p)
    kok = next((k for k in p.parents if (k / ".git").exists()), None)
    return f"{kok.name}/{p.relative_to(kok)}" if kok else p.name


def uretec_yukle():
    spec = importlib.util.spec_from_file_location("gen_kul_rafi_strings", URETEC_YOLU)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


URETEC = uretec_yukle()
EN, TR, MANTRA = PAKET / URETEC.EN_AD, PAKET / URETEC.TR_AD, PAKET / URETEC.MANTRA_AD
KAYNAK = URETEC.kaynak_bul()
HEDEFLER = [NOBET, EN, TR, MANTRA]


def yedekle():
    if YEDEK.exists():
        shutil.rmtree(YEDEK)
    YEDEK.mkdir(parents=True)
    for h in HEDEFLER:
        shutil.copy2(h, YEDEK / h.name)
    shutil.copy2(KAYNAK, YEDEK / "kul-rafi.icerik.ts.orijinal")


def geri_yukle():
    for h in HEDEFLER:
        shutil.copy2(YEDEK / h.name, h)


def nobet_kos(ortu=None):
    env = dict(os.environ)
    env.update(ortu or {})
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK), env=env)
    return p.returncode, p.stdout + p.stderr


def yaz(satir):
    with RAPOR.open("a", encoding="utf-8") as f:
        f.write(satir + "\n")
    print(satir)


# ── girdi kopyaları ──────────────────────────────────────────────────────────

def kaynak_kopyasi(ad, degistir):
    """Bildirimin mutasyonlu KOPYASI (sunucuya yazılmaz). No-op mutasyon = hata."""
    orijinal = KAYNAK.read_text(encoding="utf-8")
    yeni = degistir(orijinal)
    if yeni == orijinal:
        raise RuntimeError(f"{ad}: mutasyon kaynağı DEĞİŞTİRMEDİ — no-op mutasyon kanıt değildir")
    yol = YEDEK / f"mut-{ad}" / "kul-rafi.icerik.ts"
    yol.parent.mkdir(parents=True, exist_ok=True)
    yol.write_text(yeni, encoding="utf-8")
    return yol


def ayna_kopyasi(ad, en_degistir=None, tr_degistir=None, kaynak=None):
    """Bekleyen üçlünün kopyası: ya kaynaktan yeniden türetilir ya diskten kopyalanıp değiştirilir."""
    dizin = YEDEK / f"mut-{ad}" / "ayna"
    if dizin.exists():
        shutil.rmtree(dizin)
    dizin.mkdir(parents=True)
    if kaynak is not None:
        URETEC.yaz(URETEC.turet(URETEC.bildirim_oku(kaynak)), dizin)
    else:
        for h in (EN, TR, MANTRA):
            shutil.copy2(h, dizin / h.name)
    for h, degistir in ((dizin / EN.name, en_degistir), (dizin / TR.name, tr_degistir)):
        if degistir is None:
            continue
        eski = h.read_text(encoding="utf-8")
        yeni = degistir(eski)
        if yeni == eski:
            raise RuntimeError(f"{ad}: ayna mutasyonu DEĞİŞTİRMEDİ — no-op mutasyon kanıt değildir")
        h.write_text(yeni, encoding="utf-8")
    return dizin


def swift_sondasi(ad, govde):
    dizin = YEDEK / f"mut-{ad}" / "swift"
    if dizin.exists():
        shutil.rmtree(dizin)
    dizin.mkdir(parents=True)
    (dizin / "AshShelfProbe.swift").write_text(govde, encoding="utf-8")
    return dizin


# ── mutasyonlar (her biri ÖRTÜ sözlüğü döndürür) ─────────────────────────────

def ma1():
    """Y0 — kaynak kopyasında `tanim` kalemi kanalsız kalır."""
    def d(t):
        i = t.index("kimlik: 'tanim',")
        j = t.index("kanal: 'LFA_DROP',", i)
        return t[:j] + t[j + len("kanal: 'LFA_DROP',"):]
    return {"KUL_RAFI_KAYNAK": str(kaynak_kopyasi("ma1", d))}


def ma2():
    """Y1 — yalnız ayna: EN alt başlık yeniden yazılır (kaynak aynı kalır).

    ⚠ Çıpa CÜMLE değil ANAHTAR: ilk yazım alt başlığın cümlesine bağlıydı; kaynak
    cümlesi 2026-09-11'de değişince (b24ee52) mutasyon sessizce no-op oldu.
    """
    return {"KUL_RAFI_BEKLEYEN_DIZIN": str(ayna_kopyasi(
        "ma2",
        en_degistir=lambda t: re.sub(
            r'("ash\.subtitle" = ")(?:[^"\\]|\\.)*(";)',
            r'\1All your spare copies, tallied. Nothing here is wasted.\2',
            t,
            count=1,
        ),
    ))}


def ma3():
    """Y2 — sunucu kökü yok edilir: kanal kanıtı OKUNAMAZ, yeşil OLAMAZ."""
    return {"KUL_RAFI_SUNUCU": str(YEDEK / "mut-ma3" / "yok-sunucu")}


def ma4():
    """Y3 — TR'den bir anahtar silinir."""
    return {"KUL_RAFI_BEKLEYEN_DIZIN": str(ayna_kopyasi(
        "ma4",
        tr_degistir=lambda t: "\n".join(s for s in t.splitlines() if '"ash.threshold.marked.body"' not in s) + "\n",
    ))}


def ma5():
    """Y4 — kaynak+ayna BİRLİKTE: EN'e 'random' sızar ⇒ ayna kaynağa sadık, yalnız sözlük kırılır.

    ⚠ Çıpa `tanim` kaleminin KİMLİĞİ: ilk yazım cümlenin kendisine bağlıydı (b24ee52'de değişti).
    """
    def d(t):
        i = t.index("kimlik: 'tanim',")
        j = t.index("enMetin:", i)
        q = t.index("'", j)
        return t[:q + 1] + "random " + t[q + 1:]
    k = kaynak_kopyasi("ma5", d)
    return {"KUL_RAFI_KAYNAK": str(k), "KUL_RAFI_BEKLEYEN_DIZIN": str(ayna_kopyasi("ma5", kaynak=k))}


def ma6():
    """Y5 — canlı EN tablosunun kopyasına yabancı `ash.foreign` anahtarı girer."""
    yol = YEDEK / "mut-ma6" / "Localizable.strings"
    yol.parent.mkdir(parents=True, exist_ok=True)
    yol.write_text(CANLI_EN.read_text(encoding="utf-8", errors="replace") + '\n"ash.foreign" = "Not ours";\n', encoding="utf-8")
    return {"KUL_RAFI_CANLI_EN": str(yol)}


def ma7():
    """Y6 — AshShelfProbe.swift doğrudan withAnimation( taşır (Reduce Motion kapısını atlar)."""
    return {"KUL_RAFI_SWIFT_KOK": str(swift_sondasi("ma7", (
        "import SwiftUI\n"
        "struct AshShelfProbe: View {\n"
        "    @State private var shown = false\n"
        "    var body: some View {\n"
        "        Text(\"probe\").onAppear { withAnimation(.easeInOut(duration: 0.3)) { shown = true } }\n"
        "    }\n"
        "}\n"
    )))}


def ma8():
    """Y7 — kaynak+ayna BİRLİKTE: SPLIT kapısı PARK'a döner ama sebep cümlesi YOK.

    ⚠ İlk yazım park CÜMLESİNİ siliyordu; b24ee52 (2026-09-11) SPLIT'i açıp o
    cümleyi kaldırınca mutasyon no-op oldu. Aynı yasa ters yönden sınanır:
    çıpa kapının KİMLİĞİ, cümlesi değil.
    """
    def d(t):
        i = t.index("kimlik: 'SPLIT',")
        j = t.index("durum: 'CANLI',", i)
        return t[:j] + "durum: 'PARK'," + t[j + len("durum: 'CANLI',"):]
    k = kaynak_kopyasi("ma8", d)
    return {"KUL_RAFI_KAYNAK": str(k), "KUL_RAFI_BEKLEYEN_DIZIN": str(ayna_kopyasi("ma8", kaynak=k))}


def ma9():
    """VAKUM — nöbetin dize deseni körleştirilir: 0 anahtar okunur. Yeşil DÖNMEMELİ."""
    m = NOBET.read_text(encoding="utf-8")
    yeni = m.replace(r"r'^\s*(?:/\*\s*kanal:", r"r'(?!x)x^\s*(?:/\*\s*kanal:", 1)
    if yeni == m:
        raise RuntimeError("ma9: desen bulunamadı — körleştirme uygulanmadı")
    NOBET.write_text(yeni, encoding="utf-8")
    return {}


def mk1():
    """KONTROL — EN aynasına yorum satırı + iki satırın yeri değişir. Yeşil KALMALI."""
    def d(t):
        s = t.splitlines()
        i = next(k for k, x in enumerate(s) if '"ash.gate.keep"' in x)
        j = next(k for k, x in enumerate(s) if '"ash.gate.split"' in x and ".parked" not in x and ".body" not in x)
        s[i], s[j] = s[j], s[i]
        s.insert(i, "/* ⚠ meşru düzenleme: yorum eklendi, sıra değişti — nöbet buna kör kalmalı */")
        return "\n".join(s) + "\n"
    return {"KUL_RAFI_BEKLEYEN_DIZIN": str(ayna_kopyasi("mk1", en_degistir=d))}


def mk2():
    """KONTROL — Swift YORUMUNDA withAnimation( geçer; kod RDLMotion kapısından. Yeşil KALMALI."""
    return {"KUL_RAFI_SWIFT_KOK": str(swift_sondasi("mk2", (
        "import SwiftUI\n"
        "// ⚠ Bu dosyada doğrudan withAnimation( KULLANILMAZ — RDLMotion.honest kapısı zorunlu.\n"
        "struct AshShelfProbe: View {\n"
        "    @State private var shown = false\n"
        "    var body: some View {\n"
        "        Text(\"probe\").onAppear { RDLMotion.akici(.reveal) { shown = true } }\n"
        "    }\n"
        "}\n"
    )))}


# ── Y8 · kasa kopyaları (canlı MantraVault.swift'e yazılmaz) ─────────────────

KASA_CAPA = "    ]\n\n    private static let omegatsuCountKey"


def kasa_kopyasi(ad, degistir):
    orijinal = KASA.read_text(encoding="utf-8")
    yeni = degistir(orijinal)
    if yeni == orijinal:
        raise RuntimeError(f"{ad}: kasa mutasyonu DEĞİŞTİRMEDİ — no-op mutasyon kanıt değildir")
    yol = YEDEK / f"mut-{ad}" / "MantraVault.swift"
    yol.parent.mkdir(parents=True, exist_ok=True)
    yol.write_text(yeni, encoding="utf-8")
    return yol


def kul_mantrasi_ekle(t, yorumda=False):
    """Bekleyen dosyadaki `EarnableMantra(...)` kalemini `earnable` dizisinin SONUNA ekler."""
    if t.count(KASA_CAPA) != 1:
        raise RuntimeError(f"kasa çapası {t.count(KASA_CAPA)} kez — dizi sonu bulunamadı")
    bekleyen = MANTRA.read_text(encoding="utf-8")
    kalem = bekleyen[bekleyen.index("EarnableMantra("):].rstrip() + "\n"
    if yorumda:
        satirlar = ["        // " + s.strip() for s in kalem.splitlines() if s.strip()]
    else:
        satirlar = [("        " + s if s.strip() else s) for s in kalem.splitlines()]
    return t.replace(KASA_CAPA, "\n".join(satirlar) + "\n" + KASA_CAPA, 1)


def ma10():
    """Y8 — bekleyen dosya TEK BAŞINA uygulanır: kasada kül mantrası var, kilidi açan yol YOK."""
    return {"KUL_RAFI_MANTRA_KASASI": str(kasa_kopyasi("ma10", kul_mantrasi_ekle))}


def ma11():
    """Y8 vakum — kasa dosyası yok: okunamayan kasa yeşil sayılmaz."""
    return {"KUL_RAFI_MANTRA_KASASI": str(YEDEK / "mut-ma11" / "yok-MantraVault.swift")}


def mk3():
    """KONTROL — kül mantrası kilit yoluyla BİRLİKTE girer. Yeşil KALMALI (yasa varlığı değil YOLU ölçer)."""
    def d(t):
        t = kul_mantrasi_ekle(t)
        capa = "    /// Kilidi açar; YENİ açıldıysa mantra döner"
        if t.count(capa) != 1:
            raise RuntimeError("mk3: unlock çapası bulunamadı")
        yol = (
            "    @discardableResult\n"
            "    static func registerAshKept() -> EarnableMantra? {\n"
            "        unlock(\"ash\")\n"
            "    }\n\n"
        )
        return t.replace(capa, yol + capa, 1)
    return {"KUL_RAFI_MANTRA_KASASI": str(kasa_kopyasi("mk3", d))}


def mk4():
    """KONTROL — kül mantrası kasada yalnız YORUM satırlarında. Yeşil KALMALI."""
    return {"KUL_RAFI_MANTRA_KASASI": str(kasa_kopyasi("mk4", lambda t: kul_mantrasi_ekle(t, yorumda=True)))}


ADIMLAR = [
    ("MA1", "kaynak kopyası: `tanim` kanalsız", "Y0", ma1, "KIRMIZI"),
    ("MA2", "yalnız ayna: EN alt başlık yeniden yazılır", "Y1", ma2, "KIRMIZI"),
    ("MA3", "sunucu kökü yok edilir", "Y2", ma3, "KIRMIZI"),
    ("MA4", "TR'den bir anahtar silinir", "Y3", ma4, "KIRMIZI"),
    ("MA5", "kaynak+ayna: EN'e 'random' sızar", "Y4", ma5, "KIRMIZI"),
    ("MA6", "canlı tabloya yabancı `ash.foreign`", "Y5", ma6, "KIRMIZI"),
    ("MA7", "AshShelfProbe.swift withAnimation( taşır", "Y6", ma7, "KIRMIZI"),
    ("MA8", "kaynak+ayna: SPLIT PARK'a döner, sebep YOK", "Y7", ma8, "KIRMIZI"),
    ("MA9", "dize deseni körleştirilir (VAKUM)", "vakum", ma9, "KIRMIZI"),
    ("MA10", "kasaya kül mantrası girer, kilit yolu YOK", "Y8", ma10, "KIRMIZI"),
    ("MA11", "kasa dosyası yok (vakum)", "Y8", ma11, "KIRMIZI"),
    ("MK1", "EN aynasına yorum + sıra değişimi", "—", mk1, "YESIL"),
    ("MK2", "Swift YORUMUNDA withAnimation(", "—", mk2, "YESIL"),
    ("MK3", "kül mantrası + unlock(\"ash\") yolu birlikte", "—", mk3, "YESIL"),
    ("MK4", "kül mantrası kasada yalnız YORUMDA", "—", mk4, "YESIL"),
]


def kirilan_yasalar(cikti):
    return sorted(set(re.findall(r"^🔴 (Y\d|VAKUM)", cikti, re.M)))


def main():
    KARNE.mkdir(parents=True, exist_ok=True)
    if RAPOR.exists():
        RAPOR.unlink()
    yedekle()
    yaz(f"KÜL RAFI iOS nöbeti — mutasyon sınavı · {date.today().isoformat()}")
    yaz(f"yedek: {YEDEK.relative_to(KOK)}")   # depo-göreli: karne kişisel yol taşımaz
    yaz(f"kaynak (okunur, YAZILMAZ): {_gorunen_yol(KAYNAK)}")   # depo adı + göreli yol: çıktı (ve karne) kişisel yol taşımaz
    yaz("=" * 74)

    kod, cikti = nobet_kos()
    yaz(f"M0   taban                                        → exit {kod}  {'🟢' if kod == 0 else '🔴'}")
    for s in cikti.strip().splitlines():
        yaz(f"      | {s}")
    if kod != 0:
        yaz("🔴 TABAN KIRMIZI — mutasyon sınavı ANLAMSIZ, durduruldu.")
        return 1

    basarisiz = 0
    for ad, aciklama, yasa, fn, beklenen in ADIMLAR:
        geri_yukle()
        try:
            ortu = fn()
        except Exception as e:  # no-op mutasyon da bir başarısızlıktır
            basarisiz += 1
            yaz(f"{ad}  {aciklama:<44} ❌ mutasyon UYGULANAMADI: {e}")
            continue
        kod, cikti = nobet_kos(ortu)
        gercek = "YESIL" if kod == 0 else "KIRMIZI"
        kirilan = kirilan_yasalar(cikti)
        tuttu = gercek == beklenen
        if tuttu and yasa not in ("—", "vakum") and yasa not in kirilan:
            tuttu = False  # kırmızı ama YANLIŞ yasa
        if not tuttu:
            basarisiz += 1
        tek = " · TEK YASA" if (gercek == "KIRMIZI" and len(kirilan) == 1) else ""
        isaret = "✅" if tuttu else "❌"
        yaz(f"{ad}  {aciklama:<44} bekle={beklenen:<8} gerçek={gercek:<8} {isaret}  kırılan={','.join(kirilan) or '—'}{tek}")
        for s in cikti.splitlines():
            if s.startswith("🔴") and (yasa in s or yasa in ("—", "vakum")):
                yaz(f"      | {s[:140]}")
                break

    geri_yukle()
    kod, _ = nobet_kos()
    yaz("=" * 74)
    yaz(f"GERİ YÜKLEME sonrası taban → exit {kod}  {'🟢' if kod == 0 else '🔴'}")
    temiz = all((YEDEK / h.name).read_bytes() == h.read_bytes() for h in HEDEFLER)
    yaz(f"ağaç: {'TEMİZ (yedekle birebir)' if temiz else 'BOZUK — yedekten elle onar'}")
    yaz(f"SONUÇ: {len(ADIMLAR) - basarisiz}/{len(ADIMLAR)} adım beklendiği gibi.")
    shutil.copy2(RAPOR, KALICI_KARNE)
    yaz(f"kalıcı karne: {KALICI_KARNE.relative_to(KOK)}")
    return 0 if (basarisiz == 0 and kod == 0 and temiz) else 1


# ═══ ⚠ GİRİŞ NOKTASI KASTEN KOŞUCU DESENİNDE DEĞİL ══════════════════════════
# `tools/nobetler.sh` nöbetleri DİSKTEN keşfeder: çıkışı doğrudan main()
# dönüşüne bağlayan tek satırlık deseni taşıyan her `tools/**/*.py`. Bu dosya
# o deseni taşısaydı her süpürmede koşar ve nöbet dosyasını (VAKUM adımı)
# paralel koşuda oyardı. Desen kırık: dosya YARDIMCI kovasına düşer, koşulmaz
# ama SAYILIR. Elle koşum:  python3 tools/numbers/kul_rafi_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)

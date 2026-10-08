#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""KÜL RAFI iOS YÜZEY nöbetinin MUTASYON SINAVI (2026-09-11).

Her mutasyon KENDİ yasasını kırar; üç KONTROL örneği yeşil KALMAK zorundadır.

⚠ YEDEK ÖNCE DİSKE: `finally` öldürülen süreçte KOŞMAZ. Yedekler mutasyondan
  ÖNCE `karne/kul-rafi/yuzey-yedek/` altına yazılır; ağaçta yalnız nöbet dosyası
  (VAKUM adımı) yerinde değişir ve her adım sonunda yedekten geri yüklenir.
⚠ AĞACA DOKUNMA İLKESİ: girdiler (sözleşme kopyası, kaynak kopyası)
  `karne/kul-rafi/yuzey-yedek/mut-*/` altına yazılır ve nöbete ÖRTÜ
  değişkenleriyle gösterilir. Sunucu deposundaki bildirime ASLA yazılmaz.
  Örtü çalışmıyorsa mutasyon yeşil kalır ve karne "KAÇIRDI" der.
⚠ SONUÇ ARTIMLI YAZILIR: rapor her adımdan sonra diske eklenir, sonda değil.
⚠ `karne/*` git'te değil; karnenin kalıcı kopyası pakete de yazılır:
  ContentPacks/kul-rafi/yuzey-mutasyon-karnesi-<tarih>.txt
"""
import importlib.util
import json
import os
import re
import shutil
import subprocess
import sys
from datetime import date
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/kul_rafi_yuzey_guard.py"
PAKET = KOK / "ContentPacks/kul-rafi"
SOZLESME = PAKET / "kul-rafi-icerik.json"
URETEC_YOLU = PAKET / "gen_kul_rafi_strings.py"

KARNE = KOK / "karne/kul-rafi"
YEDEK = KARNE / "yuzey-yedek"
RAPOR = KARNE / f"yuzey-mutasyon-{date.today().isoformat()}.txt"
KALICI_KARNE = PAKET / f"yuzey-mutasyon-karnesi-{date.today().isoformat()}.txt"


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
KAYNAK = URETEC.kaynak_bul()
HEDEFLER = [NOBET, SOZLESME]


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

def sozlesme_kopyasi(ad, degistir, sirala=False):
    """Sözleşmenin mutasyonlu KOPYASI. No-op mutasyon = hata (kontrollerde sirala serbest)."""
    soz = json.loads(SOZLESME.read_text(encoding="utf-8"))
    once = json.dumps(soz, sort_keys=True, ensure_ascii=False)
    degistir(soz)
    sonra = json.dumps(soz, sort_keys=True, ensure_ascii=False)
    if sonra == once and not sirala:
        raise RuntimeError(f"{ad}: mutasyon sözleşmeyi DEĞİŞTİRMEDİ — no-op mutasyon kanıt değildir")
    yol = YEDEK / f"mut-{ad}" / "kul-rafi-icerik.json"
    yol.parent.mkdir(parents=True, exist_ok=True)
    yol.write_text(json.dumps(soz, indent=2, ensure_ascii=False, sort_keys=sirala) + "\n", encoding="utf-8")
    return yol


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


def hedef(soz, ad):
    return next(h for h in soz["ux"]["dokunus_hedefleri"] if h["ad"] == ad)


def an(soz, ad):
    return next(a for a in soz["hareket"]["anlar"] if a["an"] == ad)


SACRIFICE_KAYNAK = "    ucretliKaynakHarcar: true,\n    token: 'colorTextMutedDark2',\n"


# ── mutasyonlar (her biri ÖRTÜ sözlüğü döndürür) ─────────────────────────────

def mz1():
    """Z0 — ilk dokunuş hedefi kanalsız kalır."""
    def d(s):
        del s["ux"]["dokunus_hedefleri"][0]["kanal"]
    return {"KUL_RAFI_YUZEY_JSON": str(sozlesme_kopyasi("mz1", d))}


def mz2():
    """Z1 — ayna kül tablosu Primal 4→5 (kaynak 4 kalır)."""
    def d(s):
        s["ayna_kontrolu"]["kul_tablosu"]["Primal"] = 5
    return {"KUL_RAFI_YUZEY_JSON": str(sozlesme_kopyasi("mz2", d))}


def mz3():
    """Z2 — kaynak+ayna BİRLİKTE: SACRIFICE 'surfaceNeutral' giyer (iOS'ta olmayan ad — bugünün kusuru)."""
    k = kaynak_kopyasi("mz3", lambda t: t.replace(SACRIFICE_KAYNAK, SACRIFICE_KAYNAK.replace("colorTextMutedDark2", "surfaceNeutral"), 1))
    def d(s):
        hedef(s, "SACRIFICE")["token"] = "surfaceNeutral"
        s["ayna_kontrolu"]["kapilar"]["SACRIFICE"]["token"] = "surfaceNeutral"
    return {"KUL_RAFI_KAYNAK": str(k), "KUL_RAFI_YUZEY_JSON": str(sozlesme_kopyasi("mz3", d))}


def mz4():
    """Z3 — kaynak+ayna BİRLİKTE: nakit komşusu SACRIFICE brandGold giyer."""
    k = kaynak_kopyasi("mz4", lambda t: t.replace(SACRIFICE_KAYNAK, SACRIFICE_KAYNAK.replace("colorTextMutedDark2", "brandGold"), 1))
    def d(s):
        hedef(s, "SACRIFICE")["token"] = "brandGold"
        s["ayna_kontrolu"]["kapilar"]["SACRIFICE"]["token"] = "brandGold"
    return {"KUL_RAFI_KAYNAK": str(k), "KUL_RAFI_YUZEY_JSON": str(sozlesme_kopyasi("mz4", d))}


def mz5():
    """Z4 — RDLMotion.reveal anı ölçüm kanıtı olmadan URETILDI ilan edilir."""
    def d(s):
        an(s, "kul-sayaci-belirisi")["durum"] = "URETILDI"
    return {"KUL_RAFI_YUZEY_JSON": str(sozlesme_kopyasi("mz5", d))}


def mz6():
    """Z4 — statik an repeatForever olur, onDisappear/disablesAnimations yok."""
    def d(s):
        an(s, "esik-rozeti-statik")["tekrar"] = "repeatForever"
    return {"KUL_RAFI_YUZEY_JSON": str(sozlesme_kopyasi("mz6", d))}


def mz7():
    """Z4 — sözlükte olmayan token: RDLMotion.bounce."""
    def d(s):
        an(s, "kapi-secimi")["token"] = "RDLMotion.bounce"
    return {"KUL_RAFI_YUZEY_JSON": str(sozlesme_kopyasi("mz7", d))}


def mz8():
    """Z5 — KEEP hedef alanı 40pt."""
    def d(s):
        hedef(s, "KEEP")["min_pt"] = 40
    return {"KUL_RAFI_YUZEY_JSON": str(sozlesme_kopyasi("mz8", d))}


def mz9():
    """Z5 — SACRIFICE etiketi aynada olmayan anahtara bağlanır."""
    def d(s):
        hedef(s, "SACRIFICE")["etiket_anahtarlari"] = ["ash.gate.sacrifice.missing"]
    return {"KUL_RAFI_YUZEY_JSON": str(sozlesme_kopyasi("mz9", d))}


def mz10():
    """Z6 — yüzey kökü LFA tap zone'a taşınır."""
    def d(s):
        s["yuzey"]["kok"] = "LFA › Tap Zone › Ash Shelf"
    return {"KUL_RAFI_YUZEY_JSON": str(sozlesme_kopyasi("mz10", d))}


def mz11():
    """Z7b — SPLIT sunucuda KAPSAMLI (`kul-kaynagi.ts#splitKapisi`) ama hedef kapsamını kaybeder.

    (2026-10-08) 986f3d08 SPLIT'i PARK'tan KAPSAMLI AÇIK'a taşıdı; eski beklenti
    ("kapı PARK") eskidi ve mutasyon YEŞİL kaçıyordu (16/17). Bugünkü yalan:
    düğme her parçada açık görünür, sunucu ödeme rayı olan parçada reddeder."""
    def d(s):
        hedef(s, "SPLIT")["devre_disi"] = False
    return {"KUL_RAFI_YUZEY_JSON": str(sozlesme_kopyasi("mz11", d))}


def mz12():
    """Z8 — üst durum URETILDI iken anlar/kapı park."""
    def d(s):
        s["durum"] = "URETILDI"
    return {"KUL_RAFI_YUZEY_JSON": str(sozlesme_kopyasi("mz12", d))}


def mz13():
    """Z8 — kare bütçesi taban dosyası diskte olmayan bir yola çevrilir."""
    def d(s):
        s["hareket"]["taban_dosyasi"] = "karne/yok/OLCUM.md"
        s["hareket"]["kare_butcesi_dayanak"] = s["hareket"]["kare_butcesi_dayanak"].replace("karne/perf-taban-2026-08-22/OLCUM.md", "karne/yok/OLCUM.md")
    return {"KUL_RAFI_YUZEY_JSON": str(sozlesme_kopyasi("mz13", d))}


def mz14():
    """VAKUM — nöbetin hedef okuyucusu körleştirilir: 0 hedef okunur. Yeşil DÖNMEMELİ."""
    m = NOBET.read_text(encoding="utf-8")
    eski = '    hedefler = list((soz.get("ux") or {}).get("dokunus_hedefleri") or [])\n'
    if eski not in m:
        raise RuntimeError("mz14: okuyucu satırı bulunamadı — körleştirme uygulanmadı")
    NOBET.write_text(m.replace(eski, "    hedefler = []\n", 1), encoding="utf-8")
    return {}


def mk1():
    """KONTROL — anahtar sırası değişir, `_not` alanları eklenir. Yeşil KALMALI."""
    def d(s):
        s["_not"] = "meşru düzenleme: yorum alanı eklendi, sıra değişti — nöbet buna kör kalmalı"
        s["ux"]["dokunus_hedefleri"][0]["_not"] = "yorum"
    return {"KUL_RAFI_YUZEY_JSON": str(sozlesme_kopyasi("mk1", d, sirala=True))}


def mk2():
    """KONTROL — bir anın serbest metni yeniden yazılır. Yeşil KALMALI."""
    def d(s):
        an(s, "raf-girisi")["ne"] = "ASH SHELF çipi seçilir; liste yalnız mükerrer satırları gösterir (yeniden yazıldı)"
    return {"KUL_RAFI_YUZEY_JSON": str(sozlesme_kopyasi("mk2", d))}


def mk3():
    """KONTROL — kaynakta TR eşik adı değişir; yüzey sözleşmesi yapısal gerçeklere bakar. Yeşil KALMALI."""
    return {"KUL_RAFI_KAYNAK": str(kaynak_kopyasi("mk3", lambda t: t.replace("adTR: 'İŞARETLİ',", "adTR: 'İŞARETLENDİ',", 1)))}


ADIMLAR = [
    ("MZ1", "hedef kanalsız", "Z0", mz1, "KIRMIZI"),
    ("MZ2", "ayna kül tablosu Primal 4→5", "Z1", mz2, "KIRMIZI"),
    ("MZ3", "kaynak+ayna: SACRIFICE 'surfaceNeutral' (ölü ad)", "Z2", mz3, "KIRMIZI"),
    ("MZ4", "kaynak+ayna: SACRIFICE brandGold giyer", "Z3", mz4, "KIRMIZI"),
    ("MZ5", ".reveal anı ölçülmeden URETILDI", "Z4", mz5, "KIRMIZI"),
    ("MZ6", "statik an repeatForever, onDisappear yok", "Z4", mz6, "KIRMIZI"),
    ("MZ7", "token RDLMotion.bounce (sözlükte yok)", "Z4", mz7, "KIRMIZI"),
    ("MZ8", "KEEP 40pt", "Z5", mz8, "KIRMIZI"),
    ("MZ9", "SACRIFICE etiketi aynada olmayan anahtar", "Z5", mz9, "KIRMIZI"),
    ("MZ10", "yüzey kökü LFA'ya taşınır", "Z6", mz10, "KIRMIZI"),
    ("MZ11", "SPLIT hedefi kapsamını kaybeder (sunucu KAPSAMLI)", "Z7", mz11, "KIRMIZI"),
    ("MZ12", "üst durum URETILDI (an PARK-OLCUM iken)", "Z8", mz12, "KIRMIZI"),
    ("MZ13", "taban dosyası olmayan yola çevrilir", "Z8", mz13, "KIRMIZI"),
    ("MZ14", "hedef okuyucu körleştirilir (VAKUM)", "vakum", mz14, "KIRMIZI"),
    ("MK1", "JSON anahtar sırası + `_not` alanları", "—", mk1, "YESIL"),
    ("MK2", "bir anın serbest metni yeniden yazılır", "—", mk2, "YESIL"),
    ("MK3", "kaynakta TR eşik adı değişir", "—", mk3, "YESIL"),
]


def kirilan_yasalar(cikti):
    return sorted(set(re.findall(r"^🔴 (Z\d|VAKUM)", cikti, re.M)))


def main():
    KARNE.mkdir(parents=True, exist_ok=True)
    if RAPOR.exists():
        RAPOR.unlink()
    yedekle()
    yaz(f"KÜL RAFI iOS YÜZEY nöbeti — mutasyon sınavı · {date.today().isoformat()}")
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
            yaz(f"{ad}  {aciklama:<46} ❌ mutasyon UYGULANAMADI: {e}")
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
        yaz(f"{ad:<4} {aciklama:<46} bekle={beklenen:<8} gerçek={gercek:<8} {isaret}  kırılan={','.join(kirilan) or '—'}{tek}")
        for s in cikti.splitlines():
            if s.startswith("🔴") and (yasa in s or yasa in ("—", "vakum")):
                yaz(f"      | {s[:150]}")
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
# ama SAYILIR. Elle koşum:  python3 tools/numbers/kul_rafi_yuzey_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)

#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""KAYIT SALONU iOS nöbetinin MUTASYON SINAVI (2026-09-10).

Her mutasyon KENDİ yasasını kırar; üç KONTROL örneği yeşil KALMAK zorundadır.

⚠ YEDEK ÖNCE DİSKE: `finally` öldürülen süreçte KOŞMAZ. Yedekler mutasyondan
  ÖNCE `karne/kayit-salonu/yedek/` altına yazılır; nöbet dosyası yalnız VAKUM
  adımında yerinde değişir ve her adım sonunda yedekten geri yüklenir.
⚠ AĞACA DOKUNMA İLKESİ: girdiler (JSON kopyası, ayna kopyası, kanon kopyası,
  Swift sondası) `karne/kayit-salonu/yedek/mut-*/` altına yazılır ve nöbete
  ÖRTÜ değişkenleriyle gösterilir. Sunucu deposundaki kanona ASLA yazılmaz.
  Örtü çalışmıyorsa mutasyon yeşil kalır ve karne "❌" der — bozuk örtü
  saklanmaz, görünür. No-op mutasyon (dosyayı DEĞİŞTİRMEYEN) kanıt değildir
  ve ❌ sayılır.
⚠ SONUÇ ARTIMLI YAZILIR: rapor her adımdan sonra diske eklenir, sonda değil.
⚠ `karne/*` git'te değil; karnenin kalıcı kopyası pakete de yazılır:
  ContentPacks/kayit-salonu/mutasyon-karnesi-<tarih>.txt
"""
import json
import os
import re
import shutil
import subprocess
import sys
from datetime import date
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/kayit_salonu_icerik_guard.py"
PAKET = KOK / "ContentPacks/kayit-salonu"
JSON_YOLU = PAKET / "kayit-salonu-icerik.json"
EN = PAKET / "RecordHall.en.strings.pending"
TR = PAKET / "RecordHall.tr.strings.pending"
KANON_GORELI = "src/content/kayit-salonu/kayit-salonu.icerik.ts"
SUNUCU_ADAYLARI = ortak_adaylar("ev")

KARNE = KOK / "karne/kayit-salonu"
YEDEK = KARNE / "yedek"
RAPOR = KARNE / f"mutasyon-{date.today().isoformat()}.txt"
KALICI_KARNE = PAKET / f"mutasyon-karnesi-{date.today().isoformat()}.txt"

HEDEFLER = [NOBET, JSON_YOLU, EN, TR]


def _gorunen_yol(p):
    """Depo kökünün adı + göreli yol: karne ve çıktı kişisel yol (ev dizini) taşımaz."""
    p = Path(p)
    kok = next((k for k in p.parents if (k / ".git").exists()), None)
    return f"{kok.name}/{p.relative_to(kok)}" if kok else p.name


def kanon_bul():
    for k in SUNUCU_ADAYLARI:
        if (k / KANON_GORELI).exists():
            return k / KANON_GORELI
    raise RuntimeError("kanon bulunamadı — mutasyon sınavı kanonsuz anlamsız")


KANON = kanon_bul()


def yedekle():
    if YEDEK.exists():
        shutil.rmtree(YEDEK)
    YEDEK.mkdir(parents=True)
    for h in HEDEFLER:
        shutil.copy2(h, YEDEK / h.name)
    shutil.copy2(KANON, YEDEK / "kayit-salonu.icerik.ts.orijinal")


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

def json_kopyasi(ad, degistir):
    """iOS tek kaynağının mutasyonlu KOPYASI. No-op mutasyon = hata."""
    veri = json.loads(JSON_YOLU.read_text(encoding="utf-8"))
    once = json.dumps(veri, sort_keys=True, ensure_ascii=False)
    degistir(veri)
    if json.dumps(veri, sort_keys=True, ensure_ascii=False) == once:
        raise RuntimeError(f"{ad}: JSON mutasyonu DEĞİŞTİRMEDİ — no-op mutasyon kanıt değildir")
    yol = YEDEK / f"mut-{ad}" / "kayit-salonu-icerik.json"
    yol.parent.mkdir(parents=True, exist_ok=True)
    yol.write_text(json.dumps(veri, ensure_ascii=False, indent=2), encoding="utf-8")
    return yol


def kanon_kopyasi(ad, degistir):
    """Kanonun mutasyonlu KOPYASI (sunucuya yazılmaz). No-op = hata."""
    orijinal = KANON.read_text(encoding="utf-8")
    yeni = degistir(orijinal)
    if yeni == orijinal:
        raise RuntimeError(f"{ad}: kanon mutasyonu DEĞİŞTİRMEDİ — no-op mutasyon kanıt değildir")
    yol = YEDEK / f"mut-{ad}" / "kayit-salonu.icerik.ts"
    yol.parent.mkdir(parents=True, exist_ok=True)
    yol.write_text(yeni, encoding="utf-8")
    return yol


def ayna_kopyasi(ad, en_degistir=None, tr_degistir=None):
    dizin = YEDEK / f"mut-{ad}" / "ayna"
    if dizin.exists():
        shutil.rmtree(dizin)
    dizin.mkdir(parents=True)
    for h in (EN, TR):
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
    (dizin / "RecordHallProbe.swift").write_text(govde, encoding="utf-8")
    return dizin


def deger_degistir(anahtar, yeni):
    """`.strings` satırında TEK bir anahtarın değerini yeniden yazar."""
    def d(t):
        return re.sub(r'("' + re.escape(anahtar) + r'"\s*=\s*")(?:[^"\\]|\\.)*(")', lambda m: m.group(1) + yeni + m.group(2), t, count=1)
    return d


def deger_ekle(anahtar, ek):
    def d(t):
        return re.sub(r'("' + re.escape(anahtar) + r'"\s*=\s*"(?:[^"\\]|\\.)*)(")', lambda m: m.group(1) + ek + m.group(2), t, count=1)
    return d


def katman(veri, kimlik):
    return next(k for k in veri["katmanlar"] if k["kimlik"] == kimlik)


# ── mutasyonlar (her biri ÖRTÜ sözlüğü döndürür) ─────────────────────────────

def ma1():
    """Y0 — FALL_FILE katmanından `kanal` silinir."""
    def d(v):
        katman(v, "FALL_FILE").pop("kanal")
    return {"KAYIT_SALONU_JSON": str(json_kopyasi("ma1", d))}


def ma2():
    """Y1 — sunucu kökü yok edilir: kanal kanıtı OKUNAMAZ, yeşil OLAMAZ."""
    return {"KAYIT_SALONU_SUNUCU": str(YEDEK / "mut-ma2" / "yok-sunucu")}


def ma3():
    """Y2 — yalnız ayna: EN desen gövdesi yeniden yazılır (kanon aynı kalır)."""
    return {"KAYIT_SALONU_BEKLEYEN_DIZIN": str(ayna_kopyasi(
        "ma3",
        en_degistir=deger_degistir("recordhall.pattern.noLine.body", "You went in with no stop set. The market set one for you."),
    ))}


def ma4():
    """Y3 — kazanılan mühür altın giymez: token brandMuted olur."""
    def d(v):
        v["muhur"]["token"] = "brandMuted"
    return {"KAYIT_SALONU_JSON": str(json_kopyasi("ma4", d))}


def ma5():
    """Y4 — PARK edilmiş ROW katmanına yüzey atanır (ölü varış)."""
    def d(v):
        katman(v, "ROW")["yuzey"] = "Profile › Record Hall › day"
    return {"KAYIT_SALONU_JSON": str(json_kopyasi("ma5", d))}


def ma6():
    """Y5 — FALL_FILE kapı ardına konur."""
    def d(v):
        katman(v, "FALL_FILE")["kilitli"] = True
    return {"KAYIT_SALONU_JSON": str(json_kopyasi("ma6", d))}


def ma7():
    """Y6 — JSON+kanon BİRLİKTE: `kapanis` kaynağı OLMAYAN bir kolona gider ⇒ ayna kanona sadık, yalnız şema kırılır."""
    def dj(v):
        next(a for a in v["dosya_alanlari"] if a["kimlik"] == "kapanis")["kaynak"] = "ActiveMission.exitTick"
    k = kanon_kopyasi("ma7", lambda t: t.replace("kaynak: 'ActiveMission.closePrice',", "kaynak: 'ActiveMission.exitTick',"))
    return {"KAYIT_SALONU_JSON": str(json_kopyasi("ma7", dj)), "KAYIT_SALONU_KANON": str(k)}


def ma8():
    """Y7 — JSON+kanon BİRLİKTE: desen eşiği 7→5 (MantraVault 'a 5-day' yok, Swift 7 der)."""
    def dj(v):
        next(e for e in v["esikler"] if e["kimlik"] == "desen")["deger"] = 5

    def dk(t):
        i = t.index("kimlik: 'desen',")
        j = t.index("deger: 7,", i)
        return t[:j] + "deger: 5," + t[j + len("deger: 7,"):]
    return {"KAYIT_SALONU_JSON": str(json_kopyasi("ma8", dj)), "KAYIT_SALONU_KANON": str(kanon_kopyasi("ma8", dk))}


def ma9():
    """Y8 — EN+kanon BİRLİKTE: boş duruma sahte aciliyet sızar ⇒ ayna kanona sadık, yalnız sözlük kırılır."""
    ek = " Last chance — hurry."
    k = kanon_kopyasi("ma9", lambda t: t.replace("nothing here to wait for.'", "nothing here to wait for." + ek + "'"))
    return {
        "KAYIT_SALONU_KANON": str(k),
        "KAYIT_SALONU_BEKLEYEN_DIZIN": str(ayna_kopyasi("ma9", en_degistir=deger_ekle("recordhall.rows.empty.body", ek))),
    }


def ma10():
    """Y8 — ad çakışması: tanım cümlesine 'sworn' girer (doktrin hattının kelimesi).

    ⚠ HEDEF DEĞİŞTİ (2026-09-12): eski hedef `recordhall.subtitle`dı ve o
      cümle `recordhall.intro`nun ÖNEKİ olduğu için ekranda İKİ KEZ
      okunuyordu (karne/probe/recordhall.png) — anahtar silindi. Mutasyon
      düşürülmedi, hedefi taşındı: Y8 tablodaki TÜM değerleri tarar, yani
      tanım cümlesi aynı yasayı aynı güçle sınar.
    """
    return {"KAYIT_SALONU_BEKLEYEN_DIZIN": str(ayna_kopyasi(
        "ma10",
        en_degistir=deger_degistir("recordhall.intro", "Every sworn chain has a row here."),
    ))}


def ma11():
    """Y9 — TR'den iOS'a özgü bir anahtar silinir (parite)."""
    return {"KAYIT_SALONU_BEKLEYEN_DIZIN": str(ayna_kopyasi(
        "ma11",
        tr_degistir=lambda t: "\n".join(s for s in t.splitlines() if '"recordhall.row.measured"' not in s) + "\n",
    ))}


def ma12():
    """Y10 — hareket yolu RDLMotion kapısını atlar."""
    def d(v):
        v["hareket"][0]["rdlYolu"] = "withAnimation(.easeInOut(duration: 0.3))"
    return {"KAYIT_SALONU_JSON": str(json_kopyasi("ma12", d))}


def ma13():
    """Y10 — RecordHallProbe.swift doğrudan withAnimation( taşır (Reduce Motion kapısını atlar)."""
    return {"KAYIT_SALONU_SWIFT_KOK": str(swift_sondasi("ma13", (
        "import SwiftUI\n"
        "struct RecordHallProbe: View {\n"
        "    @State private var shown = false\n"
        "    var body: some View {\n"
        "        Text(\"probe\").onAppear { withAnimation(.easeInOut(duration: 0.3)) { shown = true } }\n"
        "    }\n"
        "}\n"
    )))}


def ma14():
    """Y11 — PATTERN üç dokunuşa çıkar (kazanılmış şey uzakta durmaz)."""
    def d(v):
        next(x for x in v["ux"]["dokunus"] if x["katman"] == "PATTERN")["dokunusSayisi"] = 3
    return {"KAYIT_SALONU_JSON": str(json_kopyasi("ma14", d))}


def ma15():
    """VAKUM — nöbetin dize deseni körleştirilir: 0 anahtar okunur. Yeşil DÖNMEMELİ."""
    m = NOBET.read_text(encoding="utf-8")
    yeni = m.replace(r"r'^\s*(?:/\*\s*(?P<muhur>", r"r'(?!x)x^\s*(?:/\*\s*(?P<muhur>", 1)
    if yeni == m:
        raise RuntimeError("ma15: desen bulunamadı — körleştirme uygulanmadı")
    NOBET.write_text(yeni, encoding="utf-8")
    return {}


def mk1():
    """KONTROL — EN aynasına yorum satırı + iki satırın yeri değişir. Yeşil KALMALI."""
    def d(t):
        s = t.splitlines()
        i = next(k for k, x in enumerate(s) if '"recordhall.row.date"' in x)
        j = next(k for k, x in enumerate(s) if '"recordhall.row.score"' in x)
        s[i], s[j] = s[j], s[i]
        s.insert(i, "/* ⚠ meşru düzenleme: yorum eklendi, sıra değişti — nöbet buna kör kalmalı */")
        return "\n".join(s) + "\n"
    return {"KAYIT_SALONU_BEKLEYEN_DIZIN": str(ayna_kopyasi("mk1", en_degistir=d))}


def mk2():
    """KONTROL — Swift YORUMUNDA withAnimation( geçer; kod RDLMotion kapısından. Yeşil KALMALI."""
    return {"KAYIT_SALONU_SWIFT_KOK": str(swift_sondasi("mk2", (
        "import SwiftUI\n"
        "// ⚠ Bu dosyada doğrudan withAnimation( KULLANILMAZ — RDLMotion.honest kapısı zorunlu.\n"
        "struct RecordHallProbe: View {\n"
        "    @State private var shown = false\n"
        "    var body: some View {\n"
        "        Text(\"probe\").onAppear { RDLMotion.akici(.reveal) { shown = true } }\n"
        "    }\n"
        "}\n"
    )))}


def mk3():
    """KONTROL — oyuncuya GÖRÜNMEYEN komşu-hat prozası düzenlenir. Yeşil KALMALI."""
    def d(v):
        v["komsu_hat"]["cakisma_1"] = "FALL FILE ↔ THE RECKONING: aynı ActiveMission satırı iki rafta çizilmesin; karar ana oturumda (bu satır meşru bir düzenlemedir)."
    return {"KAYIT_SALONU_JSON": str(json_kopyasi("mk3", d))}


ADIMLAR = [
    ("MA1", "JSON: FALL_FILE `kanal` silinir", "Y0", ma1, "KIRMIZI"),
    ("MA2", "sunucu kökü yok edilir", "Y1", ma2, "KIRMIZI"),
    ("MA3", "yalnız ayna: EN desen gövdesi değişir", "Y2", ma3, "KIRMIZI"),
    ("MA4", "JSON: mühür token'ı brandMuted", "Y3", ma4, "KIRMIZI"),
    ("MA5", "JSON: PARK katman ROW'a yüzey", "Y4", ma5, "KIRMIZI"),
    ("MA6", "JSON: FALL_FILE kilitli=true", "Y5", ma6, "KIRMIZI"),
    ("MA7", "JSON+kanon: kaynak olmayan kolona", "Y6", ma7, "KIRMIZI"),
    ("MA8", "JSON+kanon: desen eşiği 7→5", "Y7", ma8, "KIRMIZI"),
    ("MA9", "EN+kanon: 'Last chance — hurry.'", "Y8", ma9, "KIRMIZI"),
    ("MA10", "EN: alt başlığa 'sworn'", "Y8", ma10, "KIRMIZI"),
    ("MA11", "TR'den iOS'a özgü anahtar silinir", "Y9", ma11, "KIRMIZI"),
    ("MA12", "JSON: hareket yolu withAnimation(…)", "Y10", ma12, "KIRMIZI"),
    ("MA13", "RecordHallProbe.swift withAnimation(", "Y10", ma13, "KIRMIZI"),
    ("MA14", "JSON: PATTERN 3 dokunuş", "Y11", ma14, "KIRMIZI"),
    ("MA15", "dize deseni körleştirilir (VAKUM)", "vakum", ma15, "KIRMIZI"),
    ("MK1", "EN aynasına yorum + sıra değişimi", "—", mk1, "YESIL"),
    ("MK2", "Swift YORUMUNDA withAnimation(", "—", mk2, "YESIL"),
    ("MK3", "JSON: komşu-hat prozası düzenlenir", "—", mk3, "YESIL"),
]


def kirilan_yasalar(cikti):
    return sorted(set(re.findall(r"^🔴 (Y\d+|VAKUM)", cikti, re.M)))


def main():
    KARNE.mkdir(parents=True, exist_ok=True)
    if RAPOR.exists():
        RAPOR.unlink()
    yedekle()
    yaz(f"KAYIT SALONU iOS nöbeti — mutasyon sınavı · {date.today().isoformat()}")
    yaz(f"yedek: {YEDEK.relative_to(KOK)}")   # depo-göreli: karne kişisel yol taşımaz
    yaz(f"kanon (okunur, YAZILMAZ): {_gorunen_yol(KANON)}")   # depo adı + göreli yol: çıktı (ve karne) kişisel yol taşımaz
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
            yaz(f"{ad:<4} {aciklama:<44} ❌ mutasyon UYGULANAMADI: {e}")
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
        yaz(f"{ad:<4} {aciklama:<44} bekle={beklenen:<8} gerçek={gercek:<8} {isaret}  kırılan={','.join(kirilan) or '—'}{tek}")
        for s in cikti.splitlines():
            if s.startswith("🔴") and (yasa in s or yasa in ("—", "vakum")):
                yaz(f"      | {s[:150]}")
                break

    geri_yukle()
    kod, _ = nobet_kos()
    yaz("=" * 74)
    yaz(f"GERİ YÜKLEME sonrası taban → exit {kod}  {'🟢' if kod == 0 else '🔴'}")
    temiz = all((YEDEK / h.name).read_bytes() == h.read_bytes() for h in HEDEFLER)
    temiz = temiz and (YEDEK / "kayit-salonu.icerik.ts.orijinal").read_bytes() == KANON.read_bytes()
    yaz(f"ağaç: {'TEMİZ (yedekle birebir, kanon dokunulmamış)' if temiz else 'BOZUK — yedekten elle onar'}")
    yaz(f"SONUÇ: {len(ADIMLAR) - basarisiz}/{len(ADIMLAR)} adım beklendiği gibi.")
    shutil.copy2(RAPOR, KALICI_KARNE)
    yaz(f"kalıcı karne: {KALICI_KARNE.relative_to(KOK)}")
    return 0 if (basarisiz == 0 and kod == 0 and temiz) else 1


# ═══ ⚠ GİRİŞ NOKTASI KASTEN KOŞUCU DESENİNDE DEĞİL ══════════════════════════
# `tools/nobetler.sh` nöbetleri DİSKTEN keşfeder: çıkışı doğrudan main()
# dönüşüne bağlayan tek satırlık deseni taşıyan her `tools/**/*.py`. Bu dosya
# o deseni taşısaydı her süpürmede koşar ve nöbet dosyasını (VAKUM adımı)
# paralel koşuda oyardı. Desen kırık: dosya YARDIMCI kovasına düşer, koşulmaz
# ama SAYILIR. Elle koşum:  python3 tools/numbers/kayit_salonu_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)

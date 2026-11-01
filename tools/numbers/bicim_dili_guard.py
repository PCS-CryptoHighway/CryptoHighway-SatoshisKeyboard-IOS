#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — BİÇİM DİLİ (renk rolü · kap kademesi · tek birincil eylem)

═══ NEDEN VAR ══════════════════════════════════════════════════════════════
Reader, üç mesajda üst üste aynı şeyi söyledi ve sonuncusu şuydu:
*"renkler uymuyor geometri uymuyor butonlar görsel deneyim hâlâ bozuk."*

Bakıldı — koda değil, ÇİZİLMİŞ KAREYE (`karne/probe/equip-alt.png`):

    doygun pikselin  %19,1'i KIRMIZI  ·  %6,6'sı TURUNCU
    ve neredeyse tamamı ÜÇ ekipman kartından geliyordu.

Sebep tek bir desendi ve dört ayrı yerde tekrarlıyordu:
**KADEME RENGİ, KAPTAN TAŞIP İÇERİĞE BULAŞIYORDU.** Bir kart için kademe
rengi beş yüzeye birden basılıyordu — çerçeve kenarı · çerçeve parıltısı ·
ikon zemini · AD · DEĞER — ve sonuç, oyuncunun kazandığı en değerli
parçaların bir HATA EKRANI gibi okunmasıydı.

⚠ Ve kusur mecazi değildi, LİTERALDİ: `ItemTier.primalAncient.nameColor`
  `Color.statusAlarm` döndürüyordu. `Color.swift`in KENDİ yorumu şunu yazar:
      "statusAlarm 'BİR ŞEY ÇALIŞMIYOR' demek ... KARIŞMAMALARI GEREKİR"
  `statusAlarm` oyunda yalnız üç yerde yaşıyor: FPS bütçe aşımı uyarısı,
  satın alma hata yüzeyi — ve en nadir eşyanın adı.

`renk_rolu_guard` bu sınıfı GÖREMEZ: o kâr/zarar/hata eksenini denetler,
"kademe rengi kabın dışına taştı mı" sorusunu sormaz.

═══ YASALAR ════════════════════════════════════════════════════════════════
  B1  KADEME MERDİVENİNDE HATA RENGİ YOK.     (sıfır)
      `ItemTier.swift` içinde `statusAlarm`/`colorError` bir renk döndüremez.
  B2  KADEME KAPTA YAŞAR, YAZIDA DEĞİL.       (sayılı tavan)
      Çerçeve taşıyan bir yüzey, kademe rengini AD/DEĞER yazısına da
      basamaz. Tavan dosya bazında SAYIYLA verilir — genel muafiyet
      değil; çerçevesiz istisna tek tek gerekçelenir ve sayılır.
  B3  ALTIN DOLU BUTON YOK.                   (mandal)
      `brandGold` PARA ve KAZANILMIŞ KANIT rengidir; para harcamayan bir
      eylemi altın dolu kapsülle çizmek, rengin anlamını çürütür.
  B4  BİLEŞEN KENDİ SÖZLEŞMESİNİ TUTAR.       (sıfır)
      `LFAScoreView` bir `colors` parametresi alıyorsa, kendi yüzeylerinde
      ÇAKILI renk kullanamaz — yoksa parametre bir YALANdır ve ekranda
      "mor başlık + mavi kutu + mavi sayı" gibi melez çıkar.
  B5  KADEME RENGİ YÜZEYİ ARTMAZ.             (mandal)
      Kademe renginin yazı/ikon yüzeylerine basıldığı yer sayısı büyüyemez.

      ⚠ SINIR — KURAL DİNLENEN YÜZEYLER İÇİNDİR. Bir kart, liste satırı ya
        da yuva DİNLENİYORDUR: orada kademe rengi kaptan taşarsa yüzey bir
        duruma (alarm) dönüşür. TÖREN yüzeyinde (dövme yükseltme perdesi,
        drop açılışı) kademe rengi ekranı basabilir — orada kademe bir süs
        değil OLAYIN KENDİSİDİR. Aynı şekilde "sonraki kademe" önizlemesinde
        renk KONUdur. 2026-09-14 mandalı 21 → 12'ye indi; kalan 12 bu iki
        sınıftan ibarettir (tören 9 · çerçevesiz tek kanal 3) ve mandal
        yalnız düşer.

═══ VAKUM ══════════════════════════════════════════════════════════════════
  V1  Taranan dosya `DOSYA_TABANI`nın altına düşerse tarama DARALMIŞTIR.
  V2  `ItemTier.swift` okunamıyor/küçülmüşse B1 vakumdur — bulunmayan
      dosyada "ihlal yok" demek, ihlal aramamakla aynı şeydir.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
TIER = KAYNAK / "Model/ItemTier.swift"
SKOR = KAYNAK / "Components/LFAGame/LFAScoreView.swift"
TABAN_DOSYA = Path(__file__).with_name("bicim_dili_taban.txt")

DOSYA_TABANI = 400
TIER_SATIR_TABANI = 100

# Kademe rengini YAZI/İKON yüzeyine basan çağrılar (kap DEĞİL).
YAZIYA_KADEME = re.compile(
    r"foregroundStyle\(\s*[^)\n]*(?:\.nameColor|hex:\s*\w+\.frameColor)"
)

# KAP TAŞIYAN YÜZEYLER — kademe rengi yazıya kaç kez basılabilir.
#
# ⚠ Bu bir DOSYA MUAFİYETİ DEĞİL, SAYILI bir tavandır. Dosyaya verilen
#   genel muafiyet "kimsenin vermediği bir aftır" ([[feedback_muhur_kapsami_tiptir]]):
#   bir kez açılır, sonra o dosyada ne olduğunu kimse görmez. Tavan ise
#   her yeni ihlali yakalar ve YALNIZ DÜŞER.
#
#   LFAItemEquipSection = 1 → seçicinin "şu an takılı" başlığı; o satırın
#   yanında ÇERÇEVE YOK, kademe rengi oradaki TEK kanaldır. Kaldırılsaydı
#   oyuncu neyi neyle değiştirdiğini göremezdi.
KAP_TAVANI = {
    "Components/LFAGame/LFAItemEquipSection.swift": 1,
    "View/Main/Game/LFAGame.swift": 0,
}


def suz(t: str) -> str:
    t = re.sub(r"^[^\S\n]*//.*$", "", t, flags=re.M)
    return re.sub(r"/\*.*?\*/", "", t, flags=re.S)


def taban_oku():
    if not TABAN_DOSYA.exists():
        return None
    for s in TABAN_DOSYA.read_text(encoding="utf-8").splitlines():
        s = s.strip()
        if s and not s.startswith("#"):
            try:
                a, b = s.split()
                return int(a), int(b)
            except ValueError:
                return None
    return None


def taban_yaz(altin, kademe, not_=""):
    TABAN_DOSYA.write_text(
        "# BİÇİM DİLİ MANDALI — altın dolu buton · kademe rengi yazı yüzeyi\n"
        f"# {not_}\n{altin} {kademe}\n",
        encoding="utf-8",
    )


# Mandal/taban yazımı yalnız `--yaz` ile; `--ilk-olcum` yalnız olmayan tabanı kurar — süit salt-okur (tools/ortak/yazim_kapisi.py, 2026-11-01).
import os as _os, sys as _sys  # noqa: E401,E402
_sys.path.insert(0, _os.path.join(_os.path.dirname(_os.path.abspath(__file__)), "..", "ortak"))
import yazim_kapisi  # noqa: E402
yazim_kapisi.kur()


def main() -> int:
    hata = 0
    dosya = 0
    altin = 0
    kademe_yazida = 0
    kademe_yeri = {}

    for p in sorted(KAYNAK.rglob("*.swift")):
        try:
            t = suz(p.read_text(encoding="utf-8"))
        except (OSError, UnicodeDecodeError):
            continue
        dosya += 1
        ad = str(p.relative_to(KAYNAK))
        altin += len(re.findall(r"Capsule\(\)\s*\.fill\(\s*(?:Color)?\.brandGold", t))
        n = len(YAZIYA_KADEME.findall(t))
        kademe_yazida += n
        if n:
            kademe_yeri[ad] = n

    print(f"ⓘ {dosya} swift · altın dolu buton {altin} · kademe rengi yazıda {kademe_yazida}")

    # ── VAKUM ────────────────────────────────────────────────────────────
    if dosya < DOSYA_TABANI:
        print(f"🔴 V1 TARAMA DARALDI: {dosya} < {DOSYA_TABANI}")
        return 1
    if not TIER.exists():
        print("🔴 V2 ItemTier.swift YOK — B1 aranamaz, 'ihlal yok' diyemem.")
        return 1
    tier_metin = suz(TIER.read_text(encoding="utf-8"))
    if len(tier_metin.splitlines()) < TIER_SATIR_TABANI:
        print(f"🔴 V2 ItemTier.swift KÜÇÜLDÜ: {len(tier_metin.splitlines())} satır "
              f"< {TIER_SATIR_TABANI} — merdiven sökülüyor olabilir.")
        return 1

    # ── B1 — kademe merdiveninde hata rengi ──────────────────────────────
    kacak = re.findall(r"return\s+Color\.(statusAlarm|colorError)", tier_metin)
    if kacak:
        print(f"🔴 B1 KADEME MERDİVENİNDE HATA RENGİ: {', '.join(set(kacak))}")
        print("   `statusAlarm` oyunda 'bir şey çalışmıyor' demektir (Color.swift'in")
        print("   kendi yorumu). Kazanılan en nadir parça, bir hata gibi çizilemez.")
        hata = 1

    # ── B2 — kademe kapta yaşar, yazıda değil ────────────────────────────
    for rel, tavan in KAP_TAVANI.items():
        n = kademe_yeri.get(rel, 0)
        if n > tavan:
            print(f"🔴 B2 KADEME RENGİ YAZIYA BASILMIŞ: {rel} ({n} yer, tavan {tavan})")
            print("   Kademeyi ÇERÇEVE söyler. Yazı bilgidir; ikisi birden")
            print("   söylerse kart, kademenin rengine BOYANIR (kare: %19 kırmızı).")
            hata = 1

    # ── B4 — bileşen kendi sözleşmesini tutar ────────────────────────────
    if not SKOR.exists():
        print("🔴 B4 LFAScoreView YOK — sözleşme aranamaz.")
        hata = 1
    else:
        s = suz(SKOR.read_text(encoding="utf-8"))
        if "var colors:" in s:
            cakili = len(re.findall(
                r"(?:foregroundStyle|stroke|fill)\([^)\n]*\.lfaFirstBlue", s))
            if cakili:
                print(f"🔴 B4 PARAMETRE YALAN: LFAScoreView `colors` alıyor ama "
                      f"{cakili} yüzeyde ÇAKILI renk kullanıyor.")
                print("   Parametreyi kısmen dinleyen bileşen melez üretir:")
                print("   mor başlık + mavi kutu + mavi sayı (kare ile ölçüldü).")
                hata = 1

    # ── B3 / B5 — mandallar ──────────────────────────────────────────────
    taban = taban_oku()
    if taban is None:
        # DENETIM-M1B #41 (M1-E · E-0): taban yoksa YEŞİL DÖNMEZ. Dosya kaybolursa
        # nöbet kendi tabanını yazıp "temiz" diyordu — ölçülemeyen şey geçmiş sayılmaz.
        # İlk ölçüm yalnız açık bayrakla yazılır.
        if "--ilk-olcum" not in sys.argv:
            print("🔴 VAKUM: taban dosyası yok — 'taban yok' yeşil sayılmaz. "
                  "İlk ölçüm yalnız açık bayrakla: python3 tools/numbers/bicim_dili_guard.py --ilk-olcum")
            return 1
        taban_yaz(altin, kademe_yazida, "İlk ölçüm 2026-09-14.")
        print(f"ⓘ taban yazıldı: {altin} {kademe_yazida} (ilk ölçüm)")
        return hata
    t_altin, t_kademe = taban

    if altin > t_altin:
        print(f"🔴 B3 ALTIN DOLU BUTON ARTTI: {altin} > taban {t_altin}")
        print("   Altın PARA rengidir. Para harcamayan bir eylemi altınla")
        print("   çizmek, oyuncuya yanlış bir söz vermektir.")
        hata = 1
    if kademe_yazida > t_kademe:
        print(f"🔴 B5 KADEME RENGİ YAZI YÜZEYİ ARTTI: {kademe_yazida} > taban {t_kademe}")
        for ad, n in sorted(kademe_yeri.items(), key=lambda kv: -kv[1])[:8]:
            print(f"   {n:3d}  {ad}")
        hata = 1

    if not hata and (altin < t_altin or kademe_yazida < t_kademe):
        taban_yaz(altin, kademe_yazida,
                  f"MANDAL: {t_altin}/{t_kademe} → {altin}/{kademe_yazida}")
        print(f"🟢 MANDAL SIKILDI: {t_altin}/{t_kademe} → {altin}/{kademe_yazida}")
    return hata


sys.exit(main())

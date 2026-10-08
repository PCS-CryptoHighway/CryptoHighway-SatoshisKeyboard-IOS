#!/usr/bin/env python3
"""«%100 BİR YOL HEP VAR» İDDİASI SUNUCUDA HÂLÂ DOĞRU MU? (PK-dil-12)

═══ KALEM NE DİYORDU, ÖLÇÜM NE BULDU ══════════════════════════════════════
PK-dil-12: *«"100% path always reachable" tesellisi dört yerde canlı;
düşürülmesi kararı alınmış ama inmemiş.»* Kaynak karar GEREK-2273 ve
gerekçesi İKİ YARIMDI:

    "`forge.tut.fail.spent.*` satırını EKLE ve '100% path always reachable'
     tesellisini DÜŞÜR"

ÖLÇÜM (2026-09-08):
  · **Birinci yarım İNMİŞ.** `forge.tut.fail.*` canlı ve eksiksiz —
    `ForgeTutorialView.swift` "If it misses / Everything you lose, in one
    list" bölümü üç kalemle: P1X+Gold harcandı · kurban ve parşömen yandı ·
    eşya DÜŞMEZ. Yani kuralın KORUYUCU yarısı zaten oyuncunun önünde.
  · **Cümle bir teselli değil, DOĞRU bir iddia.** Sunucuda aritmetik TAM
    oturuyor (`refinement.service.ts`):
        taban zemini      `Math.max(chance, 25)`  → 25
        eşit-seviye kurban `EQUAL_LEVEL_BONUS`     → 50
        5 parşömen         `MAX_BOOST_SCROLLS × BOOST_CHANCE_PER_SCROLL` → 25
        ─────────────────────────────────────────────────  TOPLAM = 100
    Ve kod bunu bir alan olarak YAYINLIYOR: `isGuaranteed: effectiveChance >= 100`.
  · **Zarar koşulu KODDA YOK.** GEREK-2273'ün korktuğu şey "kayıp ANINDA
    avutucu cümle"ydi. Iska bölümünde `100%` GEÇMİYOR; cümle yalnız iki
    öğretici ALT BAŞLIĞINDA yaşıyor (`tutorialhub.sub.forge`,
    `lfa.tut.forge.sub`) ve bir uyum paragrafında.

⇒ HÜKÜM: cümle DÜŞÜRÜLMEZ. Düşürmek, para etiğinin DOKUNULMAZ bir maddesini
  (*"Quantum Reforge %100 garantili"* · loot-box/gacha YOK) oyuncudan
  gizlemek olurdu — Apple incelemesinin gacha-karşıtı kanıt olarak okuduğu
  ifşanın ta kendisi. Kayıtlı bir kararı okumadan "kusur" diye düzeltmek bu
  oturumda bir kez daha denendi ve ölçüm durdurdu ([[feedback_karar_kaydi_once]]).

═══ O HÂLDE NÖBET NEYİ TUTAR ══════════════════════════════════════════════
Gerçek risk cümlenin VARLIĞI değil, DESTEĞİNİN SESSİZCE ÇEKİLMESİ. Biri
`EQUAL_LEVEL_BONUS`u 40'a çekse ya da zemini 20'ye indirse — ya da bir
parşömeni eksiltse — cümle DÖRT oyuncu yüzeyinde AYNI ANDA YALANA döner ve
bugün hiçbir kapı bakmaz. Bu nöbet iddiayı desteğine BAĞLAR:

  K1 · destek: zemin + eşit-kurban + tam parşömen ≥ 100 (sembolle okunur)
  K2 · bağ:   iddia yüzeyleri duruyorsa destek de duruyor olmalı
  K3 · ıska:  kayıp anı satırları `100%` tesellisi TAŞIYAMAZ (GEREK-2273'ün
              gerçek değişmezi — kuralın ölmediği, YERİNE OTURDUĞU yer)

⚠ SEMBOLLE ÇAPALANDI, SATIRLA DEĞİL ([[feedback_satir_referansi_curur]]).
⚠ SUNUCU/SEMBOL BULUNAMAZSA KIRMIZI — "ölçemedim" ile "doğru" aynı şekle
  sahip olamaz ([[feedback_vakum_basari]]).
"""
import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS = Path(__file__).resolve().parent.parent.parent
SUNUCU_ADAYLARI = ortak_adaylar("ev")
SUNUCU_DOSYA = "src/features/refinement/refinement.service.ts"
TABLOLAR = {
    "en": IOS / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": IOS / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}

# İddiayı TAŞIYAN yüzeyler — cümle buradaysa desteği de ayakta olmalı.
IDDIA_ANAHTARLARI = ("tutorialhub.sub.forge", "lfa.tut.forge.sub")
# Kayıp ANI satırları — GEREK-2273'ün asıl değişmezi burada.
ISKA_ONEKI = "forge.tut.fail."

SATIR_RE = re.compile(r'^\s*"([^"\\]*(?:\\.[^"\\]*)*)"\s*=\s*"([^"\\]*(?:\\.[^"\\]*)*)"\s*;')
SABITLER = {
    "EQUAL_LEVEL_BONUS": re.compile(r"\bEQUAL_LEVEL_BONUS\s*=\s*(\d+)"),
    "MAX_BOOST_SCROLLS": re.compile(r"\bMAX_BOOST_SCROLLS\s*=\s*(\d+)"),
    "BOOST_CHANCE_PER_SCROLL": re.compile(r"\bBOOST_CHANCE_PER_SCROLL\s*=\s*(\d+)"),
}
# `calcBaseChance` zemini: `return Math.max(chance, 25);`
ZEMIN_RE = re.compile(r"Math\.max\(\s*chance\s*,\s*(\d+)\s*\)")
# Yayınlanan alan — iddianın koddaki ikizi.
GARANTI_RE = re.compile(r"isGuaranteed\s*:\s*effectiveChance\s*>=\s*(\d+)")
TESELLI_RE = re.compile(r"100\s*%|%\s*100|yüzde 100")


def kod_satirlari(ts: str) -> str:
    """YORUMLARI AT — yorum kodu TAKLİT EDER.

    🔴 BU SATIR BİR MUTASYONUN BEDELİYLE YAZILDI (MY1b): zemini 25→24 yaptım,
    nöbet yeşil kaldı. Sebep, `refinement.service.ts`in kendi docstring'inde
    kusuru ANLATAN bir yorumun kodun metnini ALINTILAMASIydı —
    `` `Math.max(chance, 25)` tabanı tests/ altında SIFIR kez geçiyordu ``.
    `.search()` gerçek `return`dan ÖNCE o yorumu buldu ve donmuş bir 25 okudu.
    Tam olarak [[feedback_yorum_kodu_taklit_eder]]: metin nöbetleri ÖNCE
    yorumu ayıklar. Ayıklamadan okunan sabit, sabit değil ALINTIDIR.
    """
    out, blok = [], False
    for satir in ts.splitlines():
        s = satir
        if blok:
            if "*/" in s:
                s, blok = s.split("*/", 1)[1], False
            else:
                continue
        while "/*" in s:
            once, kalan = s.split("/*", 1)
            if "*/" in kalan:
                s = once + kalan.split("*/", 1)[1]
            else:
                s, blok = once, True
                break
        # `//` — ama `https://` gibi şema ayıracını yeme.
        i = 0
        while True:
            i = s.find("//", i)
            if i < 0:
                break
            if i > 0 and s[i - 1] == ":":
                i += 2
                continue
            s = s[:i]
            break
        out.append(s)
    return "\n".join(out)


def sunucu_metni():
    for kok in SUNUCU_ADAYLARI:
        p = kok / SUNUCU_DOSYA
        if p.exists():
            return kod_satirlari(p.read_text(encoding="utf-8")), str(p)
    return None, "sunucu deposu bulunamadı: " + " · ".join(str(k) for k in SUNUCU_ADAYLARI)


def katalog(dil):
    d, yol = {}, TABLOLAR[dil]
    if not yol.exists():
        return d
    for satir in yol.read_text(encoding="utf-8").splitlines():
        m = SATIR_RE.match(satir)
        if m:
            d.setdefault(m.group(1), m.group(2))
    return d


def main() -> int:
    metin, kaynak = sunucu_metni()
    if metin is None:
        print(f"🔴 VAKUM: {kaynak} — destek ÖLÇÜLEMEDİ. "
              "'İddia doğru' burada bir sonuç değil bir KÖRLÜKTÜR.")
        return 1

    degerler, eksik = {}, []
    for ad, rx in SABITLER.items():
        m = rx.search(metin)
        (degerler.__setitem__(ad, int(m.group(1))) if m else eksik.append(ad))
    mz = ZEMIN_RE.search(metin)
    if mz:
        degerler["ZEMIN"] = int(mz.group(1))
    else:
        eksik.append("calcBaseChance zemini (Math.max(chance, N))")
    mg = GARANTI_RE.search(metin)
    if not mg:
        eksik.append("isGuaranteed alanı (effectiveChance >= N)")

    if eksik:
        print(f"🔴 VAKUM: sunucuda bulunamayan sembol(ler): {', '.join(eksik)}\n"
              f"   kaynak: {kaynak}\n"
              "   Sembol taşındıysa nöbet GÜNCELLENİR; sessizce yeşil kalamaz.")
        return 1

    en, tr = katalog("en"), katalog("tr")
    if len(en) < 1000 or len(tr) < 1000:
        print(f"🔴 VAKUM: katalog okunamadı (en={len(en)} tr={len(tr)}).")
        return 1

    kirmizi = 0

    # ── K1 · DESTEK ───────────────────────────────────────────────────────
    parsomen = degerler["MAX_BOOST_SCROLLS"] * degerler["BOOST_CHANCE_PER_SCROLL"]
    ulasilan = degerler["ZEMIN"] + degerler["EQUAL_LEVEL_BONUS"] + parsomen
    esik = int(mg.group(1))
    print(f"   destek: zemin {degerler['ZEMIN']} + eşit-kurban "
          f"{degerler['EQUAL_LEVEL_BONUS']} + parşömen {parsomen} "
          f"({degerler['MAX_BOOST_SCROLLS']}×{degerler['BOOST_CHANCE_PER_SCROLL']}) "
          f"= {ulasilan}  ·  isGuaranteed eşiği {esik}")
    if ulasilan < esik:
        kirmizi = 1
        print(f"🔴 K1 · DESTEK ÇEKİLDİ: en kötü seviyede ulaşılabilen {ulasilan} < {esik}. "
              "«%100 bir yol hep var» artık YALAN — ve dört oyuncu yüzeyinde basılıyor.")
    else:
        print(f"✅ K1 · destek ayakta ({ulasilan} ≥ {esik})")

    # ── K2 · BAĞ ──────────────────────────────────────────────────────────
    # Destek K1'de doğrulandı; burada iddianın hâlâ TAM OLARAK bildirdiğim
    # yerlerde durduğunu çiviliyorum.
    #
    # 🔴 ÖNCE "hiçbiri yoksa kırmızı" yazmıştım; MY2 mutasyonu (iki anahtardan
    # BİRİNİ yeniden adlandır) yeşil geçti. Kapsamı ölçülmemiş nöbet
    # "denetleniyor" sandırır ([[feedback_arac_kapsami]]): bir yüzey sessizce
    # kayarsa kapsamım YARIYA iner ve ben bunu hiç öğrenmem. Bildirilen kapsam
    # gerçekle BİREBİR tutmalı — eksik olan her anahtar nöbeti kırar.
    eksik_iddia = [k for k in IDDIA_ANAHTARLARI if k not in en]
    if eksik_iddia:
        kirmizi = 1
        print(f"🔴 K2 · KAPSAM KAYDI: bildirilen iddia yüzeyi katalogda YOK — "
              f"{', '.join(eksik_iddia)}. Cümle taşındıysa nöbet GÜNCELLENİR, "
              "düşürüldüyse nöbet KALDIRILIR; sessizce yeşil kalamaz.")
    else:
        print(f"✅ K2 · iddia yüzeyleri duruyor: {', '.join(IDDIA_ANAHTARLARI)}")

    # ── K3 · ISKA ─────────────────────────────────────────────────────────
    tesellili = [(k, v) for tab in (en, tr) for k, v in tab.items()
                 if k.startswith(ISKA_ONEKI) and TESELLI_RE.search(v)]
    if tesellili:
        kirmizi = 1
        print(f"🔴 K3 · KAYIP ANINDA TESELLİ: {len(tesellili)} satır — "
              "GEREK-2273'ün yasakladığı tam yer burasıdır.")
        for k, v in tesellili[:6]:
            print(f"   · {k[:44]!r} = {v[:88]!r}")
    else:
        iska = sum(1 for k in en if k.startswith(ISKA_ONEKI))
        if iska == 0:
            kirmizi = 1
            print(f"🔴 K3 · VAKUM: `{ISKA_ONEKI}*` satırı YOK — "
                  "maliyet listesi silinmiş ya da yeniden adlandırılmış. "
                  "Boş kümede 'teselli yok' bir kanıt değildir.")
        else:
            print(f"✅ K3 · ıska bölümü temiz ({iska} satır, tesellisiz)")

    return kirmizi


if __name__ == "__main__":
    sys.exit(main())

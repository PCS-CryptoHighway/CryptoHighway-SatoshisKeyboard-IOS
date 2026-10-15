#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `strings_doctor` C10 cümle-anahtar yolu +
`tr_buyuk_ad_guard` K3 kapsayıcı / K4 ortak bileşen (sk-dil-3, 2026-10-01)

Her mutasyon bu dalın ONARDIĞI bir kusuru kaynağa GERİ KOYAR ve:
  · yeni nöbetin onu ADIYLA söylediğini (exit ≠ 0 + beklenen iz),
  · kör nokta mutasyonlarında TABAN nöbetin (`4e6228de`, dalın çıktığı yer)
    onu KAÇIRDIĞINI (çıktısında beklenen iz yok; Blok 347'ye dek exit 0 —
    taban bugün mutasyonsuz da kırmızı, exit ayırmaz) aynı satırda gösterir — "nöbet genişledi"
    iddiasının kanıtı budur, yalnız yeni nöbetin kırmızısı değil.
  · V — dedektör körleşirse VAKUM; H — hassasiyet onarımı geri alınırsa
    yanlış alarm döner (onarımın gerekli olduğunun kanıtı).

⚠ GÖZLENEBİLİRLİK: her mutasyon dosyayı GERÇEKTEN değiştirmeli; değişmezse
  "KOŞUCU HATASI" yazılır ve kanıt sayılmaz. Her koşudan sonra dokunulan
  bütün dosyalar (C* taban dosyaları dahil) bayt bayt geri konur; taban
  nöbet kopyaları koşu bitince silinir.

⚠ Bu bir KOŞUCUdur, nöbet değil — ana çağrı kuyruğu bilerek ayrık yazılı.
"""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

BURASI = Path(__file__).resolve().parent
KOK = BURASI.parents[1]
TABAN_COMMIT = "4e6228de"
DOKTOR = BURASI / "strings_doctor.py"
NOBET = BURASI / "tr_buyuk_ad_guard.py"
ESKI_DOKTOR = BURASI / "_taban_strings_doctor.py"
ESKI_NOBET = BURASI / "_taban_tr_buyuk_ad_guard.py"
KARNE = KOK / "karne/dil3"
CH = KOK / "CryptoHighway"
AYARLAR = CH / "View/Main/Settings/Settings.swift"
SIFRE = CH / "Components/Settings/UpdatePasswordView.swift"
BARBELL = CH / "Components/Signal/BarbellToggleCard.swift"
STREAK_HUB = CH / "View/Main/Streak/StreakHubView.swift"
FILTRE = CH / "Components/Silkroad/MerchantSearchFilter.swift"
CANLI = CH / "SK/Bilesen/SKCanliRozeti.swift"
PIYASA = CH / "SK/Bilesen/SKPiyasaParcalari.swift"
TABANLAR = sorted(BURASI.glob("c*_baseline.txt"))

KORUNAN = [DOKTOR, NOBET, AYARLAR, SIFRE, BARBELL, STREAK_HUB, FILTRE, CANLI, PIYASA, *TABANLAR]


def kos(hedef: Path) -> tuple[int, str]:
    doktor = hedef in (DOKTOR, ESKI_DOKTOR)
    arg = [sys.executable, str(hedef)] + (["--strict"] if doktor else [])
    r = subprocess.run(arg, capture_output=True, text=True, cwd=str(KOK))
    return r.returncode, r.stdout + r.stderr


def degistir(dosya: Path, eski: str, yeni: str) -> None:
    t = dosya.read_text(encoding="utf-8")
    assert t.count(eski) == 1, f"çıpa tek değil ({dosya.name}): {eski[:60]}"
    dosya.write_text(t.replace(eski, yeni, 1), encoding="utf-8")


def taban_kopyasi(hedef: Path, kaynak: str) -> None:
    r = subprocess.run(["git", "show", f"{TABAN_COMMIT}:tools/i18n/{kaynak}"],
                       capture_output=True, text=True, cwd=str(KOK), check=True)
    hedef.write_text(r.stdout, encoding="utf-8")


# (ad, değişen dosya, uygula, yeni nöbet, taban ikizi | None, yasa, beklenen iz)
MUTASYONLAR = [
    # ── C10 cümle-anahtar yolu — beş konum türü (kör nokta: taban doktor 0 der)
    ("c10-parametre", AYARLAR,
     lambda: degistir(AYARLAR, 'SettingsSectionTitle(title: AppLocale.t("settings.section.general")',
                      'SettingsSectionTitle(title: "General"'),
     DOKTOR, ESKI_DOKTOR, "C10 — `title:` ile ekrana giden cümle-anahtar",
     '[cümle-anahtar · parametre] "General"'),
    ("c10-kurucu", SIFRE,
     lambda: degistir(SIFRE, 'Button(AppLocale.t("common.ok")) {', 'Button("OK") {'),
     DOKTOR, ESKI_DOKTOR, "C10 — `Button(\"…\")` kurucusu", '[cümle-anahtar · kurucu] "OK"'),
    ("c10-niteleyici", BARBELL,
     lambda: degistir(BARBELL, '.alert(AppLocale.t("wallet.barbellStrategy"),', '.alert("Barbell Strategy",'),
     DOKTOR, ESKI_DOKTOR, "C10 — `.alert(\"…\")` niteleyicisi",
     '[cümle-anahtar · niteleyici] "Barbell Strategy"'),
    ("c10-sayfa-basligi", STREAK_HUB,
     lambda: degistir(STREAK_HUB, 'router.pageTitle = AppLocale.t("lfa.hub.name")',
                      'router.pageTitle = "LFA Hub"'),
     DOKTOR, ESKI_DOKTOR, "C10 — sayfa başlığı (zincir anahtarı DEĞİL)",
     '[cümle-anahtar · sayfa-basligi] "LFA Hub"'),
    ("c10-text-dal", FILTRE,
     lambda: degistir(FILTRE, 'Text(i == 0 ? AppLocale.t("silkroad.filter.all") :', 'Text(i == 0 ? "All" :'),
     DOKTOR, ESKI_DOKTOR, "C10 — `Text(x ? \"a\" : …)` dalı (Text(String) → TR'de İngilizce)",
     '[cümle-anahtar · text-dal] "All"'),
    # ── C10 kimlik muafiyetleri ve sorgu yardımcısı GERÇEKTEN iş görüyor mu
    ("c10-kimlik-muafiyeti-yok", DOKTOR,
     lambda: degistir(DOKTOR, 'C10K_KIMLIK_CAGRI = "CollapsibleMenuSection("',
                      'C10K_KIMLIK_CAGRI = "CollapsibleMenuSection_ASLA("'),
     DOKTOR, None, "C10 — bölüm kimliği muafiyeti kalkınca \"Daily\" görünür (muafiyet ölçülü)",
     '[cümle-anahtar · parametre] "Daily"'),
    ("c10-sorgu-yardimcisi-kor", DOKTOR,
     lambda: degistir(DOKTOR, "        return any(C10K_SORGU.search(onek[:k]) for k in acik)",
                      "        return False"),
     DOKTOR, None, "H — sorgu argümanı (`SKPiyasaMetin.t(k, \"BUY\")`) konum sayılırsa yanlış alarm",
     '"BUY"'),
    ("c10-vakum-capa", DOKTOR,
     lambda: degistir(DOKTOR, "C10K_LIT = r'\"((?:[^\"\\\\]|\\\\.)+)\"'",
                      "C10K_LIT = r'\"((?:[^\"\\\\]|\\\\.)+)\"_ASLA'"),
     DOKTOR, None, "V — literal yakalayıcı çürürse sentetik çapa düşer", "C10 VAKUM"),
    ("c10-vakum-zincir", DOKTOR,
     lambda: degistir(DOKTOR, '_hsrc.find("static func surface(for")',
                      '_hsrc.find("static func surface_ASLA(for")'),
     DOKTOR, None, "V — ChainNesting tablosu okunamazsa sayfa başlığı ayrımı kördür", "C10 VAKUM"),
    # ── tr_buyuk_ad K3 kapsayıcı / K4 bileşen (kör nokta: taban nöbet 0 der)
    ("k3-kapsayici-kardes", CANLI,
     lambda: degistir(CANLI, "            HStack(spacing: normalize(6)) {\n                if nabiz {",
                      "            HStack(spacing: normalize(6)) {\n                Text(\"Live\")\n                if nabiz {"),
     NOBET, ESKI_NOBET, "K3 — `HStack{…}.rdlYazi(.rozet)` içinde en yakın OLMAYAN kardeş Text",
     '[kapsayıcı] "Live"'),
    ("k4-bilesen-lsk", AYARLAR,
     lambda: degistir(AYARLAR, 'SettingsSectionTitle(title: AppLocale.t("settings.section.visuals"))',
                      'SettingsSectionTitle(title: "Visuals")'),
     NOBET, ESKI_NOBET, "K4 — `Text(LocalizedStringKey(title)).appBuyukHarf()` bileşeni",
     '[SettingsSectionTitle(title:)] "Visuals"'),
    ("k4-kosullu-rol", PIYASA,
     lambda: degistir(PIYASA, "Text(verbatim: String(ticker.prefix(2)))", 'Text(verbatim: "bitcoin")'),
     NOBET, ESKI_NOBET, "K4 — rol ifadeyle gelir: `.rdlYazi(buyuk ? .kartBasligi : .rozet)`",
     '"bitcoin"'),
    ("k-vakum-kapsayici", NOBET,
     lambda: degistir(NOBET, '    if not alici.endswith("}"):\n        return None',
                      '    if True:\n        return None'),
     NOBET, None, "V — kapsayıcı tespiti körleşirse VAKUM", "kapsayıcı bağlam 0"),
    ("k-vakum-bilesen", NOBET,
     # Çapa bugünkü koda taşındı (iOS Blok 347): TEXT_PARAM üç çağrı adı taşıyor; daraltma aynı (sarmal düşer).
     lambda: degistir(NOBET, 'TEXT_PARAM = re.compile(r"\\b(?:Text|RDLCarpanliMetin|RDLBuyukMetin)\\(\\s*(?:verbatim:\\s*)?(?:LocalizedStringKey\\(\\s*|AppLocale\\.t\\(\\s*)?"\n'
                             '                        r"([a-z][A-Za-z0-9_]*)\\s*\\)")',
                      'TEXT_PARAM = re.compile(r"\\b(?:Text|RDLCarpanliMetin|RDLBuyukMetin)\\(\\s*([a-z][A-Za-z0-9_]*)\\s*\\)")'),
     NOBET, None, "V — bileşen biçimi eski dar kalıba dönerse VAKUM", "bileşen biçimi"),
    ("k-hassasiyet-arguman", NOBET,
     # Çapa bugünkü koda taşındı (iOS Blok 347): değer önce `deger`e alınıyor (K5 ifade kaynağı da okur);
     # bozulan yalnız literal döngüsü — parametre değeri yerine satırın kalanı okunur (eski mutasyonun aynısı).
     lambda: degistir(NOBET, "for lit in literaller(deger):",
                      "for lit in literaller(pm.group(1)):"),
     NOBET, None, "H — satırın kalanı okunursa `zoneButton` a11y anahtarı yanlış alarm verir",
     "pro.zone.realize.a11y"),
]

KONTROL = (
    "kontrol-yeniden-adlandirma",
    lambda: (degistir(NOBET, "def kapsayici_blok(", "def kapsayici_blok_YENI("),
             degistir(NOBET, "blok = kapsayici_blok(satirlar", "blok = kapsayici_blok_YENI(satirlar")),
    "davranış değişmemeli — yalnız yerel ad değişti",
)


def main() -> int:
    KARNE.mkdir(parents=True, exist_ok=True)
    yedek = {p: p.read_bytes() for p in KORUNAN}
    taban_kopyasi(ESKI_DOKTOR, "strings_doctor.py")
    taban_kopyasi(ESKI_NOBET, "tr_buyuk_ad_guard.py")

    def geri_koy() -> None:
        for p, b in yedek.items():
            p.write_bytes(b)

    satirlar: list[str] = []
    gorulen = kacan_taban = taban_beklenen = 0
    kontrol_ok = m0 = False
    try:
        k1, c1 = kos(NOBET)
        k2, c2 = kos(DOKTOR)
        geri_koy()
        m0 = k1 == 0 and k2 == 0
        satirlar.append(f"M0 (mutasyonsuz)               → nöbet {k1} · doktor {k2}  "
                        f"{'🟢' if m0 else '🔴 M0 YEŞİL DEĞİL'}")
        if not m0:
            satirlar.append("   ⚠ M0 yeşil değilse mutasyonların hiçbiri kanıt değildir.")
            satirlar.append("   " + (c1 + c2).strip()[-400:])

        for ad, dosya, uygula, hedef, ikiz, yasa, iz in MUTASYONLAR:
            geri_koy()
            oncesi = dosya.read_bytes()
            uygula()
            if dosya.read_bytes() == oncesi:
                satirlar.append(f"{ad:<30} → 🔴 KOŞUCU HATASI: {dosya.name} HİÇ DEĞİŞMEDİ — kanıt değil")
                continue
            kod, cikti = kos(hedef)
            gordu = kod != 0 and iz in cikti
            gorulen += 1 if gordu else 0
            taban = ""
            if ikiz is not None:
                taban_beklenen += 1
                ek, ecikti = kos(ikiz)
                # iOS Blok 347: taban nöbet bugünkü ağaçta mutasyonsuz da kırmızı (sonradan doğan başka
                # bulgular — ölçüldü: doktor C-mandalı · K2 "void"); exit kodu kör noktayı artık ayıramaz.
                # Kör nokta = taban çıktısı bu mutasyonun izini ADIYLA söylemiyor (eski "exit 0"ın anlamı).
                kacti = iz not in ecikti
                kacan_taban += 1 if kacti else 0
                taban = (f"  · taban {TABAN_COMMIT}: exit {ek}, iz "
                         f"{'yok (KAÇIRDI ✓)' if kacti else 'var (gördü — kör nokta DEĞİL)'}")
            satirlar.append(f"{ad:<30} → exit {kod}  {'🔴 GÖRDÜ' if gordu else '🟢 KAÇTI'}  "
                            f"[{hedef.name}] [{yasa}]{taban}")
            if not gordu:
                satirlar.append(f"   ⚠ beklenen iz yok: {iz!r}")
                satirlar.append("   " + cikti.strip().replace("\n", "\n   ")[:600])

        geri_koy()
        ad, uygula, yasa = KONTROL
        uygula()
        kod, _ = kos(NOBET)
        kontrol_ok = kod == 0
        satirlar.append(f"{ad:<30} → exit {kod}  "
                        f"{'🟢 YEŞİL (doğru)' if kontrol_ok else '🔴 SAHTE ALARM'}   [{yasa}]")
    finally:
        geri_koy()
        for p in (ESKI_DOKTOR, ESKI_NOBET):
            p.unlink(missing_ok=True)

    satirlar.append(f"\nKARNE: {gorulen}/{len(MUTASYONLAR)} mutasyon görüldü · "
                    f"taban nöbet {kacan_taban}/{taban_beklenen} kör noktayı KAÇIRDI · "
                    f"kontrol {'yeşil' if kontrol_ok else 'KIRMIZI'}")
    metin = "\n".join(satirlar)
    print(metin)
    (KARNE / "karne.txt").write_text(metin + "\n", encoding="utf-8")
    print(f"\n→ {KARNE / 'karne.txt'}")
    ok = gorulen == len(MUTASYONLAR) and kacan_taban == taban_beklenen and kontrol_ok and m0
    return 0 if ok else 1


_kod = main()
sys.exit(_kod)

#!/usr/bin/env python3
"""unvan_369_guard MUTASYON SINAVI (iOS Blok 369, onay 66 §D-1; KARAR-NOTU-369-UNVAN-2026-10-16).

Her bilinçli bozma 🔴 ve DOĞRU yasadan (çıktıda beklenen yasa kodu); kontrol ✅.
Dosyalar bayt bayt geri yazılır (SHA karşılaştırması). Server'a dokunmaz.
Kullanım: python3 tools/i18n/unvan_369_mutasyon.py
"""
from __future__ import annotations

import hashlib
import pathlib
import subprocess
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
NOBET = KOK / "tools" / "i18n" / "unvan_369_guard.py"
KANON = KOK / "tools" / "i18n" / "kanonik_ad_guard.py"
DEFTER = KOK / "tools" / "i18n" / "karar110_onaysiz_tr.txt"
TR = KOK / "CryptoHighway" / "Localization" / "tr.lproj" / "Localizable.strings"
EN = KOK / "CryptoHighway" / "Localization" / "en.lproj" / "Localizable.strings"
TR_DICT = KOK / "CryptoHighway" / "Localization" / "tr.lproj" / "Localizable.stringsdict"
A11Y = KOK / "tools" / "i18n" / "a11y_onaysiz_tr.txt"
PAKET = KOK / "ContentPacks" / "gorunum-slotu" / "GorunumSlotu.tr.strings"
TALLY = KOK / "CryptoHighway" / "Localization" / "tr.lproj" / "Tally.strings"
BILGI_CH = KOK / "CryptoHighway" / "SK" / "Bilgi" / "icerik-tr" / "ch.icerik.tr.json"
BILGI_INV = KOK / "CryptoHighway" / "SK" / "Bilgi" / "icerik-tr" / "inventory.icerik.tr.json"
SIFIR = '"a11y.relics.zero" = "Henüz relic yok, başlamadı";'
D_L4 = ("CryptoHighway/Localization/tr.lproj/Tally.strings\ttally.sigil.the-long-wall.desc\t"
        "Altı yüz. Hatlar tamamlanmış, parçalar yaldızlanmış, birçok relic tutulmuş.\n")
D_L4_ONAY = "CryptoHighway/Localization/tr.lproj/Tally.strings\ttally.source.relic\tİLK KAZANILMIŞ RELIC\n"
D_SON74 = "# (unvan_369_guard U12 ters kural: deftere dönerse ya da değer U11 çapasından saparsa 🔴).\n"
D_COACH = ("CryptoHighway/Components/Tutorial/CoachmarkEngine.swift\tCoachmarkText.tr[inventory.filters].body\t"
           "Çipler listeyi tier'a göre daraltır. Master'lar kalıcı buff veren eşyalarındır.\n")
COACH = KOK / "CryptoHighway" / "Components" / "Tutorial" / "CoachmarkEngine.swift"
COACH_YENI = "Master'lar kalıcı buff veren eşyalarındır."

S = '"hero.epithet.streak" = "ALEVİN KORUYUCUSU";'
C = '"hero.epithet.collector" = "RELIC KORUYUCUSU";'
D_S = "CryptoHighway/Localization/tr.lproj/Localizable.strings\thero.epithet.streak\tALEVİN KORUYUCUSU\n"
D_L3 = "CryptoHighway/Localization/tr.lproj/Localizable.strings\tinventory.summary.empty\t%@ — ilk relic seni bekliyor\n"
D_SON71 = "# Nöbette ONAY_369_L3 (unvan_369_guard U9 ters kural: deftere dönerse ya da değer U8 çapasından saparsa 🔴).\n"
A11Y_SON = "# a11y.relics.owned onay 4 yeni değerle geri kapandı: a11y_sabit_dize_guard.ONAYLI (A3 ters kural).\n"
D_SON = "# (unvan_369_guard U6 ters kural: deftere dönerse ya da değer U4 çapasından saparsa 🔴).\n"

# (ad, dosya, eski, yeni, beklenen yasa kodu; None = kanonik nöbet kırmızısı beklenir)
MUTASYON = [
    ("M1 eski yarım çeviri geri döner «KEEPER · ALEV»", TR, S, '"hero.epithet.streak" = "KEEPER · ALEV";', "U1"),
    ("M2 EN birebir «KEEPER OF RELICS»", TR, C, '"hero.epithet.collector" = "KEEPER OF RELICS";', "U1"),
    ("M3 «·» biçimi (TR sözlerle) «KORUYUCU · ALEV»", TR, S, '"hero.epithet.streak" = "KORUYUCU · ALEV";', "U2"),
    ("M4 İngilizce söze TR ek «RELIC'LERİN KORUYUCUSU»", TR, C,
     '"hero.epithet.collector" = "RELIC\'LERİN KORUYUCUSU";', "U3"),
    ("M5 kesmesiz ek «RELICLERİN KORUYUCUSU»", TR, C, '"hero.epithet.collector" = "RELICLERİN KORUYUCUSU";', "U3"),
    ("M6 çapadan sapma (noktasız I) «ALEVIN KORUYUCUSU»", TR, S, '"hero.epithet.streak" = "ALEVIN KORUYUCUSU";', "U4"),
    ("M7 başka TR söz «ALEVİN BEKÇİSİ» (59 g keeper = koruyucu)", TR, S,
     '"hero.epithet.streak" = "ALEVİN BEKÇİSİ";', "U4"),
    ("M8 kardeş unvanda artık «MASTER OF THE CHAIN»", TR, '"hero.epithet.combat" = "ZİNCİRİN USTASI";',
     '"hero.epithet.combat" = "MASTER · ZİNCİR";', "U1"),
    ("M9 unvan anahtarı TR'den düşer (vakum)", TR, C, "", "U0"),
    ("M10 kanonik istisna genişler (çıplak KEEPER)", KANON,
     "UNVAN_DESENI = re.compile(r'\\bKEEPER\\s+OF\\b')", "UNVAN_DESENI = re.compile(r'\\bKEEPER\\b')", "U5"),
    ("M11 kanonik istisna silinir", KANON,
     "UNVAN_DESENI = re.compile(r'\\bKEEPER\\s+OF\\b')\n", "", "U5"),
    ("M12 KEEPER kanonik listeden çıkar", KANON, "    'KEEPER', 'RUSHER', 'BREAKER',", "    'RUSHER', 'BREAKER',", "U5"),
    ("M13 onaylı satır deftere döner (onay 70 ters kural)", DEFTER, D_SON, D_SON + D_S, "U6"),
    ("M14 onaylı anahtar ONAY_369'dan düşer (ne BEKLENEN ne ONAY)", NOBET,
     "ONAY_369 = frozenset({'hero.epithet.streak', 'hero.epithet.collector'})",
     "ONAY_369 = frozenset({'hero.epithet.collector'})", "U6"),
    ("M16 onaylı anahtar BEKLENEN'e geri yazılır (iki kümede)", NOBET,
     "BEKLENEN_369 = frozenset()\n", "BEKLENEN_369 = frozenset({'hero.epithet.streak'})\n", "U6"),
    # onay 70 §L L3 — relic eki
    ("M17 envanter boş hâli «ilk relic'in» geri döner", TR, '"inventory.summary.empty" = "%@ — ilk relic seni bekliyor";',
     '"inventory.summary.empty" = "%@ — ilk relic\'in seni bekliyor";', "U7"),
    ("M18 başka TR satırda kesmeli ek «relic'ler»", TR, '"a11y.relics.zero" = "Henüz relic yok, başlamadı";',
     '"a11y.relics.zero" = "Henüz relic\'ler yok, başlamadı";', "U7"),
    ("M19 stringsdict «relic'ten» geri döner", TR_DICT, "<string>%2$d relic içinden %1$d elde</string>",
     "<string>%2$d relic'ten %1$d elde</string>", "U7"),
    ("M20 Dōjō cümlesinin kalanı sapar (ek yok, çapa)", TR, "Aynı hattan üç relic o hattın dünyasını açar.",
     "Aynı hattan üç relic hattın dünyasını açar.", "U8"),
    ("M21 onaylı a11y satırı deftere döner (onay 71 ters kural)", A11Y, A11Y_SON, A11Y_SON + "a11y.relics.owned\n", "U9"),
    ("M22 onaylı L3 satırı karar110 defterine döner (onay 71 ters kural)", DEFTER, D_SON71, D_SON71 + D_L3, "U9"),
    ("M24 anahtar ONAY_369_L3'ten düşer (ne BEKLENEN ne ONAY)", NOBET,
     "    ('CryptoHighway/Localization/tr.lproj/Localizable.strings', 'dojo.worn.empty'),\n", "", "U9"),
    ("M25 onaylı a11y değeri çapadan sapar", TR_DICT, "<string>%2$d relic içinden %1$d elde</string>",
     "<string>%2$d relic arasından %1$d elde</string>", "U8"),
    ("M23 görünüm slotu kanonik paketi «relic'i»ye döner", PAKET, "Aynı hattan üç relic o hattın",
     "Bir hattın üç relic'i o hattın", "U7"),
    # KARAR 116 eki f–g — eşya türü relic TR'de RELIC; derece «Kalıntı» kalır
    ("M26 Tally «İLK KAZANILMIŞ RELİK» geri döner", TALLY, '"İLK KAZANILMIŞ RELIC"', '"İLK KAZANILMIŞ RELİK"', "U10"),
    ("M27 kimlik başlığı tür rolünde «%d KALINTI» geri döner", TR, '"%d RELIC · KAZANILACAK UNVAN: %@"',
     '"%d KALINTI · KAZANILACAK UNVAN: %@"', "U10"),
    ("M28 yumuşamış «reliği» başka tabloda", TR, SIFIR, '"a11y.relics.zero" = "Henüz reliği yok, başlamadı";', "U10"),
    ("M29 tür rolünde «kalıntı» başka anahtarda", TR, SIFIR, '"a11y.relics.zero" = "Henüz kalıntı yok, başlamadı";', "U10"),
    ("M30 Tally çoğul «relikler» geri döner", TALLY, "yaldızlanmış, birçok relic tutulmuş.", "yaldızlanmış, relikler tutulmuş.",
     "U10"),
    ("M31 nadirlik derecesi RELIC'e çekilir (DERECE istisnası bayat; KARAR 116 g)", TR,
     '"sk.paket.nadirlik.relic" = "Kalıntı";', '"sk.paket.nadirlik.relic" = "Relic";', "U10"),
    ("M32 ⓘ aynada derece dışı «relik» (envanter)", BILGI_INV, "destansı ya da kalıntı", "destansı ya da relik", "U10"),
    ("M33 ⓘ aynada «Doktrin relikleri» geri döner (AYNA_BEKLER kapandı, iOS Blok 378)", BILGI_CH,
     "Doktrin hattından relic düşmez; kazanılır.", "Doktrin relikleri düşmez; kazanılır.", "U10"),
    ("M34 Tally kanal cümlesi çapadan sapar «kazanılmış relic»", TALLY, "kazanılmış her RELIC,", "kazanılmış RELIC,", "U11"),
    ("M35 onaylı DÜZELT satırı deftere döner (onay 75 ters kural)", DEFTER, D_SON74, D_SON74 + D_L4, "U12"),
    ("M36 onay 75 anahtarı ONAY_369_L4'ten düşer (ne BEKLENEN ne ONAY)", NOBET,
     "    (TALLY_GORELI, 'tally.sigil.the-long-wall.desc'),\n    (COACH_GORELI", "    (COACH_GORELI", "U12"),
    # onay 74 §A / §L — ters kural + iki DÜZELT + §D-1 coachmark
    ("M37 kanal «her relic» küçük geri döner (onay 74 #3 DÜZELT öncesi)", TALLY, "kazanılmış her RELIC,",
     "kazanılmış her relic,", "U11"),
    ("M38 duvar «her relic tutulmuş» geri döner (onay 74 #6 DÜZELT öncesi)", TALLY, "birçok relic tutulmuş.",
     "her relic tutulmuş.", "U11"),
    ("M39 onaylı L4 satırı deftere döner (onay 74 ters kural)", DEFTER, D_SON74, D_SON74 + D_L4_ONAY, "U12"),
    ("M40 anahtar ONAY_369_L4'ten düşer (ne BEKLENEN ne ONAY)", NOBET,
     "    (TALLY_GORELI, 'tally.source.relic'),\n", "", "U12"),
    ("M41 coachmark «kalıcı buff kalıntılarındır» geri döner (Swift TR sözlüğü)", COACH, COACH_YENI,
     "Master'lar kalıcı buff kalıntılarındır.", "U10"),
    ("M42 coachmark çapadan sapar (eşya → ürün)", COACH, COACH_YENI, "Master'lar kalıcı buff veren ürünlerindir.", "U11"),
    ("M43 onaylı coachmark satırı deftere döner (onay 75 ters kural)", DEFTER, D_SON74, D_SON74 + D_COACH, "U12"),
    ("M44 onaylı kanal satırı BEKLENEN'e geri yazılır (iki kümede)", NOBET, "BEKLENEN_369_L4 = frozenset()\n",
     "BEKLENEN_369_L4 = frozenset({(TALLY_GORELI, 'tally.channel')})\n", "U12"),
    ("M45 defter dosyası okunamaz (boş defterde ters kural vakuma düşmez)", NOBET,
     "DEFTER = Path(__file__).resolve().parent / 'karar110_onaysiz_tr.txt'",
     "DEFTER = Path(__file__).resolve().parent / 'karar110_onaysiz_tr_YOK.txt'", "U12"),
    ("K1 kontrol: «bir kerelik» relik sayılmaz (söz başı sınırı)", TR, SIFIR,
     '"a11y.relics.zero" = "Henüz relic yok, bir kerelik başlamadı";', "YESIL"),
    ("M15 kanonik nöbet istisnasız kalır (KEEPER OF → kırmızı)", KANON,
     "        if UNVAN_DESENI.search(e):\n            continue  # unvan ad tamlaması — çevrilmesi DOĞRU (Blok 369)\n", "",
     "KANON"),
]


def sha(p: pathlib.Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos(nobet: pathlib.Path) -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(nobet)], capture_output=True, text=True, cwd=KOK)
    return r.returncode, r.stdout + r.stderr


def main() -> int:
    dosyalar = (TR, EN, TR_DICT, KANON, DEFTER, NOBET, A11Y, PAKET, TALLY, BILGI_CH, BILGI_INV, COACH)
    once = {p: sha(p) for p in dosyalar}
    kod, cikti = kos(NOBET)
    if kod != 0:
        print("🔴 KONTROL: temiz ağaçta nöbet kırmızı — sınav koşulmadı")
        print(cikti)
        return 1
    kod_k, _ = kos(KANON)
    if kod_k != 0:
        print("🔴 KONTROL: temiz ağaçta kanonik_ad_guard kırmızı — sınav koşulmadı")
        return 1
    print("✅ kontrol: unvan_369_guard + kanonik_ad_guard temiz ağaçta yeşil")

    gecen = 0
    for ad, hedef, eski, yeni, yasa in MUTASYON:
        asil = hedef.read_bytes()
        metin = asil.decode("utf-8")
        if metin.count(eski) != 1:
            print(f"⚪ {ad}: çapa bulunamadı ya da tekil değil — sınav ölçülemedi")
            return 1
        try:
            hedef.write_text(metin.replace(eski, yeni), encoding="utf-8")
            if yasa == "YESIL":
                k, c = kos(NOBET)
                tuttu = k == 0
            elif yasa == "KANON":
                k, c = kos(KANON)
                tuttu = k != 0 and "KEEPER" in c
            else:
                k, c = kos(NOBET)
                tuttu = k != 0 and (f" {yasa} " in c or f"({yasa})" in c)
        finally:
            hedef.write_bytes(asil)
        if tuttu:
            gecen += 1
            print(f"✅ {ad} → {'🟢 kontrol' if yasa == 'YESIL' else '🔴 ' + yasa}")
        else:
            print(f"🔴 {ad}: beklenen {yasa} kırmızısı YOK (çıkış {k})")
            print("   " + c.strip().replace("\n", "\n   ")[:600])

    sonra = {p: sha(p) for p in dosyalar}
    if once != sonra:
        print("🔴 dosyalar geri yazılamadı — SHA farkı")
        return 1
    print(f"{'✅' if gecen == len(MUTASYON) else '🔴'} MUTASYON {gecen}/{len(MUTASYON)} · dosyalar bayt bayt geri")
    return 0 if gecen == len(MUTASYON) else 1


if __name__ == "__main__":
    raise SystemExit(main())

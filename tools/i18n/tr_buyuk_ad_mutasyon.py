#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `tr_buyuk_ad_guard.py` + `strings_doctor` C8 kör noktaları
(sk-dil-2, 2026-09-30)

Her mutasyon bu dalın ONARDIĞI bir kusuru kaynağa GERİ KOYAR ve ilgili
nöbetin onu ADIYLA söylediğini sınar:
  · K1/K2 — TR'de İngilizce adın TR yereliyle büyütülmesi ("ACTİVİTY").
  · C8   — kaçışlı (`\\n`) ve ternary literal nesir (C8'in eski kör noktası).
  · V    — dedektör körleşirse VAKUM.

⚠ GÖZLENEBİLİRLİK: her mutasyon dosyayı GERÇEKTEN değiştirmeli; değişmezse
  "KOŞUCU HATASI" yazılır ve kanıt sayılmaz. Her koşudan sonra dokunulan
  bütün dosyalar (C* taban dosyaları dahil) bayt bayt geri konur.

⚠ Bu bir KOŞUCUdur, nöbet değil — ana çağrı kuyruğu bilerek ayrık yazılı.
"""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

BURASI = Path(__file__).resolve().parent
KOK = BURASI.parents[1]
NOBET = BURASI / "tr_buyuk_ad_guard.py"
DOKTOR = BURASI / "strings_doctor.py"
KARNE = KOK / "karne/tr-buyuk-ad"
CH = KOK / "CryptoHighway"
TR_TABLO = CH / "Localization/tr.lproj/Localizable.strings"
TR_UYANIS = CH / "Localization/tr.lproj/SKUyanis.strings"
AKTIVITE = CH / "View/Main/Activity/ActivityView.swift"
UST_BAR = CH / "NewComponents/Common/TopNavigatorBar.swift"
FORGE = CH / "View/Main/Forge/QuantumForgeView.swift"
LFA_KART = CH / "NewComponents/Activity/LFAActivityCard.swift"
COIN = CH / "View/Main/Pro/CoinDetailView.swift"
TRAIN_KOK = CH / "SK/Train/SKTrainKoku.swift"
BOUT = CH / "View/Main/Games/FightArena/FightBoutView.swift"
AJAN = CH / "SK/Terminal/SKAjanPaneli.swift"
ENVANTER = CH / "View/Main/Profile/ProfileSubViews/Inventory.swift"
STREAK = CH / "View/Main/Streak/StreakHubView.swift"
PAZAR = CH / "SK/Terminal/SKPazarListesi.swift"
PARA = BURASI / "para_yuzeyi_dili_guard.py"
TALLY_TR = CH / "Localization/tr.lproj/Tally.strings"
DOJO = KOK / "tools/numbers/dojo_merdiven_kapisi_guard.py"
TABANLAR = sorted(BURASI.glob("c*_baseline.txt"))

KORUNAN = [NOBET, DOKTOR, TALLY_TR, BOUT, AJAN, ENVANTER, STREAK, PAZAR, PARA, TR_TABLO, TR_UYANIS, AKTIVITE, UST_BAR, FORGE, LFA_KART, COIN, TRAIN_KOK, *TABANLAR]


def kos(hedef: Path) -> tuple[int, str]:
    arg = [sys.executable, str(hedef)] + (["--strict"] if hedef == DOKTOR else [])
    r = subprocess.run(arg, capture_output=True, text=True, cwd=str(KOK))
    return r.returncode, r.stdout + r.stderr


def degistir(dosya: Path, eski: str, yeni: str) -> None:
    t = dosya.read_text(encoding="utf-8")
    assert eski in t, f"çıpa yok ({dosya.name}): {eski[:60]}"
    dosya.write_text(t.replace(eski, yeni, 1), encoding="utf-8")


# (ad, değişen dosya, uygula, koşan nöbet, yasa, beklenen iz)
MUTASYONLAR = [
    ("k1-tablo-highway-pass", TR_TABLO,
     lambda: degistir(TR_TABLO, '"page.highwayPass" = "HIGHWAY PASS";',
                      '"page.highwayPass" = "Highway Pass";'),
     NOBET, "K1 — TR değerinde küçük harfli İngilizce ad (sayfa başlığı)",
     "page.highwayPass"),
    ("k1-sk-tablo-strike", TR_UYANIS,
     lambda: degistir(TR_UYANIS, '"İlk STRIKE · son %@ saat"', '"İlk strike · son %@ saat"'),
     NOBET, "K1 — SK tablosu, `.etiket` rolü altında", "uyanis.tablo.baslik"),
    ("k1-en-cogul-relics", TALLY_TR,
     lambda: degistir(TALLY_TR, "kazanılmış her RELIC,", "kazanılmış her relic,"),
     NOBET, "K1 — EN çoğulu (\"relics\") aynı söz: TR «her relic» `.satir` rolünde «RELİC» olur (onay 74 §D-3)",
     "tally.channel"),
    ("k2-sayfa-activity", AKTIVITE,
     lambda: degistir(AKTIVITE, 'router.pageTitle = "ACTIVITY"', 'router.pageTitle = "Activity"'),
     NOBET, "K2 — ham sayfa başlığı → ACTİVİTY (orkestra karesinin kendisi)",
     "[sayfa başlığı] \"Activity\""),
    ("k2-parametre-online", UST_BAR,
     lambda: degistir(UST_BAR, 'metricCol(label: AppLocale.t("nav.metric.online"),',
                      'metricCol(label: "online",'),
     NOBET, "K2 — parametreyle taşınan etiket → ONLİNE", "metricCol(label:)"),
    ("k2-rol-refine", FORGE,
     lambda: degistir(FORGE, 'Text(AppLocale.t("forge.refineFire"))',
                      'Text(verbatim: "REFINE FIRE (RefineMaster)")'),
     NOBET, "K2 — büyük harf rolü altında ham literal", "RefineMaster"),
    # K5 (sk-tr-terim-buyuk) — ifade yolu: kaynak aynı dosyanın tablosu / enum ham değeri.
    ("k5-tablo-brief", AJAN,
     lambda: degistir(AJAN, '("BRIEF", { "brief', '("Brief", { "brief'),
     NOBET, "K5 — sabit tablodan çipe giden İngilizce komut adı → BRİEF (orkestra karesi)",
     "cipler.etiket \"Brief\""),
    ("k5-enum-bushido", ENVANTER,
     lambda: degistir(ENVANTER, "Text(set.rawValue.buyukHarf(.kod))", "Text(set.rawValue)"),
     NOBET, "K5 — enum ham değeri (`case bushido`) büyük harf rolünde → BUSHİDO",
     "IdentitySet.rawValue \"bushido\""),
    ("k5-yapi-tablosu-primal", STREAK,
     lambda: degistir(STREAK, "Text(tier.name.buyukHarf(.kod))", "Text(tier.name)"),
     NOBET, "K5 — yapı kurucusu tablosu (`[Tip(name: …)]`) → PRİMAL", "dropTiers.name \"Primal\""),
    ("k5-sozluk-bitcoin", PAZAR,
     lambda: degistir(PAZAR, '"BTC": "BITCOIN"', '"BTC": "Bitcoin"'),
     NOBET, "K5 — sözlük alt simgesi + üçlünün else dalı → BİTCOİN", "adlar[] \"Bitcoin\""),
    ("vakum-ifade-kor", NOBET,
     lambda: degistir(NOBET, "ifade_cozulen += 1", "ifade_cozulen += 0"),
     NOBET, "V — K5 kaynağa çözemezse 0 iyi haber DEĞİL", "K5 kör"),
    ("vakum-baglam-kor", NOBET,
     lambda: degistir(NOBET, r'BUYUK = re.compile(r"\.rdlYazi\(', r'BUYUK = re.compile(r"\.rdlYazi_ASLA\('),
     NOBET, "V — büyük harf bağlamı görülmezse 0 iyi haber DEĞİL", "VAKUM"),
    ("vakum-parametre-kor", NOBET,
     lambda: degistir(NOBET, "parametre_yolu += 1", "parametre_yolu += 0"),
     NOBET, "V — parametre yolu sayılmazsa ONLİNE sınıfı görünmez", "parametre yolu 0"),
    ("c8-kacisli-literal", LFA_KART,
     lambda: degistir(LFA_KART, 'Text(AppLocale.t("activity.lfa.desc"))',
                      'Text("Chain-link focus state.\\nTrain sustained attention. Earn Gold drops.")'),
     DOKTOR, "C8 — `\\n` taşıyan ham nesir (eski kör nokta 1)", "CIRCIR KIRILDI"),
    ("c8-ternary-literal", COIN,
     lambda: degistir(COIN, 'Text(AppLocale.t(isDescriptionExpanded ? "coin.desc.less" : "coin.desc.more"))',
                      'Text(isDescriptionExpanded ? "Show Less please" : "Read More now")'),
     DOKTOR, "C8 — ternary dalında ham nesir (eski kör nokta 2)", "CIRCIR KIRILDI"),
    # Bu dalın uyarladığı iki komşu nöbet — uyarlama onları KÖR bırakmamalı.
    ("dojo-anahtar-kayip", BOUT,
     lambda: BOUT.write_text(BOUT.read_text(encoding="utf-8")
                             .replace('"fight.cta.oneMore"', '"fight.cta.oneMoreX"'), encoding="utf-8"),
     DOJO, "dojo — tekrar hakkı anahtara taşındı; anahtar kaybolursa hak kayıp", "ONE MORE BOUT"),
    # K6 (2026-11-02): bileşenin İÇİNDE çözülen anahtar parametresi (`SKYuzeyEtiketi(dilAnahtari:)`) — TR Train kökü «DAİLY STREAK».
    ("k6-daily-streak-geri", TR_TABLO,
     lambda: degistir(TR_TABLO, '"sk.train.etiket.seri" = "DAILY STREAK";', '"sk.train.etiket.seri" = "Daily Streak";'),
     NOBET, "K6 — sarmalayıcı `sayac(_, anahtar, _)` → SKYuzeyEtiketi(dilAnahtari:) anahtarı TR'de küçük i", "sk.train.etiket.seri"),
    ("k6-statik-anahtar", TRAIN_KOK,
     lambda: degistir(TRAIN_KOK, 'static let dilAnahtari = "sk.cip.train"', 'static let dilAnahtari = "sk.ajan.oneri.streak"'),
     NOBET, "K6 — `Self.dilAnahtari` ifadesi anahtara çözülür; anahtarın TR değeri yargılanır", "K6 ·"),
    ("k6-iz-kor", NOBET,
     lambda: degistir(NOBET, r'ANAHTAR_PARAM = re.compile(r"\bText\(', r'ANAHTAR_PARAM = re.compile(r"\bTextX\('),
     NOBET, "K6 — anahtar parametresi biçimi tanınmazsa iz VAKUMDUR", "körleşti"),
    ("para-vakum-baslik-kor", PARA,
     lambda: degistir(PARA, 'BASLIK = re.compile(r"^[·🔴✅⚠]\\s+(C\\d+)\\s")',
                      'BASLIK = re.compile(r"^[·🔴✅⚠]\\s+(C\\d+)_ASLA\\s")'),
     PARA, "para — blok başlığı okunamazsa 0 borç VAKUMDUR (≥20 ölçütünün yerine)", "VAKUM"),
]

KONTROL = (
    "kontrol-yeniden-adlandirma",
    lambda: NOBET.write_text(NOBET.read_text(encoding="utf-8")
                             .replace("def yargila(", "def yargila_YENI(")
                             .replace("yargila(lit,", "yargila_YENI(lit,"), encoding="utf-8"),
    "davranış değişmemeli — yalnız yerel ad değişti",
)


def main() -> int:
    KARNE.mkdir(parents=True, exist_ok=True)
    yedek = {p: p.read_bytes() for p in KORUNAN}

    def geri_koy() -> None:
        for p, b in yedek.items():
            p.write_bytes(b)

    satirlar: list[str] = []
    gorulen = 0
    kontrol_ok = m0 = False
    try:
        k1, c1 = kos(NOBET)
        k2, c2 = kos(DOKTOR)
        geri_koy()
        m0 = k1 == 0 and k2 == 0
        satirlar.append(f"M0 (mutasyonsuz)             → nöbet {k1} · doktor {k2}  "
                        f"{'🟢' if m0 else '🔴 M0 YEŞİL DEĞİL'}")
        if not m0:
            satirlar.append("   ⚠ M0 yeşil değilse mutasyonların hiçbiri kanıt değildir.")
            satirlar.append("   " + (c1 + c2).strip()[-400:])

        for ad, dosya, uygula, hedef, yasa, iz in MUTASYONLAR:
            geri_koy()
            oncesi = dosya.read_bytes()
            uygula()
            if dosya.read_bytes() == oncesi:
                satirlar.append(f"{ad:<28} → 🔴 KOŞUCU HATASI: {dosya.name} HİÇ DEĞİŞMEDİ — kanıt değil")
                continue
            kod, cikti = kos(hedef)
            gordu = kod != 0 and iz in cikti
            gorulen += 1 if gordu else 0
            satirlar.append(f"{ad:<28} → exit {kod}  {'🔴 GÖRDÜ' if gordu else '🟢 KAÇTI'}  "
                            f"[{hedef.name}] [{yasa}]")
            if not gordu:
                satirlar.append(f"   ⚠ beklenen iz yok: {iz!r}")
                satirlar.append("   " + cikti.strip().replace("\n", "\n   ")[:600])

        geri_koy()
        ad, uygula, yasa = KONTROL
        uygula()
        kod, _ = kos(NOBET)
        kontrol_ok = kod == 0
        satirlar.append(f"{ad:<28} → exit {kod}  "
                        f"{'🟢 YEŞİL (doğru)' if kontrol_ok else '🔴 SAHTE ALARM'}   [{yasa}]")
    finally:
        geri_koy()

    satirlar.append(f"\nKARNE: {gorulen}/{len(MUTASYONLAR)} mutasyon görüldü · "
                    f"kontrol {'yeşil' if kontrol_ok else 'KIRMIZI'}")
    metin = "\n".join(satirlar)
    print(metin)
    (KARNE / "karne.txt").write_text(metin + "\n", encoding="utf-8")
    print(f"\n→ {KARNE / 'karne.txt'}")
    return 0 if (gorulen == len(MUTASYONLAR) and kontrol_ok and m0) else 1


_kod = main()
sys.exit(_kod)

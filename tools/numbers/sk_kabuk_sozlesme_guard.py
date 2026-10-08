#!/usr/bin/env python3
"""
SK KABUK SÖZLEŞMESİ NÖBETİ — beş dünyanın rayı plan §0.3'ün rayı mıdır
(M1-B2, 2026-09-21)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
Ray listeleri bir ÇİZİM değil, bir KARARDIR: plan §0.3 "Raylar" maddesi 61 çipi
sırasıyla sayıyor (düzeltme 2026-09-22, denetim #39: eski metin "66" diyordu;
plan ve nöbetin kendi sayımı 61; M2 D1 2026-09-29: Workshop FORGE çipi QUANTUM
REFORGE'a birleşti → 60). Böyle bir liste koda girdiğinde iki şey olur ve ikisi de
sessizdir: (1) bir çip bir turda düşer ve kimse fark etmez — ekranda bir düğme
eksiktir, "zaten öyleydi" sanılır; (2) sıra değişir — sıra da kararın parçası,
çünkü rayın ilk çipi o dünyanın KÖKÜDÜR.

Bu nöbet kararı METİN olarak taşır ve `SKDunya.swift`i ona vurur. Kararın
kaynağı burada TEK YERDE yazılıdır; plan değişirse bu tablo değişir ve nöbet
o gün kırmızı yanarak "kod da değişmeli" der.

═══ NEDEN KAYNAK OKUR, DERLEMEZ ══════════════════════════════════════════════
`sk_cekirdek_guard` gibi derleyip koşturmak burada FAZLA olurdu: ölçülen şey bir
davranış değil bir LİSTE. Kaynağı okumak hem ucuz (0,05 sn) hem de tam olarak
sorunun şekli. Ama ham `grep` yetmez — bir çip adı bir YORUMDA da geçebilir,
ve o zaman nöbet olmayan bir şeyi var sayardı ([[feedback_ham_sayi_yaniltir]]).
Bu yüzden tarama `kodu_ayikla()`dan geçer ve sökücü kendi sınavını taşır.

═══ YASALAR ════════════════════════════════════════════════════════════════
  Y1 · RAY — beş dünya × pil tarafı = dokuz ray, çip adları ve SIRASI birebir.
  Y2 · PİL — her dünyanın pil seçenekleri ve anahtarları birebir (h.43 KARAR
       2026-09-21, taslaktaki gibi; tablo ile `SKDunya.pil` birlikte değişir.
       Düzeltme 2026-09-22, denetim #39: eski metin "h.43 açık" diyordu).
  Y3 · TUŞ — kendi tuşunun ikinci kademesi: Pro'da coin döngüsü, ötekilerde
       tepeye çık + yenile (`tepeYenile`). Reader KARARI 2026-09-23 (telefonda
       2.0 (2001) denedikten sonra): *"alt navigatörün HİÇBİR tuşu çekmeceyi
       açmaz."* `SKKendiTusu` enum'unda `cekmece` vakası YOKTUR.
       *Eski (tarihçe):* Reader 2026-09-21 · h.49 — ötekilerde çekmece.
  Y4 · TUŞ DAVRANIŞI — METİN ARAMAZ, YAPI KARŞILAŞTIRIR (denetim 2026-09-24:
       ilk hâl 15 bozmanın 14'ünde yeşil kaldı; "gövdede `cekmece` geçmiyor"
       demek, çekmeceyi başka adlı bir yardımcıyla açan kodu görmüyordu).
       Y4a sekme bağlamasının tekrar-basış dalı BİREBİR `kendiTusu(yeni); return`
           ve `kendiTusu(` kodda tek yerden çağrılır.
       Y4b `kendiTusu(_:)` gövdesi (boşluk atılmış hâli) KİLİTLİ gövdeyle
           birebir: birinci kademe popToRoot · Pro dalı iki Pro sayacı ·
           tepeYenile dalı haptik + o dünyanın sayacı. Başka satır = KIRMIZI.
       Y4c `SKDunya.kendiTusu` birebir `self == .pro ? .coinDongusu : .tepeYenile`.
       Y4d Pro yönü ve sırası: `CryptoView`in döngü dinleyicisi
           ["BTC","ETH","SOL"] ve `(idx + 1) % coins.count`; tepe dinleyicisi
           `"top"` çapası.
       Y4f fren (Reader 2026-09-24): `tekrarBasisFreni` 0,5 sn ve `frenGecer`
           kararı birebir; yalnız `tepeYenile` dalında (Pro frenlenmez).
       Y4e sayaç doğru yığına: `SKDunyaSekmesi(dunya: d, tekrar: tekrarBasis[d, …])`
           + `.environment(\\.skTekrarBasis, tekrar)`.
  Y5 · ÇEKMECE YALNIZ ÜST ÇUBUKTAN AÇILIR (eksiltme yasak)
       Y5a `SKKokKabuk`ta `cekmeceAcik` yalnız izinli beş yerde geçer (durum ·
           açıcı yayını · `SKCekmece(acik:)` · kare probu · kök katmanı);
           altıncı her geçiş (`= true`, `.toggle()`, yardımcı) KIRMIZI; beşinin
           biri eksikse (ör. `SKCekmece` ağaçtan söküldü) KIRMIZI.
       Y5b `skCekmeceAc` bütün Swift'te tam üç yerde: anahtar · kök yayını ·
           `SKUstBar`ın tek okuyucusu. `SKUstBar`da `cekmeceAc` bir kez
           okunur, bir kez ☰ düğmesinde çağrılır; düğme `.disabled` /
           `.allowsHitTesting(false)` / `.hidden()` taşımaz.
  Y7 · M3 VARIŞI (I4-K 2026-09-28) — `M3_VARISLARI` tablosundaki yedi ray
       çipinin `hedef:` ifadesi birebir (`.yol(.arcade)` … LEGEND `.kok`).
       Çip `henuzYok`a geri düşerse ya da başka yola bağlanırsa KIRMIZI.
  Y8 · M4 VARIŞI (I5-0 2026-09-29) — `M4_VARISLARI` tablosundaki dört ray
       çipinin (Ranked PVP · LSA · Workshop LASER · Pro BTC FALL) `hedef:`
       ifadesi birebir. PVP Arena'dır, M4'ün (M4 notu §1.2 G1). Çekmecedeki üç
       M4 satırı `sk_cekmece_kapsami_guard` C5'te.
       Y7b · M2 VARIŞI (I3-k 2026-09-29) — `M2_VARISLARI`: Workshop QUANTUM
       REFORGE `.yol(.quantumForge)` · PACKS `.yol(.skPacks)` (SK açık oranlı
       paketler; mağaza `.packs` çekmecede kalır). FORGE çipi M2 D1 ile birleşti
       (tek ad, tek giriş) — Y1 tablosunda yok, geri dönerse Y1 KIRMIZI.
  Y9 · KABUK 2 VARIŞI (I4-K2 2026-10-02, denetim EKSİLTME 2026-10-01) —
       `KABUK2_VARISLARI`: Signal › SIGNAL BOARD `.yol(.skSinyalTahtasi)` ·
       ALERTS `.yol(.skUyarilar)` · SK·AI › LIVE FLOW `.yol(.skAkis)` · TOKEN
       REPORT `.yol(.skJeton)` · Workshop › KEYBOARD `.kok` (kökü
       `SKEnvanterKoku`, `sk_cekmece_kapsami_guard` C1b). `henuzYok`a ya da
       `.kok`a geri düşerse KIRMIZI.
  Y10 · SUNUCU KAPISI (I4-K2 · 1.3 `FeatureGate`) — `KAPILAR` tablosu: yedi
       Pro çipinin yolu `SKCipKapisi.kapi`da kendi kapısına bağlı, kapı
       `SKKapiDurumu.olc`ta 1.3'ün okuduğu kaynaktan ölçülür, ray satırı
       kapalı çipte ekranı AÇMAZ ve nedenini söyler (tost), kök belirişi
       kaynakları tazeler.
  Y11 · TRAIN VARSAYILANI (KARAR 16, I4-K2) — Train pili `acikVarsayilan:
       "dojo"`; `SKPil.varsayilan` açık varsayılanı okur, açılış onu kullanır.
  Y12 · DÜNYA ROZETİ (I4-K2 · 1.3 `MainTabView` `.badge`) — `SKAltNavigator.
       rozet` saf kararı kilitli (her an TEK rozet: claim → Pro, Train nabzı
       (TI-K 2026-10-08, `PulseLedger.trainNabiz`) → Train, seri riski →
       Train) ve kapsül ikonunda `PulseMark` çizilir.
  Y13 · SIGNAL POZİSYONU → TERMINAL (I4-K2) — Signal kökünde pozisyon
       dokunuşu Terminal dünyasının köküne gider (`dunyaKokuneGit(.terminal`);
       Signal'i yeniden isteyen `navigateToTerminal(.signal)` dönerse KIRMIZI.
  Y14 · TRAIN VARIŞI (TI-0 2026-10-08, IOS-TRAIN-ISTEMCI-PLAN §1) —
       `TRAIN_VARISLARI`: Lessons › LESSONS `.yol(.trainDersler)` · PATHS
       `.yol(.trainYollar)` · MASTERCLASS `.yol(.trainUstalik)` · PROGRESS
       `.yol(.trainIlerleme)`. `henuzYok`a geri düşerse KIRMIZI. Kapı, kök,
       uçlar ve DTO'lar `sk_train_guard`ta.
  Y6 · SAYAÇTAN DİNLEYİCİYE AKIŞ — `SKUstBarKoprusu` sayacı okur ve değişimde
       cüzdan · zil · seri tazeler, köprü çubuğa takılı; `Signal` sayacı okur,
       değişimde tepe çapasına kayar + `refreshView(ustBarTazeler: true)`,
       çapa içerikte. Çift istek yok: tekrar basışta cüzdan ve
       `/intel/progress` yalnız üst çubuktan; aşağı çekip yenileme hepsini ister.
       Bu dosyalarda `if false` / `false &&` YOK (ölü dal saklama).

═══ VAKUM ÇAPASI ════════════════════════════════════════════════════════════
Sökücü main()'den ÖNCE elde yazılmış bir parçada iki yönden sınanır: yorumdaki
bir çipi kod sayarsa (sahte yeşil) ve gerçek bir çipi yutarsa (sahte kırmızı)
nöbet KENDİ KENDİNİ düşürür. Ayrıca sökülmüş kaynak 2000 karakterden kısaysa
tarama boşa koşmuştur.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway" / "SK" / "Kabuk" / "SKDunya.swift"
KOK_KABUK = KOK / "CryptoHighway" / "SK" / "Kabuk" / "SKKokKabuk.swift"
UST_BAR = KOK / "CryptoHighway" / "SK" / "Kabuk" / "SKUstBar.swift"

# ── KARAR TABLOSU — plan §0.3 "Raylar" (2026-09-19/20) ────────────────────
# Anahtar: (Swift'teki `static let` adı) → çip adları, SIRASIYLA.
RAYLAR = {
    "rayFun":      ["TERMINAL", "ARCADE", "MANIPULATION", "EVENTS"],
    "rayRanked":   ["TERMINAL", "PVP", "LSA"],
    "rayLessons":  ["TRAIN", "LESSONS", "PATHS", "MASTERCLASS", "TRUE MIND",
                    "TUTORIALS", "PROGRESS"],
    "rayDojo":     ["LFA", "LFA PLAY", "LFA EQUIPMENT", "LFA LASER", "PRACTICE"],
    # M2 D1 (h.29 tek giriş · T18): FORGE çipi QUANTUM REFORGE'a birleşti.
    "rayWorkshop": ["KEYBOARD", "LASER", "QUANTUM REFORGE", "PACKS", "INVENTORY"],
    "rayLegend":   ["LEGEND", "COUNCIL", "VOTE", "HALL OF CHAMPIONS"],
    "raySignals":  ["SIGNAL", "SIGNAL BOARD", "ALERTS"],
    "raySkAi":     ["SK·AI", "LIVE FLOW", "TOKEN REPORT"],
    "rayPro":      ["PRO", "ACTIVITY", "ITEM TERMINAL", "QUANTUM REFORGE",
                    "INVENTORY", "LEADERBOARDS", "WALLET", "STREAK",
                    "DAILY CHALLENGE", "ACHIEVEMENTS", "HIGHWAY PASS",
                    "LIVE EVENTS", "VIP", "ORDERS", "CLASH", "FIGHT ARENA",
                    "MINERIFT", "BTC FALL", "SEFER", "HUNT", "TRUE MIND",
                    "HONEST PART", "GAMES", "TUTORIALS", "SETTINGS",
                    "NOTIFICATIONS"],
}

# ── M3 VARIŞ TABLOSU — M3-MIMARI-NOTU §2 + §8 I4-K (2026-09-28) ─────────
# Rayda yaşayan M3 çipinin GİTTİĞİ yer. Y1 adı ve sırayı ölçer; bu tablo
# "henüz yok"tan "gerçek köke"ye geçişi kilitler: çip `henuzYok`a geri
# düşerse ya da başka bir `SKYol`a bağlanırsa KIRMIZI (Y7). Çekmecedeki M3
# satırları `sk_cekmece_kapsami_guard`ın tablosunda.
M3_VARISLARI = {
    "rayFun":    {"ARCADE": ".yol(.arcade)", "MANIPULATION": ".yol(.manipulation)",
                  "EVENTS": ".yol(.events)"},
    "rayLegend": {"LEGEND": ".kok", "COUNCIL": ".yol(.council)", "VOTE": ".yol(.vote)",
                  "HALL OF CHAMPIONS": ".yol(.hallOfChampions)"},
}

# ── M4 VARIŞ TABLOSU — M4-MIMARI-NOTU §2.5 + §8.1 I5-0 (2026-09-29) ─────
# Y7'nin ikizi: `henuzYok("M4")` / PVP'nin eski `henuzYok("M3")` etiketi
# geri gelirse ya da çip başka bir yola bağlanırsa KIRMIZI (Y8).
M4_VARISLARI = {
    "rayRanked":   {"PVP": ".yol(.arenaDuel)", "LSA": ".yol(.lsa)"},
    "rayWorkshop": {"LASER": ".yol(.laser)"},
    "rayPro":      {"BTC FALL": ".yol(.btcFall)"},
}

# ── M2 VARIŞ TABLOSU — M2-MIMARI-NOTU §8.2 I3-k · §9 D1 (2026-09-29) ─────
M2_VARISLARI = {
    "rayWorkshop": {"QUANTUM REFORGE": ".yol(.quantumForge)", "PACKS": ".yol(.skPacks)"},
}

# ── KABUK 2 VARIŞ TABLOSU — denetim EKSİLTME 2026-10-01 · I4-K2 ──────────
KABUK2_VARISLARI = {
    "rayWorkshop": {"KEYBOARD": ".kok"},
    "raySignals":  {"SIGNAL BOARD": ".yol(.skSinyalTahtasi)", "ALERTS": ".yol(.skUyarilar)"},
    "raySkAi":     {"LIVE FLOW": ".yol(.skAkis)", "TOKEN REPORT": ".yol(.skJeton)"},
}

# ── TRAIN VARIŞ TABLOSU — IOS-TRAIN-ISTEMCI-PLAN §1 · TI-0 (2026-10-08) ──
TRAIN_VARISLARI = {
    "rayLessons": {"LESSONS": ".yol(.trainDersler)", "PATHS": ".yol(.trainYollar)",
                   "MASTERCLASS": ".yol(.trainUstalik)", "PROGRESS": ".yol(.trainIlerleme)"},
}

# ── KAPI TABLOSU — I4-K2 · 1.3 `FeatureGate` / `SideMenuView` / `GamesHubView` ──
# kapı → (SKYol vakası, 1.3'ün okuduğu kaynak ifadesi — boşluksuz)
KAPILAR = {
    "clash":       ("clash",       "FeatureGate.clashSurfaceEnabled"),
    "rift":        ("rift",        "FeatureGate.riftSurfaceEnabled"),
    "fightArena":  ("fightArena",  "FightArenaViewModel.shared.isAvailable"),
    "orders":      ("orders",      "OrdersViewModel.shared.available"),
    "highwayPass": ("highwayPass", "HighwayPassViewModel.shared.available"),
    "liveEvents":  ("liveEvents",  "LiveEventsViewModel.shared.available"),
    "vip":         ("vip",         "VIPViewModel.shared.available"),
}
KAPI_DURUMU = KOK / "CryptoHighway" / "SK" / "Kabuk" / "SKKapiDurumu.swift"
RAY_SATIRI = KOK / "CryptoHighway" / "SK" / "Kabuk" / "SKRaySatiri.swift"
KOK_KATMANI = KOK / "CryptoHighway" / "SK" / "Kabuk" / "SKKokKatmani.swift"
ALT_NAV = KOK / "CryptoHighway" / "SK" / "Kabuk" / "SKAltNavigator.swift"
KABUK_DURUMU = KOK / "CryptoHighway" / "SK" / "Kabuk" / "SKKabukDurumu.swift"
DUNYA_KOKU_SW = KOK / "CryptoHighway" / "SK" / "Kabuk" / "SKDunyaKoku.swift"
# Y12 — dünya rozeti saf kararı (boşluksuz).
ROZET_GOVDESI = ("iftoplanacak>0{returnd==.pro?(toplanacak,.claim):nil}"
                 "iftrainNabiz>0{returnd==.train?(trainNabiz,.notice):nil}"
                 "ifseriRiskte{returnd==.train?(1,.notice):nil}returnnil")

# ── PİL TABLOSU — §0.3 (Fun/Ranked KARAR) + §0.4 h.43 (KARAR 2026-09-21, taslaktaki gibi) ──
PILLER = {
    "terminal": [("fun", "FUN"), ("ranked", "RANKED")],
    "train":    [("lessons", "LESSONS"), ("dojo", "DŌJŌ")],
    "keyboard": [("workshop", "WORKSHOP"), ("legend", "LEGEND")],
    "signal":   [("signals", "SIGNALS"), ("ai", "SK·AI")],
    # Pro PİYASA pili (plan §0.3 KARAR; M1-E · E-2): coin tekrar basışla döner,
    # pil o coinin piyasalarını gösterir — BTC · ETH/PAXG · SOL/KEY. Tablo
    # `SKDunya.proPiyasalari`nden okunur (coin sırasıyla düzleştirilmiş).
    "pro":      [("BTC", "BTC"), ("ETH", "ETH"), ("PAXG", "PAXG"), ("SOL", "SOL"), ("KEY", "KEY")],
}

ASGARI_KAYNAK = 2000


def kodu_ayikla(metin: str) -> str:
    """Yorumları ve dize DIŞI olmayan her şeyi bırakır; `//`yi bir dizenin
    içinde görürse YORUM SAYMAZ (emsalin körlüğü tam oradaydı)."""
    cikti = []
    i, n = 0, len(metin)
    dizede = False
    blok = 0
    while i < n:
        c = metin[i]
        if dizede:
            cikti.append(c)
            if c == "\\" and i + 1 < n:
                cikti.append(metin[i + 1]); i += 2; continue
            if c == '"':
                dizede = False
            i += 1
            continue
        if blok:
            if metin.startswith("/*", i):
                blok += 1; i += 2; continue
            if metin.startswith("*/", i):
                blok -= 1; i += 2; continue
            if c == "\n":
                cikti.append(c)
            i += 1
            continue
        if metin.startswith("//", i):
            while i < n and metin[i] != "\n":
                i += 1
            continue
        if metin.startswith("/*", i):
            blok = 1; i += 2; continue
        if c == '"':
            dizede = True
            cikti.append(c); i += 1; continue
        cikti.append(c); i += 1
    return "".join(cikti)


def sokucu_sinavi() -> str | None:
    """İki yön: körlük (yorumu kod sayma) ve aşırı sökme (kodu yutma)."""
    ornek = (
        'let a = "TERMINAL"\n'
        '// let b = "HAYALET"\n'
        'let c = "https://x/y" // let d = "HAYALET2"\n'
        '/* let e = "HAYALET3" */\n'
        'let f = "SON"\n'
    )
    cikti = kodu_ayikla(ornek)
    for hayalet in ("HAYALET", "HAYALET2", "HAYALET3"):
        if hayalet in cikti:
            return f"körlük — yorumdaki {hayalet} kod sayıldı"
    for gercek in ("TERMINAL", "https://x/y", "SON"):
        if gercek not in cikti:
            return f"aşırı sökme — gerçek içerik yutuldu: {gercek}"
    return None


def liste_oku(kod: str, ad: str) -> list[str] | None:
    """`static let <ad>: [SKCip] = [ … ]` bloğundaki `ad:` değerlerini sırayla."""
    im = re.search(r"static let " + re.escape(ad) + r"\s*:\s*\[SKCip\]\s*=\s*\[", kod)
    if not im:
        return None
    i = im.end() - 1
    derinlik, j = 0, i
    while j < len(kod):
        if kod[j] == "[":
            derinlik += 1
        elif kod[j] == "]":
            derinlik -= 1
            if derinlik == 0:
                break
        j += 1
    govde = kod[i:j]
    return re.findall(r'ad:\s*"([^"]*)"', govde)


def hedef_oku(kod: str, ad: str) -> dict[str, str] | None:
    """`static let <ad>` bloğundaki her çipin `hedef:` ifadesi (boşluksuz)."""
    im = re.search(r"static let " + re.escape(ad) + r"\s*:\s*\[SKCip\]\s*=\s*\[", kod)
    if not im:
        return None
    j = kod.find("\n    ]", im.end())
    govde = kod[im.end():j if j > 0 else len(kod)]
    return {m.group(1): re.sub(r"\s+", "", m.group(2))
            for m in re.finditer(r'ad:\s*"([^"]*)",\s*hedef:\s*(\.[^\n]*?)\),?\s*$', govde, re.M)}


def pil_oku(kod: str) -> dict[str, list[tuple[str, str]]]:
    """`var pil: SKPil` switch'indeki her dalın (anahtar, etiket) çiftleri."""
    im = re.search(r"var pil:\s*SKPil\s*\{", kod)
    if not im:
        return {}
    govde = kod[im.end():]
    son = govde.find("\n    }")
    if son > 0:
        govde = govde[:son]
    bulunan: dict[str, list[tuple[str, str]]] = {}
    dallar = re.split(r"case \.", govde)
    for dal in dallar[1:]:
        ad = dal.split(":", 1)[0].strip()
        ciftler = re.findall(r'anahtar:\s*"([^"]*)",\s*etiket:\s*"([^"]*)"', dal)
        if ciftler:
            bulunan[ad] = ciftler
    # Pro: piyasa pili `static let proPiyasalari` tablosunda (M1-E · E-2).
    pm = re.search(r"static let proPiyasalari[^\n]*=\s*\[(.*?)\n    \]", kod, re.S)
    if pm:
        bulunan["pro"] = re.findall(r'anahtar:\s*"([^"]*)",\s*etiket:\s*"([^"]*)"', pm.group(1))
    return bulunan


# ── Y4 · Y5 · Y6 — davranış yasaları (yapısal) ─────────────────────────────
SK_KABUK = KOK / "CryptoHighway" / "SK" / "Kabuk"
DUNYA_SW = SK_KABUK / "SKDunya.swift"
CRYPTO = KOK / "CryptoHighway" / "View" / "Main" / "Terminal" / "CryptoView.swift"
SIGNAL = KOK / "CryptoHighway" / "View" / "Main" / "Signal" / "Signal.swift"
SWIFT_KOK = KOK / "CryptoHighway"

# Kilitli gövde — `kendiTusu(_:)`. Değişirse bu satır AYNI commit'te değişir.
# sk-gezinme 2026-09-26 (A5 · A6 · A7): her dalda kapsül sıfırlanır; dünya
# değişiminden 0,4 sn içindeki basış yalnız tepeye; Pro iki aşama (tepede
# değilse yalnız kaydır, tepedeyse coin döngüsü). DEBUG `#if` blokları
# `kodu_ayikla` ile düşer, gövdede görünmez.
KENDI_TUSU_GOVDESI = (
    "if!router.activePathFor(d.yigin).isEmpty{router.popToRoot()return}"
    # I4-K2: dünya İÇİNDE açık çip de birinci kademe (M0 `tabPress`).
    "ifdurum.acikCipiKapat(d){NavigatorKuculmesi.skKabuk.sifirla()return}"
    "NavigatorKuculmesi.skKabuk.sifirla()"
    "letsimdi=Date()"
    "Self.ciftProbu(d,simdi:simdi,degisim:sonDunyaDegisimi)"
    "ifSelf.ciftDokunus(simdi:simdi,degisim:sonDunyaDegisimi){"
    "tepeye[d,default:0]+=1"
    "Self.tekrarBasisProbu(d,kademe:\"ciftDokunusTepeye\",sayac:tekrarBasis[d,default:0],frenlendi:false)"
    "return}"
    "ifSelf.tusKademesi(ofset:SKUstKayma.icin(d).ofset)==.tepeye{"
    "tepeye[d,default:0]+=1"
    "ifd.kendiTusu==.coinDongusu{router.proScrollToTopCounter+=1}"
    "Self.tekrarBasisProbu(d,kademe:\"tepeye\",sayac:tekrarBasis[d,default:0],frenlendi:false)"
    "return}"
    "switchd.kendiTusu{"
    "case.coinDongusu:router.proScrollToTopCounter+=1router.proCoinCycleCounter+=1"
    "case.tepeYenile:"
    "guardSelf.frenGecer(simdi:simdi,son:sonTekrarBasis[d])else{"
    "Self.tekrarBasisProbu(d,kademe:\"tepeYenile\",sayac:tekrarBasis[d,default:0],frenlendi:true)return}"
    "sonTekrarBasis[d]=simdihapticFeedback()tekrarBasis[d,default:0]+=1}"
    "Self.tekrarBasisProbu(d,kademe:\"\\(d.kendiTusu)\",sayac:tekrarBasis[d,default:0],frenlendi:false)"
)
# Y4g — çift dokunuş penceresi ve Pro'nun iki aşaması (saf kararlar, A5 · A7).
CIFT_PENCERE = "staticletciftDokunusPenceresi:TimeInterval=0.4"
CIFT_GOVDESI = "guardletdegisimelse{returnfalse}returnsimdi.timeIntervalSince(degisim)<ciftDokunusPenceresi"
KADEME_GOVDESI = "ofset>SKUstKayma.tepePayi?.tepeye:.ikinciKademe"
TEPE_PAYI = "staticlettepePayi:CGFloat=24"
# Y4f — fren (Reader 2026-09-24): süre ve saf karar birebir.
FREN_SURESI = "staticlettekrarBasisFreni:TimeInterval=0.5"
FREN_GOVDESI = "guardletsonelse{returntrue}returnsimdi.timeIntervalSince(son)>=tekrarBasisFreni"
# Y5a — `cekmeceAcik`in izinli beş yeri (boşluksuz).
CEKMECE_IZINLI = (
    "@StateprivatevarcekmeceAcik=false",
    ".environment(\\.skCekmeceAc,{cekmeceAcik=true})",
    "SKCekmece(acik:$cekmeceAcik)",
    ".skKareProbu(cekmece:$cekmeceAcik)",
    ".skKokKatmani(cekmeceAcik:$cekmeceAcik)",
)
# Y5b — `skCekmeceAc` adının izinli üç yeri (dosya, boşluksuz parça).
ACICI_IZINLI = (
    ("SKRaySatiri.swift", "varskCekmeceAc:()->Void{"),
    ("SKKokKabuk.swift", ".environment(\\.skCekmeceAc,{cekmeceAcik=true})"),
    ("SKUstBar.swift", "@Environment(\\.skCekmeceAc)privatevarcekmeceAc"),
)
OLU_DAL = ("iffalse", "false&&", "&&false")


def bosluksuz(s: str) -> str:
    return re.sub(r"\s+", "", s)


def blok(metin: str, bas: str) -> str | None:
    """`bas` ile başlayan ilk yerden sonraki `{`in dengeli İÇİ (boşluksuz metinde)."""
    i = metin.find(bas)
    if i < 0:
        return None
    j = metin.find("{", i + len(bas) - 1)
    if j < 0:
        return None
    d = 0
    for k in range(j, len(metin)):
        if metin[k] == "{":
            d += 1
        elif metin[k] == "}":
            d -= 1
            if d == 0:
                return metin[j + 1:k]
    return None


def oku(p: Path) -> str | None:
    return bosluksuz(kodu_ayikla(p.read_text(encoding="utf-8"))) if p.exists() else None


def davranis_yasalari() -> list[str]:
    h: list[str] = []
    kk, ub, dn, cr, sg = (oku(KOK_KABUK), oku(UST_BAR), oku(DUNYA_SW),
                          oku(CRYPTO), oku(SIGNAL))
    for ad, m in (("SKKokKabuk", kk), ("SKUstBar", ub), ("SKDunya", dn),
                  ("CryptoView", cr), ("Signal", sg)):
        if m is None:
            h.append(f"Y4-Y6 · `{ad}.swift` YOK (vakum)")
    if h:
        return h

    # ── Y4a · setter → kendiTusu, tek çağrı ─────────────────────────────
    setter = blok(kk, "guardyeni!=dunyaelse{")
    if setter != "kendiTusu(yeni);return":
        h.append(f"Y4a · sekme bağlamasının tekrar-basış dalı `kendiTusu(yeni); return` "
                 f"değil: `{setter}`")
    kk_ham = kodu_ayikla(KOK_KABUK.read_text(encoding="utf-8"))
    cagri = len(re.findall(r"(?<![\w.])kendiTusu\(", kk_ham)) \
        - len(re.findall(r"\bfunc\s+kendiTusu\(", kk_ham))
    if cagri != 1:
        h.append(f"Y4a · `kendiTusu(` {cagri} yerden çağrılıyor — tek yer: sekme bağlaması")

    # ── Y4b · kilitli gövde ─────────────────────────────────────────────
    g = blok(kk, "privatefunckendiTusu(_d:SKDunya){")
    if g is None:
        h.append("Y4b · `SKKokKabuk.kendiTusu(_:)` kaynakta YOK (vakum)")
    elif g != KENDI_TUSU_GOVDESI:
        h.append("Y4b · `kendiTusu(_:)` gövdesi kilitli gövdeden farklı "
                 "(tekrar basış çekmece açmaz · Pro iki sayaç · ötekiler sayaç):\n"
                 f"        kilit: {KENDI_TUSU_GOVDESI}\n        kod  : {g}")

    # ── Y4f · fren ──────────────────────────────────────────────────────
    if kk.count(FREN_SURESI) != 1:
        h.append("Y4f · tekrar basış freni 0,5 sn değil (`tekrarBasisFreni`)")
    fg = blok(kk, "staticfuncfrenGecer(simdi:Date,son:Date?)->Bool{")
    if fg != FREN_GOVDESI:
        h.append(f"Y4f · `frenGecer` kilitli karardan farklı: `{fg}`")

    # ── Y4g · çift dokunuş penceresi + Pro iki aşama (saf) ──────────────
    if kk.count(CIFT_PENCERE) != 1:
        h.append("Y4g · çift dokunuş penceresi 0,4 sn değil (`ciftDokunusPenceresi`)")
    cg = blok(kk, "staticfuncciftDokunus(simdi:Date,degisim:Date?)->Bool{")
    if cg != CIFT_GOVDESI:
        h.append(f"Y4g · `ciftDokunus` kilitli karardan farklı: `{cg}`")
    pk = blok(kk, "staticfunctusKademesi(ofset:CGFloat)->SKTusKademesi{")
    if pk != KADEME_GOVDESI:
        h.append(f"Y4g · `tusKademesi` kilitli karardan farklı: `{pk}`")
    kabuk_sw = oku(SK_KABUK / "SKKabuk.swift") or ""
    if len(re.findall(re.escape(TEPE_PAYI) + r"(?![0-9.])", kabuk_sw)) != 1:
        h.append("Y4g · `SKUstKayma.tepePayi` 24 değil")
    # setter: dünya değişiminde tepeye kanalı + değişim zamanı (N3)
    setter_tam = blok(kk, "Binding(get:{dunya},set:")
    if setter_tam is None or "tepeye[yeni,default:0]+=1" not in setter_tam \
            or "sonDunyaDegisimi=Date()" not in setter_tam:
        h.append("N3 · `secim` setter'ı dünya girişinde `tepeye` kanalını yayınlamıyor "
                 "ya da değişim zamanını yazmıyor")
    if "lettepe:Int" not in kk or ".environment(\\.skTepeye,tepe)" not in kk \
            or "SKDunyaSekmesi(dunya:d,tekrar:tekrarBasis[d,default:0],tepe:tepeye[d,default:0])" not in kk:
        h.append("N3 · `tepeye` kanalı o dünyanın yığınına inmiyor")
    # dinleyenler
    ct = blok(cr, ".onChange(of:skTepeye){")
    if ct is None or "proxy.scrollTo(Self.sayfaTepesi,anchor:.top)" not in ct \
            or "disablesAnimations=true" not in ct:
        h.append("N3 · `CryptoView` `skTepeye`yi dinlemiyor ya da animasyonsuz gerçek tepeye kaymıyor")
    for yasak in ("handleRefresh", "proCoinCycleCounter", "marketVM.start"):
        if ct is not None and yasak in ct:
            h.append(f"N3 · `CryptoView` tepeye kanalında `{yasak}` — kanal yenilemesizdir")
    st = blok(sg, ".onChange(of:tepeye){")
    if st is None or "proxy.scrollTo(Self.tepeCapasi,anchor:.top)" not in st \
            or "disablesAnimations=true" not in st:
        h.append("N3 · `Signal` `skTepeye`yi dinlemiyor ya da animasyonsuz tepeye kaymıyor")
    if st is not None and "refreshView" in st:
        h.append("N3 · `Signal` tepeye kanalında yeniliyor — kanal yenilemesizdir")
    if "@Environment(\\.skTepeye)privatevartepeye" not in sg:
        h.append("N3 · `Signal` `skTepeye`yi okumuyor")

    # ── N2 · Pro'nun gerçek tepe işareti ScrollView'un İLK çocuğu ───────
    cr_ham = kodu_ayikla(CRYPTO.read_text(encoding="utf-8"))
    m_sv = re.search(r"ScrollViewReader\s*\{\s*proxy\s+in\s*ScrollView\(showsIndicators:\s*false\)\s*\{\s*(\S[^\n]*)", cr_ham)
    if not m_sv:
        h.append("N2 · `CryptoView` ScrollView gövdesi dilimlenemedi (vakum)")
    elif "Color.clear.frame(height: 1).id(Self.sayfaTepesi)" not in m_sv.group(1):
        h.append(f"N2 · `sayfaTepesi` ScrollView'un ilk çocuğu değil: `{m_sv.group(1)[:60]}`")
    if 'staticletsayfaTepesi="pro.sayfaTepesi"' not in cr:
        h.append("N2 · `CryptoView.sayfaTepesi` yok")

    # ── N4 · SK kökü bayrağı ─────────────────────────────────────────────
    dk = oku(SK_KABUK / "SKDunyaKoku.swift") or ""
    if ".environment(\\.skKabukIcinde,true)" not in dk:
        h.append("N4 · `SKDunyaKoku` `skKabukIcinde` bayrağını yazmıyor")
    mt = oku(KOK / "CryptoHighway" / "View" / "MainTabView.swift") or ""
    if "skKabukIcinde" in mt:
        h.append("N4 · `MainTabView` `skKabukIcinde` içeriyor — Classic bu bayrağı bilmez")
    for ad, m in (("CryptoView", cr), ("LFAPlayView", oku(KOK / "CryptoHighway" / "View" / "Main" / "Game" / "LFAPlayView.swift") or "")):
        if "@Environment(\\.skKabukIcinde)privatevarskKabukIcinde" not in m or "if!skKabukIcinde{HeaderView(" not in m:
            h.append(f"N4 · `{ad}` kökte `HeaderView`ı `skKabukIcinde` ile kapılamıyor")
    ubh = oku(UST_BAR) or ""
    if ubh.count("canlilikNoktasi") < 2:
        h.append("N4 · `SKUstBar` canlılık noktasını taşımıyor (eksiltme)")
    if "CoachmarkReplayButton" in ubh:
        h.append("N4 · tur ⓘ üst çubukta — GUIDE çipini silinmenin altına iter (orkestra 2026-09-26: çekmecede)")
    ck = oku(SK_KABUK / "SKCekmece.swift") or ""
    if ck.count("turSatiri(") < 2 or "coachmark.start(ekran)" not in ck \
            or 'AppLocale.t("sk.cekmece.replay.tour"' not in ck:
        h.append("N4 · çekmecede REPLAY TOUR satırı yok ya da turu başlatmıyor (eksiltme)")

    # ── Y4c · tablo birebir ─────────────────────────────────────────────
    tb = blok(dn, "varkendiTusu:SKKendiTusu{")
    if tb != "self==.pro?.coinDongusu:.tepeYenile":
        h.append(f"Y4c · `SKDunya.kendiTusu` birebir `self == .pro ? .coinDongusu : "
                 f".tepeYenile` değil: `{tb}`")

    # ── Y4d · Pro yönü ve sırası ────────────────────────────────────────
    dg = blok(cr, ".onChange(of:router.proCoinCycleCounter){")
    if dg is None or 'letcoins=["BTC","ETH","SOL"]' not in dg \
            or "letnext=coins[(idx+1)%coins.count]" not in dg or "selectedCoin=next" not in dg:
        h.append("Y4d · Pro döngüsü BTC→ETH→SOL değil (sıra, yön ya da atama kayıp) — "
                 "`CryptoView` `proCoinCycleCounter` dinleyicisi")
    tp = blok(cr, ".onChange(of:router.proScrollToTopCounter){")
    if tp is None or "proxy.scrollTo(Self.sayfaTepesi,anchor:.top)" not in tp:
        h.append("Y4d · Pro'nun tepe dinleyicisi GERÇEK tepeye (`sayfaTepesi`) kaymıyor (A2)")

    # ── Y4e · sayaç doğru yığına ────────────────────────────────────────
    if "SKDunyaSekmesi(dunya:d,tekrar:tekrarBasis[d,default:0],tepe:tepeye[d,default:0])" not in kk:
        h.append("Y4e · sekme o dünyanın sayacını almıyor "
                 "(`SKDunyaSekmesi(dunya: d, tekrar: tekrarBasis[d, default: 0], tepe: tepeye[d, default: 0])`)")
    if "lettekrar:Int" not in kk or ".environment(\\.skTekrarBasis,tekrar)" not in kk:
        h.append("Y4e · sayaç yığına inmiyor (`.environment(\\.skTekrarBasis, tekrar)`)")

    # ── Y5a · cekmeceAcik yalnız izinli yerlerde ────────────────────────
    kalan = kk
    for parca in CEKMECE_IZINLI:
        n = kalan.count(parca)
        if n != 1:
            h.append(f"Y5a · `{parca}` {n} kez (beklenen 1) — çekmece ağacı/açıcısı bozuldu")
        kalan = kalan.replace(parca, "", 1)
    fazla = len(re.findall(r"cekmeceAcik", kalan))
    if fazla:
        h.append(f"Y5a · `cekmeceAcik` izinli beş yerin DIŞINDA {fazla} kez geçiyor — "
                 "çekmece yalnız üst çubuktan açılır (Reader 2026-09-23)")

    # ── Y5b · skCekmeceAc yalnız üç yerde; ☰ düğmesi basılabilir ────────
    sayim = 0
    for f in SWIFT_KOK.rglob("*.swift"):
        if "/.claude/" in str(f):
            continue
        m = f.read_text(encoding="utf-8", errors="ignore")
        if "skCekmeceAc" not in m:
            continue
        b = bosluksuz(kodu_ayikla(m))
        n = len(re.findall(r"skCekmeceAc(?!Key)", b))
        izin = [pc for (ad, pc) in ACICI_IZINLI if ad == f.name]
        tutan = sum(b.count(pc) for pc in izin)
        if n != tutan:
            h.append(f"Y5b · `skCekmeceAc` izinsiz yerde: {f.relative_to(KOK)} "
                     f"({n} geçiş, {tutan} izinli)")
        sayim += tutan
    if sayim != 3:
        h.append(f"Y5b · `skCekmeceAc` izinli üç yerin {sayim}'ünde — açıcı zinciri kırık")
    ub_ham = kodu_ayikla(UST_BAR.read_text(encoding="utf-8"))
    if len(re.findall(r"\bcekmeceAc\b", ub_ham)) != 2:
        h.append("Y5b · `SKUstBar`da `cekmeceAc` bir okuma + bir çağrı değil")
    dugme = re.search(r'Button\{hapticFeedback\(\)cekmeceAc\(\)\}label:\{Image\(systemName:"line\.3\.horizontal"\)', ub)
    if not dugme:
        h.append("Y5b · ☰ düğmesi `cekmeceAc()`ı çağırmıyor — çekmece üst çubuktan AÇILAMAZ")
    else:
        zincir = ub[dugme.end(): ub.find("Button{", dugme.end())]
        for yasak in (".disabled(", ".allowsHitTesting(false)", ".hidden()"):
            if yasak in zincir:
                h.append(f"Y5b · ☰ düğmesi `{yasak}` taşıyor — çekmece üst çubuktan AÇILAMAZ")

    # ── Y6 · sayaçtan dinleyiciye akış ──────────────────────────────────
    # Köprü KÖKTE tek yerde (DENETIM-M1B #47, M1-E · E-2): beş dünyanın
    # sayacının toplamını alır; çubuk köprü taşımaz.
    if "lettekrarBasis:Int" not in ub or ".modifier(SKUstBarKoprusu(" in ub \
            or ".modifier(SKUstBarKoprusu(tekrarBasis:tekrarBasis.values.reduce(0,+)))" not in kk:
        h.append("Y6 · üst çubuk köprüsü kökte tek yerde değil ya da sayacı almıyor (#47)")
    uo = blok(ub, ".onChange(of:tekrarBasis){")
    for c in ("userVM.getUserWallet(forceRefresh:true)", "userVM.getUnreadNotificationCount()",
              "signalVM.fetchSignalProgress()"):
        if uo is None or c not in uo:
            h.append(f"Y6 · üst çubuk tekrar basışta `{c}` yapmıyor")
    if "@Environment(\\.skTekrarBasis)privatevartekrarBasis" not in sg \
            or ".id(Self.tepeCapasi)" not in sg or "ScrollViewReader{proxyin" not in sg:
        h.append("Y6 · `Signal` sayacı okumuyor ya da tepe çapası/okuyucusu yok")
    so = blok(sg, ".onChange(of:tekrarBasis){")
    if so is None or "proxy.scrollTo(Self.tepeCapasi,anchor:.top)" not in so \
            or "refreshView(ustBarTazeler:true)" not in so:
        h.append("Y6 · `Signal` tekrar basışta tepeye kaymıyor ya da "
                 "`refreshView(ustBarTazeler: true)` yapmıyor")
    # Y6 · çift istek yok (Reader 2026-09-24): tekrar basışta cüzdan ve
    # `/intel/progress` YALNIZ üst çubuktan; aşağı çekip yenileme hepsini ister.
    if so is not None and ("fetchSignalProgress" in so or "getUserWallet" in so
                           or "refreshView()" in so):
        h.append("Y6 · `Signal` tekrar basışta cüzdanı/seriyi İKİNCİ kez istiyor "
                 "(üst çubuk zaten istiyor)")
    rv = blok(sg, "privatefuncrefreshView(ustBarTazeler:Bool=false){")
    if rv is None or "if!ustBarTazeler{signalVM.fetchSignalProgress()}" not in rv \
            or "if!ustBarTazeler{userVM.getUserWallet(forceRefresh:true)}" not in rv \
            or rv.count("fetchSignalProgress") != 1 or rv.count("getUserWallet") != 1:
        h.append("Y6 · `Signal.refreshView` cüzdanı/seriyi `ustBarTazeler` ile "
                 "koşullamıyor — tek basış çift `/intel/progress` doğurur")
    if "SignalYenileme(acik:!gomulu,eylem:{refreshView()})" not in sg:
        h.append("Y6 · aşağı çekip yenileme tam `refreshView()` çağırmıyor")

    for ad, m in (("SKKokKabuk", kk), ("SKUstBar", ub), ("SKDunya", dn), ("Signal", sg)):
        for o in OLU_DAL:
            if o in m:
                h.append(f"Y6 · `{ad}.swift` ölü dal taşıyor (`{o}`)")
    return h


def kabuk2_yasalari(kod: str, hata: list[str]) -> tuple[int, int]:
    """Y9–Y13 (I4-K2). `kod` = yorumu sökülmüş `SKDunya.swift`."""
    # ── Y9 · kabuk 2 varışı ─────────────────────────────────────────────
    k2 = 0
    for ray, tablo in KABUK2_VARISLARI.items():
        hedefler = hedef_oku(kod, ray) or {}
        for cip, beklenen in tablo.items():
            k2 += 1
            bulunan = hedefler.get(cip)
            if bulunan != beklenen:
                hata.append(f"Y9 · `{ray}` › {cip} varışı `{bulunan}` — kabuk 2 sözleşmesi `{beklenen}`")
    if k2 != 5:
        hata.append(f"Y9 · VAKUM — kabuk 2 varış tablosu {k2} çip (5 beklenir)")

    dn = bosluksuz(kod)
    kd, rs, kt, an, kb, dk = (oku(KAPI_DURUMU), oku(RAY_SATIRI), oku(KOK_KATMANI),
                              oku(ALT_NAV), oku(KABUK_DURUMU), oku(DUNYA_KOKU_SW))
    for ad, m in (("SKKapiDurumu", kd), ("SKRaySatiri", rs), ("SKKokKatmani", kt),
                  ("SKAltNavigator", an), ("SKKabukDurumu", kb), ("SKDunyaKoku", dk)):
        if m is None:
            hata.append(f"Y10-Y13 · `{ad}.swift` YOK (vakum)")
    if None in (kd, rs, kt, an, kb, dk):
        return k2, 0

    # ── Y10 · sunucu kapısı ─────────────────────────────────────────────
    eslem = blok(dn, "staticfunckapi(_yol:SKYol)->SKCipKapisi?{") or ""
    olc = blok(kd, "staticfuncolc()->Set<SKCipKapisi>{") or ""
    pro = hedef_oku(kod, "rayPro") or {}
    kapi = 0
    for k, (yol, kaynak) in KAPILAR.items():
        kapi += 1
        if f"case.{yol}:return.{k}" not in eslem:
            hata.append(f"Y10 · `SKCipKapisi.kapi` `.{yol}` yolunu `.{k}` kapısına bağlamıyor")
        if f"if!{kaynak}{{k.insert(.{k})}}" not in olc:
            hata.append(f"Y10 · `SKKapiDurumu.olc` `.{k}` kapısını 1.3 kaynağından (`{kaynak}`) ölçmüyor")
        if f".yol(.{yol})" not in pro.values():
            hata.append(f"Y10 · Pro rayında `.yol(.{yol})` yok — kapı boşa bağlı")
    if not eslem or not olc:
        hata.append("Y10 · VAKUM — kapı eşlemesi ya da ölçümü kaynakta yok")
    for parca, ne in (("letkapali=kapilar.kapali(cip.hedef)", "kapalı çipi ölçmüyor"),
                      ("ifkapali{kapaliSoyle(cip)}else{hapticFeedback(style:.light)cipGit(cip)}",
                       "kapalı çipte ekranı açıyor ya da nedenini söylemiyor"),
                      ('"message":SKKabukMetin.t("kabuk.kapi.ipucu")', "kapalı çipin nedeni tosta yazılmıyor")):
        if parca not in rs:
            hata.append(f"Y10 · ray satırı {ne} (`{parca}` yok)")
    if "SKKapiDurumu.ortak.tazele()" not in kt:
        hata.append("Y10 · kök belirişi kapı kaynaklarını tazelemiyor (kapılar hep kapalı kalır)")

    # ── Y11 · Train varsayılanı ─────────────────────────────────────────
    if 'bilgiKimligi:"pill.mid",acikVarsayilan:"dojo")' not in dn:
        hata.append("Y11 · Train pilinin varsayılanı DŌJŌ değil (KARAR 16, I4-K2)")
    if "varvarsayilan:String{acikVarsayilan??secenekler[0].anahtar}" not in dn:
        hata.append("Y11 · `SKPil.varsayilan` açık varsayılanı okumuyor")
    if "returndunya.pil.varsayilan" not in kb:
        hata.append("Y11 · açılış pil değeri `dunya.pil.varsayilan`dan doğmuyor")

    # ── Y12 · dünya rozeti ──────────────────────────────────────────────
    rg = blok(an, "staticfuncrozet(_d:SKDunya,toplanacak:Int,seriRiskte:Bool,trainNabiz:Int=0)->(sayi:Int,tur:PulseMark.Kind)?{")
    if rg != ROZET_GOVDESI:
        hata.append(f"Y12 · dünya rozeti kararı kilitten farklı (tek rozet · claim → Pro · Train nabzı → Train · seri → Train):\n"
                    f"        kilit: {ROZET_GOVDESI}\n        kod  : {rg}")
    if "PulseMark(count:r.sayi,kind:r.tur)" not in an:
        hata.append("Y12 · kapsül ikonunda rozet çizilmiyor (`PulseMark` yok)")
    if "DayClock.utcDayDifference(" not in (blok(an, "staticfuncseriRiskte(ts:Double,seri:Int)->Bool{") or ""):
        hata.append("Y12 · seri riski sunucu gününden (DayClock) okunmuyor")

    # ── Y13 · Signal pozisyonu → Terminal ───────────────────────────────
    if "Signal(onOpenMarket:{SKKabukDurumu.ortak.dunyaKokuneGit(.terminal,pil:nil,router:router)})" not in dk:
        hata.append("Y13 · Signal kökünde pozisyon dokunuşu Terminal dünyasına gitmiyor")
    if "navigateToTerminal(.signal)" in dk:
        hata.append("Y13 · Signal kökü yine `navigateToTerminal(.signal)` çağırıyor (ölü dokunuş)")
    return k2, kapi


def main() -> int:
    sinav = sokucu_sinavi()
    if sinav:
        print(f"🔴 VAKUM — sökücü kendi sınavını geçemedi: {sinav}")
        return 1

    if not KAYNAK.exists():
        print(f"🔴 KAYNAK YOK: {KAYNAK.relative_to(KOK)}")
        return 1

    kod = kodu_ayikla(KAYNAK.read_text(encoding="utf-8"))
    if len(kod) < ASGARI_KAYNAK:
        print(f"🔴 VAKUM — sökülmüş kaynak {len(kod)} karakter "
              f"(< {ASGARI_KAYNAK}); tarama boşa koştu")
        return 1

    hata = []

    # ── Y1 · RAY ─────────────────────────────────────────────────────────
    toplam_cip = 0
    for ad, beklenen in RAYLAR.items():
        bulunan = liste_oku(kod, ad)
        if bulunan is None:
            hata.append(f"Y1 · `{ad}` listesi kaynakta YOK")
            continue
        toplam_cip += len(bulunan)
        if bulunan != beklenen:
            hata.append(f"Y1 · `{ad}` planın rayı değil:\n"
                        f"        plan : {beklenen}\n"
                        f"        kod  : {bulunan}")

    # ── Y2 · PİL ─────────────────────────────────────────────────────────
    piller = pil_oku(kod)
    for dunya, beklenen in PILLER.items():
        bulunan = piller.get(dunya)
        if bulunan is None:
            hata.append(f"Y2 · `{dunya}` pili kaynakta YOK")
        elif bulunan != beklenen:
            hata.append(f"Y2 · `{dunya}` pili tabloyla aynı değil:\n"
                        f"        tablo: {beklenen}\n"
                        f"        kod  : {bulunan}")

    # ── Y3 · TUŞ ─────────────────────────────────────────────────────────
    im = re.search(r"var kendiTusu:\s*SKKendiTusu\s*\{(.*?)\n    \}", kod, re.S)
    if not im:
        hata.append("Y3 · `kendiTusu` kaynakta YOK")
    else:
        govde = im.group(1)
        if ".pro" not in govde or "coinDongusu" not in govde or "tepeYenile" not in govde:
            hata.append("Y3 · kendi tuşu sözleşmesi eksik "
                        "(Pro → coinDongusu, ötekiler → tepeYenile)")
        if "cekmece" in govde:
            hata.append("Y3 · kendi tuşu ÇEKMECE açıyor — Reader KARARI "
                        "2026-09-23: alt navigatörün hiçbir tuşu çekmece açmaz")
    ie = re.search(r"enum SKKendiTusu\s*\{(.*?)\n\}", kod, re.S)
    if not ie:
        hata.append("Y3 · `enum SKKendiTusu` kaynakta YOK")
    else:
        vakalar = re.findall(r"\bcase\s+(\w+)", ie.group(1))
        if sorted(vakalar) != ["coinDongusu", "tepeYenile"]:
            hata.append(f"Y3 · `SKKendiTusu` vakaları {vakalar} — beklenen "
                        "yalnız [tepeYenile, coinDongusu]")

    # ── Y7 · M3 VARIŞI ───────────────────────────────────────────────────
    m3_sayisi = 0
    for ray, tablo in M3_VARISLARI.items():
        hedefler = hedef_oku(kod, ray) or {}
        for cip, beklenen in tablo.items():
            m3_sayisi += 1
            bulunan = hedefler.get(cip)
            if bulunan != beklenen:
                hata.append(f"Y7 · `{ray}` › {cip} varışı `{bulunan}` — M3 sözleşmesi `{beklenen}`")
    if m3_sayisi != 7:
        hata.append(f"Y7 · VAKUM — M3 varış tablosu {m3_sayisi} çip (7 beklenir)")
    m2_sayisi = 0
    for ray, tablo in M2_VARISLARI.items():
        hedefler = hedef_oku(kod, ray) or {}
        for cip, beklenen in tablo.items():
            m2_sayisi += 1
            bulunan = hedefler.get(cip)
            if bulunan != beklenen:
                hata.append(f"Y7b · `{ray}` › {cip} varışı `{bulunan}` — M2 sözleşmesi `{beklenen}`")
    if m2_sayisi != 2:
        hata.append(f"Y7b · VAKUM — M2 varış tablosu {m2_sayisi} çip (2 beklenir)")

    # ── Y8 · M4 VARIŞI ───────────────────────────────────────────────────
    m4_sayisi = 0
    for ray, tablo in M4_VARISLARI.items():
        hedefler = hedef_oku(kod, ray) or {}
        for cip, beklenen in tablo.items():
            m4_sayisi += 1
            bulunan = hedefler.get(cip)
            if bulunan != beklenen:
                hata.append(f"Y8 · `{ray}` › {cip} varışı `{bulunan}` — M4 sözleşmesi `{beklenen}`")
    if m4_sayisi != 4:
        hata.append(f"Y8 · VAKUM — M4 varış tablosu {m4_sayisi} çip (4 beklenir)")

    # ── Y14 · TRAIN VARIŞI ───────────────────────────────────────────────
    train_sayisi = 0
    for ray, tablo in TRAIN_VARISLARI.items():
        hedefler = hedef_oku(kod, ray) or {}
        for cip, beklenen in tablo.items():
            train_sayisi += 1
            bulunan = hedefler.get(cip)
            if bulunan != beklenen:
                hata.append(f"Y14 · `{ray}` › {cip} varışı `{bulunan}` — Train sözleşmesi `{beklenen}`")
    if train_sayisi != 4:
        hata.append(f"Y14 · VAKUM — Train varış tablosu {train_sayisi} çip (4 beklenir)")

    hata.extend(davranis_yasalari())
    k2_sayisi, kapi_sayisi = kabuk2_yasalari(kod, hata)

    if hata:
        print("🔴 SK KABUK SÖZLEŞMESİ — kod plan §0.3 ile aynı şeyi söylemiyor:")
        for h in hata:
            print(f"   ✕ {h}")
        return 1

    print(f"✅ SK KABUK SÖZLEŞMESİ: 9 ray · {toplam_cip} çip · "
          f"{len(PILLER)} pil · kendi tuşu Y4 (yapı kilidi · her dünya iki aşama, Pro BTC→ETH→SOL · çift dokunuş 0,4 sn Y4g) · "
          f"çekmece yalnız ☰ Y5 · sayaç→dinleyici Y6 · M3 varışı Y7 ({m3_sayisi} çip) · M2 varışı Y7b ({m2_sayisi} çip) · M4 varışı Y8 ({m4_sayisi} çip) · Train varışı Y14 ({train_sayisi} çip) · kabuk 2 varışı Y9 ({k2_sayisi} çip) · sunucu kapısı Y10 ({kapi_sayisi}) · Train DŌJŌ Y11 · dünya rozeti Y12 · Signal pozisyonu Y13 · gerçek tepe N2 · tepeye kanalı N3 · kök bayrağı N4 — "
          f"hepsi plan §0.3 ile birebir")
    print("   ⓘ h.43 KAPANDI (2026-09-21, taslaktaki gibi): tablo ile `SKDunya.pil`")
    print("     BİRLİKTE değişir; tek başına değişirse nöbet kırmızı yanar.")
    print("   ⚠ KAPSAM: bu nöbet LİSTE ve KAYNAK YAPISI ölçer (Y1–Y6), çalışan")
    print("     uygulamayı ölçmez. Bir çipin gittiği yer `SKYol`un, tekrar basışın")
    print("     ekrandaki sonucu karne karesinin işidir (`karne/tekrar-basis/`).")
    return 0


sys.exit(main())

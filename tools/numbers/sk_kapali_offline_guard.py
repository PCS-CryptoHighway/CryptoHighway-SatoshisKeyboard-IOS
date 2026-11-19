"""
SK KAPALI ≠ OFFLINE NÖBETİ (2026-10-12, Blok 208 · hesap ayrımı Blok 210)

TF-203 karesi: `/sk/events` 404 (`SK_EVENTS_ENABLED` kapalı) iken ekran
"OFFLINE · NOT CONNECTED" diyordu. Sunucu cevap vermişti; özellik kapalıydı.
Aynı rol: Arcade salonu, MergeFall, BtcFall bitiş satırı, Manipulation board
kartı, Kaynak İzi ve Fight Arena'nın Kata merdiveni (`available:false` →
sonsuz iskelet). Doğru söz onaylı `sk.m3.durum.kapali` ("CLOSED RIGHT NOW" ·
"ŞU AN KAPALI", KARAR 167 · Onay 231); LFK `kapali` emsali.

  O1 · OFFLINE metnini basan her satır (`SKM3KokDurumu.offline.metin` ya da
       `"sk.m3.durum.offline"`) ya aynı satırda kapalı ayrımını taşır
       (`kapali ?` / `== .modulKapali ?` / `durum.satir ??`), ya bağlantı
       düşüşünün `case` satırıdır (`.offline` · `.ulasilamadi`), ya da
       aşağıdaki gerekçeli İZİN listesindedir. Blok 210: `.hesapGerekli`
       artık bu listede DEĞİL (hesap isteyen cevap OFFLINE değildir). Hesap
       ayrımı (`hesap ?` / `== .hesapGerekli ?`) satırda sayılır ve
       raporlanır, ama TEK BAŞINA O1'i geçirmez: kapalı ayrımını düşüren bir
       satır (`hesap ? … : offline`) 404'ü yine OFFLINE basar — o yüzden
       yalnız hesap ayrımlı satır ancak kapalı dalı üstte ayrıca çizilmişse
       ve İZİN'de gerekçesiyle yazılıysa geçer (Fight Arena).
  O2 · `.modulKapali` OFFLINE'a eşlenmez (aynı satırda `case .modulKapali`
       ve OFFLINE anahtarı/metni).
  O3 · çapalar: yedi yüzeyin 404 → kapalı yolu ve Blok 210'un hesap yolu
       (ortak sınıflama 401 → `.hesap`, Train, Events/Arcade/LFK/LSA/Arena
       kökleri, MergeFall/BtcFall satırları, Piyasa, Kasa, BOARDS, Streak,
       Uyanış Arcade, Fight Arena) kodda durur.
  O4 · 404'ü yutan `try?` okumaları geri gelmez (board, kaynak izi,
       MergeFall, Uyanış Arcade tur kapısı).
  O5 · hesap isteyen cevap (`(401` · `case … 401` · `status == 401` ·
       `"ACCOUNT_REQUIRED"` · `"ACCOUNT_LINK_REQUIRED"`) aynı satırda
       `.modulKapali`/`.kapali`/`.offline`/`.ulasilamadi` döndürmez.
       Joker satırı (`(403, _)` / `(409, _)` → kapalı/offline, BtcFall)
       ancak üstündeki 15 satırda 401 + ACCOUNT_REQUIRED +
       ACCOUNT_LINK_REQUIRED → `.hesapGerekli` satırı varsa geçer.
  O6 · deseninde `.hesapGerekli` / `.hesap` taşıyan her `case` satırı (gövdesi
       boşsa bir sonraki satır) OFFLINE ya da kapalı sözü/hâli döndürmez
       (`SKM3KokDurumu.offline|kapali.metin` · `"….kapali|offline|cevrimdisi"`
       anahtarı · `return .offline|.kapali|.modulKapali|.ulasilamadi`).
  O7 · ölü `offlineMi` (401'i OFFLINE sayan eski köprü) geri gelmez.
  O8 · (Blok 211) hesap dalının metni onaylı hesap cümlesidir: `case
       .hesapGerekli: return "<anahtar>"` ya `sk.paket.hata.hesap` /
       `sk.ors.durum.hesap` döndürür ya da aynı dosyada `self == .hesapGerekli
       ? SKM3KokDurumu.hesap.metin` geçersiz kılması vardır («Sign in to trade.»
       · «Create the account before playing» oyuncuya çıkmaz).
  O9 · (Blok 211) LFK/LSA/Arena eylem satırı hata metnini `…Metin.t(x.metinAnahtari)`
       ile değil `x.metin` ile okur (hesap geçersiz kılması atlanmasın).
  Blok 211 ayrıca: Uyanış Strike ve Cüzdan kapısı `try?` ile durum yutmaz (O4),
  sebep satırı 404/hesap/OFFLINE ayırır (O3); Caravan resmi alımı 401'i tanır.
  O10 · (Blok 240, KARAR 93) yerel token yok → OFFLINE 0. İstek atılamaz
       kapısı (`guard …istenebilir|baglanabilir|currentUser != nil… else` ya
       da `if !…istenebilir`) gövdesinde OFFLINE hâli/sözü (`.offline` ·
       `.ulasilamadi` · `offline.metin`) ya da `hesap = false` varsa aynı
       gövde `SKM3Istemci.oturumsuz` ayrımını taşır: adres yoksa OFFLINE,
       adres varken yerel oturum yoksa onaylı hesap cümlesi. Çapa: köprünün
       `oturumsuz` tanımı (O3).

Sayım "404→OFFLINE eşlemesi" = O2 + O3 + O4 ihlali; "401/409→OFFLINE/KAPALI"
= O5 + O6 + O7 + O8 + O9 ihlali; "yerel token yok→OFFLINE" = O10; hedef üçünde de 0.
⚠ KAPSAM: metin yolunu okur; ekranı ÇİZMEZ (kare: karne/events-208).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_KAPALI_KOK") or Path(__file__).resolve().parents[2])
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "tools" / "ortak"))
from kaynak import yorumsuz  # noqa: E402

KAYNAK = KOK / "CryptoHighway"
OFFLINE = re.compile(r'SKM3KokDurumu\.offline\.metin|"sk\.m3\.durum\.offline"')
AYRIM = re.compile(r'kapali\s*\?|==\s*\.modulKapali\s*\?|durum\.satir\s*\?\?')
# Blok 210: hesap ayrımı sayılır (rapor), O1'i tek başına geçirmez (docstring O1).
AYRIM_HESAP = re.compile(r'hesap(?:Gerekli)?\s*\?|==\s*\.hesapGerekli\s*\?')
DURUM_CASE = re.compile(r'^\s*case\s+\.(offline|ulasilamadi)\b')
# O5 — hesap isteyen cevap ile kapalı/offline dönüşü aynı satırda.
HESAP_KODU = re.compile(r'^\s*case\b.*\b401\b|\(\s*401\s*,|status\s*==\s*401\b|"ACCOUNT_REQUIRED"|"ACCOUNT_LINK_REQUIRED"')
KAPALI_DONUS = re.compile(r'(?:return|self\s*=)\s*\.(?:modulKapali|kapali|offline|ulasilamadi)\b')
JOKER = re.compile(r'^\s*case\b.*\(\s*(?:403|409)\s*,\s*_\s*\).*(?:return|self\s*=)\s*\.(?:modulKapali|kapali|offline|ulasilamadi)\b')
HESAP_ONCE = (re.compile(r'\(\s*401\s*,\s*_\s*\)'), re.compile(r'"ACCOUNT_REQUIRED"'),
              re.compile(r'"ACCOUNT_LINK_REQUIRED"'), re.compile(r'\.hesapGerekli\b'))
# O6 — hesap dalı OFFLINE/kapalı söz ya da hâl döndürmez.
CASE_SATIRI = re.compile(r'^\s*case\b(.*?):(.*)$')
HESAP_DESEN = re.compile(r'\.(?:hesapGerekli|hesap)\b')
KAPALI_SOZ = re.compile(r'SKM3KokDurumu\.(?:kapali|offline)\.metin|"[\w.]*\.(?:kapali|offline|cevrimdisi)"'
                        r'|(?:return|self\s*=)\s*\.(?:offline|kapali|modulKapali|ulasilamadi)\b')
OLU_KOPRU = re.compile(r'\bfunc\s+offlineMi\b')
# O8 — hesap dalının anahtarı onaylı hesap cümlesi (ya da dosyada geçersiz kılma).
HESAP_ANAHTAR = re.compile(r'^\s*case\s+\.hesapGerekli\s*:\s*return\s+"([\w.]+)"')
ONAYLI_HESAP = {"sk.paket.hata.hesap", "sk.ors.durum.hesap"}
HESAP_GECERSIZ = re.compile(r'self\s*==\s*\.hesapGerekli\s*\?\s*SKM3KokDurumu\.hesap\.metin'
                            r'|case\s+\.hesapGerekli\s*:\s*return\s+SKM3KokDurumu\.hesap\.metin')  # `metin` switch biçimi (4xx-satiri-2)
# O9 — LFK/LSA/Arena eylem satırı `.metin` okur.
O9_DIZIN = ("SK/Lfk/", "SK/Lsa/", "SK/Arena/")
O9_CIPLAK = re.compile(r'SK(?:Lfk|Lsa|Arena)Metin\.t\(\s*\w+\.metinAnahtari\s*\)')

# (dosya, satırda geçen parça) → gerekçe. Satır numarası değil: kayınca bozulmaz.
IZIN = {
    ("SK/BtcFall/SKBtcFallKatmanlari.swift", "if !SKM3Istemci.istenebilir"):
        "adres/oturum yok — istek atılamaz, gerçekten OFFLINE",
    ("View/Main/Games/FightArena/DojoGateView.swift",
     "SKYuzeyDurumu(metin: vm.hesapGerekli ? SKM3KokDurumu.hesap.metin : SKM3KokDurumu.offline.metin)"):
        "`okunamadi` dalı: home hiç okunamadı (ağ) ya da hesap istendi (Blok 210, satırda ayrımlı); "
        "available:false üstteki dalda KAPALI",
}

CAPALAR = [
    ("SK/Servis/SKEventServisi.swift", r"kapali\s*=\s*SKEventHatasi\.sinifla\(error\)\s*==\s*\.modulKapali",
     "Events listesi 404'ü `kapali` işaretine çevirmiyor"),
    ("SK/Servis/SKEventServisi.swift", r'case \.modulKapali: return \("sk\.m3\.durum\.kapali"',
     "SKEventHatasi.modulKapali metni kapalı anahtarı değil"),
    ("SK/Ekranlar/Events/SKEventsKoku.swift", r"servis\.kapali \? SKM3KokDurumu\.kapali\.metin",
     "Events başlık kartı kapalı sözünü seçmiyor"),
    ("SK/Servis/SKArcadeSalonServisi.swift", r"kapali\s*=\s*SKArcadeHatasi\.sinifla\(error\)\s*==\s*\.modulKapali",
     "Arcade salonu 404'ü `kapali` işaretine çevirmiyor"),
    ("SK/Ekranlar/Arcade/SKArcadeKoku.swift", r"servis\.kapali \? SKM3KokDurumu\.kapali\.metin",
     "Arcade başlık kartı kapalı sözünü seçmiyor"),
    ("SK/MergeFall/SKMergeFallOyunu.swift", r"kapali\s*=\s*SKMfHata\.sinifla\(hata\)\s*==\s*\.modulKapali",
     "MergeFall okuması 404'ü `kapali` işaretine çevirmiyor"),
    ("SK/Ekranlar/Manipulation/SKManipulationEkrani.swift", r"boardDurumu\s*=\s*SKPiyasaDurumu\.hatadan\(error\)",
     "Manipulation board düşüşünün sebebini tutmuyor"),
    ("SK/KaynakIzi/SKKaynakIziDeposu.swift", r"self\?\.durum\s*=\s*Self\.kapaliMi\(error\)\s*\?\s*\.kapali\s*:\s*\.offline",
     "Kaynak İzi kaydı 404'ü KAPALI'ya çevirmiyor"),
    ("SK/KaynakIzi/SKKaynakIziDeposu.swift", r"\n\s*durum\s*=\s*Self\.kapaliMi\(error\)\s*\?\s*\.kapali\s*:\s*\.offline",
     "Kaynak İzi canlı ölçümü 404'ü KAPALI'ya çevirmiyor"),
    ("SK/KaynakIzi/SKKaynakIziDeposu.swift", r"modulKapali:\s*http\.statusCode\s*==\s*404",
     "Kaynak İzi `getir` HTTP durumunu taşımıyor"),
    ("SK/KaynakIzi/SKIzKodu.swift", r"case \.kapali:\s*\n\s*durumCumlesi\(SKM3KokDurumu\.kapali\.metin",
     "Kaynak İzi balonu kapalı sözünü çizmiyor"),
    ("View/Main/Games/FightArena/DojoGateView.swift",
     r"if let home = vm\.home, !home\.available \{[^}]*SKM3KokDurumu\.kapali\.metin",
     "Kata merdiveni available:false iken kapalı sözünü çizmiyor"),
    ("ViewModel/FightArenaViewModel.swift", r"if case \.failure = sonuc, self\?\.home == nil \{ self\?\.okunamadi = true \}",
     "Fight Arena home düşüşü sessiz"),
    # ── Blok 210: hesap isteyen cevap (401 · 409/403 hesap kodu) hesap cümlesi ──
    ("SK/Ekranlar/SKM3KokIskeleti.swift", r'case \.hesap:\s*return AppLocale\.t\("sk\.paket\.hata\.hesap"',
     "SKM3KokDurumu.hesap onaylı hesap cümlesini (`sk.paket.hata.hesap`) yazmıyor"),
    ("SK/Ekranlar/SKM3KokYoklamasi.swift", r"case \.failure\(let e\) where hesapIster\(e\): return \.hesap\b",
     "kök sınıflaması hesap isteyen cevabı `.hesap`a çevirmiyor"),
    ("SK/Ekranlar/SKM3KokYoklamasi.swift",
     r'case \(401, _\), \(409, "ACCOUNT_REQUIRED"\), \(403, "ACCOUNT_LINK_REQUIRED"\): return true',
     "`hesapIster` 401 · ACCOUNT_REQUIRED · ACCOUNT_LINK_REQUIRED'i tanımıyor"),
    ("SK/Train/SKTrainServisi.swift", r'case \.hesapGerekli:\s*return \("sk\.paket\.hata\.hesap"',
     "Train hesap satırı hesap cümlesi değil"),
    ("SK/Train/SKTrainIskelet.swift", r"case \.hesapGerekli: self = \.hesap\b",
     "Train kökü hesap isteyen cevabı `.hesap`a çevirmiyor"),
    ("SK/Servis/SKEventServisi.swift", r"hesap\s*=\s*SKEventHatasi\.sinifla\(error\)\s*==\s*\.hesapGerekli",
     "Events listesi hesap isteyen cevabı `hesap` işaretine çevirmiyor"),
    ("SK/Ekranlar/Events/SKEventsKoku.swift", r"servis\.hesap \? SKM3KokDurumu\.hesap\.metin",
     "Events başlık kartı hesap cümlesini seçmiyor"),
    ("SK/Servis/SKArcadeSalonServisi.swift", r"hesap\s*=\s*SKArcadeHatasi\.sinifla\(error\)\s*==\s*\.hesapGerekli",
     "Arcade salonu hesap isteyen cevabı `hesap` işaretine çevirmiyor"),
    ("SK/Ekranlar/Arcade/SKArcadeKoku.swift", r"servis\.hesap \? SKM3KokDurumu\.hesap\.metin",
     "Arcade başlık kartı hesap cümlesini seçmiyor"),
    ("SK/Lfk/SKLaserEkrani.swift", r"vm\.hesap \? SKM3KokDurumu\.hesap\.metin",
     "LFK kökü hesap cümlesini seçmiyor"),
    ("SK/Lsa/SKLsaEkrani.swift", r"vm\.hesap \? SKM3KokDurumu\.hesap\.metin",
     "LSA kökü hesap cümlesini seçmiyor"),
    ("SK/Arena/SKArenaDuelEkrani.swift", r"vm\.hesap \? SKM3KokDurumu\.hesap\.metin",
     "Arena düello kökü hesap cümlesini seçmiyor"),
    ("SK/Arena/SKArenaRoyaleEkrani.swift", r"vm\.hesap \? SKM3KokDurumu\.hesap\.metin",
     "Arena royale kökü hesap cümlesini seçmiyor"),
    ("SK/MergeFall/SKMergeFallOyunu.swift", r"hesap\s*=\s*SKMfHata\.sinifla\(hata\)\s*==\s*\.hesapGerekli",
     "MergeFall okuması hesap isteyen cevabı `hesap` işaretine çevirmiyor"),
    ("SK/MergeFall/SKMergeFallKatmanlari.swift", r"func bitisHatasiMetni\(_ h: SKMfHata\?\) -> String \{\s*switch h \{\s*case \.hesapGerekli\?: return SKM3KokDurumu\.hesap\.metin",
     "MergeFall bitiş satırı (`bitisHatasiMetni`, 4xx-satiri-2) hesap cümlesini seçmiyor"),
    ("SK/MergeFall/SKMergeFallKatmanlari.swift", r"SKYuzeyDurumu\(metin: bitisHatasiMetni\(oyun\.bitisHatasi\)",
     "MergeFall gönderilemeyen bitiş satırı `bitisHatasiMetni`den okumuyor"),
    ("SK/BtcFall/SKBtcFallKatmanlari.swift", r"func bitisHatasiMetni\(_ h: SKBtcFallHata\?\) -> String \{\s*switch h \{\s*case \.hesapGerekli\?: return SKM3KokDurumu\.hesap\.metin",
     "BtcFall bitiş satırı (`bitisHatasiMetni`, 4xx-satiri-2) hesap cümlesini seçmiyor"),
    ("SK/BtcFall/SKBtcFallKatmanlari.swift", r"SKYuzeyDurumu\(metin: bitisHatasiMetni\(oyun\.bitisHatasi\)",
     "BtcFall gönderilemeyen bitiş satırı `bitisHatasiMetni`den okumuyor"),
    ("SK/Bilesen/SKPiyasaParcalari.swift", r"case \.hesapGerekli: return \.hesap\b",
     "SKPiyasaDurumu.hatadan hesap isteyen cevabı `.hesap`a çevirmiyor"),
    ("SK/Coin/SKCoinServisi.swift", r"h == \.hesapGerekli \? \.hesap\b",
     "Kasa tarihçesi hesap isteyen cevabı `.hesap`a çevirmiyor"),
    ("SK/Servis/SKKulvarTahtasiServisi.swift", r"if SKM3KokSiniflama\.hesapIster\(e\) \{ return \.hesap \}",
     "BOARDS tahtası hesap isteyen cevabı `.hesap`a çevirmiyor"),
    ("SK/Servis/SKKesimKayitlariServisi.swift", r"if SKM3KokSiniflama\.hesapIster\(e\) \{ return \.hesap \}",
     "Kesim kayıtları hesap isteyen cevabı `.hesap`a çevirmiyor"),
    ("SK/Servis/SKIlerlemeServisi.swift", r"catch let e where SKM3KokSiniflama\.hesapIster\(e\) \{[^}]*return \.hesap\b",
     "Streak/rehber okuması hesap isteyen cevabı `.hesap`a çevirmiyor"),
    ("SK/Uyanis/SKUyanisArcadeServisi.swift", r"hesap = h == \.hesapGerekli",
     "Uyanış Arcade tur kapısı hesap isteyen cevabı ayırmıyor"),
    ("SK/Uyanis/SKUyanisArcadeSahnesi.swift", r"servis\.hesap \? SKM3KokDurumu\.hesap\.metin",
     "Uyanış Arcade kapalı kartı hesap cümlesini seçmiyor"),
    ("View/Main/Games/FightArena/DojoGateView.swift", r"vm\.hesapGerekli \? SKM3KokDurumu\.hesap\.metin",
     "Kata merdiveni hesap isteyen düşüşü OFFLINE basıyor"),
    ("ViewModel/FightArenaViewModel.swift", r"self\?\.hesapGerekli = SKM3KokSiniflama\.hesapIster\(e\)",
     "Fight Arena home düşüşü hesap isteyen cevabı ayırmıyor"),
    # ── Blok 211: Uyanış Strike · Cüzdan kapısı · Caravan 401 · Terminal hesap sözü ──
    ("SK/Uyanis/SKUyanisStrikeServisi.swift",
     r"catch \{\s*let h = SKStrikeHatasi\.sinifla\(error\)\s*kapali = h == \.modulKapali\s*hesap = h == \.hesapGerekli",
     "Strike kapısı düşüşün sebebini (404 · hesap · ağ) ayırmıyor"),
    ("SK/Uyanis/SKUyanisStrike.swift",
     r"s\.hesap \? SKM3KokDurumu\.hesap\.metin : \(s\.kapali \? SKUyanisMetin\.t\(\"uyanis\.strike\.kapali\"\) : SKM3KokDurumu\.offline\.metin\)",
     "Strike tuşunun sebep satırı hesap/kapalı/OFFLINE ayırmıyor"),
    ("SK/Uyanis/SKUyanisStrike.swift", r"durum != \.canli \|\| SKStrikeServisi\.ortak\.acik == nil",
     "Strike kapısı henüz sorulmamışken kapalı sözü basılıyor"),
    ("SK/Uyanis/SKUyanisCuzdanServisi.swift",
     r"catch \{\s*let h = SKCuzdanHatasi\.sinifla\(error\)\s*kapali = h == \.modulKapali\s*hesap = h == \.hesapGerekli",
     "Cüzdan kapısı düşüşün sebebini (404 · hesap · ağ) ayırmıyor"),
    ("SK/Uyanis/SKUyanisBaglantiSahnesi.swift",
     r"servis\.hesap \? SKM3KokDurumu\.hesap\.metin : \(servis\.kapali \? SKUyanisMetin\.t\(\"uyanis\.cuzdan\.kapali\"\) : SKM3KokDurumu\.offline\.metin\)",
     "Bağlantı kartının sebep satırı hesap/kapalı/OFFLINE ayırmıyor"),
    ("SK/Ekranlar/SKCaravanOfficial.swift",
     r'case \(401, _\), \(409, "ACCOUNT_REQUIRED"\), \(403, "ACCOUNT_LINK_REQUIRED"\): return \.hesapGerekli',
     "Caravan resmi alımı 401 · ACCOUNT_REQUIRED · ACCOUNT_LINK_REQUIRED'i hesap sınıfına almıyor"),
    ("SK/Ekranlar/SKCaravanOfficial.swift", r"SKYuzeyDurumu\(metin: hata\.metin,",
     "Caravan alım hata satırı hesap geçersiz kılmasını (`metin`) okumuyor"),
    ("SK/Terminal/SKTerminalServisi.swift", r'case \.hesapGerekli: return "sk\.paket\.hata\.hesap"',
     "Terminal hesap satırı onaylı hesap cümlesi değil («Sign in to trade.»)"),
    # ── Blok 240 (KARAR 93): yerel token yok → hesap, OFFLINE 0 ──
    ("SK/Servis/SKM3Istemci.swift",
     r"static var oturumsuz: Bool \{\s*APIConfig\.adres != nil && Auth\.auth\(\)\.currentUser == nil\s*\}",
     "köprü `oturumsuz` (adres var · yerel oturum yok) ayrımını tanımlamıyor"),
    ("SK/Ekranlar/SKM3KokYoklamasi.swift",
     r"guard SKM3Istemci\.istenebilir else \{ durum = SKM3Istemci\.oturumsuz \? \.hesap : \.offline; return \}",
     "kök yoklaması yerel oturum yokken `.hesap` değil OFFLINE yazıyor"),
    ("SK/Paket/SKPaketlerKoku.swift", r"case \.oturumYok:\s*(?://[^\n]*\s*)?return SKM3KokDurumu\.hesap\.metin",
     "Packs oturumsuz satırı onaylı hesap cümlesi değil"),
    ("SK/Ors/SKOrsServisi.swift", r'case \.oturumYok: return "sk\.ors\.durum\.hesap"',
     "Forge oturumsuz satırı onaylı hesap cümlesi değil"),
    ("SK/Coin/SKCoinsGovdesi.swift", r"case \.offline:\s*if servis\.hesap \{[^}]*SKM3KokDurumu\.hesap\.metin",
     "Coins kartı hesap hâlinde OFFLINE rozeti basıyor"),
    ("SK/Coin/SKCoinServisi.swift", r"hesap = SKM3KokSiniflama\.hesapIster\(error\)",
     "Coins piyasa okuması hesap isteyen cevabı OFFLINE sayıyor"),
]

# O10 — istek atılamaz kapısı (Blok 240, KARAR 93).
KAPI = re.compile(r'^\s*(?:guard\b.*\b(?:istenebilir|baglanabilir|currentUser\s*!=\s*nil)\b.*\belse\b'
                  r'|if\s+!\s*[\w.]*istenebilir\b)')
KAPI_OFFLINE = re.compile(r'\.offline\b|\.ulasilamadi\b|hesap\s*=\s*false\b')


def oturum_ihlalleri(rel: str, satirlar: list[str]) -> list[str]:
    """O10 — yerel token yok → OFFLINE 0 (Blok 240)."""
    h: list[str] = []
    for i, s in enumerate(satirlar):
        if not KAPI.search(s):
            continue
        govde, derinlik = [], 0
        for n in satirlar[i:i + 8]:
            govde.append(n)
            derinlik += n.count("{") - n.count("}")
            if derinlik <= 0 and "{" in "".join(govde):
                break
        blok = "\n".join(govde)
        if KAPI_OFFLINE.search(blok) and "oturumsuz" not in blok:
            h.append(f"O10 {rel}:{i + 1} yerel oturum yokken OFFLINE (hesap ayrımı yok): {s.strip()[:90]}")
    return h

YUTANLAR = [
    # X162b: sıralı okuma ara değişkenle yazar (`let b = try await …` → `board = b`); yasak iki biçimde de aynı.
    ("SK/Ekranlar/Manipulation/SKManipulationEkrani.swift", r"(?:board|let\s+b)\s*=\s*try\?\s*await",
     "Manipulation board okuması 404'ü `try?` ile yutuyor"),
    ("SK/KaynakIzi/SKKaynakIziDeposu.swift", r"try\?\s*await\s+Self\.getir",
     "Kaynak İzi okuması HTTP durumunu `try?` ile yutuyor"),
    ("SK/MergeFall/SKMergeFallOyunu.swift", r"async let \w+ = try\?\s*SKMergeFallServisi",
     "MergeFall okuması 404'ü `try?` ile yutuyor"),
    ("SK/Uyanis/SKUyanisArcadeServisi.swift", r'try\?\s*await\s+istek\(Endpoint\(path:\s*"/sk/onboarding/arcade/round"',
     "Uyanış Arcade tur kapısı 404/401/ağ ayrımını `try?` ile yutuyor"),
    ("SK/Uyanis/SKUyanisStrikeServisi.swift", r'try\?\s*await\s+istek\(Endpoint\(path:\s*"/sk/onboarding",\s*method:\s*\.GET\)',
     "Strike kapısı 404/401/ağ ayrımını `try?` ile yutuyor"),
    ("SK/Uyanis/SKUyanisCuzdanServisi.swift", r'try\?\s*await\s+istek\(Endpoint\(path:\s*"/sk/wallet",\s*method:\s*\.GET\)',
     "Cüzdan kapısı 404/401/ağ ayrımını `try?` ile yutuyor"),
]


def oku(rel: str) -> str | None:
    p = KAYNAK / rel
    return yorumsuz(p.read_text(encoding="utf-8")) if p.exists() else None


def hesap_ihlalleri(rel: str, satirlar: list[str]) -> list[str]:
    """O5 · O6 · O7 — hesap isteyen cevap OFFLINE/kapalı sayılmaz (Blok 210)."""
    h: list[str] = []
    for i, s in enumerate(satirlar):
        no = i + 1
        if HESAP_KODU.search(s) and KAPALI_DONUS.search(s):
            h.append(f"O5 {rel}:{no} hesap isteyen cevap kapalı/OFFLINE'a eşleniyor: {s.strip()[:90]}")
        elif JOKER.search(s):
            once = satirlar[max(0, i - 15):i]
            if not any(all(d.search(o) for d in HESAP_ONCE) for o in once):
                h.append(f"O5 {rel}:{no} joker (403/409, _) kapalı/OFFLINE — üstünde 401 · ACCOUNT_REQUIRED · "
                         f"ACCOUNT_LINK_REQUIRED → .hesapGerekli satırı yok")
        m = CASE_SATIRI.match(s)
        if m and HESAP_DESEN.search(m.group(1)):
            govde = m.group(2)
            if not govde.strip():
                govde = next((n for n in satirlar[i + 1:i + 4] if n.strip()), "")
            if KAPALI_SOZ.search(govde):
                h.append(f"O6 {rel}:{no} hesap dalı OFFLINE/kapalı döndürüyor: {s.strip()[:90]}")
        if OLU_KOPRU.search(s):
            h.append(f"O7 {rel}:{no} ölü `offlineMi` geri geldi (401'i OFFLINE sayan köprü)")
        m8 = HESAP_ANAHTAR.match(s)
        if m8 and m8.group(1) not in ONAYLI_HESAP and not HESAP_GECERSIZ.search("\n".join(satirlar)):
            h.append(f"O8 {rel}:{no} hesap dalı onaylı hesap cümlesi değil: \"{m8.group(1)}\"")
        if rel.startswith(O9_DIZIN) and O9_CIPLAK.search(s):
            h.append(f"O9 {rel}:{no} eylem satırı `.metin` yerine çıplak `metinAnahtari` okuyor: {s.strip()[:80]}")
    return h


def main() -> int:
    hata: list[str] = []
    hesap_hata: list[str] = []
    satir_sayisi = 0
    hesap_ayrimli = 0
    for p in sorted(KAYNAK.rglob("*.swift")):
        rel = str(p.relative_to(KAYNAK))
        kod = yorumsuz(p.read_text(encoding="utf-8"))
        satirlar = kod.splitlines()
        hesap_hata += hesap_ihlalleri(rel, satirlar)
        hesap_hata += oturum_ihlalleri(rel, satirlar)
        for no, s in enumerate(satirlar, 1):
            if re.search(r"case\s+\.modulKapali\b", s) and OFFLINE.search(s):
                hata.append(f"O2 {rel}:{no} `.modulKapali` OFFLINE'a eşleniyor")
                continue
            if not OFFLINE.search(s):
                continue
            satir_sayisi += 1
            if AYRIM_HESAP.search(s):
                hesap_ayrimli += 1
            if AYRIM.search(s) or DURUM_CASE.search(s):
                continue
            if any(rel == d and parca in s for (d, parca) in IZIN):
                continue
            hata.append(f"O1 {rel}:{no} OFFLINE metni kapalı ayrımı olmadan basılıyor: {s.strip()[:90]}")
    for rel, desen, neden in CAPALAR:
        kod = oku(rel)
        if kod is None:
            hata.append(f"O3 KAYNAK YOK: {rel}")
        elif not re.search(desen, kod, re.S):
            hata.append(f"O3 {rel}: {neden}")
    for rel, desen, neden in YUTANLAR:
        kod = oku(rel)
        if kod is not None and re.search(desen, kod):
            hata.append(f"O4 {rel}: {neden}")
    if satir_sayisi == 0:
        hata.append("O1 OFFLINE satırı bulunamadı — desen ya da kök bozuk (0 = ölçülemedi, yeşil değil)")
    if hesap_ayrimli == 0:
        hata.append("O1 hesap ayrımlı OFFLINE satırı 0 — Blok 210 deseni ya da kök bozuk (ölçülemedi)")
    hata += hesap_hata
    if hata:
        print(f"🔴 SK KAPALI ≠ OFFLINE — {len(hata)} ihlal:")
        for h in hata:
            print(f"   ✕ {h}")
        return 1
    print(f"✅ SK KAPALI ≠ OFFLINE: {satir_sayisi} OFFLINE satırı ayrımlı/gerekçeli "
          f"({hesap_ayrimli} hesap ayrımlı) · {len(CAPALAR)} çapa · 404→OFFLINE eşlemesi 0 · "
          f"401/409→OFFLINE/KAPALI 0 · yerel token yok→OFFLINE 0")
    return 0


sys.exit(main())

#!/usr/bin/env python3
"""
i18n 163 NÖBETİ — bağlama düğmesi tek söz · ExtrasNav kartlarında sabit EN
yok · 156'nın çağrısız çoğul anahtarları (iOS Blok 163 `sk-ios-i18n-163`;
DERSLER KARAR 57 · 81 · 87 · 88)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 (1) Uyanış bağlama teklifinin düğmesi `uyanis.baglanti.bagla` "Connect" /
     "Bağla" yazıyordu; aynı teklif kartı web'de (Blok 160 D1, `wallet:offer.
     connect`, `appbar:connect`) "Connect account" / "Hesabı bağla". Düğme
     bir HESAP bağlar (Apple / Google, sunucu üzerinden), açtığı sheet'in
     başlığı zaten "Connect your account" / "Hesabını bağla"
     (`uyanis.cuzdan.baslik`). Aynı rol tek söz (KARAR 57 · 88).
 (2) Activity › ExtrasNav kartları kodda sabit EN dize basıyordu; TR oyuncu
     EN görüyordu: Order Presence alt satırı ("N strong · your order #R ·
     your X" / "your first mark awaits") + halk adı ("The Still Hand" …),
     GAME MODULES çipi "DŌJŌ LIVE", Daily Challenge sayacı "SYNCING". Aynı
     rol: Games hub'ın "LIVE" çipleri (GAME MODULES'ün açtığı ekran) ve
     Convergence kapanış hatırlatmasının halk adı (`OrdersViewModel`).
     DŌJŌ özel addır (tr Localizable [K] "DŌJŌ bilinçli olarak çevrilmedi");
     LIVE → CANLI (`tr-taslak/SOZLUK.md` Terimler; iOS `"LIVE" = "CANLI"`);
     syncing → eşitleniyor (iOS `terminal.err.price.title`); "strong" →
     kişi (iOS `orderhub.standThisWeek` "BU HAFTA %@ KİŞİ AYAKTA"); katkı →
     katkın (`orders.yourContribution` KATKIN); halk adı tablodan
     (`purchase.orders.people.*`, OrderHub'ın kullandığı anahtar; EN bayt
     bayt aynı, TR'de "the" taşınmaz).
 (3) Blok 156 dört çoğul anahtarı stringsdict'e taşıdı ama çağıranı yoktu.
     `whatRemains.a11y.rung` içerik paketinin BASAMAK_SATIRI a11y'sidir
     (`ContentPacks/sifirlanmayan-defter`) ve basamak satırı VoiceOver'da adı
     ve çıplak eşik sayısını ayrı okuyordu → çağrıldı. Öteki üçünün yüzeyi
     yok (ölü defteri; silinmez — eksiltme yasak).

═══ YASALAR ═══════════════════════════════════════════════════════════════
  B1 BAĞLA — SKUyanis EN/TR `uyanis.baglanti.bagla` = "Connect account" /
     "Hesabı bağla"; `SKUyanisMetin` EN yedeği aynı; sheet başlığı
     `uyanis.cuzdan.baslik` = "Connect your account" / "Hesabını bağla".
  B2 TARAMA — EN `.strings` değeri tam "Connect"/"CONNECT", TR tam
     "Bağla"/"BAĞLA" → 🔴 (çıplak bağlama düğmesi).
  O1 ORDER KARTI — `OrderPresenceCard.swift`te harf taşıyan her Swift dize
     sabiti ya `AppLocale.t(` anahtarıdır ya `systemName:` ya da `== "…"`
     karşılaştırması; kart `orders.presence.*` + `purchase.orders.people.*`
     anahtarlarını okur.
  O2 ÇİP — `GameModulesCard` ve `GamesHubView`de `BrandChip("…"` sabiti yok;
     DŌJŌ çipi `activity.gameModules.live`, hub çipleri `"LIVE"` anahtarı.
  O3 SAYAÇ — `DailyChallengeActivityCard`te "SYNCING" sabiti yok;
     `daily.card.syncing` okunur.
  O4 HALK ADI — `OrdersViewModel`de halk adı sabiti yok; tablodan okunur.
  D1 BEKLENEN + DEFTER — yeni/değişen satırlar beklenen değerde (EN ve TR);
     TR satırları Blok 212'de ONAY'landı (TR onay 3 §C2) → hiçbir
     `*_onaysiz_tr.txt` defterinde kalmaz. Halk adının EN'i "the Still Hand" … (kartta baş harf büyür →
     EN bayt bayt eski söz).
  C1 ÇAĞRI — `WhatRemainsSerit` basamak başlığı
     `WhatRemainsMetin.cogul("whatRemains.a11y.rung"` ile okunur.
  C2 ÖLÜ DEFTER — `olu_cogul_163.txt` satırı (anahtar | tablo | izinli
     dosyalar | gerekçe): anahtar EN+TR stringsdict'te durur (silinmez) ve
     yorum dışı Swift geçişi yalnız izinli dosyalardadır. Biri ekrana
     bağlarsa defter bayatlar → 🔴 (satır çıkarılır, çağrı C1'e eklenir).
  V1 VAKUM — defter satırı 3 · beklenen satır ≥ 7 · Swift ≥ 500 · EN
     .strings ≥ 20.
"""
from __future__ import annotations
import pathlib
import re
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
EN_LPROJ = UYG / "Localization" / "en.lproj"
TR_LPROJ = UYG / "Localization" / "tr.lproj"
DEFTERLER = sorted((KOK / "tools" / "i18n").glob("*_onaysiz_tr.txt"))
OLU_DEFTER = KOK / "tools" / "i18n" / "olu_cogul_163.txt"

UYANIS_METIN = UYG / "SK" / "Uyanis" / "SKUyanisMetin.swift"
ORDER_KARTI = UYG / "NewComponents" / "Activity" / "OrderPresenceCard.swift"
OYUN_KARTI = UYG / "NewComponents" / "Activity" / "GameModulesCard.swift"
GUNLUK_KARTI = UYG / "NewComponents" / "Activity" / "DailyChallengeActivityCard.swift"
OYUN_HUB = UYG / "View" / "Main" / "Games" / "GamesHubView.swift"
ORDERS_VM = UYG / "ViewModel" / "OrdersViewModel.swift"
WR_SERIT = UYG / "Components" / "WhatRemains" / "WhatRemainsSerit.swift"

# (tablo, anahtar) → (EN, TR); TR None = TR satırı bu dilimde değişmedi (yalnız EN kilitlenir).
BEKLENEN: dict[tuple[str, str], tuple[str, str | None]] = {
    ("SKUyanis.strings", "uyanis.baglanti.bagla"): ("Connect account", "Hesabı bağla"),
    ("Localizable.strings", "orders.presence.line"):
        ("%1$@ strong · your order #%2$d · %3$@", "%1$@ kişi · Order'ın #%2$d sırada · %3$@"),
    ("Localizable.strings", "orders.presence.line.solo"):
        ("your order #%1$d · The Convergence · %2$@", "Order'ın #%1$d sırada · The Convergence · %2$@"),
    ("Localizable.strings", "orders.presence.mine"): ("your %@", "katkın %@"),
    ("Localizable.strings", "orders.presence.mine.zero"): ("your first mark awaits", "ilk katkın seni bekliyor"),
    ("Localizable.strings", "activity.gameModules.live"): ("DŌJŌ LIVE", "DŌJŌ CANLI"),
    ("Localizable.strings", "daily.card.syncing"): ("SYNCING", "EŞİTLENİYOR"),
}
# Değişmeyen ama bu dilimin dayandığı satırlar (bayatlarsa dayanak düşer).
DAYANAK: dict[tuple[str, str], tuple[str, str]] = {
    ("SKUyanis.strings", "uyanis.cuzdan.baslik"): ("Connect your account", "Hesabını bağla"),
    ("Localizable.strings", "LIVE"): ("LIVE", "CANLI"),
    ("Localizable.strings", "purchase.orders.people.bushido"): ("the Still Hand", "Still Hand"),
    ("Localizable.strings", "purchase.orders.people.tempest"): ("the Stormborn", "Stormborn"),
    ("Localizable.strings", "purchase.orders.people.tetsu"): ("the Unbroken", "Unbroken"),
    ("Localizable.strings", "purchase.orders.people.none"): ("your Order", "Order'ın"),
}
ORDER_ANAHTARLARI = [
    "orders.presence.line", "orders.presence.line.solo", "orders.presence.mine", "orders.presence.mine.zero",
    "purchase.orders.people.bushido", "purchase.orders.people.tempest", "purchase.orders.people.tetsu",
    "purchase.orders.people.none",
]
HALK_ANAHTARLARI = ORDER_ANAHTARLARI[4:]
HALK_SABITI = re.compile(r'"(?:[Tt]he (?:Still Hand|Stormborn|Unbroken)|[Yy]our Order)"')

STRINGS_SATIR = re.compile(r'^\s*(?:/\*.*?\*/\s*)?"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
DIZE = re.compile(r'"(?:[^"\\]|\\.)*"')
STRINGSDICT_ANAHTAR = re.compile(r"^\t<key>([^<]+)</key>\s*$", re.M)


def strings_tablosu(yol: pathlib.Path) -> dict[str, str]:
    d: dict[str, str] = {}
    if not yol.exists():
        return d
    yorumda = False
    for s in yol.read_text(encoding="utf-8").splitlines():
        if yorumda:
            if "*/" in s:
                yorumda = False
            continue
        if s.strip().startswith("/*") and "*/" not in s:
            yorumda = True
            continue
        m = STRINGS_SATIR.match(s)
        if m:
            d.setdefault(m.group(1), m.group(2))
    return d


def kodsuz(metin: str) -> list[tuple[int, str]]:
    """Yorum dışı satırlar (satır yorumu + blok yorumu atılır; dize içi `//` korunur)."""
    sonuc = []
    blok = False
    for n, s in enumerate(metin.splitlines(), 1):
        if blok:
            if "*/" in s:
                blok = False
                s = s.split("*/", 1)[1]
            else:
                continue
        t = s.lstrip()
        if t.startswith("/*") and "*/" not in t:
            blok = True
            continue
        if t.startswith("//"):
            continue
        # satır sonu yorumu: dize dışında kalan ilk `//`
        cikti, i, dizede = [], 0, False
        while i < len(s):
            c = s[i]
            if c == "\\" and dizede:
                cikti.append(s[i:i + 2]); i += 2; continue
            if c == '"':
                dizede = not dizede
            if not dizede and s.startswith("//", i):
                break
            cikti.append(c); i += 1
        sonuc.append((n, "".join(cikti)))
    return sonuc


def oku(yol: pathlib.Path) -> str:
    return yol.read_text(encoding="utf-8") if yol.exists() else ""


def main() -> int:
    bulgu: list[str] = []
    en = {t.name: strings_tablosu(t) for t in sorted(EN_LPROJ.glob("*.strings"))}
    tr = {t.name: strings_tablosu(t) for t in sorted(TR_LPROJ.glob("*.strings"))}

    # B1 + D1 beklenen
    for (tablo, a), (e, t) in BEKLENEN.items():
        if en.get(tablo, {}).get(a) != e:
            bulgu.append(f"D1 EN {tablo} {a} «{en.get(tablo, {}).get(a)}» ≠ «{e}»")
        if t is not None and tr.get(tablo, {}).get(a) != t:
            bulgu.append(f"D1 TR {tablo} {a} «{tr.get(tablo, {}).get(a)}» ≠ «{t}»")
    for (tablo, a), (e, t) in DAYANAK.items():
        if en.get(tablo, {}).get(a) != e or tr.get(tablo, {}).get(a) != t:
            bulgu.append(f"D1 dayanak bayat: {tablo} {a} EN «{en.get(tablo, {}).get(a)}» TR «{tr.get(tablo, {}).get(a)}»")
    um = oku(UYANIS_METIN)
    if '"uyanis.baglanti.bagla": "Connect account"' not in um:
        bulgu.append("B1 SKUyanisMetin EN yedeği uyanis.baglanti.bagla ≠ «Connect account» (tablo ile yedek ayrıştı)")
    if en.get("SKUyanis.strings", {}).get("uyanis.baglanti.bagla") != "Connect account":
        bulgu.append("B1 uyanış bağlama düğmesi EN «Connect account» değil (web Blok 160: aynı rol tek söz)")
    if tr.get("SKUyanis.strings", {}).get("uyanis.baglanti.bagla") != "Hesabı bağla":
        bulgu.append("B1 uyanış bağlama düğmesi TR «Hesabı bağla» değil (web Blok 160: aynı rol tek söz)")

    # B2 çıplak bağlama düğmesi
    for tablo, d in en.items():
        for a, v in d.items():
            if v in ("Connect", "CONNECT"):
                bulgu.append(f"B2 EN {tablo} {a} = «{v}» (çıplak bağlama düğmesi; «Connect account»)")
    for tablo, d in tr.items():
        for a, v in d.items():
            if v in ("Bağla", "BAĞLA"):
                bulgu.append(f"B2 TR {tablo} {a} = «{v}» (çıplak bağlama düğmesi; «Hesabı bağla»)")

    # O1 Order kartı
    kart = oku(ORDER_KARTI)
    kart_sabit = 0
    for n, s in kodsuz(kart):
        for m in DIZE.finditer(s):
            ham = m.group(0)
            govde = re.sub(r"\\\(.*?\)", "", ham[1:-1])  # interpolasyonun içi sayılmaz
            if not re.search(r"[A-Za-zÇĞİÖŞÜçğıöşü]{2,}", govde):
                continue
            kart_sabit += 1
            once = s[:m.start()]
            if re.search(r"AppLocale\.t\(\s*$", once) or re.search(r"systemName:\s*$", once) \
                    or re.search(r"==\s*$", once):
                continue
            # SF Symbol adı (üçlü seçimin dalları dahil): yalnız `systemName:` satırında, küçük harf + nokta
            if "systemName:" in s and re.fullmatch(r"[a-z0-9]+(?:\.[a-z0-9]+)*", govde):
                continue
            bulgu.append(f"O1 OrderPresenceCard.swift:{n} sabit dize {ham} (TR oyuncu EN görür; tablodan oku)")
    for a in ORDER_ANAHTARLARI:
        if f'AppLocale.t("{a}"' not in kart:
            bulgu.append(f"O1 OrderPresenceCard {a} okunmuyor")

    # O2 çipler
    for yol in (OYUN_KARTI, OYUN_HUB):
        for n, s in kodsuz(oku(yol)):
            if re.search(r'BrandChip\(\s*"', s):
                bulgu.append(f"O2 {yol.name}:{n} BrandChip sabit dize ({s.strip()[:60]}) — TR'de EN basılır")
    if 'AppLocale.t("activity.gameModules.live")' not in oku(OYUN_KARTI):
        bulgu.append("O2 GameModulesCard DŌJŌ çipi activity.gameModules.live okumuyor")
    hub_live = oku(OYUN_HUB).count('BrandChip(AppLocale.t("LIVE")')
    if hub_live != 3:
        bulgu.append(f"O2 GamesHubView LIVE çipi anahtarla {hub_live}/3")

    # O3 sayaç
    gunluk = oku(GUNLUK_KARTI)
    for n, s in kodsuz(gunluk):
        if '"SYNCING"' in s:
            bulgu.append(f"O3 DailyChallengeActivityCard.swift:{n} sabit «SYNCING»")
    if 'AppLocale.t("daily.card.syncing")' not in gunluk:
        bulgu.append("O3 DailyChallengeActivityCard daily.card.syncing okumuyor")

    # O4 halk adı
    vm = oku(ORDERS_VM)
    for n, s in kodsuz(vm):
        if HALK_SABITI.search(s):
            bulgu.append(f"O4 OrdersViewModel.swift:{n} halk adı sabiti ({s.strip()[:60]})")
    for a in HALK_ANAHTARLARI:
        if f'AppLocale.t("{a}")' not in vm:
            bulgu.append(f"O4 OrdersViewModel {a} okunmuyor")

    # D1 defter
    defter: set[str] = set()
    for d in DEFTERLER:
        for s in d.read_text(encoding="utf-8").splitlines():
            s = s.split("#", 1)[0].strip()
            if s:
                defter.add(s)
    for (_, a), (_, t) in BEKLENEN.items():
        # Blok 212: 7 satır ONAY (DENETIM-TR-ONAY-3 §C2) → defterden çıktı; değerler yukarıda sabit.
        if t is not None and a in defter:
            bulgu.append(f"D1 {a} onaylı (TR onay 3 §C2) ama bir onaysız defterde kalmış")

    # C1 çağrı
    if 'WhatRemainsMetin.cogul("whatRemains.a11y.rung"' not in oku(WR_SERIT):
        bulgu.append("C1 WhatRemainsSerit basamak başlığı whatRemains.a11y.rung okumuyor (BASAMAK_SATIRI a11y)")

    # C2 ölü defter
    swiftler = sorted(UYG.rglob("*.swift"))
    satirlar = []
    if OLU_DEFTER.exists():
        for s in OLU_DEFTER.read_text(encoding="utf-8").splitlines():
            if not s.strip() or s.lstrip().startswith("#"):
                continue
            p = [x.strip() for x in s.split("|")]
            if len(p) != 4 or not p[3]:
                bulgu.append(f"C2 ölü defter satırı biçimsiz: {s[:80]} (anahtar | tablo | izinli | gerekçe)")
                continue
            satirlar.append(p)
    gecis: dict[str, set[str]] = {}
    anahtarlar = {p[0] for p in satirlar}
    for yol in swiftler:
        for n, s in kodsuz(yol.read_text(encoding="utf-8")):
            for a in anahtarlar:
                if f'"{a}"' in s:
                    gecis.setdefault(a, set()).add(yol.name)
    for a, tablo, izinli, gerekce in satirlar:
        for dil in (EN_LPROJ, TR_LPROJ):
            sd = dil / f"{tablo}.stringsdict"
            if a not in STRINGSDICT_ANAHTAR.findall(oku(sd)):
                bulgu.append(f"C2 {a} {sd.relative_to(KOK)}'te yok (ölü anahtar silinmez — eksiltme yasak)")
        izin = set() if izinli == "-" else {x.strip() for x in izinli.split(",")}
        fazla = gecis.get(a, set()) - izin
        if fazla:
            bulgu.append(f"C2 {a} artık {', '.join(sorted(fazla))} içinde geçiyor — ölü defter bayat (satırı çıkar, çağrıyı C1'e ekle)")
        eksik = izin - gecis.get(a, set())
        if eksik:
            bulgu.append(f"C2 {a} izinli dosyada yok: {', '.join(sorted(eksik))} (defter bayat)")

    vakum = [
        ("ölü defter", len(satirlar), 3),
        ("beklenen satır", len(BEKLENEN), 7),
        ("Swift", len(swiftler), 500),
        ("EN .strings", len(en), 20),
        ("Order kartı dize", kart_sabit, 6),
    ]
    for ad, sayi, alt in vakum:
        if sayi < alt:
            bulgu.append(f"V1 VAKUM: {ad} {sayi} < {alt}")

    ozet = " · ".join(f"{ad} {sayi}" for ad, sayi, _ in vakum)
    if bulgu:
        print(f"🔴 i18n_163_guard: {len(bulgu)} yer (bağla tek söz · ExtrasNav sabit EN · çağrısız çoğul) [{ozet}]")
        for b in bulgu:
            print("   " + b)
        return 1
    print(f"✅ i18n_163_guard: Connect account / Hesabı bağla · ExtrasNav tablodan · rung çağrılı, "
          f"ölü defter {len(satirlar)} canlı [{ozet}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())

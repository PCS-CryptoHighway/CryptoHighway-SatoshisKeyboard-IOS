#!/usr/bin/env python3
"""
GÖRÜNÜM SLOTU NÖBETİ — "hâl gücün yan ürünü değil" iddiasının ÖLÇÜSÜ
(indeks:21.6 · aday `gorunum-slotu` · 2026-09-10)

═══ KUSUR NEYDİ ════════════════════════════════════════════════════════════
Oyuncunun kuşandığı DÜNYA (The Still Dōjō / The Storm / The Forge) bir seçim
değil bir YAN ÜRÜNDÜ: `LFAViewModel.syncWornDoctrine()` ekipman slotlarını
tarayıp `identityAmbienceLine`a yazıyordu. Eşya slottan çıkınca KAZANILMIŞ
HÂL KAYBOLUYORDU — kazanılan bir şey geçici bir yan etki gibi davranıyordu.

Kusurun sinsi tarafı ölçülemez oluşuydu: kod DOĞRU çalışıyordu (yorumu da
öyle diyordu — *"Ownership KAYNAK DEĞİL — karar EQUIP durumundan"*). Yani
"kural kazandı" ile "kural hiç sorulmadı" AYNI ŞEKLE sahipti.

═══ ÇİVİLENEN SEKİZ YASA (7 + ikinci turun AYNA'sı) ══════════════════════
1. 🔴 KANAL YASASI — bu içerik nasıl KAZANILDIĞINI ekranda SÖYLEMEK
   zorunda. `dojo.worn.channel` iki tabloda da yaşar, EN değeri gerçek bir
   kazanım kanalını ADIYLA anar (LFA / sıralama), ve yüzey onu GERÇEKTEN
   çizer (yorumda geçmesi sayılmaz). Kanalı olmayan içerik ölü içeriktir.

2. 🔴 AYRI SLOT YASASI — `identityAmbienceLine`ı yazan TEK yer
   `IdentityAppearanceSlot.swift`tir. Başka bir dosyada tek bir `set(...)` /
   `removeObject(...)` bile, görünümü yeniden gücün yan ürünü yapar ve
   oyuncunun seçimini sessizce ezer.

3. 🔴 KAZANILAN ≠ SATIN ALINAN — `Color.brandGold` şeritte YALNIZ kanıt
   taşıyan rütbelerde doğar. Açılış eşiği (3/5) köken sormaz ⇒ altın ALAMAZ.
   Ölçü SEMBOLDÜR, satır değil: her `brandGold` isabeti, adı kanıt
   sözlüğünde olan bir bildirimin gövdesinde olmalı.

4. 🔴 PARA KAPISI — bu slot satılmaz. Yüzeyde ve yeni metinlerde fiyat /
   satın alma / paket / teklif dili SIFIRDIR. (Relic'lerin kendisi bugün
   kervanda Gold'la satılıyor — o AYRI ve eski bir karardır; slotun KENDİSİ
   pakete, teklif rayına ya da premium raya asla girmez.)

5. 🔴 SAHTE ACİLİYET YOK — yeni `dojo.worn.*` metinlerinde geri sayım /
   "son şans" / "bitiyor" dili SIFIR. Kıtlık ancak KURAL şeffafsa statüdür.

6. 🔴 HAREKET KAPIDAN GEÇER — yüzeyde çıplak `withAnimation(` yok (Reduce
   Motion kapısını atlar), `repeatForever` yok (varsa `onDisappear` şart),
   ölçülmemiş maliyet sınıfı (blur/Canvas/TimelineView/Timer) yok.

7. 🔴 EŞİK KODDA, METİNDE DEĞİL — `dojo.worn.locked` eşiği `%3$d` ile
   ALIR; metne "3" yazılırsa kod ile metin ayrışır ve bir gün oyuncuya
   yalan söyler. Ve `durum(...)` içinde AÇILIŞ GUARD'I `origin` kıyasından
   ÖNCE gelmeli: sıra ters dönerse parçasını Gold'la almış oyuncular bir
   gecede hâlsiz kalır — söylenmeden yaşanan kayıp, 1. ağırlık.

8. 🔴 AYNA — TEK GERÇEK KAYNAK (2026-09-10, ikinci tur). Ölçüldü: bu blok
   `Localizable.strings`te bir kez EZİLDİ (komşu hattın kaydı) ve ilk turun
   "kurtarma kopyası" 17. anahtar doğunca sessizce BAYATLADI. Kopya kodu
   taklit eder; tek kaynak + ölçülen eşitlik etmez. Dört ayna, dört kıyas:
     (a) kanonik `ContentPacks/gorunum-slotu/GorunumSlotu.<dil>.strings`
         ≡ `Localizable.strings` dojo.worn.* (anahtar kümesi VE değer, EN+TR)
     (b) `gorunum-slotu-icerik.json` → `dizeler` ≡ kanonik (EN+TR)
     (c) json `esikler.acik` / `esikler.usta_zincir` ≡ slotun
         `static let acikEsik` / `static let ustaEsik` (sayı koddan, metne ve
         belgeye gömülmez — Yasa 7'nin belge yarısı)
     (d) json `haller[].dunya_EN` ≡ şeritteki `dunyaAdi` literalleri ([K]
         dünya adı belgeyle ekran arasında ayrışamaz)
   ve paketin KENDİ kanal yasası: json'daki her hâl ve her rütbe
   `_kanal_kumesi`nden BİR kanal adı taşır (kanalsız içerik ölü içeriktir);
   rütbe aynasında `brandGold` YALNIZ kanitli/usta'da (Yasa 3'ün belge yarısı).
   Ayrışınca kırmızı basar ve onarım komutunu yazar:
       python3 tools/i18n/gorunum_slotu_dizeleri.py   (idempotent uygulayıcı)

═══ VAKUM KORUMASI ═════════════════════════════════════════════════════════
Dosya yoksa, anahtar yoksa, tarama boş dönerse nöbet KIRMIZI olur. `all([])`
her zaman True'dur ([[feedback_vakum_basari]]); bu kapı boş ağaçta yeşil
KALAMAZ.

═══ YORUM AYIKLANIR ════════════════════════════════════════════════════════
Her ölçüm yorumsuz gövdede yapılır: kusuru ANLATAN yorum kusurun metnini
alıntılar ([[feedback_yorum_kodu_taklit_eder]]). Bu dosyanın kendi başlığı
da o alıntıları taşıyor — ayıklama olmasa nöbet KENDİ BAŞLIĞIYLA kırmızı
yanardı.

═══ KOMUTLAR ═══════════════════════════════════════════════════════════════
  python3 tools/numbers/gorunum_slotu_guard.py
  python3 tools/numbers/gorunum_slotu_guard.py --kok DIZIN   # gölge ağaç
Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]

SLOT = "CryptoHighway/Components/Identity/IdentityAppearanceSlot.swift"
SERIT = "CryptoHighway/NewComponents/Common/WornStateRail.swift"
ODA = "CryptoHighway/View/Main/Identity/DojoHomeView.swift"
EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"

# Yasa 8 — tek gerçek kaynak + makine aynası
KANONIK_EN = "ContentPacks/gorunum-slotu/GorunumSlotu.en.strings"
KANONIK_TR = "ContentPacks/gorunum-slotu/GorunumSlotu.tr.strings"
AYNA_JSON = "ContentPacks/gorunum-slotu/gorunum-slotu-icerik.json"
ONARIM = "python3 tools/i18n/gorunum_slotu_dizeleri.py"

YURURLUK = "identityAmbienceLine"

# ── VAKUM TABANLARI (sayıyı DONDURMAK değil, taramanın ölümünü görmek) ──────
TABAN_ANAHTAR = 17      # `dojo.worn.*` anahtar sayısı (16 + ikinci turun `master.progress`i)
TABAN_SWIFT_OKUYUCU = 30  # `identityAmbienceLine` okuyan dosya sayısı (2026-09-10: 55+)

# Yasa 1 — kanal sözlüğü. Bir kazanım kanalının ADI geçmeli.
KANAL_SOZLUGU = ("LFA", "TOP 25", "RANK", "STANDING", "CHAIN")

# Yasa 3 — brandGold'a izinli bildirimler (KANIT rolü taşıyanlar).
KANIT_BILDIRIMLERI = {"rutbeAltini", "halkaRengi", "rutbeCipi"}

# Yasa 4 — para dili (küçük harfe indirgenmiş gövdede aranır).
PARA_SOZLUGU = (
    "gold", "price", "priced", "buy ", "purchase", "p1x", "sku",
    "storekit", "paket", "teklif", "offer", "checkout", "fiyat",
    "satın al", "premium",
)

# Yasa 5 — sahte aciliyet dili (EN + TR).
ACELE_SOZLUGU = (
    "last chance", "ends in", "hurry", "countdown", "expires", "only today",
    "limited time", "son şans", "bitiyor", "kalan süre", "sınırlı süre",
    "acele",
)

# Yasa 6 — ölçülmemiş maliyet sınıfları.
YASAK_MALIYET = ("TimelineView", "Timer.publish", ".blur(", "Canvas {", "Canvas(")

RE_BILDIRIM = re.compile(
    r'^\s*(?:@\w+(?:\([^)]*\))?\s+)*'
    r'(?:private\s+|fileprivate\s+|internal\s+|public\s+|static\s+|@ViewBuilder\s+)*'
    r'(?:func|var|let)\s+(\w+)'
)
RE_ANAHTAR = re.compile(r'^"(dojo\.worn\.[A-Za-z0-9_.]+)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')


def yorumsuz_swift(metin: str) -> str:
    """`//` ve `/* */` ayıklanmış Swift gövdesi (dize içindekilere dokunmaz)."""
    cikti, i, n = [], 0, len(metin)
    dizede = blokta = satirda = False
    while i < n:
        c = metin[i]
        iki = metin[i:i + 2]
        if blokta:
            if iki == "*/":
                blokta = False
                i += 2
                continue
            cikti.append("\n" if c == "\n" else " ")
            i += 1
            continue
        if satirda:
            if c == "\n":
                satirda = False
                cikti.append("\n")
            else:
                cikti.append(" ")
            i += 1
            continue
        if dizede:
            cikti.append(c)
            if c == "\\":
                if i + 1 < n:
                    cikti.append(metin[i + 1])
                i += 2
                continue
            if c == '"':
                dizede = False
            i += 1
            continue
        if iki == "//":
            satirda = True
            cikti.append(" ")
            i += 2
            continue
        if iki == "/*":
            blokta = True
            cikti.append(" ")
            i += 2
            continue
        if c == '"':
            dizede = True
        cikti.append(c)
        i += 1
    return "".join(cikti)


def yorumsuz_strings(metin: str) -> str:
    return re.sub(r'/\*.*?\*/', lambda m: "\n" * m.group(0).count("\n"), metin, flags=re.S)


def anahtarlar(yol: Path) -> dict[str, str]:
    if not yol.is_file():
        return {}
    govde = yorumsuz_strings(yol.read_text(encoding="utf-8", errors="replace"))
    out: dict[str, str] = {}
    for satir in govde.splitlines():
        m = RE_ANAHTAR.match(satir.strip())
        if m:
            out[m.group(1)] = m.group(2)
    return out


def bildirim_haritasi(govde: str) -> list[tuple[int, str]]:
    """Satır no → o satırdan itibaren yürürlükteki bildirim adı."""
    harita: list[tuple[int, str]] = []
    ad = "<dosya>"
    for i, satir in enumerate(govde.splitlines(), 1):
        m = RE_BILDIRIM.match(satir)
        if m:
            ad = m.group(1)
        harita.append((i, ad))
    return harita


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--kok", default=str(IOS_KOK))
    a = ap.parse_args()
    kok = Path(a.kok).resolve()

    ihlaller: list[str] = []
    notlar: list[str] = []

    slot_yol, serit_yol = kok / SLOT, kok / SERIT
    oda_yol, en_yol, tr_yol = kok / ODA, kok / EN, kok / TR

    # ── VAKUM 0: dosyalar var mı ────────────────────────────────────────────
    for etiket, yol in (("slot", slot_yol), ("şerit", serit_yol),
                        ("oda", oda_yol), ("EN", en_yol), ("TR", tr_yol)):
        if not yol.is_file():
            ihlaller.append(f"VAKUM · {etiket} dosyası YOK: {yol.relative_to(kok) if yol.is_relative_to(kok) else yol}")
    if ihlaller:
        for i in ihlaller:
            print(f"  🔴 {i}")
        print("✕ GÖRÜNÜM SLOTU — ölçülecek gövde yok (vakum)")
        return 1

    slot = yorumsuz_swift(slot_yol.read_text(encoding="utf-8", errors="replace"))
    serit = yorumsuz_swift(serit_yol.read_text(encoding="utf-8", errors="replace"))
    oda = yorumsuz_swift(oda_yol.read_text(encoding="utf-8", errors="replace"))
    en, tr = anahtarlar(en_yol), anahtarlar(tr_yol)

    # ── VAKUM 1: metin tablosu gerçekten okundu mu ──────────────────────────
    if len(en) < TABAN_ANAHTAR or len(tr) < TABAN_ANAHTAR:
        ihlaller.append(
            f"VAKUM · dojo.worn.* anahtar sayısı taban altı (EN {len(en)} · TR {len(tr)} < {TABAN_ANAHTAR})"
        )

    # ── YASA 1 — KANAL ──────────────────────────────────────────────────────
    kanal = en.get("dojo.worn.channel", "")
    if not kanal:
        ihlaller.append("KANAL · `dojo.worn.channel` EN tablosunda YOK — içerik kanalsız")
    elif not any(k in kanal.upper() for k in KANAL_SOZLUGU):
        ihlaller.append(
            f"KANAL · `dojo.worn.channel` bir kazanım kanalı ADI taşımıyor: {kanal!r} "
            f"(beklenen sözlük: {', '.join(KANAL_SOZLUGU)})"
        )
    if "dojo.worn.channel" not in tr:
        ihlaller.append("KANAL · `dojo.worn.channel` TR tablosunda YOK — Türk oyuncu kanalı görmez")
    if serit.count('"dojo.worn.channel"') < 1:
        ihlaller.append("KANAL · şerit `dojo.worn.channel`ı ÇİZMİYOR (yorumdaki geçiş sayılmaz)")
    if oda.count("WornStateRail()") < 1:
        ihlaller.append("KANAL · şerit Dōjō'ya BAĞLI DEĞİL — kanalsız değil, YÜZEYSİZ içerik")

    # ── YASA 2 — AYRI SLOT ──────────────────────────────────────────────────
    # 🔴 İKİ YAZILIŞ BİRDEN: kaçak hem DÜZ LİTERALLE (`forKey:
    # "identityAmbienceLine"` — bugüne kadarki hâli) hem de SLOTUN SABİTİYLE
    # (`forKey: yururlukAnahtari`) yazılabilir. Yalnız literali aramak, sabiti
    # kullanan bir kaçağı görmezdi — ve o kaçak, kuralı BİLEN birinin yazacağı
    # şekildir ([[feedback_varlik_sorgusu_kordur]]: doğru soru "kaç kez ·
    # nerede · HANGİ ROLLE").
    _hedef = r'(?:"' + YURURLUK + r'"|(?:IdentityAppearanceSlot\.)?yururlukAnahtari)'
    re_yaz = re.compile(
        r'(?:set\s*\(\s*[^;\n]*?forKey:\s*' + _hedef + r'|'
        r'removeObject\s*\(\s*forKey:\s*' + _hedef + r')'
    )
    kacaklar: list[str] = []
    okuyucu_dosya = 0
    for p in sorted((kok / "CryptoHighway").rglob("*.swift")):
        ham = p.read_text(encoding="utf-8", errors="replace")
        if YURURLUK not in ham:
            continue
        g = yorumsuz_swift(ham)
        if YURURLUK in g:
            okuyucu_dosya += 1
        if p.resolve() == slot_yol.resolve():
            continue
        n = len(re_yaz.findall(g))
        if n:
            kacaklar.append(f"{p.relative_to(kok)} ×{n}")
    if kacaklar:
        ihlaller.append(
            "AYRI SLOT · yürürlükteki hattı slot DIŞINDA yazan dosya(lar): " + " · ".join(kacaklar)
        )
    if len(re_yaz.findall(slot)) < 2:
        ihlaller.append(
            f"AYRI SLOT · VAKUM: slotun kendi yazma yolu kaybolmuş ({len(re_yaz.findall(slot))} < 2)"
        )
    if okuyucu_dosya < TABAN_SWIFT_OKUYUCU:
        ihlaller.append(
            f"VAKUM · `{YURURLUK}` okuyan dosya sayısı taban altı ({okuyucu_dosya} < {TABAN_SWIFT_OKUYUCU})"
        )
    if "identityWornChoice" not in slot:
        ihlaller.append("AYRI SLOT · seçim anahtarı (`identityWornChoice`) slotta YOK")

    # ── YASA 3 — KAZANILAN ≠ SATIN ALINAN ───────────────────────────────────
    harita = bildirim_haritasi(serit)
    altin_isabet = 0
    for satir_no, satir in enumerate(serit.splitlines(), 1):
        if "brandGold" not in satir:
            continue
        altin_isabet += 1
        ad = harita[satir_no - 1][1]
        if ad not in KANIT_BILDIRIMLERI:
            ihlaller.append(
                f"KANIT DİLİ · `brandGold` kanıt DIŞI bir bildirimde: `{ad}` (satır {satir_no}). "
                f"İzinli: {', '.join(sorted(KANIT_BILDIRIMLERI))}"
            )
    if altin_isabet == 0:
        ihlaller.append("KANIT DİLİ · VAKUM: şeritte hiç `brandGold` yok — kanıt dili yok olmuş")
    if "origin ==" not in slot and 'origin == "EARNED"' not in slot:
        ihlaller.append("KANIT DİLİ · slot köken (`origin`) kıyasını yapmıyor — rütbe kanıtsız")

    # ── YASA 4 — PARA KAPISI ────────────────────────────────────────────────
    # 🔴 HAM ARAMA BİR KEZ YANILTTI ([[feedback_ham_sayi_yaniltir]]): ilk koşu
    # şeritte "gold" buldu ve satış dili sandı — isabet `Color.brandGold`du,
    # yani KANIT ROZETİNİN kendisi. Para nöbeti, para dilinin TERSİNİ suçlamış
    # oldu. Renk jetonu taramadan ayıklanır; ayıklama olmadan bu kapı kendi
    # kendi konusunu yakalayamaz.
    # M1-E E-1 (G6): `inkOnGold` altın dolgunun mürekkebidir — aynı ayıklama.
    serit_kucuk = serit.replace("brandGold", "«KANIT»").replace("inkOnGold", "«MÜREKKEP»").lower()
    for kelime in PARA_SOZLUGU:
        if kelime in serit_kucuk:
            ihlaller.append(f"PARA KAPISI · şeritte satış dili: {kelime!r}")
    for tablo, ad in ((en, "EN"), (tr, "TR")):
        for k, v in tablo.items():
            vl = v.lower()
            for kelime in PARA_SOZLUGU:
                # Tur 14b (Server Blok 81 `KUSANMA_KANALI`): kanal satırı relik
                # KANALINI adlandırır — "Caravan · Official, Gold ile" bir teklif
                # değil, yukarıdaki "relic'ler kervanda Gold'la satılıyor" eski
                # kararının dürüst adıdır. Yalnız bu anahtarda, yalnız "gold";
                # fiyat/satın al/teklif dili burada da yasak. Metin Server'ın
                # (`set_merdiveni_guard` Y16 bayt bayt).
                if k == "dojo.worn.channel" and kelime == "gold":
                    continue
                if kelime in vl:
                    ihlaller.append(f"PARA KAPISI · {ad}/{k} satış dili taşıyor: {kelime!r}")

    # ── YASA 5 — SAHTE ACİLİYET ─────────────────────────────────────────────
    for tablo, ad in ((en, "EN"), (tr, "TR")):
        for k, v in tablo.items():
            vl = v.lower()
            for kelime in ACELE_SOZLUGU:
                if kelime in vl:
                    ihlaller.append(f"ACELE · {ad}/{k} sahte aciliyet dili: {kelime!r}")

    # ── YASA 6 — HAREKET ────────────────────────────────────────────────────
    for etiket, govde in (("şerit", serit), ("slot", slot)):
        ciplak = len(re.findall(r'\bwithAnimation\s*\(', govde))
        if ciplak:
            ihlaller.append(
                f"HAREKET · {etiket}te çıplak `withAnimation(` ×{ciplak} — Reduce Motion kapısı atlanıyor "
                f"(`RDLMotion.akici` / `RDLMotion.honest` şart)"
            )
        if "repeatForever" in govde and "onDisappear" not in govde:
            ihlaller.append(f"HAREKET · {etiket}te `repeatForever` var ama `onDisappear` YOK — ömür sızıyor")
        for sinif in YASAK_MALIYET:
            if sinif in govde:
                ihlaller.append(f"HAREKET · {etiket}te ölçülmemiş maliyet sınıfı: {sinif!r}")
    if "RDLMotion." not in serit:
        ihlaller.append("HAREKET · VAKUM: şeritte hiç `RDLMotion.` yok — hareket kapısı sökülmüş")

    # ── YASA 7 — EŞİK KODDA, METİNDE DEĞİL ──────────────────────────────────
    for tablo, ad in ((en, "EN"), (tr, "TR")):
        kilit = tablo.get("dojo.worn.locked", "")
        if not kilit:
            ihlaller.append(f"EŞİK · {ad}/dojo.worn.locked YOK")
            continue
        for yer in ("%1$d", "%2$d", "%3$d"):
            if yer not in kilit:
                ihlaller.append(
                    f"EŞİK · {ad}/dojo.worn.locked içinde {yer} YOK — eşik metne gömülmüş: {kilit!r}"
                )
    if "IdentityAppearanceSlot.acikEsik" not in serit:
        ihlaller.append("EŞİK · şerit eşiği koddan almıyor (`IdentityAppearanceSlot.acikEsik` yok)")

    m = re.search(r'func\s+durum\s*\(.*?\n\s{4}\}', slot, re.S)
    if not m:
        ihlaller.append("EŞİK · VAKUM: `func durum(` gövdesi bulunamadı — sıra ölçülemedi")
    else:
        govde = m.group(0)
        i_guard = govde.find("acikEsik")
        i_koken = govde.find("origin ==")
        if i_guard < 0:
            ihlaller.append("EŞİK · `durum(...)` açılış eşiğini kullanmıyor")
        elif 0 <= i_koken < i_guard:
            ihlaller.append(
                "AÇILIŞ KÖKEN SORMAZ · `durum(...)` içinde köken kıyası açılış guard'ından ÖNCE — "
                "parçasını Gold'la almış oyuncu bir gecede hâlsiz kalır (sessiz kayıp)"
            )
        else:
            notlar.append("açılış guard'ı köken kıyasından ÖNCE (sessiz kayıp kapalı)")

    # ── YASA 8 — AYNA (tek gerçek kaynak) ───────────────────────────────────
    ayna_sayac = 0
    kanonik_en_yol, kanonik_tr_yol, json_yol = kok / KANONIK_EN, kok / KANONIK_TR, kok / AYNA_JSON
    for etiket, yol in (("kanonik EN", kanonik_en_yol), ("kanonik TR", kanonik_tr_yol), ("ayna json", json_yol)):
        if not yol.is_file():
            ihlaller.append(f"AYNA · VAKUM: {etiket} dosyası YOK: {yol.relative_to(kok)}")
    if all(y.is_file() for y in (kanonik_en_yol, kanonik_tr_yol, json_yol)):
        kanonik = {"EN": anahtarlar(kanonik_en_yol), "TR": anahtarlar(kanonik_tr_yol)}
        for dil, tablo in (("EN", en), ("TR", tr)):
            kan = kanonik[dil]
            if len(kan) < TABAN_ANAHTAR:
                ihlaller.append(f"AYNA · VAKUM: kanonik {dil} bloğu taban altı ({len(kan)} < {TABAN_ANAHTAR})")
            eksik = sorted(k for k in kan if k not in tablo)
            fazla = sorted(k for k in tablo if k not in kan)
            farkli = sorted(k for k in kan if k in tablo and tablo[k] != kan[k])
            if eksik:
                ihlaller.append(f"AYNA · {dil} tablosunda kanonik anahtar EKSİK ({len(eksik)}): {', '.join(eksik)} — onarım: {ONARIM}")
            if fazla:
                ihlaller.append(f"AYNA · {dil} tablosunda kanonikte OLMAYAN dojo.worn.* anahtar ({len(fazla)}): {', '.join(fazla)} — kanonik bloğa eklenmeli")
            for k in farkli:
                ihlaller.append(f"AYNA · {dil}/{k} DEĞERİ kanonikten ayrıştı: tablo {tablo[k]!r} ≠ kanonik {kan[k]!r}")
            ayna_sayac += len(kan) - len(eksik) - len(farkli)
        try:
            ayna = json.loads(json_yol.read_text(encoding="utf-8"))
        except (json.JSONDecodeError, UnicodeDecodeError) as e:
            ayna = None
            ihlaller.append(f"AYNA · json OKUNAMADI ({e.__class__.__name__}) — ayna kör")
        if isinstance(ayna, dict):
            dizeler = ayna.get("dizeler")
            if not isinstance(dizeler, dict) or not dizeler:
                ihlaller.append("AYNA · json `dizeler` yok ya da boş — belge kanonikten kopmuş")
            else:
                for dil in ("EN", "TR"):
                    kan = kanonik[dil]
                    j_eksik = sorted(k for k in kan if k not in dizeler)
                    j_fazla = sorted(k for k in dizeler if k not in kan)
                    j_farkli = sorted(k for k in kan if k in dizeler and dizeler[k].get(dil) != kan[k])
                    if j_eksik:
                        ihlaller.append(f"AYNA · json/dizeler {dil} EKSİK ({len(j_eksik)}): {', '.join(j_eksik)}")
                    if j_fazla:
                        ihlaller.append(f"AYNA · json/dizeler kanonikte OLMAYAN anahtar: {', '.join(j_fazla)}")
                    for k in j_farkli:
                        ihlaller.append(f"AYNA · json/dizeler {dil}/{k} kanonikten ayrıştı: {dizeler[k].get(dil)!r} ≠ {kan[k]!r}")
            # (c) eşikler ≡ kod
            esikler = ayna.get("esikler", {}) if isinstance(ayna.get("esikler"), dict) else {}
            for json_alan, swift_ad in (("acik", "acikEsik"), ("usta_zincir", "ustaEsik")):
                m_kod = re.search(r'static\s+let\s+' + swift_ad + r'\s*=\s*(\d+)', slot)
                if not m_kod:
                    ihlaller.append(f"AYNA · VAKUM: slotta `static let {swift_ad} = N` bulunamadı")
                    continue
                if esikler.get(json_alan) != int(m_kod.group(1)):
                    ihlaller.append(
                        f"AYNA · json esikler.{json_alan}={esikler.get(json_alan)!r} ≠ kod `{swift_ad} = {m_kod.group(1)}` "
                        f"— eşik belgeye gömülmüş, koddan ayrıştı"
                    )
            # (d) dünya adları ≡ şerit
            m_dunya = re.search(r'var\s+dunyaAdi\s*:\s*String\s*\{(.*?)\n\s{4}\}', serit, re.S)
            ekran_adlari = set(re.findall(r'return\s+"([^"]+)"', m_dunya.group(1))) if m_dunya else set()
            if not ekran_adlari:
                ihlaller.append("AYNA · VAKUM: şeritte `dunyaAdi` literalleri bulunamadı")
            haller = ayna.get("haller") if isinstance(ayna.get("haller"), list) else []
            belge_adlari = {h.get("dunya_EN") for h in haller if isinstance(h, dict)}
            if ekran_adlari and belge_adlari != ekran_adlari:
                ihlaller.append(
                    f"AYNA · json haller[].dunya_EN {sorted(belge_adlari)} ≠ şerit dunyaAdi {sorted(ekran_adlari)} "
                    f"— [K] dünya adı belge ile ekran arasında ayrıştı"
                )
            # paketin kendi kanal yasası + belge yarısı kanıt dili
            kume = ayna.get("_kanal_kumesi") if isinstance(ayna.get("_kanal_kumesi"), dict) else {}
            kanallar = {k for k in kume if k != "aciklama"}
            if not kanallar:
                ihlaller.append("AYNA · json `_kanal_kumesi` boş — kanal yasası ölçülemez")
            rutbeler = ayna.get("rutbeler") if isinstance(ayna.get("rutbeler"), list) else []
            if not haller or not rutbeler:
                ihlaller.append("AYNA · VAKUM: json haller/rutbeler boş — içerik yok, kanal sayılamaz")
            for kalem in haller + rutbeler:
                if not isinstance(kalem, dict):
                    continue
                if kalem.get("kanal") not in kanallar:
                    ihlaller.append(
                        f"KANAL · json kalem `{kalem.get('id', '?')}` kanalsız ya da küme dışı: {kalem.get('kanal')!r} "
                        f"(izinli: {', '.join(sorted(kanallar))}) — kanalsız içerik ölü içeriktir"
                    )
            for r in rutbeler:
                if not isinstance(r, dict):
                    continue
                altin = r.get("token") == "brandGold"
                kanit_rutbe = r.get("id") in {"kanitli", "usta"}
                if altin != kanit_rutbe:
                    ihlaller.append(
                        f"KANIT DİLİ · json rütbe `{r.get('id')}` token={r.get('token')!r}: brandGold YALNIZ kanitli/usta "
                        f"(kazanılan ≠ satın alınan — belge yarısı)"
                    )

    # ── HÜKÜM ───────────────────────────────────────────────────────────────
    if ihlaller:
        for i in ihlaller:
            print(f"  🔴 {i}")
        print(f"✕ GÖRÜNÜM SLOTU — {len(ihlaller)} ihlal")
        return 1

    print(
        f"✅ GÖRÜNÜM SLOTU — 8 yasa yeşil · anahtar EN {len(en)}/TR {len(tr)} · "
        f"`{YURURLUK}` okuyan {okuyucu_dosya} dosya · slot dışı yazma 0 · "
        f"brandGold {altin_isabet} isabet, hepsi kanıt bildiriminde · ayna {ayna_sayac} eşleşme"
    )
    for n in notlar:
        print(f"   · {n}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

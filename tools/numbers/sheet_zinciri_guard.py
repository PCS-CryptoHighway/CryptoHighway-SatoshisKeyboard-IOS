#!/usr/bin/env python3
"""
SHEET ZİNCİRİ MANDALI — bir View, bir modal yuva.
(2026-08-22, PK-teknik-04 · kural DOSYA-AGNOSTİKTİR, AccountInfo yalnız emsal)

═══ KUSUR NEYDİ ═══════════════════════════════════════════════════════════════
`AccountInfo.swift`ın modifier zincirinde ALTI ayrı sheet sunumu asılıydı:
`$showAccountSwitch` · `$showLinkSheet` · `$showClaimSheet` ·
`$showDeleteAccountSheet` · `$showUpdateAvatar` ve zincirin dibinde satır içi
`Binding` ile sunulan OAuth reauth sheet'i. Altıncısını envanter bile
görmemişti — çünkü `$` ile başlayan bir bayrağı yoktu.

SwiftUI'da aynı güncelleme turunda iki sunum istenirse İKİNCİSİ SESSİZCE
DÜŞER. Hata yok, log yok, ekran hiç oluşmaz. Bedeli o dosyada iki yerde
doğrudan paraydı: `deleteAccount` dalı Apple 5.1.1(v) (uygulama içi hesap
silme ZORUNLU — ekran oluşmazsa RET), `link` dalı misafir→kalıcı dönüşümün
TEK kapısı. Kod bunu zaten biliyordu; `asyncAfter(0.35)` ve `asyncAfter(0.3)`
yamaları o düşen sunumların mezar taşlarıydı.

Ve bu sayının artmasını engelleyen HİÇBİR ŞEY yoktu. Diskte 40+ nöbet vardı,
modal sunum yarışına bakan SIFIRDI. Yedinci sheet eklense kimse görmezdi —
tıpkı altıncısını kimsenin görmediği gibi.

═══ KURAL ═════════════════════════════════════════════════════════════════════
BİR TİP, BİR MODAL YUVA. Bir `View` tipi ikiden fazla... hayır: BİRDEN FAZLA
`.sheet(...)` / `.fullScreenCover(...)` sunumu taşıyamaz. `isPresented:` mi
`item:` mi olduğu FARK ETMEZ — yarışı doğuran şey bayrağın türü değil,
YUVANIN SAYISIDIR. Dört ayrı `.sheet(item:)` de dört ayrı yuvadır.

Çıkış yolu tektir ve emsali `AccountInfo`dır: `enum X: Identifiable` + TEK
`.sheet(item:)`. Yuva tek olunca "aynı turda iki sunum" durumu artık
TEMSİL EDİLEMEZ — kaçan dal enum'a eklenmeden yazılamaz.

═══ NEDEN MANDAL, NEDEN TABAN ═════════════════════════════════════════════════
Depoda bugün 14 tip bu kuralı çiğniyor (aşağıdaki TABAN). Hepsini aynı turda
dönüştürmek bu kalemin işi değil; ama BORCUN BÜYÜMESİ de serbest bırakılamaz.
Taban tek yönlüdür: bir tip tabanını AŞARSA kırmızı. Tabanda HİÇ OLMAYAN bir
tip 2'ye çıkarsa kırmızı — düzeltilmiş `AccountInfo`ya ikinci bir sheet
eklemek tam olarak budur.

İyileşme ASLA cezalandırılmaz (bir tip tabanının altına inerse çıkış 0), ama
sessiz de kalmaz: bayat taban uyarısı ✅ SATIRININ İÇİNE yazılır. Sebebi
mekanik — `tools/nobetler.sh` başarı hâlinde yalnız ilk `✅` satırını basar,
ayrı bir `ⓘ` satırı KOŞUCUDA GÖRÜNMEZ ve çürür.

═══ VAKUM KORUMASI ════════════════════════════════════════════════════════════
🔴 BU NÖBETİN İLK TASLAĞI KENDİ VAKUMUNA DÜŞTÜ ve ölçülerek yakalandı.
Tarama SATIR SATIR yapılıyordu; `Trade.swift`in DÖRT sunumu şöyle yazılmıştı:

        .sheet(
            item: $secilen

`\\.sheet\\(\\s*item:` deseni tek satırda eşleşmez. Araç dört ihlali BULMADI
ve "temiz" dedi — başarısızlığı başarısıyla AYNI ŞEKLE sahipti. Bu yüzden
tarama artık TÜM METİN üzerinde yapılır ve `--self-test` bu vakayı BİREBİR
sınar. Kendi kurulumunu ölçmeyen kapı: self-test HER KOŞUDA, gerçek taramadan
ÖNCE koşar; analizör kırıksa nöbet asla yeşil basamaz.

Diğer taban kontrolleri:
  · taranan `.swift` sayısı < 300  → araç yanlış köke bakıyor
  · sunum yapan tip sayısı < 20    → desen ölmüş
  · `isPresented` VEYA `item` türünden biri depoda hiç görülmediyse → desenin
    yarısı ölmüş demektir; "karışım yok" iddiası o hâlde YALANDIR

Kullanım:
  python3 tools/numbers/sheet_zinciri_guard.py --strict
  python3 tools/numbers/sheet_zinciri_guard.py --self-test
  python3 tools/numbers/sheet_zinciri_guard.py --dosya CryptoHighway/.../AccountInfo.swift
Çıkış: 0 yeşil · 1 regresyon · 2 vakum
"""

import re
import sys
from collections import defaultdict
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
TARAMA_KOKU = "CryptoHighway"

# ── TABAN. `dosya::Tip` → o tipin taşıdığı modal sunum sayısı.
#
# Taban DOSYADA DEĞİL BURADA: bu kalemin dokunma izni iki dosyayla sınırlıydı
# ve yan bir `.txt` yaratmak o sınırın dışına çıkmaktı. Yan etkisi iyi oldu —
# taban artık kod incelemesinden geçiyor, sessizce yeniden üretilemiyor.
#
# ⚠ BU TABLO ELLE YUKARI ÇEKİLMEZ. Bir sayıyı büyütmek, düşen bir sunumu
# yasallaştırmaktır. Yalnız İNER.
# ⚠ Sayılar YORUM SOYULDUKTAN SONRA ölçüldü. Ham `grep` bu tabloyu ŞİŞİRİYORDU:
# ham tarama `NewTerminalView` için 6, `CryptoMarket` için 2 diyordu; ikisinin
# de fazlası YORUM İÇİNDEKİ sunumlardı (`CryptoMarket`in İKİSİ DE). Şişmiş bir
# taban, dört gerçek sunumun sessizce geri gelmesine izin verirdi —
# [[feedback-ham-sayi-yaniltir]]: kalem "N tane" diyorsa N ÖNCE sınıflandırılır.
TABAN = {
    "CryptoHighway/View/Main/Market/Market.swift::Market": 7,
    "CryptoHighway/View/Main/Terminal/CryptoView.swift::CryptoView": 6,
    "CryptoHighway/View/Main/Forge/QuantumForgeView.swift::QuantumForgeView": 5,
    "CryptoHighway/Components/CryptoMarket/Positions/PositionsList.swift::PositionsList": 4,
    "CryptoHighway/View/Main/Profile/ProfileSubViews/Trade.swift::Trade": 4,
    "CryptoHighway/View/Main/Profile/ProfileSubViews/Wallet.swift::Wallet": 3,
    "CryptoHighway/Components/CryptoMarket/OrdersList.swift::OrdersList": 2,
    "CryptoHighway/View/Auth/CreateAccount/StartView.swift::StartView": 2,
    "CryptoHighway/View/Main/Profile/ProfileSubViews/Friends.swift::Friends": 2,
    "CryptoHighway/View/Main/Profile/ProfileSubViews/Inventory.swift::Inventory": 2,
    "CryptoHighway/View/Main/Signal/Signal.swift::Signal": 2,
    "CryptoHighway/View/Main/Terminal/NewTerminalView.swift::NewTerminalView": 2,
}

# 🔴 `AccountInfo.swift::AccountInfo` BU TABLODA YOKTUR ve olmamalıdır.
# PK-teknik-04'te 6 → 1'e indi. Tabanda bir satırı olsaydı, zincirin yeniden
# doğması SESSİZ kalırdı. Yokluğu bir ihmal değil, MANDALIN KENDİSİDİR.
#
# 🔴 `PurchaseScreen.swift::PurchaseScreen` DE ARTIK BU TABLODA YOKTUR
# (PK-teknik-03, 2026-08-22 — burada `3` yazıyordu, satır SİLİNDİ).
# Kusur neydi: üç `.sheet(isPresented:)` — `$showStoreGuide` ·
# `$showTermsSheet` · `$showPrivacySheet` — `.toolbar(.hidden…)` ile
# `.task { loadProducts }` arasında zincirlenmişti. Nasıl görünüyordu: HİÇ —
# aynı turda ikinci sunum SESSİZCE düşer ve düşenler
# Apple 3.1.2'nin abonelik paywall'ında ZORUNLU tuttuğu Terms (EULA) ve
# Privacy Policy yüzeyleriydi — incelemecinin tam olarak denediği iki bağlantı.
# Neden bu çözüm: `enum PurchaseSheet: Identifiable` + TEK `.sheet(item:)`;
# üç yuva 1'e indi. Satırı `1` diye BIRAKMAK yerine SİLMEK gerekiyordu, çünkü
# `izin = TABAN.get(anahtar, 1)` — yokluk zaten 1 demek, ama tabanda görünen
# bir satır ileride sessizce yukarı çekilebilirdi. Emsal AccountInfo: aynı
# gerekçe, aynı karar.

MIN_DOSYA = 300      # depo bugün 572; 300 altı = yanlış kök
MIN_SUNAN_TIP = 20   # bugün 48; 20 altı = desen ölmüş

# Sunum deseni. `\s` satır sonlarını da yer — `.sheet(\n  item:` YAKALANIR.
SUNUM = re.compile(r"\.\s*(sheet|fullScreenCover)\s*\(\s*(isPresented|item)\s*:")

# Sütun-0 tip bildirimi. Gövde içindeki (girintili) iç tipler kasten dışarıda:
# `private enum AccountSheet` bir View değildir, sunum sahibi de olamaz.
BILDIRIM = re.compile(
    r"^(?:public |internal |fileprivate |private |final |open )*"
    r"(?:struct|class|extension|enum)\s+([A-Za-z_]\w*)",
    re.M,
)


def yorum_soy(kaynak: str) -> str:
    """Yorumları ve string gövdelerini boşlukla doldurur; OFSET KORUNUR.

    Zorunlu, çünkü bu depoda yorum bir KAYITTIR: bu dosyanın kendi başlığı
    `.sheet(isPresented:` dizisini defalarca geçirir ve `AccountInfo.swift`ın
    düzeltme notu sökülen altı bayrağı adıyla anıyor. Soyulmazsa nöbet kendi
    dokümantasyonunu ihlal sayardı — kapının kendi kurulumunu ölçmesi.

    Ofset korunur (silinen her karakter tek boşlukla değişir) çünkü bulgu
    sembolle çapalanır ama rapor satır numarası basar.
    """
    cikti = []
    i, n = 0, len(kaynak)
    durum = "kod"
    derinlik = 0
    while i < n:
        ch = kaynak[i]
        ikili = kaynak[i:i + 2]
        if durum == "kod":
            if ikili == "//":
                durum = "satir"
                cikti.append("  ")
                i += 2
                continue
            if ikili == "/*":
                durum = "blok"
                derinlik = 1
                cikti.append("  ")
                i += 2
                continue
            if ch == '"':
                durum = "metin"
                cikti.append(" ")
                i += 1
                continue
            cikti.append(ch)
            i += 1
            continue
        if durum == "satir":
            if ch == "\n":
                durum = "kod"
                cikti.append("\n")
            else:
                cikti.append(" ")
            i += 1
            continue
        if durum == "blok":
            if ikili == "/*":
                derinlik += 1
                cikti.append("  ")
                i += 2
                continue
            if ikili == "*/":
                derinlik -= 1
                cikti.append("  ")
                i += 2
                if derinlik == 0:
                    durum = "kod"
                continue
            cikti.append("\n" if ch == "\n" else " ")
            i += 1
            continue
        # durum == "metin"
        if ch == "\\" and i + 1 < n:
            cikti.append("  ")
            i += 2
            continue
        if ch == '"':
            durum = "kod"
            cikti.append(" ")
            i += 1
            continue
        cikti.append("\n" if ch == "\n" else " ")
        i += 1
    return "".join(cikti)


def coz(kaynak: str):
    """Tek dosyanın çözümü. Döner: {tip: {"isPresented": n, "item": n}}.

    ANALİZÖRÜN TEK KAPISI. Hem gerçek tarama hem `--self-test` buradan geçer;
    ikisi ayrı yollardan gitseydi self-test'in yeşili hiçbir şey kanıtlamazdı.
    """
    kod = yorum_soy(kaynak)
    bildirimler = [(m.start(), m.group(1)) for m in BILDIRIM.finditer(kod)]
    sonuc = defaultdict(lambda: defaultdict(int))
    for m in SUNUM.finditer(kod):
        sahip = "<dosya-kokü>"
        for ofset, ad in bildirimler:
            if ofset < m.start():
                sahip = ad
            else:
                break
        sonuc[sahip][m.group(2)] += 1
        sonuc[sahip]["_satir_" + str(kod.count("\n", 0, m.start()) + 1)] += 1
    return sonuc


def _sayilar(dal) -> tuple:
    return dal.get("isPresented", 0), dal.get("item", 0)


def satirlar(dal):
    return sorted(int(k[7:]) for k in dal if k.startswith("_satir_"))


# ══════════════════════════════════════════════════════════════════════════
# SELF-TEST — analizörün kendisi sınanır, HER KOŞUDA.
# ══════════════════════════════════════════════════════════════════════════
VAKALAR = [
    (
        "tek-satir-isPresented",
        'struct A: View {\n  var body: some View {\n    Text("x")\n'
        "      .sheet(isPresented: $a) { B() }\n  }\n}\n",
        {"A": (1, 0)},
    ),
    (
        # 🔴 İLK TASLAĞI ÖLDÜREN VAKA — `Trade.swift`in gerçek yazımı.
        # Satır satır tarayan analizör burada SIFIR bulur ve yeşil basar.
        "cok-satirli-item",
        "struct T: View {\n  var body: some View {\n    Liste()\n"
        "      .sheet(\n        item: $secilen\n      ) { s in D(s) }\n"
        "      .sheet(\n        item: $obur\n      ) { o in E(o) }\n  }\n}\n",
        {"T": (0, 2)},
    ),
    (
        # Yorum içindeki sunum SAYILMAZ — yoksa `AccountInfo`nun düzeltme
        # notu (sökülen altı bayrağı anlatıyor) ihlal sanılırdı.
        "yorumdaki-sunum-sayilmaz",
        "struct C: View {\n  // .sheet(isPresented: $eski) — SÖKÜLDÜ\n"
        "  /* .sheet(item: $digeri) */\n  var body: some View {\n"
        "    X().sheet(item: $yeni) { v in Y(v) }\n  }\n}\n",
        {"C": (0, 1)},
    ),
    (
        # String gövdesindeki sunum da SAYILMAZ.
        "stringdeki-sunum-sayilmaz",
        'struct S: View {\n  let ipucu = ".sheet(isPresented: $x)"\n'
        "  var body: some View { Z().sheet(item: $y) { _ in W() } }\n}\n",
        {"S": (0, 1)},
    ),
    (
        # İKİ AYRI TİP tek dosyada: dosya bazında saymak 2 derdi ve YANLIŞ
        # kırmızı yakardı. Sahiplik sütun-0 bildirimine göre ayrılır.
        "iki-tip-ayri-sayilir",
        "struct P: View {\n  var body: some View { A().sheet(isPresented: $a) { B() } }\n}\n"
        "struct Q: View {\n  var body: some View { C().sheet(isPresented: $c) { D() } }\n}\n",
        {"P": (1, 0), "Q": (1, 0)},
    ),
    (
        # İÇ TİP sunumu DIŞ tipe yazılmaz sanılmasın: `private enum` girintili
        # olduğu için sahip değişmez — `AccountInfo`nun `AccountSheet`i böyle.
        "icteki-enum-sahip-degistirmez",
        "struct R: View {\n  private enum Yuva: String, Identifiable {\n"
        "    case a, b\n    var id: String { rawValue }\n  }\n"
        "  var body: some View { V().sheet(item: $yuva) { h in K(h) } }\n}\n",
        {"R": (0, 1)},
    ),
    (
        "fullScreenCover-de-yuvadir",
        "struct F: View {\n  var body: some View {\n    G()\n"
        "      .fullScreenCover(isPresented: $a) { H() }\n"
        "      .fullScreenCover(item: $b) { x in I(x) }\n  }\n}\n",
        {"F": (1, 1)},
    ),
    (
        # Sunum HİÇ yoksa boş dönmeli — "boş sözlük" ile "kırık tarama" ayrımı
        # üstteki vakalarla kurulur, bu vaka yalnız yanlış-pozitifi kapatır.
        "sunumsuz-dosya-bos",
        'struct N: View {\n  var body: some View { Text("yok") }\n}\n',
        {},
    ),
]


def self_test(sessiz=False) -> int:
    hata = 0
    for ad, kaynak, beklenen in VAKALAR:
        bulunan = {t: _sayilar(d) for t, d in coz(kaynak).items()}
        if bulunan != beklenen:
            hata += 1
            print(f"🔴 SELF-TEST ÇÖKTÜ [{ad}]: beklenen {beklenen}, bulunan {bulunan}")
    if hata:
        print("🔴 ANALİZÖR KIRIK — gerçek tarama SONUCU GEÇERSİZ. Yeşil basılmaz.")
        return 2
    if not sessiz:
        print(f"ⓘ self-test: {len(VAKALAR)}/{len(VAKALAR)} vaka geçti (analizör canlı)")
    return 0


# ══════════════════════════════════════════════════════════════════════════
def tara():
    kok = KOK / TARAMA_KOKU
    dosyalar = sorted(kok.rglob("*.swift"))
    tablo = {}
    for f in dosyalar:
        bagil = str(f.relative_to(KOK))
        for tip, dal in coz(f.read_text(encoding="utf-8", errors="replace")).items():
            tablo[f"{bagil}::{tip}"] = dal
    return tablo, len(dosyalar)


def main() -> int:
    argv = sys.argv[1:]
    katı = "--strict" in argv

    # ── Analizör önce kendini kanıtlar. Sırası KRİTİK: kırık bir analizörle
    # yapılan tarama "hiç ihlal yok" der ve o cümle bir başarıdan ayırt
    # edilemez.
    if (kod := self_test()) != 0:
        return kod
    if "--self-test" in argv:
        print("✅ self-test tamam — analizör canlı")
        return 0

    tablo, dosya_sayisi = tara()

    # ── `--dosya`: TEK dosyanın iki sayısı BİRLİKTE basılır. Tek sayı
    # ("isPresented 0") "temizlendi" iddiasını TAŞIYAMAZ — sunum hiç
    # yazılmamış olabilir. İkinci sayı iddiayı ayakta tutar.
    if "--dosya" in argv:
        hedef = argv[argv.index("--dosya") + 1].replace(str(KOK) + "/", "")
        ilgili = {k: v for k, v in tablo.items() if k.split("::")[0] == hedef}
        if not ilgili:
            print(f"🔴 VAKUM: '{hedef}' hiç sunum taşımıyor ya da yol yanlış.")
            return 2
        for anahtar, dal in sorted(ilgili.items()):
            isp, itm = _sayilar(dal)
            print(f"  {anahtar}\n    .sheet/fullScreenCover(isPresented: = {isp}"
                  f"   ·   (item: = {itm}   ·   satırlar {satirlar(dal)}")
        return 0

    # ── VAKUM KAPILARI
    sunan = len(tablo)
    top_isp = sum(_sayilar(d)[0] for d in tablo.values())
    top_itm = sum(_sayilar(d)[1] for d in tablo.values())
    vakum = []
    if dosya_sayisi < MIN_DOSYA:
        vakum.append(f"yalnız {dosya_sayisi} .swift tarandı (beklenen ≥{MIN_DOSYA}) — kök yanlış")
    if sunan < MIN_SUNAN_TIP:
        vakum.append(f"yalnız {sunan} tip sunum taşıyor (beklenen ≥{MIN_SUNAN_TIP}) — desen ölmüş")
    if top_isp == 0:
        vakum.append("depoda TEK BİR `isPresented:` sunumu bulunamadı — desenin yarısı ölü")
    if top_itm == 0:
        vakum.append("depoda TEK BİR `item:` sunumu bulunamadı — 'hepsi tek yuvaya indi' YALAN olurdu")
    if vakum:
        for v in vakum:
            print(f"🔴 VAKUM: {v}")
        if katı:
            return 2
        print("   (--strict verilmediği için uyarıya çevrildi; koşucu daima --strict geçer)")

    # ── HÜKÜM
    ihlal, bayat = [], []
    for anahtar, dal in sorted(tablo.items()):
        isp, itm = _sayilar(dal)
        toplam = isp + itm
        izin = TABAN.get(anahtar, 1)
        if toplam > izin:
            ihlal.append((anahtar, toplam, izin, isp, itm, satirlar(dal)))
        elif anahtar in TABAN and toplam < izin:
            bayat.append((anahtar, toplam, izin))
    for anahtar, izin in TABAN.items():
        if anahtar not in tablo:
            bayat.append((anahtar, 0, izin))

    tek_yuva = sorted(k for k, d in tablo.items()
                      if _sayilar(d) == (0, 1) and k not in TABAN)

    print(f"ⓘ SUNUM ENVANTERİ: {dosya_sayisi} .swift · {sunan} sunan tip · "
          f"isPresented {top_isp} · item {top_itm}  (İKİ SAYI BİRLİKTE)")
    print(f"ⓘ TEK YUVAYA İNMİŞ (0 isPresented / 1 item): {len(tek_yuva)} tip")
    for k in tek_yuva:
        if "AccountInfo" in k:
            print(f"     ★ {k}")

    if ihlal:
        for anahtar, toplam, izin, isp, itm, sat in ihlal:
            print(f"🔴 ZİNCİR: {anahtar}")
            print(f"     {toplam} modal yuva (taban {izin}) → isPresented {isp} · item {itm}"
                  f" · satırlar {sat}")
        print("🔴 BİR TİP, BİR YUVA. Çözüm: `enum X: Identifiable` + TEK `.sheet(item:)`;")
        print("   emsal `View/Main/Profile/ProfileSubViews/AccountInfo.swift` (6 → 1).")
        return 1

    ek = ""
    if bayat:
        # Uyarı ✅ SATIRINA gömülür: `tools/nobetler.sh` başarıda yalnız o
        # satırı basar, ayrı bir satır koşucuda görünmez ve çürür.
        ek = f"  ⚠ TABAN BAYAT ({len(bayat)}): " + " · ".join(
            f"{k.split('::')[-1]} {izin}→{yeni}" for k, yeni, izin in bayat[:3])
    print(f"✅ {sunan} tipin hepsi tabanında · yeni zincir yok{ek}")
    if bayat:
        print("   TABAN sözlüğündeki bu sayılar İNDİRİLMELİ (yalnız iner, asla çıkmaz):")
        for k, yeni, izin in bayat:
            print(f"     {k}: {izin} → {yeni}")
    return 0


sys.exit(main())

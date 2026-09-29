#!/usr/bin/env python3
"""
ALTIN YASASI NÖBETİ — brandGold "yalnız KAZANILANA" ayrılmış bir aksandır
(2026-08-22, envanter kalemi PK-gorsel-22)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`Color.brandGold` (SEMBOL: `Extensions&Enums/Color.swift` → `static let
brandGold`) oyunun "bunu KAZANDIN" aksanı. Beş ayrı gerek aynı yasayı ayrı
ayrı tekrar ediyordu — ve kod içindeki yorumlar da tekrar ediyordu:

  · PurchaseScreen  → *"brandGold YOK — satın-alınan/sahip-olunan ikona
    'kazanıldı' yaldızı verilmez … altın yalnız 5/5 kazanımın dili"*
  · PathLedger      → *"accent = worn.accent … brandGold DEĞİL; satın-alınan
    değere 'kazanıldı' boyası yok"*
  · SideMenuView    → *"kazanılmış unvan brandGold kapsül"*
  · SubscriptionStatus → *"brandGold BURADA meşru: … satın-alınabilir değil"*

Yasa BEŞ YERDE YAZILI ama HİÇBİR YERDE ÖLÇÜLMÜYORDU. Kapı sıfırdı: diskte
`brandGold`/`wornAccent` kelimesini arayan tek bir nöbet yoktu. Ölçülmeyen
bir yasa, yasa değil TEMENNİdir — ve 171 isabet sessizce büyüyebilirdi.

═══ 🔴 NEDEN OTOMATİK SINIFLANDIRICI YOK (ölçülerek reddedildi) ═════════════
İlk tasarım "CTA bağlamını regex ile bul" idi. ÖLÇÜLDÜ ve YANLIŞ ÇIKTI —
bu bölüm bir sonraki geliştirici "yardımcı olayım" diye regex eklemesin diye
duruyor:

  · `PrimaryCTAStyle` her birincil butonda var — `QuestStripView`in ödül
    CLAIM butonu da onu kullanıyor. Marker "satın alma" demiyor, "buton" diyor.
  · `AppLocale.t("purchase.…")` anahtarı "bu ekran mağaza" demek; "bu isabet
    bir satın-alma CTA'sı" DEMEK DEĞİL. `LFADropRatesSection`teki altın bir
    TIER MERDİVENİ rengi (Paragon) — `StreakHubView`dekiyle birebir aynı.
  · YAPISAL deneme de yapıldı: "altın YÜZEY + aynı Button bloğunda satın-alma
    tetiği". SONUÇ SIFIR İSABET — ve sıfır burada VAKUM'du: bu mimaride
    satın-alma tetiği butona KAPANIŞ olarak enjekte ediliyor
    (`PurchaseScreen` → `Button { … action() }`, gerçek `iapManager.purchase`
    ise ViewModel'de). Tetik ile altın YAPISAL OLARAK ayrı dosyalarda.

Yani bağlam dosya adından da, çevre metinden de, blok yapısından da
ÇIKARILAMIYOR. Sınıflandırma ELLE yapıldı ve `altin_yasasi_allow.txt`e
yazıldı; bu nöbet o listeyi ÇİVİLER, yeniden yorumlamaz.

═══ ÇAPA: SATIR DEĞİL SEMBOL ════════════════════════════════════════════════
[[feedback-satir-referansi-curur]] — bulgu satır numarasıyla çapalanmaz.
Her isabet (dosya, KAPSAYAN TİP) çiftine bağlanır; tip adı `struct`/`enum`/
`extension` bildiriminden brace-derinliği 0'da okunur ve refactor'da kaymaz.

Her çapa ayrıca ROL KOVASINA sayılır — deterministik, semantik DEĞİL:
  TINT  = `.foregroundStyle` / `.tint` (metin-ikon tinti)
  YUZEY = `.fill` / `.background` / gradyan / stroke / shadow (SÜSLEME)
  TANIM = `let`/`return` bağlaması

Rol kovası ratchet'in kör noktasını kapatır: bir altın isabeti AYNI tip
içinde metin tintinden bir CTA dolgusuna taşınırsa sayı değişmez ama
TINT→YUZEY kayar ve kapı kırmızı yanar.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
1. 🔴 `SATIN-ALINDI` sınıfına yazılmış her isabet ihlaldir → çıkış 1.
2. 🔴 RATCHET: listede olmayan YENİ çapa, kaybolan çapa, ya da rol kovası
   değişmiş çapa → çıkış 1. Yeni altın kullanımı ELLE kutsanmadan giremez.
3. `SUPHELI` sınıfı HER KOŞUDA basılır ve sayılır; büyüyemez (ratchet aynen
   uygulanır) ama tek başına kırmızı yakmaz — hükmü Reader verir.
   Escalation: `--suphe-kirmizi`.

Kullanım:
  python3 tools/numbers/altin_yasasi_guard.py --sinifla   # 1. koşu: rapor
  python3 tools/numbers/altin_yasasi_guard.py             # kapı (ratchet)
  python3 tools/numbers/altin_yasasi_guard.py --suphe-kirmizi

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
# 🔴 TARAMA YALNIZ ./CryptoHighway ALTINA DARALTILIR. Depo kökünde `build/`
# altında ~20.900 TÜRETİLMİŞ .swift kopyası var (ölçüldü: repo genelinde
# 21.533 .swift, kaynak ağacında 572). Kök taransaydı sayı patlar, ratchet
# anlamsızlaşırdı — ve "çok isabet buldum" başarı gibi görünürdü.
KAYNAK = IOS_KOK / "CryptoHighway"
TANIM_DOSYA = KAYNAK / "Extensions&Enums" / "Color.swift"
IZIN = Path(__file__).resolve().parent / "altin_yasasi_allow.txt"

TOKEN = "brandGold"
HARIC = ("/build/", "DerivedData", "/Pods/", "/.build/")

SINIFLAR = ("KAZANILDI", "NOTR-KROM", "OLU-YUZEY", "TANIM", "SUPHELI", "SATIN-ALINDI")

TIP_BILDIRIMI = re.compile(
    r"^(?:@\w+\s+)*(?:public |private |internal |fileprivate |final |)*"
    r"(?:struct|class|enum|extension|actor|protocol)\s+([A-Za-z_]\w*)"
)
ROL_TINT = re.compile(r"\.foregroundStyle|\.tint\(|\.foregroundColor")
ROL_YUZEY = re.compile(
    r"\.fill\(|\.background\(|\.strokeBorder|\.stroke\(|gradientColors|"
    r"colors:\s*\[|LinearGradient|RadialGradient|\.shadow\(|glowShadow|"
    r"cardStyle|brandChipBackground|accent:"
)


def kodu_ayikla(src: str) -> str:
    """Yorumları söker, SATIR SAYISINI KORUR (blok yorumu \n ile dolar).

    Yorum sökücü olmadan sayı 263/68 çıkıyor; sökücüyle 171/47. Aradaki 92
    isabetin TAMAMI yorum metni — yani yasayı ANLATAN cümleler. Onları ihlal
    saymak, yasayı yazmayı cezalandırmak olurdu.
    """
    src = re.sub(r"/\*[\s\S]*?\*/", lambda m: "\n" * m.group(0).count("\n"), src)
    cikti = []
    for satir in src.split("\n"):
        i = satir.find("//")
        if i < 0:
            cikti.append(satir)
            continue
        once = satir[:i]
        # Tek sayıda tırnak = "//" bir STRING'in içinde (URL vb.) — sökme.
        cikti.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(cikti)


def kapsayan_tipler(satirlar: list[str]) -> list[str]:
    """Her satır için brace-derinliği 0'da açılmış en son tip adı."""
    derinlik = 0
    simdiki = "<dosya>"
    sonuc = []
    for satir in satirlar:
        if derinlik == 0:
            m = TIP_BILDIRIMI.match(satir.strip())
            if m:
                simdiki = m.group(1)
        sonuc.append(simdiki)
        derinlik += satir.count("{") - satir.count("}")
        if derinlik < 0:
            derinlik = 0
    return sonuc


def rol(satir: str) -> str:
    if ROL_TINT.search(satir):
        return "TINT"
    if ROL_YUZEY.search(satir):
        return "YUZEY"
    return "TANIM"


def olc() -> tuple[dict[tuple[str, str], dict[str, int]], int, int, int]:
    """(çapa → rol sayaçları), yorumsuz_isabet, yorumsuz_dosya, naif_isabet."""
    capalar: dict[tuple[str, str], dict[str, int]] = {}
    yorumsuz = 0
    naif = 0
    dosyalar: set[str] = set()
    for yol in sorted(KAYNAK.rglob("*.swift")):
        if any(p in str(yol) for p in HARIC):
            continue
        ham = yol.read_text(encoding="utf-8", errors="replace")
        # M1-E E1-7: `rdlAltinMetin` altının METİN/GLİF rolüdür (koyu temada
        # `brandGold`un ta kendisi, açık temada M0 amber kuralı). Yasa rengin
        # ADINI değil altının YERİNİ sayar; rol adı da aynı hesaba girer,
        # yoksa 73 tint çapası "kayboldu" görünürdü.
        ham = ham.replace("rdlAltinMetin", TOKEN)
        if TOKEN not in ham:
            continue
        naif += ham.count(TOKEN)
        satirlar = kodu_ayikla(ham).split("\n")
        tipler = kapsayan_tipler(satirlar)
        rel = str(yol.relative_to(KAYNAK))
        for i, satir in enumerate(satirlar):
            n = satir.count(TOKEN)
            if not n:
                continue
            yorumsuz += n
            dosyalar.add(rel)
            kova = capalar.setdefault((rel, tipler[i]), {"TINT": 0, "YUZEY": 0, "TANIM": 0})
            kova[rol(satir)] += n
    return capalar, yorumsuz, len(dosyalar), naif


def izin_oku() -> tuple[dict[tuple[str, str], tuple[str, dict[str, int], str]], list[str]]:
    kayitlar: dict[tuple[str, str], tuple[str, dict[str, int], str]] = {}
    hatalar: list[str] = []
    for ham in IZIN.read_text(encoding="utf-8").split("\n"):
        satir = ham.strip()
        if not satir or satir.startswith("#"):
            continue
        parca = satir.split("|", 4)
        if len(parca) != 5:
            hatalar.append(f"bozuk satır (5 alan bekleniyor): {satir[:70]}")
            continue
        sinif, dosya, sembol, roller, gerekce = (p.strip() for p in parca)
        if sinif not in SINIFLAR:
            hatalar.append(f"bilinmeyen sınıf '{sinif}': {dosya}")
            continue
        try:
            t, y, d = (int(x) for x in roller.split(","))
        except ValueError:
            hatalar.append(f"bozuk rol kovası '{roller}': {dosya}")
            continue
        kayitlar[(dosya, sembol)] = (sinif, {"TINT": t, "YUZEY": y, "TANIM": d}, gerekce)
    return kayitlar, hatalar


def vakum_korumasi(yorumsuz: int, dosya: int, naif: int, beklenen: int) -> list[str]:
    """🔴 Aracın BAŞARISIZLIĞI başarısıyla aynı şekle sahip olabilir.

    Bu kapının İLK işi kendi ölçümünün GERÇEKTEN yapıldığını kanıtlamaktır;
    'sıfır ihlal' ile 'hiç bakamadım' burada aynı görünürdü.
    """
    hatalar: list[str] = []

    if not KAYNAK.is_dir():
        hatalar.append(f"kaynak ağacı YOK: {KAYNAK} — 'bakamadım' ile 'temiz' aynı değildir.")
        return hatalar
    if not TANIM_DOSYA.exists():
        hatalar.append(f"{TANIM_DOSYA.name} YOK — ölçülen tanım kayıp.")
        return hatalar
    if f"static let {TOKEN}" not in TANIM_DOSYA.read_text(encoding="utf-8", errors="replace"):
        hatalar.append(
            f"`static let {TOKEN}` tanımı Color.swift'te BULUNAMADI — token yeniden "
            "adlandırılmış olabilir; bu nöbet artık YANLIŞ ŞEYİ ölçüyor."
        )

    # Yorum sökücü GERÇEKTEN çalışıyor mu? (kendi kurulumunu değil, aracı sınar)
    deneme = kodu_ayikla('// Color.brandGold yorum\n/* Color.brandGold blok */\nlet a = Color.brandGold\n')
    if deneme.count(TOKEN) != 1:
        hatalar.append(
            f"YORUM SÖKÜCÜ BOZUK: sentetik denemede {deneme.count(TOKEN)} isabet "
            "bulundu, 1 bekleniyordu."
        )
    if kodu_ayikla('let u = "http://x/brandGold"').count(TOKEN) != 1:
        hatalar.append("YORUM SÖKÜCÜ BOZUK: string içindeki '//' yorum sanıldı.")

    # 🔴 Sökücü çalışmıyorsa naif sayı ile aynı çıkar → yasa yorumları ihlal sayılır.
    if naif == yorumsuz:
        hatalar.append(
            f"YORUM SÖKÜCÜ ETKİSİZ: naif ({naif}) ile sökülmüş ({yorumsuz}) sayı AYNI. "
            "Yasayı ANLATAN yorum satırları ihlal olarak sayılıyor — RET."
        )

    # 🔴 TABAN: tarama çöktüyse sayı sıfıra yakınsar ve 'ihlal yok' der.
    if yorumsuz < 100 or dosya < 30:
        hatalar.append(
            f"TARAMA ÇÖKTÜ: {yorumsuz} isabet / {dosya} dosya bulundu (taban 100/30). "
            "Yol yanlış ya da kaynak ağacı taşınmış — 'sıfır ihlal' burada iyi haber DEĞİL."
        )

    # 🔴 Tarama build/ altına kaydıysa sayı patlar (orada ~20.900 türetilmiş kopya var).
    if yorumsuz > beklenen + 500:
        hatalar.append(
            f"TARAMA KAPSAMI PATLADI: {yorumsuz} isabet (izin listesi {beklenen}). "
            "Tarama türetilmiş kopyalara (build/, DerivedData) kaymış olabilir."
        )
    return hatalar


def main() -> int:
    ap = argparse.ArgumentParser(add_help=True)
    ap.add_argument("--sinifla", action="store_true",
                    help="1. koşu: TÜM isabetleri dosya+sembol+rol ile bas, bloklama.")
    ap.add_argument("--suphe-kirmizi", action="store_true",
                    help="SUPHELI sınıfını da ihlal say (Reader hüküm verdiğinde).")
    # `--strict` KASITLI NO-OP: tools/nobetler.sh bir nöbet dosyasında bu
    # dizgiyi görürse bayrağı otomatik geçiriyor. Kabul edilmezse argparse
    # çıkış 2 verir ve nöbet "kırmızı" görünür — kusur olmadan. Davranış
    # varsayılanla BİREBİR aynıdır; sertleştirme `--suphe-kirmizi` iledir.
    ap.add_argument("--strict", action="store_true", help="no-op (nobetler.sh uyumu).")
    arg = ap.parse_args()

    if not IZIN.exists():
        print(f"🔴 İZİN LİSTESİ YOK: {IZIN.name} — sınıflandırma yapılmadan kapı kurulamaz.")
        return 1

    kayitlar, liste_hatalari = izin_oku()
    beklenen_toplam = sum(sum(r[1].values()) for r in kayitlar.values())
    capalar, yorumsuz, dosya, naif = olc()

    # ── 🔴 VAKUM ÖNCE
    vakum = vakum_korumasi(yorumsuz, dosya, naif, beklenen_toplam)
    print(f"   ölçüm: yorum sökülmüş {TOKEN} isabet: {yorumsuz} / dosya: {dosya} "
          f"(naif {naif} — yorumlarda {naif - yorumsuz} anlatım)")
    if vakum:
        print(f"🔴 VAKUM KORUMASI: {len(vakum)}")
        for h in vakum:
            print(f"   ✕ {h}")
        return 1
    if liste_hatalari:
        print(f"🔴 İZİN LİSTESİ BOZUK: {len(liste_hatalari)}")
        for h in liste_hatalari:
            print(f"   ✕ {h}")
        return 1

    # ── SINIFLANDIRMA MODU (1. koşu) — bloklamaz, elle işaretlemek için basar.
    if arg.sinifla:
        print(f"\n══ ALTIN YASASI — SINIFLANDIRMA RAPORU ({len(capalar)} çapa / {yorumsuz} isabet) ══")
        for (d, s), rl in sorted(capalar.items()):
            sinif = kayitlar.get((d, s), ("<SINIFLANDIRILMAMIŞ>", None, ""))[0]
            print(f"  {sinif:<16} {d}  [{s}]  "
                  f"TINT={rl['TINT']} YUZEY={rl['YUZEY']} TANIM={rl['TANIM']}")
        eksik = [k for k in capalar if k not in kayitlar]
        print(f"\n  sınıflandırılmamış çapa: {len(eksik)}")
        return 0

    # ── KAPI MODU
    ihlaller: list[str] = []
    supheli: list[str] = []

    olculen = set(capalar)
    listelenen = set(kayitlar)

    # 2. RATCHET — listede olmayan YENİ çapa.
    for d, s in sorted(olculen - listelenen):
        rl = capalar[(d, s)]
        ihlaller.append(
            f"YENİ ÇAPA (kutsanmamış altın): {d} [{s}] "
            f"TINT={rl['TINT']} YUZEY={rl['YUZEY']} TANIM={rl['TANIM']} — "
            f"`{TOKEN}` buraya izin listesinden geçmeden girdi. Altın 'KAZANILDI' "
            "der; bu yüzeyin neyi kazandırdığı elle sınıflandırılmalı."
        )

    # 2. RATCHET — kaybolan çapa (liste bayatladı ya da isabet TAŞINDI).
    for d, s in sorted(listelenen - olculen):
        sinif, rl, _ = kayitlar[(d, s)]
        ihlaller.append(
            f"KAYIP ÇAPA: {d} [{s}] ({sinif}, {sum(rl.values())} isabet) artık YOK. "
            "İsabet silindiyse satır izin listesinden çıkarılmalı; TAŞINDIYSA "
            "yeni yeri kutsanmalı — sessizce kaymasına izin verilmez."
        )

    # 2. RATCHET — rol kovası kayması (aynı tip içinde tint → CTA dolgusu).
    for anahtar in sorted(olculen & listelenen):
        d, s = anahtar
        sinif, beklenen_rol, gerekce = kayitlar[anahtar]
        gercek = capalar[anahtar]
        if gercek != beklenen_rol:
            ihlaller.append(
                f"ROL KAYMASI: {d} [{s}] beklenen "
                f"TINT={beklenen_rol['TINT']} YUZEY={beklenen_rol['YUZEY']} TANIM={beklenen_rol['TANIM']}"
                f" → ölçülen TINT={gercek['TINT']} YUZEY={gercek['YUZEY']} TANIM={gercek['TANIM']}. "
                "Altının ROLÜ değişti (metin tinti ↔ yüzey süslemesi): kutsanan kullanım bu değildi."
            )
        # 1. SATIN-ALINDI = doğrudan ihlal.
        if sinif == "SATIN-ALINDI":
            ihlaller.append(
                f"ALTIN YASASI İHLALİ: {d} [{s}] — {gerekce}"
            )
        if sinif == "SUPHELI":
            supheli.append(f"{d} [{s}] ({sum(gercek.values())} isabet) — {gerekce}")

    # ── SUPHELI HER KOŞUDA GÖRÜNÜR. Sessiz kova olmaz: ratchet ona da uygulanır
    # (yukarıda), yani büyüyemez; ama hükmü Reader verir, nöbet vermez.
    if supheli:
        print(f"\n⚠ SUPHELI — HÜKÜM BEKLİYOR: {len(supheli)} çapa")
        for x in supheli:
            print(f"   ⚠ {x}")
        print("   → Soru şuydu: 'Gold' PARA BİRİMİNİN kendi rengi, satın-alma")
        print("     yüzeyinde altın olarak görünebilir mi?")
        print("   ✅ HÜKÜM VERİLDİ (SKILL, 2026-09-08) — NESNE ile EYLEM AYRILIR:")
        print("     · NESNE (jeton, miktar, teslim onayı) → ALTIN KALIR. Bir şeyin")
        print("       resmi, o şeyin NASIL elde edildiği hakkında iddia değildir.")
        print("     · EYLEM KROMASI (CTA dolgusu, rozet, kart aksanı) → AMBER.")
        print("       Bunlar 'bu eylem ödüllendiricidir' der; yasanın yasakladığı")
        print("       iddia tam olarak budur (GEREK-2816).")
        print("   ⚠ ÖNCEKİ SATIR 'Hüküm Reader'ındır' DİYORDU — YETKİ TESTİ bunu")
        print("     reddetti: renk semantiği KADRAJDIR ⇒ SKILL karar verir, Reader'ın")
        print("     VETO hakkı vardır. Reader'a giden dördüncü bir yol yoktur.")
        print("   ⓘ Kalan şüpheli, KAYITLI bir Reader kararı taşıyor (GoldContent")
        print("     Vault ambiyansı: 'yapısal doktrin sızıntısı REVERT EDİLDİ').")
        if arg.suphe_kirmizi:
            ihlaller.extend(f"SUPHELI (escalation açık): {x}" for x in supheli)

    if ihlaller:
        print(f"\n🔴 ALTIN YASASI: {len(ihlaller)} İHLAL\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print(f"✅ ALTIN YASASI TEMİZ  ({len(capalar)} çapa / {yorumsuz} isabet / {dosya} dosya)")
    print(f"   · SATIN-ALINDI sınıfında isabet YOK")
    print(f"   · ratchet tutuyor: yeni/kayıp çapa yok, rol kovası kaymadı")
    print(f"   · SUPHELI (hüküm bekleyen): {len(supheli)} çapa — yukarıda listelendi")
    return 0


if __name__ == "__main__":
    sys.exit(main())

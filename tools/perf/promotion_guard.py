#!/usr/bin/env python3
"""
PROMOSYON NÖBETİ — 120Hz izni + Release optimizasyonu REGRESYON KİLİDİ
(2026-08-22, PK-teknik-11)

═══ BU NÖBET BİR KUSUR KAPATMIYOR ═══════════════════════════════════════════
Dürüst olmak gerekirse: land ettiği gün İKİ ayar da DOĞRUYDU (ölçüldü —
Info.plist SEMBOL `CADisableMinimumFrameDurationOnPhone` = `<true/>`;
project.pbxproj Release yapılandırmasında `SWIFT_OPTIMIZATION_LEVEL = "-O"`).
Bu bir düzeltme DEĞİL, bir KİLİTTİR: ikisi de tek satırlık, sessiz, ve
BOZULDUĞUNDA HİÇBİR TEST KIRILMAZ.

Bozulmanın şekli budur ve bu yüzden kapı gerekir:
  · `CADisableMinimumFrameDurationOnPhone` düşerse iPhone ProMotion cihazda
    uygulama 60Hz'e KİLİTLENİR. Derleme geçer, testler yeşildir, ekran açılır
    — yalnız oyun yarı akıcılıkta koşar. [[feedback_performance_budget]]
    8.33 ms bütçesinin ön koşulu bu tek anahtardır; anahtar yoksa bütçenin
    kendisi anlamsızdır.
  · Release `-O` → `-Onone`'a kayarsa App Store'a giden ikili optimizasyonsuz
    çıkar. Yine derleme geçer, yine testler yeşildir.

Her ikisi de [[feedback_vakum_basari]] sınıfıdır: aracın BAŞARISIZLIĞI
başarısıyla aynı şekle sahiptir.

═══ 🔴 KENDİ KURULUMUNU ÖLÇME TUZAĞI ════════════════════════════════════════
project.pbxproj'de `SWIFT_OPTIMIZATION_LEVEL` İKİ KEZ geçer: Debug `-Onone`
ve Release `-O`. Naif bir kapı (`grep -q '"-O"'`) HER İKİ durumda da yeşil
yanar — hatta Release `-Onone`'a düşürülmüş olsa bile, çünkü Debug bloğundaki
`-Onone` metni `"-O"` ile eşleşmez ama başka bir yerdeki `-O` eşleşir. Daha
kötüsü: kapı Debug bloğunu okuyup "optimizasyon yerinde" diyebilir.

Bu yüzden nöbet METİN ARAMAZ, YAPI ÇÖZER: `XCBuildConfiguration` bloklarını
süslü parantez dengesiyle ayırır, her bloğun `name = …;` alanını okur, ve
ayarı HANGİ yapılandırmadan aldığını ÇIKTIYA BASAR. Sahibini de basar
(PBXProject mi PBXNativeTarget mi) — çünkü hedef seviyesindeki bir override
proje seviyesindeki doğruyu sessizce ezebilir.

═══ VE "VAR OLMAK ANLAMLI OLMAK DEĞİLDİR" ═══════════════════════════════════
Info.plist'te doğru anahtarın BULUNMASI, o anahtarın uygulamaya GİRDİĞİ
anlamına gelmez: pbxproj `INFOPLIST_FILE`i başka bir dosyaya çevirirse
okuduğumuz plist ölü bir dosyaya dönüşür ve nöbet yeşil yanmaya devam eder.
[[feedback_var_olmak_anlamli_degil]]. O yüzden köprü de doğrulanır: pbxproj'ün
işaret ettiği plist, ölçtüğümüz plist OLMAK ZORUNDA.

═══ VAKUM ÇAPASI SENTETİKTİR, GÜNÜN DURUMU DEĞİL ════════════════════════════
Bir kapı bugünkü duruma çapalanırsa (`"iki blok bulmalıyım"`) yarın bir
yapılandırma eklendiğinde ölür. Bu nöbetin çözücüsü, main()'den ÖNCE, ELDE
YAZILMIŞ sahte bir pbxproj parçası üzerinde sınanır: Debug'ı `-O`, Release'i
`-Onone` yapan ve Release bloğuna YORUM içinde bir `-O` saklayan bir tuzak.
Çözücü "Release = -Onone" demezse nöbet DAHA BAŞLAMADAN kırmızı düşer.
[[feedback_satir_referansi_curur]] gereği tüm çapalar SEMBOL'dür.

Çıkış kodu: ihlal ya da ölçememe varsa 1.
"""
from __future__ import annotations

import plistlib
import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
PLIST = IOS_KOK / "CryptoHighway" / "Info.plist"
PBXPROJ = IOS_KOK / "CryptoHighway.xcodeproj" / "project.pbxproj"

# 120Hz'in ön koşulu — yokluğunda ProMotion cihaz 60Hz'e kilitlenir.
HZ_ANAHTAR = "CADisableMinimumFrameDurationOnPhone"
# Release'de kabul edilen optimizasyon seviyeleri. `-Onone` BURADA DEĞİL.
OPTIMIZE_SEVIYELER = {"-O", "-Osize", "-Owholemodule"}


def blok(metin: str, bas: int) -> str:
    """`bas` indisindeki `{`den başlayarak süslü parantez dengesiyle blok okur."""
    d = 0
    for i in range(bas, len(metin)):
        if metin[i] == "{":
            d += 1
        elif metin[i] == "}":
            d -= 1
            if d == 0:
                return metin[bas : i + 1]
    return ""


def yapilandirmalar(pbx: str) -> list[dict]:
    """Her `XCBuildConfiguration` bloğunu (kimlik, ad, optimizasyon) olarak çözer.

    ⚠ `name = …;` blok sonunda, `buildSettings = { … }` kapandıktan SONRA
    gelir; o yüzden bloğun SON `name` eşleşmesi alınır. Ayarlar da yalnız
    SATIR BAŞINDA (öncesinde boşluk dışında hiçbir şey yokken) kabul edilir —
    `/* … */` içine alınmış bir satır ayar SAYILMAZ. Bir yorum kodu taklit
    edebilir; bu depoda bir yorum metni bir nöbetin sınırını 47 satır
    kaydırmıştı.
    """
    cikti: list[dict] = []
    for m in re.finditer(
        r"([0-9A-Fa-f]{24})\s*/\*[^*]*\*/\s*=\s*\{\s*isa = XCBuildConfiguration;",
        pbx,
    ):
        b = blok(pbx, pbx.index("{", m.start()))
        if not b:
            continue
        adlar = re.findall(r"(?m)^[ \t]*name = ([A-Za-z0-9_]+);", b)
        opt = re.findall(
            r'(?m)^[ \t]*SWIFT_OPTIMIZATION_LEVEL = "?([^";\n]+)"?;',
            b,
        )
        cikti.append(
            {
                "kimlik": m.group(1),
                "ad": adlar[-1] if adlar else "",
                "opt": sorted(set(opt)),
            }
        )
    return cikti


def sahipler(pbx: str) -> dict[str, str]:
    """Yapılandırma kimliği → onu tutan listenin sahibi (PBXProject / hedef).

    Bir hedef seviyesi override, proje seviyesindeki doğruyu sessizce ezer;
    bu yüzden ayarın HANGİ katmandan geldiği çıktıya basılır.
    """
    harita: dict[str, str] = {}
    for m in re.finditer(
        r"/\* Build configuration list for ([^*]+?) \*/\s*=\s*\{\s*isa = XCConfigurationList;",
        pbx,
    ):
        b = blok(pbx, pbx.index("{", m.start()))
        for kimlik in re.findall(r"([0-9A-Fa-f]{24})\s*/\*", b):
            harita[kimlik] = m.group(1).strip()
    return harita


# ═══ SENTETİK VAKUM ÇAPASI ═══════════════════════════════════════════════════
# Deponun bugünkü hâlinden BAĞIMSIZ. Tuzak üç yönlü:
#   · Debug `-O`   → çözücü "bir yerde -O gördüm" diyip yeşil kalamaz
#   · Release `-Onone` → ad'a göre okumak ZORUNDA
#   · Release bloğunda YORUM içinde `-O` → yorum ayar sayılamaz
SENTETIK_PBX = """
/* Begin XCBuildConfiguration section */
\t\tAAAAAAAAAAAAAAAAAAAAAAAA /* Debug */ = {
\t\t\tisa = XCBuildConfiguration;
\t\t\tbuildSettings = {
\t\t\t\tSWIFT_OPTIMIZATION_LEVEL = "-O";
\t\t\t};
\t\t\tname = Debug;
\t\t};
\t\tBBBBBBBBBBBBBBBBBBBBBBBB /* Release */ = {
\t\t\tisa = XCBuildConfiguration;
\t\t\tbuildSettings = {
/*\t\t\t\tSWIFT_OPTIMIZATION_LEVEL = "-O"; */
\t\t\t\tSWIFT_OPTIMIZATION_LEVEL = "-Onone";
\t\t\t};
\t\t\tname = Release;
\t\t};
/* End XCBuildConfiguration section */
"""


def cozucu_sinavi() -> str:
    """Çözücü sentetik tuzakta doğru cevabı vermezse nöbetin kendisi sağırdır."""
    y = {k["ad"]: k["opt"] for k in yapilandirmalar(SENTETIK_PBX)}
    if sorted(y) != ["Debug", "Release"]:
        return f"sentetik pbxproj'de bloklar çözülemedi: {sorted(y)}"
    if y["Debug"] != ["-O"]:
        return f"sentetik Debug yanlış okundu: {y['Debug']}"
    if y["Release"] != ["-Onone"]:
        return (
            f"sentetik Release yanlış okundu: {y['Release']} — çözücü ya adı "
            "yok sayıyor ya yorumdaki ayarı gerçek sayıyor."
        )
    return ""


def main() -> int:
    # ── 0. Nöbetin kendi sağırlık sınavı (durumdan bağımsız)
    hata = cozucu_sinavi()
    if hata:
        print(f"🔴 NÖBET SAĞIR: {hata}")
        return 1

    if not PLIST.exists():
        print(f"🔴 ÖLÇÜLEMEDİ: {PLIST} yok — yol yanlış ya da dosya taşınmış.")
        return 1
    if not PBXPROJ.exists():
        print(f"🔴 ÖLÇÜLEMEDİ: {PBXPROJ} yok — yol yanlış ya da dosya taşınmış.")
        return 1

    ihlaller: list[str] = []

    # ── 1. 120Hz izni (Info.plist)
    try:
        with PLIST.open("rb") as f:
            plist = plistlib.load(f)
    except Exception as e:  # bozuk XML de "ölçülemedi"dir, "temiz" değil
        print(f"🔴 ÖLÇÜLEMEDİ: Info.plist çözülemedi — {e}")
        return 1
    if not isinstance(plist, dict) or not plist:
        print("🔴 VAKUM: Info.plist boş ya da sözlük değil.")
        return 1

    hz = plist.get(HZ_ANAHTAR, "__YOK__")
    if hz == "__YOK__":
        ihlaller.append(
            f"Info.plist'te `{HZ_ANAHTAR}` YOK — ProMotion cihazda uygulama "
            "60Hz'e kilitlenir. Derleme geçer, testler yeşil kalır, oyun yarı "
            "akıcılıkta koşar."
        )
    elif hz is not True:
        ihlaller.append(
            f"`{HZ_ANAHTAR}` = {hz!r} (tip {type(hz).__name__}) — `<true/>` "
            "OLMAK ZORUNDA. `<false/>` ya da \"true\" metni 120Hz'i AÇMAZ."
        )

    # ── 2. Release optimizasyonu (project.pbxproj) — ADA göre, metne göre değil
    pbx = PBXPROJ.read_text(encoding="utf-8", errors="replace")
    yapl = yapilandirmalar(pbx)
    if not yapl:
        print("🔴 VAKUM: hiç `XCBuildConfiguration` bloğu çözülemedi — pbxproj "
              "biçimi değişmiş olabilir. 'İhlal yok' burada iyi haber DEĞİLDİR.")
        return 1

    sahip = sahipler(pbx)
    bildirenler = [k for k in yapl if k["opt"]]
    if not bildirenler:
        ihlaller.append(
            "HİÇBİR yapılandırma `SWIFT_OPTIMIZATION_LEVEL` bildirmiyor — ayar "
            "silinmişse Xcode varsayılanına düşer ve bu sessiz bir karardır."
        )

    release_bildiren = [k for k in bildirenler if k["ad"] == "Release"]
    if not release_bildiren:
        ihlaller.append(
            "Release yapılandırmalarının HİÇBİRİ `SWIFT_OPTIMIZATION_LEVEL` "
            "bildirmiyor — App Store'a giden ikilinin optimizasyonu ölçülemez."
        )
    for k in release_bildiren:
        if len(k["opt"]) > 1:
            ihlaller.append(
                f"Release yapılandırması {k['kimlik']} `SWIFT_OPTIMIZATION_LEVEL`i "
                f"BİRDEN ÇOK değerle bildiriyor: {k['opt']} — hangisinin kazandığı "
                "okunamaz."
            )
        for v in k["opt"]:
            if v not in OPTIMIZE_SEVIYELER:
                ihlaller.append(
                    f"Release ({sahip.get(k['kimlik'], '?')}) "
                    f"`SWIFT_OPTIMIZATION_LEVEL = \"{v}\"` — mağazaya giden ikili "
                    f"optimizasyonsuz çıkar. Kabul edilen: {sorted(OPTIMIZE_SEVIYELER)}."
                )

    # ── 3. KÖPRÜ: okuduğumuz plist gerçekten UYGULAMAYA giren plist mi?
    # K47'den beri projede ikinci hedef var (ReaderNisani widget
    # extension'ı — kendi Info.plist'i meşru). Bu nöbet 120fps kilidini
    # ANA OYUNUN plist'inde ölçer; ölçülen dosyaya işaret eden EN AZ BİR
    # INFOPLIST_FILE satırı aranır, extension satırları ihlal değildir.
    plist_yollari = sorted(set(re.findall(r"(?m)^[ \t]*INFOPLIST_FILE = ([^;\n]+);", pbx)))
    if not plist_yollari:
        ihlaller.append(
            "pbxproj'de `INFOPLIST_FILE` YOK — okunan Info.plist uygulamaya "
            "girmiyor olabilir; anahtarın VAR OLMASI anlamlı olması demek değildir."
        )
    else:
        cozulenler = [
            (IOS_KOK / y.strip().strip('"')).resolve() for y in plist_yollari
        ]
        if PLIST.resolve() not in cozulenler:
            ihlaller.append(
                f"Hiçbir `INFOPLIST_FILE` ölçtüğümüz {PLIST.name} dosyasına "
                f"işaret etmiyor (bulunanlar: {plist_yollari}) — bu nöbet "
                "ölü bir dosyayı ölçüyor."
            )

    # ── HÜKÜM
    if ihlaller:
        print(f"🔴 PROMOSYON KİLİDİ KIRIK: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        print("\n   ⓘ okunan yapılandırmalar:")
        for k in yapl:
            if k["opt"]:
                print(f"        · {k['ad']:<8} {sahip.get(k['kimlik'], '?')} → {k['opt']}")
        return 1

    print("✅ PROMOSYON KİLİDİ SAĞLAM")
    print(f"   · Info.plist `{HZ_ANAHTAR}` = True (120Hz izni açık)")
    # 🔴 HANGİ yapılandırmadan okundu — bu satır olmadan nöbet kendi
    #    kurulumunu ölçüyor olabilir (Debug bloğu Release sanılabilir).
    for k in yapl:
        if k["opt"]:
            print(
                f"   · SWIFT_OPTIMIZATION_LEVEL [{k['ad']}] "
                f"{sahip.get(k['kimlik'], '?')} → {k['opt'][0]}"
            )
    print(f"   · köprü: INFOPLIST_FILE {plist_yollari} → ölçülen dosyanın ta kendisi")
    print("   ⚠ KAPSAM: yalnız bu iki ayar. Diğer ship-time ayarları görülmez.")
    return 0


if __name__ == "__main__":
    sys.exit(main())

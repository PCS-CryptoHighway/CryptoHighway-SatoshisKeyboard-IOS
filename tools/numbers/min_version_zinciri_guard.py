#!/usr/bin/env python3
"""
minVersion ZİNCİRİ NÖBETİ — sahadaki bozuk build'i durduran tek kol (2026-08-22)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Sunucu `/app-info/IOS` ucundan `minVersion` gönderiyordu. Model alanı da
vardı (`AppInfoService.swift` → `let minVersion: String`). Zincir yine de
İKİ YERDEN birden kopuktu ve kimse fark etmemişti:

    grep -rn "minVersion"   --include='*.swift' CryptoHighway/  → 1 isabet
    grep -rn "getAppInfo("  --include='*.swift' CryptoHighway/  → tanım + servis

Yani (1) `AppInfoViewModel.getAppInfo()` HİÇBİR YERDEN çağrılmıyordu,
(2) çağrılsaydı bile `minVersion` hiçbir yerde OKUNMUYORDU. Sahaya bozuk bir
build çıktığında onu durduracak TEK mekanizma ölüydü — ve ölü olduğu hiçbir
testten, hiçbir kapıdan geçmiyordu. Var olmak anlamlı olmak değildir.

═══ NEDEN BU NÖBET "SEMBOL ARAYAN" BİR NÖBET DEĞİL ══════════════════════════
Bir kapı kendi kurulumunu ölçmemeli. `isBelowMinVersion` adının dosyada
GEÇMESİ, karşılaştırmanın DOĞRU olduğunu göstermez — en tehlikeli hâli tam da
"var ama yanlış"tır:

    "1.10.0" < "1.9.0"   → sözlük sırasına göre DOĞRU  ('1' < '9')
    "10.0.0" < "9.0.0"   → sözlük sırasına göre DOĞRU

Bu iki satır string karşılaştırmasıyla yazılmış bir zorla-güncelleme kolunu
İKİ YÖNDE birden yanıltır: gerçekten eski build kapıdan geçer, güncel oyuncular
topluca ekrandan atılır. O yüzden bu nöbet metni okumakla yetinmez —
`SemanticVersion` enum'ını kaynaktan SÖKER, `swiftc` ile DERLER ve on iki
vakayı GERÇEKTEN KOŞAR.

═══ NÖBET KENDİ DİŞİNİ HER KOŞUDA KANITLAR ══════════════════════════════════
Bir aracın başarısızlığı başarısıyla aynı şekle sahip olabilir. Bu yüzden
harness, gerçek kaynağı koşmadan ÖNCE bilerek BOZUK bir sürümü (düz string
karşılaştırması) aynı vakalarla koşar ve onun KIRMIZI vermesini şart koşar.
Kırmızı vermezse nöbet kendini kör ilan eder. Mutasyon kanıtı elle değil,
her koşuda otomatik üretilir.

Çıkış kodu: zincirin herhangi bir halkası kopuksa 1.
"""
from __future__ import annotations

import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"
VM = KAYNAK / "ViewModel" / "AppInfoViewModel.swift"

# Sürüm alanlarının DÜZ STRING olarak karşılaştırılması — bu nöbetin sebebi.
STRING_KARSILASTIRMA = re.compile(
    r"\b(?:minVersion|currentVersion|localAppVersion|localBuildNumber)\s*[<>]=?[^=]"
    r"|[<>]=?\s*(?:\w+\??\.)?(?:minVersion|currentVersion|localAppVersion|localBuildNumber)\b"
)

# Sökülecek saf-mantık bloğu.
ENUM_BASI = "enum SemanticVersion {"

# ─────────────────────────────────────────────────────────────────────────────
# Harness: sökülen enum'a KOŞTURULACAK vakalar. Her satır bir kusur hikâyesi.
VAKALAR_SWIFT = r"""
struct Vaka {
    let simdi: String?
    let gereken: String?
    let bekleniyor: Bool
    let neden: String
}

let vakalar: [Vaka] = [
    Vaka(simdi: "1.9.0",  gereken: "1.10.0", bekleniyor: true,
         neden: "STRING KATİLİ: sözlük sırası '1.9.0' > '1.10.0' der"),
    Vaka(simdi: "10.0.0", gereken: "9.0.0",  bekleniyor: false,
         neden: "STRING KATİLİ: sözlük sırası '10.0.0' < '9.0.0' der"),
    Vaka(simdi: "1.10.0", gereken: "1.9.0",  bekleniyor: false,
         neden: "onuncu minor dokuzuncunun ÜSTÜNDEDİR"),
    Vaka(simdi: "1.2.3",  gereken: "1.2.4",  bekleniyor: true,
         neden: "patch farkı yakalanmalı"),
    Vaka(simdi: "0.9.9",  gereken: "1.0.0",  bekleniyor: true,
         neden: "major farkı yakalanmalı"),
    Vaka(simdi: "1.2.3",  gereken: "1.2.3",  bekleniyor: false,
         neden: "eşit sürüm KAPIDAN GEÇER"),
    Vaka(simdi: "2.0",    gereken: "2.0.0",  bekleniyor: false,
         neden: "eksik bileşen 0 sayılır — '2.0' ile '2.0.0' aynıdır"),
    Vaka(simdi: "1.2.3",  gereken: "",       bekleniyor: false,
         neden: "FAIL-OPEN: boş seed TÜM oyuncuları kilitlemez"),
    Vaka(simdi: "1.2.3",  gereken: nil,      bekleniyor: false,
         neden: "FAIL-OPEN: cevap gelmeden kimse ekrandan atılmaz"),
    Vaka(simdi: "1.2.3",  gereken: "latest", bekleniyor: false,
         neden: "FAIL-OPEN: ayrıştırılamayan seed kapıyı KAPATMAZ"),
    Vaka(simdi: "1.2.3",  gereken: "1.2.3.4", bekleniyor: false,
         neden: "FAIL-OPEN: 4 bileşenli seed kapıyı KAPATMAZ"),
    Vaka(simdi: "Unknown", gereken: "9.9.9", bekleniyor: false,
         neden: "FAIL-OPEN: Bundle okunamazsa (localAppVersion='Unknown') geçer"),
]

var kirmizi = 0
for v in vakalar {
    let sonuc = SemanticVersion.isBelow(v.simdi, v.gereken)
    if sonuc != v.bekleniyor {
        kirmizi += 1
        let s = v.simdi ?? "nil"
        let g = v.gereken ?? "nil"
        print("VAKA-KIRMIZI | simdi=\(s) gereken=\(g) → \(sonuc), beklenen \(v.bekleniyor) | \(v.neden)")
    }
}
exit(kirmizi == 0 ? 0 : 1)
"""

# Bilerek BOZUK sürüm — harness'ın dişini her koşuda kanıtlar.
BOZUK_ENUM = r"""
enum SemanticVersion {
    static func components(_ raw: String?) -> [Int]? { return nil }
    static func isBelow(_ current: String?, _ required: String?) -> Bool {
        guard let c = current, let r = required else { return false }
        return c < r
    }
}
"""


def kodu_ayikla(src: str) -> str:
    """Yorumları söker. Tırnak paritesi korunur ki string içindeki `//` kesilmesin."""
    src = re.sub(r"/\*[\s\S]*?\*/", "", src)
    cikti = []
    for satir in src.split("\n"):
        i = satir.find("//")
        if i < 0:
            cikti.append(satir)
            continue
        once = satir[:i]
        cikti.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(cikti)


def blok_sok(kod: str, bas: str) -> str | None:
    """`bas` ile başlayan bloğu süslü parantez DENGESİYLE söker."""
    i = kod.find(bas)
    if i < 0:
        return None
    j = kod.find("{", i)
    derinlik = 0
    for k in range(j, len(kod)):
        if kod[k] == "{":
            derinlik += 1
        elif kod[k] == "}":
            derinlik -= 1
            if derinlik == 0:
                return kod[i : k + 1]
    return None


def swift_dosyalari() -> list[Path]:
    return [
        y
        for y in KAYNAK.rglob("*.swift")
        if not any(p in str(y) for p in ("/build/", "DerivedData", "/Pods/"))
    ]


def swift_kos(enum_src: str, swiftc: str) -> tuple[int, str]:
    """Sökülen enum + vakaları derleyip KOŞAR. (çıkış kodu, çıktı) döner."""
    with tempfile.TemporaryDirectory() as d:
        kaynak = os.path.join(d, "main.swift")
        ikili = os.path.join(d, "nobet")
        with open(kaynak, "w", encoding="utf-8") as f:
            f.write("import Foundation\n")
            f.write(enum_src)
            f.write("\n")
            f.write(VAKALAR_SWIFT)
        derle = subprocess.run(
            [swiftc, "-O", "-o", ikili, kaynak],
            capture_output=True,
            text=True,
        )
        if derle.returncode != 0:
            return 2, derle.stderr.strip()
        kosu = subprocess.run([ikili], capture_output=True, text=True)
        return kosu.returncode, (kosu.stdout + kosu.stderr).strip()


def main() -> int:
    dosyalar = swift_dosyalari()
    if len(dosyalar) < 400:
        print(f"🔴 VAKUM: yalnız {len(dosyalar)} Swift dosyası görüldü — yol yanlış.")
        return 1
    if not VM.exists():
        print(f"🔴 VAKUM: {VM} bulunamadı — zincirin kalbi taşınmış olabilir.")
        return 1

    # 🔴 VAKUM: dedektör bilinen POZİTİFİ yakalıyor mu, bilinen NEGATİFİ eliyor mu?
    if not STRING_KARSILASTIRMA.search('return localAppVersion < appInfo.minVersion;'):
        print("🔴 DEDEKTÖR KÖR: düz string karşılaştırması deseni yakalanamadı.")
        return 1
    if STRING_KARSILASTIRMA.search("for i in 0..<3 where simdi[i] != gereken[i] {"):
        print("🔴 DEDEKTÖR GEVŞEK: sayısal bileşen karşılaştırmasını da yakalıyor.")
        return 1
    if blok_sok("enum X {\n  let a = 1\n}\nsonra", "enum X {") != "enum X {\n  let a = 1\n}":
        print("🔴 DEDEKTÖR KÖR: blok sökücü (süslü parantez dengesi) bozuk.")
        return 1

    vm_kod = kodu_ayikla(VM.read_text(encoding="utf-8", errors="replace"))
    ihlaller: list[str] = []

    # ── HALKA 1: karar noktası VAR MI ────────────────────────────────────
    if "isBelowMinVersion" not in vm_kod:
        ihlaller.append(
            "AppInfoViewModel'de `isBelowMinVersion` YOK — sunucunun `minVersion` "
            "cevabını okuyan tek karar noktası kaybolmuş."
        )

    # ── HALKA 2: karşılaştırma SAYISAL mı ────────────────────────────────
    enum_src = blok_sok(vm_kod, ENUM_BASI)
    if enum_src is None:
        ihlaller.append(
            "`enum SemanticVersion` bloğu AppInfoViewModel.swift'te bulunamadı — "
            "saf sürüm mantığı sökülemiyor, dolayısıyla KOŞULAMIYOR."
        )
    else:
        # Argüman listesi genişleyebilir (`omittingEmptySubsequences:`), o yüzden
        # düz metin değil DESEN aranır — literal arama burada bir kez yanılttı.
        if not re.search(r'split\(\s*separator:\s*"\."', enum_src) or "Int(" not in enum_src:
            ihlaller.append(
                "`SemanticVersion` sürümü bileşenlerine AYIRMIYOR "
                "(`.split(separator: \".\")` + `Int(` çifti yok) — "
                "karşılaştırma sayısal olamaz."
            )
    for m in STRING_KARSILASTIRMA.finditer(vm_kod):
        satir_no = vm_kod[: m.start()].count("\n") + 1
        ihlaller.append(
            f"AppInfoViewModel.swift:{satir_no} → sürüm alanı DÜZ STRING olarak "
            f"karşılaştırılıyor: `{m.group(0).strip()}`. "
            f'Sözlük sırası "1.10.0" < "1.9.0" der; kol iki yönde birden yanılır.'
        )

    # ── HALKA 3: zincir bağlı mı (çapraz dosya) ──────────────────────────
    minversion_dosyalari: list[str] = []
    getappinfo_cagiranlar: list[str] = []
    isbelow_okuyanlar: list[str] = []
    prefetch_ihlali: list[str] = []

    for y in dosyalar:
        kod = kodu_ayikla(y.read_text(encoding="utf-8", errors="replace"))
        if "minVersion" in kod:
            minversion_dosyalari.append(y.name)
        if y.name != VM.name:
            # Tanım satırları (`func getAppInfo`) çağrı SAYILMAZ.
            cagri_satirlari = [
                s for s in kod.split("\n")
                if re.search(r"\bgetAppInfo\s*\(", s) and "func getAppInfo" not in s
            ]
            if cagri_satirlari:
                getappinfo_cagiranlar.append(y.name)
            if "isBelowMinVersion" in kod:
                isbelow_okuyanlar.append(y.name)
        # AN-0 KORUMASI: sürüm sorgusu açılış prefetch'ine BİNMEMELİ.
        for m in re.finditer(r"func\s+(\w*[Pp]refetch\w*)\s*\(", kod):
            blok = blok_sok(kod[m.start():], m.group(0))
            if blok and re.search(r"\bgetAppInfo\s*\(", blok):
                prefetch_ihlali.append(f"{y.name} → {m.group(1)}")

    if len(set(minversion_dosyalari)) < 2:
        ihlaller.append(
            f"`minVersion` yalnız {sorted(set(minversion_dosyalari))} dosyasında geçiyor. "
            "Tek dosya = model alanı var, OKUYAN yok — kusurun DOĞDUĞU hâl."
        )
    if not getappinfo_cagiranlar:
        ihlaller.append(
            "`getAppInfo(` AppInfoViewModel DIŞINDA hiçbir yerden çağrılmıyor — "
            "veri hiç çekilmiyor, kol sessizce ölü."
        )
    if not isbelow_okuyanlar:
        ihlaller.append(
            "`isBelowMinVersion` AppInfoViewModel DIŞINDA hiç OKUNMUYOR — "
            "karar hesaplanıp çöpe atılıyor. Var olmak anlamlı olmak değildir."
        )
    for p in prefetch_ihlali:
        ihlaller.append(
            f"{p} içinde `getAppInfo(` çağrılıyor — sürüm sorgusu AN-0 karesine "
            "ağ beklemesi bindirir. Çağrı ateşle-unut olmalı."
        )

    # ── HALKA 4: MANTIK GERÇEKTEN KOŞAR ──────────────────────────────────
    swiftc = shutil.which("swiftc") or shutil.which("xcrun")
    kosuldu = False
    if enum_src is None:
        pass  # zaten yukarıda ihlal yazıldı
    elif shutil.which("swiftc") is None:
        # Aracın YOKLUĞU "temiz" sayılmaz: ölçemiyorsak yeşil basmayız.
        ihlaller.append(
            "`swiftc` bulunamadı — sürüm mantığı DERLENİP KOŞULAMADI. "
            "Ölçülemeyen kapı geçmiş sayılmaz."
        )
    else:
        swiftc = shutil.which("swiftc")
        # 🔴 ÖNCE HARNESS'IN DİŞİ: bilerek bozuk sürüm KIRMIZI vermeli.
        bozuk_kod, bozuk_cikti = swift_kos(BOZUK_ENUM, swiftc)
        if bozuk_kod == 2:
            ihlaller.append(f"🔴 HARNESS DERLENMİYOR (kontrol örneği): {bozuk_cikti[:300]}")
        elif bozuk_kod == 0:
            ihlaller.append(
                "🔴 HARNESS KÖR: düz string karşılaştırması yapan BOZUK sürüm de "
                "vakaları GEÇTİ. Bu nöbetin yeşili hiçbir şey kanıtlamaz."
            )
        else:
            gercek_kod, gercek_cikti = swift_kos(enum_src, swiftc)
            kosuldu = True
            if gercek_kod == 2:
                ihlaller.append(
                    "`SemanticVersion` TEK BAŞINA DERLENMİYOR — saf mantık olmaktan "
                    f"çıkmış (dış bağımlılık sızmış): {gercek_cikti[:300]}"
                )
            elif gercek_kod != 0:
                for satir in gercek_cikti.split("\n"):
                    if satir.strip():
                        ihlaller.append(satir.strip())

    if ihlaller:
        print(f"🔴 minVersion ZİNCİRİ KOPUK: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ minVersion ZİNCİRİ BAĞLI")
    print(f"   · `minVersion` {len(set(minversion_dosyalari))} dosyada: {sorted(set(minversion_dosyalari))}")
    print(f"   · `getAppInfo(` çağıran: {sorted(set(getappinfo_cagiranlar))}")
    print(f"   · `isBelowMinVersion` okuyan: {sorted(set(isbelow_okuyanlar))}")
    if kosuldu:
        print("   · SemanticVersion swiftc ile DERLENDİ ve 12 vaka KOŞTU (fail-open dahil)")
        print("   · Kontrol örneği (düz string karşılaştırması) KIRMIZI verdi → harness kör değil")
    print("   ⚠ KAPSAM: bu nöbet KARŞILAŞTIRMAYI ve ZİNCİRİN BAĞLI olduğunu ölçer;")
    print("     perdenin EKRANDA nasıl göründüğü kanıtı kare işidir (-minVersionProbe).")
    return 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""
DECODE SÖZLEŞMESİ NÖBETİ — bölmeyle üretilen alan `Int` olamaz (2026-08-22)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`/pnl/analysis` yanıtı iOS'ta HİÇ decode olmuyordu ve ekran BOŞ açılıyordu:

  sunucu  `p1xelScore.service.ts#getUnifiedPnlStats`:
          `goldValue = balanceValue / goldPrice`     ← JS bölmesi, KESİRLİ
  iOS     `PnlStatsService.swift`:
          `struct PnlAnalysisBalance { let goldValue: Int }`

Swift `JSONDecoder` kesirli bir JSON sayısını `Int`e sokmayı REDDEDER — ve
hatayı TEK ALANA değil TÜM yanıtın çözümlemesine yayar. Gerçek decoder ile
ölçüldü:
    {"goldValue":26.266033333333332} → ❌ dataCorrupted
    {"goldValue":26}                 → ✅

🔴 VE HATA VERİYE BAĞLIYDI: `goldPrice` yoksa sunucu `0` gönderiyor ve decode
KAZARA başarılı oluyordu. Yani kusur, GOLD paritesi bir fiyat kazandığı gün
sessizce ortaya çıkardı — kod değişmeden.

═══ NEDEN BU KURAL GENELLENEBİLİR ═══════════════════════════════════════════
TypeScript/JavaScript'te `a / b` **HER ZAMAN** kayan nokta üretir; tamsayı
bölmesi diye bir şey yoktur (`Math.floor`/`Math.trunc`/`| 0` açıkça yazılmadıkça).
Dolayısıyla: **sunucuda bölmeyle üretilen bir alan, iOS'ta `Int` olarak
okunuyorsa, o yanıt bir gün çözülemeyecektir.** Bu bir tercih değil, tip
sisteminin sonucudur.

Bu nöbet listeyi ELLE tutmaz: sunucu kaynağından bölmeyle-üretilen alan
adlarını ÇIKARIR ve iOS `Decodable` yapılarında `Int` karşılığı arar.

⚠ KAPSAM SINIRI AÇIKÇA YAZILIR (kapsamadığını bilmek, kapsadığını sanmaktan
iyidir): yalnız `ad = ... / ...` biçiminde DOĞRUDAN atanan alanlar görülür.
Bir ara değişkenden geçen ya da fonksiyon dönüşünden gelen bölmeler
görülmez. Bulunan her isabet gerçek; bulunmayan her şey temiz DEĞİL.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"

SUNUCU_ADAYLARI = [
    *ortak_adaylar("kardes", "kok"),
]

# Bölme sonucu tamsayıya çevrilmişse alan GÜVENLİDİR.
KIRPMA = re.compile(r"Math\.(floor|ceil|round|trunc)|\|\s*0\b|toFixed\(\s*0\s*\)")

# `ad = (args) => …` / `ad = async (args) => …` — ok fonksiyonu TANIMI, alan değil.
OK_FONKSIYON = re.compile(r"\s*(?:async\s+)?\([^()]*\)\s*(?::\s*[^=]+?)?=>")

# Sayı olmayan / anlamı bölme olmayan adlar (yol ayracı, tarih, oran-metni…).
YOKSAY = {"path", "url", "dir", "date", "key", "id"}


def kodu_ayikla(src: str) -> str:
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


def swift_dosyalari() -> list[Path]:
    return [
        y
        for y in KAYNAK.rglob("*.swift")
        if not any(p in str(y) for p in ("/build/", "DerivedData", "/Pods/"))
    ]


def main() -> int:
    sunucu = next((a for a in SUNUCU_ADAYLARI if (a / "src").is_dir()), None)
    if sunucu is None:
        print("🔴 ÖLÇÜLEMEDİ: sunucu deposu bulunamadı — sözleşme denetlenemez.")
        return 1

    ts = [y for y in (sunucu / "src").rglob("*.ts") if "node_modules" not in str(y)]
    swift = swift_dosyalari()
    if len(ts) < 300 or len(swift) < 400:
        print(f"🔴 VAKUM: {len(ts)} ts / {len(swift)} swift — yol yanlış.")
        return 1
    if kodu_ayikla("// let x: Int").strip():
        print("🔴 DEDEKTÖR KÖR: yorum ayıklayıcı bozuk.")
        return 1

    # ── 1. SUNUCUDA bölmeyle üretilen alan adları
    bolunen: dict[str, str] = {}
    atama = re.compile(r"\b(?:const |let |var )?(\w+)\s*=\s*([^;\n]*?/[^;\n]*?);")
    for y in ts:
        kod = kodu_ayikla(y.read_text(encoding="utf-8", errors="replace"))
        for m in atama.finditer(kod):
            ad, ifade = m.group(1), m.group(2)
            if ad.lower() in YOKSAY or len(ad) < 4:
                continue
            # Yol/dize bölmeleri ve regex'ler eleisin.
            if '"' in ifade or "'" in ifade or "`" in ifade or "//" in ifade:
                continue
            if KIRPMA.search(ifade):
                continue
            # 🔴 YANLIŞ POZİTİF (dalga 3 birleşimi, 2026-09-29): `const keys = (u: bigint | number)
            # => Number(u) / KEY_PER_KEYS` (efsane.service.ts) bir ALAN değil, YARDIMCI FONKSİYON
            # tanımı. Ada göre eşleme onu forge bedelinin `keys` alanıyla (sunucuda `Math.round`,
            # tamsayı keyUnits) karıştırdı. Fonksiyonun döndürdüğü değer zaten kapsam dışıdır
            # ("fonksiyon dönüşünden gelen bölmeler görülmez"); tanımın kendisi de sayılmaz.
            if OK_FONKSIYON.match(ifade):
                continue
            bolunen.setdefault(ad, f"{y.name}: {ad} = {ifade.strip()[:60]}")

    # ── 1b. ŞEMADA `Int` OLARAK VAR OLAN ADLAR ELENİR (ad çakışması).
    #
    # 🔴 İLK KOŞUDA YANLIŞ POZİTİF VERDİ ve bu kayda geçer: `UserWallet`in
    # `DistributionWallet.percentage: Int` alanı `MemoryCoreDistribution.
    # percentage Int` şema alanından gelir — SAKLANAN bir tamsayı. Sunucuda
    # AYRICA `percentage = (value / startValue) * 100` diye HESAPLANAN, BAŞKA
    # bir yanıta (pnl24h) ait bir alan var. Ada göre eşleme ikisini
    # karıştırdı. (PnL yanıtındaki karşılığı zaten `Double` — doğru.)
    #
    # Yanlış alarm, gerçek alarmı SAĞIRLAŞTIRIR — bu yüzden bir ad şemada
    # `Int` olarak yaşıyorsa, ada göre eşleme onu KAPSAMAZ. Bu, kapsamı
    # daraltır ve daralttığını AÇIKÇA söyler.
    sema = sunucu / "prisma" / "schema.prisma"
    if not sema.exists():
        print("🔴 ÖLÇÜLEMEDİ: schema.prisma yok — ad çakışması elenemez.")
        return 1
    sema_int = set(re.findall(r"^\s*(\w+)\s+Int\b", sema.read_text(encoding="utf-8"), re.M))
    if len(sema_int) < 20:
        print(f"🔴 VAKUM: şemada yalnız {len(sema_int)} Int alanı görüldü — ayrıştırma bozuk.")
        return 1
    for ad in list(bolunen):
        if ad in sema_int:
            del bolunen[ad]

    # 🔴 YANLIŞ POZİTİF (iOS sk-p08a, 2026-11-02 · Server S-P08 84ca2897): `kalip.kayit.ts` P08 önizlemesi
    # `adet = E === null ? null : N / E` — BTC miktarı (kesirli). iOS'taki karşılığı `SKTrainTasfiyeGorunurDurumu.adet` ve
    # `SKTrainTasfiyeOnizlemesi.Acilis.adet` zaten `Double`. Ada göre eşleme onu kervan/envanter eşya ADEDİYLE (tamsayı
    # stok, başka yanıt) karıştırdı. Aynı ad, başka yanıt, başka birim: kapsam daralır ve bu satır bunu açıkça söyler.
    AD_CAKISMASI = {"adet": "kalip.kayit.ts P08 `adet` (BTC miktarı, iOS'ta Double) ≠ eşya/kervan adedi (tamsayı stok)"}
    for ad in AD_CAKISMASI:
        bolunen.pop(ad, None)

    # 🔴 VAKUM (ok fonksiyonu süzgeci): tanım elenir, doğrudan alan bölmesi elenmez.
    if not OK_FONKSIYON.match(" (u: bigint | number) => Number(u) / K") or OK_FONKSIYON.match(" balanceValue / goldPrice"):
        print("🔴 DEDEKTÖR BOZUK: ok fonksiyonu süzgeci tanımı ayırt edemiyor.")
        return 1

    # 🔴 VAKUM: bilinen pozitif yakalanıyor mu?
    if "goldValue" not in bolunen:
        print("🔴 DEDEKTÖR KÖR: bilinen pozitif (`goldValue = balanceValue / goldPrice`) yakalanamadı.")
        return 1

    # ── 2. iOS `Decodable` yapılarında `Int` alanlar
    ihlaller: list[str] = []
    for y in swift:
        kod = kodu_ayikla(y.read_text(encoding="utf-8", errors="replace"))
        if "Decodable" not in kod and "Codable" not in kod:
            continue
        for m in re.finditer(r"\blet\s+(\w+)\s*:\s*Int\b", kod):
            ad = m.group(1)
            if ad not in bolunen:
                continue
            ihlaller.append(
                f"{y.name} → `let {ad}: Int` — ama sunucuda BÖLMEYLE üretiliyor "
                f"({bolunen[ad]}). TS'te `/` her zaman kayan nokta verir; Swift "
                f"kesirli sayıyı `Int`e sokmayı REDDEDER ve hatayı TÜM yanıta yayar "
                f"(ekran boş açılır). Tip `Double` olmalı."
            )

    if ihlaller:
        print(f"🔴 DECODE SÖZLEŞMESİ İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ DECODE SÖZLEŞMESİ TEMİZ")
    print(f"   · {len(ts)} sunucu dosyası tarandı — bölmeyle üretilen {len(bolunen)} alan adı çıkarıldı")
    print(f"   · {len(swift)} Swift dosyasında `Decodable` `Int` karşılığı YOK")
    print("   ⚠ KAPSAM: yalnız DOĞRUDAN atanan bölmeler görülür; ara değişkenden")
    print("     geçenler görülmez. Ve şemada `Int` olarak var olan adlar ad")
    print("     çakışması riski yüzünden KAPSAM DIŞI — bulunmayan her şey")
    print("     'temiz' DEĞİLDİR.")
    return 0


if __name__ == "__main__":
    sys.exit(main())

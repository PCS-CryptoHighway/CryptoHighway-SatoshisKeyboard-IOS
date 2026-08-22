#!/usr/bin/env python3
"""
YÜZEY `an` NÖBETİ — envanterdeki her yüzeyin bir ANLAMI olsun
(2026-08-22, kalem PK-surec-16)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`~/.claude/plans/piksel/yuzeyler.json` oyunun 131 yüzeyini SAYIYOR: ad, sınıf,
dosya, adet. Hepsi YAPIYI anlatıyor — hiçbiri ANLAMI anlatmıyor.

Ölçüm (2026-08-22): `anayasa.json`daki 3691 kuralın kural + kapsam + gerekçe +
ihlalNasilGorunur + mevcutKapi + kaynaklar metinleri birleştirilip her yüzeyin
üç adayına (`ad`ın `#` öncesi · `push` öneki soyulmuş hâli · dosya adının
uzantısız hâli) karşı arandı. **23 yüzey külliyatın hiçbir satırında geçmiyordu**
(sheet 11 · host 5 · dialog 2 · overlay 2 · alert 1 · cover 1 · modal 1; rota
SIFIR — yani 23'ün tamamı gerçek yüzey, hayalet yok).

Sahipsiz olmak "önemsiz" demek değildir; ÖLÇÜLMEMİŞ demektir. `MarketAttackOverlay`
oyuncunun emrini bir SALDIRI olarak yaşadığı andır; `DoctrineInvestitureHost`
kimliğin giyildiği saniyedir; `SignalLeaderboardSheet` "bu benim" hissinin
doğduğu yerdir. Üçü de sürüme, kimsenin ne yaptığını yazmadığı hâlde girebilirdi.

Bu nöbet envantere bir zorunluluk çakar: **HER yüzeyin bir `an` alanı olacak —
oyuncu oraya geldiğinde ne hisseder/anlar, tek cümle.**

═══ 🔴 AN'IN İKİNCİ YARISI: ÖLÜ EKRANA HİS YAZILMAZ ═════════════════════════
Kalemin kendi risk satırı şunu söylüyordu: AN yazılmadan önce yüzeyin gerçekten
ULAŞILABİLİR olduğu ölçülmeli, yoksa **ölü ekrana AN yazılır** — envanter
"burada oyuncu şunu hisseder" der, oyuncu oraya hiç gelemez. Bu, boş bir odaya
tabela asmaktır ve bir sonraki denetimi yanlış yöne sürer.

O yüzden `an` iki dilden konuşur:
  • normal cümle  → yüzey CANLI, oyuncu oraya gelebilir.
  • `ULAŞILAMAZ …` → yüzeye hiçbir sunum zincirinden gelinemez + GEREKÇE.

Ve bu iki dil ÇİFT YÖNLÜ denetlenir (aşağıda R3). Tek yön yetmez: yalnız
"ULAŞILAMAZ doğru mu" bakılsaydı, ölü bir ekrana yazılan pespembe bir his
cümlesi sessizce geçerdi — kapatılmak istenen kusur tam olarak buydu.

═══ ÖLÇÜM KODDAN GELİR, BU DOSYADAN DEĞİL ═══════════════════════════════════
[[feedback_vakum_basari]] · "bir kapı kendi kurulumunu ölçmemeli": R3'ün
kaynağı `CryptoHighway/**.swift` ağacıdır — nöbetin denetlediği JSON DEĞİL.
JSON'a "ULAŞILAMAZ" yazmak ölçümü değiştirmez; ölçüm koda bakar ve yalanı yakalar.

Ulaşılabilirlik ölçümünün iki inceliği var, ikisi de bu turda ÖLÇÜLDÜ:

 1. YORUMDAKİ AD KULLANIM DEĞİLDİR. `CryptoMarketEquipSection` koddan sökülmüş
    ama adı üç ayrı YORUMDA yaşıyor. Ham metinde sayan bir ölçüm onu "canlı"
    gösterirdi. Sayım yorumları söker.

 2. `#Preview` SUNUM DEĞİLDİR. Bir yüzeyin tek referansı kendi önizlemesiyse
    oyuncu oraya gelemez — Xcode canvas'ı oyuncu değildir. Önizleme blokları
    sayımdan düşülür.
    ⚠ Bu incelik bir BAYAT MÜHÜR yakaladı: `InfoCloseSheet` dosyasında
    `⚰️ ÇAĞRISIZ — MÜHÜRLÜ (2026-08-12)` damgası "tek referansı kendi
    #Preview'ıdır" diyor. Önizleme sökülmüş ölçüm yine de CANLI dedi, çünkü
    `View/Main/Market/Market.swift` içinde harvest==0 dalında GERÇEKTEN
    sunuluyor. Damga bayatlamış; yüzey canlanmış. (O dosya bu dalganın yazma
    kapsamı dışında — kayıt buraya düşülüyor.)

Çıkış kodları:  0 temiz · 1 ihlal · 2 VAKUM (ölçüm yapılamadı).
2 ayrı tutulur çünkü "bakamadım" ile "temiz" aynı şey değildir.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"
ENVANTER = Path.home() / ".claude" / "plans" / "piksel" / "yuzeyler.json"

OLU_ISARET = "ULAŞILAMAZ"
EN_KISA_AN = 24          # tek harflik/placeholder dolgu geçmesin
EN_KISA_GEREKCE = 60     # "ULAŞILAMAZ" tek başına kayıt değil, iddiadır


# ═══ ÖLÇÜM YARDIMCILARI ══════════════════════════════════════════════════════

def kodu_ayikla(src: str) -> str:
    """Yorumları söker — referans sayımı YALNIZ koda bakmalı.

    Bir yorumda adı geçmek yüzeyi DOĞURMAZ. Satır içi `//`, dize literalinin
    içindeyse kesilmez (tırnak sayımı).
    """
    src = re.sub(r"/\*[\s\S]*?\*/", "", src)
    cikti: list[str] = []
    for satir in src.split("\n"):
        i = satir.find("//")
        if i < 0:
            cikti.append(satir)
            continue
        once = satir[:i]
        cikti.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(cikti)


def onizlemeyi_sok(kod: str) -> str:
    """`#Preview { … }` ve `: PreviewProvider` bloklarını çıkarır.

    Xcode canvas'ı oyuncu değildir: önizlemede çizilen bir yüzey SUNULMUŞ
    sayılmaz. Süslü parantez sayarak blok sonunu bulur (yorumlar zaten
    sökülmüş olduğu için `{`/`}` sayımı güvenlidir).
    """
    satirlar = kod.split("\n")
    cikti: list[str] = []
    n = 0
    while n < len(satirlar):
        s = satirlar[n]
        if re.search(r"#Preview\b", s) or re.search(r":\s*PreviewProvider\b", s):
            derinlik = s.count("{") - s.count("}")
            n += 1
            while n < len(satirlar) and derinlik > 0:
                derinlik += satirlar[n].count("{") - satirlar[n].count("}")
                n += 1
            continue
        cikti.append(s)
        n += 1
    return "\n".join(cikti)


def bildirim_deseni(sym: str) -> re.Pattern[str]:
    """Sembolün BİLDİRİM satırları — sayımdan düşülür.

    Her yüzeyin adı kendi dosyasında en az bir kez geçer (bildirimi). O geçişi
    "kullanım" saymak HER yüzeyi canlı gösterirdi; hiç saymamak ise kendi
    dosyasında sunulan yüzeyleri (`CoinSelectSheet` ProView içinde, `StoreGuideModal`
    PurchaseScreen içinde) ölü gösterirdi.
    """
    return re.compile(
        r"^[ \t]*(?:@\w+[ \t]+)*(?:public|private|fileprivate|internal|open)?[ \t]*"
        r"(?:final[ \t]+)?(?:struct|class|enum|extension|func|typealias)[ \t]+"
        + re.escape(sym)
        + r"\b",
        re.M,
    )


def swift_oku() -> dict[Path, str]:
    """Her .swift için: yorumsuz + önizlemesiz KOD."""
    icerik: dict[Path, str] = {}
    for yol in KAYNAK.rglob("*.swift"):
        if any(p in str(yol) for p in ("/build/", "DerivedData", "/Pods/")):
            continue
        icerik[yol] = onizlemeyi_sok(
            kodu_ayikla(yol.read_text(encoding="utf-8", errors="replace"))
        )
    return icerik


def ulasim_sayisi(ad: str, dosya: str, kodlar: dict[Path, str]) -> int | None:
    """Yüzeyin BİLDİRİMİ DIŞINDAKİ kullanım sayısı. Dosya yoksa None.

    `AccountInfo#alert` gibi bileşik adlarda ölçülen sembol, alert'in KABI olan
    görünümdür — alert'in kendi adı yoktur.
    """
    sym = ad.split("#")[0]
    own = KAYNAK / dosya
    if own not in kodlar:
        return None
    pat = re.compile(r"\b" + re.escape(sym) + r"\b")
    dis = sum(1 for y, k in kodlar.items() if y != own and pat.search(k))
    ic = len(pat.findall(kodlar[own])) - len(bildirim_deseni(sym).findall(kodlar[own]))
    return dis + max(ic, 0)


def olu_iddiasi(an: str) -> bool:
    """`an` bir ULAŞILAMAZ İDDİASI mı? Yalnız BAŞTAysa sayılır.

    Cümlenin ortasında geçen 'ulaşılamaz' bir kelimedir, bir hüküm değil.
    """
    return an.lstrip().startswith(OLU_ISARET)


# ═══ VAKUM KAPILARI ══════════════════════════════════════════════════════════

def vakum_kapilari(kodlar: dict[Path, str], envanter: dict) -> list[str]:
    """Aracın BAŞARISIZLIĞI başarısıyla aynı şekle sahip olmasın diye."""
    hata: list[str] = []

    # V1 — kaynak ağacı gerçekten okundu mu? Boş okuma her yüzeyi 'ölü' gösterir
    # ve R3'ün canlı yönünü toptan yalan çıkarırdı.
    if len(kodlar) < 400:
        hata.append(f"kaynak ağacından yalnız {len(kodlar)} .swift okundu (beklenen 400+): {KAYNAK}")

    # V2 — `all([])` tuzağı: boş liste 'hepsi dolu' DEĞİLDİR.
    ys = envanter.get("yuzeyler")
    if not isinstance(ys, list) or not ys:
        hata.append("envanterde `yuzeyler` yok ya da BOŞ — 'ihlal bulunamadı' burada iyi haber değildir.")
        return hata
    if len(ys) < 100:
        hata.append(f"envanter {len(ys)} yüzeye düşmüş (beklenen 100+) — sessizce budanmış olabilir.")
    if envanter.get("toplam") not in (None, len(ys)):
        hata.append(f"ENVANTER TUTARSIZ: `toplam`={envanter.get('toplam')} ama liste {len(ys)} kalem.")

    # V3 — yorum sökücü hem KÖR hem AŞIRI olmamalı.
    if re.search(r"\bZZYorumSonda\b", kodu_ayikla("// yorumda: ZZYorumSonda\nlet a = 1")):
        hata.append("SÖKÜCÜ GEVŞEK: yorumda geçen ad 'kullanım' sayılıyor — sökülmüş yüzey canlı görünür.")
    if not re.search(r"\bZZKodSonda\b", kodu_ayikla("let x = ZZKodSonda() // yorum")):
        hata.append("SÖKÜCÜ AŞIRI: yorum sökücü gerçek kod satırını da siliyor.")

    # V4 — önizleme sökücü hem KÖR hem AŞIRI olmamalı.
    onizlemeli = "let a = ZZGercekSonda()\n#Preview {\n    ZZOnizlemeSonda()\n}\nlet b = 2"
    sokulmus = onizlemeyi_sok(onizlemeli)
    if re.search(r"\bZZOnizlemeSonda\b", sokulmus):
        hata.append("ÖNİZLEME SÖKÜCÜ KÖR: `#Preview` içindeki referans hâlâ sayılıyor — canvas oyuncu sayılır.")
    if not re.search(r"\bZZGercekSonda\b", sokulmus):
        hata.append("ÖNİZLEME SÖKÜCÜ AŞIRI: önizleme dışındaki gerçek kod da siliniyor.")

    # V5 — sınıflandırıcı sondaları. Sentetik kalem envantere YAZILMAZ; bellekte
    # üretilir ve gerçek bir dosyaya nişan alır.
    sonda_dosya = next(iter(sorted(kodlar)), None)
    if sonda_dosya is None:
        hata.append("VAKUM: hiç .swift okunamadı, sonda çalıştırılamadı.")
    else:
        rel = str(sonda_dosya.relative_to(KAYNAK))
        if ulasim_sayisi("ZZYokSembol", rel, kodlar) != 0:
            hata.append("ÖLÇÜM KÖR: var olmayan `ZZYokSembol` için ulaşım > 0 — ölçüm hiçbir zaman ölü göremez.")
        canli = ulasim_sayisi("SelectPairSheet", "NewComponents/Sheets/SelectPairSheet.swift", kodlar)
        if not canli:
            hata.append(f"ÖLÇÜM TERS: bilinen canlı yüzey `SelectPairSheet` için ulaşım={canli} — kontrol ölçümü çöktü.")
        if ulasim_sayisi("HerNeyse", "yok/olmayan/dosya.swift", kodlar) is not None:
            hata.append("ÖLÇÜM GEVŞEK: olmayan dosya için None dönmüyor — envanter-kod ayrışması görünmez olur.")

    # V6 — ULAŞILAMAZ dedektörü: baştaysa hüküm, ortadaysa kelime.
    if not olu_iddiasi(f"{OLU_ISARET} — gerekçe"):
        hata.append("DEDEKTÖR KÖR: baştaki `ULAŞILAMAZ` hükmü tanınmıyor.")
    if olu_iddiasi("Oyuncu buraya gelince ULAŞILAMAZ olduğunu sanır"):
        hata.append("DEDEKTÖR GEVŞEK: cümle ortasındaki 'ULAŞILAMAZ' hüküm sayılıyor.")

    return hata


# ═══ NÖBET ═══════════════════════════════════════════════════════════════════

def main() -> int:
    if not ENVANTER.exists():
        print(f"🔴 VAKUM: {ENVANTER} yok — 'bakamadım' ile 'temiz' aynı değildir.")
        return 2
    try:
        envanter = json.loads(ENVANTER.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as e:
        print(f"🔴 VAKUM: envanter okunamadı/bozuk — {e}")
        return 2

    kodlar = swift_oku()
    vakum = vakum_kapilari(kodlar, envanter)
    if vakum:
        print(f"🔴 VAKUM KAPISI: {len(vakum)}\n")
        for v in vakum:
            print(f"   ✕ {v}")
        return 2

    ys = envanter["yuzeyler"]
    ihlaller: list[str] = []
    gorulen: dict[str, str] = {}   # an metni → ilk sahibi
    olu_sayisi = 0

    for y in ys:
        ad = y.get("ad", "<adsız>")
        an = (y.get("an") or "").strip()

        # ── R1 · ZORUNLU ALAN ────────────────────────────────────────────────
        if not an:
            ihlaller.append(
                f"`{ad}` ({y.get('sinif','?')}) — `an` YOK ya da boş. Yüzey sayılıyor ama "
                "oyuncu için ne anlama geldiği hiçbir yerde yazmıyor."
            )
            continue

        # ── R2 · DOLGU DEĞİL, CÜMLE ──────────────────────────────────────────
        if len(an) < EN_KISA_AN:
            ihlaller.append(f"`{ad}` — `an` {len(an)} karakter (en az {EN_KISA_AN}): dolgu, cümle değil.")
        sade = an.rstrip(".").strip().lower()
        dosya_adi = y.get("dosya", "").split("/")[-1].rsplit(".", 1)[0].lower()
        if sade in (ad.lower(), ad.split("#")[0].lower(), dosya_adi):
            ihlaller.append(f"`{ad}` — `an` yüzeyin adını tekrarlıyor; ad zaten `ad` alanında yazıyor.")
        if an in gorulen:
            ihlaller.append(
                f"`{ad}` — `an` metni `{gorulen[an]}` ile BİREBİR AYNI. Kopyala-yapıştır dolgu "
                "her yüzeyi 'yazılmış' gösterir; iki yüzey aynı anı yaşatmaz."
            )
        else:
            gorulen[an] = ad

        # ── R3 · KODA KARŞI ÇİFT YÖNLÜ DÜRÜSTLÜK ─────────────────────────────
        ulasim = ulasim_sayisi(ad, y.get("dosya", ""), kodlar)
        if ulasim is None:
            ihlaller.append(f"`{ad}` ÖLÇÜLEMEDİ — dosya yok: {y.get('dosya')}. Envanter kodla ayrışmış.")
            continue

        iddia_olu = olu_iddiasi(an)
        if iddia_olu:
            olu_sayisi += 1
            if ulasim > 0:
                ihlaller.append(
                    f"`{ad}` — `an` ULAŞILAMAZ diyor ama kodda bildirimi dışında {ulasim} kullanımı "
                    "var. YANLIŞ 'ölü' etiketi: canlı bir yüzey bakımsız bırakılır."
                )
            if len(an) - len(OLU_ISARET) < EN_KISA_GEREKCE:
                ihlaller.append(
                    f"`{ad}` — ULAŞILAMAZ GEREKÇESİZ. Tek kelime bir hüküm değil iddiadır; "
                    "neyin ölçüldüğü (dış referans / sunum çağrısı / damga) yazılmalı."
                )
        elif ulasim == 0:
            ihlaller.append(
                f"`{ad}` — kodda bildirimi dışında HİÇ kullanımı yok (#Preview sayılmaz) ama `an` "
                f"oyuncu cümlesi yazıyor: “{an[:70]}…”. ÖLÜ EKRANA TABELA — ya sunum zinciri "
                f"bağlanmalı ya `an` `{OLU_ISARET} — <gerekçe>` olmalı."
            )

    if ihlaller:
        print(f"🔴 YÜZEY `an` İHLALİ: {len(ihlaller)} / {len(ys)} yüzey\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print(f"✅ {len(ys)} YÜZEYİN HEPSİNDE `an` VAR — hepsi benzersiz, hepsi kodla tutarlı")
    print(f"   · canlı {len(ys) - olu_sayisi} · ULAŞILAMAZ {olu_sayisi} (gerekçeli, koda karşı doğrulandı)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

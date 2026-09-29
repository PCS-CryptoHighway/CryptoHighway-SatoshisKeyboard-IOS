#!/usr/bin/env python3
"""KÖKLER ÜRETİCİSİ — açık tema haritasının sayım tablosunu YENİDEN ÜRETİR.

═══ NİYE VAR (M1-E · E-0, mimari notu G7) ══════════════════════════════════
`M1E-ACIK-TEMA-HARITASI.md` ve `M1E-MIMARI-NOTU.md` §1–§2'deki kaldıraç
sayıları (Doc/Foc/Star/Thr/card/ink/beyaz…) bir oturumun scratchpad'inde,
repoda olmayan bir `kokler.tsv` ile sayıldı. Araç repoda yoktu → sayı
yeniden üretilemiyordu, ve iki nöbet (`kor_beyaz_guard`,
`acik_tema_zemin_guard`) tabanını o tablodan alacaktı. Bu betik tabloyu
kaynaktan, her koşuda aynı desenlerle üretir.

Kapsam: `CryptoHighway/**/*.swift` — BÜTÜN uygulama (eski tablo yalnız
View/Components/NewComponents'ı saymıştı; "uygulama geneli" ölçülemedi
yazılmıştı). Sayım satır bazlıdır; `//` sonrası yorum SAYILMAZ (eski tablo
yorumları da sayıyordu — fark `--yorumlu` ile görülebilir).

Kullanım:
  python3 tools/numbers/kokler_uret.py              → tools/numbers/kokler.tsv yazar + özet
  python3 tools/numbers/kokler_uret.py --ozet       → yalnız özet (yazmaz)
  python3 tools/numbers/kokler_uret.py --yorumlu    → yorum satırlarını da sayar (eski tabloyla kıyas)

Bu dosya bir NÖBET DEĞİLDİR (`sys.exit(main())` taşımaz); nöbetler onu
modül olarak çağırır.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
TABLO = Path(__file__).with_name("kokler.tsv")

# Sütun → desen. Adlar eski tablonun başlığıyla aynı (harita ile kıyaslanabilsin).
DESENLER = [
    ("Doctrine", r"DoctrineAtmosphere"),
    ("FocusCh", r"FocusChamberEnvironment"),
    ("Starfield", r"StarfieldBackdrop"),
    ("Threshold", r"ThresholdBackdrop"),
    ("cardStyle", r"cardStyle\("),
    ("inkOnAccent", r"inkOnAccent"),
    # Kör beyaz: temaya bağlanmayan açık ön plan (`.white`, `colorTextDark`, `textBright`).
    ("korBeyaz", r"\.white\b|colorTextDark|textBright"),
    ("repeatForever", r"repeatForever"),
    ("AmbientBreath", r"AmbientBreath"),
    ("Lottie", r"Lottie"),
    ("MetalSprite", r"MetalSprite"),
    ("TimelineView", r"TimelineView"),
    ("shadow", r"\.shadow\("),
    ("HeaderView", r"\bHeaderView\b"),
    ("SIMULATED", r"(?i)simulated"),
    ("colorTabBar", r"colorTabBar"),
    ("deepNavy", r"deepNavy"),
    # Temaya BAĞLI ön plan/rol (`rdlMetin`, `rdlVurgu`…): kör zeminle aynı dosyada buluşunca açık temada yazı kaybolur.
    ("rdl", r"\brdl[A-Z]"),
]
SUTUNLAR = [ad for ad, _ in DESENLER]
_DERLI = [(ad, re.compile(d)) for ad, d in DESENLER]

# Temaya kör ZEMİN kökleri (harita K1–K4 + ikinci halka; mimari notu §7.1).
# M1-E E-1 (K1–K4 kökleri temaya bağlandı): DoctrineAtmosphere'in kuşanmasız
# dalı, FocusChamber nötr odası, StarfieldBackdrop zemini ve ThresholdBackdrop
# tabanı artık `rdlDerinlik`/`rdlZemin` okur — bir dosyada ADLARININ geçmesi
# kör zemin değildir. Kör kalan kökler LİTERAL kullanımlardır: `colorTabBar`
# ve `deepNavy` (ikinci halka). Dört sütun tabloda SAYILMAYA devam eder
# (kaskad haritası için), yalnız çarpışma ölçüsünden düşer.
ZEMIN_KOKLERI = ("colorTabBar", "deepNavy")
TEMA_DALI = re.compile(r"\b(pro|acik|etkinTema)\b[^?\n]*\?")


def _kod(satir: str) -> str:
    return satir.split("//")[0]


def say(yorumlu: bool = False) -> dict:
    """{göreli_yol: {"satir": n, sütun: sayı, ...}} — yalnız en az bir sayısı > 0 olan dosyalar."""
    tablo = {}
    for p in sorted(KAYNAK.rglob("*.swift")):
        satirlar = p.read_text(encoding="utf-8", errors="replace").splitlines()
        sayim = {ad: 0 for ad in SUTUNLAR}
        for s in satirlar:
            govde = s if yorumlu else _kod(s)
            if not govde.strip():
                continue
            for ad, rx in _DERLI:
                if rx.search(govde):
                    # Tema DALI taşıyan satır kör zemin değildir: Pro'nun bugünkü
                    # değeri (`pro ? .deepNavy : .rdlZemin`) bilerek kördür, açık
                    # temalar rolü okur (Color.swift "Pro → asset" deseni, M1-E K1–K4).
                    if ad in ZEMIN_KOKLERI and TEMA_DALI.search(govde):
                        continue
                    sayim[ad] += 1
        if any(sayim.values()):
            sayim["satir"] = len(satirlar)
            tablo[str(p.relative_to(KOK))] = sayim
    return tablo


# Kanon dosyası: roller BURADA tanımlanır ve Pro dalı bugünkü asset'i okur
# (`rdlZemin` → colorBackgroundDark, `rdlDerinlik` → colorTabBar; M1-E E-1).
# Bir view değildir, kör zemin + bağlı yazı "aynı ekranda buluşmaz" — sayılmaz.
KANON = "CryptoHighway/Extensions&Enums/Color.swift"


def carpisma(s: dict, yol: str = "") -> int:
    """Bir dosyada temaya kör zemin kökü satırı — yalnız dosya bağlı rol (`rdl*`) de okuyorsa (açık tema çarpışması)."""
    if yol == KANON:
        return 0
    return sum(s[k] for k in ZEMIN_KOKLERI) if s.get("rdl", 0) else 0


def toplamlar(tablo: dict) -> dict:
    t = {ad: 0 for ad in SUTUNLAR}
    for s in tablo.values():
        for ad in SUTUNLAR:
            t[ad] += s[ad]
    return t


def zemin_koku_sayisi(tablo: dict) -> int:
    return sum(sum(s[k] for k in ZEMIN_KOKLERI) for s in tablo.values())


def yaz(tablo: dict) -> None:
    satirlar = ["dosya\tsatir\t" + "\t".join(SUTUNLAR)]
    for yol, s in tablo.items():
        satirlar.append(f"{yol}\t{s['satir']}\t" + "\t".join(str(s[ad]) for ad in SUTUNLAR))
    TABLO.write_text("\n".join(satirlar) + "\n", encoding="utf-8")


def oku() -> dict:
    """Repodaki tabloyu okur (nöbetlerin tabanı)."""
    tablo = {}
    satirlar = TABLO.read_text(encoding="utf-8").splitlines()
    baslik = satirlar[0].split("\t")
    for s in satirlar[1:]:
        h = s.split("\t")
        tablo[h[0]] = {ad: int(v) for ad, v in zip(baslik[1:], h[1:])}
    return tablo


# ═══ MANDAL — iki nöbetin ortak ölçüsü (`kor_beyaz_guard`, `acik_tema_zemin_guard`) ═══
# Taban = repodaki `kokler.tsv`, dosya başına. Bir dosyanın değeri tabanı AŞARSA
# ya da tabloda olmayan dosya değer taşırsa kırmızı. Değer DÜŞERSE ve iki
# nöbetin hiçbirinde artış yoksa tablo yeniden yazılır (taban kilitlenir) —
# artış varken yazmak o artışı yutardı. Tablo yoksa kırmızı: "taban yok" yeşil
# sayılmaz (DENETIM-M1B #41).
OLCULER = {
    "korBeyaz": lambda s, yol="": s.get("korBeyaz", 0),
    "carpisma": carpisma,
}


# VAKUM: kaynak ağacı boşsa (ya da yol kaydıysa) her dosya "düşmüş" görünür ve
# kilit tabloyu SIFIRA yazardı. Ağaçta en az bu kadar Swift ve ölçülen dosya
# yoksa ölçü yok sayılır — kırmızı (`nobet_vakum_kapisi`).
EN_AZ_SWIFT = 500
EN_AZ_OLCULEN = 200


def mandal() -> dict:
    """{"yok": bool, "vakum": str|None, "artis": {ölçü: [(yol, taban, güncel)]}, "dusus": {...}, "guncel": tablo}"""
    if not TABLO.exists():
        return {"yok": True, "vakum": None}
    swift = sum(1 for _ in KAYNAK.rglob("*.swift")) if KAYNAK.exists() else 0
    taban, guncel = oku(), say() if swift else {}
    if swift < EN_AZ_SWIFT or len(guncel) < EN_AZ_OLCULEN:
        return {"yok": False, "vakum": f"{swift} Swift, {len(guncel)} ölçülen dosya "
                                      f"(en az {EN_AZ_SWIFT}/{EN_AZ_OLCULEN}) — tarama KÖR"}
    artis = {o: [] for o in OLCULER}
    dusus = {o: [] for o in OLCULER}
    for yol in sorted(set(taban) | set(guncel)):
        for o, f in OLCULER.items():
            a, b = f(taban.get(yol, {}), yol), f(guncel.get(yol, {}), yol)
            if b > a:
                artis[o].append((yol, a, b))
            elif b < a:
                dusus[o].append((yol, a, b))
    return {"yok": False, "vakum": None, "artis": artis, "dusus": dusus, "guncel": guncel}


def kilitle_gerekirse(m: dict) -> bool:
    """Artış yok ve düşüş varsa tabloyu güncel ölçüyle yeniden yazar."""
    if m["yok"] or m["vakum"] or any(m["artis"].values()) or not any(m["dusus"].values()):
        return False
    yaz(m["guncel"])
    return True


def ozet(tablo: dict) -> str:
    t = toplamlar(tablo)
    kor = sorted(((s["korBeyaz"], y) for y, s in tablo.items() if s["korBeyaz"]), reverse=True)
    parca = [f"{len(tablo)} dosya (sayısı > 0) · kaynak {sum(1 for _ in KAYNAK.rglob('*.swift'))} Swift"]
    parca.append("toplam: " + " · ".join(f"{ad} {t[ad]}" for ad in SUTUNLAR))
    carp = [c for c in (carpisma(s, y) for y, s in tablo.items()) if c]
    parca.append(f"kör beyaz: {t['korBeyaz']} satır / {len(kor)} dosya · zemin kökü satırı: {zemin_koku_sayisi(tablo)}"
                 f" · açık tema çarpışması (kör zemin + rdl aynı dosyada): {sum(carp)} satır / {len(carp)} dosya")
    parca.append("en yoğun kör beyaz: " + " · ".join(f"{Path(y).stem} {n}" for n, y in kor[:10]))
    gruplar = {}
    for y, s in tablo.items():
        g = y.split("/")[1] if "/" in y else y
        gruplar[g] = gruplar.get(g, 0) + s["korBeyaz"]
    parca.append("grup başına kör beyaz: " + " · ".join(f"{g} {n}" for g, n in sorted(gruplar.items(), key=lambda x: -x[1]) if n))
    return "\n".join(parca)


if __name__ == "__main__":
    tablo = say(yorumlu="--yorumlu" in sys.argv)
    if "--ozet" not in sys.argv and "--yorumlu" not in sys.argv:
        yaz(tablo)
        print(f"yazıldı: {TABLO.relative_to(KOK)}")
    print(ozet(tablo))

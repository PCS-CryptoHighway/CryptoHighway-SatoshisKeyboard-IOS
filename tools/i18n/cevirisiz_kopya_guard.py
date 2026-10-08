#!/usr/bin/env python3
"""
ÇEVİRİSİZ KOPYA — TR değeri EN'in BİREBİR kopyası (PK-dil-02, 2026-09-07)

═══ KÖR NOKTA ═════════════════════════════════════════════════════════════
`strings_doctor` yasanın BİR YÖNÜNÜ ölçüyor, ötekini ölçmüyor:

  · **FAZLA çeviri** → `kanonik_ad_guard.py` (taban 16, cırcır).
    "Orders → Emirler", "Keyboard → Klavye" gibi [K] mühürlü adların
    çevrilmesi yakalanıyor.
  · **EKSİK çeviri** → HİÇBİR ŞEY. `C5` (küme farkı) anahtarın VARLIĞINA,
    `C9` (çevirisiz nesir) yine anahtara bakıyor. TR tablosunda anahtar VAR
    ve değeri İngilizce'nin BAYT KOPYASI ise ikisi de **0** diyor:
    *"çevrildi"* ile *"anahtar var"* aynı sanılıyor
    ([[feedback_varlik_sorgusu_kordur]] — varlık sorusu kördür).

Sonuç: Türk oyuncu ekranda İngilizce görüyor ve kapı yeşil yanıyor.

═══ HAM SAYI ÖNCE SINIFLANDIRILDI ═════════════════════════════════════════
Kalem *"62 satır"* diyordu. Ölçüm: 2811 anahtarın **201'inde** TR = EN
birebir. Ama 201'in çoğu MEŞRU — [K] mühürlü kanonik adlar, biçim
belirteçleri, kısa jetonlar. "N tane" diyen kalemin N'i ÖNCE sınıflandırılır
([[feedback_ham_sayi_yaniltir]]).

⚠ MUAFİYET LİSTESİ ELLE YAZILMAZ: `kanonik_ad_guard.KANONIK` İÇE AKTARILIR.
İkinci bir kopya yazmak, iki listenin bir gün ayrışması demektir — ve o gün
hangisinin doğru olduğunu kimse bilemez. Ad eklemek bir SÖZLÜK kararıdır
(`glossary_naming`), iki yerde birden yapılamaz.

═══ MANDAL, YASAK DEĞİL ═══════════════════════════════════════════════════
Var olan satırları toplu çevirmek Türk oyuncunun BUGÜN gördüğü ekranı
değiştirir ve copy kararı SKILL'indir — `kanonik_ad_taban.txt`in kendi notu
bunu söylüyor. Bu kapının işi: **sayı ARTAMAZ.**

MUTASYON KANITI:
  MK1 TR'ye yeni bir İngilizce kopya eklenir      → 🔴 taban aşıldı
  MK2 kanonik muafiyet listesi boşaltılır          → 🔴 vakum
  MK3 taban dosyası silinir                        → 🔴 mandalsız kapı ölçmez
  MK4 karar satırı silinir (dedektör susturulur)   → 🔴 vakum (öz-sınama)
"""
import argparse
import io
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
# 🔴 TEK KAYNAK — liste kopyalanmaz, İÇE AKTARILIR.
from kanonik_ad_guard import KANONIK

KOK = Path(__file__).resolve().parents[2]
EN = KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR = KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings"
TABAN = Path(__file__).resolve().parent / "cevirisiz_kopya_taban.txt"

SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)
# Yalnız biçim/sayı/noktalama taşıyan değer çevrilemez ("%@ / %d" gibi).
BICIM = re.compile(r"^[\d\s%@$€₺.,:;/+\-()×x·—–…!?'\"]*$")


def oku(p: Path) -> dict:
    t = re.sub(r"/\*[\s\S]*?\*/", "", io.open(p, encoding="utf-8").read())
    return {m.group(1): m.group(2) for m in SATIR.finditer(t)}


def kanonik_mi(v: str) -> bool:
    """Değer YALNIZCA kanonik ad(lar)dan mı oluşuyor — o zaman EN kalması DOĞRU.

    ⚠ 'İçinde kanonik ad GEÇİYOR' yetmez: *"Trade the item now"* içinde
    `Trade` var ama cümle çevrilmelidir. Adlar çıkarıldıktan sonra GERİYE
    ANLAMLI KELİME KALIYORSA o satır çeviri borcudur — rol sorulur, varlık
    değil ([[feedback_varlik_sorgusu_kordur]]).
    """
    kalan = v
    for ad in KANONIK:
        kalan = re.sub(rf"\b{re.escape(ad)}\b", " ", kalan, flags=re.I)
    kalan = re.sub(r"[^\wçğıöşüÇĞİÖŞÜ]+", " ", kalan).strip()
    return len(kalan) <= 2


# 🔴 NESİR Mİ AD MI — ELLE LİSTE DEĞİL, DİLBİLGİSİ.
#
# Ham sayı ÜÇ KEZ yanılttı: kalem "62" dedi, kaba ölçüm 201, kanonik süzgeçten
# sonra 166 — ve 166'nın çoğu hâlâ ÖZEL AD'dı (`CryptoHighway`, `MergeFall`,
# `LTPI`). Bir ad çevrilmez; bir CÜMLE çevrilir. Ayrımı elle liste yazarak
# yapmak, listeyi bakımsız bırakmak demektir.
# ⇒ Ayrım metinden TÜRETİLİR: İngilizce işlev kelimesi (the/to/your/is…)
#   taşıyan ya da 4+ kelimeli bir değer NESİRDİR. `Boost Scroll` ad,
#   `still hand. tap to begin` nesirdir.
ISLEV = {
    "the", "a", "an", "to", "of", "in", "on", "at", "for", "with", "from",
    "your", "you", "we", "is", "are", "was", "will", "can", "and", "or",
    "not", "no", "yes", "this", "that", "it", "be", "have", "has", "do",
    "does", "now", "then", "when", "if", "but", "by", "as", "up", "out",
    "into", "over", "all", "every", "each", "more", "less", "than", "so",
}


def nesir_mi(v: str) -> bool:
    # Çarpan/adet `1x` · `2,5x` (KARAR 62 b) kelime değildir — `×`in yerini aldı.
    v = re.sub(r"\d(?:[\d.,]*\d)?x\b", " ", v)
    kelimeler = [w.lower() for w in re.findall(r"[A-Za-z']+", v)]
    if not kelimeler:
        return False
    if any(w in ISLEV for w in kelimeler):
        return True
    return len(kelimeler) >= 4


def bulgular():
    en, tr = oku(EN), oku(TR)
    out = []
    for k, e in en.items():
        t = tr.get(k)
        if t is None or t != e:
            continue
        if BICIM.match(e) or len(e.strip()) <= 3:
            continue
        if kanonik_mi(e):
            continue
        if not nesir_mi(e):
            continue          # AD/etiket — çevrilmemesi meşru
        out.append((k, e))
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--mandalla", action="store_true")
    ap.add_argument("--liste", action="store_true")
    a = ap.parse_args()

    # 🔴 VAKUM-1: muafiyet listesi boşalırsa HER kanonik ad kusur sayılır ve
    # sayı patlar; ters yönde boşalırsa hiçbir şey ölçülmez. Küme sınanır.
    if len(KANONIK) < 15:
        print(f"🔴 VAKUM: kanonik ad listesi {len(KANONIK)} — budanmış, bu kapı ÖLÇMÜYOR")
        return 1
    for p in (EN, TR):
        if not p.exists():
            print(f"🔴 DOSYA YOK: {p.name}")
            return 1

    # 🔴 VAKUM-2: nöbet kendi KARARININ varlığını da sınar. Tek satırlık bir
    # eşitlik kontrolü silinince kapı sessizce "temiz" der.
    _karar = [
        l.strip() for l in Path(__file__).read_text(encoding="utf-8").splitlines()
        if l.strip().startswith("if t is None or t !=")
    ]
    if not _karar:
        print("🔴 VAKUM: eşitlik KARAR SATIRI kayıp — bu kapı ÖLÇMÜYOR")
        return 1

    b = bulgular()
    n = len(b)

    if a.liste:
        for k, e in b:
            print(f"   {e[:92]}")

    if a.mandalla:
        eski = int(io.open(TABAN, encoding="utf-8").read().split()[0]) if TABAN.exists() else n
        if n > eski:
            print(f"🔴 MANDAL YÜKSELTİLEMEZ: bugün {n}, taban {eski}. "
                  "Çevirisiz kopya eklemek bir ayar değil bir KUSURDUR.")
            return 1
        io.open(TABAN, "w", encoding="utf-8").write(
            f"{n}\n"
            "# ÇEVİRİSİZ KOPYA TABANI (PK-dil-02) — TR değeri EN'in birebir kopyası.\n"
            "# Bu sayı ARTAMAZ. Düşürmek serbest; düşünce `--mandalla` ile çekilir.\n"
            "# Muafiyet: kanonik_ad_guard.KANONIK (İÇE AKTARILIR, kopyalanmaz).\n"
            "# ⚠ Var olanı toplu çevirmek CANLI ekranı değiştirir — copy kararı SKILL'in.\n")
        print(f"🔩 MANDAL → {eski} → {n}")
        return 0

    if not TABAN.exists():
        print(f"🔴 TABAN YOK ({TABAN.name}) — kapı ölçemez. `--mandalla` ile kurulur.")
        return 1
    taban = int(io.open(TABAN, encoding="utf-8").read().split()[0])

    if n > taban:
        print(f"🔴 ÇEVİRİSİZ KOPYA ARTTI — {n} > taban {taban}")
        print("   Türk oyuncu bu satırlarda İNGİLİZCE görüyor ve `C5`/`C9` bunu")
        print("   göremiyor (ikisi de anahtarın VARLIĞINA bakıyor).")
        for k, e in b[taban:]:
            print(f"     {e[:88]}")
        return 1
    if n < taban:
        print(f"✅ çevirisiz kopya {n} < taban {taban} — DÜŞTÜ. `--mandalla` ile çek.")
        return 0
    print(f"✅ çevirisiz kopya {n} = taban {taban} — artmadı "
          f"({len(KANONIK)} kanonik ad muaf, liste İÇE AKTARILDI)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

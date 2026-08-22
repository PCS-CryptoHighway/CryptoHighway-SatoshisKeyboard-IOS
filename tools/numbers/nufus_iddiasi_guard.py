#!/usr/bin/env python3
"""
NÜFUS İDDİASI NÖBETİ — "yalnız değilsin" KANIT ister (2026-08-23)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`OrderHubView.myStanding` şu satırı KOŞULSUZ basıyordu:

    "Every chain, every trade feeds the Stormborn. You are not alone."

Tek üyeli bir Order'da cümle düpedüz YALANDI. Ve bu, aidiyeti kurmaya çalışan
bir cümlenin söyleyebileceği en pahalı yalandır: oyuncu boş salonu görür,
ekran ona kalabalık olduğunu söyler, ve o andan sonra ekranın SÖYLEDİĞİ HİÇBİR
ŞEYE güvenmez.

Aynı kusur AYNI EKRANDA bir kez daha görülmüştü — hero'daki "1 STAND THIS
WEEK" (Authenticity D1, `members >= 3` kapısıyla kapandı). Orada bir SAYI
ifşa ediyordu, burada bir İDDİA. İkisinin de kanıtı aynı alandır: `members`.

═══ KURAL ═══════════════════════════════════════════════════════════════════
Bir dizenin metni BAŞKA İNSANLARIN VARLIĞINI iddia ediyorsa ("you are not
alone" / "yalnız değilsin" / "were never alone"), o dizeyi basan bildirimin
gövdesinde bir NÜFUS KANITI bulunmak zorundadır: bir üye/katılımcı sayacının
EN AZ İKİ ile karşılaştırılması (`>= 2` ya da `> 1`).

Eşik neden 2: sayılanlardan en az biri BEN OLAMAM (ben en fazla bir kişiyim).
1 ve 0 kanıt DEĞİLDİR — ve terslerini de kanıtlamaz (bkz. `myStanding`
overlay yorumu: `me` sahiplikten, `members` katkıdan türer; `members == 1`
olan kişi ben olmayabilir). Kanıtsız hâlde ne "yalnızsın" ne "yalnız
değilsin" denir; yalnız her hâlde doğru olan yarısı konuşur.

═══ NEDEN GENELLENEBİLİR ════════════════════════════════════════════════════
Bu bir kelime nöbeti değil, bir SÖZLEŞME nöbetidir: dünya hakkında iddia
kuran copy, o dünyanın sayacını okumak zorundadır. Yeni bir "binlerce kişi
seninle" satırı yarın başka bir ekrana düşerse, kanıtsızsa BURADA yakalanır.

⚠ KAPSAM SINIRI AÇIKÇA YAZILIR: yalnız aşağıdaki kalıpları taşıyan metinler
görülür. Farklı sözcüklerle kurulmuş bir nüfus iddiası ("the hall is full",
"thousands ride with you") bu nöbetten KAÇAR — bulunmayan her şey temiz
DEĞİLDİR. Kalıp listesi büyüdükçe nöbet büyür.

⚠ DEFTER (`nufus_iddiasi_borc.txt`): bu turda kapsam dışı kalan, BAŞKA
dosyalardaki bilinen kanıtsız iddialar. Defter yalnız YENİ borcu engeller;
defterdeki bir kalem düzeltilince nöbet KIRILMAZ (bir kapı düzeltmeyi
cezalandıramaz) — yalnız "defterden düşürülebilir" diye bilgi basar.

Çıkış kodu: kanıtsız YENİ iddia varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"
TABLOLAR = {
    "en": KAYNAK / "Localization" / "en.lproj" / "Localizable.strings",
    "tr": KAYNAK / "Localization" / "tr.lproj" / "Localizable.strings",
}
DEFTER = Path(__file__).with_name("nufus_iddiasi_borc.txt")

# `.strings` satırı — strings_doctor ile AYNI kalıp (tek gerçek ayrıştırıcı şekli).
STRINGS_SATIRI = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;\s*$')

# Nüfus iddiası kalıpları — metin BAŞKA İNSANLARIN VARLIĞINI söylüyor.
IDDIA_KALIPLARI = [
    re.compile(r"\b(?:are|were|is|was)\s+(?:not|never)\s+alone\b", re.I),
    re.compile(r"\byaln[ıi]z\s+de[ğg]il(?:sin|di|din|iz)\b", re.I),
]

# NÜFUS KANITI — bir üye/katılımcı sayacı EN AZ İKİ ile karşılaştırılıyor.
# Sayaç adı ile karşılaştırma arasına dar bir pencere bırakılır (`(members ?? 0) >= 2`).
SAYAC_ADI = r"\w*(?:[Mm]ember|[Mm]ember[Ss]|[Cc]ount|[Pp]articipant|[Kk]atilimci)\w*"
KANIT_KALIPLARI = [
    re.compile(rf"\b{SAYAC_ADI}\b[^\n]{{0,40}}?(?:>=\s*2|>\s*1)"),
    re.compile(rf"(?:2\s*<=|1\s*<)[^\n]{{0,40}}?\b{SAYAC_ADI}\b"),
]

# Swift üst-düzey bildirim başlangıcı — SEMBOL çapası (satır numarası DEĞİL).
BILDIRIM = re.compile(
    r"^[ \t]*(?:@\w+(?:\([^)]*\))?[ \t]+)*"
    r"(?:private|fileprivate|internal|public|open)?[ \t]*"
    r"(?:static[ \t]+)?(?:func|var)[ \t]+\w+",
    re.M,
)


def kodu_ayikla(src: str) -> str:
    """Yorumları sil — bir yorum, anlattığı kodu taklit edip grep'e takılır."""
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


def tabloyu_oku(yol: Path) -> dict[str, str]:
    out: dict[str, str] = {}
    if not yol.exists():
        return out
    for satir in yol.read_text(encoding="utf-8", errors="replace").split("\n"):
        m = STRINGS_SATIRI.match(satir)
        if m:
            out.setdefault(m.group(1), m.group(2))
    return out


def iddia_mi(metin: str) -> bool:
    return any(k.search(metin) for k in IDDIA_KALIPLARI)


def kanit_var_mi(govde: str) -> bool:
    return any(k.search(govde) for k in KANIT_KALIPLARI)


def saran_bildirim(kod: str, konum: int) -> tuple[str, str]:
    """(bildirim_basligi, govde) — `konum`u saran en yakın func/var dilimi."""
    basliklar = [m for m in BILDIRIM.finditer(kod)]
    onceki = None
    sonraki_bas = len(kod)
    for m in basliklar:
        if m.start() <= konum:
            onceki = m
        elif onceki is not None:
            sonraki_bas = m.start()
            break
    if onceki is None:
        return ("<dosya kökü>", kod)
    baslik = kod[onceki.start() : kod.find("\n", onceki.start())].strip()
    return (baslik, kod[onceki.start() : sonraki_bas])


def swift_dosyalari() -> list[Path]:
    return [
        y
        for y in KAYNAK.rglob("*.swift")
        if not any(p in str(y) for p in ("/build/", "DerivedData", "/Pods/"))
    ]


def defteri_oku() -> set[str]:
    if not DEFTER.exists():
        return set()
    out = set()
    for satir in DEFTER.read_text(encoding="utf-8").split("\n"):
        s = satir.strip()
        if s and not s.startswith("#"):
            out.add(s)
    return out


def korluk_testi() -> str | None:
    """VAKUM — dedektörler bilinen pozitifi yakalıyor, bilinen negatifi eliyor mu?

    Çapa SENTETİK girdidedir: bugünün dosya içeriğine bakmaz, dolayısıyla
    düzeltme indiğinde kırılmaz.
    """
    if kodu_ayikla("// let x = members >= 2").strip():
        return "yorum ayıklayıcı bozuk"

    if not iddia_mi("Every chain feeds them. You are not alone."):
        return "iddia dedektörü bilinen POZİTİFİ kaçırdı (EN)"
    if not iddia_mi("Her zincir onları besler. Yalnız değilsin."):
        return "iddia dedektörü bilinen POZİTİFİ kaçırdı (TR)"
    if iddia_mi("The hall is quiet this week — yours is the chain that fills it."):
        return "iddia dedektörü GEVŞEK: iddia içermeyen metni yakaladı (EN)"
    if iddia_mi("Bu hafta salon sessiz — onu dolduran zincir seninki."):
        return "iddia dedektörü GEVŞEK: iddia içermeyen metni yakaladı (TR)"

    kanitli = 'private func x() -> some View {\n let ok = (members ?? 0) >= 2\n Text(t(ok ? "a" : "b"))\n}'
    kanitsiz = 'private func x() -> some View {\n Text(t("a"))\n}'
    if not kanit_var_mi(kanitli):
        return "kanıt dedektörü KÖR: kapılı sentetik gövdeyi göremedi"
    if kanit_var_mi(kanitsiz):
        return "kanıt dedektörü GEVŞEK: kapısız sentetik gövdeyi kanıtlı saydı"

    sentetik = kanitli + "\nprivate func y() -> some View { Text(t(\"a\")) }\n"
    baslik, govde = saran_bildirim(sentetik, sentetik.rindex('t("a")'))
    if "func y" not in baslik or kanit_var_mi(govde):
        return "bildirim ayırıcı KÖR: komşu gövdeyi doğru kesemedi"
    return None


def main() -> int:
    dosyalar = swift_dosyalari()
    if len(dosyalar) < 400:
        print(f"🔴 VAKUM: yalnız {len(dosyalar)} Swift dosyası görüldü — yol yanlış.")
        return 1

    kor = korluk_testi()
    if kor:
        print(f"🔴 DEDEKTÖR KÖR: {kor}")
        return 1

    en = tabloyu_oku(TABLOLAR["en"])
    tr = tabloyu_oku(TABLOLAR["tr"])
    if len(en) < 1000 or len(tr) < 1000:
        print(f"🔴 VAKUM: dil tabloları okunamadı (en={len(en)} · tr={len(tr)}).")
        return 1

    iddia_anahtarlari = {k for k, v in en.items() if iddia_mi(v)}
    iddia_anahtarlari |= {k for k, v in tr.items() if iddia_mi(v)}
    if not iddia_anahtarlari:
        print("🔴 VAKUM: sözlükte HİÇ nüfus iddiası bulunamadı — kalıplar bozuk.")
        return 1

    defter = defteri_oku()
    ihlaller: list[str] = []
    kanitli_gorulen: list[str] = []
    defterde_gorulen: set[str] = set()
    render_sayisi = 0

    for y in dosyalar:
        ham = y.read_text(encoding="utf-8", errors="replace")
        if not any(f'"{a}"' in ham for a in iddia_anahtarlari):
            continue
        kod = kodu_ayikla(ham)
        for anahtar in sorted(iddia_anahtarlari):
            hedef = f'"{anahtar}"'
            for m in re.finditer(re.escape(hedef), kod):
                render_sayisi += 1
                kimlik = f"{y.name}::{anahtar}"
                baslik, govde = saran_bildirim(kod, m.start())
                if kanit_var_mi(govde):
                    kanitli_gorulen.append(kimlik)
                    if kimlik in defter:
                        defterde_gorulen.add(kimlik)
                    continue
                if kimlik in defter:
                    defterde_gorulen.add(kimlik)
                    continue
                metin = en.get(anahtar) or tr.get(anahtar) or ""
                ihlaller.append(
                    f"{kimlik} → `{baslik[:60]}` gövdesinde NÜFUS KANITI yok. "
                    f'Metin başka insanların varlığını iddia ediyor ("{metin[:60]}") '
                    f"ama bir üye/katılımcı sayacı `>= 2` ile sınanmıyor. "
                    f"Kanıt yoksa iddia da kurulmaz."
                )

    if render_sayisi == 0:
        print("🔴 VAKUM: iddia anahtarlarının HİÇBİRİ kodda basılmıyor — tarama boşa koştu.")
        return 1

    if ihlaller:
        print(f"🔴 KANITSIZ NÜFUS İDDİASI: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ NÜFUS İDDİASI TEMİZ")
    print(f"   · {len(dosyalar)} Swift dosyası · {len(iddia_anahtarlari)} iddia anahtarı · {render_sayisi} render yeri")
    print(f"   · KANITLA basılan: {len(kanitli_gorulen)} — {', '.join(sorted(set(kanitli_gorulen))) or '—'}")
    print(f"   · Defterdeki bilinen borç: {len(defter)} (görülen {len(defterde_gorulen)})")
    kapanan = sorted(set(kanitli_gorulen) & defter)
    if kapanan:
        print(f"   ℹ DEFTERDEN DÜŞÜRÜLEBİLİR (artık kanıtlı): {', '.join(kapanan)}")
    print("   ⚠ KAPSAM: yalnız kalıp listesindeki sözcüklerle kurulmuş iddialar görülür;")
    print("     farklı sözcüklü bir nüfus iddiası bu nöbetten KAÇAR.")
    return 0


if __name__ == "__main__":
    sys.exit(main())

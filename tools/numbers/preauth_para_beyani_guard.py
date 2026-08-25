#!/usr/bin/env python3
"""
PRE-AUTH PARA BEYANI NÖBETİ — GEREK-0102 (2026-08-25)

═══ KURAL ═══════════════════════════════════════════════════════════════════
Anayasa: *"Pre-auth zincirde EN AZ BİR 'gerçek para yok' beyanı bulunmalı."*

Oyuncu hesap açmadan önce **on ekran** görüyor (Onboarding → AuthOptions →
CreateAccount → VerifyEmail → CreateName/Username/Password → AvatarSelection →
StartView). Bu zincir boyunca oyun *"gerçek fiyatlar"*, *"trade"*, *"PnL"*
diyor. Bir yerde **bunun simülasyon olduğunu** söylemek zorunda — hem Apple
3.1.5(a)/2.3.1 açısından hem de dürüstlük yasası (Authenticity-4) açısından.

═══ NEDEN NÖBET GEREKTİ — beyan VARDI, KORUMASI YOKTU ═══════════════════════
Bugün beyan `StartView`'da yaşıyor: `start_description` =
*"Nothing here is real money. / P1X is never sold — earned in play."*
**Tek bir yerde.** Ve o ekran zincirin **onuncu** karesi.

Yani bugünkü hâl kuralı ancak KIL PAYI karşılıyor: `start_description`
anahtarını sadeleştiren, taşıyan ya da `StartView`'ı atlatan (misafir girişi,
OAuth kısayolu, deep-link) herhangi bir değişiklik, zinciri **beyansız**
bırakır ve bunu kimse fark etmez. Kaybolan şey ekranda görünmez — çünkü
kaybolan şey **söylenmeyen** bir cümledir.

⚠ Bu, bu deponun en pahalı kusur ailesidir: *doğru kodun koruması yoktur.*
Aynı ders bugün `GEREK-0927`de de yaşandı (S2S webhook auth önündeydi ve
yorumu "bir kez ölmüştük" diyordu, ama kapısı yoktu).

═══ NE ÖLÇÜLÜR — ve neden düz grep YALAN SÖYLER ═════════════════════════════
1. Zincirdeki en az bir ekran, beyanı **anahtar üzerinden** basmalı.
   🔴 Ham literal SAYILMAZ: TR cihazda ham EN literal çevrilmez, yani beyan
   Türk oyuncuya **hiç ulaşmaz**. Compliance beyanı [Ç] sınıfıdır (F3.1).
2. Anahtar EN **ve** TR tablolarının İKİSİNDE de bulunmalı — biri eksikse
   o dilde ekrana ham anahtar adı basılır ve beyan yine kaybolur.
3. TR karşılığı EN'in **kopyası olamaz**: `"..." = "Nothing here is real
   money"` biçiminde bir TR satırı, dosyada VAR görünür ama Türkçe DEĞİLDİR.
   (Bu depoda `strings_doctor` C9 sınıfı tam olarak budur.)
4. Yorumlar ÖNCE sökülür — kusuru ANLATAN bir yorum onu çözmüş sayılmaz.
   Bu dosyalarda "gerçek para yok" ifadesi **yorum içinde de** geçiyor
   (`AuthOptions.swift` gerekçe bloğu), yani düz grep bugün bile yeşil verir.

═══ ÖLÇÜLMEYEN (yazılı sınır) ═══════════════════════════════════════════════
Nöbet beyanın VARLIĞINI ve TESLİM EDİLEBİLİRLİĞİNİ ölçer; oyuncunun onu
GÖRDÜĞÜNÜ değil. `StartView` atlanabilir bir ekransa beyan teslim edilmez ve
bunu ancak bir ekran karesi gösterir. Aşırı iddia kapıyı yalancı yapar.

Bulgular satırla değil SEMBOLLE çapalanır ([[feedback_satir_referansi_curur]]).
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
EN = KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR = KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings"

# Pre-auth zinciri — oyuncunun hesap açmadan ÖNCE gördüğü her ekran.
# ⚠ Liste ELLE yazılmaz gibi görünüyor ama yazılmak ZORUNDA: "pre-auth" bir
# dizin değil bir AKIŞ. Bu yüzden aşağıda bir kapsam-vakumu var — dosyaların
# çoğu kaybolursa nöbet "temiz" demez, ÖLÇÜLEMEDİ der.
ZINCIR = [
    "CryptoHighway/View/Auth/AuthOptions.swift",
    "CryptoHighway/View/Auth/CreateAccount/StartView.swift",
    "CryptoHighway/View/Auth/CreateAccount/CreateAccount.swift",
    "CryptoHighway/View/Auth/SignIn/SignIn.swift",
    "CryptoHighway/View/Auth/GuestEntryView.swift",
    "CryptoHighway/View/Onboarding/Onboarding.swift",
]

# Beyanın kendisi: "gerçek para yok" ailesi. Ayrı ayrı yazılır çünkü tek bir
# regex bu ifadelerin hepsini yakalamaya çalışırsa ya çok geniş olur (her
# "money" geçen satır) ya çok dar (tek bir cümleye kilitlenir).
BEYAN_EN = re.compile(r"(?:nothing[^\"]{0,40}real money|not real money|no real money|never sold)", re.I)
BEYAN_TR = re.compile(r"(?:gerçek para(?:\s+değil|\s+yok)|satıl(?:maz|mıyor)|gerçek parayla)", re.I)

# `Text("anahtar")` / `LocalizedStringKey("anahtar")` — literal DEĞİL, anahtar.
ANAHTAR_CAGRI = re.compile(r'(?:Text|LocalizedStringKey|NSLocalizedString)\(\s*"([A-Za-z0-9_][\w.]*)"')


def yorumsuz(src: str) -> str:
    """Blok ve satır yorumlarını sil; dize içindeki `//` korunur."""
    bloksuz = re.sub(r"/\*[\s\S]*?\*/", lambda m: re.sub(r"[^\n]", " ", m.group()), src)
    cikti = []
    for satir in bloksuz.split("\n"):
        i = satir.find("//")
        if i < 0:
            cikti.append(satir)
            continue
        once = satir[:i]
        cikti.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(cikti)


def kayitlar(p: Path) -> dict[str, str]:
    """`"anahtar" = "değer";` → sözlük. Son yazım kazanır (dosyanın kendi kuralı)."""
    if not p.exists():
        return {}
    metin = p.read_text(encoding="utf-8")
    out: dict[str, str] = {}
    for m in re.finditer(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', metin, re.M):
        out[m.group(1)] = m.group(2)
    return out


def _kendini_sina() -> None:
    """Nöbet her koşuda kendini sınar: iyi örnekte susmalı, kötüde bağırmalı."""
    assert BEYAN_EN.search("Nothing here is real money."), "iyi örnek yakalanmadı"
    assert BEYAN_EN.search("P1X is never sold — earned in play."), "iyi örnek 2 yakalanmadı"
    assert not BEYAN_EN.search("Send money to your friends"), "kötü örnek YANLIŞ yakalandı"
    assert BEYAN_TR.search("Burada gerçek para yok."), "TR iyi örnek yakalanmadı"
    assert not BEYAN_TR.search("Para birimi seçin"), "TR kötü örnek YANLIŞ yakalandı"
    # Yorum sökücü: kodu yutmamalı, yorumu yutmalı.
    assert "let a = 1" in yorumsuz("let a = 1 // real money")
    assert "real money" not in yorumsuz("let a = 1 // real money")


def main() -> int:
    _kendini_sina()

    varolan = [p for p in ZINCIR if (KOK / p).exists()]
    # 🔴 KAPSAM VAKUMU — TOLERANSSIZ, ve bu bir sertlik gösterisi değil:
    # ilk yazımında burada `len(ZINCIR) - 1` toleransı vardı ve TAM O TOLERANS
    # bir hatayı sakladı — `SignIn.swift` yolu yanlıştı (`SignIn/SignIn.swift`),
    # nöbet "5 ekran tarandı" deyip YEŞİL kaldı. Bir ekran sessizce kapsam
    # dışında kalmıştı. Tolerans, ölçülmeyeni ölçülmüş gibi gösterir
    # ([[feedback_yokluk_iddiasi]]: "YOK" demek KAPSAM kanıtı ister).
    eksik = [p for p in ZINCIR if p not in varolan]
    if eksik:
        print(f"🔴 ÖLÇÜLEMEDİ: pre-auth zincirinin {len(eksik)} dosyası bulunamadı:")
        for e in eksik:
            print(f"   ✕ {e}")
        print('   "bakamadım" ile "temiz" aynı şey değildir — yolu düzelt ya da')
        print("   ekran gerçekten kalktıysa ZINCIR listesinden gerekçesiyle çıkar.")
        return 1

    en, tr = kayitlar(EN), kayitlar(TR)
    if not en or not tr:
        print("🔴 ÖLÇÜLEMEDİ: Localizable.strings okunamadı (EN ya da TR boş).")
        return 1

    ihlaller: list[str] = []
    bulunan: list[tuple[str, str]] = []   # (dosya sembolü, anahtar)
    ham_literal: list[tuple[str, str]] = []

    for rel in varolan:
        kod = yorumsuz((KOK / rel).read_text(encoding="utf-8"))
        sembol = Path(rel).stem

        # (a) ANAHTAR üzerinden basılan beyan — kabul edilen tek yol.
        for m in ANAHTAR_CAGRI.finditer(kod):
            anahtar = m.group(1)
            deger = en.get(anahtar)
            if deger and BEYAN_EN.search(deger):
                bulunan.append((sembol, anahtar))

        # (b) HAM literal beyan — kurala SAYILMAZ, ama sessizce geçilmez:
        # TR oyuncuya ulaşmadığı için bir borçtur ve görünür olmalı.
        for m in re.finditer(r'Text\(\s*"((?:[^"\\]|\\.){10,})"', kod):
            metin = m.group(1)
            if BEYAN_EN.search(metin) and not ANAHTAR_CAGRI.match(m.group(0)):
                # `Text("bir.anahtar")` biçimindekiler (a)'da zaten sayıldı.
                if not re.fullmatch(r"[A-Za-z0-9_][\w.]*", metin):
                    ham_literal.append((sembol, metin[:48]))

    if not bulunan:
        ihlaller.append(
            "PRE-AUTH ZİNCİRİNDE ANAHTARLI 'gerçek para yok' BEYANI YOK. "
            "Oyuncu on ekran boyunca 'trade' · 'PnL' · 'gerçek fiyatlar' okuyup "
            "hesap açıyor ve bunun simülasyon olduğu HİÇ söylenmiyor "
            "(Apple 3.1.5(a)/2.3.1 + Authenticity-4)."
        )
        if ham_literal:
            ihlaller.append(
                "⚠ Ham EN literal olarak VAR ama SAYILMAZ: "
                + " · ".join(f"{s}: “{t}…”" for s, t in ham_literal)
                + " — TR cihazda çevrilmez, yani beyan Türk oyuncuya HİÇ ulaşmaz."
            )

    # Bulunan her beyanın TR karşılığı gerçekten TÜRKÇE olmalı.
    for sembol, anahtar in bulunan:
        tr_deger = tr.get(anahtar)
        if tr_deger is None:
            ihlaller.append(
                f"`{anahtar}` ({sembol}) TR tablosunda YOK — TR cihazda ekrana "
                "ham anahtar adı basılır ve beyan kaybolur."
            )
        elif tr_deger == en.get(anahtar):
            ihlaller.append(
                f"`{anahtar}` ({sembol}) TR'de EN'in KOPYASI — satır dosyada VAR "
                "görünür ama Türkçe DEĞİLDİR; beyan Türk oyuncuya ulaşmaz."
            )
        elif not BEYAN_TR.search(tr_deger):
            ihlaller.append(
                f"`{anahtar}` ({sembol}) TR karşılığı 'gerçek para yok' ailesinden "
                f"bir ifade taşımıyor: “{tr_deger[:56]}…”"
            )

    if ihlaller:
        print(f"🔴 PRE-AUTH PARA BEYANI İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print(f"✅ PRE-AUTH PARA BEYANI TEMİZ ({len(bulunan)} beyan · {len(varolan)} ekran tarandı)")
    for sembol, anahtar in bulunan:
        print(f"   · {sembol} → `{anahtar}`  EN+TR lock-step")
    if ham_literal:
        print(f"   ⚠ ayrıca {len(ham_literal)} HAM literal beyan var (kurala sayılmadı,")
        print("     TR'ye ulaşmıyor) — dil borcu olarak görünür kalsın diye basılır.")
    print("   ⚠ SINIR: beyanın VARLIĞI ölçüldü, oyuncunun GÖRDÜĞÜ değil —")
    print("     ekran atlanabiliyorsa teslim edilmez ve bunu ancak bir kare gösterir.")
    return 0


if __name__ == "__main__":
    sys.exit(main())

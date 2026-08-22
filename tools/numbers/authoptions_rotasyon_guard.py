#!/usr/bin/env python3
"""
AN-0 ROTASYON NÖBETİ — vaat edilen sayfa ERİŞİLEBİLİR mi?
(2026-08-22, envanter PK-gorsel-02)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`AuthOptions` oyunun İLK karesi. Üç doktrin satırı (`gateLines`) ve altlarında
ÜÇ NOKTA vardı — yani ekran oyuncuya üç sayfa VAAT EDİYORDU. Ama `currentPage`
değerini değiştiren TEK yer `DragGesture().onEnded`ti: dosyanın tamamında
Timer / onReceive / asyncAfter grep'i SIFIR isabet veriyordu.

Sonuç: `@State private var currentPage = 0` kalıcı olarak 0'da kalıyor,
`gateLines[0]` sonsuza kadar basılıyordu. Kaydırmayı denemeyen oyuncu — ki
pre-auth kökte kimse jest aramaz — üç satırdan İKİSİNİ hiç görmüyordu.
Vaat ekrandaydı, içerik erişilemezdi. Sessiz kayıp: hiçbir şey kırmızı
yanmıyordu, çünkü KIRILAN bir şey yoktu; SÖYLENMEYEN bir şey vardı.

═══ NEDEN BU NÖBET, NEDEN DÜZ GREP DEĞİL ════════════════════════════════════
"`onReceive` var mı" diye düz grep atmak bu dosyada YALAN söyler — iki kez:

  1. Düzeltmenin GEREKÇE YORUMU zaten `onReceive`/`onDisappear`/`Timer`
     sözcüklerini geçiriyor. Yorumu bırakıp kodu silen bir geri alma düz
     grep'te YEŞİL kalırdı. → Nöbet ÖNCE yorumları söker.
  2. 🔴 BU NÖBETİN İLK SÜRÜMÜ TAM BURADAN DÜŞTÜ (mutasyon testinde yakalandı):
     "jest dışında `currentPage` yazması var mı" diye bakıyordu ve
     `@State private var currentPage = 0` BİLDİRİMİ o desene uyuyordu.
     Sürücü bloğu silindiğinde nöbet YEŞİL kaldı — kapı kendi kurulumunu
     ölçüyordu ([[feedback_vakum_basari]]). Ayrıca sürücü bloğu YOKKEN
     "sarma `gateLines.count`tan mı" kontrolü sessizce ATLANIYORDU: yokluk,
     temizlik gibi görünüyordu.

Bugünkü hâli bu iki dersi taşır: mekanizma ile YAZMA **eşleştirilir** —
sürücü bloğu bulunur, GÖVDESİNDE `currentPage` ataması aranır, bildirimler
elenir. Ve nöbet her koşuda kendini İKİ sentetik örnekle sınar: bilinen-İYİ
örnekte susmalı, bilinen-KÖTÜ örnekte (düzeltme öncesi şekil) BAĞIRMALI.

Bulgular satırla değil SEMBOLLE çapalanır ([[feedback_satir_referansi_curur]]).

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
1. 🔴 `gateLines` 1'den uzunsa, jest DIŞINDA gövdesinde `currentPage`i
   ilerleten bir OTOMATİK sürücü bloğu (onReceive / asyncAfter / Task)
   bulunmalı. Bildirim satırı sürücü SAYILMAZ.
2. 🔴 Sürücünün sarması `gateLines.count`tan doğmalı — sabit sayfa sayısı YOK.
3. 🔴 `onDisappear` sürücüyü İPTAL etmeli. Bir seviye dolaylılık ÇÖZÜLÜR:
   `onDisappear { stopRotation() }` yeterli değil, `stopRotation` gövdesinde
   gerçekten `cancel()` aranır. Ekran pre-auth kök; NavigationStack push'unun
   arkasında tik atmamalı ([[feedback_animation_lifecycle]]).
4. 🔴 NİYET KAZANIR: `.gesture(...)` içinden zamanlayıcıyı SIFIRLAYAN bir
   çağrı yapılmalı — yoksa oyuncunun okumaya başladığı satır elinden alınır.
5. 🔴 Aralık 2–12 sn. Altı okunmadan kayan bir sarsıntı; üstü oyuncuya
   ekranın döndüğünü hiç göstermez.
6. 🔴 Sayfa sayısı TEK KAYNAK: `gateLines` uzunluğuyla çelişebilecek sabit
   sayfa-sınırı literali kalmamalı (`currentPage < 2`, `ForEach(0..<3`).
7. 🔴 EN+TR lock-step: her `gateLines` dizesi iki dosyada da anahtar olmalı.
   Rotasyon üç satırı da GÖRÜNÜR yaptı — eksik TR artık ekrana çıkar.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"
HEDEF = KAYNAK / "View" / "Auth" / "AuthOptions.swift"
EN = KAYNAK / "Localization" / "en.lproj" / "Localizable.strings"
TR = KAYNAK / "Localization" / "tr.lproj" / "Localizable.strings"

# TANINAN otomatik sürücü mekanizmaları. Blok çıkarılabilir olmalı: mekanizmayı
# GÖRMEK yetmez, GÖVDESİNE bakılır.
SURUCU_GIRISLERI = (
    r"\.onReceive\s*\(",
    r"\.task\s*(?:\(|\{)",
    r"asyncAfter\s*\(",
    r"Task\s*(?:\(|\{)",
)

# `currentPage`e YAZMA. Karşılaştırma (`==`) hariç.
YAZMA = re.compile(r"currentPage\s*(?:=[^=]|\+=|-=)")
# 🔴 Bildirim, sürücü DEĞİLDİR. Bu eleme olmadan nöbet kendi kurulumunu ölçer.
BILDIRIM_ONEKI = re.compile(r"\b(?:var|let)\s+$")


def kodu_ayikla(src: str) -> str:
    """Yorumları söker. Dize içindeki `//` korunur. `muhur_sozlugu_guard.py`
    ile aynı desen."""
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


def gercek_yazma(metin: str) -> bool:
    """`currentPage`e GERÇEK atama var mı — bildirimler elenerek."""
    for m in YAZMA.finditer(metin):
        onu = metin[max(0, m.start() - 16) : m.start()]
        if BILDIRIM_ONEKI.search(onu):
            continue
        return True
    return False


def eslesen(kod: str, acik: int, ac: str, kapa: str) -> int:
    """`kod[acik] == ac` varsayar; eşleşen kapanışın indeksi. Dize
    literalleri ATLANIR — metin içindeki paranteze aldanmamak için."""
    if acik < 0 or acik >= len(kod) or kod[acik] != ac:
        return -1
    derinlik = 0
    i, n = acik, len(kod)
    while i < n:
        c = kod[i]
        if c == '"':
            i += 1
            while i < n and kod[i] != '"':
                i += 2 if kod[i] == "\\" else 1
        elif c == ac:
            derinlik += 1
        elif c == kapa:
            derinlik -= 1
            if derinlik == 0:
                return i
        i += 1
    return -1


def cagri_bloku(kod: str, desen: str, bas: int = 0) -> tuple[int, int] | None:
    """`desen` eşleşmesinden itibaren parantez bloğunu VE varsa hemen ardından
    gelen trailing closure'ı kapsayan aralık. Parantezsiz `Task {` de olur."""
    m = re.compile(desen).search(kod, bas)
    if not m:
        return None
    son = m.start(), m.end()
    p_ac = kod.find("(", son[0], son[1])
    if p_ac >= 0:
        p_kapa = eslesen(kod, p_ac, "(", ")")
        if p_kapa < 0:
            return None
        art = re.match(r"\s*\{", kod[p_kapa + 1 :])
        if art:
            b_ac = p_kapa + 1 + art.end() - 1
            b_kapa = eslesen(kod, b_ac, "{", "}")
            if b_kapa > 0:
                return (son[0], b_kapa + 1)
        return (son[0], p_kapa + 1)
    b_ac = kod.find("{", son[0], son[1] + 1)
    if b_ac < 0:
        return None
    b_kapa = eslesen(kod, b_ac, "{", "}")
    return (son[0], b_kapa + 1) if b_kapa > 0 else None


def tum_bloklar(kod: str, desen: str) -> list[tuple[int, int]]:
    bloklar, i = [], 0
    while True:
        b = cagri_bloku(kod, desen, i)
        if not b:
            return bloklar
        bloklar.append(b)
        i = max(b[0] + 1, b[1])


def govde(kod: str, desen: str) -> str | None:
    """`desen` eşleşmesinden SONRAKİ ilk `{ … }` gövdesi."""
    m = re.compile(desen).search(kod)
    if not m:
        return None
    ac = kod.find("{", m.end() - 1)
    if ac < 0:
        return None
    kapa = eslesen(kod, ac, "{", "}")
    return kod[ac : kapa + 1] if kapa > 0 else None


def cozulmus_govde(kod: str, ic: str, derinlik: int = 2) -> str:
    """Gövdedeki `foo()` çağrılarının gövdelerini İÇERİ KATAR.
    `onDisappear { stopRotation() }` gibi tek satırlık dolaylılık, gerçek işi
    (`cancel()`) nöbetin gözünden saklayamasın diye."""
    toplam = ic
    if derinlik <= 0:
        return toplam
    for ad in set(re.findall(r"\b([a-z]\w*)\s*\(\s*\)", ic)):
        f = govde(kod, r"func\s+" + re.escape(ad) + r"\s*\(")
        if f:
            toplam += "\n" + cozulmus_govde(kod, f, derinlik - 1)
    return toplam


# ═══ SAF ANALİZ — dosyasız, sentetik örneklerle sınanabilir ═════════════════
def kod_analizi(ham: str) -> tuple[int, list[str]]:
    """(gateLines uzunluğu, ihlaller). Uzunluk 0 → dosya tanınmadı."""
    kod = kodu_ayikla(ham)
    ihlaller: list[str] = []

    m = re.search(r"gateLines\s*(?::[^=]*)?=\s*\[", kod)
    if not m:
        return 0, ["`gateLines` bulunamadı — AuthOptions tanınmıyor."]
    ac = kod.index("[", m.end() - 1)
    kapa = eslesen(kod, ac, "[", "]")
    if kapa < 0:
        return 0, ["`gateLines` dizisi kapanmıyor — ayrıştırılamadı."]
    satirlar = re.findall(r'"((?:[^"\\]|\\.)*)"', kod[ac : kapa + 1])
    N = len(satirlar)
    if N == 0:
        return 0, ["`gateLines` BOŞ okundu — sıfır satır 'temiz' değildir."]

    jest = cagri_bloku(kod, r"\.gesture\s*\(")
    if not jest:
        return N, ["`.gesture(...)` bloğu bulunamadı — kaydırma yolu kaybolmuş."]
    jest_ic = kod[jest[0] : jest[1]]

    if N <= 1:
        return N, ihlaller  # tek satır: rotasyona gerek yok

    # ── 1. SÜRÜCÜ: mekanizma ile YAZMA eşleştirilir.
    # Jest DIŞINDA, gövdesinde GERÇEK `currentPage` ataması olan blok aranır.
    surucu_govdeleri = [
        kod[a:b]
        for desen in SURUCU_GIRISLERI
        for (a, b) in tum_bloklar(kod, desen)
        if not (jest[0] <= a < jest[1]) and gercek_yazma(kod[a:b])
    ]
    if not surucu_govdeleri:
        ihlaller.append(
            f"`gateLines` {N} satır VAAT ediyor ama gövdesinde `currentPage`i "
            "ilerleten OTOMATİK sürücü bloğu (onReceive/task/asyncAfter/Task) "
            "jest DIŞINDA YOK. `currentPage` yalnız `DragGesture` ile "
            "değişiyorsa kaydırmayan oyuncu ilk satırdan başkasını GÖREMEZ; "
            "nokta göstergeleri erişilemeyen sayfa vaat eder. "
            "(Bildirim satırı sürücü sayılmaz.)"
        )
    # ── 2. SARMA TEK KAYNAKTAN — sürücü YOKSA da suskun kalınmaz (yukarıdaki
    #     ihlal zaten yanar), VARSA sabit sayı kabul edilmez.
    elif not any("gateLines.count" in g for g in surucu_govdeleri):
        ihlaller.append(
            "Sürücü sarmayı `gateLines.count` üzerinden yapmıyor — sabit sayfa "
            "sayısı, satır eklendiğinde SESSİZCE erişilemez sayfa üretir."
        )

    # ── 3. onDisappear İPTALİ (bir seviye dolaylılık çözülür)
    od = govde(kod, r"\.onDisappear")
    if od is None:
        ihlaller.append(
            "`onDisappear` YOK — zamanlayıcı pre-auth kökte, push'un arkasında "
            "tik atmaya devam eder ([[feedback_animation_lifecycle]])."
        )
    elif "cancel()" not in cozulmus_govde(kod, od):
        ihlaller.append(
            "`onDisappear` VAR ama zincirinde `cancel()` YOK — bir kancanın var "
            "olması doğru işi yaptığı anlamına gelmez "
            "([[feedback_koruma_zamanlamaya_birakilmaz]])."
        )

    # ── 4. NİYET KAZANIR
    if not re.search(
        r"makeRotationTimer|rotationTimer\s*=|\.connect\(\)",
        cozulmus_govde(kod, jest_ic),
    ):
        ihlaller.append(
            "Kaydırma zamanlayıcıyı SIFIRLAMIYOR — oyuncu açtığı satırı "
            "saniyeler sonra değil ANINDA kaybedebilir. Kullanıcı niyeti "
            "otomatiğe yenilemez."
        )

    # ── 5. ARALIK BÜTÇESİ
    ivm = re.search(r"Timer\.publish\s*\(\s*every:\s*([A-Za-z_][\w.]*|[\d.]+)", kod)
    if ivm:
        ham_deger = ivm.group(1)
        if re.fullmatch(r"[\d.]+", ham_deger):
            sn = float(ham_deger)
        else:
            sabit = re.search(
                r"\b" + re.escape(ham_deger.split(".")[-1])
                + r"\s*:\s*TimeInterval\s*=\s*([\d.]+)",
                kod,
            )
            sn = float(sabit.group(1)) if sabit else -1.0
        if sn < 0:
            ihlaller.append(
                f"Rotasyon aralığı ÇÖZÜLEMEDİ (`every: {ham_deger}`) — "
                "ölçülemeyen bir bütçe, bütçe değildir."
            )
        elif not (2.0 <= sn <= 12.0):
            ihlaller.append(
                f"Rotasyon aralığı {sn}s — 2–12s dışında. Altı okunmadan kayan "
                "bir sarsıntı, üstü otomatik olduğunu hiç göstermez."
            )

    # ── 6. SABİT SAYFA-SINIRI KALINTISI
    for desen, beklenen, ad in (
        (r"currentPage\s*<\s*(\d+)", N - 1, "kaydırma üst sınırı"),
        (r"ForEach\s*\(\s*0\s*\.\.<\s*(\d+)", N, "nokta göstergesi sayısı"),
        (r"max\s*\(\s*currentPage\s*,\s*0\s*\)\s*,\s*(\d+)\s*\)", N - 1, "clamp üst sınırı"),
    ):
        for bulgu in re.finditer(desen, kod):
            ihlaller.append(
                f"{ad} SABİT `{bulgu.group(1)}` yazılmış — `gateLines` {N} satır. "
                "Sayfa sayısının iki ayrı gerçeği olamaz; biri değişince öbürü "
                f"sessizce yanlış kalır (kaynak `gateLines.count` olmalı, "
                f"bugünkü doğru değer {beklenen})."
            )

    return N, ihlaller


# ═══ VAKUM — nöbet kendini İKİ sentetik örnekle sınar ═══════════════════════
# İYİ örnek: sürücü VAR. Nöbet burada SUSMALI.
_IYI = """
struct A: View {
  @State private var currentPage = 0
  private static let gateLines = ["a", "b", "c"]
  private static let rotationInterval: TimeInterval = 4.0
  @State private var rotationTimer = A.makeRotationTimer()
  var body: some View {
    Z()
      .gesture(DragGesture().onEnded { _ in
          if currentPage < Self.gateLines.count - 1 { currentPage += 1 }
          restartRotation()
      })
      .onReceive(rotationTimer) { _ in
          currentPage = (currentPage + 1) % Self.gateLines.count
      }
      .onDisappear { stopRotation() }
  }
  static func makeRotationTimer() -> P { Timer.publish(every: rotationInterval, on: .main, in: .common).autoconnect() }
  func restartRotation() { rotationTimer = Self.makeRotationTimer() }
  func stopRotation() { rotationTimer.upstream.connect().cancel() }
}
"""

# 🔴 KÖTÜ örnek = DÜZELTME ÖNCESİ ŞEKİL. Dikkat: gerekçe YORUMU hâlâ
# `onReceive`/`onDisappear`/`Timer` diyor ve bildirim satırı duruyor — düz
# grep de, nöbetin ilk sürümü de burada YEŞİL kalıyordu. Nöbet BAĞIRMALI.
_KOTU = """
struct A: View {
  // Otomatik sürücü: Timer.publish + .onReceive, .onDisappear ile iptal.
  @State private var currentPage = 0
  private static let gateLines = ["a", "b", "c"]
  var body: some View {
    Z()
      .gesture(DragGesture().onEnded { _ in
          if currentPage < 2 { currentPage += 1 }
      })
  }
}
"""


def vakum_kontrolu() -> str | None:
    n_iyi, iyi = kod_analizi(_IYI)
    if n_iyi != 3:
        return f"bilinen-İYİ örnekte gateLines {n_iyi} okundu (3 olmalı)."
    if iyi:
        return "bilinen-İYİ örnek İHLAL üretti — nöbet yanlış kırmızı basar: " + iyi[0]
    n_kotu, kotu = kod_analizi(_KOTU)
    if n_kotu != 3:
        return f"bilinen-KÖTÜ örnekte gateLines {n_kotu} okundu (3 olmalı)."
    gereken = ("sürücü", "onDisappear", "SIFIRLAMIYOR")
    metin = " | ".join(kotu)
    eksik = [g for g in gereken if g not in metin]
    if eksik:
        return (
            "bilinen-KÖTÜ örnek (düzeltme öncesi şekil) YAKALANMADI — "
            f"eksik uyarı: {', '.join(eksik)}. Kapı kendi kurulumunu ölçüyor."
        )
    if YAZMA.search("var currentPage = 0") and gercek_yazma("var currentPage = 0"):
        return "bildirim eleyicisi ÖLÜ — `var currentPage = 0` sürücü sayılıyor."
    if not gercek_yazma("currentPage = (currentPage + 1) % 3"):
        return "gerçek atama tanınmıyor — sürücü asla bulunamaz."
    if gercek_yazma("if currentPage == 2 { }"):
        return "karşılaştırma atama sanılıyor — yanlış yeşil üretir."
    return None


def anahtar_var(dosya: Path, anahtar: str) -> bool:
    d = re.compile(r'^\s*"' + re.escape(anahtar) + r'"\s*=\s*"', re.M)
    return bool(d.search(dosya.read_text(encoding="utf-8")))


def main() -> int:
    for y in (HEDEF, EN, TR):
        if not y.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: {y} yok — 'bakamadım' ile 'temiz' aynı değildir.")
            return 1
    kor = vakum_kontrolu()
    if kor:
        print(f"🔴 DEDEKTÖR KÖR: {kor}")
        return 1

    ham = HEDEF.read_text(encoding="utf-8")
    N, ihlaller = kod_analizi(ham)
    if N == 0:
        print(f"🔴 VAKUM: {ihlaller[0] if ihlaller else 'AuthOptions okunamadı.'}")
        return 1

    # ── 7. EN+TR LOCK-STEP (dosya gerektirir, saf analizin dışında)
    kod = kodu_ayikla(ham)
    m = re.search(r"gateLines\s*(?::[^=]*)?=\s*\[", kod)
    ac = kod.index("[", m.end() - 1)
    dizi = kod[ac : eslesen(kod, ac, "[", "]") + 1]
    for s in re.findall(r'"((?:[^"\\]|\\.)*)"', dizi):
        anahtar = s.replace('\\"', '"')
        for dosya, ad in ((EN, "EN"), (TR, "TR")):
            if not anahtar_var(dosya, anahtar):
                ihlaller.append(
                    f"`gateLines` satırı {ad} Localizable.strings'te YOK: "
                    f"“{anahtar[:44]}…”. Rotasyon bu satırı artık HERKESE "
                    "gösteriyor; eksik anahtar ekrana ham anahtar adını basar."
                )

    if ihlaller:
        print(f"🔴 AN-0 ROTASYON İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print(f"✅ AN-0 ROTASYON TEMİZ ({N} satır)")
    print("   · jest DIŞINDA sürücü BLOĞU var, gövdesi `currentPage`i ilerletiyor")
    print("   · sarma `gateLines.count`tan · `onDisappear` zincirinde `cancel()`")
    print("   · kaydırma zamanlayıcıyı sıfırlıyor (niyet kazanır)")
    print("   · sabit sayfa-sınırı kalıntısı yok · EN+TR lock-step tam")
    return 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""
AN-0 JEST KAPSAMI NÖBETİ — gösterge, kendisini süren jestin İÇİNDE mi?
(2026-08-22, envanter PK-gorsel-03)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`AuthOptions` oyunun İLK karesi. Ekranda üç `Capsule()` noktası ve altında
dönen bir doktrin satırı var — yani ekran "burada sayfalar var, kaydır" diyor.
Ama `.contentShape(Rectangle())` + `.gesture(DragGesture…)` çifti YUKARIDAKİ
marka bloğuna bağlıydı ve o bloğun çerçevesi `imageHeight + safeTop`.

Kaydırmayı KABUL EDEN yüzey ekranın üst yarısıydı; NOKTALAR ise alttaki
VStack'in içinde, kabın DIŞINDA. Oyuncu noktaları görüyor, parmağını doğal
olarak NOKTALARIN ÜSTÜNDE kaydırıyor ve hiçbir şey olmuyordu. Ekranın alt
yarısı ölüydü. Hiçbir şey kırmızı yanmıyordu çünkü KIRILAN bir şey yoktu:
gösterge de vardı, jest de vardı — sadece AYNI KAPTA değillerdi.

═══ NEDEN BU NÖBET, NEDEN DÜZ GREP DEĞİL ════════════════════════════════════
1. 🔴 Düzeltmenin GEREKÇE YORUMU `.contentShape(Rectangle())`,
   `.gesture(DragGesture…)` ve `Capsule()` sözcüklerinin ÜÇÜNÜ birden geçirir.
   Kodu eski yerine geri alıp yorumu bırakan bir geri alma, düz grep'te
   YEŞİL kalırdı. → Nöbet ÖNCE yorumları söker.
2. 🔴 "Jest `ZStack`e bağlı mı" diye bakmak KURULUMU ölçmek olurdu: kabın ADI
   değil KAPSAMI önemli. Bu yüzden nöbet, jesti taşıyan görünümün gövdesini
   geriye yürüyerek BULUR ve göstergenin o gövdenin İÇİNDE olup olmadığına
   bakar. Noktaları yukarı taşıyan bir "düzeltme" de geçerlidir — çünkü o da
   göstergeyi jestin kabına sokar. Yasaklanan şey ARALARINDAKİ boşluktur.
3. 🔴 Kapsam TEK BAŞINA yetmez: jest kaba bağlanıp kap `.frame(height:)` ile
   kısılırsa hit-test alanı yine yarım kalır ([[feedback_koruma_zamanlamaya_
   birakilmaz]] — bir korumanın VAR OLMASI doğru aralığı sardığı anlamına
   gelmez). O yüzden zincirdeki yükseklik kısıtı da denetlenir.

Bulgular satırla değil SEMBOLLE çapalanır ([[feedback_satir_referansi_curur]]).

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
1. 🔴 `.gesture(` bloğu var olmalı ve içinde `DragGesture` bulunmalı — kaydırma
   yolu kaybolmamalı.
2. 🔴 Jesti TAŞIYAN görünümün gövdesi, sayfa göstergesini (`Capsule` + fill
   koşulu `index == currentPage`) ve doktrin satırını (`gateLines[` alt
   simgesi) İÇERMELİ.
3. 🔴 Görünüm ile `.gesture(` arasındaki modifier zincirinde yüksekliği KISAN
   bir `.frame(height:/maxHeight:)` olmamalı: yükseklik `geo.size.height`ten
   ya da `.infinity`den doğmalı.
4. 🔴 Aynı zincirde `.contentShape(Rectangle())` bulunmalı — kabın saydam
   bölgeleri (Spacer'lar) yoksa dokunuşu hiç almaz.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
HEDEF = IOS_KOK / "CryptoHighway" / "View" / "Auth" / "AuthOptions.swift"

# GÖSTERGE ve SATIR sembolleri. Dosyanın TAMAMINDA yoksa "temiz" denmez —
# bakamamak ile temiz olmak aynı şey değildir ([[feedback_vakum_basari]]).
# `BrandGateMark` ÜST yarıyı temsil eder: taşıma eski davranışı KIRMAMALI —
# jesti aşağıdaki bloğa indiren bir "düzeltme" bu çapadan düşer.
CAPALAR = (
    ("sayfa göstergesi", r"Capsule\s*\("),
    ("gösterge etkin-nokta koşulu", r"index\s*==\s*currentPage"),
    ("doktrin satırı", r"gateLines\s*\["),
    ("üst yarı (marka bloğu)", r"BrandGateMark"),
)


def kodu_ayikla(src: str) -> str:
    """Yorumları söker; dize içindeki `//` korunur. `muhur_sozlugu_guard.py`
    ve `authoptions_rotasyon_guard.py` ile aynı desen."""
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


def parantez_haritasi(kod: str) -> dict[int, int]:
    """Her açılış→kapanış ve kapanış→açılış indeksi. Dize literalleri ATLANIR
    ki metin içindeki paranteze aldanılmasın."""
    es: dict[int, int] = {}
    yiginlar: dict[str, list[int]] = {"(": [], "{": [], "[": []}
    kapali = {")": "(", "}": "{", "]": "["}
    i, n = 0, len(kod)
    while i < n:
        c = kod[i]
        if c == '"':
            i += 1
            while i < n and kod[i] != '"':
                i += 2 if kod[i] == "\\" else 1
        elif c in yiginlar:
            yiginlar[c].append(i)
        elif c in kapali:
            y = yiginlar[kapali[c]]
            if y:
                a = y.pop()
                es[a] = i
                es[i] = a
        i += 1
    return es


def jesti_tasiyan_govde(kod: str, es: dict[int, int], jest: int) -> tuple[int, int, int] | None:
    """`.gesture(` konumundan GERİYE yürür: modifier çağrılarını (`.ad(...)`)
    ve argümansız modifier'ları atlar, ilk view-builder bloğunun `}`sına
    varınca eşleşen `{`i döndürür.

    Dönüş: (govde_ac, govde_kapa, zincir_bas) — `zincir_bas` gövde kapandıktan
    SONRAKİ ilk indekstir; `kod[zincir_bas:jest]` aradaki modifier zinciridir.
    """
    i = jest
    while True:
        j = i - 1
        while j >= 0 and kod[j] in " \t\n\r":
            j -= 1
        if j < 0:
            return None
        if kod[j] == ")":
            ac = es.get(j)
            if ac is None:
                return None
            k = ac - 1
            while k >= 0 and (kod[k].isalnum() or kod[k] == "_"):
                k -= 1
            if k < 0 or kod[k] != ".":
                return None  # modifier değil, çağrılan bir ifade
            i = k
            continue
        if kod[j] == "}":
            ac = es.get(j)
            return None if ac is None else (ac, j, j + 1)
        if kod[j].isalnum() or kod[j] == "_":
            # argümansız modifier: `.clipped` gibi (parantezsiz yazılmaz ama
            # `.padding` benzeri kısaltmalara karşı tolerans)
            k = j
            while k >= 0 and (kod[k].isalnum() or kod[k] == "_"):
                k -= 1
            if k < 0 or kod[k] != ".":
                return None
            i = k
            continue
        return None


def frame_yukseklikleri(zincir: str) -> list[str]:
    """Zincirdeki `.frame(...)` çağrılarının `height:`/`maxHeight:` ifadeleri."""
    bulunan = []
    for m in re.finditer(r"\.frame\s*\(", zincir):
        ac = zincir.index("(", m.end() - 1)
        derinlik, i, n = 0, ac, len(zincir)
        kapa = -1
        while i < n:
            if zincir[i] == "(":
                derinlik += 1
            elif zincir[i] == ")":
                derinlik -= 1
                if derinlik == 0:
                    kapa = i
                    break
            i += 1
        if kapa < 0:
            continue
        icerik = zincir[ac + 1 : kapa]
        for h in re.finditer(r"\b(?:max)?[Hh]eight\s*:", icerik):
            kalan = icerik[h.end() :]
            # bir sonraki ÜST SEVİYE virgüle kadar
            derinlik, son = 0, len(kalan)
            for idx, c in enumerate(kalan):
                if c in "([":
                    derinlik += 1
                elif c in ")]":
                    derinlik -= 1
                elif c == "," and derinlik == 0:
                    son = idx
                    break
            bulunan.append(kalan[:son].strip())
    return bulunan


# ═══ SAF ANALİZ — dosyasız, sentetik örneklerle sınanabilir ═════════════════
def kod_analizi(ham: str) -> tuple[bool, list[str]]:
    """(tanindi, ihlaller). `tanindi=False` → ölçüm yapılamadı, 'temiz' DEĞİL."""
    kod = kodu_ayikla(ham)
    ihlaller: list[str] = []

    eksik_capa = [ad for ad, d in CAPALAR if not re.search(d, kod)]
    if eksik_capa:
        return False, [
            "ÇAPA YOK — dosyada bulunamadı: " + ", ".join(eksik_capa)
            + ". Nöbet neye baktığını bilmiyorsa 'ihlal yok' diyemez."
        ]

    es = parantez_haritasi(kod)
    m = re.search(r"\.gesture\s*\(", kod)
    if not m:
        return False, ["`.gesture(` bloğu YOK — kaydırma yolu tamamen kaybolmuş."]
    jest = m.start()
    p_ac = kod.index("(", m.end() - 1)
    p_kapa = es.get(p_ac)
    if p_kapa is None:
        return False, ["`.gesture(` parantezi kapanmıyor — ayrıştırılamadı."]
    if "DragGesture" not in kod[p_ac:p_kapa]:
        ihlaller.append(
            "`.gesture(` içinde `DragGesture` YOK — sayfa geçişinin jesti "
            "değişmiş; bu nöbetin çiviledigi sözleşme artık başka bir şeyi "
            "ölçüyor olabilir."
        )

    tasiyici = jesti_tasiyan_govde(kod, es, jest)
    if tasiyici is None:
        return False, [
            "Jesti taşıyan görünümün gövdesi ÇÖZÜLEMEDİ (geriye yürüme "
            "modifier zincirinde durdu). Ölçülemeyen bir kapsam, kapsam değildir."
        ]
    govde_ac, govde_kapa, zincir_bas = tasiyici
    govde = kod[govde_ac : govde_kapa + 1]
    zincir = kod[zincir_bas:jest]

    # ── 2. KAPSAMA: gösterge + satır, jesti taşıyan gövdenin İÇİNDE mi?
    for ad, desen in CAPALAR:
        if not re.search(desen, govde):
            ihlaller.append(
                f"{ad} (`{desen}`) jesti TAŞIYAN görünümün DIŞINDA kalıyor. "
                "Oyuncu göstergeyi görüp altına kaydırdığında hiçbir şey "
                "olmaz: vaat bir yerde, kaydırmayı kabul eden yüzey başka "
                "yerde. Jestin kabı ikisini de sarmalı."
            )

    # ── 3. HİT-TEST ALANI KISILMIŞ MI?
    for h in frame_yukseklikleri(zincir):
        if not re.search(r"geo\.size\.height|\.infinity", h):
            ihlaller.append(
                f"Jest zincirinde yüksekliği KISAN bir `.frame(height: {h})` "
                "var — kap göstergeyi sarsa bile dokunuş alanı yarım kalır. "
                "Yükseklik `geo.size.height`ten (ya da `.infinity`den) doğmalı."
            )

    # ── 4. SAYDAM BÖLGELER DOKUNUŞ ALSIN
    if not re.search(r"\.contentShape\s*\(\s*Rectangle\s*\(\s*\)\s*\)", zincir):
        ihlaller.append(
            "Jest zincirinde `.contentShape(Rectangle())` YOK — kabın saydam "
            "bölgeleri (Spacer'lar, metin araları) dokunuşu hiç almaz; ölü "
            "alan başka bir kılıkta geri döner."
        )

    return True, ihlaller


# ═══ VAKUM — nöbet kendini ÜÇ sentetik örnekle sınar ════════════════════════
# İYİ: jest KÖK kaba bağlı, gösterge de satır da içeride. Nöbet SUSMALI.
_IYI = """
struct A: View {
  var body: some View {
    GeometryReader { geo in
      ZStack(alignment: .top) {
        Color.c.ignoresSafeArea()
        VStack { BrandGateMark(size: 152) }
          .frame(width: geo.size.width, height: imageHeight + safeTop)
          .clipped()
        VStack {
          Text(LocalizedStringKey(Self.gateLines[currentPage]))
          HStack {
            ForEach(Self.gateLines.indices, id: \\.self) { index in
              Capsule().fill(index == currentPage ? .white : .gray)
            }
          }
        }
      }
      .frame(width: geo.size.width, height: geo.size.height, alignment: .top)
      .contentShape(Rectangle())
      .gesture(
        DragGesture().onEnded { _ in currentPage += 1 }
      )
    }
  }
}
"""

# 🔴 KÖTÜ-1 = DÜZELTME ÖNCESİ ŞEKİL. Dikkat: gerekçe yorumu `Capsule()`,
# `.contentShape(Rectangle())` ve `.gesture(DragGesture` sözcüklerini geçirir —
# düz grep burada YEŞİL kalır. Nöbet KAPSAMA ihlali BAĞIRMALI.
_KOTU_AYRIK = """
struct A: View {
  var body: some View {
    GeometryReader { geo in
      ZStack(alignment: .top) {
        Color.c.ignoresSafeArea()
        // Jest kabı: .contentShape(Rectangle()) + .gesture(DragGesture…) tüm
        // ekranı sarar; Capsule() noktaları ve index == currentPage koşulu
        // gateLines[...] satırıyla birlikte kabın içindedir.
        VStack { BrandGateMark(size: 152) }
          .frame(width: geo.size.width, height: imageHeight + safeTop)
          .clipped()
          .contentShape(Rectangle())
          .gesture(
            DragGesture().onEnded { _ in currentPage += 1 }
          )
        VStack {
          Text(LocalizedStringKey(Self.gateLines[currentPage]))
          HStack {
            ForEach(Self.gateLines.indices, id: \\.self) { index in
              Capsule().fill(index == currentPage ? .white : .gray)
            }
          }
        }
      }
    }
  }
}
"""

# 🔴 KÖTÜ-2 = KAPSAM DOĞRU AMA ALAN KISIK. Jest kök kaba bağlı (gösterge
# içeride) ama `.frame(height:)` hit-test alanını üst yarıya indiriyor.
# Yalnız kapsama bakan bir nöbet burada YEŞİL kalırdı.
_KOTU_KISIK = _IYI.replace(
    ".frame(width: geo.size.width, height: geo.size.height, alignment: .top)",
    ".frame(width: geo.size.width, height: imageHeight + safeTop)",
)


def vakum_kontrolu() -> str | None:
    tanindi, iyi = kod_analizi(_IYI)
    if not tanindi:
        return f"bilinen-İYİ örnek TANINMADI: {iyi[0]}"
    if iyi:
        return "bilinen-İYİ örnek İHLAL üretti — yanlış kırmızı: " + iyi[0]

    tanindi, kotu = kod_analizi(_KOTU_AYRIK)
    if not tanindi:
        return f"bilinen-KÖTÜ (ayrık) örnek TANINMADI: {kotu[0]}"
    if not any("DIŞINDA" in i for i in kotu):
        return (
            "bilinen-KÖTÜ (ayrık) örnek — düzeltme öncesi şekil — YAKALANMADI. "
            "Kapı kendi kurulumunu ölçüyor."
        )

    tanindi, kisik = kod_analizi(_KOTU_KISIK)
    if not tanindi:
        return f"bilinen-KÖTÜ (kısık) örnek TANINMADI: {kisik[0]}"
    if not any("KISAN" in i for i in kisik):
        return (
            "bilinen-KÖTÜ (kısık) örnek YAKALANMADI — kapsam doğru ama hit-test "
            "alanı yarım; nöbet yalnız kaba bakıyor, alana bakmıyor."
        )
    if any("DIŞINDA" in i for i in kisik):
        return "kısık örnekte KAPSAMA ihlali de üretildi — gövde çözümü hatalı."
    return None


def main() -> int:
    if not HEDEF.exists():
        print(f"🔴 ÖLÇÜLEMEDİ: {HEDEF} yok — 'bakamadım' ile 'temiz' aynı değildir.")
        return 1
    kor = vakum_kontrolu()
    if kor:
        print(f"🔴 DEDEKTÖR KÖR: {kor}")
        return 1

    tanindi, ihlaller = kod_analizi(HEDEF.read_text(encoding="utf-8"))
    if not tanindi:
        print(f"🔴 VAKUM: {ihlaller[0] if ihlaller else 'AuthOptions okunamadı.'}")
        return 1
    if ihlaller:
        print(f"🔴 AN-0 JEST KAPSAMI İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ AN-0 JEST KAPSAMI TEMİZ")
    print("   · gösterge (`Capsule` + `index == currentPage`) ve doktrin satırı")
    print("     (`gateLines[`) jesti TAŞIYAN görünümün İÇİNDE")
    print("   · zincirde yüksekliği kısan `.frame` yok · `.contentShape` var")
    return 0


if __name__ == "__main__":
    sys.exit(main())

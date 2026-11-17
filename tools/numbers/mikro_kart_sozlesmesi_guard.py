#!/usr/bin/env python3
"""
MİKRO-KART SÖZLEŞMESİ — yedinci kart dili doğamaz.
(2026-09-08, indeks:3.0 / ADIM 0 kalem 0.5)

═══ KALEM NE İSTİYOR ══════════════════════════════════════════════════════════
`ADIM 0 · 0.5` şöyle: *"PnlInfoCard sözleşmesi M1-M13 KARARA BAĞLANIR
(uygulama değil, hüküm) — Aşağıdaki her adım mikro-kart yazacak; sözleşme
yoksa yedinci kart dili doğar. **Karar bedava, borç pahalı.**"*

═══ ÖLÇÜM: SÖZLEŞME KARARA BAĞLANMIŞ, AMA KAPISI YOK ══════════════════════════
M1-M13 diye ENUMERE bir liste bu depoda YOK — arandı: `docs/`, `~/.claude/plans`
(`PLAN.md` ve tasarım anlatımı). Oradaki `M1`/`M13` isabetleri BAŞKA işlerin
MUTASYON etiketleridir, bu sözleşme değil. Liste, bu belgeyi besleyen dokuz
yüzey spec'inden birinde yaşıyor ve o spec diskte değil.

AMA KALEMİN AMACI LİSTEYE BAĞLI DEĞİL ve o amaç ZATEN karara bağlanmış —
kararın kendisi `PnLInfoCard.swift`in içinde yazılı:

  · ZIT RENK SÖZLEŞMESİ: *"aynı gerçek iki ekranda farklı konuşuyordu.
    `ActivityPnl.PnlValueView` PnL'i kırmızı/yeşil basıyor; bu kart AYNI
    PnL'i renksiz basıyordu… Renk üçlüsü ActivityPnl ile BİREBİR aynı
    (**yeni renk icat edilmez**): negatif `.colorError` · pozitif
    `.colorPrimary1` · sıfır nötr."*
  · SAYI POLİTİKASI §7b.2: *"çağıran ZATEN biçimlenmiş FACT string'i veriyor.
    Buradaki ikinci `formatToShortNumber(value)` çağrısı hem gereksiz hem
    tehlikeliydi: ham bir sayı geçen her yeni çağıranın para değerini
    SESSİZCE kısaltırdı. Kart artık verilen string'i AYNEN basar."*
  · [ARAŞTIRILMADI §5/B1-10]: `trend` decode ediliyor ama değer kümesi
    sunucuda doğrulanmadı → **renk kaynağı `trend` DEĞİL**.

⇒ Eksik olan KARAR değil KAPIYDI. Bu nöbet o kapıdır: sözleşme yazılı ama
  hiçbir şey yeni bir mikro-kartın kendi rengini/biçimini icat etmesini
  engellemiyordu. "Karar bedava, borç pahalı" — karar verilmiş, borcu
  engelleyen çit yoktu.

═══ NEDEN İKİZ AYRICA ÖLÇÜLÜYOR ══════════════════════════════════════════════
Kusurun DOĞDUĞU şekil buydu: aynı gerçek (PnL) iki ekranda farklı konuşuyordu.
Tek yüzeyi çivilemek o kusuru YARIM kapatır — ikizinde yaşamaya devam eder
([[feedback_ikiz_ekran]]). Bu yüzden nöbet İKİ yüzeyin işaret renklerini
KARŞILAŞTIRIR, ayrı ayrı doğru olmalarıyla yetinmez.

⚠ NÖTR RENK AYRIŞABİLİR VE BU BİLEREKTİR: kart `.colorTextDark` (kahraman
datum, tam kontrast), çip `.colorTextMutedDark2` (satır-içi, ikincil). Ayrışan
şey İŞARETLİ dal olsaydı kusur olurdu; nötr dal bağlam farkıdır.

Kullanım:  python3 tools/numbers/mikro_kart_sozlesmesi_guard.py
Çıkış   :  0 yeşil · 1 ihlal · 2 vakum
"""

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]

KART = "CryptoHighway/NewComponents/Activity/PnLInfoCard.swift"
IKIZ = "CryptoHighway/NewComponents/Activity/ActivityPnl.swift"

# 13.1 (2026-09-10): üçlünün RENKLERİ RDL kanonuna taşındı — yasa AYNI kaldı
# ("yeni renk icat edilmez, kart ile ikiz BİREBİR"), yalnız kanon değişti:
# kâr/zarar `.colorError`(#FF3B30 = hata rengi) / `.colorPrimary1`(#32D77E)
# ile değil, RDL sözlüğünün brandRed (#EF4444 sell/short/loss) / brandGreen
# (#10B981 buy/long/profit) token'larıyla çizilir. Ölçüm ve göç:
# tools/numbers/renk_rolu_guard.py (üç paralel sistem → bir).
NEGATIF = ".brandRed"
POZITIF = ".brandGreen"

# Kartın ASLA çağıramayacağı biçimleyiciler: çağıran FACT string'i verir.
KISALTANLAR = [
    "formatToShortNumber", "TrueScale.short", "TrueScale.compact",
    "TrueScale.abbreviated", ".notation(.compactName)",
]

# Üç parçalı gramer — her parçanın ölçülebilir imzası.
GRAMER = [
    # ⚠ EYEBROW GRAMERİ ARTIK TEK BİR ROLDE (2026-09-14): `.rdlYazi(.bolum)`
    #   mono + black + tracking + yerele duyarlı BÜYÜK HARF'i birlikte verir.
    #   Üç ayrı imzayı aramak, grameri ELLE kuran kartı ödüllendirip
    #   ROLÜ kullananı cezalandırırdı — sözleşmenin tersi.
    ("eyebrow (mono · black · tracking — ya da `.rdlYazi` rolü)",
     [r"design:\s*\.monospaced|\.monoOlcekli\(|\.rdlYazi\(",
      r"weight:\s*\.black|\.rdlYazi\(",
      r"\.tracking\(|\.rdlYazi\("]),
    # X415 (2026-11-17): ölçekli mono katmanı (`Font.monoOlcekli`, sabit puntonun Dynamic Type karşılığı) da mono imzadır —
    #   kardeş ölçek süpürmesi sabit `.system(… design: .monospaced)`ı ona taşıdı; aile ve ağırlık aynı.
    ("kahraman datum (mono · bold)",
     [r"design:\s*\.monospaced|\.monoOlcekli\(", r"weight:\s*\.bold"]),
    ("açıklama (Inter · light)",
     [r"\.inter\(", r"weight:\s*\.light"]),
]


def _yorum_soy(kaynak: str) -> str:
    """Yorumları boşlukla doldurur; satır yapısı korunur.

    ZORUNLU VE BU DOSYADA ÖZELLİKLE: `PnLInfoCard`ın gerekçe yorumu
    `formatToShortNumber`ı ADIYLA anıyor ("Buradaki ikinci
    `formatToShortNumber(value)` çağrısı hem gereksiz hem tehlikeliydi").
    Soyulmazsa nöbet kendi kararının KAYDINI ihlal sayardı
    ([[feedback_yorum_kodu_taklit_eder]]).
    """
    cikti = []
    i, n, durum = 0, len(kaynak), "normal"
    while i < n:
        ch, ikili = kaynak[i], kaynak[i:i + 2]
        if durum == "normal":
            if ikili == "//":
                durum, i = "satir", i + 2
                cikti.append("  ")
                continue
            if ikili == "/*":
                durum, i = "blok", i + 2
                cikti.append("  ")
                continue
            if ch == '"':
                durum = "string"
            cikti.append(ch)
            i += 1
            continue
        if durum == "satir":
            cikti.append("\n" if ch == "\n" else " ")
            if ch == "\n":
                durum = "normal"
            i += 1
            continue
        if durum == "blok":
            if ikili == "*/":
                durum, i = "normal", i + 2
                cikti.append("  ")
                continue
            cikti.append("\n" if ch == "\n" else " ")
            i += 1
            continue
        if ch == "\\" and i + 1 < n:
            cikti.append(kaynak[i:i + 2])
            i += 2
            continue
        if ch == '"' or ch == "\n":
            durum = "normal"
        cikti.append(ch)
        i += 1
    return "".join(cikti)


def _govde(kod, desen):
    """`desen`in ilk eşleşmesinden sonraki `{ … }` bloğu (parantez eşli)."""
    m = desen.search(kod)
    if not m:
        return None
    bas = kod.find("{", m.end() - 1)
    if bas == -1:
        return None
    d = 0
    for j in range(bas, len(kod)):
        if kod[j] == "{":
            d += 1
        elif kod[j] == "}":
            d -= 1
            if d == 0:
                return kod[bas:j + 1]
    return None


def _isaret_renkleri(kod: str, desen: str):
    """İşaretli dalın (negatif/pozitif) andığı renkleri döner.

    Yöntem: koşulun geçtiği satırdan itibaren 5 satırlık pencere — çünkü
    her iki yüzey de üçlüyü tek ifadede yazıyor (ternary zinciri).
    Bulamazsa None: 'renk yok' ile 'ölçemedim' aynı şey DEĞİLDİR.
    """
    m = re.search(desen, kod)
    if not m:
        return None
    bas = kod.rfind("\n", 0, m.start()) + 1
    pencere = "\n".join(kod[bas:].split("\n")[:6])
    return {r for r in (NEGATIF, POZITIF) if r in pencere}, pencere


def main():
    kodlar = {}
    for ad, bagil in (("kart", KART), ("ikiz", IKIZ)):
        p = KOK / bagil
        if not p.exists():
            print(f"🔴 VAKUM: dosya yok — {bagil}")
            print("   Yüzey taşındıysa nöbetin yolu da taşınmalı; sessiz yeşil YOK.")
            return 2
        kodlar[ad] = _yorum_soy(p.read_text(encoding="utf-8"))

    ihlal = []

    # ═══ Y1 · KARTIN İŞARET RENGİ TEK ÜÇLÜ ═══════════════════════════════
    # X381 · Onay 292 Kalem 1: iki yüzey de yönü basılan sanal $'tan okur, üçlüyü tek kurala verir
    # (`skYonRengi(P1XSymbol.yon(…), kar: .brandGreen, zarar: .brandRed…)`); işaret dalı o satırdır.
    k = _isaret_renkleri(kodlar["kart"], r"skYonRengi\(P1XSymbol\.yon\(signal\)")
    if k is None:
        print("🔴 VAKUM: kartın işaret dalı (`skYonRengi(P1XSymbol.yon(signal)…`) bulunamadı.")
        print("   Renk kaynağı yeniden yazılmış olabilir; ölçüm anlamsızdır.")
        return 2
    kart_renk, kart_pencere = k
    for renk, rol in ((NEGATIF, "negatif"), (POZITIF, "pozitif")):
        if renk not in kart_renk:
            ihlal.append(
                f"`PnlInfoCard` {rol} dalında `{renk}` KULLANMIYOR — kartın "
                "kendi kararı 'yeni renk icat edilmez' diyor ve üçlüyü "
                "`ActivityPnl` ile birebir eşitliyor.")

    # ═══ Y2 · KART BİÇİMLEMEZ (çağıran FACT verir) ═══════════════════════
    for kis in KISALTANLAR:
        if kis in kodlar["kart"]:
            ihlal.append(
                f"`PnlInfoCard` KISALTAN biçimleyici çağırıyor (`{kis}`) — kartın "
                "kendi kararı: 'ham bir sayı geçen her yeni çağıranın para "
                "değerini SESSİZCE kısaltırdı. Kart artık verilen string'i AYNEN "
                "basar.'")

    # ═══ Y3 · RENK KAYNAĞI `signal`, `trend` DEĞİL ═══════════════════════
    # 🔴 İLK YAZIMIM 6 SATIRLIK PENCEREYE BAKIYORDU ve MK5d'yi kaçırdı:
    #    `trend` koşul satırının ÜSTÜNDE de renk üretebilir. Yasa "şu satırda
    #    trend geçmesin" değil, "RENK HESABI trend okumasın" — o yüzden
    #    ölçülen şey TÜM `valueColor` gövdesidir.
    renk_govde = _govde(kodlar["kart"],
                        re.compile(r"private\s+var\s+valueColor\s*:"))
    if renk_govde is None:
        print("🔴 VAKUM: `valueColor` gövdesi ayrıştırılamadı.")
        return 2
    if "trend" in renk_govde or "trend" in kart_pencere:
        ihlal.append(
            "Kartın renk kaynağı `trend`e bağlanmış — `trend` decode ediliyor "
            "ama değer kümesi sunucuda DOĞRULANMADI ([ARAŞTIRILMADI §5/B1-10]). "
            "Doğrulanmamış bir alandan renk üretmek, oyuncuya ölçülmemiş bir "
            "yargı göstermektir.")

    # ═══ Y4 · ÜÇ PARÇALI GRAMER ══════════════════════════════════════════
    for ad, desenler in GRAMER:
        eksik = [d for d in desenler if not re.search(d, kodlar["kart"])]
        if eksik:
            ihlal.append(
                f"Mikro-kart grameri EKSİK — {ad}: {len(eksik)} imza yok "
                f"({', '.join(eksik)}). Gramer bozulursa sonraki kart onu "
                "emsal alır ve yedinci dil oradan doğar.")

    # ═══ Y5 · İKİZ AYRIŞAMAZ (kusurun DOĞDUĞU şekil) ═════════════════════
    i = _isaret_renkleri(kodlar["ikiz"], r"skYonRengi\(P1XSymbol\.yon\(value\)")
    if i is None:
        print("🔴 VAKUM: ikizin işaret dalı (`skYonRengi(P1XSymbol.yon(value)…`) bulunamadı.")
        return 2
    ikiz_renk, _ = i
    if kart_renk != ikiz_renk:
        ihlal.append(
            f"İKİZ AYRIŞTI — kart {sorted(kart_renk)} · çip {sorted(ikiz_renk)}. "
            "Kusurun DOĞDUĞU şekil tam olarak buydu: aynı gerçek (PnL) iki "
            "ekranda farklı konuşuyordu. Tek yüzeyi düzeltmek onu YARIM kapatır.")

    if ihlal:
        print(f"🔴 MİKRO-KART SÖZLEŞMESİ KIRILDI — {len(ihlal)} ihlal:")
        for s in ihlal:
            print(f"   ✕ {s}")
        print("   Sözleşme KARARA BAĞLANMIŞTI; eksik olan çitti. 'Karar bedava,")
        print("   borç pahalı' — bir sonraki mikro-kart bu sözleşmeyi emsal alır.")
        return 1

    print(f"✅ Mikro-kart sözleşmesi çivili: işaret üçlüsü {sorted(kart_renk)} "
          f"kart↔çip BİREBİR · kart biçimlemiyor (çağıran FACT verir) · "
          f"renk kaynağı `signal` ({len(GRAMER)}/3 gramer parçası yerinde)")
    return 0


sys.exit(main())

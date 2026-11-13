#!/usr/bin/env python3
"""KAYDIRMA BAĞLAMI NÖBETİ — kaydırılamayan bir ekranda sığmayan her şey YOKTUR.

═══ NİYE VAR — PARA TEZGÂHINDA ÖLÇÜLDÜ ════════════════════════════════════
2026-09-12, kervan ekranı simülatörde açıldı ve probe jesti şunu bastı:

    [probe] scroll 0 → SCROLLVIEW YOK

Ekranda bir kaydırma bağlamı HİÇ YOKTU. Görünen sonuç: ilk ürün satırı saatin
altında kaldı, liste ekranın dibinden taştı — ve ekranın ÜST YARISI (teklif
rayı · Premium/Gold/P1X sekmeleri · Premium kartı · "Open plans" girişi ·
"Virtual content only" beyanı · MERCHANT ZONE başlığı ve filtreleri) hiç
görünmedi. Yani PARA YOLUNUN TEZGÂHI vardı ve oyuncu onu göremiyordu.

Kök neden İKİ DOSYANIN BİRBİRİNİ BEKLEMESİYDİ: `MerchantItems` künyesi
*"Outer ScrollView yok — parent zaten kendi scroll context'ini sağlıyor"*
diyor; `TerminalCaravanView` ise sağlamıyordu. İki yorumun ortasında bir
boşluk kaldı ve o boşluk oyuncunun ekranıydı.

═══ YASA ═══════════════════════════════════════════════════════════════════
Y1 · İTİLEN HER HEDEF ya KENDİ kaydırma bağlamını taşır, ya da SABİT YÜZEY
     defterinde GEREKÇESİYLE yazılıdır. Defter bir MANDALDIR: küçülebilir,
     sessizce BÜYÜYEMEZ.
Y2 · VAKUM — `MainFlowRouter` içinden en az `EN_AZ_HEDEF` hedef görünüm
     çıkarılmalı ve her birinin dosyası bulunmalı. Sıfır hedef bir başarı
     değil bir körlüktür.

⚠ KAPSAM DÜRÜSTLÜĞÜ: bu nöbet HEDEF DOSYAYA bakar, çocuk bileşenlere değil.
  Bir hedefin kaydırıcısı bir çocukta olabilir ve bu MEŞRUDUR (ölçüldü:
  `LeaderBoard` → `LeaderBoardListView` kaydırıyor). Bu yüzden liste bir
  YASAK değil bir DEFTERDİR: her satır "niye burada" diye cevap verir ve
  yeni bir ad eklendiğinde KIRMIZI yanar — yani yeni bir ekran kaydırma
  bağlamı olmadan sessizce inemez.

⚠ YORUM KODU TAKLİT EDER: `ScrollView` bir yorumda geçebilir ve geçiyor
  (`PnlAnalysisView`: *"footer `ScrollView` içeriğinin sonundaydı"*). Tarama
  önce yorumları ayıklar.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
ROUTER = KOK / "CryptoHighway/Routing/MainFlowRouter.swift"

KAYDIRICI = ("ScrollView", "List(", "List {", "ScrollViewReader", "TabView")
EN_AZ_HEDEF = 50

# ── SABİT YÜZEY DEFTERİ — her satır ÖLÇÜLMÜŞ bir gerekçe taşır ──────────────
#    Bu bir muafiyet listesi değil bir BORÇ defteridir: kısalabilir, uzayamaz.
SABIT_YUZEYLER = {
    "LFAPlayView": "OYUN SAHNESİ — tek ekrana sabit; kaydırma tap-zone jestiyle çakışır (LFA DONUK).",
    "LeaderBoard": "Kaydırıcı ÇOCUKTA: `LeaderBoardListView` (ölçüldü 2026-09-12).",
    "AccountInfo": "ÖLÇÜLMEDİ — probe rotası yok; kare alınana kadar borç olarak durur.",
    "HistoryDetailView": "ÖLÇÜLMEDİ — parametre ister, probe rotası yok.",
    "StanceChamberView": "ÖLÇÜLMEDİ — probe rotası yok.",
    "OpenSourceLicensesSheet": "Kaydırıcı ÇOCUKTA: `LisansSayfasi` (WKWebView'un kendi scrollView'u; X151 Lisans151KareOlcum `<dil>-kaydir.png` ölçtü, 2026-11-13).",
}


def kod(metin: str) -> str:
    """Yorumsuz gövde — `ScrollView` bir yorumda geçtiğinde kod sayılmaz."""
    return "\n".join(satir.split("//")[0] for satir in metin.splitlines())


def main() -> int:
    if not ROUTER.exists():
        print(f"🔴 Y2 · VAKUM: yönlendirici bulunamadı ({ROUTER})")
        return 1

    router = ROUTER.read_text(encoding="utf-8")
    adlar = set()
    for m in re.finditer(r"^\s*case \.[A-Za-z]+(?:\([^)]*\))?:\s*([A-Z][A-Za-z0-9_]*)\s*\(",
                         router, re.M):
        adlar.add(m.group(1))

    if len(adlar) < EN_AZ_HEDEF:
        print(f"🔴 Y2 · VAKUM: yalnız {len(adlar)} hedef görünüm çıkarıldı "
              f"(en az {EN_AZ_HEDEF}). Tarama KÖR — yeşil sayılmaz.")
        return 1

    swiftler = {p.stem: p for p in (KOK / "CryptoHighway").rglob("*.swift")}
    ihlal: list[str] = []
    kaydiran = 0
    bulunamayan = 0

    for ad in sorted(adlar):
        yol = swiftler.get(ad)
        if yol is None:
            bulunamayan += 1
            ihlal.append(f"Y2 · '{ad}' hedefi yönlendiricide var ama DOSYASI yok")
            continue
        if any(k in kod(yol.read_text(encoding="utf-8")) for k in KAYDIRICI):
            kaydiran += 1
            if ad in SABIT_YUZEYLER:
                ihlal.append(
                    f"Y1 · '{ad}' artık KENDİ kaydırıcısını taşıyor — defterden ÇIKARILMALI "
                    f"(mandal küçülür, satır ölü kalmaz)")
            continue
        if ad not in SABIT_YUZEYLER:
            ihlal.append(
                f"Y1 · '{ad}' itilen bir hedef ve kaydırma bağlamı YOK — sığmayan her şey "
                f"ULAŞILAMAZ. Ya `ScrollView` ekle ya SABİT YÜZEY defterine GEREKÇESİYLE yaz.")

    if ihlal:
        print(f"🔴 KAYDIRMA BAĞLAMI — {len(ihlal)} ihlal:")
        for i in ihlal:
            print("   " + i)
        return 1

    print(f"✅ kaydırma bağlamı — {len(adlar)} hedef · {kaydiran} kendi kaydırıcısıyla · "
          f"{len(SABIT_YUZEYLER)} sabit yüzey defterde")
    return 0


sys.exit(main())

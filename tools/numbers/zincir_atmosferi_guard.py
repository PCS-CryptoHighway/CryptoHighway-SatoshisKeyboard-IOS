#!/usr/bin/env python3
"""
ZİNCİR ATMOSFERİ NÖBETİ — giriş zincirinin gökyüzü TEKTİR
(2026-08-22, envanter [PK-görsel-18])

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Giriş zincirinin zemini ÜÇ dosyada ayrı ayrı çiziliyordu ve yalnız BİRİ
kuşanılmış doktrini okuyordu:

  · `View/Auth/ThresholdBackdrop.swift` → `identityAmbienceLine` OKUR;
    kuşanmışsa `DoctrineAtmosphere`, değilse startBG.   (KOŞULLU)
  · `View/Auth/CreateAccount/StartView.swift`  → koşulsuz startBG.  (SOĞUK)
  · `View/Auth/CreateAccount/CreateAccount.swift` → koşulsuz startBG. (SOĞUK)

Doktrin kuşanmış oyuncunun yürüyüşü:
  AuthOptions(sıcak) → StartView(SOĞUK) → CreateAccount(SOĞUK) → CreateName(sıcak)
Atmosfer zincirin tam BAŞINDA iki kez kopuyordu.

🔴 KUSUR NEDEN GÖRÜNMEDİ: kuşanmamış oyuncuda üç dosya da AYNI görseli
basıyor. Ekran görüntüsü alan herkes ("kurulum boş") yeşil görüyordu —
aracın başarısızlığı başarısıyla aynı şekle sahipti. Bu yüzden bu nöbet
görüntüye değil, KARARIN KAÇ YERDE YAŞADIĞINA bakar.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
1. 🔴 KAFES TEKTİR — `Image("startBG")` YALNIZ `ThresholdBackdrop.swift`te
   geçebilir. İkinci bir kopya, `worn` okumayı unutmuş yeni bir soğuk ekran
   demektir (kusur tam böyle doğdu).
2. 🔴 ZİNCİR BAŞI BAĞLI — `StartView.swift` ve `CreateAccount.swift`
   `ThresholdBackdrop()` çağırır. (Bu kalemin doğrudan geri-dönüş kapısı.)
3. 🔴 DEMİR KURAL / build 219→220 — kafeste `scaledToFill()` DAİMA
   `geo`-frame + `clipped()` ile sarılır. Kafessiz `scaledToFill` görselin
   ideal genişliğiyle ZStack'i itiyor, TÜM içerik sağa taşıyordu (Apple
   butonu ekran dışı). Kafes tek yere taşındı; kural onunla taşındı.
4. 🔴 DOKUNMA SÖZLEŞMESİ — taban `Color.colorTabBar` DOKUNULABİLİR kalır,
   yalnız GÖRSEL katman `allowsHitTesting(false)` taşır. Bir ZStack'in
   dokunma bölgesi çocuklarının BİRLEŞİMİdir; taban katman susturulursa
   çağrı yerlerindeki `.onTapGesture { hideKeyboard() }` sessizce ÖLÜR
   (buton yok, hata yok — sadece klavye kapanmaz).
5. 🔴 KLAVYE EKRANI = ZİNCİR EKRANI — `View/Auth/` altında `hideKeyboard()`
   çağıran her yüzey `ThresholdBackdrop()` da çağırır. Kendi zeminini çizen
   bir klavye ekranı, 4'ün taşıyıcısını kaybetmiş demektir.

═══ NEDEN KARE DEĞİL, KOD ═══════════════════════════════════════════════════
Kalemin önerdiği kapı bir KARE ÇİFTİYDİ (kuşanmış/kuşanmamış kurulumda dört
ekran görüntüsü). O kapı gerçek ama tek-atışlıktır: bir sonraki ekran
eklendiğinde kimse tekrar koşmaz ve kusur aynı sessiz şekilde geri gelir.
Buradaki beş sözleşme kusur DURURKEN kırmızı yanar, her nöbet turunda koşar
ve yeni bir Auth ekranı doğduğu anda onu da ölçer.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"
AUTH = KAYNAK / "View" / "Auth"
KAFES = AUTH / "ThresholdBackdrop.swift"

# Zincirin BAŞI — bu kalemin kapattığı iki soğuk ekran.
ZINCIR_BASI = (
    AUTH / "CreateAccount" / "StartView.swift",
    AUTH / "CreateAccount" / "CreateAccount.swift",
)

# Taban rengin SUSTURULMASI: `Color.colorTabBar` tek başına bir satırda
# (gradient içindeki `Color.colorTabBar, .clear` DEĞİL — orada hemen virgül
# gelir) ve peşinden zincirin herhangi bir yerinde allowsHitTesting(false).
# M1-E K4 (E-1): taban artık `Color.rdlDerinlik` (Pro'da `colorTabBar`ın
# kendisi). Sözleşme rengin ADI değil katmanın VARLIĞI ve dokunulabilirliğidir;
# iki yazım da tabandır.
TABAN_SUSTURULDU = re.compile(
    r"Color\.(?:colorTabBar|rdlDerinlik)[ \t]*\r?\n"
    r"(?:[ \t]*\.[A-Za-z_][A-Za-z0-9_]*\([^\n]*\)[ \t]*\r?\n)*?"
    r"[ \t]*\.allowsHitTesting\([ \t]*false[ \t]*\)"
)
# Taban katmanın VARLIĞI (çıplak `Color.colorTabBar` satırı).
TABAN_VAR = re.compile(r"Color\.(?:colorTabBar|rdlDerinlik)[ \t]*\r?\n")

GORSEL = re.compile(r'Image\("startBG"\)')


def kodu_ayikla(src: str) -> str:
    """Yorumları düşür — bir kusurun ANLATILMASI ihlal değildir.

    (Bu dosyanın kapattığı kusur, tam da kaldırılan blokların YORUMLA
    kayda geçirilmesini gerektiriyor; yorum taraması yanlış kırmızı yakardı.)
    """
    src = re.sub(r"/\*[\s\S]*?\*/", "", src)
    cikti = []
    for satir in src.split("\n"):
        i = satir.find("//")
        if i < 0:
            cikti.append(satir)
            continue
        once = satir[:i]
        # `//` bir dize literalinin içindeyse satır kod olarak kalır.
        cikti.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(cikti)


def gorsel_blogu(kod: str) -> str | None:
    """Kafesteki görsel katmanın modifier zinciri (Image → else bloğu sonu)."""
    m = GORSEL.search(kod)
    if not m:
        return None
    return kod[m.start():]


def dedektorler_calisiyor_mu() -> list[str]:
    """🔴 VAKUM: her dedektör ÖNCE sentetik mutasyonda kırmızı yanmalı.

    Bir dedektörün kör olması ile ekranın temiz olması AYNI şekle sahiptir
    (ikisi de 'ihlal yok' der). Ayrım burada ölçülür.
    """
    ariza = []

    if not GORSEL.search('Image("startBG")\n    .resizable()'):
        ariza.append("GÖRSEL deseni kendi sentetik örneğini bulamadı.")
    if GORSEL.search('Image("otherBG")'):
        ariza.append("GÖRSEL deseni yanlış görsele de eşleşiyor.")

    # Taban susturma: mutant kırmızı, temiz yeşil.
    mutant = "                Color.colorTabBar\n                    .allowsHitTesting(false)\n"
    mutant_zincirli = (
        "                Color.colorTabBar\n"
        "                    .ignoresSafeArea()\n"
        "                    .allowsHitTesting(false)\n"
    )
    temiz = "                Color.colorTabBar\n\n                if worn != nil {\n"
    gradient = "LinearGradient(colors: [Color.colorTabBar, .clear])\n    .allowsHitTesting(false)\n"
    if not TABAN_SUSTURULDU.search(mutant):
        ariza.append("DOKUNMA dedektörü doğrudan mutasyonu KAÇIRDI.")
    if not TABAN_SUSTURULDU.search(mutant_zincirli):
        ariza.append("DOKUNMA dedektörü araya modifier girince KÖR.")
    if TABAN_SUSTURULDU.search(temiz):
        ariza.append("DOKUNMA dedektörü temiz kodda yanlış kırmızı yakıyor.")
    if TABAN_SUSTURULDU.search(gradient):
        ariza.append("DOKUNMA dedektörü gradient içindeki rengi taban sanıyor.")
    if not TABAN_VAR.search(temiz):
        ariza.append("TABAN_VAR deseni çıplak taban katmanı göremiyor.")

    # Yorum ayıklayıcı: kod SAĞ kalmalı, yorum düşmeli.
    ornek = 'let a = 1 // Image("startBG") burada YORUM\nImage("startBG")\n'
    ayiklandi = kodu_ayikla(ornek)
    if len(GORSEL.findall(ayiklandi)) != 1:
        ariza.append("Yorum ayıklayıcı bozuk: yorum ile kod ayrışmıyor.")

    return ariza


def main() -> int:
    ihlaller: list[str] = []

    # ── 🔴 VAKUM 1: dedektörler kör mü?
    for a in dedektorler_calisiyor_mu():
        print(f"🔴 DEDEKTÖR ARIZASI: {a}")
    if dedektorler_calisiyor_mu():
        return 1

    # ── 🔴 VAKUM 2: taranan dosyalar GERÇEKTEN var mı?
    if not AUTH.is_dir():
        print(f"🔴 VAKUM: {AUTH} yok — 'bakamadım' ile 'temiz' aynı değildir.")
        return 1
    dosyalar = sorted(p for p in AUTH.rglob("*.swift"))
    if not dosyalar:
        print("🔴 VAKUM: View/Auth altında HİÇ .swift bulunamadı — boş liste")
        print("   üzerinden verilen 'ihlal yok' hükmü YALANDIR.")
        return 1
    if len(dosyalar) < 10:
        print(f"🔴 VAKUM: yalnız {len(dosyalar)} Auth dosyası görüldü (bugün 18)")
        print("   — yol daralmış olabilir; eksik tarama sessizce yeşil verir.")
        return 1
    if not KAFES.exists():
        print(f"🔴 VAKUM: kafes dosyası yok — {KAFES.relative_to(IOS_KOK)}")
        return 1

    kaynaklar = {p: kodu_ayikla(p.read_text(encoding="utf-8", errors="replace")) for p in dosyalar}
    kafes_kod = kaynaklar[KAFES]

    # ── 1. KAFES TEKTİR
    kopyalar = [p for p, kod in kaynaklar.items() if p != KAFES and GORSEL.search(kod)]
    for p in kopyalar:
        ihlaller.append(
            f"{p.relative_to(IOS_KOK)}: zincirin zeminini KENDİ çiziyor "
            '(`Image("startBG")`). Kuşanmamış oyuncuda bu ekran doğru görünür; '
            "kuşanmış oyuncu burada atmosferi KAYBEDER. Zemin "
            "`ThresholdBackdrop()` ile çizilir — karar tek yerde yaşar."
        )
    if not GORSEL.search(kafes_kod):
        ihlaller.append(
            "ThresholdBackdrop.swift artık startBG basmıyor — kuşanmamış "
            "oyuncunun gökyüzü kayboldu (kafesin `else` dalı)."
        )

    # ── 2. ZİNCİR BAŞI BAĞLI
    for p in ZINCIR_BASI:
        if p not in kaynaklar:
            ihlaller.append(f"{p.relative_to(IOS_KOK)} bulunamadı — zincir başı ölçülemedi.")
        elif "ThresholdBackdrop()" not in kaynaklar[p]:
            ihlaller.append(
                f"{p.relative_to(IOS_KOK)}: `ThresholdBackdrop()` çağrısı YOK. "
                "Zincirin başındaki ekran kendi gökyüzüne düştü — kuşanmış "
                "oyuncu için sıcak→SOĞUK zıplaması geri geldi (PK-görsel-18)."
            )

    # ── 3. DEMİR KURAL: kafes gerçekten kafes mi (build 219→220)
    blok = gorsel_blogu(kafes_kod)
    if blok is None:
        pass  # 1'de zaten raporlandı
    else:
        if "scaledToFill()" in blok:
            if not re.search(r"\.frame\(\s*width:\s*geo\.size\.width", blok):
                ihlaller.append(
                    "ThresholdBackdrop: `scaledToFill()` geo-frame ile "
                    "KAFESLENMEMİŞ. DEMİR KURAL (build 219→220): kafessiz "
                    "scaledToFill görselin ideal genişliğiyle ZStack'i iter, "
                    "TÜM içerik sağa taşar (Apple butonu ekran dışı kalmıştı)."
                )
            if ".clipped()" not in blok:
                ihlaller.append(
                    "ThresholdBackdrop: kafeste `clipped()` yok — frame taşmayı "
                    "keser sanılıyor ama kesmez; 219→220 kırılmasının ikinci yarısı."
                )

    # ── 4. DOKUNMA SÖZLEŞMESİ
    if not TABAN_VAR.search(kafes_kod):
        ihlaller.append(
            "ThresholdBackdrop: tam-ekran taban `Color.colorTabBar` katmanı YOK. "
            "Klavye-dismiss'in taşıyıcısı odur; kaybolursa çağrı yerlerindeki "
            "`.onTapGesture { hideKeyboard() }` sessizce ölür."
        )
    if TABAN_SUSTURULDU.search(kafes_kod):
        ihlaller.append(
            "ThresholdBackdrop: taban `Color.colorTabBar` katmanına "
            "`allowsHitTesting(false)` verilmiş. Bir ZStack'in dokunma bölgesi "
            "çocuklarının BİRLEŞİMİdir — taban susturulunca boş alana dokunmak "
            "klavyeyi KAPATMAZ. Yalnız GÖRSEL katman temassız olur."
        )
    if blok is not None and ".allowsHitTesting(false)" not in blok:
        ihlaller.append(
            "ThresholdBackdrop: GÖRSEL katmanda `allowsHitTesting(false)` yok — "
            "atmosfer katmanı dokunmayı yutar, klavye-dismiss güvenilmez olur."
        )

    # ── 5. KLAVYE EKRANI = ZİNCİR EKRANI
    for p, kod in kaynaklar.items():
        if "hideKeyboard()" not in kod:
            continue
        if "ThresholdBackdrop()" not in kod:
            ihlaller.append(
                f"{p.relative_to(IOS_KOK)}: `hideKeyboard()` çağırıyor ama "
                "`ThresholdBackdrop()` çizmiyor. Klavye-dismiss tam-ekran "
                "dokunulabilir taban katmana dayanır; kendi zeminini çizen ekran "
                "o taşıyıcıyı kaybetmiş olabilir (sessiz kusur: klavye kapanmaz)."
            )

    cagri = sum(1 for kod in kaynaklar.values() if "ThresholdBackdrop()" in kod)
    klavye = sum(1 for kod in kaynaklar.values() if "hideKeyboard()" in kod)

    if ihlaller:
        print(f"🔴 ZİNCİR ATMOSFERİ İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ ZİNCİR ATMOSFERİ TEK")
    print(f"   · {len(dosyalar)} Auth dosyası tarandı; startBG kafesi YALNIZ "
          "ThresholdBackdrop.swift'te")
    print(f"   · zincirin gökyüzü {cagri} ekranda ortak (StartView + CreateAccount dahil)")
    print("   · DEMİR KURAL duruyor: scaledToFill → geo-frame + clipped")
    print(f"   · dokunma sözleşmesi sağlam: taban dokunulabilir, görsel temassız "
          f"({klavye} klavye ekranı ona dayanıyor)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""HAPTİK MANDALI HER YOLA ULAŞIR — kapatan oyuncuda telefon susar (indeks:14.1).

Kalem: *"Ayarlar'daki Haptic Feedback mandalı bütün haptik yollarına ulaşmalı."*

🔴 ÖLÇÜM (2026-09-09): mandal GERÇEK ve GÖRÜNÜRDÜ, ama üç haptik yolundan
yalnız İKİSİ onu okuyordu:

  · `HapticManager.fire`     → `guard SFXManager.shared.hapticEnabled` VARDI
  · `SFXManager.haptic`      → `guard hapticEnabled`                  VARDI
  · global `hapticFeedback()`→ GUARD YOKTU  ← 271 çağrı / 126 dosya

Yani oyuncu mandalı kapatıyor, telefon titremeye devam ediyordu. Bu bir
SESSİZ KAYIP değil ama merdivenin 2. basamağıdır (İDDİA DOĞRULUĞU): ürünün
kendi verdiği söz yalandı — üstelik en çok PARA ekranında (PurchaseScreen 16 ·
HighwayPassView 5 · PurchaseAlerts 2 · CreateStoreItem 2 · VIPStatusView 1 = 26).

NİYE KAPI HİÇ KURULMADI: `grep -rn "hapticEnabled" tools/ scripts/` → **0
isabet**. Buna karşılık `hapticFeedback` `tools/` altında 14 kez geçiyordu —
nöbetler bu fonksiyonu TANIYOR ama guard'ını hiç sormamıştı. Sorulan soru
hep "haptik VAR MI"ydı, hiç "KAPATMA anahtarı oraya ULAŞIYOR MU" değildi. Bu
yüzden her "sessiz dokunuş" kampanyası korumasız API'ye yeni çağrı ekleyerek
borcu 2026-08-27'deki 220'den 271'e BÜYÜTTÜ ([[feedback_hatirlamak_mekanizma_degil]]).

⚠ SAYI DÜZELTMESİ (ham → sınıflandırılmış): teşhis raporu "279 ham − 9 yorum
= 270" diyordu; yorum satırı gerçekte **8**, yani **271**. `grep -c` SATIR
sayar, bu nöbet ise ayıklanmış kod üzerinde EŞLEŞME sayar. İki küme birebir
karşılaştırıldı (aynı 271 dosya:satır çifti, fark sıfır) — sapma yalnız yorum
sayımındaydı ([[feedback_ham_sayi_yaniltir]]).

⚠ ÇAĞRI YERİ SAYMAK BU KAPIYI ÖLÇMEZ. 271 çağrının hiçbirine dokunulmadı ve
dokunulmamalı; kapı TEK TANIMDA durur. Nöbet o yüzden çağrı saymaz, TANIM
GÖVDESİNİ okur ([[feedback_varlik_sorgusu_kordur]] — "geçiyor mu" nöbeti süstür).

DÖRT YASA:
  Y1  TEK TANIM + GUARD: global `hapticFeedback` tam BİR kez tanımlı, gövdesi
      POZİTİF `hapticEnabled` guard'ı taşıyor ve guard ilk `impactOccurred`
      çağrısından ÖNCE geliyor. Ters mantık (`guard !…`) KIRMIZIDIR: mandalı
      açan oyuncuyu susturur, kapatanı titretir — kusurun aynadaki hâli.
      Guard'ın ateşten SONRA gelmesi de kırmızıdır
      ([[feedback_koruma_zamanlamaya_birakilmaz]] — bir guard'ın VAR OLMASI
      doğru aralığı sardığı anlamına gelmez).
  Y2  GERİ GİTME KAPISI: `HapticManager.fire` ve `SFXManager.haptic` kendi
      guard'larını KORUYOR. Bu ikisi 14.1'den ÖNCE kazanılmıştı; Y1 yeşilken
      sessizce sökülebilirlerdi.
  Y3  MANDAL YAŞAR: `Settings.swift` `@AppStorage("hapticEnabled")` + görünür
      `Toggle(isOn: $hapticEnabled)` taşıyor ve `SFXManager` aynı anahtar
      DİZESİNİ okuyor. Mandal ya da anahtar adı giderse guard, kimsenin
      değiştiremediği bir değeri okur — kapı adı kalır, işlevi gider.
  Y4  VAKUM: dosya/gövde okunamazsa, .swift kökü çökerse ya da çağrı yeri
      sayısı sıfıra düşerse KIRMIZI. Boş liste yeşil sayılmaz
      ([[feedback_vakum_basari]] — exit 0 yalan söyleyebilir).

Dönüş: 0 temiz · 1 ihlal · 2 vakum.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"

TANIM_DOSYA = KAYNAK / "Utils/ScaleButtonStyle.swift"
HAPTIC_MANAGER = KAYNAK / "Utils/HapticManager.swift"
SFX_MANAGER = KAYNAK / "Service/SFXManager.swift"
AYARLAR = KAYNAK / "View/Main/Settings/Settings.swift"

# ⚠ TABANLAR ÖLÇÜMDEN GELİR, indeksten DEĞİL (2026-09-09 sayımı):
#   618 .swift · 279 ham `hapticFeedback(` çağrısı (9'u yorum → 270 gerçek).
# Taban gevşek tutuldu: nöbet borcun BÜYÜKLÜĞÜNÜ değil KAPININ varlığını
# ölçer; amaç yanlış kırmızı üretmeden "kök yanlış / ağaç boş" hâlini yakalamak.
MIN_SWIFT = 400
MIN_CAGRI = 50

ATES = re.compile(r"\b(?:impactOccurred|notificationOccurred|selectionChanged)\s*\(")
# Guard'ın kendisi: opsiyonel `!` YAKALANIR ki ters mantık sessizce geçmesin.
GUARD = re.compile(
    r"\bguard\b[^\n{]*?(!\s*)?(?:SFXManager\s*\.\s*shared\s*\.)?hapticEnabled\b[^\n{]*?\belse\b"
)


def kodu_ayikla(metin: str) -> str:
    """Yorum ve dizeler BOŞLUKLA değiştirilir — uzunluk/satır korunur.

    Bu depo kararlarını yorumda uzun uzun ALINTILAR ve bu dosyanın kendi
    başlığı `guard SFXManager.shared.hapticEnabled` metnini üç kez yazıyor.
    Yorumu koda sayan nöbet kendi kuralını yanlış YEŞİL gösterir
    ([[feedback_yorum_kodu_taklit_eder]] — tek oturumda üç kez ısırdı).
    """
    metin = re.sub(r"/\*.*?\*/", lambda m: " " * len(m.group(0)), metin, flags=re.S)
    metin = re.sub(r"//[^\n]*", lambda m: " " * len(m.group(0)), metin)
    metin = re.sub(r'"(?:[^"\\\n]|\\.)*"', lambda m: " " * len(m.group(0)), metin)
    return metin


def govde(kod: str, imza: re.Match):
    """İmzadan sonraki ilk `{`den eşleşen `}`ye kadar olan gövde metni.

    Yorumlar/dizeler ZATEN boşlukla değiştirilmiş olmalı; aksi hâlde bir
    dizedeki süslü parantez sayacı kaydırır.
    """
    ac = kod.find("{", imza.end())
    if ac < 0:
        return None
    derinlik = 0
    for i in range(ac, len(kod)):
        if kod[i] == "{":
            derinlik += 1
        elif kod[i] == "}":
            derinlik -= 1
            if derinlik == 0:
                return kod[ac + 1:i]
    return None


def guard_denetle(govde_metni: str, ad: str, hatalar: list) -> None:
    """POZİTİF guard var mı, ve ATEŞTEN ÖNCE mi. Yoksa `hatalar`a yazar."""
    m = GUARD.search(govde_metni)
    if not m:
        hatalar.append(
            "✕ %s — `hapticEnabled` guard'ı YOK.\n"
            "     Sonucu: mandalı KAPATAN oyuncuda bu yol yine titrer." % ad
        )
        return
    if m.group(1):
        hatalar.append(
            "✕ %s — guard TERS mantıkla yazılmış (`guard !…hapticEnabled`).\n"
            "     Sonucu: mandalı AÇAN oyuncu sessiz kalır, KAPATAN titrer — "
            "kusurun aynadaki hâli." % ad
        )
        return
    ates = ATES.search(govde_metni)
    if ates and ates.start() < m.start():
        hatalar.append(
            "✕ %s — guard ateşten SONRA geliyor (ateş @%d, guard @%d).\n"
            "     Sonucu: titreşim guard'a VARMADAN çıkar; guard yalnız "
            "sonrasını korur." % (ad, ates.start(), m.start())
        )


def oku(yol: Path, hatalar: list):
    """Dosyayı ayıklanmış kod olarak döndürür; yoksa VAKUM (None)."""
    if not yol.exists():
        hatalar.append("🔴 VAKUM: `%s` yok." % yol.relative_to(KOK))
        return None
    return kodu_ayikla(yol.read_text(encoding="utf-8"))


def main() -> int:
    vakum: list = []

    tanim_kod = oku(TANIM_DOSYA, vakum)
    hm_kod = oku(HAPTIC_MANAGER, vakum)
    sfx_kod = oku(SFX_MANAGER, vakum)
    ayar_kod = oku(AYARLAR, vakum)
    if vakum:
        for satir in vakum:
            print(satir)
        print("   Bu bir 'ihlal yok' hâli DEĞİLDİR — kapı ölçülemedi.")
        return 2

    # ═══ Y4 · VAKUM — kök ve çağrı yeri ağacı ayakta mı ═══════════════════
    dosyalar = sorted(KAYNAK.rglob("*.swift"))
    if len(dosyalar) < MIN_SWIFT:
        print("🔴 VAKUM: yalnız %d .swift tarandı (beklenen ≥%d) — kök yanlış."
              % (len(dosyalar), MIN_SWIFT))
        return 2

    # TEK GEÇİŞ: hem çağrı yerleri hem TANIM sayısı burada toplanır. Ağaç iki
    # kez okunursa iki sayı iki farklı ana ait olur — eşzamanlı ajanların
    # düzenlediği bir depoda bu, sessizce tutarsız bir karne üretir.
    cagri = 0
    cagri_dosya = set()
    tanim_sayisi = 0
    for p in dosyalar:
        kod = kodu_ayikla(p.read_text(encoding="utf-8"))
        n = len(re.findall(r"(?<!func )\bhapticFeedback\s*\(", kod))
        if n:
            cagri += n
            cagri_dosya.add(p)
        tanim_sayisi += len(re.findall(r"\bfunc\s+hapticFeedback\s*\(", kod))
    if cagri < MIN_CAGRI:
        print("🔴 VAKUM: `hapticFeedback(` çağrısı %d bulundu (beklenen ≥%d).\n"
              "   Ağaç boşsa kapı 'ihlalsiz' görünür; bu ölçüm değil KÖRLÜKTÜR."
              % (cagri, MIN_CAGRI))
        return 2

    hatalar: list = []

    # ═══ Y1 · TEK TANIM + GUARD ══════════════════════════════════════════
    tanimlar = list(re.finditer(r"\bfunc\s+hapticFeedback\s*\(", tanim_kod))
    hepsi = tanim_sayisi
    if hepsi != 1:
        print("🔴 TEK TANIM BOZULDU: `func hapticFeedback` %d kez tanımlı "
              "(beklenen 1)." % hepsi)
        print("   İkinci bir tanım guard'sız doğarsa kapı sessizce delinir; "
              "sıfır tanım ise ölçüm dayanağını kaybeder.")
        return 1 if hepsi > 1 else 2
    if not tanimlar:
        print("🔴 VAKUM: tek tanım `%s` içinde DEĞİL — nöbetin çapası kaymış."
              % TANIM_DOSYA.relative_to(KOK))
        return 2

    g = govde(tanim_kod, tanimlar[0])
    if g is None:
        print("🔴 VAKUM: `hapticFeedback` gövdesi ayrıştırılamadı.")
        return 2
    guard_denetle(g, "global `hapticFeedback()` (%d çağrı / %d dosya)"
                  % (cagri, len(cagri_dosya)), hatalar)

    # ═══ Y2 · GERİ GİTME KAPISI ══════════════════════════════════════════
    for kod, desen, ad in (
        (hm_kod, r"\bstatic\s+func\s+fire\s*\(", "`HapticManager.fire`"),
        (sfx_kod, r"\bfunc\s+haptic\s*\(", "`SFXManager.haptic`"),
    ):
        imza = re.search(desen, kod)
        if not imza:
            print("🔴 VAKUM: %s imzası bulunamadı — nöbetin çapası kaymış." % ad)
            return 2
        gv = govde(kod, imza)
        if gv is None:
            print("🔴 VAKUM: %s gövdesi ayrıştırılamadı." % ad)
            return 2
        guard_denetle(gv, ad, hatalar)

    # ═══ Y3 · MANDAL YAŞAR ═══════════════════════════════════════════════
    # ⚠ Anahtar ADI dize içinde yaşar; `kodu_ayikla` dizeleri siler. Bu iki
    #   okuma bilerek HAM metin üzerinde yapılır — aranan şey KODUN KENDİSİ
    #   değil, kodun taşıdığı anahtar dizesidir.
    ayar_ham = AYARLAR.read_text(encoding="utf-8")
    sfx_ham = SFX_MANAGER.read_text(encoding="utf-8")
    if not re.search(r'@AppStorage\s*\(\s*"hapticEnabled"\s*\)', ayar_ham):
        hatalar.append("✕ Ayarlar — `@AppStorage(\"hapticEnabled\")` YOK; "
                       "mandalın deposu kayıp.")
    if not re.search(r"Toggle\s*\(\s*isOn:\s*\$hapticEnabled", ayar_ham):
        hatalar.append("✕ Ayarlar — görünür `Toggle(isOn: $hapticEnabled)` YOK; "
                       "guard kimsenin çeviremediği bir mandalı okur.")
    if '"hapticEnabled"' not in sfx_ham:
        hatalar.append("✕ `SFXManager` — `\"hapticEnabled\"` anahtar dizesi YOK; "
                       "guard ile mandal ARTIK AYNI kutuya bakmıyor olabilir.")

    if hatalar:
        print("🔴 HAPTİK MANDALI HER YOLA ULAŞMIYOR — %d ihlal" % len(hatalar))
        for h in hatalar:
            print("  " + h)
        print("   Kural: Ayarlar → Haptic Feedback KAPALIYKEN hiçbir yol "
              "titremez. Üç yolun üçü de aynı anahtarı okur.")
        return 1

    print("🟢 haptik mandalı: üç yol da `hapticEnabled` okuyor "
          "(global %d çağrı / %d dosya · fire · haptic) · mandal görünür"
          % (cagri, len(cagri_dosya)))
    return 0


if __name__ == "__main__":
    sys.exit(main())

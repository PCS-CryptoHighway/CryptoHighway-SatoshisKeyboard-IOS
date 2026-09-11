#!/usr/bin/env python3
"""
HITCH'İN ADRESİ — takılma OLDUĞU ANDAKİ yüzeye yazılır VE PROD'A ULAŞIR
(indeks:17.3 → 17.4, 2026-09-11)

═══ BİRİNCİ KUSUR (17.3) ════════════════════════════════════════════════════
`perf_sample.ekran` alanı EMİSYON ANININ ekranını taşıyordu. Örnek 30 saniyede
bir gönderiliyor ve oyuncu o 30 saniyede 3-4 yüzey geziyor: takılma ODA'da
olup örnek TERMINAL'de gönderilebiliyordu. Hitch "geniş tabanlı" görünüyordu
çünkü adres YANLIŞ yüzeye yazılıyordu.

═══ İKİNCİ KUSUR (17.4) — NÖBET YEŞİLDİ, ALAN BOŞTU ═════════════════════════
17.3'ün nöbeti yeşildi. PROD ÖLÇÜMÜ (500 örnek) şunu gösterdi:
    ADRESLİ ÖRNEK 9 / 500 · dokuzunun da değeri "yok"
Yani adres YALNIZ TAKILMA OLMADIĞINDA görünüyordu. Takılma olan hiçbir
örnekte alan YOKTU.

Sebep: adres tek pakette gidiyordu — `"tab.ev=412/3·kok=88/1"`. Sözlük kapısı
`AuthTelemetry.acceptToken` ise ('=' '/' '·' yok · ≤32 · nokta varsa ≤24) bunu
REDDEDİYOR ve `FunnelTelemetry.emit` uymayan çifti SESSİZCE DÜŞÜRÜYORDU.

Nöbet neden göremedi: VARLIK sordu — *"dosyada `hitchNerede` geçiyor mu"*.
Geçiyordu. Ama prod'a ulaşmıyordu ([[feedback_varlik_sorgusu_kordur]]).
Aracın başarısızlığı başarısıyla aynı şekle sahipti
([[feedback_vakum_basari]]): "adres yok" ile "takılma yok" AYNI görünüyordu.

⚠ KAPI GEVŞETİLMEDİ — o bir PII kalkanıdır. Ölçüm kapının ÜSTÜNDEN değil
  ALTINDAN geçirildi: her yüzey KENDİ anahtarında, kapıdan geçen boyda.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
  Y1  `perf_sample` gövdesinde `hitchYuzeySay` VAR — "0 yüzey" DE bir
      ölçümdür; bu alan olmadan "alanı taşımayan eski build" ile "takılma
      olmadı" ayırt edilemez.
  Y2  Adres, takılmanın KENDİ dalında yazılır (`lateBy > 0` bloğu).
  Y3  SICAK YOL TEMİZ: `UserDefaults` okuması takılma dalında GEÇMEZ.
  Y4  Gönderimden sonra defter SIFIRLANIR.
  Y5  PAKETLİ ADRES YASAK: emisyonda kapının reddettiği ayırıcı ('=' '/' '·')
      ile birleştirilmiş değer üretilmez. Bu, 17.4'ün kök nedenidir.
  Y6  Her yüzey ÜÇ ANAHTAR: `hnA`/`hnAms`/`hnAn` (ve B, C).
  Y7  Yüzey adı `guvenliAd` ile kırpılır — ad kapıya takılırsa adres yine
      düşer ve kusur geri gelir.
  Y8  `guvenliAd` sınırı 24 (kapı noktalı değere 24 uygular; 32 yazmak
      `tab.ev` gibi noktalı adları sessizce düşürürdü).
  Y9  KAPI AYNASI: `AuthTelemetry.acceptToken`in izinli kümesi ve sınırları
      hâlâ varsaydığımız gibi. Kapı değişirse bizim kırpmamız BAYAT olur ve
      alan yine sessizce düşer — varsayım kodda çivilenir.
  VAKUM  İki dosya da okundu · emisyon bloğu bulundu · `ekran` alanı hâlâ
      duruyor (yeni alan eskisinin yerine geçmez, YANINA gelir).
"""
import io
import os
import re
import sys

KOK = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
HUD = os.path.join(KOK, "CryptoHighway/Components/Settings/FPSCounterHUD.swift")
KAPI = os.path.join(KOK, "CryptoHighway/Service/AuthTelemetry.swift")


def yorumsuz(s):
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)


def blok(kaynak, bas, son):
    i = kaynak.find(bas)
    if i < 0:
        return ""
    j = kaynak.find(son, i + len(bas))
    return kaynak[i:j if j > 0 else len(kaynak)]


def main():
    for yol, ad in ((HUD, "FPSCounterHUD.swift"), (KAPI, "AuthTelemetry.swift")):
        if not os.path.isfile(yol):
            print("🔴 ÖLÇÜLEMEDİ: %s yok — 'bakamadım' ile 'temiz' aynı değildir." % ad)
            return 1
    ham = io.open(HUD, encoding="utf-8").read()
    kod = yorumsuz(ham)
    kapiKod = yorumsuz(io.open(KAPI, encoding="utf-8").read())
    ihlal = []

    # ── VAKUM ────────────────────────────────────────────────────────────
    if len(kod.splitlines()) < 200:
        print("🔴 VAKUM: dosya beklenenden kısa — kapı ölçemez.")
        return 1
    # Emisyon bloğu: props sözlüğünün açılışından `emit(` çağrısının sonuna.
    emit = blok(kod, "var props: [String: String] = [",
                "FunnelTelemetry.shared.emit(.perfSample, props: props)")
    if not emit:
        print("🔴 VAKUM: `perf_sample` emisyon bloğu bulunamadı — alan sözleşmesi ÖLÇÜLEMEZ.")
        return 1
    if '"ekran"' not in emit:
        ihlal.append("VAKUM/Y1 · `ekran` alanı KAYBOLMUŞ — yeni adres alanı eskisinin YERİNE geçmez, YANINA gelir.")

    # ── Y1 · "kaç yüzey" ölçüsü ──────────────────────────────────────────
    if '"hitchYuzeySay"' not in emit:
        ihlal.append("Y1 · `hitchYuzeySay` YOK — 'eski build' ile 'takılma olmadı' ayırt edilemez hâle gelir.")

    # ── Y2 · takılma dalında yazılır ─────────────────────────────────────
    dal = blok(kod, "if lateBy > 0 {", "prevTarget = l.targetTimestamp")
    if "hitchNeredeMs[" not in dal or "hitchNeredeSay[" not in dal:
        ihlal.append("Y2 · adres takılma dalında (`lateBy > 0`) yazılmıyor — sonradan tahmin bir ölçüm değildir.")

    # ── Y3 · sıcak yol temiz ─────────────────────────────────────────────
    if "UserDefaults" in dal:
        ihlal.append("Y3 · takılma dalında `UserDefaults` okunuyor — ölçüm aletinin kendisi ölçtüğü şeyi bozar.")
    pencere = blok(kod, "guard span >= 0.5 else { return }", "windowsSeen += 1")
    if 'UserDefaults.standard.string(forKey: "perf.ekran")' not in pencere:
        ihlal.append("Y3 · ekran adı 0,5 sn'lik pencere başında tazelenmiyor — adres bayatlar (`suAnkiEkran`).")

    # ── Y4 · gönderimden sonra sıfırlanır ────────────────────────────────
    sifirlama = blok(kod, "gonderimMinFps = 0\n            gonderimHitchMax = 0", "\n        }")
    if "hitchNeredeMs = [:]" not in sifirlama or "hitchNeredeSay = [:]" not in sifirlama:
        ihlal.append("Y4 · adres defteri gönderimden sonra SIFIRLANMIYOR — alan 'oturum boyu en ağır yüzey'e döner "
                     "(112 örnek/tek değer kusurunun üçüncü ikizi).")

    # ── Y5 · PAKETLİ ADRES YASAK (17.4'ün kök nedeni) ────────────────────
    # Kapının reddettiği ayırıcıyla birleştirilen değer prod'a ULAŞMAZ.
    for ayirici, isim in (("·", "orta nokta"), ("=\\(", "eşittir"), ("/\\(", "bölü")):
        if ayirici in emit:
            ihlal.append("Y5 · emisyonda kapının REDDETTİĞİ ayırıcı var (%s) — paketli değer "
                         "`acceptToken`dan geçemez ve SESSİZCE düşer (17.4)." % isim)
    if 'joined(separator:' in emit:
        ihlal.append("Y5 · emisyonda `joined(separator:)` — adres tek pakete geri dönmüş; "
                     "bu tam olarak prod'da ölçülen kusurdur.")
    if '"hitchNerede"' in emit:
        ihlal.append("Y5 · paketli `hitchNerede` anahtarı geri gelmiş — adres yüzey başına AYRI anahtarla gider.")

    # ── Y6 · üç anahtar ──────────────────────────────────────────────────
    for parca in ('"hn" + harf', '"hn" + harf + "ms"', '"hn" + harf + "n"'):
        if parca not in emit:
            ihlal.append("Y6 · adres anahtarı eksik (%s) — ad/ms/adet üçlüsü olmadan adres yorumlanamaz." % parca)

    # ── Y7 · ad kırpılarak gönderilir ────────────────────────────────────
    if "Self.guvenliAd(" not in emit:
        ihlal.append("Y7 · yüzey adı `guvenliAd` ile kırpılmadan gönderiliyor — uzun/aykırı bir ad "
                     "kapıya takılır ve adres yine sessizce düşer.")

    # ── Y8 · kırpma sınırı 24 ────────────────────────────────────────────
    guv = blok(kod, "static func guvenliAd(", "\n    }")
    if not guv:
        ihlal.append("Y8 · `guvenliAd` yok — kırpma sözleşmesi ÖLÇÜLEMEZ.")
    else:
        if "prefix(24)" not in guv:
            ihlal.append("Y8 · `guvenliAd` 24'e kırpmıyor — kapı noktalı değere 24 uygular, "
                         "`tab.ev` gibi adlar sessizce düşer.")
        if "bilinmiyor" not in guv:
            ihlal.append("Y8 · boş ad karşılığı yok — kapı boş dizeyi reddeder, adres yine düşer.")

    # ── Y9 · KAPI AYNASI (varsayım kodda çivilenir) ──────────────────────
    kabul = blok(kapiKod, "static func acceptToken(", "\n    }")
    if not kabul:
        ihlal.append("Y9 · `acceptToken` bulunamadı — kırpma varsayımımız DOĞRULANAMIYOR.")
    else:
        if 'CharacterSet(charactersIn: "._-:")' not in kabul:
            ihlal.append("Y9 · kapının izinli kümesi değişmiş — `guvenliAd` kırpması BAYAT, "
                         "adres yeniden sessizce düşebilir.")
        if "raw.count <= 32" not in kabul:
            ihlal.append("Y9 · kapının uzunluk sınırı (32) değişmiş — kırpma varsayımı bayat.")
        if 'raw.contains(".") && raw.count > 24' not in kabul:
            ihlal.append("Y9 · kapının noktalı-değer sınırı (24) değişmiş — `guvenliAd` sınırı bayat.")

    if ihlal:
        print("🔴 HITCH ADRESİ KIRIK: %d ihlal\n" % len(ihlal))
        for x in ihlal:
            print("   ✕ " + x)
        return 1
    print("✅ HITCH ADRESİ TUTUYOR — takılma kendi yüzeyine yazılıyor VE kapıdan geçiyor "
          "(paket yok · üç anahtar · ad kırpılı · kapı aynası taze)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

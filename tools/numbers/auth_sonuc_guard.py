#!/usr/bin/env python3
"""
GİRİŞ SONUCU NÖBETİ — "başlayan adım SONUÇ yazmadan bitemez".

═══ NEDEN DOĞDU ═══════════════════════════════════════════════════════════
2026-09-11 prod ölçümü (30 gün): `auth_step` yalnız `enter` ve `ok` tanıyordu.
İptal ve hata için bir sonuç YOKTU, dolayısıyla başarısız her giriş huniden
SESSİZCE düşüyordu. Ham sayım `oauth` için 129 `enter` / 0 `ok` gösterdi ve
farkı ancak AYRI bir kanaldaki (`auth_fail`) satırlar açıklıyordu — o kanal da
huniyle eşleşmiyordu. Sonuç: oyunu ilk kez açanın %31,5'i oyuna varamıyordu ve
NEREDE öldüğü ölçülemiyordu. Sessiz kayıp bu deponun ağırlık merdiveninde
BİRİNCİ sıradadır.

Çözüm dağınık `catch` bloklarına emisyon serpiştirmek DEĞİL, boğaz noktasını
kapatmaktı: her gerçek hata `AuthTelemetry.report`tan geçer. Bu nöbet o
boğazın açık kalmasını ve yeni bir giriş yolunun sessizce eklenmesini engeller.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  Y1  SONUÇ KÜMESİ: `AuthOutcome` dört sonucu da taşır — enter · ok · cancel ·
      fail. (`blocked` serbesttir; kaldırılması yasak değildir.)
  Y2  İPTAL SONUÇTUR: `isUserCancellation` erken dönüşü, dönmeden ÖNCE
      `.cancel` yazar. Vazgeçen oyuncu ile düşen giriş aynı sessizliğe
      düşerse ikisi de görünmez olur.
  Y3  HATA SONUÇTUR: `report(_:code:)` gövdesi `.fail` yazar — boğaz noktası.
  Y4  SESSİZ ADIM YOK: `.enter` yazan her dosya ya kendisi bir terminal sonuç
      (`ok`/`blocked`/`cancel`/`fail`) yazar ya da boğaz noktasını çağırır
      (`AuthTelemetry.shared.report`). İkisi de yoksa o adım ASILI doğar.
  Y5  VAKUM: `.enter` YERİ < 6 ise tarayıcı yola çıkmamıştır (dosya değil YER:
      sekiz giriş fonksiyonu yalnız dört dosyada yaşıyor, eşiği dosyaya
      koymak birimi karıştırmaktır). Boş küme her yasayı sessizce geçirir.

Yorumlar sökülerek ölçülür — kusuru ANLATAN yorum kusurun metnini alıntılar.
"""
import os
import re
import sys

IOS = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
KAYNAK = os.path.join(IOS, "CryptoHighway")
HUNI = os.path.join(KAYNAK, "Service/FunnelTelemetry.swift")
TELEMETRI = os.path.join(KAYNAK, "Service/AuthTelemetry.swift")

EN_AZ_ENTER = 6
TERMINALLER = ("ok", "blocked", "cancel", "fail")


def kodu(yol):
    """Yorumları söker — `//` ve `/* */`; dize içindeki `//` korunur."""
    if not os.path.isfile(yol):
        return ""
    ham = open(yol, encoding="utf-8", errors="replace").read()
    ham = re.sub(r"/\*.*?\*/", "", ham, flags=re.S)
    out = []
    for satir in ham.splitlines():
        temiz, i, dizede = [], 0, False
        while i < len(satir):
            c = satir[i]
            if c == '"' and (i == 0 or satir[i - 1] != "\\"):
                dizede = not dizede
            if not dizede and satir.startswith("//", i):
                break
            temiz.append(c)
            i += 1
        out.append("".join(temiz))
    return "\n".join(out)


def main():
    ihlal = []
    huni = kodu(HUNI)
    tel = kodu(TELEMETRI)

    # ── Y1 SONUÇ KÜMESİ ──────────────────────────────────────────────────
    m = re.search(r"enum AuthOutcome: String \{(.*?)\n\}", huni, flags=re.S)
    if not m:
        ihlal.append("Y1 · `AuthOutcome` bulunamadı — sonuç sözlüğü yok")
        kume = set()
    else:
        kume = set(re.findall(r"case (\w+)", m.group(1)))
        for gereken in ("enter", "ok", "cancel", "fail"):
            if gereken not in kume:
                ihlal.append("Y1 · `AuthOutcome` `%s` taşımıyor — o sonuç YAZILAMAZ, "
                             "yani o hâl ÖLÇÜLEMEZ" % gereken)

    # ── Y2 İPTAL SONUÇTUR ────────────────────────────────────────────────
    m2 = re.search(r"isUserCancellation\(error\) else \{(.*?)\n\s*\}", tel, flags=re.S)
    if not m2:
        ihlal.append("Y2 · iptal erken dönüşü bulunamadı (`isUserCancellation(error) else`)")
    elif not re.search(r"authStep\([^)]*\.cancel", m2.group(1)):
        ihlal.append("Y2 · iptal dalı `.cancel` YAZMIYOR — vazgeçen oyuncu ile düşen "
                     "giriş aynı sessizliğe düşüyor")

    # ── Y3 HATA SONUÇTUR (boğaz noktası) ─────────────────────────────────
    m3 = re.search(r"let safeCode = AuthTelemetry\.sanitize\(code\)(.*?)\n\s*worker\.async",
                   tel, flags=re.S)
    if not m3:
        ihlal.append("Y3 · `report(_:code:)` gövdesi bulunamadı — boğaz noktası ölçülemiyor")
    elif not re.search(r"authStep\([^)]*\.fail", m3.group(1)):
        ihlal.append("Y3 · boğaz noktası `.fail` YAZMIYOR — her hata huniden sessizce düşer")

    # ── Y4 SESSİZ ADIM YOK + Y5 VAKUM ────────────────────────────────────
    enter_yerleri = []
    enter_sayisi = 0
    for kok, _, dosyalar in os.walk(KAYNAK):
        for ad in dosyalar:
            if not ad.endswith(".swift"):
                continue
            yol = os.path.join(kok, ad)
            g = kodu(yol)
            bulunan = re.findall(r"authStep\(\.\w+,\s*\.enter", g)
            if not bulunan:
                continue
            rel = os.path.relpath(yol, KAYNAK)
            enter_yerleri.append(rel)
            enter_sayisi += len(bulunan)
            terminal = re.search(
                r"authStep\(\.\w+,\s*\.(?:%s)" % "|".join(TERMINALLER), g)
            bogaz = "AuthTelemetry.shared.report(" in g
            if not terminal and not bogaz:
                ihlal.append("Y4 · `%s` `.enter` yazıyor ama ne terminal sonuç ne boğaz "
                             "çağrısı var — o adım ASILI doğar" % rel)

    if enter_sayisi < EN_AZ_ENTER:
        ihlal.append("Y5 VAKUM: yalnız %d `.enter` YERİ bulundu (≥%d beklenir, %d dosyada) — "
                     "tarayıcı yola çıkmamış" % (enter_sayisi, EN_AZ_ENTER, len(enter_yerleri)))

    if ihlal:
        print("🔴 GİRİŞ SONUCU: %d ihlal" % len(ihlal))
        for s in ihlal[:20]:
            print("   ✕ %s" % s)
        return 1
    print("✅ GİRİŞ SONUCU — sonuç kümesi %d (%s) · iptal yazılıyor · hata boğazda "
          "yazılıyor · %d `.enter` yeri / %d dosya, hepsi kapanışlı"
          % (len(kume), " ".join(sorted(kume)), enter_sayisi, len(enter_yerleri)))
    return 0


if __name__ == "__main__":
    sys.exit(main())

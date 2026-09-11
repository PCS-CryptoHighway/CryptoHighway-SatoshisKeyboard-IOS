#!/usr/bin/env python3
"""
HITCH'İN ADRESİ — takılma OLDUĞU ANDAKİ yüzeye yazılır (indeks:17.3, 2026-09-11)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`perf_sample.ekran` alanı EMİSYON ANININ ekranını taşıyordu. Örnek 30 saniyede
bir gönderiliyor ve oyuncu o 30 saniyede 3-4 yüzey geziyor: takılma ODA'da
olup örnek TERMINAL'de gönderilebiliyordu. Prod ölçümü bunu gösterdi — hitch
"geniş tabanlı" (~12-15 ms/s her koşulda) görünüyordu çünkü adres YANLIŞ
yüzeye yazılıyordu; fiyat akışı hipotezi de bu yüzden ne doğrulanabildi ne
çürütülebildi (indeks:17.3, r=0,39).

Ve bu tek bir rapor kusuru değil: GÖRSEL KADEMELER bu adrese bağlı. İniş
stratejisi §3.3 "efekt ölçülmeden inmez, kapı min ≥110 VE hitch ≤5" diyor;
taban KIRMIZI olduğu için hiçbir efekt "sonra" ölçümünde kapıyı geçemiyordu
ve NEREYE bakılacağı bilinmiyordu. Adres olmadan park açılamaz.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
  Y1  `perf_sample` gövdesinde `hitchNerede` alanı VAR.
  Y2  Adres, takılmanın KENDİ dalında yazılır (`lateBy > 0` bloğu) — sonradan
      tahmin edilmez.
  Y3  SICAK YOL TEMİZ: `UserDefaults` okuması takılma dalında GEÇMEZ; ekran adı
      0,5 sn'lik pencere başında bir kez okunur (`suAnkiEkran`).
  Y4  Gönderimden sonra defter SIFIRLANIR — yoksa alan "oturum boyu en ağır
      yüzey"e dönüşür (bu deponun kayıtlı kusuru: 112 örnek, tek değer).
  Y5  Boş pencere `"yok"` yazar; BOŞ DİZE yasak ("bakmadım" ile "0" aynı şekle
      sahip olamaz).
  VAKUM  Dosya okundu · emisyon bloğu bulundu · `ekran` alanı hâlâ duruyor
      (yeni alan eskisinin yerine geçmez, YANINA gelir).
"""
import io
import os
import re
import sys

# tools/numbers/<bu dosya> → depo kökü ÜÇ seviye yukarıda (tools/numbers/x.py).
KOK = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
HUD = os.path.join(KOK, "CryptoHighway/Components/Settings/FPSCounterHUD.swift")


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
    if not os.path.isfile(HUD):
        print("🔴 ÖLÇÜLEMEDİ: FPSCounterHUD.swift yok — 'bakamadım' ile 'temiz' aynı değildir.")
        return 1
    ham = io.open(HUD, encoding="utf-8").read()
    kod = yorumsuz(ham)
    ihlal = []

    # ── VAKUM ────────────────────────────────────────────────────────────
    if len(kod.splitlines()) < 200:
        print("🔴 VAKUM: dosya beklenenden kısa — kapı ölçemez.")
        return 1
    emit = blok(kod, "FunnelTelemetry.shared.emit(", "]\n            )")
    if "perfSample" not in emit:
        print("🔴 VAKUM: `perf_sample` emisyon bloğu bulunamadı — alan sözleşmesi ÖLÇÜLEMEZ.")
        return 1
    if '"ekran"' not in emit:
        ihlal.append("VAKUM/Y1 · `ekran` alanı KAYBOLMUŞ — yeni adres alanı eskisinin YERİNE geçmez, YANINA gelir.")

    # ── Y1 · alan var ────────────────────────────────────────────────────
    if '"hitchNerede"' not in emit:
        ihlal.append("Y1 · `perf_sample` gövdesinde `hitchNerede` YOK — takılmanın adresi gönderilmiyor.")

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

    # ── Y5 · boş pencere "yok" ───────────────────────────────────────────
    if 'return "yok"' not in emit:
        ihlal.append('Y5 · boş pencere `"yok"` yazmıyor — boş dize bir ölçüm değil bir belirsizliktir.')

    if ihlal:
        print("🔴 HITCH ADRESİ KIRIK: %d ihlal\n" % len(ihlal))
        for x in ihlal:
            print("   ✕ " + x)
        return 1
    print("✅ HITCH ADRESİ TUTUYOR — takılma kendi yüzeyine yazılıyor (sıcak yol temiz · pencere sıfırlanıyor · boş 'yok')")
    return 0


if __name__ == "__main__":
    sys.exit(main())

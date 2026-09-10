#!/usr/bin/env python3
"""
ANATOMİ OMURGA NÖBETİ — her yüzeyin omurgada bir YERİ olsun (2026-09-10)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`anatomi-tuvali/SPEC.md` oyunun omurgasını yazıyor: matruşka halkaları
(EV → ODA → TERMINAL → MARKET → PRO), yan yüzeyler (VİTRİN · ÇEKMECE ·
BİLDİRİM · TME SAHNE · DŌJŌ · STREAK HUB), tören ekranları. Ve DEĞİŞMEZ
kurallar: tek tuş ESC, gizli jest bütçesi 1 ve DOLU, reddedilen jestler.

Ölçüm (2026-09-10): F21 içerik hattı SEKİZ yeni yüzey inşa etti ve
SEKİZİ DE `yuzeyler.json`a girmedi. `karar_yuku` yalnız dialog'ları
soruyordu. Bir ajan ODA'nın önüne "hazırlık odası" koydu — omurga
değişikliği — ve hiçbir kapı yanmadı. Sonradan ölçüldü: `AnteroomGate`
hiçbir yerden çağrılmıyor, yani omurgayı değiştirmedi, ULAŞILAMAZ bir
yüzey olarak doğdu. İkisi de aynı boşluğun belirtisi: **yüzeyin omurgada
nerede durduğunu soran nöbet yoktu.**

═══ YASALAR ══════════════════════════════════════════════════════════════
  Y1  Navigasyonel her yüzey (`rota · sheet · cover · modal · host`) bir
      `halka` taşır. Halkasız yüzey sayısı MANDALDIR: yalnız DÜŞER.
      Taban `anatomi_omurga_taban.txt` — bugünkü borç ölçülür, kilitlenir.
  Y2  `halka` değeri KAPALI sözlükten gelir (SPEC §1 doğuş tablosu + yan
      yüzeyler + tören + ULAŞILAMAZ). Sözlük dışı halka = omurgaya spec'siz
      eklenmiş bir halka → KIRMIZI. Yeni bir halka önce SPEC'e yazılır.
  Y3  `halka: ULAŞILAMAZ` diyen yüzey `an` alanında da "ULAŞILAMAZ" demeli
      — ölü ekrana his yazılmaz (`yuzey_an_guard`ın dersi).
  Y4  ESC kuralı — ERTELENDİ, gerekçesiyle: spec'in tarif ettiği madalyon
      bileşeni adıyla bulunamadı (`madalyon|EscButton|TekTus|CustomTabBar`
      0 isabet). Bileşen adlandığında bu yasa yazılır; varsayarak yazmak
      "varlık sorgusu kördür" tuzağıdır.

⚠ VAKUM: envanter < 100 yüzeyse ölçme. `toplam` alanı listeyle tutmalı.
"""
import io
import json
import os
import sys

YUZEYLER = os.path.expanduser("~/.claude/plans/piksel/yuzeyler.json")
TABAN = os.path.join(os.path.dirname(os.path.abspath(__file__)), "anatomi_omurga_taban.txt")

NAVIGASYONEL = {"rota", "sheet", "cover", "modal", "host"}
MIN_YUZEY = 100

# SPEC §1 — kapalı sözlük. Yeni halka BURAYA değil SPEC'e yazılır, sonra buraya.
HALKALAR = {
    # omurga
    "EV", "ODA", "TERMINAL", "MARKET", "PRO",
    # yan yüzeyler
    "VITRIN", "CEKMECE", "BILDIRIM", "TME", "DOJO", "STREAK",
    # tören (akışta doğar, navigasyon değil)
    "TOREN",
    # kod yolu render edilemiyor — canlı ihlal sayılmaz, silinmez, mühürlenir
    "ULASILAMAZ",
    # auth/onboarding — EV'den ÖNCE; spec kapsamı dışı ama gerçek
    "GIRIS",
}


def taban_oku():
    if not os.path.isfile(TABAN):
        return None
    for l in io.open(TABAN, encoding="utf-8"):
        l = l.strip()
        if l and not l.startswith("#"):
            return int(l.split()[0])
    return None


def main() -> int:
    if not os.path.isfile(YUZEYLER):
        print("🔴 VAKUM: yuzeyler.json yok.")
        return 1
    d = json.loads(io.open(YUZEYLER, encoding="utf-8").read())
    ys = d.get("yuzeyler") or []
    if len(ys) < MIN_YUZEY:
        print("🔴 VAKUM: %d yüzey (beklenen ≥%d) — envanter budanmış." % (len(ys), MIN_YUZEY))
        return 1
    if d.get("toplam") != len(ys):
        print("🔴 VAKUM: `toplam`=%s ama liste %d." % (d.get("toplam"), len(ys)))
        return 1

    # ═══ Y5 · YÜZEY DİSKTE OLMALI — vakum kapısının dersi (2026-09-10) ═══
    # İlk sürüm haritayı AĞACIN DIŞINDAN (~/.claude/plans) okuyordu ve boş bir
    # ağaca karşı "113 yüzey, temiz" diyordu: `nobet_vakum_kapisi` onu KÖR
    # saydı, haklıydı. Bir anatomi nöbeti konusunu ağaçta ÖLÇMELİ: her
    # yüzeyin `dosya`sı `CryptoHighway/` altında gerçekten var olmalı.
    # Bu aynı zamanda silinmiş dosyaya işaret eden BAYAT kayıtları yakalar.
    kaynak = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(
        os.path.abspath(__file__)))), "CryptoHighway")
    silinmis = [y for y in ys if not y.get("silindi")
                and not os.path.isfile(os.path.join(kaynak, y.get("dosya") or ""))]
    diskte = len(ys) - len(silinmis)
    if diskte < MIN_YUZEY:
        print("🔴 VAKUM: %d yüzeyin yalnız %d'i diskte — ağaç boş ya da budanmış; "
              "harita ölçülemez." % (len(ys), diskte))
        return 1

    nav = [y for y in ys if y.get("sinif") in NAVIGASYONEL]
    halkasiz = [y for y in nav if not y.get("halka")]
    ihlal = []

    for y in silinmis:
        ihlal.append("Y5 `%s` haritada ama diskte YOK (%s) — bayat kayıt; `silindi` "
                     "damgası ya da silinme gerekçesi yok" % (y["ad"], y.get("dosya")))

    # Y2 — sözlük dışı halka
    for y in ys:
        h = y.get("halka")
        if h and h not in HALKALAR:
            ihlal.append("Y2 `%s` halka=%s SÖZLÜK DIŞI — omurgaya spec'siz halka eklenemez" % (y["ad"], h))

    # Y3 — ulaşılamaz yüzeye his yazılmaz
    for y in ys:
        if y.get("halka") == "ULASILAMAZ" and "ULAŞILAMAZ" not in (y.get("an") or "").upper():
            ihlal.append("Y3 `%s` halka=ULASILAMAZ ama `an` bunu söylemiyor — ölü ekrana his yazılmış" % y["ad"])

    # Y1 — mandal
    taban = taban_oku()
    if taban is None:
        io.open(TABAN, "w", encoding="utf-8").write(
            "# ANATOMİ OMURGA MANDALI — halkasız navigasyonel yüzey sayısı.\n"
            "# İlk ölçüm 2026-09-10. Yalnız DÜŞER; düşünce aynı commit'te buraya işlenir.\n"
            "%d\n" % len(halkasiz))
        print("ⓘ taban yazıldı: %d halkasız yüzey (ilk ölçüm)" % len(halkasiz))
        taban = len(halkasiz)
    if len(halkasiz) > taban:
        ihlal.append("Y1 HALKASIZ YÜZEY ARTTI: %d > taban %d — yeni yüzey omurgada yerini "
                     "söylemeden doğamaz" % (len(halkasiz), taban))
        for y in halkasiz[-8:]:
            ihlal.append("   ↳ `%s` (%s) %s" % (y["ad"], y.get("sinif"), y.get("dosya")))
    elif len(halkasiz) < taban:
        io.open(TABAN, "w", encoding="utf-8").write(
            "# ANATOMİ OMURGA MANDALI — halkasız navigasyonel yüzey sayısı.\n"
            "# Yalnız DÜŞER; düşünce aynı commit'te buraya işlenir.\n"
            "%d\n" % len(halkasiz))
        print("✅ TABAN DÜŞÜRÜLDÜ: %d → %d [anatomi_omurga_taban.txt kilitlendi]" % (taban, len(halkasiz)))

    if ihlal:
        print("🔴 ANATOMİ OMURGA: %d ihlal" % len(ihlal))
        for s in ihlal:
            print("   ✕ %s" % s)
        return 1

    halkali = len(nav) - len(halkasiz)
    print("✅ ANATOMİ OMURGA — %d navigasyonel yüzey · %d halkalı · %d halkasız (taban %d) · "
          "sözlük %d halka · Y4 ESC ERTELİ (bileşen adlanmadı)"
          % (len(nav), halkali, len(halkasiz), taban, len(HALKALAR)))
    return 0


sys.exit(main())

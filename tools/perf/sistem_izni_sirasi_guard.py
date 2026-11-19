#!/usr/bin/env python3
"""
SİSTEM İZNİ SIRASI — veri isteği sistem izin servisini beklemez (sk-k6-birlesim-6 tur 10, 2026-10-08)

═══ BULGU (ölçüm, geçici os_log, commit'lenmedi) ═════════════════════════
SK › Streak ilk TR açılışında kartlar 12 sn+ "BAĞLANIYOR…" kaldı. Zaman
çizelgesi (sim SK-b6-tur8, 402 pt, yerel 3000):
  · sıcak sim, 3 koşu: `.task` → bildirim izni 63–94 ms → jeton 3–6 ms →
    iki GET 13–17 ms → kart hâli. Toplam ≤ 131 ms.
  · SOĞUK sim (boot'tan hemen sonra), 3 koşu: `.task` başladı → bildirim
    izni **11,1 sn · 22,2 sn · > 30 sn** → sonra zincir yine ~20 ms.
Kök istemcide: `SKStreakKoku.task` önce
`UNUserNotificationCenter.notificationSettings()`i (sistem XPC servisi,
soğuk açılışta saniyelerce uyanmıyor) BEKLİYOR, kartların isteği
(`servis.yenile()`) ancak ondan SONRA çıkıyordu. Kartların verisi bildirim
izninden bağımsızdır; sıra gereksizdi.

═══ YASA ═════════════════════════════════════════════════════════════════
Bir `.task { … }` bloğunda sistem izin okuması (`notificationSettings()`)
aynı bloktaki başka bir `await`in ÖNÜNDE sıralı beklenmez: `async let` ile
paralel başlar ya da veri isteğinden sonra okunur. "BAĞLANIYOR" metni
değişmez (KARAR 52); değişen yalnız süre.

═══ DENETİMLER ═══════════════════════════════════════════════════════════
  P1 SIRA — `CryptoHighway/**/*.swift` içindeki her `.task {` bloğunda,
     `async let` olmayan bir `await …notificationSettings()` satırından
     SONRA başka bir `await` yok.
  P2 STREAK — `SKStreakKoku` `.task` bloğunda `servis.yenile()` var ve
     bildirim izni `async let` ile ondan önce BAŞLATILIP sonra okunuyor.
  P3 GEÇİŞ — `CryptoHighway/**/*.swift` içinde `getNotificationSettings {`
     geri çağrısının gövdesinde ve `async let` olmayan `await
     …notificationSettings()` satırından sonra aynı blokta `router.onSignedIn`
     yok: hesap açılışından sonraki geçiş izin servisini beklemez (#266).
  V  VAKUM — taranan `.task {` bloğu ≥ 40; `notificationSettings()` ≥ 1;
     P3: StartView'da `getNotificationSettings` ≥ 1 ve `router.onSignedIn` ≥ 1.

KAPSAM DIŞI (yazılı): `getNotificationSettings { }` geri çağrılı kullanımlar
(Ayarlar, hatırlatıcılar, cihaz kaydı) veri isteğini beklemez.
KAPANDI (2026-11-19, sk-orkestra #266): eski istisna adayı
`StartView.registerDeviceIfNotificationsAlreadyGranted` kayıt sonrası
`router.onSignedIn()`i izin okumasının geri çağrısında (izin verilmişse ayrıca
+1,0 sn sonra) çağırıyordu — DURUM Tur 10/11 «dokunulmadı». Geçiş artık izin
okumasından önce koşar; cihaz kaydı geri çağrıda kalır. P3 bunu kilitler.
Uçtan uca soğuk süre ölçülemedi (hesap açmak yasak).

MUTASYON: `sistem_izni_sirasi_mutasyon.py`.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
STREAK = KAYNAK / "SK/Ekranlar/SKStreakKoku.swift"
START = KAYNAK / "View/Auth/CreateAccount/StartView.swift"
GECIS = "router.onSignedIn"
YORUM = re.compile(r"//.*$", re.M)
IZIN = "notificationSettings()"


def task_bloklari(kod):
    for m in re.finditer(r"\.task\s*(?:\([^)]*\))?\s*\{", kod):
        i, derinlik = m.end(), 1
        while i < len(kod) and derinlik:
            derinlik += {"{": 1, "}": -1}.get(kod[i], 0)
            i += 1
        yield m.start(), kod[m.end():i - 1]


def blok_sonu(kod, i):
    """`i`den sonra, içinde bulunulan bloğun kapandığı yer (derinlik 0'ın altına iner)."""
    derinlik = 0
    while i < len(kod):
        derinlik += {"{": 1, "}": -1}.get(kod[i], 0)
        if derinlik < 0:
            return i
        i += 1
    return i


def gecis_ihlalleri(f, kod):
    """P3: izin okumasının geri çağrısında ya da await'inden sonra geçiş."""
    out = []
    for m in re.finditer(r"getNotificationSettings\s*\{", kod):
        govde = kod[m.end():blok_sonu(kod, m.end())]
        if GECIS in govde:
            out.append(f"P3 · {f.relative_to(KOK)}:{kod[:m.start()].count(chr(10)) + 1} "
                       f"`{GECIS}` izin okumasının geri çağrısında — geçiş izin servisini bekliyor")
    for m in re.finditer(r"^[^\n]*await[^\n]*notificationSettings\(\)[^\n]*$", kod, re.M):
        if "async let" in m.group(0):
            continue
        if GECIS in kod[m.end():blok_sonu(kod, m.end())]:
            out.append(f"P3 · {f.relative_to(KOK)}:{kod[:m.start()].count(chr(10)) + 1} "
                       f"`{GECIS}` izin await'inden sonra — geçiş izin servisini bekliyor")
    return out


def main() -> int:
    kirmizi, blok_say, izin_say = [], 0, 0
    streak_blok = None
    for f in sorted(KAYNAK.rglob("*.swift")):
        kod = YORUM.sub("", f.read_text(encoding="utf-8"))
        kirmizi += gecis_ihlalleri(f, kod)
        for bas, govde in task_bloklari(kod):
            blok_say += 1
            satirlar = govde.splitlines()
            if f == STREAK and "servis.yenile()" in govde:
                streak_blok = govde
            for n, s in enumerate(satirlar):
                if IZIN not in s:
                    continue
                izin_say += 1
                if "async let" in s:
                    continue
                if any("await" in t for t in satirlar[n + 1:]):
                    satir_no = kod[:bas].count("\n") + 1 + n + 1
                    kirmizi.append(f"P1 · {f.relative_to(KOK)}:{satir_no} izin okuması sonraki "
                                   f"`await`i sıralı bekletiyor (soğuk açılışta 11–30 sn)")
    if streak_blok is None:
        kirmizi.append("P2 · SKStreakKoku `.task` içinde `servis.yenile()` bulunamadı")
    else:
        s = streak_blok
        a = re.search(r"async let \w+ = UNUserNotificationCenter\.current\(\)\.notificationSettings\(\)", s)
        y = s.find("await servis.yenile()")
        if not a or y < 0 or a.start() > y:
            kirmizi.append("P2 · SKStreakKoku: bildirim izni `async let` ile yenile()'den ÖNCE başlatılmıyor")
    start = YORUM.sub("", START.read_text(encoding="utf-8")) if START.is_file() else ""
    if len(re.findall(r"getNotificationSettings\s*\{", start)) < 1 or GECIS not in start:
        print("🔴 VAKUM: P3 — StartView'da `getNotificationSettings {` ya da `router.onSignedIn` bulunamadı — dedektör kör")
        return 1
    if blok_say < 40 or izin_say < 1:
        print(f"🔴 VAKUM: `.task` bloğu {blok_say} (≥ 40) · notificationSettings() {izin_say} (≥ 1) — dedektör kör")
        return 1
    if kirmizi:
        for k in kirmizi:
            print(f"  · {k}")
        print(f"🔴 SİSTEM İZNİ SIRASI — {len(kirmizi)} ihlal: veri isteği izin servisini bekliyor.")
        return 1
    print(f"✅ SİSTEM İZNİ SIRASI — {blok_say} `.task` bloğu · {izin_say} izin okuması · "
          f"veri isteği izin servisini beklemez (Streak paralel) · kayıt geçişi izni beklemez (P3)")
    return 0


sys.exit(main())

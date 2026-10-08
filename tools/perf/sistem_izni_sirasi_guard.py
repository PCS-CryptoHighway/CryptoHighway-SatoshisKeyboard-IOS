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
  V  VAKUM — taranan `.task {` bloğu ≥ 40; `notificationSettings()` ≥ 1.

KAPSAM DIŞI (yazılı): `getNotificationSettings { }` geri çağrılı kullanımlar
(Ayarlar, hatırlatıcılar, cihaz kaydı) veri isteğini beklemez. İstisna aday:
`StartView.registerDeviceIfNotificationsAlreadyGranted` kayıt sonrası
`router.onSignedIn()`i izin okumasının geri çağrısında çağırıyor — ölçümü
hesap açmayı gerektirir (yasak), bu nöbet onu SAYMAZ; rapora yazıldı.

MUTASYON: `sistem_izni_sirasi_mutasyon.py`.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
STREAK = KAYNAK / "SK/Ekranlar/SKStreakKoku.swift"
YORUM = re.compile(r"//.*$", re.M)
IZIN = "notificationSettings()"


def task_bloklari(kod):
    for m in re.finditer(r"\.task\s*(?:\([^)]*\))?\s*\{", kod):
        i, derinlik = m.end(), 1
        while i < len(kod) and derinlik:
            derinlik += {"{": 1, "}": -1}.get(kod[i], 0)
            i += 1
        yield m.start(), kod[m.end():i - 1]


def main() -> int:
    kirmizi, blok_say, izin_say = [], 0, 0
    streak_blok = None
    for f in sorted(KAYNAK.rglob("*.swift")):
        kod = YORUM.sub("", f.read_text(encoding="utf-8"))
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
    if blok_say < 40 or izin_say < 1:
        print(f"🔴 VAKUM: `.task` bloğu {blok_say} (≥ 40) · notificationSettings() {izin_say} (≥ 1) — dedektör kör")
        return 1
    if kirmizi:
        for k in kirmizi:
            print(f"  · {k}")
        print(f"🔴 SİSTEM İZNİ SIRASI — {len(kirmizi)} ihlal: veri isteği izin servisini bekliyor.")
        return 1
    print(f"✅ SİSTEM İZNİ SIRASI — {blok_say} `.task` bloğu · {izin_say} izin okuması · "
          f"veri isteği izin servisini beklemez (Streak paralel)")
    return 0


sys.exit(main())

#!/usr/bin/env python3
"""
120 Hz TALEBİ NÖBETİ — TALEP-05 (2026-08-24)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Reader: *"belki animasyon ve efektlerimiz 120 fps değildir; sayfa
geçişlerinden tut her şeyi 120 fps istiyorum."* Teşhis DOĞRUYDU ve ölçüldü:

    SwiftUI `withAnimation` + `.animation(`   558   ← hepsi ana thread
    `CABasicAnimation` (render server)          0
    `preferredFrameRateRange` (120 talebi)      1   ← yalnız FPS HUD'unda

Yani oyunun 558 animasyonundan **hiçbiri** yüksek kare hızı TALEP etmiyordu.

═══ APPLE'IN İKİ AYRI ŞARTI ═════════════════════════════════════════════════
  1) `CADisableMinimumFrameDurationOnPhone` (Info.plist) — bu olmadan
     ProMotion donanımda bile üçüncü taraf her animasyon **60 fps'e kilitli**.
  2) iPhone'da sistem, iPad Pro'daki gibi otomatik kare-pacing YAPMAZ:
     yüksek hız AÇIKÇA istenmelidir.

Birincisi yıllardır vardı. İkincisi yoktu — ve bu, "tavan açık ama kimse
yukarı çıkmıyor" durumudur. İki şartın biri eksikken diğeri işe yaramaz;
bu yüzden nöbet **İKİSİNİ BİRDEN** tutar.

⚠ Ve `preferredFrameRateRange` bir HINT'tir: sistem termal/pil durumuna göre
reddedebilir. Bu nöbet "120 alınıyor" DEMEZ — "120 İSTENİYOR" der. Alınıp
alınmadığını `perf_sample` telemetrisi + `npm run perf:taban` (KAPI-1:
min fps ≥110 VE hitch ≤5 ms/s) söyler.

═══ ÇİVİLENEN ÜÇ ŞEY ════════════════════════════════════════════════════════
  1. Info.plist anahtarı DURUYOR (tek karakterle silinir, kimse fark etmez)
  2. `FrameRatePump` var ve gerçekten 120 beyan ediyor
  3. Sayfa geçişlerinin ORTAK yolu (`triggerNavLoading`) talebi çağırıyor
     — 46 push rotası oradan geçer; bağ kopunca 46'sı birden sessizleşir

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import io
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
PLIST = KOK / 'CryptoHighway/Info.plist'
PUMP = KOK / 'CryptoHighway/Extensions&Enums/FrameRatePump.swift'
ROUTER = KOK / 'CryptoHighway/Routing/MainFlowRouter.swift'


def yorum_maskele(s: str) -> str:
    s = re.sub(r'/\*.*?\*/', lambda m: ' ' * len(m.group(0)), s, flags=re.S)
    return re.sub(r'//[^\n]*', lambda m: ' ' * len(m.group(0)), s)


def main() -> int:
    ihlal: list[str] = []

    # ── 1. Info.plist tavanı
    if not PLIST.is_file():
        print(f'🔴 ÖLÇÜLEMEDİ: {PLIST.name} YOK')
        return 1
    plist = io.open(PLIST, encoding='utf-8', errors='ignore').read()
    if 'CADisableMinimumFrameDurationOnPhone' not in plist:
        ihlal.append(
            'Info.plist `CADisableMinimumFrameDurationOnPhone` YOK.\n'
            '       Bu anahtar olmadan ProMotion donanımda bile HER animasyon\n'
            '       60 fps\'e KİLİTLİ olur — aşağıdaki talebin hiçbir anlamı kalmaz.'
        )
    else:
        # Anahtar var ama <false/> ise tavan yine kapalıdır.
        m = re.search(
            r'<key>CADisableMinimumFrameDurationOnPhone</key>\s*<(true|false)\s*/>',
            plist,
        )
        if m and m.group(1) == 'false':
            ihlal.append('Info.plist `CADisableMinimumFrameDurationOnPhone` = **false** — tavan KAPALI.')
        elif not m:
            ihlal.append('`CADisableMinimumFrameDurationOnPhone` var ama değeri okunamadı — şüpheli.')

    # ── 2. Sürücü gerçekten 120 beyan ediyor mu
    if not PUMP.is_file():
        ihlal.append('`FrameRatePump.swift` YOK — 120 talebi eden sürücü kayboldu.')
    else:
        pump = yorum_maskele(io.open(PUMP, encoding='utf-8').read())
        if 'preferredFrameRateRange' not in pump:
            ihlal.append('`FrameRatePump` `preferredFrameRateRange` BEYAN ETMİYOR.')
        elif not re.search(r'CAFrameRateRange\(\s*minimum:\s*120', pump):
            ihlal.append(
                'Talebin ALT ucu 120 değil.\n'
                '       `minimum: 120` demek "araya düşük hızlı kare sıkıştırma"dır;\n'
                '       yalnız `preferred` vermek sistemin aşağı düşmesine izin verir.'
            )
        if 'isLowPowerModeEnabled' not in pump:
            ihlal.append(
                'Low Power kapısı YOK.\n'
                '       Düşük güç modunda sistem 60 Hz\'i zaten geçmez; talep kurmak\n'
                '       yalnız pil yakar ve hiçbir şey kazandırmaz.'
            )
        if 'didEnterBackgroundNotification' not in pump:
            ihlal.append(
                'Arka-plan bırakması YOK — talep arka planda pil yakmaya devam eder.'
            )

    # ── 3. Sayfa geçişlerinin ORTAK yolu talebi çağırıyor mu
    if not ROUTER.is_file():
        ihlal.append('`MainFlowRouter.swift` YOK — geçiş merkezi kayboldu.')
    else:
        router = yorum_maskele(io.open(ROUTER, encoding='utf-8').read())
        i = router.find('func triggerNavLoading')
        if i < 0:
            ihlal.append(
                '`triggerNavLoading` BULUNAMADI — 46 push rotasının ortak yolu\n'
                '       yeniden adlandırıldıysa bu nöbetin çapası kayboldu.\n'
                '       Sembol çapası kaybolunca SESSİZ YEŞİL YOK.'
            )
        else:
            j = router.find('\n    func ', i + 20)
            govde = router[i:j] if j > 0 else router[i:i + 1200]
            if 'FrameRatePump.iste' not in govde:
                ihlal.append(
                    'Sayfa geçişleri 120 İSTEMİYOR — `triggerNavLoading` içinde\n'
                    '       `FrameRatePump.iste(...)` yok. Bu tek bağ koparsa 46 push\n'
                    '       rotası birden sessizleşir ve kimse fark etmez.'
                )

    # ── 3.5. SÜREKLİ MOD — Reader'ın istediği "120 FIXED"
    #
    # 🔴 İlk yazım yalnız ANLIK talepti (geçiş başına 0,45 sn) ve Reader'ın
    # istediği bu DEĞİLDİ: "öyle bir ayar istiyorum ki 120 FIXED verebilmeli."
    # Anlık talep geçişler ARASINDA ekranın düşmesine izin verir — oyun içi
    # 558 animasyonun hiçbiri o pencerede korunmaz. Sürekli mod, 558 dosyaya
    # DOKUNMADAN hepsini kapsar: ekran zaten 120'deyse her şey 120'de çizilir.
    if PUMP.is_file():
        pump = yorum_maskele(io.open(PUMP, encoding='utf-8').read())
        # ⚠ KELİME SINIRI ŞART: `func senkronizeX` içinde `func senkronize`
        # substring olarak GEÇER ve mutasyon KAÇAR (2026-08-24'te iki kez oldu).
        if not re.search(r'func\s+senkronize\s*\(', pump):
            ihlal.append(
                'SÜREKLİ MOD YOK — `FrameRatePump.senkronize()` kayboldu.\n'
                '       Yalnız anlık talep, geçişler ARASINDA ekranın düşmesine\n'
                '       izin verir; "120 fixed" o boşlukla sağlanamaz.'
            )
        if not re.search(r'didBecomeActiveNotification\b', pump):
            ihlal.append(
                'Ön plana dönüşte sürekli mod GERİ KURULMUYOR.\n'
                '       Oyuncu bir kez uygulamadan çıkınca preset\'i sessizce\n'
                '       etkisiz kalırdı — ve bunu hiçbir şey söylemezdi.'
            )
        # Bağ: iki çağrı yeri (ayar toggle'ı + açılış), `FPSCounterWindow` emsali
        import subprocess as _sp
        bag = _sp.run(
            "grep -rn 'FrameRatePump.senkronize()' CryptoHighway --include='*.swift'",
            shell=True, capture_output=True, text=True, cwd=str(KOK),
        ).stdout.strip()
        cagri = [x for x in bag.split('\n') if x.strip() and 'FrameRatePump.swift:' not in x]
        if len(cagri) < 2:
            ihlal.append(
                f'`senkronize()` yalnız {len(cagri)} yerde çağrılıyor — İKİSİ de gerek:\n'
                '       ayar ekranı toggle\'ı VE uygulama açılışı. Biri eksikse preset\n'
                '       ya seçilince ya açılışta etkisiz kalır (yarısı çalışan bir ayar,\n'
                '       çalışmayan bir ayardan daha kötüdür: hangisi olduğu belli değil).'
            )

    # ── 4. ÖLÜ AYAR YOK: ilan edilen her grafik ayarı en az bir yerde OKUNMALI
    #
    # 🔴 ÖLÇÜLDÜ (2026-08-24): `renderScale` preset'te ilan ediliyordu ve
    # HİÇBİR dosya okumuyordu. Oyuncu ayar panelinde "iç çözünürlük 0.75"
    # yazısını görüyor, hiçbir şey değişmiyor. Bu bir performans kusuru
    # değil, bir DÜRÜSTLÜK kusuru: ayarın VAR OLMASI uygulandığı anlamına
    # gelmez ve ölü bir ayar, oyuncuya verilmemiş bir sözdür.
    import subprocess

    # ⚠ İKİ OKUMA YOLU VAR — ve nöbetin ilk yazımı yalnız birini arayıp
    # `renderScale`e YANLIŞ POZİTİF "ölü ayar" dedi (2026-08-24):
    #     EffectsSettings.renderScale            ← property yolu (fire-time)
    #     @AppStorage(EffectsSettings.kRenderScale)  ← anahtar yolu (reaktif)
    # `MatrixRainView` ikincisini kullanıyor ve ayarı GERÇEKTEN uyguluyor.
    # Bir kapı, kuralı zaten uygulayan kodu cezalandırıyorsa yanlış şeye
    # çapalanmıştır — ve "gürültü" diye kapatılır ([[feedback-arac-kapsami]]).
    AYARLAR = (('intensity', 'kIntensity'), ('maxFPS', 'kMaxFPS'),
               ('renderScale', 'kRenderScale'))
    for ayar, anahtar in AYARLAR:
        r = subprocess.run(
            f"grep -rn 'EffectsSettings\\.\\({ayar}\\|{anahtar}\\)\\b' "
            "CryptoHighway --include='*.swift'",
            shell=True, capture_output=True, text=True, cwd=str(KOK),
        ).stdout.strip()
        okuyan = [x for x in r.split('\n') if x.strip() and 'EffectsSettings.swift:' not in x]
        if not okuyan:
            ihlal.append(
                f'ÖLÜ AYAR: `EffectsSettings.{ayar}` ilan ediliyor ama HİÇBİR yer okumuyor.\n'
                '       Oyuncu ayar panelinde onu görüyor ve hiçbir şey değişmiyor —\n'
                '       ölü bir ayar, oyuncuya verilmemiş bir sözdür.'
            )

    if ihlal:
        print('🔴 120 Hz TALEBİ KIRILDI:')
        for x in ihlal:
            print(f'   ✕ {x}')
        print('   ⚠ İki şart BİRLİKTE gerekir: Info.plist tavanı AÇIK olmalı VE')
        print('     uygulama yüksek hızı AÇIKÇA istemeli. Biri eksikken öteki ölüdür.')
        return 1

    print('✅ 120 Hz TALEBİ TEMİZ (plist tavanı · sürücü beyanı · geçiş bağı)')
    print('   ⓘ Bu "120 alınıyor" DEMEZ, "120 isteniyor" der —'
          ' alındığını `npm run perf:taban` söyler.')
    return 0


if __name__ == '__main__':
    sys.exit(main())

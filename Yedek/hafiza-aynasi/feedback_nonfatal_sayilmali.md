---
name: feedback_nonfatal_sayilmali
description: "Non-fatal" bir adım ancak düşüşü SAYILIYORSA dürüsttür; sayılmayan tolerans "bazen düşer" ile "hiç çalışmaz"ı aynı gösterir (SIWA revoke 18.9, 2026-09-05)
metadata:
  type: feedback
---

Hesap silmede Apple bağını koparan çağrı "revoke düşerse silme devam eder, non-fatal" diye yazılmıştı; tek iz bir `#if DEBUG print`ti. Ölçünce iki kapı da kapalıydı (girişte saklanan Apple kodu 5 dk'da ölü + çağrı sunucu Firebase hesabını sildikten SONRA, kullanıcısız) — yani "bazen düşer" değil, HİÇ çalışmıyordu ve kimse görmüyordu.

**Why:** Düşmesine izin verilen her adım, sayılmadığı sürece körlüğün adı olur. Ayrıca bir nöbet "telemetri var mı" diye tek örnek ararsa üçüncü bir `report` çağrısı kuralı sessizce doyurur (MG6 yeşil kaldı) — her düşüş dalı AYRI kova ister.

**How to apply:** "non-fatal / best-effort / sessizce atla" yazan her yerde: (1) her düşüş dalına sabit sözlüklü ayrı telemetri kodu (`asama=…`), (2) nöbet her dalı ayrı ayrı arar, (3) prod'da o kovanın DAĞILIMI okunmadan "çalışıyor" denmez. Ve Apple/Google iptal kodları (1001, -5) her zaman kullanıcı iptali değildir — vazgeçme de huniye yazılır. Bkz. [[feedback_vakum_basari]] · [[feedback_mutasyon_yesil_kalirsa]] · [[feedback_kapi_kanit_imha]].

Ek (aynı gün): `testflight.sh` ÇALIŞMA AĞACINI arşivler — arşiv sürerken kaynak düzenlenirse build karışık durum taşır (292 böyle alındı, 293 temiz commit'ten yeniden atıldı). Kural: xcodebuild/archive koşarken iOS kaynaklarına dokunulmaz; mutasyon bataryası da bekler.

---
name: feedback-satir-referansi-curur
description: "Kalem/bulgu kaydederken satır numarası değil SEMBOL yaz (fonksiyon adı, anahtar, literal) — satır sessizce kayar ve sonraki turu yanlış yere gönderir."
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-17T17:46:21.667Z
---

**Bir bulguyu kaydederken çapa SATIR NUMARASI olmaz — SEMBOL olur:** fonksiyon
adı, `nokta.anahtar`, sabit adı, birebir literal. Satır da yazılabilir ama
yalnız *yanında*, tek başına asla.

**Why:** satır numaraları **sessizce** çürür — dosya büyür, kimse haber vermez,
ve kalem yeniden açıldığında okuyanı **yanlış yere** indirir. 2026-08-17'de
tek oturumda iki kez ısırdı:

- Kalem [186] *"tier renkleri (Color.swift:161-164 + PurchaseScreen.swift:44-46)"*
  diyordu; o satırlar gerçekte `cardStyle` yorumu ve `tierLevel` idi. Gerçek
  kusur (Pro'nun iki farklı rengi) ancak **sembolden** aranınca bulundu.
- §F4.2 tablosu yedi kalemi satırla veriyordu (`StreakHubView:739-789`,
  `:605-639`, `:845-866`); gerçek yerler 840+, 682+, 952+ idi. Yedisi de
  zaten kapanmıştı — ama kapanmasalardı bile kimse doğru yeri bulamazdı.

Ve çürüme çift maliyetlidir: yanlış satır yalnız zaman kaybettirmez, kalemi
**yanlışlıkla açık** gösterir (okuyan aradığını bulamayınca "demek yapılmamış"
der).

**How to apply:** kayıtta *"`StreakHubView.dropAnalysisCard` / anahtar
`streak.drop.title`"* yaz, *"StreakHubView:605-639"* değil. Bir kalemi
açarken satıra güvenme: **önce sembolü grep'le**, satır tutmuyorsa kalemi
düzelt (aynı turda) ve devam et. Kodda mühür bırakırken de aynısı —
başka bir dosyaya satırla değil sembolle referans ver.

İlgili: [[feedback-ham-sayi-yaniltir]] (sayı sınıflandırılmadan yanıltır) ·
[[feedback-solve-dont-diagnose]] (kanıt kodadır) · [[feedback-route-at-birth]]

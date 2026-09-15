# KURTARILAN — Backend Bug: Takas/Exchange/Store/P2P/Caravan Modülleri

> Bu dosya, düşen Ajan 8'in bir alt-ajanının tamamladığı denetimdir. Session-limit çökmesinden ÖNCE üretildi, diske yazılamadan context'te kaldı; kurtarıldı. Final 08 raporuna entegre edilecek. İncelenen dosya: 43/43, okunamayan yok.

## ÇİFT SATIŞ / RACE

- **[KRİTİK]** `CryptoHighwayServer/src/features/p2p/offer/offer.service.ts:72-92` — `fillP2POffer` atomik değil (lost update). `findUnique` ile okunup `remainingQty = offer.remainingQty.sub(qty)` MUTLAK değer olarak yazılıyor; iki eşzamanlı alıcı aynı `remainingQty`'yi okuyup ikisi de aynı sonucu yazar → aynı stok iki kez satılır. Aynı dosyada atomik `updateMany + remainingQty:{gte}` guard'lı `tryReserveOfferQty` (:56) yazılmış ama **tüm kod tabanında sıfır çağrısı var** (ölü kod).
- **[KRİTİK]** `p2p/trade/trade.service.ts:51` — Guard okuması transaction DIŞINDA: `getP2POffer(cmd.offerId)` `tx` değil global `prisma` kullanıyor (offer.service.ts:48); `status !== 'OPEN'` ve sonraki tüm kontroller transaction'ın göremediği bir snapshot üzerinden yapılıyor.
- **[KRİTİK]** `p2p/offer/offer.service.ts:97-122` — `cancelP2POffer` çift iade. `findUnique` + `status !== 'OPEN'` kontrolü atomik sahiplenme değil; iki eşzamanlı DELETE ikisi de OPEN görür ve ikisi de `releaseFunds(remaining+pending)` çağırır. `releaseFunds` yalnız `p1xReserved >= amount` bakar → kullanıcının BAŞKA tekliflerinin rezervi serbest bakiyeye çevrilir. `updateMany({where:{status:'OPEN'}})` ile sahiplenme yok.

## EKONOMİ EXPLOIT

- **[KRİTİK]** `p2p/trade/trade.service.ts:85` + `p2p/trade/trade.schema.ts:14,22` — Yuvarlama ile defter/cüzdan asimetrisi. `qty` ondalık kabul ediliyor (`nonNegativeDecimal` `0.5`'e izin verir). Cüzdan bacakları `p1xIadeTutari` ile ROUND_HALF_UP yuvarlar (0.5→1), ama `fillP2POffer` `remainingQty`'yi TAM 0.5 düşürür. İki adet `qty=0.5` alımdan sonra cüzdandan 2 çıkmış, teklif defteri 1 kalan gösterir; iptal o "hayali 1"i iade eder → başka rezervlerden para çeker.
- **[ORTA]** `p2p/offer/offer.schema.ts:8,14-15` ve `p2p/trade/trade.schema.ts:10` — `>= 0` kabul ediliyor (`unitPrice:0`, `totalQty:0`, `qty:0`); sıfır fiyatlı/sıfır adetli teklif ve trade satırları üretilebiliyor, minimum sınır yok.
- **[ORTA]** `p2p/offer/offer.service.ts:25-28` — Varlık tipi karıştırması. `baseAsset` PCS|USD olabilirken `reserveFunds` her hâlde **P1X** rezerve ediyor; `offchainTrade` de P1X transfer ediyor. `baseAsset`/`quoteAsset` hiçbir yerde bakiye tipine bağlanmıyor.
- **[ORTA]** `offer-engine/offer-engine.service.ts:266-292` — İstemci `type:'purchase'` uydurabilir. `templateCode` ve `type` doğrudan gövdeden (store-offer.route.ts:47-52), varlık kontrolü yok; oyuncu satın almadan `purchasedAt` yazdırıp teklifi kalıcı gizleyebilir ve huni "satın alma" sayısını şişirebilir. Ayrıca var olmayan `templateCode`'larla sınırsız satır üretilebilir.
- **[ORTA]** `caravan/ad-reward/caravan.ad-reward.service.ts:276-285` — Günlük cap yarışı. `count()` sonra `applyMutation`; N eşzamanlı SSV isteği hepsi `todayCount < cap` görür, cap aşılır (200 Gold × N).
- **[DÜŞÜK]** `caravan/ad-reward/caravan.ad-reward.service.ts:319-352` — `processGenericAdReward` idempotency `findFirst` + sonra yazma; unique kısıt yok → aynı `transaction_id` ile eşzamanlı iki çağrı çift P1X mint eder.

## IDEMPOTENCY / TRANSACTION

- **[ORTA]** `barter/barter.service.ts:266` — `cancelBarter` durum guard'sız `update`. `aktifTeklif` okuması ile update arası TOCTOU; yürütme transaction'ı uçarken gelen bir iptal, COMPLETED barter'ı CANCELLED'a çevirir (kalemler transfer edilmiş, kayıt "iptal" görünür). `updateMany({where:{status:'PENDING'}})` kullanılmalı.
- **[ORTA]** `barter/barter.service.ts:164-182` — `setBarterItems` transaction'ı içinde `status='PENDING'` yeniden doğrulanmıyor; COMPLETED/CANCELLED olmuş bir barter'ın kilitleri sıfırlanabiliyor ve kalemleri yeniden yazılabiliyor.
- **[DÜŞÜK]** `barter/barter.service.ts:205-216` — Kilit `update`'i yürütme transaction'ının DIŞINDA; ayrıca `guncel.items` bellekten kullanılıyor, transaction içinde `barterItem` satırları yeniden okunmuyor.
- **[DÜŞÜK]** `barter/barter.service.ts:216-248` — Yürütme transaction'ı `expiresAt`'i yeniden denetlemiyor; `aktifTeklif` ile yürütme arası süre dolabilir. Arkadaşlık/engel kontrolü de yalnız `createBarter`'da, yürütmede yok.
- **[DÜŞÜK]** `offer-engine/offer-engine.service.ts:215-217` — `userOfferState.create` `upsert` değil; `@@unique([userId,templateId])` var, eşzamanlı ilk-görüş P2002 fırlatır ve TÜM ray 500 döner.

## BARTER İKİ-KİLİT MEKANİZMASI (özel soru)

- **[KRİTİK]** `barter/barter.service.ts:189-213` — Son-saniye değişimi TAM kapanmamış. İki kilit yalnız *verilmiş* onayı geçersiz kılar; `lockBarter` isteğinde **neyin onaylandığını söyleyen içerik sürümü/hash yok**. Saldırı: B masayı görür → A `setBarterItems` (ucuz kalem, iki kilit düşer) → A `lockBarter` → B'nin "onayla" dokunuşu gelir → iki kilit kapanır ve B'nin HİÇ görmediği ucuz masa yürür. Dosya başlığındaki "yapısal olarak geçersiz kılar" iddiası bu pencereyi kapsamıyor; `expectedVersion`/etag gerekiyor.
- **[ORTA]** `barter/barter.service.ts:116-134` — `items` dizisi için üst sınır yok; on binlerce kalemle tek transaction'da `createMany` + kalem başına `transferUserItem` → transaction timeout / DoS.

## GÜVENLİK (IDOR / auth / zod)

- **[ORTA]** `p2p/trade/trade.service.ts:25` — Veri sızıntısı. `buyerId: getSecureContext()?.userId`; `getSecureContext()` `undefined` dönebilir (context.ts:30) ve Prisma `undefined` filtreyi DÜŞÜRÜR → geriye yalnız `status:'SETTLED'` kalır, tüm kullanıcıların işlemleri döner. Ayrıca satıcı kendi trade'lerini hiç göremiyor (yalnız `buyerId` filtresi).
- **[ORTA]** `v3-exchange/exchange.route.ts:6-7` — İki para ucunda da `validator(...)` ve `requirePermission(...)` YOK; `exchange.controller.ts:7` `priceP1x`'i gövdeden ham alıyor (zod yok) — tip/üst sınır denetimi olmadan servise gidiyor (`priceP1x <= 0` string girdide NaN karşılaştırmasıyla geçer).
- **[ORTA]** `marketplace/pair/trade.pair.route.ts:103` — `requirePermission('ADMIN')` YANLIŞ İMZA. Fonksiyon `(permission, allowRoles[])` bekliyor (permission.ts:11); burada 'ADMIN' *permission adı* olarak geçiyor ve `allowRoles` boş kalıyor → rol denetimi hiç çalışmıyor, yalnız `ctx.permissions.includes('ADMIN')` veya SUPER_ADMIN geçer. Kapalıya düşüyor (bypass değil) ama gerçek ADMIN'ler için uç ölü; servis katmanında ikinci `ensurePermission` yok.
- **[ORTA]** `marketplace/trade/market.trade.controller.ts:43` — `limit` sınırsız. `Number(req.query.limit ?? 100)` doğrudan `getOHLCData`'ya; `since = Date.now() - ms*limit` ile `limit=1e9` tüm tabloyu tarar (`getOHLCData`'da `take` yok). `limit=abc` → `Invalid Date` → Prisma hatası.
- **[DÜŞÜK]** `caravan/topup/caravan.topup.route.ts:3,71-137` — `requirePermission` import edilmiş ama HİÇBİR route'ta kullanılmıyor; yetki yalnız servis içi `ensurePermission`'a bağlı (tek katman). Aynı desen `caravan/item/caravan.item.route.ts:67-152` ve `barter/barter.route.ts:37-98` için de geçerli.
- **[DÜŞÜK]** `caravan/ad-reward/caravan.ad-reward.controller.ts:12-13,34-40` — `ALLOW_INSECURE_ADMOB_SSV` env'i imza doğrulamasını tamamen atlatıyor; public uç (`caravan.public.route.ts:10`) ve prod'da yanlışlıkla açılırsa `custom_data`'daki `userId` ile herkese Gold/P1X basılabilir. NODE_ENV kısıtı yok.

## ŞÜPHELİ / bilgi

- **[ŞÜPHELİ-DÜŞÜK]** `p2p/offer/offer.service.ts:110` — `pendingQty` asimetrisi latent: `fillP2POffer` `pendingQty`'yi hiç düşürmüyor ama `cancelP2POffer` `remaining + pending` iade ediyor. Bugün zararsız çünkü `pendingQty`'yi artıran tek yer (`tryReserveOfferQty`) çağrılmıyor — o fonksiyon devreye alınırsa doğrudan çift iade.
- **[ŞÜPHELİ-DÜŞÜK]** `caravan/topup/caravan.topup.service.ts:66-101` — `getTopUp` `purchase.service`'ten teslim yolunda da çağrılıyor; bu dosyada teslim/idempotency kaydı YOK. Caravan topup çift-teslim koruması tamamen kapsam dışındaki purchase katmanına bağlı — burada doğrulanamadı.
- **Not:** `/offers`, `/trades` ve `/v3/exchange` `LFA_ONLY_LAUNCH` bayrağıyla mount ediliyor (`src/app.ts:247-250, 314-316`) — p2p ve v3-exchange bulguları bayrak kapalıyken canlı değil, latent.

## KAPSAM
İncelenen dosya: **43/43** (barter 3, p2p 10, v3-exchange 3, marketplace/pair 3, marketplace/vendor 1, marketplace/trade 4, caravan 18, offer-engine 1). Bağlam: `memoryCore.service.ts`, `user/item/user.item.service.ts`, `permission.service.ts`, `middlewares/permission.ts`, `utils/filter-parser.ts`, `app.ts`, `store-offer.route.ts`, `prisma/schema.prisma`. Okunamayan dosya: yok.

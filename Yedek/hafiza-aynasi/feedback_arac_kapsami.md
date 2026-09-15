---
name: feedback-arac-kapsami
description: "Bir aracın VARLIĞI kapsamını kanıtlamaz — tsc vardı ve scripts/ dizininde hiç koşmuyordu; ayrıca tip hatası \"çalışmaz\" demek değildir."
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-09-10T13:36:44.745Z
---

Bir aracın **var olması**, iddia ettiğin yeri **kapsadığı** anlamına gelmez.
Kapsamı ölçülmemiş bir araç, olmayan bir araçtan daha tehlikelidir: yokluğu
bilinir, dar kapsamı **bilinmez** ve "denetleniyor" sanılır.

**Why:** 2026-08-24'te ölçüldü. Sunucu deposunda TypeScript strict mode açık,
`npm run build` her deploy'da koşuyor, `deploy.sh` altı kapılı. Ama kök
`tsconfig.json` `include: ["src"]` taşıyordu ve `npm run build` de onu okuyor
— yani **`scripts/` altındaki 85 dosyanın hiçbiri hiç derlenmemişti**, ve o
dizinde prod'a dokunan 11 komut yaşıyor. Kapsam genişletilince: **53 hata /
14 dosya**, 11'i şema göçünde geride kalmış (`MarketOrder`/`TradePair`
modelleri kalkmış, `MemoryCore.usdBalance` kalkmış, `UserItem` bileşik
anahtarına `level` eklenmiş) ve biri sessizce yanlış çıktı üretiyordu:
`Decimal.toLocaleString(locale)` **locale argümanını tamamen yok sayar** —
`Decimal(7500)` hem `en-US` hem `de-DE` için `"7500"` döner, `number` ise
`"7,500"` / `"7.500"`. O script Reader'ın **ASC'ye kopyalayacağı** vitrin
metnini basıyordu. Hata fırlatmıyor, iki dile aynı biçimsiz sayıyı veriyor.
tsc bunu görüyordu; kimse okumadı.

**İKİNCİ DERS — TİP HATASI ≠ ÇALIŞMAZ.** Aynı turda 11 dosyayı "çalışmaz"
diye mühürledim; kanıtım tip hatasıydı. Ama **`tsx` tipleri yok sayarak
koşar**. `verify-rewards.ts` canlı bir nöbet tarafından gerçekten
koşturuluyordu ve geçiyordu; süit 13 kırmızıyla dönüp beni geri çevirdi.
Statik hata bir *aday* üretir, hüküm değil — hükmü **koşturan bir şey** verir.

**ÜÇÜNCÜ DERS — VARLIK KAPSAMI KANITLAMAZ, İKİ KEZ.** 2026-08-29: sunucu
deposunda **158 migration dosyası** var ve `deploy.sh` her deploy'da
`prisma migrate deploy` koşuyor. Ama zincir **sıfırdan uygulanamıyor**: boş bir
veritabanında 4. adımda düşüyor (`relation "UserMissionProgress" does not exist`).
Ölçüldü: **143 canlı modelin 23'ünü hiçbir migration YARATMIYOR** —
`ActiveMission` ve tüm `MemoryCore*` ailesi (P1X defteri) dahil; tablolar prod'a
`db push` ile girmiş, üç migration `UserMissionProgress`i ALTER ediyor ama
hiçbiri CREATE etmiyor. Ve kapsam boşluğu ikinci kez aynı yerde: **test DB'sinde
`_prisma_migrations` tablosu bile yok** (şema `db push` ile kurulmuş), `test:full`
migration koşmuyor ⇒ **bozuk bir migration tüm kapılardan yeşil geçer, ilk kez
PROD'da görülür.** "158 dosya var" bir kapsam kanıtı değil, bir SAYAÇTIR.

**How to apply:**
- Bir kapının koştuğunu iddia etmeden önce **kapsamını ölç**: `--listFiles`,
  `--dry-run`, tarama sayısı. Sıfır dosya gören yeşil kapı = boşluğa bakan kapı.
- Yeni kapıyı **koşturulan yere bağla** (deploy adımı / npm script). Bağlanmayan
  kapı, aynı boşluğu yarın geri getirir.
- Statik analiz "ölü" demez. Ölü demeden önce ara: `package.json` · `tests/` ·
  `tools/` · `*.sh`. Bir dosyayı koşturan tek bir nöbet, tüm sınıflandırmayı çürütür.
- Bir aracı geniş kapsama açarken çıkan sayıyı **sınıflandır**, toplama bakma
  ([[feedback-ham-sayi-yaniltir]]).
- Bir **artefaktın** (migration, seed, fixture) kapsamını da ölç: onu koşturan
  bir kapı VAR MI? Yoksa artefakt yazılıdır ama **doğrulanmamıştır** — ve ilk
  doğrulaması prod olur. Ucuz sınama: tek kullanımlık boş bir ortamda baştan
  uygula.

İlgili: [[feedback-vakum-basari]] (aracın başarısızlığı başarısıyla aynı şekilde
görünebilir) · [[feedback-yokluk-iddiasi]] (yokluk iddiası yöntemin kapsamı
kadar geçerlidir) · [[feedback-olcek-sessiz-yuvarlar]] (tip kayması sessizce
para/biçim bozar).

**2026-09-10 üçüncü örnek — `swiftc -parse` SÖZDİZİM kapısıdır, tip denetimi DEĞİL.**
Palet hex göçü 24 dosyayı `swiftc -parse`ten geçirdi (rc 0) ve "temiz" dedim;
arşiv 352 altı model/VM dosyasında `cannot find 'Color' in scope` ile düştü —
dosyalar SwiftUI import etmiyordu. Parse, sembol çözümlemez. iOS'ta tek gerçek
tip kapısı derlemedir: `xcodebuild`/`device-deploy.sh`/`testflight.sh` arşivi.
Kaynağa dokunan bir göçten sonra "parse geçti" yazma; "derleme kapısı arşivde" yaz.

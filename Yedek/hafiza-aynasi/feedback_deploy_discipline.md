---
name: Deploy Discipline — Acil Durumlar
description: Production deploy sırasında öğrenilen kuralllar (terminal ayrımı, build kesilmemesi, dist temizliği, küçük commitler)
type: feedback
originSessionId: 7f1a393c-7522-418b-9142-3cc9da0b8e3a
modified: 2026-08-09T15:29:46.990Z
---
**Kural 1 — Mac terminal vs SSH terminal ayrımı.** Aynı oturumda iki ayrı terminal açıkken komut yapıştırırken hangi makinada olduğun mutlaka teyit edilmeli. `cd /Users/...` Mac'te, `cd /home/ubuntu/...` prod'da. Bir kez yanlış paste'da prod working tree'sine commit-push olabilir; biz bunu yaşadık (`4f0ca11` commit'i prod'un local debug dosyalarını GitHub'a push etti, force-pushla revert ettik).

**Why:** Mac terminal ile SSH terminal'in promptu user'ın gözünde benzer görünüyor; tek bir paste yanlış makinaya gidince `delete_user_live.js` gibi hassas dosyalar repo'ya kalıcı düşebilir.

**How to apply:** SSH oturumunda her büyük komut bloğundan önce `pwd && hostname` ile teyit; commit komutu vermeden önce her zaman terminal hangi makinada açık net göster.

---

**Kural 2 — `npm run build` ASLA kesilmez (Ctrl+C yasak).** TSC sessiz çalışır, çıktı vermez. Kesmek `dist/` boşsa `Cannot find module dist/server.js` ile API çökmesi demek. Build yarım iken pm2 reload yapılamaz.

**Why:** Bir kez Ctrl+C ile build kesildi → dist/ boş → pm2 reload sonrası API + worker memory 0b errored.

**How to apply:** Build'i tek başına çalıştır, prompt geri gelene kadar **dokunma**. 30-90 sn normal. Eğer 5 dk üzeri sürerse o zaman ayrı bir sorun var.

---

**Kural 3 — Boot circular dep şüphesi varsa rebuild öncesi `rm -rf dist`.** Tsc incremental cache eski .js dosyalarını saklayabilir; namespace export'ları stale kalabilir. Yeni import zinciri eklenen turlarda `rm -rf dist && npm run build` zorunlu, normal `npm run build` yetmez.

**Why:** Bir kez `backfillTradePairsForOwnedItems is not a function` hatası 3 deploy boyunca devam etti — kaynak dosya doğruydu, dist/'teki .js bozuktu.

**How to apply:** Yeni dosya/ import değişikliği içeren her deploy'da `rm -rf dist` öncekinden sonra build.

---

**Kural 4 — `git add -A` yerine spesifik path'lerle stage.** `git add -A` working tree'deki TÜM değişiklikleri commit'e dahil eder; production sunucuda local debug script'leri varsa onlar da push'a girer (gerçek olay).

**Why:** Prod sunucudaki `delete_uid.js`, `debug_db.js` dosyaları yanlışlıkla GitHub'a push edildi; force-push ile revert ettik ama bir süre public repo'da kaldı.

**How to apply:** `git add src/path/file.ts ...` ile spesifik path'ler. Commit'ten önce her zaman `git status` çıktısını oku.

---

**Kural 5 — Production deploy'da staged rollout.** Yeni boot-time import'ları (özellikle `server.ts`'e) varsa lokalde `npm run build && node dist/server.js` ile **mutlaka** dry-run yap. Production'da boot crash deploy boyunca user-facing 502'lere yol açar.

**Why:** Yeni `LiquidationWatcher` import'u boot'ta crash etti; lokal type-check temizdi ama runtime'da circular dep / build artifact problemi vardı. Production'da ilk gözlemledik.

**How to apply:** Deploy öncesi lokalde 5 saniyelik smoke test: `node dist/server.js`, listen log'unu gör, Ctrl+C. Bu boot path'inde crash yokluğu garantisi.

**EK (2026-07-16):** `npx prisma generate` de OOM-kilidi tetikler (911MB RAM) — migration'lı deploy sırası ŞART: (1) git pull, (2) nohup `prisma migrate deploy`, (3) nohup `prisma generate` (TEK BAŞINA, build'den AYRI), (4) nohup `npm run build`, (5) pm2 restart + health + `pm2 ls` uptime kontrolü (restart adımı 3 kez sessiz atlandı), (6) flag/seed scriptleri. Adımlar arasında SSH oturumuna güvenme; her ağır adım kendi nohup'u + log dosyasıyla. FAZ-0 olayı: generate'i çıplak SSH'ta koşturmak makineyi kilitledi.

**EK (2026-07-18):** Canlı kutuda `npm run build` (tsc) CPU'yu boğup OYUNCU İSTEKLERİNİ düşürüyor — kullanıcı "pozisyon açınca server error" yaşadı (loglar: Prisma P1001 + node-cron missed execution). Kural: prod'da build DAİMA `nice -n 19 npm run build` ile koşulur; mümkünse oyuncu-yoğun saatte build yapılmaz. `rm -rf dist` penceresi boyunca pm2 eski süreci bellekte tutar (istek kesilmez) ama crash olursa restart edemez — pencereyi kısa tut.


**2026-07-20 OLAY — nice YETMEZ, RAM boğulması:** `nice -n 19 npm run build` prod makinesini bellekten boğdu (SSH banner'a bile cevap veremez hâle geldi, health 000, saatlerce kilitli; AWS reboot gerekti). nice CPU önceliğini düşürür, BELLEĞİ SINIRLAMAZ. Yeni kural: prod build DAİMA `NODE_OPTIONS=--max-old-space-size=1024 nice -n 19 npm run build` (makine RAM'ine göre ayarla); build öncesi `free -m` ile boş bellek kontrol et; alternatif güvenli yol: lokalde build + dist'i rsync. Ayrıca `rm -rf dist` build'den ÖNCE yapıldığı için build ölünce süreç eski koddan bellekte çalışır ama restart edilemez — sıra: build BİTTİKTEN sonra dist swap düşün.

**2026-07-20 kurtarma sonrası KESİN reçete:** makine 911MB RAM (t-serisi ufak kutu). Prod build zinciri: `pm2 stop all` → `NODE_OPTIONS=--max-old-space-size=512 nice -n 19 npm run build` → `pm2 restart all` → health. pm2 süreç adları `cryptohighway` + `cryptohighway-worker` (`cryptohighway-server` DEĞİL — eski komut yanlış addı, restart hiç çalışmıyordu). Donmuş makinede AWS soft reboot tutabilir (bu olayda 2. denemede tuttu); tutmazsa Stop/Start.

**2026-07-20 düzeltmeler:** (1) Giriş noktası `dist/server.js` — BUILD_OK kontrolü `ls dist/server.js` ile yapılır (`dist/index.js` DEĞİL; yanlış kontrol dalga-9'da sahte BUILD_FAIL üretti). (2) package.json build script'indeki `--max-old-space-size=4096` hardcode'u 512'ye indirildi (911MB kutuda 4096 üst sınırı GC'yi gevşetip makineyi boğuyordu — dalga-5 olayının muhtemel kökü; env NODE_OPTIONS script'teki CLI flag'ini EZEMEZ, script'in kendisi düzeltildi).

**2026-07-20 NİHAİ REÇETE — PROD'DA TSC DEVRİ KAPANDI (Faz A deploy'unda kanıtlandı):** tsc artık 512'de DE 1536'da DA V8 abort ediyor ("Aborted (core dumped)", NewFillerObject stack) — kod tabanı büyüdü, 911MB kutu tsc'yi hiçbir cap'le kaldırmıyor (lokal Mac'te bile 1536 yetmedi; 6144 gerekti, script öyle güncellendi a1bf105). YENİ DEPLOY REÇETESİ:
1. Lokal: `git push` → `rm -rf dist && npm run build` (Mac, 6144 heap) → `ls dist/server.js`
2. Sunucu: `git pull` → `NODE_OPTIONS=--max-old-space-size=512 nice -n 19 npx prisma generate` (hafif, 2sn) → migration varsa `npx prisma db execute --schema prisma/schema.prisma --file prisma/migrations/<dir>/migration.sql` (--schema ŞART, yoksa "Either --url or --schema" hatası)
3. `rsync -az --delete -e "ssh -i ~/Downloads/cryptohighway-server.pem" dist/ ubuntu@api.cryptohighway.app:/home/ubuntu/CryptoHighwayServer/dist/`
4. `pm2 restart all` → `sleep 12` → `pm2 ls` online + `curl localhost:3000/health` 200
tsc çıktısı saf JS — platform bağımsız, rsync güvenli; prisma client sunucuda generate edildiği için native binary uyumu korunur. Uzun SSH oturumuna build bağlama (bağlantı kopunca build ölüyor — iki kez yaşandı); sunucuda ağır iş kalmadığı için nohup da artık gerekmez.

## 2026-07-25 PROD-DOWN OLAYI — YENİ KANONİK DEPLOY KURALLARI (ihlal = kesinti)
1. **Sunucuda ASLA tsc çalıştırma.** Zayıf makinede `npm run build` RAM'i bitirip swap-kilitlenme yaptı → SSH+443 tamamen cevapsız → oyun offline'a düştü (kullanıcı TestFlight'tayken!). KANONİK AKIŞ: **lokalde build → `rsync -az dist/` → pm2 restart**. `npm install` da sunucuda ağır — yalnız gerektiğinde, tek başına.
2. **`rm -rf dist` ASLA build'den önce.** Swap deseni: `dist.new`'e rsync → `mv`. (Olayda rm sonrası build yarım kaldı → dist BOŞ; restart edilse çökerdi.)
3. **SSH'ta uzun zincir YASAK.** Bağlantı kopunca zincir sunucuda GÖRÜNMEZ devam eder (olayın kökü). Uzun iş = `nohup ... > log &` + kısa-poll.
4. **pm2 adları: `cryptohighway` + `cryptohighway-worker`** (`crypto-highway` DEĞİL). Health portu: **3000**.
5. **`prisma migrate deploy` prod'da İLK gerçek koşusu 2026-07-25** — tarihsel drift vardı (şema db push/elle senkrondu; offer_engine/quest_engine/fightarena_v2 kayıtsızdı) → hepsi `migrate resolve --applied` ile kapatıldı; artık "schema up to date". Gelecekte "already exists" görülürse = drift kalıntısı → nesne canlıysa resolve-applied.
6. **DATABASE_URL şifresinde `@` var** → psql'e URL verme; `prisma db execute` SELECT çıktısı göstermez; DB-gerçeği için repo-içi CJS + PrismaClient `$queryRawUnsafe`.
7. Kurtarma reçetesi (makine kilitli): dışarıdan nc 22/443 → kullanıcıdan **EC2 REBOOT** (Stop/Start DEĞİL — IP değişir) → `until nc -z` watcher → girince pkill tsc/npm → lokal-dist rsync → doğru-adla pm2 restart → iç+dış health 200.

## 2026-08-09 OLAYI — ÜÇÜNCÜ TEKRAR + YENİ KANONİK deploy.sh (İKİ PARÇA)
2026-08-08'de "yeniden üretilen" deploy.sh, 2026-07-25 kuralını ("sunucuda ASLA tsc") KAYBEDİP build'i sunucuya geri koydu. Sonuç: deploy sırasında SSH koptu → yetim tsc kaldı → deploy nohup ile yeniden başlatıldı → 911MB kutuda İKİ tsc (6GB heap) → OOM sarmalı, ~2 saat ağ-seviyesi kilit (ICMP dahil sıfır cevap), reboot'suz kendine geldi (OOM killer). Dersler:
1. **deploy.sh artık İKİ PARÇA (6239c5d):** Mac'te `bash scripts/deploy.sh` = push-kontrol + lokal build + `dist.new` rsync + ssh ile sunucu aktivasyonu; sunucuda `--server` = pull + hafif prisma generate (512 cap) + migrate + rollback'lu dist takası + pm2 + health (kırmızıda otomatik eski dist'e döner). `dist.new` yoksa sunucu parçası build DENEMEZ, hata basar.
2. **Bayat-script tuzağı:** bash script'i satır satır okur — deploy.sh değişince sunucu, pull script İÇİNDE olduğu için ilk koşuda ESKİ sürümü çalıştırır (ikinci tsc böyle doğdu). Fix: Mac parçası aktivasyonu `git pull && bash deploy.sh --server` olarak tetikler.
3. **Kurtarma sırasında reboot yasağı kontrolü:** diskte dist yokken reboot = pm2 ayağa kalkamaz; önce dist kopyasını güvenceye al (`cp -a dist.prev /home/ubuntu/dist.rollback.$(date +%s)`), SSH dönünce geri koy.
4. **`ssh ... 'nohup cmd &'`** oturumu kapatmaz (fd tutar) — `nohup cmd </dev/null > log 2>&1 &` kullan; ve `bash script | tail` pipeline'ının exit kodu TAIL'indir (script başlığındaki kuralın ta kendisi — kendi koşuna da uygula).
5. pm2 giriş noktası **dist/server.js** (dist/app.js sadece dosya-varlık kontrolü olarak kullanılıyor).

**2026-08-31 — SQUASH-BASELINE'IN ÖDENMEMİŞ FATURASI: HER ORTAM BİR KEZ `resolve` İSTER.**
M-2'de 159 migration arşivlenip tek `0_baseline` kondu. Prod'da doğru sıra
uygulandı (`migrate resolve --applied 0_baseline` → sonra arşiv → sonra
deploy) ve her şey yeşildi. **Ama aynı adım TEST DB'si için yapılmadı** ve
fatura ilk yeni migration'da geldi:

```
npm run prisma:migrate:test
  → Error: P3005  "The database schema is not empty."
```

Sebep: test DB'sinde tablolar VAR ama `0_baseline` **applied işaretli değil**
⇒ `migrate deploy` onu PENDING görüyor, uygulamaya kalkıyor, şema boş
olmadığı için reddediyor. Ve sonuç bir migration hatası gibi görünmüyor:
**beş test birden** *"column ExchangeOrder.level does not exist"* ile düşüyor.

**REÇETE — squash sonrası HER mevcut ortamda BİR KEZ:**
```
npx dotenv -e .env.test -- npx prisma migrate resolve --applied 0_baseline
npm run prisma:migrate:test
```
(prod için `.env` ile aynısı; taze/boş DB'ler bunu İSTEMEZ — `0_baseline`
zaten zincirin ilk adımıdır.)

⇒ **Ders:** bir göç zincirini yeniden şekillendirmek, o zinciri kullanan
**HER ortama** bir borç yazar. Prod'u onarıp "bitti" demek, borcun yalnız
bir ortamda ödendiğini gösterir — ve kalanı bir sonraki turda **alakasız
görünen** bir kırmızı olarak çıkar.

## 🔴 PROD'A ELLE KONAN BİR DOSYA BİR SONRAKİ DEPLOY'U KIRAR *(2026-08-31)*

Bir prod ölçümü için `scripts/odul-kademesi-genislet.ts`i sunucuya **elle**
kopyaladım (kuru koşum), `/tmp` kopyalarını sildim ama `scripts/` altındakini
**bıraktım**. Sonra aynı dosyayı commit'ledim. Bir sonraki deploy:

```
error: The following untracked working tree files would be overwritten by merge:
	scripts/odul-kademesi-genislet.ts
Aborting
```

⇒ Deploy `exit 1`, prod eski kodda kaldı. Kayıtlı reçete zaten **"scp → koş →
SİL"** diyordu; ben iki kopyadan yalnız birini sildim.

**How to apply:**
- Prod'a konan HER geçici dosya, koşumdan **hemen sonra** silinir — `/tmp`
  ve hedef dizin **ikisi de**.
- Bir dosya hem elle konulacak hem commit'lenecekse: **önce commit + deploy**,
  sonra sunucudan koş. Ters sıra `git pull`u kırar.
- Deploy `exit 1` verdiğinde ilk bakılacak yer **`git pull` çıktısıdır**;
  "untracked working tree files" hatası daima bir ELLE MÜDAHALENİN izidir.

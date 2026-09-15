---
name: Production Deploy Access — SSH
description: CryptoHighway backend production server SSH credentials. Mac terminal'dan deploy/log inspection için tek-satır komut.
type: reference
originSessionId: 7f1a393c-7522-418b-9142-3cc9da0b8e3a
modified: 2026-09-10T12:25:32.430Z
---
# Production Deploy Access

## SSH Credentials

- **Host:** `api.cryptohighway.app`
- **User:** `ubuntu`
- **PEM Key:** `/Users/ustareader/Downloads/cryptohighway-server.pem` (mode 400)
- **Deploy folder:** `/home/ubuntu/CryptoHighwayServer`

## Tek-satır SSH komutu

```bash
ssh -i ~/.ssh/cryptohighway-server.pem ubuntu@api.cryptohighway.app
```

## ✅ Claude Bash Tool SSH/deploy YAPABİLİYOR (2026-06-21 doğrulandı)

ESKİ NOT YANLIŞ ÇIKTI: "PEM okunamıyor / SSH edilemiyor" artık geçerli değil.
2026-06-21'de Claude Bash tool'undan `~/.ssh/cryptohighway-server.pem` ile
`ssh -i ... -o BatchMode=yes -o ConnectTimeout=20 ubuntu@api.cryptohighway.app`
ÇALIŞTI ve baştan sona deploy (git pull + migrate deploy + build + pm2 reload +
/health smoke) Claude tarafından yürütüldü. User-terminal'a gerek yok.

İpuçları: `-o BatchMode=yes` (parola promptu yok), `-o StrictHostKeyChecking=accept-new`
(ilk bağlantıda host key ekle), uzun bloklarda `set -eo pipefail` + echo marker
(adım adım görünürlük + ilk hatada dur).

## Prod READ-ONLY ölçüm reçetesi (2026-09-10 dersi)

`psql "$DATABASE_URL"` KULLANMA: Prisma URL'si `?schema=public` taşır (psql reddeder) ve
parola özel karakter içerdiği için psql URL'yi yanlış ayrıştırıp **hata metnine parolanın
bir parçasını basar** (bir kez oldu; o çıktı hiçbir dosyaya yazılmadı). Doğru yol:
uygulamanın kendi Prisma istemcisi — `ssh … 'cd /home/ubuntu/CryptoHighwayServer && node - <<NODE'`
içinde `require('dotenv').config(); new PrismaClient().$queryRawUnsafe(...)`, çıktı
`grep -v -i "postgres://\|DATABASE_URL"` ile süzülür. Örnekler:
`~/.claude/jobs/*/tmp/prod_acik_teklif_olcum.sh` deseni; sonuçlar sunucu deposunda
`tools/plan/kanit/prod-*-2026-09-10.txt`. Yazma YOK — yalnız açık onayla.

## Standard Deploy Pipeline

### Normal deploy (schema değişikliği YOK)

```bash
ssh -i ~/.ssh/cryptohighway-server.pem ubuntu@api.cryptohighway.app \
  'cd /home/ubuntu/CryptoHighwayServer && git pull && rm -rf dist tsconfig.tsbuildinfo && npm run build && pm2 reload ecosystem.config.js && sleep 5 && curl -s http://127.0.0.1:3000/health'
```

### Schema migration deploy (Prisma yeni field/migration var)

```bash
ssh -i ~/.ssh/cryptohighway-server.pem ubuntu@api.cryptohighway.app \
  'cd /home/ubuntu/CryptoHighwayServer && git pull && npx prisma migrate deploy && npx prisma generate && rm -rf dist tsconfig.tsbuildinfo && npm run build && pm2 reload ecosystem.config.js && sleep 5 && curl -s http://127.0.0.1:3000/health'
```

⚠️ **`npx prisma generate` ZORUNLU** schema değişikliklerinden sonra.
Migration DB'ye column ekler, ama Prisma Client (`node_modules/@prisma/client`)
otomatik regenerate olmaz. Client güncel değilse `create({ data: { yeniField } })`
runtime'da "Unknown argument" hatası → 500. Bu 2026-05-11'de yaşandı
(keyboardLevel field eklendi, generate atlandı, /processing-queue POST 500
döndü, iOS createOrder failed).

Adımlar:
1. `git pull` — yeni commit'leri çek
2. `rm -rf dist tsconfig.tsbuildinfo` — **HER İKİSİ DE ZORUNLU**.
   tsconfig'de `incremental: true` var; `.tsbuildinfo` cache state tutuyor.
   Sadece `dist/` silmek yetmez — tsc cache'e güvenip "her şey güncel"
   deyip dist üretmeyebilir → boot fail (`Cannot find module './core/config/env'`).
   Bu 2026-05-11 deploy fail'inin kök sebebiydi.
3. `npm run build` — TypeScript compile (kesilmez)
4. `pm2 reload ecosystem.config.js` — worker'ları zero-downtime restart
5. `sleep 5 && curl /health` — boot smoke test

### ⚠️ Build fail: sunucuda devDependencies (`@types/*`) eksik (2026-06-21 yaşandı)

Sunucudaki `npm run build` (tsc) bir anda yüzlerce TS7016 verdi
("Could not find a declaration file for module 'express'/'ws'/'html-escaper'/
'leo-profanity'") + ardışık TS2339/TS7006. Sebep: prod `node_modules`'ünde
**devDeps kurulu değildi** (`@types/*` devDependency; bir noktada `npm prune
--production`/`--omit=dev` ile budanmış). tsc tip-only hatalarda bile JS emit eder
(noEmitOnError=false) ama exit≠0 → `&&`/`set -e` zinciri pm2 reload'a ULAŞMAZ.
Ve `rm -rf dist` build'den ÖNCE koştuğu için dist riskli kalır.

DURUM güvenliği: çalışan eski pm2 process bellekte serving'de kalır (outage yok);
DB migrate deploy zaten uygulanmış olur (zincir build'den önce).

FIX (en az riskli): **`npm install --include=dev`** (additive — node_modules wipe
YOK, çalışan process'in bellekteki modüllerine dokunmaz; `npm ci` node_modules'ü
siler, lazy-require riski). @types geldiğini doğrula → ANCAK ondan sonra
`rm -rf dist tsconfig.tsbuildinfo && npm run build` (artık exit 0) → `pm2 reload`.
package-lock'u önce yedekle; `npm install` drift yaparsa `git checkout package-lock.json`.

Kalıcı çözüm (sonra): deploy script'i build öncesi devDeps garanti etsin, veya
prod'da budama yapma.

### Worker restart (gerekirse)

API restart bazen `cryptohighway-worker`'ı `waiting` durumda bırakır
(activeMission worker missing). Explicit restart:
```bash
ssh -i ~/.ssh/cryptohighway-server.pem ubuntu@api.cryptohighway.app \
  'pm2 restart cryptohighway-worker'
```

## /health Beklenen Yanıt

```json
{
  "status": "ok",
  "workers": {
    "activeMission": "alive",
    "liquidationWatcher": "alive"
  }
}
```

## Rollback (acil)

```bash
ssh -i ~/.ssh/cryptohighway-server.pem ubuntu@api.cryptohighway.app \
  'cd /home/ubuntu/CryptoHighwayServer && git reset --hard pre-bakim-2026-05-10 && rm -rf dist && npm run build && pm2 reload ecosystem.config.js'
```

## İlgili Memory

- `feedback_deploy_discipline.md` — Mac/SSH terminal ayrımı, build kesilmez, `rm -rf dist` zorunlu, `git add -A` yasak
- `project_launch_env_vars.md` — env var listesi (Apple + Firebase + SMTP + DB)
- `project_liquidation_fix_landed.md` — geçmişte boot circular dep + try/catch fix yaşandı, dikkat

Güncelleme 2026-08-09: PEM ~/Downloads'tan taşındı; kalıcı ev `~/.ssh/cryptohighway-server.pem` (600). Downloads kopyasına güvenme.

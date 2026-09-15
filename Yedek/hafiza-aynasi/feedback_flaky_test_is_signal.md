---
name: feedback-flaky-test-is-signal
description: "Kararsız test ertelenecek gürültü değil, dağılımı ölçülecek sinyaldir — bir kez gerçek bir üretim yarışını sakladı."
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-16T22:07:22.292Z
---

**"Kararsız test" (flaky) bir erteleme gerekçesi DEĞİLDİR. Önce dağılımı ölçülür:
aynı senaryo N kez koşturulur ve NE döndüğü sayılır.** Test kırıldığında "beklenen"
ile "gelen"in ne olduğu, kararsızlığın kendisinden daha önemlidir.

**Why:** `store.item.test.ts`in yarış testi iki tur boyunca *"kararsız, benim işim
değil"* notuyla taşındı. 25 tur ölçüldüğünde teşhis TERSİNE döndü: test kararsız
değildi, **kod yarışlıydı** — aynı 1 birimlik stok için 24/25 turda iki ilan birden
açılıyordu (`market.deployment.service.ts`, kilitsiz oku-hesapla-yaz + `matching.engine`'de
korumasız `decrement` → tek birimden iki teslimat). Test aralıklı olarak DOĞRUYDU.

Gizleyen mekanizma **Prisma bağlantı havuzuydu**: süreçteki İLK eşzamanlı transaction
çifti, havuzda tek bağlantı olduğu için sırayla koşar ve doğru sonucu verir. Bu yüzden
test izole koşuda geçiyor, tam süitte (havuz ısınmışken) kırılıyordu.

**How to apply:**
- Kırmızıyı susturmadan/ertelemeden önce **N kez koştur, dağılımı yazdır.**
- Eşzamanlılık testinde havuzu KASTEN ısıt (`pg_sleep(0.3)::text` ile ÖRTÜŞEN
  transaction; `SELECT 1` işe yaramaz — mikrosaniyede biter, örtüşme olmaz).
- Eşzamanlılığı 2'den 5'e çıkarmak nöbetçiyi %67'den determinist hâle getirir.
- `$transaction` **izolasyon değildir**: READ COMMITTED'da oku-hesapla-yaz write-skew
  üretir; ya `FOR UPDATE` satır kilidi ya koşullu `updateMany` gerekir.
- Mutasyon kanıtında testin **hangi sebeple** kırıldığına bak: kendi kurulum satırın
  patlıyorsa o kanıt GEÇERSİZDİR (bu turda bir kez oldu, iptal edilip yenilendi).

İlgili: [[feedback-no-defer]] · [[feedback-solve-dont-diagnose]]

**2026-08-31 — AÇIK KARARSIZ KALEM: `tests/jobs/subscription-monthly-grant-kismi`.**
Dağılım ölçüldü (aynı commit, aynı kod):

| Koşum | Sonuç |
|---|---|
| kapı #1 (commit öncesi) | **11 kırmızı** (taban) ✅ |
| deploy kapısı | **15 kırmızı** 🔴 — bu süit tabanda yok |
| kapı #2 | **11 kırmızı** ✅ |
| yalnız bu süit | **4/4 yeşil** |

⇒ **2 yeşil / 1 kırmızı — kararsız, deterministik değil.** Ve suçlu o turun
değişikliği olamaz: dokunulan tek şey TME `namingLine` metinleriydi.

**Şüphe (ölçülmedi, yazılıyor):** test `processMonthlySubscriptionGrants`i
çağırıyor ve o cron **paylaşılan test DB'sindeki TÜM uygun abonelikleri**
işliyor. Dosyanın kendi başlığı *"`resetDatabase()` ÇAĞIRMAZ … iddialar
kullanıcıya çapalı, yabancı satır varken de doğru ölçerler"* diyor — kırmızı
koşum bu iddianın **her zaman** doğru olmadığını gösteriyor. Yeni bir test
dosyası eklemek süit sırasını kaydırır; sıra kayınca cron'un gördüğü yabancı
satır kümesi değişir.

⚠ **Kapatılmadı, GİZLENMEDİ.** Doğru iş: kırmızı koşumun GÖVDESİNİ yakalamak
(hangi iddia, hangi sayı) — özet satırı hangi assertion'ın düştüğünü
söylemiyor. Bir sonraki kırmızıda tam çıktı saklanmalı; "flaky" bir teşhis
değil bir ERTELEME olur.

**2026-08-31 · ÇÖZÜLDÜ — VE "KARARSIZ" DEĞİLDİ, DETERMİNİSTİKTİ.**
🪞 Ve yukarıda yazdığım ŞÜPHE **yanlıştı**: *"cron paylaşılan DB'deki tüm
abonelikleri işliyor"* dedim; sebep o değildi. Bayat kaydı bırakmıyorum.

**GERÇEK MEKANİZMA (hedefli koşumla ÜRETİLDİ, beklenmedi):**
`npx jest tests/subscription tests/jobs/subscription-monthly-grant-kismi
--runInBand` → **anında kırmızı**, ve gövde suçluyu adıyla söyledi:

```
Foreign key constraint violated: SubscriptionPlan_roleToAssignId_fkey
  tests/seed/seed.start.ts:70 → prisma.role.deleteMany({ name, id: { not } })
```

Bir süit **aynı ADLA farklı id'li** bir `Role` bırakıyor; `seed()` onu siliyor;
ama `SubscriptionPlan.roleToAssignId` şemada **`onDelete` TAŞIMIYOR** ⇒
varsayılan `Restrict` ⇒ silme patlıyor ⇒ `beforeAll` düşüyor ⇒ o dosyanın
**dört testi birden** kırmızı. **Ve tam 4'tü: 15 − 11 = 4.**
*(`UserRole`/`RolePermission` `onDelete: Cascade` taşıyor — onlar engel değil;
kusur yalnız FK'sı `Restrict` olan tek bağdaydı.)*

**DÜZELTME:** silmeden önce bağ TAŞINIR. ⚠ Ve sıra zorunlu — ilk yazımım
yanlıştı: `Role.name` **@unique**, yani yabancı satır dururken kanonik satır
YARATILAMAZ. Doğru sıra: yabancının adını serbest bırak → kanoniği yarat →
`SubscriptionPlan` bağlarını taşı → yabancıyı sil. Sonuç: 22 süit / 172 test
yeşil (önce 4 kırmızıydı).

**İKİ DERS:**
1. **"Flaky" bir teşhis değil bir ERTELEMEDİR.** Dağılım (yeşil·KIRMIZI·yeşil)
   kararsızlık gibi görünüyordu; hedefli bir koşum onu **deterministik** yaptı.
   Doğru hamle beklemek değil, **kırmızıyı ÜRETMEYE çalışmaktı**.
2. **Özet satırı suçluyu söylemez.** Kapının *"15 > 11"* çıktısı hangi
   iddianın düştüğünü göstermiyordu; cevap ancak GÖVDE okununca geldi.
   Kırmızı bir kapının özetiyle yetinmek, ölçmemekle aynı şey.

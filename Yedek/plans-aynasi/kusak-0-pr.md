# KUŞAK 0 — TASLAK PR GÖVDESİ (2026-08-29)

> **Dal yüklendi:** `worktree-kusak-0` → `origin` (ölçüldü: `rev-list --count
> origin/worktree-kusak-0..HEAD` = **0**, yani yerel kalan commit yok).
>
> **Tek elle adım — `gh` bu makinede kurulu değil.** PR'ı açmak için:
> https://github.com/PCS-CryptoHighway/CryptoHighwayServer/pull/new/worktree-kusak-0
> Başlığı ve gövdeyi aşağıdan kopyala, **"Create draft pull request"** seç.
> (Ya da `brew install gh && gh auth login` sonrası
> `gh pr create --draft --base main --head worktree-kusak-0 --title "…" --body-file ~/.claude/plans/kusak-0-pr.md`
> — o durumda bu üç satırlık başlık bloğunu silmek gerekir.)

---

**Başlık:**

```
KUŞAK 0 — güvenlik + regülasyon + para kapıları (5 kalem, mutasyon-kanıtlı)
```

**Gövde:**

---

Külliyat raporlarının (2026-08-27) **KUŞAK 0** kalemleri. Beşi de kod +
nöbet + lokal doğrulama kanıtı taşıyor; **test yalnız lokal docker DB**,
prod/uzak'a yazma YOK.

| # | Kalem | Commit | Nöbet |
|---|---|---|---|
| 0.2 | **Mock ödeme kapısı FAIL-CLOSED** (08 §K-8) — prod-dışı ortamda mock'a düşmek artık bir KARAR; tanınmayan receipt REDDEDİLİR | `80fbccc` | 25 test · **4 mutasyon** |
| 0.1 | **Abonelik iadesi CLAWBACK** (08 §K-3) — en pahalı üründeki sınırsız tekrarlanabilir gelir kaybı | `a70d111` | 7 test · **4 mutasyon** |
| 0.4 | **Sohbet IDOR** (08 §K-11) — kural GÖNDERİMDE çiviliydi, OKUMADA açıktı | `fffd67c` | 18 test · **7 mutasyon** |
| 0.3 | **Hesap silme + taşınabilirlik** (08 §K-12 · 06 §D25) — silme sözü 22 tabloda karşılıksızdı; GDPR m.20 ucu hiç yoktu | `6345b26` | 15 test · **9 mutasyon** |
| 0.6 | **Sandbox alımı teklif kapısını yakıyordu** (10 §1.6.1) — `starter_099` penceresi en sıcak kohortta ölü doğuyordu | `4a86bea` | 5 test · **3 mutasyon** |

## Üç bulgu, raporun yazmadığı

1. **K-11'in dördüncü yüzü** — rapor üç madde sayıyordu; biri BAYAT çıktı
   (`chat:subscribe` ham `dm:` anahtarını zaten reddediyor), ikisi açıktı ve
   raporun saymadığı bir dördüncüsü vardı: `chat:subscribe` `party:*` için de
   denetimsizdi. Canlı akış, geçmişten AYRI bir yoldur.
2. **K-12'nin nöbeti yalancı yeşildi** — mevcut kapı *"tablo LİSTEDE var mı"*
   diye soruyordu, *"SİLME YOLU listeyi KULLANIYOR mu"* diye değil. Liste
   misafir budama yolunda çiviliydi, gerçek hesap silmede **hiç yoktu**.
3. **§1.6.1'in 1. maddesi bayat** — `Purchase.isTest` ZATEN vardı ve Apple
   adaptörü `Environment.SANDBOX`'ı yazıyordu; açık olan tek şey **kapının o
   alanı okumamasıydı**.

## İki nöbet yalan söyledi — gevşetilmedi, DAHA DOĞRU yapıldı

- **`source-encoding` beni yakaladı:** 403'ün mesajını Türkçe yazmıştım.
  Backend i18n altyapısı yok ⇒ `HttpError` mesajları tek dil. Mesaj EN'e
  döndü, kapıya dokunulmadı.
- **Maskeleme mutasyonu YEŞİL kaldı:** sebep 3 — *test o yola hiç
  ulaşmıyordu*. Fikstürde `SIR_DESENI`ne uyan tek bir dolu alan yoktu, yani
  maskeleme testi hiçbir şey ölçmüyordu. Gerçek bir `DeviceToken.token`
  eklendi ve iddia POZİTİFE çevrildi (*"maskelenmiş bir alan GERÇEKTEN geldi
  mi"*). Şimdi mutasyon kırıyor.

## Kapsam elle yazılmadı

Bu deponun kayıtlı kusuru **elle yazılan listenin sessizce küçülmesi**
(`FKLESS_USER_TABLES` 23 modelden 22'sini tanıyordu). GDPR export kapsamı
her çağrıda **Prisma DMMF'den türer**; nöbet aynı kapsamı **ikinci kez,
şema METNİNDEN** türetip karşılaştırır — tek kaynağa iki kez sormak
doğrulama değildir.

## Bir ikiz BİLEREK düzeltilmedi

`offer-engine`de iki Purchase kapısı var. **A** *"ödedi mi"* sorar → sandbox
sayılmaz. **B** *"bu pakete sahip mi"* sorar → sandbox alımında da teslimat
GERÇEKTEN yapılır, oyuncu içeriğe sahiptir. Sahip olduğu paketi yeniden
satmak bir teklif değil, mükerrer tahsilat davetidir. Gerekçe koda
mühürlendi; bir sonraki denetim *"ikizi de düzelt"* derse cevabı oradadır.

## Kapı

`npx tsc --noEmit` **0** · `npx jest --runInBand` → **2715 test**, belgeli
**11 kırmızı ARTMADI** (`tests/store/` ikilisi). Her mutasyonda `tsc` ayrıca
ölçüldü — **derlenmeyen mutasyon kanıt değildir**.

## Açık, gizlenmiyor

- **§D25'in iOS yarısı bu depoda değil:** istemcinin "Delete Account"
  düğmesi sunucu ucunu hiç çağırmıyor, yalnız Firebase kaydını siliyor.
  Sunucu tarafı artık hazır ve adresi tek: **`DELETE /users/me`**.
- **§1.6.1'in 3. ve 4. maddeleri** (lansman öncesi sandbox temizliği + TF
  hesabıyla canlı doğrulama) **konsol/operasyon işi**, kod değil.
- **[0.5] konsol kalemi bilerek YAPILMADI** — brief'in talimatı.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01GGqXxe9XHRE39AoSqS8oG1

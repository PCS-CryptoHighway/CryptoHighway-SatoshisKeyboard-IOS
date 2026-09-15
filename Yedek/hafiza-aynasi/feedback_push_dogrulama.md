---
name: feedback-push-dogrulama
description: "iOS deposu FEATURE DALINDA — \"git push origin main\" orada no-op'tur ve exit 0 döner; push HEAD ile yapılır ve ölçümle doğrulanır."
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-17T12:28:23.168Z
---

**`git push origin main` iki depoda AYNI ŞEY DEĞİL:**

| Depo | Aktif dal | `push origin main` ne yapar |
|---|---|---|
| `CryptoHighwayServer` | `main` | doğru işi yapar |
| `CryptoHighwayIOS` | **`feat/simulated-framing-compliance`** | 🔴 yerel `main`'i iter = **NO-OP**, ve **exit 0** döner |

Doğrusu — dal adı varsayılmaz:

```bash
git push origin HEAD
# SONRA ÖLÇ (iddia değil):
D=$(git branch --show-current); git fetch -q origin
echo "önde: $(git rev-list --count origin/$D..HEAD)"   # 0 olmalı
```

**Why:** 2026-08-17 oturumunda **22 iOS commit'i tur tur "PUSH OK" raporlandı ve
hiçbiri uzağa gitmedi.** Sebep `&&` zincirinin yanlış şeyi ölçmesiydi:
`git push -q origin main && echo "PUSH OK"` — push *başardı* (itilecek bir şey
yoktu, `Everything up-to-date`), exit 0 döndü, ben "itildi" sandım.

Bu, o oturumda kapatılan defektlerin **birebir aynı sınıfı**: iddia ettiği şeyi
doğrulamayan bir kapı (`restorePurchases` "tamamlandı" derken taramamıştı ·
`showRestoreDone` hata olsa da yanıyordu · `device-deploy.sh`'ın grep'i
"unavailable" içindeki "available"ı yakalıyordu). Kendi ritüelimde aynı kusur
vardı ve **ancak `git rev-list --count` ile ölçtüğümde** ortaya çıktı.

**How to apply:**
- Push'tan sonra `git log --oneline -1 origin/$D` ya da
  `git merge-base --is-ancestor <commit> origin/$D` ile **ölç**. "PUSH OK"
  yazmadan önce sayı görülmüş olmalı.
- iOS'ta `main` **669 commit geride** ve bilinçli öyle — orayı hedeflemek her
  zaman sessiz no-op'tur.
- Aynı disiplin `device-deploy.sh` için de geçerli: çıktının son satırı
  "DEPLOY OK" demiyorsa kapı EKSİKTİR ve rapora öyle yazılır.
- 🔴 **VE KAPININ KENDİSİ YALAN SÖYLEYEBİLİR (2026-08-17, ölçüldü).** Script
  cihaz durumunu `\b(un)?available\b` ile arıyordu; `devicectl` cihazı
  **`connected`** diye bildiriyor → regex boş → kapı *"görünmüyor"* deyip
  **gerçekten bağlı cihazı REDDEDİYORDU**. Bir turun tamamı "telefon
  erişilemez / fiziksel engel" diye raporlandı; telefon oradaydı. Düzeltildi:
  bilinen-kötü hızlı red · bilinen-iyi geç · **tanınmayan kelime UYAR ve DEVAM**
  (hükmü kuruluma bırak). Durum sözlüğü Apple'ın elinde ve GENİŞLİYOR — beyaz
  listeye çivilenen kapı, sözlük büyüdüğünde tüm işi durdurur.
- "Cihaz erişilemez" demeden önce `xcrun devicectl list devices | grep <UDID>`
  çıktısına **kendi gözünle** bak; script'in yorumuna güvenme.
- Genel kural: **bir kapının exit kodu, kapının iddiasını doğrulamıyorsa o kapı
  yoktur.** [[feedback-ham-sayi-yaniltir]] ile aynı kök.
- 🔴 **VE BU KUSURU BEN DE YAZDIM (2026-08-17, aynı oturumda).** Yeni bir
  katalog nöbeti iddiasını **canlı DB'ye** soruyordu ve
  `if (aktif.length === 0) return;` ile boş kataloğa sessizce izin veriyordu.
  Yerel test DB'sinde aktif ürün 0 olduğu için test **her zaman** geçiyordu:
  korumaya çalıştığı satırı haritadan **sildim** ve 3/3 yeşil kaldı.
  **Yeşil test, çalışan test demek değildir.** Yakalanmasının tek sebebi
  *"doğru sebeple mi geçti?"* diye sormak oldu.
  **Uygulama:** yeni bir test/kapı yazınca (a) korunan şeyi BOZ ve testin
  kırıldığını gör — mutasyon kanıtı bir tören değil, kapının VAR olduğunun
  tek kanıtı; (b) iddiayı ortamdan bağımsız bir kaynağa (repo dosyası) sor,
  ortama bağlı kontrol ikincil olsun ve **atladığını SÖYLESİN** — sessiz
  `return` bir kapıyı görünmez şekilde öldürür.
- 🔴 **"N KATMANLI KORUMA" DEMEK İÇİN N KATMANI KIRMAK GEREKİR** (2026-08-17).
  P1X invariantına üç katman yazdım (derleme tipi · çalışma-zamanı reddi ·
  test). Mutasyonla ölçtüm: çalışma-zamanı reddini **tamamen sildim** ve süit
  **33/33 yeşil** kaldı → o katman bir **iddiaydı**. Sebep yapısaldı: kapı
  modül-özel + async + DB'ye bağlı bir fonksiyonun içinde **gömülü bir `if`**
  olduğu için test edilemiyordu. Çözüm: kapıyı **adlandır ve dışa aç**
  (`refuseP1xGrant`), sonra mutasyonla kır. **Kırılmayan katman yoktur.**
- 🔴 **`tsc --noEmit` TEST DOSYALARINI TARAMIYOR** (aynı gün **iki kez**
  yaşandı). Test tip hatası taşıyınca `tsc` **TEMİZ** der, `ts-jest`
  derleyemez ve jest **`Tests: 0 total`** basar — nöbet **hiç koşmaz** ve
  kırmızı bile **görünmez**, yokluk sessizdir. **Uygulama:** yeni test
  yazınca `Tests: N total` satırını **gözünle gör**; `0` ise "geçti" değil
  **"test yok"** demektir. Kapsam kaybının en sessiz biçimi budur.

İlgili: [[feedback-deploy-discipline]] · [[feedback-done-list-reporting]] ·
[[feedback-ham-sayi-yaniltir]]

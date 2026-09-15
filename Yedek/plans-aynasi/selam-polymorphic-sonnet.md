# 4 PARMAK VURUYORSUN, HAKEM 1 SAYIYOR — sebebi bulundu, onarımı hazır

---

## Sorun ne

Omegatsu fazında 4 parmağınla aynı anda vuruyorsun. Sunucu (hakem) yalnız
**1 tanesini** sayıyor. Diğer 3'ü gecikmiyor, kaybolmuyor — **çöpe atılıyor.**
Sana da hiçbir şey söylenmiyor.

Senin cümlen: *"4 defa tıkladığım halde 1 defa saymış gibi."* Birebir bu.

---

## Neden oluyor

Düşün: 4 oyuncu aynı skor tahtasına **tam aynı anda** yazmaya çalışıyor.
Hakemin kural kitabında şu yazıyor: *"İkisi aynı anda yazarsa, ikincisi
bekler ve tekrar dener."* Doğru kural.

Ama kural kitabı **eski tahta** için yazılmış. Yeni tahta "aynı anda yazıldı"
uyarısını **başka bir kelimeyle** veriyor. Hakem o kelimeyi hiç öğrenmemiş.
Uyarıyı tanımayınca "tekrar dene" demiyor — **vuruşu çöpe atıyor.**

Bu kural kitabı 5 aydır böyle. Tahta ise sunucu kurulduğu günden beri yeni.
Yani kural **doğduğu gün** yanlıştı, kimse fark etmedi. Bir keresinde başka
bir dosyada biri fark edip *"bu kelime tanınmıyor"* diye not düşmüş — ama
asıl vuruşları sayan yere taşımamış.

---

## Nasıl emin oldum — yedi deney

| # | Ne yaptım | Ne çıktı |
|---|---|---|
| 1 | Tahtayı tek başına test ettim: iki kişi aynı anda yazsın | İkincisi tam beklediğim **"yeni kelimeyi"** verdi. Canlı sunucudaki uyarıyla harfi harfine aynı |
| 2 | Oyunun **gerçek hakem kodunu** bu Mac'te çalıştırdım, 4 parmak aynı anda | **1 sayıldı, 3 çöp.** 20 parmak → **2 sayıldı, 18 çöp** |
| 3 | "Aynı anda" ne kadar aynı anda olmalı? | Vuruşlar arası **0 ms → %57–73 çöp.** Çeyrek milisaniye ara → %5–10. 5 ms ara → 0. Yani tam olarak "4 parmak birden" senaryosu |
| 4 | Hakemin kitabına 3 satır ekledim (yeni kelimeyi öğrettim), aynı test | **4'ü de sayıldı.** 20 parmak → **20'si de.** Combo doğru arttı |
| 5 | Onarımın yan etkisi var mı? Sonsuz döngü, sunucu yavaşlaması? | Yok. 20 eşzamanlı vuruş 18 milisaniyede bitti. Artık deneme sayısı en fazla 3 |
| 6 | Canlı sunucu, son 24 saat | **493 vuruş** bu şekilde çöpe gitmiş. Hepsi tek oyuncudan (Emreaydn) — attığı her 10 vuruştan **1'i**, hızlı anlarda **3'te 1'i**. Sunucu bu yüzden çökmemiş, yeniden başlamamış — sadece sessizce atıyor |
| 7 | Senin kendi izin | 31 Ağustos'taki son fazın: 3,7 saniyede **16 vuruş sayılmış, en yüksek hız 6/sn.** Senin rekorun **35/sn.** Bu fark bu mekanizmaya uyuyor |

Ayrıca elendi (ölçtüm, hepsi temiz): anti-cheat seni **hiç** işaretlememiş ·
Onegetsu'nun P1X bedeli **hiç** reddetmemiş · tuş boyutu **alakasız** (fazda
tüm ekran aktif) · sunucu **yavaş değil** (bir vuruşu 5 milisaniyede işliyor).

---

## Kanıtlayamadığım tek şey

**Bunun sana olduğu.** 31 Ağustos'taki oturumunun kayıtları silinmiş — sunucu
kayıtları sadece **bir gün** tutuyor. Başka bir oyuncuda olduğunu ve bu Mac'te
aynısını yaratabildiğimi kanıtladım. **Sende** kanıtlamak için 30 saniye
gerekiyor: sen bir boss fazında **4 parmakla bir kez** vurursun, ben aynı anda
canlı sunucuyu izlerim, kaç tanesinin çöpe gittiğini görürüz. Bir kez denedim,
o 2 dakikada kimse vurmadı — istediğin an tekrar açarım.

---

## Onarım — ne değişiyor, ne değişmiyor

**Değişen:** hakemin kural kitabına **3 satır**. *"Yeni kelimeyi gördüğünde
vuruşu çöpe atma, tekrar dene."* Aynı düzeltme, aynı kitaptan kopyalanmış
**ikiz** bir yere daha (combo'nun boşta erimesini yöneten sayaç — aynı
kusuru taşıyor ama boşta çakışma olmadığı için henüz zarar vermemiş).

**Değişmeyen — LFA kuralları DONUK:** combo hesabı, drop oranları, tier'lar,
sıralama formülü, quantum, pasif — **hiçbirine dokunulmuyor.** Deney 4 bunu
gösterdi: combo 4 vuruşta 4, 20 vuruşta 20 arttı, tam olması gerektiği gibi.

**Anti-cheat:** zayıflamıyor, aksine biraz keskinleşiyor — tekrar denenen
vuruş bir-iki milisaniye geç damgalanır, bu insan eline daha çok benzer.

---

## Senden ne istiyorum

**Bu 3 satırlık onarımı yapıp test edip canlı sunucuya göndermek için onay.**

Sıra:
1. 3 satırı yaz, ikizini de.
2. Nöbetçi test yaz: "4 parmak aynı anda → 4'ü de sayılır." Bugünkü kodda bu
   test **kırmızı** yanmalı (kusurun kanıtı), onarımdan sonra **yeşil**.
   Sonra onarımı bilerek 3 farklı şekilde bozup testin her seferinde
   kırmızıya döndüğünü gör (test gerçekten koruyor mu?).
3. Mevcut 79 LFA testi yeşil kalmalı (şu an 79/79). Değiştirdiğim satırları
   hiçbir mevcut test kontrol etmiyor — ölçtüm, kırılacak bir şey yok.
4. Canlı sunucuya gönder. Sonra iki sayacı izle: bugün 493 olan "çöpe atıldı"
   sayacı **sıfıra** inmeli.
5. Sen 4 parmakla 5 kez vur → sunucuda **20 vuruş** görünmeli (bugün ~5–8).

**İnceleme kuyruğu (build 272) bu işten etkilenmiyor** — o karar mühürlü,
"IN REVIEW'da kalsın" demiştin, dokunmuyorum. Bu onarım bir sonraki
güncellemeye girer.

---

## Bu kapandıktan sonra sırada ne var

Bu turda bulduğum ama **bu onarıma karıştırmadığım** şeyler (her seferinde tek
şey değiştir kuralı):

| # | Ne | Neden bekliyor |
|---|---|---|
| 1 | **APS'ni oynarken göremiyorsun** — ekranda canlı APS göstergesi yok, sadece faz bitince | Görsel kalem; önce vuruşlar sayılsın |
| 2 | **Sıralama sadece boss fazındaki 3,7 saniyeye bakıyor** — faz dışı çiğ vuruşun sıralamaya girmiyor. Bu bilerek böyle tasarlanmış ama oyuncuya hiç söylenmiyor | 🔒 Sıralama kuralı DONUK — değiştirmek senin kararın, tahta sıfırlaması gerektirir |
| 3 | **Onegetsu'nun kendi sesi/titreşimi yok** — Normal'la birebir aynı hissediyor, ayırt edemiyorsun. Ve sağ üçte-bir bölgesi görünmez — 853 faz vuruşunun **sıfırı** Onegetsu, kimse bölgeyi bilmiyor | Görsel/ses kalemi |
| 4 | Vuruşun zamanı telefondan değil sunucudan alınıyor (telefon doğru zamanı gönderiyor, sunucu atıyor) | Etkisi küçük (5 ms); bu onarımdan sonra ölçülür |
| 5 | Combo sayısı 286 milyar — bir gün taşıp ekranda sessizce **0** görünecek | Çarpan senin kararın (sınırsız), sadece ekran tarafı korunur |
| 6 | Sunucu kayıtları bir gün tutuyor — bu kusurun senin izini sildi | Kayıt süresi uzatılmalı |

---

## Kodcu notu — uygulayacak oturum için (oyuncunun okuması gerekmez)

```
Dosya: kusak-0/src/features/lfa/lfa.redis.ts  (processBiologicalInput retry döngüsü)
  +  import { WatchError } from "redis";
  ~  catch: if (e.message === "RETRY")  →  if (e instanceof WatchError || e.message === "RETRY")
  −  if (results === null) throw new Error("RETRY")  (ulaşılmaz dal, redis v5 null dönmez — sökülür)
İkiz: kusak-0/src/workers/lfa-decay.worker.ts catch — aynı 1 satır.
Fire worker: dokunulmaz (kusur bilinip bırakılmış, tick kendini onarıyor).
Test: tests/lfa/watch-error-retry.test.ts — metin nöbeti (repo kalıbı kodu_ayikla)
  + davranış nöbeti (duplicate() sahte istemci, exec 1. çağrıda WatchError, 2.'de []).
  Mutasyon ×3: instanceof silinir / continue→throw / maxRetries=1.
Taban: npx jest tests/lfa → 79/79. Tam süit 11 kırmızı (DOKUNULMAZ #9) artmaz.
Kanıt: kütüphane @redis/client index.js:759 throw WatchError; prod 493 Action Dropped
  = 493 Race Condition Tx Error, 0 reconnect, 0 twin, 0 unhandledRejection, 64h uptime.
Prod doğrulama: grep -c "Race Condition Tx Error" ve "watched keys" → 0.
Dal: asc-gonderim-kapisi (worktree kusak-0) → main ff → deploy.sh. iOS değişmiyor.
DURUM.md SONRAKİ ADIM #1 (ağırlık: SESSİZ KAYIP) + TAMAMLANANLAR aynı turda.
THE_NEW_READER.md ders: kütüphane semantiği ≠ kodun varsayımı; ikizde bulunan
  gerçek sıcak yola taşınmadı; iddia koşturulmadan plana girmez.
```

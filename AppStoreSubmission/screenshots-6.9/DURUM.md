# Ekran Görüntüsü Seti — DURUM (2026-08-12/13)

Cihaz: **iPhone 17 Pro Max simülatör (6.9")** · Debug · İngilizce UI ·
durum çubuğu 09:41 sabit · onboarding/disclaimer/coachmark tohumlanmış.
Caption'lar ve zorunlu checklist: `../screenshot-captions.md`.

| # | Kare | Durum | Not |
|---|---|---|---|
| 1 | LFA | ✅ **HAZIR** | İ-01 kalıcı etiketleri kadrajda (`ULTI/BURN COMBO` · `TAP/ATTACK` · `ONE/1M P1X`). Gerçek-para iması yok. |
| 2 | Terminal | ✅ **HAZIR** | **SIMULATED çipi kadrajda** + gerçek fiyat yüklü: *"1 Fudō Ember = 40,000.00 Gold · sim"*. İlk denemede fiyat "= 0 Gold" gelmişti (veri yüklenmemişti) — piyasa verisi oturana kadar beklenerek çözüldü. |
| 3 | P1X kuralı | ✅ **HAZIR** — yüzey DEĞİŞTİ | Omegatsu töreni yerine **`CurrencyPrimerSheet`**. Gerekçe aşağıda; kare caption'ı birebir taşıyor: *"Two currencies. One rule. / **P1X — NEVER SOLD** / GOLD — BOUGHT OR WON"* + bugün eklenen iki dürüst kapı. |
| 4 | Quantum Forge | ✅ **HAZIR** | "How it works" + "Full path cost" kadrajda — caption'ın *"olasılık baştan açık"* iddiasını taşıyor. |
| 5 | Lider tablosu | ✅ **HAZIR** (2026-08-14) | `05-leaderboard.png`. Karar SKILL çerçevesinde kapandı — The Reader: *"skill karar verecek, bana sorma."* Günün Daily tablosu sorunu kendiliğinden çözdü: 2 satır — 1. sıra The Reader'ın KENDİ hesabı (YOU çipi), 2. sıra yalnız nick (`elnurkarimov`). **Kadrajda üçüncü kişinin gerçek ad-soyadı YOK** ve asıl cümle (*"This board cannot be bought."*) merkezde. Eski kaygının kaynağı all-time tablosuydu (4. sırada gerçek ad-soyad); Daily kompozisyonu skill önerisi (2)'nin fiilî karşılığı. |
| 6 | Kurucu töreni | ✅ **HAZIR** (2026-08-14) | `06-founder.png` — LFA dōjō zemininde (törenin GERÇEK ilk-oturum sahnesi), taze hesap `Systemize` ile: combo kirliliği yok, tam kadraj *THE FIRST TEN THOUSAND / FOUNDER / 3,000 GOLD · KEYBOARD · TWO MASTERS*. Reçete aşağıda; `-KANIT` dosyası tarihçe olarak duruyor. |

---

## Bu turda ÖĞRENİLENLER (tahmin değil, ölçüm)

### Otomatik-tören kuyruğu çekimin asıl engeli
Her hesabın bir auto-present kuyruğu var. Sabit gecikmeli probe her seferinde
**meşgul slota** bastı; altı denemede altı farklı tören kadraja girdi:
Repetition Master · 14-DAY WATCH · SET COMPLETE · Daily Return · Highway Pass
Tier 4 · Dōjō kartı. Kurucu pop'u hiç sıra bulamadı.

**Çözüm gecikmeyi büyütmek değildi** — uygulamanın kendi disiplinini kullanmak:
`presentEarlySupporterPop` zaten `quietForAutoPresent` bekler ve sakin değilse
bayrağı yakmadan yeniden dener. İki probe (`founder`, `omegatsu`) aynı desene
çevrildi (40 deneme × 0,75 sn = 30 sn tavan, sonsuz döngü yok). Terminal'de
çalıştı: `06-founder-KANIT.png`.

### Denenip GERİ ALINAN karar (kayda geçer)
Kurucu probe'u önce LFA sekmesine alındı — gerekçe sağlamdı (tören gerçekte
ilk oturumda LFA'da basılır). **Ters teptı:** LFA odasındaki dōjō mantra
kartı ekranda kalıcı ve `quietForAutoPresent` hiç `true` olmuyor → probe
30 sn tavanına dayanıp vazgeçiyor. Terminal'de kuyruk boşalıyor.
**Ölçüm kazandı, gerekçe kaybetti.**

### ⚠️ YANLIŞ ALARM — kendi bulgumu geri alıyorum
Çekimde hesap **TETSU** kuşanırken tören **"STILL HAND"** (BUSHIDO seti) dedi.
Bunu "5/5 töreni kuşanmadan değil sahiplikten tetikleniyor → yalan" diye
not etmiştim (planın F4.2 maddesi de öyle diyor).

**İddia YANLIŞ ve kod bunu zaten çürütmüş.** `SetCompletionHost.swift:90-108`
mühürlü bir REJECTED-BY-DESIGN bloğu taşıyor: sunucu da unvanı **sahiplikle**
veriyor (`leaderboard.service.ts:497-501` → `set.codes.every(c => owned.has(c))`,
kendi yorumu *"iOS IdentitySet.isComplete aynası"*). Yani törenin cümlesi
(*"Title earned — it will stand on your profile"*) **doğrudur**: 5 parçayı
toplayan oyuncunun unvanı sıralamada gerçekten görünür.

İki eksen ayrıdır: **TOPLAMA** (sahiplik) → unvan + tören ·
**KUŞANMA** (equip) → atmosfer, accent, worn yüzeyleri.

Dosyanın kendi uyarısı birebir şunu diyor: *"Bir sonraki denetim bunu yeniden
'bug' olarak açarsa: REJECTED, kanıt yukarıda."* — ben tam olarak o denetim
oldum. **Planın F4.2 satırı bayat; kod kazanır.**

### İ-07 DOĞRULANDI
Kurucu töreni artık verdiğini söylüyor: **"3,000 GOLD · KEYBOARD · TWO MASTERS"**
(eskiden "BASIC — YOURS FOR LIFE" = grant'ın 1/5'i). Kare kanıtı dosyada.

### "AtackMaster" düzeltmesi görsel olarak doğrulandı
Terminal karesinde artık **"Attack Master"** yazıyor (prod DB düzeltildi).

---

## #3 — ÇÖZÜLDÜ, ama yüzey değişerek

Omegatsu töreni bu kare için doğru seçim DEĞİLMİŞ: sentetik sonuç kendi
achievement'ını tetikliyor ve slotu kendine kapatıyor (üç denemede üç
farklı kutlama kadraja girdi). Kovalamak yerine mesajın **tasarlanmış**
yüzeyine geçildi.

`CurrencyPrimerSheet` tam bu cümle için var ve tören çekişmesi yok:
> **Two currencies. One rule.**
> **P1X — NEVER SOLD** · *"Earned in play — by focusing, by showing up.
> Never sold. No exceptions."*
> **GOLD — BOUGHT OR WON** · *"Bought or won. Spent on forging, packs
> and the market."*
> `[Earn P1X in LFA]` `[Get Gold]`

İki kapı bu turda eklendi (E-04): primer eskiden çıkmazdı, tek çıkışı
`xmark`ti. Yani kare hem caption'ı taşıyor hem bugünkü işi gösteriyor.

<details><summary>Eski teşhis (arşiv)</summary>
Probe doğru ve sekme geçişi çalışıyor. Engel yukarıdaki kuyruk: sentetik
Omegatsu sonucu `onChange` zincirini de koşturuyor (`MantraVault` sayacı +
achievement recompute) ve **kendi tetiklediği kutlama** slotu alıyor.
Sonraki tur: achievement borcu olmayan taze hesap.
**Alternatif yüzey:** `CurrencyPrimerSheet` — *"İki para. Tek kural."*
tam bu mesaj için tasarlanmış ve tören çekişmesi yok.

</details>

## #5 — ✅ KAPANDI (üst tabloya bak; aşağısı arşiv — karar skill çerçevesinde verildi, Daily kompozisyonu sorunu bitirdi)

**Denendi ve ölçüldü:** market modülü tablosu (`-uiProbe leaderboard2`)
gerçekten isim içermiyor — ama **"This board cannot be bought" başlığını
da taşımıyor**; o cümle yalnız LFA tablosunda yaşıyor. Yani isimsiz
alternatif karenin ANLAMINI kaybediyor.
Dosya yine de saklandı: `05-board-ALTERNATIF-isimsiz.png` (aynı zamanda
E-01 boş-durum şablonunun çalıştığının kanıtı — glif → başlık → sebep →
ilerleten buton).

**The Reader'ın notu (2026-08-13):** *"isim değil nickleri var."*
Kısmen doğru — 4 satırın 2'si yalnız nick (`reader`, `elnurkarimov`).
Ama uygulama, kullanıcı ad-soyadını girmişse **onu** kalın basıyor:
1. satır **Yusuf İslam Ay…** (`decision`), 4. satır **MEHMET BİLİR**
(`mmt`). Yani kadrajda bir üçüncü kişinin gerçek ad-soyadı var.

Karar bekleyen tek şey bu: yayınlansın mı.
Kare içerik olarak setin en güçlüsü:

> 🏆 HALL OF FAME
> **This board cannot be bought.**
> Rank is raw taps inside the 3.7 s phase. Items, VIP and
> subscriptions move nothing here.

**Ama kadrajda gerçek kullanıcı adları + bir gerçek ad-soyad var.** Asistan
üçüncü kişilerin adlarını herkese açık bir mağaza sayfasına onaysız koymaz.
Üç çıkış: (1) çekim için bot/test board'u · (2) yalnız 1. sıra kadrajda
kalacak kompozisyon · (3) The Reader'ın açık izni.
**Öneri: (2)** — hem sorunu bitirir hem "This board cannot be bought"
cümlesini merkeze alır.

## #6 — ✅ KAPANDI (2026-08-14). Çekim reçetesi (tekrarlanabilir):
1. `-uiProbe foundernow` (DEBUG rotası): sekmeyi GECİKMELİ üç set'le
   `.streak`e alır (iniş mantığı erken set'i eziyor — ölçüldü), payload'ı
   `MainTabView.postFounderRealizePop()` ile basar — oyuncunun gördüğüyle
   bit-birebir (tek kaynak).
2. Taze hesap ŞART: kalabalık hesapta 175M'lik combo rakamı pop başlığının
   üstüne biniyor. `Systemize` + `-fbCustomToken` (mint-sim-token.sh deseni).
3. `-noPushPrompt` + bildirim-izin diyaloğu SpringBoard kalıntısıysa
   `launchctl kickstart -k system/com.apple.SpringBoard`.
4. Pop ömrü 1,4 sn — sabit bekleme kırılgan; 0,4 sn aralıklı 20+ karelik
   tarama at, spring'in oturduğu kareyi seç (dosya boyutu sıçraması flash
   anını ele verir).
5. Cold start token'lı girişte 10-16 sn oynuyor — pencereyi geniş tut.

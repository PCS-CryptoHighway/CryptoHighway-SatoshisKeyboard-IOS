---
name: feedback-yokluk-iddiasi
description: "YOK" demek "VAR" demekten pahalıdır — yokluk iddiası, arama yönteminin kendisinin kanıtını ister; grep sayısı ve tahmin edilen dizin ikisi de yalancıdır
metadata:
  type: feedback
---

Bir şeyin **VAR** olduğunu kanıtlamak için bir isabet yeter. **YOK** olduğunu
kanıtlamak için *aradığın yerin ve yöntemin doğru olduğunu* ayrıca kanıtlaman
gerekir. Bu ikisi aynı maliyette değildir ve karıştırıldığında bitmiş iş
yeniden kovalanır ya da açık kusur kapalı sanılır.

**Why:** Tek oturumda **beş kez** yanılttı ve her seferinde şekli farklıydı:

1. **Yanlış dizin.** `NotificationsSettingsView` "yok" sanıldı — `ProfileSubViews/`e
   bakılmıştı, dosya `Components/Settings/` altındaydı (15 Toggle'la canlı).
2. **Yanlış dosya.** `/how` ve `/honest` route'ları "yok" raporlandı — `landing.route.ts`
   okunmuştu (1 route), gerçek yer `site.route.ts`ti (5 route). İkisi de HTTP 200'dü.
3. **Yanlış kök.** Touch-map'in 19 çapası "kayıp" sayıldı — yalnız iOS kökünde
   arandı, çoğu **sunucu** dosyasıydı. Gerçek kayıp: 1.
4. **Yanlış yazım biçimi.** *"Bu literaller çevrilmiyor, grep 1 isabet"* — SwiftUI'da
   string literali **örtük olarak** `LocalizedStringKey`e döner; grep yalnız AÇIK
   yazımı görür. Çeviri aylardır çalışıyordu; "düzeltme" çalışanı sökecekti.
5. **Yorum, kodu taklit etti.** Bir gerekçe yorumunun içindeki
   `app.use(authenticator)` metni, sınırı HAM METİNDE arayan bir guard'ı
   47 satır kaydırdı — silinmiş bir çağrı canlı sayıldı.
   ⚠ Ve bu şeklin **yanlış teşhis edilmesi** altıncı şekli oldu: aynı gün bir
   dil sayacındaki (+1) artış da "yorum kod sanıldı" diye açıklandı. Ölçülünce
   **0 çıktı** — gerçek sebep başkaydı (bir mandalın mutasyon testi sırasında
   sahte kilitlenmesi). *Tanıdık bir kusur şekli, en kolay uydurulan teşhistir.*


7. **Önek tuzağı.** `indexOf('model Purchase')` şemadaki **`model
   PurchaseArchive`**'ı buldu — aynı önek. Bir alan YANLIŞ modele yazıldı,
   Prisma client onu görmedi, satın alma yolu **500** verdi ve süit 11 → 28
   kırmızıya çıktı. Aynı tuzağa aynı turda **iki kez** düşüldü (alanı
   eklerken ve alanı çiviyen nöbeti yazarken). Çapa tekilleştirilmeli:
   `model Purchase {` — sınırlayıcıyı da içeren desen.

8. 🔴 **YANLIŞ ÇALIŞMA DİZİNİ — ve bu şekil EN PAHALISI oldu (2026-09-07).**
   `ls scripts/`, `find . -name "asc-*"`, `log --diff-filter=D` — ÜÇÜ de
   "yok" dedi. Üçü de **iOS deposundayken** koşuldu; sunucu worktree'sinde
   olduğumu sanıyordum (`cd` bir önceki çağrıdan kalmıştı). iOS'un da bir
   `scripts/` klasörü ve içinde TEK bir `asc-*` dosyası var — yani çıktı
   **makul göründü**. Sunucuda 26 tane vardı.
   Sonuç: yokluk hükmünü yazdım, commit ettim ve `asc-metadata-drift.ts` +
   `.test.ts` dosyalarının **ÜZERİNE YAZDIM**. Asıl test **36 test**
   taşıyordu, benimki 11 — ve asıl olan daha iyiydi (`parseSpec` yarım nesne
   yerine THROW eder; "spec okunamadı" ile "spec boş" KASTEN ayrı iki hata).
   ⚠ Yıkımın izi bir SAYIDAYDI: süit **3306 → 3281** düştü, tam **−25 =
   36 − 11**. Sayıyı gördüm, "kararsızlık" sandım, üç koşu daha yaptım.
   **Beklenmedik bir sayı önce KENDİ değişikliğine sorulur.**
   ⇒ MEKANİZMA: `tools/plan/var_mi.py <ad>` — **altı** kökü MUTLAK yoldan
   tarar, `cd` durumundan bağımsızdır, bulduğu kökü basar. "Yok" demeden
   önce o koşulur; göreli `find .` bir yokluk kanıtı DEĞİLDİR.

9. 🔴 **KÖK KÜMESİNİN KENDİSİ EKSİKTİ — ve yanlış cevap KANIT ROZETİYLE
   geldi (2026-09-09).** İndeksin 22 faz kaynağını aradım; kapsamı **üç kez**
   genişletmem gerekti: yalnız `~/.claude/plans` → **12 "YOK"**; + iki depo
   → 4; + `gorsel`/`anatomi`/`Raporlari` kökleri → **0. Hepsi vardı.**
   İlk turda dursaydım *"186 alt-faz sahipsiz kaynağa bağlı"* diye
   yazacaktım — dört fazın tamamını yanlışlıkla çürük ilan eden bir manşet.
   ⚠ Daha ağırı: bu hatayı önlemek için yazılmış `var_mi.py` **aynı körlüğü
   taşıyordu** (4 kök; `~/.claude/plans` ve `CryptoHighwayRaporlari` YOK) ve
   var olan bir belge için *"HİÇBİR KÖKTE YOK — bu bir YOKLUK İDDİASIDIR ve
   artık KAPSAM kanıtı taşıyor (4 kök…)"* dedi. **Yanlış cevap, kanıt
   rozetiyle** — sessiz bir "yok"tan tehlikelidir, çünkü sorgulanmaz.
   Üstelik liste 6'ya çıkınca üç mesaj hâlâ "4 kök" diyordu; kapsam sayısı
   artık `len(KOKLER)`ten TÜRÜYOR, elle yazılmıyor.
   ⇒ MEKANİZMA: `tools/plan/kaynak_haritasi_kapisi.py` +
   `fazlar/KAYNAK-HARITASI.md` — her kaynağın diskteki yeri YAZILI; belge
   taşınırsa kapı kırmızı yanar.

🔴 **VE BİR KURAL: KÖK KAYBI, BELGE KAYBI DEĞİLDİR.** Yeni kapının
mutasyonunda bir arama kökünü söktüm; kapı *"8 belge çözülemedi"* dedi.
Yanlış cümle: belgeler yerinde, **kapsam** koptu. O mesajla operatör belge
aramaya çıkar, oysa tamir edilecek şey köktür. Bir yokluk raporu önce
**kendi kapsamının sağlamlığını** sınamalı ve iki arızayı AYRI adlandırmalı
(`KAPSAM KOPTU` ≠ `belge yok`).

**How to apply:** "X yok" cümlesini yazmadan önce üçünü de yap:

- **KAPSAMI KANITLA.** Tahmin edilen dizin değil, ilgili **kökün tamamı** taranır
  (`find <kök> -name ...`), ve iki repo varsa **ikisi de**. Kapsamı raporda yaz:
  *"iOS+sunucu ağacında 0 isabet"* ≠ *"baktığım klasörde 0 isabet"*.
- **YÖNTEMİ KANITLA.** Aradığın desen, aradığın şeyin **tek** yazımı mı? Örtük
  dönüşümler, parametre yoluyla taşınan değerler, farklı adlandırmalar (`push*`
  vs `route`, `topic*` vs `allowedTopics`) grep'in kör noktasıdır. Şüphedeysen
  **dedektörünü bir mutasyonla sına**: kusuru kasten üret, grep'in gördüğünü
  doğrula.
- **SAYIYI SINIFLANDIR.** Ham isabet sayısı kanıt değildir; her isabet
  *kod mu / yorum mu / test mi / hukuki metin mi* diye ayrılır. Bu oturumda
  "10 isabet"in **10'u yorum**, "14 isabet"in **14'ü hukuki metin** çıktı.

Ve raporlarken **ölçülemedi** ile **yok** ayrı yazılır. `[ARAŞTIRILMADI]`
dürüsttür; "yok" ise bir iddiadır ve yukarıdaki üç kanıtı taşımak zorundadır.

İlgili: [[feedback-ham-sayi-yaniltir]] · [[feedback-vakum-basari]] ·
[[feedback-satir-referansi-curur]] · [[feedback-var-olmak-anlamli-degil]]

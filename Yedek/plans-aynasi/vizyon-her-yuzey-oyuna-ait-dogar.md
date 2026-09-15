# VİZYON — HER YÜZEY OYUNA AİT DOĞAR

> **Reader (2026-09-15):** *"footing yazıyor gri background, bunun gibi bir
> sürü saçma sapan renk uyumsuzluğu var … tipi authentic değil, bizim
> tasarımdan kopuk bambaşka bir şey gibi duruyor."* — ve hemen ardından:
> *"verdiğim örneği bir AÇI olarak gör, istediğim tek şey olarak değil.
> **Senden devasa bir vizyon istiyorum aslında bu açıyı verirken.**"*

> **OKUMA YASASI** (`continue-nifty-pnueli.md`, Reader'ın 7 Ağu düzeltmesi):
> *"verdiği her detay bir ÖRNEKTİR, kapsamın kendisi değil … bu sınıftaki
> yaklaşımı OYUNUN HER YERİNE uygularım. Kapsam parça değil TOPOLOJİDİR.
> 'Every single pixel' mecaz değil ölçüdür. **Bir promptu dar yorumlayıp
> geçiştirmek bu planın ihlalidir.**"*

🔴 **Ben o ihlali üst üste yaptım.** Her turda işaret edilen TEK yüzeyi
düzelttim: equip slotu, ekipman kartı, footing butonu. Doğru okuma bu
değildi. Bu belge açıyı SINIFA, sınıfı TOPOLOJİYE çevirir.

---

## 1 · TEŞHİS — bir yüzey bugün YABANCI DOĞUYOR

Ölçüm (2026-09-15, tarama; yorum değil):

| eksen | bulgu |
|---|---|
| **KAP** | 679 kap çizimi · **141 AYRI kart malzemesi** · kanonik kabuk 175 yüzeyin 15'inde (**%9**) |
| **HAREKET** | 518 hareket çağrısının **383'ü (%74)** hareket sistemini atlıyor · **41 ayrı süre** · çok-vuruşlu tören: **1** (bu oturumda doğdu, önce 0) |
| **TUŞ** | 483 butonun **22'si** hiçbir üslup taşımıyor → parmakta iOS'un sesi |
| **RENK** | kademe rengi kart başına **5 yüzeye** basılıyordu; ekranın %19'u kırmızıydı (şimdi %14,5, hepsi çerçeveden) |
| **SONUÇ** | "loadout" diyen sayfa, kuşanımın koşuya ne yaptığını **hiç söylemiyordu** |
| **YAMA** | 160 yüzey kendi kabını kuruyor · **81**'inde hiç hareket yok · **22**'si hareketsiz + efektsiz + sessiz |

### Ve teşhisin kalbi: **kanonun kendisi azınlıktı**

FOOTING kartı yabancı görünüyordu ama **suçu yoktu** — kanonu KULLANAN 15
yüzeyden biriydi. Yabancı olan kanonun VARSAYILANIYDI:

```
cardStyle varsayılanı   .colorSurfaceDark          OPAK gri    14 kullanım
oyunun fiilî kartı      .colorBlack.opacity(0.2)   ŞEFFAF      28 kullanım
```

Sefer · Hunt · DayLedger · KeyNetwork · Footing — **eklediğimiz her yeni
yüzey o griyi miras aldı.** Reader'ın "bir sürü saçma sapan renk
uyumsuzluğu" dediği şey tek kart değil, bizim eklediğimiz **her şeydi.**

> 🥇 **HÜKÜM:** *Bir kanonu kimse benimsemiyorsa, kanon YANLIŞTIR —
> görmezden gelinmiyordur.* Doğru hamle 160 yüzeyi yanlış kabuğa zorlamak
> değil, kanonu DOĞRU yapıp yerçekimi kurmaktır.

---

## 2 · VİZYON — RDL bir SÖZLÜK değil, bir YERÇEKİMİ olmalı

Bugün RDL bir sözlüktür: token'lar vardır, **kullanmak isteğe bağlıdır** —
ve %91 kullanmıyor. Vizyon, aidiyeti **yapısal** kılmaktır.

> **Bir yüzey, oyunun kabıyla doğar. Kendi kabını kuran yüzey, oyunun
> içinde ama oyundan değildir.**

Her yüzeyin **dört borcu** vardır ve tek bir kabuk dördünü de taşır:

```
① KAP       tek malzeme · adlandırılmış · kanondan
            (kap r=12 · kabın içi r=8 · kapsül yalnız birincil eylem)

② VARIŞ     ekrana GELİR, PAT diye belirmez
            (honest(.reveal) + stagger · Reduce Motion kapısından)

③ DERİNLİK  tek malzeme (kenar) — dört ayrı derinlik dili değil

④ SONUÇ     ne değiştirdiğini SÖYLER
            sonucu olmayan yüzey KURULAMAZ — API buna izin vermez
```

Dördüncüsü radikal olandır ve "neye yarıyor" sorusunun cevabıdır: **söyleyecek
bir şeyi olmayan yüzey var olmamalıdır** — ve bunu saklamak mümkün olmamalıdır.

---

## 3 · YÖNTEM — planın kendi kuralı: **NUMUNE ÖNCE, KÜTÜPHANE SONRA**

`continue-nifty-pnueli.md` §D.3: *"numune önce, kütüphane sonra. Kütüphane
numuneden SONRA doğar, önce değil."*

### D1 · NUMUNE — LFA EQUIPMENT (koştu, 2026-09-14/15)

| borç | ne yapıldı | kanıt |
|---|---|---|
| ① KAP | `Color.kartZemini` adlandırıldı · kanonun varsayılanı düzeltildi · `cardWrap` kanonu çağırıyor | `karne/probe/equip.png` — gri blok gitti |
| ② VARIŞ | üç yuva soldan sağa oturuyor (0/35/70 ms) · **oyunun ilk çok-vuruşlu töreni** (çarpma 0.08 → tutuş 0.22 → oturuş 0.14) | `TorenVurusu.swift` |
| ③ DERİNLİK | kademe rengi kaptan taşmayı bıraktı (5 yüzey → 1) · hata rengi kademe merdiveninden çıktı | kırmızı %19,1 → %14,5 |
| ④ SONUÇ | **TAŞINAN YÜK** — PLAY'in yüklediği üç kadran, çıplak hâlleriyle | `TasinanYuk.swift` |

Ve numune kendi gerçeğini söyledi: *üç Primal Ancient parça takılı, koşunun
üç kadranından **yalnız biri** doluyor.*

### D2 · ÖLÇEKLEME — sıradaki (mandallı, kör süpürge YOK)

| sıra | kalem | bugünkü sayı | kapı |
|---|---|---|---|
| 1 | 160 yüzey kendi kabını kuruyor | 140 malzeme · 45 kanon çağrısı | `kap_zemini_guard` Z1/Z2 |
| 2 | 22 TAM YAMA (hareketsiz+efektsiz+sessiz) | 22 | (kurulacak) |
| 3 | 383 ham hareket · 41 süre | mandallı | `hareket_dili_guard` |
| 4 | 22 üslupsuz buton | mandallı | `tus_grameri_guard` |
| 5 | çıplak zincir satırı %35 opaklık | kayıtlı karar | Reader onayı bekler |

### D3 · KÜTÜPHANE — en son

Dört borcu tek çağrıda taşıyan `RDLYuzey` kabuğu. **Numune kanıtlanmadan
yazılmaz** — bugün numune yeni bitti, kütüphane henüz erken.

---

## 4 · BU VİZYONUN KENDİ KAPISI

- Her kalem **mandallı**: sayı yalnız DÜŞER, kör süpürge yok.
- Her kapı **vakumlu**: daraltılmış tarama temiz taramaya benzemez.
- Her kapı **mutasyon-kanıtlı**: ≥2 mutasyon + kontrol.
- Ve yeni bir kontrol (21.203): **düzeltme yapıldığında sayı kımıldıyor mu?**
  Düzeltmeyi görmeyen araç, kusuru görmeyen araçla aynı kördür.

## 5 · BU BELGENİN SINIRI

Bu bir **fotoğraftır** — 2026-09-15 ölçümü. Yarın bir talep gelirse teşhis
yeniden koşar. Ve burada yazan hiçbir sayı bir zevk beyanı değildir; hepsi
taramadan gelir, aracın kör noktaları dahil yazılıdır.

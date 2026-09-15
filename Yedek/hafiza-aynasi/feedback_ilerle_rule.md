---
name: İlerle Kuralı (pace + shortcuts)
description: Kullanıcı explicit "ilerle" demedikçe bir sonraki adıma geçme; varsayım yapma, araştırmayı kendi yap.
type: feedback
originSessionId: 86a3c33f-3bf5-48bd-ab38-71aecaca7472
---
Kullanıcı (uzayzihin@gmail.com) çok net turn-taking kuralları koydu. Bunlara mutlaka uyulacak:

**1. Explicit "ilerle" kuralı**
Kullanıcı "ilerle" kelimesini (veya yeni somut bir talimatı) açıkça vermedikçe bir sonraki adıma geçilmeyecek. Soru cevaplanıp durulacak, beklenecek. Auto-edit / auto-accept izni AÇIK olsa bile bu kural geçerli — izin hız içindir, sürekli ilerleme için değil.

**2. Shortcut yasağı**
"İliklerine kadar araştır" gibi geniş talimatlarda "hangi konuyu araştırayım" diye sormak ŞORTCUTTIR. Araştırılacak konular kendi başıma bulunacak. Bulunmadığı konu varsa kapsamlıca tara, sonra sun.

**3. Ürün kararı vs fact ayrımı**
- **Sadece kullanıcının kafasındaki şeyler** sorulabilir: hesap tipi (bireysel/kurumsal), coğrafya, tercih, stratejik karar.
- **Koddan veya internetten bulunabilecek her şey** kendim bulunacak, sorulmayacak.

**4. Memory güvenilmez — canlı kaynak doğrulama**
Memory stale olabilir. Bir iddia önemliyse canlı kaynakla (repo state, git log, canlı kod) cross-check edilecek. Memory "MUGETSUFINAL.md var" dediğinde dosya yoktu — memory yanıltmıştı.

**5. Cevaplamadan ilerleme yasağı**
Kullanıcı soru sorduğunda önce **cevaplanacak**, sonra durulacak. Cevaplamadan başka işe başlanmayacak.

**6. Güven + az soru**
Kullanıcı "bana güvenmek zorundasın" dedi. Gereksiz sorular azaltılacak. Açık talimat verdiğinde onu uygula, varsayma.

**7. MONEY IN + profesyonel + uyumlu = STANDING karar kriteri (2026-06-28 güçlendirildi)**
Kullanıcı "MONEY IN KURALLARA UYGUN PROFESYONEL BİR OYUN ÜRETİYORUZ"u onlarca kez tekrarladı ve "hâlâ ne soruyorsun" diye çok kızdı. Bu cümle bir BLANKET yetki: bir seçim bu standartla cevaplanıyorsa (compliance copy, profesyonel ton, güvenli default, marka tutarlılığı, hangi yasal ifade, hangi isim formu) KENDİN KARAR VER VE İLERLE — "şunu mu bunu mu" diye SORMA. Örn: "powered by Binance softlayayım mı?" → sorma, en güvenli/profesyonel olanı uygula. Sadece kullanıcının kafasındaki gerçek bilinmezler (banka hesap tipi, gerçekten türetemediğim tescilli string) sorulur; o da varsa önce profesyonel default'u uygula + not düş. Aynı şeyi tekrar tekrar sormak = kullanıcıyı çıldırtmak.

**8. İLERLE İMLECİ — "ilerle"nin TEK anlamı (2026-08-14, The Reader şikâyeti)**
The Reader: "sana ilerle deyince bunun üzerinde ilerlemen gerektiğini unutuyorsun,
başka şeyler yapmaya başlıyorsun… kafana göre duraksıyorsun." Mekanizma:
- `canli-rapor-money-in.md`'nin EN ÜSTÜNDE sabit `## ⟶ İLERLE = …` bloğu yaşar
  (tek satır: aktif iş + sıradaki somut adım). Oturum başı zorunlu okumada bedavaya yüklenir.
- **"ilerle" = o satırı yürüt. Başka hiçbir şey değil.** Yeniden önceliklendirme yok;
  sapma yalnız The Reader'ın açık talimatıyla.
- İmleci güncellemek dalganın BİTİŞ TANIMININ parçasıdır (cırcır tabanı gibi, aynı turda).
- Araya iş girerse imleç takas edilir, eski değer altına `(askıda: …)` yazılır;
  ara iş bitince imleç askıdakine döner. Askı boşken "ne yapayım" sormak = protokol ihlali.
- Dalgalar arasında durmak yok ([[feedback-surekli-calis]]): rapor ara, kapanış değil.

**Why:** Kullanıcı session süresince defalarca "beni anlıyor musun?", "salak mısın?", "çok gereksiz sorular" dedi; asistan "hangi konuyu araştırayım", "hangi blocker önce" gibi sorular sordu, kullanıcı bunu "iş yapmamak için bahane" olarak gördü. Para hareket edecek (commercial launch) ve kullanıcı hızlı, güvenilir, otonom bir yürütücü bekliyor — ama aşırı otonomi de kötü çünkü durup beklemeyi bilmesi lazım.

**How to apply:**
- Her asistan mesajının sonunda: "kullanıcı açık ilerle dedi mi?" check'i.
- Kullanıcıya seçenekli soru sorarken: "konu kodda veya internette mi?" kontrolü — evet ise sorma, kendin bak.
- Büyük talimatlarda (ör. "araştır") tek dalga yapıp bitirmek shortcut — minimum 3-5 dalga + bölümleme.

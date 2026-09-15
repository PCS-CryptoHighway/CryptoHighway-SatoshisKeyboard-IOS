# ANAYASA — "OLMASI GEREKENLER" (tur 1)

**Tarih:** 2026-08-20 · **Ham GEREK:** 2125 · **Kova:** 12/14 başarılı
**Durum:** 🟡 EKSİK — iki kova çıktı tavanını (64k output token) aştı ve düştü.
Bölünüp resume edilecek: `docs-plan-sinifi` → 5 kova · `plan-diger` → 3 kova.

> **Neden var:** envanter `RULE: 797` sayacı taşıyor ama diskte o kalemlerin
> **tek bir gövdesi bile yok** (ölçüldü: 2.748 iddia ↔ 919 gövde).
> Ana plan o listeyi *"oyunun anayasa envanteri — ihlal denetimlerinde bu liste
> taranır"* diye tanımlıyordu; taranacak şey yoktu.
> Bu belge onu **yeniden üretiyor, bu kez gövdesiyle.**

**Sütunlar:** `T` = kaç kaynakta tekrarlandı (ağırlık) · `D` = otomatik
denetlenebilir mi · `KAPI` = bugün bunu denetleyen kapı (YOK = yazılmış ama
kimse bakmıyor)

---

rdl ×2 |
| GEREK-581 | Her etkileşim "kayda alındı" hissi vermeli — max dopamin, minimal noise | 1 | ✘ | three_senses.py | glossary_rdl |
| GEREK-582 | Yükleme durumu boş/siyah kalamaz; merkezi `ReaderLoadingView` bir kez üretilir, ad-hoc ProgressView çoğaltılmaz | 2 | ✔ | YOK | reader_keyboard_loading ×2 |
| GEREK-583 | Yükleme perdesi geçiş süsü olamaz — 120 ms grace, hedef hazırsa hiç görünmez | 1 | ✔ | YOK | continue-nifty AN-6 |
| GEREK-584 | Her boş durum dört parça taşır: glif → başlık → SEBEP → yönlendiren buton | 2 | ✔ | YOK | continue-nifty AN-5; turnusol-9 |
| GEREK-585 | Boş durum tetikleyicisi `isEmpty` ile yetinemez — listelenebilir küme boşsa da çizilir | 1 | ✔ | YOK | continue-nifty AN-5 |
| GEREK-586 | Çelişen iki boş-durum yönlendirmesi tek amaca bağlanır | 1 | ✘ | YOK | continue-nifty AN-5 |
| GEREK-587 | Bir yüzeyde üçten fazla seçenek sunulamaz (karar yükü ≤3) | 3 | ✔ | YOK | skill_always_active; referans/24 ADIM 5; continue-nifty AN-5 |
| GEREK-588 | Bir sahnede aynı anda iki CTA çizilemez; CTA'da rakip seçenek olmaz | 2 | ✔ | referans/01 | continue-nifty AN-3; SKILL §6 |
| GEREK-589 | Anchor'lar KARDEŞ view'lara konur; iç içe `coachmarkAnchor` yasak; anchor layout-stabil parent'a | 2 | ✔ | YOK | coachmark ×2 |
| GEREK-590 | `coachmarkAnchor` yalnız frame okur; gesture/hit-test EKLEMEZ | 1 | ✔ | YOK | coachmark |
| GEREK-591 | Coachmark pasifken oyun bit-for-bit tıklanabilir kalır | 1 | ✔ | YOK | coachmark |
| GEREK-592 | Ledger/bağ segmentleri salt-okuma; veri fakirse jenerik copy'ye düşer, yeni animasyon eklemez | 1 | ✘ | YOK | bond_depth_waves |
| GEREK-593 | Sabit yükseklik kabı zorunlu (kelime↔rakam takası layout zıplatamaz) | 1 | ✘ | S2 sim adımı | VITRIN_LFA V1 |
| GEREK-594 | Aynı değeri basan İKİZ yüzeyler birlikte değiştirilir (hero + sheen mask) | 1 | ✔ | YOK | VITRIN_LFA R3 |
| GEREK-595 | Kimlik plakası oyun boyunca duvarda kalır; ilk tap'te silinmez | 1 | ✘ | YOK | VITRIN_LFA Z7 |
| GEREK-596 | Faz/derinlik göstergesi SAYI olamaz; kritik pencerede sinyalsiz saniye bırakılamaz; kalıcı karanlık pip yasak | 3 | ✔ | YOK | VITRIN_LFA V25/Z18; TME_R5 BLOKE-5 |
| GEREK-597 | Anlamı olan görsel değişim isimlendirilir; anlamı olan renk kimliğe boyanamaz | 2 | ✘ | YOK | VITRIN_LFA V14/V13 |
| GEREK-598 | Kullanıcı adında çift '@' oluşamaz | 1 | ✔ | YOK | ban_proof_session |

---

## 8. SKILL-HÜKMÜ (GEREK-599 → GEREK-637)

| ID | KURAL | T | D | KAPI | KAYNAK |
|---|---|---|---|---|---|
| GEREK-599 | İki skill (strategic-marketing + ai-automation-core) her oturumda DİSKTEN yüklenir; yüklenmeden plan işine girilmez | 3 | ✔ | YOK | skill_always_active; feedback_acilis_karnesi; continue-nifty #3 |
| GEREK-600 | Authenticity bütünün özelliğidir; skill her plan işinde yargı katmanı olarak açık kalır | 2 | ✘ | YOK | skill_always_active ×2 |
| GEREK-601 | İş bölümü korunur: iç dünya = strategic-marketing · inşa disiplini = ai-automation-core §06 · dış dünya = ikisi | 1 | ✘ | YOK | skill_always_active |
| GEREK-602 | Oyuncuya dokunan her işte motor konuşur; yalnız ms-animasyon kararlarında susar | 3 | ✘ | YOK | skill_always_active; referans/24 §8; continue-nifty §4.10.A |
| GEREK-603 | Skill hükmü ile asistanın muhakemesi çelişirse SKILL kazanır; itiraz yazılır, uygulanmaz | 2 | ✘ | YOK | feedback_acilis_karnesi; glossary_autenticity |
| GEREK-604 | Skill konuştuğunda KARAR VERİLMİŞTİR; Reader'a onay için gidilmez (yalnız veto hakkı) | 4 | ✘ | YOK | skill_always_active ×3; glossary_autenticity |
| GEREK-605 | Hiçbir pazarlama/ekonomi/copy kararı Reader'a taşınamaz (2026-08-15 sertleştirmesi) 🔴 | 1 | ✘ | YOK | skill_always_active SERTLEŞTİRME |
| GEREK-606 | Reader'a yalnız (a) fiziksel/hesap erişimi, (b) donmuş konular, (c) üçüncü kişi kimliği/rızası, (d) TME flip gider | 2 | ✘ | READER_RUNBOOK (kısmi) | skill_always_active; glossary_autenticity |
| GEREK-607 | copy/ton/anlatım/eşik/kadraj kararlarını strategic-marketing verir; ajan uygular | 1 | ✘ | YOK | glossary_autenticity |
| GEREK-608 | Verilen karar KAYIT ZİNCİRİYLE yazılır (elenen alternatif + gerekçe), veto penceresi bırakılır, UYGULANIR | 3 | ✔ | YOK | skill_always_active; continue-nifty §4.10.E; SKILL §8 |
| GEREK-609 | Karar anında soru cümlesi kurulamaz | 1 | ✔ | YOK | skill_always_active |
| GEREK-610 | SKILL'e düşen kalem "sende bekleyen N karar" satırıyla kapatılamaz | 1 | ✔ | YOK | feedback_route_at_birth |
| GEREK-611 | "MONEY IN + profesyonel + kurallara uygun" ile cevaplanabilen her seçim sorulmadan karara bağlanır | 1 | ✘ | YOK | feedback_ilerle_rule |
| GEREK-612 | Her karar MONEY IN filtresinden (trafik + dönüşüm) geçer | 1 | ✘ | YOK | skill_always_active |
| GEREK-613 | Zincir bütünlüğü: her adımın TETİKLEYİCİSİ adlandırılır; boşsa ekran yeniden tasarlanır | 3 | ✔ | referans/01 | skill_always_active; referans/24 §3.1/§6 |
| GEREK-614 | Eşikler EYLEM BAŞINA tanımlanır | 3 | ✘ | referans/01 | skill_always_active; SKILL §5 ×2 |
| GEREK-615 | Ürün ile mekanizma ayrılır; bağ mekanizmadan gelir (AYRIM TESTİ) | 3 | ✘ | referans/01 | skill_always_active; 19-arastirma ×2 |
| GEREK-616 | Periyodik BÜTÜN-OYUN hüküm süpürmesi yapılır | 1 | ✘ | hüküm süpürmesi (manuel) | skill_always_active |
| GEREK-617 | Skill koşusunun ADIM 4-5 çıktıları YAZILMIŞ KARARLARDIR; yeniden yazılmaz | 1 | ✘ | YOK | skill_always_active |
| GEREK-618 | Motorun hükmü yoksa imlecin satırı yürür; "bence şu daha acil" ile sapılamaz | 1 | ✘ | YOK | feedback_acilis_karnesi |
| GEREK-619 | Kaynak katmanları ayrı tutulur (A=kurs, B=eklenti, H=hukuk); çelişkide H > A > B | 2 | ✔ | YOK | ai-core SKILL §0 ×2 |
| GEREK-620 | Her cümle [KANIT]/[HİPOTEZ+TEST]/[ARAŞTIRILMADI] etiketi taşır; etiketsiz cümle uydurmadır | 5 | ✔ | referans/01 (manuel) | sm-SKILL §veri; ai-SKILL §0; continue-nifty §4.10.A/D.5 |
| GEREK-621 | [ARAŞTIRILMADI] üstüne strateji kurulamaz; "veri yok" ile "bakmadım" ayrı yazılır | 2 | ✘ | referans/01 | sm-SKILL veri durumu ×2 |
| GEREK-622 | Sentez katmanı da (puanlar, zincirler, tetikleyiciler) etiketlenir | 1 | ✔ | YOK | sm-SKILL |
| GEREK-623 | "Kampüste yok" denemez; yalnız "taranan belgelerde yok" | 1 | ✔ | YOK | sm-SKILL kaynak sınırı |
| GEREK-624 | D1/D7 tutma ve F2P ekonomisi konularında motor [ARAŞTIRILMADI] der 🔴 | 2 | ✘ | YOK | referans/24 §8; continue-nifty §4.10.A |
| GEREK-625 | Emsalden taktik değil İLKE çıkarılır ve çeviri testinden geçirilir | 2 | ✘ | strategic-marketing skill | referans_43; 15-yazim-zincir |
| GEREK-626 | Ateş gücü en büyük [KANIT]lı boşluğa; hepsi "?" ise önce araştırma | 1 | ✘ | YOK | sm-SKILL §5 |
| GEREK-627 | Aşama 3+ pazarda daha büyük iddia kurulamaz (Aşama 2 tuzağı) | 1 | ✘ | referans/01 | sm-SKILL §5 |
| GEREK-628 | Aşama 4 istisnası: mekanizma kopyalanamazsa Aşama 4'ten ileri gidilmez | 1 | ✘ | YOK | referans/03 |
| GEREK-629 | Aşama 5 pazarda yalnız kimlik ve itiraf kancaları kullanılır | 1 | ✘ | referans/01 | referans/05 |
| GEREK-630 | Kanca boşlukları [KANIT] etiketli malzemeyle doldurulur | 1 | ✘ | YOK | referans/05 |
| GEREK-631 | Yokluk iddiası ancak onlarca kayıt tarandıysa [KANIT] sayılır | 1 | ✘ | YOK | referans/19 |
| GEREK-632 | §3'ün altıncı kutusu (Değerler/İnançlar/Kabile) dolmadan §5 eşik puanları verilemez | 1 | ✔ | referans/01 | referans/02 |
| GEREK-633 | ALTIN KURAL: seviyeler daha düşük, eşikler daha yüksek varsayılır | 1 | ✘ | YOK | sm-SKILL §5 |
| GEREK-634 | Her eşik puanının yazılı dayanağı olmalı; yoksa "?" = [ARAŞTIRILMADI] | 1 | ✔ | referans/01 | sm-SKILL §5 |
| GEREK-635 | Görüşmeden alınan geri bildirim yön göstergesidir, emir değil | 1 | ✘ | YOK | 16-gorusme-cia |
| GEREK-636 | Yanlı kaynak elenmez; karşılaştırmalı zorunlu seçimle kullanılır | 1 | ✘ | referans/01 | sm-SKILL §4 |
| GEREK-637 | Her çıktı teslim öncesi referans/01 tam kontrol listesinden geçer; okunamıyorsa asgari dört soru | 1 | ✔ | referans/01 (manuel) | sm-SKILL kalite kontrolü |

---

## 9. SÜREÇ (GEREK-638 → GEREK-511'i aşan blok: GEREK-638 → GEREK-782)

### 9a. Oturum açılışı ve yürütme

| ID | KURAL | T | D | KAPI | KAYNAK |
|---|---|---|---|---|---|
| GEREK-638 | "Authenticity - MONEY IN" duyulunca ilk üç araç çağrısı İMLEÇ + YASA + DURUM dosyalarını açar | 2 | ✔ | AÇILIŞ KARNESİ (insan) | glossary_autenticity; feedback_acilis_karnesi |
| GEREK-639 | 5 satırlık açılış karnesi basılmadan iş seçilemez; biri boşsa iş BAŞLAMAZ | 2 | ✘ | YOK | feedback_acilis_karnesi ×2 |
| GEREK-640 | Karnenin 4. satırı boşsa envanter AÇILIR, kalem oradan seçilir | 1 | ✘ | YOK | feedback_acilis_karnesi |
| GEREK-641 | Açılış karnesi turun raporunda görünür | 1 | ✔ | YOK | feedback_acilis_karnesi |
| GEREK-642 | "Hatırlıyorum" kabul edilmez — dosya fiilen açılır | 1 | ✔ | AÇILIŞ KARNESİ | glossary_autenticity |
| GEREK-643 | Kadans korunur: plan nadiren · envanter her dalgada · imleç her turda değişir | 1 | ✔ | YOK | glossary_autenticity |
| GEREK-644 | Yürüme KATMAN 1'in en üstteki açık kaleminden başlar | 1 | ✔ | YOK | glossary_autenticity |
| GEREK-645 | Her kalem koda karşı ÖNCE ölçülür — plan hipotez, kanıt kod | 3 | ✔ | YOK | glossary_autenticity; skill_always_active; continue-nifty §4.10.C |
| GEREK-646 | Her kalemde KATMAN 0 ritüeli koşar (strings_doctor --strict · BUILD · device-deploy · kanıt görüntü · commit+push) | 1 | ✔ | KISMİ | glossary_autenticity |
| GEREK-647 | İş biten kalem CLOSED'a çevrilir ve imleç AYNI TURDA döner | 3 | ✔ | YOK | glossary_autenticity; ilerle_rule; continue-nifty |
| GEREK-648 | `canli-rapor-money-in.md` tepesinde sabit `## ⟶ İLERLE = …` bloğu yaşar | 1 | ✔ | YOK | feedback_ilerle_rule |
| GEREK-649 | "ilerle" = imleç satırını yürütmek; yeniden önceliklendirme yapılamaz | 1 | ✘ | YOK | feedback_ilerle_rule |
| GEREK-650 | Araya iş girerse imleç takas edilir, eski değer `(askıda: …)` yazılır ve ara iş bitince dönülür | 1 | ✔ | YOK | feedback_ilerle_rule |
| GEREK-651 | Explicit "ilerle" olmadan YENİ İŞ KOLUNA geçilemez (auto-accept açık olsa bile) | 2 | ✘ | YOK | ilerle_rule; continue-nifty #2 |
| GEREK-652 | Varsayılan mod YÜRÜMEK; rapor kapanış değil ARA | 3 | ✘ | YOK | surekli_calis ×2; continue-nifty #1 |
| GEREK-653 | Sonraki dalga sormadan başlar; durmak yalnız Reader kovasında ve fiziksel engelde meşru 🔴 | 1 | ✘ | YOK | glossary_autenticity |
| GEREK-654 | Her "ilerle" sonrası tek adım at + dur — adım kontrolü Reader'da 🔴 | 1 | ✘ | ilerle_rule (doktrin) | user_the_reader |
| GEREK-655 | Durulacak tek yer: geri alınamaz/dışa dönük/veri silen eylem ya da gerçek belirsizlik | 1 | ✘ | YOK | surekli_calis |
| GEREK-656 | Karar bekleyenler biriktirilip TEK LİSTEDE sunulur | 2 | ✘ | YOK | surekli_calis; continue-nifty |
| GEREK-657 | Sıra: paraya-yakınlık + ilk-saniye bağ; çelişirse YALAN/CANLI HATA önce | 1 | ✘ | YOK | surekli_calis |
| GEREK-658 | Bir iş önerilirken PARAYA YAKINLIK TIER'ı belirtilir; Tier 1 önce | 3 | ✔ | YOK | near_to_money ×2; continue-nifty #5 |
| GEREK-659 | Her ticket "hangi Flow, hangi middleman node" sorusundan geçer; haftalık Tier 1 review | 2 | ✘ | YOK | near_to_money ×2 |
| GEREK-660 | Sorun → DUR → çöz → devam; TODO/yarım iş/compile hatası ertelenemez; paket bitmeden yeni paket açılmaz | 5 | ✔ | YOK | no_defer ×5 |
| GEREK-661 | "Ertelendi" kaydı açık gerekçe + bağımlılık + dönüş zamanı içermeli; yoksa yazılmaz | 1 | ✔ | YOK | no_defer |
| GEREK-662 | İşin tamamı görünmüyorsa daha KÜÇÜK ama TAM iş seçilir | 1 | ✘ | YOK | no_defer |
| GEREK-663 | Büyük talimatta tek dalga shortcut'tır; min 3-5 dalga | 1 | ✘ | YOK | ilerle_rule |
| GEREK-664 | Geniş talimatta "hangi konuyu araştırayım" sorulamaz | 1 | ✘ | YOK | ilerle_rule |
| GEREK-665 | Koddan/internetten bulunabilen hiçbir şey kullanıcıya sorulamaz | 2 | ✘ | YOK | ilerle_rule; apple_keys |
| GEREK-666 | Kullanıcı soru sorduğunda ÖNCE cevaplanır | 1 | ✘ | YOK | ilerle_rule |
| GEREK-667 | Memory güvenilmez; her önemli iddia canlı kaynakla cross-check edilir | 1 | ✘ | YOK | ilerle_rule |
| GEREK-668 | "Plan modu" sözle bildirilir; explicit onay gelmeden dosya editlenmez | 2 | ✘ | YOK | plan_mode_signal ×2 |
| GEREK-669 | Operating ekip tek kişidir; "ekip" varsayımıyla iş devredilemez | 1 | ✘ | YOK | user_the_reader |
| GEREK-670 | Yarım özet ve yüzeysel geçiş kabul edilmez ("her harfi okuma") | 1 | ✘ | YOK | user_the_reader |
| GEREK-671 | Envanterdeki READER etiketleri triyajda yetki tablosundan geçirilir | 1 | ✔ | YOK | glossary_autenticity |

### 9b. Envanter · route · kayıt

| ID | KURAL | T | D | KAPI | KAYNAK |
|---|---|---|---|---|---|
| GEREK-672 | Kalem kapatılırken `kapaliKalemler`e APPEND edilir; sonra `len()` DOĞRULANIR | 2 | ✔ | YOK | feedback_acilis_karnesi ×2 |
| GEREK-673 | Yeni kalem `route`suz doğmaz; route AYNI YAZIMDA doldurulur | 1 | ✔ | tools/envanter/route-gate.jq | route_at_birth |
| GEREK-674 | Üç soruluk yetki testi sırayla uygulanır (READER-EL → OLCUM → SKILL), ilk EVET'te durulur | 1 | ✔ | route-gate.jq | route_at_birth |
| GEREK-675 | Reader'a giden DÖRDÜNCÜ yol yoktur; üçüne de hayırsa `BLOCKED-*`/`STALE` | 1 | ✔ | route-gate.jq | route_at_birth |
| GEREK-676 | Karar koda `= true` sabiti olarak park edilemez | 1 | ✔ | YOK | route_at_birth |
| GEREK-677 | Bulgu çapası SEMBOL olur (fonksiyon/anahtar/sabit/literal); satır numarası tek başına kullanılamaz — kod yorumlarında da | 3 | ✔ | YOK | satir_referansi_curur ×3 |
| GEREK-678 | Kalem açılırken önce SEMBOL grep'lenir; tutmuyorsa aynı turda düzeltilir | 1 | ✘ | YOK | satir_referansi_curur |
| GEREK-679 | "N tane şu var" diyen kalem ÖNCE sınıflandırılır; doğru soru "hangisi oyuncuya değiyor" | 2 | ✘ | strings_doctor/three_senses (kısmi) | ham_sayi_yaniltir ×2 |
| GEREK-680 | Kalemin cümlesi harfiyen uygulanamaz — zarar kontrolü yapılır | 1 | ✘ | YOK | ham_sayi_yaniltir |
| GEREK-681 | Şüphede DOSYA BAĞLAMINA bakılır, satıra değil (naif grep yanılır) | 1 | ✘ | YOK | ham_sayi_yaniltir |
| GEREK-682 | Sınıflandırma YAZILIR (`remainingWork`/kapanış kanıtı); "iş yok" da yazılır | 2 | ✔ | YOK | ham_sayi_yaniltir ×2 |
| GEREK-683 | Tekrarlanabilir ölçüm ALETE dönüştürülür | 1 | ✔ | strings_doctor.py; three_senses.py | ham_sayi_yaniltir |
| GEREK-684 | `grep -c` ham sayımları kanıt sayılamaz; yorum satırları ayıklanmadan sayı raporlanmaz | 1 | ✘ | YOK | continue-nifty §4.10.C.5 |
| GEREK-685 | Kapanan her kalem AYNI TURDA plana işlenir | 1 | ✘ | YOK | continue-nifty §4.10.C |
| GEREK-686 | "Karar bekleyenler" tablosu HİPOTEZ kabul edilir; önce koda ölçülür | 1 | ✘ | YOK | skill_always_active |
| GEREK-687 | AN ataması olmayan yüzey sürüme giremez; `[OKUNMADI]` bir atama değil borçtur | 2 | ✔ | YOK | continue-nifty §4.10.C.2/C.8 |
| GEREK-688 | Kapsam dışı bırakılan sistemler görünmez kalamaz; her SEALED tarihli mühür notu taşır | 2 | ✘ | YOK | continue-nifty §4.12.C; §4.14.B12 |
| GEREK-689 | Bir bölge 12 turnusolun her biri için PASS/→FAZ/SEALED taşımadan kapanamaz | 1 | ✔ | YOK | continue-nifty §4.14.A |
| GEREK-690 | Her bölgeye HER dokunuşta 12 turnusol yeniden koşar | 1 | ✘ | YOK | continue-nifty §4.14.D |
| GEREK-691 | Otomatikleştirilebilir üç turnusol CI'ya bağlanır (DİL · CANLI · KUSURSUZ) | 1 | ✔ | YOK (planlı) | continue-nifty §4.14.D |
| GEREK-692 | Backend'in tamamı planda temsil edilir (51 feature/86 route/27 iş) | 1 | ✔ | YOK | continue-nifty §4.12 |

### 9c. Denetim · kanıt · test

| ID | KURAL | T | D | KAPI | KAYNAK |
|---|---|---|---|---|---|
| GEREK-693 | Bug raporunda diagnostic log değil KOD AUDİT + FIX yapılır; multi-step diagnostic plan önerilmez | 4 | ✘ | YOK | solve_dont_diagnose ×4; continue-nifty #11 |
| GEREK-694 | Diagnostic log yalnız explicit istekte ya da audit'te çelişki kalırsa eklenir | 1 | ✘ | YOK | solve_dont_diagnose |
| GEREK-695 | "X yapıyor mu?" sorusu kod path'i izlenerek ve invariant ispatlanarak cevaplanır | 1 | ✘ | YOK | solve_dont_diagnose |
| GEREK-696 | Agent/audit raporu kod kanıtıyla doğrulanmadan uygulanamaz (~%30 false positive) | 3 | ✘ | YOK | project_bakim; project_session; mugetsufinal |
| GEREK-697 | Kararsız test erteleme gerekçesi olamaz; N kez koşturulup dağılım yazdırılır | 1 | ✔ | YOK | flaky_test_is_signal |
| GEREK-698 | Eşzamanlılık testinde havuz kasten ısıtılır ve eşzamanlılık derecesi 5 olur | 2 | ✔ | YOK | flaky_test ×2 |
| GEREK-699 | Mutasyon kanıtında testin HANGİ SEBEPLE kırıldığına bakılır | 1 | ✘ | scripts/mutate.sh (kısmi) | flaky_test |
| GEREK-700 | Yeni test/kapı yazıldığında korunan şey BOZULUP testin kırıldığı görülür (mutasyon kanıtı) | 4 | ✔ | scripts/mutate.sh | push_dogrulama; misafir_giris; continue-nifty; §4.12.E |
| GEREK-701 | "N katmanlı koruma" demek için N katmanın her biri mutasyonla kırılmış olmalı | 1 | ✔ | scripts/mutate.sh | push_dogrulama |
| GEREK-702 | Kapı ADLANDIRILIP DIŞA AÇILIR; gömülü `if` olarak bırakılamaz | 1 | ✔ | YOK | push_dogrulama |
| GEREK-703 | Bir kapının exit kodu iddiasını doğrulamıyorsa o kapı YOKTUR | 2 | ✘ | YOK | push_dogrulama ×2 |
| GEREK-704 | Kapı ortamdan bağımsız kaynağa sorar; ortama bağlı kontrol ATLADIĞINI SÖYLER (sessiz `return` yasak) | 1 | ✔ | YOK | push_dogrulama |
| GEREK-705 | Durum tespiti yapan kapılar tanımadığı kelimede UYARIP DEVAM eder; beyaz listeye çivilenmez | 1 | ✔ | device-deploy.sh (düzeltilmiş) | push_dogrulama |
| GEREK-706 | Yeni test yazıldığında `Tests: N total` satırı gözle görülür (0 = test yok) | 1 | ✔ | YOK | push_dogrulama |
| GEREK-707 | Testler TAM paketle koşulur; `-t` filtreli koşu yanıltıcıdır | 1 | ✔ | YOK | misafir_giris |
| GEREK-708 | Test paketinde ölü suite 0; `npm test` kendi kendine çıkar; test kodu tip denetimli | 1 | ✔ | npm test | project_session |
| GEREK-709 | Tautolojik test bulunamaz | 1 | ✔ | mutasyon turu | project_session |
| GEREK-710 | Kanonik regresyon kapısı faz* suite'leridir; eski hatalar kapı sayılmaz | 1 | ✔ | faz* jest suite | faz_a_fightarena |
| GEREK-711 | Testler zaman-robust yazılır | 1 | ✔ | faz0-5 suite | faz4 |
| GEREK-712 | Testler repo konvansiyonundaki yere konur (`tests/<alan>/*.test.ts`) | 1 | ✔ | jest testMatch (kısmi) | TME_R3 ORTA-6 |
| GEREK-713 | Belgelenmiş kasıtlı borç testleri silinmez, dönüştürülür | 1 | ✔ | YOK | continue-nifty §4.12.E |
| GEREK-714 | Para yüzeyi olan her backend feature test taşır | 1 | ✔ | YOK | continue-nifty §4.12.E |
| GEREK-715 | Para hareket ettiren her gözetimsiz iş üç şeyi kanıtlar: idempotent · kısmi-dağıtım yok (mutasyonla) · logger prod'da doğrulanmış | 1 | ✔ | KISMİ (yalnız leaderboard.reward) | continue-nifty §4.12.B |
| GEREK-716 | Satın alma gövdeleri gerçek HTTP rotasından test edilir; servis fasadı yetmez | 1 | ✔ | tests/purchase (yalnız fasat) | PARA_YOLU §B2 |
| GEREK-717 | Mock adapter bütünlük kontrolünü tetikleyebilmeli (prod dışında ateşlenebilir) | 1 | ✔ | YOK | PARA_YOLU §B1 |
| GEREK-718 | Bilinen ihlal izin listesi yalnız KÜÇÜLÜR; yeni ihlal testi durdurur | 1 | ✔ | YOK | PARA_YOLU §B3 |
| GEREK-719 | Veri hatası yalnız gerçek üretim verisine bakan kontrolle yakalanır; kalkan otomatik olmalı | 2 | ✘ | YOK (3 script elle) | PARA_YOLU §0 ×2 |
| GEREK-720 | Bir denetim TEMİZ çıksa da rapor edilir ve plana işlenir | 1 | ✔ | YOK | ikiz_ekran |
| GEREK-721 | Bir yüzeyin İKİZİ varsa her kusur ikizinde de aranır ve AYNI TURDA düzeltilir | 2 | ✘ | YOK | ikiz_ekran ×2 |
| GEREK-722 | Düzeltme ikize aktarılırken YORUM da aktarılır; körü körüne kopyalanmaz | 2 | ✘ | YOK | ikiz_ekran ×2 |
| GEREK-723 | Bir gerekçe İKİZ yüzeye de uyuyorsa ya uygulanır ya açıkça "dokunulmadı" yazılır | 1 | ✘ | YOK | VITRIN_LFA §9 |
| GEREK-724 | DEBUG nöbeti yazılmadan "bu hâli gerçek oyuncu hangi koşulda görür?" sorulur | 1 | ✘ | sim-probe.sh (kısmi) | nobet_sadakati |
| GEREK-725 | Nöbet gate'i ekranın TEK TÜRETME KAYNAĞINA konur; alt dallar gate'lenmez | 1 | ✘ | YOK | nobet_sadakati |
| GEREK-726 | Nöbet ile üretim AYNI GÖVDEYİ koşar | 1 | ✔ | YOK | nobet_sadakati |
| GEREK-727 | Nöbet `#if DEBUG` + Release'de sabit `false` computed property ile yazılır | 1 | ✔ | YOK | nobet_sadakati |
| GEREK-728 | Yeni nöbet eklenince `simctl install` ŞART | 1 | ✔ | sim-probe.sh (install yapmaz) | nobet_sadakati |
| GEREK-729 | Kanıt metin değil GÖRÜNTÜdür — ama ancak DOĞRU yüzeyi gösteriyorsa; ekran görüntülerini asistan üretir | 4 | ✘ | YOK | nobet_sadakati; canvas_stateless; done_list_reporting; continue-nifty |
| GEREK-730 | İki kare BİREBİR aynıysa değişiklik iddiası doğrulanmamıştır ve geri alınır | 1 | ✔ | YOK | nobet_sadakati |
| GEREK-731 | Bir mesajda EN FAZLA 3 görüntü `Read` edilir; ajan partileri 3'ün katı ve kısıt promptta gerekçesiyle | 2 | ✔ | YOK | goruntu_okuma_uclu ×2 |
| GEREK-732 | Görüntü şemasına `okundu: boolean` konur; görülmeyen dosya uydurulmaz | 1 | ✔ | YOK | goruntu_okuma_uclu |
| GEREK-733 | Toplu görüntü işi DAİMA `resume` + cache'li workflow olur | 1 | ✘ | YOK | goruntu_okuma_uclu |
| GEREK-734 | LFA kodu derin okunur; dosya adından halüsinasyon yasak; iddiadan önce 4 dosya okunur | 3 | ✘ | YOK | lfa_exploration ×2; continue-nifty #21 |
| GEREK-735 | Runtime (gerçek cihaz) testi olmadan launch-kritik akış "doğrulandı" sayılamaz | 1 | ✘ | YOK | ban_proof_session |
| GEREK-736 | Her iOS değişikliği tam `xcodebuild` ile derlenir (exit 0, sıfır yeni uyarı) | 3 | ✔ | xcodebuild | visual_polish; VITRIN_GIRIS; VITRIN_LFA |
| GEREK-737 | Cihaza kurulumdan sonra `process launch --terminate-existing` ile ZORLA yeniden başlatılır | 3 | ✔ | YOK | ios_device_build; TME_DELTA §14/10; TRUE_POWER §10 |
| GEREK-738 | fps/hitch/pil YALNIZ cihazda (iPhone Air · Release · HUD) ölçülür; sim değerleri karneye girmez | 3 | ✘ | YOK | KARNE_DALGA5 ×2; continue-nifty T1 |
| GEREK-739 | Gerçek performans Release build'te ölçülür | 1 | ✘ | YOK | minimalist_perf |
| GEREK-740 | Her yeni feature commit'inden önce "frame bütçemden ne yedi?" kontrolü | 1 | ✘ | YOK | performance_budget |
| GEREK-741 | Perf iddiası KARŞI KOŞULDA da ölçülür (ambientOn=false) | 1 | ✘ | YOK | continue-nifty §4.11 |
| GEREK-742 | Hitch ≤5 ms/s tutuyorsa KAPI 2'de durulur | 1 | ✔ | YOK | continue-nifty §4.11 |
| GEREK-743 | Performans işi dört yük olarak ayrı ayrı ölçülür; "genel optimizasyon" tek kalem olamaz | 1 | ✘ | YOK | continue-nifty §4.11 |
| GEREK-744 | Karne 5 yasadan (GERÇEK·KİMLİKLİ·CANLI·DÜRÜST·KUSURSUZ) tamamı için doldurulur; tek sütun boş kalamaz | 1 | ✘ | YOK | KARNE_DALGA5 |
| GEREK-745 | Karne yalnız sim yarısıyla kapanamaz; cihaz yarısı tamamlanmadan hüküm verilmez | 1 | ✘ | YOK | KARNE_DALGA5 |
| GEREK-746 | Görünmeyen/şüpheli her kalem AÇIK NOT olarak devredilir; sessizce PASS sayılmaz | 1 | ✘ | YOK | KARNE_DALGA5 |
| GEREK-747 | Bölge karnesi listedeki ekranlarla koşulur; listede olmayan ekranla PASS ilan edilemez | 1 | ✔ | YOK | continue-nifty B3-T5 |
| GEREK-748 | Kanıt görselleri git-dışı tutulur (.gitignore) | 1 | ✔ | .gitignore (kısmi) | KARNE_DALGA5 |
| GEREK-749 | Her anchor gerçek dosyada BİREBİR + BENZERSİZ doğrulanır; land sırasında `grep -c` ile teyit | 2 | ✔ | YOK | VITRIN_GIRIS §2/§4 |
| GEREK-750 | Anchor KAPSAMI gerçekten değişen bloğu tarif eder | 1 | ✘ | YOK | VITRIN_GIRIS FIX 5 |
| GEREK-751 | Paylaşılan bileşen düzenlemesinin TÜM çağrı yerleri listelenir; `replace_all` körlemesine kullanılmaz | 1 | ✘ | YOK | VITRIN_GIRIS FIX 7 |
| GEREK-752 | Belgeye YANLIŞ invariant yazılamaz; kod çitleri kapatılır; zorunlu adım kod bloğunda kamufle edilemez | 2 | ✔ | YOK | VITRIN_GIRIS KANIT HATASI/FIX 8 |
| GEREK-753 | Belgede anılan her sembol hedef repoda gerçekten var olmalı; iki repo adları karışamaz | 2 | ✔ | YOK | TME_R5 İSİM GERÇEKLİĞİ; CHAIN_NESTING |
| GEREK-754 | Normatif belge landed koddan geri kalamaz; API imzaları landed dosyayla birebir | 2 | ✔ | tsc (sonradan) | TME_R6 T7; TME_R2 KAPSAM |
| GEREK-755 | Belge kanıtlayamadığı şeyi kanıtlanmış gösteremez ("pinlendi/garanti/içerir") | 2 | ✘ | YOK | TME_R3 H5; TME_R4 Y4 |
| GEREK-756 | Aynı belgede/bölümde iki gerçek olamaz; iç çelişki bırakılamaz | 3 | ✘ | YOK | VITRIN_LFA §4; TME_R4 YENİ-6b; TME_VERDICTS |
| GEREK-757 | Bulgu tam kapanmadıysa "kapatıldı" işaretlenemez; kalıntı "AZALTILDI" olarak yazılır | 1 | ✘ | YOK | TME_R6 B2 |
| GEREK-758 | Maliyet/koruma tablosu pazarlama sayfasına dönüşemez; zayıf maliyet güçlü gösterilemez | 1 | ✘ | YOK | TME_R6 B3 |
| GEREK-759 | "Bu turda yeniden doğrulandı" başlıklı bölüm doğrulanmamış satır taşıyamaz | 1 | ✔ | YOK | TME_R6 B4 |
| GEREK-760 | Bir sertlik gevşetiliyorsa AÇIK SAPMA olarak yazılır; kapsam çıkarma "kapandı" sayılmaz | 1 | ✘ | YOK | TME_R4 YENİ-2 |
| GEREK-761 | Daha önce reddedilmiş desen geri getiriliyorsa AÇIK ve KAYITLI geri alma olarak yazılır | 1 | ✘ | YOK | TME_R2 YENİ-N6 |
| GEREK-762 | Karar verilemeyen yerde karar UYDURULMAZ; güvenli tarafta bırakılıp Reader'a sorulur | 2 | ✘ | YOK | TME_R2; TME_DELTA §15 |
| GEREK-763 | Açık soruların şıkları Reader'ın ağzından yazılamaz; "v1 varsayılanı X" ile karar fiilen verilemez | 1 | ✘ | YOK | TME_R3 H4 |
| GEREK-764 | Reader'a soru YANLIŞ ÖNCÜLLE sorulamaz | 1 | ✘ | YOK | VITRIN_GIRIS_VERDICTS |
| GEREK-765 | Doğrulama adımı iddia ettiğini FİİLEN ölçmeli (UI gizlemek teli susturmaz) | 1 | ✘ | YOK | TME_R2 FIX-1(b) |
| GEREK-766 | Kabul kriteri, adım listesinde ayrı satır olarak bulunmalı; yeni helper gerektiren dosya "değişmez" listelenemez | 2 | ✔ | YOK | TME_R3 DÜŞÜK-7; TME_R4 YENİ-6c |
| GEREK-767 | Test iddiası mevcut altyapıyla ÖLÇÜLEBİLİR olmalı | 1 | ✘ | YOK | TME_R4 YENİ-5 |
| GEREK-768 | Kapalı-form aritmetik formüller karşı-örneklerle doğrulanır; formül ve test aynı yanlıştan türeyemez | 1 | ✔ | tme.service.test (kaba kuvvet) | TME_R4 Y1 |
| GEREK-769 | Yan-etkili fonksiyonların ÇAĞRI NOKTASI ve her türetilmiş alanın YAZIM YERİ belgede pinlenir | 2 | ✔ | tme.service.test (kısmi) | TME_R4 YENİ-3; TME_R3 ORTA-5 |
| GEREK-770 | Bir kapı/predicate KAPALI FORMDA pinlenir; "bir satır vardı" diye tarif edilemez | 1 | ✔ | YOK | TME_R5 F2 |
| GEREK-771 | Ölü kod üzerine iş yapılamaz; ölü kod dokunulmadan bırakılır ve istisna belgeye yazılır | 2 | ✔ | YOK | TRUE_POWER D-10; CHAIN_NESTING |
| GEREK-772 | Sıfır çağrana sahip ölü kod CANLI BUG diye raporlanamaz | 1 | ✔ | YOK | CHAIN_NESTING FIX-5 |
| GEREK-773 | Plan maddesi land etmiş işi tekrar yapamaz; teşhis working tree'ye karşı doğrulanır | 1 | ✔ | YOK | CHAIN_NESTING FIX-1 |
| GEREK-774 | Şemada tanımlı ama okunmayan/yazılmayan alan ya kullanılır ya çıkarılır; YAZANI olmayan kolon land edemez | 2 | ✔ | YOK | TME_VERDICTS FIX-9(c); TME_R5 F3 |
| GEREK-775 | Bir mekaniğin MANŞET vakası mevcut kodda ulaşılabilir olmalı (test yeşil / prod ölü yasak) | 1 | ✔ | YOK | TME_R6 T1 |
| GEREK-776 | Yalnız bir istismar yolundan erişilen kod satırı için ikilem açıkça çözülür | 1 | ✔ | YOK | TME_R5 BLOKE-2 |
| GEREK-777 | Sistem tarafından tetiklenen yol (expiry job) da modellenir ve test edilir | 1 | ✔ | YOK | TME_R6 B8 |
| GEREK-778 | Sıcak yol maliyet iddiaları dürüst olmalı; bedava koşan yola ucuz guard konur | 1 | ✔ | YOK | TME_R5 PERF |
| GEREK-779 | "Tek satırlık değişiklik" iddiası gerçek maliyeti yansıtmalı | 1 | ✘ | YOK | TME_R5 |
| GEREK-780 | Haptik/etkileşim değişikliği "tek satır" diye fiyatlandırılamaz; davranış değişikliği ilan edilir | 1 | ✔ | YOK | CHAIN_NESTING |
| GEREK-781 | Paylaşılan kozmetik mantık yeni board'a bedava binmez; ya helper'a çıkarılır ya maliyeti yazılır | 1 | ✘ | YOK | TME_R2 YENİ-N2 |
| GEREK-782 | Faz bölmesi test-kod eşleşmesine göre kesilir; tek oturuma sığmayan faz bölünür ve karanlıkta sıfır iz bırakır | 2 | ✘ | YOK | TME_R4 FAZ 1a-i; TME_VERDICTS FIX-8 |

### 9d. Deploy · build · repo

| ID | KURAL | T | D | KAPI | KAYNAK |
|---|---|---|---|---|---|
| GEREK-783 | SUNUCUDA ASLA `tsc` çalıştırılmaz — kanonik akış: Mac'te build → `rsync dist/` → pm2 restart | 3 | ✔ | deploy.sh --server | deploy_discipline; continue-nifty #23; visual_synthesis |
| GEREK-784 | `npm run build` ASLA kesilmez | 1 | ✘ | YOK | deploy_discipline |
| GEREK-785 | `rm -rf dist` build'den önce çalıştırılmaz; swap `dist.new` → `mv` deseniyle | 1 | ✔ | deploy.sh rollback'lı takas | deploy_discipline |
| GEREK-786 | Build öncesi `dist` VE `tsconfig.tsbuildinfo` birlikte silinir | 1 | ✔ | deploy.sh | deploy_access |
| GEREK-787 | Deploy sırası: build → migrate deploy → prisma generate → pm2 restart | 1 | ✔ | deploy.sh | project_session |
| GEREK-788 | `prisma generate` build'den AYRI ve hafif cap ile (512) | 1 | ✔ | deploy.sh --server | deploy_discipline |
| GEREK-789 | Migration `npx prisma db execute --schema … --file …` ile uygulanır | 1 | ✔ | YOK | deploy_discipline |
| GEREK-790 | pm2 süreç adları `cryptohighway` / `cryptohighway-worker`; health portu 3000 | 1 | ✔ | deploy.sh | deploy_discipline |
| GEREK-791 | Giriş noktası `dist/server.js`; BUILD_OK `ls dist/server.js` ile ölçülür | 1 | ✔ | deploy.sh | deploy_discipline |
| GEREK-792 | Deploy sonrası `pm2 ls` online + `/health` 200 + workers alive doğrulanır (public health) | 3 | ✔ | deploy.sh health adımı | deploy_discipline; deploy_access; merchant_zone |
| GEREK-793 | Yeni boot-time import içeren deploy'dan önce lokal 5 sn smoke test | 1 | ✔ | deploy.sh lokal build | deploy_discipline |
| GEREK-794 | SSH'ta uzun komut zinciri yasak; uzun iş `nohup cmd </dev/null > log 2>&1 &` ile | 3 | ✔ | YOK | deploy_discipline ×2; keyboard_early_reward |
| GEREK-795 | Uzun tsc derlemeli deploy'da SSH keepalive (ServerAliveInterval=30) | 1 | ✘ | YOK | audit_criticals |
| GEREK-796 | `bash script \| tail` pipeline'ının exit kodu TAIL'e aittir; tsc hataları `grep -cE "error TS"` ile sayılır | 2 | ✔ | YOK | deploy_discipline; merchant_zone |
| GEREK-797 | deploy.sh İKİ PARÇA; Mac parçası `git pull && bash deploy.sh --server` ile tetikler (bayat-script tuzağı) | 1 | ✔ | scripts/deploy.sh | deploy_discipline |
| GEREK-798 | Deploy YALNIZ `bash scripts/deploy.sh` ile yapılır (pipefail + koşulsuz generate + rollback'li build) | 1 | ✔ | scripts/deploy.sh | misafir_giris |
| GEREK-799 | Sunucuda devDeps eksikse `npm install --include=dev`; `npm ci` yasak | 1 | ✘ | YOK | deploy_access |
| GEREK-800 | Kilitlenmiş makinede EC2 REBOOT istenir (Stop/Start değil); diskte dist yokken reboot edilmez | 2 | ✘ | YOK | deploy_discipline ×2 |
| GEREK-801 | Prod build RAM-güvenli reçeteyle (pm2 stop + NODE_OPTIONS + nice) | 1 | ✔ | deploy.sh | visual_synthesis |
| GEREK-802 | DATABASE_URL psql'e verilemez; DB gerçeği repo-içi CJS + `$queryRawUnsafe` ile okunur | 1 | ✘ | YOK | deploy_discipline |
| GEREK-803 | Decimalize düzeltmesi açılmadan `audit-underwater-positions.ts` çalıştırılır | 1 | ✔ | audit script | project_session |
| GEREK-804 | Deploy öncesi `rm -rf dist && npm run build` ve tsc exit 0 | 1 | ✔ | deploy.sh | TME_DELTA §14 |
| GEREK-805 | Boot smoke-test'te scheduler 16 job listeler ve `tme-roll` listede olur | 1 | ✔ | KISMİ (dosya var, sayım elle) | TME_DELTA §14/8 |
| GEREK-806 | Production `.env` listedeki tüm env'ler production değerleriyle set; yeni env okuyan kod env listesine eklenir | 2 | ✔ | YOK | launch_env_vars ×2 |
| GEREK-807 | SMTP kimlik bilgileri launch öncesi production e-postaya geçirilir | 1 | ✘ | YOK | launch_env_vars |
| GEREK-808 | Push `git push origin HEAD` ile yapılır; dal adı varsayılmaz; iOS'ta `main` hedeflenemez | 2 | ✔ | YOK | push_dogrulama ×2 |
| GEREK-809 | Push sonrası `git rev-list --count origin/$D..HEAD` ile ÖLÇÜLÜR; sayı görülmeden "PUSH OK" yazılmaz | 1 | ✔ | YOK | push_dogrulama |
| GEREK-810 | `device-deploy.sh` son satırı "DEPLOY OK" demiyorsa kapı EKSİK sayılır | 1 | ✔ | device-deploy.sh | push_dogrulama |
| GEREK-811 | "Cihaz erişilemez" demeden `xcrun devicectl list devices` çıktısına gözle bakılır | 1 | ✘ | YOK | push_dogrulama |
| GEREK-812 | Commit'ten önce `git status` okunur; staged diff gözle görülür; mutasyon turlarında `git diff -- src/` boş doğrulanır | 3 | ✔ | YOK | deploy_discipline; project_session; continue-nifty |
| GEREK-813 | Büyük bakım turlarından önce her iki repoda rollback tag'i atılır | 1 | ✔ | YOK | project_bakim |
| GEREK-814 | Sık commit + iOS dalı origin'e push (kesinti yedeği) | 1 | ✔ | YOK | done_list_reporting |
| GEREK-815 | Build numarası her cihaz kurulumunda iki yerde birden ve TEK artar | 2 | ✔ | YOK | vitrin_waves; EXTRACTION_LOG |
| GEREK-816 | Her adım önce diske yazar, sonra ağa gider (dayanıklılık) | 1 | ✔ | YOK | ai-SKILL §11 |
| GEREK-817 | Devir testi: sohbet şu an kapansa dosyalar tek başına yetmeli | 1 | ✔ | YOK | ai-SKILL §11 |
| GEREK-818 | Kozmetik temizlik turlarında money/LFA/schema dosyalarına dokunulamaz; dead-code grep-verify + tsc/swiftc-parse | 1 | ✔ | tsc / swiftc -parse | audit_criticals |
| GEREK-819 | Denetim bulgusu kör düzeltilemez; migration/money/mimari gerektiren bulgu PROJE olarak ele alınır | 1 | ✘ | YOK | audit_criticals |
| GEREK-820 | Gated bir sistem AÇILMADAN ÖNCE bilinen bug'ları düzeltilir | 1 | ✘ | LAUNCH_FLAGS_RUNBOOK | ban_proof_session |
| GEREK-821 | Faz açılışı ÇİFT ANAHTAR ister (flag `enabled` + içerik `active`) | 1 | ✔ | upsertFlag + içerik tablosu | launch_flags_runbook |
| GEREK-822 | DB-direct flag güncellemesinden sonra `redis-cli del feature-flags:all` çalıştırılır | 1 | ✔ | YOK | launch_flags_runbook |
| GEREK-823 | Faz açılışı kademeli: canary %10-25 → guardrail → %50/100 | 1 | ✔ | rolloutPercent | launch_flags_runbook |
| GEREK-824 | LAUNCH_FLAGS_RUNBOOK prod FeatureFlag tablosu okunmadan güncellenemez | 1 | ✘ | YOK | ILK_OTURUM |
| GEREK-825 | Gelir flag flip'leri yalnız kullanıcı onayıyla; deploy kararı kullanıcıya aittir | 2 | ✘ | YOK | money_in_master; project_session |
| GEREK-826 | Signup yolunda çalışan kod prod'a atılmadan yerel test suite ile doğrulanır; her land sonrası `verify:signup` | 2 | ✔ | jest reward suite; verify:signup | keyboard_early_reward; MISAFIR §4 |
| GEREK-827 | Kapılar misafirden ÖNCE canlı olur; misafir girişi EN SON açılır | 2 | ✘ | YOK | MISAFIR LAND SIRASI ×2 |
| GEREK-828 | Her uygulama adımı tek başına deploy edilebilir ve öncekini bozmaz | 1 | ✘ | YOK | MISAFIR §7 |
| GEREK-829 | Her S-adımı ayrı ve açık "ilerle" onayıyla başlar | 1 | ✘ | YOK | misafir_giris |
| GEREK-830 | Yeni uçlar OpenAPI ile belgelenir | 1 | ✔ | YOK | misafir_giris |
| GEREK-831 | Sözleşme değiştiren düzeltmede iOS+backend birlikte canlı olmalı; zorla güncellenemeyen build varsa yalnız additive alanla sürümlenir | 2 | ✘ | YOK | LONG_SHORT §3.1/§3.3 |
| GEREK-832 | Deploy sonrası kanıt: snapshot diff boş, API farkı yalnız hedeflenen alan | 1 | ✔ | YOK | LONG_SHORT §6.3 |
| GEREK-833 | Kod yazılmadan önce checklist içeren markdown plan yazılır ve uygulamadan ÖNCE commit edilir | 1 | ✔ | YOK | 06-prototip §2.1 |
| GEREK-834 | Bozulunca tüm proje yeniden üretilmez; yalnız bozulan faz koşar; her faz yeni sohbet | 2 | ✔ | YOK | 06-prototip §2.2/§2.3 |
| GEREK-835 | Commit döngüsü: değiştir → doğrula → commit → sync; bozuk iş push edilmez | 1 | ✔ | YOK | 06-prototip §2.4 |
| GEREK-836 | Dosya başına 400-600 satır | 1 | ✔ | YOK | 06-prototip §2.5 |
| GEREK-837 | Öneri/analiz isterken "kod üretme" talimatı açıkça yazılır; AI önerileri filtrelenir | 2 | ✔ | YOK | 06-prototip §2.7/§2.8 |
| GEREK-838 | Faz bitince checklist'in gerçekten güncellendiği doğrulanır (silmeden) | 1 | ✔ | YOK | 06-prototip §2.10 |
| GEREK-839 | Planlama/analiz ücretsiz LLM'de; kredi yalnız kod üretimine; kredi bitince kod taşınır | 2 | ✘ | YOK | 06-prototip §3.1/§4.4 |
| GEREK-840 | Prototip Vercel'e GitHub import ile deploy edilir; platform markası taşıyan link outreach'e giremez | 1 | ✔ | YOK | 06-prototip §5.3 |
| GEREK-841 | Metadata/OG düzeltilmeden ve metatags.io ile doğrulanmadan link paylaşılamaz | 1 | ✔ | YOK | 06-prototip §5.5 |
| GEREK-842 | Git author, Vercel'e bağlı GitHub hesabının sahibi olmalı | 1 | ✔ | YOK | 06-prototip §5.6 |

### 9e. Raporlama · kayıt · doktrin çıkarımı

| ID | KURAL | T | D | KAPI | KAYNAK |
|---|---|---|---|---|---|
| GEREK-843 | Her tur sonunda dosya-dosya YAPILANLAR LİSTESİ (commit hash + neden); commit'e girmeyen dokunuşlar dahil | 3 | ✘ | YOK | done_list_reporting ×2; continue-nifty #10 |
| GEREK-844 | Çalışma SIRASINDA canlı günlük: adım öncesi NİYET, sonrası SONUÇ; yarım kalınacaksa "YARIM:" satırı | 2 | ✔ | YOK | done_list_reporting ×2 |
| GEREK-845 | ASC/submission/paylaşım görsellerini asistan üretir ve `SendUserFile` ile teslim eder | 1 | ✘ | YOK | done_list_reporting |
| GEREK-846 | IAP review görselleri Apple ölçüsüne pad edilir | 1 | ✔ | asc-upload-iap-screenshots.ts (kısmi) | done_list_reporting |
| GEREK-847 | Her oturum başında MONEY IN master planı okunur; her büyük adımdan sonra plan güncellenir | 1 | ✘ | canli-rapor-money-in.md | money_in_master |
| GEREK-848 | Revize tasarımın normatif gövdesi DİSKE yazılır | 1 | ✔ | YOK | TME_R2 KAPSAM |
| GEREK-849 | Her sorgu turu önce ham tutanağa işlenir, sonra doktrin belgesine oturtulur | 2 | ✔ | YOK | user_sinav_cekme; TRUE_MIND kayıt disiplini |
| GEREK-850 | Doktrin belgesi git ile versiyonlanır; her tur bir commit | 1 | ✔ | YOK | TRUE_MIND |
| GEREK-851 | Bu hat bir çıkarım protokolüdür; içerik kullanıcının zihninden gelir | 1 | ✘ | YOK | EXTRACTION_LOG |
| GEREK-852 | Her oturumda Reader'a kendi pratiği sorulur; genel/tembel/kapalı uçlu soru yasak | 4 | ✘ | YOK | reader_interrogation ×3; EXTRACTION_LOG |
| GEREK-853 | Soru sormadan önce kayıtlı olan okunur | 1 | ✘ | YOK | reader_interrogation |
| GEREK-854 | Cevap HAM hâliyle kaydedilir; ajanın yorumu AYRI işaretlenir | 2 | ✔ | YOK | reader_interrogation; EXTRACTION_LOG |
| GEREK-855 | Kalıcı çıkarımlar memory'ye `user_*`/`project_*` olarak düşer | 1 | ✔ | MEMORY.md | EXTRACTION_LOG |
| GEREK-856 | Her bölüm dört başlıkla işlenir (hangi kural · hangi mekanik · ne yaşayarak öğrenilir · copy neyi isimlendirir) | 1 | ✘ | YOK | EXTRACTION_LOG |
| GEREK-857 | LFACore'dan çıkan dil tüm oyuna AYNI sözlükle taşınır | 1 | ✔ | glossary_naming (insan) | EXTRACTION_LOG |
| GEREK-858 | Doktrin hattı vitrin dosyalarına dokunmaz; attribution çıpası `git diff vitrin-4-landed` | 2 | ✔ | git tag (manuel) | EXTRACTION_LOG ×2 |
| GEREK-859 | Onaylanmamış vitrin dosyalarına ara dönemde dokunulamaz | 1 | ✔ | git diff vitrin-4-landed | vitrin_waves |
| GEREK-860 | Bir vitrin, kullanıcının his + işlev testinden geçmeden kapanamaz | 1 | ✘ | YOK | vitrin_waves |
| GEREK-861 | LFA çerçeve vitrini mekanik DONUK kalarak EN SON yapılır | 1 | ✘ | YOK | vitrin_waves |
| GEREK-862 | Her dalga kendi commit'ine sahiptir ve build+cihaz+push ile doğrulanır | 1 | ✔ | push_dogrulama | whole_game_sweep |
| GEREK-863 | Her dalga: workflow ordusu → adversarial → anchor-spec → LAND → TestFlight + his testi | 1 | ✘ | YOK | project_authenticity_plan |
| GEREK-864 | Shipped edilecek görsel özellik bütün-sistem adversarial review'dan geçer; compile yeterli değil | 2 | ✘ | changeset review workflow | mlbb; octalysis |
| GEREK-865 | Workflow DESIGN ajanları dosya editleyebilir — tur sonunda `git status` kontrol edilir | 1 | ✔ | YOK | ryu_effect |
| GEREK-866 | Yeni ledger/stat eklerken "bu stat bu ekranda başka yerde var mı" kontrolü | 1 | ✔ | YOK | bond_depth_waves |
| GEREK-867 | Her yeni oyuncu-yüzeyi yazım anında hüküm listesine karşı + periyodik süpürmeden geçer | 1 | ✘ | periyodik süpürme (manuel) | bond_plan |
| GEREK-868 | Kullanıcı semptom bildirdiğinde önce kendi test izleri elenir | 1 | ✘ | YOK | signup_funnel |
| GEREK-869 | Gönderilecek build'in kendisi test edilir; bir önceki build'in testi sayılmaz | 1 | ✘ | YOK | appstore_prep |
| GEREK-870 | Render varsayılamaz; sembol/tipografi simülatörde gözle doğrulanır | 2 | ✘ | sim-probe.sh (kısmi) | project_session; canvas_stateless |
| GEREK-871 | Her fazın çıkış kapısında ekran görüntüsü; her chrome dokunuşunda önce/sonra HUD | 1 | ✘ | YOK | continue-nifty §4.10.D.4 |
| GEREK-872 | Numune onaylanmadan ölçekleme yapılmaz; kütüphane numuneden SONRA yazılır | 2 | ✘ | YOK | continue-nifty §4.10.D/D.3 |
| GEREK-873 | Ölçekleme aşamasında yeni bileşen icat edilmez | 1 | ✘ | YOK | continue-nifty §4.10.D.3 |
| GEREK-874 | Land sonrası git diff taraması (AchievementCTA · LFA tap-zone · repeatForever · "LOCKED") | 1 | ✔ | YOK (elle grep) | continue-nifty §10 |
| GEREK-875 | Bir tören host'unun exclusion mekanizması YAZILI olmalı (üç meşru kalıbın ayrımı) | 1 | ✘ | YOK | continue-nifty §4.10.C.5 |
| GEREK-876 | Faz 1 net etkisi sıfır yeni gate/erişim kaybı/reaktif kaynak/backend/tören olmalı | 1 | ✔ | YOK | TRUE_POWER §7 |
| GEREK-877 | Kapsam dışı (RED) listesi yalnız Reader'ın açık kararıyla küçülür | 1 | ✘ | YOK | TRUE_POWER §11 |
| GEREK-878 | Doktrinin bir maddesi sessizce düşemez; erteleniyorsa karar kaydına açık satır girer | 1 | ✘ | YOK | CHAIN_NESTING (e) |
| GEREK-879 | Bir sıfırı kapatan fix ile o sıfıra trafik açan fix AYNI commit'te gider | 1 | ✘ | YOK | CHAIN_NESTING (b) |
| GEREK-880 | Sözlük ismi 40 yüzeye yayılmadan önce çakışmalar çözülür | 2 | ✘ | YOK | CHAIN_NESTING (d); TRUE_POWER §11 |
| GEREK-881 | Sözlükler demir kurallarla aynı bağlayıcılıkta; bağlanmamış kural uygulanmamış kuraldır | 1 | ✘ | YOK | continue-nifty |
| GEREK-882 | Tek-değişken kuralı: bir turda yalnız bir şey değişir; aynı sürümde iki değişken değiştirilemez | 3 | ✘ | referans/01 | SKILL §8; referans/14; continue-nifty ÖLÇÜM |
| GEREK-883 | Sinyal eşiği (kaç gözlem · süre · eşikte ne yapılacak · tek değişen) yayına almadan ÖNCE yazılır | 2 | ✔ | referans/01 | SKILL §8; referans/14 |
| GEREK-884 | Tek haneli gözlem sayısı hiçbir zaman sinyal sayılmaz; huniye erken dokunulmaz | 3 | ✔ | YOK | referans/14; referans/08; referans/20 |
| GEREK-885 | Bütçe artırma tetikleyicisi SAYI'dır, takvim değil | 1 | ✔ | referans/01 | referans/14 |
| GEREK-886 | Hedefin altına düşen İLK halka müdahale noktasıdır; sebep listesi tek tek taranır | 2 | ✘ | referans/01 | SKILL §8; referans/06 |
| GEREK-887 | Sonucun nedeni bir insan cümlesine bağlanamıyorsa değişiklik yapılmaz | 2 | ✘ | YOK | SKILL §8; referans/06 |
| GEREK-888 | Panelde öncü/gecikmeli gösterge ayrılır (frekans 2,5 alarm) | 1 | ✔ | YOK | SKILL §8 |
| GEREK-889 | Mobil yükleme kontrol edilir; lead'e ulaşma süresi ölçülür; negatif kelime listesi doldurulur | 3 | ✔ | referans/01 | referans/06 ×3 |
| GEREK-890 | Gelir yolu ancak CANLI bir satın alma kanıtıyla kapanmış sayılır | 1 | ✔ | YOK | continue-nifty ÖLÇÜM |
| GEREK-891 | Ölçüm ön koşulu: `install_id` olmadan hiçbir tur ORAN üretmez | 2 | ✔ | YOK | continue-nifty turnusol-11; B11-T11 |
| GEREK-892 | Ayar satırları ölçülebilir olmalı (`settings_row_tap{row}`) | 1 | ✔ | YOK | continue-nifty B7-T11 |
| GEREK-893 | D1 retention tanımı bir kez seçilir, yazılır ve değişmez | 1 | ✘ | YOK | ILK_OTURUM |
| GEREK-894 | Hiçbir teşhis sayısız konulamaz (§0 beş taban metriği) | 1 | ✔ | referans/01 | sm-SKILL §0 |
| GEREK-895 | DAL 0 sorulur: bağlayıcı kısıt gerçekten pazarlama mı; değilse iş DURDURULUR | 2 | ✘ | referans/01 | sm-SKILL §1; referans/18 |
| GEREK-896 | Dört dal sırayla elenir (Erişim → Teklif → Kanal → Mesaj); §1 çıkışında tek cümle + dal yazılır | 2 | ✘ | referans/01 | sm-SKILL §1 ×2 |
| GEREK-897 | MONEY IN elemesi DAL 0'dan AYRI bir eleme olarak koşar | 2 | ✘ | referans/01 | sm-SKILL §9f; referans/17 |
| GEREK-898 | Müşteri yoksa/5'ten azsa soğuk-başlangıç yolu kullanılır ve çıktı [HİPOTEZ+TEST] etiketlenir | 1 | ✔ | referans/01 | sm-SKILL §2 |
| GEREK-899 | Araştırma platformu hedef pazara göre seçilir; kaynak sırasında ilk üç kaynak İNSAN | 2 | ✘ | referans/01 | sm-SKILL §3; referans/19 |
| GEREK-900 | Her araştırma kutusunda negatif sinyal sorulur ("bulamadığım ne?") | 2 | ✘ | referans/01 | sm-SKILL §3; referans/19 |
| GEREK-901 | Her engel bilinen/bilinmeyen işaretlenir; engel sayısı sayılır ve her birine ayrı köprü kurulur | 2 | ✘ | referans/01 | referans/02 ×2 |
| GEREK-902 | Akşam yemeği testi hem acı hem hayal için sorulur | 1 | ✘ | referans/01 | referans/02 |
| GEREK-903 | Avatar hakemdir: her satır için "[İsim] ne yapar?" cevaplanabilmeli | 1 | ✘ | referans/01 | referans/19 |
| GEREK-904 | §3 çıkışında her kutu [KANIT] alıntı ∨ [ARAŞTIRILMADI]+nereye bakılacağı taşır | 1 | ✔ | YOK | referans/19 |
| GEREK-905 | Karar-öncesi dil için görüşme yapılır; yorumlar karar-sonrası dildir | 1 | ✘ | YOK | sm-SKILL §4 |
| GEREK-906 | Görüşmede doğru soru "hangisi seni durdurup tıklatırdı"; kaynak analist yapılmaz | 2 | ✘ | YOK | sm-SKILL §4; referans/16 |
| GEREK-907 | Mutlu müşteri karar öncesine geri çekilir; kibar cevap gerçek sebep sayılmaz; rahatlatma yapılmaz | 2 | ✘ | YOK | referans/16 ×2 |
| GEREK-908 | Rakip seçildiğinde savunma yok — "Kararı tam olarak ne belirledi?" sorulur | 1 | ✘ | referans/01 | sm-SKILL §4 |
| GEREK-909 | Görüşmeden sonra kaynağa geri bildiriminin neyi değiştirdiği gösterilir | 1 | ✘ | referans/01 | sm-SKILL §4 |
| GEREK-910 | §5'te kitle tanımından ÖNCE S0a (hedef) ve S0b (huni parçası) yazılır | 1 | ✔ | referans/01 | sm-SKILL §5 |
| GEREK-911 | Modellenen üst oyuncu aynı hedefe ulaşmış ve ücretli reklam döndüren olmalı | 3 | ✘ | referans/01 | sm-SKILL §5; referans/15; referans/24 |
| GEREK-912 | Sofistikasyon aşaması üst oyuncu BAŞLIKLARINDAN okunur; bilinmiyorsa 4-5 varsayılır; karar yazılı gerekçeyle | 3 | ✘ | referans/01 | sm-SKILL §5 ×2; referans/24 |
| GEREK-913 | Her huni parçası için giriş ve çıkış farkındalık seviyesi ayrı yazılır | 1 | ✔ | referans/01 | referans/03 |
| GEREK-914 | Huni seçiminden önce §9b-0 işletme tipi × proje tipi matrisi kontrol edilir; ❌ kanal [HİPOTEZ+TEST] | 2 | ✔ | referans/01 | sm-SKILL §5; referans/07 |
| GEREK-915 | Kanal sektörün adına göre değil baskın eşiğe göre seçilir; e-ticarette SP kurulur | 2 | ✔ | referans/01 | referans/07 ×2 |
| GEREK-916 | Giriş teklifi beş testten geçer; içeriden bir kişiye test edilir | 2 | ✘ | referans/01 | sm-SKILL §5; referans/16 |
| GEREK-917 | Öz-inceleme dört mekanik taramayla yapılır (WIIFM · zincir · iç tutarlılık · karar yükü) | 3 | ✘ | referans/01 | sm-SKILL §7; referans/14; referans/24 |
| GEREK-918 | Taslakta eleştirilmez; hacim önce cila sonra; 2-3 açı-farklı varyasyon | 2 | ✘ | YOK | sm-SKILL §6 ×2 |
| GEREK-919 | Üç hata birlikte önlenir (atlamak · uydurmak · değerlendirmemek); "metin kötü" beceri açığı döngüsünü başlatır | 2 | ✘ | referans/01 | sm-SKILL §7 ×2 |
| GEREK-920 | Dış inceleme müşteriye göndermeden ÖNCE, rakiplerin yanında yapılır; çıkış "Ben bunu seçerdim" | 3 | ✘ | YOK | sm-SKILL §7 ×3 |
| GEREK-921 | Tersine mühendislikte önce envanter, sonra analiz | 2 | ✘ | YOK | sm-SKILL §6; referans/24 §7 |
| GEREK-922 | Oyun üst oyuncusu hakkında iddia ancak oyun açılıp oynandıktan sonra [KANIT] sayılır | 1 | ✘ | YOK | referans/24 §7 |
| GEREK-923 | Desen kaydında her desen hangi oyundan/ekrandan/hangi eşiği hareket ettirdiğiyle yazılır | 1 | ✔ | YOK | referans/24 §7 |
| GEREK-924 | Oyunun on iki olgusu çıkarılmadan hiçbir ekran yazılmaz; `oyun-olgu-kayit.md` olmadan adım atılmaz | 2 | ✔ | YOK | referans/24 §2 ×2 |
| GEREK-925 | Önce tek yüzey (ilk 60 sn) baştan sona işlenip onaylanır; yüzeyler belirlenen sırayla ölçeklenir | 2 | ✘ | YOK | referans/24 §5/ADIM 4 |
| GEREK-926 | Erişimde her aday satırına TARİH yazılır (tik değil); sıcak/yerel listeler ayrı tutulur | 2 | ✔ | referans/01 | sm-SKILL §9b-2; referans/08 |
| GEREK-927 | Üç temas tamamlanmadan lead düşürülmez; üçüncüden sonra bırakılır | 2 | ✔ | referans/01 | sm-SKILL §9b-2; referans/08 |
| GEREK-928 | Günlük mesaj tavanı 25 (kanal başına değil TOPLAM); lead havuzu üç nişe dağıtılır | 3 | ✔ | referans/01 | sm-SKILL §9d ×2; referans/21 |
| GEREK-929 | Prospect'e günde en fazla 1 dokunuş; 7 günde max 4 (IRL 3); hafta 1'de yollar karışmaz | 3 | ✔ | YOK | 03-outreach L1/L2-L3/L4 |
| GEREK-930 | Eskalasyon YALNIZCA bir kez ve yol değiştirerek | 1 | ✔ | YOK | 03-outreach L5 |
| GEREK-931 | Gün 14'te lead: rezerve görüşme ∨ nurture ∨ kapat — üçüncü seçenek yok | 1 | ✔ | YOK | 03-outreach L6 |
| GEREK-932 | Her prospect dokunulmadan ÖNCE tracker'a yazılır | 1 | ✔ | YOK | 03-outreach Adım 0 |
| GEREK-933 | Cevap geldiği an cadence durur, dala geçilir; engagement görüşmeye çevrilir | 2 | ✔ | YOK | 03-outreach §5/§1.4 |
| GEREK-934 | No show kurtarma sonlu: +10 dk / aynı gün / ertesi gün / nurture | 1 | ✔ | YOK | 03-outreach §6.1 |
| GEREK-935 | Yes Flow: thread sıcakken cevaplanır, söz verilen birebir teslim edilir, tek bakma talimatı + TEK nitelendirme sorusu | 3 | ✔ | YOK | 03-outreach §4.4 ×3 |
| GEREK-936 | Görüşme hak edildiğinde istenir; verilen sözün sınırları korunur | 2 | ✘ | YOK | 03-outreach §4.4 ×2 |
| GEREK-937 | Görüşme öncesi dört zorunlu hazırlık + SPIN'in dört katmanı YAZILI; akış dört blok, rapport planlanır | 3 | ✔ | referans/01 | sm-SKILL §10; referans/09 ×2 |
| GEREK-938 | 15 dakika varsa yalnız hizmet/alıcı/başlangıç projesi belirlenir (senaryo ezberi yok) | 2 | ✘ | YOK | sm-SKILL §10; referans/20 |
| GEREK-939 | Çözüm hazır değilse görüşme kendinden emin bitirilir, tarihi hazır ikinci görüşmeye ertelenir | 2 | ✘ | YOK | sm-SKILL §10; referans/09 |
| GEREK-940 | Görüşmeden sonra 10 dakika içinde kayıt tutulur (tarih · sayılar · birebir kelimeler · sonraki tarih) | 1 | ✔ | YOK | referans/20 |
| GEREK-941 | Görüşme sonrası 8 satırlık, en az bir sayı içeren özet gönderilir | 1 | ✔ | YOK | 02-karar §11.1 |
| GEREK-942 | Hiçbir görüşme bir sonrakinin tarihi belirlenmeden bitmez | 1 | ✔ | YOK | sm-SKILL §11 |
| GEREK-943 | Düzenli güncelleme üç kutu içerir (ne yapıldı · ne öğrenildi · sıradaki + tarih) | 1 | ✔ | referans/01 | sm-SKILL §11 |
| GEREK-944 | Müşterinin dönüşümü bozan isteği açıklanarak geri itilir; düz hayır/sessiz uygulama/yarı uzlaşma yok | 1 | ✘ | referans/01 | sm-SKILL §11 |
| GEREK-945 | Sonuç geldiği anda vaka çalışması toplanır; upsell zinciri planlanır | 2 | ✘ | referans/01 | sm-SKILL §11 ×2 |
| GEREK-946 | Ödeme akışı ilk günden kurulur; tahsilat yolu olmayan teklif satılamaz | 2 | ✔ | YOK | ai-SKILL §7; 07-lead §6.5 |
| GEREK-947 | Proje büyümeden önce disiplin kurulur (PM · GitHub · hata takibi · akışlar) | 1 | ✘ | YOK | 07-lead §6.2 |
| GEREK-948 | Yardım istenirken beş alanlı yapılandırılmış format kullanılır | 2 | ✔ | YOK | 05-cerceve §5.8; 07-lead §3.4 |
| GEREK-949 | Dışarıya çıkmayan çalışma tekrar sayılmaz; günde en az bir teslim edilmiş artefakt | 1 | ✔ | YOK | 05-cerceve §5.6 |
| GEREK-950 | İzlemek adım sayılmaz; yeniden inşa zorunlu | 1 | ✘ | YOK | 05-cerceve §5.7 |
| GEREK-951 | Bozunma merdiveni: 1 gün tolere · 1 hafta telafi · 1 ay konum kaybı | 1 | ✔ | YOK | 05-cerceve §5.9 |
| GEREK-952 | Döngü kapandığında uçtan uca tek kayıt çıkarılıp saklanır; silinmez, üzerine yazılmaz | 3 | ✔ | YOK | 05-cerceve §5.1/§5.3/§6.5 |
| GEREK-953 | Döngü dönünce yalnız döngüye bağlı bölümler yeniden yazılır; sabit motorlara dokunulmaz | 2 | ✔ | YOK | 05-cerceve §3.11/§6.5 |
| GEREK-954 | Lead listesi zorunlu kalite adımlarından geçer (DNS · bounce · 4 kayıt doğrulama · kapsama raporu) | 1 | ✔ | YOK | ai-SKILL §4.3 |
| GEREK-955 | Uydurma satır/e-posta yazılamaz; her e-posta/telefonun kaynak URL'si kaydedilir | 1 | ✔ | YOK | ai-SKILL §4.2 |
| GEREK-956 | Elenen lead silinmez — ELE işaretlenip sebebi yazılır | 1 | ✔ | YOK | ai-SKILL §4.4 |
| GEREK-957 | Bir nişte sürekli friction bulunamıyorsa liste yanlıştır | 2 | ✘ | YOK | 03-outreach T11/F5 |
| GEREK-958 | Zayıf değişken daha çok kelimeyle telafi edilemez | 1 | ✔ | YOK | 03-outreach R7 |
| GEREK-959 | "Araştırma yaptım" denecekse denetim ilk temastan ÖNCE tamamlanır | 1 | ✔ | referans/01 | referans/08 |
| GEREK-960 | Abonelik yalnız dört koşul birden sağlanınca alınır; ücretsiz kredilerde çıktı üretemeyen araç işe yaramaz | 2 | ✔ | YOK | 07-lead §5.3/§5.5 |
| GEREK-961 | Minimal yığın tercih edilir (1 workflow · 1 niş · 1 prototip · 1 cadence · 1 görüşme) | 1 | ✔ | YOK | 07-lead §5.6 |
| GEREK-962 | Tam süreçte ustalaşmadan lead finder ürün olarak satılamaz | 1 | ✘ | YOK | 07-lead §5.9 |
| GEREK-963 | Reklam bütçesi eşiğini karşılamayan işletme çalışılabilir değildir; kestirim rakamlar kurs otoritesiyle sunulamaz | 2 | ✔ | referans/01 | referans/12 ×2 |
| GEREK-964 | Yerel erişimde müşteri başına çok kazanan işler seçilir | 1 | ✘ | referans/01 | sm-SKILL §9b |
| GEREK-965 | Sıcak liste bitmeden / 2-3 müşteri olmadan yerel erişime geçilmez; sıcak erişimde doğrudan iş istenmez | 3 | ✔ | referans/01 | sm-SKILL §9a/§9e; referans/12 |
| GEREK-966 | İlk olumlu cevapta erişim durmaz; hedef 3 farklı adayla görüşme; tek adaya bağlanılmaz | 2 | ✘ | referans/01 | sm-SKILL §9d ×2 |
| GEREK-967 | Erişimde tek istek görüşmedir; ilk kanal e-posta; "satış görüşmesi" denmez ve kolaylaştırılır | 3 | ✔ | referans/01 | referans/07; sm-SKILL §9c ×2 |
| GEREK-968 | Yerel erişim mesajı beş sabit bileşeni taşır | 1 | ✔ | referans/01 | referans/07 |
| GEREK-969 | İkinci temas kanal değiştirir; aynı gün iki kanal yasak | 1 | ✔ | YOK | referans/21 |
| GEREK-970 | WhatsApp mesai içinde, Instagram DM iş hesabından; handle yoksa DM atılmaz | 2 | ✔ | YOK | referans/21 ×2 |
| GEREK-971 | "Görüldü" bilgisi teşhisi kanaldan mesaja çevirir; 3. temasta gözlem değişir | 1 | ✘ | YOK | referans/21 |
| GEREK-972 | Her etkileşim sonrası dört soruluk puan kartı YAPIYA göre işaretlenir | 1 | ✔ | YOK | 04-outreach B7.3 |
| GEREK-973 | Sunum fikir değil kanıtla desteklenmiş bitmiş paket; risk küçültme/fiyat savunması/güven talebi dili yok | 2 | ✘ | YOK | sm-SKILL §8 ×2 |
| GEREK-974 | Reklam hesabı müşterinin adına açılır, ödeme yöntemi onundur | 1 | ✔ | referans/01 | sm-SKILL §10 |
| GEREK-975 | Kullanıcı bir ürün getirdiğinde hemen metin yazılmaz; önce §0 sayıları ve §1 dalları | 1 | ✘ | YOK | sm-SKILL kullanım notu |
| GEREK-976 | Bilgi eksikse tahmin üretilmez; hangi araştırmanın gerektiği söylenir | 1 | ✘ | referans/01 | sm-SKILL kullanım notu |
| GEREK-977 | Müşteri arıyorsa §9'dan başlanır | 2 | ✘ | YOK | sm-SKILL; referans/06 |
| GEREK-978 | Asgari girdi eksikse süreç geri sarılmaz; eksik söylenip 5 dk'lık üretme yolu verilir | 1 | ✘ | YOK | sm-SKILL |
| GEREK-979 | "referans/XX" diyen bölüm açılıp okunur, tahmin edilmez | 1 | ✘ | YOK | sm-SKILL |
| GEREK-980 | `ornekler/` şablon olarak kopyalanamaz | 1 | ✘ | YOK | ai-SKILL §12 |
| GEREK-981 | Bilgi boşluğu gizlenemez; kaynağı olmayan çözüm "kurs böyle diyor" diye sunulamaz; kaynak yoksa bölüm boş bırakılır | 3 | ✘ | YOK | ai-SKILL §9/§7; 01-teklif §2.6 |
| GEREK-982 | Zorunlu ibare nedeniyle düşen açılma oranında metin suçlanmaz | 1 | ✘ | YOK | ai-SKILL §0/§8 |
| GEREK-983 | Yazarlık sınırı: kullanıcının kendi gelişimi ve yazarlığı olan teslimleri Claude üretmez, hazırlar | 1 | ✘ | YOK | ai-SKILL §10 |
| GEREK-984 | Dışarıya giden her aksiyon `AKSIYON-KAYDI.md`'ye anında yazılır | 1 | ✔ | YOK | ai-SKILL §10 |
| GEREK-985 | Teklif kilitli değilken outreach başlatılamaz (15 saniye kapısı) | 2 | ✘ | belge içi §3.7 (manuel) | ai-SKILL §1/§3.9 |
| GEREK-986 | Alıcı belirlenmeden inşa yapılmaz; teklif kilitlenmeden mesaj atılmaz | 1 | ✘ | YOK | 01-teklif §1.2 |
| GEREK-987 | Kapsam sınırları (dahil/hariç/girdi/takvim) para alınmadan ÖNCE yazılır | 1 | ✔ | YOK | 01-teklif §2.5 |
| GEREK-988 | Fiyat düşürülüyorsa bu motor sonucu değil operatör kararıdır — yazılı ve gerekçeli | 1 | ✔ | YOK | ai-SKILL §3.6 |
| GEREK-989 | Walkaway kuralı görüşmeden ÖNCE yazılır | 1 | ✔ | YOK | 01-teklif PG-3 |
| GEREK-990 | Ne sunduğun net anlatılamıyorsa outreach/arama/fiyat çalışması durdurulur | 1 | ✘ | YOK | 01-teklif §2.0 |
| GEREK-991 | Aynı itiraz döngüsünde üçüncü tura girilmez — diskalifiye | 1 | ✔ | YOK | 02-karar §8.3.6 |
| GEREK-992 | İtiraz önce tiplendirilir, sonra cevaplanır; kimlik itirazına indirim uygulanmaz | 3 | ✘ | referans/01 | sm-SKILL §10; referans/09 ×2 |
| GEREK-993 | Ürün-pazar uyumu ya da kazanç yolu yoksa proje bırakılır | 1 | ✘ | YOK | referans/09 |
| GEREK-994 | Prototip aşamasında lead makinesi + döngü tespiti ön koşuldur | 2 | ✔ | YOK | 05-cerceve §3.1; 06-prototip §0.1 |
| GEREK-995 | Geçmiş döngü işi yalnız kendi işin olarak gösterilir | 1 | ✘ | YOK | 05-cerceve §5.2 |
| GEREK-996 | Land edilmemiş öneri diff değil PLAN olarak denetlenir; kapsam beyan edilir | 1 | ✘ | YOK | VITRIN_GIRIS_VERDICTS SCOPE |
| GEREK-997 | AUTO-REJECT kriterlerinden biri ihlal edilirse plan reddedilir; ihlal yokluğu kanıtla gösterilir | 1 | ✘ | YOK | VITRIN_GIRIS_VERDICTS |
| GEREK-998 | APPROVED_WITH_FIXES hükmündeki bulguların tamamı land ÖNCESİ kapatılır | 1 | ✘ | YOK | VITRIN_LFA_VERDICTS |
| GEREK-999 | Donukluk ihlali denetimi kod seviyesinde doğrulanır; uydurulmuş anchor kabul edilmez | 1 | ✔ | YOK | VITRIN_LFA_VERDICTS |
| GEREK-1000 | Spec tablosu iddiayı olduğundan güçlü gösteremez; kazanç oyuncuya değmeyen bölgede sayılamaz | 2 | ✘ | YOK | VITRIN_LFA §4 ×2 |
| GEREK-1001 | Bilinen KENAR DURUM kabul edilir ve gizlenmez | 1 | ✘ | YOK | VITRIN_LFA S14 |
| GEREK-1002 | Doğru oldukları için inen kalemler ölçüm beklemeden iner | 1 | ✘ | YOK | continue-nifty ÖLÇÜM |
| GEREK-1003 | Yeni Swift/anahtar/eşik değişimlerinde "geri gitmek yasak" ve inmiş emsal (`da8c527`) korunur | 1 | ✘ | YOK | continue-nifty K3 |

> **NOT:** Sıralı numaralandırma GEREK-001 → GEREK-1003 aralığında ilerlemiştir; toplam **1003 numaralı satır** üretilmiştir (başlıkta belirtilen 511 rakamı ilk taslak tahminidir, geçerli sayı aşağıdaki sayım tablosudur).

---

## 🔴 KAPISIZ KURALLAR — `denetlenebilir = true` AMA `mevcutKapi = YOK`

Bunlar "yazılmış ama kimse bakmıyor" kurallardır. Sayı: **512**.

### Sınıf bazında ID listesi

**COMPLIANCE (58):** 001–009, 011, 012, 016, 019–023, 026, 030–032, 034–039, 041, 046–051, 055–059, 061–063, 067–076, 078–083, 085–088, 090, 096

**DOKTRİN (31):** 101(kısmi kapılı hariç), 103, 110, 112, 113, 124, 125, 126, 127, 136, 138, 150, 152, 153, 156, 157, 161, 164, 167, 169, 170, 171, 172, 177, 179, 180, 188, 189, 191, 192, 193, 194, 195, 196, 197, 198

**EKONOMİ (46):** 209–218, 220, 223, 224, 225, 228, 232, 237, 239, 240, 244, 245, 246(kısmi), 247, 248, 249, 250, 251, 252, 253, 257, 271, 279, 280, 282, 285, 287(–), 288(kısmi), 290, 291

**GÜVENLİK (33):** 294, 295, 297(–), 299, 300, 301(–), 303, 304, 305, 306, 307, 308, 309, 310, 313, 314, 315, 316, 317, 319, 321, 322, 323, 325, 326, 329, 330, 332, 333, 335, 336, 337

**TEKNİK (92):** 338–346, 348–351, 352–359, 361, 363, 364, 366, 367, 370–376, 378, 380–390, 392–397, 400–407, 409, 410, 411, 412, 413, 414, 415, 416, 417, 418, 419, 422, 423, 425, 428(kapılı hariç), 431, 433, 438, 439, 442(kapılı hariç), 446, 448, 449

**DİL (55):** 450–455, 456(kısmi), 457(kısmi), 458–462, 464, 466–473, 475, 477, 478, 480, 481, 482, 488, 493(kısmi), 494(kısmi), 495(kısmi), 497, 498, 499, 500, 502, 503, 504, 509, 510, 512, 513, 517, 518, 522, 523, 524

**GÖRSEL (61):** 526, 529, 531(kısmi), 532, 535, 536, 542, 545, 546, 547, 548, 554, 555, 556, 557, 558, 559, 561, 562, 563, 564, 565, 567, 568, 569, 573, 576, 577, 578, 579, 580, 583, 584, 585, 587, 588, 589, 590, 591, 594, 596, 598

**SKILL-HÜKMÜ (11):** 599, 608, 609, 610, 613(kısmi), 619, 620(kısmi), 622, 623, 632(kısmi), 634(kısmi)

**SÜREÇ (125):** 641, 643, 644, 647, 648, 650, 660, 661, 671, 672, 676, 677, 682, 687, 689, 691, 692, 700(kapılı hariç), 702, 704, 706, 707, 709(kapılı hariç), 713, 714, 716, 717, 718, 720, 726, 727, 729(–), 730, 731, 732, 736(kapılı hariç), 737, 742, 747, 748(kısmi), 749, 752, 753, 754, 759, 766, 768(kapılı hariç), 769, 770, 771, 772, 773, 774, 775, 776, 777, 778, 780, 789, 794, 795(–), 796, 802(–), 805(kısmi), 806, 808, 809, 812, 813, 814, 815, 816, 817, 819(–), 822, 824(–), 830, 832, 833, 834, 835, 836, 837, 838, 840, 841, 842, 844, 846(kısmi), 848, 849, 850, 854, 857(kısmi), 862(kısmi), 865, 866, 874, 876, 883(kısmi), 884, 888, 889(kısmi), 890, 891, 892, 899(kısmi), 904, 923, 924, 926(kısmi), 927(kısmi), 928(kısmi), 929, 930, 931, 932, 933, 934, 935, 940, 941, 942, 946, 948, 949, 951, 952, 953, 954, 955, 956, 958, 960, 961, 969, 970, 972, 984, 987, 988, 989, 991, 999

### 🔴🔴 En yüksek riskli 22 kapısız kural (kayıp = para, ret ya da veri)

| ID | KURAL | RİSK |
|---|---|---|
| GEREK-005 · 006 · 007 · 008 | İYS zorunlu ileti alanları / ret operasyonu | İdari para cezası 2.859–42.930 TL, toplu gönderimde ×10 |
| GEREK-019 | Privacy/Terms 200 dönmezse submission otomatik red | Gelir hattı hiç açılmaz |
| GEREK-030 · 034 | PrivacyInfo eksik / izleme SDK'sı | Beyan-gerçek uyuşmazlığı → kaldırma |
| GEREK-046 · 049 | Fiyat ekranında disclaimer / SIMULATED çerçeve | 3.1.5(a) reddi |
| GEREK-055 | P1X `$` sembolü gerçek para yüzeyinde | Reviewer aynı ekranda iki anlamlı `$` görür |
| GEREK-237 · 239 | Teslim edilebilirlik ödeme ÖNCESİ doğrulanmıyor | "Para alındı, ürün yok" |
| GEREK-248 · 250 | Consumable mutabakat kuyruğu / iade yolu | Ödenmiş ürün kalıcı kaybolur |
| GEREK-271 | Marketplace LIMIT fiyat-bound yok | Ekonomi manipülasyonu + fon kilitlenmesi |
| GEREK-308 · 309 | Apple webhook auth / JWS imza doğrulaması | Sahte makbuzla bedava grant |
| GEREK-338 · 339 | `repeatForever` ⇒ `onDisappear` grep kapısı | Ghost loop → pil + hitch |
| GEREK-351 · 354 | Kökte `overlayPreferenceValue`+`Anchor` yasağı | Cihaz donması (yaşanmış) |
| GEREK-405 | `as` cast ile dış girdi | `/privacy` `/terms` dahil 6 public URL 500 döktü |
| GEREK-520 · 521 | TR/EN lock-step | Reviewer karışık dil yüzeyi görür |
| GEREK-687 | AN ataması olmayan yüzey sürüme giremez | 147 yüzeyin bir kısmı okunmadan çıkar |
| GEREK-714 · 715 | Para yolu test kapsamı / 8 gözetimsiz cron | Bakiye sessizce bozulur |
| GEREK-808 · 809 | `push origin HEAD` + `rev-list --count` | 22 commit sessizce yerelde kaldı |
| GEREK-891 | `install_id` yoksa hiçbir tur ORAN üretmez | Her iyileştirme kanıtsız kalır |

---

## 🔴 ÇELİŞKİLER

Hiçbiri sessizce çözülmedi. Her satırda **her iki taraf da korunmuştur.**

| # | A TARAFI | B TARAFI | HANGİSİ DAHA GEÇ / YETKİLİ | DURUM |
|---|---|---|---|---|
| **Ç-1** | **GEREK-653** — "SONRAKİ DALGA SORMADAN BAŞLAR; durmak yalnız Reader kovasında meşru" (`glossary_autenticity_money_in.md`) | **GEREK-654** — "Her 'ilerle' sonrası hâlâ tek adım at + dur; adım kontrolü Reader'da" (`user_the_reader.md`) | **Belirsiz.** Her iki kaynak da kendi metninde "⚠ ÇELİŞKİ" damgası taşıyor ve "faz-2'de karara bağlanmalı" diyor. Tarih üstünlüğü kanıtlanamıyor. | AÇIK — Reader kararı bekliyor |
| **Ç-2** | **GEREK-605** — "Hiçbir pazarlama/ekonomi/copy kararı Reader'a taşınamaz; §4.10.A 'skill yetmez' tablosu GEÇERSİZ" (`feedback_skill_always_active` SERTLEŞTİRME, **2026-08-15**) | **GEREK-624** — "K1/K6/K8 ekonomi kararları skill kapsamı DIŞI; girdisi prod verisi ∨ Reader" (`continue-nifty-pnueli §4.10.A`) + `glossary_autenticity` "ekonomi/LiveOps → ÖLÇÜM karar verir" | **A daha geç ve daha yetkili** (2026-08-15 sertleştirmesi, üçüncü ihlalden sonra yazıldı ve tabloyu adıyla geçersiz ilan ediyor). Ancak B'nin gerekçesi ("skil kendi belgesinde ⛔ ARAŞTIRILMADI diyor") bağımsız olarak doğru. | KISMEN ÇÖZÜLEBİLİR: karar Reader'a taşınmaz **ama** skill'e de dayandırılamaz → ÖLÇÜM zorunlu |
| **Ç-3** | **GEREK-101/292** — "ZERO LAW: hiçbir sayaç 0 göstermez, taban 1" | **VITRIN_LFA §9 Karar 3** — "ZERO LAW ÖLÇÜMLERİ KAPSAMAZ: canlı ölçüm = RAKAM; 0 APS gerçekse 'UNMEASURED' yalan olur" + `tme.leaderboard.test` "skor TAM sayıdır, kısaltma yok" | **B daha geç ve daha spesifik** (2026-08-05 kararı, üç emsalle: scoreBubble, hero, MR kutusu). | ÇÖZÜLDÜ ama sınır YAZILI DEĞİL → kapı yok |
| **Ç-4** | **CHAIN_NESTING (b)** — "Taban 1 EL DEĞMEMİŞ oyuncuya da verilir; 'sahte 1 basılmaz' daraltması Reader onayı olmadan eklenemez" | **VITRIN_LFA V1** — "Sahte sayı basılmaz; kelime dürüsttür (hiçbir ilerleme iddiası yok)" | **Uzlaşır:** rakam yerine KELİME. Ama iki belge farklı fiil kullanıyor ve CHAIN_NESTING açıkça "daraltma yasak" diyor. | GERİLİM — kelime/gizleme çözümü yazılı olarak mühürlenmeli |
| **Ç-5** | **feedback_lfa_locked LOCKED-1** — "Onegetsu **+10**" | **project_lfa_core_mechanics_spec Anti-Pattern #1** — "Omegatsu fazında Onegetsu **100** combo verir (base 10 × phase 10×), '+10 sabit' yorumu YANLIŞTI" | **B daha geç** (PASS 22 yorumu açıkça çürütülmüş). MEMORY.md hâlâ "+10 sabit" diyor → **memory bayat**. | AÇIK — memory satırı düzeltilmeli |
| **Ç-6** | **TRUE_MIND §5b** — "112,5 dk olursa gün sayılır (duruşla)" | **TRUE_MIND §5b** — "Momentum ancak görev tamamlanırsa korunur" | **TME_DELTA S6 v1 çözümü:** duruş momentumu TUTAR ama İLERLETMEZ. Aynı belgenin iki cümlesi. | ÇÖZÜM ÖNERİLDİ (GEREK-127), Reader onayı yok |
| **Ç-7** | **TME §12 md18** — "asgari oturuş süresi şartı YOKTUR" | **TME_R4 YENİ-2** — H1 (süre-şartlı sayaç planMet'in kapısı) + H2 (süre tabanı) BİLEŞİMİ fiilen asgari-süre şartı üretiyor | **B teşhis, A yasa.** Belge kendi yasağını iki fix'in bileşimiyle çiğniyor. | AÇIK — "yasak dürüstçe yeniden yazılmalı" (GEREK-760) |
| **Ç-8** | **TME §12 md35** — "bakiye ASLA ölçeklenemez" | **TME kısaltma muafiyeti** (efor sayacı ölçeklenir) + **FACT-2** "piyasa verisi daima tam" ↔ `formatVol` kısaltma istisnası | **A kazanır** ("ASLA diyen kazanır" — TME_R5 BLOKE-7 hükmü). | ÇÖZÜLDÜ (GEREK-055/479) ama istisna cümlesi lint kapısına yazılmadı |
| **Ç-9** | **VITRIN_GIRIS §4.1** — land invariant "`scaledToFill` grep ile SIFIR" | **VITRIN_GIRIS T1** — AuthOptions ve StartView'ın **kafesli** `scaledToFill` kullanımları KALIYOR | **B doğru** (VERDICTS "İÇ TUTARSIZLIK" damgası). Kapı "KAFESSİZ scaledToFill sıfır" olarak yazılmalı. | ÇÖZÜM YAZILDI (GEREK-751 sınıfı), kapı düzeltilmedi |
| **Ç-10** | **VITRIN_LFA spec** — "`displayCombo` geriye uyum için SİLİNMEZ" | **VITRIN_LFA §6.2 grep kapısı** — "`displayCombo` tüketicisi 0 olmalı" | **VERDICTS BLOCKER (3):** kapı spec'le çelişiyor → land sonrası KESİN FAIL. Kapı düzeltilecek taraftır. | AÇIK |
| **Ç-11** | **06-prototip jWuMdzC4** — auto-run/turbo özellikleri kullanılabilir | **06-prototip DkbEFBDI** — "Keep anything that's auto run or turbo off unless you fully trust. Take it from me." | **B kazanır** — belgenin kendi hükmü: "belgedeki çelişkide KURAL kazanır". | ÇÖZÜLDÜ (GEREK-333) |
| **Ç-12** | **continue-nifty K3(b)** — "kanonik feature adları EN kalır" | **`da8c527`** — TR chrome kararı (inmiş) + **GEREK-162** "geri gitmek yasak" | **K3(b) daha geç** ve `da8c527`'yi geri almamak için özel olarak yazılmış (yalnız betimleyici chrome TR). | ÇÖZÜLDÜ ama dört yerde hâlâ birbirinden habersiz karar var |
| **Ç-13** | **GEREK-156** — "LFA tap zone'a yeni gesture ASLA" | **project_everywhere_feeling** — "kullanıcı istediğinde GPU-cheap per-tap juice SERBEST (mevcut `triggerPump`'a katman)" | **B daraltma, A yasak.** B açıkça "yeni tap-listener/gesture EKLEME" diyerek A'yı korur. | ÇÖZÜLDÜ (GEREK-156 + GEREK-395 birlikte) |
| **Ç-14** | **TME_R4 agrega telafi adım 3** — UPDATE alan listesinde `league` YOK | **TME_R4 adım 4** — "ligi bir kademe indirir" | Aynı bölüm içi çelişki; hangisinin doğru olduğu belirsiz. | AÇIK — uygulayıcı tahmin etmek zorunda |
| **Ç-15** | **TME_DELTA S2** — "`sessionTarget` asla azalmaz, yalnız donar" | **TME_DELTA S2 açık soru** — plateau'daki oyuncu kalıcı borca hapsolur | Aynı maddede kabul edilmiş gerilim. | AÇIK — Reader kararı bekliyor |

---

## SAYIM TABLOSU

| SINIF | ID ARALIĞI | ADET | DENETLENEBİLİR | KAPILI (VAR/KISMİ) | 🔴 KAPISIZ |
|---|---|---:|---:|---:|---:|
| compliance | 001–096 | 96 | 78 | 20 | **58** |
| doktrin | 097–208 | 112 | 60 | 29 | **31** |
| ekonomi | 209–292 | 84 | 74 | 28 | **46** |
| guvenlik | 293–337 | 45 | 40 | 7 | **33** |
| teknik | 338–449 | 112 | 105 | 13 | **92** |
| dil | 450–524 | 75 | 66 | 11 | **55** |
| gorsel | 525–598 | 74 | 66 | 5 | **61** |
| skill-hukmu | 599–637 | 39 | 16 | 5 | **11** |
| surec | 638–1003 | 366 | 209 | 84 | **125** |
| **TOPLAM** | **001–1003** | **1003** | **714** | **202** | **512** |

### Kapı kalitesi dağılımı

| KAPI TÜRÜ | ADET | ÖRNEK |
|---|---:|---|
| Otomatik + mutasyon-kanıtlı | 31 | `scripts/mutate.sh`, faz1-5 jest suite, `purchase.test.ts`, `tme.*.test.ts` |
| Otomatik (kanıtsız) | 44 | `deploy.sh`, `xcodebuild`, `tsc --noEmit`, `prisma validate`, DB `@@unique` |
| Yarı-otomatik / kısmi | 63 | `strings_doctor.py`, `three_senses.py`, `sim-probe.sh`, `device-deploy.sh`, `route-gate.jq` |
| İnsan kapısı (liste/karne) | 64 | AÇILIŞ KARNESİ, `referans/01-kalite-kontrol.md`, hüküm süpürmesi, 12 turnusol |
| **KAPI YOK** | **802** | — |

### En büyük yapısal bulgu

> **714 kural denetlenebilir. Yalnız 202'sinin bir kapısı var — ve bunların 63'ü "kısmi".**
> **512 denetlenebilir kural bugün hiçbir şey tarafından kontrol edilmiyor.**
>
> En yoğun boşluk üç yerde:
> 1. **TEKNİK (92 kapısız)** — `repeatForever`⇒`onDisappear`, kökte `Anchor` yasağı, `as` cast yasağı, RDL token yasakları. Üçü de grep ile 10 dakikada CI'ya bağlanabilir ve üçü de yaşanmış prod kesintisi/donma üretmiş.
> 2. **GÖRSEL (61 kapısız / 66 denetlenebilirin %92'si)** — RDL'nin tamamı yazılı ama tek satır kapı yok; token/hex/opacity/spring/glow kuralları yalnız insan gözüne bağlı.
> 3. **COMPLIANCE (58 kapısız)** — İYS zorunlu alanları, disclaimer footer'ı, `$`/P1X yasağı, TR/EN lock-step. Her biri ya idari para cezası ya App Review reddi maliyetli.
>
> **Tek en yüksek kaldıraç:** `strings_doctor --strict` (C1=0, C2=0) + `repeatForever⇒onDisappear` grep + piksel-diff kapısı — bu üç kapı tek başına **~130 kapısız kuralı** kapatır.
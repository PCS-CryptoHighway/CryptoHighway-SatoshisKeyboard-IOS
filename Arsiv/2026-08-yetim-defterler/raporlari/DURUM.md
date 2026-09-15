# DURUM — save point

> **Yeni oturum buradan devam eder:** Bu dosyayı oku → `AKTİF GÖREV`'i gör → `SONRAKİ ADIM`'ı uygula. Daha derin bağlam gerekirse `THE_NEW_READER.md` (anlayış) ve `HUKUM-DEFTERI.md` (Reader'ın hükümleri + yasaklar) oku. Külliyatın kendisi `2026-08-27/00-KULLIYAT-ANA-RAPOR.md`'de. Tuval kaynakları `anatomi-tuvali/`'nde, yayındaki hali: https://claude.ai/code/artifact/534c251a-f375-4b0b-8aeb-5a535b073b0d

Son güncelleme: 2026-08-29

## BELGE ZİNCİRİ (hangisi neyi tutar)
`2026-08-27/` **külliyat** = ne var · `~/.claude/plans/selam-nifty-canyon.md` **plan** = ne yapılacak, hangi sırada · `anatomi-tuvali/SPEC.md` = nasıl davranacak · `anatomi-tuvali/YERLESIM-TABLOSU.md` = ~120 yüzey nereye oturacak · **tuval** (17 ekran) = görsel karar · bu motor = nerede kaldık.
Anatomi belgeleri plana **kopyalanmaz, bağlanır** — plana giren yalnız iş kalemleri (**KUŞAK A**, 7 madde).

## AKTİF GÖREV

**A.1 — EV EKRANINI DOĞUR** (Reader seçti, 2026-08-29). Anatominin kalbi ve tek gerçekten YENİ ekran. Hiçbir şeye bağlı değil; Kuşak 0 ile paralel yürür.

Brief hazır: `~/.claude/plans/selam-nifty-canyon.md` → "A.1 BRIEF — EV ekranı".
Hedef: görsel test sunucusu (`CryptoHighwayIOS-gorsel`), dal `feat/ev-ekrani`. Canlı oyuna dokunulmaz.

## SONRAKİ ADIM

Reader brief'i ajana verir → ajan EV'i kurar → kanıtla döner (derleme yeşil · ~130 nöbet · Simulator ekran görüntüsü, TME'li ve TME'siz iki hâl · ilk dokunuşun combo başlattığı gösterilmiş) → sonuç buraya işlenir → **A.2 (tek tuş)** açılır.

**Dört katman:** ReaderStage zemin (ReaderLoadingView'a DOKUNMA) · ince kimlik şeridi · TME şeridi (boş hâli de) · dominant oynanabilir kart (InstantComboView davranışı).
**Bu adımda YOK:** tek tuş (A.2) · matruşka yönlendirme (A.3) · kart→ODA büyümesi (A.4). EV tek başına ayakta duran ekran olarak doğar.

## GÖREV LİSTESİ

- [x] **Anatomi SPEC.md yazıldı** → `anatomi-tuvali/SPEC.md` (6 bölüm: doğuş tablosu · tuş sözleşmesi · kısayol kuralı · iki istemci karşılığı · hype/deeds feed · değişmezler)
- [x] **YERLESIM-TABLOSU.md yazıldı** — Reader'ın yakaladığı açık kapatıldı: tuvalde 16 ekran çizilmişti (%13), oyunun **~120 yüzeyi** ölçüldü ve **hepsi yerleştirildi** (iOS 49 ana rota tek tek + 13 giriş + ~20 modal + 16 tören + RN ~58 yığın). Çizim ≠ yerleştirme ayrımı yazıldı.
- [x] Tuvale son kararlar işlendi: `KartGecisi.dc.html` (ara kare) + Vitrin'e "MARİFETLER" şeridi + kimlik şeridine alev rozeti
- [x] `DeedsFeed.dc.html` çizildi (tarikat sancağı + 4 marifet kartı + ateş atma + statü-only hatırlatması) → tuval **16 artboard**
- [ ] iOS re-mimarisi planı (spec'ten türer)
- [ ] RN re-mimarisi planı (spec'ten türer)
- [x] 3 açık fork kapatıldı → deftere (T12) + plana işlendi
- [ ] Günlük şınav ritüeli: her oturum açılışında sor, cevabı hafızaya işle

## TAMAMLANANLAR

- **Külliyat (2026-08-27):** 11 belge / 7.269 satır; 10 ajan + 3 tur eleştirmen/revizyon (1. tur 118, 2. tur 32, 3. tur 14 kalem); ölçüm damgalı, teslim edildi.
- **İcra planı:** `~/.claude/plans/selam-nifty-canyon.md` — Kuşak 0-3, 26 kalem, kanıta dayalı öncelik.
- **Kuşak 0 devri:** para/hukuk bandı (6 kalem) ayrı bir ajana brief'lenip ateşlendi.
- **Kararlar:** Android CANLANDIRILIYOR · RBAC canlandır+mount · portfolio.worker SİL · v3-exchange kalıcı mount · DŌJŌ flag'i 2.7 sonrası aç · anatomi = X modeli · tek tuş = ESC kuralı · Activity (VİTRİN) yaşar.
- **Anatomi tuvali v1→v2→v3:** yayında, aynı URL.
- **Hafıza kayıtları:** oyuncu diliyle anlat · günlük şınav ritüeli · şınav günlüğü ilk kayıt.

## SAVE POINT — 2026-08-29 20:10 · A.2 + A.3 TESLİM

**CH ANATOMİ TELEFONDA CANLI** (`com.pcs.cryptohighway.anatomi`, "CH Anatomi").
Depo: `~/Documents/CryptoHighwayIOS-anatomi` · dal `feat/ev-ekrani` · commit `d37f8c79` (push'lu).

**BİTEN:**
- **A.1 EV ekranı** — `ReaderStage` (usta nezaret ediyor) + kimlik şeridi + TME şeridi + oynanabilir `InstantComboView` kartı.
- **A.3 EV KÖK OLDU** — `BottomTab.ev` + `router.evPath`; varsayılan iniş `.main`(Terminal) → `.ev`. VİTRİN (Activity) yeniden kök oldu.
- **A.2 TEK TUŞ** — `EscMedallion`: BAS→EV · EV'deysen→VİTRİN · aynı yüzeyse→köke çık · BASILI TUT→DŌJŌ KİLİDİ (tuş+kaydırma durur) · zincir yüzeyinde söner ama basılabilir kalır · altında mini etiket hedefi yazar.
- **Cihaz imzası çözüldü** — kişisel takım IAP desteklemiyor; Xcode bunu `StoreKit.framework`'ün AÇIK Frameworks bağlantısından çıkarıyormuş. Açık bağ kaldırıldı (Swift autolink devrede) → profil üretildi.

**KANIT:** derleme YEŞİL · **131/131 nöbet YEŞİL** · simülatör karesi (EV kök + tuş görünür): `~/.claude/jobs/706cca3b/tmp/anatomi-shots/03-kabuk-ev.png` · telefonda kurulu.

**DERS (pahalı):** CH Anatomi bir süre bundle kimliğiyle TEK BAŞINA EV ekranına bağlanmıştı — oyun yok, gezinme yok. Usta: *"bambaska sacma sapan yokluk icinde bir sey yuklemissin"*. **Test sunucusu = canlı oyunun TIPATIP AYNISI + tek fark.** Ekranı gövdesiz kurmak kapı değil, boşluktur.

**ÖLÇÜM KAPILARI (DEBUG):** `-uiProbe ev` → EV tek başına · `-uiProbe kabuk` → oturum açmadan oyun kabuğu (anatomiyi oyunun İÇİNDE ölçmek için; giriş ekranının arkasında kalan kabuk ölçülemez).

**SONRAKİ ADIM:** ustanın telefonda **vay testi** — tuş elde doğru mu duruyor, basılı tut kilidi hissettiriyor mu, EV eşik gibi mi duruyor. Sonra A.4 (kart→ODA büyüme geçişi) ve A.5 (çekmece düzeni).


## BACKLOG

- Tuvale eklenebilecek ekranlar: Çekmece alt sayfaları (Wallet, Inventory, Forge), Streak Hub, TME sahnesi tam hali, Bildirim listesi, onboarding/ilk açılış akışı.
- Külliyata ek cilt: icra sırasında çıkan yeni bulgular (Kuşak 0 ajanından dönenler dahil).
- "Reader on the Keyboard" ReaderStage varyantının gerçek animasyon spec'i.
- Oyuncu testi: anatomi kurulduktan sonra gerçek oyuncuyla ilk-60-saniye ölçümü.

# CEVAPLAR — Reader'ın sorularının cevapları (en yeni üstte)

> Arka plan oturumlarında ekran cevapları ulaşmayabiliyor. Sorulara verilen cevaplar buraya yazılır; ekran yedek kanaldır.

---

## 2026-08-30 — "yapamamissin. CH Anatomi bosbozuk."

**Doğruydu.** Bu turda tahminle değil ÖLÇÜMLE çalıştım. Üç şey kesinleşti, biri hâlâ açık.

**Neden hiçbir şey açılmıyordu (bulundu, kapandı).** EV'i "kök" yaptım ama oyunun
yön bulma defterine bunu yazmayı unutmuşum: ekranda EV duruyordu, defter hâlâ
"Terminal'deyiz" diyordu. Bu yüzden bastığın her kapı — ODAYA GİR, zil, TME,
çekmecedeki 24 satırdan 23'ü, her bildirim — **görünmeyen** bir odaya açılıyordu.
Basıyordun, bir şey oluyordu, ama başka bir yerde. Artık iniş yüzeyi tek bir
yerden okunuyor; ikisi bir daha ayrışamaz.

**İkinci kusur: gezinmeyi tamir edince oyun ÇÖKECEKTİ.** VİTRİN'i kalıcı kök
yapınca, ona "git" denince ikinci bir canlı kopyası doğuyordu — bu, daha önce
gerçek telefonda uygulamayı kapatmış belgeli bir çökme. Kapattım: VİTRİN'e artık
itilmiyor, geçiliyor.

**Üçüncü kusur: para/hukuk.** Alttaki tek tuş "yer kaplamıyordu"; sekme çubuğu da
kalkınca Apple'ın zorunlu tuttuğu işlem uyarısı ve "Trade" tuşu tuşun altına
düşüyor, tuş o dokunuşu yiyordu. Düzeltildi.

**Ve senin istediğin şeyi kurdum: GERÇEK PARMAK TESTİ.** Bu depoda ilk kez bir test
hedefi var; makine oyunu açıp gerçekten BASIYOR. İki turdur yaptığım hatanın kökü
buydu: ekran karesi "çizildi"yi kanıtlar, "çalışıyor"u kanıtlamaz.

**HÂLÂ AÇIK OLAN.** O test şunu gösterdi: Terminal ekranı ve alttaki tek tuş
dokunuş alıyor, ama **EV ekranının içindeki hiçbir tuş çalışmıyor.** Sebebini
henüz bulamadım. Eledim (hiçbiri değil): sekme çubuğu, tuşun yerleşimi, sayfa
sırası, sayfa kabı, sürükleme jesti, ekran sarsma, erişilebilirlik sarmalayıcısı,
EV'in zemini, oynanabilir kart, dört veri gözlemcisi. Kesin ayrım: aynı yuvaya
başka bir ekran koyunca çalışıyor; EV'i tek tuşa indirsem bile çalışmıyor.

**Telefona KURMADIM.** Çalışmayanı "oldu" diye vermek, bu turda kapatmaya
çalıştığım hatanın ta kendisi olurdu.

---

## 2026-08-29 20:10 — "tek bir bottom navigator tusu ... daha o tus bile yok"

**Haklıydın, ve hata bendeydi.** Sana kurduğum CH Anatomi oyunun kendisi değildi:
uygulamayı tek başına EV ekranına açacak şekilde bağlamıştım. Altında oyun yok,
gezinme yok — bu yüzden hiçbir tur çalışmadı. Boşluğa açılan bir kapı kurmuşum.

**Şimdi ne var (telefonda, "CH Anatomi" ikonu):**

1. **Oyunun tıpatıp aynısı.** Bütün odalar, bütün veriler, bütün törenler yerinde.
   Tek fark ANATOMİ.
2. **Açılışta EV.** Artık Terminal'in (mağazanın) ortasına düşmüyorsun; eşikte
   açılıyorsun: usta nezaret ediyor, kimlik şeridi üstte, oynanabilir kart ortada.
3. **ALTTA TEK TUŞ.** Üç eşit sekme gitti. Tek madalyon:
   - **Bas** → nerede olursan ol EV'e döner.
   - **EV'deysen bas** → VİTRİN'e çevirir.
   - **Zaten oradaysan bas** → başa çıkarır (yenile).
   - **Basılı tut** → DŌJŌ KİLİDİ: odaya kapanırsın, tuş da kaydırma da durur.
     Tekrar basılı tut → çıkarsın. Kilitliyken basarsan tuş SUSMAZ, reddeder
     (uyarı sesi + titreşim) — sessiz reddediş "tuş bozuk" hissi verirdi.
   - **Zincir sırasında** kendiliğinden söner (kaza basışı caydırılır) ama
     basılabilir kalır — sönmek işlevi kaldırmak değildir.
   - **Altında mini etiket** hedefi yazar ("EV" / "VİTRİN" / "DŌJŌ"). Tuvalde
     yalnız ikon değişimi seni yanıltmıştı; artık tuş ne yapacağını söylüyor.

**Odalar kayboldu mu?** Hayır. Çekmece (sol üstteki avatar) Terminal, Pro, LFA,
Vitrin, Cüzdan, Envanter — hepsini taşıyor. Yatay kaydırma da yüzeyler arasında geziyor.

**Kanıt:** derleme yeşil · 131 nöbetin 131'i yeşil · simülatör karesi alındı
(tuş görünüyor) · telefona kuruldu.

**Senden istenen:** telefonda aç, tuşa bas, basılı tut. Vay testi senin sahnen.

---

## 2026-08-29 — Üç fork kapandı, anatomi TAMAM

**Fork 1:** Oda'ya giriş = kart büyüyerek (kesinti yok, combo sıfırlanmaz; köşedeki `ODAYA GİR` de kalır).
**Fork 2:** PRO = Market'in içinde derinlik (ayrı kapı değil).
**Fork 3 (hype):** Post feed REDDEDİLDİ → **DEEDS FEED** kabul edildi. Oyun içerik üretir (CHAIN COMPLETE, drop, MUGETSU, 5/5 set, Chronicle rekoru), oyuncu yazmaz. Ateş atma mevcut `SignalReactionsBar` deseniyle. **Demir kural: hype puanı STATÜ alır, GÜÇ almaz** (görünürlük/rütbe/sancak payı/Chronicle kazıması evet; altın/eşya/kaldıraç asla — yoksa popülerlik→güç hattı + bot çiftliği). Rekabet↔community zaten Order sisteminde çözülü: üç tarikat yarışır, tarikat içi devasa takım, kendi tablonda bireysel mücadele. Yer: VİTRİN (EV değil). Sıra: Kuşak 2+, Kuşak 0 kapanmadan başlamaz.

**Sonuç:** Anatomi bitti. `anatomi-tuvali/SPEC.md` yazıldı — kod yazacak ajanın davranış sözleşmesi.

## 2026-08-29 — "Motoru kur"

Motor kuruldu: `CLAUDE.md` (proje anayasası + kuzey yıldızı + güvenlik çiti) · `DURUM.md` (save point) · `HUKUM-DEFTERI.md` (11 hüküm + 10 YASAK + 8 DOKUNULMAZ) · `THE_NEW_READER.md` (anlayış aktarımı) · bu dosya. Anatomi tuvali kaynakları geçici klasörden kalıcı `anatomi-tuvali/` klasörüne taşındı (iş bitince silinen bir yerde duruyorlardı — artık güvende).

## 2026-08-29 — "Bu tuvali onaylarsam oyun direkt böyle mi görünecek?"

**Hayır — tuval bir HARİTA, ekran görüntüsü değil.**
- **Değişen:** odaların dizilişi ve kapılar. 3 eşit sekme yerine tek giriş (EV) + içeri inen matruşka.
- **Aynı kalan:** odaların İÇİ — Terminal'in gerçek mağazası, canlı grafikler, LFA efektleri, kutlamalar, sesler, törenler. Tuvaldeki kartlar sadeleştirilmiş maket; gerçek ekranlar çok daha zengin.
- **Yeni doğan:** EV ekranı (bugün oyunda yok), tek tuş, üst kimlik şeridi — bunların görseli bu taslaktan türeyecek. EV'deki siluet yer tutucu; yerine gerçek "Reader on the Keyboard" animasyonu gelecek.

## 2026-08-29 — "Tek tuş nerede? Vitrin sayfasında koymamışsın"

Tuş Vitrin'de de vardı — kafa karışıklığının sebebi: EV'deyken üstünde *vitrin* ikonu, Vitrin'deyken *ev* ikonu vardı (ikon gideceğin yeri gösteriyordu). Reader haklı olarak yanıldı → **ilk oyuncu testi, ilk UX hatası.**
**Düzeltme:** tuşun altına mini etiket kondu ("EV" / "VİTRİN"), madalyon-flip animasyonu planlandı, ve ESC kuralıyla tuş artık **her ekranda** (Terminal, Market dahil) aynı konumda.

## 2026-08-29 — "Context limitin dolunca anladıklarını unutacak mısın?"

Hayır. 13 aylık birikim artık kafamda değil, **diskte**: 11 belge külliyat + plan + hafıza kayıtları + (bugünden itibaren) motor dosyaları. Context dolduğunda özetlenip devam ediyorum; gerektiğinde dosyaları yeniden açıp okuyorum. Külliyatı yazma sebebimiz tam buydu — **kayıt tutan taraf unutamaz.**

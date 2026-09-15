---
name: bond-plan-2026-08-08
description: Bağ Mimarisi Planı ONAYLANDI + skill koşusu TAM + T0-5/6/7/8 LANDED (prod 2900b18 canlı-kanıtlı); sıradaki iş build 232 paketi
metadata: 
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-08T14:08:26.587Z
---

**Durum (2026-08-08): PLAN ONAYLANDI, yürütme başladı.**
Plan: `~/.claude/plans/continue-nifty-pnueli.md` (kırmızı harita + Recla-skill
katmanı + canlı flag gerçeği dahil). Snapshot: `before-recla-plan.md`.

**strategic-marketing skill koşusu TAM (Adım 1-5):** olgu kaydı (12,
etiketli, §4.5) · sofistikasyon kararı: **Aşama-5 karşı-konumlama "Gerçek
fiyatlar. Sahte para. Gerçek disiplin. It is going to hurt more."** (16 oyun
kanıtı; Aşama 5'te sıfır rakip; elenen alternatif yazılı) · İlk-60-sn
numunesi (21 dokunuş duvarı; kurucu hediyesi ekranda hiç anılmıyor) ·
5 yüzey-grubu ölçeklemesi + 4-tarama incelemesi. TAM işlemeler:
`.../subagents/workflows/wf_c5687890-b1e/journal.jsonl` (6 envanter+pazar) ve
`wf_7c1fbb8e-3ea/journal.jsonl` (5 işleme+inceleme). Yürütme kapısındaki 4
gruplar-arası bulgu: founder isim çarpışması (ücretli pack "FOUNDER" adı
taşıyamaz) · CaravanSection tekilleştirme · kurucu hediyesi teslim yüzeyi
sahipsiz · P1X kuyruk tek form "earned in play."

**CANLI FLAG GERÇEĞİ (prod DB doğrulandı):** DAILY/QUESTS(6)/SEASON(19 Ağu'ya
dek)/EVENTS(3)/VIP(5)/OFFERS(2)/ORDERS AÇIK; ADS+REFORGE_TRIAL kapalı;
TME/BOTS/FIGHTARENA satırsız=kapalı. Runbook (21 Tem) BAYAT.

**T0 DÖRTLÜSÜ LANDED (hepsi mutasyon-kanıtlı, 63/63 test):**
- T0-8 kayıt kapısı: getEmailIdentityState + intent:'signup' kapısı +
  pre-verify'da yetim onarımı + existsByEmail yazım-bağımsız (korkuluk testi
  kendi kodumda 2026-08-05 sınıfı açık yakaladı) + iOS köprüleri
  (CreateAccount inline + StartView alert + SignIn prefill) + EN/TR.
  Backend `dadb114`, iOS `ede49b0`. CANLI KANIT: yusuf@recla.app+intent →
  status:registered kod GİTMEDİ; intent'siz → sent (reset yolu sağlam).
- T0-5: Purchase.caravanItemId'ye çözülmüş UUID (ham Apple dizesi P2003'tü).
- T0-6: LiveEventDetail buyPack → transaction.productID (Gerçeği Apple Söyler).
- T0-7: ULTIMATE_MASTER+scroll'lar kanonik seed'de; grant-katalog testi
  config-türetmeli; master-items.seed.ts mühürlü; start.ts artık modül.

**PROD:** 2900b18 canlı (pull çakışması: sunucudaki 3 aynı-içerik script
kopyası kaldırıldı; dist yapısı `dist/app.js` — `dist/src/` DEĞİL).
/health tam yeşil. iOS değişiklikleri telefona SONRAKİ build'le gider.

**BUILD 232 PAKETİ LANDED (iOS commit, BUILD SUCCEEDED):** sinyal ağı 9/9
(PulseLedger ağacı + kendini-bastırma tersi + rollup + kök nokta +
PulseCollectStrip + quest boş + seen-token + ADS anahtarı) · anlatım K1-K6
+ Adım 0 primitifleri (RDLInfoButton/NamingCapsule/EmptyListView CTA) +
LFATutorial TR (~80 anahtar) · chrome D0-1 (RDLMotion sözlüğü + hitch ölçer
+ 450ms sahte perde ÖLDÜ [120ms grace + PageTitleModifier sinyali] + yan
menü 300ms silindi) · karar copy'leri (Skip-the-grind → Set your tempo;
P1X kuyruk "earned in play."; FOUNDER→GENESIS; Caravan tekilleştirme +
Items sekmesi gizli).
**AS-BUILT DOĞRULAMA KOŞUSU TAMAM (2026-08-08, skill yeniden koşusu):**
Teslim sözleşme seviyesinde onaylandı (demir sınırlar 5/5 ayakta, TR el
kitabı 51/51, kayıt kapısı 7 invariant testli). 9 yeni ihlal bulundu ve
HEPSİ KAPANDI (iOS 232.1 commit'i): FOUNDER kanonu düzeldi (ücretsiz
hediye=FOUNDER, ücretli=GENESIS/Market Sovereign; seed pack adı Genesis
Pack) · zahmetsizlik süpürmesi (Skip the grind, instant/instantly seti,
$0.99 uydurma fiyat, LV2/LV3 rozetleri, CompareStrip kıyası) · P1X kuyruk
"EARNED IN PLAY" · carousel EN/TR anahtarlara · orders boş copy · LFAGame
sheet paritesi · a11y TR · PulseLedger yorumları. REFORGE_TRIAL açılış
blokeri runbook'a yazıldı (3 kopuk iOS bağlantısı). ÖNEMLİ KEŞİF: kurucu
hediyesi teslim yüzeyi ZATEN VARDI (MainTabView RealizePop, eski adıyla
EARLY SUPPORTER → artık FOUNDER) — bilinen açık kapandı.

**GERİ ALINAN DİREKTİFLER (kullanıcı, 2026-08-08):** Activity-tab dönüşümü +
çekmece-birlikte-açılma + %10 render scale REVERT edildi ve İPTAL — bir
daha uygulanmaz. Telefonda 232.1 kurulu.

**MİSAFİR S1+S2 PROD'DA CANLI (2026-08-08 akşam):** migration uygulandı
(email nullable + isGuest + identityNamedAt backfill 25/25 + index);
kapılar canlı ve NO-OP (0 misafir): assertLinkedAccount 3 para boğazı + 4
çeken-ödül yolu; getExcludedRewardUserIds (bot ∪ misafir) 3 iten dağıtım
noktası. MUTASYON-5 kanıtlı, 67/67, /health yeşil. SIRADAKİ: S3 misafir
yaratılışı karanlık (GUEST_ENABLED kapalı + POST /users/guest + kod adı
üreteci §2.6 [6-20 kr, harfle başlar, ASCII] + /users/me/link + reward
kapısı handleUserCreated'da) → S4 tören sunucusu → S5-S8 iOS.

**KALAN KÜÇÜK KUYRUK:** equip picker boş durumları (2) + slot etiketleri ·
ProfileItem satış boş durumu · Wallet/Purchase primer kapıları · P1X varyantı
kalan yüzeyler (Disclaimer/Wallet/ForgeTutorial — hüküm tablosu #3) ·
ForgotPassword e-posta taşıma · anlatım adım 7 (coachmark kapsamı).

İlişkili: [[money-in-master-plan]], [[authenticity-plan]],
[[signup-funnel-2026-08-05]]

**Güncelleme 2026-08-09:** Build 232 paketi + as-built süpürme (232.1) landed. Misafir Giriş demir sırası S1-S8 + S10 TAM (S9 açılış = kullanıcı kararı) — detay [[misafir-giris-progress]]. Chrome Dalga 2-3 landed (f367dfe, build 233 adayı): side-nav lastSection hafızası + kademe + drag hijyeni; top bar ZeroLaw/DAY ONE + sabit genişlik sözleşmesi + kompakt bar RECONNECTING dürüstlüğü + worn aksan. T0-4 kalkan LANDED (storefront-guard: C1+3 yeni yüzey+C2, boot+15dk cron, /health degraded-ama-200, D1 410-kapısı (409 değil — istemci 409'u finish ediyor), offer-rayı filtresi, RET istisnası mutasyon-kanıtlı; 171/171). T0-3 İNCELENDİ: çift tahsil YOK (tek vaka = hediye-Basic otx-NULL + satın alınmış Ultimate; kalkan doc §6/10 zararsız sınıf). Kalkanın İLK CANLI RAPORU: /health degraded + 3 ihlal = T0-1/T0-2 ASC user-task'larının kendisi (starter_099 şablonu ×2 + season premium); D1 ray filtresi ölü kartı canlıdan çekti. Chrome D4 LANDED (755d354): AmbientBreath tek-sürücü (20fps+4s+kapılar+DEBUG tekillik) + 3 izinli nokta (LFA idle kapılandı / çekmece halkası / Activity hero); karne-6 B2 süpürmesi temiz çıktı. Chrome D6 + anlatım adım 7 LANDED (dac9f59): currentTabTint worn-aksan (veri rengi yener, kök @AppStorage-yalnız) + TabBarItem terfi ilanı (benimseme Dalga-5 cihaz oturumuna) + 3 dosya mühürlü; .inventory turu AUTO (TR lock-step) + .purchase/.market PULL kararı motora mühürlendi + TutorialHub .lfa alt başlığı. SIRADAKİ: Dalga 5 karnesi (CİHAZ gerekli: iPhone Air+Release+HUD — TabBarItem benimsemesi de burada) → bug-avı turu 1 (veri-bütünlük). Hüküm süpürmesi 2 (2026-08-09, 23ff1b0): 232.1 sonrası doğan misafir/tören yüzeyleri skill hükümlerine karşı tarandı — 2 zımni-vaat ('right now/şu an' sınıfı) mühür diline çevrildi, kalan tüm yeni copy temiz. Kural: her yeni oyuncu-yüzeyi yazım anında hüküm listesine karşı + periyodik süpürme. Bug-avı turu 1 TAM: 8/8 doğrulanmış bulgu kapandı — Dalga A (Apple iade köprüsü+SERVICE-ctx webhook fix+PACK geri-alma+TOPUP kurtarması; prod canlı) + Dalga B (8 bildirim şablonu+kalıcı sözleşme testi, event settle SETTLING disiplini+kalkan liveEvent yüzeyi, admin abonelik çözümleme+manual- otx, RewardPayload zod). Ders: modül-üstü zod bloğu import'ların ALTINA (TDZ tsc'de görünmez, runtime 8 suite düşürdü); jest paralel auth flake'i = BullMQ redis kapanış yarışı (tek koşu doğrular). Skill DAİMA AKTİF kuralı: [[feedback-skill-always-active]]. Dalga 5 SİM YARISI TAM (386d73d): 6/6 karne ekranı davranış-PASS (kanıt: iOS repo karne/2026-08-09-sim + Doctrine/KARNE_DALGA5.md; uiProbe karne rotaları eklendi; sim altyapısı: mint token ~/.ssh PEM ile + -fbCustomToken + -uiProbe). Cihaz yarısı bekliyor: fps/hitch/pil + TabBarItem benimseme + 2 açık not (env coachmark akış yarışı, Pro fiyat blur anı). Kalkan §6: 1-5,7,8,9 kapalı; kalan §6-6 CONSUMPTION_REQUEST + §6-10 rol birikimi.

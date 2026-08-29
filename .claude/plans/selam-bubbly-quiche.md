# CryptoHighway Görsel Devrim — RADİKAL TUR PLANI (K22): "Parçacık = SAYI-MADDESİ"

## Kuzey Yıldızı (değişmez)
> Görsel deneyimi gören "vay anasını, bu oyuna bağımlı oldum" demeli. (görsel = kanca; doktrin = asıl ürün; MONEY IN)

Önceki plan safhaları: Test sunucusu + MOTOR (Yama 0) ✅ · PULSE/LIVING GLASS/uyanış inişi (Yama 1a-d) ✅ · K15→K21 hüküm turları işlendi. Vizyon: `VIZYON-GORSEL.md` · Hükümler: `HUKUM-DEFTERI.md`.

## Context — bu plan neden var

K18'de İLK VAY geldi (sayının canlanması + uçan rakamlar + tıklar + şiddet). Sonrasında 6 tur (K18-e→K21) Terminal parçacık dili cilalandı, hiçbiri eşiği aşamadı; K21 sonrası hüküm: **"vay be dedirtmedi"** + yönetmen plan moduna aldı (dur-düşün emri).

**Kanıt zinciri yasası:** vay alan her öğe ya SAYININ KENDİSİ ya da uzantısı (canlanma, uçan rakamlar); "biraz iyi" alanlar vuruş ANI'nın olayları (kopma flaşı, şok çizgileri); hiç puan almayanlar hep SOYUT YAN-SÜS detayları (kıymık şekli — yuvarlak da kristal de, kor kararması, buz glinti, ölçek oyunları).

**Yönetmen kararları (K22, soruyla alındı):**
1. Parçacıklara BİR RADİKAL TUR daha (çöpe atma/erteleme değil)
2. ODAK TERMINAL — başka cephe önerisi YOK ("dikkat dağıtma, odaklan")
3. Ses ŞİMDİLİK YOK
4. Konsept: **"İKİSİ BİRDEN"** — (A) SAYI HAYALETİ + (B) SAYININ ÜSTÜNDE OLAY; soyut kıymık ÇÖPE — parçacık artık sayının kendisinden yapılma

**Kanon dayanağı (keşif raporuyla doğrulandı):** `CryptoHighway/Components/Animations/PnLCelebrationOverlay.swift` — RealizePop ($+5, yönetmenin EN sevdiği; "KANONİK FEEDBACK DİLİ"). Ölçülen kanon değerler: hero pop `spring(response:0.3, damping:0.6)` → maxScale (1.1–1.8 şiddet merdiveni) → `spring(0.25,0.7).delay(0.15)` → 1.0; söniş `easeIn(0.4)` + `offsetY=-30` YÜKSEL/SÖN; fontSize merdiveni 28/34/40/46. Hayalet bu dile yaslanır (K15-a: sevilen akrabadan başla). PULSE başlık mührü korunur: "RealizePop'un yerine geçmez, ALTINA döşenir."

## Tasarım — üç hamle

### 1. SOYUT KIYMIK ÇÖPE
`CryptoHighway/NewComponents/Pulse/PulseKit.swift` → `SparkField.burst`: soyut kıymık üreten döngü ve çizim dalları ölür (kor kaması/buz kırığı gövdesi, türbülans, kararma, glint). KALANLAR: kopma flaşı (K19 "biraz vaybe"), şok çizgileri (K21 hali: sayı=rakam değeri, boy=basamak), uçan tekil glifler (dokunulmaz 3). `SparkStil` yuvarlak/kristal anahtarı da çöpe (işi bitti).

### 2. SAYI HAYALETİ (RealizePop'un kardeşi)
Her vuruşta sayının O ANKİ TAM metni (`formattedQuantity`) hayalet kopya olarak kopar:
- **Isı:** yukarı süzülür (RealizePop yüksel/sön: ~-30pt yolu) + ölçek 1.0→1.12 + solar (~0.7s; `easeIn(0.4)` kuyruğu)
- **Buz:** aşağı düşer (hafif yerçekimi) + solar; dönme yok (metin okunur)
- Uygulama: `SparkParticle.ghostText: String?` + `SparkCanvas`'ta ghost çizim dalı — monospace bold ~`normalize(28)*0.85`, ton rengi (ember/ice karışımı), opacity `(1-progress)^1.3`, shadow/blur YOK (42-shadow dersi)
- Doğuş: sayının merkezi (x≈0.5, y=0.40); `burst(... ghost:)` parametresi — mevcut nöbet izi `glyph: glyph)` bozulmayacak sırada
- Aynı anda en çok 2-3 hayalet (kısa ömür; throttle mevcut 90ms)

### 3. SAYININ ÜSTÜNDE OLAY (ana öğede olay ilkesi)
`CryptoHighway/NewComponents/Terminal/TerminalValueCard.swift` — sayı Text'inin üzerine:
- **Isı — KOR SÜPÜRMESİ:** vuruşta soldan sağa dar parlak dalga; birinci tercih `.mask` = sayı Text'i (dalga HARFLERİN gövdesinde akar; RealizePop finisher süpürmesinin akrabası — `easeOut(0.7)` -1→1 + `Transaction(disablesAnimations)` snap-back deseni oradan). `offscreen_census` nöbeti mask'ı sayarsa yedek: mask'sız ince şerit `.blendMode(.plusLighter)`.
- **Buz — ÇATLAK İZİ:** silmede sayı üstünde 0.25-0.35s köşeli çatlak (2-3 kırık Path stroke, pulseIceLight; shadow yok), sonra söner.
- Sürücü: `pulse()` içinde @State travel'lar; animasyonlar RDLMotion sözlüğünden (ham withAnimation YASAK — rdl_benimseme)

### + UYUM DÜZELTMESİ (keşif bulgusu)
K20 `PulseShake` sarsıntısı oyunun `EffectsSettings.screenShakeOn` ayarına bakmıyor — gate eklenir (`screenShakeOn` false → sarsıntı yok). RealizePop massive'de `.screenShake` bildirimi kullanıyor; PulseShake yerel kalır (kart-içi mikro sarsıntı) ama ayara saygı borcu ödenir.

## Korunanlar (el sürülmez)
- Dokunulmaz 1/3/5/6 + `pulse_cekirdegi_guard.py` 20 izi (`contentTransition(.numericText())`, `pulseTint`, `pulseScale = 1.0 + 0.03 * hit.magnitude`, `PulseHaptics.shared.tick(...)`, `new.last.map(String.init)`, `glyph: glyph)`, PulseKit glif/log10/throttle izleri)
- Kopma flaşı, şok çizgileri (K21 hali), PulseWorld zemin bağı, aim ölçümü (valueTextWidth), SIMULATED etiketi/kart düzeni (Apple 3.1.5a)

## Defter işlemleri (uygulamanın İLK adımı — plan modunda yazılamadı)
- HUKUM-DEFTERI: K22 kaydı (parafrazsız: "vay be dedirtmedi" + plan-modu jesti + cevaplar: "Bir radikal tur daha" / "sen yama 1 i gecistiriyor musun bana mi oyle geliyor dikkat dagitma odaklan vaybe degil dedim sana" / "Şimdilik hayır" / "İKİSİ BİRDEN") + YENİ YASA: odak yüzey vay olmadan başka cephe soru olarak bile önerilmez
- THE_NEW_READER: "vay = ana öğe + olay; soyut yan-süs asla" nihai ilke + plan-modu jestinin anlamı
- DURUM: aktif görev = K22 radikal tur

## Uygulama sırası
1. Defter kayıtları + commit
2. PulseKit: kıymık+SparkStil çöpe; `ghostText` parçacığı + çizimi
3. TerminalValueCard: ghost geçişi; kor süpürmesi + buz çatlağı; PulseShake'e screenShakeOn gate
4. Build (sim) → VİTRİN: ısı/buz/hayalet/süpürme kareleri — ÖNCE KENDİ GÖZÜM (K17); gerekirse iç tur
5. 132 nöbet (`bash tools/nobetler.sh`; kritik: pulse bekçisi, offscreen_census, rdl_benimseme, three_senses)
6. Kişisel-takım Release reçetesi (DURUM 5. tur) → TELEFONA + cerrahi geri al
7. CEVAPLAR.md yeni tur (oyuncu diliyle) + PushNotification + commit + push

## Doğrulama ("bitti" tanımı)
- Build 0 hata; 132 nöbet KIRMIZI YOK
- Vitrin karelerinde: soyut kıymık YOK; ısıda hayalet yukarı + kor süpürmesi; buzda hayalet aşağı + çatlak; flaş/çizgi/glif yerinde; aim şaşmıyor
- Telefonda `Launched application` → yönetmen K23 hükmü: VAY TESTİ. Eşik yine aşılmazsa bu kulvar kapanır ve yeni yol YÖNETMENLE birlikte aranır (K21 auto-mod yasağı — tek başına tur açılmaz)

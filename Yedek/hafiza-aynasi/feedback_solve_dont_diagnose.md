---
name: Kanıt Arama — Kodu Oku, Çöz
description: User somut bug raporu verdiğinde diagnostic log eklemek yerine kodu derinlemesine incele ve fix yaz. "Kod senin elinde."
type: feedback
originSessionId: 3b290816-8120-4cd2-a639-4f427900a231
---
User somut bir bug raporu verdiğinde (örn. "tap loss var, score eksik geliyor"), diagnostic log + telemetry + log analiz teklifi yerine **doğrudan kodu derinlemesine incele ve root-cause'u bul, fix yaz**.

**Why:** User direktifi (Plan §60 PASS 31): "bro sen mal mısın bu işe yaramayacak / kanıta gerek yok ki / kodlar senin elinde / Derin araştırma yap ve sorunu çöz". Diagnostic log ekleme gereksiz turn yakar; user'ın bug raporu zaten kanıt. Kodda darboğaz/race/bug var, audit ile bul.

**How to apply:**
- User bug raporladığında: ilk turn'da kodu oku (handler/service/queue/state pipeline), bottleneck/race/loss noktalarını listele, en olası fix'i implement et.
- Diagnostic log ekleme YALNIZ user explicit "log ekle, doğrulayalım" derse veya audit'te kanıt eldede çelişen davranış kalırsa.
- "X yapıyor mu?" sorgusu için log eklemek yerine kod path'ini izle (read tool + grep), invariant'ları matematiksel ispatla.
- Multi-step diagnostic plan ÖNERME — fix yap, deploy, gerek varsa user log gerekirse iste.

**Örnek (PASS 31):** Tap loss raporu. Kod audit:
- handleAction sequential await (Redis 3ms + DB 30-60ms + Redis 5ms)
- Per-userId queue strict serial → rapid 10 tap = 400-700ms kuyruk
- DB hit per tap = bottleneck
→ Fix: equipment effects cache + Promise.all parallel. Diagnostic log gerekmedi.

- **2026-09-06 (HAT ⑳, 20.38):** "yeniden dener" yorumu taşıyan bir catch dalı beş aydır ÖLÜYDÜ — kod `multi.exec()`in `null` dönmesini bekliyordu, node-redis v5 çakışmada `WatchError` FIRLATIR; catch onu tanımıyordu → aynı oyuncunun eşzamanlı vuruşları ilk çakışmada sessizce düşüyordu (prod 26 s: 33 düşüş, %12–30). Metin testleri (3 dosya, 30 it) hepsi yeşildi çünkü kaynak METNİNİ okuyorlardı. Kural: **kütüphanenin sözleşmesi kodun varsayımından üstündür** — bir "retry/fallback" dalı, GERÇEK bağımlılıkla (lokal Redis) gerçek çakışma üretilerek sınanmadıkça var sayılmaz; "yorumunda yazıyor" ve "derleniyor" kanıt değildir. Ve bir korkunun gerçekleşmediğini görmek yetmez — NEDEN gerçekleşmediği sorulur (20.35 olamıyordu çünkü patlama zaten düşüyordu; asıl kusur oydu).

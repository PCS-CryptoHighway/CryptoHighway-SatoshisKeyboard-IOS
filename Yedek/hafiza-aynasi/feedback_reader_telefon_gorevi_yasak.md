---
name: feedback-reader-telefon-gorevi-yasak
description: "Reader'a \"telefonda gez / FPS sayacı aç / ölç\" görevi VERİLMEZ; ölçüm asistanın işidir, kapı Reader'a devredilemez."
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 087ff8ed-cd6c-4b6e-be53-9e1253a71021
  modified: 2026-09-11T19:55:54.104Z
---

Reader (2026-09-11, birebir): *"neden durup durup telefonda gezin diyorsun bana bu
yontemi unut bir daha telefonda sen gezin dedin diye gezinmicem ona gore kodlamaya
programlan. durup durup telfonda gezin deme bana hicbir anlami yok"*

**Why:** "Reader telefonda gezsin, ben ölçeyim" bir çalışma yöntemi değil, işi geri
devretmektir. Üstelik o kapı bir kez kurulunca ARKASINDAKİ HER ŞEY donar: altı görsel
efekt aylarca "taban ölçülmedi" diye park etti ve sonunda ölçümün kendisinin yalan
söylediği çıktı. Reader'ın zamanı ürün kararlarına ayrılır; alet çalıştırmaya değil.

**How to apply:**
- Cihaz ölçümü gerekiyorsa `scripts/device-deploy.sh --release` ile kendim kurar,
  kendim başlatır, telemetriyi SSH ile kendim okurum.
- Bir iş "ölçüm yoksa inmez" diye park edilecekse ÖNCE ölçümü otomatikleştiririm;
  otomatikleşmiyorsa iş ölçümsüz ama GEREKÇELİ iner (yeni maliyet sınıfı yoksa,
  zaten canlı olan token sınıfı kullanılıyorsa).
- Reader'a yalnız gerçekten onun elinde olan sorulur: Apple/Play/GitHub hesap işleri,
  ürün kararı, veto. [[feedback_reader_kontrol_listesi_yasak]] ve
  [[feedback_uydurulmus_kisit_yasak]] ile aynı aile.
- "Sende bekliyor" cümlesi bir ölçüm görevi için KURULMAZ.

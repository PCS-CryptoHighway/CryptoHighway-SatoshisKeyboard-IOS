---
name: feedback-canvas-stateless
description: "Canvas/TimelineView animasyonlarında onAppear→@State→Canvas zinciri güvenilmez; konfigürasyon deterministik hash'ten türet (stateless)"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
---

MatrixRainView (yükleme perdesi) bug'ı 2026-07-17: `.onAppear { setupColumns() }` ile doldurulan `@State configs` dizisi, UIHosting yükleme perdesi bağlamında Canvas'a HİÇ ulaşmadı — Canvas her karede boş listeyle çizdi, yağmur ekranda hiç görünmedi (simülatörde `cfg:0` debug marker'ı ile kanıtlandı). Kullanıcı 3 turdur "görüntü yok" diyordu; dim/renk/süre ayarları semptom tedavisiydi.

**Why:** Canvas'ın draw closure'ı body değerlendirmesinde değil render zamanında çalışır; onAppear→state→draw zinciri host/lifecycle kombinasyonlarına göre kopabilir. Ayrıca `UIScreen.main.bounds` yerine Canvas'ın verdiği `size` gerçek boyuttur.

**How to apply:** TimelineView+Canvas animasyonlarında per-kolon/per-partikül konfigürasyonu @State'te tutma — eleman index'inden deterministik hash (`pseudoRandom(i, salt, 0)`) ile HER KAREDE türet (saf zaman+boyut fonksiyonu). Maliyet önemsiz (~21 kolon × birkaç hash/kare), lifecycle bağımlılığı sıfır, "boş ilk kare / hiç dolmayan state" sınıfı bug imkânsız. Görsel doğrulama şüphesinde: SceneDelegate'e geçici root-view yaması + simülatör `simctl io screenshot` ile kendi gözünle bak. İlgili: [[animation-lifecycle-cleanup]]

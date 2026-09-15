---
name: Reader on Keyboard Loading Animation
description: Navigation push sırasında görünen siyah+back-chevron bug'ı için global loading overlay; "The Reader klavye başında kitap okuyor" animasyonu
type: project
originSessionId: 86a3c33f-3bf5-48bd-ab38-71aecaca7472
---
User (2026-04-24) birden fazla navigation'da siyah ekran + back chevron race condition bug'ı gördüğünü söyledi. Çözüm olarak **"The Reader on The Keyboard" loading animasyonu** istedi — mental focus game kimliğiyle tutarlı, iOS native loading yerine brand-specific.

**Why:** LFA = Laser Focus Again; user kendini "The Reader" olarak tanımlıyor (user_the_reader.md). Loading state boş/siyah kalmasın, kimlikle dolsun.

**How to apply:**
- Merkezi `ReaderLoadingView` komponent (NewComponents/Common/) — bir kez üret, her yerde kullan
- MainTabView.overlay'e `GlobalLoadingOverlayHost` pattern'i ile enjekte et (LFAOnegetsuOverlayHost örneği)
- `MainFlowRouter`'a `@Published var isLoadingDestination` eklenir; navigation destination'ları push/pop'ta toggle eder
- Mevcut ProgressView() yerleri silinmez — fallback olarak kalır; overlay üstten gelir (transform don't delete)
- Animasyon teknik: SwiftUI native (klavye tuş silüetleri + typing rhythm + göz hareketleri + puls). Lottie opsiyonel ama gerek yok — native 120Hz budget'a uygun.

**Siyah ekran nedenleri (kod tabanından):**
- `ProView.swift:97-100` Pro-gated load + empty UI
- `Inventory.swift:22-25`, `UserStats.swift:33-36`, `ShowcaseManagement.swift:47-50` profile subviews
- `LFAPlayView.swift:92` `.toolbar(.hidden)` + navigation transition race
- Global yok; her view kendi ad-hoc ProgressView'ı

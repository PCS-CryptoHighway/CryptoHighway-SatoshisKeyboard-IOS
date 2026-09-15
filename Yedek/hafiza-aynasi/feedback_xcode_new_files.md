---
name: Xcode — Yeni .swift Dosyası (Auto-Sync DOĞRULANDI 2026-06-17)
description: Proje PBXFileSystemSynchronizedRootGroup kullanıyor — CryptoHighway/ altındaki yeni .swift OTOMATİK target'a girer, manuel pbxproj GEREKMEZ. "Cannot find in scope" çıkarsa index lag → clean build.
type: feedback
originSessionId: 7f1a393c-7522-418b-9142-3cc9da0b8e3a
---
**GÜNCEL GERÇEK (2026-06-17, canlı kod doğrulaması):** iOS projesi `CryptoHighway.xcodeproj/project.pbxproj` **`PBXFileSystemSynchronizedRootGroup`** (objectVersion 77, modern Xcode) kullanıyor. `path = CryptoHighway`, `membershipExceptions` yalnız `Info.plist` + `UnityFramework.framework`. → **`CryptoHighway/` altına yazılan her yeni `.swift` dosyası OTOMATİK olarak target'a dahil edilir; manuel pbxproj girişi GEREKMEZ.**

Bugün `CryptoHighway/Components/Tutorial/CoachmarkEngine.swift` (yeni alt-klasör + dosya) tek-dosya engine olarak eklendi, sorun beklenmiyor (auto-sync).

**Eski iddia (YANLIŞ çıktı — artık geçersiz):** "Yeni dosya pbxproj'a manuel register edilmeli yoksa 'Cannot find X in scope'." Bu blanket kural bu proje için doğru değil; auto-sync var.

**Why:** `PBXFileSystemSynchronizedRootGroup` Xcode'un dizin-senkron grubu — klasördeki dosyaları build'e otomatik dahil eder. Eski "manuel target membership" modeli (PBXBuildFile + PBXFileReference + PBXSourcesBuildPhase per dosya) bu projede KULLANILMIYOR.

**2026-05-10 olayının gerçek nedeni:** AnimationTokens.swift eklenince `Image+TextSheet.swift`'te "Cannot find 'Anim' in scope" — bu target membership değil, **Xcode index lag** (yeni dosya henüz indexlenmemiş). Çözüm target ekleme değil, **clean build** (Cmd+Shift+K → Cmd+B).

**How to apply:** iOS'a yeni dosya eklerken:
1. `CryptoHighway/` altına `Write` (alt-klasör serbest, o da auto-sync).
2. `xcrun swiftc -parse <dosya>` ile syntax doğrula (cross-file sembol çözmez ama brace/grammar yakalar; iphonesimulator SDK yoksa SDK'sız çalıştır).
3. User Cmd+B. **"Cannot find X in scope" çıkarsa** → target sorunu DEĞİL, index lag: **Cmd+Shift+K (clean) → Cmd+B**.
4. Inline-ekleme (mevcut dosyaya) hâlâ geçerli bir tercih ama artık ZORUNLU değil; reusable engine/utility için ayrı dosya temiz ve güvenli.

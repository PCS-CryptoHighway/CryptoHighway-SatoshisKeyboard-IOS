---
name: glossary-muhur
description: "SEALED üç anlamda kullanılır — A kazanıldı · B kapı · C mühürsüz=yok; A ile C aynı ekranda buluşamaz, B'nin etiketleri değişmez."
metadata: 
  node_type: memory
  type: reference
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-21T19:28:58.707Z
---

**`SEALED` bu oyunda ÜÇ ayrı anlam taşır ve ikisi birbirinin tersidir.** Ölçüldü (2026-08-21): 18 anahtar + 3 Swift literali.

**A · MÜHÜR = KAZANILDI, ARTIK KALICI** — `identity.claim.sealed` (*"The board carries this name from now on"*) · `activity.dailyReturn.sealed` (*"Sealed for today — the gate reopens at …"*). Mühür bir **başarı damgası**: iş bitti, kayıt kapandı.

**B · MÜHÜR = HENÜZ AÇILMADI (kapı)** — `menu.sealed` · `events.sealed` · `caravan.sealed` · `vip.sealed` · `guest.entry.disabledBody` · `Text("SEALED")` (3 yer). Kelime **bilinçli** seçildi; `SideMenuView`in kendi yorumu: *"'SOON' zımni vaatti — mühür bugünün gerçeği."* Ana planın sözlük kararı bunu mühürler: *"'Sealed' çift anlamı kayıt altında, **kod değişmez**."*

**C · MÜHÜRSÜZ = HENÜZ YOK** — `ZeroLaw.unsealed` · `a11y.rank.zero` (*"No rank yet, unsealed"*). Yokluğun kendisi.

**Demir kural: A ile C AYNI EKRANDA BULUŞAMAZ.** Buluştuğu tek yer ölçümle bulundu ve düzeltildi — `OrderHubView` hem `ZeroLaw.rank()` → *"UNSEALED"* hem *"the week is almost sealed"* basıyordu; oyuncu mührü aynı ekranda hem yokluk hem tamamlanma olarak okuyordu. O dize *"the week closes soon"* oldu.

Nöbet: `tools/numbers/muhur_sozlugu_guard.py` (5/5 mutasyon kanıtlı) — yeni bir yüzey iki kovayı birleştirirse kırılır, B kovasının silinmesini de yakalar. Tanımın kendisi `ZeroLaw.swift`te yazılı; **yazılı olmayan ayrım dördüncü bir anlamın kapısıdır.**

İlgili: [[glossary-naming]] · [[feedback-ikiz-ekran]] · [[feedback-language-tone]]

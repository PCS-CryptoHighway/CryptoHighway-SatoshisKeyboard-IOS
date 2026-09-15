---
name: Plan Modu Sinyali — Sözle Bildir
description: Antigravity UI toggle'ı Claude Code'a otomatik yansımıyor; user "plan modu" / "şimdi planla" / "edit moduna dön" derse o davranışı sergile
type: feedback
originSessionId: 87b8fe9e-a292-476b-8802-8899c9df2fc2
---
User bazen Antigravity'nin chat UI'sındaki toggle'dan plan mode'a geçirmek istiyor ama o sinyal **Claude Code'a system-reminder olarak gelmiyor** — ben farketmem.

**Why:** User'ın "sen plan modu'dasın" demesi (2026-05-08 turunda) ile gerçek system context arasında uyumsuzluk yaşandı; Antigravity UI ↔ Claude Code arası mode senkronizasyonu yok.

**How to apply:**
- User mesajında "plan modu" / "şimdi planla" / "edit modundan çık" / "plan yapalım" gibi ifade gördüğünde:
  - Edit yapmadan önce keşif (Explore agent / read-only) yap
  - Açık olmayan noktaları AskUserQuestion ile sor
  - Plan dosyasına ya da text özet olarak plan yaz, onay iste
  - Explicit "ilerle" / "yap" / "evet" gelmeden dosya editlemem
- "Edit moduna dön" / "yap artık" / "ilerle" gibi ifade → normal mode davranışına dön (planlama olmadan direkt aksiyon)
- System-reminder ile resmi plan mode aktif olduğunda kurallar daha katı (sadece plan dosyası edit'i); user-sözlü plan modunda biraz daha esnek olabilirim ama yine de keşif + onay sırası

---
name: feedback-oyuncu-dili-sorular
description: "Reader'a sorulan SORULAR da oyuncu diliyle — \"upsert/şablon/seed/prod yazımı\" gibi kelimelerle soru sorulunca \"ne sorduğunu anlamadım\" (2026-09-04)"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-09-03T21:46:06.270Z
---

**2026-09-04 — Reader:** *"ne sordugunu anlamadim bana anlatirken kod bilene degil oyun
bilene anlatir gibi anlat ben kodcu degilim oyuncuyum"*

Soru şuydu: *"Prod'a TEK yazım: `leaderboard_reward` bildirim şablonunu repo'daki hâliyle
upsert edeyim mi?"* — dört kod kelimesi (prod · şablon · repo · upsert) tek cümlede.
Global anayasa (*"teknik her şey OYUNCU DİLİYLE"*) cevaplara uygulanıyordu, **sorulara
uygulanmıyordu**. Aynı kusur: [[feedback-vakum-basari]] sınıfı — kural var, mekanizması yok.

**Why:** Anlaşılmayan soru cevapsız kalır; cevapsız soru işi durdurur. Reader'ın onayı
ancak neye onay verdiğini anlarsa bir onaydır.

**How to apply:** Reader'a giden HER soru (AskUserQuestion dahil) şu kalıpta: **(1) oyuncu
ne görüyor** (ekrandaki cümle birebir) → **(2) neden** (tek cümle, oyun dünyası benzetmesiyle:
"yama", "canlı sunucu", "save point") → **(3) ne değişecek** (oyuncunun göreceği yeni hâl) →
**(4) neye dokunmuyor** (oyuncu verisi, mekanik, para) → **(5) evet/hayır**. Yasak kelimeler
soruda: upsert · seed · şablon/template · repo · prod yazımı · migration · commit · dist.
Karşılıkları: "canlı sunucudaki metin" · "yama" · "kayıt" · "ayar değişikliği".

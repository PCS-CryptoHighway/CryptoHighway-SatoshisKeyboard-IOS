---
name: feedback-read-limiti-parcala
description: "Read aracının 25k token tavanı ÇAĞRI BAŞINA ve kapatılamaz; büyük dosya byte-haritasıyla dilimlenir, hiçbir dilim atlanmaz, her tur diske yazılır (Reader şikâyeti 2026-09-04)"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 087ff8ed-cd6c-4b6e-be53-9e1253a71021
  modified: 2026-09-04T00:57:54.802Z
---

**2026-09-04 — Reader:** *"File content (26756 tokens) exceeds maximum allowed tokens (25000)…
bu sorunu nasil cozucez ben istemiyorum 25.000 limit falan"* — ardından üç kez aynı istek:
*"tüm kelimelerin tamamını eksiksiz okuyup beynini günceller misin?"*

Ne oldu: 1,1 MB'lık envanter JSON'u ve 10.324 satırlık plan tek çağrıda okunamadı. Tavan
aracın kendisinde, çağrı başına; ayar yok, kapatılamaz. Reader'ın istediği tavanın kalkması
değil, **hiçbir kelimenin atlanmaması**.

**Why:** "Eksiksiz oku" isteğinde özet kaynağın yerine geçmez (Ü2 dersi: 797 RULE gövdesiz
çıktı, plan geçersiz sayıldı). Yarım okuma, okunmamış yarının "yok" sanılmasına dönüşür
([[feedback-yokluk-iddiasi]]). Bash ile `cat` ikame değildir: Bash çıktısı ~30 KB'de
kesilip dosyaya gider, ajan boşluğa bakıp uydurur ([[feedback-goruntu-okuma-uclu]]).

**How to apply:**
1. Önce dosyanın satır sayısını ve biçimini ölç (`wc -lc`); pretty-print JSON satır bazlı
   dilimlenebilir.
2. Byte haritası çıkar, ≤38 KB dilim (25k token'ın altında güvenli):
   ```
   awk 'BEGIN{s=1} {c+=length($0)+1; if(c>38000){print s"-"NR; s=NR+1; c=0}} END{print s"-"NR}' DOSYA
   ```
3. Her dilimi `Read offset/limit` ile oku; bir mesajda 4-7 dilim; **her turdan sonra özeti
   diske yaz** (compact her an gelebilir — diskte olmayan anlayış yok hükmündedir).
4. Sonunda kapsam kanıtı: "satır 1-N TAMAMEN okundu" cümlesi dilim listesiyle birlikte.
5. Worktree sandbox'ı çok satırlı python heredoc'larını reddedebilir; `Read` + tek satır
   `awk`/`grep` tercih edilir.

İlgili: [[feedback-vakum-basari]] · [[feedback-ham-sayi-yaniltir]].

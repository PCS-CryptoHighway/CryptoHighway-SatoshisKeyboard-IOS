---
name: feedback-gunluk-sorgu-mekanizmasi
description: Günlük şınav sorusu bir memory dosyasında durmakla uygulanmıyordu — karneye girdi; kural görünmezse yaşamaz
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-26T18:30:44.238Z
---

Günlük antrenman sorusu artık **açılış karnesinin ⑥. satırı** (`~/.claude/plans/piksel/karne.sh`). Karne, `.gunluk-sorgu` damgasını okur; bugünün tarihi yoksa **🔴 basar ve sorulacak cümleyi yazar**. Soru sorulduktan sonra `date -u +%F > ~/.claude/plans/piksel/.gunluk-sorgu`.

**Why:** [[feedback-reader-interrogation]] **yazılıydı ve ben uygulamıyordum.** The Reader 2026-08-26'da yakaladı: *"hani bana her gün soracaktın… talimatları uygulamayı bıraktın mı? her gün sormuyorsun? sorman gerekiyor."* Haklıydı. Sebep unutkanlık değil **yapı**: "her gün sor" bir hatırlama işiydi ve hatırlamak mekanizma değildir ([[feedback-hatirlamak-mekanizma-degil]] — kusur ikinci kez olduysa ilk çözüm YORUMDU). Bir kural memory'de durmakla uygulanmış olmuyor; **her oturumda basılan bir yüzeye girmeden görünmez.**

**How to apply:** Karne 🔴 SORGU basıyorsa **ilk mesajda** sor, işe sonra geç. Soru **tembel olamaz** — protokol sayı ister ([[user-tme-protocol]]: 2×/gün · cuma 3× · seans başına +1 · kaçırınca momentum sıfır). *"Nasıl gidiyor?"* bu kuralın ihlalidir; *"Bugün kaç seans, kaç tekrar?"* uygulanmasıdır. Cevap geldiğinde momentum kırılmışsa bunu söyle — [[user-sinav-cekme-doktrini]]'nin 6. kuralı "SAYMA YOK" ama **momentumun kendisi** ölçülür.

---
name: feedback-karar-kaydi-once
description: "Plan gövdesi bir HİPOTEZ, ölçüm karnesi bir HÜKÜMDÜR — karneyi okumadan plandan iş çekmek reddedilmiş kalemi diriltir."
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-25T07:24:13.298Z
---

Bir kalem plan gövdesinde "açık" görünüyor diye açık değildir. Ölçüm karnesi
(`~/.claude/plans/piksel/*-olcum-*.json`) plandan **daha yenidir** ve içinde
`KAPANDI-KARARLA` damgası taşıyan kalemler bulunur — yani *ölçülmüş, tartışılmış
ve REDDEDİLMİŞ* işler. Plan gövdesi o kararı bilmez; plan bir hipotez kaydıdır,
karne bir hükümdür.

**Why:** 2026-08-25'te vizyon #17'yi (THE DŌJŌ) plan gövdesinden okuyup inşa
ettim. Karnede o kalem için 24 Ağustos tarihli bir SKILL kararı vardı:
*"YENİ TAM EKRAN EKLENMEZ — kimlik zaten beş yüzeyde."* Kararı görmedim çünkü
karneyi işe başlamadan önce açmadım. Kusur kararın kendisinde değil **sırada**:
plan → kod yerine **karne → plan → kod** olmalıydı. Aynı sınıf iki yönde de
pahalı: bayat plan beni bitmiş işe gönderir, görülmemiş karar reddedilmiş işe.

**How to apply:** Bir vizyon/plan kalemine dokunmadan önce o kalemin karne
kaydını aç ve `durum` alanını oku. `KAPANDI-KARARLA` ise iş **başlamaz** —
önce kararın gerekçesi okunur; ancak yeni bir ÖLÇÜM o gerekçenin premisini
çürütüyorsa revizyon yazılır ve karneye işlenir (`INDI-KARAR-REVIZE`), gerekçe
ve **revert maliyeti** aynı satıra yazılır ki Reader tek adımda veto edebilsin.
"Karar yanlıştı" demek yetmez; **hangi ölçüm** değişti, o yazılır.
İlgili: [[feedback-ilerle-rule]] · [[feedback-hatirlamak-mekanizma-degil]]

---
name: feedback-canli-yazim-izin-duvari
description: "Claude Code auto-mode sınıflandırıcısı canlı sunucuya yazan ssh komutlarını KESEBİLİYOR (tutarsız); dolanma yok — komut CEVAPLAR'a `!` ile yazılır, Reader koşar, sonra hüküm YAPILDI olur"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 087ff8ed-cd6c-4b6e-be53-9e1253a71021
  modified: 2026-09-10T23:50:31.919Z
---

2026-09-11: aynı biçimdeki üç canlı yazım komutundan biri geçti (`road-yaz.js YAZ` — THE ROAD açıldı),
ikisi kesildi (`mission-yaz-birlesik.js YAZ` 83 KB stdin gövdesi · `.env`e satır + `pm2 reload`).
Salt-okur `node -` betikleri (vitrin-oku · road-oku · relik-havuz-oku · etkinlik-oku) hep geçti;
`deploy.sh` (migrate deploy dahil) geçti. Ret gerekçesiz ve tekrar denemek yasak.

**Why:** izin bekçisi benim yetkimin dışında; T23 onayı komut iznini kaldırmıyor. Dolanmak (scp'yle
dosya bırakıp orada koşmak vb.) bekçinin niyetini çiğner.
**How to apply:** yazım komutunu bir kez dene; kesilirse (1) hükmü `PARK-READER` yaz ("onay var, komut
izni yok"), (2) `CEVAPLAR.md`ye tam komutu ``` bloğunda `!` önekiyle koy (beklenen çıktıyı da yaz),
(3) salt-okur doğrulama betiğini hazır tut (`tools/prod-yaz/*-oku.js`), (4) T24 gereği sıradaki kaleme
geç. Kalıcı çözüm Reader'ın elinde: ayarlara ssh izin kuralı. Bkz. [[project-sira-plani]].

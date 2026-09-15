---
name: feedback-canlida-kurulu-calisti-degil
description: "Kod canlıda" ≠ "canlıda çalıştı" — deploy+kolon+worker kanıtı kullanım kanıtı değildir; damga iki katmanı ayrı yazar (F20.1, 2026-09-04)
metadata:
  type: feedback
---

TP/SL mührü (brief 08-03 "kırık, prod'da doğrulanana dek yasak") koda karşı BAYAT'tı; prod'da kolon + dist + iki worker canlıydı —
ama 673 pozisyonun SIFIRINDA TP/SL vardı. "Kurulu"yu "çalıştı" diye damgalamak sahte kesinlik olurdu.

**Why:** Deploy kanıtı (dosya mtime, /health, kolon) mekanizmanın VAR olduğunu gösterir; ÇALIŞTIĞINI yalnız gerçek bir tetikleme
(closeReason=TAKE_PROFIT|STOP_LOSS satırı) gösterir. Prisma sorgusunun kolon adıyla hatasız dönmesi kolonun kanıtıdır (P2022 atardı);
"0" satır ise vakum korumasıyla (toplam + dağılım) gerçek sıfır olarak okunur. Bkz. [[feedback-vakum-basari]].

**How to apply:** Bir mührü "prod'da doğrulandı" diye kaldırmadan önce iki soruyu AYRI cevapla: (1) kod/kolon/worker canlıda mı
(salt-okur ölçüm) · (2) gerçek bir kullanım/tetikleme kaydı var mı. (2) yoksa damga "ŞARTLI" olur, boşluk sayıyla yazılır, boşluğu
kapatacak ölçüm ayrı alt-faz (kimin elinde olduğu belirtilerek) doğar. Brief'teki "ajan kendi başına kaldıramaz" cümlesi brief'i
tüketen ajan içindir; yazan SKILL kanıtla günceller, Reader veto eder ([[feedback-reader-kontrol-listesi-yasak]]).

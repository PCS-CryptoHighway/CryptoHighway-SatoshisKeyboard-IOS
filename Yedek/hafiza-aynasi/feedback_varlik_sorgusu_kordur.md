---
name: feedback-varlik-sorgusu-kordur
description: "'X dosyada geçiyor mu' biçimindeki her metin nöbeti süstür; doğru soru KAÇ KEZ + NEREDE + HANGİ ROLLE — beş turda beş kez mutasyonla çürütüldü
metadata:
  type: feedback
---

**"X dosyada geçiyor mu?" biçiminde yazılan her metin nöbeti süstür.** Bir jeton aynı dosyada
birden fazla ROLDE bulunabilir — tanım, çağrı, yorum, log dizesi, ikinci bir dal, öteki dilin
cümlesi — ve varlık sorgusu hepsini "var" diye okur.

**Why:** 2026-09-07'de dört ardışık hatta, beş ayrı nöbette aynı biçim ısırmadı. Hiçbiri okuyarak
bulunmadı; hepsini mutasyon çürüttü:

| kural ne soruyordu | mutasyon niye ısırmadı |
|---|---|
| `--apply` geçiyor mu | bayrak TANIMDA duruyordu, kapı `if (false)` olmuştu |
| `deploy_artefakt_dogrula` geçiyor mu | İKİ çağrı vardı (`dist`, `dist.new`), biri ayakta kaldı |
| `SOL` geçiyor mu | EN cümlesinden silindi, TR cümlesinde duruyordu |
| `openSubscriptionManagement()` geçiyor mu | FONKSİYON TANIMI çağrıyı taklit etti |
| `.manageSubscriptionTap` geçiyor mu | olay İKİ dalda yazılıyor, biri ayakta kaldı |

**How to apply:** bir metin nöbeti yazarken üç soruyu BİRDEN sor —
1. **Kaç kez?** beklenen sayıyı yaz (`count() < 2` → kırmızı), "en az bir" değil.
2. **Nerede?** çalışan satırda mı — yorumlar ve heredoc gövdeleri AYIKLANIR (heredoc sonlandırıcısı
   varsayılmaz, `<<TOKEN`den okunur).
3. **Hangi rolle?** tanım mı çağrı mı, koşul mu log mu (`func`/`const` içeren satır ÇAĞRI değildir;
   bir bayrağın `if` içinde OKUNMASI ile tanımlı olması ayrı şeylerdir).

Ve tek sınav mutasyondur: kuralı yazdıktan sonra "bunu en ucuz nasıl atlatırdım" diye sor, o
mutasyonu KOŞ. Bir nöbetin doğru olduğunu düşünmek onu sınamak değildir.
Bkz. [[feedback_mutasyon_yesil_kalirsa]] · [[feedback_yorum_kodu_taklit_eder]] · [[feedback_vakum_basari]].

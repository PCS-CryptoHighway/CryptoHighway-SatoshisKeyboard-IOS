# SET MERDİVENİ · KANAL DÜZELTMESİ — SEVK NOTU (2026-09-11 · 21.6 · 3. tur)

> **Tek cümle:** iOS'ta canlı olan merdiven, ölü bir kanala bağlı ("Pieces fall
> in LFA") ve nöbeti bunu göremiyor. Kanonik içerik sunucuya taşındı; bu klasör
> iOS'a inecek bloğu ve reçeteyi taşır. Buradaki dosyalar YENİ; staged olan
> hiçbir dosyaya dokunulmadı.

**Kanonik kaynak (tek):** `CryptoHighwayServer/src/content/set-merdiveni/set-merdiveni.icerik.ts`
**Nöbet:** `CryptoHighwayServer/tests/icerik/set-merdiveni-nobet.test.ts` (14 yasa;
YASA-13 bu klasördeki bekleyen bloğu bildirimle BİREBİR eşler, YASA-14 canlı
tablo ölü cümleyi taşıdığı sürece borcu AÇIK tutar — iki yönlü mandal).

## Niye (ölçüm, yorum değil)

| iddia | kanıt |
|---|---|
| LFA düşüşü ÖLÜ | `lfa.drop.ts:kademeliDropHavuzu` → `NOT: RELIK_DISLAMA`; önekler `relik-onekleri.ts:DOKTRIN_RELIK_ONEKLERI` (BUSHIDO_/TEMPEST_/TETSU_); canlı `e5e02f5`; canlı sayım havuz 23 · relik 0 |
| RANK_SLICE CANLI | `run-worker.ts` → `startLFALeaderboardRewardWorker();` koşulsuz; `lfa-leaderboard-reward.worker.ts` `REWARD_TABLE` rank 1-25 eşya · `grantRewardItem` relik DIŞLAMAZ · `acquisition:'EARNED_RANK'`; prod 2026-08-31: "Primal Tetsu Anvil · Ancient Tanren Core" dağıtıldı |
| Kervan ÖDEME, kazanım değil | `kanal-haritasi.ts` `TERMINAL_CARAVAN` kazanimYolu:false · izYazar PURCHASED_GOLD; rozet basmaz |
| iOS nöbeti vakum | `tools/numbers/set_merdiveni_guard.py` `KANAL_CAPALARI` = resolveTieredDrop / consumable:false / EARNED_DROP — hepsi hâlâ dosyada VAR, kanal ÖLÜ; yeşil kalıyor |
| Renk deliği | `IdentityLadder.rozetRengi` `.ad → brandGold` SAHİPLİKTEN; Gold'la alınan 5/5 altın çıkar, sunucu `identityTitleEarned=false` der |

## Reçete — dosya sahibi tur uygular (sıra önemli)

1. **Dizeler.** `ContentPacks/set-merdiveni-strings.{en,tr}.strings`: üç anahtarın
   değerini `SetLadder.{en,tr}.strings.pending` ile DEĞİŞTİR
   (`identity.ladder.channel` · `identity.ladder.empty` · `identity.ladder.effect.named`),
   üç yeni anahtarı EKLE (`…effect.named.unproven` · `…channel.pace` · `…lore`).
   ⚠ `tools/i18n/set_merdiveni_dizeleri.py` YALNIZ EKSİK anahtarı ekler, mevcut
   değeri DEĞİŞTİRMEZ — üç değişen anahtar `Localizable.strings` içinde elle (ya da
   betiğe "değer farklıysa değiştir" dalı eklenerek) güncellenir; sonra betik koşulur.
2. **`IdentityLadderRail.swift`.**
   - Başlıktaki "KANAL — … TEK kazanım kanalı LFA düşüşüdür … resolveTieredDrop"
     paragrafı → RANK_SLICE çapaları (yukarıdaki tablo). Eğri paragrafı
     ("2/5 ≈ 152 Omegatsu…") → gün cinsinden: belirli hat 2/5 ≈ 15. gün · 3/5 ≈ 25 ·
     5/5 ≈ 74 (her gün tahtada; yalnız günlük tahtayla 17/30/87); herhangi hat
     7/14/45. Formül ve Monte Carlo sunucu nöbetinde yeniden hesaplanıyor.
   - `rozetRengi(.ad)`: altın YALNIZ kanıtla. Kaynak: tahta satırında sunucu
     `identityTitleEarned`; Dōjō'da satır yok ⇒ `UserItem.acquisition` →
     `KazanimIzi.coz(...).rozetBasar` hattın 5 kodu için de `true` ise kanıtlı
     (`unvanHesapla`nın "every" kuralının aynası; YENİ eşik yok). Kanıtlı:
     `Color.brandGold` + `Image(systemName: "checkmark.seal.fill")`
     (`UnvanMuhruDili.kazanilmisGlif`); kanıtsız: `hat.accent`, glif YOK, metin
     `identity.ladder.effect.named.unproven`. VoiceOver: kanıtlıda
     `UnvanMuhruDili.damga` ("PROVEN") okunur, kanıtsızda yalnız unvan.
   - Kanal cümlesinin altına `identity.ladder.channel.pace`; boş durumun altına
     `identity.ladder.lore` (yalnız `sahiplenilen == 0`).
   - HAREKET EKLENMEZ (PARK-OLCUM sürüyor: taban KIRMIZI 107 fps · 14,5 ms/s).
     Ölçüm indiğinde: `.animation(RDLMotion.honest(RDLMotion.reveal, travel: false), value: acik)`
     yalnız kilitli→açık geçişinde; tek atış; `repeatForever` yok.
   - Tören TETİĞİ (`SetCompletionHost.isComplete`) MÜHÜRLÜ — dokunulmaz.
3. **`tools/numbers/set_merdiveni_guard.py` Y1.** `DUSUS = lfa.drop.ts` +
   `KANAL_CAPALARI` (resolveTieredDrop / consumable:false / EARNED_DROP) →
   `ISCI = src/workers/lfa-leaderboard-reward.worker.ts` çapaları
   (`async function grantRewardItem(` · `acquisition: 'EARNED_RANK'` ·
   `rankEnd: 25, tierName: "Normal"`), `run-worker.ts` içinde
   `startLFALeaderboardRewardWorker();` koşulsuz, VE olumsuz çapa:
   `lfa.drop.ts` `kademeliDropHavuzu` gövdesi `NOT: RELIK_DISLAMA` taşımalı
   (dışlama kalkarsa kanal dirilir ⇒ cümle yeniden ölçülür). Y2'ye ek: `.ad`
   dalında `brandGold` yalnız kanıt koşulunun içinde; `checkmark.seal.fill` var.
   Dize sözlüğüne: EN "fall/falls/drop", TR "düşer/düşüş", "combo", "Omegatsu"
   oyuncu dizelerinde YASAK.
4. **`ContentPacks/set-merdiveni-content-pack.md`** §Kanal ve §Kazanım eğrisi:
   sunucu bildirimine işaret eden kısa bir bölümle DEĞİŞTİR; tabloyu ikinci kez
   yazma (çift kaynak).
5. Sunucuda `SEVK_BORCU.durum` → `'KAPANDI'` (YASA-14 canlı tablo temizlenince
   bunu ZORLAR; unutulamaz).

## Anayasa kontrolü (değişmeyenler)
P1X satılmaz · loot box yok · basamak satılmaz · sahte kıtlık / geri sayım yok
(kapanış saati sabit, sayaç yazılmaz) · parça stat vermez (`kozmetikParcaMi`
`codes`tan türer) · kazanılan ≠ satın alınan: altın + glif yalnız kanıtlı 5/5 ·
LFA'ya sıfır temas · tap zone'a gesture yok.

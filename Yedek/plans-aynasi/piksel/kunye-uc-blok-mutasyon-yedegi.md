# KÜNYE — ÜÇ BLOK · MUTASYON KARNESİ

Nöbet: `tests/kunye/kunye-uc-blok.test.ts` (28 test, DB'siz)
Kural: her mutasyon KENDİ yasasını kırar; kontrol YEŞİL kalır.
Karne her adımdan SONRA yazılır (öldürülen süreçte `finally` koşmaz).

| # | Mutasyon | Kırması beklenen yasa | Sonuç | Düşen testler |
|---|---|---|---|---|
| M0 | (mutasyonsuz taban) | — | 🟢 yeşil | — |
| M1 | DAL_KAYDI'na blueprint'i OLMAYAN bir eşya eklenir (ITM_007) | B · dal kaydı ≡ ITEM_BLUEPRINTS | 🔴 kırıldı | ayrık OLMAYAN altı kalemde blueprint = motor okuması; dal kaydı ≡ ITEM_BLUEPRINTS (iki liste ayrışamaz); dalsız eşya STAT CÜMLESİ BASMAZ ve sebebini yazar; sekiz dalın da MOTOR İFADESİ kaynakta duruyor; vitrin adı ↔ motor adı ayrışması BELGELİ (3 kalem) |
| M2 | rozet HER kopyada brandGold basar (kazanılan≠satın alınan silinir) | D · brandGold yalnız EARNED_* | 🔴 kırıldı | brandGold YALNIZ EARNED_* izde basılır — sözlüğün TAMAMI taranır |
| M3 | sessizlik cümlesine zımni VAAT eklenir ('soon') | C · vaat/aciliyet dili yasak | 🔴 kırıldı | hiçbir künye metni VAAT ya da SAHTE ACİLİYET taşımaz |
| M4 | kilitli satır %100 değilse GİZLENİR (satır silinir) | E · kilitli satır silinmez | 🔴 kırıldı | garanti cümlesi "şans" değil YOL anlatır; şart HER ZAMAN görünür ve sayı taşır (şans %100 olmasa bile) |
| M5 | PRISM okuması motordan koparılır (10 tabanı düşürülür) | B/H · sayı motorun okuduğu ifadenin aynası | 🔴 kırıldı | DOLU blok ① cümlesi motorun okuduğu SAYIYI taşır; belgeli iki ayrıklık GERÇEKTEN ayrık (kapanırsa bu nöbet kırılır) |
| K | yerel ad değişikliği + alan sırası (davranış aynı) | — | 🟢 yeşil kaldı | — |
| M0' | (geri yükleme sonrası taban) | — | 🟢 yeşil | — |

---

## ÇAKIŞMA GÖZLEMİ (raporlanır, DOKUNULMADI)

`src/features/refinement/refinement.service.ts` bu worktree'de **başka bir
hattın** commit edilmemiş değişikliğini taşıyor (2026-09-09 "garanti-yolu"
kalemi):

1. `BOOST_CHANCE_PER_SCROLL` · `MAX_BOOST_SCROLLS` · `EQUAL_LEVEL_BONUS`
   üçü `export` edilmiş (değerler DEĞİŞMEMİŞ: 5 / 5 / 50). Künye derleyicisi
   bu üç sabiti oradan İTHAL ediyor — kural iki yerde durmasın diye. ⚠ O
   değişiklik commit edilmezse künye modülü commit'li ağaçta derlenmez.
2. Ölçüm anında (00:26) canlı satır şuydu:
   `const effectiveChance = Math.min(baseChance + equalBonus, 100);`
   yani `totalBoostChance` toplamdan DÜŞMÜŞ hâlde. Bu bir MUTASYON izlenimi
   veriyor (aynı hattın kampanyası koşuyor), commit edilmiş bir karar değil.
   **DOKUNULMADI.** Künye nöbeti bu satıra bağlı değil; yine de yasa E'nin
   başına sabit-çapası konuldu ki o kampanya sabitleri oynatırsa düşüşün
   SEBEBİ görünsün.

Künye nöbeti DB'siz ve bu gürültüye kör: 28/28 yeşil (M0 · M0' · son koşum).

# 🔴 BULGU — ENVANTER 2.748 DİYOR, DİSKTE 919 GÖVDE VAR

**Tarih:** 2026-08-19 · **Ölçüm:** `~/.claude/plans/autenticity-envanter-2026-08-16.json`

## Ölçüm

```
sayimlar        : RULE 797 · READER 209 · OPEN 495 · CLOSED 937 · BLOCKED 154 · STALE 199   = 2.791
üst sayaç       : tekil 2.748 · hamKalem 2.757 · kural 797 · kapali 961 · bayat 199
diskteki diziler: ACIK 471 · READER 206 · BLOKLU 154 · kapaliKalemler 88 · bekleyen 0
                  → TOPLAM GÖVDE 919
```

`verdict` alanına göre gerçek gövde dağılımı:

| Kova | Sayaç | Gövde | Fark |
|---|---:|---:|---:|
| **RULE** | **797** | **0** | **−797** |
| CLOSED | 937 | 98 | −839 |
| STALE | 199 | 10 | −189 |
| READER | 209 | 171 | −38 |
| OPEN | 495 | 471 | −24 |
| BLOCKED | 154 | 154 | 0 |
| **TOPLAM** | **2.748** | **919** | **−1.829** |

## Ne anlama geliyor

**1.829 kalem yalnız SAYAÇ olarak yaşıyor.** İddiası var, gövdesi yok:
`claim` yok, `evidence` yok, `remainingWork` yok. Yani o kalemler
- yeniden okunamaz,
- doğrulanamaz,
- bir işe çevrilemez.

**En ağırı RULE 797.** Ana plan (KATMAN 1.5) onu şöyle tanımlıyor:
> *"RULE 765 = oyunun anayasa envanteri (ilk kez tek listede) — yeni işte
> çapraz-kontrol kaynağı; ihlal denetimlerinde bu liste taranır."*

O liste **yok**. Taranacak bir şey yok. Ve The Reader'ın 2026-08-19'da istediği
*"tüm istenilen ve **olması gerekenleri** tespit et"* ifadesindeki **"olması
gerekenler" ekseni birebir bu eksik 797'dir.**

## Sınıfı — bu oturumun tanıdığı hata

Bu, oturum boyunca dört kez yakalanan sınıfın aynısı:

| Vaka | İddia | Gerçek |
|---|---|---|
| `/health` storefront | "clean" | hiç bakılmamıştı |
| `/admin/kpi` | `revenueUsd: 0` | 9 satışın tutarı BİLİNMİYORDU |
| scheduler logu | `[16] jobs running` | 14 kayıtlıydı (sabit dize) |
| LFA ödül logu | "80 oyuncuya dağıtıldı" | sayaç koşulsuz artıyordu |
| **envanter** | **"2.748/2.748 hükümlü, SIFIR bekleyen"** | **919 gövde** |

Hepsinin kökü tek: **tamlık iddia eden bir sayı, kanıtı olmadan.**
Ve `autenticity-bekleyen-dogrulama.json` bunu mühürlemiş:
`{"durum": "TAMAM — 2.748/2.748 doğrulandı", "bekleyen": 0}`.

## Neden böyle oldu (mekanizma, suçlama değil)

Envanterin üretim koşusu **254 ajanlık bir resume zinciriydi** ve kredi duvarı
üç turda aşıldı. Her resume yalnız KIRMIZILARI yeniden koşturdu; **sayaçlar
birikti ama gövdeler yalnız son turun dizilerine yazıldı.** `kapali: 961` skaler
sayacı ile `kapaliKalemler: 88` dizisinin yan yana durması bunun izidir.

Yani kayıp bir yalan değil, **bir birleştirme kusuru** — ama sonucu aynı:
*okunmayan külliyat, alınmamış külliyattır.*

## PİKSEL PLANI'na etkisi — Ü2 fazı değişti

Plan Ü2'yi *"797 RULE kalemini kullan"* diye yazmıştı. **Yapılamaz.**
Ü2 artık **yeniden çıkarımdır**: "olması gerekenler" ekseni külliyatın 222
dosyasından **sıfırdan** üretilecek ve bu kez **gövdesiyle** diske yazılacak.

**Ve bu, yeni planın kendi kapısına bir madde ekler:**
> Hiçbir sayaç, karşılığında gövde olmadan yazılmaz. `jq '[.kalemler[]] | length'`
> ile `sayimlar` toplamı **eşit olmak zorundadır**; eşit değilse plan geçersizdir.

## Kaybolmayan ne var

Silinen bir şey yok — gövdeler hiç yazılmamış. Kaynak külliyat (222 dosya,
821.709 kelime) **yerinde duruyor**, yani yeniden çıkarım mümkün.
`geriAlinanIddialar_2026_08_16` (4 kalem) ve 45 serbest-biçim oturum günlüğü
bloğu da yerinde — onlar gövdeli.

# Blok 381 · O1 sonrası R1 sayımı (2026-10-22) · 2 koşu × EN/TR · KABUL

Okuma kuralı `karne/ilk-371/OKUMA.md` (aynı satır biçimi). Bu dosya **sayımlardır**: kimlik doğum/ölüm,
çağrı, görev başlangıcı. Sayım yükten ve API yanıtından bağımsızdır; hang/ms karar girdisi değildir.

Ortam: klon sim **SK-ustcam-381** `8F838122…` (← SK-ilk-356; SK-ilk-365 başka oturumda açıktı),
imzalı Release build-for-testing, `SK_API_BASE=http://127.0.0.1:3000`, b0 = `SK_K4_ABLATION`
(derleyici satırında `-DSK_K4_ABLATION` 30, `USTCAM_DUZ` 0). Ürün yuvası O1 (`fa63a488`).
Koşu: `scripts/kaydirma-olc.sh` `TEST_RUNNER_SK_K4=kimlik,sayac,yayin_ad TEST_RUNNER_SK_K4_KISA=1
SK_IZ_MODU=sistem SK_PAY_ESIK=100`. **4 testin 4'ü geçti.** Yük kapısı betikte her dil öncesi
(1 dk load < 40, xcodebuild < 3) + sürücüde koşu başında: 5433 · 6380 · 3000 açık.

## Sayımlar (Pro › ACTIVITY ilk dokunuş, 6 s pencere)

| Koşu · dil | `activity` doğum / ölüm (ms) | `activity:bas` | `fetchEquippedItems` | ustcam pro `t → f` |
|---|---|---|---|---|
| 1 EN | [-1] / [] | 1 (179) | **2** | -87 |
| 1 TR | [-1] / [] | 1 (177) | **2** | -4 |
| 2 EN | [-1] / [] | 1 (204) | **2** | -87 |
| 2 TR | [-1] / [] | 1 (213) | **2** | -95 |

**Kabul (orkestra iş metni):** Activity doğum **1** ✅ · `fetchEquippedItems` **2** ✅ — 4/4.
`lfabutton` ve `lfaequip` de 1 doğum, 0 ölüm. Kök onAppear 1 (süreç başından; pencerede kök VC değişimi 0).

| | 371 R1 (eski if/else) | 371 R4 (dalsız ikiz) | **381 R1 (O1 ürün)** |
|---|---|---|---|
| activity doğum / ölüm | 2 / 1 | 1 / 0 | **1 / 0** |
| `fetchEquippedItems` | 4 | 2 | **2** |
| ustcam `t → f` | Activity'den SONRA (138–262 ms) | ÖNCE (-5 … -101) | **ÖNCE (-4 … -95)** |

O1 ürünü R4 ikiziyle aynı davranıyor: dal geçişi Activity kurulmadan biter, tek kimlik kalır.

## Görsel (karşılaştırma `kare/`)

- `r1-kosu2-{en,tr}-pro-activity.png` (inset hâli, `icerikte = false`): üst cam (çubuk + ray) inset'te,
  ACTIVITY çipi seçili, içerik camın altından başlıyor. 371 R1 koşu 2 EN karesiyle (eski kod) üst
  bar, ray ve "True Position" kartı aynı yükseklikte. Farklar veridir (H2O, DAY ONE, seri satırı:
  Redis 6380 açık + Blok 373/375 rozet hâlleri).
- **İçerikte hâli (Pro kökü, `icerikte = true`): kare ÖLÇÜLEMEDİ** — UITest Pro köküne dokunup kare
  almadan ACTIVITY'ye geçiyor. Kodla: içerikte hâli = eski `content.overlay(SKSaatSeridi)` + koşulu
  yanlış boş `safeAreaInset` kapanışı (0 pt, `spacing: 0`). Sayaç bu hâlin çizildiğini gösteriyor
  (ustcam pro `t`), çökme yok.

## Ortam: yanıta bağlı değerler (karar girdisi DEĞİL)

- `/health` 503 "degraded": db ok, redis true, `activeMission`/`liquidationWatcher` worker'ları yok
  (orkestra API'si, worker'lar ayrı süreçte). Sayımı etkilemez.
- LFA yayını 19 (dört koşuda). `yayin_ad`: `isEquipmentLoading` ×4 · `getLfaIsLoading` ×2 ·
  `getLfaItemsError` ×2 · `isBadgeLoading` ×2 · `isBadgeSlotsLoading` ×2 · yanıt yayınları.
  `isBadgeLoading` artık ×2 (371'de Redis kapalıyken ×0; rozet kartı 373'ten beri kendi isteğini atıyor).
- **Hang/iz:** koşu 1 EN tetikte 1 dk load **138** (yük kapısı başta açıktı, tetikte sıçradı);
  xctrace SIGINT'e 900 s'de yanıt vermedi → kendi PID'iyle KILL, iz BOZUK. Öteki izlerde pencere
  damgası yok/dışında → hang ms **ÖLÇÜLEMEDİ**. 20 ms kapısı (R1 ↔ eski R1) ayrı, düşük yükte koşulur.

## Dosyalar

- `sayim/r1-kosu{1,2}-{EN,TR}-sk-k4.txt`: ham K4 satırları (`K4 sayac` · `K4 kimlik` · `K4 yayin_ad`).
- `kare/r1-kosu2-{en,tr}-pro-activity.png`: UITest karesi.

# DURUM — IOS (2.0 hattı)

> İmleç. 1.3 tarihçesi `Arsiv/DURUM-1.3.md`de.

## 2026-09-21 · M1-A kapanışı

**Dal:** `sk` @ `0a196425` — **uzakta değil** (aşağıya bak).
**Derleme:** `** BUILD SUCCEEDED **` (Xcode 27, generic iOS Simulator, Debug).
**Nöbet:** 334 nöbet · **4 kırmızı** (73 → 22 → 7 → 4).
Sınıflama ve gerekçeler: `reports/M1-A-nobet-siniflamasi.md`.

**Yapılanlar (M1-A4):** sürüm 2.0/2001, bundle ID değişmedi; API tabanı
`SK_API_BASE`ten (üretim adresi Debug ikilisinde yok — ölçüldü); ATS'e
`NSAllowsLocalNetworking`; kancalar kurulu; cherry-pick `c0a88402` gereksiz
çıktı (içerik tabanda, `tek_atis_devam_guard` yeşil).

**Körlük temizliği:** nöbet filosu eski ajanın ev dizinine mutlak yolla
bakıyordu. 27 + 11 dosyada yollar `Path.home()` ile portatif yapıldı,
worktree-tek adaylar depo köküne genelleştirildi, beklenen adlar
`tools/ortak/sunucu_koprusu.sh` ile symlink olarak kuruluyor (Server, IOS ve
RN; RN **kilitli referansa** bağlanır, 2.0 çatalına değil).

**M1-A7 birleştirmesi:** `feat/gorsel-deneyim` çözüldü, derleniyor ve
**`birlesme/gorsel-deneyim`** dalında duruyor — `sk`ye alınmadı, çünkü
merged ağaç bir yasayı çiğniyor ve üç mandalı kırıyor (ayrıntı o commit'in
mesajında ve `reports/M1-A7-birlestirme-provasi.md`de). `feat/ev-ekrani`
alınmadı (Reader hükmü).

## ⏸ Push'u bekleten 4 kırmızı (üçü Reader kararı)
1. `anayasa_kapi_kaydi_guard` — GEREK-0697 **LFA donukluğu** kaydı. Çevirmedim.
2. `kapi_damgasi_kanitli_guard` — GEREK-1295 güvenlik ayarı (`.claude/settings.json`).
3. `build_borcu_guard` — 1.3 treninin kuralı; "398 yap" koruma kuralı 3'le çelişir.
4. `kare_uyumu_guard` — `karne/probe` kareleri M1-B5'te doğar.

`--no-verify` kullanılmadı (Reader kararı 2026-09-20). Kararlar gelince
nöbet yeşile döner ve push normal yoldan gider.

# DURUM — IOS (2.0 hattı)

> Bu dosya **imleçtir**, tarihçe değildir. Her alt adım burayı günceller.
> 1.3'ün tarihçesi `Arsiv/DURUM-1.3.md`de duruyor.

## 2026-09-20 · M1-A4

**Yapıldı**
- `sk` dalı `inis/gorsel-1`den doğdu (f839d1f1). Commit `8912dc6e`.
- Sürüm 1.3/397 → **2.0/2001**. Bundle ID değişmedi.
- API tabanı derleme ayarından. **Ölçüm:** derlenmiş Debug bundle'ında
  `api.cryptohighway.app` **0 isabet**, `localhost:3000` `CryptoHighway.debug.dylib`
  içinde. ATS'e `NSAllowsLocalNetworking` (yerel sunucu; internete düz metin kapalı).
- Planın istediği cherry-pick `c0a88402` **yapılmadı, gerekmedi**: içeriği tabanda
  zaten var (7e586fd2). Kanıt: `tek_atis_devam_guard` → 4 continuation, hepsi
  sarmalı, çıplak resume 0.
- Derleme: `** BUILD SUCCEEDED **` (Xcode 27, generic iOS Simulator, Debug).
- Kancalar kuruldu. `pre-push` çalışıyor ve kırmızıda push'u **reddediyor**
  (sınandı).

**Nöbet durumu:** 334 nöbet · kırmızı **73 → 22**.
Düşüş içerik düzeltmesinden değil, **körlüğün kaldırılmasından** geldi: 26 nöbet
sunucu deposuna eski ajanın ev diziniyle mutlak yolla bakıyordu (PermissionError),
7'si yalnız `kusak-0` worktree'sini aday sayıyordu. Yollar `Path.home()` ile
portatif yapıldı, adlar `tools/ortak/sunucu_koprusu.sh` ile symlink olarak kuruldu.

**Kalan 22 kırmızının hepsi "ÖLÇÜLEMEDİ"** — içerik ihlali değil. Eksik defterler:
`~/.claude/plans/piksel/{yuzeyler,talepler,kapi-dogrulama,anayasa,anayasa-ek,gerek-ham}.json`,
`autenticity-envanter-2026-08-16.json`, `(ARSIV-)continue-nifty-pnueli.md`,
`karne/probe` kareleri (repo içi, M1-B'de üretilecek),
`tools/numbers/teslim-log` telefona kurulum defteri.
Kopyalama betiği: `M0/defter-kopyala.sh` (Reader `sudo` ile koşar).

## ⏸ Sırada
- Defterler inince `bash tools/nobetler.sh` yeniden; **yeşille normal push**
  (`--no-verify` yok — Reader kararı 2026-09-20).
- Kalan kırmızılar "gerçek ihlal" / "2.0'da geçersiz" diye ayrılır; geçersizler
  nöbetin kendi istisna mekanizmasıyla, **gerekçesi yazılarak** kapatılır.
- `sk` dalı **uzakta yok**: push nöbet yeşilini bekliyor.

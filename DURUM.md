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

## AÇIK İSTİSNALAR (Reader hükmü 2026-09-21 · kalıcı istisna yok)

Her biri kendi koşuluyla ölür ve gerekçesi HER KOŞUDA ekrana basılır.

| # | Nöbet | Neden | Kendiliğinden kapanma koşulu |
|---|---|---|---|
| 1 | `anayasa_kapi_kaydi_guard` · GEREK-0697 | Anayasa kaydı esastır; anma `kapi_iddiasi_kapisi.py`nin DOCSTRING'inde, 2026-09-08 düzeltmesinin örneği olarak | GEREK-0697 bir kapının **KODUNA** yazıldığı an düşer (`_kodda_mi()`; yorum/docstring sayılmaz). Mutasyonla kanıtlı. |
| 2 | `build_borcu_guard` | 1.3 treninin kuralı; "398 yap" koruma kuralı 3'ü çiğnetir. 2.0'ın ilk telefon karnesi M1-B5 | Ağaçta `TestFlight N` (N ≥ 2000) commit'i doğduğu an düşer — ilk 2.0 yüklemesi kapıyı geri getirir |
| 3 | `kare_uyumu_guard` | `karne/` versiyonlanmaz; kareler `-uiProbe` koşusuyla doğar, taze klon tanımı gereği kırmızı | Kareler doğarsa dal hiç çalışmaz; doğmazsa **2026-10-05**'te kırmızı yanar (14 gün, koda yazılı) |
| 4 | `lfa_only_launch_kapisi` (Server) · yalnız Y2 | Üretim operasyon kapısı; canlı sunucu okuması koruma kuralı 1'e aykırı. Y1 (kod) her koşuda koşar | `--prod`/`--kanit` ile çağrılınca ya da `SK_YAYIN_HAZIRLIGI=1` ortamında düşer. Mutasyonla kanıtlı. |
| 5 | `kaynak_haritasi_kapisi` (Server) · 2 gönderme | `fazlar/00-INDEKS.md`in andığı `YERLESIM-TABLOSU.md` ve `anatomi-tuvali/SPEC.md` **1.3 arşividir**, 2.0'ın tasarım girdisi değildir (Reader 2026-09-21); eski hesaptan başka hiçbir şey alınmaz | `fazlar/00-INDEKS-2.0.md` doğduğu an (M1-B'de 2.0 kendi kaynak haritasını yazınca) ya da **2026-10-05**. İkisi de mutasyonla kanıtlı. |

**Mandal hareketleri (gerekçeleri commit'lerde):** vakum tabanı 6 → 5 (`bef8b268`) → 6 (`b91bedf3`); android park `rn_src_dosya` 719 → 716 (`d6d970d9`).

## ⏸ Push'u bekleten tek kırmızı

`kapi_damgasi_kanitli_guard` — GEREK-1295'in kanıtı `.claude/settings.json`;
dosya henüz yok. İçeriği önerildi (yalnız kısıtlayan 20 kural, sıfır yeni
izin: `--no-verify`, force push, `eski`ye push, `secrets/` ve `.env` okuma,
`tools/prod-yaz` çalıştırma, ssh/scp/pm2, üretim adresine curl/psql).
**Reader onayı bekleniyor; onaylanınca dosya kurulur, nöbet yeşile döner ve
push normal yoldan gider.** `--no-verify` kullanılmadı.

## Nöbet: 334 nöbet · 1 kırmızı (73 → 22 → 7 → 4 → 1)

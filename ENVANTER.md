# ENVANTER — her şeyin tam listesi (2026-09-15 18:55 ölçümü)

> Senin isteğin (21.264): *planlar, artifactler, hafıza, motorlar, talepler, istekler,
> talimatlar, kurallar, üretim gereken içerikler — toplam sayılar, isimleriyle,
> içlerinde ne olduğu altında.*
>
> Bu dosya ELLE YAZILMADI: `python3 scripts/envanter-uret.py` diskten sayar ve üretir.
> Harita için `HARITA.md` (nerede durur), liste için bu dosya (ne var).

## ÖZET — toplam sayılar

| ne | kaç | nereden |
|---|---|---|
| Plan belgesi (plans kökündeki .md) | **27** | ~/.claude/plans/*.md |
| Plans klasöründeki TÜM dosyalar | **136** | ~/.claude/plans (git ve gizli dosyalar hariç) |
| Artifact (claude.ai'de yayınlanmış sayfa) | **9** | claude.ai listesi · okundu 2026-09-15 |
| Hafıza notu | **140** | 2 hafıza dizini · feedback 66 · project 59 · user 8 · glossary 6 · reference 1 |
| Motor belgesi (anayasa · save point · defter · cevap · harita) | **42** | ~/.claude + oyun + sunucu depolarının kökündeki .md |
| Motor aleti (kapı · nöbet koşucusu · teslim · ayna) | **19** | tools/ + scripts/ içinde adıyla bilinen çalışan araçlar |
| Talep / soru (CEVAPLAR'da cevaplanan her mesajın) | **314** | oyun + sunucu CEVAPLAR.md `## ` girdileri |
| Kayıtlı talep (piksel/talepler.json) | **75** | ~/.claude/plans/piksel/talepler.json |
| Talimat (HUKUM-DEFTERI'nde senin cümlelerinle) | **38** | oyun + sunucu HUKUM-DEFTERI.md bölümleri |
| Hüküm (her turun kaydı, gerekçesiyle) | **951** | ~/.claude/plans/defter-hukumleri.jsonl |
| Kural — YASAK (bir daha denenmez) | **24** | oyun + sunucu HUKUM-DEFTERI.md |
| Kural — DOKUNULMAZ (bozulamaz) | **19** | oyun + sunucu HUKUM-DEFTERI.md |
| Kural — güvenlik çiti | **7** | sunucu CLAUDE.md |
| Kural — bana verdiğin düzeltme notları | **66** | hafıza `feedback_` notları (3. bölümde adıyla) |
| Kural — makineye çevrilmiş (oyun nöbeti) | **332** | oyun `tools/**/*.py` — nobetler.sh'ın kendi keşif kuralıyla · nöbet olmayan yardımcı 112 |
| Kural — makineye çevrilmiş (sunucu nöbet aleti) | **33** | sunucu `tools/nobet/` (yedekler hariç) |
| İçerik adayı (F21 — 228 ekrandan hasat) | **36** | F21 üretim hattı günlüğü |
| İçerik paketi (üretilmiş içeriğin tek kaynağı) | **26** | oyun `ContentPacks/*-content-pack.md` |
| Alt-faz (planın iş kalemleri) | **375** | `fazlar/00-INDEKS.md` TABLO 1 · açık 298 |

---

## 1 · PLANLAR — 27 plan belgesi · klasörde toplam 136 dosya

> Nereden sayıldı: `~/.claude/plans/` (kök .md dosyaları + alt klasörler; `.git` ve gizli dosyalar hariç)

| # | plan | satır | içinde ne var |
|---|---|---|---|
| 1 | **KARNE.md** — DÜRÜST KARNE — "784 binin ne kadarı oyunda?" | 81 | Üretildi: 2026-09-04T16:45:33+03:00 · tools/plan/karne.py (kaynaktan türetilir; elle sayı yok) · ölçülemeyen kalem [ÖLÇÜLEMEDİ], tahmin yok · bu bir övünme belgesi değil… |
| 2 | **PLAN.md** — PLAN — Autenticity · MONEY IN (canlı plan · ≤300 satır) | 272 | 📁 NEREDE NE VAR (2026-09-04, Reader: "planları karıştırma, continue-nifty-pnueli.md'ye dokunma"): |
| 3 | **before-recla-plan.md** — BAĞ MİMARİSİ ANA PLANI — MLBB Bağı × Authenticity × MONEY IN (2026-08-07) | 639 | 🗄 ARŞİV — TAM SOĞURULDU. Buradan iş çekilmez. (ölçüldü 2026-08-23) |
| 4 | **canli-rapor-money-in.md** — CANLI RAPOR — MONEY IN (kesinti-güvenli çalışma günlüğü) | 3732 | Önceki dalga kapandı: T10'un iki yarısı da canlı · M-3 onarıldı · |
| 5 | **continue-adaptive-nebula.md** — PLAN — "TÜM İSTEDİKLERİN" MUHASEBESİ + referans/24 HATTININ ÖLÇÜMÜ (2026-09-03 · bu oturum) | 380 | Bu gece ne yaptım: Oyunun bütün görev günlüğünü açtım — senin bugüne kadar istediğin 75 şey, verdiğin |
| 6 | **continue-nifty-pnueli-tasarim-anlatim.md** — (ajan dökümü) | 178 | JSON satırları — bir ajanın ham konuşma kaydı; okunur bir belge değil |
| 7 | **continue-nifty-pnueli-tasarim-chrome.md** — (ajan dökümü) | 158 | JSON satırları — bir ajanın ham konuşma kaydı; okunur bir belge değil |
| 8 | **continue-nifty-pnueli-tasarim-sinyal.md** — (ajan dökümü) | 143 | JSON satırları — bir ajanın ham konuşma kaydı; okunur bir belge değil |
| 9 | **continue-nifty-pnueli.md** — BAĞ MİMARİSİ ANA PLANI — MLBB Bağı × Authenticity × MONEY IN (2026-08-07) | 10324 | 📛 ÖZEL İSİM (The Reader, 2026-08-15): bu külliyatın adı Autenticity - MONEY IN. |
| 10 | **gercek-zihin-egitimi.md** — GERÇEK ZİHİN EĞİTİMİ — Doktrin Çıkarımı ve LFACore'a Çekirdekleme | 268 | Opus arası hattı. Fable hattı (AUTHENTICITY vitrinleri) buna paralel durur ve |
| 11 | **giris-zinciri-scout.md** — GİRİŞ ZİNCİRİ — keşif çıktıları (wf65b4f23a-b76, limit öncesi tamamlanan 2 ajan) | 307 | ✅ KAPANDI — 15/15 madde kodda (ölçüldü 2026-08-23). |
| 12 | **icerik-uretimi-2026-08-19.md** — İÇERİK ÜRETİMİ — 228 referans ekranından CryptoHighway'e özgü derinlik | 532 | Belge: icerik-uretimi-2026-08-19.md · Gövde (2. koşuş): 2026-08-22 |
| 13 | **kulliyat-sindirim-2026-08-14.md** — PLAN KÜLLİYATI SİNDİRİMİ — DECISION/Very Concise Very Detailed PLAN (2026-08-14) | 437 | 12 hüküm dosyası, 6 paralel okuyucu. Kaynak: wfe4804e2a-5f9. |
| 14 | **kusak-0-pr.md** — KUŞAK 0 — TASLAK PR GÖVDESİ (2026-08-29) | 94 | Dal yüklendi: worktree-kusak-0 → origin (ölçüldü: rev-list --count |
| 15 | **piksel-plani-2026-08-19.md** — (başlıksız) | 159 | derinlik-ham.json'un 228 kalemi hiçbir kaleme bağlanmadı. Bu bir kapsam kararı değil, atlanmış bir eksen. |
| 16 | **play-listeleme-uyum-paketi.md** — PLAY LİSTELEME UYUM PAKETİ — kopyala-yapıştır (2026-08-29) | 269 | ✅ YETKİ ALINDI (2026-08-29): servis hesabı Play API'ye erişiyor |
| 17 | **referans-analizi-43.md** — REFERANS ANALİZİ — 43 EKRAN GÖRÜNTÜSÜ | 575 | Amaç (The Reader, 2026-08-11): "Bu fotoğraflardan hem hangi tuşun nerede olduğunu |
| 18 | **selam-bubbly-quiche.md** — CryptoHighway — "Vay Anasını" Görsel Devrim Planı | 315 | Görsel deneyimi gören "vay anasını, bu oyuna bağımlı oldum" demeli. Oyuncu karakterize olmalı, bağ kurabilmeli ki bağımlı olsun — gerçek zihin eğitimini her gün ancak bö… |
| 19 | **selam-nifty-canyon-agent-a9ee515b89f37dd4b.md** — CryptoHighway Android (React Native) — EKSİKSİZ İÇERİK ENVANTERİ + PLAN/TALİMAT/HAFIZA DÖKÜMÜ | 39 | NOT: Bu içerik, hedef dosya /Users/ustareader/Documents/CryptoHighwayRaporlari/2026-08-27/01-android-icerik-envanteri.md için hazırlanan TAM rapordur. Oturum plan modund… |
| 20 | **selam-nifty-canyon-agent-aba5a370b949118f6.md** — CryptoHighway RN — Android Bug/UX Analizi Planı | 38 | Depo: /Users/ustareader/Documents/CryptoH1/CryptoHighwayRN — 719 TS/TSX dosyası, ~86.861 satır kaynak kod. |
| 21 | **selam-nifty-canyon-agent-af0919a6405362f18.md** — CryptoHighway iOS — Bug/UX Analizi Planı | 23 | Statik kod taraması (salt-okunur) + iOS simülatörde canlı tur |
| 22 | **selam-nifty-canyon.md** — ÖNCE ALETİ DOĞRULA — sonra anatomiyi kur | 79 | Bugün anatominin parçaları kuruldu (EV tuvale göre · HalkaBar · MarketKapisi · halka geçişleri · 7 test) ama hiçbiri basılmıyor ve sebebi bulunamadı. |
| 23 | **selam-polymorphic-sonnet.md** — 4 PARMAK VURUYORSUN, HAKEM 1 SAYIYOR — sebebi bulundu, onarımı hazır | 135 | Omegatsu fazında 4 parmağınla aynı anda vuruyorsun. Sunucu (hakem) yalnız |
| 24 | **selam-rippling-raccoon.md** — KURUCU HEDİYESİ (keyboard early-reward · FOUNDER) — ölçülmüş durum + ana plana satır önerileri | 88 | ÖLÇÜM: 2026-09-03 · prod salt-okunur sorgu (ubuntu@api, node -r dotenv/config + prisma) + kod okuması (dosya:satır) · yazan: bu oturum (ana klasör, main) |
| 25 | **selam-snug-tower.md** — CryptoHighway — MONEY-IN GERÇEK DURUM ve KAPI PLANI (2026-09-04, v3) | 132 | Oyuncu diliyle yazıldı. Her iddianın yanında "eminim / emin değilim" var. Süre tahmini yok (senin kuralın: pacing yapılmaz). |
| 26 | **selam-vast-kay.md** — TAMAMLAMA PLANI — dört hattın hesabı · bitirme sırası · UI/UX katmanı | 332 | 1. "Adam gibi tamamla, ne üretecektin içerik olarak da ne yarım kaldı? 4 hat |
| 27 | **vizyon-her-yuzey-oyuna-ait-dogar.md** — VİZYON — HER YÜZEY OYUNA AİT DOĞAR | 128 | Reader (2026-09-15): "footing yazıyor gri background, bunun gibi bir |

**Kökteki öteki dosyalar:**

- `autenticity-bekleyen-dogrulama.json` — 0 KB
- `autenticity-envanter-2026-08-16.json` — 1095 KB
- `autenticity-envanter-2026-08-16.json.bak-2026-08-29b` — 1088 KB
- `autenticity-envanter.yedek-20260826-0222.json` — 1061 KB
- `authenticity-touch-map.json` — 85 KB
- `defter-circir.json` — 0 KB
- `defter-hukumleri.jsonl` — 1236 KB · **951 kayıt**
- `icerik-uretimi-2026-08-19.json` — 13 KB
- `is-defteri.jsonl` — 4964 KB · **10801 kayıt**
- `piksel-plani-2026-08-19.json` — 510 KB
- `vitrin-activity-spec.json` — 37 KB
- `vitrin2-terminal-spec.json` — 54 KB
- `vitrin3-cryptomarket-spec.json` — 60 KB

**Alt klasör `fazlar/` — 68 dosya:**

- `fazlar/00-INDEKS.md` (195 KB) — FAZ İNDEKSİ — 27 faz · 375 alt-faz (281 TAM LİSTE + 25 PK + 1 TALEP + 68 ölçümden doğan — kapı sayımı 375) · 165 açık PK · 75 talep: Tek gerçek kaynak bu dosyadır. tools/plan/indekskapisi.py bu dosyayı
- `fazlar/DEFTER-DURUSTLUK-KARNESI.md` (6 KB) — DEFTER DÜRÜSTLÜK KARNESİ — 2026-09-10: Kaynak: sekiz denetçi, defter-hukumleri.jsonl (464 hüküm) dilim
- `fazlar/F21-URETIM-DEFTERI.md` (21 KB) — F21 — ÜRETİM DEFTERİ: Tur tarihi: 2026-09-11 · İşlenen aday: 10 · Üretilen: 6 · Ölçüm bekleyen (PARK): 4
- `fazlar/I1-CAPRAZ-DEFTERI.md` (912 KB) — İ1 ÇAPRAZ DEFTERİ — "oyuncu ne yapar?": Kaynak: 228 referans ekranının oyuncuNeYapar alanları × CryptoHighway
- `fazlar/KAYNAK-HARITASI.md` (2 KB) — FAZ KAYNAK HARİTASI — indeksin adlarını DİSKTE çözer: Elle yazılmaz: python3 tools/plan/kaynakharitasikapisi.py --yaz
- `fazlar/kanit/0-1-durust-karne-2026-09-04.txt` (9 KB) — (başlıksız): F0.1 — DÜRÜST KARNE (5 tablo) · KANIT · 2026-09-04 (16:3x–17:0x)
- `fazlar/kanit/0-1-para-prod-2026-09-04.json` (2 KB)
- `fazlar/kanit/0-11-lfa-locked-imza-2026-09-07.txt` (5 KB) — (başlıksız): 0.11 — LFA-LOCKED İMZA NÖBETİ · KANIT
- `fazlar/kanit/0-13-teslim-hatti-hijyeni-2026-09-07.txt` (4 KB) — (başlıksız): 0.13 — TESLİM HATTI HİJYENİ · KANIT
- `fazlar/kanit/0-14-coin-kapsami-2026-09-07.txt` (6 KB) — (başlıksız): 0.14 — 3-COIN KAPSAM NÖBETİ · KANIT
- `fazlar/kanit/0-18-abonelik-canlilik-2026-09-06.txt` (7 KB) — (başlıksız): 0.18 — ABONELİKTE CANLILIK KOLONU · KANIT
- `fazlar/kanit/1-1-1-10-gorunurluk-2026-09-04.txt` (14 KB) — (başlıksız): F1.1 → F1.10 GÖRÜNÜRLÜK DALGASI — KANIT (2026-09-04)
- `fazlar/kanit/10-4-moderasyon-eylemi-2026-09-07.txt` (5 KB) — (başlıksız): 10.4 — SOHBET + MODERASYON (App Store 1.2) · KANIT
- `fazlar/kanit/10-5-lig-satin-alinamaz-2026-09-07.txt` (4 KB) — (başlıksız): 10.5 — LİG KADEMESİ: KAZANILIR, SATIN ALINAMAZ · KANIT
- `fazlar/kanit/10-6-susturma-cumlesi-2026-09-07.txt` (5 KB) — (başlıksız): 10.6 — SUSTURULAN OYUNCUYA NE SÖYLENİYOR · KANIT
- `fazlar/kanit/11-7-on-kayit-ios-istemcisi-2026-09-04.txt` (7 KB) — (başlıksız): F11.7 — ÖN KAYIT iOS İSTEMCİSİ · KANIT · 2026-09-04 (16:1x–16:5x)
- `fazlar/kanit/18-1-18-2-yas-kapisi-hesap-silme-2026-09-04.txt` (9 KB) — (başlıksız): F18.1 YAŞ KAPISI 17+ · F18.2 HESAP SİLME ASİMETRİSİ · KANIT · 2026-09-04 (15:2x–16:xx)
- `fazlar/kanit/18-10-firebase-apple-oauth-2026-09-06.txt` (5 KB) — (başlıksız): 18.10 — FIREBASE APPLE "OAuth code flow" YAPILANDIRMASI · KANIT
- `fazlar/kanit/18-11-yetim-hesap-2026-09-06.txt` (8 KB) — (başlıksız): 18.11 — POSTGRES ↔ FIREBASE AYRIŞMASI: KİM BU SATIRLAR? · KANIT
- `fazlar/kanit/18-13-anonim-yarim-dogum-2026-09-07.txt` (3 KB) — (başlıksız): 18.13 — ANONİM (MİSAFİR) YARIM DOĞUM · KANIT
- `fazlar/kanit/18-14-sahte-kitlik-2026-09-06.txt` (6 KB) — (başlıksız): 18.14 — HALKA AÇIK KITLIK SAYACI GERÇEĞİ SÖYLEMİYORDU · KANIT
- `fazlar/kanit/18-3-abonelik-yonetim-kapisi-2026-09-07.txt` (4 KB) — (başlıksız): 18.3 — ABONELİK İPTAL/YÖNETİM AKIŞI · KANIT
- `fazlar/kanit/18-4-veri-tasinabilirligi-operator-2026-09-07.txt` (6 KB) — (başlıksız): 18.4 — GDPR m.20 / KVKK m.11 VERİ TAŞINABİLİRLİĞİ · KANIT
- `fazlar/kanit/18-9-siwa-iptal-2026-09-05.txt` (10 KB) — (başlıksız): SIWA GRANT İPTALİ HESAP SİLMEDE — 18.9 — KANIT (2026-09-05, HAT ⑯)
- `fazlar/kanit/20-1-tpsl-longshort-bayat-2026-09-04.txt` (13 KB) — (başlıksız): F20.1 — TP/SL + LONG/SHORT mühürlerinin BAYAT damgası · KANIT · 2026-09-04 (13:0x–14:3x)
- `fazlar/kanit/20-10-yetim-packkey-2026-09-06.txt` (5 KB) — (başlıksız): 20.10 — SEZON PREMİUM YETİM packKey · KANIT
- `fazlar/kanit/20-11-para-etigi-nobetleri-2026-09-06.txt` (5 KB) — (başlıksız): 20.11 — PARA ETİĞİ FORMÜL NÖBETLERİ · KANIT
- `fazlar/kanit/20-12-tip-daraltma-2026-09-06.txt` (5 KB) — (başlıksız): 20.12 — DIŞ GİRDİ TİP DARALTMA TURU · KANIT
- `fazlar/kanit/20-13-gozetimsiz-para-isleri-2026-09-07.txt` (5 KB) — (başlıksız): 20.13 — GÖZETİMSİZ PARA İŞLERİ · KANIT
- `fazlar/kanit/20-14-logs-sinir-redaksiyonu-2026-09-07.txt` (4 KB) — (başlıksız): 20.14 — TELEMETRİ/LOG SUNUCU KAPILARI · KANIT
- `fazlar/kanit/20-16-bildirim-yon-kelimesi-2026-09-06.txt` (5 KB) — (başlıksız): 20.16 — BİLDİRİM OYUNCUYA YÖNÜN TERSİNİ SÖYLÜYORDU · KANIT
- `fazlar/kanit/20-17-20-18-cokus-teshisi-2026-09-05.txt` (15 KB) — (başlıksız): ÇÖKÜŞ TEŞHİSİ — 20.17 (13 Swift-trap çöküşün YERİ) · 20.18 (A53891BC %37 kirli kapanış) — KANIT (2026-09-05, HAT ⑭)
- `fazlar/kanit/20-20-0-15-0-16-kapi-guvenilirligi-2026-09-05.txt` (12 KB) — (başlıksız): KAPI GÜVENİLİRLİĞİ — 20.20 (deploy test kapısı kararsızlığı) · 0.15 · 0.16 (damga aleti) — KANIT (2026-09-05)
- `fazlar/kanit/20-21-20-22-20-23-sizinti-kaynaklari-2026-09-05.txt` (5 KB) — (başlıksız): SIZINTI KAYNAKLARI — 20.21 · 20.22 · 20.23 — KANIT (2026-09-05, HAT ⑬)
- `fazlar/kanit/20-24-forge-sigsegv-2026-09-05.txt` (7 KB) — (başlıksız): BUILD 285 SIGSEGV — 20.24 — KANIT (2026-09-05, HAT ⑰)
- `fazlar/kanit/20-25-20-47-cokme-kayitlari-2026-09-06.txt` (5 KB) — (başlıksız): ÇÖKME KAYITLARI ÇEKİLDİ — 20.25 KAPANDI · 20.47 DOĞDU VE İNDİ (2026-09-06, HAT ㉘)
- `fazlar/kanit/20-26-dis-kohort-2026-09-05.txt` (6 KB) — (başlıksız): DIŞ OYUNCU KOHORTU — 20.26 (+ ilk-oturum donmaları) — KANIT (2026-09-05, HAT ⑮)
- `fazlar/kanit/20-27-ilk-oturum-donmalari-2026-09-06.txt` (8 KB) — (başlıksız): İLK OTURUM DONMALARI — 20.27 — KANIT (2026-09-06, HAT ㉒)
- `fazlar/kanit/20-29-hata-sozlesmesi-2026-09-06.txt` (4 KB) — (başlıksız): HATA KODU SÖZLEŞMESİ — 20.29 — KANIT (2026-09-06, HAT ㉚)
- `fazlar/kanit/20-30-peak-donmus-2026-09-05.txt` (6 KB) — (başlıksız): LFA OTURUM ÖZETİ peak DONMUŞ — 20.30 — KANIT (2026-09-05, HAT ⑱)
- `fazlar/kanit/20-31-realtime-yaris-2026-09-05.txt` (8 KB) — (başlıksız): REALTIMESERVICE ÇOK-BAĞLAM YARIŞI — 20.31 — KANIT (2026-09-05, HAT ⑲)
- `fazlar/kanit/20-33-hesap-siniri-2026-09-06.txt` (7 KB) — (başlıksız): CİHAZDAKİ HESAP SINIRI — 20.33 — KANIT (2026-09-06, HAT ㉕)
- `fazlar/kanit/20-34-telemetri-tekrar-2026-09-06.txt` (5 KB) — (başlıksız): TELEMETRİ TEKRAR GÖNDERİMİ — 20.34 — KANIT (2026-09-06, HAT ㉗)
- `fazlar/kanit/20-35-flush-bayrak-2026-09-06.txt` (7 KB) — (başlıksız): KOPUKLUK SONRASI VURUŞ PATLAMASI → PACE/CADENCE — 20.35 (+20.36 · 20.38) — KANIT (2026-09-06, HAT ⑳)
- `fazlar/kanit/20-37-cevrimici-kume-2026-09-06.txt` (5 KB) — (başlıksız): ÇEVRİMİÇİ KÜMESİ — 20.37 — KANIT (2026-09-06, HAT ㉛)
- `fazlar/kanit/20-39-tap-w-seri-kuyruk-2026-09-06.txt` (3 KB) — (başlıksız): PROD TAP-BAŞI İŞLEM SÜRESİ (W) + SERİ KUYRUK KARARI — 20.39 — KANIT (2026-09-06, HAT ㉑)
- `fazlar/kanit/20-4-cokus-uc-katman-2026-09-04.txt` (13 KB) — (başlıksız): F20.4 — P0-3 ÇÖKÜŞ ÜÇ KATMAN ("crash-free altyapısı sıfır") · KANIT · 2026-09-04 (14:4x–15:3x)
- `fazlar/kanit/20-40-dusen-vurus-2026-09-06.txt` (4 KB) — (başlıksız): DÜŞEN KUYRUK VURUŞU — 20.40 — KANIT (2026-09-06, HAT ㉜)
- `fazlar/kanit/20-42-ses-yuku-2026-09-06.txt` (4 KB) — (başlıksız): AMBİYANS SES YÜKÜ + ÖLÜ ASSET — 20.42 · 20.44 — KANIT (2026-09-06, HAT ㉓)
- `fazlar/kanit/20-43-coachmark-yayin-2026-09-06.txt` (6 KB) — (başlıksız): COACHMARK YAYIN KALINTISI — 20.43 — KANIT (2026-09-06, HAT ㉔)
- `fazlar/kanit/20-46-rekor-tasinir-2026-09-06.txt` (6 KB) — (başlıksız): TÜM-ZAMANLAR REKORU TAŞINIR — 20.46 — KANIT (2026-09-06, HAT ㉖)
- `fazlar/kanit/20-48-ilk-toren-halkasi-2026-09-06.txt` (5 KB) — (başlıksız): "İLK" TÖRENİ HALKASI KURULDU — 20.48 (ilkiddiacapasi A ŞIKKI) — KANIT (2026-09-06, HAT ㉙)
- `fazlar/kanit/20-50-siralama-satin-alinamaz-2026-09-06.txt` (5 KB) — (başlıksız): 20.50 — SIRALAMA ANAHTARININ TAMAMI SATIN ALINAMAZ · KANIT
- `fazlar/kanit/20-9-billing-grace-haber-2026-09-07.txt` (4 KB) — (başlıksız): 20.9 — BILLING GRACE PENCERESİ OYUNCUYA SÖYLENİR · KANIT
- `fazlar/kanit/23-1-android-park-2026-09-09.txt` (14 KB) — (başlıksız): ═══════════════════════════════════════════════════════════════════════════
- `fazlar/kanit/25-2-prod-odul-teslimi-2026-09-03.txt` (2 KB) — (başlıksız): F25.2 — ÖDÜLLER FİİLEN DAĞITILIYOR MU? (prod, SALT-OKUR, 2026-09-03 02:5x +03:00; script koşup silindi)
- `fazlar/kanit/25-4-prod-bildirim-2026-09-04.txt` (2 KB) — (başlıksız): F25.4 — İLK GERÇEK "🏆" BİLDİRİMİ YENİ ŞABLONLA ÇIKTI (prod, SALT-OKUR, ölçüm 2026-09-04T01:29:08Z; node -e ile, prod'a dosya yazılmadı, satır güncellenmedi)
- `fazlar/kanit/25-4-prod-sablon-2026-09-04.txt` (1 KB) — (başlıksız): F25.4 — ödül bildirimi metni canlı sunucuda YENİLENDİ (Reader onayı 2026-09-04: "Evet, o bildirimi yenile")
- `fazlar/kanit/3-12-hiz-skor-satilmaz-2026-09-07.txt` (5 KB) — (başlıksız): 3.12 — ABONELİK / PAKET COPY: HIZ VE SKOR SATILMAZ · KANIT
- `fazlar/kanit/3-14-kazanim-fiili-2026-09-07.txt` (4 KB) — (başlıksız): 3.14 — CLAIM FİİLİ + MASTER↔FORGE SÖZLÜĞÜ · KANIT
- `fazlar/kanit/3-15-quantum-reforge-adi-2026-09-07.txt` (5 KB) — (başlıksız): 3.15 — MEKANİĞİN ADI: QUANTUM REFORGE · KANIT
- `fazlar/kanit/3-9-para-yuzeyi-dili-2026-09-07.txt` (5 KB) — (başlıksız): 3.9 — PARA/FİYAT YÜZEYLERİ COPY · KANIT
- `fazlar/kanit/6-34-geri-yukleme-paketi-2026-09-07.txt` (5 KB) — (başlıksız): 6.34 — RESTORE PURCHASES · KANIT
- `fazlar/kanit/7-1-anatomi-parmak-testi-2026-09-04.txt` (6 KB) — (başlıksız): F7.1 — KABUK KATMANININ DOKUNUŞ SAĞIRLIĞI — KANIT (2026-09-04, 09:0x–11:3x)
- `fazlar/kanit/7-20-ev-2026-09-04.png` (559 KB)
- `fazlar/kanit/7-20-madalyon-tapzone-2026-09-04.txt` (4 KB) — (başlıksız): 7.20 — TEK TUŞ (MADALYON) × LFA TUŞ SATIRI — KANIT (2026-09-04, 12:1x–13:xx)
- `fazlar/kanit/7-20-oda-2026-09-04.png` (2454 KB)
- `fazlar/kanit/7-20-terminal-2026-09-04.png` (428 KB)

**Alt klasör `piksel/` — 28 dosya:**

- `piksel/BULGU-envanter-govdesiz.md` (3 KB) — 🔴 BULGU — ENVANTER 2.748 DİYOR, DİSKTE 919 GÖVDE VAR: Tarih: 2026-08-19 · Ölçüm: ~/.claude/plans/autenticity-envanter-2026-08-16.json
- `piksel/anayasa-ek.json` (29 KB)
- `piksel/anayasa-kapi-olcumu-2026-08-23.json` (6 KB)
- `piksel/anayasa-tur1.md` (72 KB) — ANAYASA — "OLMASI GEREKENLER" (tur 1): Tarih: 2026-08-20 · Ham GEREK: 2125 · Kova: 12/14 başarılı
- `piksel/anayasa.json` (2404 KB)
- `piksel/canli-ihlal-hukum.json` (163 KB)
- `piksel/canli-ihlal-iddialari.json` (17 KB)
- `piksel/derinlik-bizim.json` (3 KB)
- `piksel/derinlik-ham.json` (276 KB)
- `piksel/derinlik-olcumu.md` (21 KB) — İÇERİK DERİNLİĞİ ÖLÇÜMÜ — referans oyun vs CryptoHighway: Tarih: 2026-08-20 · Okunan: 228/228 görüntü · Ajan: 41, sıfır hata
- `piksel/dogrulama-dilimleri.json` (255 KB)
- `piksel/gerek-ham.json` (1950 KB)
- `piksel/kapi-dogrulama.json` (513 KB)
- `piksel/kapi-dogrulama.yedek-20260825-2052.json` (541 KB)
- `piksel/kapi-dogrulama.yedek-20260825-2202.json` (483 KB)
- `piksel/kapsam-olcum.py` (19 KB)
- `piksel/karne.sh` (8 KB)
- `piksel/kunye-uc-blok-icerik.md` (16 KB) — KÜNYE — ÜÇ BLOK · ÜRETİLEN İÇERİK + HAREKET + UX: Tarih: 2026-09-10 · Hat: 21.6 (LFA'nın ETRAFINA, içine değil)
- `piksel/kunye-uc-blok-mutasyon-yedegi.md` (2 KB) — KÜNYE — ÜÇ BLOK · MUTASYON KARNESİ: Nöbet: tests/kunye/kunye-uc-blok.test.ts (28 test, DB'siz)
- `piksel/ryu-initiatives.json` (28 KB)
- `piksel/ryu-olcum-2026-08-24.json` (17 KB)
- `piksel/ss-listesi.txt` (2 KB) — (başlıksız): IMG3227.PNG
- `piksel/talepler.json` (62 KB)
- `piksel/tekrar-olcum.ts` (9 KB)
- `piksel/yuzeyler-tally-kaydi-beklemede-2026-09-11.json` (0 KB)
- `piksel/yuzeyler.json` (46 KB)
- `piksel/yuzeyler.json.bak-2026-09-11-inis` (42 KB)
- `piksel/yuzeyler.json.bak-2026-09-11-tally` (45 KB)

---

## 2 · ARTIFACTLER — 9 sayfa

> Nereden sayıldı: claude.ai artifact listesi (`scripts/envanter-artifactler.json`, okundu 2026-09-15)

| # | sayfa | son güncelleme | içinde ne var |
|---|---|---|---|
| 1 | ⌨️ **Satoshi's Keyboard** | 2026-09-15 | AYRI BİR OYUNUN tasarım belgesi (CryptoHighway değil): Solana / Web / PWA trading oyunu — sanal parayla canlı piyasa, ödül zincirde gerçek token (KEYS · H2O), klavye kademeleri ve forge, tasarım konseyi, batarya ekonomisi. Belge 12–14 Eylül tarihli ve kendi yazdığı gibi 'henüz kod yazılmadı'. |
| 2 | 📒 **784 Binin Karnesi** | 2026-09-04 | Dürüst karne — '784 bin kelimelik mesajlarının ne kadarı oyunda?': anayasanın 468/3.691 kuralı denetlendi · envanterde 427 gerçek açık · 75 talebin 21'i kapandı · derinlik 83 ↔ 3.538 nesne · gerçek gelir $0 (4 Eylül ölçümü). |
| 3 | 📚 **Külliyat ve Kapı** | 2026-08-25 | 230 dosya / 783 bin kelimelik plan külliyatı ile tek kapı ('ilk ödeyen müşteri') arasındaki mesafe: bayat kapı kayıtları (41 kuralın 25'i yanlışlıkla 'YOK'), bu turda kapanan canlı ihlaller, dokunuş cırcırı 243 → 65. |
| 4 | ⚖️ **Anayasa ve Kapı** | 2026-08-25 | Oyunun 3.691 yazılı kuralının kaçı gerçekten korunuyor: kanıt merdiveni (yazılı 3.691 → sembolle eşleşen 504 → kapının adıyla andığı 48, kapsam %1,3), sınıf sınıf boşluklar, kritik-kapısız 46 → 32 ve artık artamaz. |
| 5 | 🥋 **The Ryu Effect** | 2026-08-25 | Görsel vizyonun 22 maddelik karnesi: 18'i indi, 4'ü gerekçeli kararla kapandı; her maddenin kodda kanıtı, kalanı ve ölçümün kendi yanılgıları (on kez, aynı aile). |
| 6 | 📋 **Talep Karnesi** | 2026-08-25 | 'Piksel piksel senden ne istemişim' — 13 ayın 75 talebi birebir metin, tarih ve bugünkü durumla: 21 kapandı · 41 daimî · 7 askıda · 3 yürüyor · 3 açık; durum filtresiyle gezilebilir. |
| 7 | ⛏️ **Bayrak Açıldıktan Sonra** | 2026-08-27 | Üç oyun modu karanlıktan çıkınca ortaya çıkan altı kusur, gerçek cihaz kareleriyle yan yana: solda oyuncunun gördüğü, sağda bulunan (TestFlight 272 dönemi). |
| 8 | 🎯 **LFA Sayfa Haritası** | 2026-08-31 | LFA ekranlarının sayfa sayfa gezilebilir haritası: her ekran görüntüsünün üstünde işaretli kutular ve bölge adları (ileri/geri ve sayfa numarasıyla). |
| 9 | 🥷 **CryptoHighway Anatomi** | 2026-08-29 | Tasarım tuvali: oyunun anatomisini (ekranlar, halkalar, yerleşim) artboard'lar üzerinde gösteren, düzenlenip kaydedilebilen sayfa. |

---

## 3 · HAFIZA — 140 not

> Nereden sayıldı: `~/.claude/projects/*/memory/*.md` (her dizinin indeksi `MEMORY.md` sayılmadı; tür dosya adının önekinden)


### user — SEN — kim olduğun, vizyonun (8)

- **sinav-gunlugu-2026-08-29** *(dizin: -Users-ustareader)* — Şınav günlüğü ilk kayıt — korka korka cesurca
- **user_operating_entity** — Apple Developer + ASC hesabı şirket altında kayıtlı; launch business tüzel kişiliği
- **user_pencere_bir_kez_acilir** — TME öğretisi (The Reader, 2026-08-31): pencere bir kez açılır — uyanınca yapılmayan iş o gün BİR DAHA yapılamaz; ilk eylem günün temposunu KURAR ve tamamlama tüm güne yayılır.
- **user_sinav_cekme_doktrini** — The Reader'ın \"sınav çekme\" pratiği; ölçü bir KUR DEĞİL (999B$ ile 10.000 hareket aynı ANTRENMAN MERTEBESİ); 1. Kural it-will-hurt-more, 2. Kural sıfır-yok — oyuna çekirdeklenecek doktrin
- **user_the_reader** — Kullanıcı kendini "The Reader" olarak tanımlıyor; 37 saat kesintisiz çalışma kapasitesi; pacing önerileri kabul etmiyor.
- **user_tme_protocol** — True Mind Education'ın somut antrenman protokolü — 2×/gün, seans başına +1, cuma 3×, momentum sıfırlanması ve uyku kapısı
- **user_vision_tme** — CryptoHighway'in temel amacı — eğitici oyun, önce odak/sabır/mücadele, sonra ticaret. LFA kalbi.
- **user_zorluk_gece_bekcisi** — TME öğretisi (The Reader, 2026-08-30): zorluk bir engel değil BEKÇİDİR — hem 'doğru yoldasın' sinyali hem kazanılanı başkasından koruyan duvar. Zorluk satılamaz, sahte olamaz, gizlenemez.

### feedback — BANA VERDİĞİN KURALLAR ve düzeltmeler (66)

- **explicit-paths-scope-discipline** *(dizin: -Users-ustareader)* — Kullanıcı açık dosya yolları verdiğinde kapsamı ASLA komşu klasörlere genişletme
- **gunluk-sinav-ritueli** *(dizin: -Users-ustareader)* — Her oturum başında Reader'a günün şınav mücadelesi sorulur — sayı değil, mücadele
- **oyuncu-diliyle-anlat** *(dizin: -Users-ustareader)* — Reader 25 yıllık oyuncudur, kodcu değil — her anlatım oyuncu diliyle yapılır
- **feedback_acilis_karnesi** — Authenticity - MONEY IN" duyulunca basılan 5 satırlık karne — ve karnenin OKUMA satırı bir boyut ölçümü değil, gerçek okuma olmalıdır.
- **feedback_agent_dna_ryu** — Görsel deneyim ajanları defansif denetçi değil, MLBB/WR/DI/CR'nin oyuncu-bağı ekipleri gibi OFANSİF olmalı — spesifik mekanizma alıp kimliği çekirdeğe giydirmeli
- **feedback_animation_lifecycle** — SwiftUI repeatForever animation eklerken zorunlu .onDisappear ile baseline'a snap. Yoksa ghost loops birikip 120Hz ProMotion bütçesini düşürür.
- **feedback_arac_kapsami** — Bir aracın VARLIĞI kapsamını kanıtlamaz — tsc vardı ve scripts/ dizininde hiç koşmuyordu; ayrıca tip hatası \"çalışmaz\" demek değildir.
- **feedback_canli_yazim_izin_duvari** — Claude Code auto-mode sınıflandırıcısı canlı sunucuya yazan ssh komutlarını KESEBİLİYOR (tutarsız); dolanma yok — komut CEVAPLAR'a ! ile yazılır, Reader koşar, sonra hüküm YAPILDI olur
- **feedback_canlida_kurulu_calisti_degil** — Kod canlıda" ≠ "canlıda çalıştı" — deploy+kolon+worker kanıtı kullanım kanıtı değildir; damga iki katmanı ayrı yazar (F20.1, 2026-09-04)
- **feedback_canvas_stateless** — Canvas/TimelineView animasyonlarında onAppear→@State→Canvas zinciri güvenilmez; konfigürasyon deterministik hash'ten türet (stateless)
- **feedback_cast_iddiadir** — TypeScript cast'i (as) bir kontrol değil bir İDDİADIR; dış girdi üzerinde kullanılınca hatayı gizler ve çalışma zamanında patlar — tip iddia edilmez, DARALTILIR.
- **feedback_celebration_gold_standard** — Minimalist görsel şölen kalite çıtası = PnLCelebrationOverlay DNA; her anlamlı olay bu dilde kutlanmalı, tüm oyun bu çıtaya çekilir
- **feedback_celebration_routing** — Yeni kutlama anları achievement host'a route edilir (isMilestone→worn.sting+ışık burst); izole ses çalma clutter yaratır; milestone burst tüm oyunu kapsar
- **feedback_deploy_discipline** — Production deploy sırasında öğrenilen kuralllar (terminal ayrımı, build kesilmemesi, dist temizliği, küçük commitler)
- **feedback_dolu_alan_dogru_deger_degil** — Dolu alan ≠ doğru değer — aynı anahtarı iki kaynak yazıyorsa hangisinin kazandığını ölç; ham sayı önce ORTAMI sorar (F20.4, 2026-09-04)
- **feedback_done_list_reporting** — Her turda plan raporunun YANINA detaylı yapılanlar listesi — dokunulan her dosya/yer tek tek, feedback formatında
- **feedback_flaky_test_is_signal** — Kararsız test ertelenecek gürültü değil, dağılımı ölçülecek sinyaldir — bir kez gerçek bir üretim yarışını sakladı.
- **feedback_goruntu_okuma_uclu** — Görüntüler Read ile EN FAZLA 3'ERLİ okunur; daha fazlası tool çıktısını BOŞ döndürür ve ajan boş içeriğe bakıp uydurur.
- **feedback_gunluk_sorgu_mekanizmasi** — Günlük şınav sorusu bir memory dosyasında durmakla uygulanmıyordu — karneye girdi; kural görünmezse yaşamaz
- **feedback_ham_sayi_yaniltir** — Bir kalemin büyüklüğü ham grep sayısıyla ölçülmez; sayıyı önce sınıflandır, yoksa olmayan borcu kovalarsın.
- **feedback_hatirlamak_mekanizma_degil** — Bir kusur tekrarlıyorsa çözüm 'bir dahakine hatırla' olamaz. Tekrarın şekli, kapının nereye kurulacağını söyler: kapsam ELLE yazılmışsa desenden TÜRET.
- **feedback_icerik_kazanimla_gelir** — 228 referans görselinden çıkarılan içerik oyuncuya KAZANIMLA verilir; satış istisnadır. Emsal LFA Laser modülü — authentic uyarlama.
- **feedback_idempotency_kapsami** — Bir idempotency anahtarı YANLIŞ KAPSAMDA olabilir — anahtar satır başınayken korunması gereken şey kullanıcı başınaysa, \"tekrar-güvenli\" kod aynı ayda iki kez öder.
- **feedback_ikiz_ekran** — Bir kusur tek yerde düzeltilirse İKİZİNDE yaşamaya devam eder — ikiz ekranlar (OTP/kurtarma, equip/unequip, worn/nötr) YAN YANA okunur, tek tek değil.
- **feedback_ilerle_rule** — Kullanıcı explicit "ilerle" demedikçe bir sonraki adıma geçme; varsayım yapma, araştırmayı kendi yap.
- **feedback_ios_once_gelir** — iOS/SwiftUI ÖNCE üretildi ve gerçeğin kaynağıdır; sunucu ona göre şekillenir. Ayrışmada iOS yüzeyi EKSİLTİLMEZ — backend geliştirilir.
- **feedback_kapi_kanit_imha** — Bir kapı (test gate, nöbet, damga) kırmızı yanınca SEBEBİ basmıyor ve logu/JSON'u eziyorsa \"kararsız\" hükmü bile ölçülemez; boş catch her hatayı tek kılığa sokar; \"süreç öldü\" ≠ \"süit koşmadı\
- **feedback_karar_kaydi_once** — Plan gövdesi bir HİPOTEZ, ölçüm karnesi bir HÜKÜMDÜR — karneyi okumadan plandan iş çekmek reddedilmiş kalemi diriltir.
- **feedback_koruma_zamanlamaya_birakilmaz** — Yarış testini Promise.all'a bırakmak yalancı yeşil üretir; ve bir catch'in VAR OLMASI doğru aralığı sardığı anlamına gelmez.
- **feedback_language_tone** — Asistan "fraud", "saldırgan", "spoof", "money leak" gibi savaş dili kullanmayacak; "integrity", "Apple'ın beklediği flow", "kullanıcı mağduriyeti" çerçevesi.
- **feedback_lfa_exploration** — LFA Core must be read deeply — never summarize from file names alone. LFA = Laser Focus Again, not Learn Fun Arena.
- **feedback_lfa_locked** — Kullanıcı LFA oyun mekaniklerini finalize etti. Bu alanlara dokunma; sadece UI/compliance/bug fix yapılır.
- **feedback_lfa_tapzone_gesture** — InstantComboView ve LFAPlayView rapid-tap surface'lerine yeni gesture YA DA tap-frequency state animation eklemek lag yapıyor — iki ayrı ders, ikisi de revert oldu
- **feedback_minimalist_perf** — Kullanıcının 'minimalist' sözü = efekt KESME değil, fiyat/performans becerisi (aynı görsel, min şarj/fps maliyeti); verimli render mühendisliği
- **feedback_money_in** — Launch öncesi harcama minimum; LLM yok; statik copy yeter; revenue proven olmadan opsiyonel infra açılmaz.
- **feedback_muhur_kapsami_tiptir** — Bir mührün kapsamı TİPTİR, dosya değil — dosyaya genişletilen muafiyet kimsenin vermediği bir aftır; ve mühür lehçeleri ayrışınca nöbetler aynı gerçeği farklı okur.
- **feedback_mutasyon_yesil_kalirsa** — Bir mutasyon süiti kırmadıysa \"test zayıf\" DEĞİL; üç ayrı sebepten biri olabilir ve teşhis farklı düzeltme ister
- **feedback_near_to_money** — You want to get rich, go near to money." Her iş için: paraya yakınlık testi. Paywall/IAP/StoreKit/purchase > compliance > polish.
- **feedback_no_defer** — Sorun bulunursa üretim durur, önce çözülür. "Sonra yaparız / FAZ X'e bırakalım" erteleme dili yasak.
- **feedback_nobet_sadakati** — Kanıt nöbeti gerçek oyuncunun görmediği bir hâl üretiyorsa kanıt değil, yanlış yönlendirmedir — sahte bug ürettirir.
- **feedback_nonfatal_sayilmali** — Non-fatal" bir adım ancak düşüşü SAYILIYORSA dürüsttür; sayılmayan tolerans "bazen düşer" ile "hiç çalışmaz"ı aynı gösterir (SIWA revoke 18.9, 2026-09-05)
- **feedback_olcek_sessiz_yuvarlar** — Bir değer farklı ölçekli iki kolon arasında geçerken DB sessizce yuvarlar; borç ve alacak bacakları asimetrik yuvarlanınca para YARATILIR.
- **feedback_overlay_exclusion** — Yeni overlay/celebration host eklenirken lfaStore.omegatsuResult gating eklemeli. Eş zamanlı render kullanıcıyı flash + renk çakışmasıyla bombalar.
- **feedback_oyuncu_dili_sorular** — Reader'a sorulan SORULAR da oyuncu diliyle — \"upsert/şablon/seed/prod yazımı\" gibi kelimelerle soru sorulunca \"ne sorduğunu anlamadım\" (2026-09-04)
- **feedback_performance_budget** — Her iOS kodu 120Hz ProMotion bütçesinde yazılacak; iPhone Air baseline; enerji minimum, ceiling yüksek.
- **feedback_plan_mode_signal** — Antigravity UI toggle'ı Claude Code'a otomatik yansımıyor; user "plan modu" / "şimdi planla" / "edit moduna dön" derse o davranışı sergile
- **feedback_protected_lfacard_pop** — KORUNAN DENEYİM — InstantComboView unseeded remount toplam-pop'u kullanıcı kararıyla kalıcı; hiçbir denetim/ajan bunu \"bug\" diye tekrar kaldıramaz
- **feedback_push_dogrulama** — iOS deposu FEATURE DALINDA — \"git push origin main\" orada no-op'tur ve exit 0 döner; push HEAD ile yapılır ve ölçümle doğrulanır.
- **feedback_read_limiti_parcala** — Read aracının 25k token tavanı ÇAĞRI BAŞINA ve kapatılamaz; büyük dosya byte-haritasıyla dilimlenir, hiçbir dilim atlanmaz, her tur diske yazılır (Reader şikâyeti 2026-09-04)
- **feedback_reader_interrogation** — The Reader'a her gün pratiğini sor — piksel piksel, mekanizma düzeyinde; tembel/genel soru yasak
- **feedback_reader_kontrol_listesi_yasak** — Reader'a \"bak, kontrol et\" listesi verilmez — ölçülebilen her şeyi ben ölçerim; Reader'ın kapısı tek kelimedir (\"ilerle\") (2026-09-04, T13)
- **feedback_reader_telefon_gorevi_yasak** — Reader'a \"telefonda gez / FPS sayacı aç / ölç\" görevi VERİLMEZ; ölçüm asistanın işidir, kapı Reader'a devredilemez.
- **feedback_route_at_birth** — Yeni bulgu/kapı envantere yazılırken route AYNI yazımda atanır; route'suz kalem Reader'a gitmez — üç soruluk yetki testi.
- **feedback_satir_referansi_curur** — Kalem/bulgu kaydederken satır numarası değil SEMBOL yaz (fonksiyon adı, anahtar, literal) — satır sessizce kayar ve sonraki turu yanlış yere gönderir.
- **feedback_siklik_olcumdur** — Bir kusurun mekanizması koddan okunur ama SIKLIĞI ölçümdür; \"her karede\" gibi büyüklük iddiaları senaryo yazılmadan tahmindir.
- **feedback_skill_always_active** — strategic-marketing skill'i plan işlerken DAİMA aktif — oyunun BÜTÜNÜNÜ kontrol/dönüştür/geliştir (parça-parça değil)
- **feedback_solve_dont_diagnose** — User somut bug raporu verdiğinde diagnostic log eklemek yerine kodu derinlemesine incele ve fix yaz. "Kod senin elinde.
- **feedback_surekli_calis** — Duran değil yürüyen mod: rapor sonunda 'ilerle' beklemeden sıradaki en değerli işe geçilir
- **feedback_transform_dont_delete** — Gated/hidden her feature silinmez; her biri bir MONEY IN rolü ile dönüştürülür. Launch'ta gate, post-launch'ta transform.
- **feedback_uydurulmus_kisit_yasak** — Reader'ın koymadığı kısıtı onun adına icat etmek YASAK; cihaza kurulum kesinti sayılmaz, oyun açıkken de kurulur (T26)
- **feedback_vakum_basari** — Bir aracın BAŞARISIZLIĞI, BAŞARISIYLA aynı şekle sahip olabilir — exit 0, boş liste, '0 isabet'. Araç koştu mu diye ayrıca ölçülmeden sonucu okunmaz.
- **feedback_var_olmak_anlamli_degil** — Bir kaydın/alanın VAR OLMASI anlamlı olduğunu göstermez; iki sayının AYRIŞMASI da tek başına kusur değildir — önce NEYİ ölçtükleri sorulur.
- **feedback_varlik_sorgusu_kordur** — 'X dosyada geçiyor mu' biçimindeki her metin nöbeti süstür; doğru soru KAÇ KEZ + NEREDE + HANGİ ROLLE — beş turda beş kez mutasyonla çürütüldü
- **feedback_xcode_new_files** — Proje PBXFileSystemSynchronizedRootGroup kullanıyor — CryptoHighway/ altındaki yeni .swift OTOMATİK target'a girer, manuel pbxproj GEREKMEZ. "Cannot find in scope" çıkarsa index lag → clean build.
- **feedback_yokluk_iddiasi** — YOK" demek "VAR" demekten pahalıdır — yokluk iddiası, arama yönteminin kendisinin kanıtını ister; grep sayısı ve tahmin edilen dizin ikisi de yalancıdır
- **feedback_yorum_kodu_taklit_eder** — Bir kusuru ANLATAN yorum kusurun metnini ALINTILAR; metin tabanlı her nöbet iddiası önce yorumları ayıklamalı — yoksa nöbet kendi açıklamasını kusur sanar

### project — YÜRÜYEN İŞ + inmiş sistemler (59)

- **cryptohighway-kulliyat-isi** *(dizin: -Users-ustareader)* — CryptoHighway 10-ajanlı külliyat çalışması (2026-08-27) — kapsam, rapor konumu, kurallar
- **gorsel-devrim-motoru** *(dizin: -Users-ustareader)* — CryptoHighway görsel devrim işi (2026-08-29): test sunucusu CryptoHighwayIOS-gorsel, süreklilik motoru, MONEY-IN protokolü
- **project_apple_keys_2026_06_11** — APN Production Key + Team ID + Bundle ID — Firebase FCM ve App Store Connect operasyonları için referans.
- **project_appstore_submission_prep** — App Store submission materyalleri üretildi (Privacy/Terms HTML, metadata EN/TR, review notları); kalan user task'lar + Paid Apps gate
- **project_audit_criticals_2026_06_26** — 922-dosya denetim (518 bulgu). 13 kritik + tüm compliance HIGH + tüm güvenlik HIGH + 2 ekonomi HIGH FIX+CANLI (prod 27f1e56). Kalan tail audit dokümanında.
- **project_authenticity_plan** — AUTHENTICITY — The True Power Chain nirvana planı (~/.claude/plans/authenticity-true-power-chain.md): TestFlight→Submission; 5 yasa (Gerçek/Kimlikli/Canlı/Dürüst/Kusursuz) + 5 sütun (Ölçek/UX/UI/Bağ/MONEY IN) + 5 dalga …
- **project_bakim_2026_05_10** — 5 fazlı kapsamlı bakım. Audit'ten gelen 13 bug → 8 fix landed, 3 false positive (zaten doğru), 1 next sprint, 1 verified. iOS+backend coordinated push.
- **project_ban_proof_deployed_2026_06_21** — fix/ban-proof-leak-hygiene branch'i (8 commit + ExchangeOrder CASCADE migration) main+prod'a deploy edildi, hepsi canlı doğrulandı
- **project_ban_proof_session_2026_06_14** — Seçenek 2 (Pro tab kalır + SIMULATED kurşungeçirmez çerçeve) seçildi. Landed iOS/backend değişiklikleri + canlı-kod ile doğrulanmış gerçek durum + kalan user-task'lar.
- **project_bilgi_haritasi_bes_adres** — Projenin bilgisi BEŞ adreste ve yapısı tutarlı (her adreste aynı dört motor dosyası); ikisi ÖLÜ ve depo değildi — 43 kurucu hüküm oradaydı, arşive alındı
- **project_bond_depth_waves** — Ryu bağ-DERİNLİĞİ profesyonelleşme — yüzey-kopyadan gerçek-veri+birikim mekanizmalarına; RealizePop engine + EffectsSettings + wave-1/2 landed
- **project_bond_plan_2026_08_08** — Bağ Mimarisi Planı ONAYLANDI + skill koşusu TAM + T0-5/6/7/8 LANDED (prod 2900b18 canlı-kanıtlı); sıradaki iş build 232 paketi
- **project_coachmark_tutorial_system** — Bağlamsal spotlight tutorial engine — CoachmarkEngine.swift; her ekrana ekleme reçetesi (anchor + step + trigger). Faz 1 = LFA Play; Faz 2-3 diğer ekranlar.
- **project_defter_motor_tavani** — Hüküm defteri K4 — motor: (indekse bağlanamayan) kalem sayısı iş kalemlerinin %1'ini (bugün 58) aşamaz; yeni motor kalemi AÇMA, olayı bekleyen indeks kalemine bağla
- **project_deploy_access** — CryptoHighway backend production server SSH credentials. Mac terminal'dan deploy/log inspection için tek-satır komut.
- **project_device_freeze_fix** — Build 71-78 'Select Pair telefonda açılmıyor' KÖK NEDENİ + fix (04388d1/79): MainTabView overlayPreferenceValue senkron coachmark host'u cihazda AttributeGraph döngüsü → Terminal body kalıcı donma; async onPreferenceCha…
- **project_doctrine_orders** — Doctrine Orders — topluluk-aidiyet mekaniği (kuşanılan doktrin=Order; haftalık Convergence per-capita). Faz 1 LANDED prod karanlık + iOS; Faz 2/3 bekliyor
- **project_doktrin_karakterleri** — Doktrin Karakterleri tasarım yönü: karakter KAZANILIR (etkinlik/rank/streak), mevcut doktrinler artık KOSTÜM (satılabilir); ayrı slot
- **project_everywhere_feeling_sweep** — Ryu-Paquito 'her yer' ses+ışık+karakter taraması — chrome dahil her sabit-görülen yüzeye doktrin presence; 4 oyun-mekanik ajanı; kök-neden reframe
- **project_faz2_rewarded_ads** — FAZ-2 rewarded ads backend LANDED (prod karanlık) — placement-aware SSV; iOS skeleton + kullanıcının AdMob SDK/hesap/consent adımı bekliyor
- **project_faz3_highway_pass** — FAZ-3 Highway Pass (Season/Battle Pass) backend LANDED prod karanlık; server-authoritative HXP + 50×2 tier + idempotent claim + premium IAP köprüsü + rollover cron; iOS otoban ekranı bekliyor
- **project_faz4_live_events** — FAZ-4 Live Events (LiveOps turnuva/etkinlik) backend LANDED prod karanlık; state-machine + server-authoritative skor + rank settlement + reconciler cron; iOS calendar/detail/leaderboard ekranları bekliyor
- **project_faz5_vip** — FAZ-5 VIP depth (ARPPU, pay-to-win DEĞİL) backend LANDED prod karanlık; lifetime rank + idempotent VipPoints + aylık stipend + score-safe kozmetik; iOS VIPStatusView + leaderboard kozmetiği bekliyor
- **project_faz_a_fightarena** — Faz A (Games Hub + FightArena v2 \"DŌJŌ\") landed — backend prod'da karanlık, iOS telefonda; kalan v2 backlog ve flag açılışı kullanıcı kararı
- **project_iap_launch_audit** — IAP/StoreKit revenue-yolu launch denetimi — 3 safe fix landed (build 179), 2 grant-logic bulgu KULLANICI KARARI bekliyor
- **project_identity_lines** — Ryu Etkisi kimlik hatları sistemi (BUSHIDO/TEMPEST) — desenler, dosyalar, yeni hat ekleme reçetesi
- **project_ios_device_build** — iOS cihaza build/kur/çalıştır reçetesi + ZORLA YENİDEN BAŞLAT şart (yoksa kullanıcı eski build'i görür) + syncWornDoctrine regresyon dersi
- **project_item_visuals** — Item ikonları için minimalist pixel-art SVG seti (11 item) + ItemIcon view + ASCII→SVG jeneratör. Item görselleri prod'da Firebase items/'ta (imageUrl); seed stok flaticon.
- **project_keyboard_early_reward** — İlk 10k reward → Keyboard (auto-equip) + FIRE/REFINEMASTER; crypto trade keyboard gerektiriyor (403 KEYBOARDREQUIRED); signup-kritik, TEST-FIRST
- **project_laser_focus_motoru** — Sıradaki işi ARTIK BEN SEÇMİYORUM — sirada.py seçiyor; her tur bu üç komutla başlar ve hüküm jsonl'e yazılır
- **project_launch_audit_2026_06_11** — 3 paralel Explore audit'i (iOS + Backend + MONEY IN). 9 BLOCKER landed. User task'lar deploy öncesi gerekli.
- **project_launch_decisions_2026_04_23** — CryptoHighway LFA launch için kullanıcının §4 Açık Sorular'a verdiği net cevaplar
- **project_launch_env_vars** — Production'a gitmeden önce set edilmesi gereken env değişkenleri — checklist.
- **project_launch_flags_runbook** — Para-kazanma FAZ-1→5 açılış flag runbook'u — flip mekanizması, faz-faz ön-koşul/içerik-active adımları, önerilen sıra, guardrail; prod'da her şey karanlık
- **project_lfa_core_mechanics_spec** — User'ın paylaştığı LFACore spec markdown. Action table, drop rates, leaderboard rules. Tüm code-level değişiklikler buna karşı validate edilir.
- **project_lfacore_score_truth** — LFA sıralaması ÇİĞ APS'ye bağlıdır, item'a değil — kod kanıtlı; 'abonelik skor satıyor' iddiası YANLIŞTIR
- **project_liquidation_fix_landed** — Bug 1 (positions:change → activeMissions:change) production'da; LiquidationWatcher + worker heartbeat + /health workers field aktif
- **project_live_price_scope** — Canlı fiyat kapsamı kararları (2026-05-09): coverage BTC/ETH/SOL, staleness + iOS background ertelenmiş, gerekçeleri
- **project_merchant_zone_overhaul** — Marketplace cold-start + Merchant Zone tam elden geçirme: vendor likidite (caravantrader), liste aggregate, sort/gameId/limit fix zinciri, item içerik cilası — hepsi canlı
- **project_misafir_giris_progress** — Misafir Giriş S1-S10 demir sırası — S1-S4 backend prod'da karanlık; S5-S8 iOS sırada
- **project_mlbb_experience** — MLBB × Ryu × zihin-eğitimi bağımlılık deneyimi — LFA dojo (juice) → CryptoMarket \"it hurts more\" köprüsü; plan onaylı, dalga dalga
- **project_money_in_master_plan** — Limit-dayanıklı MONEY IN yol haritası ~/.claude/plans/money-in-master-plan.md — PULSE+TRIAL workflow resume ID'si, gelir-açılış operasyonu (OFFERS/SEASON-premium/EVENTS/ORDERS/ADS), prod flag gerçek durumu
- **project_mugetsufinal_progress** — MUGETSUFINAL dokümanı REPO'DA YOK — memory stale. Ban-proofing fazlarının kod seviyesinde doğrulanmış gerçek durumu.
- **project_octalysis_bond_attack** — Milyar-dolarlık oyun bağ mekanikleri (Octalysis 8 core drive) araştırıldı + CryptoHighway MONEY IN'e DÜRÜST uygulanıyor; kullanıcı direktifi \"internetten araştır, örnek al, saldır\
- **project_offers_rail_depth** — Offers Rail derinliği (FAZ-1 offer-engine tam sürüm) landed — segment kişiselleştirme + anchor-pricing; backend prod'da karanlık, iOS telefonda
- **project_plan_guven_kapisi** — Plan güveni bir script damgasıdır (2026-09-03) — PLAN.md ≤300 satır, 00-INDEKS.md tek gerçek kaynak, ARSIV'den iş çekilmez; damga elle yazılmaz
- **project_plans_dizini_yedeksiz** — ~/.claude/plans BİR DEPODUR ama uzak sunucusu yok ve 2026-08-27 → 09-15 arası kayıt sessizce düşüyordu (yazar kimliği tanımsız); 931 hüküm tek diskte tek kopyaydı
- **project_reader_keyboard_loading** — Navigation push sırasında görünen siyah+back-chevron bug'ı için global loading overlay; "The Reader klavye başında kitap okuyor" animasyonu
- **project_realizepop_unified_feedback** — Kanonik RealizePop feedback dili — oyundaki HER görsel feedback = Pro'daki $+5 pop'unun birebir aynısı
- **project_referans_analizi_43** — 43 ekran görüntülük rakip/emsal analizi — arayüz anatomisi + 33 eksik feature; dönüşüm authenticity süzgecinden geçer
- **project_ryu_effect_vision** — Ryu-etkisi derin araştırma vizyonu (2026-07-22) — 6 sütun + 22 madde kod-temelli yol haritası + imza an (Doctrine Investiture); artifact URL
- **project_session_2026_08_03** — 3 Ağustos 2026 — doktrin kazısı, TME ölçü katmanı, ZERO LAW, para dürüstlüğü, LONG/SHORT tersliği ve likidasyon tek karar noktası
- **project_signup_funnel_2026_08_05** — 5 Ağustos 2026 — kayıt hunisi: büyük harfli e-posta kilidi, sessiz ekranlar, AuthTelemetry görünürlüğü ve kapıdaki üçüncü-taraf marka görselleri
- **project_sira_plani** — 🔴 Bağlam dolunca/yeni oturumda ilk iş: sunucu deposundaki SIRA-PLANI.md'yi işle (T23 onayları + T24 tek tek sıra; 11 kalem, üretilecekler tablosu, yeniden tasarım yok)
- **project_streak_omegatsu_master_model** — Streak günü = Omegatsu fazı sırasında her tap'in combo çarpanı (max(1, streak)). Drop rate'e direkt etkisi yok; combo amplification yoluyla dolaylı.
- **project_visual_polish_2026_07_07** — Minimalist görsel cila turu — 3 paralel denetim (RDL/perf/UX) → ~25 fix, 22 dosya, commit a60b704; bilinçli atlananlar + ETag kök-neden fix'i
- **project_visual_synthesis_2026_07_19** — Görsel bağımlılık ajan hattı (MLBB/WR/Diablo/CR) sentez planı — dalga 1 landed, kalan P5-P11 + eliminasyon kuyruğu
- **project_vitrin_waves_2026_07_31** — AUTHENTICITY vitrin dalgaları — 4 vitrin landed (2026-07-31), Fable limit kesintisi ve Perşembe devam yolu
- **project_whole_game_sweep** — Tüm-oyun görsel işleme (299 view, 7 bölge) kürator 8-dalga planı — 8 DALGA TAM LANDED (Wave5 Ryu-bond=8d641c5). Ryu-bond DNA'sı canlı; yeni oturum yüzeyleri (Season/Event/VIP claim) ayrıca kimlik-aware yapıldı

### reference — BAŞVURU — nereye bakılır (1)

- **reference_magaza_canlilik_olcumu** — Oyun App Store'da mı" dört kapıdan ayrı ölçülür; numarayla iTunes sorgusu yayından 89 dk sonra hâlâ 0 döndü, ASC "removed from sale" şeridi bayat kaldı (21.263)

### glossary — SÖZLÜK — kanonik adlar (6)

- **glossary_autenticity_money_in** — Authenticity - MONEY IN" komutunun ÇALIŞTIRILABİLİR protokolü — üç kaynak zorunlu okuma, sonra karar verip yürüme (sorma yok)
- **glossary_lfa** — LFA sistemi — nar gibi tek bir şey, farklı isimler sadece parçaları tarif eder
- **glossary_muhur** — SEALED üç anlamda kullanılır — A kazanıldı · B kapı · C mühürsüz=yok; A ile C aynı ekranda buluşamaz, B'nin etiketleri değişmez.
- **glossary_naming** — Oyundaki her feature'ın TEK kanonik ismi ve eski isimleri — kullanıcı bu isimleri kullanır
- **glossary_navigators** — Top-Navigator (7 eleman), Side-Navigator (4 kategori), Main-Navigator (3 tab) kesinleşmiş yapısı ve her elemanın ne olduğu
- **glossary_rdl** — CryptoHighway iOS'un kanonik tasarım dili adı; renk + animasyon + kart + buton dilini tek isimde toplar. Trigger phrases: "RDL'de aç", "RDL'ye uygun

---

## 4 · MOTORLAR — 42 belge · 19 çalışan alet

> Nereden sayıldı: global `~/.claude/*.md` · oyun ve sunucu depolarının kök `.md` dosyaları · `tools/` `scripts/` içindeki adıyla bilinen araçlar

| yer | belge | satır | içinde ne var |
|---|---|---|---|
| ~/.claude | **CLAUDE.md** — GLOBAL ANAYASA — ustareader'ın tüm Claude oturumları | 36 | Bu dosya bu makinedeki HER Claude Code oturumunda otomatik yüklenir. Proje fark etmez; bu kurallar evrenseldir. (Makineler arası taşıyıcı her projenin kendi CLAUDE.md'si… |
| ~/.claude | **MOTOR-SABLONU.md** — MOTOR ŞABLONU — bir projeye süreklilik motoru kurma reçetesi | 27 | Kullanıcı bu dosyayı bir oturuma şu cümleyle verir: "Oku ve bu projeye kur: ~/.claude/MOTOR-SABLONU.md" |
| oyun (iOS) | **CEVAPLAR.md** — CEVAPLAR.md — The Reader'ın sorularının cevabı (canlı iOS hattı · EN YENİ ÜSTTE) | 1686 | Arka plan oturumlarında ekran cevabı ulaşmayabiliyor; defter asıl kanal, ekran yedek. |
| oyun (iOS) | **CLAUDE.md** — CLAUDE.md — CryptoHighwayIOS proje katmanı (CANLI iOS hattı) | 77 | 🔴 OTURUMA BAŞLARKEN — SIRAYLA, İŞE BAŞLAMADAN ÖNCE |
| oyun (iOS) | **DURUM.md** — DURUM.md — save point (canlı iOS · son güncelleme: 2026-09-15) | 606 | Yeni oturum buradan devam eder. Bu dosyayı oku, AKTİF GÖREVin altındaki |
| oyun (iOS) | **ENVANTER.md** — ENVANTER — her şeyin tam listesi (2026-09-15 18:47 ölçümü) | 3047 | Senin isteğin (21.264): planlar, artifactler, hafıza, motorlar, talepler, istekler, |
| oyun (iOS) | **HARITA.md** — HARITA.md — her şey nerede (2026-09-15 ölçümü) | 134 | Tek bakılacak yer burası. Aşağıdaki her satır sayılarak yazıldı, tahmin |
| oyun (iOS) | **HUKUM-DEFTERI.md** — HUKUM-DEFTERI.md — The Reader'ın hükümleri (canlı iOS hattı) | 121 | Her hüküm verildiği AN buraya, Reader'ın kendi cümlesiyle (parafraz yasak) yazılır: |
| oyun (iOS) | **STRATEGIC_BRIEF.md** — CRYPTOHIGHWAY — STRATEJİK BRIEF | 855 | Sürüm: 2026-08-03 · revizyon 2026-09-04 (§3.3 · §5 · §6 · §11.6 · §12 · §14-D — TP/SL ve Long/Short damgası) · Tek dosyalık, kendi kendine yeterli · Okuyucu: stratejik p… |
| oyun (iOS) | **TESTFLIGHT.md** — TESTFLIGHT — yayına çıkarma sırası | 111 | Bu dosya, TestFlight'a build göndermenin kafada değil elde durması için var. |
| oyun (iOS) | **THE_NEW_READER.md** — THENEWREADER.md — anlayış defteri (canlı iOS hattı) | 77 | Bu dosya Reader'ın anlattıklarının değil, Claude'un anladıklarının kaydıdır. |
| sunucu | **ARCHITECTURE.md** — CryptoHighway Backend - Mimari Dokümantasyon | 493 | Bu doküman projenin teknik mimarisini, klasör yapısını, kullanılan pattern'leri ve tüm alt sistemleri detaylıca açıklar. |
| sunucu | **AUTHENTICITY-KATMAN-0.md** — AUTHENTICITY · KATMAN 0 — tespit etmeden önce, tespit etme yöntemi | 165 | Ne bu: ölçümün kendisi değil, ölçümün sözleşmesi. |
| sunucu | **AUTHENTICITY-KATMAN-1-TESPIT.md** — AUTHENTICITY · KATMAN 1 — TESPİT | 210 | Katman 0'ın sözleşmesine göre koşuldu. Her sayı ölçüldü; hiçbiri tahmin. |
| sunucu | **AUTHENTICITY-KATMAN-2-PLAN.md** — AUTHENTICITY · KATMAN 2 — PLAN | 122 | Katman 0 yöntemi kurdu, Katman 1 ölçtü. Bu plan tek bir satırını |
| sunucu | **CEVAPLAR.md** — 2026-09-15 · "BİR AÇI OLARAK GÖR" — okuma yasasını buldum, ihlal bendeydi | 11555 | Haklısın ve kaynağı gösterdiğin için düzeltebildim. continue-nifty-pnueli.md |
| sunucu | **CLAUDE.md** — CLAUDE.md — CryptoHighwayServer proje katmanı | 114 | 🔴 OTURUMA BAŞLARKEN — SIRAYLA, İŞE BAŞLAMADAN ÖNCE |
| sunucu | **CryptoHighway-LFA-Core-Design.md** — LFA (Lethal Frequency Analysis) Oyun Çekirdeği (Core Mechanics) | 58 | [!NOTE] |
| sunucu | **CryptoHighway-P1xelcrafts-Refactor-iOS.md** — CryptoHighway - P1xelcrafts Refactor: iOS Client Engineering Rules | 97 | [!NOTE] |
| sunucu | **CryptoHighway-P1xelcrafts-Refactor.md** — CryptoHighway - P1xelcrafts Refactor: The Birth of a Cyber-RPG | 79 | [!IMPORTANT] |
| sunucu | **DURUM.md** — DURUM.md — save point (son güncelleme: 2026-09-15) | 14733 | Yeni oturum buradan devam eder. Bu dosyayı oku, AKTİF GÖREVin |
| sunucu | **HUKUM-DEFTERI.md** — HÜKÜM DEFTERİ — The Reader'ın kendi cümleleri | 711 | Reader, birebir: "Ölü ekranları dirilt. Silmek şuan yasak." |
| sunucu | **LAUNCH_FLAGS_RUNBOOK.md** — CryptoHighway — Açılış Flag'leri Runbook'u (Para-Kazanma FAZ-1→5) | 265 | Bu bölüm eskiden şunu iddia ediyordu: |
| sunucu | **READER_RUNBOOK.md** — READER RUNBOOK — "sende bekliyor" denen her şeyin ADIM ADIM nasıl yapılacağı | 2928 | Neden var (2026-08-17, The Reader'ın haklı itirazı): her turun sonunda |
| sunucu | **README.md** — CryptoHighway Backend | 330 | CryptoHighway platformunun backend API sunucusu ve worker servisi. Node.js/Express/TypeScript üzerine kurulu, PostgreSQL, Redis, Firebase Auth ve BullMQ kullanan bir mon… |
| sunucu | **SIRA-PLANI.md** — SIRA PLANI — bağlam dolunca BURADAN devam (T23 + T24, 2026-09-11) | 165 | Reader: "context dolunca napacagini bilmesi icin plan ver her context doldugunda |
| sunucu | **THE_NEW_READER-2026-09-04-tam-okuma.md** — THENEWREADER — TAM OKUMA 2026-09-04 | 386 | Reader isteği (2026-09-04): onaylı plan continue-nifty-pnueli.md + envanter tablosundaki her kaynağın HER KELİMESİ okunup beyin güncellenecek. |
| sunucu | **THE_NEW_READER.md** — THENEWREADER.md — anlayış defteri | 1943 | Bu dosya kullanıcının anlattıklarının değil, benim anladıklarımın |
| sunucu | **glossary.md** — CryptoHighway Server — Glossary | 319 | Bu dosya backend'deki tüm feature'ları, route'ları ve DB modellerini tanımlar. |
| ~/Documents/CryptoHighwayIOS-gorsel | **CEVAPLAR.md** — CEVAPLAR.md — Ekranda kaybolan cevapların dosyası | 836 | Ekran kanalı güvenilmez çıktı (cevaplarım sana ulaşmıyor); bundan sonra her sorunun cevabı ÖNCE buraya yazılır. En yeni cevap en üstte. |
| ~/Documents/CryptoHighwayIOS-gorsel | **CLAUDE.md** — CryptoHighway GÖRSEL DEVRİM — Proje Anayasası (Test Sunucusu) | 43 | OTURUMA BAŞLARKEN (zorunlu sıra): Önce DURUM.md, sonra THENEWREADER.md, sonra HUKUM-DEFTERI.md oku. İşe ancak ondan sonra başla. Bu dosyaları okumadan tek satır kod yazm… |
| ~/Documents/CryptoHighwayIOS-gorsel | **DURUM.md** — DURUM.md — Save Point (Görsel Devrim, Test Sunucusu) | 98 | YENİ OTURUM NASIL DEVAM EDER: Bu dosyayı okudun; şimdi THENEWREADER.md ve HUKUM-DEFTERI.md'yi oku (CLAUDE.md'nin zorunlu sırası). Sonra aşağıdaki AKTİF GÖREV'in SONRAKİ … |
| ~/Documents/CryptoHighwayIOS-gorsel | **HUKUM-DEFTERI.md** — HÜKÜM DEFTERİ — Yönetmenin Kararları (parafrazsız) | 480 | Format: her hüküm verildiği AN kaydedilir — tur no + kullanıcının KENDİ CÜMLELERİ + Claude'un teşhisi + yapılan. Dipte YASAKLAR ve DOKUNULMAZLAR büyür. Yeni tura girmede… |
| ~/Documents/CryptoHighwayIOS-gorsel | **STRATEGIC_BRIEF.md** — CRYPTOHIGHWAY — STRATEJİK BRIEF | 837 | Sürüm: 2026-08-03 · Tek dosyalık, kendi kendine yeterli · Okuyucu: stratejik pazarlama ajanı |
| ~/Documents/CryptoHighwayIOS-gorsel | **TESTFLIGHT.md** — TESTFLIGHT — yayına çıkarma sırası | 111 | Bu dosya, TestFlight'a build göndermenin kafada değil elde durması için var. |
| ~/Documents/CryptoHighwayIOS-gorsel | **THE_NEW_READER.md** — THENEWREADER.md — Anlayış Defteri | 108 | "I am The Master and now you are The New Reader." — kullanıcı, 2026-08-29 |
| ~/Documents/CryptoHighwayIOS-gorsel | **VIZYON-GORSEL.md** — VİZYON — "Vay Anasını" Görsel Devrim (onaylanmış metin, birebir; gelişime açık) | 45 | Kaynak: 2026-08-29 plan oturumu. Kullanıcı hükmü (K3): "bunlar olmalı çünkü bunlar iyi tatmin edici duruyor, şimdilik gelişime açığız tabii ki." Çekirdek DOKUNULMAZ; evr… |
| ~/Documents/CryptoHighwayRaporlari | **CEVAPLAR.md** — CEVAPLAR — Reader'ın sorularının cevapları (en yeni üstte) | 103 | Arka plan oturumlarında ekran cevapları ulaşmayabiliyor. Sorulara verilen cevaplar buraya yazılır; ekran yedek kanaldır. |
| ~/Documents/CryptoHighwayRaporlari | **CLAUDE.md** — CryptoHighway Külliyat & Anatomi — PROJE ANAYASASI | 31 | OTURUMA BAŞLARKEN: önce DURUM.md, sonra THENEWREADER.md ve HUKUM-DEFTERI.md oku; işe ondan sonra başla. Cevaplar CEVAPLAR.md'ye yazılır (en yeni üstte). |
| ~/Documents/CryptoHighwayRaporlari | **DURUM.md** — DURUM — save point | 70 | Yeni oturum buradan devam eder: Bu dosyayı oku → AKTİF GÖREV'i gör → SONRAKİ ADIM'ı uygula. Daha derin bağlam gerekirse THENEWREADER.md (anlayış) ve HUKUM-DEFTERI.md (Re… |
| ~/Documents/CryptoHighwayRaporlari | **HUKUM-DEFTERI.md** — HÜKÜM DEFTERİ — Reader'ın hükümleri | 136 | Her hüküm verildiği AN kaydedilir: Reader'ın KENDİ CÜMLELERİYLE (parafraz yasak) + teşhis + yapılan değişiklik. Yeni tura girmeden önce bu defter okunur. Dosyanın dibind… |
| ~/Documents/CryptoHighwayRaporlari | **THE_NEW_READER.md** — THE NEW READER — anlayış defteri | 100 | Bu dosya Reader'ın anlattıklarının değil, benim anladıklarımın kaydıdır. Gelecekteki Claude: bunu oku, sıfırdan başlama. Burada yazan her şeyi bu oturumda ödeyerek öğren… |

**Çalışan motor aletleri:**

- *oyun (iOS)* `tools/nobetler.sh` — NÖBET KOŞUCUSU — "hepsini koştum" iddiasını SAYILABİLİR kılar.
- *oyun (iOS)* `scripts/alt-kare.sh` — ALT KARE — EKRANIN DİBİNİ ÇEKER (2026-09-12)
- *oyun (iOS)* `scripts/device-deploy.sh` — CryptoHighway — iPhone Air'e TEK KOMUTLA build + kur + zorla yeniden başlat.
- *oyun (iOS)* `scripts/envanter-uret.py` — ENVANTER ÜRETİCİ — "her şeyin tam listesi" (hüküm 21.264)
- *oyun (iOS)* `scripts/plan-aynala.sh` — PLAN AYNASI — ~/.claude/plans'ı depoya YEDEK olarak kopyalar (2026-09-15)
- *oyun (iOS)* `scripts/push-verify.sh` — push-verify.sh — iOS DEPOSUNUN PUSH DOĞRULAMA KAPISI (PK-surec-20)
- *oyun (iOS)* `scripts/sim-probe.sh` — OTURUMLU SİM PROBE — kimlik arkasındaki yüzeyin karesi (2026-08-17)
- *oyun (iOS)* `scripts/tazelik-kapisi.sh` — TAZELİK KAPISI — kare, DERLENMİŞ kodun kanıtıdır (2026-09-13)
- *oyun (iOS)* `scripts/teslim-bekle.sh` — TESLİM BEKLEYİCİSİ — cihaz + ağ hazır olunca kur ve gönder (2026-09-15)
- *oyun (iOS)* `scripts/testflight.sh` — CryptoHighway — TestFlight'a TEK KOMUTLA arşivle + imzala + yükle.
- *sunucu* `tools/plan/damgala.py` — damgala.py — PLAN.md damgasını TAZELER: ÖLÇÜM saatini yazar, indekskapisi.py koşar, DAMGA + BEŞ KAPI bloğunu KOPYALAR (elle yazılmaz). Her commit/pus…
- *sunucu* `tools/plan/defter_kapisi.py` — defterkapisi.py — MOTORUN NÖBETİ: defter çürürse motor yanlış iş seçer (2026-09-07).
- *sunucu* `tools/plan/defter_kur.py` — defterkur.py — TEK DEFTER: Reader'ın külliyatındaki HER kayıt tek bir yere (2026-09-07).
- *sunucu* `tools/plan/indeks_kapisi.py` — indekskapisi.py — PLANIN GÜVEN DAMGASINI BEN DEĞİL BU SCRIPT KOYAR (2026-09-03).
- *sunucu* `tools/plan/kapilar.sh` — SUNUCU PLAN KAPILARI — TEK KOŞUCU (2026-09-08 · PK-surec-17'nin sunucu yarısı)
- *sunucu* `tools/plan/kaynak_haritasi_kapisi.py` — coding: utf-8 --
- *sunucu* `tools/plan/sirada.py` — sirada.py — SIRADAKİ İŞİ BEN DEĞİL BU SCRIPT SEÇER (2026-09-07).
- *sunucu* `scripts/deploy.sh` — KANONİK PROD DEPLOY — İKİ PARÇA:
- *sunucu* `scripts/test-izole.sh` — İZOLE TEST KOŞUSU — süreç başına ayrı veritabanı, DİSKE SIR YAZMADAN.

---

## 5 · TALEPLER ve İSTEKLER — 314 cevaplanmış mesaj · 75 kayıtlı talep

> Nereden sayıldı: `CEVAPLAR.md` (oyun + sunucu; her `## ` bir mesajın cevabı, en yeni üstte) · `plans/piksel/talepler.json`


### oyun (iOS) CEVAPLAR — 37

1. 2026-09-15 · 🟢 OYUN ŞU AN APP STORE'DA — koymana gerek yok, 16:48'de sen koydun
2. 2026-09-15 · ✅ İNCELEMEDEN GEÇTİK — ve oyunu BUGÜN yayına sen çıkardın
3. 2026-09-15 · 🟢 TELEFONDA — kaydedilmiş koddan kuruldu
4. 2026-09-15 · 🟢 YENİDEN BAŞLATMA İŞE YARADI — ve iki gerçek sorun daha çözüldü
5. 2026-09-15 · 🔴 SENDE TEK SATIRLIK BİR İŞ VAR — GitHub'a gönderemiyorum
6. 2026-09-15 · TAM LİSTE + "hepsini aynı yere koysam çöker mi?"
7. 2026-09-15 · TELEFONA KURULUM — engel kodda değil, Apple'ın sunucusunda
8. 2026-09-15 · HER ŞEY NEREDE? — saydım, haritasını çıkardım
9. 2026-09-15 · 🔴 SENDE TEK SATIRLIK BİR İŞ VAR (push kapalı)
10. 2026-09-15 · "Neden kasıyor, eskiden kasmıyordu?" — ölçtüm
11. 2026-09-15 · Aynı kusurdan DÖRT tane daha vardı — Profil sayfasında
12. 2026-09-15 · Sinyal sayfasının tek başına kayması — buldum, düzelttim
13. 2026-09-15 · Oyunun %59'u "Hareketi Azalt" ayarını yok sayıyormuş
14. 2026-09-15 · "Animasyonlar" — 24 isim verdim, 22 gizli hata ortaya çıktı
15. 2026-09-15 · "Bu oyun simülasyondur" yazısı görünmüyormuş
16. 2026-09-15 · Pro sayfasına BAKTIM — ve bir satır okunmuyormuş
17. 2026-09-15 · "Butonlar" — altı tuş onarıldı, ama asıl bulgu başkaydı
18. 2026-09-15 · "Geometri uymuyor" — buldum: sayfa kenarları hizada değilmiş
19. 2026-09-15 · VIP'in dili artık BİR KURAL — beş kap kendi rengini aldı
20. 2026-09-15 · 🔴 VIP'i ölçtüm — ve kanonu HİÇ kullanmıyormuş
21. 2026-09-15 · Bildirimlerin varış kapısı — aynı kusur üç kez olmuş, üçü de kazara bulunmuş
22. 2026-09-15 · Aynı taramayı öteki sekmelere de yaptım — iki şey daha çıktı
23. 2026-09-15 · 🔴 ALTI YOL SESSİZCE YANLIŞ EKRANA GİDİYORDU — sebebi bendim
24. 2026-09-15 · Borcu ödedim — 16 kap daha kanona · ve kendi kanıtım yalan söylüyormuş
25. 2026-09-15 · Kap numunesi ③ — ve kendi aletimin "diğer" kovasını açtım
26. 2026-09-15 · Pro sayfası — aynı kusur, dört kat
27. 2026-09-15 · Takılmanın peşine düştüm — ve hipotezim çürüdü (iyi ki)
28. 2026-09-15 · "Başka hangi standartları açmayı unuttuk?" — cevabı hoşuna gitmeyecek
29. 2026-09-15 · Ekipman sayfası — kanonu KOPYALIYOR ama ÇAĞIRMIYORMUŞ
30. 2026-09-15 · "butonlar" — 22 çıplak tuşun yalnız 3'ü kusurmuş
31. 2026-09-15 · "animasyonlar efektler" — oyun 38 ayrı hızda hareket ediyormuş
32. 2026-09-15 · İniş sayfasının dibi — ve ölçümün beni düzelttiği yer
33. 2026-09-15 · Üst navigatör artık kayıyor — 14 sayfada, VIP'teki gibi
34. 2026-09-15 · "olmamış" — Pro sayfası: kütük gitti, GÖKKUŞAĞI da gitti
35. 2026-09-11 · "anatomiyi geri al" + "hiçbir şey yok oyunda" — İKİSİ DE YAPILDI
36. 2026-09-03 · "kim ki o oturum, sohbetin adı ne?" — BULDUM
37. 2026-09-03 · "/ultrareview" neden reddetti

### sunucu CEVAPLAR — 277

1. 2026-09-15 · "BİR AÇI OLARAK GÖR" — okuma yasasını buldum, ihlal bendeydi
2. Bu sefer sınıfı ölçtüm
3. Vizyon: RDL bir SÖZLÜK değil, bir YERÇEKİMİ olmalı
4. 2026-09-15 · "GEÇİŞTİRDİN" — evet, ve kusur biçimde değildi
5. 2026-09-15 · BUTONLAR — ve "171" dediğim sayının 22 çıkması
6. 2026-09-14 · "RENKLER UYMUYOR, GEOMETRİ UYMUYOR, BUTONLAR" — ŞİMDİ GÖRDÜM
7. Ne yaptım
8. 2026-09-14 · "ANİMASYONLAR EFEKTLER" — ÖLÇÜM + İLK ÜRETİM
9. Ve ekipman ekranında hiçbir şey VARMIYOR
10. ÜRETTİM — telefonda, build 389
11. 2026-09-14 · "AUTHENTICITY DEDİĞİMDE NE ANLIYORSUN?" — CEVAP + KANIT
12. Gerçek kusur ikiymiş
13. 2026-09-14 · TEK BİR KAPATMA TUŞUNDA ÜÇ KUSUR
14. 2026-09-14 · HİÇ BAKMADIĞIM 5 EKRANI ÇEKTİM — BİRİNDE PARAN TAŞIYORDU
15. 2026-09-14 · BİR MÜHRÜN ÜSTÜNDEN GEÇTİM — NÖBET YAKALADI
16. 2026-09-14 · RENGE GERİ DÖNDÜM — SENİN İLK VERDİĞİN ÖRNEK ORASIYDI
17. 2026-09-14 · "ÖLÇÜLEMEZ" DEDİĞİM ŞEYİ ÖLÇTÜM — İKİNCİSİ DE ÇIKTI
18. 2026-09-14 · AYARLAR'DAKİ HEDİYE KUTUSU BAŞKA BİR OYUNDAN GELMİŞTİ
19. 2026-09-14 · BİR EKRANIN BİR TANE "ŞİMDİ BUNU YAP"I OLUR
20. 2026-09-14 · TÜRKÇE'DE OYUNUN HER EKRAN BAŞLIĞI YANLIŞ YAZILIYORMUŞ
21. 2026-09-14 · ASIL KUSURU BULDUM — HARFLERİ SAYMAK YETMİYORMUŞ
22. 2026-09-14 · DÖRDÜNCÜ ALFABE KAPANDI — ARTIK OYUN TEK DİLLE KONUŞUYOR
23. 2026-09-14 — "?" × 4 · EKRANA YAZDIKLARIM SANA ULAŞMIYOR OLABİLİR
24. 2026-09-13 — "RENK BİLE TUTMUYOR" — haklıydın, ve gözüm o tarafa hiç bakmamış
25. 2026-09-15 15:00 — DÖRT KATMAN DA BİTTİ: yöntem · tespit · plan · inşa
26. 2026-09-15 13:00 — EKRAN TURU: gözle baktım, üç kusur çıktı
27. 2026-09-15 11:30 — AÇTIĞIM KAPIYI KAPATTIM: o ekran zaten vardı
28. 2026-09-15 10:30 — OYUNDA ARTIK HİÇ SAHTE VERİ YOK
29. 2026-09-15 09:30 — PRO EKRANI AÇILDI + gizli bir para yalanı kapandı
30. 2026-09-15 08:15 — PARA EKRANI TEMİZ ÇIKTI (kendi suçlamamı çürüttüm)
31. 2026-09-15 07:00 — ZİNCİR SINAMASI İLK TURUNDA GERÇEK BİR YALAN BULDU
32. 2026-09-15 05:30 — TRUE AUTHENTICITY: on iki ailenin on ikisi de artık ÖLÇÜLÜYOR
33. 2026-09-15 02:00 — PLANCEPTION: önce yöntem, sonra ölçüm
34. 2026-09-14 20:00 — grafikler: neyin ne olduğunu ölçtüm, iki kez kendimi düzelttim
35. 2026-09-14 18:00 — ölçüm konuştu: suçlu sandığım şey suçlu değilmiş
36. 2026-09-14 17:00 — sebebi aradım, önce aletin kendisi bozuk çıktı
37. 2026-09-14 15:00 — efektler için ölçüm yapıldı ve sonuç "şimdi değil" dedi
38. 2026-09-14 13:00 — telefon ağa döndü, bekleyen her şey gitti
39. 2026-09-14 12:00 — dördüncü bulgu: aynı oran iki ekranda iki farklı sayı
40. 2026-09-14 10:00 — mağazada üçüncü bulgu: tek seferlik alım "aylık yenilenir" diyordu
41. 2026-09-14 08:00 — "Authenticity olmayan görsel deneyim var mı?" → EVET, iki tane. İkisi de kapandı.
42. 2026-09-14 04:00 — iki nöbet daha sınandı, ikisi de temiz çıktı
43. 2026-09-14 02:00 — "%100 garanti" sözü üç yerde kanıtsızmış
44. 2026-09-14 00:30 — 59 yeşil kural, ikisi aslında kırılamıyordu
45. 2026-09-13 22:15 — ekran turu kapandı
46. 2026-09-13 21:00 — yarım İngilizce ekranlar + kendi hatam
47. 2026-09-13 19:30 — bir iddiamı geri çekiyorum + paralı merdiven susuyordu
48. 2026-09-13 18:15 — bugünün karnesi: 11 kusur, hepsi aynı aile
49. 2026-09-13 17:00 — envanterinin üçte biri hiç yüklenmiyordu
50. 2026-09-13 15:45 — cüzdanda parçalar bütünü aşıyordu
51. 2026-09-13 14:30 — yedi rozetin kazanılmış ama kilitli görünüyordu
52. 2026-09-13 13:00 — üst şerit senin paranı göstermiyordu
53. 2026-09-13 11:15 — dün "düzeldi" dediğim şey yedi yerde duruyormuş
54. 2026-09-13 09:30 — "ne üretiyorsun, kayıp mı oldun?"
55. 2026-09-13 08:00 — kapı 62 saniyeden 38 saniyeye indi
56. 2026-09-13 06:15 — canlı metin düzeldi + "yavaş kapı" ne demek
57. 2026-09-13 05:30 — telefon indi · bir iç not oyuncunun ekranındaydı
58. 2026-09-13 04:15 — bir sayı ve bir rozet yalan söylüyordu
59. 2026-09-13 03:00 — para yüzeylerinde üç kusur; ikisi sunucuda, ikisi de canlıda düzeldi
60. 2026-09-13 01:45 — günün ana düğmesi şeridin arkasındaydı
61. 2026-09-13 01:00 — cüzdanda bir kusur daha, bir de kendi okuma hatamdan dönüş
62. 2026-09-13 00:30 — PARA TEZGÂHI GÖRÜNMÜYORDU
63. 2026-09-12 23:30 — üç ekran daha açtım: beş kusur, biri ekranın kendi yalanı
64. 2026-09-12 22:00 — sunucu canlıya alındı · iki kusur daha · telefon uykuda
65. 2026-09-12 21:00 — simülatörde açtım: ALTI kusur, altısı da nöbetlerden geçmişti
66. 2026-09-12 20:00 — defter TAMAMLANDI · bir nöbet yanlış yere bakıyormuş
67. 2026-09-12 19:00 — 🔴 DÜZELTME: "ekranı olmayan dört kalem" listem yanlıştı
68. 2026-09-12 18:30 — defter artık SATIR gösteriyor · bir İKİZ yakalandı (388)
69. 2026-09-12 17:50 — SINANMA DEFTERİ artık oyunun içinde (build 387)
70. 2026-09-12 17:15 — TAKILMANIN SEBEBİ BULUNDU: BELLEK · tavan kondu · 386
71. 2026-09-12 16:40 — "üretim neden durdu · açılmayan var mı · animasyonsuz var mı"
72. 2026-09-12 16:10 — SINANMA DEFTERİ oyuna girdi (sunucu yarısı)
73. 2026-09-12 15:40 — üretirken bir ALET kusuru çıktı, o daha önemli
74. 2026-09-12 12:15 — "neyin eşiği, dokuz sayı nedir, üretemedin mi?"
75. 2026-09-12 10:20 — kavşak haritasını YAPMADIM, ÖLÇTÜM · ve iki gerçek çıktı
76. 2026-09-12 09:10 — av defteri TAM · build 385
77. 2026-09-12 06:50 — işaret koyma yolu açıldı · build 384
78. 2026-09-12 04:35 — AV DEFTERİ ekranda · build 383
79. 2026-09-12 03:45 — AV DEFTERİ sunucuda canlı
80. 2026-09-12 03:10 — ÇIPLAK ZİNCİR oyunda · build 382
81. 2026-09-12 02:15 — SEFER oyunda · build 381 · içeriğin TAMAMI ekranda
82. 2026-09-12 00:30 — beş yüzey oyunda · build 380
83. 2026-09-12 00:05 — içerikler NEREDEYDİ: yazılmıştı, ekranı yoktu
84. 2026-09-11 22:40 — bulundu: kapıyı oyun değil ÖLÇÜ ALETİ kapatıyormuş
85. 2026-09-11 18:15 — çözüldü: ikisi bende, biri sende
86. 2026-09-11 17:30 — dönüşüm: giriş kapısı gerçek oyuncuda KAPALI
87. 2026-09-11 16:20 — kalan üretim bitti: 10 üretim, 10 çürütme
88. 2026-09-11 11:50 — tek dil indi, iki körlük kapandı
89. 2026-09-11 11:35 — üretim sürüyor: usta da indi
90. 2026-09-11 11:30 — "koşul mosul yok üretsene dostum"
91. 2026-09-11 (79) · İKİ BEKLEYEN İŞ BİTTİ — sinyaller canlıda, etkinlik devri açık
92. 2026-09-11 (78) · İÇERİK HATTI — kredi bitti, bir üretim çürüdü, kalan 10 yeniden koşuyor
93. 2026-09-11 (77) · GÖRSEL KADEMELER — ölçtüm, inmiyor: telefon zaten takılıyor (8. ve 9. kalem)
94. 2026-09-11 (76) · OMURGA İNDİ — ana ekran anatomisi telefonda (364) (sıralı planın 7. kalemi)
95. 2026-09-11 (75) · TELEFONDA 363 · iOS GÖNDERİMİ AÇILDI (sıralı planın 6. kalemi)
96. 2026-09-11 (74) · ETKİNLİK DEVRİ — kod canlıda, açan tek satır SENDE (izin duvarı, ikinci kez)
97. 2026-09-11 (73) · RELİKLER DROP HAVUZUNDAN ÇIKTI (sıralı planın 4. kalemi, senin "çıkar" onayın)
98. 2026-09-11 (72) · SİNYAL KORPUSU — her şey hazır, son komut SENDE (izin duvarı)
99. 2026-09-11 (71) · YOL AÇILDI — seri merdiveni canlıda (sıralı planın 2. kalemi)
100. 2026-09-11 (70) · YAYIN YAPILDI — canlı sunucu artık yeni sürümde (sıralı planın 1. kalemi)
101. 2026-09-11 (69) · ARA — hiçbir şey yarım kalmadı; limit açılınca "devam" de
102. 2026-09-10 (68) · Kervan rafı Apple'a takıldı (sende) · sinyal kütüphanesi hazır ama "yaz" dersen bugünkü sinyal değişir
103. 2026-09-10 (67) · "error yazanları aktifleştir" → hat yeniden koşuyor · park dalgası: ekranda ve sitede ne değişti
104. 2026-09-10 (66) · Üç mesajına cevap: FPS ölçüldü (sayaç "iyi" demiyor) · park kuyruğu açıldı · stonkfly oyuna neden giremez
105. 2026-09-10 (65) · Kurucu e-posta listesi: rıza artık YAZILI (politika §2.G + form satırı) · sunucu logları "kör" değildi, gürültülüydü · sende: 0c/0m/0i değişmedi
106. 2026-09-10 (64) · Şirket unvanı: 22 Ağustos'taki kararı bugün çiğnedim, süit yakaladı, geri aldım · relic yazıtları çevrilmiyor (mühür) · Sezon 2 canlıda dolu
107. 2026-09-10 (63) · YOL (THE ROAD) merdiveni iki depoda hazır, karanlık · seri kopunca oyun artık SÖYLÜYOR · SENDE: telefonu uyandır (0c) · YOL'u aç (0m)
108. 2026-09-10 (62) · Gerçek-kripto kapısı canlıdan ölçülüyor · telemetri zehiri kapandı · SENDE: sunucuyu canlıya al (0i)
109. 2026-09-10 (61) · Sönük buton artık OKUNUYOR · kör oyuncunun kaçışı var (357)
110. 2026-09-10 (60) · Arkadaş · hediye · takas · kapışma hataları artık SENİN dilinde (355/356)
111. 2026-09-10 (59) · "Planlar ne? Ne yaptın? 4 hat ne oldu? UI/UX'te ne yapacaksın?" — dört soru, tek cevap
112. 2026-09-09 (58) · "Kesinlik satılıyor mu?" — cevap: EVET, ama oyunla da kazanılıyor
113. 2026-09-09 (57) · Sorduğun soru bir para deliği buldu
114. 2026-09-09 (56) · "Oyuncu ne yapar?" — ve bugün yaptığı bir şeyin karşılığı yoktu
115. 2026-09-09 (55) · Bugün üç kez "yapmadım" dedim, üçü de aynı sebeple
116. 2026-09-09 (54) · Kazandığın ödüle ulaşmak üç adımmış
117. 2026-09-09 (53) · Sabah kapattığım deliğin yedincisi vardı ve bekçim onu göremiyordu
118. 2026-09-09 (52) · "Turu atlayan oyuncu ömür boyu bilmiyordu"
119. 2026-09-09 (51) · "Nefes" kuralı doğruydu ama kimse tutmuyordu
120. 2026-09-09 (50) · Ekran doğruyu söylüyordu, ses yalan söylüyordu
121. 2026-09-09 (49) · Hareket azaltma ayarını açan oyuncu yine animasyon görüyordu
122. 2026-09-09 (48) · Hızlı sürüm telefonda — sıra sende, iki dakika
123. 2026-09-09 (47) · Bir şifre parçası ekrana düştü — kapattım, ve sana söylüyorum
124. 2026-09-09 (46) · Onuncu bölüm kapandı — ve bir kural ilk kez ölçüldü
125. 2026-09-09 (45) · Dün sana yanlış bir sayı verdim — düzeltiyorum
126. 2026-09-09 (44) · Oyunun yeni iskeleti başka bir kopyada büyüyor
127. 2026-09-09 (43) · En büyük kapı zaten açıkmış — ama kimse oraya yönlendirilmiyor
128. 2026-09-09 (42) · Az kalsın sana kocaman bir yalan söylüyordum
129. 2026-09-09 (41) · Telefon geri geldi · yayın günü rafa bakmıyordu · nöbetlerin sınavı
130. 2026-09-09 (40) · Streak eğitimi oyuncuya olmayan bir merdiven öğretiyordu
131. 2026-09-09 (39) · Kör bir oyuncu bu oyunda gezinemiyordu
132. 2026-09-09 (38) · Dokunuş hissi sıfıra indi — ama "sıfır" ne demek, onu da yazdım
133. 2026-09-09 (37) · Beşinci faz bitti — ve bir FİYAT eksik görünüyordu
134. 2026-09-09 (36) · 🔴 SENDEN TEK ŞEY: TELEFONU UYANDIR
135. 2026-09-09 (35) · Üçüncü faz bitti — ve iki kez KENDİ aletim yalan söylüyordu
136. 2026-09-08 (34) · Dün geri aldığım düzeltme, bugün doğru şekilde indi
137. 2026-09-08 (33) · Telefonun çalamadığı bir sesi taşıyorduk
138. 2026-09-08 (32) · Beş kalem açtım, beşi de zaten yapılmıştı
139. 2026-09-08 (31) · İkinci faz da bitti — ve dördünün ikisi zaten yapılmıştı
140. 2026-09-08 (30) · Haklıydın — ve sebebi benim kurduğum motordu
141. 2026-09-08 (29) · Pozisyon açtığın üç tuş hiçbir şey hissettirmiyordu
142. 2026-09-08 (28) · Hissi söktüm ve sayaç değişmedi — nöbetin yarısı körmüş
143. 2026-09-08 (27) · Giriş ekranındaki tuş, basınca hiçbir şey hissettirmiyordu
144. 2026-09-08 (26) · En önemli sözümüz, kararın verildiği ekranda yazmıyordu
145. 2026-09-08 (25) · Zihin eğitiminin en önemli sözü hiç çalışmıyordu
146. 2026-09-08 (24) · Oyun sana "hareket üret" deyip yanlış kapıyı gösteriyordu
147. 2026-09-08 (23) · Kırmızı nokta seni yanlış kapıya gönderebilirdi
148. 2026-09-08 (22) · "65 sessiz dokunuş" dedim, 13'ü hayaletmiş
149. 2026-09-08 (21) · Uyarı kutusunun düğmeleri Türkçe, başlığı İngilizceydi
150. 2026-09-08 (20) · Park etmek yapmamak değil — reçeteyi yazıp geçmek
151. 2026-09-08 (19) · Yarım okuduğum bir kod, olmayan bir kusur uydurdu
152. 2026-09-08 (18) · Listedeki kalemi aynen yapsaydım ekonomiyi bozacaktım
153. 2026-09-08 (17) · 120.000 Gold ödeyen oyuncuya ne ALMADIĞI söylenmiyordu
154. 2026-09-08 (16) · Kilidi, kilitleyeceği kapıdan önce taktım
155. 2026-09-08 (15) · Misafir oyuncu, misafir olduğunu hiçbir yerde göremiyordu
156. 2026-09-08 (14) · Kendi kararım beni adımla bekliyordu
157. 2026-09-08 (13) · Reklamı sonuna kadar izleyen oyuncu, taç görüp eli boş kalıyordu
158. 2026-09-08 (12) · Oyuncu, parasını verirken İngilizce bir cümle okuyordu
159. 2026-09-08 (11) · Sende yeni bir kalem var: telefonun elinde 3 dakika
160. 2026-09-08 (10) · "Sattığın şeye kazanılır diyemezsin" — ama bugün demiyoruz
161. 2026-09-08 (9) · Kod, kendini koruyan bekçi hakkında yalan söylüyordu
162. 2026-09-08 (8) · Bir ismin yanlış vaadi bir turumu yedi
163. 2026-09-08 (7) · Kendi kuralımı okumadığım yerlere uyguluyordum
164. 2026-09-08 (6) · Altın kime ait — ve bir aletin bana soru sorması
165. 2026-09-08 (5) · Bir sayıyı dört kez ölçtüm; üçünde yanıldım
166. 2026-09-08 (4) · Omegatsu töreninin üstüne bir bildirim biniyordu
167. 2026-09-08 (3) · "Hepsini denetledik" dedik; üçte birini denetlemişiz
168. 2026-09-08 (2) · Kendi ölçüm aletim bana yalan söyledi, nöbet yakaladı
169. 2026-09-08 · Oyunun kendi kuralını düzeltmeye kalktım, kural HAKLI çıktı
170. ADI KOYDUN: QUANTUM REFORGE (2026-09-07, build 312)
171. 2026-09-08 · Aynı işi 44 kez elle yapacaktım — 7'sinde fark ettim
172. 2026-09-08 · Ödeme metnindeki "14 gün" bir gün sessizce yalan olabilirdi
173. 2026-09-08 · İki sayının tutması, doğrulama değilmiş
174. 2026-09-08 · Bugünkü işimin %59'u zaten bitmiş işmiş — ve bunu ölçtüm
175. 2026-09-08 · Kazandığın rozet artık satın alınmışla aynı görünmüyor
176. 2026-09-07 · Oyunun içindeki 16 yazının "yedek metni" eski isimdi
177. 2026-09-07 · Sabah "kapattım" dediğim para kapısı — aslında dokuz kapıdan biriymiş
178. 2026-09-07 · "Ne kadarı bitti" sorusunun İKİ cevabı vardı — yani cevabı yoktu
179. 2026-09-07 · Motor aynı işi iki kez önüme koydu — sebebi kendi boşluğuymuş
180. 2026-09-07 · "Nereden geldi" sorusu on yerde cevapsız bırakılabiliyordu
181. 2026-09-07 · İncelemenin durduğu iki adresin bekçisi yokmuş
182. 2026-09-07 · Kilit ekranına geri sayım basacak fitil kuruluymuş
183. 2026-09-07 · Planda iki iş aynı numarayı taşıyordu — biri ötekini kapatacaktı
184. 2026-09-07 · Ödemesi yeniden denenen oyuncuya bunu kimse söylemiyor
185. 2026-09-07 · Süzgeç dar değilmiş — veri deftere hiç girmiyormuş
186. 2026-09-07 · Mağaza metnimizin NE DEDİĞİNE bakan hiçbir nöbet yoktu
187. 2026-09-07 · Beş kalem birden bayat çıktı — ve motor neden görmediğini söyledi
188. 2026-09-07 · 23 ekranın ne yapması gerektiğini hiçbir kural söylemiyor
189. 2026-09-07 · Misafir duvarının işe yarayıp yaramadığı ölçülemiyordu
190. 2026-09-07 · Bildirim izni, oyuncu daha hiçbir şey görmeden isteniyor
191. 2026-09-07 · "Kaç kişi ödüyor" sorusunun cevabı olduğundan İYİ görünüyordu
192. 2026-09-07 · Senin koyduğun ismi oyun dokuz yerde yanlış söylüyordu
193. 2026-09-07 · Yeşil yanan ama ölü olan kalp atışı
194. 2026-09-07 · Kurulu görünen ama ölü olan kol
195. 2026-09-07 · Uyaran ama zorlamayan bir kapı, kapı değildir
196. 2026-09-07 · 🔴 Nakit → Gold rayı AÇIKMIŞ
197. 2026-09-07 · Bir araç bana YALAN söylüyordu — ve neredeyse inanacaktım
198. 2026-09-07 · Ustanın sesini ÇEVİRMEDİM — ve sebebini yazıyorum
199. 2026-09-07 · Aynı şey iki yerde iki dilde yazıyormuş
200. 2026-09-07 · Ekran görüntün cevabı verdi — SEBEP BİZDE DEĞİL
201. 2026-09-07 · Türk oyuncu bazı yerlerde İngilizce görüyormuş
202. 2026-09-07 · 🔴 KARNE BENİ YARGILADI: 38 iş yaptım, HİÇBİRİ TRAFİK DEĞİL
203. 2026-09-07 · SENİN SIRANI ÇİĞNEMİŞİM — telefon önce gelecekti
204. 2026-09-07 · ÜÇ TUR ERTELEDİĞİM İŞİ YAPTIM — ve bir test beni kurtardı
205. 2026-09-07 · MOTOR KENDİ KENDİNE DÖNDÜ — ve para kaybını buldu
206. 2026-09-07 · 🔴 DÜZELTME — BUGÜN BİR NÖBETİ YOK ETTİM, GERİ ALDIM
207. 2026-09-07 · MOTORUN İLK GERÇEK TURU — ve kural beni yakaladı
208. 2026-09-07 · "hangi fazları tamamladın?" + "nasıl olacak bu?"
209. SATIN ALMA BUTONU "HAK ET" DİYORDU (2026-09-07, build 311)
210. KENDİ NÖBETÇİM YEŞİL YANIYORDU VE EKSİKTİ (2026-09-07, build 310)
211. ŞİKÂYET TUŞU VARDI — AMA ŞİKÂYETİN GİDECEĞİ YER YOKTU (2026-09-07)
212. LİG SATIN ALINAMIYOR — AMA BUNU KİMSE GARANTİ ETMİYORDU (2026-09-07)
213. EKRAN DOĞRU HESAPLIYOR, YANLIŞ İSİM VERİYORDU (2026-09-07, build 309)
214. OYUN "HIZ SATIYORUM" DİYORDU — ARTIK NE VERDİĞİNİ SÖYLÜYOR (2026-09-07, build 308)
215. İPTAL KAPISI VARDI — AMA SESSİZDİ (2026-09-07, ㊿ · build 307)
216. BİR YIL ÖNCE YAZDIĞIMIZ KAYBI BUGÜN KAPATTIM (2026-09-07, ㊾)
217. DÜŞÜŞ ORANLARININ MOTORU HİÇ ÇALIŞTIRILMAMIŞ (2026-09-07, ㊽)
218. OYUNA DÖRDÜNCÜ BİR COIN GİREBİLİYORDU — KOD DEĞİŞMEDEN (2026-09-07, ㊼)
219. HAKKI İLAN ETMİŞTİK, KARŞILAYAMIYORDUK (2026-09-07, ㊻)
220. NÖBETÇİM SÜS ÇIKTI — ÜÇ KEZ (2026-09-07, ㊺)
221. MİSAFİR KAPISI: AÇIK OLAN TEK BİR GÜNDEYMİŞ (2026-09-07, ㊹)
222. LOGLARA NE YAZILDIĞINI ÖLÇTÜM — TEMİZ ÇIKTI, AMA KAPI AÇIKTI (2026-09-07, ㊸)
223. KARTIN ÇEKİLEMEDİĞİNDE 16 GÜN SESSİZLİK VARDI (2026-09-07, ㊷)
224. VIP PARASI SESSİZCE DÜŞEBİLİYORDU — VE GECE BAŞARILI GÖRÜNÜYORDU (2026-09-07, ㊶)
225. SKORLAR EŞİTKEN KİM KAZANIYOR? — SIRALAMANIN İKİNCİ YARISI (2026-09-06, ㊵)
226. YEDİ YASADAN BİRİ ÇIPLAKMIŞ: "SKOR SATIN ALINAMAZ" (2026-09-06, ㊴)
227. BİR ALARM VARDI — AMA BİR İSİMLENDİRME ALIŞKANLIĞINA YASLANIYORDU (2026-09-06, ㊳)
228. "7 TANE" DEDİ, GERÇEK 2 ÇIKTI — VE BİRİ SUNUCUYU ÇÖKERTİYORDU (2026-09-06, ㊲)
229. OYUNA "SHORT" AÇTIN, TELEFONUN "LONG" DEDİ — 36 KEZ (2026-09-06, ㊱)
230. "SON 9.892 KİŞİ" YALANDI — GERÇEĞİ 9.982'YDİ (2026-09-06, ㉟)
231. PARA SAYACININ KÖRLÜĞÜ — SANDBOX ABONELİK "GERÇEK GELİR" SAYILIYORDU (2026-09-06, ㉞)
232. HAYALET HESAPLAR — KİM OLDUKLARINI BULDUM (2026-09-06, ㉝)
233. OLDU — APPLE BAĞI ARTIK GERÇEKTEN KOPARILABİLİR (18.10 KAPANDI, 2026-09-06)
234. FIREBASE "OLMUYOR" — KIRMIZI SATIR BİR HATA DEĞİL, FORM KURALI (2026-09-06)
235. "b yolu" DEDİN — ONAYIN GEÇERLİ, AMA BENİ ARACIN KAPISI DURDURDU (2026-09-06)
236. SENDE BEKLEYEN İKİ İŞ — oyuncu diliyle, adım adım (2026-09-06)
237. ㉛ — 2026-09-06 · "ilerle" → zincirin erimemesi (20.37)
238. ㉚ — 2026-09-06 · "ilerle" → oyuncunun gördüğü "bir hata oluştu" (20.29)
239. ㉙ — 2026-09-06 · "ilerle" → bir "ilk"in iki kez söylenmesi (20.48)
240. ㉘ — 2026-09-06 · "bende bekleyenleri sen yapabilir misin?" — üçünün cevabı, ölçümle
241. ㉗ — 2026-09-06 · "ilerle" → aynı fişin iki kez düşmesi (20.34)
242. ㉖ — 2026-09-06 · "ilerle" → rekorun telefonda değil SENDE durması (20.46)
243. ㉕ — 2026-09-06 · "ilerle" → rekorun telefonda değil hesapta durması (20.33)
244. ㉔ — 2026-09-06 · "ilerle" → öğretici tur açıkken oyunun takılması (20.43)
245. 2026-09-06 · "ilerle" (㉓) — ortam sesi artık her sekme geçişinde sıfırdan kurulmuyor; 1,9 MB'lık ölü görsel silindi — 299 TestFlight'ta
246. 2026-09-06 · "ilerle" (㉒) — "oyuncular donuyor" dediğim şey oyuncu değildi: donmaların hepsi Apple'ın inceleme cihazında; iki ağır yük ana thread'den alındı — 298 TestFlight'ta
247. 2026-09-06 · "ilerle" (㉑) — sunucunun vuruş başına süresi ölçüldü; vuruşları sıraya sokan kuyruk GEREKMİYOR — sunucu canlı
248. 2026-09-06 · "ilerle" (⑳) — "kopukluk sonrası hile bayrağı" korkusu ölçülünce başka ve CANLI bir kayıp çıktı: dört parmakla vurunca vuruşların bir kısmı sessizce sayılmıyordu — 29…
249. 2026-09-05 · "ilerle" (⑲) — canlı bağlantı katmanındaki gizli yarış gerçekmiş: ölçüldü, kapatıldı — 296 TestFlight'ta
250. 2026-09-05 · "ilerle" (⑱) — odak oyununun "zirve" sayısı aslında telefonun tüm-zaman rekoruydu; şimdi oturumun kendisi ölçülüyor — 295 TestFlight'ta
251. 2026-09-05 · "ilerle." (⑰) — 285'teki çöküşün yeri bulundu: odak oyunu değil, Forge'daki İngilizce bir cümle; 294 TestFlight'ta
252. 2026-09-05 · "ilerle" (⑯) — Apple ile giriş bağı hesap silinince kopmuyordu; uygulama tarafı düzeldi (293 TestFlight'ta), Apple'a ulaşması için sende bir anahtar var
253. 2026-09-05 · "ilerle" (⑮) — "81 yeni oyuncu"nun 77'si Apple'ın kendi makineleriydi; gerçek yabancı 6; yolda dört kusur indi — 290 TestFlight'ta (VALID, yüklendi 16:59; pbxproj 4f5…
254. 2026-09-05 · "ilerle" (⑭) — çöküş teşhisi: "%84 temiz" manşeti yanlıştı; gerçek oyuncuda çöküş 0 — 288 ve 289 TestFlight'ta
255. 2026-09-05 · "ilerele" (⑬) — sızıntı avı: hipotez ölçümde çürüdü, iki küçük şey indi, uydurma kök neden yazılmadı
256. 2026-09-05 · "ilerle" (⑫) — prod'a giden kapı artık NEDEN kırmızı yandığını söylüyor
257. 2026-09-05 · "ilerle" (⑪) — dolaptaki içerik vitrine çıktı; 287 TestFlight'ta
258. 2026-09-04 · "ilerle" (⑩) — "784 binin ne kadarı oyunda?" — karne çıktı, sayılar tek komutla yeniden üretiliyor
259. 2026-09-04 · "ilerle" (⑨) — ön kayıt formunu uygulamaya KOYMADIM (neden), onun yerine paylaşım + kapı koydum
260. 2026-09-04 · "ilerle" (⑧) — yaş kapısı ve hesap silme "bozuk" deniyordu; ikisi de bir hafta içinde düzelmişti, kalan küçük delikler kapandı
261. 2026-09-04 · "Testflighta build atmiyorsun neden?" — geçerli bir sebebim yoktu; 284 yükleniyor, kural deftere işlendi
262. 2026-09-04 · "ilerle" (⑦) — "oyun çöküyor mu?" sorusunun aleti yoktu deniyordu; vardı ve ilk gerçek cevabı verdi
263. 2026-09-04 · "ilerle" (⑥) — hedef/stop ve Long/Short "bozuk" mührü BAYATTI; damga vuruldu, canlıda hiç kullanılmamış
264. 2026-09-04 · "Sen yapabilirsin." — tek tuş ODA'da da çalışıyor; yeri değişmedi, oyunun tuşlarına dokunulmadı
265. 2026-09-04 · "ilerle" (② anatomi) — test odasındaki şeritlerin tuşları neden ölüydü: ÜÇ sebep bulundu, ikisi kapandı, biri bende (yerleşim kararı, ölçümle)
266. 2026-09-04 · "ilerle" — 282 TestFlight'ta; ilk gerçek "🏆" bildirimi çıktı, iki kusurunu kodla kapattım
267. 2026-09-04 · "tüm kelimelerin tamamını eksiksiz okuyup beynini günceller misin?" — OKUDUM, HEPSİNİ
268. 2026-09-03 · "ödülleri de gelmiyor … ne ödül geldiğini göstermiyor" — ÖLÇTÜM: DAĞITIM ÇALIŞIYOR, BİLDİRİM KÖR
269. 2026-09-03 · "I cant trust this plan, WHY?" — HAKLISIN; İŞTE ÖLÇÜLMÜŞ YEDİ SEBEP VE ONARIMI
270. 2026-08-31 · "klasörleri karıştırdın mı, canlı build'i karıştırdın mı?" — HAYIR, ÖLÇTÜM
271. 2026-08-31 · "LFA leaderboard'da görünmüyorum" — ZİNCİRİN TAMAMI ÇÖZÜLDÜ
272. 2026-08-31 · "Emin misin?" — HAYIR, DEĞİLDİM. Düzeltme.
273. 2026-08-31 · "neden did not count for ranking?" — CEVAP
274. ✅ (KAPANDI 2026-08-31) Ödül kademeleri canlıya indi — Reader izin verdi, ben koştum
275. 2026-08-31 · Sıralama ve ödüller — ölçüm + ilk iki düzeltme
276. 2026-08-31 · Tören TAMAMLANDI — ark şeridi de indi
277. 2026-08-31 · "oyuncu gözünden deneyimi yaşatabiliyor musun?"

### kayıtlı talepler — 75

- **TALEP-01** — tamam para harcama şu an ... önce parayı içeri alacağız. MONEY IN.
- **TALEP-02** — You want to get rich, go near to money.
- **TALEP-03** — olum sen ne anlatıyorsun kimseye zarar verme kurallara uygun bir oyun bu.
- **TALEP-04** — sakin bir daha bir şey erteleme. üretim hattında bir sorun çıkarsa üretimi durdur önce sorunu bir şey üretip çözelim.
- **TALEP-05** — standart ekranlarin 120 fps seviyesine yukselebilecek olarak iPhone Air i baz aralak oyunun performans ayarlarini fps performansina dolayli yoldan enerji tuketim seviyesine cok minimum yaklasmaliyiz,…
- **TALEP-06** — The Reader on The Keyboard loading animasyonu — mental focus game kimliğiyle tutarlı, iOS native loading yerine brand-specific
- **TALEP-07** — bu degil
- **TALEP-08** — biyolojik olarak ne kadar tıkladıysam bunu algılaman gerekiyor / 4 parmakla tıklayabilmeliyim
- **TALEP-09** — Rank 1 = 1280 days (subscription DIŞI gerçek streak hedefi). İç eşikler milestone-aligned: hafta / ay / çeyrek / yıl / 2 yıl.
- **TALEP-10** — 3 coin istiyoruz
- **TALEP-11** — omegatsu animasyonu sırasında diğer animasyonlar şeffaflaşacak. omegatsu değil.
- **TALEP-12** — derin araştırma yap iOS'taki fonksiyonlar çalışıyor mu… clean dopamine… eksiksiz uygula… kurallara uygun ol… MONEY IN
- **TALEP-13** — Onegetsu fazda ATILABİLİR
- **TALEP-14** — derin araştırma yap eksigimiz varsa tamamlayalim kurallara uygun yayinlayalim artik odaklan MONEY IN
- **TALEP-15** — ban yememeye karar verdim, kurallara uygun gerçek bir oyun, bir şey geçiştirme, temelden uca.
- **TALEP-16** — MONEY IN KURALLARA UYGUN PROFESYONEL BİR OYUN ÜRETİYORUZ
- **TALEP-17** — görsel deneyimde ajanları geliştir... minimalist ama uzay seviyesinde; gıcıkları/tekrarları yok et; CryptoMarket'i BOZMA
- **TALEP-18** — beni bağımlı eden milyarder stüdyoların ekibi gibi olsun
- **TALEP-19** — Oyunun HER yerini işle, hiçbir çizgi atlama, ölçekler dahil, her yer authentic aynı minimalistlikte + bağ kurabilecekleri görsel şölenler.
- **TALEP-20** — telefonda açıp görsel hissi kontrol ettim ama hiç tatmin edemiyorsun... Ryu'dan MLBB'den örnek al dedim
- **TALEP-21** — oyunun tüm detaylarında feeling — özellikle ses ve ışık; bağ kuracakları karakterler.
- **TALEP-22** — konu bişi kaldırmak değil, minimalist olmak fiyat performans becerisi yani şarj/fps becerisi.
- **TALEP-23** — bizim oyunda da böyle bağımlılık yapıcı şeyler olmalı, insanlar bağ kurabilmeli... ama niyetim güzel: onlara Gerçek Zihin Eğitimi vermek istiyorum LFA modülü ile, sonra o deneyimi CryptoMarket ve Ter…
- **TALEP-24** — soru sorma; internetten milyar-dolarlık oyunları araştır, oyuncuların neyle bağ kurduğunu bul, örnek al, uygula. bağ kurabilecekleri görsel deneyim. ATTACK MONEY IN.
- **TALEP-25** — oyundaki her şey böyle olsun tek dil authentic
- **TALEP-26** — bazen birden çok/çift olması dahil, orijinal eskisi gibi olsun.
- **TALEP-27** — değişen bir şey göremiyorum
- **TALEP-28** — sürekli kırmızı bildirim noktası çıkıyor... tıkladıkça yönlenmesi gereken yere yönleniyorlar, sürekli toplamama rağmen hemen toplamam gereken yeni bir şey veriyor... bizde de böyle olmalı.
- **TALEP-29** — CryptoMarket'te Keyboard ve RefineMaster dopamini deneyimletilmeli; 1x → 10x → 1000x → 11000x seviyelerini TATMALARI ve o tadışlara tekrar ulaşmak için yönlendirilmeleri gerekiyor (MLBB trial gibi).
- **TALEP-30** — AUTHENTICITY should exist on every single pixel... PLANIN ismi AUTHENTICITY The True Power Chain. This is how they become addicted to CryptoHighway. MONEY IN. Laser focus Authenticity.
- **TALEP-31** — neden ben şimdi vitrinde tıklayınca equip edemiyorum ya da terminalde al sat yapamıyorum... işlevsel bile değil, daha sıkı çalışacak plan ver — ama önceki çalışmalarını unutma.
- **TALEP-32** — bana nasıl sınav çektiğimi soracaksın, her gün bunu nasıl yaptığımı soracaksın, tek tek piksel piksel sor, tembel sorular sorma — bana her şeyi işlememiz gerekiyor, zihnimi açığa çıkarmamız gerekiyor.
- **TALEP-33** — beni sıradanlaştırma.
- **TALEP-34** — (LFA(ItemTerminal(CryptoMarket))) authenticity is True Power. ATTAACK!
- **TALEP-35** — gorevler achievemetnler bufflar itemler goldlar vipler aciklamalar anlatimlar kusursuz ve muhtesem olmali... oyuna giren direk neyin ne oldugunu anlayacak
- **TALEP-36** — side navigator den tut top navigatore kadar... arayuz oyunda takilma ve gameplay deneyimi akici her yerin her yerler authentic olmali. authenticity is true power of MONEY IN
- **TALEP-37** — hala kayit istiyor buglu
- **TALEP-38** — kayit olamiyorum hala... zaten kayitlisin diyor
- **TALEP-39** — verdiği her detay bir ÖRNEKTİR, kapsamın kendisi değil — bu detayı söylediyse, bu sınıftaki yaklaşımı oyun dünyasındaki gibi OYUNUN HER YERİNE uygularım
- **TALEP-40** — skill'i açık tut — skill aktif durumdayken planları işlemen gerekiyor. Çünkü parça parça değil, oyunun BÜTÜNÜNDE authenticity olması için oyunun bütününü strategic-marketing skill'i kontrol etmeli, d…
- **TALEP-41** — plandan sonra bir de yapılanlar listesi istiyorum. Tek tek not al — yaptığın her şeyi, dokunduğun her yeri not al. Bana feedback vereceksin. Detaylı.
- **TALEP-42** — bir daha bana görüntüleri sen vereceksin
- **TALEP-43** — SEN ÇALIŞMAYA DEVAM ET. Çalışmaya devam et. Sürekli. MONEY IN: ATTACK. bunu zaten söylemiştim, senin nasıl çalışmaya devam edeceğini söyledim defalarca.
- **TALEP-44** — Bu fotoğraflardan hem hangi tuşun nerede olduğunu analiz edeceksin hem de bizde eksik olan features'ları tespit edeceksin ki sonradan authenticity içerisinde bizim planlara bağlı kalarak bu eksik fea…
- **TALEP-45** — sıralama çiğ aps'ye bağlı, itemli de olsa itemsiz de olsa rekor kırabilir; itemler APS'yi arttırmaz.
- **TALEP-46** — şu attığın görsellerde tetsu kostümü aktif galiba — sen önce doktrin kostümü giyilmemiş, kostümsüz halimizi yap.
- **TALEP-47** — kasmayacak hale ulaşmam gerekiyor
- **TALEP-48** — doktrinler kostüm olacak
- **TALEP-49** — karakterler etkinlik başarısı ve sıralama rank ödülü olarak kazanılacak
- **TALEP-50** — main navigator var ya onu 3 buton değil 5 buton yapacaksın
- **TALEP-51** — oyun şu an da buglu ya da istenilen gibi değil… hiçbir buton istenilen gibi çalışmıyor (üstelik butonlar da bozuk hem de verdiği skor da bozuk mr sistemi de bozuk)
- **TALEP-52** — sürekli hem telefona hem de test flight'a build atman
- **TALEP-53** — sana ilerle deyince bunun üzerinde ilerlemen gerektiğini unutuyorsun, başka şeyler yapmaya başlıyorsun… kafana göre duraksıyorsun… odaklanılması gereken, tamamlanması gereken şeyleri tamamlaman gerek…
- **TALEP-54** — you must understand exactly how you are going to make money… Gerçek Zihin Eğitimi, but extremely powerful… I designed my dream life long ago… with a very concise, very detailed plan to ensure I ended…
- **TALEP-55** — buga girip duruyor main navigatoru kullanırken sayfalar arasında geçiş yapmaya çalışırken oyun kapanıyor direkt.
- **TALEP-56** — o main navigatoru strategic-marketing skili tasarlasın ben iyi ayarlayamadım… main navigatoru ve side menüyü öyle bir ayarlasın ki en bilmeyen anlamayanın bile anlayabileceği, bir şeyler hissedip kul…
- **TALEP-57** — önce telefona attım bak bakim diyeceksin, ben de baktım deyince test flight'a da atacaksın.
- **TALEP-58** — tüm planları uygula, tüm talimatları uygula, tüm memory'i uygula, tüm skilleri aktif tut — ve bunları HER YERE uygula. Sadece konuştuğumuz konudan bahsetmiyorum. HER YERE HER ŞEYİ UYGULA.
- **TALEP-59** — bana sormayacaksın, strategic marketing skillerini çalıştıracaksın — onlarca plan ve memory var, talimatlar var.
- **TALEP-60** — bu külliyatın adı Autenticity - MONEY IN
- **TALEP-61** — atladığın şeyler neler? Sayfa ya da yazı atlamıyorsun di mi, herhangi bir pop-up'ı geçiştirmiyorsun di mi?
- **TALEP-62** — her yere dokunmamışsın.
- **TALEP-63** — strategic-marketing skili bu kararları almaya yeterli mi? Oyunun içinde nerede ne zaman ne yazacak bunları ayarla. Oyunun anatomisi, arayüzü, görüntüsü, nasıl gelişecek.
- **TALEP-64** — her kelimeyi oku, tamamla
- **TALEP-65** — külliyat ne diyorsa onu yap.
- **TALEP-66** — hala ne bu planı okuyorsun, ne 250 dolarlık külliyatı, ne canlı raporun tepesini, ne onlarca planı.
- **TALEP-67** — 1- hala neden bana soruyorsun… oyunun dışına sıra ne ara geldi eğer oyunun dışına sıra geldiyse strategic-marketing skilli karar versin bana soruyorsun ben de strategic marketing skilline soruyorum.
- **TALEP-68** — şu an CryptoHighway.app'i kim yaptıysa onu tespit et, o güzel yapmış, o geliştirsin tüm siteyi.
- **TALEP-69** — envanter - equipment - forge - activityScreen - LFAScreen bağ kurabilmeli, authenticity is true power birbirleri arasında olmalı bu bağ ve oyuncuların da bağ kurabileceği gibi olmalı.
- **TALEP-70** — bende bekleyen bir şeyi NASIL yapacağımı da anlatır mısın… nerden bilicem
- **TALEP-71** — kuyruğun sıfırlanması bir süre hiç önemli bile değil / ilerle.
- **TALEP-72** — inceleme zaten geçmez ki 249 bugluyken, olması gerekeni yap.
- **TALEP-73** — bu fotoğraflarda bahsedilen tüm planlar ve işlevsel programlar skiller vs bunların hepsini tek tek planlayabilir misin… o planın içine girip baktığında yeni bir plan ya da dosyadan bahsediyorsa onun …
- **TALEP-74** — elimde 250'den fazla ss var içerik ss'leri, onları bizim oyuna göre authenticity edecek bize özgü dönüştürecek… sınırsız içerik gibi bir oyunun içeriklerini örnek alacağız
- **TALEP-75** — burada gacha rpg modelini örnek almayacağız… örnek alacağımız şey içeriğin derinliği — oyuncu para harcamadan oyunun içinde çok derin bir oyun alanında oyun oynayabiliyor. aynısı olmaz ama derinlikle…

---

## 6 · TALİMATLAR — 38 talimat · 951 hüküm

> Nereden sayıldı: `HUKUM-DEFTERI.md` (oyun + sunucu) · `~/.claude/plans/defter-hukumleri.jsonl`


### senin talimatların (HUKUM-DEFTERI)

- *oyun (iOS)* **2026-09-03 · motor sahipliği** — Reader: "tabiki burasi (kim ki o oturum sohbetin adi ne?)"
- *oyun (iOS)* **2026-09-03 · plana güven** — Reader: "I cant trust this plan, WHY?"
- *oyun (iOS)* **2026-08-31 · inceleme** — Reader: "Tamam IN REVIEW da kalsin."
- *oyun (iOS)* **2026-08-31 · tıklama sayımı (LFA)** — Reader: "4 defa tikladigim halde sadece 1 defa onegetsu atmisim gibi davraniyor"
- *oyun (iOS)* **2026-08-31 · sıralama** — Reader: "leaderboards çalışmıyor, insanlar gerçek rekabet haline giremiyor, saliselik
- *oyun (iOS)* **2026-08-31 · ritim** — Reader: "her bir basamakta TestFlight'a build atacaksın — düz build, submission değil"
- *oyun (iOS)* **2026-08-30 · öncelik (T9, sunucu defteri)** — Reader: "once ios a odaklan IOS ve Back end tamamlandiktan sonra Andriodi gelistiricez" ·
- *oyun (iOS)* **2026-08-14 · ara işler** — Reader: "bunu yazmadan önceki hâlini aktifleştir." → 5-buton navigatör + tembel kök +
- *oyun (iOS)* **2026-07-24 · $+5 tek dil** — Reader: "her şey, istisna yok" (FAZ-3 LFA combo → tam $+5 dili, 155eb50)
- *oyun (iOS)* **2026-05 · LFA tap zone** — İki revert: tap zone'a yeni gesture / tap-frekans animasyonu ASLA.
- *oyun (iOS)* **T27 (2026-09-11) — --no-verify KULLANDIM. YASAKTI VE YANLIŞTI.** — Ne oldu: Reader wifi'den ayrıldı, telefon ağdan çıktı. build 369
- *sunucu* **21.137 · ÖLÜ EKRAN SİLİNMEZ — DİRİLTİLİR (2026-09-15)** — Reader, birebir: "Ölü ekranları dirilt. Silmek şuan yasak."
- *sunucu* **T1 — kova devri** — HÜKÜM: "bende bekleyenleri sen yapabilirsin butun izinler verildi her sey elinin altinda"
- *sunucu* **T2 — THE STANDING dalgası** — HÜKÜM: "389 THE STANDING dalgasını başlat ve bende bekleyen tek seyi sen yapabilirsin."
- *sunucu* **T3 — daimî komut** — HÜKÜM: "Authenticity - MONEY IN" (bu oturumda 3 kez, önceki oturumlarda 5+)
- *sunucu* **T4 — sendekileri de sen yap** — HÜKÜM: "Bende olanları sen yapabilir misin?"
- *sunucu* **T5 — sorunun kendisi bir bulgudur** — HÜKÜM: "anlamadim apple mi red etmis biz mi red ettik"
- *sunucu* **T6 — sıradaki iş** — HÜKÜM: (AskUserQuestion) "Apple'a yazan üç komutu kim koşsun?" → "İzin ver, sen koş"
- *sunucu* **T7 — izinleri açma niyeti** — HÜKÜM: "izinleri vermek istiyorum nasil verecegim"
- *sunucu* **T8 — motor kurulumu** — HÜKÜM: "Oku ve kur: ~/.claude/MOTOR-SABLONU.md"
- *sunucu* **T9 — ÖNCELİK: iOS + BACKEND · Android SONRA** — HÜKÜM: "Tamam sen once ios a odaklan IOS ve Back end tamamlandiktan
- *sunucu* **T10 — 🥇 ZORLUK BİR ENGEL DEĞİL, BEKÇİDİR (2026-08-30)** — HÜKÜM — birebir, parafraz YASAK:
- *sunucu* **T11 — 🌅 PENCERE BİR KEZ AÇILIR: İLK EYLEM GÜNÜN TEMPOSUDUR (2026-08-31)** — HÜKÜM — birebir, parafraz YASAK:
- *sunucu* **T12 — SORULAR DA OYUNCU DİLİYLE (2026-09-04)** — Reader: "ne sordugunu anlamadim bana anlatirken kod bilene degil oyun bilene
- *sunucu* **T13 — ÖLÇÜMÜ BEN YAPARIM, READER'A KONTROL LİSTESİ VERİLMEZ (2026-09-04)** — Reader: "bunlara neden ben bakicam her sey elinin altinda bunlari konustuk sen
- *sunucu* **T14 — continue-nifty-pnueli.md DOKUNULMAZ; planlar KARIŞTIRILMAZ (2026-09-04)** — Reader: "hayir planlari karistirma continue-nifty-pnueli.md buna dokunma"
- *sunucu* **T15 — 7.20 kararı devredildi (2026-09-04 · anatomi)** — Reader: "Sen yapabilirsin."
- *sunucu* **T16 — iOS KODU İNİNCE TESTFLIGHT BUILD'İ ATILIR, BEKLETİLMEZ (2026-09-04)** — ⚠ T21 (2026-09-08) BU HÜKMÜ DEĞİŞTİRDİ. TestFlight yarısı artık
- *sunucu* **T17 — "BEN UYURKEN HİÇ DURMADAN İLERLEMEYE ÇALIŞ" (2026-09-07)** — Reader'ın kendi cümleleri (parafraz yok):
- *sunucu* **T18 — MEKANİĞİN ADI QUANTUM REFORGE (2026-09-07)** — "Onun ismi Quantum Reforge"
- *sunucu* **T19 — T14 KİLİDİ AÇILDI: onaylı plan artık İŞ KAYNAĞI (2026-09-07)** — "Aç — iş kaynağı olsun"
- *sunucu* **T20 — PROD YAZIMI: PARK ET, SIRADAKİNE GEÇ (2026-09-07)** — "Park et, sıradakine geç"
- *sunucu* **T21 — TESTFLIGHT SPAM'İ BİTER; TELEFON DEVAM EDER (2026-09-08)** — Reader'ın kendi cümlesi (parafraz yok):
- *sunucu* **T22 — TABAN ALINDI; PARK KUYRUĞU AÇILIR (2026-09-10)** — Reader'ın kendi cümleleri (parafraz yok), aynı akşam, üç mesaj:
- *sunucu* **T23 — "HER ŞEYİ ONAYLADIM": YAYIN · YOL · ÜÇ "YAZ" · OMURGA İNİŞİ (2026-09-11 00:50)** — Reader'ın kendi cümlesi (parafraz yok):
- *sunucu* **T24 — TEK TEK: BİRİ BİTMEDEN ÖTEKİNE BAŞLANMAZ (2026-09-11 01:15)** — Reader'ın kendi cümlesi (parafraz yok):
- *sunucu* **T25 — "HER ŞEYE İZİN VERİYORUM · PARKLARI DA İMPLEMENT ET" (2026-09-11 10:17)** — Reader'ın kendi cümlesi (parafraz yok):
- *sunucu* **T26 — UYDURULMUŞ KISIT İMHA: "OYNAMANA ENGEL OLMAMA" DİYE BİR ŞEY YOK (2026-09-11 18:30)** — HÜKÜM: "oynamama engel olmama cabani yok et boyle bir sey yok kim uydurdu bir daha gormiyim"

### hüküm defteri — 951 kayıt (en yeni altta)


**?.x**

- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-07 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-08 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-09 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-10 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 
- `?` 2026-09-11 — 

**17.x**

- `17.4` 2026-09-11 — Takılmanın adresi sözlük kapısında SESSİZCE düşüyordu
- `17.5` 2026-09-11 — hitchMsPerSec bir TAKILMA değil KADANS AÇIĞI ölçüyordu

**21.x**

- `21.7` 2026-09-11 — İçerik DOĞRU olabilir ve yine ULAŞILMAZ olabilir
- `21.13` 2026-09-12 — Sunucu GÖNDERİYOR, ekran ÇÖZMÜYOR — üçüncü boşluk sınıfı
- `21.14` 2026-09-12 — Yazılmış bir nöbet, KEŞFEDİLMİYORSA yazılmamıştır
- `21.15` 2026-09-12 — Başlık KOYULDU ≠ başlık GÖRÜNDÜ
- `21.16` 2026-09-12 — Altın kararı DOSYADA değil SÖZLÜKTE verilir
- `21.17` 2026-09-12 — Yeşil kalan mutasyon HAKLI olabilir — üçüncü sebep: İDDİA YANLIŞ
- `21.18` 2026-09-12 — Kapalı küme üyeliği bir İZİN modeli DEĞİLDİR
- `21.19` 2026-09-12 — İKİ EKSEN AYNI ŞEY DEĞİLDİR — kod öneki bir TİP değildir
- `21.20` 2026-09-12 — AYNI AYRIŞTIRICI KUSURU ÜÇÜNCÜ KEZ — çözüm YORUM değil TEK SÖKÜCÜ
- `21.21` 2026-09-12 — SIFIR MESAFE BİR EKSİKLİK DEĞİL BİR HÜKÜM OLABİLİR
- `21.22` 2026-09-12 — ÖLÇÜM KOŞTU VE CEVABI 'YETERİ KADAR OYUNCU YOK' OLDU
- `21.23` 2026-09-12 — ŞART OKUNABİLİR OLABİLİR VE YİNE DE ULAŞILMAZ OLABİLİR
- `21.24` 2026-09-12 — KAVŞAK GEÇİDİ TAHMİN ETMEZ — BİLEN TARAF SÖYLER
- `21.25` 2026-09-12 — ZORLUK SATILAMAZ — PARALI HAT ROZET ALMAZ
- `21.26` 2026-09-12 — MUTASYON SINAVININ ÜÇÜNCÜ HÂLİ VARDIR: KOŞMADI
- `21.27` 2026-09-12 — GÖSTERİLEN SAYI SAKLANMAZSA İDDİA DEĞİL SÖZDÜR
- `21.28` 2026-09-12 — MUTASYON SINAVININ DÖRDÜNCÜ HÂLİ: HİÇ UYGULANMADI
- `21.30` 2026-09-12 — ARACIN HİPOTEZİ BİR CÜMLEDİR, HÜKÜM DEĞİL
- `21.31` 2026-09-12 — DİLİM İLE BÜTÜN AYNI CÜMLEYE SIĞMAZ
- `21.33` 2026-09-12 — TOPLAM KAYIT SAYISINI TAKİP EDER, GERÇEĞİ DEĞİL
- `21.36` 2026-09-12 — YAZAN DEFTER OKUNAMIYORSA HENÜZ YOKTUR
- `21.39` 2026-09-12 — İKİZ BEYANI YAPILMAMIŞSA İKİZ VARDIR
- `21.41` 2026-09-12 — ELLE YAZILAN AD HARİTASI BİR ENVANTER DEĞİLDİR
- `21.44` 2026-09-12 — YANLIŞ YERE BAKAN NÖBET, SESSİZ KALAN NÖBETTİR
- `21.46` 2026-09-12 — GÖRMEDEN YAZILAN EKRAN KENDİ KUSURUNU GÖREMEZ
- `21.47` 2026-09-12 — KENDİ KOLAYLIK KISAYOLUN NÖBETİ KÖR EDEBİLİR
- `21.50` 2026-09-12 — NÖBET YASAYI ÖLÇER, EKRANI DEĞİL
- `21.52` 2026-09-12 — SABİT SAYI TAŞIYAN CÜMLE KOŞULU DEĞİŞİNCE YALAN OLUR
- `21.54` 2026-09-12 — VAR OLMAK KOŞMAK DEĞİLDİR
- `21.55` 2026-09-12 — KAYDIRILAMAYAN EKRANDA SIĞMAYAN HER ŞEY YOKTUR
- `21.58` 2026-09-12 — ARACIN TEK SATIRI HÜKÜM DEĞİLDİR
- `21.60` 2026-09-12 — ÜST KARE YARIM KANITTIR
- `21.63` 2026-09-12 — ÖDÜLDE HARİÇ TUTULAN, GÖSTERİMDE DE HARİÇTİR
- `21.64` 2026-09-12 — SAYIMDAN SEÇİLEN SLOT EŞZAMANLILIKTA HAK YER
- `21.66` 2026-09-12 — SABİT BİR İLERLEME SAYISI, SAYI OLMAMASINDAN KÖTÜDÜR
- `21.67` 2026-09-12 — ÇEKİRDEK DOĞRUYU BİLİYORSA YÜZEY ONU YOK SAYAMAZ
- `21.70` 2026-09-12 — TOHUM YALNIZ DOĞURMAZ, YAZDIĞINI DOĞRU TUTAR
- `21.71` 2026-09-12 — BİLİNMEYEN ROTA SESSİZ KALAMAZ
- `21.73` 2026-09-13 — ONAY ARACIN TAMAMINA DEĞİL İŞE VERİLİR
- `21.75` 2026-09-13 — VAR OLAN KISIT ÇALIŞAN KISIT DEĞİLDİR
- `21.76` 2026-09-13 — BUILD ÇÖPLÜĞÜ DEPONUN İÇİNDE DURAMAZ
- `21.79` 2026-09-13 — HIZ ARACIN ÖLÇÜSÜ, ÜRETİM OYUNCUNUN ÖLÇÜSÜ
- `21.80` 2026-09-13 — BAYAT SAYAÇ SIFIRLANANA KADAR GÖSTERİLMEZ
- `21.82` 2026-09-13 — SIFIRLANAN SAYAÇ KALICI HÂL BELİRLEYEMEZ
- `21.83` 2026-09-13 — NÖBETİN ÇAPASI TAKMA ADI GÖRMÜYORSA NÖBET KÖRDÜR
- `21.84` 2026-09-13 — DERLEMEYEN ARAÇ KANIT ÜRETEMEZ
- `21.85` 2026-09-13 — PARA OKUMASI SAYFA SINIRINA BAĞLANAMAZ
- `21.86` 2026-09-13 — KIRPILAN SAYI, KISALTILAN SAYIDAN KÖTÜDÜR
- `21.87` 2026-09-13 — AÇILIŞ HİZASI AYRI BİR KARARDIR
- `21.88` 2026-09-13 — TEK ATIŞ HESAP, GEÇ GELEN VERİYİ KAYBEDER
- `21.90` 2026-09-13 — PARÇALARDAN BİRİ HESAPLANIR, ÖTEKİ KALANDIR
- `21.91` 2026-09-13 — SAYFALI UCUN İMLECİ ATILAMAZ
- `21.92` 2026-09-13 — İKİ FARKLI BİRİM BİR ORANIN İKİ YANINA KONAMAZ
- `21.93` 2026-09-13 — KAPI VARDIR AMA KAPSAMI VARLIĞINDAN AYRIDIR
- `21.94` 2026-09-13 — YAZILI KURAL, UYGULANAN KURAL DEĞİLDİR
- `21.95` 2026-09-13 — ÜST KARE, ALT KESİMİN KANITI DEĞİLDİR
- `21.96` 2026-09-13 — PARA İSTENEN YERDE VAAT KAPALI DURAMAZ
- `21.97` 2026-09-13 — CÜMLE PARÇA PARÇA BİRLEŞTİRİLMEZ
- `21.99` 2026-09-13 — YENİ KAPI YAZMADAN ÖNCE VAR OLANI ARA
- `21.101` 2026-09-14 — LİSTE UZUNLUĞU BİR ÖLÇÜ DEĞİL, ŞEKİL KAPSAMI ÖLÇÜDÜR
- `21.102` 2026-09-14 — ARACIN KENDİ KÖRLÜK KONTROLÜ DE SAHTE ALARM VEREBİLİR
- `21.104` 2026-09-14 — BİR SÖZ, TUTULMADIĞI DURUMDA DA SINANMALIDIR
- `21.105` 2026-09-14 — KANITSIZ NÖBET ENVANTERİ — yeşilin yarısı ölçüm değil
- `21.108` 2026-09-14 — MUTASYON, YASANIN OKUDUĞU GİRDİYİ VURMALI
- `21.109` 2026-09-14 — BULGU ÜRETMEYEN SINAV DA BİR ÖLÇÜMDÜR
- `21.110` 2026-09-14 — MUTLAK BİR YASAK FAIL-OPEN OLAMAZ
- `21.111` 2026-09-14 — YOKLUK SIFIR GİBİ GÖRÜNEMEZ
- `21.112` 2026-09-14 — KOŞMAYAN NÖBET, NÖBET DEĞİLDİR
- `21.113` 2026-09-14 — HUKUK DİPNOTU ÜRÜN TİPİNE BAĞLIDIR
- `21.114` 2026-09-14 — ÖLÇÜLÜP BULGU ÇIKMAYAN YER DE KAYDA GEÇER
- `21.115` 2026-09-14 — MUAFİYET BAŞKA BİR MADDENİN ADINA GENİŞLETİLEMEZ
- `21.117` 2026-09-14 — EFEKTTEN ÖNCE DÜĞMESİ GELİR
- `21.118` 2026-09-14 — PARK EDİLEN ÖLÇÜM KENDİLİĞİNDEN YAPILMAZ
- `21.119` 2026-09-14 — TAHMİN EDİLEN İYİLEŞME ÖLÇÜLENE KADAR TAHMİNDİR
- `21.120` 2026-09-14 — ÖLÇÜM ALANI BİLİNENİ DÖNDÜRÜYORSA ÖLÇMÜYORDUR
- `21.121` 2026-09-14 — BOŞ KOVA İKİ ŞEY DEMEK OLABİLİR — AYIRMADAN HÜKÜM YOK
- `21.122` 2026-09-14 — BİR API'NİN YOKLUĞU, O DAVRANIŞIN YOKLUĞU DEĞİLDİR
- `21.123` 2026-09-14 — KODDA OLMAK EKRANDA OLMAK DEĞİLDİR
- `21.124` 2026-09-14 — ÖLÜ YÜZEY DİRİLTİLİRKEN MUAFİYETLER DE DÜŞER
- `21.125` 2026-09-14 — SAHTE VERİ MAKETİ DİRİLTİLMEZ
- `21.126` 2026-09-15 — ÖLÇÜMDEN ÖNCE YÖNTEM SÖZLEŞMESİ YAZILIR
- `21.128` 2026-09-15 — MANDALLI YEŞİL 'SIFIR' DEMEZ — ARAÇ BUNU SÖYLEMEK ZORUNDA
- `21.130` 2026-09-15 — VAKUM SINAVI GERÇEK KUSURA ÇAKILIR, UYDURMA ÖRNEĞE DEĞİL
- `21.131` 2026-09-15 — GÖZLENEMEYEN MUTASYON KANIT DEĞİLDİR — ÖRNEĞİ MUTASYON KENDİ ENJEKTE EDER
- `21.132` 2026-09-15 — DÜŞÜŞ ÜÇ YOLDAN BİRİYLE KONUŞUR — YOKSA BAŞARISIZLIK BAŞARI GİBİ GÖRÜNÜR
- `21.133` 2026-09-15 — BORÇ ÖDENDİĞİ TURDA MANDAL SIKILIR
- `21.134` 2026-09-15 — EKRANIN SUNDUĞU HER SEÇENEK SUNUCUDA KARŞILIĞI OLAN BİR SEÇENEKTİR
- `21.136` 2026-09-15 — NÖBET SAYISI KUSUR SAYISI DEĞİLDİR — ARACIN KAPSAMI ÇIKTISINDA YAZAR
- `21.137` 2026-09-15 — ÖLÜ EKRAN SİLİNMEZ — DİRİLTİLİR
- `21.139` 2026-09-15 — DİRİLTİLECEK EKRANIN ÖNCE BORÇLARI ÖDENİR — VE BAZI EKRANLAR DİRİLTİLEMEZ
- `21.140` 2026-09-15 — VAKUM ÇIPASI AĞACIN DIŞINDA DURUR — TEMİZLİK SINAVI ÖLDÜRMEZ
- `21.142` 2026-09-15 — DİRİLTMEDEN ÖNCE İKİNCİ SORU: BU İŞİ BAŞKA KİM YAPIYOR?
- `21.143` 2026-09-15 — AYIRT ETMEYEN ALET SÜSTÜR — ÖLÇÜM ALETİ DE REDDEDEBİLİR
- `21.144` 2026-09-15 — YANLIŞ BİRİMDE ÖLÇEN KAPI, OLMAYAN KAPIDIR
- `21.145` 2026-09-15 — KARE HAKEMDİR, GEREKÇE DEĞİL
- `21.146` 2026-09-15 — BOŞ DURUM ELLE YAZILMAZ — REÇETE ÇAĞRILIR
- `21.147` 2026-09-15 — METİN NÖBETİ YAZILANI ÖLÇER, KARE GÖRÜNENİ — İKİSİ AYRI KATMANDIR
- `21.148` 2026-09-15 — NÖBETİN KENDİ AYRIŞTIRICISI DİLİN İKİ ANLAMINI KARIŞTIRABİLİR
- `21.149` 2026-09-15 — ÖLÇÜM YANLIŞ İDDİADAN KORUDUĞU GİBİ YANLIŞ DÜZELTMEDEN DE KORUR
- `21.150` 2026-09-15 — ADLANDIRAMADIĞINI GÖSTERME — AMA UYDURMA DA
- `21.152` 2026-09-13 — ÖLÇÜLMEYEN ARALIK 'SIĞAR' SAYILMAZ — EŞİK ÖLÇÜLMÜŞ SINIRA ÇEKİLİR
- `21.153` 2026-09-13 — AYRIŞMA İDDİASINDAN ÖNCE: İKİSİ AYNI KAYDI MI OKUYOR?
- `21.154` 2026-09-13 — AUTHENTICITY'NİN İKİNCİ YARISI DENEYİMDİR — VERİ DOĞRU AMA EKRAN KOPUK OLABİLİR
- `21.155` 2026-09-13 — SIĞMAYAN SATIRDA NE DÜŞECEĞİ BİR KARARDIR — DÜZEN MOTORUNA BIRAKILMAZ
- `21.156` 2026-09-13 — BİR KUSURU DÜZELTİRKEN BAŞKA BİR SİNYALİ ÖLDÜRMEK DE KUSURDUR
- `21.157` 2026-09-13 — AYNI YÜZEY ÜÇ KEZ YAMANDIYSA YAMALANAN ŞEY BELİRTİDİR
- `21.158` 2026-09-13 — BİR YASA GEVŞETİLECEKSE MUAFİYET TİPE BAĞLANIR VE MUTASYONLA SINANIR
- `21.159` 2026-09-13 — KANONUN AÇIKLADIĞI RENK KANON DIŞI SAYILMAZ — AMA 'AÇIKLAYABİLİR' İLE 'AÇIKLIYOR' AYRI ŞEYDİR
- `21.160` 2026-09-13 — KANON DIŞI ÇIKAN HER RENK SÜRÜKLENME DEĞİLDİR — TABLO EKSİK OLABİLİR
- `21.162` 2026-09-13 — ÇALIŞMAYAN ALET YAYINLANMAZ — VE NEDEN ÇALIŞMADIĞI YAZILIR
- `21.163` 2026-09-13 — ENGELİ YANLIŞ ADLANDIRMAK, İŞİ YANLIŞ KİŞİYE PARK ETMEKTİR
- `21.164` 2026-09-14 — KENDİ YAZDIĞIM 'SIRADAKİ ADIM' DA BİR HİPOTEZDİR — KODA SORULMADAN KOŞULMAZ
- `21.165` 2026-09-14 — İSİMSİZ KOVA ADRES DEĞİL ALARMDIR
- `21.166` 2026-09-14 — İKİZ KURALI BİR HİPOTEZDİR, BİR SONUÇ DEĞİL
- `21.168` 2026-09-14 — BİR ÖLÇÜM ARACI KENDİ ÇÖZÜNÜRLÜĞÜNDEN İNCE BİR AYRIMI RAPOR EDEMEZ
- `21.169` 2026-09-14 — AYIRT ETMEYEN BİR TAVAN GİZLİCE GEVŞETİLMEZ — SINIRI ÇIKTIYA YAZILIR
- `21.170` 2026-09-14 — BİR BULGU 'SÜRÜKLENME' SAYILMADAN ÖNCE KAYNAĞI SONUNA KADAR İZLENİR
- `21.172` 2026-09-14 — NADİRLİK SÜRÜKLENME DEĞİLDİR — KÜÇÜK KAP KÜÇÜK YARIÇAP İSTER
- `21.173` 2026-09-14 — AYIRICI REGEX'İN KENDİSİ ÖLÇÜLÜR — İÇ PARANTEZ ERKEN KAPATIR
- `21.174` 2026-09-14 — BİR HÜKÜM, ARACIN İÇİNE KOD OLARAK GİRMEDİKÇE YALNIZ BİR ANIDIR
- `21.175` 2026-09-14 — AYNI SINIF HATA BAŞKA PARANTEZDE TEKRAR DOĞAR — HER KAPATICIYI AYRI SINA
- `21.176` 2026-09-14 — ÖLÇMEK YAPMAK DEĞİLDİR — ALET BİR NOKTADAN SONRA ERTELEMEYE DÖNÜŞÜR
- `21.177` 2026-09-14 — BİR ARAÇ KENDİ TANIMIYLA ÇELİŞEMEZ — 'GÖLGE' HEM GÖLGE HEM YABANCI OLAMAZ
- `21.178` 2026-09-14 — GENİŞ BİR SÜPÜRGE TEK KAREYLE DOĞRULANMAZ — ÖRNEKLEM SÜPÜRGENİN GENİŞLİĞİNE ORANTILIDIR
- `21.179` 2026-09-14 — AYNI ROL İKİ DİLDE KONUŞAMAZ — AMA ÖNCE HANGİ DİLDE OLDUĞU ÖLÇÜLÜR
- `21.180` 2026-09-14 — BİR ÖLÇEK SAYI DEĞİL KÜMEDİR — MANDAL ÜYELİĞİ DE SAYMALI
- `21.181` 2026-09-14 — ALFABEYİ KÜÇÜLTMEK YETMEZ — HARFLER ROLE KARŞILIK GELMELİ
- `21.182` 2026-09-14 — SESSİZ SİLME — BİR SÜPÜRGE YALNIZ DEĞİŞTİRDİĞİNİ DEĞİL, YUTTUĞUNU DA SAYMALI
- `21.183` 2026-09-14 — BÜYÜK HARF BİR API SEÇİMİDİR — .uppercased() TÜRKÇE'Yİ BOZAR
- `21.184` 2026-09-14 — VAKUM EŞİĞİ SIFIR OLAMAZ — DARALMIŞ BİR TARAMA DA TEMİZ GÖRÜNÜR
- `21.185` 2026-09-14 — BİR GÖRSEL DE BİR CÜMLEDİR — YABANCI STİL, YABANCI RENK TAŞIR
- `21.186` 2026-09-14 — "ÖLÇÜLEMEZ" BİR SONUÇ DEĞİL, BİR ARAÇ EKSİKLİĞİ BEYANIDIR
- `21.187` 2026-09-14 — BİR KAREYE BAKIP 'YABANCI' DEMEK, O RENGİN NEREDE YAŞADIĞINI ÖLÇMEDEN VERİLMİŞ HÜKÜMDÜR
- `21.188` 2026-09-14 — BİR ÖLÇEK BİR MÜHRÜN ÜSTÜNDEN GEÇEMEZ — VE AYNI ÖLÇÜ İKİ AYRI EKSENİ SAYAMAZ
- `21.189` 2026-09-14 — BİR HÜKÜM UYGULANDIĞI YÜZEYDE KALIR — YASAYA DÖNÜŞMESİ İÇİN NÖBET İSTER
- `21.190` 2026-09-14 — ALT-DİZE BİR SINIR DEĞİLDİR — X not in metin BİR NÖBET KURAMAZ
- `21.191` 2026-09-14 — BİR KAPI ARADIĞI LİSTEYİ KANONDAN ALIYORSA, KANON DIŞINI GÖREMEZ
- `21.192` 2026-09-14 — ÖLÜ KOD ZARARSIZ DEĞİLDİR — SESSİZCE EN KÖTÜ ANI SEÇER
- `21.193` 2026-09-14 — HİJYEN ZEMİNDİR, İŞ DEĞİLDİR — ALFABE KÜÇÜLTMEK ÜRETİM SAYILMAZ
- `21.194` 2026-09-14 — AYNI OLGU İKİ TABLODA YAŞIYORSA, İKİ EKRAN İKİ FARKLI CEVAP VERİR
- `21.195` 2026-09-14 — ZAMANIN DA BİR ALFABESİ VARDIR — 46 SÜRE + 69 GECİKME, 6 TOKEN'A KARŞI
- `21.196` 2026-09-14 — ÜSLUPSUZ BUTON APPLE'IN SESİYLE KONUŞUR — 483 BUTONUN 171'İ
- `21.197` 2026-09-14 — OYUNUN KENDİ ANI SESSİZSE, EKRAN BİR FORMDUR
- `21.198` 2026-09-14 — HATA RENGİ BİR KADEME RENGİ OLAMAZ — EN NADİR EŞYA, 'BİR ŞEY BOZUK' DİYE ÇİZİLİYORDU
- `21.199` 2026-09-14 — KADEME KAPTA YAŞAR — RENK KAPTAN TAŞARSA KART BİR ALARMA DÖNÜŞÜR
- `21.200` 2026-09-14 — BUTONUN GÖRÜNÜŞ MERDİVENİ — İKİ DOLU KAPSÜL, İKİ BİRİNCİL DEMEKTİR
- `21.201` 2026-09-14 — PARAMETRESİNİ KISMEN DİNLEYEN BİLEŞEN MELEZ ÜRETİR
- `21.202` 2026-09-14 — YUVALANMA YARIÇAPLA SÖYLENİR — KAP r=12, KABIN İÇİ r=8
- `21.203` 2026-09-15 — DÜZELTMEYİ GÖRMEYEN ARAÇ, KUSURU GÖRMEYEN ARAÇLA AYNI KÖRDÜR
- `21.204` 2026-09-15 — YANLIŞ ALARM, NÖBETİ ÖĞRENİLMİŞ GÜRÜLTÜYE ÇEVİRİR
- `21.205` 2026-09-15 — ADIN VARLIĞINI ALT-DİZEYLE SINAMAK, ADI HİÇ SINAMAMAKTIR
- `21.206` 2026-09-15 — ENVANTER İLE LOADOUT ARASINDAKİ FARK: SONUCU SÖYLEMEK
- `21.207` 2026-09-15 — SIFIR BİR TAŞIMA DEĞİL, TAŞIMAMANIN ADIDIR — ve bunu ancak KARE gösterir
- `21.208` 2026-09-15 — BİR KANONU KİMSE BENİMSEMİYORSA, KANON YANLIŞTIR
- `21.209` 2026-09-15 — PROMPT BİR LİSTE DEĞİL AÇIDIR — TEK YÜZEYİ DÜZELTMEK İHLALDİR
- `21.212` 2026-09-15 — ARACIN KÖRLÜĞÜ YANLIŞ ADRES ÜRETİYORSA ARTIK ŞÜPHECİLİK DEĞİL YANLIŞ TANIKLIKTIR
- `21.213` 2026-09-15 — İKİ DERECE HUE FARKI ÜÇ RENK DEĞİL, BİR YÖN YANLIŞIDIR
- `21.214` 2026-09-15 — TEMİZLİK BETİĞİ MÜHRÜ BİLMEZ — MÜHRÜ NÖBET BİLİR
- `21.215` 2026-09-15 — KAYAN NAVİGATÖR BİR MEKANİZMA EKLEMEK DEĞİL, BİR ÇİVİYİ SÖKMEKTİR
- `21.216` 2026-09-15 — MANDAL YÜKSELİRKEN ÖLÇÜLEN SAYI DA ARTTIYSA SORU 'NE BOZULDU' DEĞİL 'NEYE İLK KEZ BAKILDI'DIR
- `21.217` 2026-09-15 — SÖZLEŞME BİR YORUMDA YAŞIYORSA, YENİ GELEN ONU BİLMEZ
- `21.218` 2026-09-15 — KAREYE BAKIP 'HEPSİ BOZUK' DEMEK BİR GÖZLEM DEĞİL HİPOTEZDİR
- `21.219` 2026-09-15 — BİR SAYIYA ADINI VERMEK, ONU GÖREN NÖBETLERİ DE AÇAR
- `21.220` 2026-09-15 — TOKEN YALNIZ SÜRE DEĞİL ANLAM TAŞIR — YAKIN SAYI DOĞRU AD DEMEK DEĞİLDİR
- `21.221` 2026-09-15 — BİR BORÇ SAYISI, SINIFLANDIRILMADAN 'YAPILACAK İŞ' DEĞİLDİR
- `21.222` 2026-09-15 — KANONU KOPYALAYAN KOD, KANONU ÇAĞIRMIYORSA KANONDAN YARARLANAMAZ
- `21.223` 2026-09-15 — BİR PLANIN 'YAPILMADI' DEDİĞİ İŞ YAPILMIŞ OLABİLİR — PLAN OKUNMADAN İŞ SEÇİLMEZ, AMA PLAN DA ÖLÇÜLMEDEN OKUNMAZ
- `21.224` 2026-09-15 — ÇÜRÜYEN HİPOTEZ DE BİR ÜRÜNDÜR — TUTAN BİR DİSİPLİN, ÇİVİLENMEDEN TUTMAYA DEVAM ETMEZ
- `21.225` 2026-09-15 — SINIFLANDIRICININ 'DİĞER' KOVASI, ARACIN KÖR NOKTASININ SAKLANDIĞI YERDİR
- `21.226` 2026-09-15 — BİR NAVİGASYON DEĞİŞİKLİĞİ, ÖLÇÜM ALETİNİN ROTA TABLOSUNU DA BAYATLATIR
- `21.227` 2026-09-15 — BİR EKRAN SEKME OLMAKTAN ÇIKTIĞINDA, ONA GİDEN HER YOL O TURDA OKUNUR
- `21.228` 2026-09-15 — BİR YORUM TERS YÖNDE DE BAYATLAR — VE DÖRT YERDE YAZILI BİR KURAL BEŞİNCİDE UYGULANMAMIŞ OLABİLİR
- `21.229` 2026-09-15 — GÜVENLİ NO-OP, KARŞILIKSIZ ŞABLONU GİZLEYEN YERDİR — AYNA KAPISIZ BIRAKILMAZ
- `21.230` 2026-09-15 — VIP'İN KENARI KARTIN, KANONUNKİ MARKANIN — REFERANS SAYFA KANONU HİÇ ÇAĞIRMIYOR
- `21.231` 2026-09-15 — VIP'İN DİLİ MANDALA ÇEVRİLDİ — KİMLİĞİ ELİNDE OLAN KAP ONU VERMEK ZORUNDA
- `21.232` 2026-09-15 — VIP'İN İKİ YARISI AYNI BORCU TAŞIMIYOR — KENAR EKSİKTİ, DOLGU DEĞİL
- `21.233` 2026-09-15 — GEOMETRİ ALFABE DEĞİL HİZADIR — SAYFA KENARI 16pt, ALTI SAYFA YERİNDEN OYNUYORDU
- `21.234` 2026-09-15 — TUŞLAR — NÖBETİN ÜÇ KÖRLÜĞÜ DÖRT GERÇEK KUSURU SAKLIYORDU; 19 → 7
- `21.235` 2026-09-15 — SESSİZ ≠ GÖRÜNMEZ — OKUNABİLİRLİK TEORİDEN DEĞİL GERÇEK KAREDEN ÖLÇÜLÜR
- `21.236` 2026-09-15 — "SIMULATED" DAMGASI TEMİZ ÖLÇÜLEMEDİ — KİRLİ SAYIYLA UYUM ÖĞESİ DEĞİŞTİRİLMEZ
- `21.237` 2026-09-15 — AÇIKÇA İŞARETLİ OLMAK OKUNABİLİR OLMAKTIR — BİLDİRİMİN ÜÇ TAŞIYICISI DA EŞİĞİN ALTINDAYDI
- `21.238` 2026-09-15 — ADLANDIRILMAMIŞ OLAN DENETLENEMEZ — 24 İSİM, 22 GİZLİ ERİŞİLEBİLİRLİK İHLALİ AÇIĞA ÇIKARDI
- `21.239` 2026-09-15 — NÖBETİN YEŞİLİ KAPSAMI KADARDIR — ANİMASYONLARIN %59'U 'HAREKETİ AZALT'I YOK SAYIYORDU
- `21.240` 2026-09-15 — BİR NÖBET NE ÖLÇTÜĞÜNÜ SÖYLEMEDEN 'TEMİZ' DİYEMEZ — SAYISIZ YEŞİL MANDALA BAĞLANDI
- `21.241` 2026-09-15 — GÖMÜLÜ YÜZEY KENDİ KAYDIRMA KABINI KURMAZ — READER'IN BULDUĞU İÇ İÇE KAYDIRMA
- `21.242` 2026-09-15 — BİR KUSUR BULUNDUĞUNDA SINIFI TARANIR — SİNYAL'İN İÇ İÇE KABININ DÖRT NÜSHASI DAHA
- `21.243` 2026-09-15 — KASMA ÖLÇÜLDÜ — BACKEND AKLANDI (%2), ADRES TERMINAL, SON YEŞİL GÜN 1 EYLÜL
- `21.244` 2026-09-15 — PUSH KAPISI HAKLI — AMA SEBEP KOD DEĞİL MAKİNE: XCODE LİSANS ONAYI DÜŞMÜŞ
- `21.245` 2026-09-15 — AYNI CİHAZIN İKİ ADI VAR — BETİK METİN TABLOSUNDA YANLIŞ ADI ARIYORDU
- `21.246` 2026-09-15 — 931 HÜKÜM VE 43 KURUCU TUR SÜRÜM DIŞINDAYDI — BİLGİ DAĞINIK DEĞİL, KORUMASIZDI
- `21.247` 2026-09-15 — VAKUM'UN 11. YÜZÜ — ARACIN DOSYASI VAR, KENDİSİ 'BEN YOKUM' DİYOR
- `21.248` 2026-09-15 — DÖRT AYRI ARIZA TEK KÖK NEDENDİ — İSİM ÇÖZÜMLEME KATMANI SÜREÇLERE KAPALI
- `21.249` 2026-09-15 — AYNA KAYNAK DEĞİLDİR — YEDEK TEK YÖNLÜ VE VAKUM KAPILI OLMAK ZORUNDA
- `21.250` 2026-09-15 — ARAÇ YOKLUĞU KONUNUN KUSURU GİBİ RAPORLANAMAZ — 21.244'ÜN ALET BORCU KAPANDI
- `21.251` 2026-09-15 — OKUNURLUK NÖBETİNİN KAPSAMI 3'TÜ, KONU 638 — ÖNCE KAPSAM ÖLÇÜLDÜ
- `21.252` 2026-09-15 — HER SAYI SINIFLANDIRILANA KADAR YANLIŞTI — 1548'DEN 312'YE ALTI DÜZELTME
- `21.253` 2026-09-15 — OKUNMAYAN ETİKET HİÇBİR DURUMU ADLANDIRMAZ — HAYALET NESNE, OKUNUR AD
- `21.254` 2026-09-15 — 250 İHLAL 250 KARAR DEĞİL — ADLANDIRILMAMIŞ TEK BİR KADEME, 250 KEZ
- `21.255` 2026-09-15 — KADEME ADLANDIRILDI VE MANDALLANDI — AD TEK BAŞINA HİÇBİR ŞEY DEĞİŞTİRMEZ
- `21.256` 2026-09-15 — VAKUM'UN 19. YÜZÜ — BORU HATTI ÇIKIŞ KODUNU YUTAR, VE TUZAK ÇAĞRIDAYDI
- `21.257` 2026-09-15 — 21.248'İN TAHMİNİ DOĞRULANDI — TEK KÖK NEDEN, TEK ÇARE, ZİNCİR AÇILDI
- `21.258` 2026-09-15 — BAYAT .app KURULDU — BORU ÇIKIŞ KODUNU YUTTU, VARLIK TAZELİK SANILDI
- `21.259` 2026-09-15 — XCODE 27 TEK DEV ZİNCİRDE VAZGEÇTİ — HATA KAYDI, KOD DEĞİL YÜK OLDUĞUNU KANITLADI
- `21.260` 2026-09-15 — KENDİ KAPIM YANLIŞ ALARM VERDİ — MUTASYONUM HAYAL ETTİĞİMİ SINADI, GERÇEĞİ DEĞİL
- `21.261` 2026-09-15 — ZİNCİR KAPANDI — İKİ DEPO GÖNDERİLDİ, TELEFON KAYITLI KODU TAŞIYOR, 947 HÜKÜM MAKİNE DIŞINDA
- `21.262` 2026-09-15 — İNCELEME GEÇTİ, OYUNU READER YAYINA ÇIKARDI — ÜÇ KAYNAĞIN ÇELİŞKİSİNİ DÖRDÜNCÜSÜ, ZAMAN ÇÖZDÜ
- `21.263` 2026-09-15 — OYUN MAĞAZADAYDI — BEN EN YAVAŞ KAPIDAN SORMUŞTUM
- `21.264` 2026-09-15 — READER: 'YARIM BIRAKMA İLERLET' · '700 DOLAR HARCADIM, PİKSEL PİKSEL FAYDALANMAK İSTİYORUM' · 'HER ŞEYİN TAM LİSTESİ'

---

## 7 · KURALLAR — 24 yasak · 19 dokunulmaz · 7 güvenlik çiti · 332 + 33 nöbet

> Nereden sayıldı: `HUKUM-DEFTERI.md` (YASAKLAR / DOKUNULMAZLAR) · sunucu `CLAUDE.md` güvenlik çiti · nöbet dosyaları


### YASAKLAR — 24

1. *oyun (iOS)* — Tap zone'a yeni gesture / tap-frekans animasyonu (iki revert).
2. *oyun (iOS)* — ComboTier.fillGradienti bağlamak (Reader iki kez reddetti).
3. *oyun (iOS)* — Departure Card (hakem RET: "balanced focus üretir — imza mekaniğin inkârı").
4. *oyun (iOS)* — 5-buton navigatör / tembel kök askıda — Reader açmadan denenmez.
5. *oyun (iOS)* — Submission / build takası — 272 incelemede kalır.
6. *oyun (iOS)* — maine push, force-push.
7. *oyun (iOS)* — Yeni ses varlığı satın alma (Ş-16; launch'a kadar sıfır harcama).
8. *oyun (iOS)* — Sahte rakip / bot / uydurma sayı / sahte kıtlık / "geri al" satışı (T10: zorluk satılamaz).
9. *oyun (iOS)* — Kod varlığını deneyim kanıtı saymak — İNMİŞ yalnız kanıt dosyasıyla.
10. *oyun (iOS)* — Başka worktree'nin (-gorsel, -anatomi) dosyasına yazmak.
11. *sunucu* — LFA tap zone'a yeni gesture / tap-frekans animasyonu — İki revert geçmişi
12. *sunucu* — ComboTier.fillGradienti glife bağlamak — Reader iki kez reddetti: "her şey $+5 dili, istisna yok"
13. *sunucu* — Billionaire Simulation alt başlığı — 24 yasak listesinde birebir reddedilmiş (2026-08-29'da ASC'den SÖKÜLDÜ)
14. *sunucu* — P1X satmak · loot box/gacha · sahte kıtlık · whale-avı · pay-to-win · skor satın alma — Para etiği — yapısal
15. *sunucu* — Drop kartına SLAM / tören zamanlamasına dokunmak — Dosya "YASAK" cümlesini 6 kez taşıyor
16. *sunucu* — Reader'a SKILL/ÖLÇÜM kararı sormak — "hala neden bana soruyorsun" — 4 kez, üçü ihlal sonrası
17. *sunucu* — Pacing önerisi / süre tahmini — 37 saat kesintisiz kapasite; öneri istenmiyor
18. *sunucu* — AchievementCTA enum'una case eklemek — İki exhaustive switch'i birden kırar
19. *sunucu* — Yeni tasarım dili icat etmek — RDL + RealizePop + celebration DNA kanonik
20. *sunucu* — main/master'a push · force-push · merge — Kuşak disiplini
21. *sunucu* — Ultimate içeriğini yeniden açmak — DONMUŞ; 10M teklifi Reader kararı
22. *sunucu* — Bayat kalemi kovalamak — Bu planın kayıtlı en pahalı kusuru — dokunmadan önce koda ÖLÇ
23. *sunucu* — Android/Play işine sıra gelmeden girmek — Android kaynak değil, dönüştürülecek eski RN sürümü — Kuşak 3. Önce iOS + backend tamamlanır (T9)
24. *sunucu* — Android işi uğruna sunucu/backend/iOS davranışını değiştirmek — Reader'ın birebir sınırı: "sunucuyu backendi ve IOS u bozma"

### DOKUNULMAZLAR — 19

1. *oyun (iOS)* — LFA mekaniği (combo/drop/tier/sıralama/quantum/pasif) — scoreBN += 1n çiğ sayım.
2. *oyun (iOS)* — LFACard toplam-pop (Reader kararıyla kalıcı).
3. *oyun (iOS)* — PnLCelebrationOverlay DNA'sı + RealizePop $+5 grameri (efekt ayarlarından muaf).
4. *oyun (iOS)* — SIMULATED etiketi ve çerçevesi.
5. *oyun (iOS)* — Tören üç yasası (omegatsuResult gating · onDisappear · tek .ceremony).
6. *oyun (iOS)* — MainTabView kök disiplini (reaktif kaynak yok; overlayPreferenceValue+Anchor yasak).
7. *oyun (iOS)* — Native TabView (CustomTabBar mührü: 120Hz invaryantı bu yüzeye karşı ölçüldü).
8. *oyun (iOS)* — Görsel stüdyonun Terminal rakam çekirdeği (pulsecekirdegiguard, kırmızı ASLA).
9. *oyun (iOS)* — RelicLore 41 dize [K] — çevrilmez (F3.1 mührü).
10. *sunucu* — LFACard toplam-pop — Kullanıcı kararıyla KALICI — denetim "bug" derse REJECTED-by-design
11. *sunucu* — PnLCelebrationOverlay DNA'sı — Kutlama altın standardı; kapsam TÜM oyun
12. *sunucu* — $+5 RealizePop grameri — Her feedback'in kanonik dili
13. *sunucu* — 5/5 set töreni SAHİPLİKTEN tetiklenir — İki kez "bug" sanıldı, ikisinde de geri alındı; sunucu da unvanı sahiplikle veriyor
14. *sunucu* — Verbatim EN başlıklar · Pro A/R glifleri · NOT YET / DAY ONE mantraları · screenShake kalibrasyonu · anchor sökülmüşlüğü · para işareti politikası — Mühürlü kararlar
15. *sunucu* — RelicLore 41 dize [K] (çevrilmez) — Yapısal: line(for:) bilinmeyen kodda doctrineLinea düşüyor ⇒ [Ç] olsaydı aynı fonksiyon karışık dil dönerdi
16. *sunucu* — Kapatılamaz disclaimer + SIMULATED çerçevesi — Apple 3.1.5(a) · oyunun tezinin kendisi
17. *sunucu* — forceWithDrawFundsun satır kilidi ve cosmetic-purchaseın advisory kilidi — Doğru desenin emsalleri — yeni kilit icat edilmez, bunlar kopyalanır
18. *sunucu* — Belgeli 11 kırmızı (tests/store/) — Kasıtlı borç; silinmez, artmaz
19. *sunucu* — DURUM.md imlecinin aynı turda güncellenmesi — Bitiş tanımının parçası — bayat imleç = bitmemiş iş

### Güvenlik çiti — 7

1. Prod veriye yazma yalnız açık onayla. Test daima LOKAL DB — .env.test
2. main/master'a push YOK · force-push YOK · merge YOK. Kendi dalın.
3. Secret DEĞERİ hiçbir yere yazılmaz/basılmaz — yalnız anahtar ADLARI.
4. Sunucuda tsc YASAK — build daima Mac'te (911MB kutu, OOM geçmişi).
5. LFA mekaniği DONUK (combo/drop/tier/sıralama/quantum/pasif). Tap
6. Para etiği ihlal edilemez: P1X satılmaz · loot box/gacha yok ·
7. Mühürlü kararlara dokunma. Bir "kusur"u düzeltmeden önce

### Oyun nöbetleri — 332 (her biri bir kuralı makineye çevirir)

- `feel/doktrin_sesi_guard.py` — DOKTRİN DUYULARI NÖBETİ — zirvede göz · kulak · parmak aynı şeyi söylesin (2026-08-24)
- `feel/dokunus_hissi_guard.py` — DOKUNUŞ HİSSİ CIRCIRI — [203] sırasının ölçülebilir hâli (2026-08-23)
- `feel/gizli_jest_butcesi_guard.py` — coding: utf-8 --
- `feel/haptik_anahtari_guard.py` — coding: utf-8 --
- `feel/hedef_alani_guard.py` — coding: utf-8 --
- `feel/imza_kademesi_guard.py` — İMZA KADEMESİ NÖBETİ — dokunuş hak edilerek gelir (2026-08-24)
- `feel/muhur_kapsami_guard.py` — MÜHÜR KAPSAMI NÖBETİ — mühür TİPİ kapsar, DOSYAYI değil (2026-08-25)
- `feel/nefes_yerlesimi_guard.py` — coding: utf-8 --
- `feel/olu_bilesen_muafiyeti_guard.py` — ÖLÜ BİLEŞEN MUAFİYETİ NÖBETİ — mühür bir delik olamaz (2026-08-25)
- `feel/reduce_motion_kapisi_guard.py` — coding: utf-8 --
- `feel/tap_a11y_guard.py` — coding: utf-8 --
- `feel/tap_jesti_guard.py` — coding: utf-8 --
- `feel/three_senses.py` — coding: utf-8 --
- `i18n/alert_dili_guard.py` — ALERT + SAYFA BAŞLIĞI DİLİ — chrome metni ÇÖZÜLMEK ZORUNDA.
- `i18n/avatar_tonu_guard.py` — coding: utf-8 --
- `i18n/bicim_belirteci_paritesi_guard.py` — BİÇİM BELİRTECİ PARİTESİ — çeviri "var" görünüp DEĞERİ bozamaz.
- `i18n/cevirisiz_kopya_guard.py` — ÇEVİRİSİZ KOPYA — TR değeri EN'in BİREBİR kopyası (PK-dil-02, 2026-09-07)
- `i18n/cogul_kapisi.py` — coding: utf-8 --
- `i18n/dizi_nesri_sayimi.py` — DİZİ NESRİ SAYIMI — Swift dizi literalindeki oyuncu metni GÖRÜNÜR olmalı (PK-dil-04)
- `i18n/doktrin_sesi_guard.py` — DOKTRİN SESİ — katalog TEK ağızdan konuşur (D1 vaat · D2 konum · D3 kuyruk).
- `i18n/hat_ocagi_dizeleri.py` — HAT DERİNLİĞİ DİZELERİNİ TABLOYA İNDİR — idempotent (2026-09-10 · indeks:21.6 · hat-ocagi)
- `i18n/hukuk_unvan_paritesi_guard.py` — HUKUKİ UNVAN PARİTESİ NÖBETİ — uygulama-içi sözleşme, SERVİS EDİLENLE aynı
- `i18n/kanonik_ad_guard.py` — KANONİK AD NÖBETİ — F3.1 [K] yasası (2026-08-23)
- `i18n/kisa_yuva_tasma_guard.py` — KISA YUVA TAŞMASI — sabit genişlikli çipte TR dizesi kırpılamaz (PK-gorsel-14).
- `i18n/para_yuzeyi_dili_guard.py` — PARA YÜZEYİ DİL BORCU — GLOBAL TABAN ONU MASKELİYORDU (PK-ekonomi-08).
- `i18n/sahipsiz_yuzey_dili.py` — SAHİPSİZ YÜZEY DİLİ — hangi EKRAN hâlâ İngilizce basıyor (PK-dil-25, 2026-09-07)
- `i18n/set_merdiveni_dizeleri.py` — KİMLİK MERDİVENİ DİZELERİNİ TABLOYA İNDİR — idempotent (2026-09-10 · 21.6)
- `i18n/strings_doctor.py` — stringsdoctor — CryptoHighway dil hattı denetçisi (plan Y-03).
- `nobet_vakum_kapisi.py` — coding: utf-8 --
- `numbers/abonelik_bitis_dili_guard.py` — ABONELİK BİTİŞ DİLİ NÖBETİ — "Expires" bir DURUMDUR, bir tarih değil (GEREK-0245)
- `numbers/abonelik_yonetim_kapisi_guard.py` — ABONELİK YÖNETİM KAPISI NÖBETİ — Apple 3.1.2 (18.3, 2026-09-07)
- `numbers/alert_sozlesme_guard.py` — ALERT SÖZLEŞMESİ NÖBETİ — "yalnız OK" bir çıkmazdır (2026-08-29).
- `numbers/alt_bar_payi_guard.py` — coding: utf-8 --
- `numbers/alt_serit_borcu_guard.py` — ALT ŞERİT BORCU — MANDAL. Tek ölçüyü kullanan ekran sayısı GERİ GİDEMEZ.
- `numbers/altin_yasasi_guard.py` — ALTIN YASASI NÖBETİ — brandGold "yalnız KAZANILANA" ayrılmış bir aksandır
- `numbers/analytics_zehir_guard.py` — ANALİTİK ZEHİR NÖBETİ — kalıcı ret kuyruğu zehirleyemez (PK-surec-19 kökü, 2026-09-10)
- `numbers/anayasa_kapi_kaydi_guard.py` — ANAYASA KAPI KAYDI NÖBETİ — kaydın kendisi bayatlayamaz (2026-08-25)
- `numbers/anonim_silme_guard.py` — ANONİM SİLME NÖBETİ — GEREK-0077 (2026-08-25)
- `numbers/anteroom_icerik_guard.py` — coding: utf-8 --
- `numbers/anteroom_kisa_liste_guard.py` — THE ANTEROOM ② — KISA LİSTE FİKSTÜR NÖBETİ: süzgecin kural mantığı DERLENİR ve
- `numbers/asagi_yuvarlama_guard.py` — AŞAĞI YUVARLAMA NÖBETİ — GEREK-0864 (2026-08-23)
- `numbers/asset_butunlugu_guard.py` — ASSET BÜTÜNLÜĞÜ NÖBETİ — gömülü raster'ı KESİK varlıklar (2026-08-23)
- `numbers/auth_jest_kapsami_guard.py` — AN-0 JEST KAPSAMI NÖBETİ — gösterge, kendisini süren jestin İÇİNDE mi?
- `numbers/auth_saglayici_esitlik_guard.py` — SAĞLAYICI EŞİTLİĞİ + ÖLÜ AUTH BİLEŞENİ NÖBETİ (GEREK-0014)
- `numbers/auth_sonuc_guard.py` — GİRİŞ SONUCU NÖBETİ — "başlayan adım SONUÇ yazmadan bitemez".
- `numbers/authoptions_rotasyon_guard.py` — AN-0 ROTASYON NÖBETİ — vaat edilen sayfa ERİŞİLEBİLİR mi?
- `numbers/av_defteri_icerik_guard.py` — coding: utf-8 --
- `numbers/ayar_satiri_olay_guard.py` — AYAR SATIRI OLAYI NÖBETİ — ölçülmeyen satır "ölü" SANILIR
- `numbers/b0_dusus_guard.py` — B0 DÜŞÜŞ NÖBETİ — "kuşanmamış hâl NÖTRDÜR" iddiasının ÖLÇÜSÜ
- `numbers/bakiye_sigmasi_guard.py` — coding: utf-8 --
- `numbers/baslik_a11y_uyumu_guard.py` — BAŞLIK A11Y UYUMU NÖBETİ — göz kaç hâl görüyorsa kulak o kadar duyar (anayasa 'a11y etiketi ≠ görünen metin' kuralı, 2026-09-10)
- `numbers/bedel_yuvarlama_guard.py` — coding: utf-8 --
- `numbers/bicim_dili_guard.py` — coding: utf-8 --
- `numbers/birincil_eylem_guard.py` — coding: utf-8 --
- `numbers/bos_durum_altin_standart_guard.py` — BOŞ DURUM ALTIN STANDARDI NÖBETİ (2026-08-22, PK-gorsel-10)
- `numbers/build_borcu_guard.py` — BUILD BORCU — iOS kodu indi ama TestFlight build'i atılmadı mı (TALEP-52 · T16)
- `numbers/buton_merdiveni_guard.py` — coding: utf-8 --
- `numbers/canlilik_dilimi_ikiz_guard.py` — CANLILIK DİLİMİ — İKİ KARDEŞ YÜZEY, TEK DİL (PK-dil-05, 2026-09-07)
- `numbers/carpan_yuzde_guard.py` — ÇARPAN ↔ YÜZDE NÖBETİ — × 100 bir birim dönüşümü değildir (2026-08-22)
- `numbers/chrome_para_hucresi_guard.py` — coding: utf-8 --
- `numbers/cikis_onayi_guard.py` — ÇIKIŞ ONAYI NÖBETİ — oturumu kapatan buton ONAYSIZ olamaz (2026-08-22)
- `numbers/ciplak_print_guard.py` — ÇIPLAK PRINT NÖBETİ — GEREK-1262 (2026-08-23)
- `numbers/cizim_adi_guard.py` — coding: utf-8 --
- `numbers/coachmark_yayin_guard.py` — COACHMARK YAYIN NÖBETİ (2026-09-06, HAT ㉔ · 20.43)
- `numbers/cokus_build_guard.py` — ÇÖKÜŞ BUILD NÖBETİ — MetricKit çöküş satırı GERÇEK build'i taşıyor mu (2026-09-04, F20.4)
- `numbers/cokus_cerceve_guard.py` — ÇÖKÜŞ ÇERÇEVESİ NÖBETİ — CrashFrames sözleşmesi (2026-09-05, F20 · 20.17)
- `numbers/combo_merdiveni_sicili_guard.py` — coding: utf-8 --
- `numbers/compliance_metin_guard.py` — COMPLIANCE ÇEKİRDEK METİNLERİ — GEREK-0285 (2026-08-24)
- `numbers/countdown_kadans_guard.py` — GERİ SAYIM KADANS NÖBETİ — iOS (2026-08-22, envanter PK-teknik-21)
- `numbers/cover_cikis_guard.py` — COVER ÇIKIŞ NÖBETİ — en agresif sunum biçiminin görünür çıkışı (2026-08-22)
- `numbers/cuzdan_havuz_guard.py` — CÜZDAN HAVUZ NÖBETİ — iki şerit bakiyeyi PAYLAŞTIRIR, ondan bağımsız hesaplanmaz
- `numbers/daily_metin_durustlugu_guard.py` — DAILY METİN DÜRÜSTLÜĞÜ NÖBETİ — İÇ-B4 (2026-09-04)
- `numbers/decode_sozlesme_guard.py` — DECODE SÖZLEŞMESİ NÖBETİ — bölmeyle üretilen alan Int olamaz (2026-08-22)
- `numbers/deeplink_sahipligi_guard.py` — DEEP-LINK ŞEMA SAHİPLİĞİ NÖBETİ — KAYITLI HER ŞEMANIN BİR SAHİBİ VARDIR
- `numbers/devre_disi_cta_guard.py` — DEVRE DIŞI CTA NÖBETİ — sönük buton da OKUNUR, ve bunu tek yer çizer (15.2 · D-10, 2026-09-10)
- `numbers/dinamik_tip_guard.py` — DİNAMİK TİP MANDALI — sabit punto borcu DONAR, sonra erir (anayasa 'Dynamic Type' kuralı, 2026-09-10)
- `numbers/disclaimer_kapanmaz_guard.py` — DISCLAIMER KAPANMAZ NÖBETİ — GEREK-0066'nın kapısı (2026-08-25)
- `numbers/dojo_merdiven_kapisi_guard.py` — coding: utf-8 --
- `numbers/dolar_isareti_guard.py` — r"""
- `numbers/drop_carpan_aynasi_guard.py` — DROP ÇARPANI AYNASI — iki depo aynı formülü söylemeli (2026-08-22)
- `numbers/drop_merdiveni_aynasi_guard.py` — DROP MERDİVENİ AYNASI — ekrandaki oran ile sunucudaki oran (2026-09-09)
- `numbers/durus_hafizasi_icerik_guard.py` — coding: utf-8 --
- `numbers/durust_seri_guard.py` — DÜRÜST SERİ NÖBETİ — sıfırlanan sayaç ne yalan söyler ne kazanımı siler.
- `numbers/dusen_vurus_guard.py` — coding: utf-8 --
- `numbers/ekonomi_sabitleri_guard.py` — EKONOMİ SABİTLERİ NÖBETİ — GEREK-0873 + GEREK-1003 (2026-08-23)
- `numbers/ekonomi_sayisi_dogrulugu_guard.py` — EKONOMİ METNİNDEKİ SAYI, SUNUCUDAKİ SABİTLE AYNI MI? (PK-ekonomi-09)
- `numbers/email_dogrulama_kilidi_guard.py` — E-POSTA DOĞRULAMA KİLİDİ — GEREK-1283'ün kapısı (2026-08-25)
- `numbers/email_verify_chain_guard.py` — E-POSTA DOĞRULAMA ZİNCİRİ NÖBETİ (2026-08-21, envanter [85]/[109])
- `numbers/emir_penceresi_guard.py` — EMİR PENCERESİ — İSTEMCİ İLE SUNUCU AYNI ŞEYİ Mİ SÖYLÜYOR (PK-compliance-31)
- `numbers/envanter_govde_guard.py` — ENVANTER GÖVDE NÖBETİ — sayaç gövdesiz yazılamaz (2026-08-25)
- `numbers/envanter_haritasi_guard.py` — coding: utf-8 --
- `numbers/esik_adlandirmasi_guard.py` — coding: utf-8 --
- `numbers/esik_atmosferi_guard.py` — coding: utf-8 --
- `numbers/esik_sesi_guard.py` — coding: utf-8 --
- `numbers/fact_balance.py` — FACT-BALANCE NÖBETİ — bakiye asla kısaltılmaz (2026-08-21)
- `numbers/faz_aksiyon_guard.py` — BOSS FAZI AKSİYON NÖBETİ — K-LFA-1 (2026-08-24)
- `numbers/forge_para_beyani_guard.py` — FORGE PARA BEYANI NÖBETİ — "gerçek para değildir" YÜZEYDE mi? (2026-08-22, PK-compliance-07)
- `numbers/format_yer_tutucu_guard.py` — FORMAT YER TUTUCU NÖBETİ (2026-09-05, HAT ⑰ · 20.24)
- `numbers/gate_circiri_guard.py` — GATE CIRCIRI — GEREK-0120 (2026-08-24)
- `numbers/giris_telemetri_guard.py` — GİRİŞ TELEMETRİSİ NÖBETİ (2026-09-05, HAT ⑮ · 20.26)
- `numbers/gizlilik_ugc_guard.py` — GİZLİLİK + UGC YASAKLARI — GEREK-0069 · GEREK-0247 (2026-08-24)
- `numbers/gold_harcama_onayi_guard.py` — coding: utf-8 --
- `numbers/gomulu_kaydirma_guard.py` — GÖMÜLÜ KAYDIRMA — bir yüzey KAPSAYICININ içindeyken kendi kabını kurmaz.
- `numbers/gorsel_bellek_kapisi_guard.py` — GÖRSEL BELLEK KAPISI — NÖBET (2026-09-12).
- `numbers/gorsel_kademe1_guard.py` — GÖRSEL KADEME 1 NÖBETİ — PULSE katmanının kendi yasaları (iniş 2026-09-11).
- `numbers/gorsel_kademe2_guard.py` — GÖRSEL KADEME 2 NÖBETİ — THE READER katmanının yasaları (iniş 2026-09-11).
- `numbers/gorunum_slotu_fikstur_guard.py` — GÖRÜNÜM SLOTU — FİKSTÜR NÖBETİ: slotun kural mantığı DERLENİR ve KOŞAR
- `numbers/gorunum_slotu_guard.py` — GÖRÜNÜM SLOTU NÖBETİ — "hâl gücün yan ürünü değil" iddiasının ÖLÇÜSÜ
- `numbers/grafik_hali_guard.py` — GRAFİK HÂLİ NÖBETİ — "fiyat grafiği veri gelmeyince NE diyor?" (kalem [26])
- `numbers/gun_defteri_icerik_guard.py` — coding: utf-8 --
- `numbers/gun_defteri_yuzey_guard.py` — GÜN DEFTERİ — YÜZEY NÖBETİ (indeks:21.7, 2026-09-11)
- `numbers/gun_siniri_guard.py` — GÜN SINIRI NÖBETİ — sunucunun puanladığı gün UTC'de biter; telefon başka saat uydurmaz (19.2 · D.7, 2026-09-10)
- `numbers/haftalik_ray_guard.py` — HAFTALIK RAY NÖBETİ — İÇ-A6 iOS yarısı (2026-09-04)
- `numbers/ham_kayit_ekranda_guard.py` — HAM KAYIT EKRANDA — makine kimliği, dönüştürülmeden ekrana (A5, 2026-09-15).
- `numbers/ham_kod_guard.py` — HAM KOD NÖBETİ — veritabanı kodu oyuncunun ekranına yazılamaz.
- `numbers/haptik_ayari_guard.py` — HAPTİK AYARI NÖBETİ — oyuncunun kapattığı titreşim HİÇBİR yerde çalmaz (14.1, 2026-09-10)
- `numbers/harcama_yok_guard.py` — HARCAMA YOK NÖBETİ — GEREK-1097 · feedbackmoneyin'in ilk kapısı (2026-08-23)
- `numbers/hareket_dili_guard.py` — coding: utf-8 --
- `numbers/hareket_dugmesi_guard.py` — HAREKET DÜĞMESİ — her efekt ailesinin bir kapatma düğmesi vardır.
- `numbers/hat_ocagi_guard.py` — coding: utf-8 --
- `numbers/hata_sozlesmesi_guard.py` — HATA SÖZLEŞMESİ NÖBETİ (2026-09-06, HAT ㉚ · 20.29)
- `numbers/hesap_kapsam_guard.py` — HESAP KAPSAMI NÖBETİ (2026-09-06, HAT ㉕ · 20.33)
- `numbers/hesap_silme_kapanis_guard.py` — HESAP SİLME KAPANIŞ NÖBETİ — "hesap yok" bir hata değil, BAŞARIDIR (2026-08-22)
- `numbers/hex_gecerli_guard.py` — HEX GEÇERLİLİK NÖBETİ — Color(hex:) sessizce siyaha DÜŞMEZ (13.6, 2026-09-10)
- `numbers/hitch_adresi_guard.py` — HITCH'İN ADRESİ — takılma OLDUĞU ANDAKİ yüzeye yazılır VE PROD'A ULAŞIR
- `numbers/hitch_olcum_guard.py` — HITCH ÖLÇÜM NÖBETİ — teknik kabul kriterinin OKUNABİLİR kaldığını korur.
- `numbers/hiz_skor_satilmaz_guard.py` — HIZ VE SKOR SATILMAZ — vaat sözlüğü nöbeti (3.12, 2026-09-07)
- `numbers/hub_anatomisi_guard.py` — coding: utf-8 --
- `numbers/hxp_kota_canli_sayac_guard.py` — HXP GÜNLÜK KOTASI — CANLI SAYAÇ NÖBETİ (2026-09-10)
- `numbers/iki_sozluk_guard.py` — İKİ SÖZLÜK — ücretli tier'ın VERDİĞİ bir eşya "yalnız kazanılır" denemez
- `numbers/ikon_mutabakati_guard.py` — İKON ↔ ITEM MUTABAKATI — bir eşyanın görseli sessizce jenerik olamaz (21.1)
- `numbers/ilk_iddia_capasi_guard.py` — İLK-İDDİA ÇAPASI NÖBETİ — çapasız bir "İLK" beyanı ÜÇÜNCÜ KEZ doğmasın
- `numbers/ilk_oturum_yuku_guard.py` — İLK OTURUM YÜKÜ NÖBETİ (2026-09-06, HAT ㉒ · 20.27)
- `numbers/ios_sozlesme_guard.py` — iOS SÖZLEŞME NÖBETİ — sunucu istemciye uyar, tersi değil (2026-08-25)
- `numbers/iptal_olcum_guard.py` — İPTAL ÖLÇÜM NÖBETİ — "vazgeçti" ile "hiç denemedi" aynı şekle sahip olamaz
- `numbers/islem_sahiplenme_guard.py` — İŞLEM SAHİPLENME NÖBETİ — GEREK-0945 (2026-08-25)
- `numbers/item_ikonu_merdiveni_guard.py` — İTEM İKONU MERDİVENİ — hiçbir eşya BOŞ çizilemez.
- `numbers/izin_istemi_guard.py` — İZİN İSTEMİ NÖBETİ — sistem bildirim izni YALNIZ oyuncunun eylemiyle istenir.
- `numbers/jeton_hayaleti_guard.py` — JETON HAYALETİ NÖBETİ — içeriğin ilan ettiği her tasarım jetonu UYGULAMADA VAR MI?
- `numbers/kanit_kozmetikleri_guard.py` — coding: utf-8 --
- `numbers/kanon_disi_hex_guard.py` — coding: utf-8 --
- `numbers/kanon_hex_guard.py` — KANON HEX NÖBETİ — palet token'ının hex'i Color.swift DIŞINDA ham yaşamaz (13.2, 2026-09-10)
- `numbers/kap_dili_guard.py` — coding: utf-8 --
- `numbers/kap_zemini_guard.py` — coding: utf-8 --
- `numbers/kapi_damgasi_kanitli_guard.py` — KAPI DAMGASI KANITLI NÖBETİ — "KAPI-VAR" demek bedava değildir (2026-08-25)
- `numbers/karanlik_desen_sozlugu_guard.py` — KARANLIK DESEN SÖZLÜĞÜ NÖBETİ — çapa fiyat · sahte kıtlık · kayıp-korkusu tutma · dış satış (anayasa paywall kuralları, 2026-09-10)
- `numbers/karar_yuku_guard.py` — KARAR YÜKÜ NÖBETİ — confirmationDialog bir ONAYDIR, bir MENÜ değildir.
- `numbers/kare_hizi_talebi_guard.py` — 120 Hz TALEBİ NÖBETİ — TALEP-05 (2026-08-24)
- `numbers/kare_uyumu_guard.py` — coding: utf-8 --
- `numbers/kavsak_haritasi_icerik_guard.py` — coding: utf-8 --
- `numbers/kavsak_sinavi_icerik_guard.py` — coding: utf-8 --
- `numbers/kaydirma_baglami_guard.py` — KAYDIRMA BAĞLAMI NÖBETİ — kaydırılamayan bir ekranda sığmayan her şey YOKTUR.
- `numbers/kayit_salonu_icerik_guard.py` — coding: utf-8 --
- `numbers/kayit_salonu_yuzey_guard.py` — KAYIT SALONU — YÜZEY NÖBETİ (indeks:21.8, 2026-09-11)
- `numbers/kazanc_beyani_guard.py` — coding: utf-8 --
- `numbers/kazanim_dolabi_icerik_guard.py` — coding: utf-8 --
- `numbers/kazanim_fiili_guard.py` — KAZANIM FİİLİ ÜCRETLİ YÜZEYE YAZILMAZ (3.14, 2026-09-07)
- `numbers/kazanim_sicili_guard.py` — KAZANIM SİCİLİ NÖBETİ (2026-09-10) — "PROOF SHELF" yüzeyinin dokuz yasası.
- `numbers/kazanim_sicili_icerik_guard.py` — coding: utf-8 --
- `numbers/kenar_kimligi_guard.py` — KENAR KİMLİĞİ NÖBETİ — VIP'in dili mandala çevrildi (hüküm 21.231).
- `numbers/kendi_satirin_guard.py` — KENDİ SATIRIN NÖBETİ — İÇ-A4 (2026-09-04)
- `numbers/kilit_anahtar_agi_icerik_guard.py` — coding: utf-8 --
- `numbers/kilit_anahtar_agi_yuzey_guard.py` — THE WAY IN — YÜZEY NÖBETİ (indeks:21.10, 2026-09-12)
- `numbers/kilitli_vitrin_guard.py` — KİLİTLİ VİTRİN NÖBETİ — İ3 (2026-08-24) · CODEX KAPISI + YALDIZ SAYACI (2026-09-04)
- `numbers/kirilma_karti_guard.py` — KIRILMA KARTI — dürüst kayıp, ŞANTAJ DEĞİL.
- `numbers/koc_dili_guard.py` — KOÇ DİLİ NÖBETİ — ustanın sesi DOKTRİN CÜMLESİDİR, kural kitabı değil (2026-08-22)
- `numbers/kok_gozlem_guard.py` — KÖK GÖZLEM NÖBETİ — "gözlenen ama OKUNMAYAN bağ" yasağı (2026-08-22, PK-teknik-02)
- `numbers/koken_kapisi_guard.py` — coding: utf-8 --
- `numbers/koken_muhru_guard.py` — coding: utf-8 --
- `numbers/kozmetik_stat_kapisi_guard.py` — KOZMETİK STAT KAPISI — kozmetik yol GÜÇ taşıyamaz, mimari olarak.
- `numbers/kritik_kapisiz_circiri.py` — KRİTİK KAPISIZ CIRCIRI — anayasanın en ağır boşluğu büyüyemez (2026-08-25)
- `numbers/kul_rafi_icerik_guard.py` — coding: utf-8 --
- `numbers/kul_rafi_yuzey_guard.py` — coding: utf-8 --
- `numbers/kunye_uc_blok_guard.py` — KÜNYE — ÜÇ BLOK NÖBETİ — künye bir REKLAMA geri çökmesin (2026-09-10 · 21.6 · item-ailesi)
- `numbers/kusanma_dili_guard.py` — coding: utf-8 --
- `numbers/kutlama_kanit_guard.py` — KUTLAMA KANITI NÖBETİ — tören ÖDÜLÜN ARDINDAN gelir, ödülün YERİNE değil
- `numbers/laser_claim_parity.py` — LAZER HASAT PARİTESİ — ekran, sunucunun beklediği süreyi söyler
- `numbers/lfa_kontrol_envanteri_guard.py` — LFA KONTROL ENVANTERİ — donmuş mekaniğe dokunan her tuş BİLDİRİLMİŞ olmalı
- `numbers/lfa_oturum_zirvesi_guard.py` — LFA OTURUM ZİRVESİ NÖBETİ (2026-09-05, HAT ⑱ · 20.30)
- `numbers/lfa_outbox_replay_guard.py` — LFA OUTBOX REPLAY NÖBETİ (2026-09-06, HAT ⑳ · 20.35/20.36)
- `numbers/lfa_sabit_aynasi_guard.py` — LFA SABİT AYNASI — iki depo aynı DONMUŞ sayıyı söylemeli (2026-08-22)
- `numbers/metin_kademesi_guard.py` — METİN KADEMESİ NÖBETİ — adsız α yalnız AZALIR (hüküm 21.255).
- `numbers/mikro_kart_sozlesmesi_guard.py` — MİKRO-KART SÖZLEŞMESİ — yedinci kart dili doğamaz.
- `numbers/min_version_zinciri_guard.py` — minVersion ZİNCİRİ NÖBETİ — sahadaki bozuk build'i durduran tek kol (2026-08-22)
- `numbers/misafir_isareti_guard.py` — MİSAFİR İŞARETİ — oyuncu misafir olduğunu CHROME'da görür.
- `numbers/misafir_koprusu_guard.py` — MİSAFİR KÖPRÜSÜ NÖBETİ — dönüşüm yolunda çıkmaz ve karışık dil (2026-08-22)
- `numbers/misafir_odeme_koprusu_guard.py` — MİSAFİR ÖDEME KÖPRÜSÜ NÖBETİ — para duvarı bir çıkmaz olamaz (2026-08-22)
- `numbers/muhur_envanter_guard.py` — MÜHÜR ENVANTERİ NÖBETİ — "sayılıyor ama doğmuyor" yüzeyi görünür kılar
- `numbers/muhur_sozlugu_guard.py` — MÜHÜR SÖZLÜĞÜ NÖBETİ — aynı ekranda mühür hem "var" hem "yok" olamaz
- `numbers/muhurlu_tahta_guard.py` — MÜHÜRLÜ TAHTA NÖBETİ — boş-durum metni SUNUCUYLA aynı şeyi söylemeli (2026-08-23)
- `numbers/nobet_strings_capasi_guard.py` — NÖBETİN NÖBETİ — .strings ayrıştırması ÇIPALI olmalı (2026-08-24)
- `numbers/nufus_iddiasi_guard.py` — NÜFUS İDDİASI NÖBETİ — "yalnız değilsin" KANIT ister (2026-08-23)
- `numbers/odul_seridi_tahtaya_ait_guard.py` — ÖDÜL ŞERİDİ TAHTAYA AİTTİR — sıralama ekranı OLMAYAN ödülü vaat etmesin
- `numbers/olay_kimligi_guard.py` — OLAY KİMLİĞİ NÖBETİ (2026-09-06, HAT ㉗ · 20.34)
- `numbers/olay_taksonomi_guard.py` — OLAY TAKSONOMİSİ NÖBETİ — TEK AN, TEK AD
- `numbers/olmayan_mekanik_guard.py` — OLMAYAN MEKANİK NÖBETİ — GEREK-0065'in kapısı (2026-08-25)
- `numbers/olu_bag_guard.py` — ÖLÜ BAĞ NÖBETİ — "yazılmış ama bağlanmamış" sınıfı (2026-08-24)
- `numbers/olu_colorset_guard.py` — ÖLÜ COLORSET NÖBETİ — 27 colorset ↔ kod hizası (13.5, 2026-09-10)
- `numbers/olu_ekran_envanteri.py` — ÖLÜ EKRAN ENVANTERİ — kodda var, uygulamada YOK (2026-09-14).
- `numbers/olu_font_guard.py` — ÖLÜ FONT NÖBETİ — pakete giren her font YÜKLENİR, yüklenen her font DİSKTEDİR (13.7, 2026-09-10)
- `numbers/olu_rota_guard.py` — ÖLÜ ROTA NÖBETİ — çağıranı olmayan push sarmalayıcısı kalmaz (2026-08-22)
- `numbers/olu_tap_guard.py` — ÖLÜ TAP NÖBETİ — devre dışı bırakılan bir kontrol NEDEN'ini söylemek zorundadır
- `numbers/olu_tus_guard.py` — ÖLÜ TUŞ — düğme var, eylemi YOK (A8, 2026-09-14).
- `numbers/olu_yuzey_muhur_guard.py` — ÖLÜ YÜZEY MÜHÜR NÖBETİ — "yalnız kendi Preview'undan doğan" ekran mühürsüz kalamaz
- `numbers/onboarding_yemini_guard.py` — ONBOARDING YEMİNİ NÖBETİ — yeminde grant yok, brandGold yok, kilit EARN mührüyle (anayasa onboarding kuralı, 2026-09-10)
- `numbers/ortam_dev_guard.py` — ORTAM dev BAYRAĞI + ÇIKIŞ METRİĞİ NÖBETİ (2026-09-05, F20 · 20.18)
- `numbers/otoban_imlec_guard.py` — OTOBAN KONUM İMLECİ NÖBETİ — "götüren var, gösteren yok" (2026-08-24)
- `numbers/p1x_kote_asset_guard.py` — P1X KOTE VARLIĞI — emeğin parası kendi pazarında geçer (2026-09-09)
- `numbers/para_ayrimi_guard.py` — PARA AYRIMI NÖBETİ — Gold ile $ karıştırılamaz (2026-08-23, GEREK-0870)
- `numbers/para_isareti_guard.py` — PARA İŞARETİ NÖBETİ — GEREK-0018 · 0019 · 0085'in kapısı (2026-08-25)
- `numbers/para_yolu_plan_guard.py` — PARA YOLU PLAN NÖBETİ — para yolundaki backend adsız kalamaz (2026-08-23, GEREK-0876)
- `numbers/para_yuzeyi_dili_guard.py` — PARA YÜZEYİ DİLİ — DEX jargonu ve TUTULMAYAN SÖZ nöbeti (3.9, 2026-09-07)
- `numbers/para_yuzeyi_tam_rakam_guard.py` — PARA YÜZEYİ TAM RAKAM NÖBETİ — "para yüzeyinde rakam DAİMA tam; yalnız efor
- `numbers/paralel_kulvar_icerik_guard.py` — PARALEL KULVAR — HIGH WATER + tahta mesafe grameri · iOS içerik nöbeti
- `numbers/pazar_araligi_aynasi_guard.py` — PAZAR ARALIĞI AYNASI — ekranın sunduğu aralık, sunucunun bildiği aralıktır.
- `numbers/pencere_sifirlama_guard.py` — PENCERE SIFIRLAMA NÖBETİ — 2026-08-24
- `numbers/plan_hijyen_guard.py` — PLAN HİJYEN NÖBETİ — belge koda karşı BAYATLAYAMAZ (2026-08-21, envanter [212])
- `numbers/policy_notice_guard.py` — POLİTİKA BİLDİRİMİ NÖBETİ — iOS yarısı (2026-08-21, envanter [94])
- `numbers/preauth_para_beyani_guard.py` — PRE-AUTH PARA BEYANI NÖBETİ — GEREK-0102 (2026-08-25)
- `numbers/pricestore_batch_guard.py` — PRICESTORE BATCH NÖBETİ — 2026-08-24
- `numbers/proving_yuzey_guard.py` — SINANMA DEFTERİ YÜZEYİ — NÖBET (2026-09-12).
- `numbers/puan_istemi_guard.py` — PUAN İSTEMİ NÖBETİ — istem bir düğme değil, TÜKENEN BÜTÇEDİR (2026-08-22)
- `numbers/pulse_agaci_guard.py` — PULSE AĞACI — kırmızı nokta YANLIŞ KAPIYI gösteremez.
- `numbers/push_varisi_guard.py` — coding: utf-8 --
- `numbers/quantum_reforge_adi_guard.py` — MEKANİĞİN ADI: QUANTUM REFORGE — eski varyantlar geri dönemez (T18, 2026-09-07)
- `numbers/raf_basligi_guard.py` — RAF BAŞLIĞI NÖBETİ — İÇ-A7 Live Events rafı (2026-09-04)
- `numbers/rank_ekseni_guard.py` — coding: utf-8 --
- `numbers/rdl_alert_guard.py` — RDL ALERT MANDALI — sistem alerti tek yönlü geri çekilir, asla geri gelmez.
- `numbers/rdl_benimseme_guard.py` — RDL BENİMSEME CIRCIRI + ANATOMİ KATMAN YASASI (2026-08-24)
- `numbers/rdl_glif_guard.py` — RDL GLİF NÖBETİ — ham emoji/dingbat OYUNCUNUN EKRANINDA YAŞAMAZ.
- `numbers/rdl_token_guard.py` — RDL TOKEN MANDALI — "renk token'dan gelir" yasası ÖLÇÜLÜR hâle geliyor.
- `numbers/realtime_kuyruk_guard.py` — REALTIME KUYRUK NÖBETİ (2026-09-05, HAT ⑲ · 20.31)
- `numbers/refine_preview_parity.py` — FORGE ÖNİZLEME PARİTESİ — istemci fallback'i sunucuyu birebir söyler
- `numbers/register_law.py` — REGISTER YASASI NÖBETİ — hangi sayı nerede, hangi biçimde (2026-08-21)
- `numbers/reklam_dili_guard.py` — coding: utf-8 --
- `numbers/reklam_odul_durustlugu_guard.py` — REKLAM ÖDÜL DÜRÜSTLÜĞÜ — taç, ÖLÇÜLEN bakiye artışından sonra atılır.
- `numbers/rekor_defteri_guard.py` — REKOR DEFTERİ NÖBETİ (2026-09-06, HAT ㉖ · 20.46)
- `numbers/renk_rolu_guard.py` — RENK ROLÜ NÖBETİ — kâr/zarar, hata ve yıkıcı eylem tek dilden konuşur (13.1 · 13.3, 2026-09-10)
- `numbers/restore_dallari_guard.py` — RESTORE DALLARI NÖBETİ — GEREK-0272 (2026-08-23)
- `numbers/rota_adi_hedefi_guard.py` — ROTA ADI ↔ HEDEFİ — bir denetimi yanlış yere gönderen ad sessiz kalamaz
- `numbers/sahte_veri_guard.py` — SAHTE VERİ MAKETİ — uydurma satır, ölçülmüş gerçeğin yerinde (A6, 2026-09-15).
- `numbers/sayfa_kenari_guard.py` — SAYFA KENARI NÖBETİ — ekrandan ekrana geçerken içerik kenarı oynamaz
- `numbers/sefer_icerik_guard.py` — coding: utf-8 --
- `numbers/set_merdiveni_guard.py` — SET MERDİVENİ NÖBETİ — merdiven bir ANAHTAR'a geri çökmesin (2026-09-10 · 21.6)
- `numbers/sezon_claim_sesi_guard.py` — coding: utf-8 --
- `numbers/sheet_zinciri_guard.py` — SHEET ZİNCİRİ MANDALI — bir View, bir modal yuva.
- `numbers/sicak_yol_guard.py` — SICAK YOL CIRCIRI — 120 Hz bütçesini yiyen yerler büyüyemez (2026-08-24)
- `numbers/sifirlanmayan_defter_icerik_guard.py` — coding: utf-8 --
- `numbers/silme_sayimi_guard.py` — SİLME ONAYI NE GİDECEĞİNİ SAYAR — ve "bilmiyorum" ile "sıfır"u AYIRIR.
- `numbers/sim_cercevesi_guard.py` — SİMÜLE ÇERÇEVE NÖBETİ — "para basan ROTA GÖVDESİ beyanı KENDİ taşır mı?"
- `numbers/simulated_kapsam_guard.py` — SİMÜLE KAPSAM NÖBETİ — "her fiyat yüzeyi işaretli mi?" (2026-08-22, PK-compliance-08)
- `numbers/sinyal_borusu_guard.py` — SİNYAL BORUSU NÖBETİ — oyuncunun kaydırdığı yüzdeler cihazda ÖLMEZ (2026-09-10)
- `numbers/sir_kopyasi_guard.py` — SIR KOPYASI NÖBETİ — bir .env dosyasının kopyası geçici dizinde KALAMAZ
- `numbers/siralama_donem_dili_guard.py` — SIRALAMA DÖNEM SEÇİCİSİ YERELDEN — tahta ADI ise [K] (25.16, 2026-09-07)
- `numbers/siwa_iptal_guard.py` — SIWA İPTAL NÖBETİ (2026-09-05, HAT ⑯ · 18.9 — Apple 5.1.1(v) / 2022-06-30)
- `numbers/skor_kaynagi_guard.py` — SKOR KAYNAĞI NÖBETİ — sayaç varsa KAYNAĞI da olacak (2026-08-23)
- `numbers/sosyal_hata_sozlesmesi_guard.py` — SOSYAL HATA SÖZLEŞMESİ NÖBETİ — sunucunun her sosyal kodu telefonda bir CÜMLEYE düşer (10.7, 2026-09-10)
- `numbers/sozlesme_cumleleri_guard.py` — SÖZLEŞME CÜMLELERİ NÖBETİ — derin yüzeylerde KALICI, iki dilde, coachmark dışında (anayasa 'sıralama satılmaz' kuralı · anayasa 'sözleşme TR + coachm…
- `numbers/stale_price_guard.py` — BAYAT FİYAT NÖBETİ — iOS yarısı (2026-08-21, envanter [54])
- `numbers/stok_gorsel_guard.py` — coding: utf-8 --
- `numbers/streak_merdiveni_guard.py` — coding: utf-8 --
- `numbers/streak_rozet_merdiveni_guard.py` — coding: utf-8 --
- `numbers/streak_teaching_guard.py` — STREAK ÖĞRETİSİ NÖBETİ — tutorial, motorun yaptığını söyler (2026-08-21)
- `numbers/submission_kapisi_guard.py` — SUBMISSION KAPISI — anayasanın kapısız İKİ compliance kuralı (2026-08-23)
- `numbers/submission_plist_guard.py` — SUBMISSION PLIST SÖZLEŞMESİ — GEREK-0028 · 0029 · 0035 (2026-08-23)
- `numbers/surekli_kare_guard.py` — coding: utf-8 --
- `numbers/tab_gorunurluk_guard.py` — SEKME GÖRÜNÜRLÜĞÜ + KAYITSIZ ANCHOR NÖBETİ (2026-08-22, PK-doktrin-13)
- `numbers/takas_onay_yuzeyi_guard.py` — TAKAS ONAY YÜZEYİ NÖBETİ — para el değiştiren üç modal SAHİPLENİR.
- `numbers/talep_karnesi_guard.py` — TALEP KARNESİ NÖBETİ — karne kendi durumunu yanlış gösteremez (2026-08-24)
- `numbers/tally_icerik_guard.py` — coding: utf-8 --
- `numbers/tam_kaydirma_kapisi.py` — coding: utf-8 --
- `numbers/tasinan_yuk_guard.py` — coding: utf-8 --
- `numbers/tek_atis_devam_guard.py` — TEK-ATIŞ DEVAM NÖBETİ (2026-09-06, HAT ㉘ · 20.47)
- `numbers/tek_atis_hesap_guard.py` — TEK ATIŞ HESAP NÖBETİ — geç gelen veri, kazanılmışı kilitli gösteremez.
- `numbers/tek_bos_durum_recete_guard.py` — TEK BOŞ-DURUM REÇETESİ NÖBETİ — "ÖLÇÜLEMEYEN BOŞ DURUM" (2026-08-22, PK-gorsel-12)
- `numbers/tek_yukleme_dili_guard.py` — TEK YÜKLEME DİLİ NÖBETİ — merkezî perde kuruldu ama benimsenmedi (2026-08-22)
- `numbers/telemetri_kapisi_guard.py` — TELEMETRİ KAPISI NÖBETİ — gönderilen alan KABUL EDİLİYOR mu (2026-08-24)
- `numbers/terminal_kayipsiz_guard.py` — TERMINAL KAYIPSIZ NÖBETİ — takas yüzeyinde likidasyon YOKTUR (2026-08-23, GEREK-0869)
- `numbers/terminal_rotasi_guard.py` — coding: utf-8 --
- `numbers/teslim_toreni_durustluk_guard.py` — TESLİM TÖRENİ DÜRÜSTLÜĞÜ — oyunun EN PAHALI anı nöbetsizdi (PK-compliance-33)
- `numbers/the_road_guard.py` — THE ROAD NÖBETİ — seremoni ve kırılma SUNUCUDAN gelir, istemci ÇIKARMAZ (F04, 2026-09-10)
- `numbers/tier_merdiveni_guard.py` — TIER MERDİVENİ NÖBETİ — bir item her ekranda aynı rengi taşısın (2026-08-24)
- `numbers/tipografi_alfabesi_guard.py` — coding: utf-8 --
- `numbers/tme_cta_rotasi_guard.py` — coding: utf-8 --
- `numbers/tme_hero_sesi_guard.py` — TME HERO SESİ NÖBETİ — VoiceOver durumu TEK CÜMLEDE duyar (anayasa 'VoiceOver hero' kuralı, 2026-09-10)
- `numbers/toren_gating_kapsami_guard.py` — TÖREN GATING KAPSAMI — bir tören host'u protokolün DIŞINDA doğamaz (PK-gorsel-15).
- `numbers/toren_sabitligi_guard.py` — TÖREN SABİTLİĞİ NÖBETİ — satın alma törenleri ŞANS ÜRETMEZ, SÖZÜ AYNALAR
- `numbers/toren_yaz_oku_guard.py` — TÖREN BAYRAĞI NÖBETİ — exclusion protokolü YARIM kalamaz (2026-08-22)
- `numbers/trauma_sozlugu_guard.py` — TRAUMA SÖZLÜĞÜ NÖBETİ — sarsıntı merdiveni tek kaynaktan gelir (2026-08-25)
- `numbers/tus_grameri_guard.py` — coding: utf-8 --
- `numbers/uc_duyu_guard.py` — ÜÇ DUYU NÖBETİ — kazanım ANI göz + kulak + dokunuş taşır (2026-09-10)
- `numbers/unvan_muhru_guard.py` — KAZANIM MÜHRÜ NÖBETİ — tahtadaki unvan KÖKENİNİ taşır (21.6, 2026-09-10)
- `numbers/ust_bar_okunabilirlik_guard.py` — ÜST BAR OKUNABİLİRLİK SÖZLEŞMESİ — yorumdan KAPIYA (indeks 26.13 · PK-teknik-14).
- `numbers/ustalik_ekseni_guard.py` — USTALIK EKSENİ NÖBETİ — "kazanılmışlık dünyayı yükseltir" (2026-08-24)
- `numbers/uyum_bagimlilik_guard.py` — UYUM BAĞIMLILIK NÖBETİ — üçüncü-taraf SDK yasağı · FirebaseAnalytics linksiz · gizlilik manifesti ·
- `numbers/uyum_okunurlugu_guard.py` — UYUM OKUNURLUĞU NÖBETİ — bildirim OKUNMUYORSA bildirim değildir (21.237).
- `numbers/uyum_yuzeyleri_guard.py` — UYUM YÜZEYLERİ NÖBETİ — Binance atfı · grafik uyarısı · giriş kapısı · mağaza cümlesi · vitrin determinizmi (2026-09-10)
- `numbers/uzak_bayrak_guard.py` — UZAK BAYRAK NÖBETİ — sunucu bayrağına bağlı yüzey derleme sabitiyle AÇIK KALAMAZ (19.7, 2026-09-10)
- `numbers/vip_vitrin_guard.py` — VIP VİTRİNİ NÖBETİ — İÇ-A10 (2026-09-04)
- `numbers/vitrin_seyirci_guard.py` — coding: utf-8 --
- `numbers/vitrin_slot_tavani_guard.py` — coding: utf-8 --
- `numbers/vitrin_sozlesmesi_guard.py` — coding: utf-8 --
- `numbers/voiceover_kumanda_guard.py` — VOICEOVER KUMANDA NÖBETİ — her dokunuş yüzeyi kör oyuncuya da bir şey SÖYLER (15.4 · 15.1, 2026-09-10)
- `numbers/ws_sozlugu_guard.py` — WS SÖZLÜĞÜ NÖBETİ — telefonun abone olduğu her konu sunucunun sözlüğünde VAR (19.1 · D.1, 2026-09-10)
- `numbers/yankili_cumle_guard.py` — YANKILI CÜMLE NÖBETİ — aynı yüzeyde bir cümle ötekinin ÖNEKİ olamaz.
- `numbers/yas_kapisi_guard.py` — YAŞ KAPISI NÖBETİ — istemci eşiği TEK, 17 ve yerelleştirilmiş (2026-09-04, F18.1)
- `numbers/yazi_rolu_guard.py` — coding: utf-8 --
- `numbers/yokluk_sifir_degil_guard.py` — YOKLUK SIFIR GİBİ GÖRÜNEMEZ — ekran nöbeti.
- `numbers/yon_sozlugu_guard.py` — YÖN SÖZLÜĞÜ NÖBETİ — GEREK-0078 (2026-08-24)
- `numbers/yutan_dusus_guard.py` — YUTAN DÜŞÜŞ — başarısızlık, başarı gibi görünüyor (A7 geniş hâl, 2026-09-15).
- `numbers/yuzde_yuz_yol_dogrulugu_guard.py` — «%100 BİR YOL HEP VAR» İDDİASI SUNUCUDA HÂLÂ DOĞRU MU? (PK-dil-12)
- `numbers/yuzey_an_guard.py` — YÜZEY an NÖBETİ — envanterdeki her yüzeyin bir ANLAMI olsun
- `numbers/zincir_atmosferi_guard.py` — ZİNCİR ATMOSFERİ NÖBETİ — giriş zincirinin gökyüzü TEKTİR
- `numbers/zincir_koprusu_guard.py` — ZİNCİR KÖPRÜSÜ NÖBETİ — her tören bir sonraki halkayı adlandırır (2026-08-24)
- `numbers/zincir_yazim_guard.py` — "CHAIN" ÇİFT-YAZIM NÖBETİ — bir kelime, üç anlam, tek oyun-içi sözlük (İÇ-B6 · indeks:2.6, 2026-09-10)
- `perf/kok_kabuk_normalize_guard.py` — coding: utf-8 --
- `perf/offscreen_census.py` — OFFSCREEN PASS SAYIMI — "174 shadow" HAM SAYISINI SINIFLANDIRIR.
- `perf/pazar_tazeleme_guard.py` — PAZAR TAZELEME NÖBETİ — periyodik force-refresh KOŞULSUZ olamaz
- `perf/promotion_guard.py` — PROMOSYON NÖBETİ — 120Hz izni + Release optimizasyonu REGRESYON KİLİDİ
- `perf/root_purity_guard.py` — KÖK SAFLIĞI NÖBETİ — AttributeGraph donma deseni KÖKTE YASAK
- `perf/ses_kanal_guard.py` — coding: utf-8 --
- `perf/tap_yolu_guard.py` — coding: utf-8 --
- `perf/yon_haptigi_guard.py` — coding: utf-8 --
- `storekit/catalog_parity.py` — KATALOG PARİTESİ — .storekit ↔ sunucu kanonik fiyat listesi (2026-08-21)
- `storekit/cta_fiyat_bosluk_guard.py` — CTA FİYAT-BOŞLUK NÖBETİ — fiyat BASAN satın-alma butonu, fiyat YOKKEN kapanır
- `storekit/cta_sku_yukleme_guard.py` — CTA ↔ SKU YÜKLEME NÖBETİ — fiyat SORAN ekran, ürünü YÜKLEMELİ de (2026-08-22)
- `storekit/deneme_vaadi_kapisi_guard.py` — DENEME VAADİ KAPISI — "7 gün ücretsiz" cümlesi TEK kapıdan geçer.
- `storekit/free_trial_parity.py` — FREE TRIAL PARİTESİ — .storekit yerel yapılandırması ↔ ASC gerçeği (2026-08-22)
- `storekit/iap_contract_guard.py` — IAP TAŞIYICI SÖZLEŞME NÖBETİ — satın alma hattının dört çivisi (2026-08-22)
- `storekit/rail_product_guard.py` — ÖLÜ TEKLİF KARTI NÖBETİ — ray, olmayan bir ürüne kart çizemez (2026-08-21)
- `storekit/storekit_kimlik_guard.py` — STOREKIT KİMLİK NÖBETİ — .storekit içinde ÇAKIŞAN internalID (2026-08-23)
- `yesil_kapsami_guard.py` — YEŞİLİN KAPSAMI — bir nöbet NE ÖLÇTÜĞÜNÜ söylemeden "temiz" diyemez.

### Sunucu nöbet aletleri — 33

- `asili_tabela_mutasyon.py` — coding: utf-8 --
- `av-defteri-mutasyon.sh` — AV DEFTERİ NÖBETİ — mutasyon koşumu.
- `av_defteri_hunt_mutasyon.py` — AV DEFTERİ (THE HUNT) — mutasyon koşumu (2026-09-12 · 21.19).
- `ciplak-zincir-mutasyon.sh` — ÇIPLAK ZİNCİR (BARE CHAIN) NÖBETLERİ — mutasyon koşumu (2026-09-11).
- `ciplak_zincir_centik_mutasyon.py` — ÇIPLAK ZİNCİR ÇENTİĞİ — mutasyon koşumu (2026-09-12 · 21.17).
- `deneme-ve-dusus-defteri-ayna-uret.ts` — THE PROVING — iOS AYNASI ÜRETİCİSİ.
- `deneme-ve-dusus-defteri-mutasyon.sh` — THE PROVING (SINANMA DEFTERİ) NÖBETİ — mutasyon koşumu.
- `dusus_defteri_mutasyon.sh` — SINANMA DEFTERİ — MUTASYON SINAVI (THE PROVING · 2026-09-12)
- `duzen-defteri-mutasyon.sh` — DÜZEN DEFTERİ (THE ARRAY) — MUTASYON KOŞUSU
- `envanter-haritasi-mutasyon.sh` — ENVANTER HARİTASI (THE MAP) NÖBETİ — mutasyon koşumu (2026-09-11).
- `envanter-kanal-mutasyon.sh` — ENVANTER KANAL HARİTASI NÖBETİ — mutasyon koşumu.
- `garanti-yolu-mutasyon.sh` — GARANTİ YOLU NÖBETİ — mutasyon koşumu.
- `gun-defteri-mutasyon.sh` — GÜN DEFTERİ NÖBETİ — mutasyon koşumu.
- `gunluk-kota-mutasyon.sh` — GÜNLÜK KOTA GÖRÜNÜRLÜĞÜ NÖBETİ — mutasyon koşumu.
- `hat_ocagi_mutasyon.py` — coding: utf-8 --
- `kavsak_esik_mutasyon.sh` — KAVŞAK EŞİK ÖLÇEĞİ NÖBETİ — mutasyon koşumu.
- `kayit-salonu-mutasyon.py` — KAYIT SALONU — MUTASYON KOŞUCUSU
- `kazanim_izi_mutasyon.py` — KAZANIM İZİ TAŞIMA — mutasyon koşumu (2026-09-12 · 21.24).
- `keep-mutasyon.sh` — THE KEEP (toplama hattı) NÖBETİ — mutasyon koşumu.
- `koken-sicili-mutasyon.sh` — KÖKEN SİCİLİ — sunucu ↔ iOS etiket sözleşmesi nöbeti · mutasyon koşumu (2026-09-10)
- `koken_muhru_mutasyon.sh` — KÖKEN MÜHRÜ — MUTASYON SINAVI (indeks:21.6, tür: item-ailesi)
- `kul-rafi-mutasyon.sh` — KÜL RAFI NÖBETİ — mutasyon koşumu.
- `kullanim_yaldizi_mutasyon.sh` — KULLANIM YALDIZI NÖBETİ — mutasyon bataryası.
- `kunye_mutasyon.py` — KÜNYE NÖBETİ — MUTASYON KOŞUCUSU
- `ortak-kos-sinav.sh` — ORTAK ALETİN KENDİ SINAVI — karar fonksiyonu da bir KAPIDIR, o da sınanır.
- `ortak-kos.sh` — MUTASYON KOŞUCULARININ ORTAK ALETİ — çıpa tekliği + koşamayan süit
- `paralel-kulvar-mutasyon.sh` — PARALEL KULVAR — MUTASYON KOŞUSU (M7/M8: YASA-12 · M9: YASA-13 · M10: YASA-14 · M11: YASA-2, 2026-09-11)
- `sahte-rakip-kalkani-mutasyon.sh` — SAHTE RAKİP KALKANI — mutasyon koşumu.
- `sefer-yolu-mutasyon.sh` — SEFER YOLU — mutasyon sınavı (2026-09-12)
- `set-merdiveni-mutasyon.sh` — SET MERDİVENİ NÖBETİ — mutasyon koşumu (21.6 · 2026-09-11 · 3. tur).
- `seyirci_mutasyon.py` — coding: utf-8 --
- `tally-kasasi-mutasyon.sh` — ÇETELE KASASI — MUTASYON SINAVI
- `yemin-penceresi-mutasyon.sh` — YEMİN PENCERESİ NÖBETİ — mutasyon koşumu.

---

## 8 · ÜRETİM GEREKEN İÇERİKLER — 36 aday · 26 paket · 375 alt-faz (298 açık)

> Nereden sayıldı: F21 üretim hattı günlüğü · `ContentPacks/` · `~/.claude/plans/fazlar/00-INDEKS.md` (TABLO 1)


### F21 içerik adayları — 36

| aday | tür | kazanım kanalı | üretim | ilke |
|---|---|---|---|---|
| **dogustan-derece** | yeni-sistem | RED — Dört ölçümle reddedildi; hiçbiri fikir değil, dosya:sembol. ① PREMİS ÖLÇÜMLE ÇÜRÜDÜ: aday 'oyuncu 41 kalemi tarar, çünkü her eşya birbirini… | — | Bir eşyanın DERECESİ (doğuştan, emekle değişmez) ile KADEMESİ (kazanılan) iki AYRI eksendir ve asla birbirine karışmaz — bu yüzden 'nadir bir şey buldum' ile 'çok çalıştım' referansta iki farklı duyg… |
| **kul-rafi** | yeni-sistem | GEÇTİ | KISMEN, KISMEN, PARK-OLCUM | Hiçbir düşüş ölü değildir — referansta her eşyanın bir ÇIKIŞI vardır: fazlalık bozulur, bozulan başka bir hattın yakıtı olur. Tekrar gelen kazanım bir hayal kırıklığı değil bir ara maddedir. |
| **envanter-haritasi** | yeni-sistem | GEÇTİ | URETILDI, PARK-OLCUM, PARK-OLCUM | Her eşya kendi KANALINI kendi künyesinde yazar; böylece envanter bir depo olmaktan çıkıp oynanmamış alt sistemlerin haritasına döner. Sahip OLUNMAYAN kalem gizlenmez — görünür durur ve şartını söyler. |
| **set-merdiveni** | item-ailesi | GEÇTİ | PARK-OLCUM, PARK-OLCUM, PARK-OLCUM | Set tamamlama bir ANAHTAR değil bir MERDİVENDİR: referansta koleksiyonun her kademesi kendi kilidini açar ve bir sonraki kilit şartıyla birlikte GÖRÜNÜR durur. Tek bir 5/5 ödülü, ilk dört parçayı anl… |
| **kanit-kozmetikleri** | kozmetik-koleksiyon | GEÇTİ | URETILDI, PARK-OLCUM | Kozmetik, referansta TEK bir raf değil BİRDEN ÇOK bağımsız raftır; her rafın kendi doluluk sayacı ve kendi besleyicisi vardır. Aynı varlık iki ayrı hatta koleksiyonlaşabilir (profil hâli ↔ savaş hâli… |
| **kunye-uc-blok** | item-ailesi | GEÇTİ | URETILDI, PARK-OLCUM | Referansta bir eşyanın künyesi bir REKLAM değil bir SÖZLEŞMEDİR: ne yaptığı, kilitli olanın şartı ve karşılığı aynı kartta, sayıyla yazılıdır. Vaat edilen her satırın arkasında işleyen bir dal vardır… |
| **sabit-tabela-tezgahi** | yeni-sistem | GEÇTİ | PARK-OLCUM | Oynayarak biriken fazlalık, ÖNCEDEN İLAN EDİLMİŞ sabit bir tabelayla ve kişiye özel bir kota dolana kadar istenen kaleme çevrilir; sıralama ödülü bunun ÜSTÜNE kalır, yerine değil. |
| **beyan-edilen-ceza** | yeni-sistem | GEÇTİ | — | Zorluğu oyun değil OYUNCU kurar: seans başlamadan kendi eline bir ceza koyar, sunucu o cezayı ZATEN ölçtüğü alanlarla doğrular, kazanım cezanın ağırlığıyla ölçülür. |
| **sifirlanmayan-defter** | yeni-sistem | GEÇTİ | — | Günlük ve haftalık ritmin ALTINDA hiç sıfırlanmayan üçüncü bir katman durur: yüzlerce adımlık ömür-boyu sayaçlar ve her basamakta gerçekten ödeyen bir düğüm. |
| **tek-hedef-ilani** | item-ailesi | RED — ÜÇ bağımsız sebep, her biri tek başına yeterli. 1) DARALTILACAK HAVUZ YOK. Adayın saydığı üç teslim noktasının ikisi (sezon kademesi kesesi… | — | Oyuncu tek bir hedef ilan eder; oyun onu hatırlar ve KAZANILMIŞ ödül teslim noktalarını (kese · kademe · zincir) o ailenin etrafında daraltır — düşüş oranına hiç dokunmadan. |
| **gucten-ayrik-gorunum-eksenleri** | kozmetik-koleksiyon | RED — ① KANAL EKSENİ ADRESLEYEMİYOR — adayın kendi ilkesi "her parça kendi kazanım kanalını taşır"; oysa canlı iki tekrarlı kanal da tüm tüketilm… | — | Görünüm, GÜÇTEN AYRI kendi ekseninde toplanır; her parça kendi kazanım kanalını taşır ve kazanılmış olan ile satın alınan asla aynı görsel dili konuşmaz. |
| **deneme-ve-dusus-defteri** | yeni-sistem | GEÇTİ | — | Her ıska, her likidasyon, her yenilgi bir SATIR yazar; oyuncu ilan edilen oranla kendi gerçekleşenini karşılaştırabildiği için kayıp adil hissedilir ve bir sonraki deneme tahminle değil kanıtla kurul… |
| **kavsak-sinavi** | yeni-sistem | GEÇTİ | — | Bir ilerleme rayında birikim RİTMİ verir ama rayın her N'inci düğümü birikimle değil ölçülen TEK bir beceriyle açılır — kademe bir bekleyişin değil bir kanıtın sonucudur. |
| **gun-defteri** | yeni-sistem | GEÇTİ | — | Her sayacın HANGİ SAATE bağlı olduğu ve bugünkü kotasının nerede durduğu açıkça yazılır; dört ritim (gün · hafta · sezon · KALICI) ayrı ayrı adlandırılır ve kalıcı katmanın sıfırlanmadığı ekranda söy… |
| **omurluk-mertebe** | yeni-sistem | RED — ÜÇ SEBEP, üçü de ölçümle. (1) İKİZ — defter zaten canlı. Aday "bizde böyle bir sayı YOK" premisiyle kuruluyor; ölçüm bunu çürüttü: Mind Lea… | — | Tüm emeği sıfırlanmayan TEK bir sayıya toplayan hesap mertebesi; her basamak GÜÇ değil ERİŞİM/KAPASİTE açar ve satın alma bu deftere asla yazmaz. |
| **kilit-anahtar-agi** | yeni-sistem | GEÇTİ | — | Bir sistemdeki ilerleme başka bir sistemin AÇIK YAZILI anahtarıdır — her kilit kendi anahtarını ve o anahtarın ilerleme çubuğunu (X/Y) ekranda söyler. |
| **kazanim-dolabi** | kozmetik-koleksiyon | GEÇTİ | — | Kilitli karo GİZLENMEZ; tam görünür durur ve üstünde TAM anahtarı yazar — kazanılan ile satın alınan aynı dolapta durur ama asla aynı görsel dili konuşmaz. |
| **koken-muhru** | item-ailesi | GEÇTİ | — | Kazanım ekranın değil EŞYANIN özelliğidir — her eşya nasıl geldiğini kalıcı olarak taşır ve aynı eşyanın satın alınmış kopyası o mührü asla taşımaz. |
| **kazanim-muhru** | yeni-sistem | GEÇTİ | URETILDI, URETILDI | Kozmetik ızgarası her karoya TEK bir durum satırı basar ("Unlocked / In Use") ve o satır kalemin NEREDEN geldiğini taşımaz — referans kazanılanla satın alınanı KONUMDA ayırıyor (dükkân ≠ dolap), DİLD… |
| **gorunum-slotu** | yeni-sistem | GEÇTİ | URETILDI, PARK-OLCUM | Görünüm AYRI BİR SLOTTUR, gücün yan ürünü değil. Referansın çekirdek cümlesi: kimliği GÜCE DOKUNMADAN görünür kılar — savaş görünümü (Skin) ekipmandan bağımsız seçilir, aynı varlık profilde (Sprite) … |
| **dolap-sahiplik-defteri** | kozmetik-koleksiyon | RED — Aday dört kategori öneriyor; kapıdan hiçbiri sağ çıkmıyor. ① AVATAR — KANAL YOK, ÜSTELİK KİLİT DE YOK. Sunucu her avatarı herkese servis ed… | — | Dolapta her kalem KALICI bir sahipliktir: bir kez açılınca serbestçe takılıp çıkarılır, ikinci kez bedel istemez; kategori başına doluluk (1/2 · 4/8 · 1/3) ve kilitli karonun KOŞULU görünür kalır — h… |
| **vitrine-seyirci** | yeni-sistem | GEÇTİ | PARK-OLCUM, URETILDI | Kozmetik, BAŞKALARININ göreceği her sosyal satırda taşınır — arkadaş listesi, sohbet, sıralama, podyum. Vitrini değerli yapan şey bedeli değil SEYİRCİSİDİR; görünürlük satılmaz, kazanılır. |
| **toplama-hatti** | yeni-sistem | GEÇTİ | PARK-OLCUM, KISMEN | Koleksiyon eylemleri tek bir KALICI puan hattını besler; hat çok basamaklı, GERİ SAYIMSIZ ve "grand prize is always available" — hedef hep açık, zaman baskısı yok, bugün ulaşmayan yarın ulaşır. |
| **kazanim-sicili** | kozmetik-koleksiyon | GEÇTİ | URETILDI, KISMEN | Tamamlanan koleksiyon KALICI bir rafta durur ve raf BOŞKEN bile hedefi gösterir: altın spot ışıklı kaide + "henüz hiç kazanılmadı" cümlesi. Tören bir ANDIR; sicil o anın KANITIDIR — kazanım bir andan… |
| **koken-sicili** | yeni-sistem | GEÇTİ | URETILDI, URETILDI | Her nesne KENDİ KÖKENİNİ üstünde taşır ve o köken bir metin değil bir KAPIDIR — böylece envanter, oyuncunun hiç oynamadığı sistemlerin ilan panosuna dönüşür. |
| **kullanim-yaldizi** | item-ailesi | GEÇTİ | PARK-OLCUM | Aynı nesne İKİ BAĞIMSIZ hatta ilerler: SAHİPLİK ayrı, KULLANIM USTALIĞI ayrı — tek bir yeni nesne üretmeden koleksiyonun derinliği ikiye katlanır. |
| **durus-yemini** | yeni-sistem | GEÇTİ | KISMEN | Zorluğu oyuncu KENDİ ELİYLE kurar ve ödül zorlukla değil SEÇİLEN zorlukla gelir — aynı seans, oyuncunun beyan ettiği kısıtla ikinci kez okunur. |
| **durus-hafizasi** | yeni-sistem | GEÇTİ | — | Aynı nesnelerden İKİNCİ MERTEBE bir nesne doğar: kombinasyonun kendisi adlandırılabilir, saklanabilir, taşınabilir bir varlık olur — katalog, tek yeni parça üretilmeden büyür. |
| **paralel-kulvar** | yeni-sistem | GEÇTİ | — | Tek liste tek kaybetme yoludur; aynı emek N ayrı eksende ölçülürse N kazanma yolu doğar — ve her tabloda oyuncunun satırı SABİT durur, mesafe SAYIYA döner. |
| **odul-rotasi** | yeni-sistem | RED — ÜÇ SEBEP; ikincisi bayraktan bağımsız ve tek başına yeter. (1) KANAL KARANLIK. Sezonun verisi prod'da canlı ama oyuncu yüzeyi SEASONENABLED… | — | Aynı ödül kütlesi, oyuncunun kendi dizdiği sırayla iki kat değerli olur — merdiven aynı kalır, üstünden akan içeriği oyuncu seçer. |
| **hazirlik-odasi** | yeni-sistem | GEÇTİ | KISMEN, KISMEN | Sonucun sahibi oyuncudur çünkü karar çekirdeğe GİRMEDEN ÖNCE verilir — kayıp 'zayıfım' değil 'yanlış kurdum' diye okunur, yani öğretir. |
| **sefer-hatti** | yeni-sistem | GEÇTİ | URETILDI, PARK-OLCUM | Oynanmayan varlık ekonomiye katkı üretir — ama ancak sahadan ÇEKİLEREK: her yerleştirme aktif güçten gerçek bir feragat, karşılığı saat başına akan ve KADEME KADEME yükselen bir orandır. |
| **kayit-salonu** | yeni-sistem | GEÇTİ | URETILDI, KISMEN | Yenilgi veriye çevrilir: oyuncu bir sonraki denemeye tahminle değil KANITLA girer — ve o kanıt zaten ölçülmüş olanın sahibine geri verilmesidir. |
| **hat-ocagi** | yeni-sistem | GEÇTİ | URETILDI, URETILDI | Yatırım TEK bir varlığa değil onun AİLESİNE yapılır; merkez bir çekirdek ailelerin TAVANINI açar ve her yatırım bedelsiz geri alınabilir — yanlış dağıtım korkusu mekanikten kaldırılır. |
| **kavsak-haritasi** | yeni-sistem | GEÇTİ | PARK-OLCUM, KISMEN | İlerleme bir listede değil bir HARİTADA durur; harita çatallanır ve çatalda seçmek bir şeyden VAZGEÇMEKTİR — üstelik çatalı açan şey zaman ya da para değil, geçilen bir sınavdır. |
| **av-defteri** | yeni-sistem | GEÇTİ | URETILDI | Rastgeleliğin üstüne oyuncunun kendi iradesi konur ve NİYET KAYDEDİLİR: hedef işaretlenir, ödül rayı oyuncunun kendisi tarafından dizilir, ve elde edilemeyen şey bile ödül değil PUSULA olur. |

### İçerik paketleri — 26

- **anteroom** — THE ANTEROOM — İÇERİK PAKETİ (2026-09-10) · durum: `(yazılı değil)`
- **av-defteri** — THE HUNT (AV DEFTERİ) — içerik paketi · 21.6 yeni-sistem · 2026-09-10/11 · durum: `(yazılı değil)`
- **bushido** — BUSHIDŌ İÇERİK PAKETİ — Ryu Etkisi Ajan Hattı Çıktısı (2026-07-19) · durum: `(yazılı değil)`
- **deneme-ve-dusus-defteri** — THE PROVING (SINANMA DEFTERİ) — içerik paketi · 21.6 yeni-sistem · 2026-09-11 · durum: `(yazılı değil)`
- **durus-hafizasi** — THE FOOTING — içerik paketi (durus-hafizasi) · durum: `(yazılı değil)`
- **envanter-haritasi** — ENVANTER HARİTASI — içerik paketi (2026-09-10 · F21.6 · yeni-sistem) · durum: `(yazılı değil)`
- **gorunum-slotu** — GÖRÜNÜM SLOTU — "HÂLİNİ KUŞAN" · içerik paketi (2026-09-10 · indeks 21.6 · tür: yeni-sistem) · durum: `(yazılı değil)`
- **gun-defteri** — THE DAY LEDGER (GÜN DEFTERİ) — içerik paketi · 21.6 yeni-sistem · 2026-09-11 · durum: `(yazılı değil)`
- **hat-ocagi** — LINE DEPTH — HAT DERİNLİĞİ · içerik paketi (2026-09-10 · indeks 21.6 · iç ad hat-ocagi) · durum: `(yazılı değil)`
- **kanit-kozmetikleri** — KANIT KOZMETİKLERİ — PROOF COSMETICS · içerik paketi (2026-09-10 · indeks 21.6 · tür: kozmetik-koleksiyon) · durum: `(yazılı değil)`
- **kavsak-haritasi** — THE INTERCHANGE + THE ATLAS — içerik paketi (2026-09-10/11 · hat 21.6 · kavsak-haritasi) · durum: `(yazılı değil)`
- **kavsak-sinavi** — THE TOLL AHEAD (İLERİDEKİ GİŞE) — içerik paketi · 21.6 yeni-sistem · 2026-09-11 · durum: `(yazılı değil)`
- **kayit-salonu** — KAYIT SALONU — THE RECORD HALL · İÇERİK PAKETİ (①②③ + NÖBET + MUTASYON) · durum: `(yazılı değil)`
- **kazanim-dolabi** — THE PROOF LOCKER — kazanım dolabı içerik paketi · durum: `(yazılı değil)`
- **kazanim-muhru** — KAZANIM MÜHRÜ — THE EARNED SEAL · içerik paketi (2026-09-10 · indeks 21.6 · tür: yeni-sistem) · durum: `(yazılı değil)`
- **kazanim-sicili** — PROOF SHELF — KAZANIM SİCİLİ · içerik paketi (2026-09-10 · tür: kozmetik-koleksiyon) · durum: `(yazılı değil)`
- **kilit-anahtar-agi** — THE WAY IN — kilit/anahtar ağı içerik paketi · durum: `(yazılı değil)`
- **koken-sicili** — KÖKEN SİCİLİ — THE ORIGIN GATE · içerik paketi (2026-09-10 · indeks 21.6 · tür: yeni-sistem) · durum: `(yazılı değil)`
- **kul-rafi** — THE ASH SHELF (KÜL RAFI) — İÇERİK PAKETİ (2026-09-11 · tür: yeni-sistem · kanal: LFA DROP) · durum: `PARK-OLCUM`
- **kunye-uc-blok** — KÜNYE — ÜÇ BLOK · THE CARD IS A CONTRACT — içerik paketi (2026-09-10/11 · 21.6 · item-ailesi) · durum: `(yazılı değil)`
- **paralel-kulvar** — PARALEL KULVAR — HIGH WATER · içerik paketi · durum: `(yazılı değil)`
- **sefer** — THE OUTBOUND (SEFER) — İÇERİK PAKETİ (2026-09-10 · indeks 21.6 · tür: yeni-sistem) · durum: `PARK-UC`
- **set-merdiveni** — SET MERDİVENİ — içerik paketi (2026-09-10 · indeks 21.6) · durum: `(yazılı değil)`
- **sifirlanmayan-defter** — WHAT REMAINS — sıfırlanmayan defter (içerik paketi) · durum: `(yazılı değil)`
- **toplama-hatti** — THE TALLY / ÇETELE — toplama hattı · içerik paketi (2026-09-10 → 11 · indeks 21.6 · tür: yeni-sistem) · durum: `(yazılı değil)`
- **vitrin-seyirci** — THE WITNESS — VİTRİNE SEYİRCİ · içerik paketi (2026-09-10 · indeks 21.6 / 6.30 · tür: yeni-sistem) · durum: `(yazılı değil)`

### Alt-fazlar — 375 · durum dağılımı

- ÖLÇÜLMEDİ: **263**
- KANITLI·KOD İNMİŞ: **54**
- AÇIK: **23**
- İNMİŞ: **11**
- diğer: **11**
- KANITLI: **6**
- KOD İNMİŞ: **5**
- KAPANDI-KARARLA: **1**
- PARK: **1**

### Açık alt-fazlar — 298 (ÖLÇÜLMEDİ · AÇIK · PARK · READER-EL)


**F00 · ZEMİN — (oyuncu görmez, Reader görür)**

- `0.12` [ÖLÇÜLMEDİ] 131 yüzey × sınıf sahiplik turu — sahipsiz 23 · dil sınıfsız 54 · 47 rota · cover/dialog sınıf yasası
- `0.17` [ÖLÇÜLMEDİ] envanter kova hijyeni — ACIK listesinde 44 CLOSED verdict; READER 206'nın 187'si BLOCKED/STALE/ÖLÇÜM/SKILL (READER-EL 1…
- `0.2` [ÖLÇÜLMEDİ] anayasa teknik bandı (705 kural)
- `0.3` [ÖLÇÜLMEDİ] surec+doktrin (1.329)
- `0.4` [ÖLÇÜLMEDİ] dil+gorsel+skill-hukmu (848)
- `0.5` [ÖLÇÜLMEDİ] her KAPI-VAR mutasyon-kanıtlı
- `0.6` [ÖLÇÜLMEDİ] 471 açık envanter kaleminin route damgası
- `0.7` [ÖLÇÜLMEDİ] 30 yetim + 28 kırık atıf
- `0.9` [ÖLÇÜLMEDİ] 9. sınıf skill-hukmu (115 gerek) sınıflandırılır
- `0.10` [ÖLÇÜLMEDİ] üç talebin bağlamı okunur (07 · 26 · 27)

**F01 · GÖRÜNÜRLÜK — "Burada ne var, ne kazanabilirim?"**

- `1.3` [diğer] üç ölü sıralama hattı kapatılır
- `1.5` [diğer] quest ışınlanma tuşu (QuestDefinition.route)
- `1.11` [AÇIK] 🔴 A3 sunucu yarısı — leaderboard.service.ts case 'dailychallenge'/'achievements'/'wallet' + getEmptyLeaderboard STUB ka…
- `1.12` [AÇIK] streak tutorial ikizi — StreakTutorialSheet streak.tut.frames. hâlâ Bronze/Silver/Gold/Diamond öğretiyor (rozetler artı…

**F02 · YAZILACAK DİL — "Bu nesnenin bir hikâyesi var."**

- `2.1` [ÖLÇÜLMEDİ] 41 relic lore'un TR ikizi (82 anahtar)
- `2.2` [ÖLÇÜLMEDİ] 26 görünmez item için edinme cümlesi (52 anahtar)
- `2.3` [ÖLÇÜLMEDİ] Sezon 2 ödül rayı içerik planı
- `2.4` [ÖLÇÜLMEDİ] Daily Challenge metni gerçeğe çekilir
- `2.5` [ÖLÇÜLMEDİ] HXP kazanım tablosu sunucudan (drift kapısı)
- `2.6` [ÖLÇÜLMEDİ] "Chain" çift-yazım kapısı + tanım

**F03 · SEKİZ YÜZEY COPY PROGRAMI — "Her ekran bana bir şey s…**

- `3.10` [ÖLÇÜLMEDİ] AN-0 copy — Onboarding 8 cümle · VerifyEmail · Welcome karuseli (hızlanma satışı ÇIKAR, Aşama-5 dili)
- `3.11` [ÖLÇÜLMEDİ] DropMultiplierLocked banner EN+TR + kilit dili (LOCKED) grep kapısı
- `3.13` [diğer] Vault provizyon satırı — İKİ BELGELİ KARAR ARASINDA GERİLİM (SKILL): aynı cümle 2026-08-13'te InsufficientBalanceSheett…
- `3.16` [ÖLÇÜLMEDİ] LFA koç havuzu tekilleştirme (K4: EN-kanonik, ikizler silinir) · eşik-anı tetiği (%18 zar değil) · kural-kitabı alıntıs…
- `3.17` [ÖLÇÜLMEDİ] konum cümlesi + P1X kuyruğu TEK KANON — 8 hedef yüzey, EN=TR aynı şeyi söyler
- `3.0` [ÖLÇÜLMEDİ] ön koşul katı (kod; hiçbir metin bundan önce yazılmaz)
- `3.1` [ÖLÇÜLMEDİ] PackReveal (8 kalem)
- `3.2` [ÖLÇÜLMEDİ] Quantum Forge (25)
- `3.3` [ÖLÇÜLMEDİ] Tutorials ForgeTutorial→TierSystem (65)
- `3.4` [ÖLÇÜLMEDİ] IdentityClaim (21)
- `3.5` [ÖLÇÜLMEDİ] StreakHub (41)
- `3.6` [ÖLÇÜLMEDİ] LFA Rank (20)
- `3.7` [ÖLÇÜLMEDİ] PnlInfoCard uygulaması (9)
- `3.8` [ÖLÇÜLMEDİ] RewardedAds (16 — EN SON, bilerek)

**F04 · MERDİVEN / STREAK — "Tırmanıyorum, sonu var."**

- `4.1` [ÖLÇÜLMEDİ] ödül sınıfı kararı (materyal ödül YOK)
- `4.2` [ÖLÇÜLMEDİ] basamaklar — her sayının kaynağı
- `4.3` [ÖLÇÜLMEDİ] 1↔7 arası basamak yoktur
- `4.4` [ÖLÇÜLMEDİ] 316/640/1000 sökülür
- `4.5` [ÖLÇÜLMEDİ] beş merdiven çelişkisi tekilleştirilir
- `4.6` [ÖLÇÜLMEDİ] iki streak defteri ayrılır
- `4.7` [ÖLÇÜLMEDİ] gerçek streak tahtasının üç kusuru
- `4.8` [ÖLÇÜLMEDİ] misafir musluğu (canlı kural ihlali)
- `4.9` [ÖLÇÜLMEDİ] canlı yanlış vaatler (copy borcu)
- `4.10` [ÖLÇÜLMEDİ] sunucu kırılmayı SÖYLER
- `4.11` [ÖLÇÜLMEDİ] kırılma kartı (dürüst kayıp, şantaj değil)
- `4.12` [ÖLÇÜLMEDİ] bildirim disiplini
- `4.13` [ÖLÇÜLMEDİ] tablolar (şema)
- `4.14` [ÖLÇÜLMEDİ] idempotency anahtarı
- `4.15` [ÖLÇÜLMEDİ] mühürleme
- `4.16` [ÖLÇÜLMEDİ] retro-unlock backfill
- `4.17` [ÖLÇÜLMEDİ] teslim boru hattı (sunucu-otoriter tören)
- `4.18` [ÖLÇÜLMEDİ] flag
- `4.19` [ÖLÇÜLMEDİ] fasada taşıma + copy EN+TR

**F05 · TME V5 — "Zihnim bir yerde duruyor ve onu görüyorum."**

- `5.1` [ÖLÇÜLMEDİ] R6 teknik RET'i kapanır
- `5.2` [ÖLÇÜLMEDİ] MOVEMENT birimi yüzeyi
- `5.3` [ÖLÇÜLMEDİ] PLAN (cuma 3 · +1 · tavansız)
- `5.4` [ÖLÇÜLMEDİ] MIND SCORE (taban 1)
- `5.5` [ÖLÇÜLMEDİ] 9 LİG (THE WANTING → ETERNITY WITNESS)
- `5.6` [ÖLÇÜLMEDİ] 14 MÜHÜR
- `5.7` [ÖLÇÜLMEDİ] DEBT — "paid in movement only, cannot be bought"
- `5.8` [ÖLÇÜLMEDİ] THE STANDING
- `5.9` [ÖLÇÜLMEDİ] T10 "zorluk bekçidir" + T11 "pencere bir kez açılır" namingLine'a
- `5.10` [ÖLÇÜLMEDİ] §7b sayı politikası (LEDGER LINE)

**F06 · KİMLİK — KARAKTER ve KOSTÜM — "Ben kimim?"**

- `6.38` [ÖLÇÜLMEDİ] B0 nötr hâl kapsam turu — doktrin kimliği okuyan 117 dosyada ?? nötr düşüşü ölçülür
- `6.1` [ÖLÇÜLMEDİ] P0 Highway Pass sözleşme onarımı
- `6.2` [ÖLÇÜLMEDİ] P1 prod gerçeği sorgusu
- `6.3` [ÖLÇÜLMEDİ] R1 rank ödülü çift-grant onarımı
- `6.4` [ÖLÇÜLMEDİ] R2 drop havuzu kimlik sızıntısı + otomatik GOLD pair'i
- `6.5` [ÖLÇÜLMEDİ] R3 doktrin seed gameId null
- `6.6` [ÖLÇÜLMEDİ] R4 canon cümlesi aşama 1
- `6.7` [ÖLÇÜLMEDİ] uygulama planı (önce commit)
- `6.8` [ÖLÇÜLMEDİ] skor invaryant testi
- `6.9` [ÖLÇÜLMEDİ] korkuluk metni runbook'a
- `6.10` [ÖLÇÜLMEDİ] isim kanonu denetimi + sözlük mührü
- `6.11` [ÖLÇÜLMEDİ] karakter loadout sheet
- `6.12` [ÖLÇÜLMEDİ] portre + köken damgası
- `6.13` [ÖLÇÜLMEDİ] kostüm şeridi
- `6.14` [ÖLÇÜLMEDİ] compile-flag + geri alma yolu
- `6.15` [ÖLÇÜLMEDİ] EN+TR aynı commit
- `6.16` [ÖLÇÜLMEDİ] 120Hz beyanı
- `6.17` [ÖLÇÜLMEDİ] referans/24 §6 teslimi
- `6.18` [ÖLÇÜLMEDİ] portreler (yalnız onay sonrası)
- `6.19` [ÖLÇÜLMEDİ] Regalia tablosu
- `6.20` [ÖLÇÜLMEDİ] UserRegalia
- `6.21` [ÖLÇÜLMEDİ] UserLoadout
- `6.22` [ÖLÇÜLMEDİ] CHECK kısıtı
- `6.23` [ÖLÇÜLMEDİ] regalia-no-numeric CI korkuluğu
- `6.24` [ÖLÇÜLMEDİ] seed
- `6.25` [ÖLÇÜLMEDİ] grantReward REGALIA dalı
- `6.26` [ÖLÇÜLMEDİ] rank ödülü
- `6.27` [ÖLÇÜLMEDİ] etkinlik ödülü
- `6.28` [ÖLÇÜLMEDİ] EFFORTMETRICS allowlist
- `6.29` [ÖLÇÜLMEDİ] order türetmesi
- `6.30` [ÖLÇÜLMEDİ] leaderboard seyirci yüzeyi
- `6.31` [ÖLÇÜLMEDİ] misafir kapısı
- `6.32` [ÖLÇÜLMEDİ] storefront-guard union'a 'regalia'
- `6.33` [ÖLÇÜLMEDİ] Order/kostüm çelişkisi
- `6.35` [ÖLÇÜLMEDİ] 4. kostüm + 2. karakter (≥%8 attach)
- `6.36` [ÖLÇÜLMEDİ] Pass premium şeridine kostüm (S3 kararı)
- `6.37` [ÖLÇÜLMEDİ] element/hayvan/robot (ayrı migration, ayrı karar)

**F07 · YENİ ANATOMİ — "Nereye gideceğimi biliyorum."**

- `7.21` [diğer] oda GİRİŞ PENCERESİ — varıştan 0.3 s sonra oda tuşuna dokunuş KAYIP, 1 s sınırda (6 koşunun 2'si geçti, 4'ü kayıp), 2 s…
- `7.23` [AÇIK] kural adayı: KÖK-seviyesi kabuk gövdesinde normalize çağrısı YASAK (gövde içinde UIKit pencere okuması SwiftUI güncelle…
- `7.2` [ÖLÇÜLMEDİ] EV kökü
- `7.3` [ÖLÇÜLMEDİ] ODA (kart büyüyerek açılır)
- `7.4` [ÖLÇÜLMEDİ] TERMINAL (ODA içinden)
- `7.5` [ÖLÇÜLMEDİ] MARKET (TEK KAPI)
- `7.6` [ÖLÇÜLMEDİ] PRO
- `7.7` [ÖLÇÜLMEDİ] TEK TUŞ ESC sözleşmesi
- `7.8` [ÖLÇÜLMEDİ] ÇEKMECE
- `7.9` [ÖLÇÜLMEDİ] BİLDİRİM
- `7.10` [ÖLÇÜLMEDİ] VİTRİN
- `7.11` [ÖLÇÜLMEDİ] TME SAHNE
- `7.12` [ÖLÇÜLMEDİ] STREAK HUB
- `7.13` [ÖLÇÜLMEDİ] Terminal segmentleri (CARAVAN·SIGNAL·ITEM)
- `7.14` [ÖLÇÜLMEDİ] ODA segmentleri (MINI·CLASSIC·LASER)
- `7.15` [ÖLÇÜLMEDİ] CHAIN COMPLETE + DROP ANI
- `7.16` [ÖLÇÜLMEDİ] 49 rotanın yerleşimi (MOD kuralı)
- `7.17` [ÖLÇÜLMEDİ] 16 törenin TÖR kuralı
- `7.18` [ÖLÇÜLMEDİ] katmanlı geri + canlıya iniş
- `7.19` [ÖLÇÜLMEDİ] üç açık karar (dojoHome · purchase iki kapı · gamesHub)

**F08 · ZİNCİR KAPSAMASI — "Gücüm nereden geliyor, görüyorum."**

- `8.1` [ÖLÇÜLMEDİ] L1 TÜREV yayılımı (%40)
- `8.2` [ÖLÇÜLMEDİ] L2 EŞİK adlandırma + kutlama (%25)
- `8.3` [ÖLÇÜLMEDİ] L3 OKUMA (breadcrumb/sigil/renk/ses, %25)
- `8.4` [ÖLÇÜLMEDİ] L4 TEK SAYAÇ (%10)
- `8.5` [ÖLÇÜLMEDİ] ZERO LAW envanteri (4 bloker)
- `8.6` [ÖLÇÜLMEDİ] MarketProvenanceLine rakam onarımı

**F09 · CANLI HATLAR — "Beni bekleyen bir şey var."**

- `9.1` [ÖLÇÜLMEDİ] etkinlik takvimi raf gibi
- `9.2` [ÖLÇÜLMEDİ] ilk canlı hat
- `9.3` [ÖLÇÜLMEDİ] eş zamanlı 2. ve 3. hat
- `9.4` [ÖLÇÜLMEDİ] hat üretim ritmi (cron)

**F10 · SOSYAL — "Yalnız değilim."**

- `10.1` [ÖLÇÜLMEDİ] arkadaş yüzeyi (uçlar canlı, iOS yok)
- `10.2` [ÖLÇÜLMEDİ] hediye
- `10.3` [ÖLÇÜLMEDİ] takas (Barter)
- `10.7` [diğer] kapsam dışı ~168 hata kodu — barter · clash · gift · invite aileleri HttpErrora HAM DİZE geçiyor ve iOS'ta cümleye çevr…

**F11 · TRAFİK VE GELİR — "Buraya nasıl geldim, ne alabilirim…**

- `11.14` [ÖLÇÜLMEDİ] 🔴 7 GÜNLÜK DENEME — StoreKit introductoryOffer okunur · Apple 3.1.2 ifşası (süre + otomatik ücret) · .storekit ×2 parit…
- `11.1` [ÖLÇÜLMEDİ] §1.1 alan adı gerçeği
- `11.2` [ÖLÇÜLMEDİ] §1.3 dönüşüm delikleri
- `11.3` [ÖLÇÜLMEDİ] §1.5 ≤1 günlük hızlı kazanımlar
- `11.4` [ÖLÇÜLMEDİ] 🔴 §1.6 TestFlight halka açık link ("planın kaçırdığı EN BÜYÜK hamle")
- `11.5` [ÖLÇÜLMEDİ] §1.6.1 sandbox sınırı
- `11.6` [ÖLÇÜLMEDİ] 🔴 §1.7 App Store ön-sipariş
- `11.8` [ÖLÇÜLMEDİ] §2.1/2.2 avatar + konumlandırma
- `11.9` [ÖLÇÜLMEDİ] §2.4 TR mi EN mi
- `11.10` [ÖLÇÜLMEDİ] §2.6 paper-trading tuzağı
- `11.11` [ÖLÇÜLMEDİ] §3.x kampanya + anahtar kelime + yasaklı kelime denetimi
- `11.12` [ÖLÇÜLMEDİ] teklif rayı + rewarded ads
- `11.13` [ÖLÇÜLMEDİ] GET /admin/kpi okumaları

**F12 · DOKUNUŞ — "Bastığım her şey bana cevap veriyor."**

- `12.6` [ÖLÇÜLMEDİ] alert/dialog sözleşmesi — 17 alert + 6 dialog: sebep + ilerleten aksiyon + RDL sunum · tek-dokunuş çıkış ONAYLI · silme…
- `12.0` [ÖLÇÜLMEDİ] 🔴 [203] hissiz tetik cırcırı — 65 / 377 (243→130→115→88→65; kalan: Common 8 · Animations 7 · Identity 7 · MainTab 4)
- `12.1` [ÖLÇÜLMEDİ] ~223 Button stilsiz
- `12.2` [ÖLÇÜLMEDİ] 93 .onTapGesture
- `12.3` [ÖLÇÜLMEDİ] basılma geri bildirimi merdiveni
- `12.4` [ÖLÇÜLMEDİ] hedef alanı ≥44pt
- `12.5` [ÖLÇÜLMEDİ] devre dışı hâl dili

**F13 · RENK VE TASARIM DİLİ — "Renkler bana aynı şeyi söylüy…**

- `13.7` [ÖLÇÜLMEDİ] tipografi tekilleştirme — DM Sans 7 .ttf pakette, dmSans() Inter'e delege (306 çağrı)
- `13.0` [ÖLÇÜLMEDİ] 🔴 RDL benimsemesi %1,8 (10/558)
- `13.1` [ÖLÇÜLMEDİ] PnL'de üç paralel renk sistemi
- `13.2` [ÖLÇÜLMEDİ] 2DD4A8 üç mekanizma (567+ çağrı)
- `13.3` [ÖLÇÜLMEDİ] dört yeşil, beş kırmızı
- `13.4` [ÖLÇÜLMEDİ] semantik ↔ marka rengi ayrımı
- `13.5` [ÖLÇÜLMEDİ] 27 colorset ↔ kod hizası
- `13.6` [ÖLÇÜLMEDİ] Color(hex:) sessizce siyaha düşüyor

**F14 · HAPTİK — "Titreşim ayarım çalışıyor."**

- `14.1` [ÖLÇÜLMEDİ] 🔴 haptic ayarı 220 çağrı yerinde YOK SAYILIYOR
- `14.2` [ÖLÇÜLMEDİ] iki paralel haptic API'si tekilleşir
- `14.3` [ÖLÇÜLMEDİ] CHHapticEngine prewarm

**F15 · ERİŞİLEBİLİRLİK — "Göremesem de oynayabiliyorum."**

- `15.1` [ÖLÇÜLMEDİ] a11y kapsamı
- `15.2` [ÖLÇÜLMEDİ] devre dışı CTA etiketi
- `15.3` [ÖLÇÜLMEDİ] Dynamic Type taşma turu (iPhone SE 375pt)
- `15.4` [ÖLÇÜLMEDİ] VoiceOver akışı

**F16 · iOS TEST HEDEFİ — (oyuncu görmez)**

- `16.5` [ÖLÇÜLMEDİ] 🔴 CI / git hook — nöbetler + stringsdoctor + catalogparity + threesenses keşfi · testflight.sh ön-kapısı (entitlements)…
- `16.1` [ÖLÇÜLMEDİ] test target kurulumu
- `16.2` [ÖLÇÜLMEDİ] ilk süit
- `16.3` [ÖLÇÜLMEDİ] nöbet entegrasyonu
- `16.4` [ÖLÇÜLMEDİ] mutasyon disiplini

**F17 · AKIŞKANLIK — "Kasmıyor."**

- `17.1` [ÖLÇÜLMEDİ] 🔒 cihaz taban okuması (READER-EL)
- `17.2` [ÖLÇÜLMEDİ] BLOK A (piksel farkı SIFIR)
- `17.3` [ÖLÇÜLMEDİ] KAPI-1 (hitch ≤5 ms/s · min fps ≥110)
- `17.4` [ÖLÇÜLMEDİ] BLOK B (piksel-diff kapılı)
- `17.5` [ÖLÇÜLMEDİ] Terminal karnesi

**F18 · UYUM VE REGÜLASYON — "Yaşıma ve hakkıma saygı var."**

- `18.7` [ÖLÇÜLMEDİ] SIMULATED çerçevesi kapsam turu — History · SearchAndFavorites · TpSl · Wallet
- `18.8` [ÖLÇÜLMEDİ] Sign in with Apple eşitliği canlı ekranda (4.8) — ölü AppleAndGoogleSquare
- `18.11` [diğer] Postgres User ↔ Firebase kullanıcısı ayrışması: iki yönde de eşleşmeyen satırlar (kim: silme yarım mı, seed mi, test mi)
- `18.12` [AÇIK] 🔴 ANDROID KAYIT YOLU %100 KIRIK — RN istemcisi Firebase hesabını AÇIYOR ama POST /userse birthDate göndermiyor ⇒ 400, o…
- `18.13` [diğer] anonim (misafir) yarım doğum — Firebase'de anon hesap açıldı, oyun satırı doğmadı
- `18.15` [diğer] uygulama içi "verimi indir" yüzeyi (iOS) — YAPILMADI, gerekçe ölçülü: politikanın ilan ettiği kanal e-postadır ve 18.4 …
- `18.16` [diğer] Android abonelik yönetim kapısı — iOS'ta inen kapının Play karşılığı (play.google.com/store/account/subscriptions) RN'd…
- `18.5` [ÖLÇÜLMEDİ] yetki + oran-sınırı matrisi
- `18.6` [ÖLÇÜLMEDİ] 🔒 Play Data Safety (Kuşak 3)

**F19 · SÖZLEŞME HİZASI — (oyuncu görmez — kırıklar görünür)**

- `19.9` [ÖLÇÜLMEDİ] minVersion zorla-güncelleme kolu canlanır
- `19.1` [ÖLÇÜLMEDİ] D.1 WS sözlüğü
- `19.2` [ÖLÇÜLMEDİ] D.7 gün sınırı / saat dilimi
- `19.3` [ÖLÇÜLMEDİ] D.9 analytics taksonomisi
- `19.4` [ÖLÇÜLMEDİ] push deeplink zinciri
- `19.5` [ÖLÇÜLMEDİ] C.3 mount edilmemiş route'lar
- `19.6` [ÖLÇÜLMEDİ] 12 retention sistemi RN'de 0 (kayıt)
- `19.7` [ÖLÇÜLMEDİ] mini oyunlar (karar)
- `19.8` [ÖLÇÜLMEDİ] iOS sözleşme borcu (evidence·askKind)

**F20 · SESSİZ KAYIP AVI — (ağırlık 1 — her şeyin önünde)**

- `20.8` [AÇIK] 🔴 AYLIK ÇİFT GRANT — idempotency anahtarı KULLANICI başına + aylık grant cron'una ilk test
- `20.15` [diğer] prod'da İLK GERÇEK TP/SL tetiklemesi ölçülür — bir pozisyona hedef/stop konmalı: (a) Reader telefonda (283) koyar → sal…
- `20.40` [AÇIK] 25 s+ eski diye DÜŞEN kuyruk vuruşu oyuncuya SÖYLENMİYOR (Release'de yalnız qd sayacı; DEBUG print) — dürüstlük kalemi:…
- `20.41` [AÇIK] processBiologicalInput her tap'te redisClient.duplicate().connect() + disconnect() (TCP + el sıkışma): prod ölçümde tek…
- `20.32` [AÇIK] FullSwipeBack özel selector (targets → handleNavigationTransition:) ile sürülen etkileşimli pop + eşzamanlı path/tab mu…
- `20.45` [AÇIK] Ambiyans 5.1 → stereo yeniden kodlama (ambpro 2,35 MB/92 s · ambmenu 528 KB · amblfa 414 KB; telefonda 5.1 çalınamaz, h…
- `20.28` [AÇIK] enCN kohortu (59 install, iOS 26.6.1, ESKİ build medyan 4,7 gün, ~2 dk tek açılış, 0 parola) — kaynağı belirsiz (Apple'…
- `20.21` [diğer] 🔴 arka plan DB zincirleri teardown'dan sonra Prisma'yı YENİDEN bağlıyor — auth.ts void ensureDailySync + void tickSeaso…
- `20.2` [ÖLÇÜLMEDİ] P0-1 anonim dayanıklı kanal
- `20.3` [ÖLÇÜLMEDİ] P0-2 applaunch/reachedgame
- `20.5` [ÖLÇÜLMEDİ] P0-4 LFA ölçümü (tap başına olay YASAK)
- `20.6` [ÖLÇÜLMEDİ] P0-5 adım drop-off
- `20.7` [ÖLÇÜLMEDİ] P0-6 backend zaman ekseni + okuma ucu

**F21 · İÇERİK ÜRETİMİ — "Burada kaybolabilirim."**

- `21.0` [ÖLÇÜLMEDİ] 🔴 İ1 ÇAPRAZI — 228 kalem × 131 yüzey ("planın en büyük tek boşluğu")
- `21.1` [ÖLÇÜLMEDİ] ikon ↔ item mutabakatı (87 ↔ 41, önce sınıflandır)
- `21.2` [ÖLÇÜLMEDİ] Mission 1 → N
- `21.3` [ÖLÇÜLMEDİ] CaravanItem 2 → N
- `21.4` [ÖLÇÜLMEDİ] item ailesi
- `21.5` [ÖLÇÜLMEDİ] kozmetik/koleksiyon kategorisi
- `21.6` [ÖLÇÜLMEDİ] yeni sistem — LFA'nın ETRAFINA

**F22 · BUSHIDŌ KÜLLİYATI — "Bu dünyanın bir dili var."**

- `22.1` [ÖLÇÜLMEDİ] B1 kozmetik overlay altyapısı (stat yolu mimari kapalı)
- `22.2` [ÖLÇÜLMEDİ] B2 5 ikon seti
- `22.3` [ÖLÇÜLMEDİ] B3 tek-ses stinger'lar
- `22.4` [ÖLÇÜLMEDİ] B4 mantra katmanı
- `22.5` [ÖLÇÜLMEDİ] B5 TierFrame ensō motifi + sergi
- `22.6` [ÖLÇÜLMEDİ] B6 forge-tier görsel merdiveni
- `22.7` [ÖLÇÜLMEDİ] B7 vendor-anlatıcı lore kartları
- `22.8` [ÖLÇÜLMEDİ] B8 session-start ritüeli
- `22.9` [ÖLÇÜLMEDİ] backlog (veteran yaldızlama · set-tamamlama seremonisi · TEMPEST 2. hat · "IT WILL HURT MORE" + "MIDDLE OF THE CYCLE" h…
- `22.10` [ÖLÇÜLMEDİ] ses koreografisi (playBushidoEquip(tier:))

**F23 · ANDROID — 🔒 KUŞAK 3**

- `23.1` [PARK] park kaydı (76 bulgu · 719 dosya · T9 mührü)

**F24 · GÖRSEL DEVRİM — "Vay anasını, bu oyuna bağımlı oldum."**

- `24.1` [ÖLÇÜLMEDİ] 🔴 PULSE @ CryptoMarket (planın asıl maddesi, hiç yapılmadı)
- `24.2` [ÖLÇÜLMEDİ] UYANIŞ vay varyantları
- `24.3` [ÖLÇÜLMEDİ] 🔴 120-STABİLİTE AVI (K37/5 ile aktif)
- `24.4` [ÖLÇÜLMEDİ] K59 hiza hükmü
- `24.5` [ÖLÇÜLMEDİ] K60 dalga-2 ONE LANGUAGE
- `24.6` [ÖLÇÜLMEDİ] K56 ses-kısma hükmü
- `24.7` [ÖLÇÜLMEDİ] 🔒 Island nişanı telefona (READER-EL)
- `24.8` [ÖLÇÜLMEDİ] THE GATE tam dünya kapısı
- `24.9` [ÖLÇÜLMEDİ] leaderboard görsel katmanı
- `24.10` [ÖLÇÜLMEDİ] 🔴 SOUNDS OF THE READER lisans teyidi
- `24.11` [ÖLÇÜLMEDİ] 🔴 CANLIYA İNİŞ STRATEJİSİ

**F25 · GERÇEK REKABET — "Gerçekten yarışıyorum."**

- `25.1` [AÇIK] canlı tahta kare kanıtı
- `25.2` [AÇIK] 🔴 ödül teslimi ölçülür
- `25.4` [AÇIK] bildirim ne geldiğini söyler
- `25.5` [AÇIK] beş tahta görünür
- `25.6` [AÇIK] 🆕 ÜSTÜNDEKİ İNSAN
- `25.7` [AÇIK] 🆕 GEÇİLME ANI
- `25.8` [AÇIK] 🆕 RAKİP
- `25.9` [AÇIK] 🆕 KAPANIŞ TÖRENİ
- `25.11` [AÇIK] defter hijyeni — 6 asılı INPROGRESS (08-31 00:05 artığı, boş tahtalar) SKIPPEDNODATA'ya çevrilir (prod yazımı, onay) + …
- `25.12` [AÇIK] rewarded:0 günleri — lfa DAILY 08-28/29 COMPLETED ama 0 ödül, failedUserIds boş: sıralanan kimdi, neden ödül yok (AC ba…
- `25.13` [AÇIK] bildirim başlığında {{period}} İngilizce — worker 'Daily/Weekly/Monthly' gönderiyor, TR başlık "🏆 Daily · 1. SIRA"; yer…
- `25.15` [AÇIK] bildirim deepLink'i varyantta kayboluyor — şablon satırına /inventory yazıldı, teslim VARYANTIN boş deepLinkini okuyor …
- `25.16` [AÇIK] iOS sıralama dönem seçicisi TR cihazda İngilizce — 25.14 karesinde "Daily" (LFA Rank ekranı, LeaderBoard.swift LBPeriod…

**F26 · TASARIM EKLERİ — 2,4 MB'lık yazılı borç**

- `26.46` [ÖLÇÜLMEDİ] giriş zinciri chrome — AuthOptions karuseli tek-atış rotasyon + nokta konumu · startBG kafesi TEK yer · atmosfer sürekl…
- `26.1` [ÖLÇÜLMEDİ] RDLMotion 8 token + Reduce Motion kapısı
- `26.2` [ÖLÇÜLMEDİ] hitch ölçüm kafesi
- `26.3` [ÖLÇÜLMEDİ] şartlı perde (120 ms grace · 46 rota tek edit)
- `26.4` [ÖLÇÜLMEDİ] yan menü 300 ms silinir
- `26.5` [ÖLÇÜLMEDİ] sekme varışı ortak grameri
- `26.6` [ÖLÇÜLMEDİ] push/pop zoom (3 yer · if available)
- `26.7` [ÖLÇÜLMEDİ] sheet kuralı
- `26.8` [ÖLÇÜLMEDİ] zıplama avı 3 mercek
- `26.9` [ÖLÇÜLMEDİ] side-nav hatırlanan bölüm
- `26.10` [ÖLÇÜLMEDİ] sinyal hafızayı ezer
- `26.11` [ÖLÇÜLMEDİ] rollup rozet (yalnız kapalıyken)
- `26.12` [ÖLÇÜLMEDİ] MenuSectionHeader mührü
- `26.13` [ÖLÇÜLMEDİ] okunabilirlik sözleşmesi 4 madde
- `26.14` [ÖLÇÜLMEDİ] STREAK rozeti
- `26.15` [ÖLÇÜLMEDİ] NavPulseSlot
- `26.16` [ÖLÇÜLMEDİ] doktrin aksanı
- `26.17` [ÖLÇÜLMEDİ] 🔴 kompakt bar "N ONLINE" uyduruyor
- `26.18` [ÖLÇÜLMEDİ] nav metinleri EN+TR
- `26.19` [ÖLÇÜLMEDİ] AmbientBreath tek sürücü (20 fps taban)
- `26.20` [ÖLÇÜLMEDİ] nefes nerede VAR (3 yüzey)
- `26.21` [ÖLÇÜLMEDİ] nerede YASAK
- `26.22` [ÖLÇÜLMEDİ] nerede eksik kalacak (gerekçeli)
- `26.23` [ÖLÇÜLMEDİ] 149 repeatForever üç kova
- `26.24` [ÖLÇÜLMEDİ] 5-yasa falsifiable matris
- `26.25` [ÖLÇÜLMEDİ] simülatör KANITLAR / KANITLAMAZ
- `26.26` [ÖLÇÜLMEDİ] 6 ekran karnesi (kalibrasyon: Order Hub)
- `26.27` [ÖLÇÜLMEDİ] currentTabTint
- `26.28` [ÖLÇÜLMEDİ] TabBarItem kanonik segment terfisi
- `26.29` [ÖLÇÜLMEDİ] ortak primitifler (RDLInfoButton · NamingCapsule · EmptyListView CTA)
- `26.30` [ÖLÇÜLMEDİ] K1 LFA el kitabı kapısı
- `26.31` [ÖLÇÜLMEDİ] K2 combo rung çipi + İLK İZ
- `26.32` [ÖLÇÜLMEDİ] K3 A/SHORT·R/LONG kalıcı
- `26.33` [ÖLÇÜLMEDİ] K4 para kuralı satırı + primer
- `26.34` [ÖLÇÜLMEDİ] K5 envanter tier köprüsü
- `26.35` [ÖLÇÜLMEDİ] 10 boş durum
- `26.36` [ÖLÇÜLMEDİ] coachmark kapsamı (auto-start yalnız 2)
- `26.37` [ÖLÇÜLMEDİ] DailyChallengeViewModel throttled singleton
- `26.38` [ÖLÇÜLMEDİ] PulseLedger gerçek ağaç
- `26.39` [ÖLÇÜLMEDİ] 🔴 kendini-bastırma TERSİNE
- `26.40` [ÖLÇÜLMEDİ] akordiyon rollup
- `26.41` [ÖLÇÜLMEDİ] kök sinyal noktası
- `26.42` [ÖLÇÜLMEDİ] PulseCollectStrip (Terminal)
- `26.43` [ÖLÇÜLMEDİ] quest boş durumu
- `26.44` [ÖLÇÜLMEDİ] event seen-token
- `26.45` [ÖLÇÜLMEDİ] ADS anahtar hizası ---

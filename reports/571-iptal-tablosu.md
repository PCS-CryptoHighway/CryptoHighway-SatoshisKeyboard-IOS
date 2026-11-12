# 571 — görev iptali «ulaşılamadı / OFFLINE» sayılıyordu · modül tablosu (2026-11-13)

**Kök (ölçüldü, swiftc deneyi + `sk_iptal_571_probe`):** görev iptal edilince Combine `values` akışı değersiz biter; SK'deki
13 `ilkDeger` kopyası bunu `URLError -1017` («çözülemeyen cevap») yapıyordu (Train'inki 566'da onarılmıştı). Modül
`sinifla`ları `.server` olmayan her hatayı `.ulasilamadi`/`.offline` sayar → ağ varken OFFLINE. İptal `URLError.cancelled`
olarak GELMEZ: bu yüzden çağıranlarda tek güvenilir sınav `Task.isCancelled`.

**İki katman onarım:** (1) kaynak — 13 `ilkDeger` kopyası `try Task.checkCancellation()` (iptal artık iptal olarak yükselir;
iptalsiz boş akış yine -1017, gerçek ağ hatası yine ağ — probe ölçer). (2) çağıran — görev döngüsü yollarında catch'in başında
`if Task.isCancelled { return }`: hâle ve son cevaba dokunulmaz (X133 deseni). Yeni hâl / TR satırı yok.

Gösterim: **G** = görev döngüsü (`.task` · `.task(id:)` · `.refreshable` · saklı/iptal edilen yoklama görevi) → onarıldı.
**D** = düğme eylemi (serbest `Task {}`; görünüm ömrüne bağlı değil, iptal edilmez) → dokunulmadı.

| Modül | Yol (işlev) | Tetik | Tür | İptalde oyuncu ne görüyordu | Onarım |
|---|---|---|---|---|---|
| Arena | `SKArenaViewModel.kuyruguOku` | 5 sn kuyruk yoklaması (`kuyrukIsi`; `kapat`/`kuyruguBirak` iptal eder) | G | **Eşleşme anında OFFLINE kartı**: `kuyruguBirak()` döngünün kendi görevini iptal ediyor, `await yenile()` aynı görevde koşup -1017 alıyordu; LEAVE QUEUE'da da | iptal koruması + tam okuma kendi görevinde (`Task { await self.yenile() }`) |
| Arena | `yenile` · `duelloyuOku` | yukarıdaki döngü içinden | G | OFFLINE kartı (tekil `.ortak`, sonraki başarılı okumaya dek) | iptal koruması |
| Arena | `kuyrugaGir` · `kuyruktanCik` · `eylem` · `pesEt` | düğme | D | — | yok |
| Arena Royale | `durumuOku` | 5 sn lobi yoklaması (`lobiIsi`; `kapat` iptal eder) | G | OFFLINE kartı | iptal koruması |
| Arena Royale | `yenile` · `katil` · `ayril` · `eylem` | `ac()` Task / düğme | D | — | yok |
| LFK | `defteriOku` | `.task(id: esya.id)` (demirci sheet) | G | forge-log yerine ağ satırı | iptal koruması |
| LFK | `yenile` · `baslat` · `gonder` · `tak` · demirci | `ac()` Task / düğme | D | — | yok |
| LSA (LFK sınıflayıcısı) | `sonucuOku` | vade döngüsü (`vadeIsi`; `vadeyiKur` iptal eder) | G | OFFLINE kısa yanıp sönme | iptal koruması |
| BtcFall | `basla` · `gonder` | düğme / oyun sonu Task | D | — | yok |
| MergeFall | `yenile` · `basla` · `bitisiGonder` | `ac()` Task / düğme | D | — | yok |
| Örs | `SKOrsServisi.yukle` | `.task` (Örs paneli · kancalar) | G | «OFFLINE» satırı, kancalar gizlenir; eşya doluysa kalıcı | iptal koruması |
| Örs | `vur` | düğme | D | — | yok (`bekleyenVurus` zaten doğru) |
| Terminal | `SKTerminalServisi.yenile` | `.task { yukle() }` (3 kök) | G | «Could not reach the server.» bandı **yapışkan** (`acik=false` olunca `yukle` bir daha sormuyordu) | iptal koruması; `acik` nil kalır |
| Terminal | `hataGoster(_:panel:)` (akış · tahta · kulvar) | `.task` 60 sn döngüleri | G | panel ağ satırı (ilk yükleme iptal olduysa) | iptal koruması (tek ses) |
| Terminal | `SKEmirPaneli.kotasyonIste` | `.task(id:)` — her marj tuşunda yenilenir | G | LONG/SHORT üstünde «ulaşılamadı» bandı | iptal koruması |
| Terminal | `SKFiyatGrafigi.yukle` | `.task(id: sembol·etkin·uyandırma)` | G | mum yokken «Could not reach the server.» | iptal koruması, döngü `.kalici` ile biter |
| Terminal | emir aç · TP/SL · kapat | düğme | D | — | yok |
| Train grafiği (Terminal sınıflayıcısı) | `SKTrainGrafigi.yukle` | `.task(id:)` | G | aynı | iptal koruması |
| Piyasa | `SKLaunchModeli.yukle` | `.task` + yedek okuma döngüsü | G | «OFFLINE · NOT CONNECTED» kartı | iptal koruması |
| Piyasa | `SKManipModeli.yukle` · `boardOku` | `.task` + yedek okuma döngüsü | G | OFFLINE kartı + board kartı; **pozisyon listesi boşalıyordu** | iptal koruması (pozisyon okumasından önce de) |
| Piyasa | Launch al/sat/talep · Manip aç/kapat/emir/iptal | düğme | D | — | yok |
| Paket | `SKPaketServisi.yukle` | `.task` · `.refreshable` | G | «Server unreachable. Nothing was charged.» | iptal koruması + önceki hâl geri (`.yukleniyor`da kalsa kapı her yüklemeyi kapatırdı) |
| Paket | `paketAc` · `geriSat` | düğme | D | — | yok |
| Coin | `tarihceyiTazele` | `.task(id: onde)` içindeki `yukle` | G | Kasa satırları «çevrimdışı», Vault düğmeleri gizli — **yapışkan** | iptal koruması |
| Coin | `defterleriTazele` · `eldeleriTazele` | aynı görev + yoklama | G | defter/adet «—» (silme, OFFLINE değil) | iptal koruması |
| Coin | `yukle` (çift listesi) | aynı | G | — (Blok 529-d1'den beri korumalı) | yok |
| Coin | `kasaTakasi` | düğme | D | — | yok |
| İlerleme (seri) | `SKIlerlemeServisi.yenile` | üst bar `.task` · Streak `.task`/`.refreshable` · açılım zamanlayıcısı | G | üst bar deneme çipi GUIDE'a düşer, Streak OFFLINE; zamanlayıcı yarışı taze cevabın üstüne OFFLINE yazıyordu | iptal koruması (seri · yol · deneme · zamanlayıcı yerinde) |
| İlerleme | `talepEt` · `tekrarla` | düğme | D | — | yok |
| Caravan resmi | `yukle` | `.task` · `.refreshable` | G | vitrin OFFLINE kartı (kısa) | iptal koruması + önceki hâl geri |
| Caravan resmi | `satinAl` | düğme | D | — | yok |
| Uyanış Strike | `SKUyanisAkisi.strikeKos` | saklı `strikeGorevi` (terminale geçişte iptal) | G | (bugün erişilmez) teklif ekranına dönüş + ağ satırı | iptal koruması (sertleştirme) |
| Uyanış Strike/Cüzdan/Arcade | `yukle` ×3 · `strikeKapat` · `bagla` · `arcadeSec` | saklanmayan `Task {}` / düğme | D | — | yok |
| Events | `yenile` · `al` | `ac()` Task / düğme | D | — | yok |
| Arcade salonu | `yenile` · `gir` | `ac()` Task / düğme | D | — | yok |
| Klavye kuşanma | `kus` | düğme | D | — | yok (`standardArtisi` `.task`ı hata yazmıyor) |
| Sunum kuralı | `yokla` · `yenile` | saklanmayan `Task {}` | D | — | yok |

**Ayrı bulgu (onarılmadı, kapsam dışı):** `SKArenaViewModel.kapat` `kuyrukIsi?.cancel()` sonrası `kuyrukIsi = nil` yazmıyor;
`kuyruguKur`daki `guard kuyrukIsi == nil` yüzünden ekrana dönüşte kuyruk yoklaması yeniden başlamaz (Royale `lobiIsi = nil` yazıyor).

**Ölçülemedi:** simde yeniden üretim. Yerel API'de istek milisaniyeler içinde döner; iptal penceresi elle (dokunuşla) güvenilir
tutturulamıyor, ve oturumlu kendi sim klonum yok (misafir tuşu yasak). Kanıt yerine gerçek kodun davranışı: probe aynı
`ilkDeger` metinlerini taban ağaçta (b71f2f83) ve onarılmış ağaçta koşar.

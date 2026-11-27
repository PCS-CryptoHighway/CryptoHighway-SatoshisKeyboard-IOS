#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — #443: TF 2017 son tarama 7 (aday 409c11ef5) AX1 Train metinleri «…» ile kesiliyor, aynı listede iki boy (2026-11-20)

Kanıt `TF-2017-kanit/son-tarama-7-409c11ef/` (tr/t5-AX1-p03-kurallar-kesik · tr/t5-AX1-ders-listesi-baslik-kesik ·
en/t2-AX1-train-todays-lesson-truncated-taze · en/t2-AX1-p03-sol-card-round-label · en/t4-AX1-classic-lfa-burn-truncated).
Kök: CÜMLELER tek satır sözleşmesinden (`skTekSatir` = `lineLimit(1)` + `minimumScaleFactor(0.76)`) geçiyordu; AX1'de
uzun cümle 0,76'ya küçülüp kesiliyor, kısa cümle tam boyda kalıyordu (aynı rol, iki görünür punto).

  C0 CÜMLE SÖZLEŞMESİ — `skSatirSarar()` = sola yaslı + `fixedSize(horizontal: false, vertical: true)`; satır sınırı
     ve ölçek tabanı YOK.
  C1 KURAL LİSTESİ (P01–P18 tek bileşen, `SKDersOynatici.dersKarti`) — «› » satırları ve vaat `skSatirSarar`; listede
     TEK yazı rolü (`.satirMetni`), elle `.font(` yok; kart başlığı `baslikSarar: true`.
  C2 DERS LİSTESİ KARTI (`SKDersKarti`) — başlık `baslikSarar: true`, vaat `skSatirSarar`.
  C3 TRAIN › BUGÜNÜN DERSİ (`SKTrainKoku`) — başlık `skSatirSarar`, vaat `SKYuzeyDurumu(…, sarar: true)`.
  C4 `SKYuzeyKarti` — `baslikSarar` dalı başlığı `skSatirSarar` ile çizer (varsayılan dal tek satır, öteki kartlar aynı).
  R1 P03 İZLEME IZGARASI — `Grid`; etiket sütunu doğal eninde (`.lineLimit(1)` + `.fixedSize()`), en az 36 pt; SABİT
     `frame(width: normalizeWidth(36)` yok; söz `skSatirSarar`; değer doğal eninde; ızgarada `skTekSatir` /
     `minimumScaleFactor` yok (hiçbir yazı küçülmez → tek punto).
  R2 P03 ALMADIĞIN SEÇENEKLER — satır `etiketSarar: true`; `SKKotasyonSatiri` sarma dalı etiketi `skSatirSarar`, değeri
     doğal eninde tek satır çizer, sarma dalında küçültme yok.
     #445 / #446 ek: sarma dalı `ViewThatFits` — yan yana (etiketin ideal eni `etiketAsgari` 64) sığmazsa ÜST ÜSTE (etiket
     üstte, değer altta sağda, ikisi sarar): uzun değer etiketi harf harf ezmez (AX1 EN P17 «ALL ROUNDS»).
  R3 TRAIN KOTASYON SATIRLARI (rol kuralı, alfa kararı 2026-11-20) — Train yığınındaki HER `SKKotasyonSatiri` (P01–P18
     canlı kart gövdeleri, karneler, defter) sarar: ortam anahtarı `skKotasyonEtiketiSarar` (varsayılan `false`) bileşenin
     sarma dalını açar; `SKDunyaSekmesi` onu `dunya == .train` kurar; P16/P17/P18 vitrin kökleri `true`. Train'de hiçbir
     çağrı `etiketSarar: false` ile ortamı ezemez; en az `ASGARI_KOTASYON` çağrı (vakum). Terminal / LSA / LFK kapsam dışı.
  R4 P18 PİYASA TABLOSU BAŞLIĞI — «Market readings» doğal eninde (`.skTekSatir()` + `.fixedSize()`), sayaç rozetiyle
     `ViewThatFits`: yan yana sığmazsa rozet alta iner (AX1 «MARKET R…»).
  R5 OKUMA BİRİMİ (#445/#446, TF 2017 son tarama 8 cbad2db5) — `SKOkumaBirimi.bir` boşlukları U+00A0 yapar: «PENCERE
     18:00 · ETH», «BTC · 15DK», «TUR 1 / 5» sözcük arasından bölünmez.
  R6 P18 SON PENCERELER — defter `SKBirimListesi` ile (satır başına `SKKotasyonSatiri` değil); liste `ViewThatFits`:
     hepsi yan yana (doğal en) ya da HEPSİ etiket üstte / değer altta; etiket `SKOkumaBirimi.bir`; kesme/küçültme yok.
  R7 TUR BAŞLIĞI (P01–P18 tek bileşen `SKTurDurumu`) — sayaç + etiket TEK `Text` (`baslikMetni`), tek rol `.satirMetni`,
     iki birim `SKOkumaBirimi.bir`, `skSatirSarar`; blokta `skTekSatir` / `.etiket` rolü yok; geri sayım + rozet `fixedSize`.
  R8 BÜYÜK DEĞER ÜÇLÜSÜ (pilot `.uc`) — TEK bileşen `SKBuyukUclu` (`SK-BUYUK-UCLU`): `ViewThatFits`: üç sütun doğal
     eninde (aralık 24 = sözcük arasının ≥ 2 katı) ya da üçü birden satıra iner; etiket sarar, değer doğal eninde; `minimumScaleFactor` yok (AX1
     «ARALIK TEP…»). #451: P03 aralık · fiyat + tur sonu, P10 sayaç + karne, P15 + P16 karne aynı bileşende (AX1 TR
     «TEMBEL İS…» kesik, EN «YOUR HITS LAZY HITS» bitişik). TARAMA: Train'de elle üçlü sütunu (etiket `skTekSatir` +
     `.buyukDeger` + `frame(maxWidth: .infinity, alignment: .leading)`) yok.
  R9 DERS META SATIRI (`SKDersKarti.sureMetni`) — ders listesi, oynatıcı ve Train kökü ÜÇ çizimde de `skSatirSarar`,
     tek rol `.etiket` + `monospacedDigit` (AX1 «…KAPATINCA Bİ…»).
  R10 DEFTER IZGARASI (#446 ek, AX1 EN P18 «N SHARE» bitişik) — P15 / P16 karne ve P18 piyasa tablosu TEK bileşen
     `SKDefterIzgarasi`: tek `Grid`, sütun arası 12, sayı sütunları doğal eninde (`skTekSatir` + `fixedSize`) sağa dayalı,
     ilk sütun sarar; P16 son itkiler de (`satirRolu: .satir`, «hh:mm BTC ↑» birim); SABİT sütun eni (`frame(width: i == 0 ? nil`) yok.
     Hizalama `hiza(i)`: esnek ilk sütun solda, `solaDayali` dışındaki sütunlar sağa dayalı; esnek sütun (`esnek`, varsayılan
     `[0]`) kalan eni alıp sarar, ideal eni `esnekAsgari` (64). Doğal sütunlar + asgari sığmazsa (AX1 EN P17: BÖLGE 0 ene
     ezildi) `ViewThatFits` YIĞIN dizilişine geçer: satır başı + «BAŞLIK … değer» satırları, sarar, satır tek VoiceOver öğesi.
  R11 KARNE TABLOSU = `SKDefterIzgarasi` (#445 / #446 denetci-3 RET, rol kuralı) — P04 bölge · P10 korelasyon · P11 / P12
     defter · P17 okumalar tablosu da ortak ızgarada; eski satır yapıları (`SKP11DefterSatiri` · `SKP12DefterSatiri` ·
     P10 `satir(_ cift:` · `SKP10DefterSatiri` · P17 / P04 elle `GridRow`) yok; P10 tahmin defteri (pilot `.olay`) başlıksız ızgara; P10 `veri` hücresi yarı kalın. TARAMA: Train yığınında
     (`SK/Train/**`) `skTekSatir` ile SABİT `frame(width:` yan yana gelen hücre yok (karne sütunu geri gelirse kırmızı);
     istisna yalnız başka rol: P05 ölçer satırı (çubuklu gösterge, denetci-3).
  R12 P03 / P05 KARNE TABLOLARI = `SKDefterIzgarasi` (#458, TF 2017 son tarama 10 · 09b9ad0a AX1 P03 «Kırılım defterin»
     son başlık «NET…» kesik, BEKLE tutarı −$4,08 küçük; TR + EN). Kök: `SKKalipKarnesi` içindeki özel `SKKarneTabloSatiri`
     (HStack, sayı sütunu `frame(maxWidth: normalizeWidth(52))` + `skTekSatir`) ortak ızgaraya hiç geçmemişti; R11 taraması
     yalnız `frame(width:` arıyordu, `maxWidth: normalizeWidth(` kalıbını görmedi. Şimdi P03 SEÇİM · N · TUT · DÖN · NET
     tablosu ve P05 YAKIN / KOVALAMA tablosu `SKDefterIzgarasi(basliklar:` ile, ad sütunu `birimli: [0]` (yalnız sözcük arasından sarar; AX1 TR ilk karede «SEÇİLMED / İ»); `SKKarneTabloSatiri` yok. TARAMA (R11'in
     kör noktası): Train yığınında `skTekSatir` ile yan yana SAYI tavanlı `frame(maxWidth: normalizeWidth(` / `frame(maxWidth:
     … ? … : normalizeWidth(` (sabit tavanlı sütun) yok. Rol kuralı (denetci-3): Manipulation TAPE satırı (`SKManipSeritKarti`,
     yer sütunu `frame(width: 44)` + `skTekSatir`, ref402 AX1 «DEF…») ortak defter satırı `SKDefterIkiYan`; yer en az 44 pt, «SEN» vurgusu kalır.
  R13 ROZET KÜÇÜLMEZ (#458 ek, ref402 AX1 TAPE: «SEN» / «AD YOK» rozeti %87'ye küçülüyordu) — kök: `SKRozet` sabit boy
     `frame(height: rozetYuksekligi)` (18 pt) + yazıda `skTekSatir` (ölçek tabanı); AX1 puntosu 18 pt'ye sığmayınca yazı
     küçülüyordu. Şimdi `SKRozet` yazısı adlı sözleşme `skSatirSarar(dogalEn: true)` (doğal en, tek satır, sözcük bölünmez), boy `frame(minHeight:)`
     (L'de aynı 18 pt, AX1'de büyür); sembol de aynı sözleşmeden. Aynı rol `SKCanliRozeti` (LIVE · CONNECTING · LAST TRADE ·
     OFFLINE) + `SKSanalDolarRozeti` de aynı. TARAMA: `SKRozet(` çağrısının zincirinde küçültme / sabit en / sabit boy yok.
  R14 ROZET PUNTOSU KÜÇÜLMEZ (#469, TF 2017: `.rdlYazi(.rozet)` ≈ 80 yerde elle çiziliyordu, çoğu `skTekSatir` ile AX1'de
     küçülüyor, bir kısmı 18 pt sabit boylu) — `CryptoHighway/` altındaki HER `.rdlYazi(.rozet)` zinciri (yorumsuz; zincirin
     önceki / sonraki `.` satırları + açık parantez blokları) adlı sözleşmeden geçer: `skSatirSarar(dogalEn: true)` (rozet /
     tek okuma birimi: doğal en, sözcük bölünmez) ya da `skSatirSarar()` (çok sözcüklü söz: sözcük arasından alt satır).
     Zincirde `skTekSatir` / `minimumScaleFactor` / `lineLimit` / sabit `frame(width:` / `frame(height:` YOK. Vakum: ≥ 80 zincir.
  R15 TERMİNAL SATIRI KESİLMEZ (#469, denetci-3 AX1 TR «son görülen … ·… FK6JTC1W» · grafik üstü «… · 7…») —
     `SKYuzeyDurumu` Terminal ortamında (`skDurumSarar`, `SKTerminalKoku` kurar) sarar; grafik başlığının fiyat satırı
     `ViewThatFits`: sığmazsa büyük değer üstte, durum cümlesi altında sarar; grafik üstü canlılık satırı `sarar: true`
     (zemin `SKSarilanKapsul`); akış satırı (`SKAkisSatirKarti`) `SKDefterIkiYan`, sabit sütun eni / `skTekSatir` yok.
  R16 ÇARPAN TEK x (#469 ek, ref402 AX1 Arcade seri rozeti «YUKARI 3XX») — x'i sonda taşıyan dize (`%@x` / `$@x`, EN
     ya da TR `Localizable.strings`) `SKSayi.carpan` (zaten «3x») ile doldurulmaz: aynı çağrının (`String(format:` /
     `AppLocale.t(`, parantez dengeli) içinde böyle bir anahtar + `SKSayi.carpan(` = çift x. Vakum: Arcade seri rozeti
     `sk.arcade.serix` çağrısı bulunur ve sayıyı çıplak (`SKSayi.sayi(`) verir.
  R17 CLASSIC › ACTIVITY KESİLMEZ (#470, TF 2017 son tarama 11 · e738a53b TR AX1 402 pt: PNL «24s / a» harf ortasından
     bölündü, Piyasa Operasyonları çipi «AÇIK · HENÜZ D…» kesildi) — (a) `ActivityPnl` satırı `ViewThatFits`: tek satır →
     dönemler alt alta → başlık üstte; dönem etiketi ve değer `skSatirSarar(dogalEn: true)` (doğal en, sözcük bölünmez);
     (b) Günlük Görev · Piyasa Operasyonları · LFA kartlarının alt satırı (çip · eylem) TEK bileşen `ActivityKartAltSatiri`
     (`ViewThatFits`: yan yana ya da çip üstte, eylem altında); `footerRow` içinde elle `HStack` yok; (c) bu dört dosyada
     ve ortak bileşende `skTekSatir` / `minimumScaleFactor` / `lineLimit(` YOK (başlık, açıklama, çip, sayı küçülmez,
     kesilmez; sığmazsa sözcük arasından sarar). Vakum: üç kart çağrısı.
  R18 RANKED › KEYS KULVARLARI KARTI TAŞMAZ (#481, TF 2017 son tarama 13 · 2a4d4c9c TR AX1 402 pt: kartın sol yarısı
     ekran dışı, «KEYS KULV…» kesik) — kök: gizlilik satırında iki doğal enli çip (`SKYuzdeCipi`) + ⓘ tek `HStack`; AX1'de
     satır kart eninden genişti, kart en geniş çocuğu kadar açıldı ve Terminal yığını onu ortaladı. (a) başlık satırı
     (`SKKulvarBasligi`) ve gizlilik satırı `ViewThatFits`: yan yana ya da alt alta; başlık doğal eninde (`fixedSize`),
     kesim sayacı doğal eninde (`skSatirSarar(dogalEn: true)`); (b) gizlilik bloğunda çip ancak yardımcıdan
     (`canliGizleCipi` / `kopyaEngelleCipi`) iki dalda; (c) `SKKulvarPaneli.swift`te `skTekSatir` / `minimumScaleFactor` /
     `lineLimit(` YOK; (d) panel gövdeyi `SKKulvarGovdesi` ile çizer ve ölçüm kökü (`SKX469RozetOlcumu` «TERMINAL-KULVAR»)
     KARTIN TAMAMINI aynı gövdeyle ölçer (eskiden yalnız tek çip ölçülüyordu — kör nokta).
  R19 İMZALI İŞLEM KAYDI KESİLMEZ (#483, TF 2017 son tarama 13 · 2a4d4c9c EN AX1 402 pt: «SIGNED TRADE RECORD» satırında
     PnL yüzdesi «−1.…», maliyet «c…», sütun başlığı «TRADE · … · P…» kesik) — kayıt ailesi (Terminal `SKIslemGecmisi`
     başlık + sütun başlığı + `SKIslemSatirKarti`; `SKPozisyonPaneli` açık kart başlığı + CH_13 satırı + kapanış karnesi):
     (a) iki dosyada `skTekSatir` / `minimumScaleFactor` / `lineLimit(` YOK (büyük değer `SKYuzeyDegeri` R8'in rolü);
     (b) başlık ve sütun başlığı `SKYuzeyEtiketi(…, sarar: true)`, sütun adları okuma birimi (`SKOkumaBirimi.bir`) ve
     `SKYuzeyEtiketi`nin `sarar` dalı `skSatirSarar()`; (c) satır kartının ilk sırası, açık kart başlığı, CH_13 satırı
     ve karne başlığı `SKDefterIkiYan` (elle `HStack` + `Spacer` yok), karnenin makbuz satırları `skKotasyonEtiketiSarar` ortamında; (d) satırın ikinci sırası okuma birimleriyle
     sarar (`skSatirSarar()`, maliyet ve çıkış/sebep `SKOkumaBirimi.bir`); (e) imza sırası `ViewThatFits` (kod üstte, düğme altında);
     (f) taraf yazısı tek yardımcı `SKPozisyonKarti.taraf` (≥ 3 çağrı; taraf · kaldıraç · mod üçü okuma birimi). Vakum: dört başlık.
  R20 MARKA ADI KESİLMEZ (#485, TF Release 189eca68 TR AX1 402 pt hesapsız açılış: onboarding sayfa 1 «CryptoHighw…») —
     `Onboarding.swift` hoş geldin başlığı `ViewThatFits(in: .horizontal)`: «CryptoHighway» tek satır doğal eninde ya da
     adın kendi sınırından iki satır («Crypto» / «Highway»; iki parça birleşince aynı ad, harf ortasından bölünme yok);
     parçalar tek yardımcı `markaAdi` (32 pt kalın, `fixedSize()`), VoiceOver tek öğe «CryptoHighway» + başlık. Dosyanın
     hiçbir yerinde (beş sayfa başlığı dahil) `skTekSatir` / `minimumScaleFactor` / `lineLimit(` yok.
     Sayfa sığmazsa yazı ezilmez: beş sayfa `sayfaKabi` (sığarsa sayfa boyunda ortada, sığmazsa dikey kayar); slogan,
     dört başlık ve üç alt başlık dikeyde doğal boyunda (`fixedSize(horizontal: false, vertical: true)`).
     Aynı rol, hesapsız sonraki ekran: `AuthOptions` karşılama başlığı («**CryptoHighway**'e / Hoş geldin», AX1 TR
     «CryptoHighway' / e…») `markaBolunur` (U+200B yalnız «Crypto|Highway» arasında; markdown + satır sonu korunur) ve
     dikeyde doğal boyunda; küçültme yok.
     Hoş geldin amblemi erişilebilirlik boyunda 220 → 150 (yer yazıya kalır; yazı küçülmez).
  R21 KAYIT AİLESİNİN YAN YANA KOTASYONU KESİLMEZ (#490, TF 2017 son tarama 14 · 4c6582cf TR/EN AX1 402 pt açık pozisyon
     kartı: «Likida… ⓘ», «Ödenen… ⓘ», «Borçla… ⓘ» / «Liquid…», «Costs…», «Borrow…» kesik, giriş değeri küçük punto) —
     kök: iki `SKKotasyonSatiri` elle `HStack(spacing: 16)` içinde, tek satır sözleşmesinde (`skTekSatir`) yarım ene
     sığmayan etiket kesiliyor, değer 0,76'ya iniyordu. (a) TEK bileşen `SKKotasyonCiftleri` (`SKKotasyonSatiri.swift`):
     `ViewThatFits(in: .horizontal)` — hücreler (etiket · ⓘ · değer) DOĞAL eninde (`skSatirSarar(dogalEn: true)`) sıranın eşit
     sırası `SKIkiYariSira` (sığarsa eşit yarımlar, taban hizalı) ile yan yana
     ya da BÜTÜN hücreler alt alta `SKKotasyonSatiri(…, etiketSarar: true)`; blokta `skTekSatir` / `minimumScaleFactor` /
     `lineLimit(` yok; (b) `SKPozisyonPaneli.swift`te elle çift (`HStack(spacing: normalize(16))`) yok; açık kartın dl'i
     `SKKotasyonCiftleri(siralar: Self.dlSiralari(…))` ve `dlSiralari` yedi sözün hepsini (entry · mark · size · liq ·
     costs paid · borrow · trailing) taşır; CH_13 satırı `SKKotasyonCiftleri`; (c) Terminal kotasyon tablosu
     (`SKKotasyonListesi`) `skKotasyonEtiketiSarar` ortamında; (d) DEBUG ölçüm kökü `SKX490PozisyonOlcumu`
     (`-sk_x490_pozisyon_olcum`) aynı `dlSiralari` + `SKClassicPozisyonSatiri` ile çizer ve `AppCoordinator` onu açar.
     Vakum: dört blok.
  R22 SK EŞİĞİ KESİLMEZ (#488, #485 rol taraması: `-skEsik` TR AX1 402 pt «CANLI VERİ · SANAL PARA · GERÇEK D…»,
     «İstediğin zaman Ayarlar'dan değiştirebilirs…») — `SKEsik.swift`te `skTekSatir` / `minimumScaleFactor` / `lineLimit(`
     YOK. (a) marka adı R20 kuralı: `ViewThatFits(in: .horizontal)` tek satır doğal eninde ya da «CRYPTO» / «HIGHWAY»
     (tek yardımcı `markaAdi`, `fixedSize()`), VoiceOver tek öğe + başlık; (b) alt başlık, slogan, «Görünümünü seç»,
     «Devam», «Ayarlar'dan» ortalı `skSatirSarar()`; slogan `sloganBirimli` (birim içi bölünmez boşluk, «·» önceki birime
     yapışık); Devam düğmesi `frame(minHeight:` (sabit boy değil); (c) seçici satırı `SKDefterIkiYan` (etiket · değer
     doğal eninde ya da değer alta); (d) seçici sayfası başlığı ve seçenek adı `skSatirSarar()`, «Tamam» doğal eninde.
  D1 DEFTER SATIRI (#453, TF 2017 son tarama 9 b6dfcdc5 AX1 P15 «TUR 8 BTC · 1…», «-$1,…», EN «ROUND…») — `SKDefter`
     tur satırı (`.sutunlar`), dolum ve funding satırları TEK düzen `SKDefterIkiYan`: `ViewThatFits` — parçalar doğal
     eninde yan yana (`lineLimit(1)` + `fixedSize`) ya da sol grup üstte, sağ grup altında sağa dayalı; grup kendi içinde
     de sığmazsa parçalar alt alta (`skSatirSarar`). `SKDefter.swift`'te `skTekSatir` / `minimumScaleFactor` yok.
  D2 DURUM CÜMLESİ TRAIN'DE SARAR (#453 ek, P11 tur bileti AX1 «Kilitlendi. Bu turu yalnız fiyat kapatır.…») —
     `SKYuzeyDurumu` Train ortamını (`skKotasyonEtiketiSarar`) okur, `sarar || trainSarar` dalında sarar; P10 / P11 ölçüm
     kökleri ortamı kurar, P11 ölçümü dikey `fixedSize` (P10 emsali; yoksa ImageRenderer tek satır yazıyı küçültür).
  B1 KARNE BAŞLIK ROLÜ (#454, son tarama 9: P15 «Seçimlerin» küçük · P18 «OKUMALARIN» gri etiket · P18 «Fark turu»
     kalın) — TEK bileşen `SKKarneBasligi` (pilot `.kart-bas`): `.satirMetni` + `rdlMetin`, karışık harf, `skSatirSarar`
     (küçültme yok), sağ öğe doğal eninde. P01–P18 karnelerinin bölüm / tablo / tur özeti başlıkları (anahtar listesi
     `KARNE_BASLIKLARI`) yalnız `SKKarneBasligi(metin:` içinde; karne dosyalarında `.rdlYazi(.kartBasligi)` yok; P18
     `etiket(` yardımcısı yok; P15 / P16 yardımcıları ortak bileşene bağlı. Vakum: ≥ `ASGARI_KARNE_BASLIGI` çağrı.
  I1 P10 TAHMİN DEFTERİ IZGARASI (#455, 402 pt L'de 4 satırlık yığın) — `SKDefterIzgarasi.birimli` sütunları
     `SKBirimIdealDuzeni` ile ölçülür (ideal / en dar en = en uzun okuma birimi); P10 defteri `birimli: [0, 1]`, saat
     `saatBirimleri` (gün · saat iki birim), çift `SKOkumaBirimi.bir`; yığında başlıksız sola dayalı hücre solda.
  (L1 LFA ray alt yazısı #447'de `x447_lfa_ray_guard`a taşındı: ray sabit geometri, tavanlı ölçek.)
  V1 VAKUM — dosyalar okunur, çıpalar bulunur.

Koşum: python3 tools/numbers/x443_ax1_train_guard.py · Mutasyon: `x443_ax1_train_mutasyon.py`.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
U = KOK / "CryptoHighway"
IKI = U / "SK/Bilgi/SKIkiKatman.swift"
OYN = U / "SK/Train/SKDersOynatici.swift"
KART = U / "SK/Train/SKDersKarti.swift"
KOKU = U / "SK/Train/SKTrainKoku.swift"
YUZEY = U / "SK/Bilesen/SKYuzeyKarti.swift"
P03 = U / "SK/Train/SKP03Parcalari.swift"
KOT = U / "SK/Bilesen/SKKotasyonSatiri.swift"
CAGRI = U / "SK/Train/Kalip/SKKalipCagri.swift"
KABUK = U / "SK/Kabuk/SKKokKabuk.swift"
P18T = U / "SK/Train/SKP18PiyasaTablosu.swift"
KOORD = U / "Coordinators/AppCoordinator.swift"
AKIS = U / "SK/Train/Kalip/SKKalipAkis.swift"
TURD = U / "SK/Train/SKTurDurumu.swift"
P15K = U / "SK/Train/SKP15Karnesi.swift"
P16K = U / "SK/Train/SKP16Karnesi.swift"
P16P = U / "SK/Train/SKP16Parcalari.swift"
P10K = U / "SK/Train/SKP10Karnesi.swift"
P10P = U / "SK/Train/SKP10Parcalari.swift"
P11K = U / "SK/Train/SKP11Karnesi.swift"
P12K = U / "SK/Train/SKP12Karnesi.swift"
P17K = U / "SK/Train/SKP17Karnesi.swift"
BOLGE = U / "SK/Train/Kalip/SKKalipBolge.swift"
DOSYALAR = [P10K, P10P, P11K, P12K, P17K, BOLGE, P16P, IKI, OYN, KART, KOKU, YUZEY, P03, KOT, CAGRI, KABUK, KOORD, P18T, AKIS, TURD, P15K, P16K]

TRAIN = U / "SK/Train"
ASGARI_KOTASYON = 150
DEFTER = U / "SK/Train/SKDefter.swift"
KALIPK = U / "SK/Train/SKKalipKarnesi.swift"
MANIP = U / "SK/Ekranlar/Manipulation/SKManipDefterKarti.swift"
ROZET = U / "SK/Bilesen/SKRozet.swift"
CANLI = U / "SK/Bilesen/SKCanliRozeti.swift"
P18K = U / "SK/Train/SKP18Karnesi.swift"
P11O = U / "SK/Train/SKP11GenislikOlcumu.swift"
P10O = U / "SK/Train/SKP10GenislikOlcumu.swift"
ASGARI_KARNE_BASLIGI = 22
# #454: karne bölüm / tablo / tur özeti başlıkları (pilot `.kart-bas`) — her biri yalnız `SKKarneBasligi(metin:` içinde.
KARNE_BASLIKLARI = ("sk.train.p01.defter", "sk.train.p03.defter", "sk.train.p03.almadiginDefter", "sk.train.p05.sayilar",
                    "sk.train.p07.karne.izBaslik", "sk.train.p09.okumalarin", "sk.train.p09.turKapanisi",
                    "sk.train.p10.defter.baslik", "sk.train.p10.karne.baslik", "sk.train.p10.tablo.baslik",
                    "sk.train.p12.defter", "sk.train.p12.ayna", "sk.train.p17.okumalarin", "sk.train.p18.karne.baslik",
                    "sk.train.p18.defter.okuma", "sk.train.p18.defter.piyasa")

KUCULTME = (".skTekSatir()", ".lineLimit(", ".minimumScaleFactor(")


def yorumsuz(t: str) -> str:
    return "\n".join(s.split("//", 1)[0] for s in t.splitlines())


def zincir(t: str, bas: str, son_isaret: str = "\n                ") -> str | None:
    """`bas`tan başlayan Text zincirini (sonraki aynı/üst girintili satıra dek) döndürür."""
    i = t.find(bas)
    if i < 0:
        return None
    satirlar = t[i:].split("\n")
    girinti = len(t[:i].split("\n")[-1]) - len(t[:i].split("\n")[-1].lstrip())
    out = [satirlar[0]]
    for s in satirlar[1:]:
        if s.strip() == "" or (len(s) - len(s.lstrip())) <= girinti:
            break
        out.append(s)
    return "\n".join(out)


def blok(t: str, bas: str, son: str) -> str | None:
    i = t.find(bas)
    j = t.find(son, i + 1) if i >= 0 else -1
    return t[i:j] if 0 <= i < j else None


def kotasyon_cagrilari(t: str) -> list[tuple[int, str]]:
    """`SKKotasyonSatiri(` çağrılarının (satır, argüman metni) listesi; parantez dengeli, dizge içi parantez sayılmaz."""
    out = []
    i = 0
    while True:
        j = t.find("SKKotasyonSatiri(", i)
        if j < 0:
            return out
        k, d, q = j + len("SKKotasyonSatiri("), 1, False
        while d > 0 and k < len(t):
            c = t[k]
            if c == '"' and t[k - 1] != "\\":
                q = not q
            elif not q:
                d += c == "("
                d -= c == ")"
            k += 1
        out.append((t.count("\n", 0, j) + 1, t[j:k]))
        i = k


def sarar_mi(yasa, iz: str, ad: str, z: str | None) -> None:
    if z is None:
        yasa["V1"].append(f"{ad}: zincir bulunamadı")
        return
    if ".skSatirSarar()" not in z:
        yasa[iz].append(f"{ad}: cümle sarmıyor (`skSatirSarar` yok)")
    for k in KUCULTME:
        if k in z:
            yasa[iz].append(f"{ad}: `{k}` — cümle küçülüp kesilir (AX1)")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("C0", "C1", "C2", "C3", "C4", "R1", "R2", "R3", "R4", "R5", "R6", "R7", "R8", "R9", "R10", "R11", "R12", "R13", "R14", "R15", "R16", "R17", "R18", "R19", "R20", "R21", "R22", "D1", "D2", "B1", "I1", "V1")}
    try:
        ham = {p: p.read_text(encoding="utf-8") for p in DOSYALAR}
    except OSError as e:
        print(f"🔴 x443_ax1_train: V1 · dosya okunamadı: {e}")
        return 1
    t = {p: yorumsuz(v) for p, v in ham.items()}

    # C0
    c0 = blok(ham[IKI], "// SK-SATIR-SARAR:BAS", "// SK-SATIR-SARAR:SON")
    if c0 is None:
        yasa["V1"].append("SKIkiKatman: SK-SATIR-SARAR bloğu yok")
    else:
        g = yorumsuz(c0)
        if "func skSatirSarar() -> some View" not in g or ".fixedSize(horizontal: false, vertical: true)" not in g \
                or ".multilineTextAlignment(.leading)" not in g:
            yasa["C0"].append("`skSatirSarar` sola yaslı + dikey `fixedSize` olmalı")
        for k in (".lineLimit(", ".minimumScaleFactor(", ".skTekSatir()"):
            if k in g:
                yasa["C0"].append(f"`skSatirSarar` `{k}` taşıyor — cümle sözleşmesi küçültmez, kesmez")

    # C1 — kural listesi
    o = t[OYN]
    dk = blok(o, "private func dersKarti(_ ders: SKTrainDersDetayDTO)", "static func bilgiKimligi")
    if dk is None:
        yasa["V1"].append("SKDersOynatici: dersKarti bulunamadı")
    else:
        if "SKYuzeyKarti(baslik: ders.kart.baslik, bilgi: Self.bilgiKimligi(ders.id), baslikSarar: true)" not in dk:
            yasa["C1"].append("oynatıcı kartının başlığı sarmıyor (`baslikSarar: true` yok)")
        sarar_mi(yasa, "C1", "oynatıcı vaat", zincir(dk, "Text(verbatim: ders.kart.vaat)"))
        # #541: kural satırları katlı bölüme (`SKDersNasilBolumu`) taşındı; satır zinciri aynı dosyada, rol/sarma sözleşmesi aynı.
        kural = zincir(o, 'Text(verbatim: "› " + satir)')
        sarar_mi(yasa, "C1", "kural satırı", kural)
        if kural is not None:
            roller = re.findall(r"\.rdlYazi\(\.(\w+)\)", kural)
            if roller != ["satirMetni"] or ".font(" in kural:
                yasa["C1"].append(f"kural satırı tek rol değil (`.satirMetni` bekleniyor, bulunan {roller}"
                                  f"{' + elle .font(' if '.font(' in kural else ''})")
        if o.count('"› " + satir') != 1:
            yasa["C1"].append("kural satırı birden çok yerde çiziliyor (tek bileşen olmalı)")

    # C2 — ders listesi kartı
    k = t[KART]
    if "SKYuzeyKarti(baslik: kart.baslik, bilgi: bilgiKimligi, baslikSarar: true)" not in k:
        yasa["C2"].append("ders listesi kart başlığı sarmıyor (`baslikSarar: true` yok)")
    sarar_mi(yasa, "C2", "ders listesi vaat", zincir(k, "Text(verbatim: kart.vaat)"))

    # C3 — Bugünün dersi
    kk = t[KOKU]
    sarar_mi(yasa, "C3", "bugünün dersi başlığı", zincir(kk, "Text(verbatim: d.baslik)"))
    if "SKYuzeyDurumu(metin: d.vaat, sarar: true)" not in kk:
        yasa["C3"].append("bugünün dersi vaadi sarmıyor (`SKYuzeyDurumu(metin: d.vaat, sarar: true)` yok)")

    # C4 — SKYuzeyKarti dalı
    y = t[YUZEY]
    if "var baslikSarar: Bool = false" not in y or not re.search(
            r"if baslikSarar \{\s*Text\([^\n]*\)\s*\.rdlYazi\(\.kartBasligi\)\s*\.foregroundStyle\(Color\.rdlMetin\)\s*\.skSatirSarar\(\)\s*\.layoutPriority\(1\)\s*\}", y):
        yasa["C4"].append("`SKYuzeyKarti.baslikSarar` dalı başlığı `skSatirSarar` ile çizmiyor")

    # R1 — P03 ızgarası
    p = t[P03]
    iz = blok(p, "struct SKP03IzlemeIzgarasi: View", "private static func metin(_ i: SKP03Sunum.Izleme)")
    sat = blok(ham[P03], "// P03-IZGARA-SATIRI:BAS", "// P03-IZGARA-SATIRI:SON")
    if iz is None or sat is None:
        yasa["V1"].append("SKP03Parcalari: izleme ızgarası / P03-IZGARA-SATIRI bloğu yok")
    else:
        s = yorumsuz(sat)
        if "Grid(alignment: .leadingFirstTextBaseline" not in iz or iz.count("Self.satir(") != 2:
            yasa["R1"].append("izleme ızgarası tek `Grid` değil (coin satırları + tur satırı aynı sütunlarda)")
        if "normalizeWidth(36)" in iz.replace(".frame(minWidth: normalizeWidth(36), alignment: .leading)", ""):
            yasa["R1"].append("etiket sütunu SABİT 36 pt (AX1'de «RO…» kesilir) — en az 36, doğal en")
        if not re.search(r"etiket\s*\.rdlYazi\(\.etiket\)\s*\.foregroundStyle\(Color\.rdlSoluk\)\s*\.skTekSatir\(\)\s*\.fixedSize\(\)\s*"
                         r"\.frame\(minWidth: normalizeWidth\(36\), alignment: \.leading\)", s):
            yasa["R1"].append("etiket doğal eninde tek satır değil (`.skTekSatir()` + `.fixedSize()` + minWidth 36)")
        if not re.search(r"soz\s*\.rdlYazi\(\.satirMetni\)\s*\.foregroundStyle\(sozRengi\)\s*\.skSatirSarar\(\)\s*\.layoutPriority\(1\)\s*"
                         r"Spacer\(minLength: normalizeWidth\(6\)\)", s):
            yasa["R1"].append("söz sarmıyor ya da değerle aynı hücrede değil (`skSatirSarar` + öncelik 1 + Spacer, değer sağda)")
        if not re.search(r"Text\(verbatim: deger\)\s*\.rdlYazi\(\.satirMetni\)\s*\.monospacedDigit\(\)\s*\.foregroundStyle\(degerRengi\)\s*"
                         r"\.lineLimit\(1\)\s*\.fixedSize\(\)", s):
            yasa["R1"].append("değer doğal eninde tek satır değil")
        if ".minimumScaleFactor(" in iz + s or iz.count(".skTekSatir()") != 1 or s.count(".skTekSatir()") != 1 \
                or not re.search(r"\.skTekSatir\(\)\s*\.fixedSize\(\)", s):
            yasa["R1"].append("ızgarada küçülen yazı var (tek `skTekSatir` yalnız etikette ve `.fixedSize()` ile) — aynı ızgarada iki punto")

    # R2 — almadığın seçenekler
    c = t[CAGRI]
    al = blok(c, "private func almadiginSatiri(_ t: SKTrainTurDTO)", "// MARK: - Parçalar")
    if al is None:
        al = blok(c, "private func almadiginSatiri(_ t: SKTrainTurDTO)", "private func rozet(")
    if al is None:
        yasa["V1"].append("SKKalipCagri: almadiginSatiri bulunamadı")
    elif "etiketSarar: true" not in al:
        yasa["R2"].append("almadığın satırı etiketi sarmıyor (`etiketSarar: true` yok; AX1 «SOLUSDT · NO CHOICE · NO…»)")
    kt = t[KOT]
    dal = blok(kt, "if etiketSarar || ortamSarar {", "} else {")
    sd = blok(kt, "private var yanYana: some View {", "private var tekSatir: some View {")
    uu = blok(kt, "private var ustUste: some View {", "private var yanYana: some View {")
    if dal is None or sd is None or uu is None:
        yasa["V1"].append("SKKotasyonSatiri: sarma dalı / yanYana / ustUste yok")
    else:
        # #445 / #446 ek (AX1 EN P17 «ALL ROUNDS» harf harf): uzun değer etiketi ezmez → sığmazsa üst üste.
        if not re.search(r"ViewThatFits\(in: \.horizontal\) \{\s*yanYana\s*ustUste\s*\}", dal):
            yasa["R2"].append("sarma dalında üst üste dizilişe geçiş yok (uzun değer etiketi harf harf ezer)")
        if not re.search(r"Text\(verbatim: etiket\)\s*\.rdlYazi\(\.satirMetni\)\s*\.foregroundStyle\(Color\.rdlSoluk\)\s*\.skSatirSarar\(\)\s*"
                         r"\.frame\(minWidth: 0, idealWidth: normalize\(Self\.etiketAsgari\), maxWidth: \.infinity, alignment: \.leading\)\s*\.layoutPriority\(1\)", sd):
            yasa["R2"].append("sarma dalında etiket `skSatirSarar` + asgari ideal en değil")
        if "Text(verbatim: etiket)" not in uu or ".skSatirSarar()" not in uu or ".fixedSize(horizontal: false, vertical: true)" not in uu \
                or ".skTekSatir()" in uu or ".lineLimit(" in uu or ".minimumScaleFactor(" in uu:
            yasa["R2"].append("üst üste dizilişte etiket / değer sarmıyor")
        if not re.search(r"Text\(verbatim: deger\)\s*\.rdlYazi\(\.satirMetni\)\s*\.monospacedDigit\(\)\s*"
                         r"\.foregroundStyle\(Self\.gorunenRenk\(deger: deger, renk: degerRengi\)\)\s*\.lineLimit\(1\)\s*\.fixedSize\(\)", sd):
            yasa["R2"].append("sarma dalında değer doğal eninde tek satır değil")
        for x in (".skTekSatir()", ".minimumScaleFactor("):
            if x in sd:
                yasa["R2"].append(f"sarma dalında `{x}` — küçülme")

    # R3 — Train'deki her kotasyon satırı sarar (ortam)
    if not re.search(r"private struct SKKotasyonEtiketiSararAnahtari: EnvironmentKey \{\s*static let defaultValue = false\s*\}", kt):
        yasa["R3"].append("ortam anahtarı yok ya da varsayılanı `false` değil (Terminal satırları da sarardı)")
    if "@Environment(\\.skKotasyonEtiketiSarar) private var ortamSarar" not in kt or kt.count("if etiketSarar || ortamSarar {") != 1:
        yasa["R3"].append("bileşen sarma dalı ortamı okumuyor (`if etiketSarar || ortamSarar`)")
    kb = t[KABUK]
    ds = blok(kb, "private struct SKDunyaSekmesi: View", "\n}\n")
    if ds is None or ds.count(".environment(\\.skKotasyonEtiketiSarar, dunya == .train)") != 1 \
            or kb.count("skKotasyonEtiketiSarar") != 1:
        yasa["R3"].append("Train yığını ortamı kurmuyor (`SKDunyaSekmesi`: `.environment(\\.skKotasyonEtiketiSarar, dunya == .train)`, tek yer)")
    for v in ("SKP18Vitrini()", "SKP16Vitrini()", "SKP17Vitrini()"):
        if t[KOORD].count(f"UIHostingController(rootView: {v}.environment(\\.skKotasyonEtiketiSarar, true))") != 1:
            yasa["R3"].append(f"vitrin kökü `{v}` ortamı kurmuyor (Train yığınıyla aynı görünmeli)")
    kot_say = 0
    for tp in sorted(TRAIN.rglob("*.swift")):
        try:
            kod = yorumsuz(tp.read_text(encoding="utf-8"))
        except OSError as e:
            yasa["V1"].append(f"{tp.name} okunamadı: {e}")
            continue
        if "skKotasyonEtiketiSarar, false" in kod:
            yasa["R3"].append(f"{tp.relative_to(KOK)}: Train içinde ortam `false`a çekiliyor")
        for satir, arg in kotasyon_cagrilari(kod):
            kot_say += 1
            if "etiketSarar: false" in arg:
                yasa["R3"].append(f"{tp.relative_to(KOK)}:{satir} `SKKotasyonSatiri` ortamı `etiketSarar: false` ile eziyor")
    if kot_say < ASGARI_KOTASYON:
        yasa["V1"].append(f"Train'de {kot_say} kotasyon satırı bulundu (< {ASGARI_KOTASYON}) — tarama daraldı")

    # R4 — P18 piyasa tablosu başlığı
    pt = t[P18T]
    if not re.search(r'private static var baslik: some View \{\s*Text\(AppLocale\.t\("sk\.train\.p18\.defter\.piyasa", value: "Market readings"\)\)\s*'
                     r'\.rdlYazi\(\.etiket\)\s*\.foregroundStyle\(Color\.rdlSoluk\)\s*\.skTekSatir\(\)\s*\.fixedSize\(\)\s*\}', pt):
        yasa["R4"].append("P18 tablo başlığı doğal eninde değil (AX1'de «MARKET R…»)")
    if not re.search(r"ViewThatFits\(in: \.horizontal\) \{\s*HStack\(spacing: normalizeWidth\(8\)\) \{\s*Self\.baslik\s*Spacer\(minLength: 0\)\s*rozet\.fixedSize\(\)\s*\}\s*"
                     r"VStack\(alignment: \.leading, spacing: normalizeHeight\(4\)\) \{\s*Self\.baslik\s*rozet\s*\}", pt):
        yasa["R4"].append("P18 tablo başlığı + rozet sığmazsa alt alta inmiyor (`ViewThatFits`)")

    # R5 — okuma birimi
    ob = blok(ham[IKI], "// SK-OKUMA-BIRIMI:BAS", "// SK-OKUMA-BIRIMI:SON")
    if ob is None:
        yasa["V1"].append("SKIkiKatman: SK-OKUMA-BIRIMI bloğu yok")
    elif 'static let bolunmez: Character = "\\u{00A0}"' not in ob \
            or 's.replacingOccurrences(of: " ", with: String(bolunmez))' not in ob:
        yasa["R5"].append("`SKOkumaBirimi.bir` boşlukları bölünmez boşluğa (U+00A0) çevirmiyor — «· ETH» alt satıra düşer")

    # R6 — P18 son pencereler
    ak = t[AKIS]
    df = blok(ak, "private var defter: some View", "\n}")
    kl = blok(ham[KOT], "// SK-BIRIM-LISTESI:BAS", "// SK-BIRIM-LISTESI:SON")
    if df is None or kl is None:
        yasa["V1"].append("P18 defter / SK-BIRIM-LISTESI bloğu yok")
    else:
        if "SKBirimListesi(satirlar:" not in df or "SKKotasyonSatiri(" in df:
            yasa["R6"].append("P18 son pencereler satır başına `SKKotasyonSatiri` (iki diziliş) — `SKBirimListesi` olmalı")
        if "etiket: SKP18Sunum.pencereSozu(W: k.W, sym: k.sym)" not in df:
            yasa["R6"].append("P18 son pencereler etiketi `pencereSozu` değil")
        g = yorumsuz(kl)
        if "ViewThatFits(in: .horizontal) {" not in g or g.count("ForEach(satirlar)") != 2:
            yasa["R6"].append("`SKBirimListesi` liste başına tek diziliş seçmiyor (`ViewThatFits`, iki dal)")
        if "Text(verbatim: SKOkumaBirimi.bir(s.etiket))" not in g:
            yasa["R6"].append("`SKBirimListesi` etiketi okuma birimi değil — «PENCERE 18:00 / · ETH» bölünür")
        if not re.search(r"etiket\(s\)\.lineLimit\(1\)\.fixedSize\(\)\s*Spacer\(minLength: normalize\(8\)\)\s*deger\(s\)\.lineLimit\(1\)\.fixedSize\(\)", g):
            yasa["R6"].append("yan yana dal doğal eninde değil (etiket + değer `fixedSize`)")
        if "etiket(s).skSatirSarar()" not in g or ".frame(maxWidth: .infinity, alignment: .trailing)" not in g:
            yasa["R6"].append("iki satır dalı etiket üstte (sarar) / değer altta sağda değil")
        for x in (".skTekSatir()", ".minimumScaleFactor(", ".rdlYazi(.etiket)"):
            if x in g:
                yasa["R6"].append(f"`SKBirimListesi` `{x}` taşıyor (küçülme / ikinci rol)")

    # R7 — tur başlığı
    td = blok(ham[TURD], "// TUR-BASLIGI:BAS", "// TUR-BASLIGI:SON")
    bm = blok(t[TURD], "private var baslikMetni: Text {", "\n    }\n")
    if td is None or bm is None:
        yasa["V1"].append("SKTurDurumu: TUR-BASLIGI bloğu / baslikMetni yok")
    else:
        g = yorumsuz(td)
        if not re.search(r"baslikMetni\s*\.rdlYazi\(\.satirMetni\)\s*\.monospacedDigit\(\)\s*\.skSatirSarar\(\)\s*\.layoutPriority\(1\)", g):
            yasa["R7"].append("tur başlığı tek metin + `.satirMetni` + `skSatirSarar` değil")
        for x in (".skTekSatir()", ".minimumScaleFactor(", ".rdlYazi(.etiket)", "Text(verbatim: sayac)", "Text(verbatim: etiket)"):
            if x in g:
                yasa["R7"].append(f"tur başlığı bloğunda `{x}` — iki boy / kesik («BTC · 15…»)")
        if not re.search(r"SKTurGeriSayimi\(bitis: bitis, doldu: sureDoldu\)\s*\.fixedSize\(\)", g) \
                or not re.search(r"SKRozet\(metin: rozetMetni, renk: rozetRengi, bicim: \.cerceve\)\s*\.fixedSize\(\)", g):
            yasa["R7"].append("geri sayım / rozet doğal eninde değil")
        if "Text(verbatim: SKOkumaBirimi.bir(sayac))" not in bm or 'Text(verbatim: "  " + SKOkumaBirimi.bir(etiket))' not in bm \
                or bm.count("Text(") != 2 or "rdlYazi" in bm:
            yasa["R7"].append("`baslikMetni` iki okuma birimi tek `Text` değil")

    # R8 — büyük değer üçlüsü (tek bileşen + kullanım + tarama)
    uc = blok(ham[KOT], "// SK-BUYUK-UCLU:BAS", "// SK-BUYUK-UCLU:SON")
    if uc is None:
        yasa["V1"].append("SKKotasyonSatiri: SK-BUYUK-UCLU bloğu yok")
    else:
        g = yorumsuz(uc)
        if "ViewThatFits(in: .horizontal) {" not in g or "HStack(alignment: .top, spacing: normalizeWidth(24))" not in g:
            yasa["R8"].append("üçlü sığmazsa satırlara inmiyor (`ViewThatFits`) ya da sütun arası 24 değil (AX1 EN «YOUR HITS LAZY HITS»)")
        if "Self.etiket(k.etiket).fixedSize()" not in g or "Self.etiket(k.etiket).layoutPriority(1)" not in g \
                or not re.search(r"\.rdlYazi\(\.etiket\)\s*\.foregroundStyle\(Color\.rdlSoluk\)\s*\.skSatirSarar\(\)", g):
            yasa["R8"].append("üçlü etiketi doğal eninde / sararak çizilmiyor")
        if not re.search(r"\.rdlYazi\(\.buyukDeger\)\s*\.monospacedDigit\(\)\s*\.foregroundStyle\([^\n]*\)\s*\.skTekSatir\(\)\s*\.fixedSize\(\)", g):
            yasa["R8"].append("üçlü değeri doğal eninde değil")
        if ".minimumScaleFactor(" in g or g.count(".skTekSatir()") != 1 or not re.search(r"\.skTekSatir\(\)\s*\.fixedSize\(\)", g):
            yasa["R8"].append("üçlüde küçülen yazı (tek `skTekSatir` yalnız değerde, `.fixedSize()` ile) — AX1 «ARALIK TEP…»")
        if g.count(".accessibilityElement(children: .combine)") < 2:
            yasa["R8"].append("üçlü sütun / satır tek VoiceOver öğesi değil")
    p3 = blok(ham[P03], "// P03-UCLU:BAS", "// P03-UCLU:SON")
    tu = blok(t[P03], "struct SKP03Uclusu: View", "\n}")
    if p3 is None or tu is None:
        yasa["V1"].append("SKP03Parcalari: P03-UCLU bloğu / SKP03Uclusu yok")
    else:
        if "SKBuyukUclu(kolonlar:" not in yorumsuz(p3):
            yasa["R8"].append("P03 aralık · fiyat üçlüsü ortak `SKBuyukUclu` değil")
        if "SKBuyukUclu(kolonlar:" not in tu:
            yasa["R8"].append("P03 tur sonu üçlüsü ortak `SKBuyukUclu` değil")
    for p, ad, cipa in ((P10K, "P10 karne", 'SKBuyukUclu(kolonlar: [\n                Self.buyuk('), (P10P, "P10 sayaç", "SKBuyukUclu(kolonlar: [\n            hucre("),
                        (P15K, "P15 karne", "SKBuyukUclu(kolonlar: k.uclu.map"), (P16K, "P16 karne", "SKBuyukUclu(kolonlar: k5.uclu.map")):
        if cipa not in t[p]:
            yasa["R8"].append(f"{ad} büyük değer üçlüsü ortak `SKBuyukUclu` değil (#451: AX1 «TEMBEL İS…»)")
    elle = re.compile(r"VStack\(alignment: \.leading[^\n]*\{\s*\n\s*Text\(verbatim: [^\n]*\.rdlYazi\(\.etiket\)[^\n]*\.skTekSatir\(\)\s*\n"
                      r"\s*Text\(verbatim: [^\n]*\.rdlYazi\(\.buyukDeger\)[^}]*?\}\s*\n\s*\.frame\(maxWidth: \.infinity, alignment: \.leading\)")
    for tp in sorted(TRAIN.rglob("*.swift")):
        try:
            kod = yorumsuz(tp.read_text(encoding="utf-8"))
        except OSError as e:
            yasa["V1"].append(f"{tp.name} okunamadı: {e}")
            continue
        for m in elle.finditer(kod):
            yasa["R8"].append(f"{tp.relative_to(U)}:{kod[:m.start()].count(chr(10)) + 1}: elle büyük değer üçlüsü sütunu "
                              "(etiket `skTekSatir` → AX1 «TEMBEL İS…»; `SKBuyukUclu`)")

    # R9 — ders meta satırı
    for p, bas, ad in ((KART, "Text(verbatim: sure)", "ders listesi"), (OYN, "Text(verbatim: sure)", "oynatıcı"),
                       (KOKU, "Text(verbatim: s)\n                    .rdlYazi(.etiket)", "Train kökü")):
        z = zincir(t[p], bas)
        if z is None:
            yasa["V1"].append(f"{ad}: meta satırı bulunamadı")
            continue
        if ".skSatirSarar()" not in z or ".rdlYazi(.etiket)" not in z or ".monospacedDigit()" not in z:
            yasa["R9"].append(f"{ad}: meta satırı sarmıyor ya da tek görünüm değil (`.etiket` + `monospacedDigit` + `skSatirSarar`)")
        for x in KUCULTME:
            if x in z:
                yasa["R9"].append(f"{ad}: meta satırı `{x}` — «…KAPATINCA Bİ…»")

    # R10 — defter ızgarası
    dz = blok(ham[KOT], "// SK-DEFTER-IZGARASI:BAS", "// SK-DEFTER-IZGARASI:SON")
    if dz is None:
        yasa["V1"].append("SKKotasyonSatiri: SK-DEFTER-IZGARASI bloğu yok")
    else:
        g = yorumsuz(dz)
        if "Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: normalizeWidth(12)" not in g:
            yasa["R10"].append("defter ızgarası tek `Grid` + sütun arası 12 değil («N SHARE» bitişir)")
        if not re.search(r"\.skTekSatir\(\)\s*\.fixedSize\(\)\s*\.gridColumnAlignment\(hiza\(i\)\)", g):
            yasa["R10"].append("sayı sütunu doğal eninde değil")
        if "(i == 0 && esnek.contains(0)) || solaDayali.contains(i) ? .leading : .trailing" not in g \
                or "var esnek: Set<Int> = [0]" not in g:
            yasa["R10"].append("sayı sütunu sağa dayalı / ilk sütun esnek varsayılanı değil")
        if not re.search(r"if esnek\.contains\(i\) \{\s*Text\(verbatim: m\)[^}]*?\.skSatirSarar\(\)\s*"
                         r"\.frame\(minWidth: 0, idealWidth: normalizeWidth\(Self\.esnekAsgari\), maxWidth: \.infinity, alignment:", g):
            yasa["R10"].append("esnek sütun kalan eni alıp sarmıyor / ideal eni asgari değil (sığmayan ızgara yığına geçemez)")
        # AX1 EN P17 (denetci-3 RET ek): doğal sütunlar ekrana sığmazsa esnek sütun 0 ene ezilmez → yığın dizilişi.
        if not re.search(r"ViewThatFits\(in: \.horizontal\) \{\s*izgara\s*yigin\s*\}", g) \
                or "static let esnekAsgari: CGFloat = 64" not in g:
            yasa["R10"].append("sığmayan ızgaranın yığın dizilişi yok (AX1'de esnek sütun ezilir)")
        yg = g[g.find("private var yigin: some View"):g.find("private var izgara: some View")]
        if "basliklar[i]" not in yg or ".skSatirSarar()" not in yg or ".skTekSatir()" in yg or ".accessibilityElement(children: .combine)" not in yg:
            yasa["R10"].append("yığın dizilişi «BAŞLIK … değer» satırı sarmıyor / satır tek VoiceOver öğesi değil")
        if "frame(width:" in g or ".minimumScaleFactor(" in g:
            yasa["R10"].append("defter ızgarasında sabit sütun eni / küçültme")
    si = blok(t[P16P], "struct SKP16SonItkiler: View", "\n}")
    if si is None:
        yasa["V1"].append("SKP16Parcalari: SKP16SonItkiler yok")
    else:
        if "SKDefterIzgarasi(basliklar:" not in si or "satirRolu: .satir)" not in si or "normalizeWidth(56)" in si:
            yasa["R10"].append("P16 son itkiler `SKDefterIzgarasi` değil ya da sabit 56 pt sütun duruyor (AX1 «CAND…»)")
        if "SKOkumaBirimi.bir(SKP09Sunum.saat(i.mumMs)" not in si:
            yasa["R10"].append("P16 son itkiler «hh:mm BTC ↑» okuma birimi değil")
    for p, ad in ((P18T, "P18 piyasa"), (P15K, "P15 karne"), (P16K, "P16 karne")):
        kod = t[p]
        if "SKDefterIzgarasi(basliklar:" not in kod:
            yasa["R10"].append(f"{ad} tablosu `SKDefterIzgarasi` değil (tek rol)")
        if "frame(width: i == 0 ? nil" in kod:
            yasa["R10"].append(f"{ad}: sabit sütun eni duruyor (AX1 «N SHARE» bitişik)")

    # R11 — karne tablosu = SKDefterIzgarasi (rol kuralı) + Train taraması
    for p, ad, eski in ((P10K, "P10 korelasyon", "func satir(_ cift:"), (P10K, "P10 tahmin defteri", "SKP10DefterSatiri"), (P11K, "P11 defter", "SKP11DefterSatiri"),
                        (P12K, "P12 defter", "SKP12DefterSatiri"), (P17K, "P17 okumalar", "GridRow"),
                        (BOLGE, "P04 bölge karnesi", None)):
        kod = t[p]
        cipa = {"P10 korelasyon": 'SKDefterIzgarasi(basliklar: [AppLocale.t("sk.train.p10.tablo.cift"',
                "P10 tahmin defteri": "SKDefterIzgarasi(basliklar: [],"}.get(ad, "SKDefterIzgarasi(basliklar:")
        if cipa not in kod:
            yasa["R11"].append(f"{ad} tablosu `SKDefterIzgarasi` değil (karne tablosu tek rol)")
        if eski and eski in kod:
            yasa["R11"].append(f"{ad}: eski tablo yapısı `{eski}` duruyor")
    bk = blok(t[BOLGE], "struct SKBolgeKarnesi: View", "private struct Satir")
    if bk is None:
        yasa["V1"].append("SKKalipBolge: SKBolgeKarnesi yok")
    elif "GridRow" in bk or "Grid(" in bk:
        yasa["R11"].append("P04 bölge karnesi elle `Grid` / `GridRow` (ızgara dışı ikinci kalıp)")
    if ".fontWeight(kalin ? .semibold : nil)" not in t[KOT] or "kalin: $0.rol == .veri" not in t[P10K]:
        yasa["R11"].append("P10 `veri` hücresi yarı kalın değil (pilot `.tablo b`)")
    sabit_istisna = {TRAIN / "SKP05Parcalari.swift"}   # ölçer satırı: çubuklu gösterge, karne tablosu değil
    sabit = (re.compile(r"\.skTekSatir\(\)\s*\.frame\(width:"), re.compile(r"\.frame\(width:[^\n]*\)\s*\.skTekSatir\(\)"))
    sabit_say = 0
    for tp in sorted(TRAIN.rglob("*.swift")):
        if tp in sabit_istisna:
            continue
        try:
            kod = yorumsuz(tp.read_text(encoding="utf-8"))
        except OSError as e:
            yasa["V1"].append(f"{tp.name} okunamadı: {e}")
            continue
        sabit_say += 1
        for rx in sabit:
            for m in rx.finditer(kod):
                yasa["R11"].append(f"{tp.relative_to(U)}:{kod[:m.start()].count(chr(10)) + 1}: sabit sütun eni + `skTekSatir` "
                                   "(karne sütunu AX1'de küçülüp kesilir → `SKDefterIzgarasi`)")
    if sabit_say < 60:
        yasa["V1"].append(f"R11 taraması {sabit_say} Train dosyası gördü (< 60) — tarama daraldı")

    # R12 — #458 P03 «Kırılım defterin» + P05 YAKIN / KOVALAMA = SKDefterIzgarasi; Train'de tavanlı sütun yok
    try:
        kk = yorumsuz(KALIPK.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"SKKalipKarnesi okunamadı: {e}")
        kk = ""
    p03 = blok(kk, "private struct SKP03Karnesi: View", "private var almadiklarin: some View")
    p05 = blok(kk, "private struct SKP05Karnesi: View", "private static func dolu(")
    if p03 is None or p05 is None:
        yasa["V1"].append("SKKalipKarnesi: SKP03Karnesi / SKP05Karnesi bloğu yok")
    else:
        if 'SKDefterIzgarasi(basliklar: [AppLocale.t("sk.train.p03.tablo.secim"' not in p03 \
                or "satirlar: Self.secimler.map { Self.satir(" not in p03 or "-> [SKDefterIzgarasi.Hucre]" not in p03:
            yasa["R12"].append("P03 «Kırılım defterin» tablosu `SKDefterIzgarasi` değil (AX1 «NET…» kesik, tutar küçülür)")
        if 'SKDefterIzgarasi(\n            basliklar: ["", AppLocale.t("sk.train.p05.yakin"' not in p05:
            yasa["R12"].append("P05 YAKIN / KOVALAMA tablosu `SKDefterIzgarasi` değil (karne tablosu tek rol)")
        # AX1 TR (#458 kare): esnek ad sütunu sözcük ortasından bölündü («SEÇİLMED / İ») → ad sütunu okuma birimli.
        for ad, b in (("P03", p03), ("P05", p05)):
            if "birimli: [0])" not in b:
                yasa["R12"].append(f"{ad} tablosu ad sütunu `birimli: [0]` değil (AX1 TR «SEÇİLMED / İ» harf bölünmesi)")
    if "SKKarneTabloSatiri" in kk:
        yasa["R12"].append("SKKalipKarnesi: eski `SKKarneTabloSatiri` (sabit 52 / 84 pt sütun + `skTekSatir`) duruyor")
    if ".minimumScaleFactor(" in kk:
        yasa["R12"].append("SKKalipKarnesi: `minimumScaleFactor` — karne yazısı AX1'de küçülür")
    # Rol kuralı (denetci-3 #458 RET ek): Train dışındaki tek sabit sütunlu defter satırı, Manipulation TAPE
    # (`SKManipSeritKarti`; ref402 AX1 TR + EN «DEF…», fiyat / tutar küçülüyordu) ortak defter satırı `SKDefterIkiYan`.
    try:
        mk = yorumsuz(MANIP.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"SKManipDefterKarti okunamadı: {e}")
        mk = ""
    sk = blok(mk, "struct SKManipSeritKarti: View", "\n}") if mk else None
    if sk is None:
        yasa["V1"].append("SKManipDefterKarti: SKManipSeritKarti yok")
    else:
        if "SKDefterIkiYan(sol: { sarar in" not in sk or sk.count(".skSatirSarar(dogalEn: !sarar)") != 4:
            yasa["R12"].append("Manipulation TAPE satırı `SKDefterIkiYan` değil / parçalar iki hâlli sözleşmeden geçmiyor (AX1 «DEF…»)")
        if ".skTekSatir()" in sk or ".minimumScaleFactor(" in sk or "frame(width:" in sk:
            yasa["R12"].append("Manipulation TAPE: `skTekSatir` / küçültme / sabit sütun eni geri geldi (AX1 «DEF…»)")
        if "frame(minWidth: normalizeWidth(44), alignment: .trailing)" not in sk or "r.mine ? Color.rdlVurgu.opacity(0.08)" not in sk:
            yasa["R12"].append("Manipulation TAPE: yer sütunu en az 44 pt hizası ya da «SEN» satır vurgusu yok (eksiltme)")
    # R13 — rozet küçülmez (SKRozet + SKCanliRozeti + çağrı zinciri taraması)
    try:
        rz = yorumsuz(ROZET.read_text(encoding="utf-8"))
        cz = yorumsuz(CANLI.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"rozet dosyası okunamadı: {e}")
        rz = cz = ""
    rg = blok(rz, "struct SKRozet: View", "\n}") or ""
    if not rg:
        yasa["V1"].append("SKRozet gövdesi yok")
    else:
        if ".skTekSatir()" in rg or ".minimumScaleFactor(" in rg:
            yasa["R13"].append("SKRozet: `skTekSatir` / `minimumScaleFactor` — rozet yazısı AX1'de küçülür")
        if not re.search(r"RDLCarpanliMetin\(metin\)\s*\.rdlYazi\(\.rozet\)\s*\.skSatirSarar\(dogalEn: true\)", rg):
            yasa["R13"].append("SKRozet yazısı tek satır doğal en değil (`skSatirSarar(dogalEn: true)`)")
        if "frame(height: RDLOlcu.rozetYuksekligi)" in rg or "frame(minHeight: RDLOlcu.rozetYuksekligi)" not in rg:
            yasa["R13"].append("SKRozet boyu sabit (18 pt) — AX1'de yazı sığmaz, küçülür; `frame(minHeight:)` olmalı")
    if cz:
        if ".skTekSatir()" in cz or ".minimumScaleFactor(" in cz or "frame(height: RDLOlcu.rozetYuksekligi)" in cz:
            yasa["R13"].append("SKCanliRozeti / SKSanalDolarRozeti: rozet yazısı küçülür ya da boy sabit (aynı rol)")
        if cz.count(".skSatirSarar(dogalEn: true)") < 5 or cz.count("frame(minHeight: RDLOlcu.rozetYuksekligi)") < 5:
            yasa["R13"].append("SKCanliRozeti / SKSanalDolarRozeti: beş rozet dalı doğal en + taban boy değil")
    rzsay = 0
    for tp in sorted((U).rglob("*.swift")):
        try:
            kod = tp.read_text(encoding="utf-8")
        except OSError:
            continue
        for m in re.finditer(r"SKRozet\(", kod):
            i, d = m.end(), 1
            while d and i < len(kod):
                d += {"(": 1, ")": -1}.get(kod[i], 0)
                i += 1
            rzsay += 1
            zm = re.match(r"(\s*\.[a-zA-Z]+\([^\n]*\))+", kod[i:i + 300])
            if zm and re.search(r"minimumScaleFactor|skTekSatir|frame\((max)?[wW]idth|lineLimit|frame\(height", zm.group(0)):
                yasa["R13"].append(f"{tp.relative_to(U)}:{kod[:m.start()].count(chr(10)) + 1}: SKRozet çağrısı dıştan küçültülüyor / sınırlanıyor")
    if rzsay < 150:
        yasa["V1"].append(f"R13 taraması {rzsay} SKRozet çağrısı gördü (< 150) — tarama daraldı")

    tavan = (re.compile(r"\.skTekSatir\(\)\s*\.frame\(maxWidth:[^\n]*normalizeWidth\("),
             re.compile(r"\.frame\(maxWidth:[^\n]*normalizeWidth\([^\n]*\)\s*\.skTekSatir\(\)"))
    for tp in sorted(TRAIN.rglob("*.swift")):
        try:
            kod = yorumsuz(tp.read_text(encoding="utf-8"))
        except OSError:
            continue
        for rx in tavan:
            for m in rx.finditer(kod):
                yasa["R12"].append(f"{tp.relative_to(U)}:{kod[:m.start()].count(chr(10)) + 1}: tavanlı sütun eni + `skTekSatir` "
                                   "(AX1'de başlık «…» ile kesilir, değer küçülür → `SKDefterIzgarasi`)")

    yasa_453_455(yasa)
    yasa_469(yasa)
    yasa_carpan_x(yasa)
    yasa_470(yasa)
    yasa_481(yasa)
    yasa_483(yasa)
    yasa_485(yasa)
    yasa_490(yasa)
    yasa_488(yasa)

    kirmizi = [(h, m) for h, l in yasa.items() for m in l]
    if kirmizi:
        print("🔴 x443_ax1_train")
        for h, m in kirmizi:
            print(f"  {h} · {m}")
        return 1
    print(f"✅ x443_ax1_train: {len(DOSYALAR)} dosya · {len(yasa)} yasa · R3 Train'de {kot_say} kotasyon satırı sarar · C0 cümle sözleşmesi sarar, küçültmez · C1 P01–P18 kural listesi + vaat + başlık sarar, tek rol · "
          "C2 ders listesi başlık + vaat · C3 bugünün dersi · C4 SKYuzeyKarti dalı · R1 P03 ızgarası Grid, etiket doğal en · "
          f"R2 almadığın satırı sarar · R5 okuma birimi · R6 P18 son pencereler tek diziliş · R7 tur başlığı tek metin · R8 büyük değer üçlüsü tek bileşen · R9 meta satırı · R10 defter ızgarası · R11 karne tablosu = ızgara, Train'de sabit sütun yok · R12 P03 kırılım + P05 tablosu ızgara, tavanlı sütun yok · R13 rozet küçülmez · R14 rozet puntosu küçülmez ({_R14_SAY[0]} zincir) · R15 Terminal satırı kesilmez · R16 çarpan tek x · R17 Classic Activity kesilmez ({_R17_SAY[0]} kart alt satırı) · R18 Ranked kulvar kartı taşmaz ({_R18_SAY[0]} ViewThatFits satırı) · R19 imzalı işlem kaydı kesilmez ({_R19_SAY[0]} başlık) · R20 onboarding marka adı kesilmez · R21 kayıt ailesinin yan yana kotasyonu kesilmez ({_R21_SAY[0]} blok) · R22 SK eşiği kesilmez · "
          "D1 defter satırı iki yan, kesilmez · D2 Train durum cümlesi sarar · B1 karne başlığı tek rol · I1 P10 tahmin defteri birimli ızgara")
    return 0


def yasa_453_455(yasa: dict[str, list[str]]) -> None:
    try:
        t = {p: p.read_text(encoding="utf-8") for p in (DEFTER, KALIPK, P18K, P11O, P10O, IKI, KOT, P10K, P15K, P16K)}
    except OSError as e:
        yasa["V1"].append(f"#453–455 dosyası okunamadı: {e}")
        return
    y = {p: yorumsuz(k) for p, k in t.items()}

    # D1 — defter satırı
    d = y[DEFTER]
    ik = blok(d, "struct SKDefterIkiYan", "\n}\n")
    if ik is None:
        yasa["V1"].append("SKDefter: SKDefterIkiYan yok")
    else:
        if ik.count("ViewThatFits(in: .horizontal)") < 3:
            yasa["D1"].append("SKDefterIkiYan: yan yana / iki satır / grup içi alt alta `ViewThatFits` zinciri eksik")
        if "sol(true)" not in ik or "sag(true)" not in ik or "alignment: .trailing" not in ik:
            yasa["D1"].append("SKDefterIkiYan: sığmazsa sol grup üstte, sağ grup altında sağa dayalı değil")
    for k in KUCULTME:
        if k in d:
            yasa["D1"].append(f"SKDefter.swift: `{k}` — defter satırı AX1'de küçülüp «…» ile kesilir")
    if d.count(".skSatirSarar(dogalEn: !sarar)") < 7:
        yasa["D1"].append("defter yazıları iki hâlli sözleşmeden (`skSatirSarar(dogalEn: !sarar)`) geçmiyor")
    ik_sarar = blok(y[IKI], "func skSatirSarar(dogalEn: Bool) -> some View", "\n    }")
    if ik_sarar is None or ".fixedSize(horizontal: dogalEn, vertical: true)" not in ik_sarar \
            or any(k in ik_sarar for k in (".lineLimit(", ".minimumScaleFactor(", ".skTekSatir()")):
        yasa["D1"].append("`skSatirSarar(dogalEn:)` doğal en / sarar değil ya da küçültür (`SK-SATIR-SARAR`)")
    for ad, bas, son in (("tur satırı", "private struct SKDefterSatirGorunumu", "\n}\n"),
                         ("dolum satırı", "private struct SKDolumSatiri", "private var yon"),
                         ("funding satırı", "struct SKFundingSatiri", "private var anMetni")):
        b = blok(d, bas, son)
        if b is None:
            yasa["V1"].append(f"SKDefter: {ad} bulunamadı")
        elif "SKDefterIkiYan(" not in b or "HStack(" in b:
            yasa["D1"].append(f"{ad}: `SKDefterIkiYan` değil (tek satır HStack AX1'de keser)")

    # D2 — Train durum cümlesi
    yd = blok(y[IKI], "struct SKYuzeyDurumu: View", "\n}\n")
    if yd is None:
        yasa["V1"].append("SKIkiKatman: SKYuzeyDurumu yok")
    elif "@Environment(\\.skKotasyonEtiketiSarar) private var trainSarar" not in yd or "if sarar || trainSarar || yiginSarar {" not in yd:
        yasa["D2"].append("SKYuzeyDurumu Train ortamında sarmıyor (P11 bileti AX1 «…fiyat kapatır.…»)")
    for p, ad in ((P11O, "P11 ölçümü"), (P10O, "P10 ölçümü")):
        if ".environment(\\.skKotasyonEtiketiSarar, true)" not in y[p]:
            yasa["D2"].append(f"{ad}: Train ortamı kurulmuyor (kare uygulamadaki gibi değil)")
    if ".fixedSize(horizontal: false, vertical: true)" not in y[P11O]:
        yasa["D2"].append("P11 ölçümü dikey `fixedSize` yok (ImageRenderer yazıyı ölçek tabanına indirir)")

    # B1 — karne başlık rolü
    kb = blok(y[KALIPK], "struct SKKarneBasligi<Sag: View>: View", "\n}\n")
    if kb is None:
        yasa["V1"].append("SKKalipKarnesi: SKKarneBasligi<Sag> yok (ortak başlık)")
    else:
        if ".rdlYazi(.satirMetni)" not in kb or "Color.rdlMetin" not in kb or ".skSatirSarar()" not in kb:
            yasa["B1"].append("SKKarneBasligi: `.satirMetni` + `rdlMetin` + `skSatirSarar` değil (pilot `kart-bas`)")
        for k in KUCULTME + (".kartBasligi", ".etiket", "buyukHarf"):
            if k in kb:
                yasa["B1"].append(f"SKKarneBasligi: `{k}` — başlık küçülür ya da başka rolde yazılır")
    if "private struct SKKarneBasligi" in y[KALIPK]:
        yasa["B1"].append("SKKarneBasligi özel (private) — öteki karneler ortak bileşene bağlanamaz")
    karneler = sorted(TRAIN.glob("SK*Karnesi.swift"))
    if len(karneler) < 13:
        yasa["V1"].append(f"B1 taraması {len(karneler)} karne dosyası gördü (< 13)")
    cagri = 0
    for kp in karneler:
        kod = yorumsuz(kp.read_text(encoding="utf-8"))
        cagri += kod.count("SKKarneBasligi(metin:")
        if ".rdlYazi(.kartBasligi)" in kod:
            yasa["B1"].append(f"{kp.name}: karne başlığı `.kartBasligi` (P18 «Fark turu» kalın/büyük)")
        for key in KARNE_BASLIKLARI:
            i = kod.find(f'"{key}"')
            while i >= 0:
                bas = kod.rfind("\n", 0, i)
                satir = kod[bas:kod.find("\n", i)]
                if "SKKarneBasligi(metin:" not in satir and "soz.t(" not in satir:
                    yasa["B1"].append(f"{kp.name}: «{key}» başlığı `SKKarneBasligi` dışında çiziliyor")
                i = kod.find(f'"{key}"', i + 1)
    if "private func etiket(" in y[P18K]:
        yasa["B1"].append("SKP18Karnesi: gri etiket başlık yardımcısı duruyor («OKUMALARIN» büyük harf)")
    for p, ad, cipa in ((P15K, "P15", "SKKarneBasligi(metin: m)"), (P16K, "P16", "SKKarneBasligi(metin: m)"),
                        (P16K, "P16 tur özeti", "SKKarneBasligi(metin: k5.baslik)"),
                        (P16K, "P16 tur karnesi", "SKKarneBasligi(metin: k5.turKarnesiBaslik)")):
        if cipa not in y[p]:
            yasa["B1"].append(f"{ad} karne başlığı ortak `SKKarneBasligi` değil")
    if cagri < ASGARI_KARNE_BASLIGI:
        yasa["V1"].append(f"B1: {cagri} `SKKarneBasligi` çağrısı (< {ASGARI_KARNE_BASLIGI}) — tarama daraldı")

    # I1 — P10 tahmin defteri
    kt = y[KOT]
    bd = blok(kt, "struct SKBirimIdealDuzeni: Layout", "func explicitAlignment(")
    if bd is None:
        yasa["V1"].append("SKKotasyonSatiri: SKBirimIdealDuzeni yok")
    elif "guard let w = proposal.width else { return (enDar, enDar) }" not in bd \
            or "return (esnek ? max(w, enDar) : enDar, enDar)" not in bd:
        yasa["I1"].append("SKBirimIdealDuzeni: ideal / en dar en en uzun birim değil (ızgara 402 pt L'de yığına düşer)")
    if "var birimli: Set<Int> = []" not in kt or "if birimli.contains(i) {" not in kt or 'm.split(separator: " ").joined(separator: "\\n")' not in kt:
        yasa["I1"].append("SKDefterIzgarasi: birimli sütun dalı yok")
    if "} else if solaDayali.contains(i), i >= basliklar.count || basliklar[i].isEmpty {" not in kt:
        yasa["I1"].append("SKDefterIzgarasi yığını: başlıksız sola dayalı hücre (P10 çifti) sağa yaslı")
    p10 = y[P10K]
    if "esnek: [1], solaDayali: [0, 1], birimli: [0, 1])" not in p10 or "Self.saatBirimleri(s.saat)" not in p10 \
            or "SKOkumaBirimi.bir(s.cift)" not in p10:
        yasa["I1"].append("P10 tahmin defteri birimli değil (saat «5 Kas 14:56» ızgarayı taşırır, 402 pt L'de 4 satırlık yığın)")
    if "SKOkumaBirimi.bir(String(saat[..<ayrac]))" not in p10:
        yasa["I1"].append("P10 `saatBirimleri`: gün bir birim değil")


ASGARI_ROZET_ZINCIRI = 80
_R14_SAY = [0]
YASAK_ROZET = (".skTekSatir()", ".minimumScaleFactor(", ".lineLimit(", "frame(width:", "frame(height:")


def rozet_zinciri(satirlar: list[str], i: int) -> str:
    """`i` satırındaki `.rdlYazi(.rozet` zinciri (yorumsuz satırlar): önceki `.` satırları + bu satır + sonraki `.` satırları
    (açık parantez / süslü blok içi dahil; boş satır zinciri kesmez)."""
    bas = i
    while bas > 0 and satirlar[bas - 1].strip().startswith("."):
        bas -= 1
    out, derin, j = [], 0, bas
    while j < len(satirlar):
        s = satirlar[j]
        out.append(s)
        derin += s.count("{") + s.count("(") - s.count("}") - s.count(")")
        j += 1
        while j < len(satirlar) and not satirlar[j].strip():
            j += 1
        if j >= len(satirlar) or (j > i and derin <= 0 and not satirlar[j].strip().startswith(".")):
            break
    return "\n".join(out)


def yasa_469(yasa: dict[str, list[str]]) -> None:
    say = 0
    for tp in sorted(U.rglob("*.swift")):
        try:
            satirlar = yorumsuz(tp.read_text(encoding="utf-8")).split("\n")
        except OSError:
            continue
        for i, s in enumerate(satirlar):
            if ".rdlYazi(.rozet" not in s:
                continue
            say += 1
            z = rozet_zinciri(satirlar, i)
            yer = f"{tp.relative_to(U)}:{i + 1}"
            if ".skSatirSarar(dogalEn: true)" not in z and ".skSatirSarar()" not in z:
                yasa["R14"].append(f"{yer}: rozet puntosu adlı sözleşmeden geçmiyor (`skSatirSarar(dogalEn: true)` / `skSatirSarar()`)")
            for k in YASAK_ROZET:
                if k in z:
                    yasa["R14"].append(f"{yer}: rozet puntolu zincirde `{k}` — AX1'de küçülür / «…» ile kesilir / sabit boy")
    _R14_SAY[0] = say
    if say < ASGARI_ROZET_ZINCIRI:
        yasa["V1"].append(f"R14 taraması {say} rozet zinciri gördü (< {ASGARI_ROZET_ZINCIRI}) — tarama daraldı")

    # R14 yerleşimi: küçülmeyen rozet dar yuvada YER AÇAR (ref402 AX1 ölçümü: Arcade çipleri 503 > 356 · P06 380 > 356 ·
    # P07 «BAĞLANIYO…») — çip satırı akar, P06 başlığı sözcük arasından sarar, P07 sütunları sığmazsa alt alta.
    try:
        ab = yorumsuz((U / "SK/Ekranlar/Arcade/SKArcadeBilesenleri.swift").read_text(encoding="utf-8"))
        ua = yorumsuz((U / "SK/Uyanis/SKUyanisArcadeSahnesi.swift").read_text(encoding="utf-8"))
        p06 = yorumsuz((U / "SK/Train/SKP06Parcalari.swift").read_text(encoding="utf-8"))
        p07 = yorumsuz((U / "SK/Train/SKP07Parcalari.swift").read_text(encoding="utf-8"))
        lik = yorumsuz((U / "SK/Train/Kalip/SKKalipLikidite.swift").read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"R14 yerleşim dosyası okunamadı: {e}")
    else:
        mc = blok(ab, "struct SKMiktarCipleri: View", "\n}\n") or ""
        if "SKAkisDuzeni(" not in mc or "HStack(" in mc:
            yasa["R14"].append("Arcade miktar çipleri tek satır HStack — AX1'de beş çip kartı taşar (`SKAkisDuzeni` ile akmalı)")
        um = blok(ua, "private func miktarCipleri(", "\n    }\n") or ""
        if "SKAkisDuzeni(" not in um:
            yasa["R14"].append("Uyanış Arcade miktar çipleri akmıyor (`SKAkisDuzeni`)")
        if ".rdlYazi(.rozet).foregroundStyle(b.renk).multilineTextAlignment(.trailing).skSatirSarar()" not in p06:
            yasa["R14"].append("P06 iki plan tablosu başlığı sözcük arasından sarmıyor — AX1'de tablo 380 > 356 pt taşar")
        st = blok(p07, "struct SKTahminSutunlari<Sutun: View>: View", "\n}\n") or ""
        if "ViewThatFits(in: .horizontal)" not in st or "VStack(" not in st or "SKTahminSutunlari(semboller: g.sira)" not in lik:
            yasa["R14"].append("P07 sütunları sığmayınca alt alta dizilmiyor (`SKTahminSutunlari` ViewThatFits)")
        dm = blok(p07, "struct SKDefterMerdiveni: View", "private var cizim: some View") or ""
        if ".hidden()" not in dm or dm.count(".skSatirSarar(dogalEn: true)") < 2:
            yasa["R14"].append("P07 çiziminde durum sözü yuvası yok — sütun kararı sözü görmez, «BAĞLANIYO…» kesilir")

    try:
        iki = yorumsuz(IKI.read_text(encoding="utf-8"))
        tk = yorumsuz((U / "SK/Terminal/SKTerminalKoku.swift").read_text(encoding="utf-8"))
        fg = yorumsuz((U / "SK/Terminal/SKFiyatGrafigi.swift").read_text(encoding="utf-8"))
        ak = yorumsuz((U / "SK/Terminal/SKAkisPaneli.swift").read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"R15 dosyası okunamadı: {e}")
        return
    yd = blok(iki, "struct SKYuzeyDurumu: View", "\n}\n") or ""
    if "@Environment(\\.skDurumSarar) private var yiginSarar" not in yd or "if sarar || trainSarar || yiginSarar {" not in yd:
        yasa["R15"].append("SKYuzeyDurumu Terminal ortamında (`skDurumSarar`) sarmıyor — AX1 «son görülen … ·…» kesilir")
    if "var skDurumSarar: Bool" not in iki:
        yasa["R15"].append("`skDurumSarar` ortam anahtarı yok")
    if ".environment(\\.skDurumSarar, true)" not in tk:
        yasa["R15"].append("SKTerminalKoku Terminal yığınına `skDurumSarar` kurmuyor")
    gb = blok(tk, "struct SKGrafikBasligi: View", "enum SKTerminalCizgiler") or ""
    if "ViewThatFits(in: .horizontal) {" not in gb or "fiyatDurumu(durum, tik: tik, yasMs: yasMs, sarar: true)" not in gb \
            or "fiyatDurumu(durum, tik: tik, yasMs: yasMs, sarar: false)" not in gb or gb.count(", sarar: sarar)") < 6:
        yasa["R15"].append("grafik başlığı fiyat satırı: sığmazsa büyük değer üstte, durum cümlesi altında SARAN dal yok")
    ck = blok(fg, "struct SKGrafikCanlilikKatmani: View", "private func satir(") or ""
    if "SKYuzeyDurumu(metin: satir, sarar: true)" not in ck or "in: SKSarilanKapsul(" not in ck or "in: Capsule()" in ck:
        yasa["R15"].append("grafik üstü canlılık satırı sarmıyor (`sarar: true` + `SKSarilanKapsul`) — AX1 «… · 7…» kesilir")
    sk = blok(ak, "private struct SKAkisSatirKarti: View", "\n}\n") or ""
    if not sk:
        yasa["V1"].append("SKAkisPaneli: SKAkisSatirKarti yok")
    elif "SKDefterIkiYan(" not in sk or any(k in sk for k in (".skTekSatir()", "frame(width:", ".lineLimit(", ".minimumScaleFactor(")):
        yasa["R15"].append("akış satırı sabit sütun eni / `skTekSatir` taşıyor ya da `SKDefterIkiYan` değil (AX1 «…»)")


def yasa_carpan_x(yasa: dict[str, list[str]]) -> None:
    sablon: dict[str, list[str]] = {}
    for dil in ("en", "tr"):
        try:
            t = (U / f"Localization/{dil}.lproj/Localizable.strings").read_text(encoding="utf-8")
        except OSError as e:
            yasa["V1"].append(f"R16 sözlük okunamadı: {e}")
            return
        for m in re.finditer(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', t, re.M):
            sablon.setdefault(m.group(1), []).append(m.group(2))
    xli = {k for k, v in sablon.items() if any(re.search(r"(%@|\$@)x", s) for s in v)}
    if "sk.arcade.serix" not in xli:
        yasa["V1"].append("R16: `sk.arcade.serix` sonda x taşımıyor ya da bulunamadı (vakum)")
    arcade = False
    for tp in sorted(U.rglob("*.swift")):
        kod = yorumsuz(tp.read_text(encoding="utf-8"))
        for m in re.finditer(r"(String\(format:|AppLocale\.t\()", kod):
            i, d = m.end(), 1
            while d and i < len(kod):
                d += {"(": 1, ")": -1}.get(kod[i], 0)
                i += 1
            cagri = kod[m.start():i]
            anahtarlar = set(re.findall(r'AppLocale\.t\("([^"]+)"', cagri)) & xli
            if not anahtarlar:
                continue
            if "sk.arcade.serix" in anahtarlar and "SKSayi.sayi(" in cagri:
                arcade = True
            if "SKSayi.carpan(" in cagri:
                yasa["R16"].append(f"{tp.relative_to(U)}:{kod[:m.start()].count(chr(10)) + 1}: «{', '.join(sorted(anahtarlar))}» "
                                   "sonda x taşıyor, argüman `SKSayi.carpan` (zaten x) — çift x («3XX»)")
    if not arcade:
        yasa["V1"].append("R16: Arcade seri rozeti `sk.arcade.serix` + çıplak sayı (`SKSayi.sayi(`) bulunamadı")


_R17_SAY = [0]
ACT = U / "NewComponents/Activity"


def yasa_470(yasa: dict[str, list[str]]) -> None:
    adlar = ("ActivityPnl", "CryptoMarketActivityCard", "DailyChallengeActivityCard", "LFAActivityCard", "ActivityKartAltSatiri")
    try:
        kod = {a: yorumsuz((ACT / f"{a}.swift").read_text(encoding="utf-8")) for a in adlar}
    except OSError as e:
        yasa["V1"].append(f"R17 dosyası okunamadı: {e}")
        return
    for a, k in kod.items():
        for n, s in enumerate(k.splitlines(), 1):
            for y in KUCULTME:
                if y in s:
                    yasa["R17"].append(f"NewComponents/Activity/{a}.swift:{n}: `{y.strip('.(')}` — AX1'de yazı küçülür / kesilir "
                                       "(«AÇIK · HENÜZ D…»); `skSatirSarar(dogalEn: true)` ya da `skSatirSarar()`")
    pnl = kod["ActivityPnl"]
    govde = blok(pnl, "var body: some View", "// MARK:") or blok(pnl, "var body: some View", "private var baslik") or ""
    if "ViewThatFits(in: .horizontal) {" not in govde or govde.count("donem(\"7d\"") < 2 or "donemSarar(\"24h\"" not in govde:
        yasa["R17"].append("ActivityPnl: satır `ViewThatFits` ile tek satır → dönemler alt alta → başlık üstte dizilmiyor (AX1 «24s / a»)")
    dn = blok(pnl, "private func donem(", "\n    }\n") or ""
    if not dn or "Text(anahtar)" not in dn or ".skSatirSarar(dogalEn: true)" not in dn:
        yasa["R17"].append("ActivityPnl: dönem etiketi doğal eninde değil (`skSatirSarar(dogalEn: true)`) — «24sa» harf ortasından bölünür")
    pv = blok(pnl, "func PnlValueView(", "\n    }\n}") or ""
    if pv.count(".skSatirSarar(dogalEn: true)") < 2:
        yasa["R17"].append("ActivityPnl: PnL değeri (ve yükleme yer tutucusu) doğal eninde değil — küçülür ya da bölünür")
    alt = kod["ActivityKartAltSatiri"]
    if "ViewThatFits(in: .horizontal) {" not in alt or "VStack(alignment: .leading" not in alt or alt.count("cip()") < 2 \
            or alt.count("eylem()") < 2 or "alignment: .trailing" not in alt:
        yasa["R17"].append("ActivityKartAltSatiri: yan yana sığmazsa çip üstte / eylem altında sağa dayalı dal yok")
    for a in ("CryptoMarketActivityCard", "DailyChallengeActivityCard", "LFAActivityCard"):
        fr = blok(kod[a], "private var footerRow: some View {", "\n    }\n") or ""
        if "ActivityKartAltSatiri {" not in fr:
            yasa["R17"].append(f"{a}: alt satır ortak `ActivityKartAltSatiri` değil — AX1'de çip kesilir")
        elif "HStack(" in fr or "Spacer()" in fr:
            yasa["R17"].append(f"{a}: alt satırda elle `HStack`/`Spacer` (tek diziliş) kaldı")
        else:
            _R17_SAY[0] += 1
    if _R17_SAY[0] == 0 and not yasa["R17"]:
        yasa["V1"].append("R17: kart alt satırı bulunamadı (vakum)")


_R18_SAY = [0]
KULVAR = U / "SK/Terminal/SKKulvarPaneli.swift"
X469 = U / "SK/Terminal/SKX469RozetOlcumu.swift"


def yasa_481(yasa: dict[str, list[str]]) -> None:
    try:
        k = yorumsuz(KULVAR.read_text(encoding="utf-8"))
        o = yorumsuz(X469.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"R18 dosyası okunamadı: {e}")
        return
    for n, s in enumerate(k.splitlines(), 1):
        for y in KUCULTME:
            if y in s:
                yasa["R18"].append(f"SK/Terminal/SKKulvarPaneli.swift:{n}: `{y.strip('.(')}` — AX1'de yazı küçülür / kesilir; "
                                   "`skSatirSarar(dogalEn: true)` ya da `skSatirSarar()`")
    bas = blok(k, "struct SKKulvarBasligi: View", "\n}\n") or ""
    gv = blok(bas, "var body: some View", "private var baslik") or ""
    if not bas:
        yasa["V1"].append("R18: SKKulvarBasligi bulunamadı")
    elif "ViewThatFits(in: .horizontal) {" not in gv or "VStack(alignment: .leading" not in gv \
            or gv.count("baslik") < 2 or gv.count("sayac") < 2:
        yasa["R18"].append("SKKulvarBasligi: başlık + kesim sayacı yan yana sığmazsa alt alta dizilmiyor (AX1 «KEYS KULV…»)")
    else:
        _R18_SAY[0] += 1
    if bas:
        bs = blok(bas, "private var baslik: some View", "\n    }\n") or ""
        if ".fixedSize()" not in bs:
            yasa["R18"].append("SKKulvarBasligi: başlık doğal eninde değil (`fixedSize`) — yan yana dalda küçülüp kesilir")
        sy = blok(k, "private var sayac: some View", "\n    }\n") or ""
        if sy.count(".skSatirSarar(dogalEn: true)") < 2:
            yasa["R18"].append("SKKulvarBasligi: kesim sayacı («kesime» + süre) doğal eninde değil")
    gz = blok(k, "private var gizlilik: some View", "private var canliGizleCipi") or ""
    if not gz:
        yasa["V1"].append("R18: gizlilik satırı bulunamadı")
    elif "ViewThatFits(in: .horizontal) {" not in gz or "VStack(alignment: .leading, spacing: normalize(6))" not in gz \
            or gz.count("canliGizleCipi") < 2 or gz.count("kopyaEngelleCipi") < 2 or gz.count("SKBilgiDugmesi(") < 2:
        yasa["R18"].append("gizlilik: iki çip + ⓘ yan yana sığmazsa alt alta dizilmiyor — kart sola taşar (AX1 «…OZİSYONLARI GİZLE»)")
    elif "SKYuzdeCipi(" in gz or "HStack(spacing: normalize(6)) {\n                SKYuzdeCipi" in k:
        yasa["R18"].append("gizlilik: çip tek dizilişte elle çizilmiş (yardımcı dışı `SKYuzdeCipi`)")
    else:
        _R18_SAY[0] += 1
    pb = blok(k, "struct SKKulvarPaneli: View", "struct SKKulvarBasligi") or ""
    if "SKKulvarGovdesi(kayit:" not in pb or "SKKulvarBasligi(kesim: nil)" not in pb:
        yasa["R18"].append("SKKulvarPaneli: gövde ortak `SKKulvarGovdesi` / başlık `SKKulvarBasligi` değil — ölçüm kökü kartı görmez")
    if '"TERMINAL-KULVAR"' not in o or "SKKulvarGovdesi(kayit:" not in o:
        yasa["R18"].append("SKX469RozetOlcumu: ölçüm kökü kulvar KARTININ tamamını (`SKKulvarGovdesi`) ölçmüyor (yalnız tek çip = kör nokta)")




_R19_SAY = [0]


def yasa_483(yasa: dict[str, list[str]]) -> None:
    yollar = {"gecmis": U / "SK/Terminal/SKIslemGecmisi.swift", "poz": U / "SK/Terminal/SKPozisyonPaneli.swift",
              "iki": U / "SK/Bilgi/SKIkiKatman.swift"}
    try:
        kod = {a: yorumsuz(y.read_text(encoding="utf-8")) for a, y in yollar.items()}
    except OSError as e:
        yasa["V1"].append(f"R19 dosyası okunamadı: {e}")
        return
    for a in ("gecmis", "poz"):
        for n, s in enumerate(kod[a].splitlines(), 1):
            for y in KUCULTME:
                if y in s:
                    yasa["R19"].append(f"{yollar[a].relative_to(U)}:{n}: `{y.strip('.(')}` — AX1'de kayıt satırı küçülür / kesilir "
                                       "(«−1.…», «c…»); `skSatirSarar(dogalEn: true)` ya da `skSatirSarar()`")
    g, pz = kod["gecmis"], kod["poz"]
    et = blok(kod["iki"], "struct SKYuzeyEtiketi: View {", "\n}\n") or ""
    if "var sarar = false" not in et or ".skSatirSarar()" not in (blok(et, "if sarar {", "} else {") or ""):
        yasa["R19"].append("SKYuzeyEtiketi: `sarar` dalı `skSatirSarar()` değil — kayıt başlığı AX1'de kesilir")
    if g.count("sarar: true)") < 2 or 'value: "SIGNED TRADE RECORD"), sarar: true)' not in g:
        yasa["R19"].append("SKIslemGecmisi: başlık / sütun başlığı `SKYuzeyEtiketi(…, sarar: true)` değil («TRADE · … · P…»)")
    if '.components(separatedBy: " · ").map(SKOkumaBirimi.bir)' not in g:
        yasa["R19"].append("SKIslemGecmisi: sütun adları okuma birimi değil — «ENTRY →» ortadan bölünür")
    sk = blok(g, "struct SKIslemSatirKarti: View {", "private func imzaKodu(") or ""
    ilk = blok(sk, "var body: some View", "kayit.entryPrice") or ""
    iki = blok(sk, "kayit.entryPrice", "SKIslemDogrulama.kisaKod(kayit)") or ""
    uc = blok(sk, "SKIslemDogrulama.kisaKod(kayit)", ".padding(.vertical") or ""
    if "SKDefterIkiYan(sol:" not in ilk or "HStack(" in ilk or "Spacer(" in ilk:
        yasa["R19"].append("SKIslemSatirKarti: ilk sıra `SKDefterIkiYan` değil (elle HStack/Spacer) — PnL yüzdesi «−1.…» kesilir")
    else:
        _R19_SAY[0] += 1
    if ".skSatirSarar()" not in iki or iki.count("SKOkumaBirimi.bir(") < 3 \
            or 'SKOkumaBirimi.bir(AppLocale.t("sk.terminal.kayit.maliyet"' not in iki:
        yasa["R19"].append("SKIslemSatirKarti: ikinci sıra okuma birimleriyle sarmıyor — maliyet «c…» kesilir")
    if "ViewThatFits(in: .horizontal) {" not in uc or "VStack(alignment: .trailing" not in uc:
        yasa["R19"].append("SKIslemSatirKarti: imza sırası sığmazsa alt alta (`ViewThatFits`) dizilmiyor")
    for ad, bas, son in (("açık kart başlığı", "private func baslik(", "\n    }\n"),
                         ("CH_13 satırı", "struct SKClassicPozisyonSatiri: View {", "SKKotasyonCiftleri(siralar:"),
                         ("karne başlığı", "struct SKKapanisKarnesi: View {", "VStack(spacing: normalize(4)) {\n                SKKotasyonSatiri")):
        b = blok(pz, bas, son) or ""
        if ad == "karne başlığı":
            kr = blok(pz, "struct SKKapanisKarnesi: View {", "// MARK:") or blok(pz, "struct SKKapanisKarnesi: View {", "enum SKKapanisSebebi") or ""
            if ".environment(\\.skKotasyonEtiketiSarar, true)" not in kr:
                yasa["R19"].append("SKKapanisKarnesi: makbuz satırları sarma ortamında değil — «Close fee · from lost collateral» küçülür")
        if not b:
            yasa["V1"].append(f"R19: {ad} bulunamadı (vakum)")
        elif "SKDefterIkiYan(sol:" not in b or "Spacer(" in b.split("var body: some View")[-1]:
            yasa["R19"].append(f"SKPozisyonPaneli {ad}: `SKDefterIkiYan` değil (elle HStack + Spacer) — AX1'de kesilir")
        else:
            _R19_SAY[0] += 1
    if g.count("SKPozisyonKarti.taraf(") + pz.count("SKPozisyonKarti.taraf(") + pz.count("Self.taraf(") < 3 \
            or "static func taraf(" not in pz or (blok(pz, "static func taraf(", "\n    }\n") or "").count("SKOkumaBirimi.bir(") < 3:
        yasa["R19"].append("SKPozisyonPaneli: taraf yazısı tek yardımcı `taraf` (okuma birimli) değil")
    if _R19_SAY[0] == 0 and not yasa["R19"]:
        yasa["V1"].append("R19: kayıt başlığı bulunamadı (vakum)")
ONB = U / "View/Onboarding/Onboarding.swift"


def yasa_485(yasa: dict[str, list[str]]) -> None:
    yasa.setdefault("R20", [])
    try:
        kod = yorumsuz(ONB.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"R20 dosyası okunamadı: {e}")
        return
    for n, s in enumerate(kod.splitlines(), 1):
        for y in KUCULTME:
            if y in s:
                yasa["R20"].append(f"View/Onboarding/Onboarding.swift:{n}: `{y.strip('.(')}` — AX1'de başlık küçülür / kesilir "
                                   "(«CryptoHighw…»)")
    hg = blok(kod, "private var welcomePage: some View", "private func markaAdi(") or ""
    if not hg:
        yasa["V1"].append("R20: Onboarding hoş geldin sayfası / `markaAdi` bulunamadı (vakum)")
        return
    if "ViewThatFits(in: .horizontal) {" not in hg or 'markaAdi(Text("CryptoHighway"))' not in hg:
        yasa["R20"].append("hoş geldin başlığı tek satır → iki satır `ViewThatFits` değil (AX1 «CryptoHighw…» kesilir)")
    parca = re.findall(r'markaAdi\(Text\(verbatim: "([^"]+)"\)\)', hg)
    if parca != ["Crypto", "Highway"]:
        yasa["R20"].append(f"marka adı iki satırı adın kendi sınırından değil ({' / '.join(parca) or 'yok'}) — "
                           "«Crypto» / «Highway» olmalı, harf ortasından bölünmez")
    if re.search(r'(?<!markaAdi\()Text\("CryptoHighway"\)', hg):
        yasa["R20"].append("hoş geldin sayfasında `markaAdi` dışında çıplak «CryptoHighway» yazısı (doğal en değil, kesilir)")
    if 'accessibilityLabel(AppLocale.t("a11y.brand.mark"))' not in hg or ".accessibilityElement(children: .ignore)" not in hg:
        yasa["R20"].append("iki satırlı ad VoiceOver'da tek öğe «CryptoHighway» değil («Crypto», «Highway» diye iki kez okunur)")
    sayfalar = ("welcomePage", "lfaPage", "streakPage", "forgePage", "finalPage")
    if any(f"sayfaKabi {{ {s} }}.tag({i})" not in kod for i, s in enumerate(sayfalar)):
        yasa["R20"].append("beş sayfanın her biri `sayfaKabi` içinde değil — AX1'de sığmayan sayfa yazıları dikeyde ezip «…» ile keser")
    kb = blok(kod, "private func sayfaKabi<", "\n    }\n") or ""
    if "ScrollView(.vertical)" not in kb or "minHeight: g.size.height" not in kb:
        yasa["R20"].append("`sayfaKabi` sığmayan sayfayı kaydırmıyor / sığan sayfayı sayfa boyunda ortalamıyor")
    for k in ("onboarding.s1.tagline", "lfa.name", "onboarding.s2.subtitle", "onboarding.s3.title", "onboarding.s3.subtitle",
              "onboarding.quantumReforge", "onboarding.forge.subtitle", "onboarding.s4.title"):
        m = re.search(r'Text\(AppLocale\.t\("' + re.escape(k) + r'"\)\)((?:\n\s+\.[^\n]+)*)', kod)
        if not m or ".fixedSize(horizontal: false, vertical: true)" not in m.group(1):
            yasa["R20"].append(f"«{k}» dikeyde doğal boyunda değil (`fixedSize(horizontal: false, vertical: true)`) — "
                               "AX1'de tek satıra ezilip kesilir («Streak'ini bü…»)")
    try:
        ao = yorumsuz((U / "View/Auth/AuthOptions.swift").read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"R20 AuthOptions okunamadı: {e}")
        ao = ""
    m = re.search(r'Text\(Self\.markaBolunur\(AppLocale\.t\("welcome_message"\)\)\)((?:\n\s+\.[^\n]+)*)', ao)
    if ao and (not m or 'Text(LocalizedStringKey("welcome_message"))' in ao):
        yasa["R20"].append("AuthOptions karşılama başlığı `markaBolunur` ile çizilmiyor (AX1 «CryptoHighway' / e…»)")
    elif ao and ".fixedSize(horizontal: false, vertical: true)" not in m.group(1):
        yasa["R20"].append("AuthOptions karşılama başlığı dikeyde doğal boyunda değil — üçüncü satır «…» ile kesilir")
    mb = blok(ao, "static func markaBolunur(", "\n    }\n") or ""
    if ao and ('"Crypto\\u{200B}Highway"' not in mb or ".inlineOnlyPreservingWhitespace" not in mb):
        yasa["R20"].append("`markaBolunur` adın kendi sınırına (U+200B) kırılma fırsatı koymuyor ya da satır sonunu / kalın yazıyı korumuyor")
    for s in KUCULTME:
        if m and s in m.group(1):
            yasa["R20"].append(f"AuthOptions karşılama başlığında `{s.strip('.(')}` — küçülür / kesilir")
    if "private var amblemBoyu: CGFloat { dinamikTip.isAccessibilitySize ? 150 : 220 }" not in kod \
            or ".frame(width: normalizeHeight(amblemBoyu), height: normalizeHeight(amblemBoyu))" not in hg:
        yasa["R20"].append("hoş geldin amblemi AX1'de yazıya yer bırakmıyor (220 sabit) — sayfa 1 ekrana sığmaz, son satır kayar")
    ma = blok(kod, "private func markaAdi(", "\n    }\n") or ""
    if ".fixedSize()" not in ma or ".font(.inter(32, weight: .bold))" not in ma:
        yasa["R20"].append("`markaAdi` doğal eninde tek satır (`fixedSize()`) / tek punto (32 pt kalın) değil")


_R21_SAY = [0]


def yasa_490(yasa: dict[str, list[str]]) -> None:
    yasa.setdefault("R21", [])
    yollar = {"kot": U / "SK/Bilesen/SKKotasyonSatiri.swift", "poz": U / "SK/Terminal/SKPozisyonPaneli.swift",
              "emir": U / "SK/Terminal/SKEmirPaneli.swift", "olc": U / "SK/Terminal/SKX490PozisyonOlcumu.swift",
              "koord": U / "Coordinators/AppCoordinator.swift"}
    try:
        kod = {a: yorumsuz(y.read_text(encoding="utf-8")) for a, y in yollar.items()}
    except OSError as e:
        yasa["V1"].append(f"R21 dosyası okunamadı: {e}")
        return
    cf = blok(kod["kot"], "struct SKKotasyonCiftleri: View {", "struct SKBirimListesi: View {") or ""
    if not cf:
        yasa["V1"].append("R21: `SKKotasyonCiftleri` bulunamadı (vakum)")
    else:
        _R21_SAY[0] += 1
        for y in KUCULTME:
            if y in cf:
                yasa["R21"].append(f"SKKotasyonCiftleri: `{y.strip('.(')}` — AX1'de etiket «Likida…» kesilir / değer küçülür")
        if "ViewThatFits(in: .horizontal) {" not in cf:
            yasa["R21"].append("SKKotasyonCiftleri: yan yana sığmazsa alt alta (`ViewThatFits`) dizilmiyor")
        yy = (blok(cf, "private static func etiket(", "\n    }\n") or "") + (blok(cf, "private static func deger(", "\n    }\n") or "")
        if yy.count(".skSatirSarar(dogalEn: true)") < 2:
            yasa["R21"].append("SKKotasyonCiftleri: yan yana hücrede etiket ve değer doğal eninde değil — yarım ende küçülür / kesilir")
        if "SKIkiYariSira(bosluk: normalize(16)) {" not in cf or "VerticalAlignment.firstTextBaseline" not in cf \
                or "return ideal.map { _ in yari }" not in cf:
            yasa["R21"].append("SKKotasyonCiftleri: yan yana sıra `SKIkiYariSira` (sığarsa eşit yarımlar, taban hizalı) değil — "
                               "L'deki iki yarım düzen kayar, ⓘ'lı hücrenin yazısı aşağı iner")
        if "etiketSarar: true)" not in cf or "siralar.joined()" not in cf:
            yasa["R21"].append("SKKotasyonCiftleri: alt alta dalı bütün hücreleri `SKKotasyonSatiri(…, etiketSarar: true)` ile çizmiyor")
    pz = kod["poz"]
    if "HStack(spacing: normalize(16))" in pz:
        yasa["R21"].append("SKPozisyonPaneli: elle yan yana kotasyon çifti (`HStack(spacing: normalize(16))`) — AX1'de «Likida…» kesilir")
    st = blok(pz, "private func satirlar(", "\n    }\n") or ""
    dl = blok(pz, "static func dlSiralari(", "\n    }\n") or ""
    if "SKKotasyonCiftleri(siralar: Self.dlSiralari(" not in st or not dl:
        yasa["R21"].append("SKPozisyonKarti: dl `SKKotasyonCiftleri(siralar: Self.dlSiralari(…))` değil — ölçüm kökü kartı görmez")
    else:
        _R21_SAY[0] += 1
        eksik = [k for k in ("entry", "mark", "size", "liq", "odenen", "odunc", "trail") if f'"sk.terminal.poz.{k}"' not in dl]
        if eksik:
            yasa["R21"].append(f"SKPozisyonKarti.dlSiralari: söz eksik ({', '.join(eksik)}) — eksiltme yasak")
    cs = blok(pz, "struct SKClassicPozisyonSatiri: View {", "SKYuzeyDurumu(") or ""
    if "SKKotasyonCiftleri(siralar:" not in cs:
        yasa["R21"].append("SKClassicPozisyonSatiri: Entry | Liquidation `SKKotasyonCiftleri` değil — AX1'de kesilir")
    else:
        _R21_SAY[0] += 1
    kl = blok(kod["emir"], "struct SKKotasyonListesi: View {", "struct SKGirdiAlani: View {") or ""
    if not kl:
        yasa["V1"].append("R21: `SKKotasyonListesi` bulunamadı (vakum)")
    elif ".environment(\\.skKotasyonEtiketiSarar, true)" not in kl:
        yasa["R21"].append("SKKotasyonListesi: kotasyon tablosu sarma ortamında değil — AX1'de «Close fee (est.)» küçülür / kesilir")
    else:
        _R21_SAY[0] += 1
    o = kod["olc"]
    if "SKPozisyonKarti.dlSiralari(" not in o or "SKClassicPozisyonSatiri(pozisyon:" not in o \
            or "SKX490PozisyonOlcumu()" not in kod["koord"]:
        yasa["R21"].append("SKX490PozisyonOlcumu: ölçüm kökü kartın gerçek dl'ini / CH_13 satırını çizmiyor ya da AppCoordinator açmıyor")


ESIK = U / "SK/Esik/SKEsik.swift"


def yasa_488(yasa: dict[str, list[str]]) -> None:
    yasa.setdefault("R22", [])
    try:
        kod = yorumsuz(ESIK.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"R22 dosyası okunamadı: {e}")
        return
    for n, sat in enumerate(kod.splitlines(), 1):
        for y in KUCULTME:
            if y in sat:
                yasa["R22"].append(f"SK/Esik/SKEsik.swift:{n}: `{y.strip('.(')}` — AX1'de eşik yazısı küçülür / «…» ile kesilir")
    mk = blok(kod, "private var marka: some View", "private var secici: some View") or ""
    sc = blok(kod, "private var secici: some View", "private func devam()") or ""
    if not mk or not sc:
        yasa["V1"].append("R22: `marka` / `secici` blokları bulunamadı (vakum)")
        return
    if "ViewThatFits(in: .horizontal) {" not in mk or 'markaAdi(Text(SKEsikMetin.t("esik.marka")))' not in mk:
        yasa["R22"].append("eşik marka adı tek satır → iki satır `ViewThatFits` değil (AX1'de küçülür / kesilir)")
    parca = re.findall(r'markaAdi\(Text\(verbatim: "([^"]+)"\)\)', mk)
    if parca != ["CRYPTO", "HIGHWAY"]:
        yasa["R22"].append(f"eşik marka adı iki satırı adın kendi sınırından değil ({' / '.join(parca) or 'yok'}) — harf ortasından bölünür")
    if ".accessibilityElement(children: .ignore)" not in mk or 'accessibilityLabel(Text(SKEsikMetin.t("esik.marka")))' not in mk:
        yasa["R22"].append("iki satırlı eşik marka adı VoiceOver'da tek öğe değil")
    ma = blok(kod, "private func markaAdi(", "\n    }\n") or ""
    if ".fixedSize()" not in ma:
        yasa["R22"].append("eşik `markaAdi` doğal eninde tek satır (`fixedSize()`) değil")
    for k, b in (("esik.altbaslik", mk), ("esik.secici", sc), ("esik.devam", sc), ("esik.ayarlar", sc)):
        m = re.search(r'Text\(SKEsikMetin\.t\("' + re.escape(k) + r'"\)\)((?:\n\s+\.[^\n]+)*)', b)
        if not m or ".multilineTextAlignment(.center)\n" not in m.group(1) or ".skSatirSarar()" not in m.group(1):
            yasa["R22"].append(f"«{k}» ortalı `skSatirSarar()` ile sarmıyor — AX1'de «…» ile kesilir")
    m = re.search(r'Text\(Self\.sloganBirimli\(SKEsikMetin\.t\("esik\.slogan"\)\)\)((?:\n\s+\.[^\n]+)*)', mk)
    if not m or ".skSatirSarar()" not in m.group(1) or ".multilineTextAlignment(.center)" not in m.group(1):
        yasa["R22"].append("slogan okuma birimli (`sloganBirimli`) ve ortalı `skSatirSarar()` değil (AX1 «GERÇEK D…»)")
    sb = blok(kod, "static func sloganBirimli(", "\n    }\n") or ""
    if "SKOkumaBirimi.bir" not in sb or 'separatedBy: " · "' not in sb:
        yasa["R22"].append("`sloganBirimli` birim içi boşlukları bölünmez yapmıyor — satır birim ortasından iner")
    if "frame(height: normalize(44))" in sc or "frame(minHeight: normalize(44))" not in sc:
        yasa["R22"].append("Devam düğmesi sabit boyda — sarılan yazı düğmeden taşar / kesilir")
    ss = blok(kod, "private struct SKEsikSeciciSatiri<", "\n}\n") or ""
    if "SKDefterIkiYan(sol:" not in ss or ".skSatirSarar(dogalEn: !sarar)" not in ss or "Spacer(minLength: normalize(8))" in ss:
        yasa["R22"].append("eşik seçici satırı `SKDefterIkiYan` değil — etiket / değer AX1'de küçülür / kesilir")
    if kod.count(".skSatirSarar(dogalEn: !sarar)") < 3:
        yasa["R22"].append("eşik seçici satırının değer yazıları `skSatirSarar(dogalEn: !sarar)` değil")


if __name__ == "__main__":
    sys.exit(main())

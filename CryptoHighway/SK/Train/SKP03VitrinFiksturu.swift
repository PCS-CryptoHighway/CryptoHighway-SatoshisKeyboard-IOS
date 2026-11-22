//
//  SKP03VitrinFiksturu.swift — #462 P03 vitrin fikstürü (YALNIZ DEBUG). ÜRETİLDİ — elle düzenlenmez:
//  `python3 tools/numbers/sk_p03_vitrin_uret.py` (`sk_p03_vitrin_fikstur.json` bayt bayt; Server şemalarıyla
//  `sk_p03_vitrin_zod.ts` doğrular; nöbet `x462_p03_vitrin_guard` eşitliği sınar).
//

#if DEBUG
enum SKP03VitrinFiksturu {
    static let json = #"""
{
 "_not": "#462 P03 vitrin (YALNIZ DEBUG `-sk_p03_vitrin -sk_p03_hal <cagri|bekle|girildi|cikti|karne>`): sk_p03_vitrin_uret.ts Server yolunu koşar (TurServisi.ders · BellekTurMotoru + cagriAc/cagriKarariIsle/mumlariIsle · turDto/seferDto · cagriGorunurDurum · p03Izleme · cagri karne). Mumlar Server vektöründen (gerçek Binance). İzleme yalnız vektörün sembolü (öteki iki coinin aynı anki mumu vektörde yok). `cagri` hâlinde vitrin son karar anını açılıştan 45 sn sonraya kaydırır.",
 "_kaynak": {
  "vektor": "Server test vektörü vektorler/p03.json",
  "senaryolar": {
   "cagri": "v01-gir-yukari-tuttu",
   "bekle": "v02-bekle-asagi-dogrulandi",
   "girildi": "v01-gir-yukari-tuttu",
   "cikti": "v01-gir-yukari-tuttu",
   "karne": [
    "v01-gir-yukari-tuttu",
    "v03-bekle-kapanis-iceride",
    "v04-bekle-hacim-yetersiz",
    "v02-bekle-asagi-dogrulandi",
    "v05-gec-karsi-olgu"
   ]
  }
 },
 "dersler": {
  "en": {
   "id": "P03",
   "baslik": "Time your entry, see if it held",
   "vaat": "Price leaves the range. You have 60 seconds.",
   "kalip": "cagri",
   "tur": "KARAR",
   "yol": "giris-yolu",
   "sure": {
    "aralik": "15m",
    "tur": 5
   },
   "yayma": null,
   "turSuresi": null,
   "bitis": null,
   "okuma": null,
   "bolge": null,
   "tahmin": null,
   "mumSecimi": null,
   "adim": null,
   "itki": null,
   "akis": null,
   "aynaYeri": null,
   "akisKapsam": null,
   "kaynakIzleri": [
    "BK69CW0G",
    "EP1Q1DVS",
    "FKFSJ7D8",
    "MAVJMJWV",
    "SZ47FC7Q",
    "UCT88WB1"
   ],
   "oyuncuDurumu": "devam",
   "kosul": null,
   "sunucuAcar": true,
   "yeniSeferAcilis": null,
   "nasilCalisir": [
    "Price: live BTC, ETH and SOL from Binance.",
    "Chart and range: 15-minute candles.",
    "Range: high and low, last 20 closed candles.",
    "That is 5 hours, redrawn every 15 minutes.",
    "Break: the live price steps outside the range.",
    "Some breaks keep going; some slip back in.",
    "You have 60 seconds, never past the candle close.",
    "How much proof is enough is your call.",
    "Enter now: VIRTUAL $1,000 at the live price.",
    "Every entry goes in the break's direction.",
    "Wait: the break candle must close outside.",
    "Its volume must also beat the 20-candle average.",
    "Only if both are true, you enter at that close.",
    "Pass: stay out.",
    "No choice in time: the chance is gone.",
    "It stays in your ledger.",
    "5 chosen breaks make a round.",
    "Timed out: not counted in round or Daily Streak.",
    "Score: 5 candles after the break candle closes.",
    "That is 75 minutes.",
    "The 5th close beyond the broken level: HELD.",
    "Otherwise: FELL BACK.",
    "Positions close there, even while you are away.",
    "Every fill pays a 0.1% fee in VIRTUAL $.",
    "No connection: OFFLINE, no range, no calls.",
    "The watch resumes when data returns."
   ],
   "sonucCumleleri": {
    "tuttu": "HELD: the 5th close was beyond the level.",
    "geriDondu": "FELL BACK: the 5th close was not beyond it.",
    "hemenGirdin": "{{n}} times you entered at the first touch.",
    "hemenGeriDondu": "{{b}} of them were back in range 5 candles later.",
    "hemenNet": "Net {{net}}; {{fee}} of that went to fees.",
    "bekledin": "You waited {{n}} times.",
    "sartGecirdi": "The close-and-volume check let {{t}} through.",
    "sartGecenNet": "Net from those: {{net}}.",
    "sartDurdurdu": "The check stopped {{s}} breaks.",
    "durdurulanGeriDondu": "{{f}} of those really did fall back.",
    "biraktin": "You let {{o}} breaks go.",
    "birakilanTuttu": "{{h}} of them held.",
    "girseydin": "Had you entered at the break: {{c}} after fees.",
    "turTuttu": "This round, {{h}} of {{d}} breaks held.",
    "odenenUcret": "Fees paid: {{fs}}."
   },
   "sabitler": {
    "FEE": {
     "deger": 0.001,
     "kaynakIzi": "UCT88WB1"
    },
    "IV": {
     "deger": "15m",
     "kaynakIzi": "MAVJMJWV"
    },
    "IV_MS": {
     "deger": 900000,
     "kaynakIzi": "MAVJMJWV"
    },
    "N": {
     "deger": 20,
     "kaynakIzi": "EP1Q1DVS"
    },
    "M": {
     "deger": 5,
     "kaynakIzi": "EP1Q1DVS"
    },
    "CALL_S": {
     "deger": 60,
     "kaynakIzi": "SZ47FC7Q"
    },
    "ROUND": {
     "deger": 5,
     "kaynakIzi": "SZ47FC7Q"
    },
    "SIZE": {
     "deger": 1000,
     "kaynakIzi": "BK69CW0G"
    },
    "SYMS": {
     "deger": "BTCUSDT,ETHUSDT,SOLUSDT",
     "kaynakIzi": "FKFSJ7D8"
    }
   }
  },
  "tr": {
   "id": "P03",
   "baslik": "Girişini zamanla, tuttu mu gör",
   "vaat": "Fiyat aralıktan çıkar. 60 saniyen var.",
   "kalip": "cagri",
   "tur": "KARAR",
   "yol": "giris-yolu",
   "sure": {
    "aralik": "15m",
    "tur": 5
   },
   "yayma": null,
   "turSuresi": null,
   "bitis": null,
   "okuma": null,
   "bolge": null,
   "tahmin": null,
   "mumSecimi": null,
   "adim": null,
   "itki": null,
   "akis": null,
   "aynaYeri": null,
   "akisKapsam": null,
   "kaynakIzleri": [
    "BK69CW0G",
    "EP1Q1DVS",
    "FKFSJ7D8",
    "MAVJMJWV",
    "SZ47FC7Q",
    "UCT88WB1"
   ],
   "oyuncuDurumu": "devam",
   "kosul": null,
   "sunucuAcar": true,
   "yeniSeferAcilis": null,
   "nasilCalisir": [
    "Fiyat: Binance'ten canlı BTC, ETH ve SOL.",
    "Grafik ve aralık: 15 dakikalık mumlar.",
    "Aralık: kapanmış son 20 mumun tepesi ve dibi.",
    "Yani 5 saat; her 15 dakikada yeniden çizilir.",
    "Kırılım: canlı fiyat aralığın dışına çıkar.",
    "Bazı kırılımlar sürer, bazıları içeri geri kayar.",
    "60 saniyen var, mumun kapanışını hiç geçmez.",
    "Ne kadar kanıt isteyeceğini sen seçersin.",
    "Hemen gir: canlı fiyattan sanal $1.000.",
    "Her giriş kırılımın yönündedir.",
    "Bekle: kırılım mumu dışarıda kapanmalı.",
    "Hacmi de 20 mum ortalamasını aşmalı.",
    "Yalnız ikisi de olursa o kapanıştan girersin.",
    "Geç: dışarıda kal.",
    "Süre içinde seçim yoksa fırsat geçer.",
    "Defterinde kalır.",
    "5 seçimli kırılım bir tur eder.",
    "Süre doldu: tura ve Daily Streak'e sayılmaz.",
    "Puan: kırılım mumu kapandıktan sonraki 5 mum.",
    "Yani 75 dakika.",
    "5. kapanış kırılan seviyenin ötesinde: TUTTU.",
    "Değilse: GERİ DÖNDÜ.",
    "Pozisyon orada kapanır; sen yokken de.",
    "Her dolum %0,1 ücret öder (sanal $).",
    "Bağlantı yoksa: ÇEVRİMDIŞI, aralık ve çağrı yok.",
    "Veri gelince nöbet sürer."
   ],
   "sonucCumleleri": {
    "tuttu": "TUTTU: 5. kapanış seviyenin ötesindeydi.",
    "geriDondu": "GERİ DÖNDÜ: 5. kapanış ötesinde değildi.",
    "hemenGirdin": "{{n}} kez ilk dokunuşta girdin.",
    "hemenGeriDondu": "{{b}} tanesi 5 mum sonra aralığa dönmüştü.",
    "hemenNet": "Net {{net}}; bunun {{fee}} kadarı ücret.",
    "bekledin": "{{n}} kez bekledin.",
    "sartGecirdi": "Kapanış ve hacim şartı {{t}} tanesini geçirdi.",
    "sartGecenNet": "Bunların neti: {{net}}.",
    "sartDurdurdu": "Şart {{s}} kırılımı durdurdu.",
    "durdurulanGeriDondu": "Bunların {{f}} tanesi gerçekten geri döndü.",
    "biraktin": "{{o}} kırılımı bıraktın.",
    "birakilanTuttu": "{{h}} tanesi tuttu.",
    "girseydin": "Kırılımda girseydin ücret sonrası {{c}} olurdu.",
    "turTuttu": "Bu turda {{d}} kırılımın {{h}} tanesi tuttu.",
    "odenenUcret": "Ödenen ücret: {{fs}}."
   },
   "sabitler": {
    "FEE": {
     "deger": 0.001,
     "kaynakIzi": "UCT88WB1"
    },
    "IV": {
     "deger": "15m",
     "kaynakIzi": "MAVJMJWV"
    },
    "IV_MS": {
     "deger": 900000,
     "kaynakIzi": "MAVJMJWV"
    },
    "N": {
     "deger": 20,
     "kaynakIzi": "EP1Q1DVS"
    },
    "M": {
     "deger": 5,
     "kaynakIzi": "EP1Q1DVS"
    },
    "CALL_S": {
     "deger": 60,
     "kaynakIzi": "SZ47FC7Q"
    },
    "ROUND": {
     "deger": 5,
     "kaynakIzi": "SZ47FC7Q"
    },
    "SIZE": {
     "deger": 1000,
     "kaynakIzi": "BK69CW0G"
    },
    "SYMS": {
     "deger": "BTCUSDT,ETHUSDT,SOLUSDT",
     "kaynakIzi": "FKFSJ7D8"
    }
   }
  }
 },
 "seferler": {
  "cagri": {
   "id": "sefer-1",
   "dersId": "P03",
   "durum": "ACIK",
   "baslangicP1x": 0,
   "bakiyeP1x": 0,
   "hedefTur": 5,
   "bitenTur": 0,
   "acildi": "2026-09-21T19:30:00.000Z",
   "bitti": null,
   "turlar": [
    {
     "id": "tur-2",
     "sira": 1,
     "kalip": "cagri",
     "durum": "BEKLIYOR",
     "sembol": "BTCUSDT",
     "aralik": "15m",
     "acilisMumMs": null,
     "kapanisMumMs": null,
     "karar": {
      "sembol": "BTCUSDT",
      "yon": 1,
      "kirilimMumMs": 1790019000000,
      "aralikSonMumMs": 1790018100000,
      "ust": 86462.24,
      "alt": 85572.94,
      "seviye": 86462.24,
      "ortHacim": 315.95992149999995
     },
     "sonuc": null,
     "netP1x": null,
     "ucretP1x": 0,
     "oyuncuKarari": false,
     "kararAni": null,
     "kapatan": null,
     "sinyalId": null,
     "olusturuldu": "2026-09-21T19:32:25.000Z",
     "kapandi": null,
     "dolumlar": [],
     "gorunurDurum": {
      "secim": null,
      "sonKararMs": 1790019205000,
      "puanlanan": 0,
      "puanMumu": 5,
      "dogrulandi": null,
      "turYeri": null
     }
    }
   ],
   "karne": null,
   "araKarne": {
    "secimler": {
     "GIR": {
      "n": 0,
      "tuttu": 0,
      "geriDondu": 0,
      "islem": 0,
      "brutP1x": null,
      "netP1x": null,
      "ucretP1x": 0
     },
     "BEKLE": {
      "n": 0,
      "tuttu": 0,
      "geriDondu": 0,
      "islem": 0,
      "brutP1x": null,
      "netP1x": null,
      "ucretP1x": 0
     },
     "GEC": {
      "n": 0,
      "tuttu": 0,
      "geriDondu": 0,
      "islem": 0,
      "brutP1x": null,
      "netP1x": null,
      "ucretP1x": 0
     },
     "YOK": {
      "n": 0,
      "tuttu": 0,
      "geriDondu": 0,
      "islem": 0,
      "brutP1x": null,
      "netP1x": null,
      "ucretP1x": 0
     }
    },
    "kirilim": 0,
    "tuttu": 0,
    "geriDondu": 0,
    "brutP1x": 0,
    "ucretP1x": 0,
    "netP1x": 0,
    "bekleEngel": {
     "n": 0,
     "geriDondu": 0
    },
    "birakilan": {
     "n": 0,
     "tuttu": 0,
     "karsiOlguNetP1x": 0
    },
    "void": {
     "n": 0,
     "ucretP1x": 0
    },
    "cumle": null,
    "puan": null
   },
   "siradakiTur": null,
   "p05Olcer": null,
   "p03Izleme": [
    {
     "sembol": "BTCUSDT",
     "ust": 86462.24,
     "alt": 85572.94,
     "fiyat": 86468,
     "yukariUzaklik": {
      "yuzde": -0.006661423879348154,
      "fiyat": -5.759999999994761
     },
     "asagiUzaklik": {
      "yuzde": 1.0351343849747856,
      "fiyat": 895.0599999999977
     },
     "hal": "kirilim",
     "disariYon": null,
     "puanlanan": null,
     "puanMumu": 5,
     "olayMumuMs": 1790019000000
    }
   ],
   "p15Izleme": null,
   "p16Izleme": null,
   "p18Izleme": null
  },
  "bekle": {
   "id": "sefer-1",
   "dersId": "P03",
   "durum": "ACIK",
   "baslangicP1x": 0,
   "bakiyeP1x": 0,
   "hedefTur": 5,
   "bitenTur": 0,
   "acildi": "2026-09-23T11:15:00.000Z",
   "bitti": null,
   "turlar": [
    {
     "id": "tur-2",
     "sira": 1,
     "kalip": "cagri",
     "durum": "ACIK",
     "sembol": "ETHUSDT",
     "aralik": "15m",
     "acilisMumMs": null,
     "kapanisMumMs": null,
     "karar": {
      "sembol": "ETHUSDT",
      "yon": -1,
      "kirilimMumMs": 1790162100000,
      "aralikSonMumMs": 1790161200000,
      "ust": 2762.07,
      "alt": 2726,
      "seviye": 2726,
      "ortHacim": 2388.1318850000002
     },
     "sonuc": null,
     "netP1x": null,
     "ucretP1x": 0,
     "oyuncuKarari": true,
     "kararAni": "2026-09-23T11:22:07.000Z",
     "kapatan": null,
     "sinyalId": null,
     "olusturuldu": "2026-09-23T11:21:55.000Z",
     "kapandi": null,
     "dolumlar": [],
     "gorunurDurum": {
      "secim": "BEKLE",
      "sonKararMs": 1790162575000,
      "puanlanan": 0,
      "puanMumu": 5,
      "dogrulandi": null,
      "turYeri": {
       "turNo": 1,
       "yer": 1
      }
     }
    }
   ],
   "karne": null,
   "araKarne": {
    "secimler": {
     "GIR": {
      "n": 0,
      "tuttu": 0,
      "geriDondu": 0,
      "islem": 0,
      "brutP1x": null,
      "netP1x": null,
      "ucretP1x": 0
     },
     "BEKLE": {
      "n": 0,
      "tuttu": 0,
      "geriDondu": 0,
      "islem": 0,
      "brutP1x": null,
      "netP1x": null,
      "ucretP1x": 0
     },
     "GEC": {
      "n": 0,
      "tuttu": 0,
      "geriDondu": 0,
      "islem": 0,
      "brutP1x": null,
      "netP1x": null,
      "ucretP1x": 0
     },
     "YOK": {
      "n": 0,
      "tuttu": 0,
      "geriDondu": 0,
      "islem": 0,
      "brutP1x": null,
      "netP1x": null,
      "ucretP1x": 0
     }
    },
    "kirilim": 0,
    "tuttu": 0,
    "geriDondu": 0,
    "brutP1x": 0,
    "ucretP1x": 0,
    "netP1x": 0,
    "bekleEngel": {
     "n": 0,
     "geriDondu": 0
    },
    "birakilan": {
     "n": 0,
     "tuttu": 0,
     "karsiOlguNetP1x": 0
    },
    "void": {
     "n": 0,
     "ucretP1x": 0
    },
    "cumle": null,
    "puan": null
   },
   "siradakiTur": null,
   "p05Olcer": null,
   "p03Izleme": [
    {
     "sembol": "ETHUSDT",
     "ust": 2762.07,
     "alt": 2726,
     "fiyat": 2723.76,
     "yukariUzaklik": {
      "yuzde": 1.406511586923956,
      "fiyat": 38.309999999999945
     },
     "asagiUzaklik": {
      "yuzde": -0.08223925749698144,
      "fiyat": -2.2399999999997817
     },
     "hal": "puanlaniyor",
     "disariYon": null,
     "puanlanan": 0,
     "puanMumu": 5,
     "olayMumuMs": 1790162100000
    }
   ],
   "p15Izleme": null,
   "p16Izleme": null,
   "p18Izleme": null
  },
  "girildi": {
   "id": "sefer-1",
   "dersId": "P03",
   "durum": "ACIK",
   "baslangicP1x": 0,
   "bakiyeP1x": 0,
   "hedefTur": 5,
   "bitenTur": 0,
   "acildi": "2026-09-21T19:30:00.000Z",
   "bitti": null,
   "turlar": [
    {
     "id": "tur-2",
     "sira": 1,
     "kalip": "cagri",
     "durum": "ACIK",
     "sembol": "BTCUSDT",
     "aralik": "15m",
     "acilisMumMs": 1790019000000,
     "kapanisMumMs": null,
     "karar": {
      "sembol": "BTCUSDT",
      "yon": 1,
      "kirilimMumMs": 1790019000000,
      "aralikSonMumMs": 1790018100000,
      "ust": 86462.24,
      "alt": 85572.94,
      "seviye": 86462.24,
      "ortHacim": 315.95992149999995
     },
     "sonuc": null,
     "netP1x": null,
     "ucretP1x": 100,
     "oyuncuKarari": true,
     "kararAni": "2026-09-21T19:32:32.000Z",
     "kapatan": null,
     "sinyalId": null,
     "olusturuldu": "2026-09-21T19:32:25.000Z",
     "kapandi": null,
     "dolumlar": [
      {
       "zaman": "2026-09-21T19:32:32.000Z",
       "fiyat": "86498.61",
       "adet": "0.011561",
       "yon": "BUY",
       "ucretP1x": 100,
       "kaynak": "canli-1s"
      }
     ],
     "gorunurDurum": {
      "secim": "GIR",
      "sonKararMs": 1790019205000,
      "puanlanan": 2,
      "puanMumu": 5,
      "dogrulandi": true,
      "turYeri": {
       "turNo": 1,
       "yer": 1
      }
     }
    }
   ],
   "karne": null,
   "araKarne": {
    "secimler": {
     "GIR": {
      "n": 0,
      "tuttu": 0,
      "geriDondu": 0,
      "islem": 0,
      "brutP1x": null,
      "netP1x": null,
      "ucretP1x": 0
     },
     "BEKLE": {
      "n": 0,
      "tuttu": 0,
      "geriDondu": 0,
      "islem": 0,
      "brutP1x": null,
      "netP1x": null,
      "ucretP1x": 0
     },
     "GEC": {
      "n": 0,
      "tuttu": 0,
      "geriDondu": 0,
      "islem": 0,
      "brutP1x": null,
      "netP1x": null,
      "ucretP1x": 0
     },
     "YOK": {
      "n": 0,
      "tuttu": 0,
      "geriDondu": 0,
      "islem": 0,
      "brutP1x": null,
      "netP1x": null,
      "ucretP1x": 0
     }
    },
    "kirilim": 0,
    "tuttu": 0,
    "geriDondu": 0,
    "brutP1x": 0,
    "ucretP1x": 0,
    "netP1x": 0,
    "bekleEngel": {
     "n": 0,
     "geriDondu": 0
    },
    "birakilan": {
     "n": 0,
     "tuttu": 0,
     "karsiOlguNetP1x": 0
    },
    "void": {
     "n": 0,
     "ucretP1x": 0
    },
    "cumle": null,
    "puan": null
   },
   "siradakiTur": null,
   "p05Olcer": null,
   "p03Izleme": [
    {
     "sembol": "BTCUSDT",
     "ust": 86895.7,
     "alt": 85607.42,
     "fiyat": 86750.4,
     "yukariUzaklik": {
      "yuzde": 0.16749202309153954,
      "fiyat": 145.3000000000029
     },
     "asagiUzaklik": {
      "yuzde": 1.317550120806355,
      "fiyat": 1142.979999999996
     },
     "hal": "puanlaniyor",
     "disariYon": null,
     "puanlanan": 2,
     "puanMumu": 5,
     "olayMumuMs": 1790019000000
    }
   ],
   "p15Izleme": null,
   "p16Izleme": null,
   "p18Izleme": null
  },
  "cikti": {
   "id": "sefer-1",
   "dersId": "P03",
   "durum": "ACIK",
   "baslangicP1x": 0,
   "bakiyeP1x": 381,
   "hedefTur": 5,
   "bitenTur": 1,
   "acildi": "2026-09-21T19:30:00.000Z",
   "bitti": null,
   "turlar": [
    {
     "id": "tur-2",
     "sira": 1,
     "kalip": "cagri",
     "durum": "KAPANDI",
     "sembol": "BTCUSDT",
     "aralik": "15m",
     "acilisMumMs": 1790019000000,
     "kapanisMumMs": 1790023500000,
     "karar": {
      "sembol": "BTCUSDT",
      "yon": 1,
      "kirilimMumMs": 1790019000000,
      "aralikSonMumMs": 1790018100000,
      "ust": 86462.24,
      "alt": 85572.94,
      "seviye": 86462.24,
      "ortHacim": 315.95992149999995
     },
     "sonuc": {
      "sonucTuru": "tuttu",
      "sayilir": true,
      "secim": "GIR",
      "yon": 1,
      "seviye": 86462.24,
      "ust": 86462.24,
      "alt": 85572.94,
      "ortHacim": 315.95992149999995,
      "kirilimFiyati": 86468,
      "acildiMs": 1790019145000,
      "sonKararMs": 1790019205000,
      "secimMs": 1790019152000,
      "kirilimKapanisi": 86577.63,
      "kirilimHacmi": 588.81503,
      "dogrulandi": true,
      "giris": 86498.61,
      "cikis": 87001.68,
      "cikisMumMs": 1790023500000,
      "tuttu": true,
      "islem": true,
      "brutP1x": 582,
      "ucretGirisP1x": 100,
      "ucretCikisP1x": 101,
      "netP1x": 381,
      "karsiOlgu": {
       "giris": 86468,
       "brutP1x": 617,
       "ucretP1x": 201,
       "netP1x": 416
      },
      "basaBasYuzdesi": 0.20020020020020018,
      "kaynakIzi": "EKEHBYKZ"
     },
     "netP1x": 381,
     "ucretP1x": 201,
     "oyuncuKarari": true,
     "kararAni": "2026-09-21T19:32:32.000Z",
     "kapatan": "SUNUCU",
     "sinyalId": null,
     "olusturuldu": "2026-09-21T19:32:25.000Z",
     "kapandi": "2026-09-21T21:00:00.000Z",
     "dolumlar": [
      {
       "zaman": "2026-09-21T19:32:32.000Z",
       "fiyat": "86498.61",
       "adet": "0.011561",
       "yon": "BUY",
       "ucretP1x": 100,
       "kaynak": "canli-1s"
      },
      {
       "zaman": "2026-09-21T20:59:59.999Z",
       "fiyat": "87001.68",
       "adet": "0.011561",
       "yon": "SELL",
       "ucretP1x": 101,
       "kaynak": "mum-15m:1790023500000"
      }
     ],
     "gorunurDurum": {
      "secim": "GIR",
      "sonKararMs": 1790019205000,
      "puanlanan": 5,
      "puanMumu": 5,
      "dogrulandi": true,
      "turYeri": {
       "turNo": 1,
       "yer": 1
      }
     }
    }
   ],
   "karne": null,
   "araKarne": {
    "secimler": {
     "GIR": {
      "n": 1,
      "tuttu": 1,
      "geriDondu": 0,
      "islem": 1,
      "brutP1x": 582,
      "netP1x": 381,
      "ucretP1x": 201
     },
     "BEKLE": {
      "n": 0,
      "tuttu": 0,
      "geriDondu": 0,
      "islem": 0,
      "brutP1x": null,
      "netP1x": null,
      "ucretP1x": 0
     },
     "GEC": {
      "n": 0,
      "tuttu": 0,
      "geriDondu": 0,
      "islem": 0,
      "brutP1x": null,
      "netP1x": null,
      "ucretP1x": 0
     },
     "YOK": {
      "n": 0,
      "tuttu": 0,
      "geriDondu": 0,
      "islem": 0,
      "brutP1x": null,
      "netP1x": null,
      "ucretP1x": 0
     }
    },
    "kirilim": 1,
    "tuttu": 1,
    "geriDondu": 0,
    "brutP1x": 582,
    "ucretP1x": 201,
    "netP1x": 381,
    "bekleEngel": {
     "n": 0,
     "geriDondu": 0
    },
    "birakilan": {
     "n": 0,
     "tuttu": 0,
     "karsiOlguNetP1x": 0
    },
    "void": {
     "n": 0,
     "ucretP1x": 0
    },
    "cumle": null,
    "puan": null
   },
   "siradakiTur": null,
   "p05Olcer": null,
   "p03Izleme": [
    {
     "sembol": "BTCUSDT",
     "ust": 87395.67,
     "alt": 85607.42,
     "fiyat": 87001.68,
     "yukariUzaklik": {
      "yuzde": 0.45285332421167646,
      "fiyat": 393.99000000000524
     },
     "asagiUzaklik": {
      "yuzde": 1.6025667550327705,
      "fiyat": 1394.2599999999948
     },
     "hal": "izliyor",
     "disariYon": null,
     "puanlanan": null,
     "puanMumu": 5,
     "olayMumuMs": null
    }
   ],
   "p15Izleme": null,
   "p16Izleme": null,
   "p18Izleme": null
  },
  "karne": {
   "id": "sefer-1",
   "dersId": "P03",
   "durum": "BITTI",
   "baslangicP1x": 0,
   "bakiyeP1x": 163,
   "hedefTur": 5,
   "bitenTur": 5,
   "acildi": "2026-09-21T19:30:00.000Z",
   "bitti": "2026-09-23T23:30:00.000Z",
   "turlar": [
    {
     "id": "tur-2",
     "sira": 1,
     "kalip": "cagri",
     "durum": "KAPANDI",
     "sembol": "BTCUSDT",
     "aralik": "15m",
     "acilisMumMs": 1790019000000,
     "kapanisMumMs": 1790023500000,
     "karar": {
      "sembol": "BTCUSDT",
      "yon": 1,
      "kirilimMumMs": 1790019000000,
      "aralikSonMumMs": 1790018100000,
      "ust": 86462.24,
      "alt": 85572.94,
      "seviye": 86462.24,
      "ortHacim": 315.95992149999995
     },
     "sonuc": {
      "sonucTuru": "tuttu",
      "sayilir": true,
      "secim": "GIR",
      "yon": 1,
      "seviye": 86462.24,
      "ust": 86462.24,
      "alt": 85572.94,
      "ortHacim": 315.95992149999995,
      "kirilimFiyati": 86468,
      "acildiMs": 1790019145000,
      "sonKararMs": 1790019205000,
      "secimMs": 1790019152000,
      "kirilimKapanisi": 86577.63,
      "kirilimHacmi": 588.81503,
      "dogrulandi": true,
      "giris": 86498.61,
      "cikis": 87001.68,
      "cikisMumMs": 1790023500000,
      "tuttu": true,
      "islem": true,
      "brutP1x": 582,
      "ucretGirisP1x": 100,
      "ucretCikisP1x": 101,
      "netP1x": 381,
      "karsiOlgu": {
       "giris": 86468,
       "brutP1x": 617,
       "ucretP1x": 201,
       "netP1x": 416
      },
      "basaBasYuzdesi": 0.20020020020020018,
      "kaynakIzi": "EKEHBYKZ"
     },
     "netP1x": 381,
     "ucretP1x": 201,
     "oyuncuKarari": true,
     "kararAni": "2026-09-21T19:32:32.000Z",
     "kapatan": "SUNUCU",
     "sinyalId": null,
     "olusturuldu": "2026-09-21T19:32:25.000Z",
     "kapandi": "2026-09-21T21:00:00.000Z",
     "dolumlar": [
      {
       "zaman": "2026-09-21T19:32:32.000Z",
       "fiyat": "86498.61",
       "adet": "0.011561",
       "yon": "BUY",
       "ucretP1x": 100,
       "kaynak": "canli-1s"
      },
      {
       "zaman": "2026-09-21T20:59:59.999Z",
       "fiyat": "87001.68",
       "adet": "0.011561",
       "yon": "SELL",
       "ucretP1x": 101,
       "kaynak": "mum-15m:1790023500000"
      }
     ],
     "gorunurDurum": {
      "secim": "GIR",
      "sonKararMs": 1790019205000,
      "puanlanan": 5,
      "puanMumu": 5,
      "dogrulandi": true,
      "turYeri": {
       "turNo": 1,
       "yer": 1
      }
     }
    },
    {
     "id": "tur-3",
     "sira": 2,
     "kalip": "cagri",
     "durum": "KAPANDI",
     "sembol": "BTCUSDT",
     "aralik": "15m",
     "acilisMumMs": 1790087400000,
     "kapanisMumMs": 1790091900000,
     "karar": {
      "sembol": "BTCUSDT",
      "yon": -1,
      "kirilimMumMs": 1790087400000,
      "aralikSonMumMs": 1790086500000,
      "ust": 86470.58,
      "alt": 85569.46,
      "seviye": 85569.46,
      "ortHacim": 231.2973105
     },
     "sonuc": {
      "sonucTuru": "geriDondu",
      "sayilir": true,
      "secim": "BEKLE",
      "yon": -1,
      "seviye": 85569.46,
      "ust": 86470.58,
      "alt": 85569.46,
      "ortHacim": 231.2973105,
      "kirilimFiyati": 85519.23,
      "acildiMs": 1790087753000,
      "sonKararMs": 1790087813000,
      "secimMs": 1790087757000,
      "kirilimKapanisi": 85900.96,
      "kirilimHacmi": 596.9927,
      "dogrulandi": false,
      "giris": null,
      "cikis": 86413.12,
      "cikisMumMs": 1790091900000,
      "tuttu": false,
      "islem": false,
      "brutP1x": null,
      "ucretGirisP1x": 0,
      "ucretCikisP1x": 0,
      "netP1x": null,
      "karsiOlgu": {
       "giris": 85519.23,
       "brutP1x": -1045,
       "ucretP1x": 201,
       "netP1x": -1246
      },
      "basaBasYuzdesi": 0.19980019980019983,
      "kaynakIzi": "EKEHBYKZ"
     },
     "netP1x": 0,
     "ucretP1x": 0,
     "oyuncuKarari": true,
     "kararAni": "2026-09-22T14:35:57.000Z",
     "kapatan": "SUNUCU",
     "sinyalId": null,
     "olusturuldu": "2026-09-22T14:35:53.000Z",
     "kapandi": "2026-09-22T16:00:00.000Z",
     "dolumlar": [],
     "gorunurDurum": {
      "secim": "BEKLE",
      "sonKararMs": 1790087813000,
      "puanlanan": 5,
      "puanMumu": 5,
      "dogrulandi": false,
      "turYeri": {
       "turNo": 1,
       "yer": 2
      }
     }
    },
    {
     "id": "tur-4",
     "sira": 3,
     "kalip": "cagri",
     "durum": "KAPANDI",
     "sembol": "ETHUSDT",
     "aralik": "15m",
     "acilisMumMs": 1790104500000,
     "kapanisMumMs": 1790109000000,
     "karar": {
      "sembol": "ETHUSDT",
      "yon": 1,
      "kirilimMumMs": 1790104500000,
      "aralikSonMumMs": 1790103600000,
      "ust": 2759.31,
      "alt": 2716.02,
      "seviye": 2759.31,
      "ortHacim": 3406.0257850000003
     },
     "sonuc": {
      "sonucTuru": "geriDondu",
      "sayilir": true,
      "secim": "BEKLE",
      "yon": 1,
      "seviye": 2759.31,
      "ust": 2759.31,
      "alt": 2716.02,
      "ortHacim": 3406.0257850000003,
      "kirilimFiyati": 2759.44,
      "acildiMs": 1790104599000,
      "sonKararMs": 1790104659000,
      "secimMs": 1790104608000,
      "kirilimKapanisi": 2763.85,
      "kirilimHacmi": 2807.1836,
      "dogrulandi": false,
      "giris": null,
      "cikis": 2753.43,
      "cikisMumMs": 1790109000000,
      "tuttu": false,
      "islem": false,
      "brutP1x": null,
      "ucretGirisP1x": 0,
      "ucretCikisP1x": 0,
      "netP1x": null,
      "karsiOlgu": {
       "giris": 2759.44,
       "brutP1x": -218,
       "ucretP1x": 200,
       "netP1x": -418
      },
      "basaBasYuzdesi": 0.20020020020020018,
      "kaynakIzi": "EKEHBYKZ"
     },
     "netP1x": 0,
     "ucretP1x": 0,
     "oyuncuKarari": true,
     "kararAni": "2026-09-22T19:16:48.000Z",
     "kapatan": "SUNUCU",
     "sinyalId": null,
     "olusturuldu": "2026-09-22T19:16:39.000Z",
     "kapandi": "2026-09-22T20:45:00.000Z",
     "dolumlar": [],
     "gorunurDurum": {
      "secim": "BEKLE",
      "sonKararMs": 1790104659000,
      "puanlanan": 5,
      "puanMumu": 5,
      "dogrulandi": false,
      "turYeri": {
       "turNo": 1,
       "yer": 3
      }
     }
    },
    {
     "id": "tur-5",
     "sira": 4,
     "kalip": "cagri",
     "durum": "KAPANDI",
     "sembol": "ETHUSDT",
     "aralik": "15m",
     "acilisMumMs": 1790162100000,
     "kapanisMumMs": 1790166600000,
     "karar": {
      "sembol": "ETHUSDT",
      "yon": -1,
      "kirilimMumMs": 1790162100000,
      "aralikSonMumMs": 1790161200000,
      "ust": 2762.07,
      "alt": 2726,
      "seviye": 2726,
      "ortHacim": 2388.1318850000002
     },
     "sonuc": {
      "sonucTuru": "tuttu",
      "sayilir": true,
      "secim": "BEKLE",
      "yon": -1,
      "seviye": 2726,
      "ust": 2762.07,
      "alt": 2726,
      "ortHacim": 2388.1318850000002,
      "kirilimFiyati": 2724.98,
      "acildiMs": 1790162515000,
      "sonKararMs": 1790162575000,
      "secimMs": 1790162527000,
      "kirilimKapanisi": 2721.7,
      "kirilimHacmi": 6331.2274,
      "dogrulandi": true,
      "giris": 2721.7,
      "cikis": 2722.18,
      "cikisMumMs": 1790166600000,
      "tuttu": true,
      "islem": true,
      "brutP1x": -18,
      "ucretGirisP1x": 100,
      "ucretCikisP1x": 100,
      "netP1x": -218,
      "karsiOlgu": {
       "giris": 2724.98,
       "brutP1x": 103,
       "ucretP1x": 200,
       "netP1x": -97
      },
      "basaBasYuzdesi": 0.19980019980019983,
      "kaynakIzi": "EKEHBYKZ"
     },
     "netP1x": -218,
     "ucretP1x": 200,
     "oyuncuKarari": true,
     "kararAni": "2026-09-23T11:22:07.000Z",
     "kapatan": "SUNUCU",
     "sinyalId": null,
     "olusturuldu": "2026-09-23T11:21:55.000Z",
     "kapandi": "2026-09-23T12:45:00.000Z",
     "dolumlar": [
      {
       "zaman": "2026-09-23T11:29:59.999Z",
       "fiyat": "2721.7",
       "adet": "0.367417",
       "yon": "SELL",
       "ucretP1x": 100,
       "kaynak": "mum-15m:1790162100000"
      },
      {
       "zaman": "2026-09-23T12:44:59.999Z",
       "fiyat": "2722.18",
       "adet": "0.367417",
       "yon": "BUY",
       "ucretP1x": 100,
       "kaynak": "mum-15m:1790166600000"
      }
     ],
     "gorunurDurum": {
      "secim": "BEKLE",
      "sonKararMs": 1790162575000,
      "puanlanan": 5,
      "puanMumu": 5,
      "dogrulandi": true,
      "turYeri": {
       "turNo": 1,
       "yer": 4
      }
     }
    },
    {
     "id": "tur-6",
     "sira": 5,
     "kalip": "cagri",
     "durum": "KAPANDI",
     "sembol": "SOLUSDT",
     "aralik": "15m",
     "acilisMumMs": 1790200800000,
     "kapanisMumMs": 1790205300000,
     "karar": {
      "sembol": "SOLUSDT",
      "yon": 1,
      "kirilimMumMs": 1790200800000,
      "aralikSonMumMs": 1790199900000,
      "ust": 114.9,
      "alt": 113.59,
      "seviye": 114.9,
      "ortHacim": 21780.096200000004
     },
     "sonuc": {
      "sonucTuru": "tuttu",
      "sayilir": true,
      "secim": "GEC",
      "yon": 1,
      "seviye": 114.9,
      "ust": 114.9,
      "alt": 113.59,
      "ortHacim": 21780.096200000004,
      "kirilimFiyati": 114.91,
      "acildiMs": 1790201208000,
      "sonKararMs": 1790201268000,
      "secimMs": 1790201228000,
      "kirilimKapanisi": 115.32,
      "kirilimHacmi": 33723.932,
      "dogrulandi": true,
      "giris": null,
      "cikis": 114.94,
      "cikisMumMs": 1790205300000,
      "tuttu": true,
      "islem": false,
      "brutP1x": null,
      "ucretGirisP1x": 0,
      "ucretCikisP1x": 0,
      "netP1x": null,
      "karsiOlgu": {
       "giris": 114.91,
       "brutP1x": 26,
       "ucretP1x": 200,
       "netP1x": -174
      },
      "basaBasYuzdesi": 0.20020020020020018,
      "kaynakIzi": "EKEHBYKZ"
     },
     "netP1x": 0,
     "ucretP1x": 0,
     "oyuncuKarari": true,
     "kararAni": "2026-09-23T22:07:08.000Z",
     "kapatan": "SUNUCU",
     "sinyalId": null,
     "olusturuldu": "2026-09-23T22:06:48.000Z",
     "kapandi": "2026-09-23T23:30:00.000Z",
     "dolumlar": [],
     "gorunurDurum": {
      "secim": "GEC",
      "sonKararMs": 1790201268000,
      "puanlanan": 5,
      "puanMumu": 5,
      "dogrulandi": true,
      "turYeri": {
       "turNo": 1,
       "yer": 5
      }
     }
    }
   ],
   "karne": {
    "secimler": {
     "GIR": {
      "n": 1,
      "tuttu": 1,
      "geriDondu": 0,
      "islem": 1,
      "brutP1x": 582,
      "netP1x": 381,
      "ucretP1x": 201
     },
     "BEKLE": {
      "n": 3,
      "tuttu": 1,
      "geriDondu": 2,
      "islem": 1,
      "brutP1x": -18,
      "netP1x": -218,
      "ucretP1x": 200
     },
     "GEC": {
      "n": 1,
      "tuttu": 1,
      "geriDondu": 0,
      "islem": 0,
      "brutP1x": null,
      "netP1x": null,
      "ucretP1x": 0
     },
     "YOK": {
      "n": 0,
      "tuttu": 0,
      "geriDondu": 0,
      "islem": 0,
      "brutP1x": null,
      "netP1x": null,
      "ucretP1x": 0
     }
    },
    "kirilim": 5,
    "tuttu": 3,
    "geriDondu": 2,
    "brutP1x": 564,
    "ucretP1x": 401,
    "netP1x": 163,
    "bekleEngel": {
     "n": 2,
     "geriDondu": 2
    },
    "birakilan": {
     "n": 1,
     "tuttu": 1,
     "karsiOlguNetP1x": -174
    },
    "void": {
     "n": 0,
     "ucretP1x": 0
    },
    "cumle": [
     {
      "anahtar": "bekledin",
      "degerler": {
       "n": {
        "tur": "sayi",
        "deger": 3,
        "ondalik": 0
       }
      }
     },
     {
      "anahtar": "sartGecirdi",
      "degerler": {
       "t": {
        "tur": "sayi",
        "deger": 1,
        "ondalik": 0
       }
      }
     },
     {
      "anahtar": "sartGecenNet",
      "degerler": {
       "net": {
        "tur": "para",
        "deger": -218,
        "ondalik": 2
       }
      }
     },
     {
      "anahtar": "sartDurdurdu",
      "degerler": {
       "s": {
        "tur": "sayi",
        "deger": 2,
        "ondalik": 0
       }
      }
     },
     {
      "anahtar": "durdurulanGeriDondu",
      "degerler": {
       "f": {
        "tur": "sayi",
        "deger": 2,
        "ondalik": 0
       }
      }
     },
     {
      "anahtar": "turTuttu",
      "degerler": {
       "h": {
        "tur": "sayi",
        "deger": 3,
        "ondalik": 0
       },
       "d": {
        "tur": "sayi",
        "deger": 5,
        "ondalik": 0
       }
      }
     },
     {
      "anahtar": "odenenUcret",
      "degerler": {
       "fs": {
        "tur": "tutar",
        "deger": 401,
        "ondalik": 2
       }
      }
     }
    ],
    "puan": null
   },
   "araKarne": null,
   "siradakiTur": null,
   "p05Olcer": null,
   "p03Izleme": null,
   "p15Izleme": null,
   "p16Izleme": null,
   "p18Izleme": null
  }
 }
}
"""#
}
#endif

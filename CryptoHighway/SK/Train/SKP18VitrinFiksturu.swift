//
//  SKP18VitrinFiksturu.swift — I-P18b vitrin fikstürü (YALNIZ DEBUG). ÜRETİLİR: `tools/numbers/sk_p18_vitrin_uret.py`
//  (`sk_p18_vitrin_fikstur.json` bayt bayt; Server şemalarıyla `sk_p18_vitrin_zod.ts` doğrular).
//

#if DEBUG
enum SKP18VitrinFiksturu {
    static let json = #"""
{
 "_not": "I-P18b vitrin (YALNIZ DEBUG `-sk_p18_vitrin`): sk_p18_vitrin_uret.py üretir; ders detayı Server p18.json'dan; sk_p18_vitrin_zod.ts Server DersDetayDtoSemasi + SeferDtoSemasi + AkisGorunurDurumSemasi ile doğrular. Zaman T0 1762470000000 tabanında; vitrin şimdiki pencereye kaydırır.",
 "T0": 1762470000000,
 "dersler": {
  "en": {
   "id": "P18",
   "baslik": "Delta reading",
   "vaat": "Did the push move price? Read the window.",
   "kalip": "akis",
   "tur": "ALGI",
   "yol": null,
   "sure": null,
   "yayma": null,
   "turSuresi": null,
   "bitis": null,
   "okuma": null,
   "bolge": null,
   "tahmin": null,
   "mumSecimi": null,
   "adim": null,
   "itki": null,
   "akis": {
    "sayi": 6,
    "sembolSayisi": 3,
    "aralik": "15m"
   },
   "aynaYeri": null,
   "akisKapsam": null,
   "kaynakIzleri": [
    "AT5HM347",
    "EPCXWBM7",
    "FKFSJ7D8",
    "MAVJMJWV",
    "SZDYJYT2"
   ],
   "oyuncuDurumu": "devam",
   "kosul": null,
   "sunucuAcar": false,
   "yeniSeferAcilis": null,
   "nasilCalisir": [
    "Market: live BTC, ETH and SOL spot from Binance.",
    "One window = one closed 15-minute candle.",
    "Delta: volume bought minus volume sold.",
    "Bought = buyer crossed the spread; sold = seller.",
    "The strip adds delta minute by minute from 0.",
    "Push: delta is at least 10% of the volume.",
    "Price: close minus open, in range units.",
    "Unit: Wilder ATR(14) from the last 100 candles.",
    "Under 0.3 units, price is flat.",
    "HARMONY: push and price go the same way.",
    "ABSORPTION: a push, but price stays flat.",
    "DIVERGENCE: price goes against the push.",
    "BALANCE: no push, whatever price does.",
    "Flat delta with price moving is still BALANCE.",
    "The card opens by itself while you watch.",
    "One card per window, one card at a time.",
    "Call: 60 seconds once the record is in.",
    "Bands show before you lock; numbers after.",
    "No choice in time: NOT CHOSEN, not counted.",
    "No exchange record in 5 minutes: VOID, no score.",
    "No live data when time runs out: VOID.",
    "A round is 6 counted windows.",
    "Lazy pick: the round's most common reading.",
    "Beat its hits and you win the round.",
    "No order, no fill, no fee: you only read.",
    "No connection: OFFLINE, and no card opens."
   ],
   "sonucCumleleri": {
    "isabet": "You read {{hits}} of {{n}} windows right.",
    "tembel": "Picking {{read}} every time would hit {{lazy}}.",
    "tembelGecti": "You beat the lazy pick.",
    "tembelEsit": "Level with the lazy pick: not a win.",
    "tembelAlti": "Below the lazy pick.",
    "dagilim": "You picked {{picked}}; the market did {{market}}.",
    "turBitmedi": "The sentence comes after {{round}} calls."
   },
   "sabitler": {
    "IV": {
     "deger": "15m",
     "kaynakIzi": "MAVJMJWV"
    },
    "WIN_MS": {
     "deger": 900000,
     "kaynakIzi": "MAVJMJWV"
    },
    "IV1": {
     "deger": "1m",
     "kaynakIzi": "EPCXWBM7"
    },
    "ATR_N": {
     "deger": 14,
     "kaynakIzi": "AT5HM347"
    },
    "ATR_LOOK": {
     "deger": 100,
     "kaynakIzi": "EPCXWBM7"
    },
    "D_FLAT": {
     "deger": 0.1,
     "kaynakIzi": "EPCXWBM7"
    },
    "P_FLAT": {
     "deger": 0.3,
     "kaynakIzi": "EPCXWBM7"
    },
    "CALL_S": {
     "deger": 60,
     "kaynakIzi": "EPCXWBM7"
    },
    "ROUND": {
     "deger": 6,
     "kaynakIzi": "EPCXWBM7"
    },
    "DUE_MS": {
     "deger": 10000,
     "kaynakIzi": "EPCXWBM7"
    },
    "TRY_MAX": {
     "deger": 10,
     "kaynakIzi": "EPCXWBM7"
    },
    "RETRY_MS": {
     "deger": 30000,
     "kaynakIzi": "EPCXWBM7"
    },
    "TRY_MS": {
     "deger": 300000,
     "kaynakIzi": "EPCXWBM7"
    },
    "SYMS": {
     "deger": "BTCUSDT,ETHUSDT,SOLUSDT",
     "kaynakIzi": "FKFSJ7D8"
    },
    "READS": {
     "deger": "H,A,D,B",
     "kaynakIzi": "EPCXWBM7"
    },
    "TEMBEL_SIRASI": {
     "deger": "H,A,D,B",
     "kaynakIzi": "EPCXWBM7"
    },
    "PIYASA_PENCERESI": {
     "deger": 672,
     "kaynakIzi": "EPCXWBM7"
    },
    "IDLE_BELL_MS": {
     "deger": 604800000,
     "kaynakIzi": "SZDYJYT2"
    },
    "IDLE_CLOSE_MS": {
     "deger": 1209600000,
     "kaynakIzi": "SZDYJYT2"
    }
   }
  },
  "tr": {
   "id": "P18",
   "baslik": "Fark okuma",
   "vaat": "İtiş fiyatı taşıdı mı? Pencereyi oku.",
   "kalip": "akis",
   "tur": "ALGI",
   "yol": null,
   "sure": null,
   "yayma": null,
   "turSuresi": null,
   "bitis": null,
   "okuma": null,
   "bolge": null,
   "tahmin": null,
   "mumSecimi": null,
   "adim": null,
   "itki": null,
   "akis": {
    "sayi": 6,
    "sembolSayisi": 3,
    "aralik": "15m"
   },
   "aynaYeri": null,
   "akisKapsam": null,
   "kaynakIzleri": [
    "AT5HM347",
    "EPCXWBM7",
    "FKFSJ7D8",
    "MAVJMJWV",
    "SZDYJYT2"
   ],
   "oyuncuDurumu": "devam",
   "kosul": null,
   "sunucuAcar": false,
   "yeniSeferAcilis": null,
   "nasilCalisir": [
    "Piyasa: Binance'ten canlı spot BTC, ETH ve SOL.",
    "Bir pencere = kapanmış bir 15 dakikalık mum.",
    "Fark: alınan hacim eksi satılan hacim.",
    "Alınan = makası alıcı geçti; satılan = satıcı.",
    "Şerit farkı dakika dakika, 0'dan toplar.",
    "İtiş: fark, hacmin en az %10'u kadardır.",
    "Fiyat: kapanış eksi açılış, aralık birimiyle.",
    "Birim: son 100 mumdan Wilder ATR(14).",
    "0,3 birimin altında fiyat yataydır.",
    "UYUM: itiş ve fiyat aynı yöne gider.",
    "EMİLİM: itiş var, fiyat yatay kalır.",
    "AYRIŞMA: fiyat itişin tersine gider.",
    "DENGE: itiş yok, fiyat ne yaparsa yapsın.",
    "İtiş yokken fiyat gitse de okuma DENGE'dir.",
    "Kart, sen izlerken kendiliğinden açılır.",
    "Pencere başına bir kart, aynı anda tek kart.",
    "Çağrı: kayıt gelince 60 saniye.",
    "Bantlar seçimden önce, sayılar sonra açılır.",
    "Süresinde seçim yoksa: SEÇİLMEDİ, sayılmaz.",
    "5 dakikada borsa kaydı yoksa: VOID, puan yok.",
    "Süre bitince canlı veri yoksa: VOID.",
    "Bir tur 6 sayılan penceredir.",
    "Tembel seçim: turun en sık okuması.",
    "İsabetin onunkini geçerse turu kazanırsın.",
    "Emir yok, dolum yok, ücret yok: yalnız okursun.",
    "Bağlantı yoksa: ÇEVRİMDIŞI, kart açılmaz."
   ],
   "sonucCumleleri": {
    "isabet": "{{n}} pencerenin {{hits}} tanesini doğru okudun.",
    "tembel": "Her seferinde {{read}} seçmek {{lazy}} tutturdu.",
    "tembelGecti": "Tembel seçimi geçtin.",
    "tembelEsit": "Tembel seçimle eşitsin: turu kazanmadın.",
    "tembelAlti": "Tembel seçimin altındasın.",
    "dagilim": "Seçimin {{picked}}; piyasa {{market}} yaptı.",
    "turBitmedi": "Cümle {{round}} çağrıdan sonra gelir."
   },
   "sabitler": {
    "IV": {
     "deger": "15m",
     "kaynakIzi": "MAVJMJWV"
    },
    "WIN_MS": {
     "deger": 900000,
     "kaynakIzi": "MAVJMJWV"
    },
    "IV1": {
     "deger": "1m",
     "kaynakIzi": "EPCXWBM7"
    },
    "ATR_N": {
     "deger": 14,
     "kaynakIzi": "AT5HM347"
    },
    "ATR_LOOK": {
     "deger": 100,
     "kaynakIzi": "EPCXWBM7"
    },
    "D_FLAT": {
     "deger": 0.1,
     "kaynakIzi": "EPCXWBM7"
    },
    "P_FLAT": {
     "deger": 0.3,
     "kaynakIzi": "EPCXWBM7"
    },
    "CALL_S": {
     "deger": 60,
     "kaynakIzi": "EPCXWBM7"
    },
    "ROUND": {
     "deger": 6,
     "kaynakIzi": "EPCXWBM7"
    },
    "DUE_MS": {
     "deger": 10000,
     "kaynakIzi": "EPCXWBM7"
    },
    "TRY_MAX": {
     "deger": 10,
     "kaynakIzi": "EPCXWBM7"
    },
    "RETRY_MS": {
     "deger": 30000,
     "kaynakIzi": "EPCXWBM7"
    },
    "TRY_MS": {
     "deger": 300000,
     "kaynakIzi": "EPCXWBM7"
    },
    "SYMS": {
     "deger": "BTCUSDT,ETHUSDT,SOLUSDT",
     "kaynakIzi": "FKFSJ7D8"
    },
    "READS": {
     "deger": "H,A,D,B",
     "kaynakIzi": "EPCXWBM7"
    },
    "TEMBEL_SIRASI": {
     "deger": "H,A,D,B",
     "kaynakIzi": "EPCXWBM7"
    },
    "PIYASA_PENCERESI": {
     "deger": 672,
     "kaynakIzi": "EPCXWBM7"
    },
    "IDLE_BELL_MS": {
     "deger": 604800000,
     "kaynakIzi": "SZDYJYT2"
    },
    "IDLE_CLOSE_MS": {
     "deger": 1209600000,
     "kaynakIzi": "SZDYJYT2"
    }
   }
  }
 },
 "seferler": {
  "pencere": {
   "id": "vitrin-sefer",
   "dersId": "P18",
   "durum": "ACIK",
   "baslangicP1x": 0,
   "bakiyeP1x": 0,
   "hedefTur": 1,
   "bitenTur": 0,
   "acildi": "2026-11-06T20:00:00.000Z",
   "bitti": null,
   "karne": null,
   "araKarne": null,
   "siradakiTur": null,
   "p05Olcer": null,
   "p03Izleme": null,
   "p15Izleme": null,
   "p16Izleme": null,
   "p18Izleme": [
    {
     "sembol": "BTCUSDT",
     "atr": 177.3143478601722,
     "mumlar": [],
     "serit": [
      {
       "dakikaMs": 1762466700000,
       "birikimli": 17.15158
      },
      {
       "dakikaMs": 1762466760000,
       "birikimli": 19.86126
      },
      {
       "dakikaMs": 1762466820000,
       "birikimli": 23.59727
      },
      {
       "dakikaMs": 1762466880000,
       "birikimli": 26.50705
      },
      {
       "dakikaMs": 1762466940000,
       "birikimli": 28.72005
      },
      {
       "dakikaMs": 1762467000000,
       "birikimli": 27.51616
      },
      {
       "dakikaMs": 1762467060000,
       "birikimli": 28.19088
      },
      {
       "dakikaMs": 1762467120000,
       "birikimli": 28.71825
      },
      {
       "dakikaMs": 1762467180000,
       "birikimli": 29.12725
      },
      {
       "dakikaMs": 1762467240000,
       "birikimli": 29.19578
      },
      {
       "dakikaMs": 1762467300000,
       "birikimli": -0.39515999999999973
      },
      {
       "dakikaMs": 1762467360000,
       "birikimli": -16.34154
      },
      {
       "dakikaMs": 1762467420000,
       "birikimli": -15.827729999999999
      },
      {
       "dakikaMs": 1762467480000,
       "birikimli": -16.055799999999998
      },
      {
       "dakikaMs": 1762467540000,
       "birikimli": -16.72544
      },
      {
       "dakikaMs": 1762467600000,
       "birikimli": -16.88333
      },
      {
       "dakikaMs": 1762467660000,
       "birikimli": -15.46873
      },
      {
       "dakikaMs": 1762467720000,
       "birikimli": -14.02978
      },
      {
       "dakikaMs": 1762467780000,
       "birikimli": -15.137720000000002
      },
      {
       "dakikaMs": 1762467840000,
       "birikimli": -15.557320000000002
      },
      {
       "dakikaMs": 1762467900000,
       "birikimli": -17.647430000000004
      },
      {
       "dakikaMs": 1762467960000,
       "birikimli": -18.340080000000004
      },
      {
       "dakikaMs": 1762468020000,
       "birikimli": -17.479930000000003
      },
      {
       "dakikaMs": 1762468080000,
       "birikimli": -20.09259
      },
      {
       "dakikaMs": 1762468140000,
       "birikimli": -19.2192
      },
      {
       "dakikaMs": 1762468200000,
       "birikimli": -2.16783
      },
      {
       "dakikaMs": 1762468260000,
       "birikimli": -1.5415699999999997
      },
      {
       "dakikaMs": 1762468320000,
       "birikimli": 0.57294
      },
      {
       "dakikaMs": 1762468380000,
       "birikimli": 1.0534299999999996
      },
      {
       "dakikaMs": 1762468440000,
       "birikimli": 0.4185399999999997
      },
      {
       "dakikaMs": 1762468500000,
       "birikimli": 3.6812699999999996
      },
      {
       "dakikaMs": 1762468560000,
       "birikimli": 3.1102399999999997
      },
      {
       "dakikaMs": 1762468620000,
       "birikimli": 0.44845999999999986
      },
      {
       "dakikaMs": 1762468680000,
       "birikimli": -1.3666099999999997
      },
      {
       "dakikaMs": 1762468740000,
       "birikimli": -2.732589999999999
      },
      {
       "dakikaMs": 1762468800000,
       "birikimli": -0.5791799999999996
      },
      {
       "dakikaMs": 1762468860000,
       "birikimli": -6.94533
      },
      {
       "dakikaMs": 1762468920000,
       "birikimli": -6.69012
      },
      {
       "dakikaMs": 1762468980000,
       "birikimli": -7.99103
      },
      {
       "dakikaMs": 1762469040000,
       "birikimli": -10.7627
      },
      {
       "dakikaMs": 1762469100000,
       "birikimli": -1.2210499999999997
      },
      {
       "dakikaMs": 1762469160000,
       "birikimli": -0.08976999999999946
      },
      {
       "dakikaMs": 1762469220000,
       "birikimli": 1.3024800000000007
      },
      {
       "dakikaMs": 1762469280000,
       "birikimli": 2.0083800000000007
      },
      {
       "dakikaMs": 1762469340000,
       "birikimli": 0.5783800000000006
      },
      {
       "dakikaMs": 1762469400000,
       "birikimli": -3.982299999999999
      },
      {
       "dakikaMs": 1762469460000,
       "birikimli": -4.73124
      },
      {
       "dakikaMs": 1762469520000,
       "birikimli": -4.37679
      },
      {
       "dakikaMs": 1762469580000,
       "birikimli": -3.2762399999999996
      },
      {
       "dakikaMs": 1762469640000,
       "birikimli": -1.7531499999999995
      },
      {
       "dakikaMs": 1762469700000,
       "birikimli": -1.2702299999999995
      },
      {
       "dakikaMs": 1762469760000,
       "birikimli": 0.68754
      },
      {
       "dakikaMs": 1762469820000,
       "birikimli": 5.759500000000001
      },
      {
       "dakikaMs": 1762469880000,
       "birikimli": 2.4851300000000016
      },
      {
       "dakikaMs": 1762469940000,
       "birikimli": 2.6223500000000017
      },
      {
       "dakikaMs": 1762470000000,
       "birikimli": 0.4562800000000031
      },
      {
       "dakikaMs": 1762470060000,
       "birikimli": 10.824310000000002
      },
      {
       "dakikaMs": 1762470120000,
       "birikimli": 13.161780000000002
      },
      {
       "dakikaMs": 1762470180000,
       "birikimli": 0.5839599999999994
      },
      {
       "dakikaMs": 1762470240000,
       "birikimli": -13.904090000000002
      }
     ],
     "olusan": {
      "dakikaMs": 1762470300000,
      "birikimli": -26.91093
     },
     "hukumler": [],
     "pencere": {
      "W": 1762470000000,
      "dX": -0.0241921903157587,
      "pX": -0.6442231064689488,
      "alinan": 37.23001,
      "satilan": 39.07601999999999,
      "hacim": 76.30602999999999
     }
    },
    {
     "sembol": "ETHUSDT",
     "atr": 21.4,
     "mumlar": [],
     "serit": [
      {
       "dakikaMs": 1762469100000,
       "birikimli": 0
      },
      {
       "dakikaMs": 1762469160000,
       "birikimli": -40.2
      },
      {
       "dakikaMs": 1762469220000,
       "birikimli": -88.5
      },
      {
       "dakikaMs": 1762469280000,
       "birikimli": -120.4
      },
      {
       "dakikaMs": 1762469340000,
       "birikimli": -95.1
      },
      {
       "dakikaMs": 1762469400000,
       "birikimli": -130.7
      },
      {
       "dakikaMs": 1762469460000,
       "birikimli": -160.2
      },
      {
       "dakikaMs": 1762469520000,
       "birikimli": -149.9
      },
      {
       "dakikaMs": 1762469580000,
       "birikimli": -170.0
      },
      {
       "dakikaMs": 1762469640000,
       "birikimli": -188.3
      },
      {
       "dakikaMs": 1762469700000,
       "birikimli": -201.4
      },
      {
       "dakikaMs": 1762469760000,
       "birikimli": -199.0
      },
      {
       "dakikaMs": 1762469820000,
       "birikimli": -215.6
      },
      {
       "dakikaMs": 1762469880000,
       "birikimli": -230.1
      },
      {
       "dakikaMs": 1762469940000,
       "birikimli": -228.4
      }
     ],
     "olusan": null,
     "hukumler": [],
     "pencere": {
      "W": 1762470000000,
      "dX": 0.14360219601317267,
      "pX": -0.14859813084111387,
      "alinan": 538.7813,
      "satilan": 403.4717,
      "hacim": 942.2529999999999
     }
    },
    {
     "sembol": "SOLUSDT",
     "atr": 1.92,
     "mumlar": [],
     "serit": [
      {
       "dakikaMs": 1762469100000,
       "birikimli": 0
      },
      {
       "dakikaMs": 1762469160000,
       "birikimli": 210.0
      },
      {
       "dakikaMs": 1762469220000,
       "birikimli": 180.5
      },
      {
       "dakikaMs": 1762469280000,
       "birikimli": null
      },
      {
       "dakikaMs": 1762469340000,
       "birikimli": null
      },
      {
       "dakikaMs": 1762469400000,
       "birikimli": 320.4
      },
      {
       "dakikaMs": 1762469460000,
       "birikimli": 410.2
      },
      {
       "dakikaMs": 1762469520000,
       "birikimli": 380.0
      },
      {
       "dakikaMs": 1762469580000,
       "birikimli": 455.1
      },
      {
       "dakikaMs": 1762469640000,
       "birikimli": 490.7
      },
      {
       "dakikaMs": 1762469700000,
       "birikimli": 520.3
      },
      {
       "dakikaMs": 1762469760000,
       "birikimli": 515.8
      },
      {
       "dakikaMs": 1762469820000,
       "birikimli": 560.4
      },
      {
       "dakikaMs": 1762469880000,
       "birikimli": 590.2
      },
      {
       "dakikaMs": 1762469940000,
       "birikimli": 610.0
      }
     ],
     "olusan": null,
     "hukumler": [],
     "pencere": {
      "W": 1762470000000,
      "dX": -0.032685508953844374,
      "pX": -0.16145833333332713,
      "alinan": 19650.443000000003,
      "satilan": 20978.418,
      "hacim": 40628.861000000004
     }
    }
   ],
   "turlar": [
    {
     "id": "vitrin-tur-1",
     "sira": 1,
     "kalip": "akis",
     "durum": "ACIK",
     "sembol": "BTCUSDT",
     "aralik": "-",
     "acilisMumMs": null,
     "kapanisMumMs": null,
     "karar": {},
     "sonuc": null,
     "netP1x": null,
     "ucretP1x": 0,
     "oyuncuKarari": true,
     "kararAni": null,
     "kapatan": null,
     "sinyalId": null,
     "olusturuldu": "2026-11-06T20:00:00.000Z",
     "kapandi": null,
     "dolumlar": [],
     "gorunurDurum": {
      "etkinKart": {
       "sym": "BTCUSDT",
       "W": 1762470000000,
       "durum": "PENCERE",
       "sonKararMs": null,
       "bant": null,
       "seri": [],
       "deneme": null
      },
      "son": {
       "W": 1762468200000,
       "sym": "BTCUSDT",
       "secim": "H",
       "ol": {
        "dX": 0.142,
        "pX": 0.12,
        "alinan": 412.8,
        "satilan": 310.1,
        "atr": 412.75,
        "okuma": "A"
       },
       "isabet": false
      },
      "kartlar": [
       {
        "W": 1762465500000,
        "sym": "ETHUSDT",
        "durum": "KILITLI",
        "okuma": "D",
        "secim": "D",
        "isabet": true,
        "voidNeden": null
       },
       {
        "W": 1762466400000,
        "sym": "BTCUSDT",
        "durum": "SECILMEDI",
        "okuma": null,
        "secim": null,
        "isabet": null,
        "voidNeden": null
       },
       {
        "W": 1762467300000,
        "sym": "SOLUSDT",
        "durum": "VOID",
        "okuma": null,
        "secim": null,
        "isabet": null,
        "voidNeden": "nodata"
       },
       {
        "W": 1762468200000,
        "sym": "BTCUSDT",
        "durum": "KILITLI",
        "okuma": "A",
        "secim": "H",
        "isabet": false,
        "voidNeden": null
       },
       {
        "W": 1762470000000,
        "sym": "BTCUSDT",
        "durum": "PENCERE",
        "okuma": null,
        "secim": null,
        "isabet": null,
        "voidNeden": null
       }
      ],
      "turYeri": null
     }
    }
   ]
  },
  "kayit": {
   "id": "vitrin-sefer",
   "dersId": "P18",
   "durum": "ACIK",
   "baslangicP1x": 0,
   "bakiyeP1x": 0,
   "hedefTur": 1,
   "bitenTur": 0,
   "acildi": "2026-11-06T20:00:00.000Z",
   "bitti": null,
   "karne": null,
   "araKarne": null,
   "siradakiTur": null,
   "p05Olcer": null,
   "p03Izleme": null,
   "p15Izleme": null,
   "p16Izleme": null,
   "p18Izleme": [
    {
     "sembol": "BTCUSDT",
     "atr": 177.3143478601722,
     "mumlar": [],
     "serit": [
      {
       "dakikaMs": 1762466700000,
       "birikimli": 17.15158
      },
      {
       "dakikaMs": 1762466760000,
       "birikimli": 19.86126
      },
      {
       "dakikaMs": 1762466820000,
       "birikimli": 23.59727
      },
      {
       "dakikaMs": 1762466880000,
       "birikimli": 26.50705
      },
      {
       "dakikaMs": 1762466940000,
       "birikimli": 28.72005
      },
      {
       "dakikaMs": 1762467000000,
       "birikimli": 27.51616
      },
      {
       "dakikaMs": 1762467060000,
       "birikimli": 28.19088
      },
      {
       "dakikaMs": 1762467120000,
       "birikimli": 28.71825
      },
      {
       "dakikaMs": 1762467180000,
       "birikimli": 29.12725
      },
      {
       "dakikaMs": 1762467240000,
       "birikimli": 29.19578
      },
      {
       "dakikaMs": 1762467300000,
       "birikimli": -0.39515999999999973
      },
      {
       "dakikaMs": 1762467360000,
       "birikimli": -16.34154
      },
      {
       "dakikaMs": 1762467420000,
       "birikimli": -15.827729999999999
      },
      {
       "dakikaMs": 1762467480000,
       "birikimli": -16.055799999999998
      },
      {
       "dakikaMs": 1762467540000,
       "birikimli": -16.72544
      },
      {
       "dakikaMs": 1762467600000,
       "birikimli": -16.88333
      },
      {
       "dakikaMs": 1762467660000,
       "birikimli": -15.46873
      },
      {
       "dakikaMs": 1762467720000,
       "birikimli": -14.02978
      },
      {
       "dakikaMs": 1762467780000,
       "birikimli": -15.137720000000002
      },
      {
       "dakikaMs": 1762467840000,
       "birikimli": -15.557320000000002
      },
      {
       "dakikaMs": 1762467900000,
       "birikimli": -17.647430000000004
      },
      {
       "dakikaMs": 1762467960000,
       "birikimli": -18.340080000000004
      },
      {
       "dakikaMs": 1762468020000,
       "birikimli": -17.479930000000003
      },
      {
       "dakikaMs": 1762468080000,
       "birikimli": -20.09259
      },
      {
       "dakikaMs": 1762468140000,
       "birikimli": -19.2192
      },
      {
       "dakikaMs": 1762468200000,
       "birikimli": -2.16783
      },
      {
       "dakikaMs": 1762468260000,
       "birikimli": -1.5415699999999997
      },
      {
       "dakikaMs": 1762468320000,
       "birikimli": 0.57294
      },
      {
       "dakikaMs": 1762468380000,
       "birikimli": 1.0534299999999996
      },
      {
       "dakikaMs": 1762468440000,
       "birikimli": 0.4185399999999997
      },
      {
       "dakikaMs": 1762468500000,
       "birikimli": 3.6812699999999996
      },
      {
       "dakikaMs": 1762468560000,
       "birikimli": 3.1102399999999997
      },
      {
       "dakikaMs": 1762468620000,
       "birikimli": 0.44845999999999986
      },
      {
       "dakikaMs": 1762468680000,
       "birikimli": -1.3666099999999997
      },
      {
       "dakikaMs": 1762468740000,
       "birikimli": -2.732589999999999
      },
      {
       "dakikaMs": 1762468800000,
       "birikimli": -0.5791799999999996
      },
      {
       "dakikaMs": 1762468860000,
       "birikimli": -6.94533
      },
      {
       "dakikaMs": 1762468920000,
       "birikimli": -6.69012
      },
      {
       "dakikaMs": 1762468980000,
       "birikimli": -7.99103
      },
      {
       "dakikaMs": 1762469040000,
       "birikimli": -10.7627
      },
      {
       "dakikaMs": 1762469100000,
       "birikimli": -1.2210499999999997
      },
      {
       "dakikaMs": 1762469160000,
       "birikimli": -0.08976999999999946
      },
      {
       "dakikaMs": 1762469220000,
       "birikimli": 1.3024800000000007
      },
      {
       "dakikaMs": 1762469280000,
       "birikimli": 2.0083800000000007
      },
      {
       "dakikaMs": 1762469340000,
       "birikimli": 0.5783800000000006
      },
      {
       "dakikaMs": 1762469400000,
       "birikimli": -3.982299999999999
      },
      {
       "dakikaMs": 1762469460000,
       "birikimli": -4.73124
      },
      {
       "dakikaMs": 1762469520000,
       "birikimli": -4.37679
      },
      {
       "dakikaMs": 1762469580000,
       "birikimli": -3.2762399999999996
      },
      {
       "dakikaMs": 1762469640000,
       "birikimli": -1.7531499999999995
      },
      {
       "dakikaMs": 1762469700000,
       "birikimli": -1.2702299999999995
      },
      {
       "dakikaMs": 1762469760000,
       "birikimli": 0.68754
      },
      {
       "dakikaMs": 1762469820000,
       "birikimli": 5.759500000000001
      },
      {
       "dakikaMs": 1762469880000,
       "birikimli": 2.4851300000000016
      },
      {
       "dakikaMs": 1762469940000,
       "birikimli": 2.6223500000000017
      },
      {
       "dakikaMs": 1762470000000,
       "birikimli": 0.4562800000000031
      },
      {
       "dakikaMs": 1762470060000,
       "birikimli": 10.824310000000002
      },
      {
       "dakikaMs": 1762470120000,
       "birikimli": 13.161780000000002
      },
      {
       "dakikaMs": 1762470180000,
       "birikimli": 0.5839599999999994
      },
      {
       "dakikaMs": 1762470240000,
       "birikimli": -13.904090000000002
      }
     ],
     "olusan": {
      "dakikaMs": 1762470300000,
      "birikimli": -26.91093
     },
     "hukumler": [],
     "pencere": {
      "W": 1762470000000,
      "dX": -0.0241921903157587,
      "pX": -0.6442231064689488,
      "alinan": 37.23001,
      "satilan": 39.07601999999999,
      "hacim": 76.30602999999999
     }
    },
    {
     "sembol": "ETHUSDT",
     "atr": 21.4,
     "mumlar": [],
     "serit": [
      {
       "dakikaMs": 1762469100000,
       "birikimli": 0
      },
      {
       "dakikaMs": 1762469160000,
       "birikimli": -40.2
      },
      {
       "dakikaMs": 1762469220000,
       "birikimli": -88.5
      },
      {
       "dakikaMs": 1762469280000,
       "birikimli": -120.4
      },
      {
       "dakikaMs": 1762469340000,
       "birikimli": -95.1
      },
      {
       "dakikaMs": 1762469400000,
       "birikimli": -130.7
      },
      {
       "dakikaMs": 1762469460000,
       "birikimli": -160.2
      },
      {
       "dakikaMs": 1762469520000,
       "birikimli": -149.9
      },
      {
       "dakikaMs": 1762469580000,
       "birikimli": -170.0
      },
      {
       "dakikaMs": 1762469640000,
       "birikimli": -188.3
      },
      {
       "dakikaMs": 1762469700000,
       "birikimli": -201.4
      },
      {
       "dakikaMs": 1762469760000,
       "birikimli": -199.0
      },
      {
       "dakikaMs": 1762469820000,
       "birikimli": -215.6
      },
      {
       "dakikaMs": 1762469880000,
       "birikimli": -230.1
      },
      {
       "dakikaMs": 1762469940000,
       "birikimli": -228.4
      }
     ],
     "olusan": null,
     "hukumler": [],
     "pencere": {
      "W": 1762470000000,
      "dX": 0.14360219601317267,
      "pX": -0.14859813084111387,
      "alinan": 538.7813,
      "satilan": 403.4717,
      "hacim": 942.2529999999999
     }
    },
    {
     "sembol": "SOLUSDT",
     "atr": 1.92,
     "mumlar": [],
     "serit": [
      {
       "dakikaMs": 1762469100000,
       "birikimli": 0
      },
      {
       "dakikaMs": 1762469160000,
       "birikimli": 210.0
      },
      {
       "dakikaMs": 1762469220000,
       "birikimli": 180.5
      },
      {
       "dakikaMs": 1762469280000,
       "birikimli": null
      },
      {
       "dakikaMs": 1762469340000,
       "birikimli": null
      },
      {
       "dakikaMs": 1762469400000,
       "birikimli": 320.4
      },
      {
       "dakikaMs": 1762469460000,
       "birikimli": 410.2
      },
      {
       "dakikaMs": 1762469520000,
       "birikimli": 380.0
      },
      {
       "dakikaMs": 1762469580000,
       "birikimli": 455.1
      },
      {
       "dakikaMs": 1762469640000,
       "birikimli": 490.7
      },
      {
       "dakikaMs": 1762469700000,
       "birikimli": 520.3
      },
      {
       "dakikaMs": 1762469760000,
       "birikimli": 515.8
      },
      {
       "dakikaMs": 1762469820000,
       "birikimli": 560.4
      },
      {
       "dakikaMs": 1762469880000,
       "birikimli": 590.2
      },
      {
       "dakikaMs": 1762469940000,
       "birikimli": 610.0
      }
     ],
     "olusan": null,
     "hukumler": [],
     "pencere": {
      "W": 1762470000000,
      "dX": -0.032685508953844374,
      "pX": -0.16145833333332713,
      "alinan": 19650.443000000003,
      "satilan": 20978.418,
      "hacim": 40628.861000000004
     }
    }
   ],
   "turlar": [
    {
     "id": "vitrin-tur-1",
     "sira": 1,
     "kalip": "akis",
     "durum": "ACIK",
     "sembol": "BTCUSDT",
     "aralik": "-",
     "acilisMumMs": null,
     "kapanisMumMs": null,
     "karar": {},
     "sonuc": null,
     "netP1x": null,
     "ucretP1x": 0,
     "oyuncuKarari": true,
     "kararAni": null,
     "kapatan": null,
     "sinyalId": null,
     "olusturuldu": "2026-11-06T20:00:00.000Z",
     "kapandi": null,
     "dolumlar": [],
     "gorunurDurum": {
      "etkinKart": {
       "sym": "SOLUSDT",
       "W": 1762469100000,
       "durum": "KAYIT",
       "sonKararMs": null,
       "bant": null,
       "seri": [
        {
         "dakikaMs": 1762469100000,
         "birikimli": 0
        },
        {
         "dakikaMs": 1762469160000,
         "birikimli": 210.0
        },
        {
         "dakikaMs": 1762469220000,
         "birikimli": 180.5
        },
        {
         "dakikaMs": 1762469280000,
         "birikimli": null
        },
        {
         "dakikaMs": 1762469340000,
         "birikimli": null
        },
        {
         "dakikaMs": 1762469400000,
         "birikimli": 320.4
        },
        {
         "dakikaMs": 1762469460000,
         "birikimli": 410.2
        },
        {
         "dakikaMs": 1762469520000,
         "birikimli": 380.0
        },
        {
         "dakikaMs": 1762469580000,
         "birikimli": 455.1
        },
        {
         "dakikaMs": 1762469640000,
         "birikimli": 490.7
        },
        {
         "dakikaMs": 1762469700000,
         "birikimli": 520.3
        },
        {
         "dakikaMs": 1762469760000,
         "birikimli": 515.8
        },
        {
         "dakikaMs": 1762469820000,
         "birikimli": 560.4
        },
        {
         "dakikaMs": 1762469880000,
         "birikimli": 590.2
        },
        {
         "dakikaMs": 1762469940000,
         "birikimli": 610.0
        }
       ],
       "deneme": {
        "n": 3,
        "tavan": 10
       }
      },
      "son": {
       "W": 1762468200000,
       "sym": "BTCUSDT",
       "secim": "H",
       "ol": {
        "dX": 0.142,
        "pX": 0.12,
        "alinan": 412.8,
        "satilan": 310.1,
        "atr": 412.75,
        "okuma": "A"
       },
       "isabet": false
      },
      "kartlar": [
       {
        "W": 1762465500000,
        "sym": "ETHUSDT",
        "durum": "KILITLI",
        "okuma": "D",
        "secim": "D",
        "isabet": true,
        "voidNeden": null
       },
       {
        "W": 1762466400000,
        "sym": "BTCUSDT",
        "durum": "SECILMEDI",
        "okuma": null,
        "secim": null,
        "isabet": null,
        "voidNeden": null
       },
       {
        "W": 1762467300000,
        "sym": "SOLUSDT",
        "durum": "VOID",
        "okuma": null,
        "secim": null,
        "isabet": null,
        "voidNeden": "nodata"
       },
       {
        "W": 1762468200000,
        "sym": "BTCUSDT",
        "durum": "KILITLI",
        "okuma": "A",
        "secim": "H",
        "isabet": false,
        "voidNeden": null
       },
       {
        "W": 1762469100000,
        "sym": "SOLUSDT",
        "durum": "KAYIT",
        "okuma": null,
        "secim": null,
        "isabet": null,
        "voidNeden": null
       }
      ],
      "turYeri": null
     }
    }
   ]
  },
  "cagri": {
   "id": "vitrin-sefer",
   "dersId": "P18",
   "durum": "ACIK",
   "baslangicP1x": 0,
   "bakiyeP1x": 0,
   "hedefTur": 1,
   "bitenTur": 0,
   "acildi": "2026-11-06T20:00:00.000Z",
   "bitti": null,
   "karne": null,
   "araKarne": null,
   "siradakiTur": null,
   "p05Olcer": null,
   "p03Izleme": null,
   "p15Izleme": null,
   "p16Izleme": null,
   "p18Izleme": [
    {
     "sembol": "BTCUSDT",
     "atr": 177.3143478601722,
     "mumlar": [],
     "serit": [
      {
       "dakikaMs": 1762466700000,
       "birikimli": 17.15158
      },
      {
       "dakikaMs": 1762466760000,
       "birikimli": 19.86126
      },
      {
       "dakikaMs": 1762466820000,
       "birikimli": 23.59727
      },
      {
       "dakikaMs": 1762466880000,
       "birikimli": 26.50705
      },
      {
       "dakikaMs": 1762466940000,
       "birikimli": 28.72005
      },
      {
       "dakikaMs": 1762467000000,
       "birikimli": 27.51616
      },
      {
       "dakikaMs": 1762467060000,
       "birikimli": 28.19088
      },
      {
       "dakikaMs": 1762467120000,
       "birikimli": 28.71825
      },
      {
       "dakikaMs": 1762467180000,
       "birikimli": 29.12725
      },
      {
       "dakikaMs": 1762467240000,
       "birikimli": 29.19578
      },
      {
       "dakikaMs": 1762467300000,
       "birikimli": -0.39515999999999973
      },
      {
       "dakikaMs": 1762467360000,
       "birikimli": -16.34154
      },
      {
       "dakikaMs": 1762467420000,
       "birikimli": -15.827729999999999
      },
      {
       "dakikaMs": 1762467480000,
       "birikimli": -16.055799999999998
      },
      {
       "dakikaMs": 1762467540000,
       "birikimli": -16.72544
      },
      {
       "dakikaMs": 1762467600000,
       "birikimli": -16.88333
      },
      {
       "dakikaMs": 1762467660000,
       "birikimli": -15.46873
      },
      {
       "dakikaMs": 1762467720000,
       "birikimli": -14.02978
      },
      {
       "dakikaMs": 1762467780000,
       "birikimli": -15.137720000000002
      },
      {
       "dakikaMs": 1762467840000,
       "birikimli": -15.557320000000002
      },
      {
       "dakikaMs": 1762467900000,
       "birikimli": -17.647430000000004
      },
      {
       "dakikaMs": 1762467960000,
       "birikimli": -18.340080000000004
      },
      {
       "dakikaMs": 1762468020000,
       "birikimli": -17.479930000000003
      },
      {
       "dakikaMs": 1762468080000,
       "birikimli": -20.09259
      },
      {
       "dakikaMs": 1762468140000,
       "birikimli": -19.2192
      },
      {
       "dakikaMs": 1762468200000,
       "birikimli": -2.16783
      },
      {
       "dakikaMs": 1762468260000,
       "birikimli": -1.5415699999999997
      },
      {
       "dakikaMs": 1762468320000,
       "birikimli": 0.57294
      },
      {
       "dakikaMs": 1762468380000,
       "birikimli": 1.0534299999999996
      },
      {
       "dakikaMs": 1762468440000,
       "birikimli": 0.4185399999999997
      },
      {
       "dakikaMs": 1762468500000,
       "birikimli": 3.6812699999999996
      },
      {
       "dakikaMs": 1762468560000,
       "birikimli": 3.1102399999999997
      },
      {
       "dakikaMs": 1762468620000,
       "birikimli": 0.44845999999999986
      },
      {
       "dakikaMs": 1762468680000,
       "birikimli": -1.3666099999999997
      },
      {
       "dakikaMs": 1762468740000,
       "birikimli": -2.732589999999999
      },
      {
       "dakikaMs": 1762468800000,
       "birikimli": -0.5791799999999996
      },
      {
       "dakikaMs": 1762468860000,
       "birikimli": -6.94533
      },
      {
       "dakikaMs": 1762468920000,
       "birikimli": -6.69012
      },
      {
       "dakikaMs": 1762468980000,
       "birikimli": -7.99103
      },
      {
       "dakikaMs": 1762469040000,
       "birikimli": -10.7627
      },
      {
       "dakikaMs": 1762469100000,
       "birikimli": -1.2210499999999997
      },
      {
       "dakikaMs": 1762469160000,
       "birikimli": -0.08976999999999946
      },
      {
       "dakikaMs": 1762469220000,
       "birikimli": 1.3024800000000007
      },
      {
       "dakikaMs": 1762469280000,
       "birikimli": 2.0083800000000007
      },
      {
       "dakikaMs": 1762469340000,
       "birikimli": 0.5783800000000006
      },
      {
       "dakikaMs": 1762469400000,
       "birikimli": -3.982299999999999
      },
      {
       "dakikaMs": 1762469460000,
       "birikimli": -4.73124
      },
      {
       "dakikaMs": 1762469520000,
       "birikimli": -4.37679
      },
      {
       "dakikaMs": 1762469580000,
       "birikimli": -3.2762399999999996
      },
      {
       "dakikaMs": 1762469640000,
       "birikimli": -1.7531499999999995
      },
      {
       "dakikaMs": 1762469700000,
       "birikimli": -1.2702299999999995
      },
      {
       "dakikaMs": 1762469760000,
       "birikimli": 0.68754
      },
      {
       "dakikaMs": 1762469820000,
       "birikimli": 5.759500000000001
      },
      {
       "dakikaMs": 1762469880000,
       "birikimli": 2.4851300000000016
      },
      {
       "dakikaMs": 1762469940000,
       "birikimli": 2.6223500000000017
      },
      {
       "dakikaMs": 1762470000000,
       "birikimli": 0.4562800000000031
      },
      {
       "dakikaMs": 1762470060000,
       "birikimli": 10.824310000000002
      },
      {
       "dakikaMs": 1762470120000,
       "birikimli": 13.161780000000002
      },
      {
       "dakikaMs": 1762470180000,
       "birikimli": 0.5839599999999994
      },
      {
       "dakikaMs": 1762470240000,
       "birikimli": -13.904090000000002
      }
     ],
     "olusan": {
      "dakikaMs": 1762470300000,
      "birikimli": -26.91093
     },
     "hukumler": [],
     "pencere": {
      "W": 1762470000000,
      "dX": -0.0241921903157587,
      "pX": -0.6442231064689488,
      "alinan": 37.23001,
      "satilan": 39.07601999999999,
      "hacim": 76.30602999999999
     }
    },
    {
     "sembol": "ETHUSDT",
     "atr": 21.4,
     "mumlar": [],
     "serit": [
      {
       "dakikaMs": 1762469100000,
       "birikimli": 0
      },
      {
       "dakikaMs": 1762469160000,
       "birikimli": -40.2
      },
      {
       "dakikaMs": 1762469220000,
       "birikimli": -88.5
      },
      {
       "dakikaMs": 1762469280000,
       "birikimli": -120.4
      },
      {
       "dakikaMs": 1762469340000,
       "birikimli": -95.1
      },
      {
       "dakikaMs": 1762469400000,
       "birikimli": -130.7
      },
      {
       "dakikaMs": 1762469460000,
       "birikimli": -160.2
      },
      {
       "dakikaMs": 1762469520000,
       "birikimli": -149.9
      },
      {
       "dakikaMs": 1762469580000,
       "birikimli": -170.0
      },
      {
       "dakikaMs": 1762469640000,
       "birikimli": -188.3
      },
      {
       "dakikaMs": 1762469700000,
       "birikimli": -201.4
      },
      {
       "dakikaMs": 1762469760000,
       "birikimli": -199.0
      },
      {
       "dakikaMs": 1762469820000,
       "birikimli": -215.6
      },
      {
       "dakikaMs": 1762469880000,
       "birikimli": -230.1
      },
      {
       "dakikaMs": 1762469940000,
       "birikimli": -228.4
      }
     ],
     "olusan": null,
     "hukumler": [],
     "pencere": {
      "W": 1762470000000,
      "dX": 0.14360219601317267,
      "pX": -0.14859813084111387,
      "alinan": 538.7813,
      "satilan": 403.4717,
      "hacim": 942.2529999999999
     }
    },
    {
     "sembol": "SOLUSDT",
     "atr": 1.92,
     "mumlar": [],
     "serit": [
      {
       "dakikaMs": 1762469100000,
       "birikimli": 0
      },
      {
       "dakikaMs": 1762469160000,
       "birikimli": 210.0
      },
      {
       "dakikaMs": 1762469220000,
       "birikimli": 180.5
      },
      {
       "dakikaMs": 1762469280000,
       "birikimli": null
      },
      {
       "dakikaMs": 1762469340000,
       "birikimli": null
      },
      {
       "dakikaMs": 1762469400000,
       "birikimli": 320.4
      },
      {
       "dakikaMs": 1762469460000,
       "birikimli": 410.2
      },
      {
       "dakikaMs": 1762469520000,
       "birikimli": 380.0
      },
      {
       "dakikaMs": 1762469580000,
       "birikimli": 455.1
      },
      {
       "dakikaMs": 1762469640000,
       "birikimli": 490.7
      },
      {
       "dakikaMs": 1762469700000,
       "birikimli": 520.3
      },
      {
       "dakikaMs": 1762469760000,
       "birikimli": 515.8
      },
      {
       "dakikaMs": 1762469820000,
       "birikimli": 560.4
      },
      {
       "dakikaMs": 1762469880000,
       "birikimli": 590.2
      },
      {
       "dakikaMs": 1762469940000,
       "birikimli": 610.0
      }
     ],
     "olusan": null,
     "hukumler": [],
     "pencere": {
      "W": 1762470000000,
      "dX": -0.032685508953844374,
      "pX": -0.16145833333332713,
      "alinan": 19650.443000000003,
      "satilan": 20978.418,
      "hacim": 40628.861000000004
     }
    }
   ],
   "turlar": [
    {
     "id": "vitrin-tur-1",
     "sira": 1,
     "kalip": "akis",
     "durum": "ACIK",
     "sembol": "BTCUSDT",
     "aralik": "-",
     "acilisMumMs": null,
     "kapanisMumMs": null,
     "karar": {},
     "sonuc": null,
     "netP1x": null,
     "ucretP1x": 0,
     "oyuncuKarari": true,
     "kararAni": null,
     "kapatan": null,
     "sinyalId": null,
     "olusturuldu": "2026-11-06T20:00:00.000Z",
     "kapandi": null,
     "dolumlar": [],
     "gorunurDurum": {
      "etkinKart": {
       "sym": "BTCUSDT",
       "W": 1762469100000,
       "durum": "CAGRI",
       "sonKararMs": 1762470015000,
       "bant": {
        "fiyatAlt": 98050.4,
        "fiyatUst": 98297.9,
        "farkAlt": -61.3,
        "farkUst": 61.3
       },
       "seri": [
        {
         "dakikaMs": 1762469100000,
         "birikimli": 0
        },
        {
         "dakikaMs": 1762469160000,
         "birikimli": 12.4
        },
        {
         "dakikaMs": 1762469220000,
         "birikimli": 30.1
        },
        {
         "dakikaMs": 1762469280000,
         "birikimli": 41.8
        },
        {
         "dakikaMs": 1762469340000,
         "birikimli": 38.2
        },
        {
         "dakikaMs": 1762469400000,
         "birikimli": 55.0
        },
        {
         "dakikaMs": 1762469460000,
         "birikimli": 71.3
        },
        {
         "dakikaMs": 1762469520000,
         "birikimli": 69.9
        },
        {
         "dakikaMs": 1762469580000,
         "birikimli": 84.6
        },
        {
         "dakikaMs": 1762469640000,
         "birikimli": 97.2
        },
        {
         "dakikaMs": 1762469700000,
         "birikimli": 104.5
        },
        {
         "dakikaMs": 1762469760000,
         "birikimli": 118.0
        },
        {
         "dakikaMs": 1762469820000,
         "birikimli": 126.7
        },
        {
         "dakikaMs": 1762469880000,
         "birikimli": 131.2
        },
        {
         "dakikaMs": 1762469940000,
         "birikimli": 140.9
        }
       ],
       "deneme": null
      },
      "son": {
       "W": 1762468200000,
       "sym": "BTCUSDT",
       "secim": "H",
       "ol": {
        "dX": 0.142,
        "pX": 0.12,
        "alinan": 412.8,
        "satilan": 310.1,
        "atr": 412.75,
        "okuma": "A"
       },
       "isabet": false
      },
      "kartlar": [
       {
        "W": 1762465500000,
        "sym": "ETHUSDT",
        "durum": "KILITLI",
        "okuma": "D",
        "secim": "D",
        "isabet": true,
        "voidNeden": null
       },
       {
        "W": 1762466400000,
        "sym": "BTCUSDT",
        "durum": "SECILMEDI",
        "okuma": null,
        "secim": null,
        "isabet": null,
        "voidNeden": null
       },
       {
        "W": 1762467300000,
        "sym": "SOLUSDT",
        "durum": "VOID",
        "okuma": null,
        "secim": null,
        "isabet": null,
        "voidNeden": "nodata"
       },
       {
        "W": 1762468200000,
        "sym": "BTCUSDT",
        "durum": "KILITLI",
        "okuma": "A",
        "secim": "H",
        "isabet": false,
        "voidNeden": null
       },
       {
        "W": 1762469100000,
        "sym": "BTCUSDT",
        "durum": "CAGRI",
        "okuma": null,
        "secim": null,
        "isabet": null,
        "voidNeden": null
       }
      ],
      "turYeri": null
     }
    }
   ]
  },
  "kilitli": {
   "id": "vitrin-sefer",
   "dersId": "P18",
   "durum": "ACIK",
   "baslangicP1x": 0,
   "bakiyeP1x": 0,
   "hedefTur": 1,
   "bitenTur": 0,
   "acildi": "2026-11-06T20:00:00.000Z",
   "bitti": null,
   "karne": null,
   "araKarne": null,
   "siradakiTur": null,
   "p05Olcer": null,
   "p03Izleme": null,
   "p15Izleme": null,
   "p16Izleme": null,
   "p18Izleme": [
    {
     "sembol": "BTCUSDT",
     "atr": 177.3143478601722,
     "mumlar": [],
     "serit": [
      {
       "dakikaMs": 1762466700000,
       "birikimli": 17.15158
      },
      {
       "dakikaMs": 1762466760000,
       "birikimli": 19.86126
      },
      {
       "dakikaMs": 1762466820000,
       "birikimli": 23.59727
      },
      {
       "dakikaMs": 1762466880000,
       "birikimli": 26.50705
      },
      {
       "dakikaMs": 1762466940000,
       "birikimli": 28.72005
      },
      {
       "dakikaMs": 1762467000000,
       "birikimli": 27.51616
      },
      {
       "dakikaMs": 1762467060000,
       "birikimli": 28.19088
      },
      {
       "dakikaMs": 1762467120000,
       "birikimli": 28.71825
      },
      {
       "dakikaMs": 1762467180000,
       "birikimli": 29.12725
      },
      {
       "dakikaMs": 1762467240000,
       "birikimli": 29.19578
      },
      {
       "dakikaMs": 1762467300000,
       "birikimli": -0.39515999999999973
      },
      {
       "dakikaMs": 1762467360000,
       "birikimli": -16.34154
      },
      {
       "dakikaMs": 1762467420000,
       "birikimli": -15.827729999999999
      },
      {
       "dakikaMs": 1762467480000,
       "birikimli": -16.055799999999998
      },
      {
       "dakikaMs": 1762467540000,
       "birikimli": -16.72544
      },
      {
       "dakikaMs": 1762467600000,
       "birikimli": -16.88333
      },
      {
       "dakikaMs": 1762467660000,
       "birikimli": -15.46873
      },
      {
       "dakikaMs": 1762467720000,
       "birikimli": -14.02978
      },
      {
       "dakikaMs": 1762467780000,
       "birikimli": -15.137720000000002
      },
      {
       "dakikaMs": 1762467840000,
       "birikimli": -15.557320000000002
      },
      {
       "dakikaMs": 1762467900000,
       "birikimli": -17.647430000000004
      },
      {
       "dakikaMs": 1762467960000,
       "birikimli": -18.340080000000004
      },
      {
       "dakikaMs": 1762468020000,
       "birikimli": -17.479930000000003
      },
      {
       "dakikaMs": 1762468080000,
       "birikimli": -20.09259
      },
      {
       "dakikaMs": 1762468140000,
       "birikimli": -19.2192
      },
      {
       "dakikaMs": 1762468200000,
       "birikimli": -2.16783
      },
      {
       "dakikaMs": 1762468260000,
       "birikimli": -1.5415699999999997
      },
      {
       "dakikaMs": 1762468320000,
       "birikimli": 0.57294
      },
      {
       "dakikaMs": 1762468380000,
       "birikimli": 1.0534299999999996
      },
      {
       "dakikaMs": 1762468440000,
       "birikimli": 0.4185399999999997
      },
      {
       "dakikaMs": 1762468500000,
       "birikimli": 3.6812699999999996
      },
      {
       "dakikaMs": 1762468560000,
       "birikimli": 3.1102399999999997
      },
      {
       "dakikaMs": 1762468620000,
       "birikimli": 0.44845999999999986
      },
      {
       "dakikaMs": 1762468680000,
       "birikimli": -1.3666099999999997
      },
      {
       "dakikaMs": 1762468740000,
       "birikimli": -2.732589999999999
      },
      {
       "dakikaMs": 1762468800000,
       "birikimli": -0.5791799999999996
      },
      {
       "dakikaMs": 1762468860000,
       "birikimli": -6.94533
      },
      {
       "dakikaMs": 1762468920000,
       "birikimli": -6.69012
      },
      {
       "dakikaMs": 1762468980000,
       "birikimli": -7.99103
      },
      {
       "dakikaMs": 1762469040000,
       "birikimli": -10.7627
      },
      {
       "dakikaMs": 1762469100000,
       "birikimli": -1.2210499999999997
      },
      {
       "dakikaMs": 1762469160000,
       "birikimli": -0.08976999999999946
      },
      {
       "dakikaMs": 1762469220000,
       "birikimli": 1.3024800000000007
      },
      {
       "dakikaMs": 1762469280000,
       "birikimli": 2.0083800000000007
      },
      {
       "dakikaMs": 1762469340000,
       "birikimli": 0.5783800000000006
      },
      {
       "dakikaMs": 1762469400000,
       "birikimli": -3.982299999999999
      },
      {
       "dakikaMs": 1762469460000,
       "birikimli": -4.73124
      },
      {
       "dakikaMs": 1762469520000,
       "birikimli": -4.37679
      },
      {
       "dakikaMs": 1762469580000,
       "birikimli": -3.2762399999999996
      },
      {
       "dakikaMs": 1762469640000,
       "birikimli": -1.7531499999999995
      },
      {
       "dakikaMs": 1762469700000,
       "birikimli": -1.2702299999999995
      },
      {
       "dakikaMs": 1762469760000,
       "birikimli": 0.68754
      },
      {
       "dakikaMs": 1762469820000,
       "birikimli": 5.759500000000001
      },
      {
       "dakikaMs": 1762469880000,
       "birikimli": 2.4851300000000016
      },
      {
       "dakikaMs": 1762469940000,
       "birikimli": 2.6223500000000017
      },
      {
       "dakikaMs": 1762470000000,
       "birikimli": 0.4562800000000031
      },
      {
       "dakikaMs": 1762470060000,
       "birikimli": 10.824310000000002
      },
      {
       "dakikaMs": 1762470120000,
       "birikimli": 13.161780000000002
      },
      {
       "dakikaMs": 1762470180000,
       "birikimli": 0.5839599999999994
      },
      {
       "dakikaMs": 1762470240000,
       "birikimli": -13.904090000000002
      }
     ],
     "olusan": {
      "dakikaMs": 1762470300000,
      "birikimli": -26.91093
     },
     "hukumler": [],
     "pencere": {
      "W": 1762470000000,
      "dX": -0.0241921903157587,
      "pX": -0.6442231064689488,
      "alinan": 37.23001,
      "satilan": 39.07601999999999,
      "hacim": 76.30602999999999
     }
    },
    {
     "sembol": "ETHUSDT",
     "atr": 21.4,
     "mumlar": [],
     "serit": [
      {
       "dakikaMs": 1762469100000,
       "birikimli": 0
      },
      {
       "dakikaMs": 1762469160000,
       "birikimli": -40.2
      },
      {
       "dakikaMs": 1762469220000,
       "birikimli": -88.5
      },
      {
       "dakikaMs": 1762469280000,
       "birikimli": -120.4
      },
      {
       "dakikaMs": 1762469340000,
       "birikimli": -95.1
      },
      {
       "dakikaMs": 1762469400000,
       "birikimli": -130.7
      },
      {
       "dakikaMs": 1762469460000,
       "birikimli": -160.2
      },
      {
       "dakikaMs": 1762469520000,
       "birikimli": -149.9
      },
      {
       "dakikaMs": 1762469580000,
       "birikimli": -170.0
      },
      {
       "dakikaMs": 1762469640000,
       "birikimli": -188.3
      },
      {
       "dakikaMs": 1762469700000,
       "birikimli": -201.4
      },
      {
       "dakikaMs": 1762469760000,
       "birikimli": -199.0
      },
      {
       "dakikaMs": 1762469820000,
       "birikimli": -215.6
      },
      {
       "dakikaMs": 1762469880000,
       "birikimli": -230.1
      },
      {
       "dakikaMs": 1762469940000,
       "birikimli": -228.4
      }
     ],
     "olusan": null,
     "hukumler": [],
     "pencere": {
      "W": 1762470000000,
      "dX": 0.14360219601317267,
      "pX": -0.14859813084111387,
      "alinan": 538.7813,
      "satilan": 403.4717,
      "hacim": 942.2529999999999
     }
    },
    {
     "sembol": "SOLUSDT",
     "atr": 1.92,
     "mumlar": [],
     "serit": [
      {
       "dakikaMs": 1762469100000,
       "birikimli": 0
      },
      {
       "dakikaMs": 1762469160000,
       "birikimli": 210.0
      },
      {
       "dakikaMs": 1762469220000,
       "birikimli": 180.5
      },
      {
       "dakikaMs": 1762469280000,
       "birikimli": null
      },
      {
       "dakikaMs": 1762469340000,
       "birikimli": null
      },
      {
       "dakikaMs": 1762469400000,
       "birikimli": 320.4
      },
      {
       "dakikaMs": 1762469460000,
       "birikimli": 410.2
      },
      {
       "dakikaMs": 1762469520000,
       "birikimli": 380.0
      },
      {
       "dakikaMs": 1762469580000,
       "birikimli": 455.1
      },
      {
       "dakikaMs": 1762469640000,
       "birikimli": 490.7
      },
      {
       "dakikaMs": 1762469700000,
       "birikimli": 520.3
      },
      {
       "dakikaMs": 1762469760000,
       "birikimli": 515.8
      },
      {
       "dakikaMs": 1762469820000,
       "birikimli": 560.4
      },
      {
       "dakikaMs": 1762469880000,
       "birikimli": 590.2
      },
      {
       "dakikaMs": 1762469940000,
       "birikimli": 610.0
      }
     ],
     "olusan": null,
     "hukumler": [],
     "pencere": {
      "W": 1762470000000,
      "dX": -0.032685508953844374,
      "pX": -0.16145833333332713,
      "alinan": 19650.443000000003,
      "satilan": 20978.418,
      "hacim": 40628.861000000004
     }
    }
   ],
   "turlar": [
    {
     "id": "vitrin-tur-1",
     "sira": 1,
     "kalip": "akis",
     "durum": "ACIK",
     "sembol": "BTCUSDT",
     "aralik": "-",
     "acilisMumMs": null,
     "kapanisMumMs": null,
     "karar": {},
     "sonuc": null,
     "netP1x": null,
     "ucretP1x": 0,
     "oyuncuKarari": true,
     "kararAni": null,
     "kapatan": null,
     "sinyalId": null,
     "olusturuldu": "2026-11-06T20:00:00.000Z",
     "kapandi": null,
     "dolumlar": [],
     "gorunurDurum": {
      "etkinKart": null,
      "son": {
       "W": 1762469100000,
       "sym": "BTCUSDT",
       "secim": "H",
       "ol": {
        "dX": 0.194,
        "pX": 0.61,
        "alinan": 520.4,
        "satilan": 351.3,
        "atr": 412.75,
        "okuma": "H"
       },
       "isabet": true
      },
      "kartlar": [
       {
        "W": 1762465500000,
        "sym": "ETHUSDT",
        "durum": "KILITLI",
        "okuma": "D",
        "secim": "D",
        "isabet": true,
        "voidNeden": null
       },
       {
        "W": 1762466400000,
        "sym": "BTCUSDT",
        "durum": "SECILMEDI",
        "okuma": null,
        "secim": null,
        "isabet": null,
        "voidNeden": null
       },
       {
        "W": 1762467300000,
        "sym": "SOLUSDT",
        "durum": "VOID",
        "okuma": null,
        "secim": null,
        "isabet": null,
        "voidNeden": "nodata"
       },
       {
        "W": 1762468200000,
        "sym": "BTCUSDT",
        "durum": "KILITLI",
        "okuma": "A",
        "secim": "H",
        "isabet": false,
        "voidNeden": null
       },
       {
        "W": 1762469100000,
        "sym": "BTCUSDT",
        "durum": "KILITLI",
        "okuma": "H",
        "secim": "H",
        "isabet": true,
        "voidNeden": null
       }
      ],
      "turYeri": null
     }
    }
   ]
  },
  "bitti": {
   "id": "vitrin-sefer",
   "dersId": "P18",
   "durum": "ACIK",
   "baslangicP1x": 0,
   "bakiyeP1x": 0,
   "hedefTur": 1,
   "bitenTur": 0,
   "acildi": "2026-11-06T20:00:00.000Z",
   "bitti": null,
   "karne": null,
   "araKarne": null,
   "siradakiTur": null,
   "p05Olcer": null,
   "p03Izleme": null,
   "p15Izleme": null,
   "p16Izleme": null,
   "p18Izleme": [
    {
     "sembol": "BTCUSDT",
     "atr": 177.3143478601722,
     "mumlar": [],
     "serit": [
      {
       "dakikaMs": 1762466700000,
       "birikimli": 17.15158
      },
      {
       "dakikaMs": 1762466760000,
       "birikimli": 19.86126
      },
      {
       "dakikaMs": 1762466820000,
       "birikimli": 23.59727
      },
      {
       "dakikaMs": 1762466880000,
       "birikimli": 26.50705
      },
      {
       "dakikaMs": 1762466940000,
       "birikimli": 28.72005
      },
      {
       "dakikaMs": 1762467000000,
       "birikimli": 27.51616
      },
      {
       "dakikaMs": 1762467060000,
       "birikimli": 28.19088
      },
      {
       "dakikaMs": 1762467120000,
       "birikimli": 28.71825
      },
      {
       "dakikaMs": 1762467180000,
       "birikimli": 29.12725
      },
      {
       "dakikaMs": 1762467240000,
       "birikimli": 29.19578
      },
      {
       "dakikaMs": 1762467300000,
       "birikimli": -0.39515999999999973
      },
      {
       "dakikaMs": 1762467360000,
       "birikimli": -16.34154
      },
      {
       "dakikaMs": 1762467420000,
       "birikimli": -15.827729999999999
      },
      {
       "dakikaMs": 1762467480000,
       "birikimli": -16.055799999999998
      },
      {
       "dakikaMs": 1762467540000,
       "birikimli": -16.72544
      },
      {
       "dakikaMs": 1762467600000,
       "birikimli": -16.88333
      },
      {
       "dakikaMs": 1762467660000,
       "birikimli": -15.46873
      },
      {
       "dakikaMs": 1762467720000,
       "birikimli": -14.02978
      },
      {
       "dakikaMs": 1762467780000,
       "birikimli": -15.137720000000002
      },
      {
       "dakikaMs": 1762467840000,
       "birikimli": -15.557320000000002
      },
      {
       "dakikaMs": 1762467900000,
       "birikimli": -17.647430000000004
      },
      {
       "dakikaMs": 1762467960000,
       "birikimli": -18.340080000000004
      },
      {
       "dakikaMs": 1762468020000,
       "birikimli": -17.479930000000003
      },
      {
       "dakikaMs": 1762468080000,
       "birikimli": -20.09259
      },
      {
       "dakikaMs": 1762468140000,
       "birikimli": -19.2192
      },
      {
       "dakikaMs": 1762468200000,
       "birikimli": -2.16783
      },
      {
       "dakikaMs": 1762468260000,
       "birikimli": -1.5415699999999997
      },
      {
       "dakikaMs": 1762468320000,
       "birikimli": 0.57294
      },
      {
       "dakikaMs": 1762468380000,
       "birikimli": 1.0534299999999996
      },
      {
       "dakikaMs": 1762468440000,
       "birikimli": 0.4185399999999997
      },
      {
       "dakikaMs": 1762468500000,
       "birikimli": 3.6812699999999996
      },
      {
       "dakikaMs": 1762468560000,
       "birikimli": 3.1102399999999997
      },
      {
       "dakikaMs": 1762468620000,
       "birikimli": 0.44845999999999986
      },
      {
       "dakikaMs": 1762468680000,
       "birikimli": -1.3666099999999997
      },
      {
       "dakikaMs": 1762468740000,
       "birikimli": -2.732589999999999
      },
      {
       "dakikaMs": 1762468800000,
       "birikimli": -0.5791799999999996
      },
      {
       "dakikaMs": 1762468860000,
       "birikimli": -6.94533
      },
      {
       "dakikaMs": 1762468920000,
       "birikimli": -6.69012
      },
      {
       "dakikaMs": 1762468980000,
       "birikimli": -7.99103
      },
      {
       "dakikaMs": 1762469040000,
       "birikimli": -10.7627
      },
      {
       "dakikaMs": 1762469100000,
       "birikimli": -1.2210499999999997
      },
      {
       "dakikaMs": 1762469160000,
       "birikimli": -0.08976999999999946
      },
      {
       "dakikaMs": 1762469220000,
       "birikimli": 1.3024800000000007
      },
      {
       "dakikaMs": 1762469280000,
       "birikimli": 2.0083800000000007
      },
      {
       "dakikaMs": 1762469340000,
       "birikimli": 0.5783800000000006
      },
      {
       "dakikaMs": 1762469400000,
       "birikimli": -3.982299999999999
      },
      {
       "dakikaMs": 1762469460000,
       "birikimli": -4.73124
      },
      {
       "dakikaMs": 1762469520000,
       "birikimli": -4.37679
      },
      {
       "dakikaMs": 1762469580000,
       "birikimli": -3.2762399999999996
      },
      {
       "dakikaMs": 1762469640000,
       "birikimli": -1.7531499999999995
      },
      {
       "dakikaMs": 1762469700000,
       "birikimli": -1.2702299999999995
      },
      {
       "dakikaMs": 1762469760000,
       "birikimli": 0.68754
      },
      {
       "dakikaMs": 1762469820000,
       "birikimli": 5.759500000000001
      },
      {
       "dakikaMs": 1762469880000,
       "birikimli": 2.4851300000000016
      },
      {
       "dakikaMs": 1762469940000,
       "birikimli": 2.6223500000000017
      },
      {
       "dakikaMs": 1762470000000,
       "birikimli": 0.4562800000000031
      },
      {
       "dakikaMs": 1762470060000,
       "birikimli": 10.824310000000002
      },
      {
       "dakikaMs": 1762470120000,
       "birikimli": 13.161780000000002
      },
      {
       "dakikaMs": 1762470180000,
       "birikimli": 0.5839599999999994
      },
      {
       "dakikaMs": 1762470240000,
       "birikimli": -13.904090000000002
      }
     ],
     "olusan": {
      "dakikaMs": 1762470300000,
      "birikimli": -26.91093
     },
     "hukumler": [],
     "pencere": {
      "W": 1762470000000,
      "dX": -0.0241921903157587,
      "pX": -0.6442231064689488,
      "alinan": 37.23001,
      "satilan": 39.07601999999999,
      "hacim": 76.30602999999999
     }
    },
    {
     "sembol": "ETHUSDT",
     "atr": 21.4,
     "mumlar": [],
     "serit": [
      {
       "dakikaMs": 1762469100000,
       "birikimli": 0
      },
      {
       "dakikaMs": 1762469160000,
       "birikimli": -40.2
      },
      {
       "dakikaMs": 1762469220000,
       "birikimli": -88.5
      },
      {
       "dakikaMs": 1762469280000,
       "birikimli": -120.4
      },
      {
       "dakikaMs": 1762469340000,
       "birikimli": -95.1
      },
      {
       "dakikaMs": 1762469400000,
       "birikimli": -130.7
      },
      {
       "dakikaMs": 1762469460000,
       "birikimli": -160.2
      },
      {
       "dakikaMs": 1762469520000,
       "birikimli": -149.9
      },
      {
       "dakikaMs": 1762469580000,
       "birikimli": -170.0
      },
      {
       "dakikaMs": 1762469640000,
       "birikimli": -188.3
      },
      {
       "dakikaMs": 1762469700000,
       "birikimli": -201.4
      },
      {
       "dakikaMs": 1762469760000,
       "birikimli": -199.0
      },
      {
       "dakikaMs": 1762469820000,
       "birikimli": -215.6
      },
      {
       "dakikaMs": 1762469880000,
       "birikimli": -230.1
      },
      {
       "dakikaMs": 1762469940000,
       "birikimli": -228.4
      }
     ],
     "olusan": null,
     "hukumler": [],
     "pencere": {
      "W": 1762470000000,
      "dX": 0.14360219601317267,
      "pX": -0.14859813084111387,
      "alinan": 538.7813,
      "satilan": 403.4717,
      "hacim": 942.2529999999999
     }
    },
    {
     "sembol": "SOLUSDT",
     "atr": 1.92,
     "mumlar": [],
     "serit": [
      {
       "dakikaMs": 1762469100000,
       "birikimli": 0
      },
      {
       "dakikaMs": 1762469160000,
       "birikimli": 210.0
      },
      {
       "dakikaMs": 1762469220000,
       "birikimli": 180.5
      },
      {
       "dakikaMs": 1762469280000,
       "birikimli": null
      },
      {
       "dakikaMs": 1762469340000,
       "birikimli": null
      },
      {
       "dakikaMs": 1762469400000,
       "birikimli": 320.4
      },
      {
       "dakikaMs": 1762469460000,
       "birikimli": 410.2
      },
      {
       "dakikaMs": 1762469520000,
       "birikimli": 380.0
      },
      {
       "dakikaMs": 1762469580000,
       "birikimli": 455.1
      },
      {
       "dakikaMs": 1762469640000,
       "birikimli": 490.7
      },
      {
       "dakikaMs": 1762469700000,
       "birikimli": 520.3
      },
      {
       "dakikaMs": 1762469760000,
       "birikimli": 515.8
      },
      {
       "dakikaMs": 1762469820000,
       "birikimli": 560.4
      },
      {
       "dakikaMs": 1762469880000,
       "birikimli": 590.2
      },
      {
       "dakikaMs": 1762469940000,
       "birikimli": 610.0
      }
     ],
     "olusan": null,
     "hukumler": [],
     "pencere": {
      "W": 1762470000000,
      "dX": -0.032685508953844374,
      "pX": -0.16145833333332713,
      "alinan": 19650.443000000003,
      "satilan": 20978.418,
      "hacim": 40628.861000000004
     }
    }
   ],
   "turlar": [
    {
     "id": "vitrin-tur-1",
     "sira": 1,
     "kalip": "akis",
     "durum": "ACIK",
     "sembol": "BTCUSDT",
     "aralik": "-",
     "acilisMumMs": null,
     "kapanisMumMs": null,
     "karar": {},
     "sonuc": null,
     "netP1x": null,
     "ucretP1x": 0,
     "oyuncuKarari": true,
     "kararAni": null,
     "kapatan": null,
     "sinyalId": null,
     "olusturuldu": "2026-11-06T20:00:00.000Z",
     "kapandi": null,
     "dolumlar": [],
     "gorunurDurum": {
      "etkinKart": null,
      "son": {
       "W": 1762468200000,
       "sym": "BTCUSDT",
       "secim": "H",
       "ol": {
        "dX": 0.142,
        "pX": 0.12,
        "alinan": 412.8,
        "satilan": 310.1,
        "atr": 412.75,
        "okuma": "A"
       },
       "isabet": false
      },
      "kartlar": [
       {
        "W": 1762465500000,
        "sym": "ETHUSDT",
        "durum": "KILITLI",
        "okuma": "D",
        "secim": "D",
        "isabet": true,
        "voidNeden": null
       },
       {
        "W": 1762466400000,
        "sym": "BTCUSDT",
        "durum": "SECILMEDI",
        "okuma": null,
        "secim": null,
        "isabet": null,
        "voidNeden": null
       },
       {
        "W": 1762467300000,
        "sym": "SOLUSDT",
        "durum": "VOID",
        "okuma": null,
        "secim": null,
        "isabet": null,
        "voidNeden": "nodata"
       },
       {
        "W": 1762468200000,
        "sym": "BTCUSDT",
        "durum": "KILITLI",
        "okuma": "A",
        "secim": "H",
        "isabet": false,
        "voidNeden": null
       },
       {
        "W": 1762469100000,
        "sym": "ETHUSDT",
        "durum": "VOID",
        "okuma": null,
        "secim": null,
        "isabet": null,
        "voidNeden": "offline"
       }
      ],
      "turYeri": null
     }
    }
   ]
  },
  "cevrimdisi": {
   "id": "vitrin-sefer",
   "dersId": "P18",
   "durum": "ACIK",
   "baslangicP1x": 0,
   "bakiyeP1x": 0,
   "hedefTur": 1,
   "bitenTur": 0,
   "acildi": "2026-11-06T20:00:00.000Z",
   "bitti": null,
   "karne": null,
   "araKarne": null,
   "siradakiTur": null,
   "p05Olcer": null,
   "p03Izleme": null,
   "p15Izleme": null,
   "p16Izleme": null,
   "p18Izleme": [
    {
     "sembol": "BTCUSDT",
     "atr": 177.3143478601722,
     "mumlar": [],
     "serit": [
      {
       "dakikaMs": 1762466700000,
       "birikimli": 17.15158
      },
      {
       "dakikaMs": 1762466760000,
       "birikimli": 19.86126
      },
      {
       "dakikaMs": 1762466820000,
       "birikimli": 23.59727
      },
      {
       "dakikaMs": 1762466880000,
       "birikimli": 26.50705
      },
      {
       "dakikaMs": 1762466940000,
       "birikimli": 28.72005
      },
      {
       "dakikaMs": 1762467000000,
       "birikimli": 27.51616
      },
      {
       "dakikaMs": 1762467060000,
       "birikimli": 28.19088
      },
      {
       "dakikaMs": 1762467120000,
       "birikimli": 28.71825
      },
      {
       "dakikaMs": 1762467180000,
       "birikimli": 29.12725
      },
      {
       "dakikaMs": 1762467240000,
       "birikimli": 29.19578
      },
      {
       "dakikaMs": 1762467300000,
       "birikimli": -0.39515999999999973
      },
      {
       "dakikaMs": 1762467360000,
       "birikimli": -16.34154
      },
      {
       "dakikaMs": 1762467420000,
       "birikimli": -15.827729999999999
      },
      {
       "dakikaMs": 1762467480000,
       "birikimli": -16.055799999999998
      },
      {
       "dakikaMs": 1762467540000,
       "birikimli": -16.72544
      },
      {
       "dakikaMs": 1762467600000,
       "birikimli": -16.88333
      },
      {
       "dakikaMs": 1762467660000,
       "birikimli": -15.46873
      },
      {
       "dakikaMs": 1762467720000,
       "birikimli": -14.02978
      },
      {
       "dakikaMs": 1762467780000,
       "birikimli": -15.137720000000002
      },
      {
       "dakikaMs": 1762467840000,
       "birikimli": -15.557320000000002
      },
      {
       "dakikaMs": 1762467900000,
       "birikimli": -17.647430000000004
      },
      {
       "dakikaMs": 1762467960000,
       "birikimli": -18.340080000000004
      },
      {
       "dakikaMs": 1762468020000,
       "birikimli": -17.479930000000003
      },
      {
       "dakikaMs": 1762468080000,
       "birikimli": -20.09259
      },
      {
       "dakikaMs": 1762468140000,
       "birikimli": -19.2192
      },
      {
       "dakikaMs": 1762468200000,
       "birikimli": -2.16783
      },
      {
       "dakikaMs": 1762468260000,
       "birikimli": -1.5415699999999997
      },
      {
       "dakikaMs": 1762468320000,
       "birikimli": 0.57294
      },
      {
       "dakikaMs": 1762468380000,
       "birikimli": 1.0534299999999996
      },
      {
       "dakikaMs": 1762468440000,
       "birikimli": 0.4185399999999997
      },
      {
       "dakikaMs": 1762468500000,
       "birikimli": 3.6812699999999996
      },
      {
       "dakikaMs": 1762468560000,
       "birikimli": 3.1102399999999997
      },
      {
       "dakikaMs": 1762468620000,
       "birikimli": 0.44845999999999986
      },
      {
       "dakikaMs": 1762468680000,
       "birikimli": -1.3666099999999997
      },
      {
       "dakikaMs": 1762468740000,
       "birikimli": -2.732589999999999
      },
      {
       "dakikaMs": 1762468800000,
       "birikimli": -0.5791799999999996
      },
      {
       "dakikaMs": 1762468860000,
       "birikimli": -6.94533
      },
      {
       "dakikaMs": 1762468920000,
       "birikimli": -6.69012
      },
      {
       "dakikaMs": 1762468980000,
       "birikimli": -7.99103
      },
      {
       "dakikaMs": 1762469040000,
       "birikimli": -10.7627
      },
      {
       "dakikaMs": 1762469100000,
       "birikimli": -1.2210499999999997
      },
      {
       "dakikaMs": 1762469160000,
       "birikimli": -0.08976999999999946
      },
      {
       "dakikaMs": 1762469220000,
       "birikimli": 1.3024800000000007
      },
      {
       "dakikaMs": 1762469280000,
       "birikimli": 2.0083800000000007
      },
      {
       "dakikaMs": 1762469340000,
       "birikimli": 0.5783800000000006
      },
      {
       "dakikaMs": 1762469400000,
       "birikimli": -3.982299999999999
      },
      {
       "dakikaMs": 1762469460000,
       "birikimli": -4.73124
      },
      {
       "dakikaMs": 1762469520000,
       "birikimli": -4.37679
      },
      {
       "dakikaMs": 1762469580000,
       "birikimli": -3.2762399999999996
      },
      {
       "dakikaMs": 1762469640000,
       "birikimli": -1.7531499999999995
      },
      {
       "dakikaMs": 1762469700000,
       "birikimli": -1.2702299999999995
      },
      {
       "dakikaMs": 1762469760000,
       "birikimli": 0.68754
      },
      {
       "dakikaMs": 1762469820000,
       "birikimli": 5.759500000000001
      },
      {
       "dakikaMs": 1762469880000,
       "birikimli": 2.4851300000000016
      },
      {
       "dakikaMs": 1762469940000,
       "birikimli": 2.6223500000000017
      },
      {
       "dakikaMs": 1762470000000,
       "birikimli": 0.4562800000000031
      },
      {
       "dakikaMs": 1762470060000,
       "birikimli": 10.824310000000002
      },
      {
       "dakikaMs": 1762470120000,
       "birikimli": 13.161780000000002
      },
      {
       "dakikaMs": 1762470180000,
       "birikimli": 0.5839599999999994
      },
      {
       "dakikaMs": 1762470240000,
       "birikimli": -13.904090000000002
      }
     ],
     "olusan": {
      "dakikaMs": 1762470300000,
      "birikimli": -26.91093
     },
     "hukumler": [],
     "pencere": {
      "W": 1762470000000,
      "dX": -0.0241921903157587,
      "pX": -0.6442231064689488,
      "alinan": 37.23001,
      "satilan": 39.07601999999999,
      "hacim": 76.30602999999999
     }
    },
    {
     "sembol": "ETHUSDT",
     "atr": 21.4,
     "mumlar": [],
     "serit": [
      {
       "dakikaMs": 1762469100000,
       "birikimli": 0
      },
      {
       "dakikaMs": 1762469160000,
       "birikimli": -40.2
      },
      {
       "dakikaMs": 1762469220000,
       "birikimli": -88.5
      },
      {
       "dakikaMs": 1762469280000,
       "birikimli": -120.4
      },
      {
       "dakikaMs": 1762469340000,
       "birikimli": -95.1
      },
      {
       "dakikaMs": 1762469400000,
       "birikimli": -130.7
      },
      {
       "dakikaMs": 1762469460000,
       "birikimli": -160.2
      },
      {
       "dakikaMs": 1762469520000,
       "birikimli": -149.9
      },
      {
       "dakikaMs": 1762469580000,
       "birikimli": -170.0
      },
      {
       "dakikaMs": 1762469640000,
       "birikimli": -188.3
      },
      {
       "dakikaMs": 1762469700000,
       "birikimli": -201.4
      },
      {
       "dakikaMs": 1762469760000,
       "birikimli": -199.0
      },
      {
       "dakikaMs": 1762469820000,
       "birikimli": -215.6
      },
      {
       "dakikaMs": 1762469880000,
       "birikimli": -230.1
      },
      {
       "dakikaMs": 1762469940000,
       "birikimli": -228.4
      }
     ],
     "olusan": null,
     "hukumler": [],
     "pencere": {
      "W": 1762470000000,
      "dX": 0.14360219601317267,
      "pX": -0.14859813084111387,
      "alinan": 538.7813,
      "satilan": 403.4717,
      "hacim": 942.2529999999999
     }
    },
    {
     "sembol": "SOLUSDT",
     "atr": 1.92,
     "mumlar": [],
     "serit": [
      {
       "dakikaMs": 1762469100000,
       "birikimli": 0
      },
      {
       "dakikaMs": 1762469160000,
       "birikimli": 210.0
      },
      {
       "dakikaMs": 1762469220000,
       "birikimli": 180.5
      },
      {
       "dakikaMs": 1762469280000,
       "birikimli": null
      },
      {
       "dakikaMs": 1762469340000,
       "birikimli": null
      },
      {
       "dakikaMs": 1762469400000,
       "birikimli": 320.4
      },
      {
       "dakikaMs": 1762469460000,
       "birikimli": 410.2
      },
      {
       "dakikaMs": 1762469520000,
       "birikimli": 380.0
      },
      {
       "dakikaMs": 1762469580000,
       "birikimli": 455.1
      },
      {
       "dakikaMs": 1762469640000,
       "birikimli": 490.7
      },
      {
       "dakikaMs": 1762469700000,
       "birikimli": 520.3
      },
      {
       "dakikaMs": 1762469760000,
       "birikimli": 515.8
      },
      {
       "dakikaMs": 1762469820000,
       "birikimli": 560.4
      },
      {
       "dakikaMs": 1762469880000,
       "birikimli": 590.2
      },
      {
       "dakikaMs": 1762469940000,
       "birikimli": 610.0
      }
     ],
     "olusan": null,
     "hukumler": [],
     "pencere": {
      "W": 1762470000000,
      "dX": -0.032685508953844374,
      "pX": -0.16145833333332713,
      "alinan": 19650.443000000003,
      "satilan": 20978.418,
      "hacim": 40628.861000000004
     }
    }
   ],
   "turlar": [
    {
     "id": "vitrin-tur-1",
     "sira": 1,
     "kalip": "akis",
     "durum": "ACIK",
     "sembol": "BTCUSDT",
     "aralik": "-",
     "acilisMumMs": null,
     "kapanisMumMs": null,
     "karar": {},
     "sonuc": null,
     "netP1x": null,
     "ucretP1x": 0,
     "oyuncuKarari": true,
     "kararAni": null,
     "kapatan": null,
     "sinyalId": null,
     "olusturuldu": "2026-11-06T20:00:00.000Z",
     "kapandi": null,
     "dolumlar": [],
     "gorunurDurum": {
      "etkinKart": {
       "sym": "BTCUSDT",
       "W": 1762470000000,
       "durum": "PENCERE",
       "sonKararMs": null,
       "bant": null,
       "seri": [],
       "deneme": null
      },
      "son": {
       "W": 1762468200000,
       "sym": "BTCUSDT",
       "secim": "H",
       "ol": {
        "dX": 0.142,
        "pX": 0.12,
        "alinan": 412.8,
        "satilan": 310.1,
        "atr": 412.75,
        "okuma": "A"
       },
       "isabet": false
      },
      "kartlar": [
       {
        "W": 1762465500000,
        "sym": "ETHUSDT",
        "durum": "KILITLI",
        "okuma": "D",
        "secim": "D",
        "isabet": true,
        "voidNeden": null
       },
       {
        "W": 1762466400000,
        "sym": "BTCUSDT",
        "durum": "SECILMEDI",
        "okuma": null,
        "secim": null,
        "isabet": null,
        "voidNeden": null
       },
       {
        "W": 1762467300000,
        "sym": "SOLUSDT",
        "durum": "VOID",
        "okuma": null,
        "secim": null,
        "isabet": null,
        "voidNeden": "nodata"
       },
       {
        "W": 1762468200000,
        "sym": "BTCUSDT",
        "durum": "KILITLI",
        "okuma": "A",
        "secim": "H",
        "isabet": false,
        "voidNeden": null
       },
       {
        "W": 1762470000000,
        "sym": "BTCUSDT",
        "durum": "PENCERE",
        "okuma": null,
        "secim": null,
        "isabet": null,
        "voidNeden": null
       }
      ],
      "turYeri": null
     }
    }
   ]
  },
  "karne-ara": {
   "id": "vitrin-sefer",
   "dersId": "P18",
   "durum": "ACIK",
   "baslangicP1x": 0,
   "bakiyeP1x": 0,
   "hedefTur": 1,
   "bitenTur": 0,
   "acildi": "2026-11-06T20:00:00.000Z",
   "bitti": null,
   "karne": null,
   "araKarne": {
    "tur": {
     "sayilan": 2,
     "isabet": 1,
     "tembel": {
      "okuma": "A",
      "isabet": 1
     },
     "kazandi": null,
     "secim": {
      "H": {
       "n": 1,
       "isabet": 1
      },
      "A": {
       "n": 0,
       "isabet": 0
      },
      "D": {
       "n": 1,
       "isabet": 0
      },
      "B": {
       "n": 0,
       "isabet": 0
      }
     },
     "piyasa": {
      "H": 0,
      "A": 1,
      "D": 1,
      "B": 0
     },
     "secilmedi": 1,
     "void": {
      "n": 1,
      "nodata": 1,
      "offline": 0
     },
     "cumle": [
      {
       "anahtar": "turBitmedi",
       "degerler": {
        "round": {
         "tur": "sayi",
         "deger": 6,
         "ondalik": 0
        }
       }
      }
     ],
     "puan": null
    },
    "ders": {
     "sayilan": 9,
     "isabet": 5,
     "tembel": {
      "okuma": "A",
      "isabet": 4
     },
     "kazandi": true,
     "secim": {
      "H": {
       "n": 3,
       "isabet": 2
      },
      "A": {
       "n": 4,
       "isabet": 2
      },
      "D": {
       "n": 2,
       "isabet": 1
      },
      "B": {
       "n": 0,
       "isabet": 0
      }
     },
     "piyasa": {
      "H": 2,
      "A": 4,
      "D": 3,
      "B": 0
     },
     "secilmedi": 2,
     "void": {
      "n": 2,
      "nodata": 1,
      "offline": 1
     },
     "cumle": [
      {
       "anahtar": "isabet",
       "degerler": {
        "hits": {
         "tur": "sayi",
         "deger": 5,
         "ondalik": 0
        },
        "n": {
         "tur": "sayi",
         "deger": 9,
         "ondalik": 0
        }
       }
      },
      {
       "anahtar": "tembel",
       "degerler": {
        "read": {
         "tur": "etiket",
         "deger": "train:p18.okuma.A",
         "ondalik": 0
        },
        "lazy": {
         "tur": "sayi",
         "deger": 4,
         "ondalik": 0
        }
       }
      },
      {
       "anahtar": "tembelGecti",
       "degerler": {}
      },
      {
       "anahtar": "dagilim",
       "degerler": {
        "picked": {
         "tur": "metin",
         "deger": "3/4/2/0",
         "ondalik": 0,
         "onEtiket": "train:p18.okumaKisa"
        },
        "market": {
         "tur": "metin",
         "deger": "2/4/3/0",
         "ondalik": 0,
         "onEtiket": "train:p18.okumaKisa"
        }
       }
      }
     ],
     "puan": null,
     "sefer": 2
    },
    "puan": null
   },
   "siradakiTur": null,
   "p05Olcer": null,
   "p03Izleme": null,
   "p15Izleme": null,
   "p16Izleme": null,
   "p18Izleme": [
    {
     "sembol": "BTCUSDT",
     "atr": 177.3143478601722,
     "mumlar": [],
     "serit": [
      {
       "dakikaMs": 1762466700000,
       "birikimli": 17.15158
      },
      {
       "dakikaMs": 1762466760000,
       "birikimli": 19.86126
      },
      {
       "dakikaMs": 1762466820000,
       "birikimli": 23.59727
      },
      {
       "dakikaMs": 1762466880000,
       "birikimli": 26.50705
      },
      {
       "dakikaMs": 1762466940000,
       "birikimli": 28.72005
      },
      {
       "dakikaMs": 1762467000000,
       "birikimli": 27.51616
      },
      {
       "dakikaMs": 1762467060000,
       "birikimli": 28.19088
      },
      {
       "dakikaMs": 1762467120000,
       "birikimli": 28.71825
      },
      {
       "dakikaMs": 1762467180000,
       "birikimli": 29.12725
      },
      {
       "dakikaMs": 1762467240000,
       "birikimli": 29.19578
      },
      {
       "dakikaMs": 1762467300000,
       "birikimli": -0.39515999999999973
      },
      {
       "dakikaMs": 1762467360000,
       "birikimli": -16.34154
      },
      {
       "dakikaMs": 1762467420000,
       "birikimli": -15.827729999999999
      },
      {
       "dakikaMs": 1762467480000,
       "birikimli": -16.055799999999998
      },
      {
       "dakikaMs": 1762467540000,
       "birikimli": -16.72544
      },
      {
       "dakikaMs": 1762467600000,
       "birikimli": -16.88333
      },
      {
       "dakikaMs": 1762467660000,
       "birikimli": -15.46873
      },
      {
       "dakikaMs": 1762467720000,
       "birikimli": -14.02978
      },
      {
       "dakikaMs": 1762467780000,
       "birikimli": -15.137720000000002
      },
      {
       "dakikaMs": 1762467840000,
       "birikimli": -15.557320000000002
      },
      {
       "dakikaMs": 1762467900000,
       "birikimli": -17.647430000000004
      },
      {
       "dakikaMs": 1762467960000,
       "birikimli": -18.340080000000004
      },
      {
       "dakikaMs": 1762468020000,
       "birikimli": -17.479930000000003
      },
      {
       "dakikaMs": 1762468080000,
       "birikimli": -20.09259
      },
      {
       "dakikaMs": 1762468140000,
       "birikimli": -19.2192
      },
      {
       "dakikaMs": 1762468200000,
       "birikimli": -2.16783
      },
      {
       "dakikaMs": 1762468260000,
       "birikimli": -1.5415699999999997
      },
      {
       "dakikaMs": 1762468320000,
       "birikimli": 0.57294
      },
      {
       "dakikaMs": 1762468380000,
       "birikimli": 1.0534299999999996
      },
      {
       "dakikaMs": 1762468440000,
       "birikimli": 0.4185399999999997
      },
      {
       "dakikaMs": 1762468500000,
       "birikimli": 3.6812699999999996
      },
      {
       "dakikaMs": 1762468560000,
       "birikimli": 3.1102399999999997
      },
      {
       "dakikaMs": 1762468620000,
       "birikimli": 0.44845999999999986
      },
      {
       "dakikaMs": 1762468680000,
       "birikimli": -1.3666099999999997
      },
      {
       "dakikaMs": 1762468740000,
       "birikimli": -2.732589999999999
      },
      {
       "dakikaMs": 1762468800000,
       "birikimli": -0.5791799999999996
      },
      {
       "dakikaMs": 1762468860000,
       "birikimli": -6.94533
      },
      {
       "dakikaMs": 1762468920000,
       "birikimli": -6.69012
      },
      {
       "dakikaMs": 1762468980000,
       "birikimli": -7.99103
      },
      {
       "dakikaMs": 1762469040000,
       "birikimli": -10.7627
      },
      {
       "dakikaMs": 1762469100000,
       "birikimli": -1.2210499999999997
      },
      {
       "dakikaMs": 1762469160000,
       "birikimli": -0.08976999999999946
      },
      {
       "dakikaMs": 1762469220000,
       "birikimli": 1.3024800000000007
      },
      {
       "dakikaMs": 1762469280000,
       "birikimli": 2.0083800000000007
      },
      {
       "dakikaMs": 1762469340000,
       "birikimli": 0.5783800000000006
      },
      {
       "dakikaMs": 1762469400000,
       "birikimli": -3.982299999999999
      },
      {
       "dakikaMs": 1762469460000,
       "birikimli": -4.73124
      },
      {
       "dakikaMs": 1762469520000,
       "birikimli": -4.37679
      },
      {
       "dakikaMs": 1762469580000,
       "birikimli": -3.2762399999999996
      },
      {
       "dakikaMs": 1762469640000,
       "birikimli": -1.7531499999999995
      },
      {
       "dakikaMs": 1762469700000,
       "birikimli": -1.2702299999999995
      },
      {
       "dakikaMs": 1762469760000,
       "birikimli": 0.68754
      },
      {
       "dakikaMs": 1762469820000,
       "birikimli": 5.759500000000001
      },
      {
       "dakikaMs": 1762469880000,
       "birikimli": 2.4851300000000016
      },
      {
       "dakikaMs": 1762469940000,
       "birikimli": 2.6223500000000017
      },
      {
       "dakikaMs": 1762470000000,
       "birikimli": 0.4562800000000031
      },
      {
       "dakikaMs": 1762470060000,
       "birikimli": 10.824310000000002
      },
      {
       "dakikaMs": 1762470120000,
       "birikimli": 13.161780000000002
      },
      {
       "dakikaMs": 1762470180000,
       "birikimli": 0.5839599999999994
      },
      {
       "dakikaMs": 1762470240000,
       "birikimli": -13.904090000000002
      }
     ],
     "olusan": {
      "dakikaMs": 1762470300000,
      "birikimli": -26.91093
     },
     "hukumler": [],
     "pencere": {
      "W": 1762470000000,
      "dX": -0.0241921903157587,
      "pX": -0.6442231064689488,
      "alinan": 37.23001,
      "satilan": 39.07601999999999,
      "hacim": 76.30602999999999
     }
    },
    {
     "sembol": "ETHUSDT",
     "atr": 21.4,
     "mumlar": [],
     "serit": [
      {
       "dakikaMs": 1762469100000,
       "birikimli": 0
      },
      {
       "dakikaMs": 1762469160000,
       "birikimli": -40.2
      },
      {
       "dakikaMs": 1762469220000,
       "birikimli": -88.5
      },
      {
       "dakikaMs": 1762469280000,
       "birikimli": -120.4
      },
      {
       "dakikaMs": 1762469340000,
       "birikimli": -95.1
      },
      {
       "dakikaMs": 1762469400000,
       "birikimli": -130.7
      },
      {
       "dakikaMs": 1762469460000,
       "birikimli": -160.2
      },
      {
       "dakikaMs": 1762469520000,
       "birikimli": -149.9
      },
      {
       "dakikaMs": 1762469580000,
       "birikimli": -170.0
      },
      {
       "dakikaMs": 1762469640000,
       "birikimli": -188.3
      },
      {
       "dakikaMs": 1762469700000,
       "birikimli": -201.4
      },
      {
       "dakikaMs": 1762469760000,
       "birikimli": -199.0
      },
      {
       "dakikaMs": 1762469820000,
       "birikimli": -215.6
      },
      {
       "dakikaMs": 1762469880000,
       "birikimli": -230.1
      },
      {
       "dakikaMs": 1762469940000,
       "birikimli": -228.4
      }
     ],
     "olusan": null,
     "hukumler": [],
     "pencere": {
      "W": 1762470000000,
      "dX": 0.14360219601317267,
      "pX": -0.14859813084111387,
      "alinan": 538.7813,
      "satilan": 403.4717,
      "hacim": 942.2529999999999
     }
    },
    {
     "sembol": "SOLUSDT",
     "atr": 1.92,
     "mumlar": [],
     "serit": [
      {
       "dakikaMs": 1762469100000,
       "birikimli": 0
      },
      {
       "dakikaMs": 1762469160000,
       "birikimli": 210.0
      },
      {
       "dakikaMs": 1762469220000,
       "birikimli": 180.5
      },
      {
       "dakikaMs": 1762469280000,
       "birikimli": null
      },
      {
       "dakikaMs": 1762469340000,
       "birikimli": null
      },
      {
       "dakikaMs": 1762469400000,
       "birikimli": 320.4
      },
      {
       "dakikaMs": 1762469460000,
       "birikimli": 410.2
      },
      {
       "dakikaMs": 1762469520000,
       "birikimli": 380.0
      },
      {
       "dakikaMs": 1762469580000,
       "birikimli": 455.1
      },
      {
       "dakikaMs": 1762469640000,
       "birikimli": 490.7
      },
      {
       "dakikaMs": 1762469700000,
       "birikimli": 520.3
      },
      {
       "dakikaMs": 1762469760000,
       "birikimli": 515.8
      },
      {
       "dakikaMs": 1762469820000,
       "birikimli": 560.4
      },
      {
       "dakikaMs": 1762469880000,
       "birikimli": 590.2
      },
      {
       "dakikaMs": 1762469940000,
       "birikimli": 610.0
      }
     ],
     "olusan": null,
     "hukumler": [],
     "pencere": {
      "W": 1762470000000,
      "dX": -0.032685508953844374,
      "pX": -0.16145833333332713,
      "alinan": 19650.443000000003,
      "satilan": 20978.418,
      "hacim": 40628.861000000004
     }
    }
   ],
   "turlar": [
    {
     "id": "vitrin-tur-1",
     "sira": 1,
     "kalip": "akis",
     "durum": "ACIK",
     "sembol": "BTCUSDT",
     "aralik": "-",
     "acilisMumMs": null,
     "kapanisMumMs": null,
     "karar": {},
     "sonuc": null,
     "netP1x": null,
     "ucretP1x": 0,
     "oyuncuKarari": true,
     "kararAni": null,
     "kapatan": null,
     "sinyalId": null,
     "olusturuldu": "2026-11-06T20:00:00.000Z",
     "kapandi": null,
     "dolumlar": [],
     "gorunurDurum": {
      "etkinKart": null,
      "son": {
       "W": 1762468200000,
       "sym": "BTCUSDT",
       "secim": "H",
       "ol": {
        "dX": 0.142,
        "pX": 0.12,
        "alinan": 412.8,
        "satilan": 310.1,
        "atr": 412.75,
        "okuma": "A"
       },
       "isabet": false
      },
      "kartlar": [
       {
        "W": 1762465500000,
        "sym": "ETHUSDT",
        "durum": "KILITLI",
        "okuma": "D",
        "secim": "D",
        "isabet": true,
        "voidNeden": null
       },
       {
        "W": 1762466400000,
        "sym": "BTCUSDT",
        "durum": "SECILMEDI",
        "okuma": null,
        "secim": null,
        "isabet": null,
        "voidNeden": null
       },
       {
        "W": 1762467300000,
        "sym": "SOLUSDT",
        "durum": "VOID",
        "okuma": null,
        "secim": null,
        "isabet": null,
        "voidNeden": "nodata"
       },
       {
        "W": 1762468200000,
        "sym": "BTCUSDT",
        "durum": "KILITLI",
        "okuma": "A",
        "secim": "H",
        "isabet": false,
        "voidNeden": null
       },
       {
        "W": 1762469100000,
        "sym": "ETHUSDT",
        "durum": "VOID",
        "okuma": null,
        "secim": null,
        "isabet": null,
        "voidNeden": "offline"
       }
      ],
      "turYeri": null
     }
    }
   ]
  },
  "karne-suresi": {
   "id": "vitrin-sefer",
   "dersId": "P18",
   "durum": "SURESI_DOLDU",
   "baslangicP1x": 0,
   "bakiyeP1x": 0,
   "hedefTur": 1,
   "bitenTur": 1,
   "acildi": "2026-11-06T20:00:00.000Z",
   "bitti": "2026-11-20T20:00:00.000Z",
   "karne": {
    "tur": {
     "sayilan": 2,
     "isabet": 1,
     "tembel": {
      "okuma": "A",
      "isabet": 1
     },
     "kazandi": null,
     "secim": {
      "H": {
       "n": 1,
       "isabet": 1
      },
      "A": {
       "n": 0,
       "isabet": 0
      },
      "D": {
       "n": 1,
       "isabet": 0
      },
      "B": {
       "n": 0,
       "isabet": 0
      }
     },
     "piyasa": {
      "H": 0,
      "A": 1,
      "D": 1,
      "B": 0
     },
     "secilmedi": 1,
     "void": {
      "n": 2,
      "nodata": 1,
      "offline": 1
     },
     "cumle": null,
     "puan": null,
     "rozet": "SURESI_DOLDU",
     "sureSatiri": {
      "anahtar": "train:p18.sure.kapandi",
      "degerler": {
       "p1": {
        "tur": "sayi",
        "deger": 2,
        "ondalik": 0
       },
       "p2": {
        "tur": "sayi",
        "deger": 14,
        "ondalik": 0
       }
      }
     }
    },
    "ders": {
     "sayilan": 9,
     "isabet": 5,
     "tembel": {
      "okuma": "A",
      "isabet": 4
     },
     "kazandi": true,
     "secim": {
      "H": {
       "n": 3,
       "isabet": 2
      },
      "A": {
       "n": 4,
       "isabet": 2
      },
      "D": {
       "n": 2,
       "isabet": 1
      },
      "B": {
       "n": 0,
       "isabet": 0
      }
     },
     "piyasa": {
      "H": 2,
      "A": 4,
      "D": 3,
      "B": 0
     },
     "secilmedi": 2,
     "void": {
      "n": 2,
      "nodata": 1,
      "offline": 1
     },
     "cumle": [
      {
       "anahtar": "isabet",
       "degerler": {
        "hits": {
         "tur": "sayi",
         "deger": 5,
         "ondalik": 0
        },
        "n": {
         "tur": "sayi",
         "deger": 9,
         "ondalik": 0
        }
       }
      },
      {
       "anahtar": "tembel",
       "degerler": {
        "read": {
         "tur": "etiket",
         "deger": "train:p18.okuma.A",
         "ondalik": 0
        },
        "lazy": {
         "tur": "sayi",
         "deger": 4,
         "ondalik": 0
        }
       }
      },
      {
       "anahtar": "tembelGecti",
       "degerler": {}
      },
      {
       "anahtar": "dagilim",
       "degerler": {
        "picked": {
         "tur": "metin",
         "deger": "3/4/2/0",
         "ondalik": 0,
         "onEtiket": "train:p18.okumaKisa"
        },
        "market": {
         "tur": "metin",
         "deger": "2/4/3/0",
         "ondalik": 0,
         "onEtiket": "train:p18.okumaKisa"
        }
       }
      }
     ],
     "puan": null,
     "sefer": 2
    },
    "puan": null
   },
   "araKarne": null,
   "siradakiTur": null,
   "p05Olcer": null,
   "p03Izleme": null,
   "p15Izleme": null,
   "p16Izleme": null,
   "p18Izleme": [
    {
     "sembol": "BTCUSDT",
     "atr": 177.3143478601722,
     "mumlar": [],
     "serit": [
      {
       "dakikaMs": 1762466700000,
       "birikimli": 17.15158
      },
      {
       "dakikaMs": 1762466760000,
       "birikimli": 19.86126
      },
      {
       "dakikaMs": 1762466820000,
       "birikimli": 23.59727
      },
      {
       "dakikaMs": 1762466880000,
       "birikimli": 26.50705
      },
      {
       "dakikaMs": 1762466940000,
       "birikimli": 28.72005
      },
      {
       "dakikaMs": 1762467000000,
       "birikimli": 27.51616
      },
      {
       "dakikaMs": 1762467060000,
       "birikimli": 28.19088
      },
      {
       "dakikaMs": 1762467120000,
       "birikimli": 28.71825
      },
      {
       "dakikaMs": 1762467180000,
       "birikimli": 29.12725
      },
      {
       "dakikaMs": 1762467240000,
       "birikimli": 29.19578
      },
      {
       "dakikaMs": 1762467300000,
       "birikimli": -0.39515999999999973
      },
      {
       "dakikaMs": 1762467360000,
       "birikimli": -16.34154
      },
      {
       "dakikaMs": 1762467420000,
       "birikimli": -15.827729999999999
      },
      {
       "dakikaMs": 1762467480000,
       "birikimli": -16.055799999999998
      },
      {
       "dakikaMs": 1762467540000,
       "birikimli": -16.72544
      },
      {
       "dakikaMs": 1762467600000,
       "birikimli": -16.88333
      },
      {
       "dakikaMs": 1762467660000,
       "birikimli": -15.46873
      },
      {
       "dakikaMs": 1762467720000,
       "birikimli": -14.02978
      },
      {
       "dakikaMs": 1762467780000,
       "birikimli": -15.137720000000002
      },
      {
       "dakikaMs": 1762467840000,
       "birikimli": -15.557320000000002
      },
      {
       "dakikaMs": 1762467900000,
       "birikimli": -17.647430000000004
      },
      {
       "dakikaMs": 1762467960000,
       "birikimli": -18.340080000000004
      },
      {
       "dakikaMs": 1762468020000,
       "birikimli": -17.479930000000003
      },
      {
       "dakikaMs": 1762468080000,
       "birikimli": -20.09259
      },
      {
       "dakikaMs": 1762468140000,
       "birikimli": -19.2192
      },
      {
       "dakikaMs": 1762468200000,
       "birikimli": -2.16783
      },
      {
       "dakikaMs": 1762468260000,
       "birikimli": -1.5415699999999997
      },
      {
       "dakikaMs": 1762468320000,
       "birikimli": 0.57294
      },
      {
       "dakikaMs": 1762468380000,
       "birikimli": 1.0534299999999996
      },
      {
       "dakikaMs": 1762468440000,
       "birikimli": 0.4185399999999997
      },
      {
       "dakikaMs": 1762468500000,
       "birikimli": 3.6812699999999996
      },
      {
       "dakikaMs": 1762468560000,
       "birikimli": 3.1102399999999997
      },
      {
       "dakikaMs": 1762468620000,
       "birikimli": 0.44845999999999986
      },
      {
       "dakikaMs": 1762468680000,
       "birikimli": -1.3666099999999997
      },
      {
       "dakikaMs": 1762468740000,
       "birikimli": -2.732589999999999
      },
      {
       "dakikaMs": 1762468800000,
       "birikimli": -0.5791799999999996
      },
      {
       "dakikaMs": 1762468860000,
       "birikimli": -6.94533
      },
      {
       "dakikaMs": 1762468920000,
       "birikimli": -6.69012
      },
      {
       "dakikaMs": 1762468980000,
       "birikimli": -7.99103
      },
      {
       "dakikaMs": 1762469040000,
       "birikimli": -10.7627
      },
      {
       "dakikaMs": 1762469100000,
       "birikimli": -1.2210499999999997
      },
      {
       "dakikaMs": 1762469160000,
       "birikimli": -0.08976999999999946
      },
      {
       "dakikaMs": 1762469220000,
       "birikimli": 1.3024800000000007
      },
      {
       "dakikaMs": 1762469280000,
       "birikimli": 2.0083800000000007
      },
      {
       "dakikaMs": 1762469340000,
       "birikimli": 0.5783800000000006
      },
      {
       "dakikaMs": 1762469400000,
       "birikimli": -3.982299999999999
      },
      {
       "dakikaMs": 1762469460000,
       "birikimli": -4.73124
      },
      {
       "dakikaMs": 1762469520000,
       "birikimli": -4.37679
      },
      {
       "dakikaMs": 1762469580000,
       "birikimli": -3.2762399999999996
      },
      {
       "dakikaMs": 1762469640000,
       "birikimli": -1.7531499999999995
      },
      {
       "dakikaMs": 1762469700000,
       "birikimli": -1.2702299999999995
      },
      {
       "dakikaMs": 1762469760000,
       "birikimli": 0.68754
      },
      {
       "dakikaMs": 1762469820000,
       "birikimli": 5.759500000000001
      },
      {
       "dakikaMs": 1762469880000,
       "birikimli": 2.4851300000000016
      },
      {
       "dakikaMs": 1762469940000,
       "birikimli": 2.6223500000000017
      },
      {
       "dakikaMs": 1762470000000,
       "birikimli": 0.4562800000000031
      },
      {
       "dakikaMs": 1762470060000,
       "birikimli": 10.824310000000002
      },
      {
       "dakikaMs": 1762470120000,
       "birikimli": 13.161780000000002
      },
      {
       "dakikaMs": 1762470180000,
       "birikimli": 0.5839599999999994
      },
      {
       "dakikaMs": 1762470240000,
       "birikimli": -13.904090000000002
      }
     ],
     "olusan": {
      "dakikaMs": 1762470300000,
      "birikimli": -26.91093
     },
     "hukumler": [],
     "pencere": {
      "W": 1762470000000,
      "dX": -0.0241921903157587,
      "pX": -0.6442231064689488,
      "alinan": 37.23001,
      "satilan": 39.07601999999999,
      "hacim": 76.30602999999999
     }
    },
    {
     "sembol": "ETHUSDT",
     "atr": 21.4,
     "mumlar": [],
     "serit": [
      {
       "dakikaMs": 1762469100000,
       "birikimli": 0
      },
      {
       "dakikaMs": 1762469160000,
       "birikimli": -40.2
      },
      {
       "dakikaMs": 1762469220000,
       "birikimli": -88.5
      },
      {
       "dakikaMs": 1762469280000,
       "birikimli": -120.4
      },
      {
       "dakikaMs": 1762469340000,
       "birikimli": -95.1
      },
      {
       "dakikaMs": 1762469400000,
       "birikimli": -130.7
      },
      {
       "dakikaMs": 1762469460000,
       "birikimli": -160.2
      },
      {
       "dakikaMs": 1762469520000,
       "birikimli": -149.9
      },
      {
       "dakikaMs": 1762469580000,
       "birikimli": -170.0
      },
      {
       "dakikaMs": 1762469640000,
       "birikimli": -188.3
      },
      {
       "dakikaMs": 1762469700000,
       "birikimli": -201.4
      },
      {
       "dakikaMs": 1762469760000,
       "birikimli": -199.0
      },
      {
       "dakikaMs": 1762469820000,
       "birikimli": -215.6
      },
      {
       "dakikaMs": 1762469880000,
       "birikimli": -230.1
      },
      {
       "dakikaMs": 1762469940000,
       "birikimli": -228.4
      }
     ],
     "olusan": null,
     "hukumler": [],
     "pencere": {
      "W": 1762470000000,
      "dX": 0.14360219601317267,
      "pX": -0.14859813084111387,
      "alinan": 538.7813,
      "satilan": 403.4717,
      "hacim": 942.2529999999999
     }
    },
    {
     "sembol": "SOLUSDT",
     "atr": 1.92,
     "mumlar": [],
     "serit": [
      {
       "dakikaMs": 1762469100000,
       "birikimli": 0
      },
      {
       "dakikaMs": 1762469160000,
       "birikimli": 210.0
      },
      {
       "dakikaMs": 1762469220000,
       "birikimli": 180.5
      },
      {
       "dakikaMs": 1762469280000,
       "birikimli": null
      },
      {
       "dakikaMs": 1762469340000,
       "birikimli": null
      },
      {
       "dakikaMs": 1762469400000,
       "birikimli": 320.4
      },
      {
       "dakikaMs": 1762469460000,
       "birikimli": 410.2
      },
      {
       "dakikaMs": 1762469520000,
       "birikimli": 380.0
      },
      {
       "dakikaMs": 1762469580000,
       "birikimli": 455.1
      },
      {
       "dakikaMs": 1762469640000,
       "birikimli": 490.7
      },
      {
       "dakikaMs": 1762469700000,
       "birikimli": 520.3
      },
      {
       "dakikaMs": 1762469760000,
       "birikimli": 515.8
      },
      {
       "dakikaMs": 1762469820000,
       "birikimli": 560.4
      },
      {
       "dakikaMs": 1762469880000,
       "birikimli": 590.2
      },
      {
       "dakikaMs": 1762469940000,
       "birikimli": 610.0
      }
     ],
     "olusan": null,
     "hukumler": [],
     "pencere": {
      "W": 1762470000000,
      "dX": -0.032685508953844374,
      "pX": -0.16145833333332713,
      "alinan": 19650.443000000003,
      "satilan": 20978.418,
      "hacim": 40628.861000000004
     }
    }
   ],
   "turlar": [
    {
     "id": "vitrin-tur-1",
     "sira": 1,
     "kalip": "akis",
     "durum": "SURESI_DOLDU",
     "sembol": "BTCUSDT",
     "aralik": "-",
     "acilisMumMs": null,
     "kapanisMumMs": null,
     "karar": {},
     "sonuc": null,
     "netP1x": null,
     "ucretP1x": 0,
     "oyuncuKarari": true,
     "kararAni": null,
     "kapatan": null,
     "sinyalId": null,
     "olusturuldu": "2026-11-06T20:00:00.000Z",
     "kapandi": null,
     "dolumlar": [],
     "gorunurDurum": {
      "etkinKart": null,
      "son": {
       "W": 1762468200000,
       "sym": "BTCUSDT",
       "secim": "H",
       "ol": {
        "dX": 0.142,
        "pX": 0.12,
        "alinan": 412.8,
        "satilan": 310.1,
        "atr": 412.75,
        "okuma": "A"
       },
       "isabet": false
      },
      "kartlar": [
       {
        "W": 1762465500000,
        "sym": "ETHUSDT",
        "durum": "KILITLI",
        "okuma": "D",
        "secim": "D",
        "isabet": true,
        "voidNeden": null
       },
       {
        "W": 1762466400000,
        "sym": "BTCUSDT",
        "durum": "SECILMEDI",
        "okuma": null,
        "secim": null,
        "isabet": null,
        "voidNeden": null
       },
       {
        "W": 1762467300000,
        "sym": "SOLUSDT",
        "durum": "VOID",
        "okuma": null,
        "secim": null,
        "isabet": null,
        "voidNeden": "nodata"
       },
       {
        "W": 1762468200000,
        "sym": "BTCUSDT",
        "durum": "KILITLI",
        "okuma": "A",
        "secim": "H",
        "isabet": false,
        "voidNeden": null
       },
       {
        "W": 1762469100000,
        "sym": "ETHUSDT",
        "durum": "VOID",
        "okuma": null,
        "secim": null,
        "isabet": null,
        "voidNeden": "offline"
       }
      ],
      "turYeri": null
     }
    }
   ]
  },
  "eszamanli": {
   "id": "vitrin-sefer",
   "dersId": "P18",
   "durum": "ACIK",
   "baslangicP1x": 0,
   "bakiyeP1x": 0,
   "hedefTur": 1,
   "bitenTur": 0,
   "acildi": "2026-11-06T20:00:00.000Z",
   "bitti": null,
   "karne": null,
   "araKarne": null,
   "siradakiTur": null,
   "p05Olcer": null,
   "p03Izleme": null,
   "p15Izleme": null,
   "p16Izleme": null,
   "p18Izleme": [
    {
     "sembol": "BTCUSDT",
     "atr": 177.3143478601722,
     "mumlar": [],
     "serit": [
      {
       "dakikaMs": 1762466700000,
       "birikimli": 17.15158
      },
      {
       "dakikaMs": 1762466760000,
       "birikimli": 19.86126
      },
      {
       "dakikaMs": 1762466820000,
       "birikimli": 23.59727
      },
      {
       "dakikaMs": 1762466880000,
       "birikimli": 26.50705
      },
      {
       "dakikaMs": 1762466940000,
       "birikimli": 28.72005
      },
      {
       "dakikaMs": 1762467000000,
       "birikimli": 27.51616
      },
      {
       "dakikaMs": 1762467060000,
       "birikimli": 28.19088
      },
      {
       "dakikaMs": 1762467120000,
       "birikimli": 28.71825
      },
      {
       "dakikaMs": 1762467180000,
       "birikimli": 29.12725
      },
      {
       "dakikaMs": 1762467240000,
       "birikimli": 29.19578
      },
      {
       "dakikaMs": 1762467300000,
       "birikimli": -0.39515999999999973
      },
      {
       "dakikaMs": 1762467360000,
       "birikimli": -16.34154
      },
      {
       "dakikaMs": 1762467420000,
       "birikimli": -15.827729999999999
      },
      {
       "dakikaMs": 1762467480000,
       "birikimli": -16.055799999999998
      },
      {
       "dakikaMs": 1762467540000,
       "birikimli": -16.72544
      },
      {
       "dakikaMs": 1762467600000,
       "birikimli": -16.88333
      },
      {
       "dakikaMs": 1762467660000,
       "birikimli": -15.46873
      },
      {
       "dakikaMs": 1762467720000,
       "birikimli": -14.02978
      },
      {
       "dakikaMs": 1762467780000,
       "birikimli": -15.137720000000002
      },
      {
       "dakikaMs": 1762467840000,
       "birikimli": -15.557320000000002
      },
      {
       "dakikaMs": 1762467900000,
       "birikimli": -17.647430000000004
      },
      {
       "dakikaMs": 1762467960000,
       "birikimli": -18.340080000000004
      },
      {
       "dakikaMs": 1762468020000,
       "birikimli": -17.479930000000003
      },
      {
       "dakikaMs": 1762468080000,
       "birikimli": -20.09259
      },
      {
       "dakikaMs": 1762468140000,
       "birikimli": -19.2192
      },
      {
       "dakikaMs": 1762468200000,
       "birikimli": -2.16783
      },
      {
       "dakikaMs": 1762468260000,
       "birikimli": -1.5415699999999997
      },
      {
       "dakikaMs": 1762468320000,
       "birikimli": 0.57294
      },
      {
       "dakikaMs": 1762468380000,
       "birikimli": 1.0534299999999996
      },
      {
       "dakikaMs": 1762468440000,
       "birikimli": 0.4185399999999997
      },
      {
       "dakikaMs": 1762468500000,
       "birikimli": 3.6812699999999996
      },
      {
       "dakikaMs": 1762468560000,
       "birikimli": 3.1102399999999997
      },
      {
       "dakikaMs": 1762468620000,
       "birikimli": 0.44845999999999986
      },
      {
       "dakikaMs": 1762468680000,
       "birikimli": -1.3666099999999997
      },
      {
       "dakikaMs": 1762468740000,
       "birikimli": -2.732589999999999
      },
      {
       "dakikaMs": 1762468800000,
       "birikimli": -0.5791799999999996
      },
      {
       "dakikaMs": 1762468860000,
       "birikimli": -6.94533
      },
      {
       "dakikaMs": 1762468920000,
       "birikimli": -6.69012
      },
      {
       "dakikaMs": 1762468980000,
       "birikimli": -7.99103
      },
      {
       "dakikaMs": 1762469040000,
       "birikimli": -10.7627
      },
      {
       "dakikaMs": 1762469100000,
       "birikimli": -1.2210499999999997
      },
      {
       "dakikaMs": 1762469160000,
       "birikimli": -0.08976999999999946
      },
      {
       "dakikaMs": 1762469220000,
       "birikimli": 1.3024800000000007
      },
      {
       "dakikaMs": 1762469280000,
       "birikimli": 2.0083800000000007
      },
      {
       "dakikaMs": 1762469340000,
       "birikimli": 0.5783800000000006
      },
      {
       "dakikaMs": 1762469400000,
       "birikimli": -3.982299999999999
      },
      {
       "dakikaMs": 1762469460000,
       "birikimli": -4.73124
      },
      {
       "dakikaMs": 1762469520000,
       "birikimli": -4.37679
      },
      {
       "dakikaMs": 1762469580000,
       "birikimli": -3.2762399999999996
      },
      {
       "dakikaMs": 1762469640000,
       "birikimli": -1.7531499999999995
      },
      {
       "dakikaMs": 1762469700000,
       "birikimli": -1.2702299999999995
      },
      {
       "dakikaMs": 1762469760000,
       "birikimli": 0.68754
      },
      {
       "dakikaMs": 1762469820000,
       "birikimli": 5.759500000000001
      },
      {
       "dakikaMs": 1762469880000,
       "birikimli": 2.4851300000000016
      },
      {
       "dakikaMs": 1762469940000,
       "birikimli": 2.6223500000000017
      },
      {
       "dakikaMs": 1762470000000,
       "birikimli": 0.4562800000000031
      },
      {
       "dakikaMs": 1762470060000,
       "birikimli": 10.824310000000002
      },
      {
       "dakikaMs": 1762470120000,
       "birikimli": 13.161780000000002
      },
      {
       "dakikaMs": 1762470180000,
       "birikimli": 0.5839599999999994
      },
      {
       "dakikaMs": 1762470240000,
       "birikimli": -13.904090000000002
      }
     ],
     "olusan": {
      "dakikaMs": 1762470300000,
      "birikimli": -26.91093
     },
     "hukumler": [],
     "pencere": {
      "W": 1762470000000,
      "dX": -0.0241921903157587,
      "pX": -0.6442231064689488,
      "alinan": 37.23001,
      "satilan": 39.07601999999999,
      "hacim": 76.30602999999999
     }
    },
    {
     "sembol": "ETHUSDT",
     "atr": 21.4,
     "mumlar": [],
     "serit": [
      {
       "dakikaMs": 1762469100000,
       "birikimli": 0
      },
      {
       "dakikaMs": 1762469160000,
       "birikimli": -40.2
      },
      {
       "dakikaMs": 1762469220000,
       "birikimli": -88.5
      },
      {
       "dakikaMs": 1762469280000,
       "birikimli": -120.4
      },
      {
       "dakikaMs": 1762469340000,
       "birikimli": -95.1
      },
      {
       "dakikaMs": 1762469400000,
       "birikimli": -130.7
      },
      {
       "dakikaMs": 1762469460000,
       "birikimli": -160.2
      },
      {
       "dakikaMs": 1762469520000,
       "birikimli": -149.9
      },
      {
       "dakikaMs": 1762469580000,
       "birikimli": -170.0
      },
      {
       "dakikaMs": 1762469640000,
       "birikimli": -188.3
      },
      {
       "dakikaMs": 1762469700000,
       "birikimli": -201.4
      },
      {
       "dakikaMs": 1762469760000,
       "birikimli": -199.0
      },
      {
       "dakikaMs": 1762469820000,
       "birikimli": -215.6
      },
      {
       "dakikaMs": 1762469880000,
       "birikimli": -230.1
      },
      {
       "dakikaMs": 1762469940000,
       "birikimli": -228.4
      }
     ],
     "olusan": null,
     "hukumler": [],
     "pencere": {
      "W": 1762470000000,
      "dX": 0.14360219601317267,
      "pX": -0.14859813084111387,
      "alinan": 538.7813,
      "satilan": 403.4717,
      "hacim": 942.2529999999999
     }
    },
    {
     "sembol": "SOLUSDT",
     "atr": 1.92,
     "mumlar": [],
     "serit": [
      {
       "dakikaMs": 1762469100000,
       "birikimli": 0
      },
      {
       "dakikaMs": 1762469160000,
       "birikimli": 210.0
      },
      {
       "dakikaMs": 1762469220000,
       "birikimli": 180.5
      },
      {
       "dakikaMs": 1762469280000,
       "birikimli": null
      },
      {
       "dakikaMs": 1762469340000,
       "birikimli": null
      },
      {
       "dakikaMs": 1762469400000,
       "birikimli": 320.4
      },
      {
       "dakikaMs": 1762469460000,
       "birikimli": 410.2
      },
      {
       "dakikaMs": 1762469520000,
       "birikimli": 380.0
      },
      {
       "dakikaMs": 1762469580000,
       "birikimli": 455.1
      },
      {
       "dakikaMs": 1762469640000,
       "birikimli": 490.7
      },
      {
       "dakikaMs": 1762469700000,
       "birikimli": 520.3
      },
      {
       "dakikaMs": 1762469760000,
       "birikimli": 515.8
      },
      {
       "dakikaMs": 1762469820000,
       "birikimli": 560.4
      },
      {
       "dakikaMs": 1762469880000,
       "birikimli": 590.2
      },
      {
       "dakikaMs": 1762469940000,
       "birikimli": 610.0
      }
     ],
     "olusan": null,
     "hukumler": [],
     "pencere": {
      "W": 1762470000000,
      "dX": -0.032685508953844374,
      "pX": -0.16145833333332713,
      "alinan": 19650.443000000003,
      "satilan": 20978.418,
      "hacim": 40628.861000000004
     }
    }
   ],
   "turlar": [
    {
     "id": "vitrin-tur-1",
     "sira": 1,
     "kalip": "akis",
     "durum": "ACIK",
     "sembol": "BTCUSDT",
     "aralik": "-",
     "acilisMumMs": null,
     "kapanisMumMs": null,
     "karar": {},
     "sonuc": null,
     "netP1x": null,
     "ucretP1x": 0,
     "oyuncuKarari": true,
     "kararAni": null,
     "kapatan": null,
     "sinyalId": null,
     "olusturuldu": "2026-11-06T20:00:00.000Z",
     "kapandi": null,
     "dolumlar": [],
     "gorunurDurum": {
      "etkinKart": null,
      "son": {
       "W": 1762468200000,
       "sym": "BTCUSDT",
       "secim": "H",
       "ol": {
        "dX": 0.142,
        "pX": 0.12,
        "alinan": 412.8,
        "satilan": 310.1,
        "atr": 412.75,
        "okuma": "A"
       },
       "isabet": false
      },
      "kartlar": [
       {
        "W": 1762465500000,
        "sym": "ETHUSDT",
        "durum": "KILITLI",
        "okuma": "D",
        "secim": "D",
        "isabet": true,
        "voidNeden": null
       },
       {
        "W": 1762466400000,
        "sym": "BTCUSDT",
        "durum": "SECILMEDI",
        "okuma": null,
        "secim": null,
        "isabet": null,
        "voidNeden": null
       },
       {
        "W": 1762467300000,
        "sym": "SOLUSDT",
        "durum": "VOID",
        "okuma": null,
        "secim": null,
        "isabet": null,
        "voidNeden": "nodata"
       },
       {
        "W": 1762468200000,
        "sym": "BTCUSDT",
        "durum": "KILITLI",
        "okuma": "A",
        "secim": "H",
        "isabet": false,
        "voidNeden": null
       }
      ],
      "turYeri": null
     }
    }
   ]
  }
 },
 "hatalar": {
  "eszamanli": {
   "_kaynak": "Server tur.service.ts turAc · ANLIK_DENEME tavanı → TrainHatasi('INVALID_DECISION', …, { neden: 'ESZAMANLI' }); gövde src/core/middlewares/error.ts biçimi; Server testi tests/sk/sk-train-k.test.ts:1299 [400, INVALID_DECISION, ESZAMANLI]",
   "status": 400,
   "govde": {
    "status": "error",
    "message": "The campaign changed while deciding; try again",
    "code": "INVALID_DECISION",
    "details": {
     "neden": "ESZAMANLI"
    }
   }
  }
 }
}
"""#
}
#endif

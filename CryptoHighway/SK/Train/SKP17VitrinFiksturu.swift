//
//  SKP17VitrinFiksturu.swift — I-P17a vitrin fikstürü (YALNIZ DEBUG). ÜRETİLİR: `tools/numbers/sk_p17_vitrin_fikstur.json`
//  bayt bayt (nöbet `sk_p17_kabul_ret_guard` R eşitliği sınar; dosya Server `DersDetayDtoSemasi` + `SeferDtoSemasi` +
//  `KabulRetGorunurDurumSemasi` + `KabulRetOnizlemeDtoSemasi` ile doğrulanır).
//

#if DEBUG
enum SKP17VitrinFiksturu {
    static let json = #"""
{
 "_not": "I-P17a vitrin (YALNIZ DEBUG `-sk_p17_vitrin -sk_p17_hal <hal>`): sk_p17_t9_fikstur.json yanıtlarından kurulur; sk_p17_vitrin_zod.ts Server DersDetayDtoSemasi + SeferDtoSemasi + KabulRetGorunurDurumSemasi + KabulRetOnizlemeDtoSemasi ile doğrular. Ara hâller plan §3 (on bir) + kart (kare 1 SKDersKarti). `taslak` vitrinin bıraktığı ham sürükleme (a · b · dokunus).",
 "ders": {
  "id": "P17",
  "baslik": "Accepted or rejected",
  "vaat": "Read a level. Price comes back to judge.",
  "kalip": "kabul-ret",
  "tur": "ALGI",
  "yol": null,
  "sure": null,
  "yayma": null,
  "turSuresi": null,
  "bitis": null,
  "okuma": null,
  "bolge": {
   "aralik": "1h",
   "enCok": 3
  },
  "tahmin": null,
  "mumSecimi": null,
  "adim": null,
  "itki": null,
  "aynaYeri": null,
  "akisKapsam": null,
  "kaynakIzleri": [
   "AT5HM347",
   "EP3Z3395",
   "FKM9T2E7",
   "SZGMA4E6"
  ],
  "oyuncuDurumu": "devam",
  "kosul": null,
  "sunucuAcar": false,
  "yeniSeferAcilis": null,
  "nasilCalisir": [
   "—"
  ],
  "sonucCumleleri": {},
  "sabitler": {
   "SYM": {
    "deger": "BTCUSDT",
    "kaynakIzi": "FKM9T2E7"
   },
   "IV": {
    "deger": "1h",
    "kaynakIzi": "EP3Z3395"
   },
   "IVMS": {
    "deger": 3600000,
    "kaynakIzi": "EP3Z3395"
   },
   "NK": {
    "deger": 119,
    "kaynakIzi": "EP3Z3395"
   },
   "IV4": {
    "deger": "4h",
    "kaynakIzi": "EP3Z3395"
   },
   "NK4": {
    "deger": 89,
    "kaynakIzi": "EP3Z3395"
   },
   "K": {
    "deger": 6,
    "kaynakIzi": "EP3Z3395"
   },
   "AWAY": {
    "deger": 1,
    "kaynakIzi": "EP3Z3395"
   },
   "MAXZ": {
    "deger": 3,
    "kaynakIzi": "EP3Z3395"
   },
   "EXPIRE": {
    "deger": 259200000,
    "kaynakIzi": "EP3Z3395"
   },
   "MINGAP": {
    "deger": 0.25,
    "kaynakIzi": "EP3Z3395"
   },
   "MINH": {
    "deger": 0.1,
    "kaynakIzi": "EP3Z3395"
   },
   "MAXH": {
    "deger": 2,
    "kaynakIzi": "EP3Z3395"
   },
   "TAPH": {
    "deger": 0.25,
    "kaynakIzi": "EP3Z3395"
   },
   "FAR": {
    "deger": 4,
    "kaynakIzi": "EP3Z3395"
   },
   "WICKY": {
    "deger": 0.6,
    "kaynakIzi": "EP3Z3395"
   },
   "MANY": {
    "deger": 3,
    "kaynakIzi": "EP3Z3395"
   },
   "ATRN": {
    "deger": 14,
    "kaynakIzi": "AT5HM347"
   },
   "IDLE_BELL_MS": {
    "deger": 604800000,
    "kaynakIzi": "SZGMA4E6"
   },
   "IDLE_CLOSE_MS": {
    "deger": 1209600000,
    "kaynakIzi": "SZGMA4E6"
   }
  }
 },
 "haller": {
  "yukleniyor": {
   "sefer": {
    "id": "vitrin-sefer",
    "dersId": "P17",
    "durum": "ACIK",
    "baslangicP1x": 0,
    "bakiyeP1x": 0,
    "hedefTur": 1,
    "bitenTur": 0,
    "acildi": "2026-11-06T20:00:00.000Z",
    "bitti": null,
    "turlar": [],
    "karne": null,
    "araKarne": null,
    "siradakiTur": null,
    "p05Olcer": null,
    "p03Izleme": null,
    "p15Izleme": null,
    "p16Izleme": null,
    "p18Izleme": null
   },
   "onizleme": null,
   "taslak": null
  },
  "cevrimdisi": {
   "sefer": {
    "id": "vitrin-sefer",
    "dersId": "P17",
    "durum": "ACIK",
    "baslangicP1x": 0,
    "bakiyeP1x": 0,
    "hedefTur": 1,
    "bitenTur": 0,
    "acildi": "2026-11-06T20:00:00.000Z",
    "bitti": null,
    "turlar": [
     {
      "id": "vitrin-tur-1",
      "sira": 1,
      "kalip": "kabul-ret",
      "durum": "ACIK",
      "sembol": "BTCUSDT",
      "aralik": "1m",
      "acilisMumMs": null,
      "kapanisMumMs": null,
      "karar": {
       "cizim": {
        "a": 97150.0,
        "b": 97420.5,
        "dokunus": false
       },
       "okuma": "RET"
      },
      "sonuc": null,
      "netP1x": null,
      "ucretP1x": 0,
      "oyuncuKarari": true,
      "kararAni": "2026-11-07T00:00:00.000Z",
      "kapatan": null,
      "sinyalId": null,
      "olusturuldu": "2026-11-07T00:00:00.000Z",
      "kapandi": null,
      "dolumlar": [],
      "gorunurDurum": {
       "bolgeler": [
        {
         "id": "kr-1",
         "n": 1,
         "round": 1,
         "y0": 75149.11,
         "y1": 75358.35,
         "side": "S",
         "st": "wait",
         "okuma": "RET",
         "ol": {
          "fitil": 0.62,
          "govde1": 3,
          "govde4": 1,
          "ziyaret": 2
         },
         "lockT": 1762473600000,
         "bitisMs": 1762732800000,
         "touchT": null,
         "resT": null,
         "closes": null,
         "lockP": 76000.08,
         "touchP": null,
         "atr": 319.28,
         "wAtr": 0.66,
         "dAtr": 2.04,
         "best": null,
         "bestAtr": null,
         "tutmaEsigi": 75676.85,
         "kirilmaKapanisi": 75149.11,
         "puanMumu": 6,
         "uzaklik": {
          "fiyat": 641.73,
          "atr": 2.01
         },
         "dogru": null,
         "olay": null
        },
        {
         "id": "kr-2",
         "n": 2,
         "round": 1,
         "y0": 76657.51,
         "y1": 76874.1,
         "side": "R",
         "st": "eval",
         "okuma": "KABUL",
         "ol": {
          "fitil": null,
          "govde1": 0,
          "govde4": 0,
          "ziyaret": 1
         },
         "lockT": 1762473600000,
         "bitisMs": null,
         "touchT": 1762480800000,
         "resT": null,
         "closes": 2,
         "lockP": 76000.08,
         "touchP": 76661.76,
         "atr": 319.28,
         "wAtr": 0.66,
         "dAtr": 2.04,
         "best": 93.13,
         "bestAtr": 0.29,
         "tutmaEsigi": 76338.23,
         "kirilmaKapanisi": 76874.1,
         "puanMumu": 6,
         "uzaklik": null,
         "dogru": null,
         "olay": {
          "anahtar": "train:p04.olay.degdi",
          "degerler": {
           "p1": {
            "tur": "metin",
            "deger": "R2",
            "ondalik": 0
           },
           "p2": {
            "tur": "fiyat",
            "deger": 76661.76,
            "ondalik": 2
           },
           "p3": {
            "tur": "sayi",
            "deger": 6,
            "ondalik": 0
           }
          }
         }
        }
       ],
       "kayitBekleniyor": false,
       "sayac": {
        "acik": 2,
        "puanlanan": 0,
        "dogru": 0,
        "serbest": 1
       },
       "atr": null,
       "turYeri": {
        "turNo": 1,
        "yer": 2
       },
       "canli": null
      }
     }
    ],
    "karne": null,
    "araKarne": null,
    "siradakiTur": null,
    "p05Olcer": null,
    "p03Izleme": null,
    "p15Izleme": null,
    "p16Izleme": null,
    "p18Izleme": null
   },
   "onizleme": {
    "kalip": "kabul-ret",
    "canli": null,
    "atr": null,
    "kilitAcik": false,
    "neden": "OFFLINE",
    "serbest": 3,
    "taslak": null
   },
   "taslak": null
  },
  "hazir-degil": {
   "sefer": {
    "id": "vitrin-sefer",
    "dersId": "P17",
    "durum": "ACIK",
    "baslangicP1x": 0,
    "bakiyeP1x": 0,
    "hedefTur": 1,
    "bitenTur": 0,
    "acildi": "2026-11-06T20:00:00.000Z",
    "bitti": null,
    "turlar": [],
    "karne": null,
    "araKarne": null,
    "siradakiTur": null,
    "p05Olcer": null,
    "p03Izleme": null,
    "p15Izleme": null,
    "p16Izleme": null,
    "p18Izleme": null
   },
   "onizleme": {
    "kalip": "kabul-ret",
    "canli": {
     "fiyat": 76318.7,
     "zamanMs": 1762477200000
    },
    "atr": null,
    "kilitAcik": false,
    "neden": "HAZIR_DEGIL",
    "serbest": 3,
    "taslak": null
   },
   "taslak": null
  },
  "bos": {
   "sefer": {
    "id": "vitrin-sefer",
    "dersId": "P17",
    "durum": "ACIK",
    "baslangicP1x": 0,
    "bakiyeP1x": 0,
    "hedefTur": 1,
    "bitenTur": 0,
    "acildi": "2026-11-06T20:00:00.000Z",
    "bitti": null,
    "turlar": [],
    "karne": null,
    "araKarne": null,
    "siradakiTur": null,
    "p05Olcer": null,
    "p03Izleme": null,
    "p15Izleme": null,
    "p16Izleme": null,
    "p18Izleme": null
   },
   "onizleme": {
    "kalip": "kabul-ret",
    "canli": {
     "fiyat": 76318.7,
     "zamanMs": 1762477200000
    },
    "atr": 319.28,
    "kilitAcik": true,
    "neden": null,
    "serbest": 3,
    "taslak": null
   },
   "taslak": null
  },
  "taslak": {
   "sefer": {
    "id": "vitrin-sefer",
    "dersId": "P17",
    "durum": "ACIK",
    "baslangicP1x": 0,
    "bakiyeP1x": 0,
    "hedefTur": 1,
    "bitenTur": 0,
    "acildi": "2026-11-06T20:00:00.000Z",
    "bitti": null,
    "turlar": [],
    "karne": null,
    "araKarne": null,
    "siradakiTur": null,
    "p05Olcer": null,
    "p03Izleme": null,
    "p15Izleme": null,
    "p16Izleme": null,
    "p18Izleme": null
   },
   "onizleme": {
    "kalip": "kabul-ret",
    "canli": {
     "fiyat": 76318.7,
     "zamanMs": 1762477200000
    },
    "atr": 319.28,
    "kilitAcik": true,
    "neden": null,
    "serbest": 3,
    "taslak": {
     "y0": 75149.11,
     "y1": 75358.35,
     "side": "S",
     "wAtr": 0.66,
     "dAtr": 2.04,
     "ret": null
    }
   },
   "taslak": {
    "a": 97150.0,
    "b": 97420.5,
    "dokunus": false
   }
  },
  "ret": {
   "sefer": {
    "id": "vitrin-sefer",
    "dersId": "P17",
    "durum": "ACIK",
    "baslangicP1x": 0,
    "bakiyeP1x": 0,
    "hedefTur": 1,
    "bitenTur": 0,
    "acildi": "2026-11-06T20:00:00.000Z",
    "bitti": null,
    "turlar": [
     {
      "id": "vitrin-tur-1",
      "sira": 1,
      "kalip": "kabul-ret",
      "durum": "ACIK",
      "sembol": "BTCUSDT",
      "aralik": "1m",
      "acilisMumMs": null,
      "kapanisMumMs": null,
      "karar": {
       "cizim": {
        "a": 97150.0,
        "b": 97420.5,
        "dokunus": false
       },
       "okuma": "RET"
      },
      "sonuc": null,
      "netP1x": null,
      "ucretP1x": 0,
      "oyuncuKarari": true,
      "kararAni": "2026-11-07T00:00:00.000Z",
      "kapatan": null,
      "sinyalId": null,
      "olusturuldu": "2026-11-07T00:00:00.000Z",
      "kapandi": null,
      "dolumlar": [],
      "gorunurDurum": {
       "bolgeler": [
        {
         "id": "kr-1",
         "n": 1,
         "round": 1,
         "y0": 75149.11,
         "y1": 75358.35,
         "side": "S",
         "st": "wait",
         "okuma": "RET",
         "ol": {
          "fitil": 0.62,
          "govde1": 3,
          "govde4": 1,
          "ziyaret": 2
         },
         "lockT": 1762473600000,
         "bitisMs": 1762732800000,
         "touchT": null,
         "resT": null,
         "closes": null,
         "lockP": 76000.08,
         "touchP": null,
         "atr": 319.28,
         "wAtr": 0.66,
         "dAtr": 2.04,
         "best": null,
         "bestAtr": null,
         "tutmaEsigi": 75676.85,
         "kirilmaKapanisi": 75149.11,
         "puanMumu": 6,
         "uzaklik": {
          "fiyat": 641.73,
          "atr": 2.01
         },
         "dogru": null,
         "olay": null
        }
       ],
       "kayitBekleniyor": false,
       "sayac": {
        "acik": 1,
        "puanlanan": 0,
        "dogru": 0,
        "serbest": 2
       },
       "atr": 319.28,
       "turYeri": {
        "turNo": 1,
        "yer": 1
       },
       "canli": {
        "fiyat": 76318.7,
        "zamanMs": 1762477200000
       }
      }
     }
    ],
    "karne": null,
    "araKarne": null,
    "siradakiTur": null,
    "p05Olcer": null,
    "p03Izleme": null,
    "p15Izleme": null,
    "p16Izleme": null,
    "p18Izleme": null
   },
   "onizleme": {
    "kalip": "kabul-ret",
    "canli": {
     "fiyat": 76318.7,
     "zamanMs": 1762477200000
    },
    "atr": 319.28,
    "kilitAcik": true,
    "neden": null,
    "serbest": 2,
    "taslak": {
     "y0": 75149.11,
     "y1": 75358.35,
     "side": "R",
     "wAtr": 0.66,
     "dAtr": 2.04,
     "ret": "ZIYARET_YOK"
    }
   },
   "taslak": {
    "a": 97150.0,
    "b": 97420.5,
    "dokunus": false
   }
  },
  "bekliyor": {
   "sefer": {
    "id": "vitrin-sefer",
    "dersId": "P17",
    "durum": "ACIK",
    "baslangicP1x": 0,
    "bakiyeP1x": 0,
    "hedefTur": 1,
    "bitenTur": 0,
    "acildi": "2026-11-06T20:00:00.000Z",
    "bitti": null,
    "turlar": [
     {
      "id": "vitrin-tur-1",
      "sira": 1,
      "kalip": "kabul-ret",
      "durum": "ACIK",
      "sembol": "BTCUSDT",
      "aralik": "1m",
      "acilisMumMs": null,
      "kapanisMumMs": null,
      "karar": {
       "cizim": {
        "a": 97150.0,
        "b": 97420.5,
        "dokunus": false
       },
       "okuma": "RET"
      },
      "sonuc": null,
      "netP1x": null,
      "ucretP1x": 0,
      "oyuncuKarari": true,
      "kararAni": "2026-11-07T00:00:00.000Z",
      "kapatan": null,
      "sinyalId": null,
      "olusturuldu": "2026-11-07T00:00:00.000Z",
      "kapandi": null,
      "dolumlar": [],
      "gorunurDurum": {
       "bolgeler": [
        {
         "id": "kr-1",
         "n": 1,
         "round": 1,
         "y0": 75149.11,
         "y1": 75358.35,
         "side": "S",
         "st": "wait",
         "okuma": "RET",
         "ol": {
          "fitil": 0.62,
          "govde1": 3,
          "govde4": 1,
          "ziyaret": 2
         },
         "lockT": 1762473600000,
         "bitisMs": 1762732800000,
         "touchT": null,
         "resT": null,
         "closes": null,
         "lockP": 76000.08,
         "touchP": null,
         "atr": 319.28,
         "wAtr": 0.66,
         "dAtr": 2.04,
         "best": null,
         "bestAtr": null,
         "tutmaEsigi": 75676.85,
         "kirilmaKapanisi": 75149.11,
         "puanMumu": 6,
         "uzaklik": {
          "fiyat": 641.73,
          "atr": 2.01
         },
         "dogru": null,
         "olay": null
        }
       ],
       "kayitBekleniyor": false,
       "sayac": {
        "acik": 1,
        "puanlanan": 0,
        "dogru": 0,
        "serbest": 2
       },
       "atr": 319.28,
       "turYeri": {
        "turNo": 1,
        "yer": 1
       },
       "canli": {
        "fiyat": 76318.7,
        "zamanMs": 1762477200000
       }
      }
     }
    ],
    "karne": null,
    "araKarne": null,
    "siradakiTur": null,
    "p05Olcer": null,
    "p03Izleme": null,
    "p15Izleme": null,
    "p16Izleme": null,
    "p18Izleme": null
   },
   "onizleme": {
    "kalip": "kabul-ret",
    "canli": {
     "fiyat": 76318.7,
     "zamanMs": 1762477200000
    },
    "atr": 319.28,
    "kilitAcik": true,
    "neden": null,
    "serbest": 2,
    "taslak": null
   },
   "taslak": null
  },
  "puanlaniyor": {
   "sefer": {
    "id": "vitrin-sefer",
    "dersId": "P17",
    "durum": "ACIK",
    "baslangicP1x": 0,
    "bakiyeP1x": 0,
    "hedefTur": 1,
    "bitenTur": 0,
    "acildi": "2026-11-06T20:00:00.000Z",
    "bitti": null,
    "turlar": [
     {
      "id": "vitrin-tur-1",
      "sira": 1,
      "kalip": "kabul-ret",
      "durum": "ACIK",
      "sembol": "BTCUSDT",
      "aralik": "1m",
      "acilisMumMs": null,
      "kapanisMumMs": null,
      "karar": {
       "cizim": {
        "a": 97150.0,
        "b": 97420.5,
        "dokunus": false
       },
       "okuma": "RET"
      },
      "sonuc": null,
      "netP1x": null,
      "ucretP1x": 0,
      "oyuncuKarari": true,
      "kararAni": "2026-11-07T00:00:00.000Z",
      "kapatan": null,
      "sinyalId": null,
      "olusturuldu": "2026-11-07T00:00:00.000Z",
      "kapandi": null,
      "dolumlar": [],
      "gorunurDurum": {
       "bolgeler": [
        {
         "id": "kr-1",
         "n": 1,
         "round": 1,
         "y0": 75149.11,
         "y1": 75358.35,
         "side": "S",
         "st": "wait",
         "okuma": "RET",
         "ol": {
          "fitil": 0.62,
          "govde1": 3,
          "govde4": 1,
          "ziyaret": 2
         },
         "lockT": 1762473600000,
         "bitisMs": 1762732800000,
         "touchT": null,
         "resT": null,
         "closes": null,
         "lockP": 76000.08,
         "touchP": null,
         "atr": 319.28,
         "wAtr": 0.66,
         "dAtr": 2.04,
         "best": null,
         "bestAtr": null,
         "tutmaEsigi": 75676.85,
         "kirilmaKapanisi": 75149.11,
         "puanMumu": 6,
         "uzaklik": {
          "fiyat": 641.73,
          "atr": 2.01
         },
         "dogru": null,
         "olay": null
        },
        {
         "id": "kr-2",
         "n": 2,
         "round": 1,
         "y0": 76657.51,
         "y1": 76874.1,
         "side": "R",
         "st": "eval",
         "okuma": "KABUL",
         "ol": {
          "fitil": null,
          "govde1": 0,
          "govde4": 0,
          "ziyaret": 1
         },
         "lockT": 1762473600000,
         "bitisMs": null,
         "touchT": 1762480800000,
         "resT": null,
         "closes": 2,
         "lockP": 76000.08,
         "touchP": 76661.76,
         "atr": 319.28,
         "wAtr": 0.66,
         "dAtr": 2.04,
         "best": 93.13,
         "bestAtr": 0.29,
         "tutmaEsigi": 76338.23,
         "kirilmaKapanisi": 76874.1,
         "puanMumu": 6,
         "uzaklik": null,
         "dogru": null,
         "olay": {
          "anahtar": "train:p04.olay.degdi",
          "degerler": {
           "p1": {
            "tur": "metin",
            "deger": "R2",
            "ondalik": 0
           },
           "p2": {
            "tur": "fiyat",
            "deger": 76661.76,
            "ondalik": 2
           },
           "p3": {
            "tur": "sayi",
            "deger": 6,
            "ondalik": 0
           }
          }
         }
        }
       ],
       "kayitBekleniyor": false,
       "sayac": {
        "acik": 2,
        "puanlanan": 0,
        "dogru": 0,
        "serbest": 1
       },
       "atr": 319.28,
       "turYeri": {
        "turNo": 1,
        "yer": 2
       },
       "canli": {
        "fiyat": 76318.7,
        "zamanMs": 1762477200000
       }
      }
     }
    ],
    "karne": null,
    "araKarne": null,
    "siradakiTur": null,
    "p05Olcer": null,
    "p03Izleme": null,
    "p15Izleme": null,
    "p16Izleme": null,
    "p18Izleme": null
   },
   "onizleme": {
    "kalip": "kabul-ret",
    "canli": {
     "fiyat": 76318.7,
     "zamanMs": 1762477200000
    },
    "atr": 319.28,
    "kilitAcik": true,
    "neden": null,
    "serbest": 1,
    "taslak": null
   },
   "taslak": null
  },
  "kayit": {
   "sefer": {
    "id": "vitrin-sefer",
    "dersId": "P17",
    "durum": "ACIK",
    "baslangicP1x": 0,
    "bakiyeP1x": 0,
    "hedefTur": 1,
    "bitenTur": 0,
    "acildi": "2026-11-06T20:00:00.000Z",
    "bitti": null,
    "turlar": [
     {
      "id": "vitrin-tur-1",
      "sira": 1,
      "kalip": "kabul-ret",
      "durum": "ACIK",
      "sembol": "BTCUSDT",
      "aralik": "1m",
      "acilisMumMs": null,
      "kapanisMumMs": null,
      "karar": {
       "cizim": {
        "a": 97150.0,
        "b": 97420.5,
        "dokunus": false
       },
       "okuma": "RET"
      },
      "sonuc": null,
      "netP1x": null,
      "ucretP1x": 0,
      "oyuncuKarari": true,
      "kararAni": "2026-11-07T00:00:00.000Z",
      "kapatan": null,
      "sinyalId": null,
      "olusturuldu": "2026-11-07T00:00:00.000Z",
      "kapandi": null,
      "dolumlar": [],
      "gorunurDurum": {
       "bolgeler": [
        {
         "id": "kr-1",
         "n": 1,
         "round": 1,
         "y0": 75149.11,
         "y1": 75358.35,
         "side": "S",
         "st": "wait",
         "okuma": "RET",
         "ol": {
          "fitil": 0.62,
          "govde1": 3,
          "govde4": 1,
          "ziyaret": 2
         },
         "lockT": 1762473600000,
         "bitisMs": 1762732800000,
         "touchT": null,
         "resT": null,
         "closes": null,
         "lockP": 76000.08,
         "touchP": null,
         "atr": 319.28,
         "wAtr": 0.66,
         "dAtr": 2.04,
         "best": null,
         "bestAtr": null,
         "tutmaEsigi": 75676.85,
         "kirilmaKapanisi": 75149.11,
         "puanMumu": 6,
         "uzaklik": {
          "fiyat": 641.73,
          "atr": 2.01
         },
         "dogru": null,
         "olay": null
        },
        {
         "id": "kr-2",
         "n": 2,
         "round": 1,
         "y0": 76657.51,
         "y1": 76874.1,
         "side": "R",
         "st": "eval",
         "okuma": "KABUL",
         "ol": {
          "fitil": null,
          "govde1": 0,
          "govde4": 0,
          "ziyaret": 1
         },
         "lockT": 1762473600000,
         "bitisMs": null,
         "touchT": 1762480800000,
         "resT": null,
         "closes": 2,
         "lockP": 76000.08,
         "touchP": 76661.76,
         "atr": 319.28,
         "wAtr": 0.66,
         "dAtr": 2.04,
         "best": 93.13,
         "bestAtr": 0.29,
         "tutmaEsigi": 76338.23,
         "kirilmaKapanisi": 76874.1,
         "puanMumu": 6,
         "uzaklik": null,
         "dogru": null,
         "olay": {
          "anahtar": "train:p04.olay.degdi",
          "degerler": {
           "p1": {
            "tur": "metin",
            "deger": "R2",
            "ondalik": 0
           },
           "p2": {
            "tur": "fiyat",
            "deger": 76661.76,
            "ondalik": 2
           },
           "p3": {
            "tur": "sayi",
            "deger": 6,
            "ondalik": 0
           }
          }
         }
        }
       ],
       "kayitBekleniyor": true,
       "sayac": {
        "acik": 2,
        "puanlanan": 0,
        "dogru": 0,
        "serbest": 1
       },
       "atr": 319.28,
       "turYeri": {
        "turNo": 1,
        "yer": 2
       },
       "canli": {
        "fiyat": 76318.7,
        "zamanMs": 1762477200000
       }
      }
     }
    ],
    "karne": null,
    "araKarne": null,
    "siradakiTur": null,
    "p05Olcer": null,
    "p03Izleme": null,
    "p15Izleme": null,
    "p16Izleme": null,
    "p18Izleme": null
   },
   "onizleme": {
    "kalip": "kabul-ret",
    "canli": {
     "fiyat": 76318.7,
     "zamanMs": 1762477200000
    },
    "atr": 319.28,
    "kilitAcik": true,
    "neden": null,
    "serbest": 1,
    "taslak": null
   },
   "taslak": null
  },
  "void": {
   "sefer": {
    "id": "vitrin-sefer",
    "dersId": "P17",
    "durum": "ACIK",
    "baslangicP1x": 0,
    "bakiyeP1x": 0,
    "hedefTur": 1,
    "bitenTur": 0,
    "acildi": "2026-11-06T20:00:00.000Z",
    "bitti": null,
    "turlar": [
     {
      "id": "vitrin-tur-1",
      "sira": 1,
      "kalip": "kabul-ret",
      "durum": "ACIK",
      "sembol": "BTCUSDT",
      "aralik": "1m",
      "acilisMumMs": null,
      "kapanisMumMs": null,
      "karar": {
       "cizim": {
        "a": 97150.0,
        "b": 97420.5,
        "dokunus": false
       },
       "okuma": "RET"
      },
      "sonuc": null,
      "netP1x": null,
      "ucretP1x": 0,
      "oyuncuKarari": true,
      "kararAni": "2026-11-07T00:00:00.000Z",
      "kapatan": null,
      "sinyalId": null,
      "olusturuldu": "2026-11-07T00:00:00.000Z",
      "kapandi": null,
      "dolumlar": [],
      "gorunurDurum": {
       "bolgeler": [
        {
         "id": "kr-1",
         "n": 1,
         "round": 1,
         "y0": 75149.11,
         "y1": 75358.35,
         "side": "S",
         "st": "wait",
         "okuma": "RET",
         "ol": {
          "fitil": 0.62,
          "govde1": 3,
          "govde4": 1,
          "ziyaret": 2
         },
         "lockT": 1762473600000,
         "bitisMs": 1762732800000,
         "touchT": null,
         "resT": null,
         "closes": null,
         "lockP": 76000.08,
         "touchP": null,
         "atr": 319.28,
         "wAtr": 0.66,
         "dAtr": 2.04,
         "best": null,
         "bestAtr": null,
         "tutmaEsigi": 75676.85,
         "kirilmaKapanisi": 75149.11,
         "puanMumu": 6,
         "uzaklik": {
          "fiyat": 641.73,
          "atr": 2.01
         },
         "dogru": null,
         "olay": null
        },
        {
         "id": "kr-3",
         "n": 2,
         "round": 1,
         "y0": 75149.11,
         "y1": 75358.35,
         "side": "S",
         "st": "void",
         "okuma": "KABUL",
         "ol": {
          "fitil": 0.62,
          "govde1": 3,
          "govde4": 1,
          "ziyaret": 2
         },
         "lockT": 1762473600000,
         "bitisMs": null,
         "touchT": 1762480800000,
         "resT": 1762484400000,
         "closes": null,
         "lockP": 76000.08,
         "touchP": 75342.49,
         "atr": 319.28,
         "wAtr": 0.66,
         "dAtr": 2.04,
         "best": null,
         "bestAtr": null,
         "tutmaEsigi": 75676.85,
         "kirilmaKapanisi": 75149.11,
         "puanMumu": 6,
         "uzaklik": null,
         "dogru": null,
         "olay": {
          "anahtar": "train:p17.olay.void",
          "degerler": {
           "p1": {
            "tur": "metin",
            "deger": "S2",
            "ondalik": 0
           }
          }
         }
        }
       ],
       "kayitBekleniyor": false,
       "sayac": {
        "acik": 1,
        "puanlanan": 0,
        "dogru": 0,
        "serbest": 1
       },
       "atr": 319.28,
       "turYeri": {
        "turNo": 1,
        "yer": 2
       },
       "canli": {
        "fiyat": 76318.7,
        "zamanMs": 1762477200000
       }
      }
     }
    ],
    "karne": null,
    "araKarne": null,
    "siradakiTur": null,
    "p05Olcer": null,
    "p03Izleme": null,
    "p15Izleme": null,
    "p16Izleme": null,
    "p18Izleme": null
   },
   "onizleme": {
    "kalip": "kabul-ret",
    "canli": {
     "fiyat": 76318.7,
     "zamanMs": 1762477200000
    },
    "atr": 319.28,
    "kilitAcik": true,
    "neden": null,
    "serbest": 1,
    "taslak": null
   },
   "taslak": null
  },
  "tur-bitti": {
   "sefer": {
    "id": "vitrin-sefer",
    "dersId": "P17",
    "durum": "BITTI",
    "baslangicP1x": 0,
    "bakiyeP1x": 0,
    "hedefTur": 1,
    "bitenTur": 1,
    "acildi": "2026-11-06T20:00:00.000Z",
    "bitti": "2026-11-07T06:00:00.000Z",
    "turlar": [
     {
      "id": "vitrin-tur-1",
      "sira": 1,
      "kalip": "kabul-ret",
      "durum": "KAPANDI",
      "sembol": "BTCUSDT",
      "aralik": "1m",
      "acilisMumMs": null,
      "kapanisMumMs": null,
      "karar": {
       "cizim": {
        "a": 97150.0,
        "b": 97420.5,
        "dokunus": false
       },
       "okuma": "RET"
      },
      "sonuc": {
       "okunan": 3,
       "ulasti": 2,
       "dogru": {
        "a": 1,
        "b": 2
       },
       "retDondu": {
        "a": 1,
        "b": 2
       },
       "kabulDonmedi": {
        "a": 0,
        "b": 0
       },
       "kilitAtrOrt": 412.75,
       "void": {
        "n": 1
       },
       "kapandi": true,
       "bolgeKayitlari": [
        {
         "id": "kr-1",
         "n": 1,
         "round": 1,
         "y0": 75149.11,
         "y1": 75358.35,
         "side": "S",
         "st": "held",
         "okuma": "RET",
         "ol": {
          "fitil": 0.62,
          "govde1": 3,
          "govde4": 1,
          "ziyaret": 2
         },
         "lockT": 1762473600000,
         "bitisMs": null,
         "touchT": 1762480800000,
         "resT": 1762491600000,
         "closes": 3,
         "lockP": 76000.08,
         "touchP": 75356.42,
         "atr": 319.28,
         "wAtr": 0.66,
         "dAtr": 2.04,
         "best": 332.78,
         "bestAtr": 1.04,
         "tutmaEsigi": 75676.85,
         "kirilmaKapanisi": 75149.11,
         "puanMumu": 6,
         "uzaklik": null,
         "dogru": true,
         "olay": {
          "anahtar": "train:p17.olay.held",
          "degerler": {
           "p1": {
            "tur": "fiyat",
            "deger": 75149.11,
            "ondalik": 2
           }
          }
         }
        },
        {
         "id": "kr-2",
         "n": 2,
         "round": 1,
         "y0": 76657.51,
         "y1": 76874.1,
         "side": "R",
         "st": "broken",
         "okuma": "RET",
         "ol": {
          "fitil": 0.62,
          "govde1": 3,
          "govde4": 1,
          "ziyaret": 2
         },
         "lockT": 1762473600000,
         "bitisMs": null,
         "touchT": 1762480800000,
         "resT": 1762495200000,
         "closes": 4,
         "lockP": 76000.08,
         "touchP": 76661.76,
         "atr": 319.28,
         "wAtr": 0.66,
         "dAtr": 2.04,
         "best": 46.41,
         "bestAtr": 0.14,
         "tutmaEsigi": 75676.85,
         "kirilmaKapanisi": 75149.11,
         "puanMumu": 6,
         "uzaklik": null,
         "dogru": false,
         "olay": {
          "anahtar": "train:p17.olay.broken",
          "degerler": {
           "p1": {
            "tur": "fiyat",
            "deger": 76657.51,
            "ondalik": 2
           }
          }
         }
        },
        {
         "id": "kr-3",
         "n": 3,
         "round": 1,
         "y0": 75149.11,
         "y1": 75358.35,
         "side": "S",
         "st": "void",
         "okuma": "KABUL",
         "ol": {
          "fitil": 0.62,
          "govde1": 3,
          "govde4": 1,
          "ziyaret": 2
         },
         "lockT": 1762473600000,
         "bitisMs": null,
         "touchT": 1762480800000,
         "resT": 1762484400000,
         "closes": null,
         "lockP": 76000.08,
         "touchP": 75342.49,
         "atr": 319.28,
         "wAtr": 0.66,
         "dAtr": 2.04,
         "best": null,
         "bestAtr": null,
         "tutmaEsigi": 75676.85,
         "kirilmaKapanisi": 75149.11,
         "puanMumu": 6,
         "uzaklik": null,
         "dogru": null,
         "olay": {
          "anahtar": "train:p17.olay.void",
          "degerler": {
           "p1": {
            "tur": "fiyat",
            "deger": 75149.11,
            "ondalik": 2
           }
          }
         }
        }
       ]
      },
      "netP1x": 0,
      "ucretP1x": 0,
      "oyuncuKarari": true,
      "kararAni": "2026-11-07T00:00:00.000Z",
      "kapatan": "SUNUCU",
      "sinyalId": null,
      "olusturuldu": "2026-11-07T00:00:00.000Z",
      "kapandi": "2026-11-07T06:00:00.000Z",
      "dolumlar": [],
      "gorunurDurum": {
       "bolgeler": [
        {
         "id": "kr-1",
         "n": 1,
         "round": 1,
         "y0": 75149.11,
         "y1": 75358.35,
         "side": "S",
         "st": "held",
         "okuma": "RET",
         "ol": {
          "fitil": 0.62,
          "govde1": 3,
          "govde4": 1,
          "ziyaret": 2
         },
         "lockT": 1762473600000,
         "bitisMs": null,
         "touchT": 1762480800000,
         "resT": 1762491600000,
         "closes": 3,
         "lockP": 76000.08,
         "touchP": 75356.42,
         "atr": 319.28,
         "wAtr": 0.66,
         "dAtr": 2.04,
         "best": 332.78,
         "bestAtr": 1.04,
         "tutmaEsigi": 75676.85,
         "kirilmaKapanisi": 75149.11,
         "puanMumu": 6,
         "uzaklik": null,
         "dogru": true,
         "olay": {
          "anahtar": "train:p17.olay.held",
          "degerler": {
           "p1": {
            "tur": "metin",
            "deger": "S1",
            "ondalik": 0
           }
          }
         }
        },
        {
         "id": "kr-2",
         "n": 2,
         "round": 1,
         "y0": 76657.51,
         "y1": 76874.1,
         "side": "R",
         "st": "broken",
         "okuma": "RET",
         "ol": {
          "fitil": 0.62,
          "govde1": 3,
          "govde4": 1,
          "ziyaret": 2
         },
         "lockT": 1762473600000,
         "bitisMs": null,
         "touchT": 1762480800000,
         "resT": 1762495200000,
         "closes": 4,
         "lockP": 76000.08,
         "touchP": 76661.76,
         "atr": 319.28,
         "wAtr": 0.66,
         "dAtr": 2.04,
         "best": 46.41,
         "bestAtr": 0.14,
         "tutmaEsigi": 75676.85,
         "kirilmaKapanisi": 75149.11,
         "puanMumu": 6,
         "uzaklik": null,
         "dogru": false,
         "olay": {
          "anahtar": "train:p17.olay.broken",
          "degerler": {
           "p1": {
            "tur": "metin",
            "deger": "R2",
            "ondalik": 0
           }
          }
         }
        },
        {
         "id": "kr-3",
         "n": 3,
         "round": 1,
         "y0": 75149.11,
         "y1": 75358.35,
         "side": "S",
         "st": "void",
         "okuma": "KABUL",
         "ol": {
          "fitil": 0.62,
          "govde1": 3,
          "govde4": 1,
          "ziyaret": 2
         },
         "lockT": 1762473600000,
         "bitisMs": null,
         "touchT": 1762480800000,
         "resT": 1762484400000,
         "closes": null,
         "lockP": 76000.08,
         "touchP": 75342.49,
         "atr": 319.28,
         "wAtr": 0.66,
         "dAtr": 2.04,
         "best": null,
         "bestAtr": null,
         "tutmaEsigi": 75676.85,
         "kirilmaKapanisi": 75149.11,
         "puanMumu": 6,
         "uzaklik": null,
         "dogru": null,
         "olay": {
          "anahtar": "train:p17.olay.void",
          "degerler": {
           "p1": {
            "tur": "metin",
            "deger": "S3",
            "ondalik": 0
           }
          }
         }
        }
       ],
       "kayitBekleniyor": false,
       "sayac": {
        "acik": 0,
        "puanlanan": 2,
        "dogru": 1,
        "serbest": 0
       },
       "atr": 321.1,
       "turYeri": {
        "turNo": 1,
        "yer": 3
       },
       "canli": {
        "fiyat": 76193.38,
        "zamanMs": 1762498800000
       }
      }
     }
    ],
    "karne": null,
    "araKarne": null,
    "siradakiTur": null,
    "p05Olcer": null,
    "p03Izleme": null,
    "p15Izleme": null,
    "p16Izleme": null,
    "p18Izleme": null
   },
   "onizleme": null,
   "taslak": null
  },
  "kart": {
   "sefer": {
    "id": "vitrin-sefer",
    "dersId": "P17",
    "durum": "ACIK",
    "baslangicP1x": 0,
    "bakiyeP1x": 0,
    "hedefTur": 1,
    "bitenTur": 0,
    "acildi": "2026-11-06T20:00:00.000Z",
    "bitti": null,
    "turlar": [],
    "karne": null,
    "araKarne": null,
    "siradakiTur": null,
    "p05Olcer": null,
    "p03Izleme": null,
    "p15Izleme": null,
    "p16Izleme": null,
    "p18Izleme": null
   },
   "onizleme": null,
   "taslak": null
  }
 }
}
"""#
}
#endif

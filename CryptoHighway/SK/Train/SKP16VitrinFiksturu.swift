//
//  SKP16VitrinFiksturu.swift — I-P16a vitrin fikstürü (YALNIZ DEBUG). ÜRETİLİR: `tools/numbers/sk_p16_vitrin_fikstur.json`
//  bayt bayt (nöbet `sk_p16_itki_guard` R eşitliği sınar; dosya Server `DersDetayDtoSemasi` + `SeferDtoSemasi` ile doğrulanır).
//

#if DEBUG
enum SKP16VitrinFiksturu {
    static let json = #"""
{
 "_not": "I-P16a vitrin (YALNIZ DEBUG `-sk_p16_vitrin`): sk_p16_t9_fikstur.json yanıtlarından kurulur; sk_p16_vitrin_zod.ts Server DersDetayDtoSemasi + SeferDtoSemasi + ItkiGorunurDurumSemasi + ItkiSonucSemasi ile doğrular. · I-P16b: karne-ara (araKarne = T9 'ara', Server Zod'lu) · karne-biten (karne, ItkiKarnesiSemasi) · onizleme (T9 'dolu').",
 "ders": {
  "id": "P16",
  "baslik": "Impulse: four paths",
  "vaat": "A big candle closes. Call its path; the next candles score you.",
  "kalip": "itki",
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
  "itki": {
   "sayi": 6,
   "sembol": 3,
   "aralik": "15m"
  },
  "aynaYeri": null,
  "akisKapsam": null,
  "kaynakIzleri": [
   "PL16VT01"
  ],
  "oyuncuDurumu": "devam",
  "kosul": null,
  "sunucuAcar": true,
  "yeniSeferAcilis": null,
  "nasilCalisir": [
   "—"
  ],
  "sonucCumleleri": {},
  "sabitler": {
   "IV": {
    "deger": "15m",
    "kaynakIzi": "PL16VT01"
   },
   "ATR_N": {
    "deger": 14,
    "kaynakIzi": "PL16VT01"
   },
   "ATR_LOOK": {
    "deger": 100,
    "kaynakIzi": "PL16VT01"
   },
   "RANGE_K": {
    "deger": 1.5,
    "kaynakIzi": "PL16VT01"
   },
   "VOL_N": {
    "deger": 20,
    "kaynakIzi": "PL16VT01"
   },
   "VOL_K": {
    "deger": 1.0,
    "kaynakIzi": "PL16VT01"
   },
   "BODY_MIN": {
    "deger": 0.7,
    "kaynakIzi": "PL16VT01"
   },
   "M": {
    "deger": 12,
    "kaynakIzi": "PL16VT01"
   },
   "CALL_S": {
    "deger": 60,
    "kaynakIzi": "PL16VT01"
   },
   "ROUND": {
    "deger": 6,
    "kaynakIzi": "PL16VT01"
   },
   "SYMS": {
    "deger": "BTCUSDT,ETHUSDT,SOLUSDT",
    "kaynakIzi": "PL16VT01"
   },
   "PIYASA_PENCERESI": {
    "deger": 400,
    "kaynakIzi": "PL16VT01"
   }
  }
 },
 "seferler": {
  "bekleme": {
   "id": "vitrin-sefer",
   "dersId": "P16",
   "durum": "ACIK",
   "baslangicP1x": 0,
   "bakiyeP1x": 0,
   "hedefTur": null,
   "bitenTur": 0,
   "acildi": "2026-11-06T20:00:00.000Z",
   "bitti": null,
   "turlar": [
    {
     "id": "vitrin-tur-1",
     "sira": 1,
     "kalip": "itki",
     "durum": "KAPANDI",
     "sembol": "BTCUSDT",
     "aralik": "15m",
     "acilisMumMs": null,
     "kapanisMumMs": null,
     "karar": {
      "sembol": "BTCUSDT",
      "yon": 1,
      "itkiMumMs": 1762470000000,
      "ust": 98420.5,
      "alt": 97610.2,
      "kapanis": 98390.0,
      "ol": {
       "aralikBirim": 1.82,
       "hacimKati": 2.35,
       "govdeYuzdesi": 76.4
      }
     },
     "sonuc": {
      "sonucTuru": "GERI_TEST",
      "sayilir": true,
      "yol": "GERI_TEST",
      "secim": "GERI_TEST",
      "isabet": true,
      "j": 3,
      "yon": 1,
      "itkiMumMs": 1762470000000,
      "ust": 98420.5,
      "alt": 97610.2,
      "kapanis": 98390.0,
      "ol": {
       "aralikBirim": 1.82,
       "hacimKati": 2.35,
       "govdeYuzdesi": 76.4
      },
      "kaynakIzi": "A1B2C3D4"
     },
     "netP1x": 0,
     "ucretP1x": 0,
     "oyuncuKarari": false,
     "kararAni": null,
     "kapatan": null,
     "sinyalId": null,
     "olusturuldu": "2026-11-06T23:00:00.000Z",
     "kapandi": "2026-11-06T23:45:00.000Z",
     "dolumlar": [],
     "gorunurDurum": {
      "sym": "BTCUSDT",
      "yon": 1,
      "itkiMumMs": 1762470000000,
      "ol": {
       "aralikBirim": 1.82,
       "hacimKati": 2.35,
       "govdeYuzdesi": 76.4
      },
      "sonKararMs": 1762470900000,
      "yol": "GERI_TEST",
      "mumSayisi": 3,
      "kayitBekleniyor": false,
      "turYeri": {
       "turNo": 1,
       "yer": 1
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
   "p16Izleme": [
    {
     "sembol": "BTCUSDT",
     "aralikBirim": 412.75,
     "fiyat": 98250.1,
     "ortHacim": 1834.6,
     "buMum": {
      "aralikBirim": 1.82,
      "hacimKati": 2.35,
      "govdeYuzdesi": 76.4
     },
     "sonItkiler": [
      {
       "sembol": "BTCUSDT",
       "mumMs": 1762470000000,
       "yon": 1,
       "yol": null,
       "j": null,
       "cagri": true
      },
      {
       "sembol": "BTCUSDT",
       "mumMs": 1762380000000,
       "yon": -1,
       "yol": "GERI_TEST",
       "j": 3,
       "cagri": false
      },
      {
       "sembol": "BTCUSDT",
       "mumMs": 1762300000000,
       "yon": 1,
       "yol": "KARARSIZ",
       "j": null,
       "cagri": false
      }
     ]
    },
    {
     "sembol": "ETHUSDT",
     "aralikBirim": 21.4,
     "fiyat": 3410.25,
     "ortHacim": 0,
     "buMum": null,
     "sonItkiler": []
    },
    {
     "sembol": "SOLUSDT",
     "aralikBirim": 1.92,
     "fiyat": 187.43,
     "ortHacim": 48210.5,
     "buMum": {
      "aralikBirim": 0.64,
      "hacimKati": 0.88,
      "govdeYuzdesi": 41.0
     },
     "sonItkiler": [
      {
       "sembol": "SOLUSDT",
       "mumMs": 1762460100000,
       "yon": -1,
       "yol": "DOGRUDAN",
       "j": 3,
       "cagri": false
      }
     ]
    }
   ]
  },
  "cagri": {
   "id": "vitrin-sefer",
   "dersId": "P16",
   "durum": "ACIK",
   "baslangicP1x": 0,
   "bakiyeP1x": 0,
   "hedefTur": null,
   "bitenTur": 0,
   "acildi": "2026-11-06T20:00:00.000Z",
   "bitti": null,
   "turlar": [
    {
     "id": "vitrin-tur-1",
     "sira": 1,
     "kalip": "itki",
     "durum": "KAPANDI",
     "sembol": "BTCUSDT",
     "aralik": "15m",
     "acilisMumMs": null,
     "kapanisMumMs": null,
     "karar": {
      "sembol": "BTCUSDT",
      "yon": 1,
      "itkiMumMs": 1762470000000,
      "ust": 98420.5,
      "alt": 97610.2,
      "kapanis": 98390.0,
      "ol": {
       "aralikBirim": 1.82,
       "hacimKati": 2.35,
       "govdeYuzdesi": 76.4
      }
     },
     "sonuc": {
      "sonucTuru": "GERI_TEST",
      "sayilir": true,
      "yol": "GERI_TEST",
      "secim": "GERI_TEST",
      "isabet": true,
      "j": 3,
      "yon": 1,
      "itkiMumMs": 1762470000000,
      "ust": 98420.5,
      "alt": 97610.2,
      "kapanis": 98390.0,
      "ol": {
       "aralikBirim": 1.82,
       "hacimKati": 2.35,
       "govdeYuzdesi": 76.4
      },
      "kaynakIzi": "A1B2C3D4"
     },
     "netP1x": 0,
     "ucretP1x": 0,
     "oyuncuKarari": false,
     "kararAni": null,
     "kapatan": null,
     "sinyalId": null,
     "olusturuldu": "2026-11-06T23:00:00.000Z",
     "kapandi": "2026-11-06T23:45:00.000Z",
     "dolumlar": [],
     "gorunurDurum": {
      "sym": "BTCUSDT",
      "yon": 1,
      "itkiMumMs": 1762470000000,
      "ol": {
       "aralikBirim": 1.82,
       "hacimKati": 2.35,
       "govdeYuzdesi": 76.4
      },
      "sonKararMs": 1762470900000,
      "yol": "GERI_TEST",
      "mumSayisi": 3,
      "kayitBekleniyor": false,
      "turYeri": {
       "turNo": 1,
       "yer": 1
      }
     }
    },
    {
     "id": "vitrin-tur-2",
     "sira": 2,
     "kalip": "itki",
     "durum": "BEKLIYOR",
     "sembol": "BTCUSDT",
     "aralik": "15m",
     "acilisMumMs": null,
     "kapanisMumMs": null,
     "karar": {
      "sembol": "BTCUSDT",
      "yon": 1,
      "itkiMumMs": 1762470000000,
      "ust": 98420.5,
      "alt": 97610.2,
      "kapanis": 98390.0,
      "ol": {
       "aralikBirim": 1.82,
       "hacimKati": 2.35,
       "govdeYuzdesi": 76.4
      }
     },
     "sonuc": null,
     "netP1x": null,
     "ucretP1x": 0,
     "oyuncuKarari": false,
     "kararAni": null,
     "kapatan": null,
     "sinyalId": null,
     "olusturuldu": "2026-11-06T23:00:00.000Z",
     "kapandi": null,
     "dolumlar": [],
     "gorunurDurum": {
      "sym": "BTCUSDT",
      "yon": 1,
      "itkiMumMs": 1762470000000,
      "ol": {
       "aralikBirim": 1.82,
       "hacimKati": 2.35,
       "govdeYuzdesi": 76.4
      },
      "sonKararMs": 1762470900000,
      "yol": null,
      "mumSayisi": 0,
      "kayitBekleniyor": false,
      "turYeri": null
     }
    }
   ],
   "karne": null,
   "araKarne": null,
   "siradakiTur": null,
   "p05Olcer": null,
   "p03Izleme": null,
   "p15Izleme": null,
   "p16Izleme": [
    {
     "sembol": "BTCUSDT",
     "aralikBirim": 412.75,
     "fiyat": 98250.1,
     "ortHacim": 1834.6,
     "buMum": {
      "aralikBirim": 1.82,
      "hacimKati": 2.35,
      "govdeYuzdesi": 76.4
     },
     "sonItkiler": [
      {
       "sembol": "BTCUSDT",
       "mumMs": 1762470000000,
       "yon": 1,
       "yol": null,
       "j": null,
       "cagri": true
      },
      {
       "sembol": "BTCUSDT",
       "mumMs": 1762380000000,
       "yon": -1,
       "yol": "GERI_TEST",
       "j": 3,
       "cagri": false
      },
      {
       "sembol": "BTCUSDT",
       "mumMs": 1762300000000,
       "yon": 1,
       "yol": "KARARSIZ",
       "j": null,
       "cagri": false
      }
     ]
    },
    {
     "sembol": "ETHUSDT",
     "aralikBirim": 21.4,
     "fiyat": 3410.25,
     "ortHacim": 0,
     "buMum": null,
     "sonItkiler": []
    },
    {
     "sembol": "SOLUSDT",
     "aralikBirim": 1.92,
     "fiyat": 187.43,
     "ortHacim": 48210.5,
     "buMum": {
      "aralikBirim": 0.64,
      "hacimKati": 0.88,
      "govdeYuzdesi": 41.0
     },
     "sonItkiler": [
      {
       "sembol": "SOLUSDT",
       "mumMs": 1762460100000,
       "yon": -1,
       "yol": "DOGRUDAN",
       "j": 3,
       "cagri": false
      }
     ]
    }
   ]
  },
  "secildi": {
   "id": "vitrin-sefer",
   "dersId": "P16",
   "durum": "ACIK",
   "baslangicP1x": 0,
   "bakiyeP1x": 0,
   "hedefTur": null,
   "bitenTur": 0,
   "acildi": "2026-11-06T20:00:00.000Z",
   "bitti": null,
   "turlar": [
    {
     "id": "vitrin-tur-1",
     "sira": 1,
     "kalip": "itki",
     "durum": "KAPANDI",
     "sembol": "BTCUSDT",
     "aralik": "15m",
     "acilisMumMs": null,
     "kapanisMumMs": null,
     "karar": {
      "sembol": "BTCUSDT",
      "yon": 1,
      "itkiMumMs": 1762470000000,
      "ust": 98420.5,
      "alt": 97610.2,
      "kapanis": 98390.0,
      "ol": {
       "aralikBirim": 1.82,
       "hacimKati": 2.35,
       "govdeYuzdesi": 76.4
      }
     },
     "sonuc": {
      "sonucTuru": "GERI_TEST",
      "sayilir": true,
      "yol": "GERI_TEST",
      "secim": "GERI_TEST",
      "isabet": true,
      "j": 3,
      "yon": 1,
      "itkiMumMs": 1762470000000,
      "ust": 98420.5,
      "alt": 97610.2,
      "kapanis": 98390.0,
      "ol": {
       "aralikBirim": 1.82,
       "hacimKati": 2.35,
       "govdeYuzdesi": 76.4
      },
      "kaynakIzi": "A1B2C3D4"
     },
     "netP1x": 0,
     "ucretP1x": 0,
     "oyuncuKarari": false,
     "kararAni": null,
     "kapatan": null,
     "sinyalId": null,
     "olusturuldu": "2026-11-06T23:00:00.000Z",
     "kapandi": "2026-11-06T23:45:00.000Z",
     "dolumlar": [],
     "gorunurDurum": {
      "sym": "BTCUSDT",
      "yon": 1,
      "itkiMumMs": 1762470000000,
      "ol": {
       "aralikBirim": 1.82,
       "hacimKati": 2.35,
       "govdeYuzdesi": 76.4
      },
      "sonKararMs": 1762470900000,
      "yol": "GERI_TEST",
      "mumSayisi": 3,
      "kayitBekleniyor": false,
      "turYeri": {
       "turNo": 1,
       "yer": 1
      }
     }
    },
    {
     "id": "vitrin-tur-2",
     "sira": 2,
     "kalip": "itki",
     "durum": "BEKLIYOR",
     "sembol": "ETHUSDT",
     "aralik": "15m",
     "acilisMumMs": null,
     "kapanisMumMs": null,
     "karar": {
      "sembol": "ETHUSDT",
      "yon": -1,
      "itkiMumMs": 1762380000000,
      "ust": 3450.0,
      "alt": 3380.5,
      "kapanis": 3401.75,
      "ol": {
       "aralikBirim": 1.5,
       "hacimKati": 1.01,
       "govdeYuzdesi": 100
      }
     },
     "sonuc": null,
     "netP1x": null,
     "ucretP1x": 0,
     "oyuncuKarari": false,
     "kararAni": null,
     "kapatan": null,
     "sinyalId": null,
     "olusturuldu": "2026-11-06T23:00:00.000Z",
     "kapandi": null,
     "dolumlar": [],
     "gorunurDurum": {
      "sym": "ETHUSDT",
      "yon": -1,
      "itkiMumMs": 1762380000000,
      "ol": {
       "aralikBirim": 1.5,
       "hacimKati": 1.01,
       "govdeYuzdesi": 100
      },
      "sonKararMs": 1762380900000,
      "yol": "DINLENME",
      "mumSayisi": 3,
      "kayitBekleniyor": true,
      "turYeri": {
       "turNo": 2,
       "yer": 4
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
   "p16Izleme": [
    {
     "sembol": "BTCUSDT",
     "aralikBirim": 412.75,
     "fiyat": 98250.1,
     "ortHacim": 1834.6,
     "buMum": {
      "aralikBirim": 1.82,
      "hacimKati": 2.35,
      "govdeYuzdesi": 76.4
     },
     "sonItkiler": [
      {
       "sembol": "BTCUSDT",
       "mumMs": 1762470000000,
       "yon": 1,
       "yol": null,
       "j": null,
       "cagri": true
      },
      {
       "sembol": "BTCUSDT",
       "mumMs": 1762380000000,
       "yon": -1,
       "yol": "GERI_TEST",
       "j": 3,
       "cagri": false
      },
      {
       "sembol": "BTCUSDT",
       "mumMs": 1762300000000,
       "yon": 1,
       "yol": "KARARSIZ",
       "j": null,
       "cagri": false
      }
     ]
    },
    {
     "sembol": "ETHUSDT",
     "aralikBirim": 21.4,
     "fiyat": 3410.25,
     "ortHacim": 0,
     "buMum": null,
     "sonItkiler": []
    },
    {
     "sembol": "SOLUSDT",
     "aralikBirim": 1.92,
     "fiyat": 187.43,
     "ortHacim": 48210.5,
     "buMum": {
      "aralikBirim": 0.64,
      "hacimKati": 0.88,
      "govdeYuzdesi": 41.0
     },
     "sonItkiler": [
      {
       "sembol": "SOLUSDT",
       "mumMs": 1762460100000,
       "yon": -1,
       "yol": "DOGRUDAN",
       "j": 3,
       "cagri": false
      }
     ]
    }
   ]
  },
  "bitti": {
   "id": "vitrin-sefer",
   "dersId": "P16",
   "durum": "ACIK",
   "baslangicP1x": 0,
   "bakiyeP1x": 0,
   "hedefTur": null,
   "bitenTur": 0,
   "acildi": "2026-11-06T20:00:00.000Z",
   "bitti": null,
   "turlar": [
    {
     "id": "vitrin-tur-1",
     "sira": 1,
     "kalip": "itki",
     "durum": "KAPANDI",
     "sembol": "BTCUSDT",
     "aralik": "15m",
     "acilisMumMs": null,
     "kapanisMumMs": null,
     "karar": {
      "sembol": "BTCUSDT",
      "yon": 1,
      "itkiMumMs": 1762470000000,
      "ust": 98420.5,
      "alt": 97610.2,
      "kapanis": 98390.0,
      "ol": {
       "aralikBirim": 1.82,
       "hacimKati": 2.35,
       "govdeYuzdesi": 76.4
      }
     },
     "sonuc": {
      "sonucTuru": "GERI_TEST",
      "sayilir": true,
      "yol": "GERI_TEST",
      "secim": "GERI_TEST",
      "isabet": true,
      "j": 3,
      "yon": 1,
      "itkiMumMs": 1762470000000,
      "ust": 98420.5,
      "alt": 97610.2,
      "kapanis": 98390.0,
      "ol": {
       "aralikBirim": 1.82,
       "hacimKati": 2.35,
       "govdeYuzdesi": 76.4
      },
      "kaynakIzi": "A1B2C3D4"
     },
     "netP1x": 0,
     "ucretP1x": 0,
     "oyuncuKarari": false,
     "kararAni": null,
     "kapatan": null,
     "sinyalId": null,
     "olusturuldu": "2026-11-06T23:00:00.000Z",
     "kapandi": "2026-11-06T23:45:00.000Z",
     "dolumlar": [],
     "gorunurDurum": {
      "sym": "BTCUSDT",
      "yon": 1,
      "itkiMumMs": 1762470000000,
      "ol": {
       "aralikBirim": 1.82,
       "hacimKati": 2.35,
       "govdeYuzdesi": 76.4
      },
      "sonKararMs": 1762470900000,
      "yol": "GERI_TEST",
      "mumSayisi": 3,
      "kayitBekleniyor": false,
      "turYeri": {
       "turNo": 1,
       "yer": 1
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
   "p16Izleme": [
    {
     "sembol": "BTCUSDT",
     "aralikBirim": 412.75,
     "fiyat": 98250.1,
     "ortHacim": 1834.6,
     "buMum": {
      "aralikBirim": 1.82,
      "hacimKati": 2.35,
      "govdeYuzdesi": 76.4
     },
     "sonItkiler": [
      {
       "sembol": "BTCUSDT",
       "mumMs": 1762470000000,
       "yon": 1,
       "yol": null,
       "j": null,
       "cagri": true
      },
      {
       "sembol": "BTCUSDT",
       "mumMs": 1762380000000,
       "yon": -1,
       "yol": "GERI_TEST",
       "j": 3,
       "cagri": false
      },
      {
       "sembol": "BTCUSDT",
       "mumMs": 1762300000000,
       "yon": 1,
       "yol": "KARARSIZ",
       "j": null,
       "cagri": false
      }
     ]
    },
    {
     "sembol": "ETHUSDT",
     "aralikBirim": 21.4,
     "fiyat": 3410.25,
     "ortHacim": 0,
     "buMum": null,
     "sonItkiler": []
    },
    {
     "sembol": "SOLUSDT",
     "aralikBirim": 1.92,
     "fiyat": 187.43,
     "ortHacim": 48210.5,
     "buMum": {
      "aralikBirim": 0.64,
      "hacimKati": 0.88,
      "govdeYuzdesi": 41.0
     },
     "sonItkiler": [
      {
       "sembol": "SOLUSDT",
       "mumMs": 1762460100000,
       "yon": -1,
       "yol": "DOGRUDAN",
       "j": 3,
       "cagri": false
      }
     ]
    }
   ]
  },
  "isinma": {
   "id": "vitrin-sefer",
   "dersId": "P16",
   "durum": "ACIK",
   "baslangicP1x": 0,
   "bakiyeP1x": 0,
   "hedefTur": null,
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
   "p16Izleme": [
    {
     "sembol": "ETHUSDT",
     "aralikBirim": 21.4,
     "fiyat": 3410.25,
     "ortHacim": 0,
     "buMum": null,
     "sonItkiler": []
    },
    {
     "sembol": "SOLUSDT",
     "aralikBirim": 1.92,
     "fiyat": 187.43,
     "ortHacim": 48210.5,
     "buMum": {
      "aralikBirim": 0.64,
      "hacimKati": 0.88,
      "govdeYuzdesi": 41.0
     },
     "sonItkiler": [
      {
       "sembol": "SOLUSDT",
       "mumMs": 1762460100000,
       "yon": -1,
       "yol": "DOGRUDAN",
       "j": 3,
       "cagri": false
      }
     ]
    }
   ]
  },
  "cevrimdisi": {
   "id": "vitrin-sefer",
   "dersId": "P16",
   "durum": "ACIK",
   "baslangicP1x": 0,
   "bakiyeP1x": 0,
   "hedefTur": null,
   "bitenTur": 0,
   "acildi": "2026-11-06T20:00:00.000Z",
   "bitti": null,
   "turlar": [
    {
     "id": "vitrin-tur-1",
     "sira": 1,
     "kalip": "itki",
     "durum": "KAPANDI",
     "sembol": "BTCUSDT",
     "aralik": "15m",
     "acilisMumMs": null,
     "kapanisMumMs": null,
     "karar": {
      "sembol": "BTCUSDT",
      "yon": 1,
      "itkiMumMs": 1762470000000,
      "ust": 98420.5,
      "alt": 97610.2,
      "kapanis": 98390.0,
      "ol": {
       "aralikBirim": 1.82,
       "hacimKati": 2.35,
       "govdeYuzdesi": 76.4
      }
     },
     "sonuc": {
      "sonucTuru": "GERI_TEST",
      "sayilir": true,
      "yol": "GERI_TEST",
      "secim": "GERI_TEST",
      "isabet": true,
      "j": 3,
      "yon": 1,
      "itkiMumMs": 1762470000000,
      "ust": 98420.5,
      "alt": 97610.2,
      "kapanis": 98390.0,
      "ol": {
       "aralikBirim": 1.82,
       "hacimKati": 2.35,
       "govdeYuzdesi": 76.4
      },
      "kaynakIzi": "A1B2C3D4"
     },
     "netP1x": 0,
     "ucretP1x": 0,
     "oyuncuKarari": false,
     "kararAni": null,
     "kapatan": null,
     "sinyalId": null,
     "olusturuldu": "2026-11-06T23:00:00.000Z",
     "kapandi": "2026-11-06T23:45:00.000Z",
     "dolumlar": [],
     "gorunurDurum": {
      "sym": "BTCUSDT",
      "yon": 1,
      "itkiMumMs": 1762470000000,
      "ol": {
       "aralikBirim": 1.82,
       "hacimKati": 2.35,
       "govdeYuzdesi": 76.4
      },
      "sonKararMs": 1762470900000,
      "yol": "GERI_TEST",
      "mumSayisi": 3,
      "kayitBekleniyor": false,
      "turYeri": {
       "turNo": 1,
       "yer": 1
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
   "p16Izleme": null
  },
  "karne-ara": {
   "id": "vitrin-sefer",
   "dersId": "P16",
   "durum": "ACIK",
   "baslangicP1x": 0,
   "bakiyeP1x": 0,
   "hedefTur": null,
   "bitenTur": 0,
   "acildi": "2026-11-06T20:00:00.000Z",
   "bitti": null,
   "turlar": [
    {
     "id": "vitrin-tur-1",
     "sira": 1,
     "kalip": "itki",
     "durum": "KAPANDI",
     "sembol": "BTCUSDT",
     "aralik": "15m",
     "acilisMumMs": null,
     "kapanisMumMs": null,
     "karar": {
      "sembol": "BTCUSDT",
      "yon": 1,
      "itkiMumMs": 1762470000000,
      "ust": 98420.5,
      "alt": 97610.2,
      "kapanis": 98390.0,
      "ol": {
       "aralikBirim": 1.82,
       "hacimKati": 2.35,
       "govdeYuzdesi": 76.4
      }
     },
     "sonuc": {
      "sonucTuru": "GERI_TEST",
      "sayilir": true,
      "yol": "GERI_TEST",
      "secim": "GERI_TEST",
      "isabet": true,
      "j": 3,
      "yon": 1,
      "itkiMumMs": 1762470000000,
      "ust": 98420.5,
      "alt": 97610.2,
      "kapanis": 98390.0,
      "ol": {
       "aralikBirim": 1.82,
       "hacimKati": 2.35,
       "govdeYuzdesi": 76.4
      },
      "kaynakIzi": "A1B2C3D4"
     },
     "netP1x": 0,
     "ucretP1x": 0,
     "oyuncuKarari": false,
     "kararAni": null,
     "kapatan": null,
     "sinyalId": null,
     "olusturuldu": "2026-11-06T23:00:00.000Z",
     "kapandi": "2026-11-06T23:45:00.000Z",
     "dolumlar": [],
     "gorunurDurum": {
      "sym": "BTCUSDT",
      "yon": 1,
      "itkiMumMs": 1762470000000,
      "ol": {
       "aralikBirim": 1.82,
       "hacimKati": 2.35,
       "govdeYuzdesi": 76.4
      },
      "sonKararMs": 1762470900000,
      "yol": "GERI_TEST",
      "mumSayisi": 3,
      "kayitBekleniyor": false,
      "turYeri": {
       "turNo": 1,
       "yer": 1
      }
     }
    }
   ],
   "karne": null,
   "araKarne": {
    "puanlanan": 4,
    "sayilan": 4,
    "isabet": 2,
    "tembel": {
     "yol": "DOGRUDAN",
     "isabet": 1
    },
    "kararsiz": 1,
    "kazandi": null,
    "secim": {
     "DOGRUDAN": {
      "n": 2,
      "isabet": 1,
      "iska": 1
     },
     "GERI_TEST": {
      "n": 1,
      "isabet": 1,
      "iska": 0
     },
     "DINLENME": {
      "n": 0,
      "isabet": 0,
      "iska": 0
     },
     "BASARISIZ": {
      "n": 1,
      "isabet": 0,
      "iska": 1
     },
     "YOK": {
      "n": 1,
      "isabet": 0,
      "iska": 0
     }
    },
    "void": {
     "n": 1
    },
    "cumle": null,
    "puan": null
   },
   "siradakiTur": null,
   "p05Olcer": null,
   "p03Izleme": null,
   "p15Izleme": null,
   "p16Izleme": [
    {
     "sembol": "BTCUSDT",
     "aralikBirim": 412.75,
     "fiyat": 98250.1,
     "ortHacim": 1834.6,
     "buMum": {
      "aralikBirim": 1.82,
      "hacimKati": 2.35,
      "govdeYuzdesi": 76.4
     },
     "sonItkiler": [
      {
       "sembol": "BTCUSDT",
       "mumMs": 1762470000000,
       "yon": 1,
       "yol": null,
       "j": null,
       "cagri": true
      },
      {
       "sembol": "BTCUSDT",
       "mumMs": 1762380000000,
       "yon": -1,
       "yol": "GERI_TEST",
       "j": 3,
       "cagri": false
      },
      {
       "sembol": "BTCUSDT",
       "mumMs": 1762300000000,
       "yon": 1,
       "yol": "KARARSIZ",
       "j": null,
       "cagri": false
      }
     ]
    },
    {
     "sembol": "ETHUSDT",
     "aralikBirim": 21.4,
     "fiyat": 3410.25,
     "ortHacim": 0,
     "buMum": null,
     "sonItkiler": []
    },
    {
     "sembol": "SOLUSDT",
     "aralikBirim": 1.92,
     "fiyat": 187.43,
     "ortHacim": 48210.5,
     "buMum": {
      "aralikBirim": 0.64,
      "hacimKati": 0.88,
      "govdeYuzdesi": 41.0
     },
     "sonItkiler": [
      {
       "sembol": "SOLUSDT",
       "mumMs": 1762460100000,
       "yon": -1,
       "yol": "DOGRUDAN",
       "j": 3,
       "cagri": false
      }
     ]
    }
   ]
  },
  "karne-biten": {
   "id": "vitrin-sefer",
   "dersId": "P16",
   "durum": "BITTI",
   "baslangicP1x": 0,
   "bakiyeP1x": 0,
   "hedefTur": null,
   "bitenTur": 0,
   "acildi": "2026-11-06T20:00:00.000Z",
   "bitti": "2026-11-07T06:00:00.000Z",
   "turlar": [
    {
     "id": "vitrin-tur-1",
     "sira": 1,
     "kalip": "itki",
     "durum": "KAPANDI",
     "sembol": "BTCUSDT",
     "aralik": "15m",
     "acilisMumMs": null,
     "kapanisMumMs": null,
     "karar": {
      "sembol": "BTCUSDT",
      "yon": 1,
      "itkiMumMs": 1762470000000,
      "ust": 98420.5,
      "alt": 97610.2,
      "kapanis": 98390.0,
      "ol": {
       "aralikBirim": 1.82,
       "hacimKati": 2.35,
       "govdeYuzdesi": 76.4
      }
     },
     "sonuc": {
      "sonucTuru": "GERI_TEST",
      "sayilir": true,
      "yol": "GERI_TEST",
      "secim": "GERI_TEST",
      "isabet": true,
      "j": 3,
      "yon": 1,
      "itkiMumMs": 1762470000000,
      "ust": 98420.5,
      "alt": 97610.2,
      "kapanis": 98390.0,
      "ol": {
       "aralikBirim": 1.82,
       "hacimKati": 2.35,
       "govdeYuzdesi": 76.4
      },
      "kaynakIzi": "A1B2C3D4"
     },
     "netP1x": 0,
     "ucretP1x": 0,
     "oyuncuKarari": false,
     "kararAni": null,
     "kapatan": null,
     "sinyalId": null,
     "olusturuldu": "2026-11-06T23:00:00.000Z",
     "kapandi": "2026-11-06T23:45:00.000Z",
     "dolumlar": [],
     "gorunurDurum": {
      "sym": "BTCUSDT",
      "yon": 1,
      "itkiMumMs": 1762470000000,
      "ol": {
       "aralikBirim": 1.82,
       "hacimKati": 2.35,
       "govdeYuzdesi": 76.4
      },
      "sonKararMs": 1762470900000,
      "yol": "GERI_TEST",
      "mumSayisi": 3,
      "kayitBekleniyor": false,
      "turYeri": {
       "turNo": 1,
       "yer": 1
      }
     }
    }
   ],
   "karne": {
    "puanlanan": 5,
    "sayilan": 5,
    "isabet": 3,
    "tembel": {
     "yol": "DOGRUDAN",
     "isabet": 2
    },
    "kararsiz": 1,
    "kazandi": true,
    "secim": {
     "DOGRUDAN": {
      "n": 2,
      "isabet": 1,
      "iska": 1
     },
     "GERI_TEST": {
      "n": 2,
      "isabet": 2,
      "iska": 0
     },
     "DINLENME": {
      "n": 1,
      "isabet": 0,
      "iska": 1
     },
     "BASARISIZ": {
      "n": 0,
      "isabet": 0,
      "iska": 0
     },
     "YOK": {
      "n": 1,
      "isabet": 0,
      "iska": 0
     }
    },
    "void": {
     "n": 0
    },
    "cumle": null,
    "puan": null
   },
   "araKarne": null,
   "siradakiTur": null,
   "p05Olcer": null,
   "p03Izleme": null,
   "p15Izleme": null,
   "p16Izleme": [
    {
     "sembol": "BTCUSDT",
     "aralikBirim": 412.75,
     "fiyat": 98250.1,
     "ortHacim": 1834.6,
     "buMum": {
      "aralikBirim": 1.82,
      "hacimKati": 2.35,
      "govdeYuzdesi": 76.4
     },
     "sonItkiler": [
      {
       "sembol": "BTCUSDT",
       "mumMs": 1762470000000,
       "yon": 1,
       "yol": null,
       "j": null,
       "cagri": true
      },
      {
       "sembol": "BTCUSDT",
       "mumMs": 1762380000000,
       "yon": -1,
       "yol": "GERI_TEST",
       "j": 3,
       "cagri": false
      },
      {
       "sembol": "BTCUSDT",
       "mumMs": 1762300000000,
       "yon": 1,
       "yol": "KARARSIZ",
       "j": null,
       "cagri": false
      }
     ]
    },
    {
     "sembol": "ETHUSDT",
     "aralikBirim": 21.4,
     "fiyat": 3410.25,
     "ortHacim": 0,
     "buMum": null,
     "sonItkiler": []
    },
    {
     "sembol": "SOLUSDT",
     "aralikBirim": 1.92,
     "fiyat": 187.43,
     "ortHacim": 48210.5,
     "buMum": {
      "aralikBirim": 0.64,
      "hacimKati": 0.88,
      "govdeYuzdesi": 41.0
     },
     "sonItkiler": [
      {
       "sembol": "SOLUSDT",
       "mumMs": 1762460100000,
       "yon": -1,
       "yol": "DOGRUDAN",
       "j": 3,
       "cagri": false
      }
     ]
    }
   ]
  }
 },
 "onizleme": {
  "kalip": "itki",
  "sonItki": {
   "sembol": "BTCUSDT",
   "mumMs": 1762470000000,
   "yon": 1,
   "yol": "BASARISIZ",
   "j": 3,
   "cagri": true
  },
  "buMum": {
   "aralikBirim": 1.82,
   "hacimKati": 2.35,
   "govdeYuzdesi": 76.4
  },
  "piyasaYollari": {
   "DOGRUDAN": 5,
   "GERI_TEST": 3,
   "DINLENME": 2,
   "BASARISIZ": 4,
   "KARARSIZ": 1,
   "bekleyen": 2
  },
  "piyasaPayi": {
   "DOGRUDAN": 0.3571,
   "GERI_TEST": 0.2143,
   "DINLENME": 0.1429,
   "BASARISIZ": 0.2857
  },
  "piyasaToplam": 17
 }
}

"""#
}
#endif

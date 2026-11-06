//
//  SKP14GenislikFiksturu.swift
//  CryptoHighway · Satoshi's Keyboard · I-P14a 375 pt kare fikstürü (YALNIZ DEBUG)
//
//  `onizleme`: Server S-P14-2bm (8b2fc5a4) `p14Onizlemesi`nin GERÇEK cevabı — girdi Server'ın kendi gerçek günlük kapanış
//  vektörü (`tests/sk/train/vektorler/p10.json`, BTC/ETH/SOL son 120 gün), canlı fiyat yerine her sembolün son kapanışı.
//  Üreten: `tsx tools/numbers/sk_p14_sozlesme_zod.ts kare <Server kökü> <çıktı>` (Server Zod'undan geçer). `sabitler`:
//  Server `src/content/sk/train/dersler/p14.json` (C-P14). Elle yazılmış sayı yok.
//

#if DEBUG
enum SKP14GenislikFiksturu {
    static let onizleme = #"""
{"kalip":"zamana-yayma","kip":"p14","plan":{"sembol":"BTCUSDT","tutar":5000,"adim":30,"aralik":"1d","baslangic":"gentle"},"varsayilan":{"sembol":"BTCUSDT","tutar":5000,"adim":30,"aralik":"1d","baslangic":"gentle"},"secenekler":{"semboller":["BTCUSDT","ETHUSDT","SOLUSDT"],"tutarlar":[1000,5000,10000],"adimlar":[7,14,30,60],"araliklar":["1m","1h","1d"],"baslangiclar":["gentle","catch"]},"duzUsd":166.66666666666666,"ucret":{"duz":5.1},"ucretOrani":0.001,"aralikMs":86400000,"bitisMs":1796450400000,"gosterge":{"puan":75.94514261574115,"bolge":"exp","gun":120,"pay":{"gentle":0,"catch":0}},"canli":{"BTCUSDT":{"fiyat":80504.01,"zamanMs":1793858399500},"ETHUSDT":{"fiyat":2424.61,"zamanMs":1793858399500},"SOLUSDT":{"fiyat":95.61,"zamanMs":1793858399500}}}
"""#
    static let sabitler = #"""
{"FEE": {"deger": 0.001, "kaynakIzi": "UCT88WB1"}, "TUTARLAR": {"deger": "1000,5000,10000", "kaynakIzi": "BK69CW0G"}, "ADIMLAR": {"deger": "7,14,30,60", "kaynakIzi": "EPG8RZZC"}, "ARALIKLAR": {"deger": "1m,1h,1d", "kaynakIzi": "EPG8RZZC"}, "SEMBOLLER": {"deger": "BTCUSDT,ETHUSDT,SOLUSDT", "kaynakIzi": "FKFSJ7D8"}, "BERABERE": {"deger": 0.001, "kaynakIzi": "EPG8RZZC"}, "CFG_SYM": {"deger": "BTCUSDT", "kaynakIzi": "EPG8RZZC"}, "CFG_AMOUNT": {"deger": 5000, "kaynakIzi": "EPG8RZZC"}, "CFG_N": {"deger": 30, "kaynakIzi": "EPG8RZZC"}, "CFG_IV": {"deger": "1d", "kaynakIzi": "EPG8RZZC"}, "GOSTERGE_PENCERE": {"deger": "60,1000", "kaynakIzi": "EPG8RZZC"}, "ALIM_BOLGESI": {"deger": 25, "kaynakIzi": "EPG8RZZC"}, "HIZ_EGRISI": {"deger": "0:10,10:5,25:1", "kaynakIzi": "EPG8RZZC"}, "YETIS_KAT": {"deger": 2, "kaynakIzi": "EPG8RZZC"}, "MIN_DOLUM": {"deger": 1, "kaynakIzi": "EPG8RZZC"}, "BASLANGICLAR": {"deger": "gentle,catch", "kaynakIzi": "EPG8RZZC"}}
"""#
}
#endif

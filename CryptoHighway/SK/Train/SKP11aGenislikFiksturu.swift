//
//  SKP11aGenislikFiksturu.swift
//  CryptoHighway · Satoshi's Keyboard · I-P11a 375 pt ölçümünün fikstürü — kart 2–3 (YALNIZ DEBUG)
//
//  ÜRETİLDİ — elle düzenlenmez: `python3 tools/numbers/sk_p11a_375_fikstur_uret.py`. Kaynak: `sk_p11_t9_fikstur.json`
//  › onizleme (gerçek Binance ölçümü) · Server `p11-dolum-fikstur.json` › acik (bilet: gerçek dolum, X15; görünür durumu
//  karne › acikGorunur ve vektör p11.json ile sınanır); `sk_p11_ucret_guard` P14 bayt bayt eşitliği ölçer. Oyuncu yolu bu dosyayı görmez.
//

#if DEBUG
enum SKP11aGenislikFiksturu {
    static let onizlemeDolu = #"{"atr":{"aralik":"15m","deger":209.84,"mumSayisi":500,"sonMumMs":1762427400000},"ayniUcret":[{"hedefNetP1x":-4361,"iv":"1m","slAtr":1,"stopYuzde":0.0463,"ucretOrani":0.81},{"hedefNetP1x":2294,"iv":"1m","slAtr":3,"stopYuzde":0.139,"ucretOrani":0.59},{"hedefNetP1x":7390,"iv":"15m","slAtr":1,"stopYuzde":0.2761,"ucretOrani":0.42},{"hedefNetP1x":14160,"iv":"15m","slAtr":3,"stopYuzde":0.8282,"ucretOrani":0.19}],"canli":{"fiyat":76006.11,"zaman":"2026-11-06T11:14:00.000Z"},"ders":"P11","esik":{"d":76.08,"p":0.1001,"x":0.3626},"iv":"15m","kaydirici":{"adim":0.25,"max":3,"min":0.5,"varsayilan":1},"plan":{"adet":0.276518,"basaBas":{"d":152.17,"p":0.2002,"x":0.7252},"giris":76006.11,"hedefNetP1x":7390,"rrBrut":2,"rrNet":0.739,"sl":75796.27,"stopNetP1x":-10000,"tp":76425.79,"ucretOrani":0.4198,"ucretSlP1x":4198,"ucretTpP1x":4215},"secenekler":{"sl":[{"fiyat":75901.19,"kat":0.5},{"fiyat":75848.73,"kat":0.75},{"fiyat":75796.27,"kat":1.0},{"fiyat":75743.81,"kat":1.25},{"fiyat":75691.35,"kat":1.5},{"fiyat":75638.89,"kat":1.75},{"fiyat":75586.43,"kat":2.0},{"fiyat":75533.97,"kat":2.25},{"fiyat":75481.51,"kat":2.5},{"fiyat":75429.05,"kat":2.75},{"fiyat":75376.59,"kat":3.0}]},"sembol":"BTCUSDT","slAtr":1}"#
    static let onizlemeOffline = #"{"atr":null,"ayniUcret":null,"canli":null,"ders":"P11","esik":null,"iv":"15m","kaydirici":{"adim":0.25,"max":3,"min":0.5,"varsayilan":1},"plan":null,"secenekler":null,"sembol":"BTCUSDT","slAtr":1}"#
    static let onizlemeAtrYok = #"{"atr":null,"ayniUcret":null,"canli":{"fiyat":76006.11,"zaman":"2026-11-06T11:14:00.000Z"},"ders":"P11","esik":{"d":76.08,"p":0.1001,"x":null},"iv":"1m","kaydirici":{"adim":0.25,"max":3,"min":0.5,"varsayilan":1},"plan":null,"secenekler":null,"sembol":"BTCUSDT","slAtr":0.5}"#
    static let biletTuru = #"{"acilisMumMs":null,"aralik":"1s","dolumlar":[{"adet":"0.562306","fiyat":"80358.96","kaynak":"canli-1s","ucretP1x":4519,"yon":"BUY","zaman":"2026-11-05T08:00:00.999Z"}],"durum":"ACIK","gorunurDurum":{"atr":34.27669538924833,"baslangic":null,"bitisMs":null,"canli":null,"ders":"P11","faz":"pozisyon","giris":80358.96,"girisMs":1793865600999,"iv":"1m","iz":null,"kapatIstegiMs":null,"olay":null,"pencereBitisMs":null,"plan":{"basaBas":{"d":160.8787987987988,"p":0.20020020020020018,"x":4.693532937520637},"hedefNetP1x":-7112,"rrBrut":2,"rrNet":-0.711179265050381,"stopNetP1x":-10000},"sembol":"BTCUSDT","sl":80341.82165230539,"tp":80393.23669538925,"ucretOrani":0.9036300517351954,"yon":"LONG"},"id":"fikstur-p11-tur","kalip":"tp-sl-tur","kapandi":null,"kapanisMumMs":null,"kapatan":null,"karar":{"iv":"1m","slAtr":0.5},"kararAni":"2026-11-05T08:00:00.999Z","netP1x":null,"olusturuldu":"2026-11-05T08:00:00.999Z","oyuncuKarari":true,"sembol":"BTCUSDT","sinyalId":null,"sira":1,"sonuc":null,"ucretP1x":4519}"#
    static let mumAraliklari = #"["1m","15m"]"#
}
#endif

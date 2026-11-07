//
//  SKTpSlOlayGenislikFiksturu.swift
//  CryptoHighway · Satoshi's Keyboard · X56 375 pt ölçümünün tost fikstürü (YALNIZ DEBUG)
//
//  ÜRETİLDİ — elle düzenlenmez: `python3 tools/numbers/sk_x56_375_fikstur_uret.py`. Kaynak: Server'ın `tpSlKapanisCumlesi`
//  (`sk_x56_olay_uret.ts`, Server tsx'i; X15 gerçek açık turu üstüne, Server şemasından geçmiş). `sk_x56_olay_guard` F
//  bayt bayt eşitliği ölçer. Oyuncu yolu bu dosyayı görmez.
//

#if DEBUG
enum SKTpSlOlayGenislikFiksturu {
    static let cumleler = #"[{"ad":"p01-tp","cumle":{"anahtar":"train:p01.olay.tpVurdu","degerler":{"p1":{"deger":3,"ondalik":0,"tur":"sayi"},"p2":{"deger":4519,"ondalik":2,"tur":"para"}}}},{"ad":"p01-sl","cumle":{"anahtar":"train:p01.olay.slVurdu","degerler":{"p1":{"deger":4,"ondalik":0,"tur":"sayi"},"p2":{"deger":-10002,"ondalik":2,"tur":"para"}}}},{"ad":"p01-void","cumle":{"anahtar":"train:p01.olay.void","degerler":{"p1":{"deger":5,"ondalik":0,"tur":"sayi"}}}},{"ad":"p11-tp","cumle":{"anahtar":"train:p11.olay.tpVurdu","degerler":{"p1":{"deger":2,"ondalik":0,"tur":"sayi"},"p2":{"deger":0,"ondalik":2,"tur":"para"}}}},{"ad":"p11-tp-eksi","cumle":{"anahtar":"train:p11.olay.tpVurduEksi","degerler":{"p1":{"deger":6,"ondalik":0,"tur":"sayi"},"p2":{"deger":-5201,"ondalik":2,"tur":"para"},"p3":{"deger":3213,"ondalik":2,"tur":"para"}}}},{"ad":"p11-sl","cumle":{"anahtar":"train:p11.olay.slVurdu","degerler":{"p1":{"deger":7,"ondalik":0,"tur":"sayi"},"p2":{"deger":-12000,"ondalik":2,"tur":"para"}}}},{"ad":"p11-void","cumle":{"anahtar":"train:p11.olay.void","degerler":{"p1":{"deger":8,"ondalik":0,"tur":"sayi"}}}}]"#
}
#endif

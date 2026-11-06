//
//  SKP11GenislikFiksturu.swift
//  CryptoHighway · Satoshi's Keyboard · I-P11b 375 pt ölçümünün fikstürü (YALNIZ DEBUG)
//
//  ÜRETİLDİ — elle düzenlenmez: `python3 tools/numbers/sk_p11_375_fikstur_uret.py`.
//  ⚠ TASLAK (WIP): Server `p11Karne` (S-P11-2) inince Server'ın gerçek çıktısıyla yeniden üretilir; sayılar P11-PLAN §0
//  canlı ölçümünden, tur dizisi yalnız genişlik içindir. Oyuncu yolu bu dosyayı görmez.
//

#if DEBUG
enum SKP11GenislikFiksturu {
    static let karneUzun = #"{"brutP1x":43293,"cumle":null,"enDar":0.9,"enGenis":0.19,"kayip":2,"n":10,"n15m":5,"n1m":5,"netP1x":-9007,"ort15m":0.33199999999999996,"ort1m":0.714,"sl":4,"tp":6,"turlar":[{"brutP1x":-1000,"i":1,"iv":"1m","netP1x":-10000,"res":"SL","stopYuzde":0.023,"sureS":754,"ucretOrani":0.9},{"brutP1x":8194,"i":2,"iv":"1m","netP1x":2294,"res":"TP","stopYuzde":0.139,"sureS":754,"ucretOrani":0.59},{"brutP1x":3739,"i":3,"iv":"1m","netP1x":-4361,"res":"TP","stopYuzde":0.046,"sureS":754,"ucretOrani":0.81},{"brutP1x":11590,"i":4,"iv":"15m","netP1x":7390,"res":"TP","stopYuzde":0.276,"sureS":9421,"ucretOrani":0.42},{"brutP1x":-8100,"i":5,"iv":"15m","netP1x":-10000,"res":"SL","stopYuzde":0.828,"sureS":9421,"ucretOrani":0.19},{"brutP1x":14717,"i":6,"iv":"15m","netP1x":12017,"res":"TP","stopYuzde":0.552,"sureS":9421,"ucretOrani":0.27},{"brutP1x":6293,"i":7,"iv":"1m","netP1x":-507,"res":"TP","stopYuzde":0.093,"sureS":754,"ucretOrani":0.68},{"brutP1x":-4100,"i":8,"iv":"15m","netP1x":-10000,"res":"SL","stopYuzde":0.138,"sureS":9421,"ucretOrani":0.59},{"brutP1x":16060,"i":9,"iv":"15m","netP1x":14160,"res":"TP","stopYuzde":0.828,"sureS":9421,"ucretOrani":0.19},{"brutP1x":-4100,"i":10,"iv":"1m","netP1x":-10000,"res":"SL","stopYuzde":0.139,"sureS":754,"ucretOrani":0.59}],"ucretP1x":52300,"void":2}"#
    static let karneAra = #"{"brutP1x":22523,"cumle":[],"enDar":0.9,"enGenis":0.42,"kayip":1,"n":4,"n15m":1,"n1m":3,"netP1x":-4677,"ort15m":0.42,"ort1m":0.7666666666666666,"sl":1,"tp":3,"turlar":[{"brutP1x":-1000,"i":1,"iv":"1m","netP1x":-10000,"res":"SL","stopYuzde":0.023,"sureS":754,"ucretOrani":0.9},{"brutP1x":8194,"i":2,"iv":"1m","netP1x":2294,"res":"TP","stopYuzde":0.139,"sureS":754,"ucretOrani":0.59},{"brutP1x":3739,"i":3,"iv":"1m","netP1x":-4361,"res":"TP","stopYuzde":0.046,"sureS":754,"ucretOrani":0.81},{"brutP1x":11590,"i":4,"iv":"15m","netP1x":7390,"res":"TP","stopYuzde":0.276,"sureS":9421,"ucretOrani":0.42}],"ucretP1x":27200,"void":1}"#
}
#endif

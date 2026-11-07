#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
I-P12b 375 pt ölçümünün fikstürünü üretir: `CryptoHighway/SK/Train/SKP12GenislikFiksturu.swift` (yalnız DEBUG).
Kaynak Server'ın kendi çıktısı (elle yazılmış veri yok; P11 `sk_p11_375_fikstur_uret` emsali):
  · karne ← tools/numbers/sk_p12_karne_fikstur.json › durumlar (Server `p12Karne`, S-P12-2):
      izleniyorVoid (en uzun ELLE sayımı «· 3 …» / «· 1 VOID» + HAND satırlarının SONRA «…»/VOID) ·
      hepsiKazanc (en uzun tutma süresi «1:26:09» + kayıp tarafı «—») · elleHepsi (on ELLE satırı) ·
      void2 (süren sefer: açık tur 7. satır + alt satır «n rounds left … VOID: 2» + bekleme) · bos (her hücre «—»)
  · açık turun görünür durumu ← tools/numbers/sk_p12_karne_fikstur.json › acikGorunur (`tpSlGorunurDurum`)
  · ders kartı EN/TR ← tools/numbers/sk_p12_karne_fikstur.json › kart (Server `dersKarti`, S-P12-3 `aynaYeri`)
`sk_p12_karne_guard` gömülü dizelerin bu kaynakla bayt bayt aynı olduğunu ölçer. Nöbet DEĞİLDİR.
"""
import json
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KARNE = KOK / "tools/numbers/sk_p12_karne_fikstur.json"
HEDEF = KOK / "CryptoHighway/SK/Train/SKP12GenislikFiksturu.swift"
PARCALAR = (("karneIzleme", "izleniyorVoid"), ("karneUzunTutma", "hepsiKazanc"), ("karneElleHepsi", "elleHepsi"),
            ("karneSuren", "void2"), ("karneBos", "bos"))


def kaynaklar() -> dict[str, str]:
    f = json.loads(KARNE.read_text(encoding="utf-8"))
    karne = {d["ad"]: d["karne"] for d in f["durumlar"]}
    d = lambda x: json.dumps(x, ensure_ascii=False, sort_keys=True, separators=(",", ":"))
    out = {ad: d(karne[k]) for ad, k in PARCALAR}
    out["acikGorunur"] = d(f["acikGorunur"])
    out["kartEn"] = d(f["kart"]["en"])
    out["kartTr"] = d(f["kart"]["tr"])
    return out


def swift() -> str:
    satir = "\n".join(f'    static let {ad} = #"{js}"#' for ad, js in kaynaklar().items())
    return f'''//
//  SKP12GenislikFiksturu.swift
//  CryptoHighway · Satoshi's Keyboard · I-P12b 375 pt ölçümünün fikstürü (YALNIZ DEBUG)
//
//  ÜRETİLDİ — elle düzenlenmez: `python3 tools/numbers/sk_p12_375_fikstur_uret.py`. Kaynak Server çıktısı
//  (`sk_p12_karne_fikstur.json` › izleniyorVoid · hepsiKazanc · elleHepsi · void2 · bos · acikGorunur · kart; Server `p12Karne` + `dersKarti` +
//  `tpSlGorunurDurum`, gerçek BTCUSDT vektörü); `sk_p12_karne_guard` bayt bayt eşitliği ölçer. Oyuncu yolu bu dosyayı görmez.
//

#if DEBUG
enum SKP12GenislikFiksturu {{
{satir}
}}
#endif
'''


if __name__ == "__main__":
    HEDEF.write_text(swift(), encoding="utf-8")
    print("yazıldı", HEDEF.relative_to(KOK))

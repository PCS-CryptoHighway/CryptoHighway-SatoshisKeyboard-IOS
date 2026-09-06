#!/usr/bin/env python3
"""OLAY KİMLİĞİ NÖBETİ (2026-09-06, HAT ㉗ · 20.34)

Ölçüldü (prod, 21.660 funnel satırı): 84 satır BİREBİR ÖZDEŞ bir ikizin kopyasıydı
(`auth_step` 42 · `lfa_session_end` 21 · `lfa_session_start` 8 · `perf_sample` 9 · diğer 4).
`mem_free`/`mem_used` dahil HER alan aynıydı ⇒ iki ayrı emit değil, AYNI gövdenin iki kez
gönderilmesi: kuyruk `error != nil`/5xx görünce satırı bırakmıyor ama sunucu onu zaten yazmış
olabiliyor (at-least-once). Aralıklar: 48'i 0 sn · 30'u ≤35 sn (30 sn geri çekilme) · 6'sı çok sonra.

Korunanlar:
  1. Zarfta `eid` VAR ve `UUID().uuidString` ile üretilir (olay başına benzersiz).
  2. `eid` **zarfın kurulduğu yerde** üretilir — `send`/`drain` yolunda ÜRETİLMEZ. Gönderim
     yolunda üretilseydi her yeniden deneme YENİ kimlik alır ve tekrar hiç görünmezdi
     (düzeltme sessizce hiçbir şey yapmazdı).
  3. Kuyruk gövdeyi BİR KEZ serileştirir (`queue`/`defaults.set`) — yeniden gönderim aynı baytları
     yollar, yani aynı `eid`i taşır.
  4. 429/5xx yeniden denenir, 4xx düşürülür (mevcut sözleşme korunur; sunucu tekrarda 200 döner
     ki satır kuyruktan DÜŞSÜN — yoksa sonsuza dek denenirdi).

Mutasyon: `eid` zarftan çıkarılır ⇒ 🔴 · `eid` `send()` içinde üretilir ⇒ 🔴 ·
429 yeniden-deneme sözleşmesi bozulur ⇒ 🔴.
"""
import re, sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
FUN = KOK / "CryptoHighway/Service/FunnelTelemetry.swift"


def yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    s = re.sub(r"^\s*///.*$", "", s, flags=re.M)
    return re.sub(r"^\s*//.*$", "", s, flags=re.M)


def govde(kaynak: str, imza: str) -> str:
    i = kaynak.find(imza)
    if i < 0:
        return ""
    j = kaynak.find("{", i)
    if j < 0:
        return ""
    d, k = 0, j
    while k < len(kaynak):
        if kaynak[k] == "{":
            d += 1
        elif kaynak[k] == "}":
            d -= 1
            if d == 0:
                return kaynak[j:k + 1]
        k += 1
    return kaynak[j:]


def main() -> int:
    if not FUN.exists():
        print(f"🔴 dosya yok: {FUN.relative_to(KOK)}")
        return 1
    fun = yorumsuz(FUN.read_text(encoding="utf-8"))
    hata = []

    # 1-2. eid zarfta üretilir
    e = govde(fun, "func emit(_ event: FunnelEvent")
    if not e:
        hata.append("emit() okunamadı (vakum)")
    elif '"eid": UUID().uuidString' not in e:
        hata.append("zarfta `eid` yok — aynı gövdenin iki kez yazılması engellenemez")

    s = govde(fun, "private func send(_ body: Data")
    if not s:
        hata.append("send() okunamadı")
    elif "UUID(" in s:
        hata.append("`eid` GÖNDERİM yolunda üretiliyor — her yeniden deneme yeni kimlik alır, "
                    "düzeltme hiçbir şey yapmaz")

    d = govde(fun, "private func drain(")
    if not d:
        hata.append("drain() okunamadı")
    elif "UUID(" in d:
        hata.append("`eid` kuyruk boşaltmada üretiliyor (aynı hata sınıfı)")

    # 3. gövde bir kez serileştirilip kuyruğa yazılıyor
    if "defaults.set(pending, forKey: Self.queueKey)" not in fun:
        hata.append("kuyruk gövdeyi bir kez serileştirip saklamıyor")

    # 4. yeniden-deneme sözleşmesi
    if "http.statusCode < 500 && http.statusCode != 429" not in fun:
        hata.append("429/5xx yeniden-deneme sözleşmesi değişmiş (4xx düşer, 429/5xx denenir)")

    # eid tam olarak BİR kez üretilir (ikinci bir üretim = iki farklı kimlik)
    kez = len(re.findall(r'"eid":\s*UUID\(\)\.uuidString', fun))
    if kez != 1:
        hata.append(f"`eid` üretimi {kez} yerde (tam 1 olmalı)")

    if hata:
        print("🔴 OLAY KİMLİĞİ NÖBETİ")
        for h in hata:
            print(f"   • {h}")
        print("   Kural: `eid` ZARFTA bir kez üretilir; yeniden gönderim aynı baytları yollar.")
        return 1
    print("✅ olay kimliği: `eid` zarfta tek üretim, gönderim yolunda üretilmiyor")
    return 0


if __name__ == "__main__":
    sys.exit(main())

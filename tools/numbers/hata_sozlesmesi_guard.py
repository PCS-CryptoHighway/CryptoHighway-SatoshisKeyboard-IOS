#!/usr/bin/env python3
"""HATA SÖZLEŞMESİ NÖBETİ (2026-09-06, HAT ㉚ · 20.29)

Sunucu bir hata olduğunda telefona kısa bir KOD yollar; telefon o kodu tanıyıp oyuncuya anlaşılır
bir cümle gösterir. Kod tanınmazsa oyuncu **"An error occurred"** görür — ve kimse fark etmez.

ÖLÇÜLDÜ (2026-09-06): sunucunun `ErrorCode` enum'undaki **17 koddan 8'i** iOS kaynaklarında
HİÇBİR YERDE geçmiyordu: CONFLICT · UNAUTHORIZED_REQUEST · FORBIDDEN_REQUEST ·
**AGE_REQUIREMENT_NOT_MET** · RATE_LIMITED{,_NETWORK,_USER,_SIGNUP}.
En pahalısı yaş kapısıydı: sunucu o kodu TAM DA istemci doğru cümleyi kurabilsin diye eklemişti
(`error.ts` yorumu: *"403'ün varsayılanı INVALID_CREDENTIAL'dı; istemci 'yetkiniz yok' diyordu"*)
ve istemci onu HİÇ öğrenmemişti — kayıt hunisinin tam ortasında.
Aynı sınıfın kardeşi ⑮'te ölçülmüştü: sunucu `INVALID_CREDENTİAL` (Türkçe **İ**) dönüyordu.

⚠ ÇAPRAZ-DEPO TUZAĞI (DURUM'da yazılı): "karşı depo yoksa nöbet sessizce yeşil" bu deponun bilinen
kusuru. Bu yüzden sözleşme bir ANLIK GÖRÜNTÜ dosyasında yaşar (`sunucu-hata-kodlari.txt`):
kural 1-3 HER makinede koşar; sunucu deposu VARSA kural 4 ayrıca anlık görüntünün bayat olup
olmadığını ölçer ve başarı satırı hangisinin koştuğunu SÖYLER.

Korunanlar:
  1. Anlık görüntüdeki HER kod `AppErrorCode` ham değerlerinde VAR.
  2. Anlık görüntüdeki HER kod `ErrorMapper.backendErrorMap` anahtarlarında VAR (kod tanınıp
     CÜMLEYE çevrilmeli; yalnız enum'a eklemek oyuncuya hiçbir şey söylemez).
  3. Kodlar SAF ASCII (`[A-Z0-9_]`) — "İ" vakası ikinci kez doğmasın.
  4. Sunucu deposu erişilebilirse: anlık görüntü CANLI enum ile birebir (bayat = kırmızı).
  5. VAKUM: anlık görüntü en az 10 kod taşır (boş dosya "hepsi eşleşti" demek olurdu).

Mutasyon: bir kod `AppErrorCode`dan düşer ⇒ 🔴 · mapper girdisi silinir ⇒ 🔴 ·
anlık görüntüye Türkçe İ'li kod ⇒ 🔴 · anlık görüntü canlı enum'dan sapar ⇒ 🔴 · dosya boşalır ⇒ 🔴.
"""
import re, sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
APP = KOK / "CryptoHighway"
ANLIK = Path(__file__).resolve().parent / "sunucu-hata-kodlari.txt"
APPERR = APP / "Model/AppError.swift"
MAPPER = APP / "Utils/ErrorMapper.swift"
# Sunucu deposu (varsa) — bu makinedeki kanonik yol.
SUNUCU = Path("/Users/ustareader/Documents/CryptoH1/CryptoHighwayServer/.claude/worktrees/kusak-0/src/core/types/error.ts")

ASCII_KOD = re.compile(r"^[A-Z0-9_]+$")


def anlik_kodlar() -> list:
    if not ANLIK.exists():
        return []
    satirlar = ANLIK.read_text(encoding="utf-8").splitlines()
    return [s.strip() for s in satirlar if s.strip() and not s.lstrip().startswith("#")]


def canli_kodlar():
    """Sunucu deposu erişilebilirse canlı enum; değilse None (ÖLÇÜLEMEDİ)."""
    if not SUNUCU.exists():
        return None
    m = re.search(r"export enum ErrorCode \{(.*?)\n\}", SUNUCU.read_text(encoding="utf-8"), re.S)
    if not m:
        return None
    return re.findall(r"^\s*\w+\s*=\s*'([^']+)'", m.group(1), re.M)


def main() -> int:
    hata = []
    kodlar = anlik_kodlar()

    # 5. VAKUM
    if len(kodlar) < 10:
        hata.append(f"anlık görüntü {len(kodlar)} kod taşıyor (en az 10) — boş dosya 'hepsi eşleşti' derdi")

    # 3. ASCII
    for k in kodlar:
        if not ASCII_KOD.match(k):
            hata.append(f"ASCII DIŞI / biçimsiz kod: {k!r} — 'İ' vakası (⑮) ikinci kez doğuyor")

    if not APPERR.exists() or not MAPPER.exists():
        hata.append("AppError.swift / ErrorMapper.swift bulunamadı (vakum)")
        kodlar = []

    if kodlar:
        apperr = APPERR.read_text(encoding="utf-8")
        mapper = MAPPER.read_text(encoding="utf-8")
        m = re.search(r"enum AppErrorCode: String \{(.*?)\n\}", apperr, re.S)
        ham = set(re.findall(r'=\s*"([^"]+)"', m.group(1))) if m else set()
        if not ham:
            hata.append("AppErrorCode ham değerleri okunamadı (vakum)")
        # backendErrorMap anahtarları
        mm = re.search(r"backendErrorMap:\s*\n?\s*\[String: \(code: AppErrorCode, key: String\)\] = \[(.*?)\n\s*\]", mapper, re.S)
        anahtarlar = set(re.findall(r'^\s*"([A-Z0-9_]+)":', mm.group(1), re.M)) if mm else set()
        if not anahtarlar:
            hata.append("backendErrorMap anahtarları okunamadı (vakum)")

        for k in kodlar:
            if k not in ham:
                hata.append(f"`{k}` AppErrorCode'da YOK — sunucu bu kodu yolluyor, istemci tanımıyor")
            if k not in anahtarlar:
                hata.append(f"`{k}` ErrorMapper'da YOK — kod tanınsa bile oyuncuya CÜMLE olmuyor "
                            "(\"An error occurred\")")

    # 4. anlık görüntü bayat mı (sunucu deposu varsa)
    canli = canli_kodlar()
    if canli is not None:
        eksik = [k for k in canli if k not in kodlar]
        fazla = [k for k in kodlar if k not in canli]
        if eksik:
            hata.append(f"anlık görüntü BAYAT — sunucuda yeni kod(lar): {eksik}")
        if fazla:
            hata.append(f"anlık görüntüde sunucuda OLMAYAN kod(lar): {fazla}")

    if hata:
        print("🔴 HATA SÖZLEŞMESİ NÖBETİ")
        for h in hata:
            print(f"   • {h}")
        print("   Kural: sunucunun her hata kodu iOS'ta hem TANINIR hem CÜMLEYE çevrilir.")
        print(f"   Anlık görüntü: {ANLIK.relative_to(KOK)}")
        return 1
    tazelik = ("sunucu deposu okundu, anlık görüntü GÜNCEL" if canli is not None
               else "⚠ sunucu deposu YOK → tazelik ÖLÇÜLEMEDİ (kural 1-3 koştu)")
    print(f"✅ hata sözleşmesi: {len(kodlar)} kod tanınıyor ve cümleye çevriliyor · {tazelik}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

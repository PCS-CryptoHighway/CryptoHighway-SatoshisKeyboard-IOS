#!/usr/bin/env python3
"""
SAHİPSİZ YÜZEY DİLİ — hangi EKRAN hâlâ İngilizce basıyor (PK-dil-25, 2026-09-07)

═══ KÖR NOKTA ═════════════════════════════════════════════════════════════
`strings_doctor` ham nesri ZATEN ölçüyor ve mandallıyor (C8 · C10 · C11 ·
C12 · C13 · C14 · C19). Ama çıktısı **düz bir satır listesidir**:
`dosya:satır "metin"`. Yani *"kaç ham dize var"* sorusunun cevabı var,
*"hangi EKRANDA oyuncu İngilizce görüyor"* sorusununki YOK.

Bir yüzey böylece **kimsenin sorumluluğunda olmadan** İngilizce taşıyabilir —
sayı mandallı olduğu için toplam artmaz, ama o ekran yıllarca öyle kalır.
GEREK-2266 (T7 AN: her yüzey bir ANa bağlıdır ve metni o ANın diliyle
yazılır) tam olarak bunu yasaklıyor.

═══ NE YAPIYOR ════════════════════════════════════════════════════════════
`strings_doctor` bulgularını `piksel/yuzeyler.json`daki 131 yüzeyin `dosya`
alanına EŞLER ve **yüzey başına** sayı basar. Böylece liste bir ENVANTERDEN
bir ADRESE döner: *"ApplySignalSheet 3 ham dize taşıyor"*.

⚠ `dilSahibi` alanı EKLENMEDİ ve bu bilinçli: kalem `yuzeyler.json`a yeni bir
alan istiyordu, ama 131 yüzeye elle sahip atamak bir SPEC kararıdır ve
ölçülebilir zararı kapatmaz. Zarar *"hangi ekran İngilizce"*dir; adres
`dosya` alanından ZATEN türetilebiliyor. Var olan veriden türetilebilen bir
şeyi elle yazmak, iki kaynağın bir gün ayrışması demektir.

═══ MANDAL ════════════════════════════════════════════════════════════════
Ham dize taşıyan YÜZEY sayısı ARTAMAZ. Toplam dize sayısını `strings_doctor`
zaten mandallıyor; bu kapı **yayılmayı** durdurur: aynı borç daha çok ekrana
dağılamaz.

MUTASYON KANITI:
  MS1 yeni bir yüzeye ham nesir eklenir        → 🔴 yüzey sayısı arttı
  MS2 yüzey haritası boşalır (vakum)            → 🔴
  MS3 taban silinir                             → 🔴 mandalsız kapı ölçmez
  MS4 eşleştirme kapatılır (dedektör susar)     → 🔴 vakum (öz-sınama)
"""
import argparse
import io
import json
import re
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
DOCTOR = KOK / "tools/i18n/strings_doctor.py"
YUZEYLER = Path.home() / ".claude/plans/piksel/yuzeyler.json"
TABAN = Path(__file__).resolve().parent / "sahipsiz_yuzey_taban.txt"

# `      CryptoHighway/…/X.swift:103 "24h Vol"` — strings_doctor bulgu satırı.
BULGU = re.compile(r"^\s+(CryptoHighway/\S+\.swift):(\d+)\s+\"(.*)\"\s*$")


def yuzey_haritasi():
    """`dosya` → yüzey adları. Bir dosya birden çok yüzey barındırabilir."""
    d = json.loads(YUZEYLER.read_text(encoding="utf-8"))["yuzeyler"]
    h = {}
    for s in d:
        yol = s.get("dosya")
        if yol:
            h.setdefault(yol, []).append(s["ad"])
    return h


def doctor_bulgulari():
    """🔴 `--tam` ZORUNLU — bayraksız çıktı KIRPILIR.

    İlk yazdığımda bayraksız çağırıyordum ve 21 bulgu ayrıştırıyordum.
    Ölçünce çıktının kırpıldığı görüldü: *"… +739 daha"* · *"… +163 daha"* ·
    *"… +109 daha"*. Yani yüzey sayımı verinin **~%2'si** üstüne kuruluyordu
    ve mandal SAHTE bir kapı olacaktı — hem de "yeşil" görünen bir kapı
    ([[feedback_vakum_basari]]: aracın başarısızlığı başarısıyla aynı şekle
    sahip olabilir).
    """
    r = subprocess.run(["python3", str(DOCTOR), "--tam"], cwd=KOK,
                       capture_output=True, text=True)
    ham = r.stdout or ""
    # 🔴 KIRPMA NÖBETİ: `--tam` bir gün adını değiştirirse sessizce örneğe
    # döneriz. Kırpma işareti çıktıda GÖRÜNÜRSE kapı KIRMIZI yanar.
    if re.search(r"…\s*\+\d+\s*daha", ham):
        return None
    out = []
    for l in ham.split("\n"):
        m = BULGU.match(l)
        if m:
            out.append((m.group(1), int(m.group(2)), m.group(3)))
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--mandalla", action="store_true")
    ap.add_argument("--liste", action="store_true")
    a = ap.parse_args()

    # 🔴 VAKUM-1: kaynaklar okunabiliyor mu.
    for p in (DOCTOR, YUZEYLER):
        if not p.exists():
            print(f"🔴 VAKUM: {p.name} YOK — bu kapı ÖLÇMÜYOR")
            return 1
    harita = yuzey_haritasi()
    # ⚠ EŞİK YÜZEY SAYISINA BAĞLI, DOSYA SAYISINA DEĞİL — ilk yazdığımda
    # `len(harita) < 100` yazmıştım ve kapı KENDİ VARSAYIMIMI yakaladı:
    # 131 yüzey yalnız **77 dosyada** yaşıyor (bir görünümde hem alert hem
    # sheet olabilir). 131'den 131 dosya beklemek bir ham-sayı hatasıydı
    # ([[feedback_ham_sayi_yaniltir]]).
    toplam_yuzey = sum(len(v) for v in harita.values())
    if toplam_yuzey < 120:
        print(f"🔴 VAKUM: yüzey haritası {toplam_yuzey} yüzey / {len(harita)} dosya "
              "— 131 yüzey bekleniyor, harita budanmış")
        return 1

    # 🔴 VAKUM-2: kapı KENDİ EŞLEŞTİRME KARARINI da sınar (MS4). Tek satırlık
    # bir eşleşme silinince kapı sessizce "0 yüzey" der ve YEŞİL yanar.
    _karar = [
        l.strip() for l in Path(__file__).read_text(encoding="utf-8").splitlines()
        if l.strip().startswith("if yol.endswith")
    ]
    if not _karar:
        print("🔴 VAKUM: eşleştirme KARAR SATIRI kayıp — bu kapı ÖLÇMÜYOR")
        return 1

    bulgular = doctor_bulgulari()
    if bulgular is None:
        print("🔴 KIRPILMIŞ ÇIKTI — `strings_doctor --tam` yine de kırpıyor "
              "(`… +N daha` görüldü).")
        print("   Örnek üstüne kurulan bir mandal SAHTE bir kapıdır; ölçüm YAPILMADI.")
        return 1
    if not bulgular:
        print("🔴 VAKUM: strings_doctor HİÇ bulgu satırı vermedi — çıktı biçimi "
              "değişmiş olabilir. 0 bulgu bir başarı değil bir KÖRLÜKTÜR.")
        return 1

    # Bulgu yolu `CryptoHighway/…` ile başlar; yuzeyler.json yolu o ön ek OLMADAN.
    yuzey_sayac: dict[str, int] = {}
    for yol, _satir, _metin in bulgular:
        for anahtar, adlar in harita.items():
            if yol.endswith(anahtar):
                for ad in adlar:
                    yuzey_sayac[ad] = yuzey_sayac.get(ad, 0) + 1
                break

    n = len(yuzey_sayac)

    if a.liste:
        for ad, c in sorted(yuzey_sayac.items(), key=lambda x: -x[1]):
            print(f"  {c:>3}  {ad}")

    if a.mandalla:
        eski = int(io.open(TABAN, encoding="utf-8").read().split()[0]) if TABAN.exists() else n
        if n > eski:
            print(f"🔴 MANDAL YÜKSELTİLEMEZ: bugün {n} yüzey, taban {eski}. "
                  "Borcu daha çok ekrana yaymak bir ayar değil bir KUSURDUR.")
            return 1
        io.open(TABAN, "w", encoding="utf-8").write(
            f"{n}\n"
            "# SAHİPSİZ YÜZEY DİLİ TABANI (PK-dil-25) — ham nesir TAŞIYAN YÜZEY sayısı.\n"
            "# strings_doctor toplam DİZE sayısını mandallıyor; bu kapı YAYILMAYI durdurur:\n"
            "# aynı borç daha çok EKRANA dağılamaz. Sayı ARTAMAZ.\n")
        print(f"🔩 MANDAL → {eski} → {n} yüzey")
        return 0

    if not TABAN.exists():
        print(f"🔴 TABAN YOK ({TABAN.name}) — kapı ölçemez. `--mandalla` ile kurulur.")
        return 1
    taban = int(io.open(TABAN, encoding="utf-8").read().split()[0])

    if n > taban:
        print(f"🔴 SAHİPSİZ YÜZEY ARTTI — {n} > taban {taban}")
        print("   Ham İngilizce nesir daha çok EKRANA yayıldı. GEREK-2266:")
        print("   her yüzey bir ANa bağlıdır ve metni o ANın diliyle yazılır.")
        for ad, c in sorted(yuzey_sayac.items(), key=lambda x: -x[1])[:8]:
            print(f"     {c:>3}  {ad}")
        return 1
    if n < taban:
        print(f"✅ ham nesir taşıyan yüzey {n} < taban {taban} — DÜŞTÜ. "
              "`--mandalla` ile çek.")
        return 0
    print(f"✅ ham nesir taşıyan yüzey {n} = taban {taban} — yayılmadı "
          f"({len(bulgular)} bulgu · {len(harita)} yüzey dosyası eşlendi)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

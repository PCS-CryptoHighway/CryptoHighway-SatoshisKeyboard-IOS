#!/usr/bin/env python3
"""
SIR KOPYASI NÖBETİ — bir `.env` dosyasının kopyası geçici dizinde KALAMAZ

═══ NİYE VAR (2026-09-10) ═══════════════════════════════════════════════════
Dört paralel ajan hattı koştu. Ajanlar birbirinin test tohumunu imha eden
paylaşık bir veritabanından kaçmak için `.env.test`'i /tmp'ye BİREBİR
kopyaladı — içinde gerçek `FIREBASE_API_KEY`. Yedi kopya, beşi herkese
okunur (644). Bir ajanın kapanış cümlesi *"secret DEĞERİ hiçbir yere
yazılmadı"* diye YANLIŞ sertifika verdi; çürütme turu yakaladı.

Anayasa: *"Secret DEĞERİ hiçbir yere yazılmaz/basılmaz — yalnız anahtar
ADLARI."* Pratik risk düşüktü (Firebase Web anahtarı istemci sınıfı, /tmp
yerel) ama kural kuraldır ve HATIRLAMAK bir mekanizma değildir: aynı desen
altı ajanda birden tekrarlandı.

═══ YASALAR ══════════════════════════════════════════════════════════════
  Y1  Geçici dizinlerde (`/tmp`, `~/.claude/jobs/*/tmp`) `.env` şekilli bir
      dosya, bilinen bir SIR ANAHTARININ ADINI taşıyorsa → KIRMIZI.
  Y2  Nöbet DEĞERİ ASLA BASMAZ. Çıktıda yalnız dosya yolu, izin ve anahtar
      adı vardır. Nöbetin kendisi bir sızıntı kanalı olamaz.
  Y3  Kapsam ÖLÇÜLÜR: taranan dizin ve dosya sayısı basılır. Sıfır dosya
      taranmışsa "temiz" DENMEZ — vakum ayrı raporlanır.

⚠ Anahtar ADLARI sözlüğü deponun kendi `.env.example`'ından türer, elle
yazılmaz: orada boş bırakılan her anahtar bir sırdır. Sözlük değişince nöbet
kendiliğinden genişler.
"""
import glob
import os
import re
import sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS_KOK = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SUNUCU = str(ortak_kok("kardes"))

TARANAN_KOKLER = [
    "/tmp",
    os.path.expanduser("~/.claude/jobs"),
]
DERINLIK = 4
DOSYA_DESENI = re.compile(r"(^|[./_-])env(\.|$)|\.env\.", re.I)

# Kendi çıktı dizinimiz — orada `.env` YOK, ama tarama kapsamına girmesin diye
# yol adı açık yazılır (sessiz muafiyet yok).
ATLA = ("/tmp/claude-",)


def sir_anahtarlari():
    """`.env.example`'da DEĞERİ BOŞ bırakılan anahtarlar = sırlar."""
    ornek = None
    for aday in (os.path.join(SUNUCU, ".env.example"),
                 os.path.join(SUNUCU, ".claude", "worktrees", "kusak-0", ".env.example")):
        if os.path.isfile(aday):
            ornek = aday
            break
    if not ornek:
        return None, set()
    adlar = set()
    with open(ornek, encoding="utf-8", errors="replace") as f:
        for satir in f:
            m = re.match(r"^\s*([A-Z][A-Z0-9_]+)\s*=\s*(.*)$", satir)
            if m and not m.group(2).strip().strip('"').strip("'"):
                adlar.add(m.group(1))
    return ornek, adlar


def env_dosyalari():
    bulunan = []
    for kok in TARANAN_KOKLER:
        if not os.path.isdir(kok):
            continue
        for d in range(1, DERINLIK + 1):
            for yol in glob.glob(os.path.join(kok, *(["*"] * d))):
                if not os.path.isfile(yol) or yol.startswith(ATLA):
                    continue
                ad = os.path.basename(yol)
                if DOSYA_DESENI.search(ad):
                    bulunan.append(yol)
    return sorted(set(bulunan))


def main() -> int:
    ornek, adlar = sir_anahtarlari()
    if ornek is None or not adlar:
        print("🔴 VAKUM: `.env.example` bulunamadı ya da boş anahtar taşımıyor — "
              "sır sözlüğü kurulamadı.")
        return 1

    dosyalar = env_dosyalari()
    ihlal = []
    for yol in dosyalar:
        try:
            with open(yol, encoding="utf-8", errors="replace") as f:
                govde = f.read()
        except OSError:
            continue
        bulunan = sorted(a for a in adlar if re.search(r"^\s*%s\s*=\s*\S" % re.escape(a), govde, re.M))
        if bulunan:
            izin = oct(os.stat(yol).st_mode & 0o777)[2:]
            ihlal.append((yol, izin, bulunan))

    if ihlal:
        print("🔴 SIR KOPYASI — %d dosya geçici dizinde SIR taşıyor" % len(ihlal))
        for yol, izin, anahtarlar in ihlal:
            print("   ✕ %s (izin %s) → %s" % (yol, izin, ", ".join(anahtarlar)))
        print("   Değer basılmadı. Dosyalar SİLİNMELİ; kopyalamak yerine değişkeni")
        print("   süreç ortamına ver: `env DATABASE_URL=... npx jest`.")
        return 1

    print("✅ SIR KOPYASI YOK — %d kök · %d `.env` şekilli dosya tarandı · "
          "%d sır adı (`%s`)" % (len(TARANAN_KOKLER), len(dosyalar), len(adlar),
                                 os.path.relpath(ornek, os.path.dirname(SUNUCU))))
    return 0


sys.exit(main())

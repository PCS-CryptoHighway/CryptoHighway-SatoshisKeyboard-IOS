#!/usr/bin/env python3
"""
DÜRÜST SERİ NÖBETİ — sıfırlanan sayaç ne yalan söyler ne kazanımı siler.

═══ NİYE VAR ════════════════════════════════════════════════════════════════
Sunucu iki alanı KIRILINCA SIFIRLAR:

    UserMissionProgress.currentStreak      → 0   (gün kaçırılınca)
    UserMissionProgress.currentChainCount  → 1   (seri kırılınca)

ve ikisinin de KALICI ikizini ayrıca tutar (`longestStreak`,
`longestChainCount`) — `Math.max(...)` ile yazılır, yani ASLA gerilemez.
Sunucunun kendi cümlesi: *"kırılma işareti silmez, tekrar da açmaz"*
(`mission.progress.service.ts:306`).

İstemci bu ayrımı YEDİ yerde kaçırdı. İki ayrı kusur doğuyordu:

  ① BAYAT SAYAÇ (gösterim). Sunucu sayacı BİR SONRAKİ OYUNA kadar
    sıfırlamaz. Faz `lastActiveDate`ten hesaplanır, sayı ham okunur ⇒ aynı
    kart hem "1 DAY STREAK" hem "Streak broken" der
    (`karne/probe/streak.png`), hatta AYNI EKRANDA üst şerit "DAY ONE"
    derken kahraman kartı "1 DAY" der (`karne/probe/activity.png`).
    Kural tek yerde: `DurustSeri.gosterilecek(sayac:sonAktifISO:)`.

  ② KAZANILAN GERİ ALINMASI (kalıcı hâl). Sıfırlanan sayaç bir KAZANIM
    durumunu belirlerse, bir gün kaçıran oyuncu KAZANDIĞI rozeti/karoyu
    yeniden KİLİTLİ görür. 2026-08-12'de `currentChainCount` için tam bu
    kusur bulundu ve kalıcı alana geçildi — ama AYNI DOSYADA, o notun bir
    satır yukarısında `currentStreak` beş başarımı besliyordu (2026-09-13).

⚠ BU NÖBETİN KENDİ SEBEBİ: kusur yedinci kez çıktı. İlk altı çözüm birer
  YORUMDU; yorum bir sonraki dosyaya gelmez. [[feedback_hatirlamak_mekanizma_degil]]

═══ NE YAPAR ════════════════════════════════════════════════════════════════
YASA-1 · GÖSTERİM: `signalProgress?.currentStreak` okuyan her yer ya
         `DurustSeri.gosterilecek(` içinden geçer, ya bir `.onChange(of:`
         tetiğidir (gösterim değil), ya da gerekçeli MUAF listesindedir.

YASA-2 · KAZANIM (satır): SIFIRLANAN bir alan (`currentStreak` /
         `currentChainCount`) bir KALICI HÂL işaretiyle (`unlocked:`,
         `kazanilmis`, `sealed`, `earned`, `muhurlu`) AYNI ifadede duramaz.

YASA-2b · KANIT ÇEKİRDEĞİ (çağrı): kalıcı hâl işareti ÜRETEN tipler
         (`kazanilmis` / `unlocked:` / `sealed` yazan `struct`/`enum`/`class`)
         KANIT ÇEKİRDEĞİDİR. Bir sıfırlanan alan bu tiplerden birinin ÇAĞRI
         PARANTEZİNİN İÇİNE giremez — sarmalanmış olsa bile, çünkü doğru
         cevap sıfır göstermek değil KALICI alanı okumaktır.
         ⚠ Çekirdek listesi ELLE YAZILMAZ, TÜRETİLİR: elle yazılan liste yeni
           yüzeyi görmez [[feedback_varlik_sorgusu_kordur]].
         ⚠ NİYE DOSYA DEĞİL ÇAĞRI: ilk hâli dosya düzeyindeydi ve SERİ
           ekranının tamamını yanlış kırmızı yaptı — o ekran hem canlı seri
           GÖSTERİR hem mühür kelimesi taşır. Kapsamı dosyaya genişletmek
           kimsenin vermediği bir af değil, kimsenin istemediği bir cezaydı.
         ⚠ BİLİNEN SINIR: çağrı yerinde işaret YOKSA (dolap `seri:` ile
           çağırıyordu) YASA-2 satır kuralı yakalamaz; onu bu yasa yakalar.

YASA-3 · VAKUM: tarama çok az dosya gördüyse ya da hiç çapa bulamadıysa
         nöbet YEŞİL DEĞİL KÖR sayılır — aracın başarısızlığı başarısına
         benzeyemez. [[feedback_vakum_basari]]

Yorumlar sökülür: kusuru ANLATAN satır ihlal değildir
([[feedback_yorum_kodu_taklit_eder]]).
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from ortak.kaynak import yorumsuz  # noqa: E402

KOK = Path(__file__).resolve().parents[2] / "CryptoHighway"

# ── Sunucunun KIRILINCA sıfırladığı alanlar ──────────────────────────────
SIFIRLANAN = ("currentStreak", "currentChainCount")

# ── Kalıcı hâl işaretleri (YASA-2) ───────────────────────────────────────
# Bir ifadede bunlardan biri geçiyorsa orada KAZANILMIŞ bir hâl kararı var.
KALICI_HAL = re.compile(
    r"\bunlocked\s*:|\bkazanilmis\b|\bsealed\b|\bearned\b|\bmuhurlu\b")

# ── Seri/zincir sayaçları — KANIT YÜZEYİ türetmesinin ikinci yarısı ──────
SAYACLAR = re.compile(
    r"\bcurrentStreak\b|\bcurrentChainCount\b|\blongestStreak\b|\blongestChainCount\b")

# Tip bildirimi — kanıt çekirdeği adlarını buradan türetiriz.
TIP_BILDIRIMI = re.compile(
    r"^\s*(?:public |private |internal |fileprivate |final |@\w+\s+)*"
    r"(?:struct|enum|class|actor)\s+(\w+)", re.M)


def _cagri_parantezi(kod: str, acilis: int) -> str:
    """`(` konumundan dengeli kapanışa kadarki argüman metni."""
    derinlik, i, n = 0, acilis, len(kod)
    while i < n:
        if kod[i] == "(":
            derinlik += 1
        elif kod[i] == ")":
            derinlik -= 1
            if derinlik == 0:
                return kod[acilis + 1:i]
        i += 1
    return kod[acilis + 1:]

# ── Gösterim çapası (YASA-1) ─────────────────────────────────────────────
# Yalnız SUNUCU ilerlemesinin serisi; başka tiplerin kendi `currentStreak`
# alanları (AnteroomProgress · TollAhead · InterchangeCore · LFAResult)
# bu yasanın konusu DEĞİLDİR — onlar sunucunun bayat alanı değil, o an
# hesaplanan yerel değerlerdir.
#
# ⚠ TAKMA AD KAÇIRIYORDU: ilk hâl yalnız `signalProgress?.currentStreak`
#   arıyordu; iki başlık dosyası alanı önce yerel bir ada bağlıyor
#   (`let p = signalVM.signalProgress`) ve `p?.currentStreak` yazıyor. O
#   biçim nöbetin gözüne HİÇ görünmüyordu — yani nöbet, kapattığını
#   sandığı iki yeri hiç görmemişti. Takma adlar dosya başına TÜRETİLİR.
TAKMA_AD = (
    re.compile(r"\blet\s+(\w+)\s*=\s*[\w.]*\bsignalProgress\b"),
    re.compile(r"\b(?:let|var)\s+(\w+)\s*:\s*SignalProgress\b"),
)
GECIT = "DurustSeri.gosterilecek("
TETIK = ".onChange(of:"


def _capalar(kod: str) -> re.Pattern:
    """Bu dosyada SUNUCU serisini taşıyan her adın `.currentStreak` okuması."""
    adlar = {"signalProgress"}
    for kalip in TAKMA_AD:
        adlar.update(kalip.findall(kod))
    ayrik = "|".join(sorted(re.escape(a) for a in adlar))
    return re.compile(r"\b(?:" + ayrik + r")[?!]?\.currentStreak\b")


def _sifir_okumalari(kod: str) -> re.Pattern:
    """Aynı adlar üzerinden SIFIRLANAN iki alanın okuması (YASA-2b)."""
    adlar = {"signalProgress"}
    for kalip in TAKMA_AD:
        adlar.update(kalip.findall(kod))
    ayrik = "|".join(sorted(re.escape(a) for a in adlar))
    return re.compile(
        r"\b(?:" + ayrik + r")[?!]?\.(?:currentStreak|currentChainCount)\b")

# ── MUAF — her satırın GEREKÇESİ yazılır, yoksa muafiyet yoktur ───────────
# [[feedback_muhur_kapsami_tiptir]]: muafiyet DOSYAYA değil, gerekçeye bağlıdır.
MUAF: dict[tuple[str, str], str] = {
    ("Components/Identity/LineDepthRail.swift", "currentStreak"):
        "TAVAN bir gösterim değil bir HESAP girdisi: hat derinliği tavanı "
        "sunucuda da CANLI (gün kaçırılınca düşer, InterchangeCore.swift:101). "
        "Kalıcı alan kullanmak tavanı YANLIŞ yükseltirdi.",
}


def _muaf_mi(bagil: str, satir: str) -> bool:
    for (yol, alan), gerekce in MUAF.items():
        if bagil.endswith(yol) and alan in satir and gerekce.strip():
            return True
    return False


def main() -> int:
    ihlal: list[str] = []
    dosya = 0
    capa = 0          # YASA-1 çapası kaç kez görüldü
    sifir_capa = 0    # YASA-2 alanları kaç kez görüldü
    kanit_yuzeyi: list[str] = []   # YASA-2b türetilen çekirdek adları

    agac: list[tuple[str, str]] = []
    for yol in sorted(KOK.rglob("*.swift")):
        try:
            ham = yol.read_text(encoding="utf-8")
        except OSError:
            continue
        dosya += 1
        agac.append((str(yol.relative_to(KOK.parent)), yorumsuz(ham)))

    # ── GEÇİŞ 1 · KANIT ÇEKİRDEĞİ ADLARINI TÜRET ─────────────────────────
    for bagil, kod in agac:
        if not KALICI_HAL.search(kod):
            continue
        for ad in TIP_BILDIRIMI.findall(kod):
            kanit_yuzeyi.append(ad)
    cekirdekler = sorted(set(kanit_yuzeyi))

    # ── GEÇİŞ 2 · YASALAR ────────────────────────────────────────────────
    for bagil, kod in agac:
        satirlar = kod.splitlines()
        capa_kalibi = _capalar(kod)
        sifir_kalibi = _sifir_okumalari(kod)

        # YASA-2b — çekirdek çağrısının parantezinde sıfırlanan alan
        for ad in cekirdekler:
            for m in re.finditer(r"\b" + re.escape(ad) + r"(?:\.\w+)?\s*\(", kod):
                args = _cagri_parantezi(kod, m.end() - 1)
                if sifir_kalibi.search(args):
                    no = kod[:m.start()].count("\n") + 1
                    if _muaf_mi(bagil, args):
                        continue
                    ihlal.append(
                        f"Y2b · {bagil}:{no} — KANIT ÇEKİRDEĞİ `{ad}` çağrısına "
                        f"sıfırlanan alan giriyor; kazanılan geri alınır "
                        f"« {args.strip()[:90]} »")


        for no, satir in enumerate(satirlar, 1):
            # ── YASA-1 · GÖSTERİM ────────────────────────────────────────
            if capa_kalibi.search(satir):
                capa += 1
                # `DurustSeri.gosterilecek(` çağrısı satırlara bölünebilir:
                # çağrının açıldığı satırdan itibaren aynı ifadedeyiz.
                blok = "\n".join(satirlar[max(0, no - 4):no])
                if GECIT not in blok and TETIK not in blok \
                        and not _muaf_mi(bagil, satir):
                    ihlal.append(
                        f"Y1 · {bagil}:{no} — `currentStreak` HAM okunuyor; "
                        f"kırık seri bayat sayı gösterir « {satir.strip()[:90]} »")

            # ── YASA-2 · KAZANIM ─────────────────────────────────────────
            for alan in SIFIRLANAN:
                if alan in satir:
                    sifir_capa += 1
                    if KALICI_HAL.search(satir):
                        ihlal.append(
                            f"Y2 · {bagil}:{no} — SIFIRLANAN alan `{alan}` bir KALICI "
                            f"hâli belirliyor; kazanılan geri alınır "
                            f"« {satir.strip()[:90]} »")

    # ── YASA-3 · VAKUM ───────────────────────────────────────────────────
    # Mandal: 2026-09-13 ölçümü 715 / 15 / 58 / 167. Taban aşağı çekilmez —
    # çapanın erimesi bir temizlik değil bir KÖRLEŞMEDİR.
    EN_AZ_DOSYA, EN_AZ_CAPA, EN_AZ_SIFIR, EN_AZ_YUZEY = 400, 12, 40, 100
    if (dosya < EN_AZ_DOSYA or capa < EN_AZ_CAPA
            or sifir_capa < EN_AZ_SIFIR or len(cekirdekler) < EN_AZ_YUZEY):
        print(f"🔴 Y3 · VAKUM: {dosya} dosya / {capa} gösterim çapası / "
              f"{sifir_capa} sıfırlanan-alan geçişi / {len(cekirdekler)} kanıt çekirdeği "
              f"görüldü (en az {EN_AZ_DOSYA} / {EN_AZ_CAPA} / {EN_AZ_SIFIR} / "
              f"{EN_AZ_YUZEY}). Tarama KÖR — yeşil sayılmaz.")
        return 1

    if ihlal:
        print(f"🔴 DÜRÜST SERİ — {len(ihlal)} ihlal:")
        for i in ihlal:
            print("   " + i)
        return 1

    print(f"✅ dürüst seri — {dosya} dosya · {capa} gösterim çapası · "
          f"{sifir_capa} sıfırlanan-alan geçişi · {len(cekirdekler)} kanıt çekirdeği · "
          f"{len(MUAF)} gerekçeli muafiyet")
    return 0


sys.exit(main())

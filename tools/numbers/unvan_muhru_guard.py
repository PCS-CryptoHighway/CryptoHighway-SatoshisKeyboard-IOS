#!/usr/bin/env python3
"""
KAZANIM MÜHRÜ NÖBETİ — tahtadaki unvan KÖKENİNİ taşır (21.6, 2026-09-10)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`RankUserScore` unvan kapsülünü KOŞULSUZ `Color.brandGold` ile boyuyordu:

    Text(identityTitle)
        .background(Capsule().fill(Color.brandGold))     ← köken sorulmuyor

Sunucu kökeni ZATEN gönderiyordu — `leaderboard.service.ts#unvanHesapla`
5/5 parçanın BEŞİ DE `EARNED_*` ise `identityTitleEarned = true` yazar ve o
rotanın fastify response şeması YOK, yani serializer alanı kırpmıyor. iOS
tarafında ise `identityTitleEarned` için TOPLAM 0 isabet vardı.
⇒ Kanıt üretiliyor, taşınıyor ve TELEFONDA YERE DÜŞÜYORDU: rütbeyle
kazanılmış bir unvan ile Gold'la toplanmış bir set, aynı tahtada, aynı altın
kapsülle. Bu "zorluk GİZLENEMEZ"in doğrudan ihlalidir
([[user_zorluk_gece_bekcisi]]).

═══ ÇİVİLENEN YEDİ YASA ═════════════════════════════════════════════════════
  Y1 İKİ DİL AYRIDIR      `UnvanMuhru.swift`te altın YALNIZ `kazanilmis*`
                          bağlamasında; `notr*` altın TAŞIYAMAZ ve dosyadaki
                          `brandGold` isabeti TAM 1 olmalıdır.
  Y2 KOŞULSUZ ALTIN YOK   `RankUserScore`ta koşulsuz altın kapsül YASAK; unvan
                          `UnvanMuhruKapsulu` üzerinden ve `kazanilmis:`
                          argümanı SABİT (`true`/`false`) OLAMAZ — karar koda
                          sabit olarak park edilmez.
  Y3 KAFESLER KARIŞMAZ    Mühür dosyası `origin` / `PURCHASE` / `"EARNED"`
                          kelimelerine dokunamaz. `origin` PARA GÜVENLİĞİ
                          kafesidir ve karışımda `PURCHASE`a yapışır; mührü
                          ona bağlamak, rütbeyle kazanılmış bir kalemin
                          Gold'la alınan ikinci kopyasında KANITI SİLERDİ.
  Y4 MÜHÜR SATILMAZ       Mühür dosyasında satın alma/fiyat/Gold sözlüğü YOK.
  Y5 SESSİZLİK PARİTESİ   Mühürsüz hâl VoiceOver'a "mühürsüz" DEMEZ; sesli
                          etiketin else dalı ÇIPLAK unvandır. Ekranda
                          görünmeyen bir suçlama seste de doğmaz.
  Y6 ÖLÇÜLMEMİŞ MALİYET   Mühür dosyasında animasyon YOK (hareket park
                          edildi); ileride eklenirse `RDLMotion` üzerinden
                          ve `repeatForever` varsa `onDisappear` ile.
  Y7 KANALSIZ İÇERİK YOK  Alan modelde tanımlı, liste onu GEÇİYOR ve bileşen
                          gerçekten ÇAĞRILIYOR. Çağrılmayan bileşen ölü
                          içeriktir; güzel olması onu kurtarmaz.

═══ KAPSAM SINIRI — AÇIKÇA ═════════════════════════════════════════════════
Bu nöbet TAHTA yarısını ölçer. İKİZİ ÖLÇMEZ ve ölçmediğini burada söyler:
`NewComponents/Common/IdentityTitleNameplate.swift` oyuncunun KENDİ unvanını
basar ve oradaki `earned` bayrağı "5/5 SET TAM" demektir — "kazanıldı"
demez. Gold'la toplanmış bir set orada BUGÜN de altın plaka alır
([[feedback_ikiz_ekran]]: tek yerde kapatılan kusur ikizinde yaşar). Kapatma
reçetesi raporda; tek çok-noktalı kapı `IdentitySet.refreshSetCompleteBridge`
ve o dosya bir KUTLAMA HOST'udur (başka bir hat orada çalışıyor, dokunulmadı).

MUTASYON KANITI — koşucu `tools/numbers/unvan_muhru_mutasyon.py`, karne
`reports/unvan-muhru-mutasyon-<tarih>.txt` (ilk yazımda "/tmp" deniyordu;
/tmp bir kanıt yeri değildir — depoda görünmeyen kanıt yok hükmündedir):
  MU1 `notrDolgu = Color.brandGold`                     → 🔴 Y1
  MU2 `RankUserScore`ta koşulsuz altın kapsül geri gelir → 🔴 Y2 (+Y7 aynı kök)
  MU3 `kazanilmis: true` sabiti                          → 🔴 Y2 (karar park)
  MU4 çağrı yeri sökülür (bileşen ölü içerik olur)       → 🔴 Y7 (+Y2 aynı kök)
  MU5 mühür dosyası `origin`e dokunur                    → 🔴 Y3
  MU6 mühürsüz sesli hâl "unsealed" der                  → 🔴 Y5
  MU7 `.easeInOut` RDLMotion'sız                          → 🔴 Y6
  MU8 liste `identityTitleEarned:` geçmez                → 🔴 Y7
  MK1 KONTROL: glif literal'i değişir                    → 🟢 KALIR
  MK2 KONTROL: YORUM eski altın kapsülü anlatır          → 🟢 KALIR
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / 'tools' / 'ortak'))
from kaynak import yorumsuz  # noqa: E402  (yol kurulduktan SONRA)

KAYNAK = KOK / "CryptoHighway"
MUHUR = KAYNAK / "Components/LeaderBoard/UnvanMuhru.swift"
SATIR = KAYNAK / "Components/LeaderBoard/RankUserScore.swift"
LISTE = KAYNAK / "Components/LeaderBoard/LeaderBoardListView.swift"
MODEL = KAYNAK / "Model/LeaderBoardData.swift"

# Y2 dedektörü — koşulsuz altın kapsül. Ara boşluk/satır sonu serbest.
KOSULSUZ_ALTIN = re.compile(r"Capsule\(\)\s*\.\s*fill\(\s*Color\.brandGold\s*\)")
# Y1 — `static let ad = deger` bağlamaları.
BAGLAMA = re.compile(r"static\s+let\s+(\w+)\s*(?::[^=]+)?=\s*(.+)")
# Y5 — sesli etiketin ternary'si.
SESLI = re.compile(r"sesliEtiket:\s*String\s*\{\s*(.+?)\s*\}", re.S)
# Y4 — ödeme sözlüğü. `\bGold\b` KASTEN: `brandGold` bir RENK TOKENIDIR,
# para birimi değil; kelime sınırı ikisini ayırır (ölçüldü).
ODEME = [r"\bpurchase", r"\bprice\b", r"\bGold\b", r"\bP1X\b", r"storefront", r"iapManager"]
# Y6 — kapıdan geçmeyen hareket + ölçülmemiş çizim maliyeti.
HAREKET = [r"withAnimation\(", r"\.easeInOut\(", r"\.easeOut\(", r"\.linear\(",
           r"TimelineView", r"Canvas\("]
# Y5 — mühürsüz hâlin SESLİ suçlaması.
SUCLAMA = ["not sealed", "unsealed", "mühürsüz", "satın alınmış", "purchased"]


def oku(y: Path) -> str | None:
    try:
        return y.read_text(encoding="utf-8")
    except OSError:
        return None


def main() -> int:
    # ── VAKUM 0: konu diskte mi. "Dosya yok" bir TEMİZ DEĞİLDİR.
    dosyalar = {"mühür": MUHUR, "satır": SATIR, "liste": LISTE, "model": MODEL}
    ham: dict[str, str] = {}
    for ad, yol in dosyalar.items():
        icerik = oku(yol)
        if icerik is None:
            print(f"🔴 ÖLÇÜLEMEDİ: {ad} dosyası yok ({yol.relative_to(KOK)}) — "
                  "kapı ölçmedi, 'temiz' demeye hakkı yok.")
            return 1
        ham[ad] = icerik
    kod = {ad: yorumsuz(icerik) for ad, icerik in ham.items()}
    satir_sayisi = sum(len(v.split("\n")) for v in ham.values())
    if satir_sayisi < 200:
        print(f"🔴 VAKUM: yalnız {satir_sayisi} satır okundu — yol yanlış.")
        return 1

    # ── VAKUM 1: yorum sökücü çalışıyor mu (yorum kodu TAKLİT EDER).
    if "brandGold" in yorumsuz("// notrDolgu = Color.brandGold"):
        print("🔴 DEDEKTÖR KÖR: yorum sökücü bozuk — yorumdaki altın kod sayılır.")
        return 1
    # ── VAKUM 2: Y2 dedektörü gerçekten ısırıyor mu, ve yalnız KODU mu.
    if not KOSULSUZ_ALTIN.search(".background(Capsule().fill(Color.brandGold))"):
        print("🔴 DEDEKTÖR KÖR: koşulsuz altın numunesi yakalanmadı — kapı hep yeşil.")
        return 1
    if KOSULSUZ_ALTIN.search(yorumsuz("// eski hâl: Capsule().fill(Color.brandGold)")):
        print("🔴 YANLIŞ ALARM: yorumdaki anlatım ihlal sayıldı — "
              "yanlış alarm veren nöbet bir hafta içinde kapatılır.")
        return 1
    # ── KONTROL NUMUNESİ: meşru kazanım bağlaması ihlal SAYILMAMALI.
    ad, deger = BAGLAMA.search("    static let kazanilmisDolgu = Color.brandGold").groups()
    if ad.startswith("notr") or "brandGold" not in deger:
        print("🔴 SINIFLANDIRICI BOZUK: meşru kazanım bağlaması okunamadı.")
        return 1

    bulgular: list[str] = []

    # ── Y1 İKİ DİL AYRIDIR ────────────────────────────────────────────────
    kazanim_altini = 0
    for satir in kod["mühür"].split("\n"):
        m = BAGLAMA.search(satir)
        if not m:
            continue
        isim, deger = m.group(1), m.group(2)
        altin = bool(re.search(r"brandGold|brandAmber", deger))
        if isim.startswith("notr") and altin:
            bulgular.append(f"Y1 · `{isim}` ALTIN taşıyor — satın alınan, kazanılanın dilini giydi.")
        if isim.startswith("kazanilmis") and altin:
            kazanim_altini += 1
    if kazanim_altini == 0:
        bulgular.append("Y1 · kazanım bağlamasında altın YOK — kanıt rengi kaybolmuş "
                        "(mühür varsa görünmeli; yoksa yasa ölçülemez).")
    toplam_altin = len(re.findall(r"brandGold", kod["mühür"]))
    if toplam_altin != 1:
        bulgular.append(f"Y1 · mühür dosyasında {toplam_altin} `brandGold` isabeti var; "
                        "TEK olmalı (iki dil tek yerde tanımlanır, dağılırsa biri ötekine benzer).")

    # ── Y2 KOŞULSUZ ALTIN YOK ─────────────────────────────────────────────
    if KOSULSUZ_ALTIN.search(kod["satır"]):
        bulgular.append("Y2 · `RankUserScore`ta KOŞULSUZ altın kapsül geri geldi — "
                        "kazanılan ile satın alınan aynı görsel dili paylaşamaz.")
    if "UnvanMuhruKapsulu(" not in kod["satır"]:
        bulgular.append("Y2 · unvan `UnvanMuhruKapsulu` üzerinden basılmıyor — "
                        "iki dil tek yerde durmuyor.")
    sabit = re.search(r"kazanilmis:\s*(true|false)\b", kod["satır"])
    if sabit:
        bulgular.append(f"Y2 · `kazanilmis: {sabit.group(1)}` SABİTİ — köken kararı koda "
                        "park edilmiş; hüküm sunucunun, sabitin değil.")

    # ── Y3 KAFESLER KARIŞMAZ ──────────────────────────────────────────────
    for kelime in (r"\borigin\b", r"PURCHASE", r'"EARNED"'):
        if re.search(kelime, kod["mühür"]):
            bulgular.append(f"Y3 · mühür dosyası `{kelime}` kelimesine dokunuyor — "
                            "`origin` PARA GÜVENLİĞİ kafesidir, karışımda PURCHASE'a yapışır "
                            "ve mührü ona bağlamak kanıtı SİLER.")

    # ── Y4 MÜHÜR SATILMAZ ─────────────────────────────────────────────────
    for kalip in ODEME:
        if re.search(kalip, kod["mühür"]):
            bulgular.append(f"Y4 · mühür dosyasında ödeme sözlüğü (`{kalip}`) — "
                            "mühür bir mal değil bir KANITTIR; satılırsa kanıtladığı şey biter.")

    # ── Y5 SESSİZLİK PARİTESİ ─────────────────────────────────────────────
    if "accessibilityLabel(" not in kod["mühür"]:
        bulgular.append("Y5 · sesli etiket YOK — mühür ekranda var, seste yok.")
    m = SESLI.search(kod["mühür"])
    if not m:
        bulgular.append("Y5 · `sesliEtiket` okunamadı — sessizlik paritesi ölçülemiyor.")
    else:
        govde = " ".join(m.group(1).split())
        else_dali = govde.rsplit(":", 1)[-1].strip() if "?" in govde else ""
        if else_dali != "unvan":
            bulgular.append(f"Y5 · mühürsüz sesli hâl çıplak unvan değil (`{else_dali}`) — "
                            "ekranda görünmeyen bir suçlama seste de doğmaz.")
    for s in SUCLAMA:
        if s.lower() in kod["mühür"].lower():
            bulgular.append(f"Y5 · mühürsüz hâl `{s}` diye adlandırılmış — yokluk zaten cümledir.")

    # ── Y6 ÖLÇÜLMEMİŞ MALİYET ─────────────────────────────────────────────
    for kalip in HAREKET:
        for satir in kod["mühür"].split("\n"):
            if re.search(kalip, satir) and "RDLMotion" not in satir:
                bulgular.append(f"Y6 · mühürde kapıdan geçmeyen hareket/çizim (`{kalip}`) — "
                                "taban ölçümü yokken görsel maliyet EKLENMEZ (bütçe 8.33 ms).")
                break
    if "repeatForever" in kod["mühür"] and "onDisappear" not in kod["mühür"]:
        bulgular.append("Y6 · `repeatForever` var ama `onDisappear` yok — sonsuz animasyon durmuyor.")

    # ── Y7 KANALSIZ İÇERİK YOK ────────────────────────────────────────────
    if "identityTitleEarned" not in kod["model"]:
        bulgular.append("Y7 · `LeaderBoardData` kökeni ÇÖZMÜYOR — sunucu gönderiyor, "
                        "telefon yere düşürüyor.")
    if "identityTitleEarned:" not in kod["liste"]:
        bulgular.append("Y7 · liste satıra kökeni GEÇMİYOR — alan çözülüyor ama kullanılmıyor.")
    if "var identityTitleEarned" not in kod["satır"]:
        bulgular.append("Y7 · `RankUserScore` köken alanını almıyor.")
    cagri = 0
    for y in KAYNAK.rglob("*.swift"):
        if y == MUHUR or "/build/" in str(y):
            continue
        icerik = oku(y)
        if icerik and "UnvanMuhruKapsulu(" in yorumsuz(icerik):
            cagri += 1
    if cagri == 0:
        bulgular.append("Y7 · `UnvanMuhruKapsulu` HİÇBİR yerde çağrılmıyor — ölü içerik.")

    if bulgular:
        print(f"🔴 KAZANIM MÜHRÜ: {len(bulgular)} İHLAL")
        for b in bulgular:
            print(f"   ✕ {b}")
        return 1

    print(f"✅ kazanım mührü sağlam — 4 dosya · {satir_sayisi} satır tarandı, "
          f"altın 1 bağlamada, çağrı yeri {cagri}")
    print("   ⓘ kapsam: TAHTA yarısı. İkiz (`IdentityTitleNameplate`, oyuncunun KENDİ "
          "unvanı) bu nöbetin DIŞINDADIR — oradaki `earned` '5/5 set tam' demektir.")
    return 0


if __name__ == "__main__":
    sys.exit(main())

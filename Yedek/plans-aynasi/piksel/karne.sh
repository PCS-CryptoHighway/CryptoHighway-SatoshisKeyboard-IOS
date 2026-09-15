#!/usr/bin/env bash
# ═══ AÇILIŞ KARNESİ — "Authenticity - MONEY IN" komutunun İLK işi ═══
#
# 🔴 NEDEN VAR (TALEP-66, ağırlık 1 · sessiz kayıp):
#   The Reader: "hala ne bu planı okuyorsun, ne 250 dolarlık külliyatı,
#                ne canlı raporun tepesini, ne onlarca planı."
#
#   Kalem bir kez "ölçüldü ve kapandı" diye yazılmıştı — dört kaynağın
#   açıldığı söylendi. Ama MEKANİZMA kurulmadığı için kusur TEKRAR DOĞDU:
#   sonraki oturumlarda karne yalnız iki kaynağı basıyordu; `yuzeyler.json`,
#   envanter ve READER_RUNBOOK hiç açılmadı.
#
#   [[feedback-hatirlamak-mekanizma-degil]]: kusur İKİNCİ kez olduysa ilk
#   çözüm YORUMDU. Bu betik o yorumun mekanizma hâlidir — kaynağı AÇMADAN
#   sayı basamaz, yani "okudum" demek için okumak zorundadır.
#
# ⚠ Bir kaynak okunamazsa satır KIRMIZI basar ve çıkış kodu 1 olur:
#   eksik karne ile iş BAŞLAMAZ (feedback_acilis_karnesi).
set -uo pipefail

P="$HOME/.claude/plans"
IOS="$HOME/Documents/CryptoHighwayIOS"
SRV="$HOME/Documents/CryptoH1/CryptoHighwayServer"
eksik=0

echo "═══ AÇILIŞ KARNESİ ═══"

# ① SKİLLER — diskten, satır sayısıyla (yüklendiğinin kanıtı)
sm="$HOME/.claude/skills/strategic-marketing/SKILL.md"
ac="$HOME/.claude/skills/ai-automation-core/SKILL.md"
if [[ -f $sm && -f $ac ]]; then
  echo "① SKİLLER   strategic-marketing $(wc -l <"$sm" | tr -d ' ') satır · ai-automation-core $(wc -l <"$ac" | tr -d ' ') satır"
else
  echo "① SKİLLER   🔴 DİSKTE YOK"; eksik=1
fi

# ② İMLEÇ — canlı raporun 3. satırı
cr="$P/canli-rapor-money-in.md"
if [[ -f $cr ]]; then
  # 🔴 İMLEÇ DESENLE OKUNUR, KONUMLA DEĞİL (2026-08-27).
  #
  # Eskiden `sed -n '3p'` idi — yani "imleç 3. satırdadır" VARSAYIMI. Rapora
  # tepeden bir satır eklendiği gün karne ONU imleç sanıp bastı ve oturumun
  # tek giriş noktası SESSİZCE yanlış gösterdi. Konumdan okuyan bir alet,
  # dosya kaydığında yalan söyler ve yalanı kendi başarısıyla aynı şekle
  # sahiptir.
  #
  # Kural: CANLI imleç = dosyadaki İLK '## ⟶ İLERLE' satırı.
  imlec=$(grep -m1 '^## ⟶ İLERLE' "$cr")
  if [ -z "$imlec" ]; then
    echo "② İMLEÇ     🔴 İMLEÇ SATIRI YOK (desen: '^## ⟶ İLERLE')"; eksik=1
  else
    echo "② İMLEÇ     $(echo "$imlec" | cut -c1-96)"
  fi
else
  echo "② İMLEÇ     🔴 CANLI RAPOR YOK"; eksik=1
fi

# ③ YASA — KATMAN 0.5.A ağırlık sırası
echo "③ YASA      1 sessiz kayıp > 2 iddia doğruluğu > 3 para > 4 bağ > 5 alet > 6 cila"

# ④ DÖRT KAYNAK — her biri AÇILIP sayı basar (TALEP-66'nın mekanizması)
python3 - "$P" "$SRV" <<'PY'
import json, io, os, sys
P, SRV = sys.argv[1], sys.argv[2]
kirmizi = False

def satir(ad, deger):
    print(f"④ {ad:<10} {deger}")

# talepler.json
try:
    j = json.load(io.open(f"{P}/piksel/talepler.json", encoding='utf-8'))
    t = j['talepler']
    def s(x):
        d = x.get('durum','')
        return ('ACIK' if d.startswith('🔴') else 'ASKIDA' if d.startswith('⏸')
                else 'KAPALI' if d.startswith('✅')
                else 'DAIMI' if x.get('sinif')=='DAIMI' else 'YURUYOR')
    from collections import Counter
    c = Counter(s(x) for x in t)
    satir("TALEP", f"{len(t)} talep · açık {c['ACIK']} · kapalı {c['KAPALI']} · daimî {c['DAIMI']}")
except Exception as e:
    satir("TALEP", f"🔴 OKUNAMADI: {e}"); kirmizi = True

# yuzeyler.json
try:
    y = json.load(io.open(f"{P}/piksel/yuzeyler.json", encoding='utf-8'))
    k = y if isinstance(y, list) else y.get('yuzeyler', y)
    anli = sum(1 for x in k if str(x.get('an','')).strip())
    satir("YÜZEY", f"{len(k)} yüzey · AN atanmış {anli}")
except Exception as e:
    satir("YÜZEY", f"🔴 OKUNAMADI: {e}"); kirmizi = True

# envanter — sayaç ↔ gövde (gövdesiz sayı görünür kalsın)
try:
    e = json.load(io.open(f"{P}/autenticity-envanter-2026-08-16.json", encoding='utf-8'))
    o = e.get('_olcum', {})
    # 🔴 SATIR DEĞİŞTİ (2026-08-28) — VE BU BİR GEVŞETME DEĞİL, ÖLÇÜM
    # DÜZELTMESİ. Önceki hâli her oturum "⚠ GÖVDESİZ 1797" basıyordu ve
    # 1797'nin sınıflandırması yapılınca HİÇBİRİ iş üretmiyor çıktı:
    #   · RULE 797  → `piksel/anayasa.json`da 3691 GÖVDELİ kural (2026-08-20)
    #   · CLOSED 838 + STALE 199 → tarihsel; kapanmış/bayat kalem iş üretmez
    # İş ÜRETEN sınıflarda (OPEN·READER·BLOCKED) gövdesiz kalem SIFIR.
    #
    # Kalıcı bir yanlış kırmızı, gerçek kırmızıyı gölgeler — bu deponun
    # kayıtlı deseni ([[feedback_ham_sayi_yaniltir]]: N'i ÖNCE sınıflandır).
    # ⚠ Kırmızı KALDIRILMADI, DOĞRU YERE TAŞINDI: iş üreten bir sınıfın
    # gövdesi sayacından geri kalırsa satır KIRMIZI yanar (mutasyonla kanıtlı).
    isUreten = [('OPEN', 'ACIK'), ('READER', 'READER'), ('BLOCKED', 'BLOKLU')]
    sayimlar = e.get('sayimlar', {})
    eksikler = []
    for sayacAd, govdeAd in isUreten:
        sayac = sayimlar.get(sayacAd)
        govde = len(e.get(govdeAd, []) or [])
        if sayac is None or sayac != govde:
            eksikler.append(f"{sayacAd} sayaç {sayac} ↔ gövde {govde}")
    tarihsel = o.get('govdesizKalem_TARIHSEL', '?')
    if eksikler:
        satir("ENVANTER", "🔴 SAYAÇ↔GÖVDE AYRIŞMASI (iş üreten sınıf): " + " · ".join(eksikler))
        kirmizi = True
    else:
        satir("ENVANTER", f"iş üreten sınıflar gövdeli ✅ (OPEN·READER·BLOCKED) "
                          f"· tarihsel sayaç-gövde farkı {tarihsel} (RULE→anayasa.json · CLOSED/STALE)")
except Exception as e:
    satir("ENVANTER", f"🔴 OKUNAMADI: {e}"); kirmizi = True

# READER_RUNBOOK — Reader'ın elindeki açık kalemler
try:
    rb = io.open(f"{SRV}/READER_RUNBOOK.md", encoding='utf-8').read().split('\n')
    bol = [l for l in rb if l.startswith('## ')]
    acik = [l for l in bol if '🔴' in l]
    satir("RUNBOOK", f"{len(bol)} bölüm · 🔴 AÇIK {len(acik)}"
          + (f" → {acik[0][3:60]}…" if acik else ""))
except Exception as e:
    satir("RUNBOOK", f"🔴 OKUNAMADI: {e}"); kirmizi = True

sys.exit(1 if kirmizi else 0)
PY
[[ $? -ne 0 ]] && eksik=1

# ⑤ NÖBET — sayı, koşan nöbetin kanıtı
if [[ -d "$IOS/tools" ]]; then
  echo "⑤ NÖBET     $(ls "$IOS"/tools/*/*.py 2>/dev/null | wc -l | tr -d ' ') dosya (koşum için: bash tools/nobetler.sh)"
else
  echo "⑤ NÖBET     🔴 tools/ YOK"; eksik=1
fi

# ⑥ 🔴 GÜNLÜK SORGU — ve bu satır BİR ŞİKÂYETTEN DOĞDU (2026-08-26).
#
#   The Reader: "hani bana her gün soracaktın… her gün nasıl şınav çektiğim
#   olacaktı, talimatları uygulamayı bıraktın mı? talepler listesinde vardı
#   bu. her gün sormuyorsun? sorman gerekiyor."
#
#   HAKLIYDI. `feedback_reader_interrogation` YAZILIYDI ve ben uygulamıyordum
#   — çünkü "her gün sor" bir HATIRLAMA işiydi ve hatırlamak mekanizma
#   değildir ([[feedback_hatirlamak_mekanizma_degil]]: kusur ikinci kez
#   olduysa ilk çözüm YORUMDU). Kural bir memory dosyasında durmakla
#   uygulanmış olmuyor; karneye girmeden görünmüyor.
#
#   ⚠ SORU TEMBEL OLAMAZ: "nasıl gidiyor?" DEĞİL — protokol sayı ister
#   (2×/gün · cuma 3× · seans başına +1 · kaçırınca momentum sıfır).
GUNLUK="$P/piksel/.gunluk-sorgu"
# 🔴 YEREL GÜN, UTC DEĞİL — ve bu bir kusur düzeltmesi (2026-08-27, ilk sınav).
# İlk yazım `date -u` kullanıyordu. Reader'ın günü yerel saatte döndüğünde
# karne hâlâ "✅ bugün soruldu" basıyordu — çünkü UTC henüz dönmemişti.
# Yani kontrol ÇALIŞIYORDU ama YANLIŞ GÜNÜ ölçüyordu: ✅ basan bir kapı,
# sorulmamış bir soruyu sorulmuş gösteriyordu ([[feedback_vakum_basari]]).
# Şınav "bugün" çekildi mi sorusu, Reader'ın YAŞADIĞI güne aittir.
BUGUN=$(date +%Y-%m-%d)
SON=$(cat "$GUNLUK" 2>/dev/null || echo "hiç")
if [[ "$SON" == "$BUGUN" ]]; then
  echo "⑥ SORGU     ✅ bugün soruldu ($BUGUN)"
else
  echo "⑥ SORGU     🔴 BUGÜN SORULMADI (son: $SON) — İLK MESAJDA SOR:"
  echo "            \"Bugün şınavı çektin mi? Kaç seans, kaç tekrar?\""
  echo "            (protokol: 2×/gün · cuma 3× · seans başına +1)"
  echo "            Sorduktan sonra: date +%F > $GUNLUK"
fi

if [[ $eksik -ne 0 ]]; then
  echo
  echo "🔴 KARNE EKSİK — satır boşsa iş BAŞLAMAZ (feedback_acilis_karnesi)."
  exit 1
fi

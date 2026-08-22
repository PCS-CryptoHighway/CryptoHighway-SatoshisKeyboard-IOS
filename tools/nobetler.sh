#!/usr/bin/env bash
#
# NÖBET KOŞUCUSU — "hepsini koştum" iddiasını SAYILABİLİR kılar.
# (2026-08-21, envanter [212] turunda doğdu)
#
# ═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
# Nöbetler tek tek elle çağrılıyordu ve rapor *"on iki nöbet 0"* diyordu.
# Ama "on ikisini de koştum" ile "on birini koştum, biri aklımdan çıktı"
# AYNI ŞEKLE sahipti — kimse farkı ölçemezdi ([[feedback-vakum-basari]]).
# Ve yeni bir nöbet yazıldığında listeye eklenmesi de bir hatırlama işiydi.
#
# Bu betik nöbetleri DİSKTEN keşfeder (elle liste YOK), hepsini koşar,
# sayar ve tek satırlık hüküm basar. Yeni nöbet dosyası eklendiği anda
# koşuma otomatik girer.
#
# Kullanım:  bash tools/nobetler.sh
# Çıkış   :  herhangi bir nöbet kırmızıysa 1.

set -uo pipefail
cd "$(dirname "$0")/.."

KIRMIZI=0
KOSAN=0
declare -a BASARISIZ=()

kos() {
  local ad="$1"; shift
  KOSAN=$((KOSAN + 1))
  local cikti
  cikti=$("$@" 2>&1)
  local kod=$?
  if [ $kod -eq 0 ]; then
    printf '  ✅ %-34s %s\n' "$ad" "$(echo "$cikti" | grep -m1 '✅' | sed 's/✅ *//' | cut -c1-46)"
  else
    KIRMIZI=$((KIRMIZI + 1))
    BASARISIZ+=("$ad")
    printf '  🔴 %-34s çıkış %s\n' "$ad" "$kod"
    echo "$cikti" | grep -E '✕|🔴' | head -4 | sed 's/^/        /'
  fi
}

echo "══ NÖBETLER ══"

# ── KEŞİF — TÜM tools/ ağacı, elle liste YOK.
#
# 🔴 BU DOSYA KENDİ BAŞLIĞINI ÇİĞNİYORDU (2026-08-22'de ölçüldü). Başlık
# *"nöbetleri DİSKTEN keşfeder (elle liste YOK)"* diyordu ama yalnız
# `tools/numbers/` keşfediliyor, diğer kovalar İKİ SATIR ELLE çağrılıyordu.
# Sonuç: diskteki 20 nöbetin 18'i koşuyor, **ikisi hiç görülmüyordu** —
# `tools/storekit/catalog_parity.py` ve `tools/feel/three_senses.py`
# (ikincisi KATMAN 0 ritüelinde adıyla anılan nöbet). Yeşil oldukları için
# kimse fark etmedi; kırmızıya dönselerdi de fark etmezdi. Aracın
# başarısızlığı başarısıyla aynı şekle sahipti.
#
# Nöbet tanımı MEKANİKTİR, konuma göre değil: `sys.exit(main())` deseni
# taşıyan her `tools/**/*.py`. Yardımcı modüller (bu deseni taşımayanlar)
# kendiliğinden dışarıda kalır ve SAYILIR — atlanan hiçbir şey sessiz olmaz.
shopt -s nullglob
declare -a KESFEDILEN=()
declare -a YARDIMCI=()
while IFS= read -r g; do
  if grep -q 'sys\.exit(main())' "$g" 2>/dev/null; then
    KESFEDILEN+=("$g")
  else
    YARDIMCI+=("$g")
  fi
done < <(find tools -name '*.py' -not -path '*/__pycache__/*' | sort)

for g in "${KESFEDILEN[@]}"; do
  ad="$(basename "$g" .py)"
  # `--strict` KABUL EDEN nöbetler onunla koşar — gevşek koşmak, koşmamanın
  # sessiz hâlidir. Bayrağı desteklemeyen nöbete geçirmek onu kırardı, o
  # yüzden dosyanın kendisine sorulur.
  if grep -q '\-\-strict' "$g" 2>/dev/null; then
    kos "$ad --strict" python3 "$g" --strict
  else
    kos "$ad" python3 "$g"
  fi
done

# ── 🔴 VAKUM: hiç nöbet bulunamadıysa "hepsi yeşil" demek YALANDIR.
if [ "$KOSAN" -eq 0 ]; then
  echo
  echo "🔴 VAKUM: HİÇ nöbet bulunamadı — yol yanlış ya da dosyalar silinmiş."
  echo "   'Sıfır kırmızı' burada iyi haber DEĞİLDİR."
  exit 1
fi

# ── 🔴 KEŞFEDİLEN = KOŞAN. Bu iddia basılmadan hüküm verilmez.
# Eski kapı yalnız `KOSAN -lt 8` bakıyordu: 18 ≥ 8 olduğu için, atlanan iki
# nöbet karşısında SUSUYORDU. Sayının bir eşiği geçmesi, listenin tam
# olduğunu göstermez.
if [ "$KOSAN" -ne "${#KESFEDILEN[@]}" ]; then
  echo
  echo "🔴 VAKUM: diskte ${#KESFEDILEN[@]} nöbet keşfedildi ama $KOSAN tanesi koştu."
  exit 1
fi
if [ "$KOSAN" -lt 8 ]; then
  echo
  echo "🔴 VAKUM: yalnız $KOSAN nöbet koştu (beklenen 10+) — liste sessizce küçülmüş olabilir."
  exit 1
fi

echo
# Yardımcı modüller SAYILARAK bildirilir — sessizce atlanan hiçbir dosya
# kalmasın. Bir nöbet `sys.exit(main())` desenini kaybederse burada
# "yardımcı" olarak görünür ve fark edilir.
if [ "${#YARDIMCI[@]}" -gt 0 ]; then
  echo "  ⓘ nöbet DEĞİL (sys.exit(main()) yok), koşulmadı: ${#YARDIMCI[@]} → ${YARDIMCI[*]}"
fi
if [ "$KIRMIZI" -eq 0 ]; then
  echo "✅ $KOSAN NÖBET, KIRMIZI YOK  (diskte keşfedilen ${#KESFEDILEN[@]} = koşan $KOSAN)"
  exit 0
fi
echo "🔴 $KOSAN nöbetten $KIRMIZI KIRMIZI: ${BASARISIZ[*]}"
exit 1

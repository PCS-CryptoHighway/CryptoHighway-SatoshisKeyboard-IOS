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
# ── KOD SÜZGECİ: üç-tırnaklı blokları (docstring) atar ───────────────────
# Satırdaki üç-tırnak sayısı TEK ise blok durumu değişir; ÇİFT ise (tek
# satırlık docstring) değişmez ve o satır da atılır.
KOD_SUZ_BETIK="$(mktemp)"
trap 'rm -f "$KOD_SUZ_BETIK"' EXIT
cat > "$KOD_SUZ_BETIK" <<'AWKEOF'
BEGIN { icerde = 0 }
{
  satir = $0
  n = gsub(/"""/, "x", satir)
  m = gsub(/\x27\x27\x27/, "x", satir)
  toplam = n + m
  if (icerde) { if (toplam % 2 == 1) icerde = 0; next }
  if (toplam % 2 == 1) { icerde = 1; next }
  if (toplam >= 2) next
  print
}
AWKEOF
KOD_SUZ="awk -f $KOD_SUZ_BETIK"

shopt -s nullglob
declare -a KESFEDILEN=()
declare -a YARDIMCI=()
while IFS= read -r g; do
  # 🔴 YORUM KODU TAKLİT EDER (2026-09-11, dördüncü ısırış): desen bir YORUMDA geçtiği için
  # iki mutasyon koşusu (unvan_muhru · hitch_adresi) "nöbet sanıldı" diye suiti kırmızı yaktı —
  # oysa ikisi de deseni BİLEREK parçalamış, yalnız gerekçesinde ADIYLA anmıştı. Keşif artık
  # yorum satırlarını saymaz: desen, satırda `#` ÖNCESİNDE geçmek zorunda.
  # 🔴 BEŞİNCİ ISIRIŞ (2026-09-12): desen bu kez bir DOCSTRING'de geçti —
  #   `yankili_cumle_mutasyon.py`nin künyesi "bu dosya sys.exit(main( )) kuyruğu
  #   taşımaz" diye yazıyordu ve keşif onu kod saydı. Docstring de bir yorumdur.
  #   Süzgeç üç-tırnaklı blokları atar; `#` kuralı aynen duruyor.
  if $KOD_SUZ "$g" | grep -q '^[^#]*sys\.exit(main())'; then
    KESFEDILEN+=("$g")
  else
    YARDIMCI+=("$g")
  fi
# ⚠ GİZLİ DİZİN NÖBET EVİ DEĞİLDİR (2026-09-10, üçüncü ısırış): mutasyon koşusu
#   nöbetin birebir yedeğini `tools/numbers/.mutasyon-*/…guard.py` adıyla diske
#   koydu; desen tutuyordu, keşif onu 244. nöbet sanıp YANLIŞ KÖKTEN koşturdu →
#   kırmızı. Yedek adı artık `.orijinal` sonekli (kemer) VE `.`-dizinler keşif
#   dışı (askı): bir mekanizma bir yorumla değil bir kuralla kapanır.
done < <(find tools -name '*.py' -not -path '*/__pycache__/*' -not -path '*/.*/*' | sort)

# ── 🔴 KAYNAĞI DEĞİŞTİREN BETİK NÖBET DEĞİLDİR (2026-09-10) ──────────────
#
# Mutasyon koşuları (`*_mutasyon.py`) Swift/strings dosyalarını YAZAR ve geri
# koyar. Keşif desenini taşıyan bir mutasyon koşusu bu suite PARALEL girer ve
# öteki nöbetlerin okuduğu ağacı oyar. Ölçüldü (TestFlight 347 kapısı):
# `set_merdiveni_mutasyon` EN sözlüğünü değiştirirken `streak_merdiveni_guard`
# 0 anahtar okudu ve arşiv BAŞLAMADI. Aynı gün doğan üç betik aynı deseni
# taşıyordu. Bu İKİNCİ ısırıştı: ilki `odul_seridi_mutasyon.py`de bir YORUMLA
# çözülmüştü — yorum kural değildir ([[feedback_hatirlamak_mekanizma_degil]]).
# Kural burada, adla: mutasyon betiği keşif deseni taşıyorsa suit KIRMIZI.
declare -a KAYNAK_YAZAN=()
for g in "${KESFEDILEN[@]}"; do
  case "$(basename "$g")" in *_mutasyon.py) KAYNAK_YAZAN+=("$g");; esac
done
if [ "${#KAYNAK_YAZAN[@]}" -gt 0 ]; then
  echo "🔴 MUTASYON KOŞUSU NÖBET SANILDI: ${#KAYNAK_YAZAN[@]} → ${KAYNAK_YAZAN[*]}"
  echo "   Bu betikler kaynak ağacını DEĞİŞTİRİR; paralel suitte öteki nöbetlerin"
  echo "   okuduğu dosyayı oyar. Keşif deseni tek parça yazılmaz"
  echo "   (emsal: tools/numbers/odul_seridi_mutasyon.py kuyruğu)."
  exit 1
fi

# ── PARALEL KOŞU (2026-08-23) ────────────────────────────────────────────
#
# 🔴 NEDEN DEĞİŞTİ: 73 nöbet SERİ koşarken 33 sn sürüyordu ve pre-push
# kancasının 30 sn'lik bütçesini aşıyordu. Kanca kendi uyarısını bastı:
# *"düzeltilecek olan nöbetler değil KOŞUCUDUR — yavaş kapı, atlanan
# kapıya dönüşür."* Bir kapı yavaşlığı yüzünden atlanmaya başlarsa o kapı
# artık yoktur; hız burada konfor değil, kapının HAYATTA KALMASIDIR.
# Ölçüldü: 33 sn → 7 sn (4,7×), 73 nöbetin sonucu seri koşuyla BİREBİR aynı.
#
# Nöbetler birbirinden bağımsızdır (her biri kaynak ağacını OKUR). Yazan tek
# sınıf taban dosyalarıdır ve her nöbetin tabanı AYRIDIR; üstelik yazım
# atomiktir (PID'li tmp + os.replace) — paralel koşu iki nöbeti aynı dosyada
# karşılaştırmaz.
#
# ⚠ ÇIKTI SIRASI KORUNUR: sonuçlar diske yazılır, keşif sırasıyla okunur.
# Sırasını kaybeden bir rapor iki koşum arasında karşılaştırılamaz hâle
# gelir — ve karşılaştırılamayan rapor, okunmayan rapordur.
CEKIRDEK="$( (sysctl -n hw.ncpu 2>/dev/null || nproc 2>/dev/null || echo 4) )"
[ "$CEKIRDEK" -gt 8 ] && CEKIRDEK=8
GECICI="$(mktemp -d)"
trap 'rm -rf "$GECICI"' EXIT

i=0
for g in "${KESFEDILEN[@]}"; do
  # `--strict` KABUL EDEN nöbetler onunla koşar — gevşek koşmak, koşmamanın
  # sessiz hâlidir. Bayrağı desteklemeyen nöbete geçirmek onu kırardı, o
  # yüzden dosyanın kendisine sorulur.
  if grep -q '\-\-strict' "$g" 2>/dev/null; then
    ( python3 "$g" --strict > "$GECICI/$i.out" 2>&1; echo $? > "$GECICI/$i.kod" ) &
  else
    ( python3 "$g" > "$GECICI/$i.out" 2>&1; echo $? > "$GECICI/$i.kod" ) &
  fi
  i=$((i + 1))
  # Aynı anda en fazla $CEKIRDEK iş: sınırsız fork 73 python yorumlayıcısını
  # birden açar ve makineyi yavaşlatır — paralelliğin kendi tuzağı.
  while [ "$(jobs -rp | wc -l)" -ge "$CEKIRDEK" ]; do wait -n 2>/dev/null || break; done
done
wait

i=0
for g in "${KESFEDILEN[@]}"; do
  ad="$(basename "$g" .py)"
  grep -q '\-\-strict' "$g" 2>/dev/null && ad="$ad --strict"
  KOSAN=$((KOSAN + 1))
  # 🔴 VAKUM: çıkış kodu dosyası YOKSA o nöbet koşmamıştır. Bunu "0" saymak
  # koşmayan bir kapıyı yeşil ilan etmek olurdu — bu betiğin var oluş sebebi
  # tam olarak bu şekildir ([[feedback-vakum-basari]]). Mutasyonla kanıtlandı:
  # ilk nöbet sessizce atlandığında "ÇIKIŞ KODU YOK — koşmadı" basıldı.
  if [ ! -f "$GECICI/$i.kod" ]; then
    KIRMIZI=$((KIRMIZI + 1)); BASARISIZ+=("$ad")
    printf '  🔴 %-34s ÇIKIŞ KODU YOK — koşmadı\n' "$ad"
    i=$((i + 1)); continue
  fi
  kod="$(cat "$GECICI/$i.kod")"
  cikti="$(cat "$GECICI/$i.out" 2>/dev/null)"
  if [ "$kod" -eq 0 ]; then
    printf '  ✅ %-34s %s\n' "$ad" "$(echo "$cikti" | grep -m1 '✅' | sed 's/✅ *//' | cut -c1-46)"
  else
    KIRMIZI=$((KIRMIZI + 1)); BASARISIZ+=("$ad")
    printf '  🔴 %-34s çıkış %s\n' "$ad" "$kod"
    echo "$cikti" | grep -E '✕|🔴' | head -4 | sed 's/^/        /'
  fi
  i=$((i + 1))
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
# 🔴 NÖBET TABANI — MANDAL (2026-09-12).
# Eski sınır 8'di ve 291 nöbetli bir depoda KAPALI bir kapıydı: keşif süzgeci
# bozulup iki yüz nöbeti düşürse suit "✅ 91 NÖBET, KIRMIZI YOK" derdi ve
# aracın BAŞARISIZLIĞI başarısıyla aynı şekle sahip olurdu. Taban bugünkü
# gerçeğe çakılıdır; nöbet EKLEYEN turun bu sayıyı yükseltmesi beklenir,
# nöbet SİLEN turun ise düşürmeyi GEREKÇELENDİRMESİ.
NOBET_TABANI=294
if [ "$KOSAN" -lt "$NOBET_TABANI" ]; then
  echo
  echo "🔴 VAKUM: $KOSAN nöbet koştu, taban $NOBET_TABANI — liste sessizce küçülmüş."
  echo "   Nöbet silindiyse tabanı GEREKÇESİYLE düşür; silinmediyse keşif bozuk."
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

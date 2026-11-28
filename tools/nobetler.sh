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
# #489-FILO-ORTAM:BAS — x25 bilinçli silme izni yalnız elle tek nöbet koşusunda; filo (kanca dahil) miras kalan
# izni siler ve kendini işaretler (nöbet SK_NOBET_FILO altında SK_X25_SILME'yi yok sayar). Kalıcı izin = commit izi.
unset SK_X25_SILME
export SK_NOBET_FILO=1
# #489-FILO-ORTAM:SON

KIRMIZI=0
KOSAN=0
declare -a BASARISIZ=()

# ═══ ÖN KONTROL — "kod düştü" mü "ALET YOK" mu ═══════════════════════════════
# 2026-09-15 (hüküm 21.244): süit bir tur önce 331 YEŞİLDİ, kod DEĞİŞMEDİ,
# sonra 6 kırmızı. Sebep kodda değildi: Xcode 27 güncellemesinden sonra
# lisans onayı düşmüştü ve fikstür derleyen 4 nöbet "DERLENMEDİ" diyordu.
# O cümle DOĞRU ama SINIFI yanlış çağrıştırıyor.
#
# Bu kontrol süitin BAŞINDA derleyiciyi GERÇEK bir kaynakla sınar
# (varlığına değil ÇIKTISINA bakar — hüküm 21.247) ve araç yoksa bunu
# EN ÜSTTE söyler. Böylece 20 kırmızı, 20 kod kusuru sanılmaz.
#
# ⚠ Süiti DURDURMAZ ve hiçbir kırmızıyı yeşile çevirmez — yalnız
#   kırmızıların SINIFINI adlandırır.
ARAC_NOTU=""
if ! DERLEYICI=$(python3 - <<'PY' 2>/dev/null
import sys
from pathlib import Path
sys.path.insert(0, str(Path.cwd()))
from tools.ortak.derleyici import derleyici_hazir_mi
hazir, sebep = derleyici_hazir_mi()
print(sebep)
sys.exit(0 if hazir else 1)
PY
); then
  ARAC_NOTU="$DERLEYICI"
  echo ""
  echo "🔴 ÖN KONTROL — DERLEYİCİ ÇALIŞMIYOR: ${ARAC_NOTU:-sebep okunamadı}"
  echo "   ⚠ Fikstür derleyen nöbetler kırmızı olacak. Bu bir KOD kusuru DEĞİL,"
  echo "     bir ÖLÇEMEYİŞTİR — o nöbetler kod hakkında hiçbir şey söylemiyor."
  echo "   ⚠ Kırmızı KALIR: ölçülmemiş bir şey geçmiş sayılamaz."
  echo ""
fi

# 🔴 ÖLÜ `kos()` KALDIRILDI (2026-09-22 · orkestra denetimi #31).
#   Seri koşucudan kalma bir fonksiyondu; paralel koşu (2026-08-23) geldiğinden
#   beri HİÇBİR yerden çağrılmıyordu (ölçüldü: depoda tek anılışı tanımıydı).
#   Ama içinde `KOSAN` artıran bir satır taşıyordu — okuyan "koşan sayısı
#   burada, koşunca artıyor" sanıyordu. Sayımı anlatan ölü kod, sayımı gizler.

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
# 🔴 SÜZGEÇ ARTIK GÖMÜLÜ DEĞİL, TEK KAYNAK (2026-09-17 · hüküm 21.285).
#   Gömülüyken yalnız BU koşucu onu kullanıyordu; `scripts/testflight.sh`in
#   BAĞIMSIZ nöbet sayımı ham `grep` yapıyor ve docstring'i süzmüyordu.
#   Ölçüldü: koşucu 332, kapı 344 — arşiv "12 nöbet atlandı" diye DURDU.
#   Fark tam olarak deseni KÜNYESİNDE anan 12 `*_mutasyon.py` idi (344-12=332).
#   İki araç aynı soruyu sorduğunu SANIYORDU; artık aynı dosyayı okuyorlar.
#   (Betik yukarıda `cd "$(dirname "$0")/.."` ile depo köküne geçti; yol göreli.)
KOD_SUZ_BETIK="tools/ortak/kod-suz.awk"
[ -f "$KOD_SUZ_BETIK" ] || { echo "🔴 $KOD_SUZ_BETIK YOK — keşif süzgeci koşulamaz"; exit 1; }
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

# ── 🔴 BAĞIMSIZ İKİNCİ SAYIM (2026-09-22 · orkestra denetimi #31) ─────────
#
# Keşif kendi kendini doğrulayamaz: yukarıdaki döngü bozulursa (desen, `find`
# süzgeci, dal) listesi küçülür ve aşağıdaki her sayım o KÜÇÜK listeyle
# tutarlı kalır. Burada AYNI soru BAŞKA bir yoldan sorulur — `find -print0 |
# xargs` + dosya başına süzgeç, yani `scripts/testflight.sh`in çapraz sayımıyla
# aynı biçim — ve iki liste BİREBİR karşılaştırılır. Süzgeç ortaktır
# (`$KOD_SUZ_BETIK`, hüküm 21.285: ikiz sözlük değil tek kaynak); ortak olmayan
# şey YOLDUR. Fark varsa suit KOŞMADAN durur: bozuk keşifle koşulan suitin
# yeşili ölçü değildir.
# ⚠ Sayı değil LİSTE karşılaştırılır: bir nöbet düşüp bir yardımcı "nöbet"
#   sanılırsa sayılar eşit kalır, listeler kalmaz.
BAGIMSIZ_LISTE="$(find tools -name '*.py' -not -path '*/__pycache__/*' -not -path '*/.*/*' -print0 2>/dev/null \
  | xargs -0 -I{} sh -c 'awk -f "$0" "$1" | grep -q "^[^#]*sys\.exit(main())" && echo "$1"' "$KOD_SUZ_BETIK" {} \
  | sort)"
BAGIMSIZ_N="$(printf '%s\n' "$BAGIMSIZ_LISTE" | grep -c . || true)"
KESIF_LISTE="$(printf '%s\n' "${KESFEDILEN[@]}" | sort)"
if [ "$BAGIMSIZ_LISTE" != "$KESIF_LISTE" ]; then
  echo "🔴 KEŞİF ≠ BAĞIMSIZ SAYIM: keşif ${#KESFEDILEN[@]}, bağımsız sayım $BAGIMSIZ_N — suit KOŞULMADI."
  diff <(printf '%s\n' "$KESIF_LISTE") <(printf '%s\n' "$BAGIMSIZ_LISTE") \
    | grep '^[<>]' | head -8 | sed 's/^</   yalnız keşifte:/; s/^>/   yalnız bağımsız sayımda:/'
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
# 🔴 PARALELLİK MAKİNENİN ÖLÇÜSÜDÜR (2026-09-13). Tavan 8'de ÇAKILIYDI ve
#   16 çekirdekli makinede kapı 45,6 sn sürüyordu — kancanın bütçesi 30.
#   Ölçüm: 297 nöbet · toplam CPU 321 sn · medyan 0,18 sn · en yavaş 22,9 sn.
#   Yani iş CPU'ya bağlı ve çekirdek boşta duruyordu.
#   ⚠ "Sınırsız fork" hâlâ YANLIŞ (297 python yorumlayıcısı makineyi boğar);
#     doğru olan çekirdek sayısı. Alt sınır 4 — tek çekirdekli bir kutuda
#     bile kapı koşar.
CEKIRDEK="$( (sysctl -n hw.ncpu 2>/dev/null || nproc 2>/dev/null || echo 4) )"

[ "$CEKIRDEK" -lt 4 ] && CEKIRDEK=4
# 🔴 GEÇİCİ KLASÖR `TMPDIR`E AÇILIR — ÇIPLAK `mktemp -d` KOŞUCUYU KÖR EDER.
#
# ÖLÇÜLDÜ (2026-09-22): kısıtlı bir kum havuzunda `mktemp -d` sistemin kendi
# yoluna (`/var/folders/.../T`) düşüyor ve `TMPDIR` ayarlamak BUNU DEĞİŞTİRMİYOR
# — macOS'un `mktemp`i o yolu `confstr(_CS_DARWIN_USER_TEMP_DIR)` ile çözüyor.
# Yazma izni yoksa `GECICI` BOŞ kalıyor, her nöbetin `.kod` dosyası `/` altına
# yazılmaya çalışılıyor ve **337 nöbetin 337'si** "ÇIKIŞ KODU YOK — koşmadı"
# diye kırmızı yanıyor.
#
# ⚠ O KIRMIZI BİR İHLAL DEĞİL, BİR ÖLÇEMEYİŞTİ — ve koşucu bunu doğru cümleyle
#   söyledi, yani kapı yalan söylemedi. Ama bir aracın 337 kere "bakamadım"
#   demesi, bakabilmesinden ucuz değildir: o hâl bir turda "nöbetler bozuk"
#   diye okunur ve kapı gevşetilir. `-p` bunu kapatır.
#
# ⚠ DAVRANIŞ DEĞİŞMEZ: `TMPDIR` doluysa oraya, boşsa `/tmp`e açılır — ikisi de
#   `mktemp`in zaten gideceği yerler. Emsal M1-A'daki yol portatifleştirmesi
#   (`Path.home()`): araç makineye değil, ortama sorar.
GECICI="$(mktemp -d -p "${TMPDIR:-/tmp}")"
trap 'rm -rf "$GECICI"' EXIT

# ── EN UZUN İŞ ÖNCE (LPT) ────────────────────────────────────────────────
#
# 🔴 SIRA RASTGELEYDİ: 22,9 sn'lik nöbet kuyruğun SONUNDA başlarsa duvar
#   saatine tam boyu eklenir. Klasik çare en uzun işi öne almaktır.
#
# ⚠ SÜRE ÖNBELLEĞİ KENDİNİ ÖLÇER: her koşum her nöbetin süresini yazar,
#   sonraki koşum ona göre sıralar. Elle liste tutulmaz — çürür.
# ⚠ ÖNBELLEK YOKSA ZARAR YOK: bilinmeyen nöbet 0 sn sayılır, sona düşer ve
#   ilk koşumdan sonra kendi süresiyle yerini alır.
# ⚠ ÇIKTI SIRASI DEĞİŞMEZ: yalnız BAŞLATMA sırası değişir; sonuçlar aşağıda
#   hâlâ KEŞİF sırasıyla okunur.
SURE_DOSYASI="tools/numbers/.nobet-sureleri.txt"
declare -a SIRA=()
while IFS= read -r g; do SIRA+=("$g"); done < <(
  for g in "${KESFEDILEN[@]}"; do
    ad="$(basename "$g")"
    sure="$(awk -F'\t' -v a="$ad" '$1==a{print $2}' "$SURE_DOSYASI" 2>/dev/null | tail -1)"
    printf '%s\t%s\n' "${sure:-0}" "$g"
  done | sort -rn | cut -f2-
)

SURE_YENI="$GECICI/sureler.txt"

# ── TEK NÖBET KOŞUCUSU (xargs çağırır) ───────────────────────────────────
#
# 🔴 NİYE `xargs -P` VE NİYE `wait -n` DEĞİL (2026-09-13): macOS bash 3.2'de
#   `wait -n` YOKTUR. Eski kısıt `wait -n 2>/dev/null || break` yazıyordu;
#   `wait -n` başarısız olunca ANINDA `break` ediyordu ⇒ KISIT HİÇ
#   UYGULANMADI ve 297 python süreci AYNI ANDA fork edildi. Ölçüldü: 16
#   çekirdekli makinede %33–45 doluluk, duvar saati 52–61 sn. Kısıt satırı
#   oradaydı ve okununca "kısıt var" gibi görünüyordu — kod okumak ölçüm
#   değildir.
#   `xargs -P` POSIX'tir, bash 3.2'de çalışır ve tam olarak N süreç tutar.
cat > "$GECICI/kos.sh" <<'KOSEOF'
#!/bin/bash
g="$1"; GECICI="$2"; SURE_YENI="$3"
# 🔴 SONUÇ DOSYASI ADI YOLDAN TÜRER, BASENAME'DEN DEĞİL (2026-09-21).
#   İki nöbetin adı aynıysa (`tools/feel/doktrin_sesi_guard.py` ve
#   `tools/i18n/doktrin_sesi_guard.py`) basename ile adlandırılan `.kod`
#   dosyaları BİRBİRİNİ EZİYORDU: son biten kazanıyor, öteki nöbetin sonucu
#   sessizce kayboluyordu. Ölçüldü: filo "336 KIRMIZI YOK" derken
#   `tools/i18n/doktrin_sesi_guard.py` tek başına 1 dönüyordu — yani YEŞİL
#   RAPORU YARIŞA BAĞLIYDI. Kapının kendisi kapıyı gizliyordu.
ad_dosya="$(echo "${g%.py}" | tr '/' '_')"
t0=$(date +%s)
if grep -q '\-\-strict' "$g" 2>/dev/null; then
  python3 "$g" --strict > "$GECICI/$ad_dosya.out" 2>&1
else
  python3 "$g" > "$GECICI/$ad_dosya.out" 2>&1
fi
k=$?
echo $k > "$GECICI/$ad_dosya.kod"
printf '%s\t%s\n' "$(basename "$g")" "$(( $(date +%s) - t0 ))" >> "$SURE_YENI"
KOSEOF
chmod +x "$GECICI/kos.sh"

# ── 🔴 SÜİT SALT-OKURDUR (2026-11-01, KUYRUK · orkestra 938ef051) ──────────
# `sys.exit(main())` taşıyan bir YAZICI (indirici / mandal) nöbet sayılıp koşunca ağacı değiştirebiliyordu
# (`hat_ocagi_dizeleri` bilerek taşınan bir anahtar için bütün bloğu ikinci kez ekledi). Kural: yazım yalnız
# `--yaz` ile, elle. Koşudan önce/sonra ağacın parmak izi (izlenen fark + izlenmeyen dosya içerikleri;
# `.gitignore`daki önbellekler hariç) karşılaştırılır — adı bilinmeyen bir yazıcı da yakalanır.
agac_izi() {
  { git status --porcelain -uall 2>/dev/null
    git diff HEAD --binary 2>/dev/null
    git ls-files -o --exclude-standard -z 2>/dev/null | xargs -0 shasum 2>/dev/null
  } | shasum | cut -d' ' -f1
}
AGAC_ONCE="$(agac_izi)"
AGAC_DOSYA_ONCE="$(git status --porcelain -uall 2>/dev/null)"

printf '%s\n' "${SIRA[@]}" \
  | xargs -P "$CEKIRDEK" -n 1 -I{} "$GECICI/kos.sh" {} "$GECICI" "$SURE_YENI"

AGAC_SONRA="$(agac_izi)"
AGAC_DEGISTI=0
if [ "$AGAC_ONCE" != "$AGAC_SONRA" ]; then
  AGAC_DEGISTI=1
  echo "🔴 SÜİT AĞACI DEĞİŞTİRDİ — bir nöbet dosya yazdı (süit salt-okurdur; yazıcılar yalnız --yaz ile):"
  diff <(printf '%s\n' "$AGAC_DOSYA_ONCE") <(git status --porcelain -uall 2>/dev/null) | grep '^[<>]' | head -20 | sed 's/^/     /'
  echo "     (aynı dosya içerik değiştirdiyse listede görünmeyebilir: \`git diff\` ile bak)"
fi

# SÜRE ÖNBELLEĞİ — bir sonraki koşum bu sayılara göre sıralar.
[ -s "$SURE_YENI" ] && sort -u "$SURE_YENI" > "$SURE_DOSYASI"

# Çakışan adlar BİR KEZ hesaplanır.
# 🔴 İLK YAZIMDA DÖNGÜNÜN İÇİNDEYDİ ve pre-push 30 sn bütçesinden 141 sn'ye
#   çıktı: her nöbet için `printf | xargs basename | grep` = 336 × üç süreç.
#   Ölçüm olmadan "küçük bir kontrol" diye eklenen şey, kapının kendi
#   bütçesini dört kat aştı.
CAKISAN="$(printf '%s\n' "${KESFEDILEN[@]}" | sed 's|.*/||' | sort | uniq -d)"

i=0
for g in "${KESFEDILEN[@]}"; do
  ad_dosya="$(echo "${g%.py}" | tr '/' '_')"
  ad="$(basename "$g" .py)"
  # Ad çakışıyorsa raporda YOL görünür; "hangi doktrin_sesi_guard" sorusu
  # cevapsız kalmasın.
  case "$CAKISAN" in
    *"$(basename "$g")"*) ad="${g#tools/}"; ad="${ad%.py}" ;;
  esac
  grep -q '\-\-strict' "$g" 2>/dev/null && ad="$ad --strict"
  # 🔴 KOSAN YALNIZ `.kod` DOSYASI BULUNAN NÖBETTE ARTAR (2026-09-22 · #31).
  #   Eskiden burada, `.kod` kontrolünden ÖNCE, her keşfedilen nöbet için
  #   artıyordu — yani KOSAN keşif listesinin kendi uzunluğuydu ve aşağıdaki
  #   "keşfedilen = koşan" eşitliği HER ZAMAN tutuyordu. Kendini doğrulayan
  #   bir karşılaştırma karşılaştırma değildir. Artış aşağıya, kanıtın
  #   (`.kod`) bulunduğu dala taşındı.
  # 🔴 VAKUM: çıkış kodu dosyası YOKSA o nöbet koşmamıştır. Bunu "0" saymak
  # koşmayan bir kapıyı yeşil ilan etmek olurdu — bu betiğin var oluş sebebi
  # tam olarak bu şekildir ([[feedback-vakum-basari]]). Mutasyonla kanıtlandı:
  # ilk nöbet sessizce atlandığında "ÇIKIŞ KODU YOK — koşmadı" basıldı.
  if [ ! -f "$GECICI/$ad_dosya.kod" ]; then
    KIRMIZI=$((KIRMIZI + 1)); BASARISIZ+=("$ad")
    printf '  🔴 %-34s ÇIKIŞ KODU YOK — koşmadı\n' "$ad"
    i=$((i + 1)); continue
  fi
  KOSAN=$((KOSAN + 1))
  kod="$(cat "$GECICI/$ad_dosya.kod")"
  cikti="$(cat "$GECICI/$ad_dosya.out" 2>/dev/null)"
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
# ⚠ (2026-09-22) Soru KEŞFE sorulur, KOSAN'a değil: KOSAN artık kanıta bağlı
#   ve "337 nöbetin hiçbiri `.kod` yazamadı" hâlinde de 0 olur — o hâl
#   "nöbet bulunamadı" değil "koşmadı"dır ve aşağıdaki eşitlik onu adıyla söyler.
if [ "${#KESFEDILEN[@]}" -eq 0 ]; then
  echo
  echo "🔴 VAKUM: HİÇ nöbet bulunamadı — yol yanlış ya da dosyalar silinmiş."
  echo "   'Sıfır kırmızı' burada iyi haber DEĞİLDİR."
  exit 1
fi

# ── 🔴 KEŞFEDİLEN = KOŞAN. Bu iddia basılmadan hüküm verilmez.
# Eski kapı yalnız `KOSAN -lt 8` bakıyordu: 18 ≥ 8 olduğu için, atlanan iki
# nöbet karşısında SUSUYORDU. Sayının bir eşiği geçmesi, listenin tam
# olduğunu göstermez.
# 🔴 (2026-09-22 · #31) Bu eşitlik KENDİNİ DOĞRULUYORDU: KOSAN keşif döngüsünde koşulsuz artıyordu, yani
#   `KOSAN == ${#KESFEDILEN[@]}` tanım gereği doğruydu. Artık üç BAĞIMSIZ sayı
#   karşılaştırılır:
#     · keşif         — `KESFEDILEN` listesi
#     · koşan         — `.kod` dosyası BULUNAN nöbet sayısı (döngüde)
#     · `.kod` dosyası — geçici klasörde diskten AYRICA sayılır
#   Üçü eşit değilse kırmızı. (Keşif ayrıca yukarıda bağımsız sayımla
#   karşılaştırıldı.)
KOD_DOSYASI="$(find "$GECICI" -maxdepth 1 -name '*.kod' | grep -c . || true)"
if [ "$KOSAN" -ne "${#KESFEDILEN[@]}" ] || [ "$KOD_DOSYASI" -ne "${#KESFEDILEN[@]}" ]; then
  echo
  echo "🔴 VAKUM: diskte ${#KESFEDILEN[@]} nöbet keşfedildi ama $KOSAN tanesi koştu (.kod dosyası: $KOD_DOSYASI)."
  exit 1
fi
# 🔴 NÖBET TABANI — MANDAL (2026-09-12).
# Eski sınır 8'di ve 291 nöbetli bir depoda KAPALI bir kapıydı: keşif süzgeci
# bozulup iki yüz nöbeti düşürse suit "✅ 91 NÖBET, KIRMIZI YOK" derdi ve
# aracın BAŞARISIZLIĞI başarısıyla aynı şekle sahip olurdu. Taban bugünkü
# gerçeğe çakılıdır; nöbet EKLEYEN turun bu sayıyı yükseltmesi beklenir,
# nöbet SİLEN turun ise düşürmeyi GEREKÇELENDİRMESİ.
# 🔴 TABAN BAYATTI (2026-09-22 · orkestra denetimi #28): 307 yazıyordu, filo
#   340 koşuyordu (ölçüldü: "✅ 340 NÖBET, KIRMIZI YOK"). Yani 33 nöbet
#   sessizce düşse kapı SUSARDI — "nöbet ekleyen tur tabanı yükseltir" bir
#   BEKLENTİYDİ, kural değil; ve 33 nöbet boyunca unutuldu
#   ([[feedback_hatirlamak_mekanizma_degil]]).
# ⚠ ARTIK EŞİTLİK MANDALI: KOSAN < taban → liste küçülmüş; KOSAN > taban →
#   taban bayat. İkisi de KIRMIZI. Nöbet ekleyen commit tabanı AYNI commit'te
#   yükseltir; unutursa suit onu O commit'te yakalar.
# ⚠ TABAN YALNIZ SIKILIR. Aşağı çekmek (nöbet silmek) ayrı bir GEREKÇE ister
#   ve o gerekçe bu satırın üstüne tarihli yazılır.
# 2026-09-29 · M2 iOS birleşimi: sk 362 + sk_adalet_guard (I3-a) + sk_paket_oran_guard (I3-b) = 364 (ölçüldü).
# 2026-09-29 · dalga 3 birleşimi: sk 364 + M2'nin iki nöbeti (sk_adalet_guard · sk_paket_oran_guard) = 366 (ölçüldü).
# 2026-09-29 · tuş etiketi birleşimi: sk 366 + tus_ic_boslugu_guard = 367 (ölçüldü).
# 2026-09-29 · yarım-yukarı birleşimi: sk 368 (efsane) + yarim_yukari_kisaltma_guard = 369 (ölçüldü).
# 2026-09-30 · birikim: sk 369 + sunucu_kesfi_guard (sk-bonjour) = 370.
# 2026-09-30 · birikim: 370 + sk_strike_yoklama_guard (sk-strike) = 371.
# 2026-09-30 · birikim + dil taraması (sk 7bab2b4e, 369 + 2 nöbet = 371): 371 + 2 = 373.
# 2026-09-30 · sk-dil-2 birleşimi: sk 373 + tr_buyuk_ad_guard (TR'de İngilizce ad TR yereliyle büyütülüyordu: ACTİVİTY) = 374.
# 2026-10-01 · sk-i18n-ayna (I-A1): sk 374 + sk_i18n_ayna_guard (sk.* Server → iOS aynası; elle değişen satır kırmızı) = 375.
# 2026-10-01 · iOS dalga-4 (sk-dalga4): 375 + sk_laser_esligi_guard + sk_rota_guard (sk-laser) + sk_arena_guard + sk_cuzdan_durtusu_guard (sk-arena) + sk_btcfall_guard (sk-btc-fall) = 380 — diskte bağımsız sayımla ölçüldü (dallar ayrı ayrı 374'ten 376 · 376 · 375 yazmıştı).
# 2026-10-01 · sk-durustluk birleşimi: sk 380 + durustluk_guard (Android dilimlerinin iOS'ta bulduğu 11 kusur, D1–D11) = 381.
# 2026-10-01 · iOS-KOPRU-18 (sk-kopru-18 ← sk-dalga4): 380 + sunucu_koku_guard (sunucu kökü tek kapıdan; sabit CryptoH1 yolu okuyan nöbet kalmadı) = 381 — diskte bağımsız sayımla ölçüldü.
# 2026-10-02 · iOS dalga-5 (sk-dalga5 = sk-durustluk + sk-kapsam-capa + sk-kopru-18): 380 + durustluk_guard + sunucu_koku_guard = 382 — birleşimde iki satır toplandı, diskte bağımsız sayımla ölçülecek.
# 2026-10-02 · sk-p1x-ad (C8): 380 + p1x_ad_guard (oyuncu dizelerinde P1X adı; R4 kod birimi istisnaları adla) = 381.
# 2026-10-02 · iOS dalga-5 + sk-p1x-ad: 382 + p1x_ad_guard = 383.
# 2026-10-02 · sk-coins (E-3/COINS): 380 + sk_coins_guard (Kasa + CARAVAN · OFFICIAL para yolu: onay · Decimal · METİN adet · yedek fiyat yok · tekrar anahtarı) = 381.
# 2026-10-02 · iOS dalga-5 + sk-coins (E-3): 383 + sk_coins_guard = 384.
# 2026-10-02 · sk-bildirim-signal (IOS-SIGNAL): sk 380 + bildirim_konu_koruma_guard (ekrana girmek SIGNAL'i siliyordu; konu koruması + hidrasyon kilidi, swiftc birim testi) = 381.
# 2026-10-02 · iOS dalga-6 (sk-dalga6 ← sk-bildirim-signal): 384 + bildirim_konu_koruma_guard = 385.
# 2026-10-02 · sk-grafik-seli: sk 380 + istek_seli_guard (boş akışta /market/chart istek seli; geri çekilme + uyku iptali) = 381.
# 2026-10-02 · iOS dalga-6 + sk-kabuk2 (yeni nöbet yok) + sk-grafik-seli: 385 + istek_seli_guard = 386 — diskte bağımsız sayımla ölçülecek.
# 2026-10-02 · elle5 düzeltme (sk-elle5-duzelt): 384 + gold_bakiye_bicimi + odul_sefer_dil + hata_yerinde = 387.
# 2026-10-02 · sk-dalga6b (orkestra): dalga-6 386 + elle5 düzeltme 3 nöbet (gold_bakiye_bicimi, odul_sefer_dil, hata_yerinde) = 389; mutasyon süpürmesi nöbet eklemez.
# 2026-10-02 · sk-dalga7 (ayna + sözleşme): 389 + history_para_guard (takas geçmişi "P1X" adı + ÷100) = 390.
# 2026-10-02 · sk-itemterm-perf: sk 384 + itemterm_perf_guard (Item Terminal amblem/cam/sayaç Core Animation'da) = 385.
# 2026-10-02 · sk-dalga7 + sk-itemterm-perf: 390 + itemterm_perf_guard = 391 — diskte bağımsız sayımla ölçülecek.
# 2026-10-03 · sk-dalga8 (KARAR 52 I1): 391 + sanal_dolar_vektor_guard (ortak sanal $ vektörleri EN+TR birebir) = 392.
# 2026-10-03 · sk-dalga9 (KARAR 52 I2): 392 + tr_para_bicimi_guard (elle yazılmış TR/EN dizede yanlış dil ayracı) = 393.
# 2026-10-03 · sk-dalga9 (Server-4 aynası): 393 + sk_sunucu4_sozlesme_guard (ranked ret · kapanış sebebi · defter aynası · coin E8 · aktarım kilidi) = 394.
# 2026-10-03 · sk-tf2009-k1 (TF 2009 K1–K3): 394 + sk_kok_durum_guard (boş kök gerçek uca sorar) + sk_likidasyon_kaynak_guard (likidasyon tek kaynak/biçim) + sk_pnl_renk_guard (renk = yuvarlanmış işaret) = 397.
# 2026-10-03 · sk-acilis-perf (açılış takılması Ö1): 394 + acilis_perf_guard (grafik WKWebView'i takılma turunda değil) = 395.
# 2026-10-03 · sk-tf2009-birlesim (K1–K3 + açılış Ö1): 397 + acilis_perf_guard = 398.
# 2026-10-06 · sk-dil-rol (TF 2009 K5…K12): 398 + dil_rol_guard (eski EN literal yok · girdi ayracı tek kapı · seri tek biçim · görünen ad · oran dürüst) = 399.
# 2026-10-06 · sk-dil-rol (canlı dil, Reader 10-06): 399 + canli_dil_mutlak_guard (simulated/simüle/stale/bayat/replayed/demo/SIM oyuncu metninde 0; istisna yalnız hukuki metin) = 400.
# 2026-10-08 · sk-k6-cekirdek (K6 · I-K6-1): 400 + sk_sayi_vektor_guard (N1 sayı/fiyat/yüzde/dize/eksen + N2 kaldıraç/çarpan: Server sayi-vektorleri v3 ayna + kesin değer süpürmesi) + sk_sayi_bicim_guard (N3 en_US_POSIX/%f · N4 U+2212 · N5 TR dize %f/N.Nx mandalı, yalnız azalır) = 402.
# 2026-10-08 · sk-u2-ekonomi (KARAR 66/67/68): 400 + u2_ekonomi_guard (Gold bonusu + tavan Server sabitine bağlı · rozet pasifi sahiplik/seviye/uyku · PASSIVE_NOT_OWNED · kapsam cümlesi) = 401.
# 2026-10-08 · sk-k6-cekirdek ← sk-u2-ekonomi ef96bfc9 (orkestra local_77ae6c7e): 402 (K6) + u2_ekonomi_guard = 403.
# 2026-10-08 · sk-k6-grafik (K6 · I-K6-3): 402 + eksen_js_guard (N6: Swift'in ürettiği eksen JS'i jsc'de Server eksen/fiyat vektörleri + kesin değer süpürmesi = SKSayi.eksen; TradingChart/çağrı/SKMumGrafigi dil bağı) = 403.
# 2026-10-08 · sk-k6-grafik ← sk-k6-cekirdek 1cca21b0 (u2 dahil): 403 (çekirdek + u2) + eksen_js_guard = 404.
# 2026-10-08 · sk-k6-eskich (K6 · I-K6-9): 403 + eski_ch_sayi_guard (E1 eski CH biçimleyicisi dilsiz çağrı · E2 SKSayi devri · E3 eski CH String(format:) yüzdesi · E4 önde × çarpan · E5 APIError hata dili) = 404.
# 2026-10-08 · sk-k6-birlesim-2 (K6 2. dalga birleşimi): grafik zinciri 404 + eski_ch_sayi_guard = 405 (koşan sayı nöbetle ölçülür).
# 2026-10-01 · sk-m5-sunum (M5 · I6-b presenter iOS): 374 + sk_sunum_guard = 375.
# 2026-10-08 · sk-m5-sunum ← origin/sk 59799879 birleşimi: 400 + sk_sunum_guard = 401.
# 2026-10-08 · sk-k6-birlesim-2 ← sk-m5-sunum 04600f1c: 405 + sk_sunum_guard = 406 (koşan sayı nöbetle ölçülür).
# 2026-10-08 · sk-k6-dizeler (K6 · I-K6-7): 403 + carpan_kasa_guard (büyük harfli rolde kaldıraç/çarpan `1,0x` küçük x: tek yol RDLCarpanliMetin · kayıt · tarama · sabit X yok) = 404.
# 2026-10-08 · sk-k6-birlesim-3 ← sk-k6-dizeler ee9770b3: 406 + carpan_kasa_guard = 407 (koşan sayı nöbetle ölçülür).
# 2026-10-08 · sk-barbell (Barbell çift kaynak, kabul turu 59799879): 400 + sk_barbell_kaynak_guard (durum yalnız cüzdandan türetilir · yerel kopya yok · bilinmeyen≠kapalı · tek kart) = 401.
# 2026-10-08 · sk-k6-birlesim-3 ← sk-barbell 6aceeb33: 407 + sk_barbell_kaynak_guard = 408 (koşan sayı nöbetle ölçülür).
# 2026-10-08 · sk-yol-supurme: 400 + ad_yol_sizinti_guard (izlenen dosyaya ev dizini yolu / kişisel ad girmez; 172 dosyalık taban cırcır, yalnız aşağı) = 401.
# 2026-10-08 · sk-k6-birlesim-4 ← sk-yol-supurme 22b7c2fc: 408 + ad_yol_sizinti_guard = 409 (koşan sayı nöbetle ölçülür).
# 2026-10-08 · sk-train (TI-0, iOS Train sözleşmesi + iskelet): 400 + sk_train_guard (hesap/ödeme yok · ray · iki ev · /sk/train tek ev · 7 kalıp · 10 uç · DTO alan alan · yol/kapı/kök · iskelet mandalı) = 401.
# 2026-10-08 · sk-k6-birlesim-4 ← sk-train-k 16bf4390: 409 + sk_train_guard = 410 (koşan sayı nöbetle ölçülür).
# 2026-10-08 · sk-k6-tr (TR K6 düzeltmeleri, 9f6d289a): 408 + tr_k6_etiket_guard (tablosuz etiket · holo çip · sondaki yüzde · tek harf saat) = 409.
# 2026-10-08 · sk-k6-birlesim-5 ← sk-k6-tr 9f6d289a: 410 + tr_k6_etiket_guard = 411 (koşan sayı nöbetle ölçülür).
# 2026-10-08 · sk-ustbar-h2o (orkestra b4153ff6): 410 + ustbar_h2o_guard (üst çubuk H2O ← /sk/wallet h2oCenti · tek biçim h2oSayi · açılış+tekrar basış tazeler · okunamayan gizli · yeni /sk/wallet istemcisi yok) = 411.
# 2026-10-08 · sk-ustbar-h2o-entegre ← birlesim-5 ade08f55 + sk-ustbar-h2o cf1db183: 410 + tr_k6_etiket_guard + ustbar_h2o_guard = 412.
# 2026-10-08 · sk-info-yukleme (ⓘ ayağı sabit, katalog erken): 411 + sk_bilgi_ayak_guard (ayak kabın üstünde · hedef şekil · .userInitiated + SKKabukSecimi.init · çağıranda kelepçe 0) = 412.
# 2026-10-08 · sk-k6-birlesim-6 ← sk-info-yukleme 7e4bca3d: 412 + sk_bilgi_ayak_guard = 413.
# 2026-10-08 · sk-train-p07-glif (KARAR 62 c, orkestra 595b1194): 412 + carpan_glif_guard (çarpan sonda ASCII x · aritmetik "a × b" izinli · P07 {{oran}}/{{kat}} doldurucusu SKSayi.carpan) = 413.
# 2026-10-08 · sk-k6-birlesim-6 ← sk-train-p07-glif 67a92db5: 413 + carpan_glif_guard = 414.
# 2026-10-08 · sk-ustbar-sigma ← sk-train-p07-glif 0aa40797 (Blok 27): 413 + ustbar_sigma_guard (üst çubuk: 4 ikon tuşu 44 hedef/M0 ayak izi · şerit SKSigmaMerdiveni 1→0,76 tek oran → kayar · çekmece şeridi aynı merdiven · bütçe 393 tabanı) = 414.
# 2026-10-08 · sk-k6-birlesim-6 ← sk-ustbar-sigma 0edaa816 (Blok 27): 414 + ustbar_sigma_guard = 415.
# 2026-10-08 · sk-streak-okunamaz ← sk-ustbar-h2o-entegre 69f3f338: 412 + okunamaz_sifir_guard (okunamayan ilerleme/cüzdan/envanter sayısı `—`, gerçek 0 ayrı · Streak Hub kahraman · başarım · High Water) = 413.
# 2026-10-08 · sk-k6-birlesim-6 ← sk-streak-okunamaz aef9df66 (Blok 33): 415 + okunamaz_sifir_guard = 416.
# 2026-10-08 · sk-ajan-gorev (D-a: ajan görev önerisi → Activity › DAILY QUESTS çıpası; çekmece STREAK + DAILY QUESTS): 412 + sk_ajan_gorev_guard (O1–O6) = 413.
# 2026-10-08 · sk-k6-birlesim-6 ← sk-ajan-gorev 58be9bb5 (Blok 30): 416 + sk_ajan_gorev_guard = 417.
# 2026-10-08 · sk-ritual-dil (KARAR 71: giriş zinciri kapı adları TR'de Türkçe): 413 + ritual_dili_guard (R1–R5) = 414.
# 2026-10-08 · sk-k6-birlesim-6 ← sk-ritual-dil 68f1ab37 (Blok 37): 417 + ritual_dili_guard = 418.
# 2026-10-08 · sk-tr-istemci (orkestra 595b1194): 412 + sunucu_tr_alani_guard (Günlük Operasyon değiştiricisi `tr` tek kapı · TR'de `tr` yoksa "—" · Signal eğilim etiketi = Server egilim-etiketi.ts) = 413.
# 2026-10-08 · sk-k6-birlesim-6 ← sk-tr-istemci be34389d (yerel dal, push edilmedi; orkestra adımı 4): 418 + sunucu_tr_alani_guard = 419.
# 2026-10-08 · sk-ios-kombo (KARAR 59 d + 59 d′ / 69, orkestra d5fcccbd): 414 + tr_kombo_guard (TR mekanik söz kombo · unvan seti adıyla istisna) = 415.
# 2026-10-08 · sk-k6-birlesim-6 ← sk-ios-kombo b87ab133 (Blok 41): 419 + tr_kombo_guard = 420.
# 2026-10-08 · sk-kunye-kusan (KARAR 59 equip = kuşan, orkestra d5fcccbd): 415 + tr_kusan_guard (TR equip rolü kuşan · yükleme rolü adıyla istisna) = 416.
# 2026-10-08 · sk-k6-birlesim-6 ← sk-kunye-kusan c7d51b33 (Blok 45): 420 + tr_kusan_guard = 421.
# 2026-10-08 · sk-grafik-eksen (kabul 59799879, orkestra 848b77bc): 414 + rozet_eksen_guard (Capsule zeminli yazı tek satır · market rozeti ViewThatFits · TradingChart fixLeft/RightEdge) = 415.
# 2026-10-08 · sk-k6-birlesim-6 ← sk-grafik-eksen 839a5a8f (Blok 48): 421 + rozet_eksen_guard = 422.
# 2026-10-08 · sk-grafik-sembol ← sk-k6-birlesim-6 732f945d (orkestra 9c7e1221): 422 + grafik_yukleme_guard (kurulumda JS işlevi yok · biçimleyici yüklemede · düşüş görünür · boş zemin yok) = 423.
# 2026-10-08 · sk-tr-terim-buyuk (KARAR 59 n, orkestra 0c1ead9f): 420 + tr_tablo_adi_guard (leaderboard TR'de tablo / liderlik tablosu; LFK KURULU) = 421; birlesim-6 c521a8a6 hizalaması: 423 + tr_tablo_adi_guard = 424.
# 2026-10-08 · sk-streak-anatomi (SK Streak sayfası, M0 `streak`): 423 (birlesim-6 c521a8a6) + sk_streak_kapisi_guard (K1–K5) + sk_seri_cumlesi_guard (C1–C4) + sk_streak_anatomi_guard (A1–A7) = 426.
# 2026-10-08 · sk-k6-birlesim-6 ← sk-tr-terim-buyuk 44f81dba (ff, 424) + sk-streak-anatomi 9a1a34fe (Blok 52): 424 + sk_streak_kapisi_guard + sk_seri_cumlesi_guard + sk_streak_anatomi_guard = 427.
# 2026-10-08 · sk-k6-birlesim-6 TR görülenler (orkestra 65c93b6f): 427 + tr_gorulen_uc_guard (Daily Streak adı · leaderboard sütunları TR · ajan çipleri alt satıra iner) = 428.
# 2026-10-08 · sk-streak-2 (2. dilim: LAST 28 DAYS · THE FIRST WEEK · tam adım listesi sunucudan): 426 + sk_streak_gunler_guard (G1–G6) = 427.
# 2026-10-08 · sk-k6-birlesim-6 ← sk-streak-2 67889f23 (Blok 64): 428 + sk_streak_gunler_guard = 429.
# 2026-10-08 · sk-k6-birlesim-6 tur 10 (orkestra 5ba8bb68): 429 + sistem_izni_sirasi_guard (veri isteği bildirim izni servisini sıralı beklemez; soğuk açılışta Streak 11–30 sn BAĞLANIYOR) = 430.
# 2026-10-08 · sk-k6-birlesim-6 tur 11 (orkestra e98061bc): 430 + contentpacks_server_tr_ayna_guard (ContentPacks TR kopyası Server src/content TR'sini bayt bayt izler; tahta → tablo/pano) = 431.
# 2026-10-08 · sk-k6-birlesim-6 tur 14 (orkestra f482ec38): 431 + unvan_altini_kanit_guard (unvan altını sahiplikten değil kanıttan: plaka köprüsü + 3 çağıran + 6 unvan kapısı + cila) = 432.
# 2026-10-08 · sk-k6-birlesim-6 tur 14c (Server Blok 73): 432 + sk_manip_klavye_guard (manip satırı + terminal kartı klavye adı sunucu özetinden · trial-ended adlı) = 433.
# 2026-10-08 · sk-k6-birlesim-6 tur 16 (orkestra fc0343a3, KARAR 59 k + nadirlik = Server paket.json): 433 + tr_yatirilan_nadirlik_guard (TR stake yatırılan · EN stake · nadirlik dört aile = Server sözü) = 434.
# 2026-10-08 · sk-k6-birlesim-6 tur 17 (orkestra ccdc3cdf, KARAR 57 e + 59 k + tek ad): 434 + tr_pazar_yatirilan_guard (EN Marketplace · TR Pazar · stake TR yatırılan; Arena/Clash/Uyanış) = 435.
# 2026-10-08 · sk-k6-birlesim-6 tur 18 (orkestra 78b23f53, şerit tahtası): 435 + sk_serit_tahtasi_guard (GET /sk/boards satırları + reward yalnız sunucudan) = 436.
# 2026-10-08 · sk-k6-birlesim-6 tur 19 (orkestra 78b23f53, kesim kayıtları): 436 + sk_kesim_kayitlari_guard (GET /sk/cutoff/history · WINNER RECORDS satırı · sayı yalnız sunucudan) = 437.
# 2026-10-08 · sk-ios-ayna-101 (Blok 102, orkestra 78b23f53): 437 + sk_paket_blurb_guard (Packs açıklaması sk.paket.blurb.<id>den, EN = Server PACKS) = 438.
# 2026-10-08 · iOS Blok 106 (orkestra 1593f526): 438 + tr_sayi_eki_guard (TR sayı eki okunuşa uyar; tek yardımcı TurkceSayiEki, biçim kapıları ondan geçer) = 439.
# 2026-10-09 · iOS Blok 117 (orkestra 8d536373, KARAR 82 + 83): 439 + sk_paket_ad_oran_guard (paket adı sk.paket.ad.<id> · oran etiketi sk.paket.oran.<paket>.<oran> · TR'de EN paket adı 0 · forge ret = engelMetni) = 440.
# 2026-10-09 · iOS Blok 117: 440 + tr_yer_tutucu_sirasi_guard (TR kesir "M X'in N'i" ↔ EN "N of M" · aynı çapa sözcüğün yanında aynı argüman · Server şablonu yazılı istisna) = 441.
# 2026-10-09 · iOS Blok 132 (orkestra 1ba99a12): 441 + a11y_sabit_dize_guard (a11y modifier'ında sabit dize yok; anahtar EN+TR'de; onaysız TR defteri) = 442.
# 2026-10-09 · iOS Blok 139 (orkestra 1ba99a12): 442 + koken_bandi_guard (eşya kartı mono bandı + köken hücresi bütünüyle dil kapısında; onaysız TR defteri) = 443.
# 2026-10-09 · iOS Blok 137 (orkestra 1ba99a12, KARAR 85): 443 + sk_details_sozu_guard (istemciye açık hata details.<dil> katalogdan önce: forge blocker == kod · AppError sunucu sözü · Server oyuncu cümlesi envanteri) = 444.
# 2026-10-09 · iOS Blok 143 (orkestra 1ba99a12): 443 + uyanis_tek_kaynak_guard (KARAR 88: Arcade sonucu ve yön etiketi katalogdan · Strike kendi satırı ad/SEN · pencere sunucudan) = 444.
# 2026-10-09 · iOS Blok 150 (orkestra e43779f3): 137 ⊕ 143 birleşik taban — iki nöbet de kalır (sk_details_sozu + uyanis_tek_kaynak) = 445.
# 2026-10-09 · iOS Blok 150 (orkestra e43779f3, KARAR 57 d): 445 + tr_klavye_esya_guard (TR eşya adı klavye · Keyboard yalnız dünya/çip/çekmece/sekme, Satoshi's Keyboard, nadirlik sözlü özel ad · onaysız TR defteri) = 446.
# 2026-10-09 · iOS Blok 155 (orkestra e43779f3, KARAR 57 f · K1 · 81): 446 + tr_sozluk_155_guard (TR reforge tek söz · slot = yuva · market kapat düğmeleri TR · onaysız TR defteri) = 447.
# 2026-10-09 · iOS Blok 156 (orkestra bd1189df): 447 + en_cogul_guard (sayı + çoğul ad taşıyan EN şablonun tekil biçimi: .stringsdict one/other ya da yazılı istisna) = 448.
# 2026-10-09 · iOS Blok 163 (orkestra bd1189df, KARAR 57 · 81 · 88): 448 + i18n_163_guard (bağlama düğmesi Connect account / Hesabı bağla · ExtrasNav sabit EN tablodan · çağrısız çoğul: rung çağrıldı, 3 ölü defterde) = 449.
# 2026-10-09 · iOS Blok 171 (orkestra cad5a3e8, KARAR 57 · 81 · 88): 449 + i18n_171_guard (Daily sayacı daily.card.syncing · Fight Arena çıplak EN tablodan, PARRY/ART/STRIKE özel ad · bağla tek söz) = 450.
# 2026-10-09 · iOS Blok 175 (orkestra cad5a3e8, web 173 aynası, KARAR 75 a · 88): 450 + sk_ors_trial_bilgi_guard (Forge seçicisi KEYBOARDS başlığında TRIAL/DENEME ⓘ forge.trial yalnız deneme klavyesi listelenirken · forge.nft kapalı) = 451.
# 2026-10-10 · iOS Blok 178 (orkestra 0cfd5750, ayna ← Server 166): 451 + ayna_178_guard (Server çoğulu _one/_other → stringsdict + cogul çağrısı · Sefer çoğulu · Classic klavye cins adı Server CINS_AD) = 452.
# 2026-10-11 · iOS Blok 201 (orkestra 0cfd5750, web/SK eksiltme): 452 + emir_201_guard (emir paneli 'isteğe bağlı' cümlesi web yerinde: TRAILING STOP altı · ⓘ terminal.orders · EN web ile aynı · TR onaysız defterde) = 453.
# 2026-10-12 · iOS Blok 208 (orkestra d359141b, tf-203 karesi): 453 + sk_kapali_offline_guard (404 bayrak kapalı ≠ OFFLINE: Events · Arcade · MergeFall · BtcFall · Manipulation board · Kaynak İzi · Kata merdiveni `sk.m3.durum.kapali` der) = 454.
# 2026-10-12 · iOS Blok 212 (orkestra d359141b, TR onay 4 §L iOS · KARAR 91 · 92): 454 + tr_onay4_guard (DURUŞ ODASI · DEĞİŞTİRİCİ · hata rolü sen · kâr al · kesme düz · ⓘ Pyth 0 · 19 satır onaysız defterde) = 455.
# 2026-10-15 · iOS Blok 224 (orkestra d359141b, SOR-S §L iOS · KARAR 92): 455 + sor_s_224_guard (oyuncu metni sen · hoş geldin · isteğe bağlı · Emirler · emir onayı terminal.order.placed · 46 satır onaysız defterde) = 456.
# 2026-10-15 · iOS Blok 244 (orkestra 84ed88f2, TR onay 8 §B · KARAR 94): 456 + esya_244_guard (TR oyun eşyası «eşya» · item/ürün/nesne yalnız dar istisnada · Wallet = LFK boş hâli · tier adı çevrilmez · 55 satır onaysız defterde) = 457.
# 2026-10-15 · iOS Blok 266 (orkestra 571a6c0f, KARAR 96 · denetim eşya-işlem §C): 457 + feda_266_guard (Reforge'da yakılan eşyanın TR sözü «feda» · «kurban» 0, hukuki metin adıyla hariç · proving.correction.rate üç kopya aynı · 19 satır onaysız defterde) = 458.
# 2026-10-15 · iOS Blok 266 eki L2 (orkestra 571a6c0f, KARAR 98 · 99 · 101 · denetim rol sözü §A §B §D): 458 + rol_sozu_266_guard (buton 0 · yerleşmedi/tamamlanamadı 0 · tık yalnız adıyla · EN button = TR düğme · hukuki accept_terms sabit · 22 satır onaysız defterde) = 459.
# 2026-10-15 · iOS Blok 266 eki 3 (orkestra 571a6c0f, KARAR 103 L1 · denetim KARAR 95 sayımı §A iOS): 459 + karar103_guard (TR trade/trading/trader 0, TRADE REFORGE ve Server aynası bekleyen 2 sk.* adıyla · alım-satım 0 · barter dışı takas 0, bekleyen sk.ajan adıyla · Pair Seç 0 · 20 satır onaysız defterde) = 460.
# 2026-10-15 · iOS Blok 237 (orkestra 959cdf00, web 220 raporu): 455 + sk_manip_defter_guard (defter makası DOLAR `dolarFiyat` = Server ask−bid · token rozeti köprüsü her Server enum değerini kapsar · kart `enstruman.durum`) = 456.
# 2026-10-15 · iOS Blok 262 (orkestra 98339cf9, 253 bulgusu): 455 + probe_gorunur_yigin_guard (SK kabuğu -uiProbe okur · leverage rotası gerçek kaldıraç eylemiyle · DEBUG-only · iz +10 sn) = 456.
# 2026-10-15 · iOS Blok 253 (orkestra 2bbb2327, 236 bulgusu): 455 + kaldirac_uyari_guard (LeverageWarningSheet warningRow satırları tablodan okunur — Text(String) çevirmez · market.leverage.liveVirtual EN+TR · onaysız defterde) = 456.
# 2026-10-15 · iOS Blok 245 (T1, IOS-RN-TRIAL-MIMARI-NOTU §5): 455 + sk_uyanis_kayit_guard (oturum varsa beat+complete yayinda'dan bağımsız · oturumsuz/probe 0 · kapı kararı aynı · bitiş garantisi tek complete) = 456.
# 2026-10-15 · iOS Blok 258 (orkestra 98339cf9, KARAR 97): 455 + grafik_cevrimdisi_guard (SK grafik OFFLINE: iz kodu tek başına 0 · son görülen fiyat + yaş · seri/etiket soluk · Classic grafik noktası canlı yazılmaz · Arcade donuk iz işaretli) = 456.
# 2026-10-15 · iOS Blok 267 (T3, IOS-RN-TRIAL-MIMARI-NOTU §4 · §6 · §9): 455 + sk_deneme_gorunum_guard (S DTO = Server DenemeDurumu · G1–G4 geçiş ortak vektörle · G5 çip GUIDE · G6 dürtü trial → /sk/path · G7 oyun saati · Z tek zamanlayıcı · D söz web ile aynı) = 456.
# 2026-10-15 · iOS Blok 269 (T5, IOS-RN-TRIAL-MIMARI-NOTU §6.6 · §9 T5): 456 + sk_deneme_toreni_guard (C1 tek tören: quietForAutoPresent + trialCeremonyActive · C2 Equip tek POST /sk/keyboard/equip · C3 404 satır, yerel kuşanma yok · C4 söz web fx:trialUnlock/trialEnd ile aynı) = 457.
# 2026-10-15 · iOS Blok 302 (orkestra 571a6c0f, onay 29 E-1 · KARAR 57/52): 455 + uyanis_sonuc_alan_guard (Uyanış sonuç kartı kazandı ∧ alan yok → web noField sözü, bayt bayt EN+TR · pencere Server ALAN_PENCERE_MS · kaybeden/düz dalları aynen) = 456.
# 2026-10-15 · iOS Blok 296 (orkestra 571a6c0f, KARAR 105 L3 · Server 290): 455 + esya_adi_kaynagi_guard (eşya adı Server kataloğundan `name ?? itemCode`: koddan ad üretimi 0 · sabit bitişik Master adı 0 · ITM_ oyuncu metninde 0 · paket DTO `name` · rozet çipi sunucu adı) = 456.
# 2026-10-15 · iOS Blok 315 (orkestra 571a6c0f, KARAR 109 · Server 313): 456 + omegatsu_gosterim_guard (OMEGATSU gösterimi = motor max(1, L): Server motor çapası · beş taslak Server blueprint aynası · LFAEquipment fikstürü L0=1 L1=1 L2=2 · LFAViewModel/künye/Forge/Anteroom tek kaynak) = 457.
# 2026-10-15 · iOS Blok 317 (orkestra 571a6c0f, KARAR 91 · onay 18 D-6): 457 + kesme_tr_317_guard (TR kıvrık kesme ’ 0: tr.lproj tablo+dict · ContentPacks TR tablo · ContentPacks JSON TR alanı; istisna adıyla — hukuki 1 + Server aynası geçici, Server düzeltince kendiliğinden kırmızı) = 458.
# 2026-10-16 · iOS Blok 319 (orkestra 571a6c0f, KARAR 110 L1 · Denetim 316): 458 + rol_sozu_319_guard (gate = kapı · drop = düşüş, TR'de "drop" 0 · Açık/Sonuçlanmış PnL · son görülen · dōjō tek yazım, kesmesiz ek 0; Server aynası adıyla geçici istisna, Server düzeltince kendiliğinden kırmızı) = 459.
# 2026-10-16 · iOS Blok 323 (orkestra 571a6c0f, KARAR 110 (e) eki): 459 + ingilizce_soz_323_guard (karışık TR cümlede İngilizce kalan söz `buyukHarf(.dil)`de kelime düzeyinde yerelsiz büyür: liste tek kaynak `IngilizceSozler` = Server katalog adları + KARAR sözleri; TR tablolarında noktalı İ İngilizce sözde 0; EN değişmez) = 460.
# 2026-10-16 · iOS Blok 348 (orkestra 571a6c0f, KARAR 112 D-2): 460 + laser_onizleme_guard (LFA Laser soğuk açılışta GET /v3/tycoon/overload/preview: DTO 8 alan Server ile birebir ve zorunlu · oran/tavan literal 0 · OFFLINE/ödül duvarı/403 · tavan satırı harvestBody rolü stringsdict, TR defterde · fikstür) = 461.
# 2026-10-16 · iOS Blok 363 (orkestra 571a6c0f, KARAR 115 S3 · Server 361 · web 362): 461 + cuzdan_gecmisi_363_guard (DTO `activity` Server `CuzdanGovdesi` ile birebir · 71 tür − 7 iz = 64 etiket EN/TR/enYedek tam bölümleme · web 362 sözü bayt bayt, adlı sapma · görünümde literal 0 · sheet üç hâl · ⓘ wallet.activity Server aynası + SERVER_ONCE 361 · TR defter) = 462.
# 2026-10-15 · iOS Blok 263 (orkestra 571a6c0f, 219 bulgusu: Pro 533–595 · Activity 422–431 ms ilk dokunuş): 455 + ilk_dokunus_guard (LFAViewModel ağ çağrısı `.onAppear`da değil `.task`ta, 12 dosya · VM davranışı aynen · çek-yenile yerinde · ölçüm aracı alarm'lı + sembol dökümü) = 456.
# 2026-10-16 · iOS Blok 355 (orkestra 571a6c0f, Ö2-a · 301 bulgusu: Pro ilk dokunuşta 191–224 ms Metal derlemesi ana thread'de): 456 + lg_isitma_guard (LivingGlass pipeline tekilde, açılış sonrası arka kuyrukta bir kez derlenir; çizici gövdesinde `makeRenderPipelineState` 0; tek çağrı noktası `handleDataFinished`; descriptor + köprü aynen) = 457.
# 2026-10-16 · iOS Blok 356 (orkestra 571a6c0f, K2 · Ö2-b ÖLÇÜM prototipi; ürün davranışı değişmez): 457 + sk_isitma_prototip_guard (görünmez host prototipi yalnız `DEBUG || SK_ISITMA_OLCUM` altında, bayrak pbxproj'da yok, DEBUG varsayılan kapalı, host görünmez + bırakılır, gerçek `ortakOrtam`, 4 sayaç yuvası, ürün yolu aynen) = 458.
# 2026-10-16 · iOS Blok 365 (orkestra 571a6c0f, K4 Ö3 + Ö7-K8 ABLATION ölçüm anahtarları; ürün davranışı değişmez): 458 + k4_ablation_guard (yardımcı + yuvalar yalnız `DEBUG || SK_K4_ABLATION` / K4 derleme bayrağı dalında, 5 bayrak pbxproj'da yok, çalışma zamanı anahtarları varsayılan kapalı, `#else` dalları ürünün özgün metni, ölçüm kopyaları birebir, Ö7 yayınsız beşlinin okuyucusu 0) = 459.
# 2026-10-16 · iOS Blok 369 (orkestra 571a6c0f; onay 66 §D-1 · KARAR-NOTU-369-UNVAN · KARAR 116 taslağı): 462 + unvan_369_guard (kahraman unvanı ailesi `hero.epithet.*` TR tek dil tek biçim: EN unvan sözü artığı 0 · «·» 0 · İngilizce kalan söze ek 0 · «ALEVİN KORUYUCUSU» · «RELIC KORUYUCUSU» çapası · `kanonik_ad_guard.UNVAN_DESENI` yalnız "KEEPER OF" · TR defter) = 463.
# 2026-10-16 · iOS Blok 371 (orkestra 571a6c0f, Ö7-e teşhis ölçüm anahtarları; ürün davranışı değişmez): sayı aynen 459 — k4_ablation_guard 11 → 15 yasa (Y12 `kimlik` 4 görünüm + etiketli görev + dal kayıtları varsayılan kapalı · Y13 `yayin_ad` = LFAViewModel @Published kümesi · Y14 `SK_K4_USTCAM_DUZ` #else özgün, ikizde `content` 1 · Y15 R3 senaryosu ortam kapılı + R1–R4 okuma).
# 2026-10-22 · iOS Blok 375 (orkestra 571a6c0f, mimari not 375 · KARAR 93): 459 + lfa_rozet_hali_guard (rozet/yuva isteği hata dalı sessiz değil · oturumsuz → hesap · 404 → kapalı · ağ/5xx → OFFLINE · rozet kartı · EQUIPMENT · THE WAY IN hâli SKM3KokDurumu sözünden okur · yeni söz 0) = 460.
# 2026-10-22 · iOS Blok 375-iniş (sk-inis-375 ← origin/sk 07948ab5 + sk-ios-rozet-375 5f0fdca0 --no-ff; 371/373 nöbet eklemez): sk 480 + lfa_rozet_hali_guard = 481.
# 2026-10-22 · iOS Blok 377 (orkestra 571a6c0f, KARAR 118 a + ek m · 96 · 104 a; Server 377 eşi): 480 + soz_377_guard (feragat TR «teçhizat» + «aynı seviye feda» bayt bayt · ekipman/kurban/eşit seviye 0 · EN aynı · defter 0, onay 78 2/2 ONAY, ters kural); feda_266_guard hukuki istisnası kapandı (F7). Feragat aynası Server 377'yi ister: `SK_SUNUCU_WORKTREE=Server-soz-377`. = 481.
# 2026-10-22 · sk-ios-soz-377 ← origin/sk 093985fa (375 lfa_rozet_hali_guard dahil, 481): 481 + soz_377_guard = 482.
# 2026-10-22 · iOS Blok 383 (orkestra 571a6c0f, KARAR 97 · onay 80 §D Seçenek A): 482 + yas_parite_383_guard (yaş biçimi üç platform: iOS `SKGecenSure` = RN `yasYazisi` (origin/sk) = web `fmtAgoT` (origin/main), 16 sınır × EN+TR bayt bayt, gerçek kod koşar · gün kademesi 0 · okunamayan platform ölçülemedi 🔴) = 483.
# 2026-10-22 · iOS Blok 381 (orkestra 571a6c0f, DERSLER KARAR 119 O1 · iOS 371 karnesi R1–R4): 460 + kabuk_kimlik_guard (SK/Kabuk ViewModifier gövdesinde `content` aynı if/else ya da switch'in iki dalında 0 — tek istisna `#available` · `SKUstCamYuvasi` content 1, derinlik 0, saat şeridi + üst cam kapanışta) = 461; k4_ablation_guard Y14: `SK_K4_USTCAM_DUZ` ikizi emekli (ürün O1).
# 2026-10-22 · iOS Blok 381-iniş (sk-inis-381 ← origin/sk e3e80acc + sk-ios-ustcam-381 689b9649 --no-ff): sk 483 + kabuk_kimlik_guard = 484.
# 2026-10-22 · iOS Blok 382 (orkestra 571a6c0f, KARAR 118 L2 + kuyruk · 59 e · 99 · 105 d): 481 + soz_382_guard (teçhizat · işlev/taban · düşüş oranı · odds=oran · düğme · “Nasıl çalışır” · +9'a kadar bayt bayt · ekipman/parşömen/fonksiyon/« » 0 · defter 46, onay 82 bekliyor) = 482.
# 2026-10-22 · sk-ios-soz-382 ← origin/sk e3e80acc (377 + 383 dahil, 483): 483 + soz_382_guard = 484.
# 2026-10-22 · sk-ios-soz-382 ← origin/sk 131968bb (381 kabuk_kimlik_guard dahil, 484): 484 + soz_382_guard = 485.
# 2026-10-22 · iOS Blok 384 (orkestra 571a6c0f, KARAR 119 rol kuralı): sayı aynen 484 — kabuk_kimlik_guard uygulama geneline genişledi (ViewModifier + içerik saran generic View; `#available` 3 + adlı istisna 8, gerekçeleri Y4 · bayat Y3 · ⓘ nabzı / tören / AmbientBreath O1 Y5).
# 2026-10-22 · sk-ios-kimlik-384 ← origin/sk 6d8dca70 (381-iniş + 382 dahil, 485) --no-ff: 384 nöbet eklemez, sayı aynen 485.
# 2026-10-22 · iOS Blok 391 (orkestra 571a6c0f, KARAR 121 dalga 1 · 59 c · 59 i · 60 b · 57 f · 91): 485 + ek_391_guard (token/coin + TR ek 0 · tier → kademe · Tutorial → Rehber · küçük streak' → Streak · kıvrık ’ 0 · cins isim + kesme + ek tabanı 81 donuk · özel ad listesi adıyla · çapa 79 · defter 79, onay 87 bekliyor) = 486.
# 2026-10-22 · iOS Blok 395 (orkestra 571a6c0f, KARAR 120 a · b · d iOS dilimi): 485 + soz_395_guard (Copy/Boost Scroll iki motoru adıyla · teçhizat rolünde DONANIM/kuşam/Kuşanım/kurulum 0 · «Her upgrade» → ikiz baytı · EQUIPMENT anahtarı · defter 16, onay 88) = 486.
# 2026-10-23 · sk-ios-soz-395 ← origin/sk 05d9b24c (391 ek_391_guard dahil, 486): 486 + soz_395_guard = 487.
# 2026-10-23 · iOS Blok 403 (orkestra 571a6c0f, KARAR 122 iOS dilimi): 487 + baslik_403_guard (zincir başlığı yerelden bağımsız eşleşir · yaprak TEÇHİZAT/EŞYA/KLAVYE ikiz anahtarı · KOMBO · KAZANILDI) = 488.
# 2026-10-23 · iOS Blok 429 (orkestra 571a6c0f, DERSLER KARAR 130 a · OLCUM-424 P1/P2): 488 + pazar_seviye_429_guard (`UserItem.pazaraCikabilir` tek ev, +0 şart · satır içi kopya 0 · ilan yolu 2 giriş süzgeçte · sunucu sözü önce, iOS baytı 0) = 489.
# 2026-10-24 · iOS Blok 441-I (orkestra 3b2e4438, araç onarımı): 490 + sim_probe_token_yolu_guard (mint'in `→ <yol>`u koşan ağaca taşınır · ana IOS + kardeş worktree token YOKKEN çıkış 0 · 4/4 · kare koşan ağaçta · launch token = mint değeri · iki ağaç birebir) = 491.
# 2026-10-24 · orkestra 06b7d1f1 birleşimi: 437-I (yeni guard, 490→491) + 441-I (sim_probe_token_yolu_guard, 490→491) aynı tabandan → 492.
# 2026-10-24 · iOS Blok 455 (orkestra 06b7d1f1, ISTEMCI-SOZLESME-BORCU I-1 · S2-e'): 491 + cuzdan_dto_455_guard (SKCuzdanDurumuDTO = Server CuzdanDurumu + CuzdanGovdesi aynı sıra · starterPack · connectPrompt · keyboard.equipped (SkKeyboardDTO) · starterKit add-only · swiftc ile Server biçimli fikstür çözülür · fikstür Server anahtarlarına çivili · SKPaketServisi aynı DTO) = 492.
# 2026-10-24 · orkestra 4dec1af2 birleşimi: 492 (437+441) + 455 cuzdan_dto_455_guard = 493.
# 2026-10-24 · iOS Blok 455-b (orkestra 06b7d1f1, ISTEMCI-SOZLESME-BORCU I-2 · K19-1 c): 491 + klasik_pnl_455_guard (Classic `pnlUsd` Server kuralıyla: SK_1 net korunur, istemci yazmaz · CH_13 canlı tik = brüt − settledP1x, swiftc vektörü · `pnlUsd =` ataması yalnız adlı evlerde · Server worker/liste/payablePnl çapası) = 492.
# 2026-10-24 · orkestra 1038696d birleşimi: 493 (455-a) + 455-b klasik_pnl_455_guard = 494.
# 2026-10-24 · iOS Blok 463 (orkestra 4dec1af2, Dilim 0): 492 + kok_bilgi_bag_guard (ⓘ açıcı `.skKokKatmani` zincirinde ondan sonra · sayfa katmanın üstünde · iz balonu sayfanın üstünde · host gölgesi yok) = 493.
# 2026-10-24 · orkestra 1038696d birleşimi: 494 (455-a/b) + 463 kok_bilgi_bag_guard = 495.
# 2026-10-24 · iOS Blok 462 (orkestra 4dec1af2 → 1038696d, 438-S aynası + KARAR 133 I1 + 134 I1): + ayna_462_guard (eksiz strike/royale 0 · 133 bedel/tüketilir/harcanır · Copy Scroll bandı · 134 (e)(g)(h) · onay 113 defteri) = 496.
# 2026-10-24 · iOS Blok 470 (orkestra a86fa814, Server 466 ⓘ aynası · onay 116): 497 + ayna_470_guard (onay 116 defteri 15 satır sha'sıyla · Server ikizi bayt bayt · 466 öncesi söz 0 · ek391 lfa.focus.nedir ardılı) = 498.
# 2026-10-26 · iOS Blok 480 (orkestra 8eeff0df, KUYRUK 1): 498 + kosullar_esitlik_480_guard (TermsOfUseSheet EN/TR = Server TERMS_EN/TR bölüm bölüm bayt bayt · Apple-only §5 · başlık + Son Güncelleme Server /terms render'ı) = 499.
# 2026-10-27 · iOS Blok 529 (orkestra 77fe0be9, scenePhase süpürmesi): 499 + on_plan_guard (uygulama geneli `scenePhase` 0 · öne gelişte yenileyen 9 ekran `if gorunur` · Laser arka planda kapanır · `onde` kapısı 4: Coins/klavye/AmbientBreath/Caravan) = 500.
# 2026-10-29 · iOS Blok 534-d6 (orkestra f8fb8079, S/T/K): 500 + sk_defter_sunum_534_guard (defter saf sunum katmanı swiftc davranış sınavı: Server biçimli fikstür 25 tur EN+TR · P01/P02/P05 × enter/pass/missed/açık · elle beklenen parça tablosu pilot atfıyla · K kapısı SKDefter.swift yalnız çizer) = 501.
# 2026-10-30 · iOS sk-lwc-dikey (orkestra 938ef051, KUYRUK başı · TF 2013 öncesi): 501 + lwc_dikey_guard (TradingChart fiyat ekseni sürüklemesi kapalı `price: false` · LWC tek kurucu · `handleScale` yeniden açan 0 · `autoScale: true` · gömülü LWC 4.0 JS çapası; mutasyon 8/8) = 502.
# 2026-10-30 · iOS sk-lwc-dikey d1 (orkestra 938ef051, denetim NOT 1–2 · eksiltme yasak): sayı aynen 502 — lwc_dikey_guard yeniden yazıldı (TradingChart `fiyatEkseniOlceklenir` varsayılan açık = CH 1.3 · yalnız Train kalıpları `false` · L5 repo çapı `autoScale: false` 0; mutasyon 16/16).
# 2026-10-30 · iOS sk-537-biten-karne (orkestra 938ef051, Brif 537 · TF 2013 öncesi): 502 + sk_son_sefer_537_guard (oynatıcı açılışı saf katman `SKSonSefer` swiftc davranış sınavı: gerçek `/ilerleme` biçimli fikstür 18 örnek P01/P02/P03/P05 · Server son-sefer kuralına çivili · oynatıcı tam satır çapalı; mutasyon 17/17) = 503.
# 2026-10-30 · iOS sk-535a-rol (orkestra 938ef051, R3 §7 rol süpürmesi): 503 + sk_train_rol_535a_guard (Train rol tablosu `SKTrainRolSunum` swiftc davranış sınavı + çağıran çapaları + CoreText tuş sığması; mutasyon 47/47) = 504.
# 2026-10-30 · iOS sk-536i-void (orkestra 938ef051, Server KARAR 140 aynası): 504 + sk_train_bolge_536i_guard (P04 bölge `void` swiftc davranış sınavı: Server biçimli fikstür 1 void+eval+wait · 2 void+expired · 3 void, hiçbir bölge düşmez · olay cümlesi `train:` katalogdan EN+TR elle beklenenle birebir · durum sözü/rolü VOID = tur VOID rolü · Server katalog/ⓘ/şema alanı çapası) = 505.
# 2026-10-30 · iOS sk-538-defter-kirpma (orkestra 938ef051, Brif 538 · TF 2013 öncesi): 505 + sk_defter_kirpma_538_guard (Train defter kartı: kart içinde LazyVStack yok · SK satır listesinde kaydırma kökü olmayan LazyVStack yalnız gerekçeli istisnada · kart/çağrı yüksekliği sabitlenmez; mutasyon 10/10) = 506.
# 2026-10-31 · iOS sk-539-tf-durur (orkestra 938ef051, Brif 539 · TF 2013 kabulü DURUR): 506 + sk_tf_durur_539_guard (D1 TP amber defter/rozet/sütun + rol renk = hex · G3 P02/P01 önizleme TP/SL rol rengi · D2 tur sayacı biten + açık, hedefi aşmaz · D5 P02 kesme etiketi ayrı satır, 375 pt sığar) = 507.
# 2026-10-31 · iOS sk-543-ortak-roller (orkestra 938ef051, Brif 543 · R3 I1 · KARAR 141): 507 + sk_ortak_roller_543_guard (öğretmen cümlesi `.karakter` geliş kuralı + ölçek çubuğu oran/boyut saf katmanı swiftc davranış sınavı · pilot `_zemin.css`/P02/P03/P04 baytına ve Server ders kalıbına çivili · tek rol bileşeni, Train canlı rozeti, `SKYuzeyKarti` varsayılan gövde sha'sı; mutasyon 25/25 — Fable D1 görünüm kablosu M23–M25 dahil) = 508.
# 2026-10-31 · iOS sk-550-sinyal-seridi (orkestra 938ef051, R3 I8 · KARAR 144): 508 + sk_sinyal_seridi_550_guard (P02 bekleyen sinyal şeridi saf katman `SKSinyalSeridiSunum` swiftc davranış sınavı: Server biçimli `/sinyaller` fikstürü 31 örnek EN+TR · ilk biten · kalan yukarı · nabız 0 → sorulmaz · oynatıcı önde → şerit yok · ≥ 44 pt · tek bağlama SKCamCubuk ray altı + kökte 0 · tek depo + tek uçuş · dokunuş yolu · ses/döngü 0 · kap her zaman var · düğmede tek his · d1: rozet satırı kalınlığı + görünmez alta 44 pt dokunma · eşitlik kapısı · pencere sonu tek yeniden deneme · d2 K9: dokunma alanı şeridin kendi bölgesi (üst = alt pay); mutasyon 37/37) = 509.
# 2026-10-31 · iOS sk-544-train-grafik (orkestra 938ef051, Brif 544 · R3 I2 · KARAR 142): 509 + sk_train_grafik_544_guard (Train grafiği ders aralığında mum: saf sunum swiftc 37 vaka · 4 kalıp tek SKTrainGrafigi, aralık dersin IV'si · P03 hacim + sunucu ortalaması · P03/P02 sınır veri kesik · TradingChart varsayılan alan birebir · terminal 1m · Server klines 15m/5m; mutasyon 33/33; lwc_dikey L6 SKTrainGrafigi'ni sayar, mutasyon 16/16) = 510 (543 + 550 ile birlikte 79547570 üstünde).
# 2026-10-31 · iOS sk-548-p02 (orkestra 938ef051, Brif 548 · R3 I6): 510 + sk_p02_parcalari_548_guard (P02 bakiye eğrisi · mini sefer kartı · son 5 sonuç · gün tamam · son sinyal saf katman `SKP02Sunum` swiftc davranış sınavı: Server `p02Karnesi` tsx çıktısı 11 karne EN+TR · dip etiketi null yolu · ½ END sunucu eşiği · KARAR 39 · dizi ≤ 5 · grafik teklife kapılı değil (544 K2) · SKKarakterSatiri izinli çağıran listesi 543 K(a) genişledi) = 511 (545/546 ile iniş birleştirir).
# 2026-10-31 · iOS sk-545-p04 (orkestra 938ef051, Brif 545 · R3 I3 · KARAR 143): 511 + sk_train_p04_545_guard (P04 olay geri bildirimi saf katman swiftc davranış sınavı: olay farkı bir kez · ses eşlemesi · vuruş/Reduce Motion · bant · taslak tarafı = Server bolgeYargisi · ölçek · odak · OFFLINE kilit · K1 toplu yler log ara değer · değme mumu · ekran dışı ↑/↓; çağıran + katalog; mutasyon) = 512.
# 2026-10-31 · iOS sk-546-p05 (orkestra 938ef051, Brif 546 · R3 I4 · KARAR 146); 548 + 545 üstünde: 512 + sk_p05_sunum_546_guard (P05 görsel çekirdeği: saf sunum swiftc 63 vaka — ölçer oran÷1,5 eşik %66,7 sunucunun esikteMi · rozet OFFLINE/CALM/MOVE/IN TRADE/LET GO · kilitli tuş · canlı iz START/FLAG/NOW|YOU · K4 statik iz · tekrar startTime originT−4 mum son kapanmışla sınırlı · 503 = henüz mum yok; kablo + sözlük EN/TR + Server; mutasyon 32/32) = 513.
# 2026-10-31 · iOS sk-549-p03 (orkestra 938ef051, Brif 549 · R3 I7); 546 üstünde: 513 + sk_p03_parcalari_549_guard (P03 sekmeler · izleme ızgarası · bekleme kartı · sayaç çubuğu · grafik katmanları · tur sonu üçlüsü saf katman `SKP03Sunum` swiftc davranış sınavı: Server `p03Izleme`/`cagriKarnesi` tsx çıktısı EN+TR · dört hal + 542 K5 puanlanan 0 + OFFLINE null · KARAR 145 iki renk · SKKarakterSatiri izinli çağıran 543 K(a) dict'e SKKalipCagri) = 514.
# 2026-10-31 · iOS sk-547-p01 (orkestra 938ef051, Brif 547 · R3 I5); 549 üstünde: 514 + sk_p01_sunum_547_guard (P01 görsel çekirdeği: saf sunum swiftc 46 vaka — 10 tur izi net>0 kazanç/≤0 kayıp · açık tur %30 statik (iniş D1) · bilet SL─giriş─TP kırpma · tuş START ROUND n / ROUND n OPEN · m:ss / CAMPAIGN DONE / OFFLINE / CONNECTING · geçen süre aşağı; kablo + sözlük EN/TR + Server) = 515.
# 2026-11-01 · iOS sk-544b-olcek (orkestra 938ef051, 544-b); 547 üstünde: 515 + olcek_kapsam_544b_guard (LWC otomatik ölçeği fiyat çizgilerini kapsar: saf blok swiftc + jsc kapsama/özdeş/boş taban/geçersiz fiyat · çağrı · çizgisizde sağlayıcı yok · köprüsüz · d1 form çizgisi ve Terminal mumları yalnız kendi pazarında) = 516.
# 2026-11-01 · iOS sk-543b-rozet-perf (orkestra 938ef051, 543-b); 544-b üstünde: 516 + rozet_nabiz_543b_guard (LIVE nabzı Core Animation katmanında — `AmbientNabiz`, kare başına SwiftUI gövdesi 0 · kapı beşlisi + AmbientGate · faz duvar saatinden · ≤ 20 fps · OFFLINE/CONNECTING'de kurulmaz · `Normalize` anahtar pencere zayıf önbellek, ölçü her turda taze · sorgusuz ölçüm penceresi; mutasyon 17/17) = 517.
# 2026-11-01 · iOS sk-547b-nabiz (orkestra 938ef051, 547-b); 543-b üstünde: 517, yeni nöbet yok — P01 açık tur dairesi LIVE rozetinin eşi (`AmbientNabizEsi`, ortak periyot 1,4) · nefes_yerlesimi Y5 tek sürücü + en çok bir eş · rozet_nabiz_543b period didSet (Z2); d1 eş sürücüyü izler (OFFLINE'da atmaz); mutasyon 547 38/38 · nefes 17/17 · 543-b 19/19 = 517.
# 2026-11-01 · iOS sk-p06a (orkestra 938ef051, P06-PLAN §3 I-P06a Dalga 1); fc517e85 üstünde: 517 + sk_yayma_kurulum_p06a_guard (zamana-yayma kare 2 kurulumu: segmentler ders sabitinden · seçim zorunlu · OFFLINE kilit · özet «—» hesap 0 · gövde = Server ZamanaYaymaKarariSemasi · kurulum KUR_MUM_N · koşu grafiği LineSeries · ortak ad/rol · sözlük Onay 188; mutasyon 17/17) = 518.
# 2026-11-01 · iOS sk-p06b (orkestra 938ef051, P06-PLAN §3 I-P06b Dalga 2); sk-p06a üstünde: 518 + sk_ikiplan_karne_p06b_guard (iki planlı karne kare 4: saf sunum swiftc 14 vaka EN+TR (d1 Z2: gerçek vektör p06 S3 · d2 başlık defterFarki · adet hanesi ortak SKIkiPlanSaf · d3 tek ızgara/LOW–HIGH etiket/PICK yok) — önde/berabere + sunucunun `gap`ı · tablo pilot haneleri/rolleri · FEE oranı · LOW–HIGH · eksik «—» · SKSayi.fiyat(hane:) · kablo P06 karnesi + bicim plan/fiyat ondalik + SKIkiPlanTablosu yeniden kullanım · sözlük Onay 190 RANGE ≠ ARALIK (KARAR 57) · Server ZamanaYaymaSonucu/karne/defterFarki/gap; mutasyon 41/41) = 519.
# 2026-11-01 · iOS sk-kuyruk-yazici-chains d1 (orkestra 938ef051, iniş denetimi c64566a9 DÜZELT-dar); 519 + sayi_isim_ham_guard (Swift'te katalogsuz «\(n) sözcük» / «sözcük of \(n)» — ekrana giden isabet ya sınıflı tabanda ya katalog + stringsdict; bayat taban satırı kırmızı · günlük satırları dışarıda; mutasyon 9/9) · 11 mandal nöbeti ortak `yazim_kapisi` ile süitte salt-okur = 520.
# 2026-11-01 · iOS sk-p07a (orkestra 938ef051, P07-PLAN §3 I-P07a Dalga 1); dd04cce0 üstünde: 520 + sk_p07_tanima_guard (likidite kare 2 tanıma turu: sütunlar yalnız gorunurDurum.sira · merdiven/eksen/hacim sunucudan hesap 0 · tahmin MERDIVEN basamağı + gövde = Server OyuncuKilit/OyuncuTur · LOCK kapısı + OFFLINE sebep · sayaç sunucu saati + READING THE BOOK… · ritim önizleme/dolum ≤ 15 · Canvas (LWC yok) · sözlük Onay 198 + stringsdict çoğul · saf + DTO swiftc 81 iddia; mutasyon 41/41) = 521.
# 2026-11-02 · iOS sk-p07b (orkestra 938ef051, P07-PLAN §3 I-P07b Dalga 2); P07a d088ed36 üstünde: 521 + sk_p07_karne_guard (P07 tur defteri kare 3 + tahmin/defter izi kare 4 + karne TOTAL SCORE: saf sunum swiftc — Server S-P07 kalıbının kendi çıktısı gerçek Binance vektör defterleriyle, beklenen pilotun KENDİ ekranı 8 tur × 3 parite EN + TR elle · ≥ defter bitti · parite sırası gösterim · ortak cümle biçimi `SKCumleBicimi` carpan «2.3x» + sinir «<0.001%» «>127x» «≥-0.84%» · bilinmeyen tür «—» · defter başlığı BTC · QUICK · ATOM · kablo + sözlük Onay 203 + Server ParitSonucu/karne/CUMLE_SINIRLARI) = 522.
# 2026-11-02 · iOS sk-p08a (orkestra 938ef051, P08-PLAN §3 I-P08a Dalga 1, fikstür aşaması); 5320c566 üstünde: 522 + sk_p08_pozisyon_guard (tasfiye kare 1–3: seçenek yalnız ders sabitlerinden · K/Z/mesafe/bant/ücret sunucudan hesap 0 · gövde = Server P08IstemciAcis/Karar · OPEN kapısı KARAR 97 sırası + RED'de karar yok · dört ara hâl LIQUIDATING… / funding kaydı / saat başı 409 SAAT_OTURUYOR / meşgul · ritim 1 sn + kaydırıcı ≤ 4/sn + erteleme · grafik perp mark (spot varsayılan birebir) · sözlük Onay 208 · rozet · saf + DTO swiftc 87 iddia) = 523.
# 2026-11-02 · iOS sk-p08b (orkestra 938ef051, P08-PLAN §3 I-P08b Dalga 2); I-P08a 72a2f90e üstünde: 523 + sk_p08_karne_guard (P08 son kapanış kare 5 + karne: saf sunum swiftc — Server S-P08 kalıbının kendi uçtan uca çıktısı gerçek USDⓈ-M mark mumları + funding, beklenen pilot `resultHTML` kuralının bağımsız kâhini 10 pozisyon EN + TR elle · tasfiye dökümü LKQGRXRH · iflas zinciri · işaret metne · kablo + sözlük Onay 209 + Server kapanisAdimi/tasfiyeKarnesi/tasfiyeCumleleri; mutasyon 29/29) = 524.
# 2026-11-02 · iOS sk-terminal-pazar (orkestra 938ef051, KUYRUK terminal pazar kalıntısı); beb6d060 üstünde: 528 + terminal_pazar_guard (pazar değişince TP · SL · TRAIL boşalır + eski kotasyon düşer, pilot setMarket · marj/kaldıraç/yön kalır · tek kapı `SKTerminalDurumu.sembol` didSet · üç yazan; mutasyon 15/15) = 529.
# 2026-11-02 · iOS sk-4xx-satiri (orkestra 938ef051, KUYRUK dürüst 4xx satırı); 7c0cd017 üstünde: 529 + sk_4xx_satiri_guard (4xx → istekReddi · 429 → sinirli · 5xx/ağ → ulaşılamadı: gerçek `SKTerminalHatasi` kesimi swiftc probe 19 vaka · Train dalı/grafik `.kalici`/P05/P01/kök çapaları · katalog EN+TR; mutasyon 10/10) = 530. (Aradaki 525 sk_sefer_yapisi_554 · 526 P09b · 527 d1 · 528 sk_train_sembol — DURUM girişlerinde.)
# 2026-11-02 · iOS sk-kuyruk-549 (orkestra 938ef051, KUYRUK iki madde); 1db707b2 üstünde: 530 + tr_zaman_birimi_guard (TR süre birimi SN · DK · SA · GÜN, tek harf yok — KARAR 58 d: tablo değerleri .strings + .stringsdict · izinli gold +%dg ve arena G · B · M · grafik aralık tuşu saf etiket swiftc EN birebir / TR 1DK · 1SA · 1GÜN · 7GÜN · 1AY · 3AY · Server aynası 2 anahtar (m3 1S · ikiplan %1$@g) Server düzeltene dek bugünkü baytıyla bekler, değişince bayat; mutasyon 13/13) · en_cogul E9 ölü 0 (taban yalnız çağıransız anahtar; mutasyon 25/25) = 531.
# 2026-11-02 · iOS sk-yuzde-tek (orkestra 938ef051, P08 KUYRUK #5 · DENETIM-INIS-IP08b Z4); e06d0750 üstünde: 531 + sk_yuzde_tek_guard (işaretsiz yüzde tek biçimleyici `SKSayi.yuzdeIsaretsiz` / `%` yeri `SKSayi.yuzdeYeri`: on elle kopya (P08 karne · KB · P07 karne · cümle `yuzde` · P03 · P05 · Defter · sinyal · TP/SL oda · Proving) bağlandı · ikinci kopya kırmızı · kablo haneleri birebir · swiftc bayt 270/270 = 1db707b2 fikstürü; mutasyon 18/18) = 532.
# 2026-11-02 · iOS sk-p09c (orkestra 938ef051, P09-EXPIRE-TASLAK d1 Z2 · I-P09c); 9e7f2992 üstünde: 532 + sk_train_hosgoru_guard (ağdan çözülen 10 Train sayımı `SKHosgoruluSayim`: tanınmayan ham değer `.bilinmeyen`, DTO düşmez · swiftc 58 iddia gerçek sefer yanıtıyla · SURESI_DOLDU söz anahtara bağlı; mutasyon 14/14) = 533.
# 2026-11-05 · iOS sk-p10a-bag (orkestra 938ef051, P10-PLAN §3 I-P10a bağlama); c4c8e9c6 üstünde: 533 + sk_p10_tahmin_guard (P10 kare 1–3: saf `SKP10Saf` swiftc — ara hâl sırası çift → aynı coin → OFFLINE → BEKLEYEN_VAR → önizleme bu çiftin mi → sunucu nedeni → sürgü · kilit gövdesi tek kurucu · dikey 15/30/90 = sunucunun `seri.t[n − w]` (K3) · UTC pencere tarihi · gecikmeli olay; kablo servis `ikiliOnizleme` + iki çizgi kipi kendi verisi 0; ayna P10 anahtarı EN+TR, gömülü LOCKING/USDT 0 (K2); mutasyon 14/14) = 534.
# 2026-11-05 · iOS sk-p10b (orkestra 938ef051, P10-PLAN §3 I-P10b); 08f261b8 üstünde: 534 + sk_p10_karne_guard (P10 korelasyon tablosu · tahmin defteri · tur karnesi · NEXT ROUND · kart `tahmin` satırı: swiftc 208 vaka Server S-P10-2 `ikiliEki.karne` fikstürüne karşı · parasız bayrak · KARAR 148 ödül `kazandi`den bağımsız; mutasyon 53/53) = 535.
# 2026-11-06 · iOS sk-p11a-1 (orkestra 938ef051, P11-PLAN §3 I-P11a-1 + I-P11a iskeleti); 9108c25a üstünde: 537 + sk_tpsl_kip_yok_p11_guard (eski build 94131ba0 kip kodu swiftc'de aynen: P11 sabitleri → nil/SKTpSlKipYok · P01 → p01 · P05 → p05 · SERIES+SYMS yok; mutasyon 7/7) + sk_p11_ucret_guard (P11 kare 2 iskeleti: kip STOP_*/TP_KAT/IVLER, P01/P05 dalları App Store build'iyle bayt bayt · mum IVLER + katalog adı + kilit · gövde {iv, slAtr} · bekleme/defter 0 (I-P11b) · grafik aralığı; mutasyon 15/15) = 539.
# 2026-11-06 · iOS sk-p11b (orkestra 938ef051, P11-PLAN §3 I-P11b + iniş denetimi DENETIM-INIS-IP11b); ca16dc15 üstünde: 539 + sk_p11_karne_guard (P11 karne saf katmanı swiftc'de Server S-P11-2 `p11Karne` fikstürüyle: defter tam hedef satır · açık tur n + 1 (VOID sıra harcamaz) · «—» kuralları · çoğul · K5 `hedef − n` gerekçeli istisna · Int üst sınırı · kart `mumSecimi` «10 × 15M» yok + K8 «—» · 375 fikstürü Server çıktısı; mutasyon) = 540.
# 2026-11-06 · iOS sk-p14 (orkestra 938ef051, P14-PLAN §3 I-P14a iskelet, Server'a bağlı değil); 8865e35c üstünde: 540 + sk_p14_gosterge_guard (P14 kipi yalnız sabitlerden — saf `SKP14Kip` swiftc 12 küme: P14 · P06 · ayırt edici eksik · P06 kurulum anahtarı fazla · eski build `SKYaymaKurulumu` PARCALAR + KUR_MUM_* zorunlu → iskelet · `SKKalipZamanaYayma.swift` dağıtım dışında 4c15a766 ile bayt bayt aynı · gösterge rengi yargısız (UCUZ veri, öteki soluk) · puan/pay yalnız sunucudan · SEÇİM varsayılansız; mutasyon 18/18; + kare 3 saf tablo/defter G7 · G8 tablo başlığı · G9 bağlama + Server Zod sözleşme probu, mutasyon 42/42) = 541.
# 2026-11-07 · iOS sk-p15b (orkestra 938ef051, P15-PLAN §3 I-P15b; 547 devri → 549): 541 + sk_p15_karne_guard (P15 karne saf katmanı swiftc 75 vaka — Server S-P15-2 `sikismaEki.karne` fikstürü, pilot renderK4/K5 kâhini EN + TR elle · kablo + KARAR 61 istisnaları + rol · 375 parçaları · sözlük · Server; mutasyon 31/31) = 542.
# 2026-11-07 · iOS sk-p12b (orkestra 938ef051, P12-PLAN §3 I-P12b; Server S-P12-2 5f17840c); sk-p12a-1b üstünde (I-P15b 9509aa72 tabanı): 542 + sk_p12_karne_guard (P12 kayıp aynası + tur defteri saf katmanı swiftc'de Server `p12Karne` fikstürüyle · pilot kâhini EN 11 durum + TR elle · öğretmen cümlesinin katalog çoğulu n = 1 / > 1 · PROGRESS alt kümesi = karne · 375 fikstürü · Server alanları) = 543.
# 2026-11-07 · iOS sk-x32 (orkestra 938ef051, X32 ⓘ aynası; Server sk-x32 a48474ef); 630f4591 üstünde: 543 + x32_ders_bilgi_guard (Train dersi ⓘ sayfası P01–P15 EN + TR katalogda — sayfasız ⓘ çizilmediği için P09–P15 kartı ve oynatıcısı ⓘ'siz kalıyordu · kimlik `train.ders.<id>` iki ⓘ yerine bağlı · TR onaylı ayna; tabanda 14 kırmızı; mutasyon 11/11) = 544.
# 2026-11-07 · iOS sk-p12a (orkestra 938ef051, I-P12a; Server 396cc1d1 = ce81d853 Train farkı 0); 91bbadd6 üstünde: 544 + sk_p12_elle_guard (P12 kip · ŞİMDİ KAPAT/TUT tek görünüm + tek kilit · START kilidi · 409 · ara hâller; mutasyon 38/38) = 545.
# 2026-11-07 · iOS sk-x25-olcer (orkestra 938ef051, X25 ölçer kör noktaları); 91bbadd6 üstünde: 544 + x25_olcer_aralik_guard (tek satır ölçeri harf aralığını atadan da sıfırlar · `skTekSatir` zincirinde Text'e yapışık `.tracking`/`.kerning` yok → `skHarfAraligi`, 30 yer · swiftc probu Debug/Release 6 iddia; tabanda 30 kırmızı; mutasyon 14/14) = 545.
# 2026-11-07 · orkestra birleşim (I-P12a 24518e98 → X25 cherry-pick, d136273c üstü): 545 + x25_olcer_aralik_guard = 546.
# 2026-11-07 · iOS sk-p16a-2 (orkestra 938ef051, P16-PLAN §3 I-P16a): 546 + sk_p16_itki_guard (P16 nöbet + çağrı ekranı: saf katman `SKP16Sunum` swiftc 66 iddia — Server Zod'lu T9 fikstürü; kip · sekme · bu mum ✓ · son itkiler · sayaç · alt satır · tuş rolü · kablo dört yol alt alta + haptik + 409 + tahmin kilidi sesi · sözlük EN+TR · Server ITKI_YOLLARI/görünür alanlar/VOID sebepleri · vitrin gömüsü; mutasyon sk_p16_itki_mutasyon) = 547.
# 2026-11-08 · iOS sk-x67 (orkestra 938ef051, X67 WS replaced); 55210f03 üstünde: 548 + ws_tek_soket_x67_guard (uygulama ömrü boyunca tek soket: `sessionReplaced` kalıcı `oturumDevredildi` · connectInternal tek kapı · yalnız çıkış/elle/giriş devralır · ekran onAppear geri çalmaz · handleFailureLocked yetim soket yok · tek üretici/tek servis · devir şeridi Classic tam/kompakt + SK `SKDevirSeridi` dokunuşla devralır · ön plan devralır · katalog EN+TR; mutasyon 31/31) = 549.
# 2026-11-08 · iOS sk-p18b (orkestra 938ef051, S-P18-2 iOS eşi): 549 + sk_p18_akis_guard (P18 kart durum makinesi ekranı: saf kapı `SKP18Kapi` swiftc 33 iddia — 2 sn kısa ritim · kendiliğinden kart kapısı · şerit ekseni; kablo iki eylem `SKTrainAkisIstek` + `turAc` · 409 PENCERE_KULLANILDI/KART_ACIK · kendiliğinden kart sessiz · okuma kilidi `tradeOpen`; sözlük EN+TR; Server 409 + kart durumları; mutasyon sk_p18_akis_mutasyon 38/38) = 550.
# 2026-11-08 · iOS sk-p17a (orkestra 938ef051, I-P17a): 551 + sk_p17_kabul_ret_guard (P17 oyun ekranı: saf katman `SKP17Sunum` probu · kablo · N1 ATR başlığı · vitrin Zod).
# 2026-11-09 · iOS sk-x97 (X76-SK kabuk düzeltmeleri): 552 + sk_kabuk_x97_guard (LFA rayı · ray ve çubuk 44 pt · Pro tepe · grafik dikeyi · kapalı modül · çip başlığı · uyanış RM · 0×0; mutasyon 28/28).
# 2026-11-12 · iOS sk-x130 (orkestra ba8dd763, X131): 561 + perde_metni_guard (Reader yükleme perdesi siyah kalır; üstündeki başlık · not · figür · yağmurun baş harfi temadan bağımsız `rdlPerdeMetni`/`rdlPerdeVurgu`; AA 21,0 / 11,1; mutasyon 10/10) = 562.
# 2026-11-12 · iOS sk-x130 (orkestra ba8dd763, X130): 562 + giris_temasi_guard (giriş zinciri oyuncunun temasını giyer — `TemaYonetici.girisAkisi`, startAuthFlow açar · startMainFlow ilk satırda kapatır · tek yazar · Classic Pro; mutasyon 9/9) = 563.
# 2026-11-13 · iOS sk-571-iptal (orkestra ba8dd763, Blok 571): 563 + sk_iptal_571_guard (görev iptali OFFLINE değil — 23 görev yolu iptalde hâle dokunmaz, 14 `ilkDeger` kopyası iptali -1017 yapmaz, probe 57 iddia; mutasyon 30/30) = 564.
# 2026-11-13 · iOS x135-sessiz-sembol (orkestra ba8dd763, X135): 564 + sk_besleme_son_islem_guard (sessiz sembol OFFLINE değil — `.sonIslem` «LAST TRADE»: saf `SKTerminalTazelik.hal` swiftc 22 iddia · akış nabzı bağlantısı · grafik katmanı/başlığı/rozet OFFLINE'sız · söz EN+TR; mutasyon 15/15) = 565.
# 2026-11-13 · iOS sk-571b-tutamac (orkestra ba8dd763, Blok 571b): 565 + sk_is_tutamaci_guard (kapılı görev tutamacı iptalle birlikte nil'e çekilir — Arena `kapat` kuyruk yoklamasını yeniden açılışta kilitliyordu; probe gerçek `kapat`/`kuyruguKur`/`lobiyiKur`u koşar, 14 iddia; mutasyon 7/7) = 566.
# 2026-11-13 · iOS sk-x153 (orkestra ba8dd763, X153): 566 + sk_ham_sembol_x153_guard (ham sembol ekranda yok — her ekran yolundaki sembol değeri `SKDefterSunum.kisaAd`/kısaltıcıdan geçer ya da gerekçeli kısa kaynaktır (19); kapsam satır aşar, dize içi değer sayılır; `kisaAd` swiftc 6 vektör; mutasyon 18/18) = 567.
# 2026-11-13 · iOS sk-578-grafik (orkestra ba8dd763, Blok 578 · X148 + X150): 566 + sk_train_grafik_578_guard (bayat klines yanıtı canlı tikin açtığı mumu silmez — `gecmisBirlestir` RN 573 tablosu; «son görülen» yalnız yanıtın kesin kapanmış mumu (sonuncusu hiç) ya da tik, eşit anda tik, kayıt tek yönlü; probe 18 vaka; mutasyon 25/25) = 567.
# 2026-11-13 · orkestra ba8dd763 birleştirme: X153 (567) + 578 sk_train_grafik_578_guard (1) = 568.
# 2026-11-13 · iOS sk-x157 (orkestra ba8dd763, X157): 568 + x157_canli_oncelik_guard (REST/yoklama fiyatı canlı WS fiyatını ezmez — `CanliOncelik.yanitYazar` terminalin 5 sn eşiği swiftc 7 vaka; PriceStore yoklama/ticker WS tazeyken yalnız 24 sa yüzdesi; Pro lastPrice grafik noktası yalnız ilk boyama, ticker yalnız WS bayatken; mutasyon 15/15) = 569.
# 2026-11-13 · iOS sk-x159 (orkestra ba8dd763, X159): 569 + x159_pozisyon_pnl_guard (`/positions` 30 sn önbellek yanıtı canlı pozisyon PnL'ini ve üst bar uPnL'ini ezmez — `CanliOncelik.secim` swiftc 6 vaka; canlı an WS fiyatı + pnlUpdates; kapanan kayıt atılır; uPnL birleşmiş listeden; mutasyon 11/11) = 570.
# 2026-11-13 · iOS sk-x161 (orkestra ba8dd763, X161): 569 + sk_terminal_grafik_x161_guard (Terminal 1m grafiği: yeniden okunan `/market/chart` istek sürerken canlı tikin açtığı dakikayı silmez — noktalar dakika dilimine oturur, aynı piyasada Train'in `gecmisBirlestir`i, tik Train'in `tik` kuralı, dönüştürücü tek kopya; probe 16 vaka; mutasyon 22/22) = 570.
# 2026-11-13 · orkestra ba8dd763 birleştirme: X159 (570) + X161 sk_terminal_grafik_x161_guard (1) = 571.
# 2026-11-13 · iOS sk-x160 (orkestra ba8dd763, X160): 571 + sk_terminal_liste_x160_guard (Terminal pozisyon/işlem listesi uçuştaki canlı olayı ezmez — istek çıkışından sonraki açılış/tetik/kapanış `SKCanliListe` ile yanıtın üstüne yeniden uygulanır; rol yasası: listeyi yerelde değiştiren her işlev olayı deftere yazar; probe 10 vaka; mutasyon 21/21) = 572.
# 2026-11-13 · iOS sk-x162 (orkestra ba8dd763, X162): 570 + x162_yanit_sirasi_guard (uçuştaki ESKİ yanıt son hâl olmaz — `SKYanitSirasi` yalnız en son çıkan istek yazar, `SKYenilemeKapisi` uçuşta gelen sinyali biriktirir; gerçek SKEventServisi sahte ağla 3 senaryo; Arcade · Event · Signal (WS PnL korunur) · LeaderBoard) = 571.
# 2026-11-13 · orkestra ba8dd763 birleştirme: X160 (572) + X162 x162_yanit_sirasi_guard (1) = 573.
# 2026-11-13 · orkestra 722479e2 birleştirme: 573 + X151 acik_kaynak_x151_guard (açık kaynak lisans sayfası: `lisanslar.html` kayıtla ve üreteçle eşit, Classic Settings + SK çekmece girişi, EN+TR söz; mutasyon 16/16) = 574.
# 2026-11-13 · iOS sk-x156 (orkestra 722479e2, X156): 574 + sk_fiyat_farki_x156_guard (fiyat FARKI — uzaklık · aralık genişliği · ATR · değişim — referans fiyatın hanesiyle, `SKSayi.fark`; P04 `$900,000` → `$900,00`) = 575.
# 2026-11-13 · iOS sk-x165-i (orkestra 722479e2, X165-i · KARAR 153 K3): 574 + x165_pnl_yas_guard (SK_1 pozisyon PnL'i ve üst bar uPnL'i canlı ve yaşlı — WS `pnlUpdate` çözücüsü Server alanı `pcs` (eskiden `pnl` → her yayın düşüyordu) + `asOf`, kare yalnız `rulesVersion == "SK_1"` (etiketsiz CH_13 satıra yazmaz, X185); `PnlYas` swiftc 22 vaka: taze düz · > 5 sn soluk + «son görülen · N sn» · an yok sayı aynen; yaş X159 seçimiyle; `applyPnL` yalnız satır (toplam yaymaz, toplamı Server kurar); `rulesVersion` seçimi yok; başlık yaşı «equity yazar, REST siler», 0 açık pozisyonda yaş yok (KARAR 153 Ek 2 ii · B1); kart + Pro ×2 + Wallet ×2 + başlık; mutasyon 38/38) = 575.
# 2026-11-13 · orkestra bf459be8 birleştirme: 575 + X165-i x165_pnl_yas_guard = 576.
# 2026-11-13 · iOS sk-x189 (orkestra bf459be8, X189): 576 + x189_ust_bar_guard (üst bar toplamının TEK kaynağı Server — REST yenilemesinin istemci satır toplamı yayını `.uPnlUpdated` kalktı; başlığı yalnız `basligiYaz()` yazar, Server'ın son `equityUpdate`'inden; açık pozisyon > 0 → 0 düşüşünde silinir, «-»; probe 11 vaka; mutasyon 12/12) = 577.
# 2026-11-13 · iOS sk-x198-kucukler (orkestra bf459be8, X198): 576 + sk_karne_basilan_renk_x198_guard (Train karnesinin para hücresi rengi BASILAN değerden — P11/P12/P15 ücret · P01 «AVERAGE AT SL» · P08 tasfiye dökümü · P05 çıkış noktası + GREEN/RED; ham işaretli üçlü yok, 13 çapa, 4 geçit) = 577.
# 2026-11-13 · iOS sk-x198-kucukler (orkestra bf459be8, X187): 577 + checkout_pin_x187_guard (lisans üreteci yalnız pin revision'ındaki checkout'u okur — DerivedData'da ada değil commit'e bakar, `--checkouts` da denetlenir, uyuşmazlıkta 🔴 ve yazmaz; gerçek git depolarıyla 13 vaka) = 578.
# 2026-11-13 · orkestra 206fb836 birleştirme: 577 (X189) + X198 + X187 = 579.
# 2026-11-13 · iOS sk-x197 (orkestra bf459be8, X197 · Onay 279): 575 + lisans_etiket_x197_guard (lisans sayfası köken etiketi uygulamanın dilinde — `bundled` TR «GÖMÜLÜ» + lang="tr" yüklemede; SPM teknik ad ve EN sayfa aynen; betik node'da gerçek etiketlerle; yeni köken türü sözlüksüz 🔴) = 576.
# 2026-11-13 · orkestra 206fb836 birleştirme: 579 + X197 lisans_etiket_x197_guard = 580.
# 2026-11-13 · iOS sk-x185-i (orkestra 206fb836, X185 · DERSLER KARAR 156): klasik_pnl_455_guard'a K4 KAPI (`rulesVersion`suz / CH_13 `pnlUpdate` karesi Classic satırını yazmaz, SK_1 yazar — `RealTimeService`in gerçek zarf/yük yapıları + `case "pnlUpdate"` koşulu swiftc'de, 6 Server biçimli kare; mutasyon 23/23) — nöbet sayısı değişmez = 577.
# 2026-11-13 · iOS sk-x213-i (orkestra 206fb836, X213 · DERSLER KARAR 157 b, Onay 281): x189_ust_bar_guard'a E ETİKET (gizli başlık toplam hücresi «EQUITY» `header.coin.equity` EN = TR, değer `projectedUsd` aynen, renk nötr; «uPNL» yalnız gerçekleşmemiş PnL gösteren dosyada) + K KAYNAK (X214: açık pozisyon sayısı ekrandan bağımsız — Server varsayılan `activeMissions` aboneliği + `positionsReady`/`positionsDirty` → iOS `refreshPositions(targetStatus: "OPEN")`; hedefsiz ölü çağrılar ⓘ satırında); mutasyon 23/23; `tr_etiket_kopyasi_guard` ISTISNA `header.coin.equity` (Onay 281) — nöbet sayısı değişmez = 579.
# 2026-11-13 · orkestra 206fb836 birleştirme: X185-i + X213-i yorum satırları; sayı 580 değişmez.
# 2026-11-13 · iOS sk-x217-kucukler (orkestra 196adbbb, X217): 580 + x217_hedefsiz_cagri_guard (hedefsiz `refreshPositions`/`loadMorePositions` çağrısı yok — `guard let status = targetStatus` ile hiçbir şey yüklemez; çok satırlı çağrı parantez eşlenerek, yorum/dize hariç; hasat → `.gameActionPerformed` → OPEN + CLOSED zorla yolu durur; Activity ölü `.task` yuvası kalktı → k4 TASK_YUVASI 22, ilk_dokunus Y2; mutasyon 15/15) = 581.
# 2026-11-13 · iOS sk-x217-kucukler (orkestra 196adbbb, X205): 581 + x205_ikon_pin_guard (uzak CDN/ham GitHub adresi 40 haneli commit'e bağlı — `@master`/`@main`/`@latest`/etiket/sürümsüz 🔴, yorum hariç; CoinIconService adresi = `kayit.json › uzak` satırı (CC0-1.0, commit + kaynak aynı); üreteç `sabit.json › uzak`'ı kayda taşır, `--dogrula` adresi kodda arar, HTML bayt aynı; mutasyon 16/16) = 582.
# 2026-11-14 · iOS sk-x227-yedek-fiyat (orkestra 196adbbb, X227 · X163-S2): 582 + x227_yedek_fiyat_guard (yedek fiyat Server `/market/prices.olcum`dan — WS bayat + ölçüm coin eşiği içinde + depodakinden yeni iken; CoinGecko `/market/tickers` yalnız 24 sa yüzdesi, fiyat depoya/lastPrice'a girmez; Pro rozeti depo tazeliğinden, soket bağlılığından değil — tabanda soket bağlı + akış ölü → LIVE üretildi; swiftc 21 vaka; mutasyon 25/25; x157 P/M + istek_seli S4/S5 yeni yapıya) = 583.
# 2026-11-14 · iOS sk-x232-x233 (orkestra c05d2a49, X233): 583 + x233_ws_anahtari_guard (istemci WS kapatma anahtarı yalnız DEBUG — `-sk_ws_kapali` başlatma argümanı `RealTimeService.connectInternal`i soket görevi ve CONNECTING yayınından önce döndürür; dosya ve her geçiş `#if DEBUG` içinde, kalıcı/çevresel okuma yok, şemada açık argüman yok; Release'e sızarsa kırmızı; mutasyon 18/18) = 584.
# 2026-11-14 · iOS sk-x232-x233 (orkestra c05d2a49, X232): 584 + x232_pro_liste_fiyat_guard (Pro arama/coin listesi satırı `CryptoTickerRow` etiketsiz CoinGecko fiyatı basmaz — fiyat `PriceStore` deposundan (WS / X227 `/market/prices.olcum`) yalnız coin eşiği içindeyken, `SKSayi.fiyat` biçimiyle; değilse «—» + erişilebilirlik `sk.rozet.cevrimdisi`; tazelik saati dinlenir; `fetchAllTickers` `currentPrice` taşımaz, `updateWithTickers` çağrısı yok; DEBUG `-sk_pro_liste_vitrini` vitrini `#if DEBUG` içinde; mutasyon 19/19) = 585.
# 2026-11-14 · iOS sk-x248-grafik-kenar (orkestra 9624ef27, X248 + X249 · TF 2017 öncesi): 585 + x248_grafik_kenar_guard (zaman ekseni etiketi ya tam ya hiç — ortalı metin tuvale sığmıyorsa çizilmez, `tamEtiket` yalnız yüklemede bir kez, jsc 11 vaka; fiyat ekseni `entireTextOnly`; coin değişip veri yokken eksen sayıları boş biçimleyicide; sessiz coinde mumsuz «Grafik yükleniyor…»; grafik «son görülen» satırı başlıkla aynı tikten; LAST TRADE'de son değer etiketi soluk, mumlar solmaz; çip adı yerinde, yaş genişliğe girmez; yeni Timer/TimelineView yok; mutasyon 34/34) = 586.
# 2026-11-14 · iOS sk-x255-grafik-eksen (orkestra 9624ef27, X255 · TF 2017 öncesi): 586 + x255_grafik_eksen_guard (çapraz filigran yalnız çizim alanında — fiyat ekseni ve saat şeridi payı düşülür, satırlar küçülerek sığar, blok kırpılır; X208 gizleme bandı görünür aralık değişince seyreltilmiş (≤ 50 ms) yeniden ölçülür, tik yolunda değil; fiyat ölçeği doğrusal (log kipinde en alt sayı ayrı adımdaydı), Train `yler` doğrusal ara değer; yeni Timer/TimelineView yok; X208 gizleme merkezi etiketin durduğu görünür son mum; log yalnız Pro «Tümü» (orkestra kararı); mutasyon 33/33) = 587.
# 2026-11-14 · iOS sk-x256-pro-perf (orkestra 9624ef27, X259 · TF 2017 öncesi): 586 + x259_24saat_guard (Pro 24 saat uçları canlı fiyatla çelişmez — gösterilen düşük = min(CoinGecko, canlı), yüksek = max; veri yoksa «—», canlı yoksa aynen; saf `SK24SaatAraligi` swiftc 10 vaka · `CoinValue` yalnız `aralik24` yazar, kurulum tek ve `price` ile · `day24High/Low` ← `/market/tickers` `high24h/low24h`) = 587.
# 2026-11-14 · orkestra 9624ef27 birleştirme: 587 + X259 x259_24saat_guard = 588.
# 2026-11-15 · iOS sk-x260-dil (orkestra 9624ef27, X260 · TF 2017 öncesi): 588 + x260_bildirim_konu_etiketi_guard (bildirim satırı sunucunun ham konu kodunu `SYSTEM`/`TRADE` basmaz — `NotificationType.satirEtiketi` Ayarlar › Bildirimler konu anahtarlarıyla, uygulama dilinde büyük harf: EN TRADE aynen, TR İŞLEM; mutasyon 7/7) = 589.
# 2026-11-15 · iOS sk-x260-dil (orkestra b194c933, X260-B · TF 2017 öncesi): 589 + x260b_kabuk_soz_guard (çekmece başlığı dünya adını pil adıyla tekrarlamaz — M0 «FUN»; TR bölüm «MAĞAZA» aynı roldeki «Mağaza» dayanağıyla; kapalı-durum cümlesi onaylı etiketin sözlerini taşır, «henüz»/«yet» yok; Server sk-x260-soz aynası; mutasyon 12/12) = 590.
# 2026-11-14 · iOS sk-x258-alt-bosluk (orkestra 9624ef27, X251 · TF 2017 öncesi): 586 + x251_sinyal_yok_guard («sinyal yok» hata değildir — sunucunun `/intel/current` 404'ü `SignalViewModel.signalYok` üçüncü hâli, hata kutusu yerine mevcut söz «No signals yet» / «Henüz sinyal yok», kırmızı ikon / BİLİNMİYOR / RE-READ yok; ağ yok / 5xx eski hata kutusunda; veri yokken MTPI · LTPI · makro hüküm «—», trend dolgusu çizilmez — 0 / «Nötr» uydurulmaz; mutasyon 26/26) = 587.
# 2026-11-14 · iOS sk-x258-alt-bosluk (orkestra 9624ef27, X258 · TF 2017 öncesi): 587 + x258_alt_bosluk_guard (sayfa sonu kapsülün üstünde — kapsülün payı yığının inset'inden içeriğe ulaşmıyordu; `SKAltPay` dünya kökü + itilen ekran içeriğinde `ortuPayi` kadar görünmez pay, başka takılma yok; `AltSeritAcikligi.pay` SK'de 0 / Classic 96, hiçbir alt pay `ortuPayi` eklemez (çift pay yok); saat şeridi malzemesiz gradyan, saat bandını zeminle örter (`dolu` 0,8), alt kenarda erir; mutasyon 18/18) = 588.
# 2026-11-15 · orkestra b194c933 birleştirme: 590 + x251_sinyal_yok_guard + x258_alt_bosluk_guard = 592.
# 2026-11-14 · iOS sk-x256-pro-perf (orkestra 9624ef27, X256 · TF 2017 öncesi; 11-15 kademe + tembel yığın yasaları eklendi, sayı aynı): 588 + x256_pro_perf_guard (Pro tik ışıltısı sabit gölge + opaklık `SKTikIsiltisi`, renkli flash gölgesi 0 · yuvarlanan rakam kendi katmanında `skKendiKatmani` 3·2·1 · Pro ağacı kademeli `kademe` 0→4, atlama `SKBosta` (gerçek uyku), `zeminHazir`/`altHazir`/`proGrafikHazir` · fiyat kartı + aksiyonlar `LazyVStack` dışında · `CoinIconView` arka planda çözer · ölçüm iskelesi `-sk_x256_sekme` repoda yok) = 589.
# 2026-11-15 · orkestra b194c933 birleştirme: 592 + x256_pro_perf_guard = 593.
# 2026-11-15 · iOS sk-x269-grafik-olcek (orkestra b194c933, X269 · TF 2017 öncesi): 592 + x269_pozisyon_olcek_guard (açık pozisyon çizgileri — ENTRY · LIQ · TP · SL · TRAIL; Terminal · Arena Düello / Royale · LSA — otomatik ölçeğe girmez, prototip `PriceChart.tsx` / LWC ölçeği yalnız mumlar; 1,0× LIQ mumları düz çizgiye ezmez; aralık dışı çizgi gizli, aralık içindeki çizilir; Train ve form önizlemesi 544-b kapsamında; eksen gizleme oranı ölçeğe giren merkezde, ekran dışı LIQ eksen sayılarını gizlemez; mutasyon 19/19) = 593.
# 2026-11-15 · orkestra b194c933 birleştirme: 593 + x269_pozisyon_olcek_guard = 594.
# 2026-11-15 · iOS sk-x261-gorunum (orkestra 9624ef27, X261 · TF 2017 öncesi elle deneme): 588 + x261_gorunum_guard (kapalı terminalde % çipleri ve dört girdi LONG/SHORT ile kapanır · başarım töreni tek opak panelde · ders kartında BİTTİ çerçeveli rozet · Train ücret tutarı değer sütununda, etikette oran (12 yer, pilot P01-T024) · «—» anlamsal renk taşımaz · lisans sayfası temanın ailesiyle, AYNEN bloklar eş aralıklı · kilit koşulu sarılır (5 yer) · sayaç rozeti 9+ / 99+; mutasyon 26/26) = 589.
# 2026-11-15 · orkestra b194c933 birleştirme: 594 + x261 nöbeti = 595.
# 2026-11-15 · iOS sk-x262-terminal-akis (orkestra b194c933, X262 · TF 2017 öncesi pozisyon akışı · KARAR 160 c d e + Onay 284): 589 + x262_terminal_akis_guard (kotasyon son basılan taraftan + SEÇİLİ vurgu · boş teminat bantta «Enter a margin first / Önce teminat gir» · karnede başa baş ham fiyat ekseninde, SHORT eksi · «Ücretler» sıfırda işaretsiz · tahta satırı taraf oku/rengi + giriş · yaş · PnL% · kopya tarafı forma; mutasyon 16/16; (c) yüzde sk_pnl_renk_guard R4, mutasyon 14/14) = 590.
# 2026-11-15 · orkestra b194c933 birleştirme: 595 + x262_terminal_akis_guard = 596.
# 2026-11-15 · iOS sk-x258-alt-bosluk (orkestra b194c933, X265 · TF 2017 öncesi): 588 + x265_yapiskan_cubuk_guard (yapışkan LFA kartlı itilen sayfada çubuk içerikte — `Screen.skCubukIcerikte` tablosu Streak · LFAGame · LFA Laser · Tutorials · LeaderBoard(LFA); `SKItilenKabuk(cubukIcerikte:)` saat şeridini bindirir, çubuk inset'i yalnız içerikte değilken, içerik tek kez; `LFAYapiskanIcerik` kartı `LazyVStack` sabitlenen başlığı, çubuk bölümden önce; LeaderBoard çubuğu sabit; çıplak kart kalıntısı yok; kök ray çipi de aynı tablodan (`SKRayKoku.cubukIcerikte`, `skEtkinCip` kökte yazılır, itilende nil); ray seçili çipi görünür doğar (`ScrollViewReader` + `scrollTo(anchor: nil)`); mutasyon 27/27) = 589.
# 2026-11-15 · orkestra b194c933 birleştirme: 596 + x265 nöbeti = 597.
# 2026-11-15 · iOS sk-x272-etiket-tahta (orkestra b194c933, X272 · TF 2017 ara doğrulama Q8): 597 + x272_etiket_acilis_guard (grafik açılışında canlı tik uygulanana dek son değer etiketi SOLUK — KARAR 97, X267 emsali; Pro `CryptoView` + coin ayrıntısı `CoinDetailView` `MarketViewModel.canliTikUygulandi` (yükleme düşürür, ilk tik kaldırır) · SK Terminal / Arena / LSA `SKFiyatGrafigi` ve Train `SKTrainGrafigi` ilk yüklemede + görünür olunca düşürür, tik kaldırır · saf `sonDegerSoluk` swiftc 32 vaka · her `TradingChart(` çağrısı `sonDegerSolukHex:` verir · yeni zamanlayıcı yok; mutasyon 28/28) = 598.
# 2026-11-15 · iOS sk-x279-acilis-alinti (orkestra b194c933, X279 · TF 2017 öncesi, hüküm `TF-2017-kanit/hukum-x279-acilis-alinti.md`): 598 + x279_acilis_alinti_guard (uyanış töreni kapıda yalnız açılış hedefi Item Terminal iken — `if !uyanisAcik, hedefItemTerminal { uyanisiKapidaBaslat() }`, tek çağrı; `hedefItemTerminal = classicTerminalIstegi || Self.yolArgumaniItemTerminal` sıfırlamadan önce, argüman yalnız DEBUG; öteki açılışlarda tören Item Terminal'e ilk girişte `AwakeningHost` (açılış başına bir kez, `AwakeningGate`); tören süresi · metni · atlama düğmesi · «harfler geçen süreden» aynen; `SKYol.itemTerminal` → `.newTerminal`; kabuk kökü geçişte `UIView.performWithoutAnimation` ile — yalnız cross-dissolve, köşeden büyüme yok; mutasyon 17/17) = 599.
# 2026-11-15 · iOS sk-x280-train (orkestra b194c933, X281 · TF 2017 öncesi): 598 + x281_acilan_tur_guard («NEXT ROUND / PLAY ROUND» basışının cevabı — açılan tur — şeride `GET /sefer`ten önce yazılır, bütün oyuncu-açar kalıplar `turAc`tan; bitmiş tur yazılmaz, kazanç/kayıp sesi okumadan; X162 sırası; kopya alan alan; ölçüm izi yok; mutasyon 15/15) = 599.
# 2026-11-15 · iOS sk-x280-train (orkestra b194c933, X283 · Onay 285 NOT-7): 599 + x283_ders_basligi_guard (ders kartı + oynatıcı başlık kartında tür rozeti başlık satırında değil, vaatin altında kendi satırında — M0 `train-lessons` + Train kökü emsali; EN başlıklar 375 pt'de %79–98'e küçülüyordu; ölçer `SKDersKartiOlcumu` kartla aynı kurucu, yalnız DEBUG; mutasyon 7/7) = 600.
# 2026-11-15 · orkestra b194c933 birleştirme: 599 + x281_acilan_tur_guard + x283_ders_basligi_guard = 601.
# 2026-11-15 · iOS sk-x276-yazi-tipi (orkestra b194c933, X276 · TF 2017 öncesi): 598 + x276_yazi_rolu_guard (Signal ekranı + bileşenleri + Signal'den açılan sayfa ve iki sohbet yazıyı rolden alır — `.font(.inter` / glifsiz `.font(.system` yok; SEND = SK·AI'nin `SKAksiyonTusu` birincil · rdlVeri · 44 tuşu; boş hâl başlığı/sebebi, Streak History, Trend Probability, boş geçmiş kapısı, sohbet alanı rol çivileri; Onay 285 baytları `tools/i18n/x276_onayli.txt` sha256[:12] ile birebir — «sinyal yok» sebebi, Activity boş pozisyon sebebi, «Barbell Strategy» çevrilmez ad; Current Market ekseni gövde rolünde tek satır; mutasyon 25/25) = 599.
# 2026-11-15 · orkestra b194c933 birleştirme: 601 + x276_yazi_rolu_guard = 602.
# 2026-11-15 · iOS sk-x277-ayarlar-perf (X277 · TF 2017 öncesi): 598 + x277_ayarlar_perf_guard (Ayarlar sayfasının ilk açılışı tek turda kurulmaz — ölçüm 224 / 233 ms sakin yük, 250 / 251 ms Instruments Microhang; `Settings` içeriği kademeli `kademe` 0→2, atlama `SKBosta` (gerçek uyku): 0 zemin + başlık · 1 görünen kartlar (rozet · kullanıcı · Mode · Look · General) · 2 kıvrımın altı (3 Toggle · Visuals · Account · Legal · About · sürüm); eksiltme yok: 8 başlık · 7 kart · 10 satır · 3 anahtar; ölçüm iskelesi repoda yok; mutasyon 21/21) = 599.
# 2026-11-15 · orkestra b194c933 birleştirme: 602 + x277_ayarlar_perf_guard = 603.
# 2026-11-15 · iOS sk-x286-terminal-form (orkestra b194c933, X286 · TF 2017 öncesi pozisyon akışı 2 · KARAR 161): 598 + x286_terminal_form_guard (emir formunun ret bandı kaynağını bilir — kotasyon tazelemesi yalnız kendi bandını siler, açılış reddi yeni basışa / girdiye dek kalır, B108) = 599.
# 2026-11-15 · orkestra b194c933 birleştirme: 603 + x286_terminal_form_guard = 604.
# 2026-11-15 · iOS sk-x292-kok-gecis (orkestra b194c933, X292 · TF 2017 öncesi): 599 + x292_kok_gecis_guard (kök değişimi yalnız cross-dissolve: her `UIView.transition` animasyon bloğunda `rootViewController =` yalnız `UIView.performWithoutAnimation` içinde — giriş akışı · zorla güncelleme · çevrimdışı perde · geri yükleme · ana akış, köşeden büyüme yok; mutasyon 10/10) = 600.
# 2026-11-15 · iOS sk-x292-kok-gecis (orkestra b194c933, X293 · TF 2017 öncesi): 600 + x293_toren_pencere_guard (SK kabuğunda Item Terminal'e ilk girişteki uyanış töreni yığının ÜSTÜNDE: `AwakeningHost.onAppear` bayraktan sonra `if SKKabukSecimi.ortak.mod == .sk, AwakeningPenceresi.ac() { return }` — ayrı pencere `windowLevel = .normal + 1`, kapı penceresiyle aynı; alt kapsül tören sırasında örtülür; Classic'te bindirme aynen; x279 T yasası bu satırı kabul eder; mutasyon 11/11) = 601.
# 2026-11-15 · orkestra b194c933 birleştirme: 604 + x292_kok_gecis_guard + x293_toren_pencere_guard = 606.
# 2026-11-15 · iOS sk-x287-grafik-rozet (orkestra b194c933, X287 · TF 2017 öncesi): 604 + x287_grafik_bosluk_guard (B102: grafik ekran dışında / arkada / soket kopukken tik uygulanmaz; beslemenin kesintisiz başladığı andan (`etkinlesme`: görünür + önde · soket bağlanışı) ÖNCE başlamış dilimde tikle açılan mumun açılışı ilk görülen tiktir → dilimin başı + aralık/2 + 1 sn'de TEK düzeltme okuması (`klines` önbelleği TTL = aralık/2), yanıt mumu taşıyınca düşer; SK Terminal `.mum` + Train aynı saf kural `SKTrainGrafikSunum.boslukDuzeltmesi`, swiftc 15 vaka B102 senaryosuyla; X267 kilidi + X272 bayrağı korunur; yeni zamanlayıcı / döngü yok; mutasyon 25/25) = 605.
# 2026-11-15 · iOS sk-x287-grafik-rozet (orkestra b194c933, X287 · KARAR 161 f · B113): 605 + x287_tek_canli_fiyat_guard (Train'de tek canlı fiyat: tur yokken kalıp başlığının büyük fiyatı grafiğin son değer etiketiyle AYNI tik — `SKTrainGrafigi` etiketin canlı değerini (son mum kapanışı · X272 bayrağı · OFFLINE · perp yok) `SKTrainGrafikEtiketi`ne yazar, ekrandan çıkınca düşürür; başlık yaprağı `SKTrainEtiketOkuyucu` P01 + P12 `p01CanliFiyat` · P17 `fiyatSatiri`; canlı tik yokken sunucunun değeri; GİRİŞ çizgisi + önizleme 5 sn + P17 çizim çizgisi sunucunun; rol taraması: Kalip/*'te önizlemenin canlı fiyatı doğrudan metne akmaz; swiftc 42 vaka; mutasyon 19/19) = 606.
# 2026-11-15 · iOS sk-x287-grafik-rozet (orkestra b194c933, X287 · TF 2017 B108 karesi): 606 + x287_onizleme_olcek_guard (emir formunda sunucunun reddedeceği kâr al / zarar durdur önizlemesi — `tetikSorunu`: TP long'da fiyatın üstü, short'ta altı, SL tersi, ≤ 0 — 544-b ölçeğine girmez, yine çizilir (prototip `createPriceLine`); karar `SKFiyatGrafigi` son mum kapanışıyla, `SKFiyatCizgisi.gecerliTaraf` yalnız form TP/SL'de; pozisyon çizgileri X269, Train kuralsız; swiftc 168 vaka; mutasyon 15/15) = 607.
# 2026-11-15 · iOS sk-x287-grafik-rozet (orkestra b194c933, X287 · KARAR 161 c · X253): 607 + x287_serit_rozeti_guard (PİYASALAR rozeti şeridin bütününü anlatır — web `MarketList.tsx:45-53`: çevrimdışı coin varsa «N ÇEVRİMDIŞI» (`sk.rozet.cevrimdisiSayisi`, Server kataloğu aynası X286, web `feed.offlineCount` baytı), dördü canlı ya da sessizse CANLI, değilse BAĞLANIYOR; her coinin hâli kartlarla aynı `SKTerminalBesleme.durum` girdilerinden; çip soluk fiyat + yaş ve grafik başlığı rozeti aynen; swiftc 257 vaka; mutasyon 21/21) = 608.
# 2026-11-15 · orkestra b194c933 birleştirme: 606 + x287_grafik_bosluk + x287_tek_canli_fiyat + x287_onizleme_olcek + x287_serit_rozeti = 610.
# 2026-11-15 · iOS sk-x289-kabuk (orkestra b194c933, X289 · TF 2017 öncesi · KARAR 161 g h): 598 + x289_kabuk_guard (Z zil rozeti M0'ın 24'lük glif kutusunda, 2 pt dışarı — 44'lük dokunma kutusuna bağlı −5 kaydırma çubuğun 3 pt dışına taşıyordu (B63); 44 hedef + ayak izi + X261 «99+» aynen; çubukta 44 kutuya bağlı köşe rozeti yok · C çipten itilen ekran ray çipini taşır, KARAR 161 g (B58) — `Screen.skItilenCipi` tek tablo: ders → LESSONS, yollar → PATHS / ustalık çıpasıyla MASTERCLASS, Arena düello / royale → PVP, başkası nil (çekmeceden itilen çipsiz), adlar rayın gerçek çipleri, çipe basış aynen; x265 C2/C6 + sk_chrome Y3 karara göre · K alt kapsülün camı her iOS sürümünde SK camı, KARAR 161 h (B32) — `ultraThinMaterial` + `rdlCam` + `rdlCizgi` 1 pt, `glassEffect` / iOS 26 dalı yok, yeni renk yok, ×0,84 küçülme aynen · I PATHS ilerleme izi girdi zemini (B29) — `SKTrainKoku` + `SKYolCubugu` `rdlGirdi` (M0 `bg-panel-2` = `--in`), 3 pt / amber dolgu aynen, SK'de çizgi renkli ilerleme izi yok (pilot kaynaklı P09 / P12 ders çubukları hariç, gerekçeli) · E MTPI / LTPI 2 haneli endeks (B43) — `Probabilities.endeksMetni` + `ApplySignalSheet` `SKSayi.sayi(_, hane: 2, dil:)` (Server ölçeği ±1, RN toFixed 2), veri yokken «—» aynen · B Barbell bildirimi uygulama dilinde (X284 · Onay 286 1a 1b) — `signal.barbell.toast.on/.off` EN + TR kesin bayt (sha), `handleBarbellToggled` + `barbellGeldi` `AppLocale.t`, İngilizce sabit yok, `tools/i18n/x289_onayli.txt` · A Master başarım sözü koşula hizalı (Onay 286 3a 3b) — `ach.collector_master_1/3.desc` EN + TR kesin bayt, koşul `masterCount >= 1 / 3` aynen; mutasyon 55/55) = 599.
# 2026-11-15 · orkestra b194c933 birleştirme: 610 + x289_kabuk_guard = 611.
# 2026-11-15 · iOS sk-x300-kabuk-train (orkestra 6fcba1c4, X300 · TF 2017 son doğrulama): 611 + x300_kabuk_train_guard (Z zil ile çekmece aynı sayı, 9'dan büyükse «9+» (B62) — okunmamış bildirim rozetleri tek biçimleyici + tek tavan `RozetSayisi.bildirimTavani` (zil · çekmece işareti · Classic avatar · profil satırı); sayı açılışta okunur; köprü `unreadNotificationCount.didSet`te tek yerden; `PulseMark(count: min(` yok · L lisans etiketi (`.s`/`.t`) bölünmez, «Apache-2.0» tirede kırılmaz (B35 kalanı), üreteç + sayfa aynı kural · P Train P07 tur açılışı ilk önizleme cevabına dek BAĞLANIYOR (`sk.rozet.baglaniyor`, sütun + kilit sebebi), `SKTerminalTazelik.baglanmaMs` dolar ya da istek atılamazsa ÇEVRİMDIŞI, saf kural swiftc 6 vaka; mutasyon 25/25) = 612.
# 2026-11-15 · iOS sk-x304-pro-signal (orkestra 6fcba1c4, X306 · TF 2017 son doğrulama): 611 + x306_24saat_degisim_guard (Pro başlığında 24 sa değişim canlı fiyatla aynı anda değişir — referans aynı `/market/tickers` kaydından `currentPrice − priceChange24h` (CoinGecko tanımı), değişim = canlı − referans, yüzde = değişim / referans; referans ya da canlı yoksa ticker sayıları aynen; iki canlı fiyat yazarı + ticker `degisimiCanliyaBagla()` çağırır, sembol değişince referans sıfır; saf `SK24SaatDegisim` swiftc 11 vaka; referans `MarketTicker.gun24Referans`ta, `loadTickerStats` CoinGecko fiyatına dokunmaz (x157 · x227 aynen); mutasyon 17/17) = 612.
# 2026-11-15 · iOS sk-x304-pro-signal (orkestra 6fcba1c4, X305 · TF 2017 son doğrulama): 612 + x305_aralik_hedef_guard (grafik aralık çipinin dokunma alanı çizilen çipin tamamı — `TimeButtons` seçili olmayan çipin zemini `.clear`, dokunma alanı yalnız yazıydı (EN «All» 11,7 × 12,3 pt; yazının 4 pt solundaki dokunuş All · 1m · Tümü'de ıskaladı); `.contentShape(RoundedRectangle(cornerRadius: normalize(6)))` kenar boşluğu + zeminden sonra · aynı rol `IntervalsSheet` çipinin içi `.contentShape(… normalize(8))` · başka aralık çipi çizen dosya yok; mutasyon 8/8) = 613.
# 2026-11-16 · orkestra 6fcba1c4 birleştirme: 612 + x306_24saat_degisim_guard + x305_aralik_hedef_guard = 614.
# 2026-11-15 · iOS sk-x308-classic-rozet (orkestra 6fcba1c4, X308 · TF 2017 son doğrulama tur 2): 611 + x308_classic_rozet_guard (mod rozeti ham `classic`i var olan `sk.kabuk.classic` «CLASSIC» sözüyle basar, başka tanınmayan ham değer «—» (KARAR 149); `SKModRozeti.ad(_ ham:)` tek girdili, varsayılan moda düşüş yok — Pro Classic işlemi İŞLEM KAYDI'nda «FUN» görünüyordu; işlem kaydı + açık pozisyon kartı aynı fonksiyon; `SKMod` yalnız fun · ranked; mutasyon 10/10) = 612.
# 2026-11-15 · iOS sk-x308-classic-rozet (orkestra 6fcba1c4, X314 · TF 2017 son doğrulama tur 2): 612 + x314_cihaz_kaydi_guard (cihaz kaydı yarışı — kök göründüğünde APNs token yoksa FCM token gelmez, kayıt düşüyordu ve `didReceiveRegistrationToken` boştu; artık token gelince `fcmTokenGeldi` → saf `CihazKaydiKapisi` (oturum · izin `requestPermissionAndRegister` kümesi, izin istenmez · aynı hesap + token + dil yazıldıysa ikinci istek yok) → mevcut `registerCurrentDevice`; açılışta token gelişi ile kök görünüşü yarışırsa `registerCurrentDevice` aynı anahtarı ikinci kez göndermez (`istekGerekli`); anahtar yalnız başarıda, çıkışta sıfır; yeni uç yok; swiftc 14 vektör; mutasyon 15/15) = 613.
# 2026-11-16 · orkestra 6fcba1c4 birleştirme: 614 + x308_classic_rozet_guard + x314_cihaz_kaydi_guard = 616.
# 2026-11-15 · iOS sk-x310-piyasa-profil (orkestra 6fcba1c4, X310 · TF 2017 tur 2 G25 G23 G24 G14): 611 + x310_piyasa_profil_guard (P1 Piyasa grafiğinde tek mum çekici `MarketChartSection` — `PriceLineChart` `marketVM.start` çağırmaz; ikisi birden çekince sonsuz döngü, saniyede ~20 `/market/chart` + 429, bitmeyen çark · P2 Piyasa beyan şeridi kaydırmanın dışında (GEREK-0159) ve zeminli `rdlDerinlik` — zeminsiz şerit sekmeler ve Kapat düğmeleriyle üst üste biniyordu · P3 `ScoreHeading` üstte de 8 pay, hap ve GOLD / $ kutusu başlık çizgisine yapışmaz (Profil · Piyasa · HighwayStores · MineRift) · P4 Hesap'ta İsim Rengi · Arkadaşını çağır · Yasal Uyarı · Çıkış yap aynı kart kalıbı (iç 12, `rdlGirdi`, dış 16) · P5 mağaza segmentinde tek işaret hap, alt çizgi yok (emsal `DoctrineSegmentedControl`), tek atış bloom korunur ve hapın ışığıdır (`tabBloom` gölgesi, iki tetik, `RDLMotion.arrive`, `repeatForever` yok); mutasyon 26/26) = 612.
# 2026-11-16 · orkestra 6fcba1c4 birleştirme: 616 + x310_piyasa_profil_guard = 617.
# 2026-11-15 · iOS sk-x311-classic-kucukler (orkestra 6fcba1c4, X311 · TF 2017 gezdirme turu 2 · Ajan C2): 611 + x311_classic_kucukler_guard (G19 yapışık LFA kartı zeminli — `LFAYapiskanIcerik` başlığı yapışıkken Pro şeridinin `DoctrineBarTint` zeminini alır, dinlenmede almaz; yapışıklık ölçümle `icerikUst < kartAlt - 1`, ölçüler gözlenmeyen kutuda, `@State` yalnız durum değişince; x265 C4 başlık değiştiricilerine izin verir · G16 eşya açıklaması kesilmez — `InventoryPageItem` + `OpenMerchant` `lineLimit` yok, dikeyde serbest · G22 kilitli modül kartı tek rol — `GamesHubView.forgingCard` = `SKBtcFallHubKarti.dovuluyor`: glif `.callout`, ad `.satir`, alt satır `.bilgi`, sabit punto yok · G26 kalite ön ayarı adları EN + TR tek kasa, ALL-CAPS yok · G28 başarım sayacı envanter + cüzdan okunmadan «—» (ilerleme şart değil: hatada sessiz), tüketilen her girdi `girdiImzasi` ile yeniden hesaplatır, ekran + Profil özeti okunmamış envanter / cüzdanı ister; mutasyon 47/47) = 612.
# 2026-11-16 · orkestra 6fcba1c4 birleştirme: 617 + x311_classic_kucukler_guard = 618.
# 2026-11-15 · iOS sk-x313-kabuk-train-2 (orkestra 6fcba1c4, X313 · TF 2017 gezdirme turu 2): 611 + x313_kabuk_train_guard (U Train ücret tutarı değer sütununda — iki satıra bölünmüş çağrı da taranır, TP/SL kurulum formu ×2 + P12 dolum, G27) = 612.
# 2026-11-16 · orkestra 6fcba1c4 birleştirme: 618 + x313_kabuk_train_guard = 619.
# 2026-11-16 · iOS sk-x319-kabuk-sekme (orkestra 6fcba1c4, X320 · TF 2017 son doğrulama Y3 · Ajan N): 619 + x320_cip_kayma_guard (dünya içinde çip değişince o dünyanın üst çubuk kayması 0 ve kapsül tam boy — kaydırılmış sayfadan kaymayan EVENTS / MASTERCLASS sayfasına geçince çubuk + ray + şerit hiç gelmiyordu) = 620.
# 2026-11-16 · iOS sk-x321-train-basarim (orkestra 4fd91f86, X321 Ajan T · TF 2017 son doğrulama Y5): 620 + x321_train_basarim_guard (Train kökleri BAĞLANIYOR'da asılı kalmaz — Patikalar çekmeceden ilk girişte ≥ 5 sn BAĞLANIYOR, o girişte `GET /sk/train/yollar` günlükte yok (`/sk/path` 404 Patikalar'ın ucu değil); kök hâli `.soruluyor`dan yalnız cevapla çıkıyordu, `istemde` (X133) görünüm ekranda kalırsa sonsuza dek BAĞLANIYOR; `SKTrainBaglanmaSiniri` X302 emsali: `SKTerminalTazelik.baglanmaMs` dolar ve hâl hâlâ `.soruluyor`sa OFFLINE, cevap hâli yazınca iptal, iptal edilen görevde sürer; beş Train kökü (kök · LESSONS · oynatıcı · PATHS/PROGRESS `SKTrainVeri` · iskelet yoklaması) rol taramalı; swiftc 4 vaka · D X296 kökün «DEVAM»ı LESSONS listesini o derse kaydırır (tek atış `SKDersListesi.devamDersi`, yalnız HEPSİ cevabında, ders listedeyse `scrollTo` üst; sıra sunucunun, yeni söz / kart yok) · K KARAR 164 (c) Ajan T2: kilitli yolda yol çubuğu gerçek sayıyla kalır, dolgu satırın kilit rengine `rdlSoluk` iner (PATHS satırı `SKYolCubugu` + Train kökü PATHS kartı rol taramalı; kilit yalnız sunucunun `kilitli` alanı; sayı + koşul cümlesi durur); mutasyon 26/26) = 621.
# 2026-11-16 · iOS sk-x321-train-basarim (orkestra 4fd91f86, X309 iOS dilimi · KARAR 166 · Ajan T2): 621 + x309_zil_dili_guard (dil değişince sunucu-dilli önbellek kökten ÖNCE düşer — zil listesi `UserRepository`de 10 dk önbellekli, tekil depo dil değişiminden sağ çıkıyordu; R1 `.languageChanged` → `reloadApp` User · Games · Signal · StoreItems düşürücüleri `startAppCoordinator`la aynı blokta ve önce, `Service/Repository/` 14 depo sınıflı (yeni depo sınıflanmadan 🔴), kuyruklar seri · R2 `Accept-Language` tek yerden `AppLocale.pushLocale()` = `app_language` · R3 zil `title / body` çevrilmeden basılır; mutasyon 17/17) = 622.
# 2026-11-16 · iOS sk-x321-kabuk (orkestra 4fd91f86, X321 · TF 2017 son doğrulama Y4 · Ajan K): 620 + x321_ray_mod_guard (rayın mod anahtarı — pil + ⓘ + ayraç — kaydırma kabının dışında sabit, her sayfada tam; seçili çipin payı kabın `contentMargins`i: en az kaydırma çipi kenardan 12 pt içeride tutar; sk_ray_37 Y2 iki satır çerçevesi, x97/x265/sk_ray_37 mutasyon çapaları yeni girintiye) = 621.
# 2026-11-16 · iOS sk-x321-kabuk (orkestra 4fd91f86, X321 · TF 2017 son doğrulama G19 kalanı · Ajan K): 621 + x321_yapiskan_bant_guard (yapışık LFA kartının `DoctrineBarTint` zemini kartın alt kenarından ekranın tepesine uzar — saat şeridinin saydam alt %20'sinden kayan içerik görünmez; Streak · LFA Teçhizatı · LFA Laser · Tutorials tek kalıp, yeni @State yok; x311 G19 yeni zemin biçimini kabul eder) = 622.
# 2026-11-16 · orkestra 4fd91f86 birleştirme: 622 + x321_ray_mod_guard + x321_yapiskan_bant_guard = 624.
# 2026-11-16 · iOS sk-k162-kapanis-dolum (orkestra 4fd91f86, KARAR 162 · Ajan C): 620 + k162_kapanis_dolum_guard (D `Position.exitPrice` ekleme alanı toleranslı çözülür — metin / sayı → dolum, eksik / null / bozuk / ≤ 0 → nil, satır düşmez; `kapanisFiyati` = dolum, yoksa `closePrice`; swiftc 12 vaka · K kapanış rolü dolum basar — Classic geçmiş kartı «Entry / Close» + «Filled at» + ENGRAVE (`TradesList` → `position.kapanisFiyati`), Proving «closed at» + Reckoning gerçekleşen kapanış (`ProvingDususKopru` → `p.kapanisFiyati`, swiftc 5 köprü vakası), rol haritası: her `<alıcı>.closePrice` okuması sınıflı, yenisi 🔴 · R RecordHall «THE TICK THAT CLOSED IT» mark'ta kalır (karar d: `fiyat(p.closePrice)` → `dosya.closePrice`, RecordHall*'da dolum okuması yok, tek satır, söz EN + TR aynen) · S `/active-intel` sözleşmesi: Server `INTERNAL_FIELDS` `closePrice` + `exitPrice` silmez, `result.exitPrice` yoksa «BEKLİYOR» (yeşil, istemci `closePrice` basar), varsa «BAĞLI»; mutasyon 23/23) = 621.
# 2026-11-16 · orkestra 4fd91f86 birleştirme: 624 + k162_kapanis_dolum_guard = 625.
# 2026-11-16 · iOS sk-onay-287-288-soz (Onay 288 iOS söz dilimi · Ajan D): 620 + onay288_soz_guard (okurun kesin baytları sha256[:12] ile çivili — G10 lfa.mantra.line1/2 · footing.mantra.wrote TR · dört mühür satır başı `/* [K] */` · koç havuzu `i18n:[K]` · G17 orders.threeOrders · G22 Oyunlar kartı BTC FALL, açık hâlde ad bir kez) = 621.
# 2026-11-16 · iOS sk-onay-287-288-soz (Onay 287 iOS söz dilimi · Ajan D): 621 + onay287_soz_guard (okurun kesin baytları sha256[:12] ile çivili ve çizim yeri tabloyu okuyor — X298 Signal Gün · Adet · UYGULANAN · Çıkış · Sıralama · G11 Yuva %lld + OYNA NE YÜKLÜYOR · G13 Mağaza · G15 Tümü + künye · G4 Streak Geçmişi bölüm rolü) = 622.
# 2026-11-16 · iOS sk-onay-287-288-soz (Onay 289 + X294 iOS · Ajan D): 622 + onay289_soz_guard (Caravan cümlesi · Mağaza alımı · Barbell kısmi kapanış bildirimi ekranda 4/4 sha · X294 `stillOpen` / `closedCount` isteğe bağlı, bildirim cevaptan, swiftc çözümleme sınavı alansız / boş / dolu JSON) = 623.
# 2026-11-16 · orkestra 4fd91f86 birleştirme: 625 + onay288_soz_guard + onay287_soz_guard + onay289_soz_guard = 628.
# 2026-11-16 · iOS sk-x321-pro-piyasa (orkestra 4fd91f86, X321 · TF 2017 son doğrulama Y2 · Ajan P): 620 + x321_piyasa_serit_guard (Piyasa grafiği açılışta kaydırma penceresine sığar — X310'un opak beyan şeridi saat etiketlerinin alt yarısını örtüyordu) = 621.
# 2026-11-16 · iOS sk-x321-pro-piyasa (X321 · Y7 · Ajan P): 621 + x321_emir_yonu_guard (Pro emir sayfası basılan tuşun yönüyle doğar — açılıştan sonraki ilk REINFORCE «Short» açıyordu, yön gövdede izlenmiyordu) = 622.
# 2026-11-16 · iOS sk-x321-pro-piyasa (X321 · Y1 · Ajan P): 622 + x321_grafik_istek_guard (grafik yalnız son seçimin yanıtını uygular — 1GÜN'den hemen Tümü'ye geçince geç gelen 1D yanıtı Tümü'nün mumlarını eziyordu) = 623.
# 2026-11-16 · iOS sk-x321-pro-piyasa (X321 · K yan bulgusu · Ajan P2): 623 + x321_pro_serit_bant_guard (Pro sekme şeridi saat bandının altına yapışınca üstünden kayan liste görünmez — şeridin zemini yalnız kendi çerçevesindeydi, bandın saydam alt %20'sinde «Boyut» görünüyordu; K'nın G19 kalıbı: yapışıkken zemin ekran tepesine uzar, durum yalnız değişince yazılır; mutasyon 10/10. K163 (a)+(b) x305 · (c)+(d) x306 mevcut nöbetlerde genişledi, sayı değişmez) = 624.
# 2026-11-16 · orkestra 4fd91f86 birleştirme: 628 + x321_piyasa_serit_guard + x321_emir_yonu_guard + x321_grafik_istek_guard + x321_pro_serit_bant_guard = 632.
# 2026-11-16 · iOS sk-kucukler-2017 (orkestra 4fd91f86, TF 2017 öncesi küçükler · Ajan U): 628 + x328_dil_satiri_guard (Ayarlar › Language satırı BÜTÜNÜYLE dokunulur — bayrak ve ad ölüydü, yalnız sağdaki daire alıyordu; `ChooseLanguageItem` satırın tamamı tek `Button { sec() } label: { satir }` (`satir` = bayrak · ad · açıklama · işaret · ayraç + `.contentShape(Rectangle())`, `ScaleButtonStyle` merdiveni, VoiceOver seçili hâli), daire artık yalnız işaret, tek eylem `sec()` (ses + `action()`), görünüm ve söz aynı · R seçim işareti (checkGreen ↔ Circle) uygulamada 1 yer, etiketi yalnız işaret olan Button 🔴; mutasyon 11/11) = 629.
# 2026-11-16 · orkestra 4fd91f86 birleştirme: 632 + x328_dil_satiri_guard = 633.
# 2026-11-16 · iOS sk-x331-dersler-cekmece (orkestra c0875356, X331 · TF 2017 doğrulama 79c36e7e · Ajan T3): 633 + x331_cekmece_cip_guard (çekmeceden BAŞKA dünyanın dünya içi çipi sekme isteğinden ÖNCE seçilir — daha önce açılmış Train'e (pil DŌJŌ) Fun'dan çekmece › DERSLER: sayfa sekmeyle aynı işlemde eklenince SwiftUI `onAppear` → `onDisappear` gönderiyor, ikinci `onAppear` yok, `.task` iptal kalıyor; `GET /sk/train/dersler` gitmiyor, kart BAĞLANIYOR → sınırda sahte ÇEVRİMDIŞI; `SKKabukDurumu.raydaAc` çipi `bekleyenAcilis`e koymaz, `ac()` eşzamanlı, yalnız itme sekmeyi bekler; rol 51 çekmece satırı tek yoldan; mutasyon 14/14) = 634.
# 2026-11-16 · iOS sk-x333-lfa-acilis (X333 · TF 2017 öncesi · Ajan L): 633 + x333_lfa_acilis_guard (LFA Teçhizatı sayfasının ilk açılışı tek turda kurulmaz — ölçüm Instruments Microhang 3 / 3, 266–317 ms; kök: sayfanın bütün ağacı onu açan dünya / çip değişimiyle aynı turda; `LFAGame` içeriği kademeli `kademe` 0→3, atlama `SKBosta` (gerçek uyku): 0 zemin + başlık · 1 kap + yapışkan kart + hero + alt şerit · 2 FOOTING + STATS · 3 zincir sahnesi + EQUIPMENT + BADGE; STATS nabzı kart kurulunca; eksiltme yok; ölçüm iskelesi repoda yok; mutasyon 26/26) = 634.
# 2026-11-16 · iOS sk-x333-lfa-acilis (X333): x333_lfa_acilis_guard + C yasası (LFA Core ilk açılışı — Microhang 2 / 2, 274–301 ms; `LFAPlayView` 0→1: taban rengi · sahnenin tamamı `sahne`; varış sıralaması, nefesler, ölçüm sahnenin kendi `.onAppear`ında; mutasyon 38/38); sayı aynı 634.
# 2026-11-16 · iOS sk-x333-lfa-acilis (X333): x333_lfa_acilis_guard + S yasası (Streak açılışı — Microhang 1 / 3, 254 ms; `StreakHubView` 0→2: zemin + başlık · başlık + hero + gün sınırı + karolar · düşüş oranı ve altı; doktrin çizgisi başlık kurulunca; mutasyon 51/51); sayı aynı 634.
# 2026-11-16 · iOS sk-x333-lfa-acilis (X333 · denetim tur 5 · Ajan L2): x333_lfa_acilis_guard + Ç yasası (SK üst çubuğu + ray 0. kademede — kaydırma kabı 1. kademedeyken Pro › STREAK ve Train › LFA EQUIPMENT çipine her basışta çubuk + ray + yapışkan kart 1–3 kare (30–84 ms) yok çiziliyordu, adayda 0 kare; `ScrollView` + `LFAYapiskanIcerik` kademe bloklarının dışında, kademelenen yalnız içerik; LFAGame kademe 1 iki blok (içerik + alt şerit); mutasyon 60/60); sayı aynı 634.
# 2026-11-16 · iOS sk-x333-lfa-acilis (X333 · denetim tur 5 · Ajan L2): x333_lfa_acilis_guard + H yasası (hazır sinyali — başlığı elle yazan `StreakHubView` · `LFAPlayView` · `DailyChallengeView` itildiğinde `router.dismissNavLoading()` vermiyordu, yükleme perdesi kurulmuş ekranı 405–491 ms örtüyordu (Piyasa'nın X332 yasası H ile aynı rol); sinyal kök `.onAppear`da, LFA Core'da `body`de (taban karesiyle aynı tur); rol taraması: `router.pageTitle =` yazan her dosya sinyal verir, açık istisna 1 (`ActivityView`, X331'in dosyası); mutasyon 71/71); sayı aynı 634.
# 2026-11-16 · orkestra c0875356 birleştirme: 634 + X333 x333_lfa_acilis_guard = 635.
# 2026-11-16 · iOS sk-x332-piyasa-acilis (orkestra c0875356, X332 · TF 2017 doğrulama 79c36e7e · Ajan M): 633 + x332_piyasa_acilis_guard (Piyasa ekranının ilk açılışı tek turda kurulmaz — ölçüm 4/4 koşuda 315–396 ms Microhang; `Market` içeriği kademeli `kademe` 0→3, atlama `SKBosta` (gerçek uyku): 0 zemin + başlık · 1 skor · 2 kaydırma + beyan + emir kontrolleri · 3 defter + vuruş katmanı + ilk açılışın istekleri; mumlar grafik kademesiyle aynı işlemde devredilir (`MarketViewModel.grafigiDevret`: bölüm önceki ekranın mumlarıyla 67–70 ms'lik grafiği kurup sökmez); `handleOnAppear` hazır sinyali verir (`dismissNavLoading`: perde hazır ekranı örtmez); eksiltme yok (14 parça · 3 kapatma düğmesi · 7 sheet · düşen istek yok); mutasyon 46/46) = 634.
# 2026-11-16 · orkestra c0875356 birleştirme: 635 + X332 x332_piyasa_acilis_guard = 636.
# 2026-11-16 · iOS sk-x335-piyasa-arama (orkestra c0875356, X335 · TF 2017 akış doğrulaması N2 · Ajan N): 633 + x335_piyasa_arama_guard (Piyasa › büyüteç › «New» arama boşken `topCoins`u okur; 276b12c62 ağ zincirini sabit listeye çevirince tek yazıcısı `loadTopCoins()` çağrısız kaldı → liste hep boş, sonsuz «Loading markets…», istek yok · Y gerçek `SymbolSearchViewModel` swiftc 6 vaka · K `.onAppear` yükler, «New» `topCoins` okur · R çağrısız `topCoins` yazıcısı ve sınıflanmamış `symbolSearchVM.` okuyucusu 🔴 · F aynı sayfanın «Favorites» boş hâli: yükleniyor → çark, hata → hatanın yerelleşmiş sözü, ancak sonra «Henüz favori yok!» (yeni söz yok; çark sayfanın tek `yuklemeCarki`si, `tek_yukleme_dili` 80 kalır); mutasyon 12/12) = 634.
# 2026-11-16 · iOS sk-x335-piyasa-arama (orkestra c0875356, X338 · X335 yan bulgusu · Ajan N): 634 + x338_yuzde_bilinmez_guard (arama satırı 24 sa yüzdesini bilinmezken «%0,00» basıyordu, başlık ETH «+%2,29» — depo yüzdesi yalnız yoklamada (Pro / açık pozisyon) okunuyordu ve okunmamış yüzde `?? 0` ile 0 yazılıyordu · T `TickerData.changePercent` `Double?` · Y gerçek `yuzde24` swiftc 5 vaka · S uygulamada `changePercent ?? 0` 0, depo yüzdesi okuyucusu sınıflı · K arama sayfası `PriceTickService.yuzdeleriOku()` ile okutur, bilinmeyen «—» soluk; x306 L çapaları `?? 0`suz) = 635.
# 2026-11-16 · orkestra c0875356 birleştirme: 636 + X335 x335_piyasa_arama_guard + X338 x338_yuzde_bilinmez_guard = 638.
# 2026-11-16 · iOS sk-x336-kapsul-kenar (orkestra c0875356, X336 · TF 2017 öncesi · Ajan K2): 633 + x336_kapsul_hucre_guard (alt kapsülün dokunma hücresi kapsülün dilimidir — `.plain` düğme yalnız çizilen ikon + adda dokunuş alıyordu, hücrenin geri kalanı / üstü / altı ve 4 pt iç pay camda yutuluyordu (küçükken Fun'ın 22 pt solu ölü, RAPOR-AKIS N4); hap arka planından SONRA `.frame(maxHeight: .infinity)` + `.contentShape(Self.hucreSekli(d))`, Fun solda / Pro sağda `normalizeWidth(icPay)` dışa, aralık 0 · görünüm ve ×0,84 küçülme aynen; mutasyon 14/14) = 634.
# 2026-11-16 · orkestra c0875356 birleştirme: 638 + X336 x336_kapsul_hucre_guard = 639.
# 2026-11-16 · iOS sk-x337-gozlemler (orkestra c0875356, X337 · TF 2017 akış doğrulaması · Ajan G): 633 + x337_cuzdan_cent_guard (Cüzdan şeritleri tam cent — bakiye $97,95 iken ReaderSignals $88,16 + CryptoMarket $9,80 = $97,96 ve CryptoMarket emir sayfasındaki tavandan 1 cent fazlaydı; `marketPoolAllocationDecimal` payı tam P1X'e aşağı yuvarlar (sunucunun `getMaxMarketRisk` `.floor()`ı), ReaderSignals tümleyen; kapanış sayfasının «CryptoMarket Bakiyesi» satırı şeritle aynı kaynak `pazarGosterim`; swiftc 144 senaryo + eski gövde dedektörü; mutasyon 9/9) = 634.
# 2026-11-16 · orkestra c0875356 birleştirme: 639 + X337 x337_cuzdan_cent_guard = 640.
# 2026-11-16 · iOS sk-x337-gozlemler (ikinci denetim A-4 · Ajan G): x337_cuzdan_cent_guard genişledi, sayı değişmez — C6 yedek emir tavanı (sunucu `marketAvailableP1x` yollamadığında `marketAvailableBalance` ⌊bakiye × %10⌋ tam P1X, pay hesabının tek yeri `tamP1xPayi`; eski `× 0.1` 9.795 P1X'te çipte $9,80, Cüzdan şeridinde $9,79 basıyordu; sunucu alanı önce, Barbell kapalıyken bakiye) + D2 dedektörü; swiftc 160 senaryo; mutasyon 14/14) = 634.
# 2026-11-16 · orkestra c0875356 birleştirme: 640 (X337 çip eki; yeni nöbet yok).
# 2026-11-16 · iOS sk-x340-sayi-sayac (TF 2017 söz doğrulaması Y2 · Ajan B, X340): 633 + x340_sayi_ayrac_guard (oyuncunun gördüğü gruplu adet ayracı uygulama dilinden — Cüzdan «43,222 Eşya» TR'de sabit en_US biçimleyiciydi; aynı kalıp 7 dosya 8 yer: sabit en_US/en_US_POSIX · yerelsiz .decimal · NumberFormatter.localizedString → `formattedQuantity(_, dil: AppLocale.paraDili)`; izin LFAPlayView ×3 (sk-x333 iniyor); mutasyon 8/8) = 634.
# 2026-11-16 · iOS sk-x340-sayi-sayac (TF 2017 söz doğrulaması Y3 · Ajan B, X341 a): 634 + x341_sayac_kadans_guard (saniye basan geri sayımın saniye hanesi donmaz — Günlük Operasyon «09:22:10» > 1 sa kala 60 sn'de bir tikliyordu (PK-teknik-21 kadansı); `CountdownSchedule.cozunurluk` varsayılan 1 sn, yalnız `TimeWindowLabel` `.ledger` 60 sn; P09 SPACE sayacı kurulumda donan `.periodic(by: interval)` → takvim; swiftc 8 vaka; mutasyon 8/8) = 635.
# 2026-11-16 · iOS sk-x340-sayi-sayac (Onay 290 (2) · X339 · Ajan B): 635 + onay290_soz_guard (B okurun kesin baytları sha256[:12] EN + TR + `SKCoinMetin` yedek · C Caravan resmi raf rozeti sunucu kodunu ham basmaz: EQUIPMENT → «TEÇHİZAT», DOCTRINE → «DOKTRİN» `SKCoin` `caravan.resmi.hat.*`, bilinmeyen kodda ham değer; yan bulgu `SK/**` «OFFLINE» rozeti literal 2 yer → `sk.rozet.cevrimdisi`; mutasyon 8/8) = 636.
# 2026-11-16 · iOS sk-x340-sayi-sayac (Ajan B2 · X341 a geri alma): ac47e230 geri alındı (bağımsız denetim İNEMEZ: varsayılan çözünürlük 1 sn 60 / 10 / 1 kadans tablosunu `.ledger` dışında öldürüyordu, GEREK-1947 ile çelişir) → 636 − x341_sayac_kadans_guard = 635.
# 2026-11-16 · iOS sk-x340-sayi-sayac (Ajan B2 · X341 a ikinci onarım): 635 + x341_sayac_kadans_guard (YENİ YASA: metnin çözünürlüğü ≥ kadans adımı, tablo düzleştirilemez — saniye hanesi yalnız takvim saniyelikken (`CountdownCadence.saniyeBasilir`, kalan ≤ 5 dk), öncesinde `TimeWindow.sayac` → `.ledger`; S swiftc 270.003 örnek + takvim 11·60·60 / 1·10·10 / 1·1·1 + hiza · T metin yolu · K kalan borç 7 (SK/Kabuk ×2 · bayt çivili P06 ×5) · P donmuş `.periodic` 0; mutasyon 18/18) = 636.
# 2026-11-16 · iOS sk-x340-sayi-sayac (Ajan B3 · X340 kalanı): nöbet eklenmedi — x340_sayi_ayrac_guard LFAPlayView ×3 izni kapandı (sk-x333 indi, origin/sk e07dcd97; koç satırlarının rakamı `formattedQuantity(_, dil: AppLocale.paraDili)`, EN bayt aynı), Ç 8 → 11 çivi, izin 0; mutasyon 9/9) = 636.
# 2026-11-16 · orkestra c0875356 birleştirme: 640 + X340 x340_sayi_ayrac_guard + X341 x341_sayac_kadans_guard + onay290_soz_guard = 643.
# 2026-11-16 · iOS sk-x344-pro-cubuk (X344 · TF 2017 öncesi · Ajan P4): 633 + x344_chrome_kademe_guard (Pro sekmesinin süreçteki ilk açılışında SK üst çubuğu + ray ilk karede — ölçüm kare kare ekran kaydı, aday 79c36e7e: 5 · 3 · 6 kare (167–175 ms) çubuk + ray YOK; kök: X256'nın kademeli kuruluşu `SKCamCubuk`u (Classic'te `HeaderView`i) 1. kademeye koymuştu; chrome kademe bloklarının dışında, tepe işaretinden sonra, içerikten önce — başlık + coin kartı 1. kademede kalır · R rol: uygulamada hiçbir chrome çağrısı (`SKCamCubuk` · `SKUstBar` · `SKRaySatiri` · `HeaderView` · `LFAYapiskanIcerik`) `kademe`ye bağlı blokta değil; `x256_pro_perf_guard` T yasası buna göre güncellendi (18/18); mutasyon 21/21) = 634.
# 2026-11-16 · orkestra c0875356 birleştirme: 643 + X344 x344_chrome_kademe_guard = 644.
# 2026-11-16 · iOS sk-x345-hazir-sinyali (X345 · TF 2017 öncesi · Ajan R): 633 + x345_hazir_sinyali_guard (hazır sinyali hedef tablosunda — yönlendirici her itmede 120 ms'lik perde süresi kurar, sinyalin tek evi `.pageTitle` idi: başlığı kendi çizen, başlıksız ve başlığı yalnız Classic'te yazan SK sayfaları (`SKItilenKabuk` `skKabukIcinde`i açar) sinyal vermiyor, perde kurulmuş ekranı örtüyordu (SK kabuğunda 94 hedefin 45'i; kayıtta 11 hedef 368–494 ms); `destinationView(for:)` `Group`u `.onAppear { hedefGorundu() }` + `.onChange(of: screen)` (yığın boşaltılıp aynı turda yeniden itilince ekran yerinde değişir) taşır: 94 hedefin hepsi tek yerden, yeni hedef tabloya girince kendiliğinden · `hedefGorundu` perde kapalıyken `@Published` yazmaz (çift sinyal yayınsız), `extendLoading` perdesine dokunmaz · tabloyu atlayan bağlama / yönlendirici dışı kuruluş / sınıflanmamış çağıran 🔴 · itmesiz kuran 2 fonksiyon açık istisna (ölçülemedi) · perdeyi bilerek isteyen hedef `MUAF`ta gerekçesiyle (bugün 0); mutasyon 28/28) = 634.
# 2026-11-16 · orkestra c0875356 birleştirme: 644 + X345 x345_hazir_sinyali_guard = 645.
# 2026-11-16 · iOS sk-x346-baslik-yuzde (orkestra, X346 · denetim tur 6 § B-2 · Ajan Z): 640 + x346_baslik_yuzde_guard (Piyasa başlığı 24 sa yüzdesini bilinmezken yeşil «%0,00» basıyordu, arama satırı «—» — başlık `dayChangePct`i kapısız okuyordu · B başlık `dayChangePctBilinen` kapısından, `CoinAction` «—» soluk · P `ProCoinCard.degisimBilinen` varsayılansız · Y `SK24SaatDegisim.bilinen` swiftc 7 vaka, yazarlar bağlayıcı + sembol · S aynı rol 6 yer: Pro liste · istatistik kartı · CoinDetail · CoinValue bilinmeyeni «—» soluk; x306 L / R çapaları kapıyla) = 641.
# 2026-11-16 · orkestra 72a5b3d9 birleştirme: 645 + X346 x346_baslik_yuzde_guard = 646.
# 2026-11-16 · iOS sk-x347-sayac-yuzeyleri (X347 + X341 ekleri · bağımsız denetim tur 7 madde 6 · Ajan C): 646 + x347_sayac_yuzey_guard (geri sayım metni kadans adımından ince çözünürlük basmaz — HER yüzeyde: deneme çipi + açılım sineması `SKDenemeKurali.sayacMetni` (çip 25 dk boyunca onar saniye atlıyordu) · sinyal şeridi `bicim: SKM3Bicim.geriSayim` (biçim saf bloğun dışında) · Train P14 × 2 + P08 `SKM3Bicim.geriSayim` · Arena kurul kesimi takvimli + «waited» kendi saniyelik yaprağında · G takvimsiz sayaç 0 · L sayaç satırı tek satır · E VoiceOver `TimeWindow.sesli` (sistem biçimleyicisi, yeni söz yok; borç 2 = bayt çivili P06) · S swiftc 7 sınav (üç yüzey metni 270.003 örnek + deneme çipi eşiği + sesli TR / EN); mutasyon `x347_sayac_yuzey_mutasyon.py`). `x341_sayac_kadans_guard` güncellendi: U uzak biçim TEK yerde (`TimeWindow.uzak`), kapı yalnız `TimeWindow.sayac`ta, K kalan 7 → 2 (P06) + kapanan borç geri gelmez = 647.
# 2026-11-16 · iOS sk-x350-yuzde-tek-sayi (orkestra 72a5b3d9, X350 · X351 · X352 · X353 · Ajan Y): YENİ NÖBET YOK, sayı değişmez — var olan nöbetler genişledi: x346_baslik_yuzde_guard P (kartın kapıyı okuduğu satırlar) · Z (X353 sembol değişimi fiyatı + referansı bırakır, `lastPrice` yazarları, CoinValue kapıları) · K (X351 istatistik kartının kaynaksız dört alanı «—») · M (X352 Manipülasyon 5 dk · bilet · TP/SL · Pro hacim · LivePriceText + yüzde biçimleyicisine `?? 0` taraması), swiftc 9 vaka, mutasyon 59/59 · x306_24saat_degisim_guard R / L (X350 açılışsız okuma açılışı silmez, başlık = satır aynı açılış, tek yeniden okuma; mutasyon 46/46) · x338_yuzde_bilinmez_guard okuyucu sınıfı (mutasyon 12/12) = 646.
# 2026-11-16 · iOS sk-x350-yuzde-tek-sayi ikinci tur (orkestra 72a5b3d9, denetim tur 10 · Ajan Y): 646 + x350_acilis_yasi_guard (DAVRANIŞ nöbeti — gerçek `SK24SaatDegisim.swift` swiftc altında koşar: D açılış defteri 13 vaka (alansız okuma silmez · 60 sn'den eski kayıt yeniden okutur · 120 sn'den eski kayıt bırakılır, yüzde gelen CoinGecko yüzdesine düşer — denetimin «3 saatlik açılış +%5,00 / gerçek +%1,94» örneği dahil) · G sembol geçişi 8 vaka (girdi yalnız yeni coinin depo kaydı; eski fiyat ÷ yeni referans üretilemez) · A sabitler Server `ACILIS24_OMRU_MS`in aynası, yaş sınırı iki tazeleme turu · B depo / yoklama / model bu tipleri kullanıyor, yaş fiyat tikinde yoklanmıyor; mutasyon 38/38. x306 L «silme yasağı» defter + yaş kuralına güncellendi, x346 Z saf işleve + M ikinci süpürme: emir sayfası · limit · uPnL «—») = 647.
# 2026-11-16 · orkestra 72a5b3d9 birleştirme: 647 + X350 x350_acilis_yasi_guard = 648.
# 2026-11-16 · iOS sk-x354-piyasa-donus (orkestra c0875356, X354 · X355 · X357 · TF 2017 doğrulama 0be0d890 Y1 · Y2 · Y4 · Ajan M): 646 + x354_piyasa_donus_guard (S kesme sahipli: `MarketViewModel.stop(sahip:)` aynı turda ve yalnız son isteğin sahibiyse keser, kesilenin bekleme bayrakları iner, devir sahibi bırakır — Pro'ya gidip dönünce Piyasa grafiği çarkta kalıyordu · C her `marketVM.stop(` sahip verir, dosyanın `start`ları aynı sahip, sahip dizesi tek dosyada · K yuva hâlini okuyan her dosya açılışta ister ya da onu kuran her ekran ister (sunumdaki bileşen sayılmaz) — Piyasa soğuk açılışta «KLAVYE YOK» · E eksen sözü pencereden, bilinen 8 aralıkta görünen 5 işaret ayrı söz, 1 günden uzunda tarihli — 7GÜN tarihsizdi; mutasyon 25/25) = 647.
# 2026-11-16 · orkestra 72a5b3d9 birleştirme: 648 + X354 x354_piyasa_donus_guard = 649.
# 2026-11-17 · iOS sk-x358-piyasa-kalan (X358 · X359 · X360 + denetim tur 10 delta / tur 11 kalanları + Onay 291 kalem 2 · Ajan N): 649 + x358_piyasa_kalan_guard (K bilinmeyen klavye hâli «yok» değil: önbellek boşken «KLAVYE YOK · İŞLEM İÇİN KUŞAN» + soluk tuşlar yerine neden / «BAĞLANIYOR…», «yok» sözleri yalnız bilinen kapıda · P Fun › Piyasa kapanınca kendi sahibiyle keser (`stop(sahip: "piyasa")`, yoklama oyunlarda sürmez) · U `updatePnlPositions([])` hiçbir yerde ertelenmez (X359) · B swiftc: 120 sn'de bırakılan açılışta başlık satırın sayısını okur · F emir sayfası fiyat «—» iken gönderemez · W uPnL okuyucuları Server toplamı gelmeden «—» (cüzdan) · E swiftc: Piyasa ekseni 24 saat + uygulama dili (X360, TradingChart kalıbı) · S «—» sesli etiketi Onay 291 baytlarıyla yalnız geçici yüzeylerde; mutasyon 33/33. x354 C bölüm sahibini, E saf eksen dosyasını okur (mutasyon 29/29); x306 L yeni bırakış yolunu (54/54)) = 650.
# 2026-11-16 · iOS sk-x348-perde-kalan (X348 · denetim tur 7 madde 4 · Ajan D): 646 + x348_perde_itme_guard (bekleme perdesinin kalanı — süre kurulup görünecek hedef doğmayınca perde kurulmuş ekranın üstünde 450 ms duruyordu: itmeyen dal (`pushActivity` Classic sekme geçişi · `navigateToTerminal` SK `.signal` + `.newTerminal` zaten üstteyken) ve yerinde yeniden itme (çekmece satırı: yığın boşalır + aynı hedef aynı turda itilir); kök tek yerde: yönlendirici süreyi kuran turun sonunda bakar, hiçbir yığının ucuna yeni ekran gelmediyse o turda kurulan süre düşer (beş yığın `didSet` gözcülü, tur başı görüntüsü) · çift itme yasası `activePath` yazıcısında: üstteki ekranın aynısı üstüne itilmez (perde 120–570 ms dokunuş yutuyordu, kalkınca `push…` işlevlerinin çoğu korumasızdı); yönlendirici dışından yığına ekleme 🔴 · Clash lobisi kuyruk durumu okunmadan «GİR» basılmaz (kapalı tuş, yeni söz yok); mutasyon 32/32) = 647.
# 2026-11-17 · orkestra 72a5b3d9 birleştirme: 650 + X348 x348_perde_itme_guard = 651.
# 2026-11-17 · iOS sk-x368-pro-emir-kalan (X368 · X369 · X370 · X371 · TF 2017 son doğrulama 5cedb065 A'1 · Ajan P): 651 + x368_pro_emir_guard (Y bilinmeyen yüzde yalnız «—»: CoinValue «—%» yok, uygulamada «—%» / «%—» literali yok, `SKSayi.yuzdeYeri` «—»ya % eklemez · L emir sayfası Limit Fiyat + ödeme kutusu büyük sayı ve hap tek satır · G PNL bakiyesinin bilinmeyen gold karşılığı birimsiz «—» · C eşya çifti 24 sa değişimi 24 saatte işlem yoksa «—», bilinen sıfır nötr (`SKCiftDegisim`, liste + Terminal kartı); swiftc 20 vaka, mutasyon 22/22. sk_yuzde_tek fikstürü sonlu olmayan 32 satır `—` (mutasyon 23/23, bayat M15 çapası onarıldı) · x346 Z çapası «—») = 652.
# 2026-11-17 · iOS sk-x366-yonlendirme (X366 · X367 · TF 2017 son doğrulama 5cedb065 RAPOR-AKIS-1 Y2 + Sıralama · Ajan R): 651 + x366_yonlendirme_guard (K kenardan geri tek pop — derinlik ≥ 2'de kenardan başlayan kaydırmayı sistemin kenar jesti (`SwipeBackExtension` eşzamanlıya `true`) ve `FullSwipeBack` tam ekran jesti birlikte tanıyıp iki pop sürüyordu: Piyasa › profil → geri = Fun kökü; tam ekran jesti kenar jestinin başarısız olmasını bekler, `handleNavigationTransition:` tek sürücü · Y dünya İÇİNDE açık çipin aynı çağrısı (çekmece satırı · rayın kendi çipi) Mağaza ile aynı yerinde isteği yazar (`ayniCipCagrisi`, yalnız yerinde yanıt veren Mağaza + Liderlik; bilinmeyen tüketici 🔴); x348 M yasası üçüncü kaynağı sayar; rayın çip basışı x289 C sırasını korur; tur 18: satırlar üst düzeyde (koşula gömülemez) · B görünmezken gelen istek göründüğünde uygulanır; mutasyon 33/33) = 652.
# 2026-11-17 · orkestra 72a5b3d9 birleştirme: 652 + x366_yonlendirme_guard = 653.
# 2026-11-17 · iOS sk-x365-piyasa-liste (X364 · X365 · X372 · TF 2017 son doğrulama 5cedb065 RAPOR-AKIS-1 · Ajan Q): 651 + x365_piyasa_liste_guard (R yuvarlanan sıfır nötr: tek kural `skYonRengi`, `PositionsCard` · `TradesCard` tutar rengi basılan cent'ten (`P1XSymbol.yon`), yüzde kendi değerinden (KARAR 160 c), 24 sa çipleri işaretsiz «%0,00» nötr; swiftc 12 vaka · G yanlış coin dönüşünde tek `/market/chart` (aynı sembol · aralık · sahip uçarken ikinci `start` istek atmaz, < 2 sn, bitiş / `stop` / devir düşürür; `SKGrafikIstekTekligi` swiftc 10 vaka) · L Piyasa › Pozisyonlar erişilir: grafiğin dokunuşu `SKGrafikDokunmaKatmani` (UIKit; sürükleme yalnız yatay ilk harekette başlar, sayfanın sürüklemesi onun düşmesini bekler; SwiftUI `DragGesture` dikey sürüklemeyi yutuyordu), `SKGrafikSuruklemeYonu` swiftc 8 vaka · S sunucunun son sayfadaki `nextCursor`ı boş ikinci sayfa istetmez (`sonrakiSayfaVar`, swiftc 4 vaka) · D Piyasa'nın ölçü eylemleri (grafik tepesi · sekme boyu) bir kez yazar, pencere ≥ 1 pt'de — kaydırılmış içerik kısalınca düzen döngüsü (aday 5cedb065'te de) yok; mutasyon 39/39. x321 S1 bir kez yazan eylemleri okur (17/17); T dokunma kararı saf (`SKGrafikDokunmaKarari` evre · panBaslar, `SKGrafikDokunmaHali.bitir`; swiftc 13 vaka) · S Emirler de `sonrakiSayfaVar`; mutasyon 46/46) = 652.
# 2026-11-17 · orkestra 72a5b3d9 birleştirme: 653 + x365_piyasa_liste_guard = 654.
# 2026-11-17 · iOS sk-x384-soz-kalan (X384 · TF 2017 V3 Parça S Y1 · Ajan W): 651 + x384_signal_rol_guard (Signal / Activity «Güncel Piyasa» ekseni tek boy — `skTekSatir` beş sayının kabına verilmişti, her Text kendi `minimumScaleFactor`ıyla küçülüyor, `-1,0 · -0,5 · 0` küçük `0,5 · 1,0` büyük çıkıyordu; E1 TrendChart'ta kendi başına küçülme yok · E2 beş sayı `fixedSize` + çentik ofseti −2…2 × `eksenAdimi`, dolgulu «0    » yok · E3 `eksenAdimi` = `signalArrow.svg` çentik aralığı 80 pt, orta çentik ortada · E4 iki eksen aynı rol `satirMetni` (onaylı dikey eksen `Probabilities.swift`) · E5 signalArrow ekseni tek bileşende; x276 Y4 çivisi + M21 yeni kaba göre; mutasyon 14/14) = 652.
# 2026-11-17 · orkestra 72a5b3d9 birleştirme: 654 + x384_signal_rol_guard = 655.
# 2026-11-17 · iOS sk-x396-pro-grafik (X396 · X397 · Ajan Q): x365_piyasa_liste_guard + W web grafiği (`TradingChart`) aynı kural: `trackingMode.exitMode` = `SKGrafikDokunmaKarari.lwcIzlemeCikisi` (onTouchEnd; artı imleci bırakınca kalmaz, izleme kipi dikey sürüklemeyi tutmaz), `vertTouchDrag` = `lwcDikeySurukleme`; swiftc 8 vaka; mutasyon 51/51. Yeni nöbet yok = 652.
# 2026-11-17 · orkestra 72a5b3d9 birleştirme: x396 yeni nöbet yok = 655.
# 2026-11-17 · iOS sk-x361-activity-bosta (X361 · TF 2017 son doğrulama V3 Parça H · Ajan E): 651 + x361_activity_bosta_guard (Activity boşta kare başına SwiftUI işi yok — hero halkasının nefesi 20 fps `AmbientBreath` gövdesinden 543-b katman kipine: `AmbientNabiz` `.cember(cizgi: 3, dip: 0.05, tepe: 0.15)` · normalize(120) · H çağrı · G eski opaklık eğrisiyle 1001 örnekte eşit · C `.cember` sözleşmesi (kenara yaslı yol, ölçeksiz opaklık) · A Activity dosyalarında `AmbientBreath(` / `TimelineView(.animation|.periodic|.everyMinute` 0; mutasyon `x361_activity_bosta_mutasyon.py` 16/16) = 652.
# 2026-11-17 · orkestra 72a5b3d9 birleştirme: 655 + x361_activity_bosta_guard = 656.
# 2026-11-17 · iOS sk-x381-sifir-rengi (X381 · X390 · Onay 292 Kalem 1 + Kalem 2 kalanı · 16. denetim Delta 2 madde 2 · Ajan Z2a): 654 + x381_sifir_rengi_guard (Y sıfır görünen değer işaretsiz + nötr, yüzey yüzey: ProCoinCard · CoinValue (tutarın «+»sı gövdeden, «+$0,00» yok) · CryptoTickerRow (sistem rengi yok) · CoinStatsCard (yüzde + net hacim) · SignalHistorySection · ActivityPnl · PnLInfoCard (nötr rdlMetin) · Wallet (nötr rdlSoluk) + X364 yüzeyleri, tek kural `skYonRengi` · H CH'de ham işaretten kazanç / zarar rengi 0 (yazılı istisnalar) · S swiftc 25 vaka (tam 0 · ±0,004 «%0,00» / «$0.00» nötr · −0,005 zarar · `skGovdeYonu`) · K CoinStatsCard kalıcı «—» = `ZeroLaw.unknown` · Z «SANAL $» 9 mühür `.rdlYazi(.rozet)`; 24. denetim şart 2: CoinStatsCard · ActivityPnl çizimde tek renk ataması; DELTA şart a: changeItem rengi adıyla tam satır + tek `color` tanımı, H çok satırlı ifade; 26. denetim B: renk pinleri tam satır (satır başı / sonu çapalı, PnLInfoCard dahil); mutasyon 51/51). x346 P / S / Z / K · x358 W / S · mikro_kart çapaları yeni kurala (yeşil-sıfır mutantı ters) = 655.
# 2026-11-17 · sk-x381-sifir-rengi yeniden taban (origin/sk a1b7d5ad, 24. denetim şart 1): 656 + x381_sifir_rengi_guard = 657.
# 2026-11-17 · iOS sk-x394-soz-kararlari (X394 · Onay 293 kalem 3 · Ajan Z2b): 654 + x394_soz_guard (H ZeroLaw sözü sayılan adla ayraçsız bitişmez: Activity MARKET OPS hapı TR «AÇIK · HENÜZ DEĞİL» / EN «NOT YET OPEN», Signal XP hapı TR «XP · HENÜZ DEĞİL» / EN «NOT YET XP», sıra tabloda `%@`; mutasyon 9/9) = 655.
# 2026-11-17 · iOS sk-x394-soz-kararlari (X386 · Ajan Z2b): 655 + x386_ondalik_tus_guard (O emir tuş takımının ondalık tuşu sabit «,» değil, uygulama dilinin ayracı `AppLocale.paraDili.ondalik` TR «,» · EN «.»; kimlik `ondalikKimlik` tek; sabit ayraç tuşu uygulamada 0 · P swiftc 11 vaka: ayraç = tutar metninin ayracı, iki dilin ayracıyla yazılan sayı aynı değere çözülür; mutasyon 7/7) = 656.
# 2026-11-17 · orkestra 1116a9d7 birleştirme (iniş #9): 657 (X381) + X394 x394_soz_guard + x386_ondalik_tus_guard = 659.
# 2026-11-17 · iOS sk-x405-strings-yorum (X405 · Ajan X405): 659 + x405_strings_ayrisma_guard (A1 Apple `plutil` anahtar kümesi = satır başı `"anahtar" =` kümesi, sayı eşit · A2 blok yorumda `/*` yok · A3 tablo boş değil · V1 Localization ≥ 58 tablo EN = TR · V2 ≥ 13000 anahtar · V3 ContentPacks ≥ 40 · V4 DayLedger ≥ 42 · K0 alet sınavı; 730861266 DayLedger'i 2 / 42 okutuyordu; mutasyon 15/15) + gun_defteri_yuzey Y8b (Apple da okuyor) = 660.
# 2026-11-17 · iOS sk-x406-imza (X406 · A'2b Y-B1): 659 + x406_imza_kanon_guard (K1 DTO modu tek kapıdan `SKIslemKaydi.kanonModu`, Classic → play · S sunucu `skdenMod` / `modAdi` sözleşmesi · P swiftc 12 vaka, sunucu vektörü Classic aeb300a1 + FUN 9627c3b4 GEÇERLİ; mutasyon 7/7) = 660.
# 2026-11-17 · orkestra 1116a9d7 birleştirme (iniş #10b): 660 + x406_imza_kanon_guard = 661.
# 2026-11-17 · iOS sk-x362-activity-ilk-acilis (X362 · Ajan E; X361 ucu a7401d49 üstüne): 652 + x362_activity_acilis_guard (itilen Activity'nin ilk açılışı tek turda kurulmaz — Release Hang 3 / 3 (642 · 465 · 613 ms): K altı kademe (0 – 5) `SKBosta` · B 1. kademe görünen ilk blok (gömülü Signal / Classic ray + hero), 2 – 5. kademe kıvrımın altı dört dilim (hero + TRUE MIND · teçhizat + rozet + anahtar + PnL · LFA kalbi · alt bölüm + beyan) · C chrome (başlık = SK üst çubuk + ray, dünya zemini, ⓘ) ilk karede · E 14 parça eksiksiz · Ç TRUE MIND çıpası + coachmark turu kademe bitince · P perde / bekleme göstergesi yok; mutasyon `x362_activity_acilis_mutasyon.py` 17/17) = 653.
# 2026-11-17 · orkestra 1116a9d7 birleştirme (iniş #10b): 661 + X362 = 662.
# 2026-11-17 · iOS sk-x379-doktrin-zemin (X379 · Ajan E2; X362 ucu 3d439e96 üstüne): 653 + x379_doktrin_zemin_guard (doktrinli zemin boşta ana thread'i sürmez — `FocusChamberEnvironment` üç `repeatForever` yerine başlangıç anları: amblem ölçeği + zerre konumu Core Animation'da (eğri .easeInEaseOut · bacak 3.4 / 5.0 · autoreverse · faz t0), animasyonsuz tüketiciler (ışıma · örs · zerre rengi · şimşek) çalışırken 1 / dururken 0 sabit — K D E U S Y; x361 A'nın FCE istisnası kapandı; mutasyon `x379_doktrin_zemin_mutasyon.py` 22/22) = 654.
# 2026-11-17 · orkestra 1116a9d7 birleştirme (iniş #10b): 662 + x379_doktrin_zemin_guard = 663.
# 2026-11-17 · iOS sk-x400-piyasa-dokunus (X400 · TF 2017 son doğrulama 290c27f2 Y-A2 + G-A4 · 27. denetim şart 1 a · Ajan X400; taban origin/sk 7f7de24c): 659 + x400_piyasa_dokunus_guard (S Piyasa arama satırı coini SEÇER — `FavoritesRow`ta yalnız yıldızın dokunuşu vardı: ad · fiyat · yüzde düz `Button` (`onSelect`), yıldız dışarıda; iki sekme; Piyasa `selectedSymbol` yazar + sayfayı kapatır (emsal Pro coin listesi) · R canlı her sayfa / kap / satır seçimli · K SK'de Piyasa'nın çubuğu İÇERİKTE (X265 tablosu `.market`): çubuk + başlık + skor BAŞ olarak kabın üstüne biner ve kaydırmayla 1:1 kayar, kap başın altına uzanır — ≈ 85 pt boş şerit kapandı, Chrome KARARI korunur; sabit-çubuk yolu yok; başlıklı her rota tabloda; mutasyon 29/29. x265 C1 tam üye kümesi (30/30) · x332 M10 · M36 çapaları yeni girintide (46/46)) = 660.
# 2026-11-17 · orkestra 1116a9d7 birleştirme (iniş #10b): 663 + x400_piyasa_dokunus_guard = 664.
# 2026-11-17 · iOS sk-x404-ajan-ondalik (X404 · 26. denetim X394 § A.2 «YENİ» + 28. denetim KARAR (B) · B1 · B2 · iOS onarım ajanı): 659 + x404_ajan_ondalik_guard (oyuncu miktarının TEK kuralı `SKAjanKomut.miktarOkuma` — SK·AI takas · tp/sl/trail · marj · kaldıraç · koşul + Terminal formu; `SKAjanKomut.sayi` virgülü siliyordu, «swap 1,5 sol to usdc» = 15; tek ayraç + tam 3 hane belirsiz → istek yok, yeniden sorulur; K1 virgül silen 0 · K2 tek kural dilsiz · K3 belirsizden istek yok · P swiftc 47 vaka · E prototip `parseRealTx` 7 aynı + 5 adlı istisna) = 660.
# 2026-11-17 · orkestra 1116a9d7 birleştirme (iniş #10c): 664 + x404_ajan_ondalik_guard = 665.
# 2026-11-17 · iOS sk-x401-grafik-emir (X401 · TF 2017 aday 290c27f2 V3 A'2a G-A2 · G-A6 + orkestra 1116a9d7 ek 5 · Ajan X401): 665 (yeniden taban origin/sk 9be81b74, X404) + x401_grafik_emir_guard (G Piyasa ekseni görünen pencereden — çimdikle «10:13 · 10:13 · 10:14 · 10:14» yazıyordu: `fixedTicks` pencereyi eşit bölüyor, söz aralığın varsayılan penceresinden geliyordu; `SKGrafikEksenIsaretleri` yuvarlak adımlar, söz adımın çözünürlüğünde, swiftc 8 aralık × ¼'e dek yakınlık × 5 kayma × TR/EN 1280 pencere ayrı söz · B emir tuşu tutar serbest bakiyenin üstünde %50 soluk, yalnız görünüm (`SKEmirTusuGorunumu`) · T Piyasa teminat kutusu TR virgülünü okur (`SKTutarGirdisi`, emsal X386) · S emir türü seçicileri (sayfa `Menu` + Piyasa `LimitMarketPicker`) 44 pt hücre, K163 (`SKDokunmaHucresi`) · N 33. denetim KARAR 4 = B: Sanal $ fiyatı cent·le (`SKTusTakimiGirdisi`, tutar tam sayı) · B Piyasa çubuğu soluk (Ş2) · T iki ayraç (Ş1); swiftc 44 vaka, mutasyon 53/53 · kaydırıcı tavanı serbest bakiye (orkestra) · 33-delta ŞD1 oyuncunun kesir sıfırı korunur · ŞD2 + ŞD3 teminat ve Manipulation tek kural (belirsiz «1,500» istek yok) · ŞD5 kesin sınır 2^53. x354 E bağlantıya indi, anlamsal ölçüm G'de (mutasyon M1 bayat çapası onarıldı)) = 666.
# 2026-11-17 · iOS sk-x403-metin-boyu-onay (X403 · Onay 294 Kalem 1 · TF 2017 Y-A1): 656 + x403_metin_boyu_guard (S1 tek sabit `SKMetinSozlesmesi.enBuyukMetinBoyu` = AX1 · S2 dört pencere aynı sınır, site sayısı dosya başına · S3 mono / sistem / glif ölçeği `sinirliOlcek` ile aynı sınırda · N1 tuş takımı `Grid` (LazyVGrid yok) · N2 eylem etiketleri ortak oran · N3 swiftc 10 vaka; mutasyon `x403_metin_boyu_mutasyon.py` 38/38) = 666.
# 2026-11-17 · iOS sk-x403-metin-boyu-onay (X403 · Onay 294 Kalem 1 · TF 2017 Y-A1): 656 + x403_metin_boyu_guard (S1 tek sabit `SKMetinSozlesmesi.enBuyukMetinBoyu` = AX1 · S2 dört pencere aynı sınır, site sayısı dosya başına · S3 mono / sistem / glif ölçeği `sinirliOlcek` ile aynı sınırda · N1 tuş takımı `Grid` (LazyVGrid yok) · N2 eylem etiketleri ortak oran · N3 swiftc 10 vaka; mutasyon `x403_metin_boyu_mutasyon.py` 38/38) = 667.
# 2026-11-17 · iOS sk-x403-metin-boyu-onay (X403 · Onay 294 Kalem 1 sürer + Kalem 3): x403_metin_boyu S4 (SwiftUI kökleri aynı AX1 sınırı — pencere sınırı SwiftUI'ye inmedi, kare) · I1 seviye çipi tek satır · J1 `.inter(` yorumu, 50/50; x384_signal_rol B2–B4 `ViewThatFits` adaylarına taşındı (1.g A), 43/43; x189_ust_bar E paylaşılan sayfanın uPNL'i çağırandan (izinli argüman); 657 + x403_kapat_onay_guard (P1 Pro'nun sayfası tek gövde, Pro aynen · P2 «Tümünü Kapat» onaysız kapatmaz · P3 aynı sayfa / sunum · P4 sayı = kilitsiz + tam liste · P5 Short / Long aynen; mutasyon 29/29) = 667.
# 2026-11-17 · orkestra 1116a9d7 birleştirme (iniş #10d): 666 + x403_metin_boyu_guard + x403_kapat_onay_guard = 668.
# 2026-11-17 · iOS sk-x412-son-tarama-b (X412 · TF 2017 son tarama ✗2 ✗3): 668 + x412_canli_boy_guard (C1 `rdlYazi` uygulayıcısı metin boyunu okur · C2 ölçekli fontu çağıran her görünüm okur — canlı boy değişiminde ekran yarım uyuyordu · T1 alt sekme adları ortak oran · T2 swiftc 10 vaka · S1 Signal seri çipleri merdiven / alt alta · Z1 zil + PulseMark rozeti doğal eninde; mutasyon `x412_canli_boy_mutasyon.py` 35/35) = 669.
# 2026-11-17 · iOS sk-x411-son-tarama-a (X411 · TF 2017 son tarama 85860e80 ✗1 ✗4 ✗5): 668 + x411_son_tarama_guard (K Piyasa dış kap alt güvenli alanı yok sayar · B bilgi balonu sarar, küçültmez · R kapat sayfası tablosu tek rol; mutasyon `x411_son_tarama_mutasyon.py` 29/29 → 38. denetim P · T · Ü + delta (X321 donar) 45/45) = 669.
# 2026-11-17 · orkestra 1116a9d7 birleştirme (iniş #10f): 669 + x411_son_tarama_guard = 670.
# 2026-11-17 · iOS sk-x414-tarama2-a (X414 · TF 2017 son tarama 2 ae87f5b3 ✗A ✗D): 670 + x414_tarama2_guard (A1 Kapat tuşu hücresi ≥ 44, yazı aynı, satırda yazı ortası hizalı · A2 hücre yalnız başlığın üst boşluğuna, şeride inmez · A3 beyan şeridi iz kodunu kendi içinde tutar, şerit ≥ 44 · A4 `SKIzKodu` komşu payı (`skIzKomsuPayi`), katman aynı alanı tanır · A5 geometri swiftc · D1 Fun grafik başlığı `SKSigmaMerdiveni`, taşınca başlık TAM rozetler altta; mutasyon `x414_tarama2_mutasyon.py` 36/36; tuş satırı ≥ 44 − üst boşluk, ilk karede) = 671.
# 2026-11-17 · iOS sk-x415-tarama2-b (X415 · TF 2017 tarama 2 ae87f5b3 ✗B ✗C): 670 + x415_tarama2_guard (B1 bilgi balonu glif · başlık · mesaj ölçekli, görünüm metin boyunu okur · B2 tek çapa .body · S1 Çetele sayısı uygulama dilinin binlik ayracıyla · S2 swiftc canlı şablon · Ş1 kaynak satırı ViewThatFits, ayraç bölünmez · Ş2 düğüm ızgarası ölçülür · K kardeş ölçek 0 (if / ForEach gövdesi + saklı font dahil) · KR her ölçekli yazı kendi rolünün çapası (tablo RDLYazi.swift'ten) · VK vakum; mutasyon `x415_tarama2_mutasyon.py` 50/50) = 671.
# 2026-11-17 · orkestra 1116a9d7 birleştirme (iniş #10h): 671 + x415_tarama2_guard = 672.
# 2026-11-17 · iOS sk-x417-ax1-pro (X417 · TF 2017 son tarama 3 bb93d7ef AX1 ✗2 ✗3 ✗6 ✗7): 672 + x417_ax1_pro_guard (F1 Pro fiyat kartı sığmazsa alt alta, tetik ölçüm · A1 aralık satırı iz kodu çiplerin altında, hücreler birbirine binmez · K1 kapı kartı etiketleri Grid, kelime ortası bölünme yok · S1 dilim kontrolü ortak oran + tabanda alt alta · T1 Train sayaçları SKSigmaMerdiveni + alt alta · M1 mod seçici aynı kural · G1 swiftc geometri; mutasyon `x417_ax1_pro_mutasyon.py`) = 673.
# 2026-11-17 · iOS sk-x416-ax1-piyasa (X416 · TF 2017 son tarama 3 bb93d7ef AX1 ✗4 ✗5 + orkestra eki kaynak şeridi): 672 + x416_ax1_guard (O1 onay sayfası `ViewThatFits(in: .vertical)` yığın → kaydırma kabı, açıklama kesilmez · C1 cüzdan kartı `heroKartBoyu`, bakiye `.largeTitle` çapası, dikeyde sıkışmaz · C2 kutu `Font.sinirliOlcek(240, .largeTitle)`, yıldız alanı aynı boy · P1 Pro kaynak şeridi `SKSigmaMerdiveni` ortak oran, sığmazsa sarar · P2 deneme köprüsü aynı kalıp · 41. denetim N1 sarılan fısıltıda ayraç U+00A0 · S1 `UnderlineSegmentedPicker` ortak oran + eşit hücre, tabanda alt alta (5 kullanıcı) · S2 Piyasa sekme başlığı sığmazsa alt alta (KARAR ✗1 = B); mutasyon `x416_ax1_mutasyon.py` 52/52) = 673.
# 2026-11-17 · orkestra 1116a9d7 birleştirme (iniş #10j): 673 + x416_ax1_guard = 674.
# 2026-11-19 · iOS sk-uyanis-klavye-satiri (#378): 674 + uyanis_kimlik_klavye_378_guard (K1 kimlik kartı klavye satırı cüzdan DTO'sundan · K2 OFFLINE / varsayılan yuva / kuşanılı ayrı, kaldıraç sunucunun · K3 bağlantı sorusu `connectPrompt.canAsk`a bakar · D swiftc çekirdek 8 vaka; mutasyon `uyanis_kimlik_klavye_378_mutasyon.py` 10/10) = 675.
# 2026-11-19 · iOS sk-bglan-638 (#381 · TF 2017 aday 638736ea ilk açılış): 674 + x381_grafik_on_yukleme_guard (D ömür kuralı swiftc 10 vaka, 30 sn = sunucunun 1m önbelleği · B ön yükleme yalnız SK kabuğunda, açılışı bekletmez, istek grafiğinkiyle aynı · E fiyat deposu + tik saati video sürerken dinler · A okuyan tüketmez, ömürle bırakılır · Y hata → grafiğin kendi isteği, düzeltme okuması ağdan; mutasyon `x381_grafik_on_yukleme_mutasyon.py` 22/22; sk_train_grafik_544 T çapası ön yüklemeyi tanır) = 675.
# 2026-11-19 · iOS sk-bglan-638 (#381 şartlı tur · sk-orkestra #400): 675 + x381_son_fiyat_guard (D `SKSonFiyatDefteri` swiftc 20 vaka: damgasız çerçeve = geliş anı, `asOf` damgası = o an, okunamayan damga taze değil, eski damga yeni kaydı ezmez · R soket `payload.asOf`u okur, defter yayından önce · S tik saati ve akış nabzı yaşıyla, tohumlu · P fiyat deposu anı defterden, tohumlu; mutasyon `x381_son_fiyat_mutasyon.py` 21/21; denetim 2 Ş1: depo fiyatı da anı da aynı defter kaydından; sk_besleme_son_islem Y2 çapası yeni satıra) = 676.
# 2026-11-20 · orkestra i392 birleştirme (toplu iOS inişi #392): 674 + uyanis_kimlik_klavye_378_guard + x381_grafik_on_yukleme_guard + x381_son_fiyat_guard = 677.
# 2026-11-19 · iOS sk-x420-ax1-piyasa-2 (#259 · X420 · TF 2017 son tarama 4 bbadec94 AX1 ✗Y1 ✗Y2): 674 + x420_ax1_guard (Y1 Coin Seç ipucu sığmazsa sarar, küçülmez, söz baytı aynı · Y2a Pro tutarının katmanı temsilî enle kurulur (tick'te çerçeve yürürken son hane kırpılıyordu) · Y2b ölçü kopyası X417 kalıbı · Y2c swiftc 23 dizge: tick'te ölçüm yok · P ✗1 «B1»: AX1'de Piyasa başı toplanmış açılır — P1 swiftc 9 vaka · P2 bağ · P3 uygulayıcı; mutasyon `x420_ax1_mutasyon.py` 34/34) = 675.
# 2026-11-19 · iOS sk-x420-ax1-piyasa-2 (#259 şartlı tur, alfa denetimi): 675 + x420_sart_guard (S1 Piyasa fiyat satırı sığmazsa alt alta: `CoinAction.altAlta` swiftc 6 vaka, ölçü kopyası temsilî dizge + eş genişlikli rakam, fiyat + mühür birlikte · S2 eksen sözü metin boyuyla seyrelir, doğal eninde: `SKGrafikEksenIsaretleri.sozAdimi` / `sozluler` swiftc 22 vaka, işaretler aynen · S3 toplanmış baş: hedef baş + üst güvenli alan, `Market.toplanmaUstPayi` 6 + `toplanmaDolgusu` 13 vaka, «kayabilir» içerik − pencere; mutasyon `x420_sart_mutasyon.py` 32/32; x420_ax1 P3 · x354 · x358 eksen çapaları yeni satıra) = 676.
# 2026-11-20 · orkestra i392 birleştirme 2 (toplu iOS inişi #392): 677 + x420_ax1_guard + x420_sart_guard = 679.
# 2026-11-20 · iOS sk-h16-cuzdan (#95 · H16): 679 + h16_cuzdan_keys_guard (K1 cüzdan sheet KEYS satırı ACTIVITY üstünde, `SKKeysBicim`, ⓘ craft.lanes · K2 servis kapalı / alan yok → OFFLINE, sayı yok · K3 `providerAlreadyLinked` → `.zatenBagli` · K4 `bagla` sunucu adımına geçer · K5 connect `canAsk` okur · K6 söz = web `token.keysInGame`; mutasyon `h16_cuzdan_keys_mutasyon.py` 12/12) = 680.
# 2026-11-19 · iOS sk-x419-zamanlayici (X419 · sk-orkestra #183): 674 + x419_zamanlayici_guard (Z1 görünüm/ViewModifier'daki her Timer.publish yayıncısı `@State` ilk değeri ya da `static` üye; düz let/var, hesaplanan özellik, body içi, yöntem yasak · Z0 vakum; 8 yer onarıldı; mutasyon `x419_zamanlayici_mutasyon.py` 25/25) = 675.
# 2026-11-19 · iOS sk-x231-kapali-kok (sk-orkestra #231 · KARAR 167 · Onay 231 · TF 2017): 674 + x231_kapali_yon_guard (Y1 kapalı kökün TEK yön düğmesi rayın ilk açık çipine, yoksa Pro köküne · Y2 açıklık yalnız CH / kabuk 2 / Train, M3/M4 kökü hedef olmaz · Y3–Y4 20 kök · Y5 iOS yerli söz «şu an», sunucu/henüz 0 · Y6 kilit rozeti yok; mutasyon `x231_kapali_yon_mutasyon.py` 17/17) = 675.
# 2026-11-19 · iOS sk-279-bayat-sinyal (#279 · bayat sinyal kartı, Server 3b1d01ef iOS yarısı): 674 + x279_bayat_sinyal_guard (Y1 `signal:update` karesi çözülür ve yayılır · Y2 RealTimeCenter forward · Y3 SignalViewModel aboneliği önbelleği düşürüp zorla çeker · Y4 signalTTL ≤ 300 sn · Y5 yeniden bağlanınca tazele · Y6 sessiz tazeleme, titreme yok · D swiftc çekirdek 8 vaka; mutasyon `x279_bayat_sinyal_mutasyon.py`) = 675.
# 2026-11-19 · iOS sk-i361-rol (#361 · KARAR 171): 674 + x361_ogretmen_sozu_guard (S1 söz biçimi pilotlardan: iki söz P01·P11·P12·P13 · soluk ikinci P03·P10·P15·P16·P18 · öteki tek kutu · S2 saf kural swiftc · S3 tek `SKKarakterSatiri(` + environment biçim · S4 paragraf aralığı = pilot `.karakter p` · S5 seçim rozeti amber ×2; mutasyon `x361_ogretmen_sozu_mutasyon.py` 13/13) = 675.
# 2026-11-20 · iOS sk-egri-gercek (#401 · TF 2017: grafik eğrisi sahte çukur): 679 + x401_egri_gercek_guard (E1 `PriceLineChart.egri` tekdüze, tek kaynak · E2 çizgi = alan · E3 uygulamada taşan eğri yok · D swiftc 9 vaka gerçek Binance kapanışlarıyla; mutasyon `x401_egri_gercek_mutasyon.py` 9/9 + kontrol) = 680.
# 2026-11-20 · iOS sk-canli-dugme (#402 · TF 2017): 679 + x402_canli_dugme_guard (C1 «LIVE» sağ payı = Y ekseni bandı (grafik eni − çizim alanı eni) + 8, swiftc 7 iddia · C2 düğme topTrailing overlay'de bu kuraldan, eski `.padding(8)` yok · C3 çizim alanı eni `chartPlotStyle`'da ≥ 1 pt kapısıyla · C4 tek bileşen; mutasyon `x402_canli_dugme_mutasyon.py` 8/8) = 680.
# 2026-11-20 · orkestra i393 birleştirme (toplu iOS inişi #393): 679 + h16_cuzdan_keys_guard + x419_zamanlayici_guard + x231_kapali_yon_guard + x279_bayat_sinyal_guard + x361_ogretmen_sozu_guard + x401_egri_gercek_guard + x402_canli_dugme_guard = 686.
# 2026-11-20 · iOS sk-136-son-islem (#136 · KARAR 169: sessiz sembolde kilit cümlesi OFFLINE demez): 686 + x136_son_islem_guard (S1 üç `sonIslem` anahtarı EN + TR Server baytıyla · S2 eski OFFLINE anahtarları yerinde · S3 üç kapı `SKTerminalTazelik.kilitSonIslem` · S4 Train kapıları önizleme eksikken OFFLINE · D swiftc 9 vaka; mutasyon `x136_son_islem_mutasyon.py` 13/13 + kontrol) = 687.
# 2026-11-20 · iOS sk-422-cagri (#422 · P03 çağrı kartı şart + ücret satırı, Server #423 aynası): 687 + x422_p03_cagri_guard (K1 6 bayt Server'la aynı · K2 iki satır aralık satırlarından sonra, tuşlardan önce · K3 eksiltme yok, 4 aralık satırı · K4 ücret oranı/boyutu ders sabitlerinden, literal yok · K5 yön → .ust/.alt; mutasyon `x422_p03_cagri_mutasyon.py` 14/14 + kontrol) = 688.
# 2026-11-20 · iOS sk-x316-poz-rol (sk-orkestra #316 · KARAR 172 · Server #430 aynası): 688 + x316_poz_rol_guard (R1 SKKotasyonSatiri etiketi poz./k. baş harfi büyük EN + TR, yedek = katalog · R2 poz.entry yalnız etiket, tahta cümlesi poz.entryCumle küçük; mutasyon `x316_poz_rol_mutasyon.py` 5/5) = 689.
# 2026-11-20 · iOS sk-427-ucret (#427 · P03 seçim sonrası ücret satırı dört hâl, Server #427 aynası): 688 + x427_p03_secim_ucret_guard (K1 8 bayt · K2 sabitlerden FEE/SIZE/M · K3 dört hâl · K4 ENTRY + SIZE + aralık yerinde; mutasyon `x427_p03_secim_ucret_mutasyon.py` 13/13 + kontrol) = 689.
# 2026-11-20 · alfa efa283c2 iniş ajanı birleştirme (parti 9): 688 + x316_poz_rol_guard + x427_p03_secim_ucret_guard = 690.
# 2026-11-20 · iOS sk-432-pencere (sk-orkestra #432 karar A · P03 çağrı kartı: sayaç `sonKararMs` ≤ 0 → tuşlar kapanır + «pencere kapandı», söz Server `train:hata.WINDOW_CLOSED`): 690 + x432_p03_pencere_guard (P1 2 bayt Server'la aynı · P2 tek kapı `pencereKapandi` simdi >= sonKararMs, D swiftc 7 vaka · P3 tuşlar yalnız pencere açıkken · P4 sayaç anında uyanış · P5 409 aynı satır; mutasyon `x432_p03_pencere_mutasyon.py` 13/13 + kontrol; sk_train_guard T15 530-d1 → karar A) = 691.
# 2026-11-20 · iOS sk-433-pencere (#434 · Train zamanı oyun saatinden, /sk/time hizalı): 691 + x434_train_saat_guard (S1 SKTrainZaman.saat = SKOyunSaati.ortak.saat · S2 simdi farkı uygular · S3 Train'de çıplak SKSaat() yok · S4 oyuncu yolunda hizala() · S5 not; mutasyon `x434_train_saat_mutasyon.py` 5/5 + kontrol) = 692.
# 2026-11-20 · iOS sk-442-yan-menu (sk-orkestra #442 · Classic çekmece girişi, ürün kodu değişmedi): 692 + x442_classic_cekmece_guard (C1 TopNavigatorBar şeridi Button(handleTap) → openSidebar · C2 Classic Activity tam başlık TopNavigatorBar · C3 kök openSidebar → showSidebar + SideMenuView · C4 çekmecede SKKabukAnahtari; mutasyon `x442_classic_cekmece_mutasyon.py` 14/14 + kontrol) = 693.
# 2026-11-20 · iOS sk-443-ax1-train (#443 · TF 2017 son tarama 7 409c11ef AX1 Train metni kesiliyor, aynı listede iki boy): 692 + x443_ax1_train_guard (C0 cümle sözleşmesi `skSatirSarar` sarar, küçültmez · C1 P01–P18 kural listesi + vaat + başlık sarar, tek rol · C2 ders listesi · C3 bugünün dersi · C4 `SKYuzeyKarti.baslikSarar` · R1 P03 izleme ızgarası Grid, etiket doğal en ≥ 36 · R2 almadığın satırı sarar · L1 LFA ray alt yazısı sarar, hap ≥ 56; mutasyon `x443_ax1_train_mutasyon.py` 34/34; R3 Train yığınında (ortam `skKotasyonEtiketiSarar`, `SKDunyaSekmesi` + P16/P17/P18 vitrin) her `SKKotasyonSatiri` etiketi sarar · R4 P18 piyasa tablosu başlığı doğal en, rozet sığmazsa alta) = 693.
# 2026-11-20 · alfa efa283c2 iniş ajanı birleştirme (parti 13): 692 + x442_classic_cekmece_guard + x443_ax1_train_guard = 694.
# 2026-11-20 · iOS sk-447-lfa-ray (#447 · TF 2017 son tarama 8 cbad2db5: Classic LFA ray AX1'de daire, oturumda ULTI ışığı komşu hapa taşıyor): 694 + x447_lfa_ray_guard (G1 sabit hap çerçevesi, rayda esnek boy / fixedSize yok · G2 kapsül, yükseklik ≤ genişliğin %80'i, L 94 × 56 · O1 tavan XL, adlar `skYaziOlcegi` + alt yazı aynı oran · D1 büyüyünce ikon adın yanında (hap 94 × ≤ 62) · I1 seçim göstergesi ayrı katmanda tek hap boyu kapsül · K1 yuvalar arası kayma animasyonu · S1 hap gölgesi < aralık/2 · A1 alt yazı ≤ 2 satır, küçülmez; mutasyon `x447_lfa_ray_mutasyon.py` 23/23; x443 L1 buraya taşındı) = 695.
# 2026-11-21 · alfa 02924714 iniş ajanı birleştirme (parti 14): sk-445-ax1-kalan (#445 #446 #451, nöbet eklemedi; x443 genişledi) + sk-447-lfa-ray = 694 + x447_lfa_ray_guard = 695 (x443 L1 + M20–M23 x447'ye taşındı; x443 mutasyonu 84/84).
# 2026-11-21 · iOS sk-459-lfa-uyari-tr (sk-orkestra #459 · TF 2017 son tarama 10 09b9ad0a: TR'de Classic LFA ONE reddi tost başlığı İngilizce «Action Rejected»): 695 + x459_tost_baslik_guard (T1 41 `.showInAppToast` gönderisinde sabit literal başlık 0 · T2 ad izlenir, fonksiyonda/çağıranda literal yok · T3 gövde literal 0 · T4 13 anahtar EN+TR bayt, Signal gövdesi sunucunun her dilde TR `message`ı değil · T5 `x459_onaysiz_tr.txt` özet eşit; istisna MantraVault [K-BLOK]; mutasyon `x459_tost_baslik_mutasyon.py` 13/13 + 2 kontrol) = 696.
# 2026-11-22 · iOS sk-459-lfa-uyari-tr (alfa kararı 3): x459 genişledi, nöbet eklemedi — T6 her `RealizePayload(` (merkez kutlama yazısı) hero/subtitle/header literal 0, ad yolu demet literalinden gelmez (Signal «STREAK EXECUTED» … anahtarlandı; istisna FOUNDER OZEL KARAR 121 a · GOLD [K]; ComboTier [K] TÖREN DAMGASI dokunulmadı); mutasyon 17/17 + 2 kontrol = 696.
# 2026-11-22 · iOS sk-461-cevrimdisi-donus (sk-orkestra #461 · TF 2017 son tarama 10 09b9ad0a: «İnternet Bağlantısı Yok» perdesi ağ dönünce 19 dk kapanmadı): 695 + x461_cevrimdisi_donus_guard (D1 perde açıkken sunucu yoklaması · D2 kalkınca döngü biter · D3 kanıt bayrağı, «Tekrar dene» dahil · D4 yol bildirimi/öne geliş hemen dener, arkada askı · D5 geri çekilme 1→30 sn, swiftc 94 iddia · D6 «Tekrar dene» kalır · D7 tam sayfa tek yer · D8 öne gelişte tazeleyen 15 ekranın aynı gövdeli bağlantı dönüşü ikizi · D9 duyuru yalnız öndeyken · D10 prova yalnız DEBUG; mutasyon `x461_cevrimdisi_donus_mutasyon.py` 21/21 + 2 kontrol) = 696.
# 2026-11-22 · alfa 02924714 iniş ajanı birleştirme (parti 16): sk-458 (nöbet eklemedi) + sk-459 x459_tost_baslik_guard + sk-461 x461_cevrimdisi_donus_guard = 697.
# 2026-11-22 · iOS sk-462-p03-vitrin (#462 · TF 2017 ölçülebilirlik: P03 çağrı kartı hâlleri + tur sonu karnesi canlı kırılıma bağlıydı): 695 + x462_p03_vitrin_guard (D1 vitrin + gömü tamamen DEBUG · D2 kök AppCoordinator `#if DEBUG` içinde, başka çağıran yok · F1 gömü = JSON · F2 beş hâl sunucu durumuna uyar · F3 gerçek SKKalipCagri/SKKarne/SKDefter, yalnız sonKararMs kayar · S1 Server Zod 21/0 + üretici aynı bayt; mutasyon `x462_p03_vitrin_mutasyon.py` 18/18 + kontrol) = 696.
# 2026-11-22 · iOS sk-462-p03-vitrin (#467 · pilot P03-T014 kare 3: biten çağrının kartı donmuş kalır, «−$X giriş, −$Y çıkış» canlı yolda): 696 + x467_p03_donmus_kart_guard (K1 `puanlanan ?? donmus` · K2 son sonuçlanan, VOID hariç · K3 rozet TUTTU/GERİ DÖNDÜ · K4 puan satırı yalnız süren · K5 ücret sunucu dolumlarından · K6 an `sonuc.acildiMs` · K7 tek kapı · K8 söz EN+TR · F vitrin `cikti`; mutasyon `x467_p03_donmus_kart_mutasyon.py` 14/14 + kontrol) = 697.
# 2026-11-22 · alfa 02924714 iniş ajanı birleştirme (parti 16, son): 697 + sk-462 x462_p03_vitrin_guard + x467_p03_donmus_kart_guard = 699.
# 2026-11-22 · iOS sk-471-dahasi-tek-surucu (sk-orkestra #471 · TF 2017 son tarama 11 e738a53b: Classic Activity › DAHASI → Debug `AmbientGate` «KALICI İKİNCİ sürücü» çöküşü; kök: sade/bütün düzen dallarının her birinde ayrı `CharacterHeroCard`, `[AG471]` ölçümü `activity.heroRing` 1 → 2): 699 + x471_activity_tek_hero_guard (H1 tek hero, depoda başka kurulum yok · H2 hero `if kademe >= (sadeClassic ? 1 : 2)` kapısında, dal dışında · H3 iki düzenin sırası · H4 tek `activity.heroRing` sürücüsü · H5 assert gevşemedi; mutasyon `x471_activity_tek_hero_mutasyon.py` 14/14, M0 = düzeltme geri alındı) = 700. x362 B/E (`>= 2` 3 · hero kapısı 1 · hero 1) ve k4 Y8 (kart yuvası 9 → 8) aynı paylaşım için güncellendi (x362 mutasyon 17/17 · k4 39/39).
# 2026-11-23 · iOS sk-474-terminal-tek-surucu (sk-orkestra #474 · TF 2017 son tarama 12 5168837e: FUN ↔ RANKED geçişinde ~3 sn seçilisiz hap + fiyat akarken «ÇEVRİMDIŞI»; kök: `SKDunyaKoku`nun iki ayrı terminal `case`i iki yapısal kimlik, her basışta bütün terminal ağacı yeniden kuruldu, `X474` ölçümü ana iş parçacığı geçiş başına ~1–3 sn, `sk.terminal.canli` 1 → 2 → 1): 700 + x474_terminal_tek_kok_guard (T1 tek `SKTerminalKoku(` kurulumu · T2 tek terminal dalı, moda göre literal dal yok · T3 `onChange(of: mod)` ajanAcik + tepeye animasyonsuz · T4 init doğuşu + moda özgü paneller aynen · T5 `sk.terminal.canli` anahtarı + AmbientGate assert gevşemedi; mutasyon `x474_terminal_tek_kok_mutasyon.py` 16/16, M0 = düzeltme geri alındı) = 701.
# 2026-11-23 · iOS sk-478-dil-onbellek (sk-orkestra #478 · IOS-xcode OLCUM.md: SK Terminal Debug ana iş parçacığının %43'ü `UygulamaDili.kod` UserDefaults okuması, açılışta 112 oynatıcının `prepareToPlay`i ≈3,7 sn arka plan CPU): 701 + dil_onbellek_478_guard (D1 dil yazılınca taze · D2 silme → en · D3 başka örnek/iş parçacığı · D4 önbellek ≥5× · D5 süreç dışı yazım KVO · D6 tek okuyucu; gerçek BuyukHarf.swift swiftc; mutasyon `dil_onbellek_478_mutasyon.py` 6/6) + sfx_asamali_478_guard (S1 havuz yalnız ilk sesi hazırlar, hedef miks tablosundan · S2 büyütme kurucu kuyrukta · S3 kurulmamış ses istek üzerine kurulup çalar · S4 açılış kurulumu `.utility` seri kuyrukta · S5 bütün sesler, sık olanlar önce · S6 medya sıfırlaması · S7 çalma `calici` kuyruğunda, boşta oynatıcı yeniden hazırlanmaz; mutasyon `sfx_asamali_478_mutasyon.py` 12/12) = 703.
# 2026-11-23 · iOS sk-482-hap-anlik (sk-orkestra #482 · TF 2017 tarama 13 2a4d4c9c: hızlı FUN ↔ RANKED dizisinde ~4–5 sn hiçbir hap seçili değil, dokunuşlar birikiyor; kök: pil dokunuşu `durum.sec`i doğrudan yazıyordu — seçim ağır güncellemenin içinde, hap duruş bitince çiziliyordu — ve `.plain` bırakış animasyonu seçim dolgusunu/yazı rengini taşıyordu, duruşlu iş parçacığında ilk kare iki hap da seçilisiz; `X482` ölçümü önce 6 geçişte 10/100 seçilisiz kare): 701 + x482_hap_anlik_guard (H1 hap `gorunenPil` = `hapSecimi ?? pilDegeri` çizer · H2 hafif seçim animasyonsuz ve önce, ağır yarı görev dışında yok · H3 önceki bekleyen iptal, `Task.sleep` + `guard !Task.isCancelled`, `pilUygula` sonra `hapSecimi = nil` · H4 `pilUygula` eski gövde aynen · H5 hap + ray çipi etiketi `.transaction { $0.animation = nil }`, erteleme ≤ 150 ms; mutasyon `x482_hap_anlik_mutasyon.py` 21/21, M0 = düzeltme geri alındı) = 702.
# 2026-11-23 · alfa 02924714 iniş ajanı birleştirme (parti 20): 703 (#478) + x480_uygula_geri_bildirim_guard (#480) + x482_hap_anlik_guard (#482) = 705.
# 2026-11-26 · iOS fix/500-train-duvar-saati (sk-orkestra #500 · #436 yol 1: Train geri sayımı + ortak kapı `pencereKapandi` duvar saatinde, `epochMs − saatOfsetMs`): 705 + x500_train_duvar_saati_guard (W1 DTO `saatOfsetMs: Int64?` + `duvarEpochMs` · W2 `trainSaat` duvar anıyla, `saat` epochMs ile, aynı cihaz anı · W3 `SKTrainZaman.saat` = `trainSaat` · W4 Train dışı (seri/deneme) ofsetli saatte · D swiftc 4 vaka ±1 sa/0/alan yok, geri sayım = sonKararMs − duvar, kapı sonKararMs'de; mutasyon `x500_train_duvar_saati_mutasyon.py` 9/9 + kontrol; x434 S1 → trainSaat) = 706.
# 2026-11-26 · iOS perf/440-grafik-seyrelt (sk-orkestra #440 · Piyasa boşta 160–300 ms/s: tik animasyonunun her karesinde nokta başına LineMark + AreaMark): 705 + x440_seyreltme_guard (K swiftc 10 vaka, ürün kuralı `SKGrafikEksenIsaretleri.seyrelt`: kova başına ilk · en düşük · en yüksek · son, canlı nokta hep kalır, kovalar mutlak zamanda, kova ≤ 2 pt · B seri `seyrekMumlar(cizilen, …, en: cizimAlaniEni)`den, ölçek / inceleme / fiyat işareti tam veriden · A tik animasyonu yerinde; mutasyon `x440_seyreltme_mutasyon.py` 18/18 + kontrol; x420 S8b bağı yeni zincire uyarlandı) = 706.
# 2026-11-26 · alfa 02924714 iniş birleştirmesi (#440 üstüne #500): 706 (#500) + x440_seyreltme_guard (#440) = 707.
# 2026-11-26 · iOS fix/457-ulti-gecis (sk-orkestra #457 · denetci-3 #456 ara kare d3b-isik-L-en-bagli-c-1845ms: ULTI kapanırken giden amber gösterge pasif alt yazının altında 0,42 sn kayıyor, L-EN 3,60:1; ONE/OMEG kapanışında aynı kök 3,49): 707 + x457_ray_gecis_kontrast_guard (Y1 gösterge yalnız seçili hapta, görünürlük yazı rengiyle aynı karede animasyonsuz · Y2 6 geçiş + boss 0–1,2 sn 120 Hz zaman çizelgesi, ölçülen cam pikselleri, en düşük ≥ 4,5 · Y3 kalibrasyon: eski kural ULTI 3,61 = kare 3,60; mutasyon `x457_ray_gecis_kontrast_mutasyon.py` 9/9, M0 = düzeltme geri alındı; x447 M29 çıpası güncellendi 46/46) = 708.
# 2026-11-26 · iOS fix/457-ulti-gecis (denetci-3 TEMİZ + alfa geçiş hissi kararı): x457 genişledi, nöbet eklemedi — Y4 boş an ≤ 50 ms (uzaklık bir yuvaya sınırlı; ULTI ↔ ONE 111 → 39 ms) · Y5 öbür 8 tema palet koddan, cam vekili tema zemini, geçiş kalıcının altına inmez (DOKUN alt yazısı sabit `.white` → `rdlMetin`, Simple/Focus 1,00 → 5,80); mutasyon 12/12, x447 I1 + M17 sınırlı uzaklığa uyarlandı 46/46 = 708.
# 2026-11-26 · iOS fix/513-lfa-baslik (sk-orkestra #513 · #450 ölçümü: Classic LFA hap başlığı 10 pt, resmi CH 1.3 LFAPlayView.swift:643,688,765 9 pt): x447 genişledi, nöbet eklemedi — R1 Classic hap başlığı 9 = resmi CH (dosya okunabiliyorsa ondan), SK kabuğu `eylem` 10 kalır, `rdlYazi(_:punto:)` yalnız puntoyu çarpar; A2 alt yazı başlığın 9/11'i; mutasyon 53/53 = 708.
# 2026-11-26 · iOS fix/513-lfa-baslik (denetci-3 RET dar + alfa): alt yazı başlıktan ayrıldı (rozet × 9/11 ≈ 8,2, iki kabukta) — x447 A3 (başlıktan bağımsız, ≥ 8,2; mutasyon 55/55) · 708 + x513_punto_izin_guard (P1 `rdlYazi(…, punto:)` yalnız izin listesinde — bugün LFA rayının 3 hap başlığı · P2 sayı · V1 tanım; mutasyon `x513_punto_izin_mutasyon.py` 5/5) = 709.
# 2026-11-26 · iOS fix/475-sabit-metin (sk-orkestra #475 · ONAY-PAKETI-2026-11-26 #475: Signal leaderboard + Probabilities 7 çıplak `Text("…")` telefon dilini okuyordu): 709 + x475_uygulama_dili_guard (U1 SignalLeaderboardSheet · Probabilities · TruePositionCard harfli çıplak Text 0 · U2 8 yer `AppLocale.t` (#473 Execute dahil) · U3 8 anahtar EN+TR kesin bayt, yeni bayt yok · U4 MTPI/LTPI ders terimi EN = TR; mutasyon `x475_uygulama_dili_mutasyon.py` 13/13 + 3 kontrol); x384 B1 çapası `AppLocale.t("Macro\nEnvironment")` · `AppLocale.t("Medium")` biçimine uyarlandı, mutasyon 53/53. Alfa (denetci-3 TEMİZ sonrası): Makro ekseni `Text("0")` → `Text(verbatim: SKSayi.sayi(0.0, hane: 0, dil: AppLocale.paraDili))`, komşu dört etiketle aynı rol — x475 genişledi, nöbet eklemedi: U1 harfsiz çıplak Text de kırmızı · U5 eksen 5/5 verbatim SKSayi; mutasyon 16/16 + 3 kontrol; x384 V1/E7 orta «0» verbatim (mutasyon 55/55) · x276 M2/K2/M14 çapaları yeni biçime (25/25) = 710.
# 2026-11-26 · iOS fix/514-v-kontrast (sk-orkestra #514 · #457 Y5 gözlemi V 4,06 tahmini cam): SK › Train › Dōjō sim kareleri (`X514TemaKontrastKare`, 5 tema × L/AX1 × EN/TR) V seçili DOKUN alt yazı 3,02 (AX1 2,92) · ad 3,82 · Default 4,02 (AX1 3,89) · V pasif ONE 4,41. Rol `Color.rdlRayMurekkebi` (M0 seçili hap `#fff`; Pro + açık temalar `rdlMetin`): seçili DOKUN ikon/ad/alt yazı + pasif yazının ucu. x457 genişledi, nöbet eklemedi — Y6 SK ölçülen cam, 5 tema × L/AX1 kalıcı ≥ 4,5 · Y7 eski mürekkep kalibrasyonu (V 3,01 · 4,42); mutasyon 19/19, x447 55/55 = 709.
# 2026-11-26 · iOS fix/515-sayi-yerel (sk-orkestra #515 · denetci-3 #475): Signal sayı ara değerleri `Text("\(n)")` LocalizedStringKey cihaz yereliyle biçimliyordu → `Text(verbatim: SKSayi.sayi(Double(n), hane: 0, dil: AppLocale.paraDili))` (executeCount · rank · value · reactions count · seri · XP); x475 genişledi, nöbet eklemedi: U6 Signal klasörü araya sokmalı LocalizedStringKey 0 (istisna «Lv.» — katalogda bayt yok, Reader metin paketi) · U7 6 sayı yeri; mutasyon 26/26 + 4 kontrol; sayi_isim_ham tabanından eriyen XP satırı silindi = 710.
# 2026-11-26 · iOS fix/517-kombo-bicim (sk-orkestra #517 · denetci-3 #515): `LFAStore.formatCombo` her dilde «.» + B/M basıyordu (TR `1.2M`) → tek kısa sayı biçimleyicisi `formatToShortNumber(value, dil: AppLocale.paraDili)` (kombo tap sayacı, sanal $ değil · KARAR 52 i): EN `1.2M` · TR `1,2\u00a0Mn`, AŞAĞI, `.0` düşer; x475 genişledi, nöbet eklemedi: U8 formatCombo gövdesi tek biçimleyici + 13×2 vektör (probe `tools/i18n/x517_kombo_probe.swift` swiftc); U8 sığma: LFAButton kombo `.lineLimit(1)` + `.minimumScaleFactor(0.5)` + `.frame(maxWidth: normalize(56))` · InstantComboView `.lineLimit(1)` + `.minimumScaleFactor(0.6)`; alfa (denetci-3 TEMİZ notu): iki yüzey `.skTekSatir()` (taban 0,76; en uzun TR «999,9 Mnx» CoreText 0,839) · LFAGame kombo kutusu ham `rawCombo` (çift biçimleme kalktı) · U8 0,76 altı ölçek + çift biçimleme kırmızı; mutasyon 38/38 + 6 kontrol = 710.
# 2026-11-26 · iOS kontrol/494-tr-kulvar (sk-orkestra #494 · TF 2017 son tarama 14 4c6582cf W3: TR L Ranked kulvar kartı ~20 sn «Kulvarlar yükleniyor…»; kök dil değil, açılış yarışı: `kulvarYukle`/`akisYukle`/`tahtaYukle` servis açılmadan (`acik == nil`) ağsız döner, çıplak `.task` 60 sn uyurdu): 710 + x494_panel_acik_guard (A1 üç panel `.task(id: servis.acik)` · A2 yükleyiciyi çağıran çıplak görev 0 · A3 kadans 60 sn aynen · A4 boş dal hata ?? neden ?? bekliyor, servis kapısı · A5 `APIConfig.timeout` ≤ 15; mutasyon `x494_panel_acik_mutasyon.py` 16/16, M0 = düzeltme geri alındı) = 711.
# 2026-11-26 · iOS perf/440b-patlama (sk-orkestra #440 ikinci aşama · Piyasa boşta patlama: tik animasyonu 0,22 sn boyunca her karede bütün seriyi yeniden kuruyordu, tik başına ≈ 14 kare × 6 ms): 707 + x440b_kuyruk_guard (K swiftc 8 vaka, ürün kuralı `SKGrafikEksenIsaretleri.kuyrukBol` / `dolguUstu`: oynak nokta gövdeye girmez, dikiş iki yandan kalem payı içeride ve ekran pikselinde, maskeler arası 0,02 px · P piksel: tek `Chart` ↔ gövde + kuyruk 6 seri, kanal farkı ≤ 3 / 255 · B canlı grafik kuyruğu maskeyle çizer, ızgara + gövde `GrafikGovdeKatmani`nda, tike bağlı değil · A tik animasyonu yerinde; mutasyon `x440b_kuyruk_mutasyon.py`) = 708.
# 2026-11-26 · alfa 02924714 iniş birleştirmesi (#440 ikinci aşama üstüne 711): 711 + x440b_kuyruk_guard = 712.
# 2026-11-26 · iOS perf/449-pro-orutulu (sk-orkestra #449 · Pro'dan açılan Piyasa'da örtülü Pro gövdesi her tikte yeniden kuruluyordu, Charts dışı 75–83 ms/s): 712 + x449_ortulu_pro_guard (K swiftc 8 vaka, ürün aynası `ProOrtuluAyna.swift` taklit modellerle: görünürken yayın geçer, `ort()` sonrası geçmez ve on dört alan son görülen, `ac()` tam bir kez yayınlar, `start` / `stop` her hâlde modele gider, uPnL aynası aynı · B ince kabuk `ProKoku` izler, `CryptoView` `Equatable` + aynadan okur, `onDisappear` örter / `onAppear` açar · R `MarketViewModel` / `RealTimeViewModel` izleyicileri hükümlü liste, Piyasa örtülünce akışını keser; mutasyon `x449_ortulu_pro_mutasyon.py`) = 713.
# 2026-11-26 · iOS perf/476-gecis-durus (sk-orkestra #476 · SK FUN ↔ RANKED geçişi; Release xctrace + gövde sayacı: Debug'daki 0,6–1 sn duruş Release'te geçiş başına tek ana iş parçacığı patlaması; patlamada modla girdisi değişmeyen görünümler koşuyordu — `SKBilgiDugmesi` 22 · `SKDunyaSekmesi` 5 · `SKKokKabuk` 1 · `SKSinyalSeridi` 1; kök: boş yığına `popToRoot` yazımı (router yayını) + kök ve dünya sekmesinin `SKKabukDurumu`nun tamamını gözlemesi (kök ortam kapanışlarını yeniden kurar) + `mod` kaydının geçiş karesinde yazılması + `EffectsSettings.flag`in her çağrıda `UserDefaults` sorgusu): 713 + x476_gecis_dar_gozlem_guard (D1 boş yığın yayınsız, yan etki aynen · D2 kök dar gözler · D3 sekme kendi dünyasının dilimini gözler · D4 dilim doğru alanları izler, yineleme süzülür · D5 gözlemsiz `durum`dan okunan her alan dilimde · D6 mod kaydı ertelenir, son değer yazılır, arka plana giderken hemen · D7 efekt bayrağı önbelleği yazımda bayatlar; mutasyon `x476_gecis_dar_gozlem_mutasyon.py` 48/48, M0 = düzeltme geri alındı) = 714.
# 2026-11-26 · iOS fix/519-525-sinyal-seviye (sk-orkestra #519 · #525 · ONAY-PAKETI-3-2026-11-26 #519: Signal seviye çipi «Bronze / Silver / Gold» sabit literaldi, seviye 4 (sunucu `computeLevel` paidTier 4 = Ultimate) «Bronze» + bronz renge düşüyordu): 714 (#476) + x519_signal_seviye_guard (S1 Signal madalya literali 0 · S2 `levelName` 4 dal `signal.level.name.1…4`, para «Gold» anahtarına bağlı değil · S3 4 anahtar EN+TR kesin bayt, TR = EN (KARAR 121 a) · S4 `Color.signalSeviyeRengi` 4 dal, 4 = `tierUltimate` · S5 tanınmayan seviye adsız + `rdlSoluk`, Bronze'a sessiz düşüş 0 · S6 sunucu computeLevel {1,2,3,4}; mutasyon `x519_signal_seviye_mutasyon.py` 15/15 + 1 kontrol; altin izin çapası SignalStreakBar → Color.swift TANIM taşındı, tema_kor tabanından SignalStreakBar 3 → 0; tr_etiket_kopyasi AD_AILESI `signal.level.name.` (arena.league. emsali), mutasyon 12/12) = 715.
# 2026-11-27 · iOS fix/362-ortak-bilesen-nobet (sk-orkestra #362 · 534-d8 KUYRUK Y7/Y8: denetçinin canlı kalan iki mutantı): 716 + sk_kotasyon_satiri_362_guard (H `SKKotasyonSatiri.swift` yorum dışı harf dönüşümü 0 — lowercased/uppercased/capitalized/localized*/textCase/smallCaps · A struct içi her `Text(` tam `Text(verbatim: etiket|deger)` 3+3 · B etiket/deger yalnız saklı özellik + init birebir, gölgeleme yok · R `SKTurDurumu.rozetRengi` gövdesi tablo KANON'u + tek çağıran `SKRozet(…, renk: rozetRengi, …)` — 549 `rol_kapisi` yalnız M35'i yakalıyordu, 5 atlama mutantı kaçtı · V; mutasyon `sk_kotasyon_satiri_362_mutasyon.py` 29/29 + kontrol; denetci-3 RET sonrası: B EmptyView uzantısı tek `self.init` aktarımı + iç ad yasağı · A SKKotasyonCiftleri hücre KANON'u · H folding/applyingTransform/caseMapping/CFString*case/k*CaseType · boşluk esnek, mutasyon 47/47; ikinci RET (aşırı yükleme): struct tam 1 init · dosyada tam 1 extension · CryptoHighway/** yabancı uzantı/aynı adlı func 0 · Hucre elle init 0 · her self.init/.init/SKKotasyonSatiri(/Hucre( çağrısında etiket:/deger: çıplak, mutasyon 53/53) = 717.
# 2026-11-27 · iOS fix/547-defter-perf (sk-orkestra #547 + #539 · #365 sürüşü): P05 defteri 139 turu ilk açılışta kuruyordu (1 385 a11y düğümü; tek ağaç okuması ana thread'i 0,86–1,13 sn tuttu, Time Profiler %54 `Color.Resolved.accessibilityName` önbelleksiz dil tablosu) + defter tur etiketi turun kayıt aralığını («1DK» / «1S») şerit ise grafik aralığını («5DK» / «15DK») yazıyordu: 717 + x547_defter_sayfa_guard (S `SKDefterSunum.sayfaBoyu = 10` + `gorunenTurSayisi` 10 vaka · D defter yalnız açık sayfaları kurar, «MORE ›» tek `acikSayfa += 1` · E tuş Activity «MORE ›» rolü (söz · görünüm · haptik · panel hareketi), en yeni üstte · A şerit + defter tek aralık ifadesi `SKTrainGrafikSunum.seritAraligi`; mutasyon `x547_defter_sayfa_mutasyon.py` 28/28, M0 = düzeltme geri alındı; 534 KANON + 538 K0/K1 çapaları `ForEach(gorunen)`e uyarlandı) = 718.
# 2026-11-27 · iOS fix/537-eksen-tasma (sk-orkestra #537 · #365 sürüş 1): 718 (#547) + x537_eksen_tasma_guard (S1 yığılmış etiketlerde gizleme yarıçapı (1 + (n−1)/2) × tek etiket, tek etiket baytı aynen · S2 `yiginBoyu` çıpası) = 719.
# 2026-11-27 · iOS fix/p04-surus-540-544 (sk-orkestra #542 · #365 sürüş): 719 (#537) + x542_odak_guard (D P04 odak kartı: puanlanan > bekleyen (ATR en yakın) > en son sonuçlanan; bekleyen varken sonuçlanmış bölge odak olmaz) = 720.
# 2026-11-27 · iOS fix/p04-surus-540-544 (sk-orkestra #544 · #365 sürüş 52): 720 + x544_kilit_baslik_guard (C P04 çizim kilidi okuma düşüşünü (`baglam.okumaHatasi`) çevrimdışı sayar: başlık «OFFLINE · NOT CONNECTED» iken grafikte örtü + sürükleme kilidi; P17 emsali) = 721.
# 2026-11-27 · iOS fix/p04-surus-540-544 (sk-orkestra #540 · #365 sürüş p04-en-olay1): 721 + x540_toast_satir_guard (D `SKBolgeSunum.toastSatiri` + `kaydirilsin` kapısı (çizimde/elle kaydırırken/satır görünürken kaydırma yok) tost→değen bölge satırı eşlemesi, satırsız bölgede nil · C P04 tostu satırda + satırsızken grafikte, olay anında `skKaydir`, oynatıcı `ScrollViewReader` köprüsü) = 722.
# 2026-11-27 · iOS fix/541-543 (sk-orkestra #541 · #365 sürüş): 722 + x541_nasil_katli_guard (K P01–P18 ders kartında «HOW IT WORKS» listesi katlı: başlık hep görünür, varsayılan kapalı, satırlar aynen, haptik + panel hareketi, a11y değer) = 723.
# 2026-11-27 · iOS fix/541-543 (sk-orkestra #543 · #365 sürüş): 723 + x543_atr_kati_guard (P05 «STOP AT FLAG/NOW» satırı = iz etiketi `hane: 1...1` · P04 uzaklık satırı = odak `sayi(hane: 2)` + ATR) = 724.
# 2026-11-28 · iOS fix/546-548-538 (sk-orkestra #548 · #546): 724 + x548_son_tur_etiketi_guard (P05 karne üst blok «LAST ROUND · NET RESULT») + x546_defter_sayac_guard (defter başlıkla aynı sayaç · kaçırılan geçerli tek grup) = 726.
NOBET_TABANI=726
if [ "$KOSAN" -lt "$NOBET_TABANI" ]; then
  echo
  echo "🔴 VAKUM: $KOSAN nöbet koştu, taban $NOBET_TABANI — liste sessizce küçülmüş."
  echo "   Nöbet silindiyse tabanı GEREKÇESİYLE düşür; silinmediyse keşif bozuk."
  exit 1
fi
if [ "$KOSAN" -gt "$NOBET_TABANI" ]; then
  echo
  echo "🔴 TABAN BAYAT: $KOSAN nöbet koştu, taban $NOBET_TABANI."
  echo "   Nöbet ekleyen commit tabanı aynı commit'te yükseltir: NOBET_TABANI=$KOSAN (tools/nobetler.sh)."
  exit 1
fi

echo
# Yardımcı modüller SAYILARAK bildirilir — sessizce atlanan hiçbir dosya
# kalmasın. Bir nöbet `sys.exit(main())` desenini kaybederse burada
# "yardımcı" olarak görünür ve fark edilir.
if [ "${#YARDIMCI[@]}" -gt 0 ]; then
  echo "  ⓘ nöbet DEĞİL (sys.exit(main()) yok), koşulmadı: ${#YARDIMCI[@]} → ${YARDIMCI[*]}"
fi
# ── SÜRE RAPORU (2026-09-21) ──────────────────────────────────────────────
# Bütçe bir sayı olarak duruyor (pre-push: 30 sn) ama AŞILDIĞINDA NEREYE
# gittiği görünmüyordu; "yavaşladı" demek bir ölçü değil. Filo artık kendi
# duvar saatini ve en pahalı üç nöbeti basar: bir sonraki yavaşlamanın
# adresi ilk bakışta okunur.
FILO_SURE=$SECONDS
if [ -s "$SURE_DOSYASI" ]; then
  EN_PAHALI="$(sort -t"$(printf '\t')" -k2 -rn "$SURE_DOSYASI" | head -3 \
    | awk -F'\t' '{printf "%s %ss · ", $1, $2}' | sed 's/ · $//')"
  echo "  ⏱ filo ${FILO_SURE}s · en pahalı: ${EN_PAHALI}"
else
  echo "  ⏱ filo ${FILO_SURE}s"
fi

if [ "$AGAC_DEGISTI" -eq 1 ]; then
  KIRMIZI=$((KIRMIZI + 1)); BASARISIZ+=("SÜİT-AĞACI-DEĞİŞTİ")
fi
if [ "$KIRMIZI" -eq 0 ]; then
  # (2026-09-22 · #31) Parantez artık KENDİ KENDİNE EŞİT bir sayıyı iki kez
  # basmıyor: keşif, bağımsız sayım, `.kod` dosyası ve koşan AYRI ölçülür.
  echo "✅ $KOSAN NÖBET, KIRMIZI YOK  (diskte keşfedilen ${#KESFEDILEN[@]} · bağımsız sayım $BAGIMSIZ_N · .kod $KOD_DOSYASI = koşan $KOSAN)"
  exit 0
fi
echo "🔴 $KOSAN nöbetten $KIRMIZI KIRMIZI: ${BASARISIZ[*]}"
# Hüküm 21.244: kırmızı SAYISI, kırmızının SINIFINI söylemez. Araç yoksa
# bu satır tek başına okunduğunda "$KIRMIZI kod kusuru" diye yanlış anlaşılır.
if [ -n "$ARAC_NOTU" ]; then
  echo "   ⚠ DERLEYİCİ ÇALIŞMIYORDU ($ARAC_NOTU) — yukarıdaki kırmızıların"
  echo "     bir kısmı KOD kusuru değil ÖLÇEMEYİŞ olabilir. Önce aleti onar,"
  echo "     sonra süiti yeniden koş; kod hakkında hüküm o zaman verilir."
fi
exit 1

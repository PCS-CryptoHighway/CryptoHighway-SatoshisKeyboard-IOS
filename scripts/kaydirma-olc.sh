#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════
# KAYDIRMA / DOKUNMA ÖLÇÜMÜ — XCUITest + Time Profiler/Hangs (Blok 219, 2026-10-15)
# ═══════════════════════════════════════════════════════════════════════════
#
#   CHW_SIM=<udid> bash scripts/kaydirma-olc.sh <xctestrun> <çıkış-klasörü> <etiket>
#
# `Kaydirma219Olcum/testKaydirma{EN,TR}` (gerçek dokunuş ve sürükleme) her
# dil için ayrı koşar; test uygulamayı açınca `xctrace record --attach <pid>`
# (Time Profiler + Hangs) o sürece bağlanır (--all-processes simde bütün
# Mac'i kaydeder). Test bitince kayıt kendi PID'iyle (SIGINT) durdurulur;
# `kaydirma-trace-oku.py` izi testin `=== KAYDIRMA219 …` damgalarıyla
# adımlara böler.
#
# 🔴 Hitch (kare kaçırma) simülatörde ÖLÇÜLEMEZ: Hitches instrument'ı yalnız
#   cihazda. Buradan çıkan: hang (≥ 250 ms) sayısı + ana thread ms/s + en
#   uzun blok. Simülatör Mac'in sayısıdır; cihaz yarısı Reader'ın.
# 🔴 Yük kapısı: 1 dk load < 40 ve xcodebuild < 3 olmadan başlamaz.
#
# ── Blok 371 · Ö7-e teşhisi: NASIL OKUNUR (mimari not IOS-O7E-TASK-CIFT §8) ──
#   Build: SWIFT_ACTIVE_COMPILATION_CONDITIONS='$(inherited) SK_K4_ABLATION'
#          (R4: Blok 381'den beri ayrı build YOK — ürün O1'dir; R4 = b0'ın R1'i).
#          Koşu ortamı: TEST_RUNNER_SK_K4=kimlik,sayac[,…]
#          TEST_RUNNER_SK_K4_KISA=1 SK_IZ_MODU=sistem SK_PAY_ESIK=100
#          (R3: + TEST_RUNNER_SK_K4_SENARYO=train-truemind → iz penceresi kendiliğinden
#          train-lessons-dokun-son → train-truemind-dokun-son).
#   Çıktı: `$OUT/$ETIKET-<DİL>-sk-k4.txt` (uygulamanın tmp/sk-k4-sayac.txt'sine bu
#          koşuda eklenen satırlar): `K4 sayac` · `K4 kimlik` · `K4 yayin_ad`.
#   | Koşu | Anahtar | Baş aday (SKUstCamYuvasi) doğruysa | Aksi hâlde |
#   | R1 Pro › ACTIVITY | kimlik,sayac,yayin_ad | activity dogum 2 · olum 1 · ustcam pro[…:t … :f] tek geçiş · kok onAppear 0 · isBadgeLoading yok | dogum 1 + gorev activity:bas 2 → aynı kimlik yeniden başlıyor (§2.2 çıkarımı yanlış) · kok onAppear ≥ 1 → kök VC değişimi |
#   | R2 Pro › ACTIVITY | kimlik,sayac,task_gecik | activity:iptal ≤ 340 ms · ilk görev uyan/c · ikinci activity:bas ≈ 212 ms | iptal yok → çift iptalle değil, iki canlı örnekle |
#   | R3 Train › TRUE MIND | kimlik,sayac (+ senaryo) | fetchEquippedItems cagri 2 · activity dogum 1 | cagri 4 → sebep ortak yolda (NavigationStack/TabView/AnyView); sıradaki ablation AnyView'siz icerik |
#   | R4 Pro › ACTIVITY | kimlik,sayac (Blok 371–375: SK_K4_USTCAM_DUZ build; 381'den beri b0 = O1 ürünü) | fetchEquippedItems cagri 2 · LFA yayin 5 · activity dogum 1; Activity hang farkı = ikinci ağacın payı | cagri 4 kalırsa O1 elenir |
#   Kayıt yoksa ("activity dogum []" ya da satır yok) → ÖLÇÜLEMEDİ, "0" değil.
#   2 koşu × EN/TR; tek koşu yön gösterir, karar vermez.
# ═══════════════════════════════════════════════════════════════════════════
set -uo pipefail
export DEVELOPER_DIR=${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}
XTR="${1:?xctestrun yolu}"; OUT="${2:?çıkış klasörü}"; ETIKET="${3:?etiket}"
SIM="${CHW_SIM:?CHW_SIM=<udid> gerekli}"
mkdir -p "$OUT/kare"
LOG="$OUT/$ETIKET.log"

# Blok 263 dersi: kapı yalnız başta değil HER DİL öncesi (EN koşusu load
# 181'de çöktü: XCUITest ilk sürüklemede düştü, 308 s). Üst sınır 90 dk;
# aşarsa "ÖLÇÜLEMEDİ (load X)" yazılır ve o dil atlanır.
# Blok 397: kapı ortamla sıkılaşır (varsayılan aynen): `SK_YUK_ESIK` (40) ·
# `SK_YUK_PENCERE` (1 = 1 dk load, 5 = 5 dk load) · `SK_SAGLIK_URL` verilirse
# API `/health` < 0,5 sn + `"db":"ok"` + `"redis":true` de şart.
yuk_kapisi() {
  local i alan saglik; alan=2; [ "${SK_YUK_PENCERE:-1}" = 5 ] && alan=3
  for i in $(seq 1 90); do
    # Blok 365: asılı `xcodebuild -runFirstLaunch` (yönetici parolası bekleyen,
    # %0 CPU) derleme yükü değildir; yalnız gerçek xcodebuild sayılır.
    L=$(sysctl -n vm.loadavg | awk -v a="$alan" '{print int($a)}'); X=$(ps -Ao command= | awk '$1 ~ /(^|\/)xcodebuild$/ && !/-runFirstLaunch/' | wc -l | tr -d ' ')
    saglik=ok
    if [ -n "${SK_SAGLIK_URL:-}" ]; then
      saglik=$(curl -s -m 2 -o "$OUT/.saglik.json" -w '%{time_total}' "$SK_SAGLIK_URL" 2>/dev/null | awk '{print ($1 < 0.5) ? "ok" : "yavas " $1}')
      grep -q '"db":"ok"' "$OUT/.saglik.json" 2>/dev/null && grep -q '"redis":true' "$OUT/.saglik.json" 2>/dev/null || saglik="bozuk ($saglik)"
    fi
    [ "$L" -lt "${SK_YUK_ESIK:-40}" ] && [ "$X" -lt 3 ] && [ "$saglik" = ok ] && return 0
    echo "yük kapısı: load=$L xcodebuild=$X sağlık=$saglik — 60 s" ; sleep 60
  done
  return 1
}
yuk_kapisi || { echo "🔴 yük kapısı 90 dk açılmadı — ÖLÇÜLEMEDİ (load $L)"; exit 1; }

# Blok 365: `xcrun simctl` sarmalayıcısı CoreSimulator sürümü beklenenden eskiyse
# her çağrıda `xcodebuild -runFirstLaunch` koşturur; o kurulum yönetici parolası
# isteyince çağrı süresiz asılır (10-16 ölçüldü: `terminate` 24 dk). `SK_SIMCTL`
# verilirse doğrudan o ikili çağrılır (ör. CoreSimulator'ın kendi `simctl`'i);
# verilmezse davranış aynen (xcrun üzerinden).
simctl_() { if [ -n "${SK_SIMCTL:-}" ]; then "$SK_SIMCTL" "$@"; else xcrun simctl "$@"; fi; }

simctl_ boot "$SIM" >/dev/null 2>&1 || true
simctl_ bootstatus "$SIM" -b >/dev/null 2>&1
echo "sim $SIM · başla $(date +%T) · $(uptime | sed 's/.*load/load/')" | tee "$LOG"

uygulama_pid() {
  simctl_ spawn "$SIM" launchctl list 2>/dev/null | awk '/UIKitApplication:com\.pcs\.cryptohighway\[/ && $1 ~ /^[0-9]+$/ {print $1; exit}'
}

# ── Blok 301: iz kipi ─────────────────────────────────────────────────────
#   SK_IZ_MODU=zaman  (varsayılan) 219/263: Time Profiler + Hangs, açılıştan
#                     test sonuna (`--attach`).
#   SK_IZ_MODU=sistem 301: Thread Activity + System Call Trace + Virtual
#                     Memory Trace + Time Profiler + Hangs (`--attach`; sim'de
#                     'System Trace' şablonu --attach KABUL ETMİYOR, ölçüldü:
#                     "Cannot find process for provided pid"; --all-processes
#                     4 s = 833 MB → pencere şart). Kayıt testin
#                     `SK_IZ_TETIK` damgasında başlar (xctrace ~3 s'de
#                     kaydeder; ölçüldü), `SK_IZ_DUR` damgasında SIGINT ile
#                     biter; üst sınır SK_IZ_SURE s. Damga kaynağı test'in
#                     yazdığı `$OUT/kare/<dil>-damga.txt` (xcodebuild günlüğü
#                     tamponlu). Okuyucu `sistem-izi-oku.py` (+ 263 okuyucusu
#                     aynı izde Hangs/semboller için).
#   SK_IZ_MODU=hafif  397: sistem kipinin AYNI penceresi (tetik → dur, üst sınır),
#                     ama yalnız Time Profiler + Hangs (371 HANG.md önerisi: sistem
#                     kipinde xctrace 3 dilin 1'inde bozuluyor, kayıt 1,3 GB). Okuyucu
#                     `kaydirma-trace-oku.py`; `sistem-izi-oku.py` koşulmaz.
IZ_MODU="${SK_IZ_MODU:-zaman}"
# Blok 371: R3 kontrol senaryosu (`TEST_RUNNER_SK_K4_SENARYO=train-truemind`) Pro'ya
# hiç gitmez → varsayılan pencere onun damgaları; senaryo yoksa varsayılan aynen.
if [ "${TEST_RUNNER_SK_K4_SENARYO:-}" = train-truemind ]; then
  IZ_TETIK="${SK_IZ_TETIK:-train-lessons-dokun-son}"
  IZ_DUR="${SK_IZ_DUR:-train-truemind-dokun-son}"
else
  IZ_TETIK="${SK_IZ_TETIK:-dunya-fun-dokun-son}"
  IZ_DUR="${SK_IZ_DUR:-pro-activity-dokun-son}"
fi
IZ_SURE="${SK_IZ_SURE:-120}"
case "$IZ_MODU" in zaman|sistem|hafif) ;; *) echo "🔴 SK_IZ_MODU='$IZ_MODU' (zaman|sistem|hafif)"; exit 2;; esac
echo "iz kipi $IZ_MODU$( [ "$IZ_MODU" != zaman ] && echo " · tetik $IZ_TETIK → dur $IZ_DUR · üst sınır ${IZ_SURE}s")" | tee -a "$LOG"

damga_var() { # $1 damga dosyası · $2 adım adı
  [ -f "$1" ] && grep -q " $2 t=" "$1"
}

# Blok 371: K4 anahtarı verilmişse uygulamanın sayaç dosyasında bu koşuya düşen
# satırlar ayrıca alınır. Blok 390: dosya `get_app_container` ile değil cihazın veri
# ağacında `find` ile bulunur (Xcode 27.1'de sim test sonunda kapanınca 405 veriyordu)
# ve koşunun satırları koşu öncesi anlık görüntüyle FARKLA ayrılır (kapsayıcı UUID'si
# değişse de) — `scripts/k4-sayac.sh`. Anahtar yoksa hiçbir şey okunmaz (varsayılan aynen).
. "$(dirname "$0")/k4-sayac.sh"
k4_al() {
  [ -n "${TEST_RUNNER_SK_K4:-}" ] || return 0
  local once="$OUT/.k4-once-$DIL.txt" n
  if [ -d "$(k4_veri_koku)/Containers/Data/Application" ] && [ -f "$once" ]; then
    k4_fark "$once" > "$OUT/$ETIKET-$DIL-sk-k4.txt"
    n=$(wc -l < "$OUT/$ETIKET-$DIL-sk-k4.txt" | tr -d ' ')
    echo "$DIL K4 satırları: $n → $ETIKET-$DIL-sk-k4.txt" | tee -a "$LOG"
    [ "$n" -gt 0 ] || echo "🔴 $DIL K4 bu koşuda satır yazılmadı — ÖLÇÜLEMEDİ" | tee -a "$LOG"
    cat "$OUT/$ETIKET-$DIL-sk-k4.txt" >> "$LOG"
  else
    echo "🔴 $DIL K4 sayaç ağacı (cihaz veri kökü › Containers/Data/Application) ya da koşu öncesi görüntü yok — ÖLÇÜLEMEDİ" | tee -a "$LOG"
  fi
  rm -f "$once"
}

for DIL in EN TR; do
  IZ="$OUT/$ETIKET-$DIL.trace"; rm -rf "$IZ"
  dil=$(echo "$DIL" | tr 'A-Z' 'a-z'); DAMGA_DOSYASI="$OUT/kare/$dil-damga.txt"; rm -f "$DAMGA_DOSYASI"
  [ -n "${TEST_RUNNER_SK_K4:-}" ] && k4_once "$OUT/.k4-once-$DIL.txt"
  yuk_kapisi || { echo "🔴 $DIL: yük kapısı 90 dk açılmadı — ÖLÇÜLEMEDİ (load $L)" | tee -a "$LOG"; continue; }
  simctl_ terminate "$SIM" com.pcs.cryptohighway >/dev/null 2>&1
  TEST_RUNNER_SK_KARE_DIZIN="$OUT/kare" perl -e 'alarm 1400; exec @ARGV' \
    xcodebuild test-without-building -xctestrun "$XTR" -destination "id=$SIM" \
    -only-testing:CryptoHighwayUITests/Kaydirma219Olcum/testKaydirma$DIL > "$OUT/$ETIKET-$DIL-test.log" 2>&1 &
  TPID=$!
  # Uygulama açılır açılmaz (test 20 s kökü bekler) PID'ine bağlan.
  APID=""; for _ in $(seq 1 180); do APID=$(uygulama_pid); [ -n "$APID" ] && break; sleep 1; done
  if [ -z "$APID" ]; then
    echo "🔴 $DIL: uygulama PID'i yok — ÖLÇÜLEMEDİ" | tee -a "$LOG"; wait "$TPID"; continue
  fi
  if [ "$IZ_MODU" = sistem ] || [ "$IZ_MODU" = hafif ]; then
    # Tetik damgasını bekle (test bitti ya da 20 dk → ölçülemedi).
    TETIKLENDI=0
    for _ in $(seq 1 1200); do
      damga_var "$DAMGA_DOSYASI" "$IZ_TETIK" && { TETIKLENDI=1; break; }
      kill -0 "$TPID" 2>/dev/null || break
      sleep 1
    done
    if [ "$TETIKLENDI" != 1 ]; then
      echo "🔴 $DIL: tetik damgası '$IZ_TETIK' gelmedi — ÖLÇÜLEMEDİ (damga dosyası $( [ -f "$DAMGA_DOSYASI" ] && wc -l < "$DAMGA_DOSYASI" || echo yok) satır)" | tee -a "$LOG"
      wait "$TPID"; grep -E 'Test Case .*(passed|failed)' "$OUT/$ETIKET-$DIL-test.log" | tee -a "$LOG"; continue
    fi
    if [ "$IZ_MODU" = hafif ]; then
      xcrun xctrace record --instrument 'Time Profiler' --instrument 'Hangs' \
        --device "$SIM" --attach "$APID" --time-limit "${IZ_SURE}s" --output "$IZ" >> "$LOG" 2>&1 &
    else
    xcrun xctrace record --instrument 'Thread Activity' --instrument 'System Call Trace' \
      --instrument 'Virtual Memory Trace' --instrument 'Time Profiler' --instrument 'Hangs' \
      --device "$SIM" --attach "$APID" --time-limit "${IZ_SURE}s" --output "$IZ" >> "$LOG" 2>&1 &
    fi
    XPID=$!
    echo "── $DIL · uygulama pid $APID · xctrace($IZ_MODU) pid $XPID · tetik $(date +%T) · test pid $TPID · $(uptime | sed 's/.*load/load/')" | tee -a "$LOG"
    # Dur damgası, testin bitişi ya da üst sınır: hangisi önce.
    for _ in $(seq 1 "$IZ_SURE"); do
      damga_var "$DAMGA_DOSYASI" "$IZ_DUR" && { echo "$DIL dur damgası '$IZ_DUR' $(date +%T)" | tee -a "$LOG"; break; }
      kill -0 "$TPID" 2>/dev/null || break
      kill -0 "$XPID" 2>/dev/null || break
      sleep 1
    done
    kill -INT "$XPID" 2>/dev/null
    # Kayıt yazımı uzun: 42 s pencere = 1,3 GB, SIGINT sonrası 120 s'de bitmedi
    # ve KILL izi bozdu ("instrument run data is missing"; koşu 1 EN, ölçüldü).
    # Üst sınır SK_IZ_KAYIT_BEKLE s (varsayılan 900).
    KAYIT_BEKLE="${SK_IZ_KAYIT_BEKLE:-900}"
    for _ in $(seq 1 "$KAYIT_BEKLE"); do kill -0 "$XPID" 2>/dev/null || break; sleep 1; done
    if kill -0 "$XPID" 2>/dev/null; then
      echo "🔴 $DIL xctrace SIGINT'e $KAYIT_BEKLE s'de yanıt vermedi — KILL (kendi pid $XPID); iz BOZUK sayılır" | tee -a "$LOG"
      kill -KILL "$XPID" 2>/dev/null
    fi
    wait "$XPID"; echo "$DIL xctrace çıkış $? · iz $( [ -d "$IZ" ] && du -sh "$IZ" | cut -f1 || echo 'YOK — ÖLÇÜLEMEDİ') · $(date +%T)" | tee -a "$LOG"
    wait "$TPID"; echo "$DIL test çıkış $? · $(date +%T) · $(uptime | sed 's/.*load/load/')" | tee -a "$LOG"
    grep '=== KAYDIRMA219' "$OUT/$ETIKET-$DIL-test.log" > "$OUT/$ETIKET-$DIL-damga.txt"
    [ -s "$OUT/$ETIKET-$DIL-damga.txt" ] || cp "$DAMGA_DOSYASI" "$OUT/$ETIKET-$DIL-damga.txt" 2>/dev/null
    grep -E 'Test Case .*(passed|failed)' "$OUT/$ETIKET-$DIL-test.log" | tee -a "$LOG"
    k4_al
    continue
  fi
  xcrun xctrace record --template 'Time Profiler' --device "$SIM" --attach "$APID" \
    --time-limit 1200s --output "$IZ" >> "$LOG" 2>&1 &
  XPID=$!
  echo "── $DIL · uygulama pid $APID · xctrace pid $XPID · test pid $TPID · $(uptime | sed 's/.*load/load/')" | tee -a "$LOG"
  wait "$TPID"; echo "$DIL test çıkış $? · $(date +%T) · $(uptime | sed 's/.*load/load/')" | tee -a "$LOG"
  kill -INT "$XPID" 2>/dev/null
  for _ in $(seq 1 120); do kill -0 "$XPID" 2>/dev/null || break; sleep 1; done
  if kill -0 "$XPID" 2>/dev/null; then
    echo "🔴 $DIL xctrace SIGINT'e 120 s'de yanıt vermedi — KILL (kendi pid $XPID); iz eksik olabilir" | tee -a "$LOG"
    kill -KILL "$XPID" 2>/dev/null
  fi
  wait "$XPID"
  echo "$DIL xctrace çıkış $? · iz $( [ -d "$IZ" ] && echo var || echo 'YOK — ÖLÇÜLEMEDİ')" | tee -a "$LOG"
  grep '=== KAYDIRMA219' "$OUT/$ETIKET-$DIL-test.log" > "$OUT/$ETIKET-$DIL-damga.txt"
  grep -E 'Test Case .*(passed|failed)' "$OUT/$ETIKET-$DIL-test.log" | tee -a "$LOG"
  k4_al
done

for DIL in EN TR; do
  [ -d "$OUT/$ETIKET-$DIL.trace" ] || continue
  python3 "$(dirname "$0")/kaydirma-trace-oku.py" "$OUT/$ETIKET-$DIL.trace" "$OUT/$ETIKET-$DIL-damga.txt" | tee -a "$LOG"
  # Blok 301: sistem kipinde ana thread'in beklediği (durum · syscall · sayfa hatası)
  [ "$IZ_MODU" = sistem ] && python3 "$(dirname "$0")/sistem-izi-oku.py" "$OUT/$ETIKET-$DIL.trace" "$OUT/$ETIKET-$DIL-damga.txt" | tee -a "$LOG"
done

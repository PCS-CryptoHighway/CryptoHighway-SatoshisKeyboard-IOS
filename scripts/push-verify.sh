#!/usr/bin/env bash
#
# ═════════════════════════════════════════════════════════════════════════════
# push-verify.sh — iOS DEPOSUNUN PUSH DOĞRULAMA KAPISI                (PK-surec-20)
# ═════════════════════════════════════════════════════════════════════════════
#
# ── KUSUR NEYDİ ──────────────────────────────────────────────────────────────
# Bu depoda "PUSH OK" ÖLÇÜLMEDEN yazılabiliyordu. iOS deposu `main` dalında
# DEĞİL — bu satır yazılırken `feat/simulated-framing-compliance` üzerinde.
# Böyle bir depoda `git push origin main` ÇALIŞAN ama HİÇBİR ŞEY GÖNDERMEYEN
# bir komuttur: yerel `main` uzaktakiyle zaten aynı olduğu için git
# "Everything up-to-date" der ve **exit 0** döner.
#
# ── NASIL GÖRÜNÜYORDU ────────────────────────────────────────────────────────
# Kabukta yemyeşil bir `git push`, raporda "PUSH OK" satırı — ve uzakta olmayan
# commit'ler. Aracın BAŞARISIZLIĞI başarısıyla AYNI ŞEKLE sahipti. Bu sınıf bu
# depoda bir kez 22 commit'i sessizce yerelde bıraktı.
#
# ── NEDEN BU ÇÖZÜM ───────────────────────────────────────────────────────────
#  1) DAL ADI SABİTLENMEZ. `D="$(git rev-parse --abbrev-ref HEAD)"` ile okunur,
#     push `HEAD`e yapılır — `main` literali bu dosyada YOKTUR. Sabitlenen bir
#     dal adı, kapının kendisini yukarıdaki NO-OP tuzağına geri sokardı.
#  2) HÜKÜM PUSH'UN ÇIKIŞ KODUNDAN OKUNMAZ. Push'tan sonra uzak referans AÇIK
#     REFSPEC'le TAZELENİR ve hüküm `git rev-list --count origin/$D..HEAD`
#     sayısından okunur. Böylece kapı KENDİ KURULUMUNU ölçmez: `--dry-run` ile
#     koşulduğunda push yine exit 0 döner ama ÖLÇÜM 1+ commit görür ve kapı
#     KIRMIZI yanar. İki koşuda push'un çıkış kodu AYNI, hüküm FARKLIDIR —
#     mutasyon kanıtı budur.
#  3) ÖLÇÜLEMEDİ ≠ TEMİZ. Uzak dal hiç yoksa ya da sayaç sayı döndürmezse betik
#     0 VARSAYMAZ; "ÖLÇÜLEMEDİ" basıp exit 1 verir. Boş çıktıyı "temiz" saymak
#     bu depodaki vakum sınıfının ta kendisidir.
#  4) BORU YOK. Hükmü taşıyan hiçbir komut `| head` / `| tail` ardına konmaz —
#     öyle bir boruda `$?` boru sonunun çıkış kodudur, komutun değil.
#
# ── NEDEN emsal `deploy-prod.sh` DEĞİL ───────────────────────────────────────
# Bu kapının emsali olarak sunucudaki `scripts/deploy-prod.sh` gösterilmişti;
# ÖLÇÜLDÜ ve o dosya 2026-08-22'de MÜHÜRLENDİ — içindeki `rev-list` ölçümü
# git blob 6e6b4cd'ye taşındı. Sunucu deposunda bugün `rev-list` 0 isabet
# veriyor. Yani kapı orada da YOK; bu dosya kopya değil, sınıfın ilk uygulaması.
#
# ── KULLANIM ─────────────────────────────────────────────────────────────────
#   bash scripts/push-verify.sh              # push et + doğrula (KANONİK)
#   bash scripts/push-verify.sh --dry-run    # push GÖNDERMEZ, kapıyı sınar (MUTASYON)
#   bash scripts/push-verify.sh --no-push    # hiç push etmez, yalnız ÖLÇER (ön uçuş)
#   bash scripts/push-verify.sh --help
#
# Çıkış kodları:  0 = uzakta, ölçüldü · 1 = yerelde kaldı VEYA ÖLÇÜLEMEDİ · 2 = kullanım hatası
#
# ⚠ TESLİM RİTÜELİ: `scripts/testflight.sh` ve `scripts/device-deploy.sh`
#   ÖNCESİNDE koşulur. Bir build'in kaynağı uzakta yoksa o build kanıtsızdır.
# ═════════════════════════════════════════════════════════════════════════════

set -uo pipefail
# NOT: `-e` bilerek KAPALI. Push'un başarısızlığı betiği ÖLDÜRMEMELİ — hüküm
# push'tan sonra yapılan ÖLÇÜMDEN gelir; erken çıkarsak push'un çıkış koduna
# çapalanmış olurduk (tam da kaçındığımız kusur).

REMOTE="origin"
MOD_PUSH="gercek"   # gercek | dry-run | yok

kullanim() {
  echo "kullanım: bash scripts/push-verify.sh [--dry-run | --no-push | --help]"
  echo "  (varsayılan)  git push $REMOTE HEAD  + tazelenmiş uzak referanstan ölçüm"
  echo "  --dry-run     push GÖNDERMEZ (git push --dry-run); kapının kendisini sınar"
  echo "  --no-push     hiç push etmez; yalnız bugünkü mesafeyi ölçer"
}

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) MOD_PUSH="dry-run" ;;
    --no-push) MOD_PUSH="yok" ;;
    -h|--help) kullanim; exit 0 ;;
    *) echo "🔴 bilinmeyen argüman: $1" >&2; kullanim >&2; exit 2 ;;
  esac
  shift
done

# ── 0) Depo var mı ───────────────────────────────────────────────────────────
if ! git rev-parse --show-toplevel >/dev/null 2>&1; then
  echo "🔴 ÖLÇÜLEMEDİ — burası bir git deposu değil ($(pwd))." >&2
  exit 1
fi
cd "$(git rev-parse --show-toplevel)" || exit 1

# ── 1) Dal adı KODDAN DEĞİL DEPODAN okunur ───────────────────────────────────
D="$(git rev-parse --abbrev-ref HEAD 2>/dev/null || true)"
if [ -z "$D" ] || [ "$D" = "HEAD" ]; then
  # Detached HEAD: gönderilecek bir dal YOK. Sessiz 0 vermek, hiç push
  # edilmemiş bir çalışmayı "uzakta" saymak olurdu.
  echo "🔴 ÖLÇÜLEMEDİ — HEAD bir dala bağlı değil (detached HEAD)." >&2
  exit 1
fi

YEREL_SHA="$(git rev-parse HEAD)"
echo "── PUSH DOĞRULAMA ──────────────────────────────────────────────"
echo "   depo : $(git rev-parse --show-toplevel)"
echo "   dal  : $D            ← sabit değil, HEAD'den okundu"
echo "   HEAD : $YEREL_SHA"

# ── 1b) Kirli ağaç: UYARI, hüküm DEĞİL ───────────────────────────────────────
# Bilerek exit 1 DEĞİL: bu depoda aynı anda birden çok oturum çalışabiliyor ve
# kapı BAŞKASININ yarım işini kendi hükmü sanmamalı. Ama sessiz de kalmamalı —
# commit'lenmemiş bir değişiklik AHEAD=0 iken bile "uzakta" değildir.
KIRLI="$(git status --porcelain 2>/dev/null || true)"
if [ -n "$KIRLI" ]; then
  KIRLI_SAYI="$(printf '%s\n' "$KIRLI" | wc -l | tr -d ' ')"
  echo "   ⚠ UYARI: çalışma ağacında commit'lenmemiş $KIRLI_SAYI kalem var —"
  echo "     bu kapı YALNIZ commit'lenmiş işi ölçer, o kalemler uzakta DEĞİL."
fi

# ── 2) Push — çıkış kodu YALNIZ tanıktır, hüküm değildir ─────────────────────
PUSH_RC="yok"
case "$MOD_PUSH" in
  gercek)
    echo "→ git push $REMOTE HEAD"
    PUSH_RC=0
    git push "$REMOTE" HEAD || PUSH_RC=$?
    ;;
  dry-run)
    echo "→ git push --dry-run $REMOTE HEAD   (MUTASYON MODU — hiçbir şey göndermez)"
    PUSH_RC=0
    git push --dry-run "$REMOTE" HEAD || PUSH_RC=$?
    ;;
  yok)
    echo "→ push ATLANDI (--no-push) — yalnız ölçüm"
    ;;
esac
echo "   push çıkış kodu: $PUSH_RC   ← HÜKÜM BU SAYIDAN OKUNMAZ"

# ── 3) Uzak referansı TAZELE (açık refspec) ──────────────────────────────────
# `git fetch origin "$D"` kısayolu bazı yapılandırmalarda refs/remotes/origin/$D
# referansını GÜNCELLEMEZ; o zaman bir sonraki rev-list BAYAT referansı okur ve
# gerçekte gönderilmemiş bir dal "0 commit ileri" görünür. Açık refspec bu sessiz
# bayatlığı kapatır.
FETCH_RC=0
git fetch "$REMOTE" "+refs/heads/$D:refs/remotes/$REMOTE/$D" 2>&1 || FETCH_RC=$?

# ── 4) VAKUM KAPISI: uzak dal gerçekten var mı ───────────────────────────────
if [ "$FETCH_RC" -ne 0 ] || ! git rev-parse --verify --quiet "refs/remotes/$REMOTE/$D" >/dev/null; then
  echo "🔴 ÖLÇÜLEMEDİ — uzakta '$REMOTE/$D' diye bir dal YOK (fetch rc=$FETCH_RC)."
  echo "   Bu, 'temiz' DEĞİLDİR: karşılaştıracak referans olmadığı için mesafe"
  echo "   hesaplanamadı. Sessiz 0 vermek, hiç gönderilmemiş bir dalı"
  echo "   'uzakta' saymak olurdu."
  exit 1
fi

# ── 5) ÖLÇÜM — hüküm buradan doğar ───────────────────────────────────────────
AHEAD="$(git rev-list --count "refs/remotes/$REMOTE/$D..HEAD" 2>/dev/null || true)"
case "$AHEAD" in
  ''|*[!0-9]*)
    # rev-list boş/çöp döndürdüyse bu bir SAYI DEĞİLDİR. `[ "" -ne 0 ]` kabuğa
    # göre hata verir ya da 0 gibi davranır — ikisi de sessiz yeşil üretir.
    echo "🔴 ÖLÇÜLEMEDİ — rev-list bir sayı döndürmedi (dönen değer: '$AHEAD')."
    exit 1
    ;;
esac
BEHIND="$(git rev-list --count "HEAD..refs/remotes/$REMOTE/$D" 2>/dev/null || true)"
case "$BEHIND" in ''|*[!0-9]*) BEHIND="?" ;; esac

UZAK_SHA="$(git rev-parse "refs/remotes/$REMOTE/$D")"
echo "   $REMOTE/$D : $UZAK_SHA   (tazelendi)"
echo "   ileri: $AHEAD  ·  geri: $BEHIND"

if [ "$AHEAD" -ne 0 ]; then
  echo "🔴 PUSH DOĞRULANMADI — $AHEAD commit hâlâ YALNIZ YERELDE."
  echo "   'PUSH OK' YAZILAMAZ."
  exit 1
fi

echo "✅ PUSH DOĞRULANDI — HEAD ile $REMOTE/$D aynı noktada ($YEREL_SHA)."
exit 0

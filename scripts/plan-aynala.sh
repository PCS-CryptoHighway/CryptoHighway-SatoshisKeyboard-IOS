#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════
# PLAN AYNASI — ~/.claude/plans'ı depoya YEDEK olarak kopyalar (2026-09-15)
# ═══════════════════════════════════════════════════════════════════════════
#
# NİYE: `~/.claude/plans` 931+ hükmü, PLAN.md'yi ve fazları taşıyor ama
# UZAK SUNUCUSU YOK — tek diskte tek kopya. Bu depo GitHub'a gidiyor.
# Ayna, o bilgiyi makine dışına çıkarır.
#
# 🔴 BU BİR YEDEKTİR, KAYNAK DEĞİLDİR.
#    Kaynak DAİMA `~/.claude/plans`. Buradaki dosyalar ELLE DÜZENLENMEZ —
#    düzenlenirse bir sonraki aynalama onları EZER. Hüküm defterinin
#    başlığındaki kural burada da geçerli: *"kopya bir gün ayrışır"*.
#    Ayrışmasın diye ayna TEK YÖNLÜDÜR ve her koşuda tamamen yenilenir.
#
# NE KOPYALANMAZ: `.git` (deponun kendi deposu) · `__pycache__` · `.DS_Store`
# ═══════════════════════════════════════════════════════════════════════════
set -e
KAYNAK="$HOME/.claude/plans"
HEDEF="$(cd "$(dirname "$0")/.." && pwd)/Yedek/plans-aynasi"

if [ ! -d "$KAYNAK" ]; then
  echo "🔴 KAYNAK YOK: $KAYNAK"
  echo "   Bu bir 'yedek güncel' DEĞİL bir ÖLÇEMEYİŞTİR."
  exit 1
fi

ONCE=$(find "$HEDEF" -type f 2>/dev/null | wc -l | tr -d ' ')
mkdir -p "$HEDEF"
rsync -a --delete \
  --exclude '.git/' --exclude '__pycache__/' --exclude '.DS_Store' \
  "$KAYNAK"/ "$HEDEF"/

SONRA=$(find "$HEDEF" -type f | wc -l | tr -d ' ')
BOY=$(du -sh "$HEDEF" | awk '{print $1}')

# VAKUM KAPISI: rsync sessizce hiçbir şey kopyalamamış olabilir.
if [ "$SONRA" -lt 50 ]; then
  echo "🔴 AYNA BOŞ GÖRÜNÜYOR ($SONRA dosya) — bu bir başarı DEĞİLDİR."
  exit 1
fi

# Hüküm defteri aynada GERÇEKTEN var mı (adı değil, satır sayısı):
D="$HEDEF/defter-hukumleri.jsonl"
if [ ! -f "$D" ]; then
  echo "🔴 HÜKÜM DEFTERİ AYNADA YOK — aynanın tek işi buydu."
  exit 1
fi
HUKUM=$(wc -l < "$D" | tr -d ' ')
KAYNAK_HUKUM=$(wc -l < "$KAYNAK/defter-hukumleri.jsonl" | tr -d ' ')
if [ "$HUKUM" != "$KAYNAK_HUKUM" ]; then
  echo "🔴 HÜKÜM SAYISI TUTMUYOR: ayna $HUKUM ↔ kaynak $KAYNAK_HUKUM"
  exit 1
fi

echo "✅ PLAN AYNASI TAZE"
echo "   $ONCE → $SONRA dosya · $BOY"
echo "   hüküm defteri: $HUKUM hüküm (kaynakla birebir)"
echo "   ⓘ Kaynak $KAYNAK — ayna ELLE DÜZENLENMEZ."

# ─────────────────────────────────────────────────────────────────────────────
# İKİNCİ AYNA — HAFIZA (134 not, 1 MB altı)
# Konuşma kayıtları (3917 .jsonl, 3,8 GB) KOPYALANMAZ: onlar benim çalışma
# belleğim, Reader'ın okuduğu bilgi değil ve depoyu şişirirler.
# ─────────────────────────────────────────────────────────────────────────────
HKAYNAK="$HOME/.claude/projects/-Users-ustareader-Documents-CryptoH1-CryptoHighwayServer/memory"
HHEDEF="$(cd "$(dirname "$0")/.." && pwd)/Yedek/hafiza-aynasi"

if [ ! -d "$HKAYNAK" ]; then
  echo "🔴 HAFIZA KAYNAĞI YOK: $HKAYNAK — ÖLÇEMEYİŞ, 'yedek yok' değil."
  exit 1
fi

mkdir -p "$HHEDEF"
rsync -a --delete --include '*.md' --exclude '*' "$HKAYNAK"/ "$HHEDEF"/

HN=$(find "$HHEDEF" -name '*.md' | wc -l | tr -d ' ')
HK=$(find "$HKAYNAK" -name '*.md' | wc -l | tr -d ' ')
if [ "$HN" != "$HK" ] || [ "$HN" -lt 50 ]; then
  echo "🔴 HAFIZA AYNASI TUTMUYOR: ayna $HN ↔ kaynak $HK"
  exit 1
fi
if [ ! -f "$HHEDEF/MEMORY.md" ]; then
  echo "🔴 MEMORY.md AYNADA YOK — indeks olmadan 134 not okunamaz."
  exit 1
fi
echo "✅ HAFIZA AYNASI TAZE — $HN not (kaynakla birebir) · $(du -sh "$HHEDEF" | awk '{print $1}')"
echo "   ⓘ Konuşma kayıtları kasten kopyalanmadı (3,8 GB, Reader'ın okuduğu bilgi değil)."

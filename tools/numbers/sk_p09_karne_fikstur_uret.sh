#!/bin/bash
# sk_p09_karne_fikstur_uret — `sk_p09_karne_fikstur.json`u Server'ın kendi P09 karnesinden yeniden üretir (denetim Z7).
# Kullanım: bash tools/numbers/sk_p09_karne_fikstur_uret.sh [SERVER_KÖKÜ]   (varsayılan: sunucu köprüsünün kökü)
# Server `tests/sk/`e GEÇİCİ kopya koyar, `npm run -s test:file` ile koşar (test DB kilidi Server betiğinin), kopyayı siler.
# Nöbet değildir. Server tam süiti koşarken çalıştırma (ORKESTRA-SERVER-SUIT-KILIDI).
set -euo pipefail
BURASI="$(cd "$(dirname "$0")" && pwd)"
SUNUCU="${1:-$(python3 -c "import sys; sys.path.insert(0, '$BURASI/../ortak'); from sunucu_kok import ortak_kok; print(ortak_kok())")}"
GECICI="$SUNUCU/tests/sk/zz-sk-p09-karne-fikstur-gecici.test.ts"
trap 'rm -f "$GECICI"' EXIT
cp "$BURASI/sk_p09_karne_fikstur_uret.test.ts" "$GECICI"
( cd "$SUNUCU" && SK_P09_CIKTI="$BURASI/sk_p09_karne_fikstur.json" SK_P09_SUNUCU="$(git rev-parse --short=8 HEAD)" \
    npm run -s test:file -- tests/sk/zz-sk-p09-karne-fikstur-gecici.test.ts )
echo "yazıldı: $BURASI/sk_p09_karne_fikstur.json"

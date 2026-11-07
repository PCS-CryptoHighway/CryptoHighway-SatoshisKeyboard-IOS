#!/bin/bash
# sk_p12a_fikstur_uret — `sk_p12a_fikstur.json`u Server'ın kendi P12 önizleme + görünür durum + kapanan elle turundan (I-P12a) yeniden üretir (P11 emsali).
# Kullanım: bash tools/numbers/sk_p12a_fikstur_uret.sh [SERVER_KÖKÜ]   (varsayılan: sunucu köprüsünün kökü)
# Server `tests/sk/`e GEÇİCİ kopya koyar ve siler (Server ağacına kalıcı yazmaz). Üreteç saftır (DB, Redis, ağ yok):
# jest DB'siz, en küçük yapılandırmayla koşar (test DB kilidi ve `.env.test` gerekmez). Nöbet değildir.
set -euo pipefail
BURASI="$(cd "$(dirname "$0")" && pwd)"
SUNUCU="${1:-$(python3 -c "import sys; sys.path.insert(0, '$BURASI/../ortak'); from sunucu_kok import ortak_kok; print(ortak_kok())")}"
GECICI="$SUNUCU/tests/sk/zz-sk-p12a-fikstur-gecici.test.ts"
trap 'rm -f "$GECICI"' EXIT
cp "$BURASI/sk_p12a_fikstur_uret.test.ts" "$GECICI"
( cd "$SUNUCU" && SK_P12A_CIKTI="$BURASI/sk_p12a_fikstur.json" SK_P12A_SUNUCU="$(git rev-parse --short=8 HEAD)" \
    node ./node_modules/jest/bin/jest.js --rootDir . --forceExit --config '{"preset":"ts-jest","testEnvironment":"node","testMatch":["**/zz-sk-p12a-fikstur-gecici.test.ts"]}' \
    tests/sk/zz-sk-p12a-fikstur-gecici.test.ts )
echo "yazıldı: $BURASI/sk_p12a_fikstur.json"

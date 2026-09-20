# ASC App Store ekran görüntüsü yükleyici (6.9" seti).
# Kullanım: scripts/.asc-auth.env yükle, LOC değişkenini hedef lokalizasyon
# id'sine çevir (GET /v1/appStoreVersions/{v}/appStoreVersionLocalizations),
# sonra `python3 scripts/asc-upload-appstore-screens.py`.
# Akış: set yarat → her görsel için reserve → parça PUT → MD5 commit.
# İLK KOŞU 2026-08-14: 6/6 kare en-US setine yüklendi, hepsi COMPLETE.
# Idempotent DEĞİL (set varsa 409) — ikinci koşudan önce mevcut set silinir:
#   DELETE /v1/appScreenshotSets/{id}
# TR seti için: TR UI ile çekilmiş kareler + LOC=tr id (dil karışımı tek
# karede bile YASAK — screenshot-captions.md kuralı).
import os, time, json, hashlib, urllib.request, urllib.error, jwt

KEY = open(os.environ["ASC_KEY_PATH"]).read()
LOC_EN = os.environ.get("ASC_LOC_ID", "3ffcbee7-9745-4631-b402-2650d6aa2a2d")  # hedef lokalizasyon (env ile override)
DIR = os.environ.get("ASC_SHOT_DIR", str(Path.home() / "Documents/CryptoHighwayIOS/AppStoreSubmission/screenshots-6.9"))
FRAMES = ["01-lfa", "02-terminal", "03-p1x", "04-forge", "05-leaderboard", "06-founder"]
DISPLAY = "APP_IPHONE_67"  # ASC 6.9" kareleri (1320x2868) bu sete kabul ediyor

def tok():
    return jwt.encode({"iss": os.environ["ASC_ISSUER_ID"], "iat": int(time.time()),
                       "exp": int(time.time()) + 900, "aud": "appstoreconnect-v1"},
                      KEY, algorithm="ES256", headers={"kid": os.environ["ASC_KEY_ID"]})

def api(method, path, body=None):
    req = urllib.request.Request("https://api.appstoreconnect.apple.com" + path,
        method=method, headers={"Authorization": f"Bearer {tok()}", "Content-Type": "application/json"},
        data=json.dumps(body).encode() if body else None)
    try:
        with urllib.request.urlopen(req) as r:
            return json.load(r) if r.status != 204 else {}
    except urllib.error.HTTPError as e:
        print("HTTP", e.code, e.read().decode()[:500]); raise

# 1) Set yarat
s = api("POST", "/v1/appScreenshotSets", {"data": {
    "type": "appScreenshotSets",
    "attributes": {"screenshotDisplayType": DISPLAY},
    "relationships": {"appStoreVersionLocalization": {"data": {
        "type": "appStoreVersionLocalizations", "id": LOC_EN}}}}})
set_id = s["data"]["id"]
print(f"set yaratıldı: {set_id} ({DISPLAY})")

# 2) Her kare: reserve → PUT parçalar → commit
for name in FRAMES:
    path = f"{DIR}/{name}.png"
    data = open(path, "rb").read()
    r = api("POST", "/v1/appScreenshots", {"data": {
        "type": "appScreenshots",
        "attributes": {"fileName": f"{name}.png", "fileSize": len(data)},
        "relationships": {"appScreenshotSet": {"data": {"type": "appScreenshotSets", "id": set_id}}}}})
    sid = r["data"]["id"]
    ops = r["data"]["attributes"]["uploadOperations"]
    for op in ops:
        chunk = data[op["offset"]: op["offset"] + op["length"]]
        req = urllib.request.Request(op["url"], method=op["method"], data=chunk)
        for h in op.get("requestHeaders", []):
            req.add_header(h["name"], h["value"])
        urllib.request.urlopen(req).read()
    api("PATCH", f"/v1/appScreenshots/{sid}", {"data": {
        "type": "appScreenshots", "id": sid,
        "attributes": {"uploaded": True, "sourceFileChecksum": hashlib.md5(data).hexdigest()}}})
    print(f"  {name}.png yüklendi ({len(data)} B, {len(ops)} parça) · id={sid}")

print("TAMAM — doğrulama ayrı sorguda")

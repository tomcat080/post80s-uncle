#!/bin/bash
set -euo pipefail

OWNER="tomcat080"
REPO="fire-hd8-karnak-backup"
OUT="/Volumes/mac/TARGET-20261126/FireHD8-8th/backup-20261213/github-release"
DATA="/Volumes/mac/TARGET-20261126/FireHD8-8th/backup-20261213/twrp-data-data.tar.gz"
WORK="$OUT/fire-hd8-karnak-workdir-excl-rom-and-data-20261214.tar.gz"
TOKEN="$(printf 'protocol=https\nhost=github.com\n\n' | git credential fill 2>/dev/null | sed -n 's/^password=//p')"
RID="$(python3 - <<'PY'
import json, pathlib
p=pathlib.Path('/Volumes/mac/TARGET-20261126/FireHD8-8th/backup-20261213/github-release/release.json')
print(json.loads(p.read_text())['id'])
PY
)"

delete_existing() {
  local name="$1"
  TOKEN="$TOKEN" OWNER="$OWNER" REPO="$REPO" RID="$RID" NAME="$name" python3 - <<'PY'
import json, os, urllib.request, urllib.error
token=os.environ['TOKEN']; owner=os.environ['OWNER']; repo=os.environ['REPO']; rid=os.environ['RID']; name=os.environ['NAME']
req=urllib.request.Request(f'https://api.github.com/repos/{owner}/{repo}/releases/{rid}', headers={'Authorization':'Bearer '+token,'Accept':'application/vnd.github+json','User-Agent':'doubao-karnak-backup'})
with urllib.request.urlopen(req, timeout=30) as r:
    rel=json.load(r)
for a in rel.get('assets',[]):
    if a.get('name')==name:
        dreq=urllib.request.Request(f"https://api.github.com/repos/{owner}/{repo}/releases/assets/{a['id']}", method='DELETE', headers={'Authorization':'Bearer '+token,'Accept':'application/vnd.github+json','User-Agent':'doubao-karnak-backup'})
        try:
            urllib.request.urlopen(dreq, timeout=30)
            print(f'deleted_existing {name}')
        except urllib.error.HTTPError as e:
            print(f'delete_failed {name} {e.code}')
PY
}

upload() {
  local file="$1" ctype="$2"
  local name
  name="$(basename "$file")"
  echo "[$(date '+%H:%M:%S')] start $name size=$(stat -f %z "$file")"
  delete_existing "$name"
  local encoded
  encoded="$(python3 -c 'import urllib.parse,sys; print(urllib.parse.quote(sys.argv[1]))' "$name")"
  curl -L --fail --retry 2 --connect-timeout 20 --max-time 3600 \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: $ctype" \
    --data-binary @"$file" \
    "https://uploads.github.com/repos/$OWNER/$REPO/releases/$RID/assets?name=$encoded" \
    -o "$OUT/upload-$name.json" \
    -w "[$(date '+%H:%M:%S')] done $name http=%{http_code} uploaded=%{size_upload} speed_Bps=%{speed_upload} time_s=%{time_total}\n"
}

upload "$OUT/SHA256SUMS.release.txt" text/plain
upload "$OUT/SHA256SUMS.source.txt" text/plain
upload "$WORK" application/gzip
upload "$DATA" application/gzip
echo "[$(date '+%H:%M:%S')] all_uploads_complete"

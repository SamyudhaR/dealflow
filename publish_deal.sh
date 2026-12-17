#!/bin/zsh
# Share a deal with every Dealflow widget: copy it into the repo, update deals/index.json, commit, push.
# Usage: ./publish_deal.sh YYYY-MM-DD   (reads ~/Library/Application Support/Dealflow/deals/YYYY-MM-DD.json)
set -e
HERE="${0:A:h}"
ID="$1"
[[ "$ID" =~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' ]] || { echo "usage: $0 YYYY-MM-DD"; exit 1; }
SRC="$HOME/Library/Application Support/Dealflow/deals/$ID.json"
python3 -c "import json,sys; d=json.load(open(sys.argv[1])); assert isinstance(d,dict) and d.get('name')" "$SRC"
cd "$HERE"
git pull -q --rebase
cp "$SRC" "deals/$ID.json"
python3 - <<'PY'
import json, os, re
ids = sorted(f[:-5] for f in os.listdir("deals") if re.fullmatch(r"\d{4}-\d{2}-\d{2}\.json", f))
json.dump(ids, open("deals/index.json", "w"), indent=1)
PY
git add "deals/$ID.json" deals/index.json
NAME=$(python3 -c "import json,sys; print(json.load(open(sys.argv[1]))['name'])" "deals/$ID.json")
LOGIN=$(gh api user --jq .login); UID_=$(gh api user --jq .id)
git -c user.name="$LOGIN" -c user.email="$UID_+$LOGIN@users.noreply.github.com" commit -q -m "Deal for $ID: $NAME"
git push -q
echo "Shared $NAME ($ID) with all Dealflow widgets."

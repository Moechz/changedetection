#!/usr/bin/env bash
# Functional smoke test for the ChangeDetection.io TOS package.
#
# Usage: bash test/smoke.sh http://127.0.0.1:<port>
#
# It exercises the core flow, not just "the port answers":
#   1. the home page renders the watch list;
#   2. the API key is available in Settings (as on a real first install);
#   3. a watch can be created through the upstream API v1;
#   4. the watch is listed by the API;
#   5. it can be deleted again (no state left behind).
#
# Exit code 0 = usable, non-zero = broken. Called by smoke.py with the staging URL.
set -u

BASE="${1:?usage: smoke.sh http://host:port}"
BASE="${BASE%/}"
KEY=""
UUID=""
FAIL=0

say()  { printf '  [smoke] %s\n' "$*"; }
fail() { printf '  [smoke] FAIL: %s\n' "$*"; FAIL=1; }

cleanup() {
    if [ -n "$KEY" ] && [ -n "$UUID" ]; then
        curl -sS -o /dev/null -m 10 -X DELETE \
            -H "x-api-key: $KEY" "$BASE/api/v1/watch/$UUID" >/dev/null 2>&1 || true
    fi
}
trap cleanup EXIT

# 1. Home page ---------------------------------------------------------------
HOME_FILE=$(mktemp)
CODE=$(curl -sS -o "$HOME_FILE" -w '%{http_code}' -m 15 "$BASE/" 2>/dev/null || echo 000)
if [ "$CODE" != "200" ]; then
    fail "home page returned HTTP $CODE"
else
    say "home page HTTP 200"
fi
if grep -qi 'Change Detection' "$HOME_FILE"; then
    say "home page contains the application title"
else
    fail "home page does not look like ChangeDetection.io"
fi
if grep -q 'form/add/quickwatch\|api/v1\|watch-overview\|Change Detection' "$HOME_FILE"; then
    say "home page contains the watch UI"
else
    fail "home page has no watch UI markers"
fi

# 2. API key from Settings ---------------------------------------------------
SETTINGS=$(mktemp)
CODE=$(curl -sS -o "$SETTINGS" -w '%{http_code}' -m 15 "$BASE/settings" 2>/dev/null || echo 000)
if [ "$CODE" != "200" ]; then
    fail "settings page returned HTTP $CODE (cannot read the API key)"
else
    KEY=$(sed -n 's/.*id="api-key"[^>]*>\([a-f0-9]\{32\}\)<.*/\1/p' "$SETTINGS" | head -1)
    if [ -n "$KEY" ]; then
        say "API key found in Settings (${#KEY} hex chars)"
    else
        fail "API key not found in the Settings page"
    fi
fi

# 3. Create a watch through API v1 ------------------------------------------
if [ -n "$KEY" ]; then
    SMOKE_URL="https://example.com/tos-smoke-$(date +%s)-$$"
    CREATE=$(mktemp)
    CODE=$(curl -sS -o "$CREATE" -w '%{http_code}' -m 25 -X POST \
        -H "x-api-key: $KEY" -H 'Content-Type: application/json' \
        --data "{\"url\": \"$SMOKE_URL\"}" \
        "$BASE/api/v1/watch" 2>/dev/null || echo 000)
    case "$CODE" in
        200|201)
            UUID=$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1])).get("uuid",""))' "$CREATE" 2>/dev/null | head -1)
            if [ -n "$UUID" ]; then
                say "created watch $UUID through POST /api/v1/watch"
            else
                fail "create response has no uuid: $(head -c 200 "$CREATE")"
            fi
            ;;
        *)
            fail "POST /api/v1/watch returned HTTP $CODE: $(head -c 200 "$CREATE")"
            ;;
    esac

    # 4. List watches and find it -------------------------------------------
    if [ -n "$UUID" ]; then
        LIST=$(mktemp)
        CODE=$(curl -sS -o "$LIST" -w '%{http_code}' -m 20 \
            -H "x-api-key: $KEY" "$BASE/api/v1/watch" 2>/dev/null || echo 000)
        if [ "$CODE" = "200" ] && python3 - "$LIST" "$UUID" "$SMOKE_URL" <<'PY'
import json, sys
data = json.load(open(sys.argv[1]))
uuid, url = sys.argv[2], sys.argv[3]
ok = uuid in data and data[uuid].get("url") == url
sys.exit(0 if ok else 1)
PY
        then
            say "GET /api/v1/watch lists the new watch"
        else
            fail "GET /api/v1/watch did not list the new watch (HTTP $CODE)"
        fi

        # 5. Delete it ------------------------------------------------------
        CODE=$(curl -sS -o /dev/null -w '%{http_code}' -m 20 -X DELETE \
            -H "x-api-key: $KEY" "$BASE/api/v1/watch/$UUID" 2>/dev/null || echo 000)
        if [ "$CODE" = "204" ] || [ "$CODE" = "200" ]; then
            say "deleted the test watch"
            UUID=""
        else
            fail "DELETE /api/v1/watch/<uuid> returned HTTP $CODE"
        fi
    fi
fi

if [ "$FAIL" -ne 0 ]; then
    say "RESULT: FAIL"
    exit 1
fi
say "RESULT: OK (home page, API key, create/list/delete watch)"
exit 0

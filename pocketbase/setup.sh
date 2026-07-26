#!/bin/bash
# PocketBase setup script for Railway
# Run this after deploying PocketBase to create collections

PB_URL="${PB_URL:-http://localhost:8090}"
ADMIN_EMAIL="${ADMIN_EMAIL:-admin@qma.app}"
ADMIN_PASS="${ADMIN_PASS:-changeme123}"

echo "Setting up PocketBase at $PB_URL"

# 1. Create admin account (first run only)
echo "Creating admin account..."
curl -s -X POST "$PB_URL/api/admins" \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"$ADMIN_EMAIL\",\"password\":\"$ADMIN_PASS\",\"passwordConfirm\":\"$ADMIN_PASS\"}" \
  && echo "" || echo "Admin may already exist (OK)"

# 2. Authenticate as admin
echo "Authenticating..."
TOKEN=$(curl -s -X POST "$PB_URL/api/admins/auth-with-password" \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"$ADMIN_EMAIL\",\"password\":\"$ADMIN_PASS\"}" | \
  python3 -c "import sys,json; print(json.load(sys.stdin).get('token',''))" 2>/dev/null)

if [ -z "$TOKEN" ]; then
  echo "Failed to get admin token"
  exit 1
fi
echo "Authenticated successfully"

# 3. Create collections
echo "Creating collections..."
for collection in $(cat /app/pocketbase/collections.json | python3 -c "
import sys,json
cols = json.load(sys.stdin)
for name, schema in cols.items():
    print(name)
"); do
  echo "Creating $collection..."
  SCHEMA=$(python3 -c "
import sys,json
with open('/app/pocketbase/collections.json') as f:
    cols = json.load(f)
print(json.dumps(cols['$collection']))
")
  curl -s -X POST "$PB_URL/api/collections" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $TOKEN" \
    -d "$SCHEMA" && echo ""
done

echo "Setup complete!"

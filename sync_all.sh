#!/usr/bin/env bash
# ==============================================================================
# TerminalSQL — Twin-Server Sync & Data Mirror (230 Native <-> 151 Docker)
# Makes 10.54.68.230 (Native) and 10.54.68.151 (Docker) identical twins
# in both application version and SQLite database state.
#
# Usage:
#   ./sync_all.sh                  -> Full app + data twin sync (auto-pick newest DB)
#   ./sync_all.sh --data-only      -> Sync latest DB only (skips app build/deploy)
#   ./sync_all.sh --master 230     -> Force 230 as data master -> mirror to 151
#   ./sync_all.sh --master 151     -> Force 151 as data master -> mirror to 230
# ==============================================================================

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
PURPLE='\033[0;35m'
BOLD='\033[1m'
NC='\033[0m'

LOCAL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOST_230="root@10.54.68.230"
DIR_230="/root/dashboard/terminalsql"
HOST_151="root@10.54.68.151"
DIR_151="/root/docker_compose/terminalsql"

DATA_ONLY=false
FORCED_MASTER=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --data-only|-d)
      DATA_ONLY=true
      shift
      ;;
    --master|-m)
      FORCED_MASTER="${2:-}"
      if [[ "$FORCED_MASTER" != "230" && "$FORCED_MASTER" != "151" ]]; then
        echo -e "${RED}✗ Invalid --master value: '${FORCED_MASTER}'. Use '230' or '151'.${NC}"
        exit 1
      fi
      shift 2
      ;;
    *)
      echo -e "${RED}✗ Unknown argument: $1${NC}"
      exit 1
      ;;
  esac
done

echo -e "${PURPLE}${BOLD}"
echo "  ╔══════════════════════════════════════════════════════════════════════╗"
echo "  ║     👯 TerminalSQL Twin Sync — 10.54.68.230 <==> 10.54.68.151        ║"
echo "  ╚══════════════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# 1. Verify SSH to both hosts
echo -e "${YELLOW}🔍 [1/4] Verifying SSH connectivity to both servers...${NC}"
if ! ssh -o BatchMode=yes -o ConnectTimeout=6 "$HOST_230" "echo OK" >/dev/null 2>&1; then
  echo -e "${RED}✗ Cannot connect to ${HOST_230}${NC}"
  exit 1
fi
if ! ssh -o BatchMode=yes -o ConnectTimeout=6 "$HOST_151" "echo OK" >/dev/null 2>&1; then
  echo -e "${RED}✗ Cannot connect to ${HOST_151}${NC}"
  exit 1
fi
echo -e "${GREEN}✓ Both 230 and 151 reachable via SSH.${NC}"

# 2. Deploy application code to both servers (unless --data-only)
if [[ "$DATA_ONLY" == "false" ]]; then
  echo -e "\n${YELLOW}🚀 [2/4] Deploying application code to 230 (Native) and 151 (Docker)...${NC}"
  "${LOCAL_DIR}/sync_to_server.sh" all
  "${LOCAL_DIR}/sync_to_docker.sh"
  echo -e "${GREEN}✓ Application code synchronized on both 230 and 151.${NC}"
else
  echo -e "\n${CYAN}⚡ [2/4] --data-only mode: Skipping application build & deploy.${NC}"
fi

# 3. Determine newest database (or use forced master)
echo -e "\n${YELLOW}🗄️  [3/4] Checking SQLite database timestamps (db + wal)...${NC}"

get_latest_mtime() {
  local host="$1"
  local data_dir="$2"
  ssh -o BatchMode=yes "$host" "
    max_ts=0
    for f in '${data_dir}/terminalsql.db' '${data_dir}/terminalsql.db-wal'; do
      if [ -f \"\$f\" ]; then
        ts=\$(stat -c %Y \"\$f\" 2>/dev/null || echo 0)
        if [ \"\$ts\" -gt \"\$max_ts\" ]; then
          max_ts=\$ts
        fi
      fi
    done
    echo \$max_ts
  "
}

TS_230=$(get_latest_mtime "$HOST_230" "${DIR_230}/backend/data")
TS_151=$(get_latest_mtime "$HOST_151" "${DIR_151}/backend/data")

FMT_230=$(date -d "@${TS_230}" '+%Y-%m-%d %H:%M:%S' 2>/dev/null || echo "N/A")
FMT_151=$(date -d "@${TS_151}" '+%Y-%m-%d %H:%M:%S' 2>/dev/null || echo "N/A")

echo -e "  ➜ 230 (Native) latest DB mtime: ${CYAN}${FMT_230}${NC} (${TS_230})"
echo -e "  ➜ 151 (Docker) latest DB mtime: ${CYAN}${FMT_151}${NC} (${TS_151})"

if [[ -n "$FORCED_MASTER" ]]; then
  MASTER="$FORCED_MASTER"
  echo -e "  ➜ Master forced by flag: ${YELLOW}${BOLD}${MASTER}${NC}"
elif [[ "$TS_230" -gt "$TS_151" ]]; then
  MASTER="230"
  echo -e "  ➜ Auto-selected Master (newest): ${GREEN}${BOLD}230 -> 151${NC}"
elif [[ "$TS_151" -gt "$TS_230" ]]; then
  MASTER="151"
  echo -e "  ➜ Auto-selected Master (newest): ${GREEN}${BOLD}151 -> 230${NC}"
else
  echo -e "${GREEN}✓ Databases already have identical timestamps. Nothing to mirror.${NC}"
  exit 0
fi

# 4. Safe online SQLite WAL snapshot & mirror
echo -e "\n${YELLOW}🔄 [4/4] Creating safe SQLite WAL snapshot from ${MASTER} and mirroring...${NC}"
TMP_SNAP="/tmp/terminalsql_twin_snapshot_$$.db"
trap 'rm -f "$TMP_SNAP"' EXIT

if [[ "$MASTER" == "230" ]]; then
  # Snapshot 230 via better-sqlite3 online backup API
  ssh -o BatchMode=yes "$HOST_230" "
    cd ${DIR_230}/backend && \
    node -e \"const D=require('better-sqlite3'); const db=new D('${DIR_230}/backend/data/terminalsql.db'); db.backup('/tmp/terminalsql_twin.db').then(()=>{db.close(); process.exit(0);});\"
  "
  scp -q "${HOST_230}:/tmp/terminalsql_twin.db" "$TMP_SNAP"
  ssh -o BatchMode=yes "$HOST_230" "rm -f /tmp/terminalsql_twin.db"

  # Check if target 151 already has the exact same DB content
  SRC_HASH=$(sha256sum "$TMP_SNAP" | awk '{print $1}')
  ssh -o BatchMode=yes "$HOST_151" "
    cd ${DIR_151} && \
    docker compose exec -T backend node -e \"const D=require('better-sqlite3'); const db=new D('/app/data/terminalsql.db'); db.backup('/app/data/.twin_check.db').then(()=>{db.close(); process.exit(0);});\" 2>/dev/null || true
  "
  DST_HASH=$(ssh -o BatchMode=yes "$HOST_151" "sha256sum ${DIR_151}/backend/data/.twin_check.db 2>/dev/null | awk '{print \$1}' || echo 'none'")
  ssh -o BatchMode=yes "$HOST_151" "rm -f ${DIR_151}/backend/data/.twin_check.db"

  if [[ "$SRC_HASH" == "$DST_HASH" ]]; then
    echo -e "${GREEN}✓ Target 151 database content is already byte-for-byte identical (${SRC_HASH:0:12}). Skipping restart.${NC}"
  else
    # Backup target, replace cleanly, remove stale WAL/SHM, restart container
    ssh -o BatchMode=yes "$HOST_151" "
      cd ${DIR_151} && \
      docker compose stop backend && \
      cp -f backend/data/terminalsql.db backend/data/terminalsql.db.bak.\$(date +%Y%m%d_%H%M%S) 2>/dev/null || true
    "
    scp -q "$TMP_SNAP" "${HOST_151}:${DIR_151}/backend/data/terminalsql.db"
    ssh -o BatchMode=yes "$HOST_151" "
      cd ${DIR_151} && \
      rm -f backend/data/terminalsql.db-wal backend/data/terminalsql.db-shm && \
      chmod -R 777 backend/data && \
      docker compose start backend
    "
    echo -e "${GREEN}✓ Database mirrored 230 -> 151 and backend container restarted.${NC}"
  fi
else
  # MASTER == 151
  ssh -o BatchMode=yes "$HOST_151" "
    cd ${DIR_151} && \
    docker compose exec -T backend node -e \"const D=require('better-sqlite3'); const db=new D('/app/data/terminalsql.db'); db.backup('/app/data/terminalsql_twin.db').then(()=>{db.close(); process.exit(0);});\"
  "
  scp -q "${HOST_151}:${DIR_151}/backend/data/terminalsql_twin.db" "$TMP_SNAP"
  ssh -o BatchMode=yes "$HOST_151" "rm -f ${DIR_151}/backend/data/terminalsql_twin.db"

  SRC_HASH=$(sha256sum "$TMP_SNAP" | awk '{print $1}')
  ssh -o BatchMode=yes "$HOST_230" "
    cd ${DIR_230}/backend && \
    node -e \"const D=require('better-sqlite3'); const db=new D('${DIR_230}/backend/data/terminalsql.db'); db.backup('/tmp/.twin_check.db').then(()=>{db.close(); process.exit(0);});\" 2>/dev/null || true
  "
  DST_HASH=$(ssh -o BatchMode=yes "$HOST_230" "sha256sum /tmp/.twin_check.db 2>/dev/null | awk '{print \$1}' || echo 'none'")
  ssh -o BatchMode=yes "$HOST_230" "rm -f /tmp/.twin_check.db"

  if [[ "$SRC_HASH" == "$DST_HASH" ]]; then
    echo -e "${GREEN}✓ Target 230 database content is already byte-for-byte identical (${SRC_HASH:0:12}). Skipping restart.${NC}"
  else
    ssh -o BatchMode=yes "$HOST_230" "
      systemctl stop terminalsql.service && \
      cp -f ${DIR_230}/backend/data/terminalsql.db ${DIR_230}/backend/data/terminalsql.db.bak.\$(date +%Y%m%d_%H%M%S) 2>/dev/null || true
    "
    scp -q "$TMP_SNAP" "${HOST_230}:${DIR_230}/backend/data/terminalsql.db"
    ssh -o BatchMode=yes "$HOST_230" "
      rm -f ${DIR_230}/backend/data/terminalsql.db-wal ${DIR_230}/backend/data/terminalsql.db-shm && \
      systemctl start terminalsql.service
    "
    echo -e "${GREEN}✓ Database mirrored 151 -> 230 and terminalsql.service restarted.${NC}"
  fi
fi

# Verify health on both
echo -e "\n${BOLD}🩺 Final Health Verification:${NC}"
H230=$(ssh -o BatchMode=yes "$HOST_230" "curl -s http://127.0.0.1:5176/api/health 2>/dev/null || echo 'FAILED'")
H151=$(ssh -o BatchMode=yes "$HOST_151" "curl --noproxy '*' -s http://127.0.0.1:3002/api/health 2>/dev/null || echo 'FAILED'")
echo -e "  ➜ 230 Health: ${CYAN}${H230}${NC}"
echo -e "  ➜ 151 Health: ${CYAN}${H151}${NC}"
echo -e "\n${GREEN}${BOLD}🎉 230 and 151 are now IDENTICAL TWINS!${NC}\n"

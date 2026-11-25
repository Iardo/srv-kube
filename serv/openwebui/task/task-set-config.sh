#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="openwebui-web"
fullpath=$(cd "$(dirname "$0")" && pwd)

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_web || exit 0

# NOTE:
# Open WebUI saves every setting in its database on the first start,
# after that the environment variables are ignored, so a later change of
# the search, embeddings or default model variables never reaches the app.
# This copies the ones that are set into the database, empty ones are skipped.
# A value changed by hand in the admin panel is set back on the next deploy.
changed=$(docker exec -i $container_web python3 - <<'PY'
import json
import os
import sqlite3
import time

MAP = {
    "DEFAULT_MODELS": ("ui.default_models", "str"),
    "ENABLE_WEB_SEARCH": ("web.search.enable", "bool"),
    "RAG_EMBEDDING_CONCURRENT_REQUESTS": ("rag.embedding_concurrent_requests", "int"),
    "RAG_EMBEDDING_ENGINE": ("rag.embedding_engine", "str"),
    "RAG_EMBEDDING_MODEL": ("rag.embedding_model", "str"),
    "RAG_OPENAI_API_BASE_URL": ("rag.openai.api_base_url", "str"),
    "RAG_OPENAI_API_KEY": ("rag.openai.api_key", "str"),
    "SEARXNG_QUERY_URL": ("web.search.searxng_query_url", "str"),
    "WEB_SEARCH_ENGINE": ("web.search.engine", "str"),
}

db = sqlite3.connect("/app/backend/data/webui.db")
changed = False
for name, (key, kind) in MAP.items():
    raw = os.environ.get(name, "")
    if raw == "":
        continue
    value = raw.lower() == "true" if kind == "bool" else int(raw) if kind == "int" else raw
    row = db.execute("select value from config where key = ?", (key,)).fetchone()
    if row is None:
        continue
    if json.loads(row[0]) == value:
        continue
    db.execute(
        "update config set value = ?, updated_at = ? where key = ?",
        (json.dumps(value), int(time.time()), key),
    )
    changed = True
db.commit()
print("yes" if changed else "no")
PY
)

if [ "$changed" = "yes" ]; then
  echo "Open WebUI config updated, restarting $container_web ..."
  docker restart $container_web > /dev/null
fi

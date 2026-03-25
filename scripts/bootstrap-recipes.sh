#!/usr/bin/env bash
# Bootstrap the local recipes database from TheMealDB (free tier, key "1").
# Run this once to populate the SQLite database, then use :MealPlanner sync
# inside Neovim to commit and push changes to your data repo.
#
# Usage:
#   ./scripts/bootstrap-recipes.sh <db_path>
#
# Example:
#   ./scripts/bootstrap-recipes.sh ~/.local/share/nvim/meal-planner/recipes.db

set -euo pipefail

DB="${1:-}"
if [[ -z "$DB" ]]; then
	echo "Usage: $0 <db_path>" >&2
	exit 1
fi

BASE_URL="https://www.themealdb.com/api/json/v1/1"

mkdir -p "$(dirname "$DB")"

# ---------------------------------------------------------------------------
# Create schema
# ---------------------------------------------------------------------------
sqlite3 "$DB" <<'SQL'
CREATE TABLE IF NOT EXISTS meals (
    id            INTEGER PRIMARY KEY,
    name          TEXT NOT NULL,
    category      TEXT,
    area          TEXT,
    instructions  TEXT,
    thumbnail_url TEXT,
    youtube_url   TEXT,
    source_url    TEXT,
    tags          TEXT,
    source        TEXT DEFAULT 'themealdb',
    modified      INTEGER DEFAULT 0
);

CREATE TABLE IF NOT EXISTS ingredients (
    id       INTEGER PRIMARY KEY AUTOINCREMENT,
    meal_id  INTEGER NOT NULL REFERENCES meals(id) ON DELETE CASCADE,
    name     TEXT NOT NULL,
    measure  TEXT
);
SQL

# ---------------------------------------------------------------------------
# Fetch all meal IDs via category filter
# ---------------------------------------------------------------------------
echo "Fetching category list…"
categories=$(curl -sf "${BASE_URL}/categories.php" |
	python3 -c "import sys,json; print('\n'.join(c['strCategory'] for c in json.load(sys.stdin)['categories']))")

declare -A seen_ids
all_ids=()

for category in $categories; do
	encoded=$(python3 -c "import urllib.parse,sys; print(urllib.parse.quote(sys.argv[1]))" "$category")
	ids=$(curl -sf "${BASE_URL}/filter.php?c=${encoded}" |
		python3 -c "import sys,json; d=json.load(sys.stdin); [print(m['idMeal']) for m in (d.get('meals') or [])]")
	for id in $ids; do
		if [[ -z "${seen_ids[$id]+x}" ]]; then
			seen_ids[$id]=1
			all_ids+=("$id")
		fi
	done
done

total=${#all_ids[@]}
echo "Found ${total} meals. Fetching full details…"

# ---------------------------------------------------------------------------
# Fetch each meal and insert into SQLite
# ---------------------------------------------------------------------------
done=0
for id in "${all_ids[@]}"; do
	json=$(curl -sf "${BASE_URL}/lookup.php?i=${id}")
	if [[ -z "$json" ]]; then
		echo "  WARNING: no data for meal id ${id}, skipping" >&2
		continue
	fi

	python3 - "$DB" "$json" <<'PYEOF'
import sys, json, sqlite3

db_path = sys.argv[1]
data    = json.loads(sys.argv[2])
raw     = (data.get("meals") or [None])[0]
if not raw:
    sys.exit(0)

def s(v):
    return v if v else None

ingredients = []
for i in range(1, 21):
    name    = raw.get(f"strIngredient{i}", "") or ""
    measure = raw.get(f"strMeasure{i}", "")    or ""
    if not name.strip():
        break
    ingredients.append((name.strip(), measure.strip()))

conn = sqlite3.connect(db_path)
cur  = conn.cursor()
cur.execute("""
    INSERT INTO meals (id, name, category, area, instructions,
        thumbnail_url, youtube_url, source_url, tags, source, modified)
    VALUES (?,?,?,?,?,?,?,?,?,'themealdb',0)
    ON CONFLICT(id) DO UPDATE SET
        name=excluded.name, category=excluded.category, area=excluded.area,
        instructions=excluded.instructions, thumbnail_url=excluded.thumbnail_url,
        youtube_url=excluded.youtube_url, source_url=excluded.source_url,
        tags=excluded.tags, source=excluded.source
""", (
    int(raw["idMeal"]),
    s(raw.get("strMeal")),
    s(raw.get("strCategory")),
    s(raw.get("strArea")),
    s(raw.get("strInstructions")),
    s(raw.get("strMealThumb")),
    s(raw.get("strYoutube")),
    s(raw.get("strSource")),
    s(raw.get("strTags")),
))
meal_id = int(raw["idMeal"])
cur.execute("DELETE FROM ingredients WHERE meal_id = ?", (meal_id,))
cur.executemany(
    "INSERT INTO ingredients (meal_id, name, measure) VALUES (?,?,?)",
    [(meal_id, name, measure) for name, measure in ingredients]
)
conn.commit()
conn.close()
PYEOF

	done=$((done + 1))
	if ((done % 50 == 0 || done == total)); then
		echo "  ${done} / ${total} imported"
	fi
done

count=$(sqlite3 "$DB" "SELECT COUNT(*) FROM meals;")
echo "Done. ${count} meals in ${DB}."

#!/bin/sh
# Render the status page twice from the same sample data:
#   out/old/index.html  with mirmon from git ref $OLD_REF (default: tag 2.11)
#   out/new/index.html  with the working copy's ./mirmon
# and write out/compare.html showing both side by side.
#
# usage: demo/compare.sh            (from anywhere in the repo)
#        OLD_REF=2.8 demo/compare.sh

set -eu

DEMO=$(cd "$(dirname "$0")" && pwd)
REPO=$(dirname "$DEMO")
OUT=$DEMO/out
OLD_REF=${OLD_REF:-2.11}

rm -rf "$OUT"
mkdir -p "$OUT/old" "$OUT/new"

# one shared data set, timestamps relative to now
perl "$DEMO/make-state.pl" "$DEMO/mirrors.txt" "$OUT/mirror-list" "$OUT/state"

# $1 = side (old|new), $2 = path to the mirmon program
render () {
  side=$1 prog=$2
  cp "$OUT/state" "$OUT/$side/state"
  cat > "$OUT/$side/mirmon.conf" <<EOF
project_name Example
project_url  https://www.mirmon.example/
mirror_list  $OUT/mirror-list
state        $OUT/$side/state
countries    $REPO/countries.list
web_page     $OUT/$side/index.html
icons        icons
probe        /bin/false %URL%
EOF
  perl "$prog" -q -c "$OUT/$side/mirmon.conf"
}

# old: program and icons exactly as in $OLD_REF
git -C "$REPO" show "$OLD_REF:mirmon" > "$OUT/old/mirmon"
mkdir "$OUT/old/icons"
git -C "$REPO" archive "$OLD_REF" icons | tar -x -C "$OUT/old"
render old "$OUT/old/mirmon"

# new: the working copy
cp -r "$REPO/icons" "$OUT/new/icons"
render new "$REPO/mirmon"

cat > "$OUT/compare.html" <<EOF
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>mirmon: $OLD_REF vs working copy</title>
<style>
  html, body { margin: 0; height: 100%; font: 14px system-ui, sans-serif; }
  body { display: flex; flex-direction: column; }
  header { display: flex; gap: 1rem; align-items: center; padding: .4rem .8rem;
           background: #222; color: #eee; }
  header label { margin-left: auto; }
  main { flex: 1; display: flex; min-height: 0; }
  main.stacked { flex-direction: column; }
  section { flex: 1; display: flex; flex-direction: column; min-width: 0; min-height: 0;
            border-left: 2px solid #222; }
  section:first-child { border-left: 0; }
  main.stacked section { border-left: 0; border-top: 2px solid #222; }
  h2 { margin: 0; padding: .3rem .8rem; font-size: 13px; background: #ddd; }
  h2 a { font-weight: normal; margin-left: .5rem; }
  iframe { flex: 1; border: 0; width: 100%; }
</style>
</head>
<body>
<header>
  <strong>mirmon side-by-side</strong>
  <span>generated $(date -u '+%Y-%m-%d %H:%M UTC')</span>
  <label><input type="checkbox" id="stack"> stack vertically</label>
</header>
<main id="panes">
  <section><h2>old: $OLD_REF <a href="old/index.html" target="_blank">open</a></h2>
    <iframe src="old/index.html"></iframe></section>
  <section><h2>new: working copy <a href="new/index.html" target="_blank">open</a></h2>
    <iframe src="new/index.html"></iframe></section>
</main>
<script>
  document.getElementById('stack').onchange = e =>
    document.getElementById('panes').classList.toggle('stacked', e.target.checked);
</script>
</body>
</html>
EOF

echo "wrote $OUT/compare.html"

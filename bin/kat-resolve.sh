#!/usr/bin/env bash
# kat-resolve: print the OKF bundles that apply to a directory, per storage mode.
# Usage: kat-resolve.sh [dir]   (defaults to $PWD)
# Env:   KAT_SRC_ROOT  the source root that holds <org>/<repo> folders (default: ~/dev)
#        The hub is the repo this script is in, so KAT_HOME is not needed here.
set -euo pipefail

SRC_ROOT="${KAT_SRC_ROOT:-$HOME/dev}"
HUB="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
target="${1:-$PWD}"
target="$(cd "$target" 2>/dev/null && pwd)" || { echo "no such dir: ${1:-$PWD}"; exit 1; }

# Inside the hub itself -> nothing to bridge.
case "$target" in
  "$HUB"|"$HUB"/*) echo "In the kat hub itself; no overlay resolution."; exit 0 ;;
esac

# Repo root = git toplevel, else the target dir.
repo_root="$(git -C "$target" rev-parse --show-toplevel 2>/dev/null || echo "$target")"

# repo bundle: nearest .okf at/above target, within the repo.
repo_okf=""
d="$target"
while :; do
  if [ -d "$d/.okf" ]; then repo_okf="$d/.okf"; break; fi
  [ "$d" = "$repo_root" ] && break
  [ "$d" = "/" ] && break
  d="$(dirname "$d")"
done

# A linked worktree routes like its main checkout, so app-2 shares the app
# overlay. The in-repo .okf above still comes from the worktree.
route_root="$repo_root"
common_dir="$(git -C "$target" rev-parse --path-format=absolute --git-common-dir 2>/dev/null || true)"
case "$common_dir" in
  */.git)
    main_root="$(dirname "$common_dir")"
    [ "$main_root" != "$repo_root" ] && route_root="$main_root"
    ;;
esac

# Modes come from routing.tsv; storage locations mirror the repo path under the source root.
priv_okf=""
shared_okf="(none — repo has no 'shared' mode)"
modes="(unset -> ask, then record in routing.tsv; default private)"
case "$route_root" in
  "$SRC_ROOT"/*)
    rel="${route_root#"$SRC_ROOT"/}"

    # modes list from routing.tsv
    m=""
    shared_dir=""
    priv_dir=""
    if [ -f "$HUB/routing.tsv" ]; then
      line="$(awk -F'\t' -v r="$rel" '!/^#/ && $1==r {print; exit}' "$HUB/routing.tsv" || true)"
      if [ -n "$line" ]; then
        m="$(printf '%s' "$line" | cut -f2)"
        shared_dir="$(printf '%s' "$line" | cut -f3)"
        note="$(printf '%s' "$line" | cut -f4)"
        priv_dir="$(printf '%s' "$line" | cut -f5)"
        [ -n "$note" ] && modes="$m  — $note" || modes="$m"
      fi
    fi

    # private overlay in kat: the private-dir column if set, else mirror the repo path
    cand="$HUB/.okf/${priv_dir:-$rel}"
    [ -d "$cand" ] && priv_okf="$cand" || priv_okf="(none yet -> $cand)"

    # external shared bundle: org -> bundle root from shared.tsv
    case ",$m," in *,shared,*) has_shared=1 ;; *) has_shared=0 ;; esac
    if [ "$has_shared" = 1 ]; then
      org="${rel%%/*}"
      [ "$rel" = "$org" ] && sub="" || sub="/${rel#*/}"
      [ -n "$shared_dir" ] && sub="/$shared_dir"
      base=""
      [ -f "$HUB/shared.tsv" ] && base="$(awk -F'\t' -v o="$org" '!/^#/ && $1==o {print $2; exit}' "$HUB/shared.tsv" || true)"
      if [ -n "$base" ]; then
        cand="$SRC_ROOT/$base/.okf$sub"
        [ -d "$cand" ] && shared_okf="$cand" || shared_okf="(none yet -> $cand)"
      else
        shared_okf="(shared mode set but no bundle for org '$org' in shared.tsv)"
      fi
    fi
    ;;
  *)
    priv_okf="(repo not under $SRC_ROOT; no kat overlay)"
    shared_okf="(n/a)"
    modes="(n/a)"
    ;;
esac

echo "OKF sources for: $target"
echo "  repo:               $repo_root"
[ "$route_root" != "$repo_root" ] && echo "  worktree of:        $route_root"
echo "  repo (in-repo):     ${repo_okf:-none}"
echo "  shared (external):  $shared_okf"
echo "  private (kat):      $priv_okf"
echo "  modes:              $modes"

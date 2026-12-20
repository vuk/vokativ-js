#!/bin/sh
# Release helper. master is protected, so the version bump goes through a PR:
#
#   npm run release:patch   (or release:minor / release:major)
#     Bumps the version on a new release/vX.Y.Z branch, commits and pushes it.
#     Open a PR from that branch and merge it. The "Publish to npm" workflow
#     then publishes the new version and tags it vX.Y.Z.
set -eu

version() {
  node -p "require('./package.json').version"
}

require_clean_master() {
  if [ -n "$(git status --porcelain)" ]; then
    echo "Working tree has uncommitted changes. Commit or stash them first." >&2
    exit 1
  fi
  git switch master
  git pull --ff-only origin master
}

bump() {
  level="${1:-}"
  case "$level" in
    patch | minor | major) ;;
    *)
      echo "Usage: release.sh bump patch|minor|major" >&2
      exit 1
      ;;
  esac

  require_clean_master
  npm version "$level" --no-git-tag-version >/dev/null
  v="$(version)"
  git switch -c "release/v$v"
  git add package.json package-lock.json
  git commit -m "chore: release v$v"
  git push -u origin "release/v$v"
  echo
  echo "Open a PR for release/v$v and merge it. Merging publishes v$v to npm."
}


cmd="${1:-}"
[ $# -gt 0 ] && shift
case "$cmd" in
  bump) bump "$@" ;;
  *)
    echo "Usage: release.sh bump patch|minor|major" >&2
    exit 1
    ;;
esac

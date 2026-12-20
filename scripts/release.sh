#!/bin/sh
# Release helper. master is protected, so a release takes two steps:
#
#   npm run release:patch   (or release:minor / release:major)
#     Bumps the version on a new release/vX.Y.Z branch, commits and pushes it.
#     Open a PR from that branch and merge it.
#
#   npm run release:tag
#     Tags the merged version on master and pushes the tag,
#     which triggers the "Publish to npm" workflow.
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
  echo "Open a PR for release/v$v, merge it, then run: npm run release:tag"
}

tag() {
  require_clean_master
  v="$(version)"
  if git ls-remote --exit-code --tags origin "refs/tags/v$v" >/dev/null; then
    echo "Tag v$v already exists on origin. Bump the version first." >&2
    exit 1
  fi
  git tag "v$v"
  git push origin "v$v"
  echo
  echo "Pushed v$v. The \"Publish to npm\" workflow will publish it."
}

cmd="${1:-}"
[ $# -gt 0 ] && shift
case "$cmd" in
  bump) bump "$@" ;;
  tag) tag ;;
  *)
    echo "Usage: release.sh bump patch|minor|major | release.sh tag" >&2
    exit 1
    ;;
esac

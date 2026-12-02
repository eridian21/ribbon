#!/bin/bash
# Prints Ribbon's GitHub stats: downloads per release, stars, and traffic (last 14 days).
# Needs the GitHub CLI (`gh`), signed in as the repository owner (traffic is owner-only).
# Longer-term history is saved weekly to the `stats` branch by .github/workflows/traffic-stats.yml.
set -euo pipefail
REPO="${REPO:-eridian21/ribbon}"

echo "Ribbon stats for $REPO ($(date '+%Y-%m-%d'))"
echo

echo "Downloads"
gh api "repos/$REPO/releases" --jq '.[] | .tag_name as $t | .assets[] | "  \($t)  \(.download_count)"'
gh api "repos/$REPO/releases" --jq '"  total   \([.[].assets[].download_count] | add // 0)"'
echo

echo "Repository"
gh api "repos/$REPO" --jq '"  stars \(.stargazers_count)   forks \(.forks_count)   watchers \(.subscribers_count)   open issues \(.open_issues_count)"'
echo

echo "Traffic, last 14 days"
gh api "repos/$REPO/traffic/views" --jq '"  page views \(.count) (\(.uniques) unique visitors)"'
gh api "repos/$REPO/traffic/clones" --jq '"  clones     \(.count) (\(.uniques) unique; mostly bots)"'
echo

echo "Where visitors came from"
referrers=$(gh api "repos/$REPO/traffic/popular/referrers" --jq '.[] | "  \(.referrer): \(.count) views, \(.uniques) unique"')
echo "${referrers:-  (none yet)}"
echo

echo "Most viewed pages"
paths=$(gh api "repos/$REPO/traffic/popular/paths" --jq '.[] | "  \(.path): \(.count) views"')
echo "${paths:-  (none yet)}"

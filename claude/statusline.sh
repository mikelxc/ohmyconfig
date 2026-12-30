#!/bin/sh
# Claude Code status line: model, directory, git branch, context used, cost.
input=$(cat)
IFS='	' read -r model dir ctx cost <<EOF
$(printf '%s' "$input" | jq -r '[
  .model.display_name // "?",
  .workspace.current_dir // .cwd // "?",
  (.context_window.used_percentage // 0 | floor),
  (.cost.total_cost_usd // 0 | . * 100 | round / 100)
] | @tsv')
EOF
branch=$(git -C "$dir" --no-optional-locks branch --show-current 2>/dev/null)
color=32
[ "$ctx" -ge 60 ] && color=33
[ "$ctx" -ge 80 ] && color=31
printf '\033[36m%s\033[0m \033[34m%s\033[0m' "$model" "$(basename "$dir")"
[ -n "$branch" ] && printf ' \033[35m%s\033[0m' "$branch"
printf ' \033[%sm%s%% ctx\033[0m \033[2m$%s\033[0m\n' "$color" "$ctx" "$cost"

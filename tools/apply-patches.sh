#!/usr/bin/env bash
# Применить исправления исходников OrangeFox. Запускать из КОРНЯ дерева исходников
# (так делает шаг "Apply recovery patches" в workflow).
#
#   patches/<путь проекта>/*.patch — применяются к проекту <путь проекта> (например bootable/recovery)
#
# Уже применённые патчи пропускаются, повторный запуск безопасен. Схема взята из tools/apply-patches.sh дерева piano.
set -eo pipefail
tree=$(cd "$(dirname "$0")/.." && pwd)
patches="$tree/patches"
[ -d "$patches" ] || exit 0
find "$patches" -name '*.patch' | sort | while read -r f; do
    p=$(dirname "${f#"$patches"/}")
    git -C "$p" apply --reverse --check "$f" 2>/dev/null && { echo "уже применён: ${f#"$tree"/}"; continue; }
    git -C "$p" apply "$f" || { echo "не удалось применить ${f#"$tree"/} к $p" >&2; exit 1; }
    echo "применён: ${f#"$tree"/}"
done

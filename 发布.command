#!/bin/bash
# 一键发布到 GitHub Pages：生成网站 → 提交 → 推送
# 用法：cd ~/Sites/history-notes && ./发布.command
set -uo pipefail
export PATH="/opt/homebrew/bin:$PATH"
cd "$(dirname "$0")" || exit 1

if ! gh auth status >/dev/null 2>&1; then
  echo "❌ 还没有登录 GitHub。先运行：gh auth login"
  read -r -p "按回车退出..." _; exit 1
fi

NAME=$(gh api user --jq .login)
REPO="$NAME.github.io"
echo "GitHub 用户名：$NAME"
echo "网站地址：https://$REPO/"
echo ""

# 1. 首次运行：创建仓库
if ! git remote get-url origin >/dev/null 2>&1; then
  echo "→ 创建仓库 $NAME/$REPO ..."
  gh repo create "$REPO" --public --source=. --remote=origin \
    --description "一以贯之 · 读书笔记与档案整理" >/dev/null || { echo "❌ 创建仓库失败"; read -r -p "按回车退出..." _; exit 1; }
  echo "✓ 仓库已创建"
fi

# 2. 生成网站（输出到 docs/ 目录）
echo "→ 生成网站 ..."
hugo --gc --minify --baseURL "https://$REPO/" >/dev/null || { echo "❌ 生成失败，请把上面的报错发给我"; read -r -p "按回车退出..." _; exit 1; }
echo "✓ 网站已生成"

# 3. 提交并推送
if ! git config user.email >/dev/null 2>&1; then
  git config user.name "$NAME"
  git config user.email "$NAME@users.noreply.github.com"
fi
git add -A
if git diff --cached --quiet; then
  echo "→ 内容没有变化，只做推送"
else
  git commit -q -m "更新网站 $(date '+%Y-%m-%d %H:%M')"
  echo "✓ 已提交"
fi
if ! git push -u origin main; then
  echo "❌ 推送失败（多半是网络）。稍后重跑这条命令即可：./发布.command"
  read -r -p "按回车退出..." _; exit 1
fi
echo "✓ 已推送到 GitHub"

# 4. 打开 GitHub Pages（第一次会自动开启，从 docs/ 目录发布）
gh api -X POST "repos/$NAME/$REPO/pages" -f "source[branch]=main" -f "source[path]=/docs" >/dev/null 2>&1 \
  || gh api -X PUT "repos/$NAME/$REPO/pages" -f "source[branch]=main" -f "source[path]=/docs" >/dev/null 2>&1 \
  || true

echo ""
echo "======================================"
echo " 完成！等 1～2 分钟后打开："
echo " https://$REPO/"
echo "======================================"
open "https://$REPO/" 2>/dev/null
read -r -p "按回车关闭窗口..." _

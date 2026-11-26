#!/bin/bash
# 本地预览：在浏览器里打开网站，改文件会自动刷新
# 关闭：回到终端按 Control + C
export PATH="/opt/homebrew/bin:$PATH"
cd "$(dirname "$0")" || exit 1

( sleep 2; open "http://127.0.0.1:1313/" ) &
exec hugo server --port 1313 --bind 127.0.0.1 --disableFastRender

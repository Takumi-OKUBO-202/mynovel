#!/usr/bin/env python3
"""Codex の digest HTML（world/digest/D-*.html）を、Artifact で開ける1枚のページに変換する。
使い方: python3 scripts/digest_to_artifact.py <入力 digest.html> <出力 page.html>
相対リンク（../…md）は開けないので ID の表示に直す。"""
import re, sys
src = open(sys.argv[1], encoding="utf-8").read()
m = re.search(r"<title>(.*?)</title>", src)
main = src[src.index("<main>") + 6 : src.index("</main>")]
main = re.sub(r'<a href="\.\./[^"]*">([^<]*)</a>', r"<code>\1</code>", main)
page = """<title>世界観ループ まとめ</title>
<meta name="claude:viewport-fit-sides" content="cover">
<style>
:root{--bg:#f7f6f2;--fg:#1d2428;--muted:#5d676d;--line:#d9d8d0;--accent:#1c5a78;--chip:#e8eef1;
--font:"Noto Sans JP",system-ui,-apple-system,"Hiragino Sans",sans-serif}
@media (prefers-color-scheme:dark){:root:not([data-theme="light"]){--bg:#14191c;--fg:#e4e8ea;--muted:#9aa5ab;--line:#2c353a;--accent:#7cb8d6;--chip:#1f2a30;color-scheme:dark}}
:root[data-theme="dark"]{--bg:#14191c;--fg:#e4e8ea;--muted:#9aa5ab;--line:#2c353a;--accent:#7cb8d6;--chip:#1f2a30;color-scheme:dark}
body{background:var(--bg);color:var(--fg);font:16px/1.75 var(--font);margin:0;padding-block:24px 48px;padding-left:max(16px,env(safe-area-inset-left,0px));padding-right:max(16px,env(safe-area-inset-right,0px))}
main{max-width:46rem;margin:0 auto;min-width:0}
h1{font-size:1.6rem;line-height:1.35;margin:0 0 .25rem;text-wrap:balance}
h2{font-size:1.2rem;margin:2rem 0 .5rem;padding-top:1rem;border-top:1px solid var(--line)}
h3{font-size:1rem;margin:.2rem 0 .4rem}
p,li{overflow-wrap:anywhere}
ul{padding-left:1.2rem;margin:.4rem 0}
section{margin-block:1rem;padding:.75rem 1rem;background:var(--chip);border-radius:8px}
code{font-size:.85em;background:var(--chip);padding:.1em .4em;border-radius:4px;color:var(--accent)}
time{color:var(--muted)}
</style>
<main>""" + main + "</main>"
open(sys.argv[2], "w", encoding="utf-8").write(page)

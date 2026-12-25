# -*- coding: utf-8 -*-
"""把 _utf8 下的 .cmd 转成 cmd.exe 能正确解析的 GBK+CRLF，并把说明书转成 html。"""
import pathlib
import markdown

VM = pathlib.Path(r"D:\ai\vm")
src = VM / "_utf8"

for p in sorted(src.glob("*.cmd")):
    raw = p.read_text(encoding="utf-8").replace("\r\n", "\n").replace("\n", "\r\n")
    out = VM / p.name
    out.write_bytes(raw.encode("gbk", errors="replace"))
    print("cmd ->", out.name, out.stat().st_size, "bytes")

CSS = """
:root{color-scheme:light}
body{max-width:980px;margin:0 auto;padding:32px 24px 80px;font-family:"Microsoft YaHei UI","Segoe UI",system-ui,sans-serif;line-height:1.75;color:#1f2430;background:#fff}
h1{border-bottom:3px solid #1f6feb;padding-bottom:10px;font-size:27px}
h2{margin-top:36px;border-bottom:1px solid #e3e8f0;padding-bottom:6px;color:#16305e}
h3{margin-top:24px;color:#22508f}
code{background:#f3f5f9;border-radius:4px;padding:1px 5px;font-family:Consolas,monospace;font-size:.92em;color:#b3315c}
pre{background:#1f2430;color:#dfe6f2;padding:14px 16px;border-radius:8px;overflow-x:auto;line-height:1.5}
pre code{background:none;color:inherit;padding:0}
table{border-collapse:collapse;width:100%;margin:14px 0;font-size:.95em}
th,td{border:1px solid #dbe2ec;padding:7px 10px;text-align:left;vertical-align:top}
th{background:#f1f5fb}
tr:nth-child(even) td{background:#fafcff}
blockquote{border-left:4px solid #1f6feb;margin:14px 0;padding:6px 16px;background:#f5f8ff;color:#334}
a{color:#1f6feb}hr{border:none;border-top:1px solid #e3e8f0;margin:28px 0}
"""

md = VM / "总说明书.md"
body = markdown.markdown(md.read_text(encoding="utf-8"),
                         extensions=["tables", "fenced_code", "sane_lists", "toc"])
html = f"""<!doctype html><html lang="zh-CN"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>安全工具箱 · 总说明书</title><style>{CSS}</style></head><body>{body}</body></html>"""
(VM / "总说明书.html").write_text(html, encoding="utf-8")
print("html ->", "总说明书.html", len(html), "bytes")

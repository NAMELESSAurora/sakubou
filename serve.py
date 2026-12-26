#!/usr/bin/env python3
"""《朔望》屏风城试拍的本地渲染服务器。

- 静态文件：本目录（不缓存，支持 Range）
- POST /api/frame?shot=<id>&i=<帧号>&fmt=jpg|png   把浏览器渲染出的一帧写进 renders/<id>/frames/
- POST /api/clear?shot=<id>                        清空该镜头已导出的帧

用法：python3 serve.py [端口]，默认 5175。
"""
import os
import re
import shutil
import sys
import urllib.parse
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer

ROOT = os.path.dirname(os.path.abspath(__file__))
TYPES = {
    ".js": "text/javascript", ".mjs": "text/javascript", ".json": "application/json",
    ".css": "text/css", ".html": "text/html; charset=utf-8", ".lrc": "text/plain; charset=utf-8",
    ".wav": "audio/wav", ".jpg": "image/jpeg", ".png": "image/png",
}


def shot_dir(query):
    shot = re.sub(r"[^A-Za-z0-9_-]", "", (query.get("shot") or [""])[0])
    return os.path.join(ROOT, "renders", shot, "frames") if shot else None


class Handler(SimpleHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=ROOT, **kwargs)

    def guess_type(self, path):
        return TYPES.get(os.path.splitext(path)[1].lower()) or super().guess_type(path)

    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        self.send_header("Accept-Ranges", "bytes")
        super().end_headers()

    def reply(self, code, text):
        body = text.encode()
        self.send_response(code)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_POST(self):
        url = urllib.parse.urlparse(self.path)
        query = urllib.parse.parse_qs(url.query)
        data = self.rfile.read(int(self.headers.get("Content-Length") or 0))
        d = shot_dir(query)
        if d is None:
            return self.reply(400, "missing shot")
        if url.path == "/api/clear":
            shutil.rmtree(d, ignore_errors=True)
            return self.reply(200, "cleared")
        if url.path == "/api/frame":
            os.makedirs(d, exist_ok=True)
            ext = "png" if (query.get("fmt") or ["jpg"])[0] == "png" else "jpg"
            with open(os.path.join(d, "f%05d.%s" % (int(query["i"][0]), ext)), "wb") as f:
                f.write(data)
            return self.reply(200, "ok")
        return self.reply(404, "unknown endpoint")

    def send_head(self):
        rng = self.headers.get("Range")
        path = self.translate_path(self.path)
        if not rng or not os.path.isfile(path):
            return super().send_head()
        m = re.match(r"bytes=(\d*)-(\d*)", rng)
        size = os.path.getsize(path)
        if not m or (not m[1] and not m[2]):
            return super().send_head()
        if m[1]:
            start = int(m[1])
            end = min(int(m[2]), size - 1) if m[2] else size - 1
        else:
            start = max(size - int(m[2]), 0)
            end = size - 1
        if start >= size or start > end:
            self.send_response(416)
            self.send_header("Content-Range", f"bytes */{size}")
            self.send_header("Content-Length", "0")
            self.end_headers()
            return None
        f = open(path, "rb")
        f.seek(start)
        self._remaining = end - start + 1
        self.send_response(206)
        self.send_header("Content-Type", self.guess_type(path))
        self.send_header("Content-Range", f"bytes {start}-{end}/{size}")
        self.send_header("Content-Length", str(self._remaining))
        self.end_headers()
        return f

    def copyfile(self, source, outputfile):
        remaining = getattr(self, "_remaining", None)
        if remaining is None:
            return super().copyfile(source, outputfile)
        self._remaining = None
        while remaining > 0:
            chunk = source.read(min(65536, remaining))
            if not chunk:
                break
            outputfile.write(chunk)
            remaining -= len(chunk)

    def log_message(self, fmt, *args):
        if args and str(args[1] if len(args) > 1 else "").startswith(("4", "5")):
            super().log_message(fmt, *args)


if __name__ == "__main__":
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 5175
    server = ThreadingHTTPServer(("127.0.0.1", port), Handler)
    print(f"http://localhost:{port}/")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass

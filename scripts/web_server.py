import gzip
import http.server
import os

PORT = 3000
REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WEB_DIR = os.path.join(REPO_ROOT, "frontend", "build", "web")

COMPRESSIBLE_EXTS = {".js", ".wasm", ".json", ".css", ".html", ".ttf", ".otf", ".svg"}
IMMUTABLE_EXTS = {".wasm", ".ttf", ".otf", ".png", ".jpg", ".jpeg", ".webp", ".svg"}
SPA_ASSET_EXTS = (".js", ".wasm", ".json", ".png", ".jpg", ".jpeg", ".ttf", ".otf", ".css", ".apk", ".docx", ".ico")

_GZIP_CACHE = {}


class SPANetworkHandler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=WEB_DIR, **kwargs)

    def _cache_header_for(self, req_path: str) -> str:
        clean = req_path.lower()
        if clean.endswith(("index.html", "flutter_bootstrap.js", "main.dart.js", "flutter_service_worker.js")):
            return "no-cache, must-revalidate"
        if "/canvaskit/" in clean or "/assets/" in clean or "/icons/" in clean or any(clean.endswith(ext) for ext in IMMUTABLE_EXTS):
            return "public, max-age=86400"
        return "no-cache, must-revalidate"

    def end_headers(self):
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "X-Requested-With, Content-Type")
        if not hasattr(self, "_custom_cache_sent"):
            self.send_header("Cache-Control", self._cache_header_for(self.path.split("?")[0]))
        super().end_headers()

    def do_GET(self):
        req_path = self.path.split("?")[0].split("#")[0]
        rel_path = req_path.lstrip("/")
        local_path = os.path.join(WEB_DIR, rel_path) if rel_path else os.path.join(WEB_DIR, "index.html")

        # SPA fallback to index.html for Flutter routes
        if not os.path.exists(local_path) and not any(req_path.lower().endswith(ext) for ext in SPA_ASSET_EXTS):
            req_path = "/index.html"
            self.path = "/index.html"
            local_path = os.path.join(WEB_DIR, "index.html")
        elif os.path.isdir(local_path):
            index_candidate = os.path.join(local_path, "index.html")
            if os.path.isfile(index_candidate):
                req_path = req_path.rstrip("/") + "/index.html"
                local_path = index_candidate

        ext = os.path.splitext(local_path)[1].lower()
        accept_enc = self.headers.get("Accept-Encoding", "").lower()

        if os.path.isfile(local_path) and ext in COMPRESSIBLE_EXTS and "gzip" in accept_enc:
            try:
                stat = os.stat(local_path)
                if stat.st_size >= 1024:
                    cache_key = (local_path, stat.st_mtime, stat.st_size)
                    compressed = _GZIP_CACHE.get(cache_key)
                    if compressed is None:
                        with open(local_path, "rb") as f:
                            compressed = gzip.compress(f.read(), compresslevel=6)
                        if len(_GZIP_CACHE) > 64:
                            _GZIP_CACHE.clear()
                        _GZIP_CACHE[cache_key] = compressed

                    ctype = self.guess_type(local_path)
                    self._custom_cache_sent = True
                    self.send_response(200)
                    self.send_header("Content-Type", ctype)
                    self.send_header("Content-Encoding", "gzip")
                    self.send_header("Vary", "Accept-Encoding")
                    self.send_header("Content-Length", str(len(compressed)))
                    self.send_header("Cache-Control", self._cache_header_for(req_path))
                    self.end_headers()
                    self.wfile.write(compressed)
                    return
            except OSError:
                pass

        return super().do_GET()


if __name__ == "__main__":
    SPANetworkHandler.extensions_map.update({
        ".wasm": "application/wasm",
        ".js": "application/javascript",
        ".json": "application/json",
        ".apk": "application/vnd.android.package-archive",
        ".docx": "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
    })

    # Use ThreadingHTTPServer for concurrent, multi-threaded requests (essential for iOS & Chrome)
    server = http.server.ThreadingHTTPServer(("0.0.0.0", PORT), SPANetworkHandler)
    server.daemon_threads = True
    print(f"Flutter Multi-Threaded Gzip Web Server ready on port {PORT} serving {WEB_DIR}")
    server.serve_forever()

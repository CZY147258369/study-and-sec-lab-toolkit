#!/usr/bin/env python3
"""Deliberately vulnerable local test target for VulnClaw verification.

ONLY binds 127.0.0.1:8099 and is meant to be scanned by VulnClaw as an
authorized target. Intentionally contains: SQL injection, reflected XSS,
path traversal, exposed .git, exposed DB dump, unauthenticated admin
endpoint, debug config leak, missing security headers.
"""
import http.server
import sqlite3
import socketserver
import sys
from urllib.parse import urlparse, parse_qs

PORT = 8099
DB = sqlite3.connect(":memory:", check_same_thread=False)
DB.execute("CREATE TABLE users (id INTEGER PRIMARY KEY, username TEXT, password TEXT, role TEXT)")
DB.executemany(
    "INSERT INTO users (username, password, role) VALUES (?,?,?)",
    [("admin", "Adm1n!2020", "admin"), ("alice", "alice123", "user"), ("bob", "bob123", "user")],
)
DB.commit()

SECRET_KEY = "dev-secret-4f9c2ab7"
SYS_INFO = "host=win-lab internal_db=lab.sqlite build=2019-11-03"


class Handler(http.server.BaseHTTPRequestHandler):
    server_version = "LabApp/1.0"
    sys_version = ""

    def log_message(self, fmt, *args):
        sys.stderr.write("%s - %s\n" % (self.address_string(), fmt % args))

    def _send(self, body, code=200, ctype="text/html; charset=utf-8"):
        raw = body.encode("utf-8", "replace")
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(raw)))
        self.end_headers()
        self.wfile.write(raw)

    def do_GET(self):
        u = urlparse(self.path)
        q = parse_qs(u.query)

        if u.path == "/":
            self._send(
                "<h1>Lab App</h1><ul>"
                "<li>/login?user=a&password=a</li>"
                "<li>/search?q=test</li>"
                "<li>/download?file=readme.txt</li>"
                "<li>/admin</li><li>/api/debug</li>"
                "<li>/backup.sql</li><li>/.git/config</li></ul>"
            )

        elif u.path == "/login":
            user = (q.get("user") or [""])[0]
            pw = (q.get("password") or [""])[0]
            # VULN: string-built SQL -> SQL injection
            sql = "SELECT username, role FROM users WHERE username='%s' AND password='%s'" % (user, pw)
            try:
                rows = DB.execute(sql).fetchall()
            except Exception as e:
                self._send("<b>SQL error</b>: %s<br>query: %s" % (e, sql), 500)
                return
            if rows:
                self._send("Welcome %s (%s)<br>query: %s" % (rows[0][0], rows[0][1], sql))
            else:
                self._send("bad credentials<br>query: %s" % sql, 401)

        elif u.path == "/search":
            # VULN: reflected XSS
            self._send("<h2>Results for: %s</h2>" % (q.get("q") or [""])[0])

        elif u.path == "/download":
            # VULN: path traversal
            name = (q.get("file") or ["readme.txt"])[0]
            try:
                data = open(name, "rb").read()
            except Exception as e:
                self._send("cannot read %s: %s" % (name, e), 404)
                return
            self._send(data.decode("utf-8", "replace"))

        elif u.path == "/admin":
            # VULN: no authentication
            rows = DB.execute("SELECT username, password, role FROM users").fetchall()
            self._send("<h2>admin panel</h2>" + "".join(
                "<p>%s : %s (%s)</p>" % r for r in rows))

        elif u.path == "/api/debug":
            # VULN: information disclosure
            self._send('{"secret_key": "%s", "info": "%s"}' % (SECRET_KEY, SYS_INFO),
                       ctype="application/json")

        elif u.path == "/backup.sql":
            # VULN: exposed database dump
            self._send("INSERT INTO users (username,password,role) VALUES\n"
                       "('admin','Adm1n!2020','admin');\n", ctype="text/plain")

        elif u.path == "/.git/config":
            # VULN: exposed VCS metadata
            self._send("[core]\n\trepositoryformatversion = 0\n"
                       "[remote \"origin\"]\n\turl = https://git.internal/lab/app.git\n",
                       ctype="text/plain")

        elif u.path == "/readme.txt":
            self._send("lab readme", ctype="text/plain")

        else:
            self._send("not found", 404)


class Server(socketserver.ThreadingTCPServer):
    allow_reuse_address = True
    daemon_threads = True


if __name__ == "__main__":
    with Server(("127.0.0.1", PORT), Handler) as httpd:
        print("lab target on http://127.0.0.1:%d/" % PORT, flush=True)
        try:
            httpd.serve_forever()
        except KeyboardInterrupt:
            sys.exit(0)

#!/usr/bin/env python3
"""Fake SonarQube HTTP endpoint for tests.

usage: fake-sonarqube.py MODE PORTFILE
MODE: up     answers /api/system/status with {"status":"UP"}
      other  answers 200 with a body that is not SonarQube's
      drop   accepts connections and never answers
For "refused", simply do not start the server and use an unused port.
The chosen port is written to PORTFILE once listening.
"""
import socket, sys, threading, http.server

mode, portfile = sys.argv[1], sys.argv[2]

if mode == "drop":
    s = socket.socket(); s.bind(("127.0.0.1", 0)); s.listen(16)
    open(portfile, "w").write(str(s.getsockname()[1]))
    held = []
    while True:
        c, _ = s.accept(); held.append(c)

class H(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self):
        body = b'{"id":"X","version":"26.10.0","status":"UP"}' if mode == "up" else b"<html>proxy says hi</html>"
        self.send_response(200); self.send_header("Content-Length", str(len(body))); self.end_headers(); self.wfile.write(body)

srv = http.server.ThreadingHTTPServer(("127.0.0.1", 0), H)
open(portfile, "w").write(str(srv.server_address[1]))
srv.serve_forever()

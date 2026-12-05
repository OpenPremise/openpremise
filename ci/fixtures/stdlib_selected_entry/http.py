from http.server import BaseHTTPRequestHandler, HTTPServer

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if not self.headers.get("Authorization"):
            self.send_error(401)
            return
        self.send_response(200)
        self.end_headers()

server = HTTPServer(("", 0), Handler)
server.serve_forever()

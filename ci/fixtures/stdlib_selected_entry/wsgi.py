from wsgiref.simple_server import make_server, ServerHandler

def application(environ, start_response):
    if not environ.get("HTTP_AUTHORIZATION"):
        start_response("401 Unauthorized", [])
        return []
    start_response("200 OK", [])
    return [b"ok"]

ServerHandler.os_environ = {}
server = make_server("", 0, application)
server.serve_forever()

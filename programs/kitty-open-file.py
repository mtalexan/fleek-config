import os
import socket
import sys
from urllib.parse import unquote, urlsplit


def main(args):
    editor, url = args[:-1], args[-1]
    try:
        uri = urlsplit(url)
        host = uri.netloc.casefold()
        local = (
            uri.scheme.lower() == "file"
            and uri.path.startswith("/")
            and (host in ("", "localhost") or host == socket.gethostname().casefold())
        )
    except (OSError, ValueError):
        local = False

    if local:
        os.execvp(editor[0], [*editor, unquote(uri.path)])
    else:
        os.execvp("xdg-open", ["xdg-open", url])


if __name__ == "__main__":
    main(sys.argv[1:])

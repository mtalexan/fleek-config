import os
import re
import socket
import sys
from urllib.parse import unquote, urlsplit

# Line fragments emitted by common tools: #12, #L12, #12:3, #L12C3, and ranges such as #L12-L20.
FRAGMENT_POSITION_RE = re.compile(r"L?(\d+)(?:[:C](\d+))?(?:-.*)?", re.IGNORECASE)


def fragment_position(fragment):
    match = FRAGMENT_POSITION_RE.fullmatch(unquote(fragment))
    if match is None or int(match.group(1)) == 0:
        return None
    column = match.group(2)
    return int(match.group(1)), int(column) if column and int(column) > 0 else None


def path_args(editor, path, position):
    """Arguments that open path at position in editor. Unknown editors open the file only."""
    if position is None:
        return [path]
    line, column = position
    suffix = f":{line}" + (f":{column}" if column else "")
    name = os.path.basename(editor[0])
    if name in ("zeditor", "zed", "zedit", "subl", "hx", "helix", "micro"):
        return [path + suffix]
    if name in ("code", "codium", "code-insiders", "cursor"):
        return ["--goto", path + suffix]
    if name in ("vim", "nvim", "vi", "gvim", "kak"):
        return [f"+{line}", path]
    if name == "nano":
        return [f"+{line}" + (f",{column}" if column else ""), path]
    if name in ("emacs", "emacsclient"):
        return [f"+{line}" + (f":{column}" if column else ""), path]
    return [path]


def main(args):
    editor, url = args[:-1], args[-1]
    try:
        uri = urlsplit(url)
        host = uri.netloc.casefold()
        # Some programs, such as Copilot CLI, emit a bare absolute path as the link target.
        local = (
            (uri.scheme.lower() == "file" or (uri.scheme == "" and url.startswith("/")))
            and uri.path.startswith("/")
            and (host in ("", "localhost") or host == socket.gethostname().casefold())
        )
    except (OSError, ValueError):
        local = False

    if local:
        path = unquote(uri.path)
        os.execvp(editor[0], [*editor, *path_args(editor, path, fragment_position(uri.fragment))])
    else:
        os.execvp("xdg-open", ["xdg-open", url])


if __name__ == "__main__":
    main(sys.argv[1:])

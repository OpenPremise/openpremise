"""Lexical selection of public repository inputs, before filesystem access."""
from fnmatch import fnmatchcase
from pathlib import PurePosixPath

DEFAULT_EXCLUDES = (".git", ".env", ".env.*", "*.pem", "*.key", "id_rsa", "secrets.*")


def permitted_name(name, extra=()):
    """Match simple globs against components, slash-containing globs against relative paths."""
    path = PurePosixPath(name)
    if (not path.parts or path.is_absolute() or name != path.as_posix() or ".." in path.parts
            or "\\" in name or any(ord(c) < 32 or ord(c) == 127 for c in name)):
        return False
    parts = path.parts
    for pattern in (*DEFAULT_EXCLUDES, *extra):
        if "/" in pattern:
            if any(fnmatchcase("/".join(parts[:i]), pattern) for i in range(1, len(parts) + 1)):
                return False
        elif any(fnmatchcase(part, pattern) for part in parts):
            return False
    return True

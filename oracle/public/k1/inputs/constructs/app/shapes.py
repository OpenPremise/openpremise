"""Every constant kind and the common statement forms, for the tree projection."""
import functools
from dataclasses import dataclass

BIG = 2 ** 70
HUGE_LITERAL = 123456789012345678901234567890
NEG = -7
RATIO = 0.25
IMAG = 3j
RAW = b"\x00\xffbytes"
NOTHING = None
DOTS = ...
FLAGS = (True, False)


@dataclass(frozen=True)
class Point:
    x: int
    y: int = 0

    @property
    def norm(self) -> float:
        return (self.x ** 2 + self.y ** 2) ** 0.5


@functools.lru_cache(maxsize=None)
def fib(n: int) -> int:
    return n if n < 2 else fib(n - 1) + fib(n - 2)


async def gather(xs):
    async for x in xs:
        yield x


def shapes(values, *args, key=None, **kw):
    total = sum(v for v in values if v is not None)
    label = f"{total:>8} items {key!r}"
    match kw:
        case {"mode": "a"}:
            return label
        case _:
            pass
    with open(__file__) as fh, open(__file__) as gh:
        _ = fh.read(1) + gh.read(1)
    try:
        return {k: v for k, v in kw.items()} | {"n": len(args)}
    except (TypeError, ValueError) as e:
        raise RuntimeError("bad") from e
    finally:
        del total


lam = lambda a, /, b=1, *, c: (a, b, c)
walrus = [y for x in range(3) if (y := x * 2)]

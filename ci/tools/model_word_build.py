#!/usr/bin/env python3
"""model_word_build.py: build one Lean run entry of the tree to a native program, by one fixed recipe, and print the
program's sha256 and size; with --pin, hold the entry, the terms and the program to a pin file.

    python3 -I -B model_word_build.py --root ROOT --lean-home DIR --entry PATH.lean --build DIR --out FILE [--pin PIN.json]
    python3 -I -B model_word_build.py --root ROOT --entry PATH.lean --closure

ROOT is the tree (a module's name is its path from ROOT: profiles/X.lean is profiles.X). DIR after --lean-home is an
unpacked Lean release: its bin/lean and bin/leanc are the two programs this tool calls, and the search path they
are given is that bin folder alone. PATH.lean is the run entry, a file of ROOT with a `main`, written as names
joined by `/`. The build folder must be empty or absent; FILE must not be there before the build, and must stand
outside the build folder (where it stood inside, a file an earlier step wrote could be taken for the program).

THE RECIPE, in order, each step ended by the first failure:
1. The entry's import closure, read from each file's header in the manner of the tree's Lean gate: from the
   file's start, past white space and comments, each header line is exactly `import`, one space and one name. A
   header line of another form, or the word `module` or `prelude` where the header is, is refused. The closure is
   taken in dependency order with a module's imports visited in the order of their names. A module that is not a
   file of ROOT (Init and its parts) is the release's own. Every file of the closure stands under grammar/ or
   profiles/, at its own path and through no symbolic link: a closure with a file of ROOT elsewhere, or with a file
   whose real place is not its path under ROOT, is refused, with --closure and in a build alike.
2. Each module of the closure, in that order, compiled once by the release's Lean to its object file and to C:
   `lean -j1 -s8192 -DautoImplicit=false -DrelaxedAutoImplicit=false -o <build>/<M>.olean -c <build>/<M>.c <M>.lean`,
   with LEAN_PATH the build folder alone. The two options are stated off because with the release's default an unbound
   name in a declaration's header is bound silently.
3. Each C file, in the order of the modules' names, compiled by the release's own C compiler driver:
   `leanc -c -O3 -ffile-prefix-map=DIR=/lean-release -o <build>/<M>.o <build>/<M>.c`.
4. The objects, in the order of the modules' names, linked by the same driver: `leanc -o FILE <objects>`.

WHY STEP 3 NAMES THE RELEASE's PLACE. Without that setting the place the release is unpacked stands as text in the
objects and in the program (the path of the release's include/lean/lean.h, beside the texts of that header's
checks): the same C files and the same release files, with the release at two places, gave two programs. The
setting has the compiler write the one name `/lean-release` wherever DIR would stand, and the release at two places
then gave one program. DIR is given as it is written and, where that is a link to another place, as the place it
leads to as well.

It prints one JSON object: the entry, the number of modules, the C files' total bytes, the program's bytes and
sha256, and the release's own version line.

WITH --closure it builds nothing and calls no program of a release: it takes step 1 alone and prints the files of
ROOT the program is built from, one path a line, in the order step 2 compiles them, the entry last. A change to any
one of those files changes the program. It takes --root and --entry and no other argument.

WITH --pin it reads the pin file BEFORE the build and refuses, with a line saying which, where: the pin file is no
JSON object of the members it reads, or holds a key twice in one object, or its `binary` is not a sha256 of 64
lower-case hex and a whole number above 0 for the size; the pin's `entry` is not the entry of the call; the pin's
`terms` is not a list whose items are each a `path` and a `sha256`, in the order of their paths with no path twice; a
term's path is no file of the entry's closure; or a term's file has another sha256 than the pin gives it. The list
may be empty, for a program whose closure holds no rule term to pin (the conditions on a term above stand for every
term a list holds). That a pin which held one term or more is not emptied is not held here: this program reads one
pin file and no earlier copy of it; that is the `model-word` workflow's to hold, against the base's copy of the pin.
After the build it holds `binary.sha256` and `binary.bytes` to the program just built and, where either differs,
prints a line naming both sums.

Exit 0: built (and, with --pin, equal to the pin). 1: built and not the pinned bytes, and nothing else. 2: every
other case: a step failed, a refusal above, a malformed call (the argument reader's own usage text, then its line),
or an error of this program itself; a line that begins `model_word_build:` says which, and a failed step's own
print follows it. There is no call that prints help and exits 0.

NOT ESTABLISHED: that two machines build the same bytes by this recipe (two builds each held to one pin show it of
those two); that the build folder's place stands nowhere in the program (step 3 renames the release's place alone;
builds in several folders have given one program); what the two programs read of the machine beyond the release
(they run on the machine's own system libraries, HOME is the machine's, and nothing here holds what the C compiler
driver opens); that no file of the closure runs a command of its own while step 2 compiles it (Lean runs a file's
commands as it compiles the file, with this program's own rights over the build folder and the release; the tree's
Lean gate, ci/tools/lean_check.py, searches each Lean file it reads for the words of such commands and refuses a
file that holds one or that imports a file it does not read; it reads words and says itself that this is not
established; this program makes no such search, so a build's word is read together with that gate's); that the
program computes what its Lean definitions say (Lean's compiler, the release's C compiler and its runtime are
trusted for that). Standard library only.
"""
import argparse
import hashlib
import json
import os
import re
import subprocess
import sys

IMPORT_LINE = re.compile(r'import ([A-Za-z0-9_]+(?:\.[A-Za-z0-9_]+)*)')
HEADER_WORD = re.compile(r"(import|module|prelude)(?![\w'])")
ENTRY = re.compile(r'[A-Za-z0-9_]+(/[A-Za-z0-9_]+)*\.lean')
FIXED_NAME = '/lean-release'
FOLDERS = ('grammar', 'profiles')
SHA256 = re.compile(r'[0-9a-f]{64}')


def once(pairs):
    """An object of a JSON text as a dict; a key that stands twice in one object is refused."""
    out = {}
    for key, value in pairs:
        if key in out:
            raise ValueError('a key stands twice in one object: %s' % key)
        out[key] = value
    return out


class Refused(Exception):
    """A refusal of the recipe's first step; its text is the line printed."""


def imports_of(path):
    """The names of the file's header, in the file's order. From the file's start, past white space and comments (a
    line comment from `--`; a block from `/-` to its `-/`, blocks inside blocks counted; a block that begins `/--`
    or `/-!` is no header comment and ends the header), each header line is exactly `import`, one space and one
    name, from a line's start to its end. The header ends at the first thing that is none of these; where that
    thing is an import line of another form or the word `module` or `prelude`, the file is refused."""
    with open(path, encoding='utf-8') as f:
        text = f.read()
    out, i, n = [], 0, len(text)
    while True:
        while i < n and text[i] in ' \t\r\n':
            i += 1
        if text.startswith('--', i):
            j = text.find('\n', i)
            i = n if j < 0 else j
            continue
        if text.startswith('/-', i) and not text.startswith(('/--', '/-!'), i):
            depth, i = 1, i + 2
            while i < n and depth:
                if text.startswith('/-', i):
                    depth, i = depth + 1, i + 2
                elif text.startswith('-/', i):
                    depth, i = depth - 1, i + 2
                else:
                    i += 1
            continue
        j = text.find('\n', i)
        line = text[i:n if j < 0 else j]
        m = IMPORT_LINE.fullmatch(line)
        if m and (i == 0 or text[i - 1] == '\n'):
            out.append(m.group(1))
            i = n if j < 0 else j
            continue
        if HEADER_WORD.match(line):
            raise Refused('a header line this reader does not take, in %s: %s' % (path, line.strip()[:80]))
        return out


def closure(root, entry_mod):
    """The entry's modules that are files of ROOT, in dependency order (imports first, in the order of their names)."""
    order, seen, onpath = [], set(), set()

    def visit(mod):
        if mod in seen:
            return
        if mod in onpath:
            raise Refused('an import cycle at %s' % mod)
        path = os.path.join(root, mod.replace('.', '/') + '.lean')
        if not os.path.isfile(path):
            return
        if os.path.realpath(path) != os.path.join(os.path.realpath(root), mod.replace('.', '/') + '.lean'):
            raise Refused('a file of the closure is reached through a link: %s' % (mod.replace('.', '/') + '.lean'))
        onpath.add(mod)
        for dep in sorted(imports_of(path)):
            visit(dep)
        onpath.discard(mod)
        seen.add(mod)
        order.append(mod)

    visit(entry_mod)
    for mod in order:
        if mod.split('.')[0] not in FOLDERS or '.' not in mod:
            raise Refused('a file of the closure stands outside grammar/ and profiles/: %s'
                          % (mod.replace('.', '/') + '.lean'))
    return order


def run(cmd, cwd, env):
    p = subprocess.run(cmd, cwd=cwd, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    return p.returncode, p.stdout.decode('utf-8', 'replace')


def sha_file(path):
    h = hashlib.sha256()
    with open(path, 'rb') as f:
        for chunk in iter(lambda: f.read(1 << 20), b''):
            h.update(chunk)
    return h.hexdigest()


def main(argv=None):
    ap = argparse.ArgumentParser(prog='model_word_build', add_help=False)
    ap.add_argument('--root', required=True)
    ap.add_argument('--lean-home')
    ap.add_argument('--entry', required=True)
    ap.add_argument('--build')
    ap.add_argument('--out')
    ap.add_argument('--pin')
    ap.add_argument('--closure', action='store_true')
    a = ap.parse_args(argv)
    others = (('--lean-home', a.lean_home), ('--build', a.build), ('--out', a.out))
    if a.closure:
        given = [name for name, value in others + (('--pin', a.pin),) if value is not None]
        if given:
            ap.error('--closure takes --root and --entry alone, not %s' % ', '.join(given))
    else:
        lacking = [name for name, value in others if value is None]
        if lacking:
            ap.error('the following arguments are required: %s' % ', '.join(lacking))
    root = os.path.abspath(a.root)
    if not ENTRY.fullmatch(a.entry) or not os.path.isfile(os.path.join(root, a.entry)):
        print('model_word_build: the entry is no .lean file of the root, written as names joined by /: %s' % a.entry)
        return 2
    if a.closure:
        entry_mod = a.entry[:-len('.lean')].replace('/', '.')
        try:
            mods = closure(root, entry_mod)
        except Refused as e:
            print('model_word_build: %s' % e)
            return 2
        if not mods or mods[-1] != entry_mod:
            print('model_word_build: the closure does not end at the entry: %s' % a.entry)
            return 2
        for m in mods:
            print(m.replace('.', '/') + '.lean')
        return 0
    home, build, out = (os.path.abspath(x) for x in (a.lean_home, a.build, a.out))
    lean, leanc = os.path.join(home, 'bin', 'lean'), os.path.join(home, 'bin', 'leanc')
    for tool in (lean, leanc):
        if not os.path.isfile(tool):
            print('model_word_build: the release lacks %s' % tool)
            return 2
    if os.path.isdir(build) and os.listdir(build):
        print('model_word_build: the build folder is not empty: %s' % build)
        return 2
    if os.path.lexists(out):
        print('model_word_build: the out file is there before the build: %s' % out)
        return 2
    if os.path.commonpath([os.path.realpath(build), os.path.realpath(out)]) == os.path.realpath(build):
        print('model_word_build: the out file stands in the build folder: %s' % out)
        return 2
    pin = None
    if a.pin:
        try:
            with open(a.pin, encoding='utf-8') as f:
                doc = json.load(f, object_pairs_hook=once)
            if not isinstance(doc['terms'], list):
                raise TypeError('terms is no list')
            size, digest = doc['binary']['bytes'], doc['binary']['sha256']
            if type(size) is not int or size < 1 or not isinstance(digest, str) or not SHA256.fullmatch(digest):
                raise TypeError('binary is not a sha256 of 64 lower-case hex and a size above 0')
            pin = {'sha256': doc['binary']['sha256'], 'bytes': doc['binary']['bytes'], 'entry': doc['entry'],
                   'terms': [(t['path'], t['sha256']) for t in doc['terms']]}
        except (OSError, ValueError, KeyError, TypeError) as e:
            print('model_word_build: the pin file cannot be read: %r' % (e,))
            return 2
        paths = [p for p, _ in pin['terms']]
        if not all(isinstance(p, str) for p in paths) or paths != sorted(set(paths)):
            print("model_word_build: the pin's terms are not one or more items in the order of their paths, none twice")
            return 2
        if pin['entry'] != a.entry:
            print('model_word_build: the pin names another entry than the call: %s' % (pin['entry'],))
            return 2
    entry_mod = a.entry[:-len('.lean')].replace('/', '.')
    try:
        mods = closure(root, entry_mod)
    except Refused as e:
        print('model_word_build: %s' % e)
        return 2
    if not mods or mods[-1] != entry_mod:
        print('model_word_build: the closure does not end at the entry: %s' % a.entry)
        return 2
    for term, want in (pin['terms'] if pin else []):
        if not ENTRY.fullmatch(term) or term[:-len('.lean')].replace('/', '.') not in mods:
            print("model_word_build: the pin's term is no file of the entry's closure: %s" % term)
            return 2
        if sha_file(os.path.join(root, term)) != want:
            print("model_word_build: the pin's term has another sha256 than the file: %s" % term)
            return 2
    os.makedirs(build, exist_ok=True)
    env = {'PATH': os.path.join(home, 'bin'), 'LANG': 'C.UTF-8', 'LEAN_PATH': build,
           'HOME': os.environ.get('HOME', build)}
    for m in mods:
        rel = m.replace('.', '/')
        os.makedirs(os.path.dirname(os.path.join(build, rel)), exist_ok=True)
        rc, text = run([lean, '-j1', '-s8192', '-DautoImplicit=false', '-DrelaxedAutoImplicit=false',
                        '-o', os.path.join(build, rel + '.olean'),
                        '-c', os.path.join(build, rel + '.c'), rel + '.lean'], root, env)
        if rc != 0 or re.search(r'(?m)^\S*:\d+:\d+: error', text):
            print('model_word_build: lean failed on %s (exit %d)\n%s' % (m, rc, text))
            return 2
    places = [home] + ([os.path.realpath(home)] if os.path.realpath(home) != home else [])
    fixed = ['-ffile-prefix-map=%s=%s' % (place, FIXED_NAME) for place in places]
    names = sorted(mods)
    c_bytes = 0
    for m in names:
        rel = os.path.join(build, m.replace('.', '/'))
        c_bytes += os.path.getsize(rel + '.c')
        rc, text = run([leanc, '-c', '-O3'] + fixed + ['-o', rel + '.o', rel + '.c'], build, env)
        if rc != 0:
            print('model_word_build: the C compiler failed on %s (exit %d)\n%s' % (m, rc, text))
            return 2
    rc, text = run([leanc, '-o', out] + [os.path.join(build, m.replace('.', '/') + '.o') for m in names], build, env)
    if rc != 0 or not os.path.isfile(out):
        print('model_word_build: the link failed (exit %d)\n%s' % (rc, text))
        return 2
    rc, version = run([lean, '--version'], root, env)
    if rc != 0:
        print('model_word_build: the release did not print its version (exit %d)\n%s' % (rc, version))
        return 2
    got = {'entry': a.entry, 'modules': len(mods), 'c_bytes': c_bytes, 'binary_bytes': os.path.getsize(out),
           'binary_sha256': sha_file(out), 'lean_version': version.strip()}
    print(json.dumps(got, sort_keys=True))
    if pin:
        if pin['sha256'] != got['binary_sha256'] or pin['bytes'] != got['binary_bytes']:
            print('model_word_build: NOT THE PINNED PROGRAM: built %s (%d bytes), pinned %s (%s bytes)'
                  % (got['binary_sha256'], got['binary_bytes'], pin['sha256'], pin['bytes']))
            return 1
        print('model_word_build: the pinned program: %s' % pin['sha256'])
    return 0


def guarded(argv=None):
    """Exit status 1 has one meaning, so an error of this program itself is given status 2 and a line."""
    try:
        return main(argv)
    except Exception as e:
        print('model_word_build: a step failed with an error of this program: %r' % (e,))
        return 2


if __name__ == '__main__':
    sys.exit(guarded())

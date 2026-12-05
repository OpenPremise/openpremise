"""Holds the FastAPI profile's pinned folder to this cases folder: the rule set, the two kinds files and the words
file of the profile are this folder's own, byte for byte. Standard library only.

    python3.14 -I -B make_profile.py           writes the four files into the profile's folder from this folder's
    python3.14 -I -B make_profile.py --check   writes nothing; ends 1 where one of the four differs

ONE SOURCE: `make_rules.py` and `make_kinds.py` write this folder's RULES.json, WORDS.json, KINDS.maker.json and
KINDS.answers.json; this program carries them to `kernel/profiles/python/fastapi/` (the three of the group to its
folder `identity/`, the words file beside the head file). It writes nothing else there: the head file and the
claims table are the profile's own, written by hand, and the manifest `PROFILE.json` is written by the tree's
folder tool, which must be run again after any of the four changes:

    python3.14 -I -B tools/profile_folder.py manifest --repo . --profile python/fastapi --out NEW_FILE

(the tool writes no file that stands: write to a new path and move it over the folder's PROFILE.json).
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
PROFILE = os.path.join(os.path.dirname(os.path.dirname(HERE)), "profiles", "python", "fastapi")
CARRIED = (("RULES.json", os.path.join("identity", "RULES.json")),
           ("KINDS.maker.json", os.path.join("identity", "KINDS.maker.json")),
           ("KINDS.answers.json", os.path.join("identity", "KINDS.answers.json")),
           ("WORDS.json", "WORDS.json"))


def main(argv):
    if argv not in ([], ["--check"]):
        sys.stderr.write(__doc__)
        return 2
    differ = 0
    for own, there in CARRIED:
        with open(os.path.join(HERE, own), "rb") as f:
            mine = f.read()
        path = os.path.join(PROFILE, there)
        theirs = None
        if os.path.exists(path):
            with open(path, "rb") as f:
                theirs = f.read()
        if theirs == mine:
            continue
        differ += 1
        if argv:
            print("make_profile: %s is not this folder's %s" % (there, own))
        else:
            os.makedirs(os.path.dirname(path), exist_ok=True)
            with open(path, "wb") as f:
                f.write(mine)
            print("make_profile: wrote %s" % there)
    print("make_profile: files of the profile held to this folder's: %d; %s: %d" % (
        len(CARRIED), "differ" if argv else "written anew", differ))
    return 1 if argv and differ else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

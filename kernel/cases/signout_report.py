"""Print the sign-out reading from one completed kernel check as a JSON line."""

import argparse
import json
from pathlib import Path


PROFILES = {"python/flask": ("AUTH-4", "flask.signout"), "python/django": ("IDENT-4", "django.signout")}


def signout_report(claims, facts):
    profile = claims["profile_id"]
    obligation, kind = PROFILES[profile]
    claim, = [row for row in claims["claims"] if row["obligation_id"] == obligation]
    reading = claim["word"]
    reason = claim["reason"]
    if reading == "not_established" and reason == "no_case" and claim["answer_word"] == "no_case":
        reading = "no_case"

    signout = [fact for fact in facts if fact["kind"] == kind]
    if reason == "unit_not_built" and not signout:
        return {"profile": profile, "requirement": obligation, "reading": reading,
                "signout_entry": "unread", "gap": "This version does not read the sign-out requirement.", "places": []}
    fact, = signout
    values = fact["values"]
    if fact["status"] != "known" or values["entry_found"] not in ("yes", "no", "unread"):
        raise ValueError("incomplete sign-out fact")
    places = json.loads(values["places"])
    if not isinstance(places, list) or not all(isinstance(place, str) for place in places):
        raise ValueError("invalid sign-out places")
    gap = None
    if reading == "not_established":
        gap = values["detail"] if reason == "answer_word" else reason
    result = {"profile": profile, "requirement": obligation, "reading": reading,
              "signout_entry": values["entry_found"], "gap": gap, "places": places}
    item = claim.get("answer_item")
    if item is not None:
        result["action"] = item["work"]
        if item in claim.get("unproved", []):
            result["subject_premise"] = item["what"]
    conditions = [row for row in claim.get("assumed_code", []) if row.get("class", "").startswith("signout_")]
    if conditions:
        result["assumptions"] = [{k: row[k] for k in ("sentence", "closer", "places")} for row in conditions]
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path, help="directory containing claims.json and facts.json from check")
    args = parser.parse_args()
    try:
        claims, facts = (json.loads((args.output / name).read_bytes()) for name in ("claims.json", "facts.json"))
        print(json.dumps(signout_report(claims, facts), ensure_ascii=True))
    except (OSError, TypeError, ValueError, KeyError):
        parser.exit(2, "The check output does not contain one readable sign-out result.\n")


if __name__ == "__main__":
    main()

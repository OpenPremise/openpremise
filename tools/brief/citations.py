"""Citation rule for the 25 original whole-file policies in the unified kit."""


def cite(slug, raw, checks):
    # Versioned predicates and PQC checks have separate readers. Only the
    # legacy kit uses its original structured witness locator.
    if checks or slug.endswith("-v2") or slug.startswith("pqc-"):
        raise ValueError("expected a whole-file policy")
    return 1, max(1, raw.count(b"\n") + int(not raw.endswith(b"\n")))

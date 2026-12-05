"""Dispatch an isolated directory invocation to an installed tool."""
import sys


def main():
    tool = sys.argv.pop(1) if len(sys.argv) > 1 else None
    if tool == "premise_blueprint":
        import premise_blueprint
        try:
            return premise_blueprint.main()
        except (KeyError, ValueError, OSError, TypeError) as error:
            raise SystemExit(f"blueprint input error: {error}") from error
    if tool == "profile_folder":
        import profile_folder
        return profile_folder.main(sys.argv[1:])
    raise SystemExit("unknown installed tool")


if __name__ == "__main__":
    raise SystemExit(main())

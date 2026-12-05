"""Dispatch an isolated directory invocation to an installed tool."""
import sys


def main():
    tool = sys.argv.pop(1) if len(sys.argv) > 1 else None
    if tool == "open_entry_decider":
        import open_entry_decider
        return open_entry_decider.main()
    if tool == "open_entry_views":
        import open_entry_views
        return open_entry_views.main()
    if tool == "spec_shards":
        import spec_shards
        return spec_shards.main()
    if tool == "holds_premise_kernel":
        import holds_premise_kernel
        return holds_premise_kernel.main(sys.argv[1:])
    if tool == "spec_run":
        import spec_run
        return spec_run.main()
    raise SystemExit("unknown installed tool")


if __name__ == "__main__":
    raise SystemExit(main())

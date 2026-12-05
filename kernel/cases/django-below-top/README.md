# Django Below-Top Claim Cause Cases

Eight planted Django applications with pinned expected documents (`documents/*.json`, `EXPECTED.txt`)
covering `django.declared_module_below_top`:
- `django-subpath-parent-unstated`, `django-subpath-pkg-root-unstated`: below-top apps without `import_roots`.
- `django-subpath-relimport-only`: below-top app using relative imports alone.
- `django-missing-module-nowhere`: declared settings module absent from every folder (unchanged).
- `django-subpath-two-candidates`: two folders each holding `.demo.settings` (one gap per candidate file).
- `django-at-top`: settings module at repository top (unchanged).
- `django-subpath-parent-stated`, `django-subpath-pkg-root-stated`: stated `import_roots` controls (unchanged).

Run:

```
python3.14 -I -B kernel/cases/django-below-top/run_cases.py --kernel BIN --work WORK
python3.14 -I -B kernel/cases/django-below-top/run_cases.py --self-check
python3.14 -I -B kernel/cases/django-below-top/run_cases.py --self-test-red
```

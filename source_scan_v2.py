#!/usr/bin/env python3
"""Forensics of a Leak, Part IV: source scan (v2).

Reads the Lean source of a formal proof as plain text. No build is needed.
It answers three questions:

  1. Does the STATEMENT contain a length, a distance, a measure or a variance?
  2. How many files of the PROOF contain one?
  3. How many imports below the entry module does each first appear?

Usage:
  python3 source_scan_v2.py SRC_DIR ENTRY_MODULE STATEMENT_FILE [STATEMENT_FILE ...]

  SRC_DIR         folder that holds the .lean files of the proof
  ENTRY_MODULE    module of the final theorem, e.g.  Main
  STATEMENT_FILE  the file or files that hold the statement, relative to SRC_DIR

This is a text scan. It shows where the structures sit. Whether the final theorem
depends on them is a question for the kernel: see the #step0 command in Step0Audit.
"""
import os, re, sys, collections

PATTERNS = [
    ("inner product space",   r"InnerProductSpace"),
    ("inner product ⟪ ⟫",      r"⟪"),
    ("Euclidean space",       r"EuclideanSpace"),
    ("norm ‖ ‖",               r"‖"),
    ("Parseval / Plancherel", r"[Pp]arseval|[Pp]lancherel"),
    ("mean square / second moment", r"[mM]eanSquare|mean_square|[sS]econdMoment|second_moment"),
    ("square integrable / L2 space", r"[sS]quareIntegrable|square_integrable|MeasureTheory\.Lp|MemLp|Memℒp"),
    ("variance",              r"(?<![iI]n)(?<![cC]o)[vV]ariance"),   # not invariance, not covariance
]
# v2: also reads the newer Lean module forms "public import", "private import",
# "meta import" and "import all"; v1 read only plain "import" lines.
IMPORT = re.compile(r"^(?:public\s+|private\s+)?(?:meta\s+)?import\s+(?:all\s+)?(\S+)", re.M)

def main():
    if len(sys.argv) < 4:
        print(__doc__); sys.exit(1)
    src, entry, stmts = sys.argv[1], sys.argv[2], sys.argv[3:]
    pats = [(n, re.compile(p)) for n, p in PATTERNS]
    imports, flags, nlines = {}, {}, 0
    for dp, _, fn in os.walk(src):
        for f in fn:
            if not f.endswith(".lean"): continue
            path = os.path.join(dp, f)
            mod = os.path.relpath(path, src)[:-5].replace(os.sep, ".")
            text = open(path, encoding="utf-8", errors="replace").read()
            nlines += text.count("\n")
            imports[mod] = IMPORT.findall(text)
            flags[mod] = {n for n, r in pats if r.search(text)}
    print(f"Source: {len(imports)} Lean files, {nlines} lines")

    print("\n1. The statement")
    for s in stmts:
        text = open(os.path.join(src, s), encoding="utf-8").read()
        hits = [n for n, r in pats if r.search(text)]
        print(f"   {s}: {text.count(chr(10))} lines; structures found: {hits if hits else 'none'}")

    depth, parent, queue = {entry: 0}, {}, collections.deque([entry])
    while queue:
        u = queue.popleft()
        for v in imports.get(u, []):
            if v in imports and v not in depth:
                depth[v] = depth[u] + 1; parent[v] = u; queue.append(v)
    print(f"\n2. The proof: {len(depth)} files in the import closure of {entry}, deepest at {max(depth.values())} imports")
    print(f"   {'structure':32s} {'files':>7s}   first appears")
    for n, _ in pats:
        found = [(depth[m], m) for m in depth if n in flags[m]]
        if not found:
            print(f"   {n:32s} {0:7d}   never"); continue
        d, m = min(found)
        print(f"   {n:32s} {len(found):7d}   {d} imports below {entry}, in {m}")

if __name__ == "__main__":
    main()

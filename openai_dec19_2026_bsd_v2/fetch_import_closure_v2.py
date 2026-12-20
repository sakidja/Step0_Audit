#!/usr/bin/env python3
"""fetch_import_closure_v2.py

Downloads from a Git repository only the Lean files that a Step 0 source scan reads:
the statement files, the entry module of the proof, and every file the entry module
reaches through its imports. Nothing else of the repository is downloaded.

v2: runs on Python 3.6 and later, and on older Git (sparse checkout is set through
the repository's own configuration file, so the "git sparse-checkout" command is
not needed).

Usage:
  python3 fetch_import_closure_v2.py REPO_DIR COMMIT SRC_PREFIX ENTRY_MODULE STATEMENT_FILE [...]

  REPO_DIR        a clone made with:  git clone --filter=blob:none --no-checkout URL REPO_DIR
  COMMIT          the commit to read
  SRC_PREFIX      folder inside the repository that holds the .lean files, e.g.  lean
  ENTRY_MODULE    module of the final theorem
  STATEMENT_FILE  statement file or files, relative to SRC_PREFIX

Imports are read with the same pattern as source_scan_v2.py (plain, public, private,
meta and "import all"), so the files fetched are the import closure that scan follows.
It writes the list of fetched files to fetched_files.txt in the current folder.
"""
import io, os, re, subprocess, sys

IMPORT = re.compile(r"^(?:public\s+|private\s+)?(?:meta\s+)?import\s+(?:all\s+)?(\S+)", re.M)

def git(repo, *args):
    p = subprocess.run(["git", "-C", repo] + list(args), stdout=subprocess.PIPE,
                       stderr=subprocess.PIPE, universal_newlines=True)
    if p.returncode != 0:
        sys.exit("git %s failed:\n%s" % (" ".join(args), p.stderr))
    return p.stdout

def main():
    if len(sys.argv) < 6:
        print(__doc__); sys.exit(1)
    repo, commit, prefix, entry, stmts = sys.argv[1], sys.argv[2], sys.argv[3].strip("/"), sys.argv[4], sys.argv[5:]
    tree = git(repo, "ls-tree", "-r", "--name-only", commit, "--", prefix).splitlines()
    lean = set(p for p in tree if p.endswith(".lean"))
    def path_of(mod):
        return prefix + "/" + mod.replace(".", "/") + ".lean"
    want = set(prefix + "/" + s for s in stmts) | {path_of(entry)}
    missing = sorted(p for p in want if p not in lean)
    if missing:
        sys.exit("Not in the repository at this commit: " + ", ".join(missing))
    git_dir = git(repo, "rev-parse", "--git-dir").strip()
    if not os.path.isabs(git_dir):
        git_dir = os.path.join(repo, git_dir)
    info = os.path.join(git_dir, "info")
    if not os.path.isdir(info):
        os.makedirs(info)
    git(repo, "config", "core.sparseCheckout", "true")
    have, level, first = set(), 0, True
    while want - have:
        new = want - have
        have |= new
        with io.open(os.path.join(info, "sparse-checkout"), "w", newline="\n") as f:
            f.write(u"".join(u"/" + p + u"\n" for p in sorted(have)))
        if first:
            git(repo, "checkout", "-q", commit)
            first = False
        else:
            git(repo, "read-tree", "-mu", "HEAD")
        for p in sorted(new):
            with io.open(os.path.join(repo, *p.split("/")), encoding="utf-8", errors="replace") as f:
                text = f.read()
            for mod in IMPORT.findall(text):
                q = path_of(mod)
                if q in lean:
                    want.add(q)
        print("level %2d: %4d new files, %4d in total" % (level, len(new), len(have)))
        sys.stdout.flush()
        level += 1
    with io.open("fetched_files.txt", "w", newline="\n") as f:
        f.write(u"\n".join(sorted(have)) + u"\n")
    print("Fetched %d of the %d Lean files under %s/ (list in fetched_files.txt)" % (len(have), len(lean), prefix))

if __name__ == "__main__":
    main()

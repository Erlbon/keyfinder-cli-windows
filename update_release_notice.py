"""Puts the LICENSE and NOTICE.txt of this repository into a copy of the published release zip.

Called by .github/workflows/release-notice.yml, which downloads the old zip and uploads the new one.
Every other file is copied byte for byte.

Usage: python update_release_notice.py <old zip> <new zip>
"""
import copy
import os
import sys
import zipfile


def windows_text(path):
    """The file with Windows line endings, so that every editor on Windows shows it correctly."""
    with open(path, "rb") as f:
        return f.read().replace(b"\r\n", b"\n").replace(b"\n", b"\r\n")


def main(old_path, new_path):
    texts = {"LICENSE.txt": windows_text("LICENSE"), "NOTICE.txt": windows_text("NOTICE.txt")}
    with zipfile.ZipFile(old_path) as old:
        names = old.namelist()
        missing = set(texts) - set(names)
        if missing:
            raise SystemExit(f"The zip has no {', '.join(sorted(missing))}. Nothing was changed.")
        changed = [n for n in texts if old.read(n) != texts[n]]
        if changed:
            with zipfile.ZipFile(new_path, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as new:
                for info in old.infolist():
                    data = texts.get(info.filename, old.read(info))
                    new.writestr(copy.copy(info), data, compresslevel=9)   # writestr changes the record it gets
            with zipfile.ZipFile(new_path) as new:
                if new.namelist() != names:
                    raise SystemExit("The new zip does not have the same files. Do not use it.")
                for n in names:
                    if new.read(n) != texts.get(n, old.read(n)):
                        raise SystemExit(f"{n} is not correct in the new zip. Do not use it.")
    print(f"The new zip is ready. Changed: {', '.join(changed)}." if changed else "The release zip already has these files.")
    if "GITHUB_OUTPUT" in os.environ:
        with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as f:
            f.write(f"changed={'yes' if changed else 'no'}\n")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])

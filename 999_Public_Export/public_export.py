#!/usr/bin/env python3
# -------------------------------------------------------------
# Script: public_export.py
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Writes the public copy of the repository into a target folder,
# usually a clone of the public repository, so that a version can
# be published from the private working copy. The copy holds the
# files that git tracks, apart from the paths of the
# configuration: the conversation with the agents, their interim
# code and the developer tools that depend on their rules.
# After the copy, the script searches the copied text files for
# the names of the excluded paths and lists every match, so that
# the user can check that nothing public sends the reader to a
# file that is not published.
# -------------------------------------------------------------
# Inputs
#   target : command-line argument. The folder of the public copy.
#            It must exist. Everything in it is deleted first,
#            apart from the names of kept_in_target.
#   public_export_config.csv, in the folder of this script.
# -------------------------------------------------------------
# Outputs
#   The public copy, in the target folder.
#   On the console: the number of files copied, and every line of
#   a copied text file that names an excluded path.
# -------------------------------------------------------------
# Code outline
# 1. Read the configuration
# 2. List the public files
# 3. Empty the target folder
# 4. Copy the public files
# 5. Search the copy for excluded names
# -------------------------------------------------------------
# Usage instructions
# Run from the root of the repository, with a clean working tree:
#   python3 999_Public_Export/public_export.py ../public_clone
# Then review, commit, tag and push the public clone by hand.
# -------------------------------------------------------------
import csv
import os
import shutil
import subprocess
import sys


def main():

    # ---------------------------------------------------------
    # 1. Read the configuration
    # Rows that start with # and the unit row are skipped.
    # ---------------------------------------------------------
    if len(sys.argv) != 2 or not os.path.isdir(sys.argv[1]):
        sys.exit("Give an existing target folder as the only argument.")
    target = os.path.abspath(sys.argv[1])
    root = os.path.abspath(os.getcwd())
    if target == root or target.startswith(root + os.sep):
        sys.exit("The target folder must be outside the repository.")

    config_file = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                               "public_export_config.csv")
    settings = {"excluded_path": [],
                "excluded_prefix": [],
                "kept_in_target": []}
    with open(config_file, newline="", encoding="utf-8") as handle:
        rows = [row for row in csv.reader(handle)
                if row and not row[0].startswith("#")]
    for row in rows[2:]:
        if row[0] not in settings:
            sys.exit("Unknown setting in " + config_file + ": " + row[0])
        settings[row[0]].append(row[1])

    # ---------------------------------------------------------
    # 2. List the public files
    # git lists the tracked files, so ignored and private files
    # are never copied.
    # ---------------------------------------------------------
    tracked = subprocess.run(["git", "ls-files", "-z"],
                             capture_output=True,
                             check=True).stdout.decode("utf-8")
    tracked = [path for path in tracked.split("\0") if path]

    def is_excluded(path):
        top = path.split("/")[0]
        for excluded in settings["excluded_path"]:
            if path == excluded or path.startswith(excluded + "/"):
                return True
        return any(top.startswith(prefix)
                   for prefix in settings["excluded_prefix"])

    public = [path for path in tracked if not is_excluded(path)]

    # ---------------------------------------------------------
    # 3. Empty the target folder
    # Files removed from the repository disappear from the copy.
    # ---------------------------------------------------------
    for name in os.listdir(target):
        if name in settings["kept_in_target"]:
            continue
        full = os.path.join(target, name)
        if os.path.isdir(full) and not os.path.islink(full):
            shutil.rmtree(full)
        else:
            os.remove(full)

    # ---------------------------------------------------------
    # 4. Copy the public files
    # ---------------------------------------------------------
    for path in public:
        destination = os.path.join(target, path)
        os.makedirs(os.path.dirname(destination), exist_ok=True)
        shutil.copy2(os.path.join(root, path), destination)
    print("Files copied: " + str(len(public)))

    # ---------------------------------------------------------
    # 5. Search the copy for excluded names
    # The names searched are the excluded paths and the top-level
    # names that the excluded prefixes match in the repository.
    # Binary files are skipped.
    # ---------------------------------------------------------
    prefixed = {path.split("/")[0] for path in tracked
                if any(path.startswith(prefix)
                       for prefix in settings["excluded_prefix"])}
    names = settings["excluded_path"] + sorted(prefixed)
    matches = 0
    for path in public:
        try:
            with open(os.path.join(target, path),
                      encoding="utf-8") as handle:
                lines = handle.readlines()
        except (UnicodeDecodeError, OSError):
            continue
        for number, line in enumerate(lines, start=1):
            if any(name in line for name in names):
                matches += 1
                print(path + ":" + str(number) + ": " + line.strip()[:100])
    print("Lines that name an excluded path: " + str(matches))


if __name__ == "__main__":
    main()

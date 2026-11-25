#!/usr/bin/env python3
# -------------------------------------------------------------
# Script: check_repository.py
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# Checks the rules of 00_Core_Agent_Instructions/ that can be
# checked mechanically, so that they do not depend on an agent
# remembering them. Each check reads its settings from
# check_repository_config.csv, in the folder of this script:
#   1. claude_imports: every file that CLAUDE.md imports exists.
#   2. rule_references: every section cited between the rules
#      exists.
#   3. agent_references: no file outside the agent folders sends
#      the reader to an agent document.
#   4. identifiers: no file holds a value with the forms of the
#      identifiers of the private data, given in "Identifier
#      forms" in 10_Project.md.
#   5. code_headers: every code file carries the full header, with
#      the name of the repository of 10_Project.md.
#   6. comment_length: no comment line is longer than the limit.
#   7. function_files: each file of a function folder defines the
#      function it is named after.
#   8. gitkeep: every subfolder holds a .gitkeep file.
#   9. backup_files: no backup or R session file is committed.
#   10. file_size: no file is larger than the limit.
#   11. markdown_frontmatter: no markdown file carries the
#       frontmatter of an editor.
#   12. dated_names: the agent documents are named with their date.
#   13. config_units: every configuration file fills in its units.
#   14. paths_table: each table of paths exists, and every path of
#       it that must exist does exist.
# The forbidden folders and the private folders are never read:
# the files are listed by git, which ignores the private folders,
# and the forbidden ones are removed from the list before any
# check sees it. The folders of the .gitkeep check are found on
# disk, without entering the forbidden, private or ignored ones.
# Functions of the file, all used by main():
#   - read_config, setting, settings
#   - list_files, list_folders, private_folders, read_lines
#   - one function per check, named check_<check>
#   - main
# -------------------------------------------------------------
# Inputs
#   check_repository_config.csv, in the folder of this script.
#   Optionally, the names of the checks to run, as arguments. With
#   no argument, every check is run.
#   The files of the repository.
# -------------------------------------------------------------
# Outputs
#   The result of each check and its findings, on standard output.
#   Exit status 0 when no check has findings, 1 otherwise, and 2
#   when an argument names no check.
# -------------------------------------------------------------
# Code outline
# 1. Read the configuration.
# 2. List the files and folders of the repository.
# 3. Run each check.
# 4. Print the results and exit with their verdict.
# -------------------------------------------------------------
# Usage instructions
# Run from the root of the repository, with Python 3 and no extra
# package:
#   python3 999_Repository_Checks/check_repository.py
# The names of some checks can be given to run only those, for
# example:
#   python3 999_Repository_Checks/check_repository.py gitkeep
# -------------------------------------------------------------

import csv
import fnmatch
import json
import os
import re
import subprocess
import sys

CONFIG_FILE = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                           "check_repository_config.csv")
RULES_FOLDER = "00_Core_Agent_Instructions"


# -------------------------------------------------------------
# Function: read_config, setting, settings
# Overall description: read the configuration table of the checks
#   and give the values of one setting.
# Inputs: the path of the table; a check and a setting name.
# Outputs: a list of (check, setting, value); one value or a list.
# Code outline: skip comments, the header and the unit row.
# Usage instructions: config = read_config(CONFIG_FILE)
# -------------------------------------------------------------
def read_config(path):
    rows = []
    with open(path, encoding="utf-8") as handle:
        lines = [line.strip() for line in handle]
    lines = [line for line in lines if line and not line.startswith("#")]
    for fields in csv.reader(lines[2:]):
        rows.append((fields[0], fields[1], ",".join(fields[2:])))
    return rows


def settings(config, check, name):
    return [value for (row_check, row_name, value) in config
            if row_check == check and row_name == name]


def setting(config, check, name):
    values = settings(config, check, name)
    return values[0] if values else None


# -------------------------------------------------------------
# Function: list_files, private_folders, list_folders, read_lines
# Overall description: list the files that git tracks or would
#   track, without the forbidden and the private folders, which
#   git itself leaves out; find the private folders; list the
#   folders on disk for the .gitkeep check, with / as separator on
#   every system; and read a text file.
# Inputs: the configuration; a path.
# Outputs: lists of paths, relative to the root; lines of text.
# Code outline: git ls-files, then filters by path and name.
# Usage instructions: files = list_files(config)
# -------------------------------------------------------------
def is_excluded(path, config):
    parts = path.split("/")
    for excluded in settings(config, "general", "excluded_path"):
        if path == excluded or path.startswith(excluded + "/"):
            return True
    names = settings(config, "general", "excluded_folder_name")
    return any(part in names for part in parts[:-1]) or parts[0] in names


def excluded_pathspecs(config):
    specs = [f":(exclude){path}"
             for path in settings(config, "general", "excluded_path")]
    specs += [f":(exclude,glob)**/{name}/**"
              for name in settings(config, "general",
                                   "excluded_folder_name")]
    specs += [f":(exclude){path}" for path in private_folders()]
    return specs


def list_files(config):
    # The forbidden and private folders are left out by git itself,
    # so that not even the names of their files are listed, and each
    # remaining path is tested against the exclusions before the
    # file system is asked about it.
    output = subprocess.run(
        ["git", "ls-files", "-z", "--cached", "--others",
         "--exclude-standard", "--", "."] + excluded_pathspecs(config),
        capture_output=True, text=True, check=True).stdout
    files = [name for name in output.split("\0") if name]
    return sorted(path for path in files
                  if not is_excluded(path, config) and os.path.isfile(path))


def private_folders():
    path = os.path.join(".claude", "settings.json")
    if not os.path.isfile(path):
        return []
    with open(path, encoding="utf-8") as handle:
        deny = json.load(handle).get("permissions", {}).get("deny", [])
    folders = []
    for rule in deny:
        match = re.fullmatch(r"Read\(/([^*]+)/\*\*\)", rule)
        if match:
            folders.append(match.group(1))
    return folders


def is_ignored(path):
    return subprocess.run(["git", "check-ignore", "-q", path]).returncode == 0


def list_folders(config):
    private = private_folders()
    folders = []
    for root, dirs, _ in os.walk("."):
        kept = []
        for name in sorted(dirs):
            # The separators are always /, also on Windows, so that
            # the exclusions and the private folders, written with /,
            # are matched on every system.
            path = os.path.normpath(os.path.join(root, name)).replace(
                os.sep, "/")
            if name.startswith(".") or is_excluded(path + "/x", config):
                continue
            if path in private:
                folders.append(path)
                continue
            if is_ignored(path):
                continue
            folders.append(path)
            kept.append(name)
        dirs[:] = kept
    return folders


def read_lines(path):
    try:
        with open(path, encoding="utf-8") as handle:
            return handle.read().splitlines()
    except UnicodeDecodeError:
        return []


def is_agent_file(path, config):
    return any(path.startswith(folder + "/")
               for folder in settings(config, "general", "agent_folder"))


def project_text(config):
    path = setting(config, "general", "project_file")
    return read_lines(path) if path and os.path.isfile(path) else []


# -------------------------------------------------------------
# Function: check_claude_imports, check_rule_references
# Overall description: the files imported by CLAUDE.md, and the
#   sections cited between the rules, exist.
# Inputs: the configuration and the list of files.
# Outputs: a list of findings.
# Code outline: find each import or citation, then look it up.
# Usage instructions: called by main().
# -------------------------------------------------------------
def check_claude_imports(config, files):
    findings = []
    for line in read_lines("CLAUDE.md"):
        if line.startswith("@") and not os.path.isfile(line[1:].strip()):
            findings.append("CLAUDE.md imports a missing file: " + line[1:])
    return findings


def headings(path):
    return {re.sub(r"^#+\s*", "", line).strip()
            for line in read_lines(path) if line.startswith("#")}


def check_rule_references(config, files):
    findings = []
    cited = re.compile(r'"([A-Z][A-Za-z ,]+)" in `([0-9]{2}_[A-Za-z_]+\.md)`')
    local = re.compile(r'"([A-Z][A-Za-z ,]+)" (above|below)')
    sources = ["CLAUDE.md"] + [path for path in files
                               if path.startswith(RULES_FOLDER + "/")
                               and path.endswith(".md")]
    for source in sources:
        for number, line in enumerate(read_lines(source), 1):
            for section, target in cited.findall(line):
                target_path = os.path.join(RULES_FOLDER, target)
                if section not in headings(target_path):
                    findings.append(f"{source}:{number}: no section "
                                    f'"{section}" in {target}')
            for section, _ in local.findall(line):
                if section not in headings(source):
                    findings.append(f'{source}:{number}: no section '
                                    f'"{section}" in this file')
    return findings


# -------------------------------------------------------------
# Function: check_agent_references, check_identifiers
# Overall description: no file outside the agent folders cites an
#   agent document, and no file holds a value with the forms of
#   the identifiers given in "Identifier forms" in 10_Project.md.
# Inputs: the configuration and the list of files.
# Outputs: a list of findings.
# Code outline: search each text file line by line.
# Usage instructions: called by main().
# -------------------------------------------------------------
def check_agent_references(config, files):
    pattern = re.compile(
        r"Agent_Ins?tructions|Instructions[ _]to[ _]Agents|"
        r"Answers_from_Agents|Agent_Reports|Consolidated_Decisions|"
        r"05_Notas|20[0-9]{6}[a-z]?_[A-Za-z_]+\.md")
    findings = []
    for path in files:
        if (is_agent_file(path, config) or path == "CLAUDE.md"
                or path.startswith(".claude/")
                or path.startswith("999_Repository_Checks/")):
            continue
        for number, line in enumerate(read_lines(path), 1):
            if pattern.search(line):
                # Only the place is reported, never the text of the
                # line, so that a real identifier is not copied to the
                # output of the checks or to the context of a session.
                findings.append(f"{path}:{number}: matches an identifier "
                                "form")
    return findings


def identifier_forms(config):
    lines = project_text(config)
    forms = []
    inside_section = False
    inside_block = False
    for line in lines:
        if line.startswith("#"):
            inside_section = line.strip("# ").strip() == "Identifier forms"
            continue
        if inside_section and line.startswith("```"):
            if inside_block:
                break
            inside_block = True
            continue
        if inside_block and line.strip():
            forms.append(line.strip())
    return forms


def check_identifiers(config, files):
    forms = identifier_forms(config)
    if not forms:
        return []
    pattern = re.compile("|".join(f"(?:{form})" for form in forms))
    project_file = setting(config, "general", "project_file")
    findings = []
    for path in files:
        if path == project_file:
            continue
        for number, line in enumerate(read_lines(path), 1):
            if pattern.search(line):
                # Only the place is reported, never the text of the
                # line, so that a real identifier is not copied to the
                # output of the checks or to the context of a session.
                findings.append(f"{path}:{number}: matches an identifier "
                                "form")
    return findings


# -------------------------------------------------------------
# Function: check_code_headers, check_comment_length,
#   check_function_files
# Overall description: every code file carries the full header,
#   no comment line exceeds the limit, and each function file
#   defines the function it is named after.
# Inputs: the configuration and the list of files.
# Outputs: a list of findings.
# Code outline: read each code or configuration file.
# Usage instructions: called by main().
# -------------------------------------------------------------
def code_files(config, files):
    extensions = tuple(settings(config, "general", "code_extension"))
    return [path for path in files
            if path.endswith(extensions) and not is_agent_file(path, config)]


def repository_name(config):
    for line in project_text(config):
        match = re.match(r"- Name: (\S+)", line)
        if match:
            return match.group(1)
    return None


def check_code_headers(config, files):
    findings = []
    name = repository_name(config)
    sections = settings(config, "code_headers", "section")
    for path in code_files(config, files):
        header = "\n".join(read_lines(path)[:80])
        if not re.search(r"^# (Script|Function): ", header, re.MULTILINE):
            findings.append(f"{path}: no Script: or Function: line")
        if name and f"Part of the {name} repository" not in header:
            findings.append(f"{path}: no 'Part of the {name} repository'")
        for section in sections:
            if not re.search(rf"^# {re.escape(section)}", header,
                             re.MULTILINE):
                findings.append(f"{path}: no section '{section}'")
    return findings


def check_comment_length(config, files):
    limit = int(setting(config, "comment_length", "max_length"))
    extensions = tuple(settings(config, "general", "config_extension"))
    folders = settings(config, "general", "config_folder")
    checked = code_files(config, files) + [
        path for path in files if path.endswith(extensions)
        and any(path.startswith(folder + "/") for folder in folders)]
    findings = []
    for path in checked:
        for number, line in enumerate(read_lines(path), 1):
            if line.lstrip().startswith("#") and len(line) > limit:
                findings.append(f"{path}:{number}: {len(line)} characters")
    return findings


def check_function_files(config, files):
    folders = settings(config, "general", "function_folder")
    findings = []
    for path in files:
        if not path.endswith(".R"):
            continue
        if not any(path.startswith(folder + "/") for folder in folders):
            continue
        name = os.path.splitext(os.path.basename(path))[0]
        text = "\n".join(read_lines(path))
        if not re.search(rf"^{re.escape(name)}\s*<-\s*function",
                         text, re.MULTILINE):
            findings.append(f"{path}: does not define {name}()")
    return findings


# -------------------------------------------------------------
# Function: check_gitkeep, check_backup_files, check_file_size,
#   check_markdown_frontmatter, check_dated_names
# Overall description: the upkeep of the folders and files of the
#   repository.
# Inputs: the configuration and the list of files.
# Outputs: a list of findings.
# Code outline: one test per folder or file.
# Usage instructions: called by main().
# -------------------------------------------------------------
def check_gitkeep(config, files):
    return [f"{folder}: no .gitkeep" for folder in list_folders(config)
            if not os.path.isfile(os.path.join(folder, ".gitkeep"))]


def check_backup_files(config, files):
    patterns = settings(config, "backup_files", "pattern")
    return [f"{path}: should not be committed" for path in files
            if any(fnmatch.fnmatch(os.path.basename(path), pattern)
                   for pattern in patterns)]


def check_file_size(config, files):
    limit = float(setting(config, "file_size", "max_megabytes")) * 1e6
    return [f"{path}: {os.path.getsize(path) / 1e6:.1f} MB"
            for path in files if os.path.getsize(path) > limit]


def check_markdown_frontmatter(config, files):
    findings = []
    for path in files:
        if path.endswith(".md"):
            lines = read_lines(path)
            if lines and lines[0].strip() == "---" and any(
                    "editor_options" in line for line in lines[:10]):
                findings.append(f"{path}: editor frontmatter")
    return findings


def check_dated_names(config, files):
    findings = []
    folders = settings(config, "general", "agent_folder")[1:]
    for path in files:
        parts = path.split("/")
        if len(parts) == 2 and parts[0] in folders and parts[1] != ".gitkeep":
            if not re.fullmatch(r"[0-9]{8}[a-z]?_[^/]+\.md", parts[1]):
                findings.append(f"{path}: not named YYYYMMDD[x]_Name.md")
    return findings


# -------------------------------------------------------------
# Function: check_config_units, check_paths_table
# Overall description: every configuration file fills in its
#   units, and every path of each table of paths marked to be
#   checked exists.
# Inputs: the configuration and the list of files.
# Outputs: a list of findings.
# Code outline: read each configuration file, without comments.
# Usage instructions: called by main().
# -------------------------------------------------------------
def config_rows(path):
    lines = [line.strip() for line in read_lines(path)]
    lines = [line for line in lines if line and not line.startswith("#")]
    return list(csv.reader(lines))


def check_config_units(config, files):
    folders = settings(config, "general", "config_folder")
    findings = []
    for path in files:
        if not (path.endswith(".csv") and
                any(path.startswith(folder + "/") for folder in folders)):
            continue
        rows = config_rows(path)
        if not rows:
            continue
        if rows[0] == ["parameter", "value", "unit"]:
            for row in rows[1:]:
                if len(row) != 3 or not row[2].strip():
                    findings.append(f"{path}: no unit in {','.join(row)}")
        elif (len(rows) < 2 or len(rows[1]) != len(rows[0]) or
              any(not field.strip() for field in rows[1])):
            findings.append(f"{path}: the unit row is missing or not full")
    return findings


def check_paths_table(config, files):
    findings = []
    for table in settings(config, "general", "paths_table"):
        if not os.path.isfile(table):
            findings.append(f"{table}: the table of paths does not exist")
            continue
        for row in config_rows(table)[2:]:
            if len(row) == 3 and row[2].strip() == "1":
                if not os.path.exists(row[1]):
                    findings.append(f"{table}: {row[0]} not found: "
                                    f"{row[1]}")
    return findings


# -------------------------------------------------------------
# Function: main
# Overall description: run the checks and report their results.
# Inputs: the names of the checks to run, as arguments.
# Outputs: the results on standard output, and the exit status.
# Code outline:
#   1. Read the configuration.
#   2. List the files of the repository.
#   3. Run each check.
#   4. Print the results and exit with their verdict.
# Usage instructions: run as a script.
# -------------------------------------------------------------
CHECKS = {
    "claude_imports": check_claude_imports,
    "rule_references": check_rule_references,
    "agent_references": check_agent_references,
    "identifiers": check_identifiers,
    "code_headers": check_code_headers,
    "comment_length": check_comment_length,
    "function_files": check_function_files,
    "gitkeep": check_gitkeep,
    "backup_files": check_backup_files,
    "file_size": check_file_size,
    "markdown_frontmatter": check_markdown_frontmatter,
    "dated_names": check_dated_names,
    "config_units": check_config_units,
    "paths_table": check_paths_table,
}


def main():
    names = sys.argv[1:] or list(CHECKS)
    unknown = [name for name in names if name not in CHECKS]
    if unknown:
        print("Unknown checks: " + ", ".join(unknown))
        print("Known checks: " + ", ".join(CHECKS))
        return 2

    config = read_config(CONFIG_FILE)
    files = list_files(config)
    max_listed = int(setting(config, "general", "max_listed"))

    failed = False
    for name in names:
        findings = CHECKS[name](config, files)
        if not findings:
            print(f"OK    {name}")
            continue
        failed = True
        print(f"FAIL  {name}: {len(findings)} finding(s)")
        for finding in findings[:max_listed]:
            print("      " + finding)
        if len(findings) > max_listed:
            print(f"      ... and {len(findings) - max_listed} more")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())

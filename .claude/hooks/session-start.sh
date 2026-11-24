#!/bin/bash
# -------------------------------------------------------------
# Script: session-start.sh
# Part of the SIM_EP_Building_n_Models repository
# https://github.com/robgaray/SIM_EP_Building_n_Models
# Developed by Roberto Garay Martinez
# -------------------------------------------------------------
# Overall description
# SessionStart hook of Claude Code. It does four things:
# - In every session, it checks that every file CLAUDE.md imports
#   exists. A missing file is not loaded, and Claude Code does not
#   warn about it, so the rules it holds would silently not apply.
# - In every session, it prints every decision kept in
#   04_Consolidated_Decisions/, so that the agent reads them before
#   any change.
# - In every session, it runs the repository checks of
#   999_Repository_Checks/ and shows what they find, so that the
#   agent corrects it.
# - In cloud sessions only (CLAUDE_CODE_REMOTE=true), it installs
#   R, a C/C++/Fortran toolchain and every R package the repository
#   needs. The toolchain stays installed for the R packages that
#   compile code when they are installed or when they run.
#   On a developer's own machine R is expected to be set up already.
# -------------------------------------------------------------
# Package list
# The R packages are read from the library file of each part,
# <part>/02_Config/00_Libraries.txt, which its initiation script
# reads too, so that this hook never keeps a list of its own. When
# no such file exists, R is installed alone, with a warning.
# -------------------------------------------------------------
# Inputs
# - CLAUDE.md, and the files it imports.
# - The files of 04_Consolidated_Decisions/.
# - The files of the repository, for the repository checks.
# - <part>/02_Config/00_Libraries.txt and
#   <part>/02_Config/06_Computing.csv, in cloud sessions.
# - The environment variables CLAUDE_PROJECT_DIR (the root of the
#   repository) and CLAUDE_CODE_REMOTE (true in cloud sessions).
# -------------------------------------------------------------
# Code outline
# 1. Check the files CLAUDE.md imports
# 2. Print the consolidated decisions
# 3. Run the repository checks
# 4. Leave at once outside cloud sessions
# 5. Build the list of R packages and find the CRAN mirror
# 6. Leave at once when R and every package are already there
# 7. Install R, the toolchain and the packages Ubuntu ships
# 8. Install from CRAN whatever Ubuntu does not ship
# 9. Report what is installed and what is still missing
# -------------------------------------------------------------
# Outputs
# - R and the R packages, installed in the container.
# - /tmp/session-start-install.log: the output of apt-get and of
#   the CRAN installation.
# - Standard output: a warning for each file CLAUDE.md imports that
#   does not exist, the content of every file of
#   04_Consolidated_Decisions/, what the repository checks find,
#   and a short report of what is installed and what is missing.
#   Claude Code adds it to the context of the session.
# -------------------------------------------------------------
# Usage instructions
# Registered in .claude/settings.json and run by Claude Code at the
# start of every session. It can be run by hand to test it:
#   CLAUDE_CODE_REMOTE=true bash .claude/hooks/session-start.sh
# -------------------------------------------------------------
set -euo pipefail

REPO_DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
export REPO_DIR

# -------------------------------------------------------------
# 1. Check the files CLAUDE.md imports
# A line of CLAUDE.md that starts with @ imports a file, with its
# path relative to CLAUDE.md. The warning names the missing file,
# so that the agent can tell the user at the start of the session.
# -------------------------------------------------------------
if [ -f "$REPO_DIR/CLAUDE.md" ]; then
  while IFS= read -r IMPORTED; do
    if [ ! -f "$REPO_DIR/$IMPORTED" ]; then
      echo "WARNING: CLAUDE.md imports $IMPORTED, which does not exist. The rules it holds are not loaded in this session."
    fi
  done < <(grep -E '^@' "$REPO_DIR/CLAUDE.md" | sed 's/^@//' | tr -d '\r' || true)
fi

# -------------------------------------------------------------
# 2. Print the consolidated decisions
# The decisions of the user that stay in force bind every change,
# as the rules do, so their whole text is printed. Only the files
# placed directly in the folder are decisions in force.
# -------------------------------------------------------------
DECISIONS_DIR="$REPO_DIR/04_Consolidated_Decisions"
if [ -d "$DECISIONS_DIR" ]; then
  DECISION_COUNT=0
  while IFS= read -r DECISION_FILE; do
    if [ "$DECISION_COUNT" -eq 0 ]; then
      echo "CONSOLIDATED DECISIONS (04_Consolidated_Decisions/). They bind every change, as the rules of 00_Core_Agent_Instructions/ do:"
    fi
    DECISION_COUNT=$((DECISION_COUNT + 1))
    echo "===== ${DECISION_FILE#"$REPO_DIR"/}"
    cat "$DECISION_FILE"
    echo
  done < <(find "$DECISIONS_DIR" -maxdepth 1 -type f -name '*.md' | sort)
  if [ "$DECISION_COUNT" -eq 0 ]; then
    echo "04_Consolidated_Decisions/ holds no decision yet."
  fi
else
  echo "WARNING: 04_Consolidated_Decisions/ does not exist. The decisions in force cannot be read."
fi

# -------------------------------------------------------------
# 3. Run the repository checks
# The checks of 999_Repository_Checks/ cover the rules that can be
# checked mechanically, the .gitkeep files included. Here they only
# warn: the agent corrects what they report in this session. They
# never read the forbidden or the private folders.
# -------------------------------------------------------------
CHECKS_SCRIPT="$REPO_DIR/999_Repository_Checks/check_repository.py"
if ! command -v python3 > /dev/null 2>&1; then
  echo "WARNING: python3 is not available, so the repository checks were not run."
elif [ ! -f "$CHECKS_SCRIPT" ]; then
  echo "WARNING: $CHECKS_SCRIPT not found, so the repository checks were not run."
elif ! CHECKS_REPORT="$(cd "$REPO_DIR" && python3 "$CHECKS_SCRIPT" 2>&1)"; then
  echo "WARNING: the repository checks found problems. Correct them in this session (01_General_Rules.md, \"Before closing a change\"):"
  echo "$CHECKS_REPORT" | grep -v '^OK '
fi

# -------------------------------------------------------------
# 4. Leave at once outside cloud sessions
# -------------------------------------------------------------
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

# -------------------------------------------------------------
# 5. Build the list of R packages and find the CRAN mirror
# Each part keeps its libraries in its library file,
# <part>/02_Config/00_Libraries.txt; lines starting with # and
# blank lines are skipped. The CRAN mirror is the one of the first
# <part>/02_Config/06_Computing.csv, the same that the initiation
# scripts use; without that file, the main CRAN site is used.
# -------------------------------------------------------------
CRAN_REPOSITORY="https://cloud.r-project.org"
COMPUTING_FILE="$(ls "$REPO_DIR"/*/02_Config/06_Computing.csv 2>/dev/null | head -n 1 || true)"
if [ -n "$COMPUTING_FILE" ]; then
  CRAN_LINE="$(grep -E '^cran_repository,' "$COMPUTING_FILE" | tr -d '\r' || true)"
  if [ -n "$CRAN_LINE" ]; then
    CRAN_REPOSITORY="$(echo "$CRAN_LINE" | cut -d, -f2)"
  fi
fi
export CRAN_REPOSITORY
R_PACKAGES=""
for LIBRARY_FILE in "$REPO_DIR"/*/02_Config/00_Libraries.txt; do
  if [ -f "$LIBRARY_FILE" ]; then
    R_PACKAGES="$R_PACKAGES $(grep -v '^[[:space:]]*#' "$LIBRARY_FILE" | tr -d '\r' | xargs)"
  fi
done
if [ -z "$(echo "$R_PACKAGES" | xargs)" ]; then
  echo "WARNING: no library file found. R is installed without the packages of the repository."
fi
R_PACKAGES="$(echo "$R_PACKAGES" | tr ' ' '\n' | sed '/^$/d' | sort -u | xargs)"
export R_PACKAGES
INSTALL_LOG="/tmp/session-start-install.log"
export INSTALL_LOG

# -------------------------------------------------------------
# 6. Leave at once when R and every package are already there
# A resumed session reuses the cached container, so this avoids
# running apt-get update again.
# -------------------------------------------------------------
all_packages_load() {
  command -v Rscript > /dev/null 2>&1 || return 1
  Rscript --vanilla -e '
    pkgs <- strsplit(Sys.getenv("R_PACKAGES"), " ")[[1]]
    ok   <- vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)
    quit(status = if (all(ok)) 0 else 1)
  ' > /dev/null 2>&1
}

if all_packages_load; then
  echo "R environment ready: $(Rscript --vanilla -e 'cat(R.version.string)')"
  echo "R packages: $R_PACKAGES"
  exit 0
fi

# -------------------------------------------------------------
# 7. Install R, the toolchain and the packages Ubuntu ships
# Each R package is installed from its r-cran-* binary when Ubuntu
# ships one, because apt also resolves its dependencies and its
# result is kept in the cached container.
# -------------------------------------------------------------
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq >> "$INSTALL_LOG" 2>&1

APT_PACKAGES="r-base r-base-dev build-essential gfortran"
for PACKAGE in $R_PACKAGES; do
  APT_NAME="r-cran-$(echo "$PACKAGE" | tr '[:upper:]' '[:lower:]')"
  if apt-cache show "$APT_NAME" > /dev/null 2>&1; then
    APT_PACKAGES="$APT_PACKAGES $APT_NAME"
  fi
done

# shellcheck disable=SC2086
apt-get install -y -qq --no-install-recommends $APT_PACKAGES >> "$INSTALL_LOG" 2>&1
rm -rf /var/lib/apt/lists/*

# -------------------------------------------------------------
# 8. Install from CRAN whatever Ubuntu does not ship
# This step does not stop the hook when CRAN cannot be reached:
# everything installed by apt stays usable, and step 9 names what
# is missing.
# -------------------------------------------------------------
Rscript --vanilla -e '
  pkgs    <- strsplit(Sys.getenv("R_PACKAGES"), " ")[[1]]
  missing <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
  if (length(missing) > 0) {
    cat("Installing from CRAN:", paste(missing, collapse = ", "), "\n")
    tryCatch(
      install.packages(missing,
                       repos = Sys.getenv("CRAN_REPOSITORY"),
                       Ncpus = max(1, parallel::detectCores())),
      error = function(e) cat("Could not install from CRAN:", conditionMessage(e), "\n")
    )
  }
' >> "$INSTALL_LOG" 2>&1

# -------------------------------------------------------------
# 9. Report what is installed and what is still missing
# -------------------------------------------------------------
Rscript --vanilla -e '
  pkgs    <- strsplit(Sys.getenv("R_PACKAGES"), " ")[[1]]
  missing <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
  cat("R environment ready:", R.version.string, "\n")
  if (length(missing) == 0) {
    cat("R packages:", paste(pkgs, collapse = " "), "\n")
  } else {
    cat("WARNING: R packages still missing:", paste(missing, collapse = ", "), "\n")
    cat("Installation log:", Sys.getenv("INSTALL_LOG"), "\n")
  }
'
exit 0

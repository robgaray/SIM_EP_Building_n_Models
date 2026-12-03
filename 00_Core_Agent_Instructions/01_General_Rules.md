# General rules

The files of this folder hold the standing rules of the repository. Files `01` to `08` are common to every repository of the author; `10_Project.md` holds the rules of this repository. Every change - code, configuration or documentation - shall comply with all of them, whether or not a request repeats or mentions them. All the content of the repository shall be consistent with them. The decisions of `04_Consolidated_Decisions/` bind every change in the same way (see "Consolidated decisions" in `06_Agent_Conversations.md`).

- `01_General_Rules.md` (this file): conflicts, language, forbidden folders, protected files, interim code and the checks before closing a change.
- `02_Repository_Structure.md`: the folders, their numbering, and what each of them holds.
- `03_Code_Style.md`: the content of code files, their headers, their comments and the coding style.
- `04_Configuration_and_Data.md`: configuration files, time series, variables, units and data validation.
- `05_Documentation.md`: markdown style, the content of the readme files and README accuracy.
- `06_Agent_Conversations.md`: how the user and the agents communicate, how questions to the user are asked, how the decisions in force are kept, how agent documents are named, when agents may work, and which model and effort they give to subagents.
- `07_Paths_Libraries_Functions_and_Scripts.md`: how the code finds its files, loads its libraries and functions, and chains its scripts, with examples.
- `08_Graphs.md`: the library, colours, axes, text, files, functions and content of the graphs.
- `10_Project.md`: the type and object of the project, its repository, its folders, its private data, its variables and units, and any other rule of this repository only.

## Conflicts with a request

Discrepancies between a specific request and these rules, or the decisions of `04_Consolidated_Decisions/`, shall be identified. If a request conflicts with them, follow the request but say so explicitly, so the user can decide whether to update the rules, the decision or the request.

## Language

All content of the repository shall be written in English: code, comments, code headers, configuration files, documentation and reports.

The only exception is the agent conversation folders (`01_Instructions_to_Agents/`, `02_Answers_from_Agents/`, `03_Agent_Reports/` and `04_Consolidated_Decisions/`). There, task instructions, decisions and agent output are written in the language of the conversation with the user.

The conversation with the user is held in Spanish (castellano): chat replies, questions, summaries and the documents of the agent conversation folders. This applies whatever the language of the previous messages, of the code or of the tool output.

## Forbidden folders

The following folders are for human use only. They and their content shall not be scanned, read, listed, used or edited in any way, even when a request in the chat or the CLI says otherwise:

- `05_Notas/`: internal notes of the user.
- Every `old_DO_NOT_READ/` subfolder, at any depth.

Changes made to these folders shall still be incorporated in the repository normally, both by human and by automated means.

The private folders of the project, which hold original data that can identify people, homes or companies, are listed in "Private data" in `10_Project.md`. An agent shall not read, list, copy or edit their content in any way (see "Private data" in `02_Repository_Structure.md`).

`.claude/settings.json` denies the reading and editing tools of Claude Code on these folders. That block does not cover every possible command, so the rules still apply in full to anything it does not block.

## Protected files

The following files are written by hand. They shall not be modified until the user explicitly requests it:

- `README.md`, at the root of the repository.
- Everything inside `99_Readme/`.
- Everything inside `00_Core_Agent_Instructions/`, `10_Project.md` included, and `CLAUDE.md`.
- Everything inside `04_Consolidated_Decisions/`. An agent may propose a decision, but it writes, changes or removes one only once the user has approved its exact text (see "Consolidated decisions" in `06_Agent_Conversations.md`).
- The anonymized data of the input folder, which the user copies there from the output of the anonymization script (see "Private data" in `02_Repository_Structure.md`).

If an agent identifies an inconsistency in one of these files, it shall request permission to change it, in the same pass in which the inconsistency was found.

## Interim code

Single-use code (for example, to change a file format, or to create the very first version of a file) shall be removed just after being used, before the agent session is finalized.

## Before closing a change

Before a change is closed:

1. Update the headers of every code file the change touches, so that they describe its current content (see "Header maintenance and completeness" in `03_Code_Style.md`).
2. Run the repository checks and correct everything they report:

   ```bash
   python3 999_Repository_Checks/check_repository.py
   ```

   They check the rules that can be checked mechanically: the files imported by `CLAUDE.md` and the sections cited between the rules, references to agent documents, the forms of the identifiers of the private data (a match that only looks like an identifier, for example a git commit hash, is left as it is), complete code headers, the length of comments, the names of function files, `.gitkeep` files, backup and session files, file sizes, editor frontmatter in markdown, the names of agent documents, the units of configuration files and the paths of the table of paths. Their settings are in `999_Repository_Checks/check_repository_config.csv`. They never read the forbidden or the private folders.
3. Check `README.md` and the documents it links to for accuracy, and request permission for any correction (see "README accuracy" in `05_Documentation.md`).
4. Remove any interim code.

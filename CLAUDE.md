# Project instructions

The type and object of the project of this repository, its folders and its own rules are in `00_Core_Agent_Instructions/10_Project.md`. The other files of that folder hold the rules common to every repository of the author.

Every change made in this repository - code, configuration or documentation - shall comply with everything inside `00_Core_Agent_Instructions/`, whether or not a request repeats or mentions any of its rules, and with the decisions kept in `04_Consolidated_Decisions/`. Follow them by default; do not wait for them to be cited.

The rules are imported below, so they are loaded at the start of every session:

@00_Core_Agent_Instructions/01_General_Rules.md
@00_Core_Agent_Instructions/02_Repository_Structure.md
@00_Core_Agent_Instructions/03_Code_Style.md
@00_Core_Agent_Instructions/04_Configuration_and_Data.md
@00_Core_Agent_Instructions/05_Documentation.md
@00_Core_Agent_Instructions/06_Agent_Conversations.md
@00_Core_Agent_Instructions/07_Paths_Libraries_Functions_and_Scripts.md
@00_Core_Agent_Instructions/08_Graphs.md
@00_Core_Agent_Instructions/10_Project.md

The points that are easiest to miss, all of them stated in full in the files above:

- Always write to the user in Spanish (castellano). The content of the repository stays in English.
- Never read, list or edit `05_Notas/` or any `old_DO_NOT_READ/` folder.
- Never read, list or edit the private folders listed in "Private data" in `10_Project.md`, and never write an identifier of the original data (person, device, account, address, exact location) in code, configuration, documentation, outputs or commit messages.
- If a request conflicts with the rules, follow the request but say so explicitly.
- Read every file of `04_Consolidated_Decisions/` at the start of each session, and follow its decisions as rules. Never write to it without asking the user first.
- When asking the user to decide, use numbered questions with lettered options, the recommended one first (see "Questions to the user" in `06_Agent_Conversations.md`).
- After carrying out actions derived from an audit or a complex plan, write an updated summary as a new dated file (see "Summaries" in `06_Agent_Conversations.md`).
- Before closing a change, go through "Before closing a change" in `01_General_Rules.md`.
- The folder scheme of `02_Repository_Structure.md` applies only to new repositories and to restructurings that the user asks for.
- Every path comes from `12_Config/05_File_paths.csv`, every library from `12_Config/00_Libraries.txt`, and every function from its own file of `13_Functions/`; `Main.R` runs the scripts of `14_Scripts/` in order (see `07_Paths_Libraries_Functions_and_Scripts.md`).
- When the user brings a new kind of file, identify the type and range of each field and ask the user to validate them before writing the code that reads it (see "New kinds of files" in `04_Configuration_and_Data.md`).
- Graphs use base R and the basic colours, are written as JPEG files by one helper that always closes the device, and read every size, scale and colour from the configuration (see `08_Graphs.md`).
- Readme files describe the analysis as its user sees it, never the internal workings of the code (see "Content of the readme files" in `05_Documentation.md`).
- Hand each part of a long task to a subagent with the model and effort that do it best, as in "Model and effort by task" in `06_Agent_Conversations.md`.
- Run as many subagents in parallel as useful, but never two on the same files at once, and run time measurements alone (see "Parallel work" in `06_Agent_Conversations.md`).

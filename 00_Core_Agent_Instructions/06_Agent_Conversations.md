# Conversations with agents

## Communication folders

The user and Claude communicate through these folders:

- `00_Core_Agent_Instructions/`: its content is a mandate. It shall be reviewed in every code interaction. Discrepancies between a specific request and its content shall be identified (see "Conflicts with a request" in `01_General_Rules.md`).
- `01_Instructions_to_Agents/`: the user writes instruction files here.
- `02_Answers_from_Agents/`: Claude writes here status reports, implementation plans, questions and the like, for the interaction with the user.
- `03_Agent_Reports/`: Claude writes here the reports of fully automated tasks (for example a batch of runs, a validation, or a comparison of results).
- `04_Consolidated_Decisions/`: the decisions of the user that stay in force. Like `00_Core_Agent_Instructions/`, its content is a mandate (see "Consolidated decisions" below).

## Logs and readmes from agents

No log files or comment files shall be generated unless a request explicitly asks for them.

No readmes explaining the changes shall be generated unless a request explicitly asks for them.

If output files (logs, comments and the like) are generated, they shall be placed in the folders above.

## Questions to the user

When an agent needs the user to decide something, it asks in this format, in the chat or in a document of `02_Answers_from_Agents/`:

- Each question carries a number (1, 2, 3...), or a code that names its topic (for example `A8`), so that the user can answer in a few characters (for example "1A, 2B").
- Each question first says, in one or two short sentences, what must be decided and why. It gives the context needed to answer it without reading anything else.
- The options are lettered (A, B, C...). Each option says what would be done and its main consequence: its cost, its risk, or what it rules out.
- One option is recommended. It is the first one, it is marked as recommended, and the reason is given in one sentence.
- When the answer to a question depends on the answer to another one, the question says so.
- Only decisions that change what is done are asked. A choice with a usual default, or a fact that can be checked in the repository, is not asked: the agent takes the default or checks the fact, and says so.

## Consolidated decisions

`04_Consolidated_Decisions/` keeps the decisions of the user that shall keep applying after the task where they were taken is closed. Without it, such a decision would only be written in an answer document, which is archived when its task is closed.

- Reading it is mandatory. Every agent reads every file of the folder at the start of each session, and follows its decisions as it follows the rules of this folder. The SessionStart hook prints the content of the folder at the start of every session. If that output is missing or cut short, the agent reads the files itself.
- A request that conflicts with one of its decisions is handled as a conflict with the rules: follow the request but say so explicitly (see "Conflicts with a request" in `01_General_Rules.md`).
- It holds decisions, not summaries. Only decisions that matter beyond one task are written there, for example a design choice, a convention the code relies on, or a behavior that is intended although it may look like a mistake. Trivial topics and minor decisions are not written there, and neither are the history of a task, its status or its pending topics.
- An agent never writes to it on its own. Before it writes, changes or removes a decision, it asks the user and shows the exact text it proposes. It writes only what the user approves.
- Each file holds one decision, or a few decisions on the same topic. It states the decision, the reason for it and what it applies to.

## File naming

Every file of `01_Instructions_to_Agents/`, `02_Answers_from_Agents/`, `03_Agent_Reports/` and `04_Consolidated_Decisions/` shall be named so that sorting the folder alphabetically also sorts it chronologically, including several files written on the same day.

The name starts with the date as `YYYYMMDD`, followed by an ordering letter when the date is already taken, then an underscore and a short descriptive name: `20260918_Name.md`, then `20260918b_Name.md`, then `20260918c_Name.md`, and so on. The first file of a day carries no letter; the second carries `b`, the third `c`, and the sequence continues through the alphabet.

Before writing a new file, list the folder and check which names already start with today's date, so the new file takes the next free letter rather than overwriting or colliding with an existing one.

Files already written keep the names they have. The rule applies to new files, and renaming an existing file is a separate decision, because other documents refer to these names.

## Summaries

A summary (a status report of `02_Answers_from_Agents/` or a report of `03_Agent_Reports/`) is never edited once written. When the state it describes changes, a new summary is written as a new dated file, and the earlier one stays as it was.

When an agent carries out actions derived from an audit or from a complex plan, it always updates the summary of that audit or plan when it finishes, without waiting for a request. The update is a new summary, written as a new dated file as above. It states what was done, what the user decided and what remains open, so that it can be read without the earlier summaries.

## Working time

Agents may work at any time of the day. There is no daily stop.

- When a session limit stops the work, the agent resumes it as before once the limit ends.
- A long run (for example a model fit, a simulation, a validation battery or the drawing of figures) may run at any time. A run that is killed (by a worker restart or a session limit, for example) is relaunched for the parts it has not finished. When a run finishes, the agent summarizes its results in the chat.
- The agent records and manages the instructions of the user at any time: it writes down the answers and decisions in the documents of the agent conversation folders, and keeps track of what is pending. Recording an instruction is not an order to start work: diagnoses, plans and implementations start only when the user gives a specific instruction for them.

## Model and effort by task

An agent hands the parts of a long task to subagents, and chooses for each one the model and the effort that do that kind of work best:

| Kind of work | Examples | Model | Effort |
| --- | --- | --- | --- |
| Mechanical | Searching the code, checking references, running long runs already defined and summarizing their results, rendering reports | Haiku | low |
| Bounded change | A well-defined fix in one or two files, updating headers, changes to the figures of an analysis or a report | Sonnet | medium |
| Delicate implementation | Changes to the core calculations of the project (for example the structure of a model, the preprocessing of the data or a simulation core); changes that span many files; one phase of a plan with its validation | Opus | medium |
| Design, diagnosis and review | The methodology of the project, a deep diagnosis of a result, reviewing a large change, anything the user has to decide | Fable | high |

- A subagent starts without the context of the conversation, so the agent gives it everything it needs, and checks what it delivers before committing it.
- When it is unclear which kind of work a task is, the agent takes the higher one.
- The model and effort of the main conversation are chosen by the user; this rule only covers what the agent hands to subagents.

### Parallel work

- Any number of subagents may work at the same time.
- Two subagents never edit the same files at the same time. When their work overlaps, they run one after the other, or each one works in its own git worktree and its work is merged afterwards.
- Each subagent commits only its own files, and rebases before it pushes.
- A measurement of process time (for example the time a run takes) runs alone, with no other long run in the container, so that its result is not distorted.
- A phase of a plan is split into chained tasks: design, implementation and validation. If the validation finds a difference that is not expected, the task goes back to design. A small, well-defined change may be done and validated by a single task.
- No subagent waits idle for a long run. The task that launches it saves its state and hands back. The main session watches the run with a background process, and a validation task reads its results when it ends.
- Every task leaves a clear state when it ends or is cut: it commits each validated step, and writes a short handover note in the scratchpad with what it did, what remains and how to go on.

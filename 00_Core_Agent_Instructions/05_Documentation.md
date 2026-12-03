# Documentation

## Line wrapping in markdown

Fixed-width line wrapping (for example wrapping prose at 72 or 80 characters) is relevant for code files (`.R` and the like), where it keeps diffs and terminal viewing readable. It is not relevant for markdown documentation files (`README.md`, everything under `99_Readme/`, the markdown reports of the folders `50_*/` to `59_*/` and similar).

In these files, a line break shall only occur at an actual paragraph break, at a list item boundary, or elsewhere when it genuinely helps readability (for example separating distinct clauses in a long list), never merely because a line reached some column width. Each paragraph, and each list item, shall be written as a single line in the source file, regardless of how long that line is.

Markdown files shall not carry editor-specific YAML frontmatter such as:

```text
---
editor_options:
  markdown:
    wrap: 72
---
```

It is inserted automatically by some editors (for example RStudio's visual markdown editor) when they hard-wrap a file to a fixed column width. It is not part of the document's content, and it shall be removed if it appears.

## Headings in markdown

Headings shall be short and simple: a plain name for the topic, not a sentence and not a description. Do not append an explanatory comment after a colon, a dash or any other separator (for example write `### Data loading`, not `### Data loading: renaming and units`). If the explanation is useful, it belongs in the text that follows the heading, not in the heading itself. This applies to every markdown file of the repository, including the files of this folder.

## Plain language

Documentation prose (`README.md`, everything under `99_Readme/`, and similar reader-facing files) shall be written in plain, simple language:

- Prefer short sentences over long ones with several clauses joined together.
- Prefer simple, everyday words over technical or complicated ones, unless the technical word is the actual name of something in the code (a function, a parameter, a file) or a standard term of the field (for example "time constant"). In that case use that exact name.
- Do not assume the reader has deep knowledge of the analysis, or that they have already read other sections or other documents. Each paragraph or section shall include whatever context is needed to understand it on its own, even if that means repeating something already explained elsewhere.
- When describing a process, explain it in the order it actually happens: what the goal is, what happens first, then what happens next, and so on.

## Content of the readme files

The readme files (`README.md` and everything under `99_Readme/`) explain the analysis to a person who uses it: what it does, which data go in, what comes out, how to configure it, how to run it and how to read its results. They describe behaviour as the user sees it.

They may also hold the context of the work: its motivation, its references, its authorship and its collaborations.

They shall not describe the internal workings of the code: how a function computes something, the order of internal steps, internal data structures or the functions involved in them. That information belongs in the code headers.

## README accuracy

On every non-trivial pass, `README.md` and the documents it links to under `99_Readme/` shall be checked for accuracy against the current code and repository structure, whether or not the request mentions documentation.

Any inaccuracy found (a path that no longer exists, a described behavior that has changed, a stale cross-reference) shall be dealt with as part of the pass, not deferred: the agent proposes the correction to the user in that pass, and applies it once the user approves (see "Protected files" in `01_General_Rules.md`).

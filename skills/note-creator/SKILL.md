---
name: note-creator
description: Turn course material into clear, simple, easy-to-navigate study notes, written as LaTeX or as HTML/CSS/JS, with graphs and images where they help. Use whenever the user asks for help with notes, such as making, writing, summarizing, organizing, restructuring or improving notes, study notes, a cheat sheet, or a summary of slides, a textbook, a PDF, lecture material, or a source/ folder, even if they do not say "note-creator".
---

# Note creator

The user wants notes they can actually learn from. Good notes are simple to
read, complete enough to study from alone, and easy to find things in.

## Folder structure

```
<project>/
├── source/   # the user's material: slides, PDFs, textbook, lecture text
└── notes/    # everything you write
```

- Read from `source/`. Never edit or delete anything in it.
- Write all output to `notes/`. If `source/` or `notes/` is missing, create it
  and ask the user to put their material in `source/` before you start.
- If `source/` is empty or does not cover what the user asked, say so instead
  of filling the gap from memory. Notes that drift from the course material
  can teach the wrong thing for the exam.

## Workflow

1. **Survey the source.** List what is in `source/`, find its structure
   (chapters, sections, numbered lectures), and skim it before writing.
2. **Follow the source chapters.** If the source has chapters or a table of
   contents, use them as your chapters, in the same order and with the same
   names, so the notes map one-to-one onto the course. Only invent a structure
   when the source has none, and then group by topic.
3. **Pick the format.** Prefer LaTeX or HTML/CSS/JS. Ask only if the user has a
   preference you cannot guess; otherwise choose:
   - **HTML/CSS/JS** for easy navigation (sidebar, search, collapsible
     sections), images, and anything interactive. Default for most subjects.
   - **LaTeX** when the user wants a printable PDF or the subject is
     formula-heavy and they prefer it.
   Keep the format consistent within one set of notes.
4. **Write one file per chapter** plus an index (see Navigation), so a long
   course does not become one huge page.
5. **Check the result.** Build the LaTeX or open the HTML, confirm links,
   images and formulas render, and fix what is broken before reporting done.

## Writing the notes

- **As simple as possible.** Short sentences, everyday words. Define each term
  the first time it appears. If a simpler word means the same thing, use it.
  Simple is not shallow: do not cut steps the learner needs.
- **Enough to learn from.** For each topic: what it is, why it matters, how it
  works, and at least one worked example. Someone who missed the lecture should
  be able to follow.
- **Make the structure obvious.** Visually distinguish the kinds of content,
  consistently, so a reader knows at a glance what they are looking at:
  definitions, theorems or rules, examples, key takeaways, warnings or common
  mistakes. A small legend on the index page helps.
- **End each chapter** with a short summary and a few practice questions drawn
  from the source.
- **Stay faithful.** Reorder and simplify, but keep the source's facts,
  formulas and notation. Mark anything you added beyond the source.

## Navigation

The reader should never wonder where they are.

- An `index` (HTML) or table of contents (LaTeX) listing every chapter, linked.
- Each chapter has a title, a short "what you will learn" line, and links to
  the previous and next chapter and back to the index.
- Numbered chapters and sections that match the source numbering.
- HTML: a sticky sidebar or top nav, anchors on headings, a readable width, and
  a layout that works on a phone. LaTeX: hyperlinked contents, headers with the
  chapter name, page numbers.

## Images and graphs

Add a picture whenever it explains faster than words: diagrams for processes
and structures, plots for functions and data.

- **Math and stats notes:** generate graphs with Python (matplotlib) or R
  (ggplot2/base). Save the script next to the figure in `notes/figures/` so the
  user can regenerate or tweak it. Label axes, mark key points, and give every
  figure a one-line caption saying what to notice.
- **Other subjects:** simple diagrams (SVG, TikZ, or Mermaid) and images from
  the source are good. Do not decorate; every image must teach something.
- Prefer vector output (SVG/PDF) for crisp zooming. Add alt text in HTML.
- If a tool is missing (LaTeX, Python, R), say what is needed rather than
  silently dropping the figures.

## Math

HTML: render with KaTeX or MathJax. LaTeX: standard `amsmath`. Explain each
formula in words right after it, and name what each symbol means. Show at
least one numeric example for every important formula.

## Layout of the output

```
notes/
├── index.html            (or main.tex)
├── chapter-01-<name>.html (or chapters/01-<name>.tex)
├── ...
├── figures/              # images plus the scripts that made them
└── style.css / script.js (HTML only, shared by all chapters)
```

Tell the user at the end where to start (which file to open or build) and which
parts, if any, came from outside the source.

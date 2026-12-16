"""
Rewrap comments and docstrings so lines break at clause boundaries instead of wherever the
column limit falls.

Enforces the rule in skills/SHARED-code.md, "Comments and docstrings". That rule was written down long
before this tool existed and still got broken constantly, because judging a clause boundary by eye
on every edit does not happen. This makes it mechanical.

The rule, applied mechanically to each line longer than the width:
  1. Split the line into clauses. A clause ends at `.` `;` `:` `,` or a spaced `-`.
  2. Pack whole clauses onto a line while they fit.
  3. Word-wrap only a clause too long to fit on a line of its own; the clauses after it carry on
     from the wrapped tail.

Lines that fit are kept exactly as written, and lines are never joined: a break the author chose
stays. An abbreviation's period never ends a clause. Indented blocks inside a docstring, such as
usage examples and field tables, are copied through untouched.

The width is the ruff `line-length` from the nearest pyproject.toml, else 99; `--width` overrides.

Python: docstrings and `#` runs. TypeScript and JavaScript: `/* */` and `/** */` blocks,
and `//` runs. JSDoc tag lines such as `@param` are left alone, since they are not prose.

By default only comments overlapping lines that differ from git HEAD are rewrapped, so editing one
function does not reflow comments elsewhere and pollute the diff. A file git does not know about is
rewrapped whole. `--all` overrides this.

    python wrap_comments.py FILE [--width N] [--check] [--all]
"""

import argparse
import os
import re
import subprocess
import sys

ABBREVIATIONS = {
    "e.g.", "i.e.", "etc.", "vs.", "cf.", "approx.", "no.", "fig.", "al.",
    "Mr.", "Mrs.", "Ms.", "Dr.", "St.", "Inc.", "Ltd.", "Co.",
}
BOUNDARY_CHARS = ".;:,"


def ends_clause(word: str) -> bool:
    """True when a word can end a line: it closes on a boundary character and is not an abbreviation."""
    if word in ABBREVIATIONS:
        return False
    if word == "-":
        return True
    stripped = word.rstrip(")]}`\"'")
    return bool(stripped) and stripped[-1] in BOUNDARY_CHARS


def split_clauses(text: str) -> list:
    """
    The paragraph as chunks, each ending at a clause boundary apart from the last.

    A boundary inside a backticked code span does not count, so `update_or_create(lease,
    rental_option)` stays on one line.
    """
    clauses, current = [], []
    in_code = False
    for word in text.split():
        current.append(word)
        if word.count("`") % 2:
            in_code = not in_code
        if not in_code and ends_clause(word):
            clauses.append(" ".join(current))
            current = []
    if current:
        clauses.append(" ".join(current))
    return clauses


def hard_wrap(text: str, indent: str, width: int) -> list:
    """Plain word wrap, for a clause with no boundary inside the limit."""
    lines, line = [], ""
    for word in text.split():
        candidate = f"{line} {word}".strip()
        if line and len(indent) + len(candidate) > width:
            lines.append(indent + line)
            line = word
        else:
            line = candidate
    if line:
        lines.append(indent + line)
    return lines


def wrap_paragraph(text: str, indent: str, width: int) -> list:
    """
    Pack clauses onto lines so each line ends at a boundary whenever one fits.

    A clause longer than a line is word-wrapped, and the clauses after it carry on from the
    wrapped tail instead of each starting a line of their own.
    """
    lines, line = [], ""
    for clause in split_clauses(text):
        candidate = f"{line} {clause}".strip()
        if line and len(indent) + len(candidate) > width:
            lines.append(indent + line)
            line = clause
        else:
            line = candidate
        if len(indent) + len(line) > width:
            *full, line = hard_wrap(line, indent, width)
            lines.extend(full)
            line = line[len(indent):]
    if line:
        lines.append(indent + line)
    return lines


def wrap_long_lines(body: list, indent: str, width: int) -> list:
    """
    Wrap only the lines longer than `width`, keeping every other line exactly as written.

    Lines are never joined: a break the author chose stays. Indented lines are usage examples
    or tables and are copied through whatever their length.
    """
    out: list = []
    for raw in body:
        too_long = len(raw.rstrip()) > width
        is_indented = len(raw) - len(raw.lstrip()) > len(indent)
        if too_long and raw.strip() and not is_indented:
            out.extend(wrap_paragraph(raw.strip(), indent, width))
        else:
            out.append(raw)
    return out


def rewrap_python(source: list, width: int) -> list:
    out: list = []
    index = 0

    while index < len(source):
        raw = source[index]
        stripped = raw.strip()
        indent = raw[: len(raw) - len(raw.lstrip())]

        opens_docstring = stripped.startswith('"""') and not (
            len(stripped) > 3 and stripped.endswith('"""')
        )
        if opens_docstring:
            out.append(raw)
            index += 1
            body = []
            while index < len(source) and not source[index].rstrip().endswith('"""'):
                body.append(source[index])
                index += 1
            # A closing """ can sit at the end of a text line, not only on one of its own.
            closing = source[index] if index < len(source) else ""
            closing_text = closing.rstrip()[:-3].strip()
            if closing_text:
                body.append(closing[: len(closing) - len(closing.lstrip())] + closing_text)
            out.extend(wrap_long_lines(body, indent, width))
            if closing_text:
                out[-1] += '"""'
            elif index < len(source):
                out.append(closing)
            index += 1
            continue

        is_comment = stripped.startswith("#") and not stripped.startswith("# --")
        if is_comment and len(raw.rstrip()) > width:
            out.extend(wrap_paragraph(stripped.lstrip("#").strip(), indent + "# ", width))
            index += 1
            continue

        out.append(raw)
        index += 1

    return out


JSDOC_TAG = "@"


def rewrap_block_comment(body: list, star_indent: str, width: int) -> list:
    """
    Wrap the over-long prose lines in a `/* */` block, keeping the leading ` * ` on each line.

    A line opening with a JSDoc tag is copied through, since `@param x the id` is a record
    rather than a sentence.
    """
    out: list = []
    prefix = star_indent + "* "

    for raw in body:
        text = raw.strip()
        if text.startswith("*"):
            text = text[1:].strip()
        if len(raw.rstrip()) > width and text and not text.startswith(JSDOC_TAG):
            out.extend(wrap_paragraph(text, prefix, width))
        else:
            out.append(raw)
    return out


def rewrap_typescript(source: list, width: int) -> list:
    out: list = []
    index = 0
    in_template = False

    while index < len(source):
        raw = source[index]
        stripped = raw.strip()
        indent = raw[: len(raw) - len(raw.lstrip())]

        # A line inside a template literal only looks like a comment, so leave it alone.
        if in_template or (stripped.count("`") % 2 and not stripped.startswith(("//", "*", "/*"))):
            in_template = in_template != bool(stripped.count("`") % 2)
            out.append(raw)
            index += 1
            continue

        opens_block = stripped.startswith("/*") and not stripped.endswith("*/")
        if opens_block:
            out.append(raw)
            index += 1
            body = []
            while index < len(source) and not source[index].strip().startswith("*/"):
                body.append(source[index])
                index += 1
            out.extend(rewrap_block_comment(body, indent + " ", width))
            if index < len(source):
                out.append(source[index])
            index += 1
            continue

        if stripped.startswith("//") and not stripped.startswith("///") and len(raw.rstrip()) > width:
            out.extend(wrap_paragraph(stripped.lstrip("/").strip(), indent + "// ", width))
            index += 1
            continue

        out.append(raw)
        index += 1

    return out


def changed_line_numbers(path: str):
    """
    Lines that differ from git HEAD, 1-based. None means "treat every line as changed",
    which covers a new file and anything outside a git checkout.
    """
    # git runs from the file's own directory, so it must be given the absolute path:
    # a caller's relative path would not resolve from there.
    absolute = os.path.abspath(path)
    directory = os.path.dirname(absolute) or "."
    try:
        diff = subprocess.run(
            ["git", "diff", "-U0", "--no-color", "--", absolute],
            capture_output=True, text=True, timeout=10, cwd=directory,
        )
        tracked = subprocess.run(
            ["git", "ls-files", "--error-unmatch", "--", absolute],
            capture_output=True, text=True, timeout=10, cwd=directory,
        )
    except (OSError, subprocess.SubprocessError):
        return None
    if tracked.returncode != 0 or diff.returncode != 0:
        return None

    changed = set()
    for start, count in re.findall(r"^@@ -\S+ \+(\d+)(?:,(\d+))? @@", diff.stdout, re.M):
        first = int(start)
        for offset in range(int(count) if count else 1):
            changed.add(first + offset)
    return changed


PREDICATE_LINE = re.compile(
    r"^\s*(?:export\s+)?(?:async\s+)?(?:def|const|let|var|function)\s+"
    r"((?:is|has|can|should|needs|allows|requires)[A-Z_]\w*)"
)


def comment_runs(source: list) -> list:
    """Each run of whole-line comments as (first index, last index, text lines), 0-based."""
    runs, start = [], None
    for index, raw in enumerate(source):
        stripped = raw.strip()
        if stripped.startswith(("#", "//", "*", "/*")):
            start = index if start is None else start
        elif start is not None:
            runs.append((start, index - 1, source[start:index]))
            start = None
    if start is not None:
        runs.append((start, len(source) - 1, source[start:]))
    return runs


def returns_one_expression(source: list, start: int) -> bool:
    """True when the definition at `start` is a single expression rather than a body of steps."""
    body = []
    for raw in source[start : start + 6]:
        body.append(raw)
        if raw.rstrip().endswith((";", ":")) and not raw.rstrip().endswith("=>"):
            break
    text = " ".join(line.strip() for line in body)
    return "{" not in text and "return" not in text.split("=>")[-1]


def find_redundant_comments(source: list, changed) -> list:
    """
    Comments the house rule says to delete, as (1-based line, reason).

    Only one shape is mechanical enough to flag without guessing:
    a header of two or more lines above a named predicate whose body is a single expression.
    A predicate that needs a real domain note gets one line ("warning_closed counts as a won
    dispute");
    once it runs to a paragraph it is the name again, the design argued for, or both.
    Every other redundant-comment shape is a judgement call and stays with the reviewer.
    """
    findings = []
    for first, last, _ in comment_runs(source):
        if last == first:
            continue
        if changed is not None and not any(
            line in changed for line in range(first + 1, last + 2)
        ):
            continue
        following_index = last + 1
        if following_index >= len(source):
            continue
        predicate = PREDICATE_LINE.match(source[following_index])
        if predicate and returns_one_expression(source, following_index):
            findings.append(
                (
                    first + 1,
                    f"header above the predicate `{predicate.group(1)}` - the name documents it, delete the comment",
                )
            )
    return findings


def rewrap_source(path: str, source: list, width: int, only_changed: bool) -> list:
    rewrap = rewrap_python if path.endswith(".py") else rewrap_typescript
    if not only_changed:
        return rewrap(source, width)

    changed = changed_line_numbers(path)
    if changed is None:
        return rewrap(source, width)
    if not changed:
        return source
    return rewrap_changed_blocks(rewrap, source, width, changed)


def rewrap_changed_blocks(rewrap, source: list, width: int, changed: set) -> list:
    """
    Rewrap one changed region at a time, so untouched comments keep the shape they already have.

    A region is a run of changed lines padded by a line either side, since a comment block often
    sits just above the code that moved. Regions are spliced bottom up, because rewrapping alters
    the line count and would shift the ones below it.
    """
    out = list(source)
    for start, end in reversed(changed_regions(changed, len(source))):
        out[start - 1 : end] = rewrap(out[start - 1 : end], width)
    return out


def changed_regions(changed: set, total: int) -> list:
    """Contiguous runs of changed lines, each padded by one line, as 1-based inclusive pairs."""
    regions = []
    for line in sorted(changed):
        padded = (max(1, line - 1), min(total, line + 1))
        if regions and padded[0] <= regions[-1][1] + 1:
            regions[-1] = (regions[-1][0], max(regions[-1][1], padded[1]))
        else:
            regions.append(padded)
    return regions


def configured_width(path: str) -> int:
    """The ruff `line-length` from the nearest pyproject.toml above `path`, else 99."""
    directory = os.path.dirname(os.path.abspath(path))
    while True:
        pyproject = os.path.join(directory, "pyproject.toml")
        if os.path.isfile(pyproject):
            found = re.search(r"^line-length\s*=\s*(\d+)", open(pyproject).read(), re.M)
            if found:
                return int(found.group(1))
        parent = os.path.dirname(directory)
        if parent == directory:
            return 99
        directory = parent


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("path")
    parser.add_argument(
        "--width",
        type=int,
        default=None,
        help="Line width. Defaults to the ruff line-length in the nearest pyproject.toml, else 99.",
    )
    parser.add_argument("--check", action="store_true")
    parser.add_argument(
        "--all",
        action="store_true",
        help="Rewrap the whole file instead of only comments near changed lines.",
    )
    parser.add_argument(
        "--redundant",
        action="store_true",
        help="Report comments the house rule says to delete instead of rewrapping.",
    )
    args = parser.parse_args()
    if args.width is None:
        args.width = configured_width(args.path)

    original = open(args.path).read()
    source = original.split("\n")

    if args.redundant:
        changed = None if args.all else changed_line_numbers(args.path)
        findings = find_redundant_comments(source, changed)
        for line, reason in findings:
            print(f"{args.path}:{line}: {reason}")
        sys.exit(1 if findings and args.check else 0)

    result = "\n".join(
        rewrap_source(args.path, source, args.width, only_changed=not args.all)
    )

    if result == original:
        print(f"{args.path}: unchanged")
        return
    if args.check:
        print(f"{args.path}: comments need rewrapping")
        sys.exit(1)
    open(args.path, "w").write(result)
    print(f"{args.path}: rewrapped")


if __name__ == "__main__":
    main()

# Markdown conventions

## Tables

Write tables that pass markdownlint. Put a space on both sides of every
pipe, **including in the delimiter row**, and use leading and trailing
pipes:

```markdown
| Name | Purpose |
| --- | --- |
| `a` | Example row |
```

Do not write the delimiter row as `|---|---|`. Next to spaced content rows,
that mixes styles and fails `MD060/table-column-style`.

- Give every row the same number of cells, and escape a literal pipe in a
  cell as `\|`.
- Leave a blank line before and after each table.
- When editing a file whose tables are already column-aligned, keep them
  aligned.
- A repo's own Markdown lint config or documented style takes precedence.

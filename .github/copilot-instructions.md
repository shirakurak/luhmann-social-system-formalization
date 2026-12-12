# Repository instructions

## Bilingual documentation

- `docs/ja/` and `docs/en/` must have matching directory and file structures.
- Whenever a document under either language directory is added, edited, moved,
  or deleted, make the corresponding change to the file at the same relative
  path under the other language directory.
- Keep both versions equivalent in meaning and detail. Write natural Japanese
  and English rather than translating word for word. Preserve code, identifiers,
  formulas, and technical values consistently.
- Check links and file paths in both versions after editing.
- If a user explicitly requests a change in only one language, follow that
  request and report that the versions are intentionally out of sync.
- Language-specific typography changes that do not alter meaning, such as
  Japanese spacing conventions, may be applied only to the relevant language
  version; do not make artificial changes to its counterpart.

## Japanese typography

- In all Japanese text generated for this repository, insert exactly one
  half-width space between adjacent Japanese text and Latin-script words,
  acronyms, or identifiers. For example: `API` の, `TLA+` モデル,
  `history` を, and モデルの `boundary`.
- Apply the spacing around inline-code tokens, but do not change code, URLs,
  file paths, or identifiers themselves.

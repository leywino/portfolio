# Experience data

Edit `experience.json` to update the Experience timeline. Entries are rendered
top to bottom in the order they appear in the file.

## Schema

The file is a JSON array. Each entry is an object with these keys:

| Key            | Type             | Required | Notes                                              |
| -------------- | ---------------- | -------- | -------------------------------------------------- |
| `role`         | `string`         | yes      | Role, title or focus of the entry.                 |
| `organization` | `string`         | yes      | Organization, context or setting of the role.      |
| `period`       | `string`         | yes      | Timeframe or status, e.g. `"Ongoing"`.             |
| `summary`      | `string`         | yes      | One or two sentences describing the work.          |
| `highlights`   | `array<string>`  | no       | Scannable bullet points. Non-string items skipped. |
| `tags`         | `array<string>`  | no       | Tech or focus pills. Non-string items skipped.     |

Missing or non-string `role`, `organization`, `period` and `summary` values fall
back to an empty string, and `highlights` / `tags` fall back to an empty list.
`toJson()` on `ExperienceEntry` round-trips the same shape.

## Editing notes

- Keep the file valid JSON: no trailing commas, double quotes only.
- Use `·` to separate an organization from its location, matching the UI
  style (e.g. `"Resolute India · Aluva, Kerala"`).
- The asset is registered in `pubspec.yaml` and loaded by
  `ExperienceRepository`; no Dart changes are needed for copy edits.
- A malformed or missing file logs the error in debug builds and the page
  shows its error state with a retry action instead of crashing. An empty
  array shows the empty state.

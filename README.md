# gh-repo-topics

Bulk-apply [GitHub repository topics](https://docs.github.com/articles/classifying-your-repository-with-topics) from a single mapping file — to make a whole account's repos discoverable in one pass.

Topics are **added**, never replaced, and GitHub ignores duplicates, so the script is idempotent and safe to re-run whenever you add new repos.

## Usage

### Locally (uses your `gh` login)

```bash
# Preview (default):
./scripts/apply-topics.sh true

# Apply:
./scripts/apply-topics.sh false
```

Override the owner or mapping file via env/args:

```bash
OWNER=youruser ./scripts/apply-topics.sh false path/to/topics.tsv
```

### Via GitHub Actions

The `Apply repo topics` workflow runs on demand (`workflow_dispatch`) with a `dry_run` toggle. Because it edits *other* repos, it needs a token beyond the default `GITHUB_TOKEN`:

1. Create a PAT — classic with the `repo` scope, or fine-grained with **Administration → Read and write** on the target repos.
2. Add it as a repository secret named `TOPICS_PAT`.
3. Actions → **Apply repo topics** → Run workflow (leave `dry_run` on first to preview).

## The mapping

`topics.tsv` — one repo per line, tab-separating the repo name from a comma-separated topic list:

```
my-repo	typescript,cli,ai-agents
```

Lines starting with `#` are comments. Topic names are lowercased automatically.

## License

[MIT](LICENSE)

<a href="https://arcanist.sh/bhc/">
  <img src=".github/assets/banner.png" alt="setup-bhc, a GitHub Action: bhc in CI, in one step.">
</a>

Install [bhc](https://arcanist.sh/bhc/), the Basel Haskell Compiler, in a GitHub Actions workflow,
with the runtime libraries it links programs against.

```yaml
- uses: arcanist-sh/setup-bhc@v1
- run: bhc Main.hs -o app && ./app
```

## Inputs

| Input | Default | Meaning |
|---|---|---|
| `version` | `latest` | bhc version, such as `0.2.31` |
| `github-token` | `github.token` | Token for resolving `latest` |

Outputs: `version` (the bhc installed) and `path` (the directory with `bhc`, `bhci`, `bhi` and
`lib/`).

bhc releases are built for Linux x64 and macOS ARM64 (`ubuntu-latest`, `macos-latest`). The
archive is checked against the release's `SHA256SUMS.txt` before it is unpacked. Linking uses the
runner's C toolchain, which GitHub's images include.

## With hx

[setup-hx](https://github.com/arcanist-sh/setup-hx) installs the build tool; together they build a
project with bhc:

```yaml
- uses: arcanist-sh/setup-hx@v1
- uses: arcanist-sh/setup-bhc@v1
- run: hx lock
- run: hx build --backend bhc --native
```

## License

MIT

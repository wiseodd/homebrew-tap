# wiseodd/tap

Homebrew formulae for [mogs](https://github.com/wiseodd/mogs) and [sortes](https://github.com/wiseodd/sortes).

```bash
brew install wiseodd/tap/mogs
brew install wiseodd/tap/sortes
```

Or tap once, then use the short names:

```bash
brew tap wiseodd/tap
brew install mogs sortes
```

`brew upgrade` picks up new releases like any other formula.

| Formula  | What it is                                                         | Pulls in           |
| -------- | ------------------------------------------------------------------ | ------------------ |
| `mogs`   | Gradescope-compatible autograder for marimo                        | Python 3.13, `uv`  |
| `sortes` | Question banks in Typst, sampled into exams with balanced versions | Typst              |

> [!NOTE]
> Without a bottle for your platform, Homebrew builds from source.
> That needs Rust, which Homebrew installs for the build.
> mogs embeds Typst, so its build takes several minutes.

Bugs in the tools themselves go to their own repositories.
Problems with the formulae go [here](https://github.com/wiseodd/homebrew-tap/issues).

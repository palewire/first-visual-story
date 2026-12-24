# Contributing

Clone the repository, move into the directory, and install the dependencies.

```sh
make bootstrap
```

The command works in the main checkout or in a linked worktree.

Install pre-commit to run quick automatic checks against your work.

```sh
uv run pre-commit install
```

Run the fast checks, then the full local suite before opening a pull request.

```sh
make check
make verify
```

## The tutorial

The tutorial is written in Markdown in the `tutorial` folder and built with
[Sphinx](https://www.sphinx-doc.org/). Run `make docs` to preview it at
localhost:8000. Pushing to `main` publishes it, so changes are reviewed first.

## The demonstration site

The `demo` folder holds the site students build. Run `make demo-build` to
build it. Pushing to `main` deploys it to GitHub Pages.

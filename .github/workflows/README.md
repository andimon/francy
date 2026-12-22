# How CI and the site work

Francy has one workflow, [ci.yml](ci.yml), and a GitHub Pages site that GitHub publishes by itself. Neither needs any secret: the workflow only reads the repository.

## When it runs

| Event | What runs |
| --- | --- |
| Push to `master` | `ci.yml` (both jobs), then GitHub's Pages deployment |
| Push of a `v*` tag, such as `v0.1.2` | `ci.yml` (both jobs) |
| Pull request | `ci.yml` (both jobs) |

Only `master` is published. A pull request is checked but publishes nothing; its changes reach the site when it is merged into `master`.

## The jobs in ci.yml

### test

Checks the library the way `mix precommit` does locally:

1. Installs the Erlang and Elixir in `.tool-versions`: the oldest versions Francy supports, so it keeps working on them.
2. Restores `deps/` and `_build/` from the cache. The cache key is the hash of `.tool-versions` and `mix.lock`, so it starts again whenever a version changes.
3. `mix deps.get`, then fails on any of: a compiler warning (`mix compile --warnings-as-errors`), unformatted code (`mix format --check-formatted`), a Credo issue (`mix credo --strict`) or a failing test (`mix test`).

### site

Checks that the published page matches the code:

1. Installs the same Erlang and Elixir, and fetches the dependencies.
2. Rebuilds the page with `mix run site/build.exs`. It renders every example with the real components and builds the styles with Tailwind, into `docs/index.html` and `docs/site.css`.
3. `git diff --exit-code docs/` fails the job when the rebuilt page differs from the committed one: a component or example changed without rebuilding the site.

To fix it, run `mix run site/build.exs` and commit `docs/`.

## Publishing the site

The site is at https://andimon.github.io/francy/. It is not published by `ci.yml`: GitHub Pages is set to **Deploy from a branch**, `master`, folder `/docs` (repository Settings → Pages). On every push to `master`, GitHub's own "pages build and deployment" run copies `docs/` to the site. It appears in the Actions tab but has no file here.

The page around the examples is styled by [wikidoc](https://github.com/andimon/wikidoc), linked by its address: change it there, and the site follows without a rebuild. Only the examples' styles are here, in `site/site.css`.

`docs/.nojekyll` tells Pages to serve the files as they are, without Jekyll.

So publishing a change is:

```sh
mix run site/build.exs   # rebuild docs/
git add docs/ && git commit
git push                 # CI checks it; Pages publishes it
```

## Releases

A release is a tag such as `v0.1.2` on a `master` commit whose CI passed. Apps fetch Francy by that tag, so never move or delete a pushed tag: make a new one instead.

## Security

- `permissions: contents: read`: the workflow cannot push, tag or change settings.
- Every action is pinned to a full commit SHA, with its version in a comment, so an action's tag cannot be moved under it. To upgrade one, take the SHA of its new release and update the comment.

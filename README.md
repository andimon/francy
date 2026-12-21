# Francy

Shared Phoenix LiveView UI for my personal projects: components, a page frame, light and dark themes, and a Penpot design kit.

**Guide and live examples: https://andimon.github.io/francy/**

## Features

- Phoenix's core components (button, input, flash, header, table, list, icon), kept in one place.
- A page frame, `shell/1`, with a navbar, theme toggle and flash messages.
- A thumbnail, a breadcrumb, a list of rows with an empty message, a checkbox group, and a photo picker for LiveView uploads.
- daisyUI light and dark themes and Heroicons, with their versions set once.
- A Penpot design kit drawn from the same parts ([design/](design/README.md)).

## Getting started

Add Francy to `mix.exs`:

```elixir
{:francy, git: "https://github.com/andimon/francy.git", tag: "v0.1.2"}
```

Then `use Francy` in `html_helpers/0` and import `francy.css` in `app.css`. The [installation guide](https://andimon.github.io/francy/#installation) has every step.

## Documentation

- [Guide and live examples](https://andimon.github.io/francy/): installation, configuration, every component.
- [Design kit](design/README.md): the Penpot file and how to rebuild it.
- [CI and publishing](.github/workflows/README.md): what the checks do and how the site is published.

## Development

```sh
mix deps.get
mix precommit             # warnings as errors, format, credo --strict, tests
mix run site/build.exs    # rebuild the guide in docs/
```

Pushing to `master` runs CI and publishes the guide ([how](.github/workflows/README.md)). Release changes with a new tag: `v0.1.x` for fixes, `v0.x.0` when apps have to change too.

## License

MIT, see [LICENSE](LICENSE).

# Project instructions

Francy is the UI library of the Pi apps (whereabouts, tend, pi_todo, meal_prep, spotify_ex). Every change reaches all of them.

## Rules

- **Only what more than one app needs, or clearly will.** Something only one app shows stays in that app. Nothing here knows about an app: no app names, routes, schemas or data. What differs between apps is an attribute or a slot, never a branch on the app.
- **Idiomatic Phoenix.** Function components with declared `attr`s and `slot`s and a `@doc`. No processes, endpoint, routes or config.
- **Compatible with the Pi.** Keep the code working on the Elixir and OTP in `.tool-versions` (the Pi's, from `raspberry-pi-setup`).
- **Tailwind sees only whole class names.** Write `hero-*` and other classes out in full, never build them with interpolation.
- **Never weaken a protection the apps rely on**: the theme script takes the request's CSP nonce, and nothing here adds inline scripts or styles without one.
- **Keep the design in step.** `design/francy.mjs` draws every component: when a component's look changes, change its drawing and rebuild (`cd design && npm run build`).
- **Versions.** Breaking changes (a removed or renamed component or attribute) need a new minor tag (`v0.2.0`) and the apps updated with it. Say so when proposing one.
- `mix precommit` must pass. Every test follows Arrange / Act / Assert, with `# Arrange`, `# Act` and `# Assert` comments.

## Tell the user about outdated versions

Tell the user whenever something Francy pins is outdated: `phoenix_live_view` and the other Hex packages (`mix hex.outdated`), Heroicons and daisyUI (the `tag:` in `mix.exs`, against their latest GitHub releases), `@penpot/library` (`design/package.json`), the CI actions. Name what is outdated, the current and latest version, and whether upgrading is a major change. Do not upgrade unless asked.

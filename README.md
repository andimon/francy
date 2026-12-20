# Francy

**Documentation and live examples: https://andimon.github.io/francy/**

The shared Phoenix UI of the Pi apps (whereabouts, tend, pi_todo, meal_prep, spotify_ex): one copy of the components, the page frame, the theme and the Penpot design, instead of one in every app.

A library, not an app: no endpoint, routes or data. Each app passes in what is its own (its name, icon and links) and keeps its own pages.

| Piece | Where | What |
| --- | --- | --- |
| Core components | `Francy.CoreComponents` | Phoenix's generated set: button, input, flash, header, table, list, icon, `show`/`hide` |
| Components | `Francy.Components` | `thumb/1`, `breadcrumb/1`, `photo_picker/1` and `upload_error/2` for LiveView uploads |
| Page frame | `Francy.Layouts` | `shell/1` (navbar, main column, flash), `flash_group/1`, `theme_toggle/1`, `theme_script/1` |
| Styles | `assets/css/francy.css` | daisyUI, the light and dark themes, LiveView variants; `assets/vendor/heroicons.js` makes the `hero-*` classes |
| Design | `design/` | `francy.penpot` and the kit (`francy.mjs`) each app's Penpot design is drawn with; see `design/README.md` |

Heroicons and daisyUI are dependencies of Francy, so their versions are set here once.

## Using it in an app

```elixir
# mix.exs (remove the app's own :heroicons and :daisyui)
{:francy, git: "https://github.com/andimon/francy.git", tag: "v0.1.1"}

# lib/my_app_web.ex, in html_helpers/0 (instead of importing CoreComponents)
use Francy
```

```css
/* assets/css/app.css, instead of the daisyUI and heroicons plugins and themes */
@import "tailwindcss" source(none);
@import "../../deps/francy/assets/css/francy.css";
@source "../../lib/my_app_web";
```

```heex
<%!-- root.html.heex, in <head> --%>
<.theme_script nonce={@csp_nonce} />
```

```elixir
# lib/my_app_web/components/layouts.ex
def app(assigns) do
  ~H"""
  <.shell flash={@flash} name="My app" icon="hero-sparkles" width="max-w-2xl">
    <:nav navigate={~p"/"}>Home</:nav>
    {render_slot(@inner_block)}
  </.shell>
  """
end
```

Then delete the app's `core_components.ex`, its `flash_group/1` and `theme_toggle/1`, and `assets/vendor/heroicons.js`.

## Changing it

```sh
mix deps.get
mix precommit      # warnings as errors, format, credo --strict, tests
```

The documentation site (`docs/`, served by GitHub Pages) is generated from the components: after changing one, rebuild it with `mix run site/build.exs` and commit `docs/`. CI fails when it is out of date.

A change here changes every app. Release it with a new tag (`v0.1.1` for fixes, `v0.2.0` when an app has to change too) and move each app to it in its own commit.

Working on Francy and an app together: point the app at the checkout with `{:francy, path: "../francy"}` and link it for Tailwind (`ln -s ../../francy deps/francy`); go back to the tag before committing the app.

## License

MIT, see [LICENSE](LICENSE).

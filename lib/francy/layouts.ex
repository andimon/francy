defmodule Francy.Layouts do
  @moduledoc """
  The frame around every page: the navbar with the app's name and links, the
  theme toggle, the main column and the flash messages.

  An app keeps its own `Layouts.app/1` and passes in only what is its own:

      def app(assigns) do
        ~H\"\"\"
        <.shell flash={@flash} name="Whereabouts" icon="hero-map-pin">
          <:nav navigate={~p"/"}>Items</:nav>
          <:nav navigate={~p"/locations"}>Locations</:nav>
          {render_slot(@inner_block)}
        </.shell>
        \"\"\"
      end

  and puts `theme_script/1` in the `<head>` of its root layout.
  """
  use Phoenix.Component

  import Francy.CoreComponents, only: [flash: 1, icon: 1, show: 1, hide: 1]

  alias Phoenix.LiveView.JS

  @doc """
  The page frame: navbar, main column and flash messages.

  On phones the theme toggle is left out when there are nav links, so the
  links keep their room; the theme then follows the system setting.
  """
  attr(:flash, :map, required: true, doc: "the map of flash messages")
  attr(:name, :string, required: true, doc: "the app's name, shown at the left of the navbar")

  attr(:icon, :string,
    default: nil,
    doc: "a Heroicon shown before the name, such as `hero-map-pin`"
  )

  attr(:home, :string, default: "/", doc: "where the name links to")

  attr(:width, :string,
    default: "max-w-3xl",
    doc: "the main column's Tailwind max-width class"
  )

  attr(:class, :any, default: nil, doc: "extra classes for the navbar, such as `print:hidden`")

  slot :nav, doc: "a link in the navbar" do
    attr(:navigate, :string, required: true)
  end

  slot(:inner_block, required: true)

  def shell(assigns) do
    ~H"""
    <header class={["navbar gap-2 px-4 sm:px-6 lg:px-8 border-b border-base-300", @class]}>
      <div class="flex-1">
        <.link navigate={@home} class="flex items-center gap-2 text-lg font-semibold">
          <.icon :if={@icon} name={@icon} class="size-6 text-primary" />
          <span class={@icon && @nav != [] && "hidden min-[360px]:inline"}>{@name}</span>
        </.link>
      </div>
      <nav :if={@nav != []} class="flex-none">
        <ul class="menu menu-horizontal gap-1 px-1">
          <li :for={item <- @nav}><.link navigate={item.navigate}>{render_slot(item)}</.link></li>
        </ul>
      </nav>
      <div class={["flex-none", @nav != [] && "hidden sm:block"]}><.theme_toggle /></div>
    </header>

    <main class="px-4 py-8 sm:px-6 lg:px-8">
      <div class={["mx-auto space-y-6", @width]}>
        {render_slot(@inner_block)}
      </div>
    </main>

    <.flash_group flash={@flash} />
    """
  end

  @doc """
  The flash messages, plus the notices shown while the connection is lost.
  """
  attr(:flash, :map, required: true, doc: "the map of flash messages")
  attr(:id, :string, default: "flash-group", doc: "the optional id of flash container")

  def flash_group(assigns) do
    ~H"""
    <div id={@id} aria-live="polite">
      <.flash kind={:info} flash={@flash} />
      <.flash kind={:error} flash={@flash} />

      <.flash
        id="client-error"
        kind={:error}
        title="We can't find the internet"
        phx-disconnected={
          show(".phx-client-error #client-error")
          |> JS.remove_attribute("hidden", to: ".phx-client-error #client-error")
        }
        phx-connected={hide("#client-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        Attempting to reconnect
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>

      <.flash
        id="server-error"
        kind={:error}
        title="Something went wrong!"
        phx-disconnected={
          show(".phx-server-error #server-error")
          |> JS.remove_attribute("hidden", to: ".phx-server-error #server-error")
        }
        phx-connected={hide("#server-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        Attempting to reconnect
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>
    </div>
    """
  end

  @doc """
  Switches between the system, light and dark themes of `francy.css`.
  Works with `theme_script/1`, which applies the choice.
  """
  def theme_toggle(assigns) do
    ~H"""
    <div class="card relative flex flex-row items-center border-2 border-base-300 bg-base-300 rounded-full">
      <div class="absolute w-1/3 h-full rounded-full border-1 border-base-200 bg-base-100 brightness-200 left-0 [[data-theme=light]_&]:left-1/3 [[data-theme=dark]_&]:left-2/3 [[data-theme-source=system]_&]:!left-0 transition-[left]" />

      <button
        :for={
          {theme, icon} <- [
            system: "hero-computer-desktop-micro",
            light: "hero-sun-micro",
            dark: "hero-moon-micro"
          ]
        }
        type="button"
        class="flex p-2 cursor-pointer w-1/3"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme={theme}
        aria-label={"#{theme |> Atom.to_string() |> String.capitalize()} theme"}
      >
        <.icon name={icon} class="size-4 opacity-75 hover:opacity-100" />
      </button>
    </div>
    """
  end

  @doc """
  Applies the saved theme before the page is drawn, so it never flashes in
  the wrong colours. Goes in the `<head>` of the root layout. Pass the
  Content-Security-Policy nonce of the request.
  """
  attr(:nonce, :string, required: true)

  def theme_script(assigns) do
    ~H"""
    <script nonce={@nonce}>
      (() => {
        const systemTheme = () => matchMedia("(prefers-color-scheme: dark)").matches ? "dark" : "light";

        const setTheme = (theme) => {
          if (theme === "system") {
            localStorage.removeItem("phx:theme");
            document.documentElement.setAttribute("data-theme", systemTheme());
            document.documentElement.setAttribute("data-theme-source", "system");
          } else {
            localStorage.setItem("phx:theme", theme);
            document.documentElement.setAttribute("data-theme", theme);
            document.documentElement.setAttribute("data-theme-source", "user");
          }
        };
        if (!document.documentElement.hasAttribute("data-theme")) {
          setTheme(localStorage.getItem("phx:theme") || "system");
        }
        window.addEventListener("storage", (e) => e.key === "phx:theme" && setTheme(e.newValue || "system"));
        window.addEventListener("phx:set-theme", (e) => setTheme(e.target.dataset.phxTheme));

        matchMedia("(prefers-color-scheme: dark)").addEventListener("change", (e) => {
          if (document.documentElement.getAttribute("data-theme-source") === "system") {
            document.documentElement.setAttribute("data-theme", systemTheme());
          }
        });
      })();
    </script>
    """
  end
end

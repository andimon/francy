# Builds the documentation site in docs/ (served by GitHub Pages):
#
#     mix run site/build.exs
#
# Every example on the page is HEEx text below. It is compiled and rendered
# with the real Francy components, and the same text is shown as its code, so
# the page cannot drift from the library. The styles are Francy's own
# assets/css/francy.css, built by Tailwind. The page around the examples is
# styled by the shared stylesheet, https://github.com/andimon/wikidoc.

defmodule Francy.Site do
  use Phoenix.Component
  use Francy

  alias Phoenix.LiveView.TagEngine

  @out "docs"

  # ------------------------------------------------------------------ examples

  # {anchor, title, text (HTML), HEEx, assigns}
  def examples do
    form =
      to_form(%{"name" => "", "kind" => "plant"},
        as: :thing,
        errors: [name: {"can't be blank", []}],
        action: :validate
      )

    [
      {"button", "Button",
       ~s{A button, or a link styled as one when it has <code>navigate</code>, <code>patch</code> or <code>href</code>. <code>variant="primary"</code> marks the main action.},
       """
       <.button variant="primary">Save</.button>
       <.button>Cancel</.button>
       <.button navigate="#button">A link</.button>
       """, %{}},
      {"input", "Input",
       ~s{A labelled field. Given a form field, it takes its name, value and errors; errors show once the field has been used. <code>type</code> is any HTML input type, or <code>select</code>, <code>textarea</code> or <code>checkbox</code>.},
       """
       <.input field={@form[:name]} label="Name" placeholder="e.g. Basil" />
       <.input field={@form[:kind]} type="select" label="Kind" options={[Plant: "plant", Animal: "animal"]} />
       <.input name="notes" type="textarea" label="Notes" value="" />
       <.input name="done" type="checkbox" label="Done" value="false" />
       """, %{form: form}},
      {"header", "Header",
       ~s{The title of a page, with an optional subtitle and actions on the right.},
       """
       <.header>
         Plants
         <:subtitle>Everything that needs watering.</:subtitle>
         <:actions><.button variant="primary">Add a plant</.button></:actions>
       </.header>
       """, %{}},
      {"table", "Table",
       ~s{Rows of records with labelled columns and optional actions. <code>rows</code> also takes a LiveView stream.},
       """
       <.table id="plants" rows={@plants}>
         <:col :let={plant} label="Name">{plant.name}</:col>
         <:col :let={plant} label="Every">{plant.days} days</:col>
         <:action><.link navigate="#table">Edit</.link></:action>
       </.table>
       """, %{plants: [%{id: 1, name: "Basil", days: 2}, %{id: 2, name: "Cactus", days: 21}]}},
      {"list", "List", ~s{A list of titled values, for showing one record.},
       """
       <.list>
         <:item title="Name">Basil</:item>
         <:item title="Watered">Yesterday</:item>
       </.list>
       """, %{}},
      {"flash", "Flash",
       ~s{A message after an action. Pages normally show them through <code>shell/1</code>, which places them in a corner; clicking one closes it.},
       """
       <.flash kind={:info} flash={%{"info" => "Saved."}} />
       <.flash kind={:error} flash={%{"error" => "Could not save."}} id="flash-error-2" />
       """, %{}},
      {"icon", "Icon",
       ~s{A <a href="https://heroicons.com">Heroicon</a>: <code>hero-&lt;name&gt;</code> for outline, with <code>-solid</code>, <code>-mini</code> or <code>-micro</code> for the others. Write the whole name in the template: Tailwind only builds names it can see.},
       """
       <.icon name="hero-sun" class="size-6" />
       <.icon name="hero-moon-solid" class="size-6" />
       <.icon name="hero-heart-mini" class="size-5 text-error" />
       """, %{}},
      {"thumb", "Thumbnail", ~s{A square picture, or a placeholder icon when there is none.},
       """
       <.thumb src={@picture} />
       <.thumb src={nil} />
       <.thumb src={nil} icon="hero-cube" class="size-20" />
       """, %{picture: picture()}},
      {"breadcrumb", "Breadcrumb",
       ~s{A trail of links from the top down. A crumb without <code>navigate</code> is plain text.},
       """
       <.breadcrumb>
         <:crumb navigate="#breadcrumb">Locations</:crumb>
         <:crumb navigate="#breadcrumb">House</:crumb>
         <:crumb>Garage</:crumb>
       </.breadcrumb>
       """, %{}},
      {"row-list", "Row list",
       ~s{A boxed list of rows, with a message in place of the rows when there are none. The rows are the page's own <code>&lt;li class="list-row"&gt;</code>. It works with a LiveView stream too: pass <code>phx-update="stream"</code>.},
       """
       <.row_list id="plants-list" empty="No plants yet.">
         <li :for={plant <- @plants} id={"plant-\#{plant.id}"} class="list-row">{plant.name}</li>
       </.row_list>
       <.row_list id="animals-list" empty="No animals yet.">
         <li :for={animal <- []} class="list-row">{animal}</li>
       </.row_list>
       """, %{plants: [%{id: 1, name: "Basil"}, %{id: 2, name: "Cactus"}]}},
      {"checkbox-group", "Checkbox group",
       ~s{Checkboxes for a field that holds a list, such as weekdays or allergies. Ticking none submits an empty list; errors show under the id <code>&lt;id&gt;-error</code> once the field has been used.},
       """
       <.checkbox_group id="days" field={@form[:days]} label="Days" options={[Mon: :mon, Tue: :tue, Wed: :wed, Sat: :sat, Sun: :sun]} />
       """, %{form: to_form(%{"days" => ["sat", "sun"]}, as: :feeding)}},
      {"photo-picker", "Photo picker",
       ~s{Picks photos for a LiveView upload (<code>allow_upload/3</code>), with previews, progress and an error message per file. The ✕ on a preview sends <code>cancel-upload</code> with the entry's <code>ref</code>. <code>upload_error/2</code> turns an upload error into text with the upload's own limits, such as <em>Too large (20 MB at most)</em>.},
       """
       <.photo_picker upload={@uploads.photos} />
       """, %{uploads: %{photos: upload()}}},
      {"theme-toggle", "Theme toggle",
       ~s{Switches between the system, light and dark themes. It needs <code>theme_script/1</code> in the page's <code>&lt;head&gt;</code>; <code>shell/1</code> already includes the toggle. On this page it only shows how it looks.},
       """
       <.theme_toggle />
       """, %{}}
    ]
  end

  # A small striped picture for the thumbnail example.
  defp picture do
    svg =
      ~s(<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 4 4"><rect width="4" height="4" fill="#466EA0"/><rect x="1" y="1.4" width="2" height="1.2" fill="#F0B43C"/></svg>)

    "data:image/svg+xml;base64," <> Base.encode64(svg)
  end

  defp upload do
    socket =
      Phoenix.LiveView.allow_upload(%Phoenix.LiveView.Socket{}, :photos,
        accept: ~w(.jpg .png),
        max_entries: 8
      )

    # A fixed ref instead of a random one, so the page only changes when Francy does.
    %{socket.assigns.uploads.photos | ref: "photos-upload"}
  end

  # Compiles HEEx text the way ~H does and renders it to HTML.
  def render(heex, assigns) do
    env = __ENV__

    quoted =
      TagEngine.compile(heex,
        file: "site",
        line: 1,
        caller: env,
        indentation: 0,
        tag_handler: Phoenix.LiveView.HTMLEngine
      )

    {rendered, _binding} =
      Code.eval_quoted(quoted, [assigns: Map.put(assigns, :__changed__, nil)], env)

    rendered |> Phoenix.HTML.Safe.to_iodata() |> IO.iodata_to_binary()
  end

  # ------------------------------------------------------------------ page

  def esc(text), do: text |> Phoenix.HTML.html_escape() |> Phoenix.HTML.safe_to_string()

  defp code(text), do: ~s(<pre><code>#{esc(String.trim_trailing(text))}</code></pre>)

  defp example({anchor, title, text, heex, assigns}, n) do
    html = render(heex, assigns)

    """
    <h3 id="#{anchor}"><span class="num">3.#{n}</span> #{title}</h3>
    <p>#{text}</p>
    <div class="example">
      <div class="preview bg-base-100 text-base-content" data-theme="light"><span class="theme-label">light</span>#{html}</div>
      <div class="preview bg-base-100 text-base-content" data-theme="dark"><span class="theme-label">dark</span>#{html}</div>
    </div>
    #{code(heex)}
    """
  end

  defp note(kind, html),
    do: ~s(<div class="box #{String.downcase(kind)}"><strong>#{kind}:</strong> #{html}</div>)

  def page do
    examples = examples()

    toc_components =
      examples
      |> Enum.with_index(1)
      |> Enum.map_join("\n", fn {{anchor, title, _, _, _}, n} ->
        ~s(<li><a href="##{anchor}"><span class="num">3.#{n}</span> #{title}</a></li>)
      end)

    components =
      examples |> Enum.with_index(1) |> Enum.map_join("\n", fn {e, n} -> example(e, n) end)

    """
    <!DOCTYPE html>
    <html lang="en">
    <head>
      <meta charset="utf-8">
      <meta name="viewport" content="width=device-width, initial-scale=1">
      <title>Francy - shared Phoenix UI for small apps</title>
      <meta name="description" content="Francy: Phoenix LiveView components, a page frame, daisyUI themes and a Penpot design kit, shared across personal projects.">
      <link rel="stylesheet" href="https://andimon.github.io/wikidoc/wiki.css">
      <link rel="stylesheet" href="site.css">
    </head>
    <body class="wiki">
    <div class="topbar"><a href="./" class="brand">Francy</a><nav><a href="#installation">Installation</a><a href="#components">Components</a><a href="https://github.com/andimon/francy">GitHub</a></nav></div>
    <main class="doc">
    <h1>Francy</h1>
    <p class="sub">From the Francy documentation</p>
    <div class="related"><strong>Related articles</strong><ul>
      <li><a href="https://hexdocs.pm/phoenix_live_view/Phoenix.Component.html">Phoenix.Component</a></li>
      <li><a href="https://daisyui.com/components/">daisyUI components</a></li>
      <li><a href="https://heroicons.com">Heroicons</a></li>
      <li><a href="https://penpot.app">Penpot</a></li>
    </ul></div>
    <p><strong>Francy</strong> is a small UI library for <a href="https://www.phoenixframework.org">Phoenix</a> LiveView apps. It holds what several apps would otherwise each copy: Phoenix's core components, a page frame with a navbar and theme toggle, a few more components (thumbnail, breadcrumb, row list, checkbox group, photo picker), the light and dark <a href="https://daisyui.com">daisyUI</a> themes, <a href="https://heroicons.com">Heroicons</a>, and a <a href="https://penpot.app">Penpot</a> design kit drawn from the same parts.</p>
    <p>It was made for personal projects, to share one UI across them. It is a library, not an app: no endpoint, routes, processes or data. Each app passes in what is its own, such as its name and links.</p>

    <div class="toc"><strong>Contents</strong><ol>
      <li><a href="#installation"><span class="num">1</span> Installation</a><ol>
        <li><a href="#dependency"><span class="num">1.1</span> Dependency</a></li>
        <li><a href="#components-import"><span class="num">1.2</span> Components</a></li>
        <li><a href="#styles"><span class="num">1.3</span> Styles</a></li>
        <li><a href="#layout"><span class="num">1.4</span> Layout</a></li>
        <li><a href="#cleanup"><span class="num">1.5</span> Removing the app's own copies</a></li></ol></li>
      <li><a href="#configuration"><span class="num">2</span> Configuration</a></li>
      <li><a href="#components"><span class="num">3</span> Components</a><ol>
    #{toc_components}
      </ol></li>
      <li><a href="#design"><span class="num">4</span> Design</a></li>
      <li><a href="#development"><span class="num">5</span> Development</a></li>
      <li><a href="#troubleshooting"><span class="num">6</span> Troubleshooting</a></li>
      <li><a href="#see-also"><span class="num">7</span> See also</a></li>
    </ol></div>

    <h2 id="installation"><span class="num">1</span> Installation</h2>
    <p>Francy needs Phoenix 1.8 with LiveView 1.2 and Tailwind 4, as made by <code>mix phx.new</code>. It works with Elixir 1.18 and Erlang/OTP 27 or newer.</p>

    <h3 id="dependency"><span class="num">1.1</span> Dependency</h3>
    <p>Add Francy to <code>mix.exs</code>, pinned to a release tag, and remove the app's own <code>:heroicons</code> and <code>:daisyui</code>: Francy brings both, so their versions are set in one place.</p>
    #{code(~s|{:francy, git: "https://github.com/andimon/francy.git", tag: "v0.1.2"}|)}
    <p>Then fetch it:</p>
    #{code("$ mix deps.get")}

    <h3 id="components-import"><span class="num">1.2</span> Components</h3>
    <p>In <code>lib/my_app_web.ex</code>, in <code>html_helpers/0</code>, replace the import of the app's <code>CoreComponents</code> with:</p>
    #{code("use Francy")}
    <p>This imports <code>Francy.CoreComponents</code>, <code>Francy.Components</code> and <code>Francy.Layouts</code>.</p>

    <h3 id="styles"><span class="num">1.3</span> Styles</h3>
    <p>In <code>assets/css/app.css</code>, import Francy right after Tailwind, and delete the daisyUI and Heroicons plugins, the two themes and the LiveView variants: they are in Francy.</p>
    #{code(~s|@import "tailwindcss" source(none);\n@import "../../deps/francy/assets/css/francy.css";\n@source "../css";\n@source "../js";\n@source "../../lib/my_app_web";|)}
    #{note("Note", "Tailwind finds daisyUI through <code>NODE_PATH</code>, which the <code>config :tailwind</code> of a new Phoenix app already sets to <code>deps/</code>.")}

    <h3 id="layout"><span class="num">1.4</span> Layout</h3>
    <p>Put the theme script in the <code>&lt;head&gt;</code> of <code>root.html.heex</code>. It applies the saved theme before the page is drawn. If the app sends a Content-Security-Policy, pass the request's nonce:</p>
    #{code(~s|<.theme_script nonce={@csp_nonce} />|)}
    <p>Then let the app's <code>Layouts.app/1</code> pass its own parts to <code>shell/1</code>, the frame around every page:</p>
    #{code(~s'''
    def app(assigns) do
      ~H"""
      <.shell flash={@flash} name="My app" icon="hero-sparkles">
        <:nav navigate={~p"/"}>Home</:nav>
        <:nav navigate={~p"/settings"}>Settings</:nav>
        {render_slot(@inner_block)}
      </.shell>
      """
    end
    ''')}

    <h3 id="cleanup"><span class="num">1.5</span> Removing the app's own copies</h3>
    <p>Delete what Francy now provides:</p>
    <ul>
      <li><code>lib/my_app_web/components/core_components.ex</code></li>
      <li><code>flash_group/1</code> and <code>theme_toggle/1</code> in <code>layouts.ex</code></li>
      <li>the inline theme script in <code>root.html.heex</code></li>
      <li><code>assets/vendor/heroicons.js</code></li>
    </ul>
    <p>Run <code>mix compile</code>: any component still defined twice is reported as a conflicting import.</p>

    <h2 id="configuration"><span class="num">2</span> Configuration</h2>
    <p>Francy has no configuration. What differs between apps is an attribute of <code>shell/1</code>:</p>
    <table class="wikitable">
      <tr><th>Attribute</th><th>Default</th><th>Meaning</th></tr>
      <tr><td><code>name</code></td><td>(required)</td><td>The app's name, at the left of the navbar</td></tr>
      <tr><td><code>icon</code></td><td>none</td><td>A Heroicon before the name, such as <code>hero-map-pin</code></td></tr>
      <tr><td><code>home</code></td><td><code>/</code></td><td>Where the name links to</td></tr>
      <tr><td><code>width</code></td><td><code>max-w-3xl</code></td><td>The main column's Tailwind max-width class</td></tr>
      <tr><td><code>class</code></td><td>none</td><td>Extra classes for the navbar, such as <code>print:hidden</code></td></tr>
      <tr><td><code>&lt;:nav navigate={...}&gt;</code></td><td>none</td><td>A link in the navbar. On phones, the theme toggle is left out when there are links.</td></tr>
    </table>
    <p>To change the colours, edit the two themes in <code>assets/css/francy.css</code>, and <code>design/francy.mjs</code> to match.</p>

    <h2 id="components"><span class="num">3</span> Components</h2>
    <p>Each example below is rendered by Francy itself, in the light and the dark theme, with the HEEx that makes it underneath. This page shows the main attributes only; every component documents all of its attributes in its <code>@doc</code>.</p>
    #{components}

    <h2 id="design"><span class="num">4</span> Design</h2>
    <p><code>design/francy.penpot</code> is the kit as a <a href="https://penpot.app">Penpot</a> file: every component in both themes, and the colours, type, icons, spacing and radius, also saved as library colours and typographies. Open it with <em>Projects › Import</em>.</p>
    <p>It is drawn by code (<code>design/francy.mjs</code>, with <a href="https://www.npmjs.com/package/@penpot/library">@penpot/library</a>), which an app's own design script can use too, so its screens are made of the same parts as its pages:</p>
    #{code(~s|import * as penpot from "@penpot/library";\nimport { createKit } from "../deps/francy/design/francy.mjs";\n\nconst kit = createKit(penpot, { iconsDir: "../deps/heroicons/optimized/24/outline" });\nkit.ctx.addFile({ name: "My app" });\nkit.addLibrary();|)}
    <p>To rebuild the file:</p>
    #{code("$ mix deps.get\n$ cd design\n$ npm install\n$ npm run build")}

    <h2 id="development"><span class="num">5</span> Development</h2>
    #{code("$ git clone https://github.com/andimon/francy.git\n$ cd francy\n$ mix deps.get\n$ mix precommit        # warnings as errors, format, credo --strict, tests\n$ mix run site/build.exs   # rebuilds this page in docs/")}
    <p>A change to Francy reaches every app that moves to its new tag. Tag fixes as <code>v0.1.x</code>, and changes that need an app to change too as <code>v0.x.0</code>.</p>
    #{note("Tip", "To try a change in an app before tagging, point the app at the checkout with <code>{:francy, path: \"../francy\"}</code> and link it for Tailwind: <code>ln -s ../../francy deps/francy</code>. Go back to the tag before committing the app.")}

    <h2 id="troubleshooting"><span class="num">6</span> Troubleshooting</h2>
    <h3 id="icons-missing"><span class="num">6.1</span> An icon is blank</h3>
    <p>Tailwind only builds the classes it can read in the source. Write the whole icon name in the template, such as <code>"hero-moon-micro"</code>, never one built with interpolation like <code>"hero-\#{name}"</code>. Names passed as attributes, like <code>icon="hero-cube"</code>, are fine.</p>
    <h3 id="cannot-resolve"><span class="num">6.2</span> Tailwind: Can't resolve francy.css</h3>
    <p>Tailwind reads Francy from <code>deps/francy</code>. A path dependency is not copied there, so link it: <code>ln -s ../../francy deps/francy</code>.</p>
    <h3 id="sha256"><span class="num">6.3</span> mix deps.get: mismatched algorithms</h3>
    <p><code>fatal: mismatched algorithms: client sha1; server sha256</code> means the repository was created with the SHA-256 object format, which Mix cannot fetch. Use a SHA-1 repository (the default on GitHub).</p>

    <h2 id="see-also"><span class="num">7</span> See also</h2>
    <ul>
      <li><a href="https://github.com/andimon/francy">Source code</a> on GitHub</li>
      <li><a href="https://hexdocs.pm/phoenix_live_view/Phoenix.Component.html">Phoenix.Component</a>: function components, attributes and slots</li>
      <li><a href="https://daisyui.com/components/">daisyUI components</a> and <a href="https://daisyui.com/docs/themes/">themes</a></li>
      <li><a href="https://heroicons.com">Heroicons</a></li>
      <li><a href="https://tailwindcss.com/docs">Tailwind CSS</a></li>
    </ul>
    </main>
    <footer class="foot">Francy is released under the <a href="https://github.com/andimon/francy/blob/master/LICENSE">MIT license</a>. This page is generated by <a href="https://github.com/andimon/francy/blob/master/site/build.exs"><code>site/build.exs</code></a>.</footer>
    </body>
    </html>
    """
  end

  # ------------------------------------------------------------------ build

  def build do
    File.mkdir_p!(@out)
    File.write!(Path.join(@out, "index.html"), page())
    File.write!(Path.join(@out, ".nojekyll"), "")

    Application.put_env(:tailwind, :version, "4.3.3")

    Application.put_env(:tailwind, :site,
      args: ~w(--input=site/site.css --output=#{@out}/site.css --minify),
      cd: File.cwd!(),
      env: %{"NODE_PATH" => Path.expand("deps")}
    )

    0 = Tailwind.install_and_run(:site, [])
    IO.puts("Wrote #{@out}/index.html and #{@out}/site.css")
  end
end

Francy.Site.build()

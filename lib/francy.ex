defmodule Francy do
  @moduledoc """
  Shared Phoenix LiveView UI for several apps.

  `use Francy` in an app's `html_helpers/0` imports every component:

    * `Francy.CoreComponents` - buttons, inputs, flash, header, table, list, icon
    * `Francy.Components` - thumbnail, breadcrumb, photo picker
    * `Francy.Layouts` - the page shell, flash group, theme toggle and theme script

  The styles are in `assets/css/francy.css`, which the app's `app.css` imports.
  See https://andimon.github.io/francy/ for setting up an app.
  """

  defmacro __using__(_opts) do
    quote do
      import Francy.CoreComponents
      import Francy.Components
      import Francy.Layouts
    end
  end
end

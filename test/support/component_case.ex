defmodule Francy.ComponentCase do
  @moduledoc "Renders components to HTML and finds elements in it."
  use ExUnit.CaseTemplate

  using do
    quote do
      use Francy
      import Phoenix.Component, only: [sigil_H: 2]
      import Phoenix.LiveViewTest, only: [rendered_to_string: 1]
      import Francy.ComponentCase
    end
  end

  @doc "The elements of `html` that match a CSS `selector`."
  @spec find(String.t(), String.t()) :: LazyHTML.t()
  def find(html, selector), do: html |> LazyHTML.from_fragment() |> LazyHTML.query(selector)

  @doc "The text of the elements of `html` that match `selector`, with spaces tidied."
  @spec text(String.t(), String.t()) :: String.t()
  def text(html, selector) do
    html |> find(selector) |> LazyHTML.text() |> String.split() |> Enum.join(" ")
  end

  @doc "A photo upload's settings, as a LiveView would have them."
  @spec upload(keyword()) :: Phoenix.LiveView.UploadConfig.t()
  def upload(opts \\ []) do
    opts =
      Keyword.merge([accept: ~w(.jpg .jpeg .png), max_entries: 3, max_file_size: 8_000_000], opts)

    socket = Phoenix.LiveView.allow_upload(%Phoenix.LiveView.Socket{}, :photos, opts)
    socket.assigns.uploads.photos
  end
end

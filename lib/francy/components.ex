defmodule Francy.Components do
  @moduledoc """
  Components beyond Phoenix's core set that more than one app can use:
  thumbnails, breadcrumbs, lists of rows, checkbox groups and a photo picker
  for LiveView uploads.
  """
  use Phoenix.Component

  import Francy.CoreComponents, only: [icon: 1, translate_error: 1]

  alias Phoenix.LiveView.UploadConfig

  @doc """
  A square picture, or a placeholder icon when there is none.

      <.thumb src={~p"/photos/\#{key}/thumb"} />
      <.thumb src={nil} icon="hero-cube" />
  """
  attr :src, :string, default: nil, doc: "the picture's URL, or nil for the placeholder"
  attr :icon, :string, default: "hero-photo", doc: "the Heroicon shown when there is no picture"
  attr :class, :any, default: "size-14", doc: "the size, as Tailwind classes"

  def thumb(assigns) do
    ~H"""
    <img
      :if={@src}
      src={@src}
      alt=""
      loading="lazy"
      class={["rounded-box object-cover bg-base-300", @class]}
    />
    <div
      :if={!@src}
      class={["rounded-box bg-base-300 grid place-items-center opacity-50", @class]}
      aria-hidden="true"
    >
      <.icon name={@icon} class="size-6" />
    </div>
    """
  end

  @doc """
  A trail of links, from the top down. A crumb without `navigate` is plain text.

      <.breadcrumb>
        <:crumb navigate={~p"/locations"}>Locations</:crumb>
        <:crumb navigate={~p"/locations/\#{house}"}>House</:crumb>
        <:crumb>Not put away</:crumb>
      </.breadcrumb>
  """
  attr :id, :string, default: "breadcrumb"

  slot :crumb, required: true do
    attr :navigate, :string
  end

  def breadcrumb(assigns) do
    ~H"""
    <div id={@id} class="breadcrumbs text-sm">
      <ul>
        <li :for={crumb <- @crumb}>
          <.link :if={crumb[:navigate]} navigate={crumb.navigate}>{render_slot(crumb)}</.link>
          <span :if={!crumb[:navigate]}>{render_slot(crumb)}</span>
        </li>
      </ul>
    </div>
    """
  end

  @doc """
  A boxed list of rows, with a message in place of the rows when there are
  none. Each row is an `<li class="list-row">` of the caller's. Works with a
  LiveView stream too: pass `phx-update="stream"`.

      <.row_list id="plants" empty="No plants yet.">
        <li :for={plant <- @plants} id={"plant-\#{plant.id}"} class="list-row">{plant.name}</li>
      </.row_list>
  """
  attr :id, :string, required: true
  attr :empty, :string, required: true, doc: "the message shown when there are no rows"
  attr :class, :any, default: nil
  attr :rest, :global, include: ~w(phx-update)
  slot :inner_block, required: true

  def row_list(assigns) do
    ~H"""
    <ul id={@id} class={["list rounded-box bg-base-200", @class]} {@rest}>
      <li id={"#{@id}-empty"} class="list-row hidden only:block opacity-60">{@empty}</li>
      {render_slot(@inner_block)}
    </ul>
    """
  end

  @doc """
  Checkboxes for a field that holds a list, such as weekdays or allergies.
  Ticking none submits an empty list. Errors show once the field has been
  used, under the id `"<id>-error"`.

      <.checkbox_group id="days" field={@form[:days]} label="Days" options={[Mon: :mon, Tue: :tue]} />
  """
  attr :id, :string, required: true
  attr :field, Phoenix.HTML.FormField, required: true
  attr :label, :string, required: true
  attr :options, :list, required: true, doc: "`{label, value}` pairs"
  attr :class, :any, default: nil

  def checkbox_group(assigns) do
    %{field: field} = assigns
    errors = if used_input?(field), do: Enum.map(field.errors, &translate_error/1), else: []

    assigns =
      assigns
      |> assign(:checked, field.value |> List.wrap() |> Enum.map(&to_string/1))
      |> assign(:errors, errors)

    ~H"""
    <fieldset id={@id} class={["fieldset", @class]}>
      <legend class="fieldset-legend">{@label}</legend>
      <input type="hidden" name={@field.name <> "[]"} value="" />
      <div class="flex flex-wrap gap-4">
        <label :for={{label, value} <- @options} class="label gap-2">
          <input
            type="checkbox"
            class="checkbox checkbox-sm"
            name={@field.name <> "[]"}
            value={value}
            checked={to_string(value) in @checked}
          />
          {label}
        </label>
      </div>
      <p
        :for={message <- @errors}
        id={"#{@id}-error"}
        class="mt-1.5 flex gap-2 items-center text-sm text-error"
      >
        <.icon name="hero-exclamation-circle" class="size-5" /> {message}
      </p>
    </fieldset>
    """
  end

  @doc """
  Picks photos for a LiveView upload, with previews, progress and errors per
  file. Goes inside a form. The ✕ on a preview sends `cancel_event` with the
  entry's `ref`, for the LiveView to pass to `cancel_upload/3`.
  """
  attr :upload, UploadConfig, required: true
  attr :label, :string, default: "Photos (optional)"
  attr :hint, :string, default: "Take or choose photos, or drop them here"
  attr :cancel_event, :string, default: "cancel-upload"

  def photo_picker(assigns) do
    ~H"""
    <div class="fieldset">
      <span class="label mb-1">{@label}</span>
      <label
        for={@upload.ref}
        phx-drop-target={@upload.ref}
        class="flex cursor-pointer items-center gap-3 rounded-box border-2 border-dashed border-base-300 p-4 hover:border-primary transition-colors"
      >
        <.icon name="hero-camera" class="size-6 opacity-60" />
        <span class="text-sm opacity-70">{@hint}</span>
        <.live_file_input upload={@upload} class="sr-only" />
      </label>
      <p :for={err <- upload_errors(@upload)} class="text-error text-sm mt-1">
        {upload_error(err, @upload)}
      </p>
      <ul :if={@upload.entries != []} class="mt-2 flex flex-wrap gap-2">
        <li :for={entry <- @upload.entries} id={"upload-#{entry.ref}"} class="relative">
          <.live_img_preview entry={entry} class="size-20 rounded-box object-cover" />
          <progress
            :if={entry.progress < 100}
            value={entry.progress}
            max="100"
            class="progress progress-primary absolute bottom-1 inset-x-1 w-auto"
          />
          <button
            type="button"
            phx-click={@cancel_event}
            phx-value-ref={entry.ref}
            class="btn btn-circle btn-xs absolute -top-2 -right-2"
            aria-label="Remove"
          >
            <.icon name="hero-x-mark-micro" class="size-4" />
          </button>
          <p :for={err <- upload_errors(@upload, entry)} class="text-error text-xs max-w-20">
            {upload_error(err, @upload)}
          </p>
        </li>
      </ul>
    </div>
    """
  end

  @doc """
  The text for an upload error, with the limits taken from the upload's settings.

      iex> upload_error(:too_large, %Phoenix.LiveView.UploadConfig{max_file_size: 20_000_000})
      "Too large (20 MB at most)"
  """
  @spec upload_error(atom(), UploadConfig.t()) :: String.t()
  def upload_error(:too_large, %UploadConfig{max_file_size: max}),
    do: "Too large (#{megabytes(max)} MB at most)"

  def upload_error(:not_accepted, %UploadConfig{accept: accept}) when is_binary(accept),
    do:
      "Only #{accept |> String.split(",") |> Enum.map(&kind/1) |> Enum.uniq() |> sentence()} files"

  def upload_error(:not_accepted, _upload), do: "This kind of file is not accepted"

  def upload_error(:too_many_files, %UploadConfig{max_entries: max}),
    do: "Too many at once (#{max} at most)"

  def upload_error(_error, _upload), do: "Could not upload"

  defp megabytes(bytes), do: bytes |> div(1_000_000) |> max(1)

  # ".jpeg" and "image/jpeg" both read as "JPEG"; ".jpg" reads as "JPEG" too.
  defp kind(accept) do
    case accept |> String.split(["/", "."]) |> List.last() |> String.upcase() do
      "JPG" -> "JPEG"
      other -> other
    end
  end

  defp sentence([one]), do: one
  defp sentence(many), do: Enum.join(Enum.drop(many, -1), ", ") <> " or " <> List.last(many)
end

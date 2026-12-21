defmodule Francy.ComponentsTest do
  use Francy.ComponentCase, async: true

  doctest Francy.Components, import: true

  describe "thumb" do
    test "shows the picture when there is one" do
      # Arrange
      assigns = %{src: "/photos/a/thumb"}

      # Act
      html = rendered_to_string(~H|<.thumb src={@src} class="size-16" />|)

      # Assert
      assert html |> find("img.size-16") |> LazyHTML.attribute("src") == ["/photos/a/thumb"]
    end

    test "shows the placeholder icon when there is none" do
      # Arrange
      assigns = %{}

      # Act
      html = rendered_to_string(~H|<.thumb src={nil} icon="hero-cube" />|)

      # Assert
      assert html |> find("img") |> Enum.count() == 0
      assert html |> find("[aria-hidden] .hero-cube") |> Enum.count() == 1
    end
  end

  test "breadcrumb links the crumbs that have a place and shows the rest as text" do
    # Arrange
    assigns = %{}

    # Act
    html =
      rendered_to_string(~H"""
      <.breadcrumb id="trail">
        <:crumb navigate="/locations">Locations</:crumb>
        <:crumb>Not put away</:crumb>
      </.breadcrumb>
      """)

    # Assert
    assert text(html, "#trail li") == "Locations Not put away"
    assert html |> find("#trail a") |> LazyHTML.attribute("href") == ["/locations"]
  end

  test "photo_picker shows its label and hint and takes files for the upload" do
    # Arrange
    assigns = %{upload: upload()}

    # Act
    html = rendered_to_string(~H|<.photo_picker upload={@upload} label="Add photos" />|)

    # Assert
    assert text(html, ".label") == "Add photos"
    assert text(html, "label") =~ "Take or choose photos"
    assert html |> find("input[type=file]") |> LazyHTML.attribute("accept") == [".jpg,.jpeg,.png"]
  end

  describe "row_list" do
    test "shows the rows and hides the message when there are rows" do
      # Arrange
      assigns = %{plants: ["Basil", "Fern"]}

      # Act
      html =
        rendered_to_string(~H"""
        <.row_list id="plants" empty="No plants yet.">
          <li :for={plant <- @plants} class="list-row">{plant}</li>
        </.row_list>
        """)

      # Assert
      assert html |> find("#plants > li:not(#plants-empty)") |> Enum.map(&LazyHTML.text/1) == [
               "Basil",
               "Fern"
             ]

      assert html |> find("#plants-empty.hidden.only\\:block") |> Enum.count() == 1
    end

    test "has the message as its only row when there are none" do
      # Arrange
      assigns = %{plants: []}

      # Act
      html =
        rendered_to_string(~H"""
        <.row_list id="plants" empty="No plants yet." phx-update="stream">
          <li :for={plant <- @plants} class="list-row">{plant}</li>
        </.row_list>
        """)

      # Assert
      assert text(html, "#plants > li") == "No plants yet."
      assert html |> find("#plants") |> LazyHTML.attribute("phx-update") == ["stream"]
    end
  end

  describe "checkbox_group" do
    test "ticks the values the field holds and submits an empty list when none is ticked" do
      # Arrange
      assigns = %{form: Phoenix.Component.to_form(%{"days" => [:sat, "sun"]}, as: :feeding)}

      # Act
      html =
        rendered_to_string(~H"""
        <.checkbox_group
          id="days"
          field={@form[:days]}
          label="Days"
          options={[{"Fri", :fri}, {"Sat", :sat}, {"Sun", :sun}]}
        />
        """)

      # Assert
      assert html |> find("input[type=checkbox][checked]") |> LazyHTML.attribute("value") == [
               "sat",
               "sun"
             ]

      assert html |> find("input[type=hidden]") |> LazyHTML.attribute("name") == [
               "feeding[days][]"
             ]

      assert text(html, "#days legend") == "Days"
    end

    test "shows the field's errors once it has been used" do
      # Arrange
      form =
        Phoenix.Component.to_form(%{"days" => [""]},
          as: :feeding,
          errors: [days: {"pick at least one day", []}],
          action: :validate
        )

      assigns = %{form: form}

      # Act
      html =
        rendered_to_string(~H"""
        <.checkbox_group id="days" field={@form[:days]} label="Days" options={[{"Fri", :fri}]} />
        """)

      # Assert
      assert text(html, "#days-error") == "pick at least one day"
    end
  end

  describe "upload_error" do
    test "names the limits of the upload" do
      # Arrange
      upload = upload(max_file_size: 20_000_000, max_entries: 8)

      # Act
      messages = Enum.map([:too_large, :not_accepted, :too_many_files], &upload_error(&1, upload))

      # Assert
      assert messages == [
               "Too large (20 MB at most)",
               "Only JPEG or PNG files",
               "Too many at once (8 at most)"
             ]
    end

    test "has a message for any other error" do
      # Arrange
      upload = upload(accept: :any)

      # Act
      messages = Enum.map([:not_accepted, :external_client_failure], &upload_error(&1, upload))

      # Assert
      assert messages == ["This kind of file is not accepted", "Could not upload"]
    end
  end
end

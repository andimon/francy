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

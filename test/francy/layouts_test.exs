defmodule Francy.LayoutsTest do
  use Francy.ComponentCase, async: true

  test "the shell shows the app's name, links and content" do
    # Arrange
    assigns = %{flash: %{}}

    # Act
    html =
      rendered_to_string(~H"""
      <.shell flash={@flash} name="Whereabouts" icon="hero-map-pin" home="/start">
        <:nav navigate="/">Items</:nav>
        <:nav navigate="/locations">Locations</:nav>
        <p id="content">Hello</p>
      </.shell>
      """)

    # Assert
    assert text(html, "header a[href='/start']") == "Whereabouts"
    assert html |> find("header .hero-map-pin") |> Enum.count() == 1
    assert html |> find("nav li") |> Enum.map(&LazyHTML.text/1) == ["Items", "Locations"]
    assert html |> find("nav a[href='/locations']") |> Enum.count() == 1
    assert text(html, "main #content") == "Hello"
    assert html |> find("main .max-w-3xl") |> Enum.count() == 1
  end

  test "without links the shell has no nav and always shows the theme toggle" do
    # Arrange
    assigns = %{flash: %{}}

    # Act
    html =
      rendered_to_string(~H"""
      <.shell flash={@flash} name="Meal prep" width="max-w-4xl" class="print:hidden">Menu</.shell>
      """)

    # Assert
    assert html |> find("nav") |> Enum.count() == 0
    assert html |> find("header.print\\:hidden") |> Enum.count() == 1
    assert html |> find("header .hidden") |> Enum.count() == 0
    assert html |> find("main .max-w-4xl") |> Enum.count() == 1
  end

  test "the shell shows flash messages" do
    # Arrange
    assigns = %{flash: %{"info" => "Saved", "error" => "Not saved"}}

    # Act
    html = rendered_to_string(~H|<.shell flash={@flash} name="App">Page</.shell>|)

    # Assert
    assert text(html, "#flash-info") =~ "Saved"
    assert text(html, "#flash-error") =~ "Not saved"
  end

  test "the theme toggle offers the system, light and dark themes" do
    # Arrange
    assigns = %{}

    # Act
    html = rendered_to_string(~H"<.theme_toggle />")

    # Assert
    themes = html |> find("button") |> LazyHTML.attribute("data-phx-theme")
    assert themes == ["system", "light", "dark"]
    assert html |> find("button[aria-label='Dark theme']") |> Enum.count() == 1
  end

  test "the theme script carries the request's nonce" do
    # Arrange
    assigns = %{nonce: "abc123"}

    # Act
    html = rendered_to_string(~H"<.theme_script nonce={@nonce} />")

    # Assert
    assert html |> find("script") |> LazyHTML.attribute("nonce") == ["abc123"]
    assert html =~ "phx:set-theme"
  end
end

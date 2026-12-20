defmodule Francy.CoreComponentsTest do
  use Francy.ComponentCase, async: true

  test "button is a link when given a path and a button otherwise" do
    # Arrange
    assigns = %{}

    # Act
    html =
      rendered_to_string(~H"""
      <.button navigate="/items">Items</.button>
      <.button type="submit" variant="primary">Save</.button>
      """)

    # Assert
    assert html |> find("a.btn") |> LazyHTML.attribute("href") == ["/items"]
    assert html |> find("button.btn-primary") |> LazyHTML.attribute("type") == ["submit"]
  end

  test "input shows a field's errors once it has been used" do
    # Arrange
    form =
      Phoenix.Component.to_form(%{"name" => ""},
        as: :item,
        errors: [
          name: {"can't be blank", []},
          name: {"should be at least %{count} long", count: 2}
        ],
        action: :validate
      )

    assigns = %{form: form}

    # Act
    html = rendered_to_string(~H|<.input field={@form[:name]} label="Name" />|)

    # Assert
    assert text(html, "label") =~ "Name"
    assert text(html, "p.text-error") == "can't be blank should be at least 2 long"
  end

  test "translate_error fills in the placeholders" do
    # Arrange
    error = {"should be at most %{count} character(s)", [count: 80, validation: :length]}

    # Act
    message = translate_error(error)

    # Assert
    assert message == "should be at most 80 character(s)"
  end
end

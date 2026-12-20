defmodule Francy.MixProject do
  use Mix.Project

  @version "0.1.1"

  def project do
    [
      app: :francy,
      version: @version,
      elixir: "~> 1.18",
      start_permanent: Mix.env() == :prod,
      elixirc_paths: elixirc_paths(Mix.env()),
      deps: deps(),
      aliases: aliases(),
      name: "Francy",
      description:
        "The shared Phoenix UI of the Pi apps: components, page shell, theme and design."
    ]
  end

  def application, do: [extra_applications: [:logger]]

  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_env), do: ["lib"]

  def cli, do: [preferred_envs: [precommit: :test]]

  defp deps do
    [
      {:phoenix_live_view, "~> 1.2.0"},
      {:phoenix_html, "~> 4.1"},
      # Read by Tailwind in each app (assets/vendor/heroicons.js, assets/css/francy.css):
      # the apps get them through Francy, so the versions are kept in one place.
      {:heroicons,
       github: "tailwindlabs/heroicons",
       tag: "v2.2.0",
       sparse: "optimized",
       app: false,
       compile: false,
       depth: 1},
      {:daisyui,
       github: "saadeghi/daisyui",
       tag: "v5.5.20",
       sparse: "packages/bundle",
       app: false,
       compile: false,
       depth: 1},
      {:lazy_html, ">= 0.1.0", only: :test},
      # Builds the styles of the documentation site (site/build.exs).
      {:tailwind, "~> 0.5", only: :dev, runtime: false},
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false}
    ]
  end

  defp aliases do
    [
      precommit: [
        "compile --warnings-as-errors",
        "deps.unlock --unused",
        "format",
        "credo --strict",
        "test"
      ]
    ]
  end
end

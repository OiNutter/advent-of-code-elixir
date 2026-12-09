defmodule AdventOfCode.MixProject do
  use Mix.Project

  def project do
    [
      app: :advent_of_code,
      version: "0.1.0",
      elixir: "~> 1.18",
      start_permanent: Mix.env() == :prod,
      deps: deps()
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger, :inets, :eex]
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:httpoison, "~> 2.0"},
      {:benchee, "~> 1.3"},
      {:tz, "~> 0.26.5"},
      {:memoize, "~> 1.4.3"},
      {:combination, "~> 0.0.3"},
      {:seg_seg, "~> 1.0.0"},
      {:dantzig, "~> 0.2"},
      {:complex, "~> 0.7"},
      {:nx, "~> 0.9"},
      {:zee3, "~> 0.6.0"}
    ]
  end
end

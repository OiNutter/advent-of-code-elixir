defmodule AdventOfCode.Solution.Year2026.Day01 do
  use AdventOfCode.Solution.SharedParse

  def parse(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(&String.to_integer/1)
    |> Enum.frequencies()
  end

  def part1(counts) do
    counts
    |> Enum.sort_by(&elem(&1, 1), :desc)
    |> Enum.take(3)
    |> Enum.product_by(&elem(&1, 0))
  end

  def part2(counts) do
    counts
    |> Enum.sort_by(&elem(&1, 1), :asc)
    |> Enum.take(3)
    |> Enum.product_by(&elem(&1, 0))
  end
end

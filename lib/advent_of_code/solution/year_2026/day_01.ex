defmodule AdventOfCode.Solution.Year2026.Day01 do
  def get_counts(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.reduce(Map.new(), fn id, acc ->
      Map.update(acc, id, 1, &(&1 + 1))
    end)
    |> Map.to_list()
    |> Enum.sort_by(fn {_id, count} -> -count end)
  end

  def part1(input) do
    get_counts(input)
    |> Enum.slice(0, 3)
    |> Enum.map(fn {id, _count} -> String.to_integer(id) end)
    |> Enum.product()
  end

  def part2(input) do
    get_counts(input)
    |> Enum.reverse()
    |> Enum.slice(0, 3)
    |> Enum.map(fn {id, _count} -> String.to_integer(id) end)
    |> Enum.product()
  end
end

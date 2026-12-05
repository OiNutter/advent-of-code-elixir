defmodule AdventOfCode.Solution.Year2026.Day04 do
  use AdventOfCode.Solution.SharedParse

  defp find_shortest_instruction(barcode) do
    find_shortest_instruction(barcode, barcode, 1, 0, %{})
  end

  # skip question marks
  defp find_shortest_instruction(barcode, [?? | t], len, i, map) do
    find_shortest_instruction(barcode, t, len, rem(i + 1, len), map)
  end

  defp find_shortest_instruction(_barcode, [], len, _i, _map), do: len

  defp find_shortest_instruction(barcode, [h | t], len, i, map) do
    case map[i] do
      nil -> find_shortest_instruction(barcode, t, len, rem(i + 1, len), Map.put(map, i, h))
      ^h -> find_shortest_instruction(barcode, t, len, rem(i + 1, len), map)
      _ -> find_shortest_instruction(barcode, barcode, len + 1, i, %{})
    end
  end

  def parse(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(&String.to_charlist/1)
  end

  def part1(input) do
    input
    |> Enum.sum_by(&find_shortest_instruction/1)
  end

  @spec part2([charlist()]) :: pos_integer()
  def part2(input) do
    input
    |> List.flatten()
    |> find_shortest_instruction()
  end
end

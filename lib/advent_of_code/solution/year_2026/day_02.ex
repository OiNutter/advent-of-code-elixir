defmodule AdventOfCode.Solution.Year2026.Day02 do
  use AdventOfCode.Solution.SharedParse

  @rainbow %{:r => 0, :o => 1, :y => 2, :g => 3, :b => 4, :v => 5}
  @rainbow_length map_size(@rainbow)

  defp get_distance(index, new_index) do
    cond do
      index < new_index ->
        new_index - index

      index > new_index ->
        @rainbow_length - index + new_index

      true ->
        @rainbow_length
    end
  end

  def calculate_distance(program) do
    program
    |> Enum.reduce({0, 0}, fn color, {distance, index} ->
      if Map.has_key?(@rainbow, color) do
        new_index = Map.get(@rainbow, color)
        {distance + get_distance(index, new_index), new_index}
      else
        {distance, index}
      end
    end)
    |> elem(0)
  end

  def parse(input) do
    input
    |> String.trim()
    |> String.to_charlist()
    |> Enum.map(fn c -> String.to_atom(<<c>>) end)
  end

  def part1(program) do
    program
    |> calculate_distance()
  end

  def part2(program) do
    counts =
      program
      |> Enum.reduce(Map.new(), fn color, acc ->
        Map.update(acc, color, 1, &(&1 + 1))
      end)

    new_program =
      [:r, :v, :b, :g, :y, :o]
      |> Enum.reduce([], fn color, acc ->
        count = Map.get(counts, color, 0)
        acc ++ List.duplicate(color, count)
      end)

    # , :r, 0, jump_table)
    calculate_distance(new_program)
  end
end

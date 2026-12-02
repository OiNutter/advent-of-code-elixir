defmodule AdventOfCode.Solution.Year2026.Day02 do
  use AdventOfCode.Solution.SharedParse

  @rainbow %{:r => 0, :o => 1, :y => 2, :g => 3, :b => 4, :v => 5}
  @rainbow_length map_size(@rainbow)

  defp get_distance(index, color) do
    new_index = Map.get(@rainbow, color)

    cond do
      index < new_index ->
        new_index - index

      index > new_index ->
        @rainbow_length - index + new_index

      true ->
        @rainbow_length
    end
  end

  defp get_longest_distance([], distance, _index), do: distance

  defp get_longest_distance(program, distance, index) do
    [next_instruction | rest] = program

    start_distance = get_distance(index, next_instruction)

    {new_instruction, max_distance} =
      MapSet.new(rest)
      |> Enum.reduce({next_instruction, start_distance}, fn instruction,
                                                            {current_instruction, distance} ->
        new_distance = get_distance(index, instruction)

        if new_distance > distance do
          {instruction, new_distance}
        else
          {current_instruction, distance}
        end
      end)

    if new_instruction != next_instruction do
      index_to_replace = Enum.find_index(rest, fn c -> c == new_instruction end)

      get_longest_distance(
        List.replace_at(rest, index_to_replace, next_instruction),
        distance + max_distance,
        Map.get(@rainbow, new_instruction)
      )
    else
      get_longest_distance(
        rest,
        distance + max_distance,
        Map.get(@rainbow, new_instruction)
      )
    end
  end

  def parse(input) do
    input
    |> String.trim()
    |> String.to_charlist()
    |> Enum.map(fn c -> String.to_atom(<<c>>) end)
  end

  def part1(input) do
    input
    |> Enum.reduce({0, 0}, fn color, {distance, index} ->
      if Map.has_key?(@rainbow, color) do
        new_index = Map.get(@rainbow, color)

        cond do
          index < new_index ->
            {distance + new_index - index, new_index}

          index > new_index ->
            {distance + (@rainbow_length - index) + new_index, new_index}

          true ->
            {distance + @rainbow_length, index}
        end
      else
        {distance, index}
      end
    end)
    |> elem(0)
  end

  def part2(input) do
    get_longest_distance(input, 0, 0)
  end
end

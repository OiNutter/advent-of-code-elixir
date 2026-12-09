defmodule AdventOfCode.Solution.Year2026.Day08 do
  use AdventOfCode.Solution.SharedParse

  defp char_at(seed, pos, seed_length) when pos < seed_length, do: String.at(seed, pos)

  defp char_at(seed, pos, seed_length) do
    start = div(floor(:math.sqrt(8 * (pos - seed_length) + 1) - 1), 2)
    offset = pos - (seed_length + div(start * (start + 1), 2))
    char_at(seed, 2 * start - offset, seed_length)
  end

  def parse(input) do
    [seed_line, start_line, length_line] = String.split(input, "\n", trim: true)
    seed = seed_line |> String.replace("Seed: ", "")
    password_start = start_line |> String.replace("Password start: ", "") |> String.to_integer()
    length = length_line |> String.replace("Password length: ", "") |> String.to_integer()
    {seed, password_start, length}
  end

  def part1({seed, password_start, length}) do
    seed_length = String.length(seed)
    password_start = password_start

    (password_start - 1)..(password_start - 2 + length)
    |> Enum.map(&char_at(seed, &1, seed_length))
    |> Enum.join()
  end

  def part2({seed, password_start, length}) do
    seed_length = String.length(seed)
    password_start = password_start + 100_000_000_000_000

    (password_start - 1)..(password_start - 2 + length)
    |> Enum.map(&char_at(seed, &1, seed_length))
    |> Enum.join()
  end
end

defmodule AdventOfCode.Solution.Year2026.Day03 do
  use AdventOfCode.Solution.SharedParse

  def parse(input) do
    lines = String.split(input, "\n")
    max_y = length(lines)
    max_x = String.length(Enum.at(lines, 0))

    map =
      lines
      |> Enum.with_index()
      |> Enum.reduce(%{}, fn {line, y}, acc ->
        line
        |> String.to_charlist()
        |> Enum.with_index()
        |> Enum.reduce(acc, fn {char, x}, acc ->
          Map.put(acc, {x, y}, char)
        end)
      end)

    {max_x, max_y, map}
  end

  def part1({max_x, max_y, map}) do
    Range.new(0, max_y - 1)
    |> Enum.reduce(0, fn y, count ->
      Range.new(0, max_x - 1)
      |> Enum.reduce(count, fn x, count ->
        if Map.get(map, {x, y}) == ?# and x < max_x - 1 do
          # found top left, look for top right

          Range.new(x + 1, max_x - 1)
          |> Enum.reduce(count, fn x2, count ->
            if Map.get(map, {x2, y}) == ?# do
              # Found top right, get length and check other squares
              side = x2 - x

              if Map.get(map, {x, y + side}) == ?# and Map.get(map, {x2, y + side}) == ?# do
                count + 1
              else
                count
              end
            else
              count
            end
          end)
        else
          count
        end
      end)
    end)
  end

  def part2({max_x, max_y, map}) do
    Range.new(0, max_y - 1)
    |> Enum.reduce(0, fn y, count ->
      Range.new(0, max_x - 1)
      |> Enum.reduce(count, fn x, count ->
        if Map.get(map, {x, y}) == ?# and x < max_x - 1 do
          # found top left, look for top right

          Range.new(y, max_y - 1)
          |> Enum.reduce(count, fn y2, count ->
            Range.new(x + 1, max_x - 1)
            |> Enum.reduce(count, fn x2, count ->
              if Map.get(map, {x2, y2}) == ?# do
                # Found top right, get length and check other squares
                across = x2 - x
                down = y2 - y

                if Map.get(map, {x - down, y + across}) == ?# and
                     Map.get(map, {x2 - down, y2 + across}) == ?# do
                  count + 1
                else
                  count
                end
              else
                count
              end
            end)
          end)
        else
          count
        end
      end)
    end)
  end
end

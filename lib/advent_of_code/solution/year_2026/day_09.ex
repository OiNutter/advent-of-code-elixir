defmodule AdventOfCode.Solution.Year2026.Day09 do
  use AdventOfCode.Solution.SharedParse

  defp calculate_cost(board) do
    Enum.sum_by(board, fn {{kx, ky}, v} ->
      deltas = v |> Enum.map(fn {x, y} -> {x - kx, y - ky} end) |> Enum.sort()

      secs =
        case deltas do
          # |
          [{0, -1}, {0, 1}] -> 2
          # -
          [{-1, 0}, {1, 0}] -> 3
          # F
          [{0, 1}, {1, 0}] -> 5
          # 7
          [{-1, 0}, {0, 1}] -> 7
          # L
          [{0, -1}, {1, 0}] -> 11
          # J
          [{-1, 0}, {0, -1}] -> 13
          _ -> 0
        end

      secs * (1 + ky + kx * 1000)
    end)
  end

  defp walk_path(start, a, b, board) do
    conns = Map.get(board, b)

    if length(conns) == 2 do
      walk_path(start, b, hd(conns |> List.delete(a)), board)
    else
      Map.update(board, start, [], fn c -> List.delete(c, b) end)
    end
  end

  defp populate_board2(board, check_loops \\ false) do
    updated =
      board
      |> Enum.reduce(board, fn {{x, y}, conns}, acc ->
        if length(conns) == 2 do
          acc
        else
          conns =
            conns
            |> Enum.filter(fn n -> Map.has_key?(acc, n) and {x, y} in Map.get(acc, n) end)

          complete =
            conns
            |> Enum.filter(fn n -> length(Map.get(acc, n, [])) == 2 end)

          conns = if length(complete) == 2, do: complete, else: conns

          updated = Map.put(acc, {x, y}, conns)

          if check_loops and length(complete) == 1 do
            a = {x, y}
            b = hd(complete)

            walk_path(a, a, b, updated)
          else
            updated
          end
        end
      end)

    if updated == board, do: updated, else: populate_board2(updated, check_loops)
  end

  def parse(input) do
    [up, down, left, right] = [{0, -1}, {0, 1}, {-1, 0}, {1, 0}]

    input
    |> String.split("\n", trim: true)
    |> Enum.with_index()
    |> Enum.reduce(%{}, fn {line, y}, acc ->
      line
      |> String.to_charlist()
      |> Enum.with_index()
      |> Enum.reduce(acc, fn {char, x}, acc ->
        Map.put(acc, {x, y}, char)
      end)
    end)
    |> Enum.map(fn {{x, y}, v} ->
      connections =
        case v do
          ?. -> [up, down, left, right]
          ?# -> []
          ?F -> [right, down]
          ?7 -> [left, down]
          ?L -> [up, right]
          ?J -> [up, left]
          ?| -> [up, down]
          ?- -> [left, right]
        end

      {{x, y}, connections |> Enum.map(fn {dx, dy} -> {x + dx, y + dy} end)}
    end)
    |> Enum.into(%{})
  end

  def part1(initial) do
    initial
    |> populate_board2()
    |> calculate_cost()
  end

  def part2(initial) do
    initial
    |> populate_board2(true)
    |> calculate_cost()
  end
end

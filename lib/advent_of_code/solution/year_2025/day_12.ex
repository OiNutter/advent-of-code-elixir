defmodule AdventOfCode.Solution.Year2025.Day12 do
  import Bitwise
  # defp print_grid(grid) do
  #   width = (Map.keys(grid) |> Enum.map(&elem(&1, 0)) |> Enum.max()) + 1
  #   height = (Map.keys(grid) |> Enum.map(&elem(&1, 1)) |> Enum.max()) + 1

  #   for y <- 0..(height - 1) do
  #     row =
  #       for x <- 0..(width - 1) do
  #         Map.get(grid, {x, y}, ".")
  #       end
  #       |> Enum.join()

  #     IO.puts(row)
  #   end

  #   IO.puts("")
  # end

  defp rotate_90(shape) do
    shape
    |> Enum.zip()
    |> Enum.map(&Tuple.to_list/1)
    |> Enum.map(&Enum.reverse/1)
  end

  defp rotate_180(shape), do: shape |> rotate_90() |> rotate_90()
  defp rotate_270(shape), do: shape |> rotate_90() |> rotate_90() |> rotate_90()

  defp precompute_rotations(shapes) do
    Enum.reduce(shapes, %{}, fn shape, acc ->
      Map.put(
        acc,
        shape,
        [shape, rotate_90(shape), rotate_180(shape), rotate_270(shape)]
        |> Enum.uniq()
      )
    end)
  end

  def parse(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.reduce({%{shapes: [], trees: []}, []}, fn line, {config, current} ->
      cond do
        Regex.match?(~r/^\d+\:$/, line) ->
          {Map.update(config, :shapes, [], fn shapes ->
             [Enum.reverse(current) | shapes]
           end), []}

        Regex.match?(~r/^[.#P]+$/, line) ->
          {config, [String.graphemes(line) | current]}

        Regex.match?(~r/^\d+x\d+\:/, line) ->
          [size_str, presents] =
            line
            |> String.split(": ", trim: true)

          [width, height] =
            String.split(size_str, "x", trim: true)
            |> Enum.map(&String.to_integer/1)

          space =
            {0, width, height}

          presents =
            presents
            |> String.split(" ", trim: true)
            |> Enum.map(&String.to_integer/1)

          config =
            Map.update(config, :trees, [], fn trees ->
              [%{space: space, presents: presents} | trees]
            end)
            |> Map.update(:shapes, [], fn shapes ->
              [current | shapes]
            end)

          {config, []}

        true ->
          {config, current}
      end
    end)
    |> elem(0)
  end

  defp shape_to_mask(shape, x, y, width) do
    Enum.reduce(Enum.with_index(shape), 0, fn {row, dy}, acc ->
      Enum.reduce(Enum.with_index(row), acc, fn {cell, dx}, acc2 ->
        if cell == "#" do
          bit = (y + dy) * width + (x + dx)
          Bitwise.bor(acc2, 1 <<< bit)
        else
          acc2
        end
      end)
    end)
  end

  defp solve_tree(%{space: {grid, width, height}, presents: presents}, shapes, rotations) do
    shapes_to_fit =
      presents
      |> Enum.with_index()
      |> Enum.flat_map(fn {count, index} ->
        List.duplicate(Enum.at(shapes, index), count)
      end)

    max_shape_area =
      shapes_to_fit
      |> Enum.map(fn shape ->
        shape
        |> Enum.map(fn row ->
          row
          |> Enum.filter(fn cell -> cell == "#" end)
          |> length()
        end)
        |> Enum.sum()
      end)
      |> Enum.sum()

    if max_shape_area > width * height do
      0
    else
      placements =
        Enum.reduce(shapes_to_fit, %{}, fn shape, acc ->
          Map.put(acc, shape, all_shape_placements(shape, width, height, rotations))
        end)

      case place_all_shapes({grid, width, height}, Enum.with_index(shapes_to_fit), placements) do
        true ->
          1

        false ->
          0
      end
    end
  end

  defp place_all_shapes(grid, shapes, placements) do
    {result, _memo} = do_place(grid, shapes, placements, %{})
    result
  end

  defp do_place(_grid, [], _placements, memo), do: {true, memo}

  defp do_place({grid, width, height}, shapes, placements, memo) do
    key =
      {grid, Enum.map(shapes, fn {_, idx} -> idx end)}

    case Map.get(memo, key) do
      nil ->
        possible_placements =
          placements
          |> Map.get(elem(hd(shapes), 0))
          |> Enum.filter(fn {new_grid, _pos} ->
            can_place?(grid, new_grid)
          end)

        result =
          Enum.find_value(
            possible_placements,
            fn {new_grid, _pos} ->
              {res, new_memo} = do_place({new_grid, width, height}, tl(shapes), placements, memo)
              if res, do: {true, new_memo}, else: nil
            end
          ) || {false, memo}

        {res, new_memo} = result
        {res, Map.put(new_memo, key, res)}

      cached ->
        {cached, memo}
    end
  end

  defp all_shape_placements(shape, width, height, rotations) do
    rotations =
      Map.get(rotations, shape)

    Enum.flat_map(rotations, fn rotation ->
      shape_height = length(rotation)
      shape_width = Enum.max_by(rotation, &length/1) |> length()

      for y <- 0..(height - shape_height),
          x <- 0..(width - shape_width) do
        {shape_to_mask(rotation, x, y, width), {x, y}}
      end
    end)
  end

  defp can_place?(grid, shape_mask), do: Bitwise.band(grid, shape_mask) == 0

  def part1(input) do
    %{shapes: shapes, trees: trees} = parse(input)

    shapes = shapes |> Enum.filter(fn s -> s != [] end) |> Enum.reverse()

    trees
    |> Enum.reverse()
    |> Task.async_stream(
      fn tree ->
        solve_tree(tree, shapes, precompute_rotations(shapes))
      end,
      max_concurrency: System.schedulers_online(),
      timeout: :infinity
    )
    |> Enum.map(fn {:ok, result} -> result end)
    |> Enum.sum()
  end

  def part2(_input) do
  end
end

defmodule AdventOfCode.Solution.Year2026.Day06 do
  use AdventOfCode.Solution.SharedParse
  def strip_edges(grid) when map_size(grid) == 1, do: Map.keys(grid) |> hd()

  def strip_edges(grid) do
    edges =
      grid
      |> Enum.filter(fn {_, v} -> MapSet.size(v) < 4 end)
      |> Enum.map(fn {k, _} -> k end)

    peel(grid, edges)
  end

  def peel(grid, edges) do
    peeled = Map.drop(grid, edges)

    updated =
      peeled
      |> Enum.reduce(peeled, fn {k, v}, acc ->
        Map.put(acc, k, MapSet.filter(v, fn x -> x not in edges end))
      end)

    strip_edges(updated)
  end

  defp find_new_neighbour(graph, node, seen) do
    :graph.out_edges(graph, node)
    |> Enum.map(fn {_, v, _} -> v end)
    |> Enum.reject(&(&1 in seen))
  end

  @spec fill_graph(:graph.graph(), any, any, integer, MapSet.t()) :: :graph.graph()
  defp fill_graph(graph, corner1, corner2, y, seen) do
    path = :graph.get_short_path(graph, corner1, corner2)

    {graph, _} =
      Enum.reduce(path, {graph, 0}, fn node, {g, x} ->
        g = :graph.add_vertex(g, node, {x, y})
        {g, x + 1}
      end)

    seen = MapSet.union(seen, MapSet.new(path))

    case {find_new_neighbour(graph, corner1, seen), find_new_neighbour(graph, corner2, seen)} do
      {[corner1], [corner2]} ->
        fill_graph(graph, corner1, corner2, y + 1, seen)

      {[], []} ->
        graph
    end
  end

  defp multiply_matrices([a0, b0, c0, d0], [a, b, c, d]) do
    [a0 * a + b0 * c, a0 * b + b0 * d, c0 * a + d0 * c, c0 * b + d0 * d]
  end

  defp matrix_transform(g, [a, b, c, d]) do
    transform(g, fn {x, y} ->
      {a * x + b * y, c * x + d * y}
    end)
  end

  defp translate(g, offset) do
    transform(g, &add(&1, offset))
  end

  defp transform(g, f) do
    Enum.reduce(:graph.vertices(g), g, fn v, g ->
      :graph.add_vertex(g, v, f.(:graph.vertex(g, v)))
    end)
  end

  defp add({x0, y0}, {x1, y1}), do: {x0 + x1, y0 + y1}
  defp sub({x0, y0}, {x1, y1}), do: {x0 - x1, y0 - y1}

  def parse(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.reduce(%{}, fn line, acc ->
      [start, connections] = String.split(line, "-")

      connections
      |> String.split(",", trim: true)
      |> Enum.reduce(acc, fn connection, acc ->
        Map.update(acc, start, MapSet.new([connection]), &MapSet.put(&1, connection))
        |> Map.update(connection, MapSet.new([start]), &MapSet.put(&1, start))
      end)
    end)
  end

  def part1(grid) do
    strip_edges(grid)
  end

  def part2(grid) do
    graph =
      grid
      |> Enum.reduce(:graph.new(), fn {id, connections}, g ->
        g = :graph.add_vertex(g, id)

        connections
        |> Enum.reduce(g, fn node, g ->
          g
          |> :graph.add_vertex(node)
          |> :graph.add_edge(id, node)
          |> :graph.add_edge(node, id)
        end)
      end)

    # map = %{
    #   "1" => {11, 20},
    #   "2" => {10, 22},
    #   "3" => {12, 20}
    # }

    map = %{
      "1" => {47, 30},
      "2" => {29, 59},
      "3" => {56, 35}
    }

    [corner1 | corners] =
      Enum.filter(:graph.vertices(graph), fn v -> :graph.out_degree(graph, v) == 2 end)

    path1 = :graph.get_short_path(graph, corner1, hd(corners))
    path2 = :graph.get_short_path(graph, corner1, hd(tl(corners)))
    [path | _] = Enum.sort_by([path1, path2], &length/1)
    corner2 = List.last(path)

    graph = fill_graph(graph, corner1, corner2, 0, MapSet.new())

    rotates = [
      [1, 0, 1, 0],
      [0, -1, 1, 0],
      [-1, 0, 0, -1],
      [0, 1, -1, 0]
    ]

    flips = [
      [1, 0, 1, 0],
      [-1, 0, 0, 1],
      [0, -1, 1, 0]
    ]

    graph =
      for rot <- rotates, flip <- flips do
        multiply_matrices(rot, flip)
      end
      |> Enum.find_value(fn transform ->
        graph = matrix_transform(graph, transform)
        graph = translate(graph, sub(Map.get(map, "1"), :graph.vertex(graph, "1")))

        if :graph.vertex(graph, "2") == Map.get(map, "2") and
             :graph.vertex(graph, "3") == Map.get(map, "3") do
          graph
        end
      end)

    :graph.vertex(graph, "2026", nil) || :graph.vertex(graph, "7")
  end
end

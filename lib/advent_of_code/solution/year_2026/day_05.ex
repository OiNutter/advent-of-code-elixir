defmodule AdventOfCode.Solution.Year2026.Day05 do
  use AdventOfCode.Solution.SharedParse

  defp do_button_press(button, display) do
    cond do
      button == "bksp" ->
        Integer.floor_div(display, 10)

      button == "oct" ->
        Integer.to_string(display, 8) |> String.to_integer()

      String.length(button) == 1 ->
        display * 10 + String.to_integer(button)

      String.starts_with?(button, "*") ->
        display * String.to_integer(String.slice(button, 1..-1//1))

      String.starts_with?(button, "/") ->
        Integer.floor_div(
          display,
          String.to_integer(String.slice(button, 1..-1//1))
        )

      true ->
        digits =
          button
          |> String.split("->")
          |> List.to_tuple()

        display
        |> Integer.to_string()
        |> String.replace(elem(digits, 0), elem(digits, 1))
        |> String.to_integer()
    end
  end

  defp push_button(_button, _buttons, display, 3, seen), do: MapSet.put(seen, display)

  defp push_button(button, buttons, display, presses, seen) do
    display = do_button_press(button, display)

    buttons
    |> Enum.reduce(seen, fn next_button, acc ->
      push_button(next_button, buttons, display, presses + 1, acc)
    end)
  end

  defp push_button(button, buttons, display, seen) do
    new_display = do_button_press(button, display)

    new_display = if new_display >= 10000, do: display, else: new_display

    if !MapSet.member?(seen, new_display) do
      seen = MapSet.put(seen, new_display)

      buttons
      |> Enum.reduce(seen, fn next_button, acc ->
        push_button(next_button, buttons, new_display, acc)
      end)
    else
      seen
    end
  end

  def parse(input) do
    buttons =
      input
      |> String.trim()
      |> String.split(" ", trim: true)
      |> Enum.map(&String.slice(&1, 1..-2//1))

    {buttons, MapSet.new([0])}
  end

  def part1({buttons, seen}) do
    buttons
    |> Enum.reduce(seen, fn button, results ->
      push_button(button, buttons, 0, 0, results)
    end)
    |> Enum.sum()
  end

  def part2({buttons, seen}) do
    buttons
    |> Enum.reduce(seen, fn button, results ->
      push_button(button, buttons, 0, results)
    end)
    |> Enum.sum()
  end
end

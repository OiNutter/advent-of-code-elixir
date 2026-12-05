defmodule AdventOfCode.Solution.Year2026.Day05 do
  defp do_button_press(button, display) do
    cond do
      button == "bksp" ->
        if String.length(display) > 1, do: String.slice(display, 0..-2//1), else: "0"

      button == "oct" ->
        String.to_integer(display) |> Integer.to_string(8)

      Regex.match?(~r/^[0-9]$/, button) ->
        if display == "0", do: button, else: display <> button

      Regex.match?(~r/^\*[0-9]$/, button) ->
        Integer.to_string(
          String.to_integer(display) * String.to_integer(String.slice(button, 1..-1//1))
        )

      Regex.match?(~r/^\/[0-9]$/, button) ->
        Integer.to_string(
          Integer.floor_div(
            String.to_integer(display),
            String.to_integer(String.slice(button, 1..-1//1))
          )
        )

      Regex.match?(~r/^[0-9]->[0-9]$/, button) ->
        digits =
          ~r/[0-9]/
          |> Regex.scan(button)
          |> Enum.map(fn group -> Enum.at(group, 0) end)
          |> List.to_tuple()

        display |> String.replace(elem(digits, 0), elem(digits, 1))
    end
  end

  defp push_button(_button, _buttons, display, 3), do: display

  defp push_button(button, buttons, display, presses) do
    display = do_button_press(button, display)

    buttons
    |> Enum.reduce([], fn next_button, acc ->
      [push_button(next_button, buttons, display, presses + 1) | acc]
    end)
  end

  defp push_button2(button, buttons, display, presses, seen) do
    new_display = do_button_press(button, display)

    new_display = if String.length(new_display) > 4, do: display, else: new_display

    if !MapSet.member?(seen, new_display) do
      seen = MapSet.put(seen, new_display)

      buttons
      |> Enum.reduce(seen, fn next_button, acc ->
        push_button2(next_button, buttons, new_display, presses + 1, acc)
      end)
    else
      seen
    end
  end

  def part1(input) do
    buttons =
      ~r/(\[(oct|bksp|(?:\*|\/)?[0-9]|[0-9]->[0-9])\])+/
      |> Regex.scan(input)
      |> Enum.map(fn group -> group |> Enum.at(2) end)

    buttons
    |> Enum.reduce([], fn button, results ->
      [push_button(button, buttons, "0", 0) | results]
    end)
    |> List.flatten()
    |> MapSet.new()
    |> Enum.sum_by(&String.to_integer/1)
  end

  def part2(input) do
    buttons =
      ~r/(\[(oct|bksp|(?:\*|\/)?[0-9]|[0-9]->[0-9])\])+/
      |> Regex.scan(input)
      |> Enum.map(fn group -> group |> Enum.at(2) end)

    seen = MapSet.new(["0"])

    buttons
    |> Enum.reduce(seen, fn button, results ->
      push_button2(button, buttons, "0", 0, results)
    end)
    |> Enum.sum_by(&String.to_integer/1)
  end
end

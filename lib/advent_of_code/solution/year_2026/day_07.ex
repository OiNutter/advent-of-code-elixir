defmodule AdventOfCode.Solution.Year2026.Day07 do
  require Zee3

  def handle_instruction(id, instructions, locations) do
    instruction = Map.get(instructions, id, "")

    IO.puts("id: #{id}, instr: #{instruction}")

    cond do
      String.starts_with?(instruction, "at") ->
        [x, y] =
          ~r/at (?<x>\d+),(?<y>\d+)/
          |> Regex.run(instruction, capture: :all_but_first)
          |> Enum.map(&String.to_integer/1)

        Map.put(locations, id, {x, y})

      String.starts_with?(instruction, "between") ->
        [id1, id2] =
          ~r/between (\w+) and (\w+)/
          |> Regex.run(instruction, capture: :all_but_first)

        locations =
          if Map.has_key?(locations, id1) do
            locations
          else
            handle_instruction(id1, instructions, locations)
          end

        locations =
          if Map.has_key?(locations, id2) do
            locations
          else
            handle_instruction(id2, instructions, locations)
          end

        if Map.has_key?(locations, id1) and Map.has_key?(locations, id2) do
          {x1, y1} = Map.get(locations, id1)
          {x2, y2} = Map.get(locations, id2)
          Map.put(locations, id, {round((x1 + x2) / 2), round((y1 + y2) / 2)})
        else
          locations
        end

      Regex.match?(~r/(\+|\-)(\d+),(\+|\-)(\d+) from (\w+)/, instruction) ->
        [dx, dy, id2] =
          ~r/((?:\+|\-)(?:\d+)),((?:\+|\-)(?:\d+)) from (\w+)/
          |> Regex.run(instruction, capture: :all_but_first)

        locations =
          if Map.has_key?(locations, id2) do
            locations
          else
            handle_instruction(id2, instructions, locations)
          end

        if Map.has_key?(locations, id2) do
          {x, y} = Map.get(locations, id2)
          Map.put(locations, id, {x + String.to_integer(dx), y + String.to_integer(dy)})
        else
          locations
        end

      true ->
        locations
    end
  end

  def part1(input) do
    instructions =
      input
      |> String.split("\n", trim: true)
      |> Enum.reduce(%{}, fn line, acc ->
        [id, instruction] = String.split(line, " is ", trim: true)
        Map.put(acc, id, instruction)
      end)

    handle_instruction("SHOVEL", instructions, %{})
    |> Map.get("SHOVEL")
  end

  def part2(input) do
    {:ok, solver} = Zee3.start_solver()

    {:sat, model} =
      Zee3.program solver do
        input
        |> String.split("\n", trim: true)
        |> Enum.reduce(%{}, fn line, consts ->
          case String.split(line, " ", trim: true) do
            [a, "is", "at", xy] ->
              [x, y] = String.split(xy, ",")

              consts =
                if !Map.has_key?(consts, a) do
                  a_re = declare_const("#{a}_re", Sort.real())
                  a_im = declare_const("#{a}_im", Sort.real())
                  Map.put(consts, a, {a_re, a_im})
                else
                  consts
                end

              {a_re, a_im} = consts[a]
              assert a_re == to_real(String.to_integer(x))
              assert a_im == to_real(String.to_integer(y))

              consts

            [a, "is", d, "from", b] ->
              consts =
                if !Map.has_key?(consts, a) do
                  a_re = declare_const("#{a}_re", Sort.real())
                  a_im = declare_const("#{a}_im", Sort.real())
                  Map.put(consts, a, {a_re, a_im})
                else
                  consts
                end

              {a_re, a_im} = consts[a]

              consts =
                if !Map.has_key?(consts, b) do
                  b_re = declare_const("#{b}_re", Sort.real())
                  b_im = declare_const("#{b}_im", Sort.real())
                  Map.put(consts, b, {b_re, b_im})
                else
                  consts
                end

              {b_re, b_im} = consts[b]
              [x, y] = String.split(d, ",")
              assert a_re - b_re == to_real(String.to_integer(x))
              assert a_im - b_im == to_real(String.to_integer(y))

              consts

            [a, "is", "between", b, "and", c] ->
              consts =
                if !Map.has_key?(consts, a) do
                  a_re = declare_const("#{a}_re", Sort.real())
                  a_im = declare_const("#{a}_im", Sort.real())
                  Map.put(consts, a, {a_re, a_im})
                else
                  consts
                end

              {a_re, a_im} = consts[a]

              consts =
                if Map.has_key?(consts, b),
                  do: consts,
                  else:
                    Map.put(
                      consts,
                      b,
                      {declare_const("#{b}_re", Sort.real()),
                       declare_const("#{b}_im", Sort.real())}
                    )

              {b_re, b_im} = consts[b]

              consts =
                if Map.has_key?(consts, c),
                  do: consts,
                  else:
                    Map.put(
                      consts,
                      c,
                      {declare_const("#{c}_re", Sort.real()),
                       declare_const("#{c}_im", Sort.real())}
                    )

              {c_re, c_im} = consts[c]
              assert a_re - b_re / to_real(2) - c_re / to_real(2) == to_real(0)
              assert a_im - b_im / to_real(2) - c_im / to_real(2) == to_real(0)

              consts
          end
        end)

        check_sat_and_get_model!()
      end

    # Extract SHOVEL coordinates from the model
    # The model is a map with keys like "SHOVEL_re" and "SHOVEL_im"
    x_re = model["X_re"]
    x_im = model["X_im"]

    {round(x_re), round(x_im)}
  end
end

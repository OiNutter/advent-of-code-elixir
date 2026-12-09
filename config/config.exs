import Config

config :zee3, z3_executable: "z3"

config :elixir, :time_zone_database, Tz.TimeZoneDatabase

config :advent_of_code, AdventOfCode.Input,
  # allow_network?: true,
  session_cookie: System.get_env("ADVENT_OF_CODE_SESSION_COOKIE"),
  cache_dir: "inputs"

# If you don't like environment variables, put your cookie in
# a `config/secrets.exs` file like this:
#
# config :advent_of_code, AdventOfCode.Input,
#   allow_network?: true,
#   session_cookie: "..."

try do
  import_config "secrets.exs"
rescue
  _ -> :ok
end

defmodule Jido.Chat.Signal do
  @moduledoc "Signal adapter package for `Jido.Chat` using `signal-cli`."

  alias Jido.Chat.Signal.Adapter

  @doc "Returns the canonical Signal adapter module."
  @spec adapter() :: module()
  def adapter, do: Adapter

  @doc "Returns the incoming facts normalized by Signal."
  @spec event_definitions() :: [module()]
  defdelegate event_definitions, to: Adapter
end

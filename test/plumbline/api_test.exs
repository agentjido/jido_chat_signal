# Plumbline requires Elixir 1.20. Older test lanes do not load it, so these
# contracts compile to nothing there and run only where Plumbline is available.
unless Code.ensure_loaded?(Plumbline.APICase) do
  defmodule Plumbline.APICase do
    @moduledoc false
    defmacro __using__(_opts), do: quote(do: import(Plumbline.APICase))
    defmacro public_api(_module, _block), do: nil
    defmacro internal(_module), do: nil
  end
end

defmodule Jido.Chat.Signal.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jido.Chat.Signal do
    @spec adapter() :: module()
    @spec event_definitions() :: [module()]
  end

  public_api Jido.Chat.Signal.Adapter do
  end

  public_api Jido.Chat.Signal.Source do
  end

  public_api Jido.Chat.Signal.Transport do
    @callback receive_messages(String.t() | nil, keyword()) ::
                {:ok, [map()]} | {:error, term()}
    @callback send_message(String.t() | nil, String.t(), String.t(), keyword()) ::
                {:ok, map()} | {:error, term()}
    @optional_callbacks receive_messages: 2
  end

  public_api Jido.Chat.Signal.Transport.CliClient do
    @function receive_messages: 1
    @spec receive_messages(String.t() | nil, keyword()) :: {:ok, [map()]} | {:error, term()}
  end

  public_api Jido.Chat.Signal.Transport.JsonRpcClient do
  end

  internal(Jido.Chat.Signal.AttachmentRef)
  internal(Jido.Chat.Signal.Normalizer)
  internal(Jido.Chat.Signal.Operations)
end

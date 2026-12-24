# Jido Chat Signal

[![Hex.pm](https://img.shields.io/hexpm/v/jido_chat_signal.svg)](https://hex.pm/packages/jido_chat_signal)
[![Hex Docs](https://img.shields.io/badge/hex-docs-lightgreen.svg)](https://hexdocs.pm/jido_chat_signal/)
[![CI](https://github.com/agentjido/jido_chat_signal/actions/workflows/ci.yml/badge.svg)](https://github.com/agentjido/jido_chat_signal/actions/workflows/ci.yml)
[![License](https://img.shields.io/hexpm/l/jido_chat_signal.svg)](https://github.com/agentjido/jido_chat_signal/blob/main/LICENSE)
[![Website](https://img.shields.io/badge/website-jido.run-0f172a.svg)](https://jido.run)
[![Ecosystem](https://img.shields.io/badge/ecosystem-jido.run-0ea5e9.svg)](https://jido.run/ecosystem)
[![Discord](https://img.shields.io/badge/discord-join-5865F2.svg?logo=discord&logoColor=white)](https://jido.run/discord)

`jido_chat_signal` adapts Signal messages to the current Jido Chat V3 Signal,
adapter, and polling Source contracts through `signal-cli`.

## V3 status

`main` holds the Jido Chat V3 adapter. The published 1.x package is tagged
`v1.0.0`. In dev and test, this package pins Jido Chat V3 commit `c0e1cf3`
from GitHub; set `JIDO_CHAT_PATH` to use a local checkout instead. Later Jido
Chat V3 commits include this adapter's modules, so do not combine them with
this package. Publication must select the released Jido Chat V3 Hex package
and repeat all package checks.

## Installation

Until the V3 release, depend on `main` and the pinned Jido Chat core.

```elixir
{:jido_chat_signal, github: "agentjido/jido_chat_signal", branch: "main"},
{:jido_chat, github: "agentjido/jido_chat", ref: "c0e1cf36e3ae3ca205427f8aa992951458915425", override: true}
```

The default JSON-RPC transport needs a `signal-cli` daemon for an account that
is already registered or linked with `signal-cli`. Start it in manual receive
mode so the polling Source drains messages:

```sh
signal-cli -a +15555550101 daemon --http=127.0.0.1:8080 --receive-mode manual --no-receive-stdout
```

## Client and operations

Create an immutable client. Store the Signal account identity in
`credentials`. Store endpoint, executable, and transport policy in `config`.

```elixir
client = Jido.Chat.Client.new!(Jido.Chat.Signal.Adapter,
  id: "support-signal",
  credentials: %{account: System.get_env("SIGNAL_ACCOUNT")},
  config: [endpoint: System.get_env("SIGNAL_RPC_ENDPOINT")]
)

{:ok, result} = Jido.Chat.send_text(client, "+15555550100", "Hello from Jido")
message_id = result.data["result"]["id"]
```

The client uses `Jido.Chat.Signal.Transport.JsonRpcClient` unless you pass
`transport:`. To run the local `signal-cli` executable for each call instead,
select the CLI transport. Only the CLI transport reads `:executable` and
`:config_path`; only the JSON-RPC transport reads `:endpoint`.

```elixir
cli_client = Jido.Chat.Client.new!(Jido.Chat.Signal.Adapter,
  id: "support-signal-cli",
  transport: Jido.Chat.Signal.Transport.CliClient,
  credentials: %{account: System.get_env("SIGNAL_ACCOUNT")},
  config: [executable: System.get_env("SIGNAL_CLI_PATH") || "signal-cli"]
)
```

A Signal quote names the original author, not the room. A Chat request carries
no author, so a group reply with `reply_to_id` is sent without a quote. A
direct reply quotes the other person. Direct transport calls can pass
`quote_author:`.

The current native operations are `send_message` and `send_file`. All other
core operations are explicitly unsupported and stop before provider I/O.

## Inbound polling

`Jido.Chat.Signal.Source` is a receive-only polling Source for the shared Jido
Chat Sensor. It supports both the CLI and JSON-RPC transports. The Source passes
the account as a distinct private argument and passes only client config and
polling policy in the option list.

Start it with the core Sensor. The Sensor passes `options` to the Source:

```elixir
{:ok, sensor} = Jido.Chat.Sensor.start_link(
  client: client,
  source: Jido.Chat.Signal.Source,
  emit: "jido.chat.**",
  options: [poll_interval_ms: 2_000, receive_timeout_s: 5, max_messages: 50],
  dispatch: {:pid, target: self()}
)
```

| Option | Where | Effect |
| --- | --- | --- |
| `:poll_interval_ms` | Sensor `options` only | Delay between reads, default 1,000 |
| `:receive_timeout_s` | Sensor `options` or `Client.config` | Receive wait; the CLI transport defaults to 1 |
| `:max_messages` | Sensor `options` or `Client.config` | Most envelopes per receive |
| `:http_receive_timeout_ms` | Sensor `options` or `Client.config` | JSON-RPC HTTP timeout for receive |
| `:ignore_attachments`, `:ignore_stories`, `:ignore_avatars`, `:ignore_stickers`, `:send_read_receipts` | Sensor `options` or `Client.config` | CLI receive flags |

The Source normalizes complete receive batches into ordered
`MessageReceived` and `NormalizationFailed` Signals. Its key includes the
transport, account, endpoint, executable, and CLI config path so separate
provider identities do not share a polling process.

Jido Chat core owns the managed Sensor, Rooms, provider declarations, bridges,
storage, and application Signal Bus. This package starts no managed process
tree by itself.

## Transport choices

- `Jido.Chat.Signal.Transport.JsonRpcClient` uses a `signal-cli daemon --http`
  endpoint.
- `Jido.Chat.Signal.Transport.CliClient` runs one local `signal-cli` command
  for each send or receive request.

Signal does not provide an official bot API. Protect account files and local
daemon endpoints. Do not put account identity or raw provider data in Signal
payloads or logs.

## Checks

Run `mix test`, `mix test.contracts`, and `mix quality`. Live tests stay tagged
`:live` and excluded by default. They run only when `RUN_LIVE_SIGNAL_TESTS` and
the required local signal-cli values are set.

See `docs/v3-upgrade-validation.md` for current local evidence.

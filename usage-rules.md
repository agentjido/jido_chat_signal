# LLM Usage Rules for Jido Chat Signal

`jido_chat_signal` adapts Signal through `signal-cli`.

## Rules

- Do not assume an official Signal bot API exists.
- Keep the Signal account in `Client.credentials`. Keep endpoint, executable,
  CLI config path, and receive limits in `Client.config`. Pass
  `:poll_interval_ms` in the Sensor `options`; the Source ignores it in
  `Client.config`.
- Select `Jido.Chat.Signal.Transport.CliClient` with `transport:` on the
  client to use the CLI. JSON-RPC is the default.
- Keep `signal-cli` account files and local daemon endpoints out of logs.
- Keep managed Sensor, Room, bridge, storage, and provider runtime ownership in
  Jido Chat core.
- Live tests must stay opt-in with `RUN_LIVE_SIGNAL_TESTS`.

# shellcheck shell=sh
# Linux-only aliases. Enhanced commands are opt-in when the tool exists.

if df_has_cmd ss; then
  alias ports='ss -tulnp'
  df_command_register 'ports|alias|linux|iproute2|list listening sockets (ss -tulnp)'
fi

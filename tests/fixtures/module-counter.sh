#!/bin/sh
# Fixture module: increments a counter file once per load.
_df_n=0
if [ -f "$DF_COUNTER_FILE" ]; then
  _df_n=$(cat "$DF_COUNTER_FILE")
fi
_df_n=$((_df_n + 1))
printf '%s\n' "$_df_n" > "$DF_COUNTER_FILE"

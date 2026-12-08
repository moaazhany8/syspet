#!/usr/bin/env bash
# Purpose: print the model comparison table (MAE per model per metric) from OUR history.
#          This is the evidence for "why does this model fit your data" in the discussion.
exec bash "$(dirname "${BASH_SOURCE[0]}")/brain.sh" --backtest

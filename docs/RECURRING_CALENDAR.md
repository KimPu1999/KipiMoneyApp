# Recurring Calendar

The recurring occurrence table stores local calendar dates as midnight timestamps. Monthly anchors use the last valid day of the target month when the original day is unavailable, while retaining the original anchor for later months. Occurrence generation is capped at 120 iterations per plan per invocation.

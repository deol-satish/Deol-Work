# Atlas IoT Tag Vehicles Poller

A one-off Python notebook that polled the Atlas IoT Tag vehicles API and logged every response to a file. This work is archived and no longer in use.

Notebook: [atlas-vehicles-poller.ipynb](atlas-vehicles-poller.ipynb) (the hard-coded bearer token is replaced with `<redacted>`).

## What it does

- Calls `GET https://atlas.iottag.com.au/api/v5/vehicles?start_time=2026-02-01 09:35:00` (the start time is URL-encoded).
- Authenticates with `Authorization: Bearer <token>`, read from the `ATLAS_BEARER_TOKEN` environment variable via a `.env` file (`python-dotenv`). The original also overrode it with a hard-coded token, which is redacted here.
- Sends `Accept: application/json` and `User-Agent: atlas-poller/1.0`.
- Polls every 60 seconds (`POLL_INTERVAL_SECONDS`), with a 30-second request timeout.
- Appends one JSON line per call to `vehicles_responses.jsonl`: `fetched_at_utc`, `url`, `status_code`, `ok`, and `data` (parsed JSON) or `data_raw` (text); network failures are recorded with `ok: false` and `error`.
- Stops cleanly on Ctrl+C or SIGTERM.

The saved output shows it ran on 2 Feb 2026 from 02:05 UTC, getting HTTP 200 every minute.

## Running it

```bash
pip install requests python-dotenv
echo "ATLAS_BEARER_TOKEN=<token>" > .env
```

Remove the hard-coded `token = "<redacted>"` line so the value from `.env` is used, then run the cell.

# NetStar GPS Tag Polling Trial (February 2026)

A short trial (6-8 February 2026) that polled the NetStar / MySmartObject open API for the location of one GPS tag every minute, saved the responses to JSON, and plotted the route and update frequency with folium. Rewritten from `Misc/NetStar/` (three notebooks, four JSON captures, three route maps and a saved token response).

## What it was for

Onsite was assessing NetStar tracking tags for equipment. The question was how fresh the location data is: how often the tag reports a new GPS fix and how far behind the API is when you poll it.

## The API

- **Base URL:** `https://mso.mysmartobject.com/openapi/route/rest/` (HTTP GET, query-string parameters).
- **Common parameters:** `app_key`, `sign_method=md5`, `v=0.9`, `format=json`, `user_id`, `user_pwd_md5` (MD5 of the account password), `expires_in=7200`, `timestamp` (UTC `yyyy-MM-dd HH:mm:ss`).
- **Account:** `john@onsiterental.com.au` (Onsite's NetStar account). The app key and the password hash are kept in the password manager, not here.
- **Get a token:** `method=mso.oauth.token.get` returns:

  ```json
  {
    "code": 0,
    "message": "success",
    "result": {
      "appKey": "<redacted>",
      "account": "john@onsiterental.com.au",
      "accessToken": "<redacted>",
      "refreshToken": "<redacted>",
      "expiresIn": 7200,
      "time": "2026-02-06 00:28:43"
    }
  }
  ```

  Tokens last 7200 s (2 hours).
- **Get location:** `method=mso.device.location.get` plus `access_token`, `target` (the account) and `imeis` (comma-separated). The tag used was IMEI `780901807246278`, device name `TAG705-46278`.
- **Location result fields:** `imei`, `deviceName`, `icon`, `status`, `posType` (always `BEACON` in the trial), `lat`, `lng`, `gpsTime` (UTC), `electQuantity` (battery %, 94.6-94.8 during the trial), `activationFlag`, `expireFlag`, and several nulls (`speed`, `direction`, `hbTime`, `locDesc`, `geofence`).

## The notebooks

All three ran in a local `onsiteiot` conda kernel and need `requests` and `folium`.

| Notebook | What it does |
|---|---|
| [netstar-script.ipynb](netstar-script.ipynb) | First version. Cell 0 polls `mso.device.location.get` every 60 s with a hand-pasted access token and appends `{polled_at_utc, response}` to a JSON file. Cell 1 loads the JSON, computes per-point lag (poll time minus `gpsTime`), haversine distance and speed between points, poll/GPS interval stats, and writes a folium map with a polyline and a marker per point. Cell 2 computes the median time between distinct `gpsTime` values. Cell 3 lists distinct `gpsTime` values with minutes between them. |
| [netstar-auto-token.ipynb](netstar-auto-token.ipynb) | Second version. Fetches a token with `mso.oauth.token.get`, refreshes it 60 s before expiry (or when the location call returns a token/expired error), polls every 60 s and appends `{polled_at_utc, token_info, location_response}`. |
| [draw-map.ipynb](draw-map.ipynb) | Analysis for the auto-token captures (key `location_response` instead of `response`): the same lag/distance/map code, plus the distinct-`gpsTime` listing in UTC and in AEST (UTC+11). |

The copies here have the app key, password hash and access tokens replaced by `<redacted>`, including inside error output that echoed the request URL. To run them again, put the values back from the password manager.

## Captures and findings

| Capture | Polled (UTC) | Rows | Distinct fixes | Kept? |
|---|---|---|---|---|
| `device_locations.json` + `device_route_map.html` | 6 Feb 01:29 - 7 Feb 22:52 (manual token, with gaps) | 52 | 7 | Dropped - superseded by capture 2 |
| `device_locations1.json` | 6 Feb 06:58 - 07:07 | 9 | 2 | Dropped - 9 minutes, no map |
| `device_locations2.json` + `device_route_map2.html` | 8 Feb 04:54 - 10:26 (auto token) | 185 | 15 | **Kept** - longest continuous run with the most fixes |
| `device_locations3.json` + `device_route_map3.html` | 8 Feb 21:49 - 23:49 (auto token) | 118 | 8 | Dropped - shorter run, same shape as capture 2 |

The dropped files differ from the kept pair only in time window; the code that produced them is in the notebooks. [device_locations2.json](device_locations2.json) (token values redacted) and [device_route_map2.html](device_route_map2.html) (open in a browser; markers show device, IMEI, poll time, `gpsTime`, lag and position) are the representative pair.

What the data showed:

- **The tag does not report every minute.** Polling every 60 s mostly returns the same fix: 185 polls in capture 2 gave only 15 distinct fixes. In the first capture the median time between new fixes was **868 s (about 14.5 min)**. In capture 2 fixes came every **5-7 minutes** in active stretches, with gaps of 35-68 minutes in between. Capture 3 had gaps of up to 2 hours.
- **Lag:** median age of the position at poll time was about 11 minutes in the first capture (660 s), 33 minutes in capture 2 (1972 s) and 24 minutes in capture 3; the worst case was just over 2 hours.
- **Position type** was always `BEACON`, not GPS; speed and direction were never populated.
- **Practical upshot:** polling more often than every ~5 minutes buys nothing; the data suits "where is the asset today" rather than live tracking.

## Related

A similar polling notebook for another tag vendor is in [../atlas-iot-tag/](../atlas-iot-tag/).

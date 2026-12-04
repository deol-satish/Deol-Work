# Finance Desk Map

This is a 3D map of the Onsite Live finance desk (Accounts Payable and Accounts Receivable), traced from the code on 4 December 2026.

## What it was built from

- **Repository:** Onsitelive (Kofax worktree)
- **Branch:** kofax-reviewed-rules
- **Commit:** a8f2b0eb5, dated 3 December 2026
- **Detail:** see `source.json`

All 86 endpoints of the finance API are on the map: 85 controller actions plus `/health`. The audit checked them against the source and against the page, and every one is there.

## The files

| File | What it is |
|---|---|
| `Finance Desk Map - hands.html` | Open it in Chrome or Edge to use the map. The **Hands** button turns on two-hand webcam control. |
| `Finance Desk Map.html` | The same map without the Hands button. This is the version published as an Artifact: https://claude.ai/artifact/NpUC5A2nKL2TZQ4rJ1NuDn |
| `project/` | The map's data. Edit these files and rebuild to change the map. |
| `endpoints-extracted.json` | The endpoint list exactly as the extractor produced it. |

Both pages load three.js, fonts and the hand tracker from public CDNs. They need an internet connection to draw the model.

## Hands

1. Open `Finance Desk Map - hands.html` from disk in Chrome or Edge.
2. Press **Hands: off**.
3. Allow the camera.

Everything is done with one hand:

- **Fist:** move your hand to turn the model.
- **Thumb and index finger, with the other three folded:** spread them apart to zoom in, close them to zoom out. This works like a phone.
- **Two fingers up (index and middle):** move your hand to slide the model.
- **Open hand:** let go. Hold it still for a second to show everything.

A shape has to hold for about a tenth of a second before it takes over, so passing between shapes does not jerk the model.

While zooming, closing your fingers all the way still counts as zooming. Open your hand to switch to another gesture.

To swap the zoom direction, set `ZOOM_IN_WHEN_SPREAD` to `false` in the skill's `assets/hands.js` and rebuild.

Tracking runs in the browser through MediaPipe. No video leaves the machine. An Artifact cannot use the camera, so this works only in the standalone file.

## Rebuild

Run these from the Kofax repository, `.claude/skills/system-map-3d`. Point `--project` at this folder's `project`.

```powershell
python scripts/build_map.py --project "<this folder>/project" --out "<this folder>/Finance Desk Map - hands.html" --standalone --hands
```

```powershell
python scripts/build_map.py --project "<this folder>/project" --out "<this folder>/Finance Desk Map.html" --standalone
```

```powershell
node scripts/check_map.js "<this folder>/Finance Desk Map - hands.html"
```

The `--hands` option exists only in the uncommitted skill changes in the Kofax worktree, as of 4 December 2026.

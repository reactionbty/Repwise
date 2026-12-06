# Repwise

A mobile-first, installable workout tracker for a four-day dumbbell + bodyweight split followed by one recovery day.

## Features
- Apple-inspired light interface with dark and system appearance options
- Per-set load, reps and completion tracking
- Saved workout drafts and completed-session history
- 60 / 90 / 120-second rest timer
- Body-weight log and trend chart
- Goal-weight tracking
- JSON backup export and restore
- Offline app shell through a service worker
- Progressive Web App manifest and Android home-screen installation

## GitHub Pages
1. Open **Settings → Pages**.
2. Under **Build and deployment**, choose **Deploy from a branch**.
3. Select branch **main** and folder **/(root)**, then Save.
4. Wait for the Pages deployment to finish.
5. Open the published HTTPS URL in Chrome on Android and use **Install app** or **Add to Home screen**.

This is a static app: no build step, backend or server-side secrets are required.

## Data and privacy
Workout logs, settings and weigh-ins are stored in browser local storage on this device. Export a backup before changing browsers or clearing site data. There is no account or cloud sync.

## Training note
Suggested loads are starting estimates, not prescriptions. Use a load that allows controlled reps and stop any movement that causes pain.

## Deployment
The published site is served from the `main` branch root. A new commit triggers the GitHub Pages branch deployment.

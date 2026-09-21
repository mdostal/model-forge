# Timebox Puck — V1

A desk puck that shows your current time-block as a depleting ring of color. See the full build spec (BOM, staged plan, architecture) in the "Timebox Puck — Build Spec" and "Timebox Cube — Project" artifacts — this folder is the actual code, not the plan.

## The one rule

The ESP32 only renders. It never talks to Google Calendar or an LLM directly — it polls a tiny local service for a plain JSON array of blocks. That split is why this is a weekend build instead of a month fighting OAuth on a microcontroller.

```
service/today.js  →  GET /today  →  ESP32 polls every 60s  →  ring paints + depletes
```

## Folders

- `firmware/timebox_puck/timebox_puck.ino` — the Arduino sketch. WiFi connect, poll `/today`, find the current block by clock, paint + deplete the ring, button = next block.
- `service/today.js` — the V1 service stub. Serves a **hardcoded** JSON array of today's blocks — no Calendar OAuth yet (that's V3, see the Timebox Cube spec). Real enough to develop and test the firmware against right now.

## Wiring (V1 — button + ring only, no screen yet)

| ESP32 pin | Connects to |
|---|---|
| 3.3V | Ring VCC (see note below), button leg A |
| GND | Ring GND, button leg B (through the board's internal pulldown — see firmware) |
| GPIO 5 | WS2812B ring DIN |
| GPIO 4 | Button signal (INPUT_PULLUP, button pulls to GND when pressed) |

**Power note:** a 24-LED WS2812B ring at full white/full brightness can pull ~1.4A at 5V — more than a dev board's onboard 3.3V/5V rail should sag under casually. For V1 bring-up on a breadboard this is fine at low brightness (the firmware defaults to a conservative brightness), but if colors flicker or the board browns out, power the ring's 5V/GND directly from the board's VIN/5V pin (not through the 3.3V rail) and keep grounds common.

## First run

1. Open `firmware/timebox_puck/timebox_puck.ino` in Arduino IDE (or PlatformIO).
2. Install libraries: `Adafruit NeoPixel`, `ArduinoJson` (both via Library Manager).
3. Edit the `WIFI_SSID` / `WIFI_PASSWORD` and `SERVICE_HOST` constants at the top of the sketch.
4. Run `node service/today.js` on your machine (needs Node.js; no dependencies beyond the built-in `http` module).
5. Find your machine's LAN IP (`ipconfig getifaddr en0` on macOS) and put that in `SERVICE_HOST`.
6. Flash the ESP32, open the Serial Monitor at 115200 baud to watch it connect and poll.

## Status

- [x] Firmware sketch written (this commit)
- [x] Service stub written (this commit)
- [ ] Wired on a breadboard and verified against real hardware — do this next, before anything else gets added
- [ ] V2: rotary encoder, round LCD, 3D-printed shell
- [ ] V3: real Google Calendar OAuth + LLM label/color pass in the service

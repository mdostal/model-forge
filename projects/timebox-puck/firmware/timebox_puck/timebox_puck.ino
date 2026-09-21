// Timebox Puck — V1 firmware
//
// The ESP32 only renders. It polls a tiny local service for a plain
// JSON array of today's blocks and paints/depletes a WS2812 ring
// accordingly. No Calendar OAuth, no LLM calls, no NVS-stored secrets
// beyond WiFi creds — that split is the whole point of the "one rule"
// in the build spec: keep anything slow/complicated off the chip.
//
// Expected service response (GET http://SERVICE_HOST:SERVICE_PORT/today):
//   [
//     {"start":"09:00","end":"10:30","label":"Deep Work","color":"#3a6ea5"},
//     {"start":"10:30","end":"11:00","label":"Calls","color":"#c08a2e"},
//     ...
//   ]
// start/end are 24h "HH:MM" in the puck's local time (set via NTP below).
//
// Libraries needed (Arduino Library Manager): "Adafruit NeoPixel", "ArduinoJson" (v6 or v7).

#include <WiFi.h>
#include <HTTPClient.h>
#include <ArduinoJson.h>
#include <Adafruit_NeoPixel.h>
#include <time.h>

// ---- Config: edit these for your network ----
const char *WIFI_SSID     = "YOUR_WIFI_SSID";
const char *WIFI_PASSWORD = "YOUR_WIFI_PASSWORD";
const char *SERVICE_HOST  = "192.168.1.100"; // your machine's LAN IP running service/today.js
const uint16_t SERVICE_PORT = 3000;
const char *SERVICE_PATH  = "/today";

// NTP: needed so the puck knows real wall-clock time to find the
// current block. Set GMT_OFFSET_SEC for your timezone (e.g. US
// Central Standard = -21600; adjust for daylight saving yourself,
// or switch to a DST-aware TZ string later — not needed for V1).
const long GMT_OFFSET_SEC = -21600;
const int DST_OFFSET_SEC  = 3600;
const char *NTP_SERVER    = "pool.ntp.org";

// ---- Hardware ----
#define RING_PIN     5
#define RING_COUNT   24
#define BUTTON_PIN   4
#define RING_BRIGHTNESS 60 // 0-255; conservative default, see README power note

Adafruit_NeoPixel ring(RING_COUNT, RING_PIN, NEO_GRB + NEO_KHZ800);

// ---- State ----
struct Block {
  int startMin; // minutes since midnight
  int endMin;
  String label;
  uint32_t color; // packed 0x00RRGGBB
};

Block blocks[32];
int numBlocks = 0;
unsigned long lastPollMs = 0;
const unsigned long POLL_INTERVAL_MS = 60UL * 1000UL;

int manualOverrideIndex = -1; // -1 = clock-driven; else force this block index
bool lastButtonState = HIGH;
unsigned long lastButtonChangeMs = 0;
const unsigned long DEBOUNCE_MS = 40;

// ---- Helpers ----

// Parses "HH:MM" into minutes since midnight. Returns -1 on bad input.
int parseHHMM(const char *s) {
  if (!s || strlen(s) < 4) return -1;
  int h = (s[0] - '0') * 10 + (s[1] - '0');
  int m = (s[3] - '0') * 10 + (s[4] - '0');
  if (h < 0 || h > 23 || m < 0 || m > 59) return -1;
  return h * 60 + m;
}

// Parses "#RRGGBB" into a packed 0x00RRGGBB value.
uint32_t parseHexColor(const char *s) {
  if (!s || s[0] != '#' || strlen(s) < 7) return 0x808080; // fallback grey
  auto hexPair = [&](int i) -> uint8_t {
    auto nyb = [](char c) -> int {
      if (c >= '0' && c <= '9') return c - '0';
      if (c >= 'a' && c <= 'f') return c - 'a' + 10;
      if (c >= 'A' && c <= 'F') return c - 'A' + 10;
      return 0;
    };
    return (nyb(s[i]) << 4) | nyb(s[i + 1]);
  };
  uint8_t r = hexPair(1), g = hexPair(3), b = hexPair(5);
  return ((uint32_t)r << 16) | ((uint32_t)g << 8) | b;
}

int currentMinutesSinceMidnight() {
  struct tm timeinfo;
  if (!getLocalTime(&timeinfo)) {
    Serial.println("[time] not synced yet");
    return -1;
  }
  return timeinfo.tm_hour * 60 + timeinfo.tm_min;
}

// Fetches /today and repopulates the blocks[] array. Leaves the old
// blocks in place on any failure (parse error, HTTP error, etc.) so a
// transient network blip doesn't blank the ring.
void pollService() {
  if (WiFi.status() != WL_CONNECTED) {
    Serial.println("[poll] WiFi not connected, skipping");
    return;
  }

  HTTPClient http;
  String url = String("http://") + SERVICE_HOST + ":" + SERVICE_PORT + SERVICE_PATH;
  http.begin(url);
  int code = http.GET();

  if (code != 200) {
    Serial.printf("[poll] GET %s failed, code=%d\n", url.c_str(), code);
    http.end();
    return;
  }

  String body = http.getString();
  http.end();

  // Size chosen generously for ~30 blocks with short labels/colors.
  DynamicJsonDocument doc(4096);
  DeserializationError err = deserializeJson(doc, body);
  if (err) {
    Serial.printf("[poll] JSON parse failed: %s\n", err.c_str());
    return;
  }

  JsonArray arr = doc.as<JsonArray>();
  int n = 0;
  for (JsonObject obj : arr) {
    if (n >= 32) break;
    const char *startStr = obj["start"] | "";
    const char *endStr   = obj["end"] | "";
    const char *labelStr = obj["label"] | "";
    const char *colorStr = obj["color"] | "#808080";

    int startMin = parseHHMM(startStr);
    int endMin   = parseHHMM(endStr);
    if (startMin < 0 || endMin < 0) continue; // skip malformed rows, don't abort the whole poll

    blocks[n].startMin = startMin;
    blocks[n].endMin   = endMin;
    blocks[n].label    = String(labelStr);
    blocks[n].color    = parseHexColor(colorStr);
    n++;
  }

  numBlocks = n;
  Serial.printf("[poll] loaded %d blocks\n", numBlocks);
}

// Returns the index into blocks[] for "now", or -1 if none matches
// (e.g. a gap between blocks, or before the first / after the last).
int findCurrentBlockIndex(int nowMin) {
  if (nowMin < 0) return -1;
  for (int i = 0; i < numBlocks; i++) {
    if (nowMin >= blocks[i].startMin && nowMin < blocks[i].endMin) return i;
  }
  return -1;
}

// Paints the ring for the given block: all lit pixels in the block's
// color, count proportional to time REMAINING in the block (depletes
// as the block runs out). nowMin is only used for the depletion math;
// pass -1 (or any value outside the block) to show it fully lit.
void paintBlock(const Block &b, int nowMin) {
  float fractionRemaining = 1.0f;
  if (nowMin >= b.startMin && nowMin < b.endMin && b.endMin > b.startMin) {
    fractionRemaining = (float)(b.endMin - nowMin) / (float)(b.endMin - b.startMin);
  }
  int litCount = (int)round(RING_COUNT * fractionRemaining);
  litCount = constrain(litCount, 0, RING_COUNT);

  uint8_t r = (b.color >> 16) & 0xFF;
  uint8_t g = (b.color >> 8) & 0xFF;
  uint8_t bl = b.color & 0xFF;

  for (int i = 0; i < RING_COUNT; i++) {
    if (i < litCount) {
      ring.setPixelColor(i, ring.Color(r, g, bl));
    } else {
      ring.setPixelColor(i, 0);
    }
  }
  ring.show();
}

void paintIdle() {
  // No current block (gap in the schedule, or service unreachable and
  // we have nothing yet) — dim white "breathing" would be nicer, but
  // V1 keeps it dead simple: a few dim white pixels so it's obviously
  // alive, not just off (which looks identical to "broken").
  for (int i = 0; i < RING_COUNT; i++) {
    ring.setPixelColor(i, (i % 6 == 0) ? ring.Color(20, 20, 20) : 0);
  }
  ring.show();
}

void handleButton() {
  bool reading = digitalRead(BUTTON_PIN);
  if (reading != lastButtonState) {
    lastButtonChangeMs = millis();
  }
  if ((millis() - lastButtonChangeMs) > DEBOUNCE_MS) {
    // INPUT_PULLUP: pressed == LOW
    static bool pressedLatched = false;
    if (reading == LOW && !pressedLatched) {
      pressedLatched = true;
      if (numBlocks > 0) {
        int base = (manualOverrideIndex >= 0) ? manualOverrideIndex : findCurrentBlockIndex(currentMinutesSinceMidnight());
        if (base < 0) base = -1;
        manualOverrideIndex = (base + 1) % numBlocks;
        Serial.printf("[button] manual override -> block %d (%s)\n", manualOverrideIndex, blocks[manualOverrideIndex].label.c_str());
      }
    } else if (reading == HIGH) {
      pressedLatched = false;
    }
  }
  lastButtonState = reading;
}

void connectWiFi() {
  WiFi.mode(WIFI_STA);
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  Serial.print("[wifi] connecting");
  while (WiFi.status() != WL_CONNECTED) {
    delay(300);
    Serial.print(".");
  }
  Serial.printf("\n[wifi] connected, IP=%s\n", WiFi.localIP().toString().c_str());
}

void setup() {
  Serial.begin(115200);
  delay(200);

  pinMode(BUTTON_PIN, INPUT_PULLUP);

  ring.begin();
  ring.setBrightness(RING_BRIGHTNESS);
  ring.show(); // all off initially

  connectWiFi();

  configTime(GMT_OFFSET_SEC, DST_OFFSET_SEC, NTP_SERVER);
  Serial.print("[time] waiting for NTP sync");
  struct tm timeinfo;
  int tries = 0;
  while (!getLocalTime(&timeinfo) && tries < 20) {
    delay(500);
    Serial.print(".");
    tries++;
  }
  Serial.println();

  pollService();
  lastPollMs = millis();
}

void loop() {
  handleButton();

  if (millis() - lastPollMs >= POLL_INTERVAL_MS) {
    pollService();
    lastPollMs = millis();
  }

  int nowMin = currentMinutesSinceMidnight();
  int idx = (manualOverrideIndex >= 0) ? manualOverrideIndex : findCurrentBlockIndex(nowMin);

  if (idx >= 0 && idx < numBlocks) {
    // When manually overridden, show the block fully lit (not depleting
    // against a clock time that doesn't actually apply to it) --
    // otherwise deplete normally against the real current time.
    int depletionClock = (manualOverrideIndex >= 0) ? -1 : nowMin;
    paintBlock(blocks[idx], depletionClock);
  } else {
    paintIdle();
  }

  delay(200); // ~5Hz UI update is plenty for a depleting ring; keeps WiFi/HTTP stack responsive
}

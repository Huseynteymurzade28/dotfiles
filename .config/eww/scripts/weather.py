#!/usr/bin/env python3
# wttr.in'den hava durumunu çekip eww için JSON basar.
import json, sys, urllib.request

ICONS = {
    "113": ("󰖙", "sun"), "116": ("󰖕", "cloud"), "119": ("󰖐", "cloud"),
    "122": ("󰖐", "cloud"), "143": ("󰖑", "fog"), "248": ("󰖑", "fog"),
    "260": ("󰖑", "fog"), "200": ("󰖓", "storm"), "386": ("󰖓", "storm"),
    "389": ("󰖓", "storm"), "392": ("󰖓", "storm"), "395": ("󰖘", "snow"),
}
RAIN_CODES = {"176", "263", "266", "281", "284", "293", "296", "299", "302",
              "305", "308", "311", "314", "353", "356", "359"}
SNOW_CODES = {"179", "182", "185", "227", "230", "317", "320", "323", "326",
              "329", "332", "335", "338", "350", "362", "365", "368", "371",
              "374", "377"}

def main():
    loc = sys.argv[1] if len(sys.argv) > 1 else ""
    try:
        req = urllib.request.Request(f"https://wttr.in/{loc}?format=j1&lang=en",
                                     headers={"User-Agent": "curl"})
        data = json.load(urllib.request.urlopen(req, timeout=10))
        cur = data["current_condition"][0]
        code = cur["weatherCode"]
        if code in ICONS:
            icon, kind = ICONS[code]
        elif code in RAIN_CODES:
            icon, kind = "󰖗", "rain"
        elif code in SNOW_CODES:
            icon, kind = "󰖘", "snow"
        else:
            icon, kind = "󰖐", "cloud"
        desc = (cur["weatherDesc"])[0]["value"]
        area = loc or data["nearest_area"][0]["areaName"][0]["value"]
        today = data["weather"][0]
        print(json.dumps({
            "icon": icon, "kind": kind, "temp": cur["temp_C"],
            "feels": cur["FeelsLikeC"], "desc": desc, "city": area,
            "humidity": cur["humidity"], "wind": cur["windspeedKmph"],
            "hi": today["maxtempC"], "lo": today["mintempC"],
        }, ensure_ascii=False))
    except Exception:
        print(json.dumps({"icon": "󰖐", "kind": "cloud", "temp": "--", "feels": "--",
                          "desc": "Offline", "city": "—", "humidity": "--",
                          "wind": "--", "hi": "--", "lo": "--"}))

main()

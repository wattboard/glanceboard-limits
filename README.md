# Glanceboard speed limits

Road speed-limit tiles for the Glanceboard app, built from OpenStreetMap once a month.

- `build.sh` downloads the extracts in `countries.txt` from Geofabrik, keeps the roads that
  carry a speed limit (osmium) and runs `build.py`, which writes `site/`.
- Urban streets with no limit tagged (most residential streets, and tertiary or unclassified roads
  named like a town street — "Calle…", "Avenida…", "Carrer…", "…kalea" — with no road number) get the legal default:
  Spain 30 (50 with two or more lanes each way, 20 on living streets), Portugal 50 (20 on living streets).
- `13/<x>/<y>.json` (zoom 13, about 4 km): `{"w": [[km/h, lat, lon, dlat, dlon, ...]], "c": [[lat, lon, km/h, dir]]}` (roads and fixed speed cameras),
  coordinates in 1e-5 degrees, each point after the first relative to the previous one.
- `coverage.json`: zoom-11 areas that were built. `meta.json`: build date.
- The GitHub Action rebuilds and publishes to GitHub Pages on the 2nd of each month.

## Speed cameras

Fixed cameras come from OpenStreetMap (`highway=speed_camera`) and from the DGT's open data
(Punto de Acceso Nacional, "Radares fijos DGT", CC BY): its fixed cameras missing in OpenStreetMap
(more than 150 m from one) and its average-speed sections, with the limit of the nearest road.

Solid-line cameras (`"l": [[lat, lon, dir]]`): the start camera of each stretch the DGT watches for
lane changes across a solid line, tagged in OpenStreetMap as an ALPR camera described as such.

## Fast chargers

Covers Europe. `chargers-europe.json` is built by hand with `chargers-europe.sh` (one 35 GB Geofabrik extract, too big for the monthly runner) and `build.sh` copies it to the site; rerun it and commit the file now and then.

`chargers.json` (for the app's trip planner): `{"built": "...", "c": [[lat, lon, kW, stalls, flags, name]]}`,
coordinates in 1e-5 degrees, from `amenity=charging_station` with DC fast charging (40 kW or more;
a CCS, CHAdeMO or Supercharger socket with no power tagged is taken as 50 or 150 kW). `flags` 1: Tesla Supercharger.

## Licence

The data is © OpenStreetMap contributors and available under the
[Open Database License (ODbL)](https://opendatacommons.org/licenses/odbl/).
The tiles are a derived database under the same licence. Camera and section data also contains
information from the Dirección General de Tráfico (DGT), reused under CC BY. The scripts are MIT.

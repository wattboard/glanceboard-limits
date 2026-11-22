#!/bin/sh
# Fast chargers for the whole of Europe (trip planner), from one Geofabrik extract (about 35 GB,
# too big for the monthly GitHub runner: run it here). Writes chargers-europe.json, which build.sh
# copies to the site; commit it after running this.
set -e
mkdir -p work-europe
if [ ! -f work-europe/europe.osm.pbf ]; then
  curl -fL -C - -o work-europe/europe.part https://download.geofabrik.de/europe-latest.osm.pbf
  mv work-europe/europe.part work-europe/europe.osm.pbf
fi
osmium tags-filter -O -o work-europe/europe-chargers.osm.pbf work-europe/europe.osm.pbf nwr/amenity=charging_station
osmium export -O -f geojsonseq --geometry-types=point,polygon -o work-europe/europe-chargers.geojsonseq work-europe/europe-chargers.osm.pbf
python3 chargers.py chargers-europe.json work-europe/europe-chargers.geojsonseq

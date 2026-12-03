#!/bin/sh
# Downloads the extracts in countries.txt, keeps the roads with a speed limit and builds ./site.
set -e
mkdir -p work
for c in $(grep -v '^#' countries.txt); do
  name=$(basename "$c")
  # A stalled download must not hold the job for hours: give up below 100 KB/s for a minute, retry (resuming) up to 3 times, cap each try at
  # 40 minutes, and say in the log what is being fetched and how it went.
  if [ ! -f "work/$name.osm.pbf" ]; then
    echo "$(date -u +%H:%M:%S) downloading $c"
    curl -sSfL -C - --retry 3 --retry-delay 20 --speed-limit 100000 --speed-time 60 -m 2400 \
      -w "$name: %{size_download} bytes at %{speed_download} B/s in %{time_total} s\n" \
      -o "work/$name.osm.pbf.part" "https://download.geofabrik.de/$c-latest.osm.pbf"
    mv "work/$name.osm.pbf.part" "work/$name.osm.pbf"
  fi
  osmium tags-filter -O -o "work/$name-hw.osm.pbf" "work/$name.osm.pbf" w/highway
  osmium tags-filter -O -o "work/$name-limits.osm.pbf" "work/$name-hw.osm.pbf" \
    w/maxspeed w/maxspeed:type w/source:maxspeed w/zone:maxspeed w/highway=residential,living_street,tertiary,unclassified
  osmium export -O -f geojsonseq --geometry-types=linestring \
    -o "work/$name.geojsonseq" "work/$name-limits.osm.pbf"
  # Fixed speed cameras and plate readers (nodes), for the app's camera warnings.
  osmium tags-filter -O -o "work/$name-cameras.osm.pbf" "work/$name.osm.pbf" n/highway=speed_camera n/surveillance:type=ALPR
  osmium export -O -f geojsonseq --geometry-types=point \
    -o "work/$name-cameras.geojsonseq" "work/$name-cameras.osm.pbf"
done
# Official fixed cameras and average-speed sections from the DGT (open data, CC BY, Spain except
# the Basque Country and Catalonia). Optional: the build goes on without it.
curl -sfL -m 120 -o work/dgt-radares.xml https://nap.dgt.es/datex2/dgt/PredefinedLocationsPublication/radares/content.xml || rm -f work/dgt-radares.xml
python3 build.py site $(ls work/*.geojsonseq | grep -v -- -chargers) $(ls work/dgt-radares.xml 2>/dev/null)
# Fast chargers for the whole of Europe: built by hand with chargers-europe.sh (the extract is 35 GB, too
# big for this runner) and kept in the repository.
cp chargers-europe.json site/chargers.json
# GitHub Pages takes sites of up to 1 GB: stop here rather than publish a broken one.
size=$(du -sm site | cut -f1)
echo "site: $size MB"
[ "$size" -lt 950 ] || { echo "site too big for GitHub Pages" >&2; exit 1; }

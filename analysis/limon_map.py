from pathlib import Path
from tempfile import TemporaryDirectory
from urllib.request import urlopen

import geopandas as gpd
import matplotlib.pyplot as plt
from shapely.geometry import box

OUT = Path(__file__).resolve().parent.parent / "images"
OUT.mkdir(parents=True, exist_ok=True)
TIGER_URL = "https://www2.census.gov/geo/tiger/TIGER2026/STATE/tl_2026_us_state.zip"
MIN_LAT, MAX_LAT = 39.0, 39.5
MIN_LON, MAX_LON = -104.000, -103.375
LIMON_LON, LIMON_LAT = -103.692, 39.263  # approximate town-center marker
REQUEST_BOUNDS = box(MIN_LON, MIN_LAT, MAX_LON, MAX_LAT)

LOWER_48 = {
    "AL", "AZ", "AR", "CA", "CO", "CT", "DE", "FL", "GA", "ID", "IL",
    "IN", "IA", "KS", "KY", "LA", "ME", "MD", "MA", "MI", "MN", "MS",
    "MO", "MT", "NE", "NV", "NH", "NJ", "NM", "NY", "NC", "ND", "OH",
    "OK", "OR", "PA", "RI", "SC", "SD", "TN", "TX", "UT", "VT", "VA",
    "WA", "WV", "WI", "WY", "DC",
}
BG, LAND, LINE = "#f3f6f4", "#e2eae6", "#9eafa8"
INK, MUTED, TEAL, GOLD = "#1c3932", "#60746d", "#258575", "#d58d20"


def load_states():
    """Download official Census state outlines and project them for map display."""
    with TemporaryDirectory() as tmp:
        zip_path = Path(tmp) / "states.zip"
        with urlopen(TIGER_URL, timeout=60) as response, zip_path.open("wb") as out:
            while chunk := response.read(1024 * 1024):
                out.write(chunk)
        states = gpd.read_file(f"zip://{zip_path}")
    return states.to_crs("EPSG:5070")  # Albers equal-area projection


def projected_features(states):
    conus = states[states["STUSPS"].isin(LOWER_48)].copy()
    colorado = conus[conus["STUSPS"] == "CO"]
    bounds = gpd.GeoSeries([REQUEST_BOUNDS], crs="EPSG:4326").to_crs(states.crs).iloc[0]
    limon = gpd.GeoSeries.from_xy([LIMON_LON], [LIMON_LAT], crs="EPSG:4326").to_crs(states.crs)
    return conus, colorado, bounds, limon


def draw_overview(ax, states, compact=False):
    conus, colorado, bounds, limon = projected_features(states)
    ax.set_facecolor(BG)
    conus.plot(ax=ax, color=LAND, edgecolor="white", linewidth=.65, zorder=2)
    conus.boundary.plot(ax=ax, color=LINE, linewidth=.3, zorder=3)
    colorado.plot(ax=ax, color=TEAL, edgecolor="white", linewidth=1.2, zorder=4)
    x, y = bounds.exterior.xy
    ax.plot(x, y, color=GOLD, linewidth=2.2 if compact else 2.6,
            linestyle=(0, (5, 3)), zorder=6)
    ax.scatter(limon.geometry.x, limon.geometry.y, s=35 if compact else 45,
               c=GOLD, edgecolors="white", linewidths=1.2, zorder=7)
    center = colorado.geometry.iloc[0].centroid
    ax.text(center.x, center.y, "CO", ha="center", va="center", color="white",
            fontsize=10 if compact else 12, fontweight="bold", zorder=8)
    minx, miny, maxx, maxy = conus.total_bounds
    xpad, ypad = (maxx-minx)*.035, (maxy-miny)*.05
    ax.set_xlim(minx-xpad, maxx+xpad)
    ax.set_ylim(miny-ypad, maxy+ypad)
    ax.set_aspect("equal", adjustable="box")
    ax.set_axis_off()


def draw_detail(ax, states, compact=False):
    _, colorado, bounds, limon = projected_features(states)
    ax.set_facecolor(BG)
    colorado.plot(ax=ax, color=LAND, edgecolor=LINE, linewidth=1.5, zorder=2)
    x, y = bounds.exterior.xy
    ax.fill(x, y, color=GOLD, alpha=.23, zorder=4)
    ax.plot(x, y, color=GOLD, linewidth=2.5 if compact else 3,
            linestyle=(0, (5, 3)), zorder=5)
    ax.scatter(limon.geometry.x, limon.geometry.y, s=60 if compact else 86,
               c=TEAL, edgecolors="white", linewidths=1.7, zorder=6)
    ax.annotate("Limon (approx.)", (limon.geometry.x.iloc[0], limon.geometry.y.iloc[0]),
                xytext=(12, 10), textcoords="offset points", color=INK,
                fontsize=9 if compact else 11, fontweight="bold", zorder=7)
    minx, miny, maxx, maxy = colorado.total_bounds
    xpad, ypad = (maxx-minx)*.11, (maxy-miny)*.11
    ax.set_xlim(minx-xpad, maxx+xpad)
    ax.set_ylim(miny-ypad, maxy+ypad)
    ax.set_aspect("equal", adjustable="box")
    ax.set_axis_off()


def make_combined_plot(states):
    """Compose both accurate maps into one slide-ready overview-to-detail image."""
    fig = plt.figure(figsize=(16, 9), facecolor="none")
    fig.patch.set_alpha(0)
    left = fig.add_axes([.045, .19, .43, .61])
    right = fig.add_axes([.535, .19, .42, .61])
    draw_overview(left, states, compact=True)
    draw_detail(right, states, compact=True)
    fig.text(.495, .495, "→", ha="center", va="center", color=TEAL, fontsize=29, fontweight="bold")
    combined = OUT / "limon_map.png"
    fig.savefig(combined, dpi=220, transparent=True)
    plt.close(fig)
    return combined


def main():
    states = load_states()
    combined = make_combined_plot(states)
    print(f"Saved {combined}")


if __name__ == "__main__":
    main()
from pathlib import Path

import matplotlib.pyplot as plt
from matplotlib.patches import FancyArrowPatch, Rectangle

# Square transparency 
GREY_ALPHA = 0.2   # grey squares
BLUE_ALPHA = 0.6   # blue (highlighted) squares
BLUE_ALPHA_2ND = 0.4  # 2nd blue square in right panel (less transparent)

# Revealjs content area is ~1050 px wide; a ~6.5 x 1.6 in figure (about 4:1)
fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(6.5, 1.6), facecolor="none")

grey = "#9AA0A6"
blue = "#4285F4"


def square(xy, is_blue, alpha=None):
    if alpha is None:
        alpha = BLUE_ALPHA if is_blue else GREY_ALPHA
    return Rectangle(xy, 0.8, 0.8,
                     facecolor=blue if is_blue else grey,
                     edgecolor="none",
                     alpha=alpha)


# Five squares in a row: one blue, four grey
for i in range(5):
    ax1.add_patch(square((i, 0), i == 2))

# 3 × 5 grid: two blue squares, thirteen grey
for row in range(3):
    for col in range(5):
        is_blue = (row, col) in {(1, 1), (1, 2)}
        alpha = BLUE_ALPHA_2ND if (row, col) == (1, 2) else None
        ax2.add_patch(square((col, 2 - row), is_blue, alpha))

for ax, xlim, ylim in [(ax1, (0, 4.8), (0, 0.8)), (ax2, (0, 4.8), (0, 2.8))]:
    ax.set_xlim(*xlim)
    ax.set_ylim(*ylim)
    ax.set_aspect("equal")
    ax.axis("off")

fig.subplots_adjust(wspace=0.35)

# Arrow between the left and right panels (figure coordinates)
p1, p2 = ax1.get_position(), ax2.get_position()
y_mid = (p1.y0 + p1.y1) / 2
fig.add_artist(FancyArrowPatch(
    (p1.x1 + 0.02, y_mid), (p2.x0 - 0.02, y_mid),
    transform=fig.transFigure,
    arrowstyle="-|>", mutation_scale=15,
    color=grey, linewidth=1.5,
))

out_dir = Path(__file__).resolve().parent.parent / "images"
out_dir.mkdir(exist_ok=True)
fig.savefig(out_dir / "spatial_image.png", transparent=True, dpi=300, bbox_inches="tight", pad_inches=0.05)
plt.show()
import os
from graphviz import Graph
os.chdir("/Users/franceslin/GitHub/talks/images")

g = Graph(
    format="png",
    graph_attr={"rankdir": "LR"},
    node_attr={
        "shape": "circle",
        "style": "solid",
        "fontsize": "16",
        "fixedsize": "true",
        "width": "1.0",
        "fontname": "Times-Roman",
    },
)

labels = {
    "X1": "X<SUB>t-ℓ</SUB>",
    "X2": "X<SUB>t-4</SUB>",
    "X3": "X<SUB>t-3</SUB>",
    "X4": "X<SUB>t-2</SUB>",
    "X5": "X<SUB>t-1</SUB>",
    "X6": "X<SUB>t</SUB>",
}

for node_id, label in labels.items():
    g.node(node_id, label=f"<{label}>")

# Dots live on the X1 -> X2 edge as a label: the line is transparent,
# the label is not, and no extra node/rank is created.
g.edge("X1", "X2", label="<<SUB>......</SUB>>", fontsize="28", fontname="Times-Roman",
       color="transparent", fontcolor="black")

# Remaining invisible chain edges (same as before).
for left, right in zip(("X2", "X3", "X4"), ("X3", "X4", "X5")):
    g.edge(left, right, style="invis")

# Dashed edges from every lag to X_t (none from the dots).
for lag in ("X1", "X2", "X3", "X4", "X5"):
    g.edge(lag, "X6", style="dashed", constraint="false")

# Keep X5 and X6 on the same rank (same position as before).
g.body.append("{ rank=same; X5; X6; }")

g.format = "png"
g.graph_attr.update(dpi="300", size="12,3!")
g.render("/Users/franceslin/GitHub/talks/images/lag_diagram", cleanup=True)
#!/usr/bin/env python3
"""Generate the three .4DForm files for Editorial Constellation.

Hand-written JSON for these forms is repetitive and easy to get subtly wrong,
so this deterministic builder keeps the layout in one readable place. It is a
development aid only: the generated .4DForm files are the 4D source of truth.
Run:  python3 Tools/build_forms.py
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FORMS = ROOT / "Project" / "Sources" / "Forms"

BG = "#0C1424"
PANEL = "#111B2E"
PANEL_EDGE = "#243150"
INK = "#EDE9DF"
MUTED = "#93A0BA"
GOLD = "#D8B36A"
PAPER = "#F6F1E6"
PAPER_EDGE = "#D8CBB2"
PAPER_INK = "#1D2433"
PAPER_MUTED = "#5C5342"
SANS = "Helvetica Neue"
SERIF = "Georgia"


def base_form(title, width, height, events, method="method.4dm"):
    return {
        "$4d": {"version": "1", "kind": "form"},
        "windowSizingX": "fixed",
        "windowSizingY": "fixed",
        "windowMinWidth": width,
        "windowMinHeight": height,
        "windowMaxWidth": width,
        "windowMaxHeight": height,
        "width": width,
        "height": height,
        "rightMargin": 0,
        "bottomMargin": 0,
        "events": events,
        "windowTitle": title,
        "destination": "detailScreen",
        "method": method,
        "pages": [{"objects": {}}, {"objects": {}}],
    }


def label(text, left, top, width, height, size=13, color=INK, bold=False,
          family=SANS, fill=None, align=None, italic=False):
    obj = {
        "type": "text", "text": text, "left": left, "top": top,
        "width": width, "height": height, "stroke": color,
        "fontFamily": family, "fontSize": size,
    }
    if bold:
        obj["fontWeight"] = "bold"
    if italic:
        obj["fontStyle"] = "italic"
    if fill:
        obj["fill"] = fill
    if align:
        obj["textAlign"] = align
    return obj


def dyn(source, left, top, width, height, size=13, color=INK, bold=False,
        family=SANS, multiline=False, align=None, italic=False):
    obj = {
        "type": "input", "dataSource": source, "dataSourceTypeHint": "text",
        "enterable": False, "focusable": False, "borderStyle": "none",
        "hideFocusRing": True, "left": left, "top": top,
        "width": width, "height": height, "stroke": color,
        "fontFamily": family, "fontSize": size,
    }
    if bold:
        obj["fontWeight"] = "bold"
    if italic:
        obj["fontStyle"] = "italic"
    if multiline:
        obj["multiline"] = True
        obj["wordwrap"] = True
    if align:
        obj["textAlign"] = align
    return obj


def rect(left, top, width, height, fill, stroke="transparent", radius=0, stroke_width=0):
    obj = {
        "type": "rectangle", "left": left, "top": top,
        "width": width, "height": height, "fill": fill, "stroke": stroke,
    }
    if radius:
        obj["borderRadius"] = radius
    if stroke_width:
        obj["strokeWidth"] = stroke_width
    return obj


def picture(path, left, top, width, height):
    return {
        "type": "picture", "left": left, "top": top, "width": width,
        "height": height, "picture": path, "pictureFormat": "scaled",
    }


def button(text, left, top, width, height, primary=False, color=PAPER_INK, size=12):
    obj = {
        "type": "button", "text": text, "left": left, "top": top,
        "width": width, "height": height, "style": "regular",
        "stroke": color, "fontSize": size, "fontFamily": SANS,
    }
    if primary:
        obj["defaultButton"] = True
    return obj


def column(name, source, width, min_width, header, align=None):
    col = {
        "name": name, "dataSource": source, "width": width,
        "minWidth": min_width, "truncateMode": "none", "enterable": False,
        "header": {"name": name + "Hdr", "text": header},
    }
    if align:
        col["textAlign"] = align
    return col


def listbox(source, current, columns, row_height="28px", events=None):
    obj = {
        "type": "listbox", "listboxType": "collection", "dataSource": source,
        "currentItemSource": current, "selectionMode": "single",
        "resizingMode": "legacy", "rowHeight": row_height,
        "verticalAlign": "middle", "columns": columns,
    }
    if events:
        obj["events"] = events
    return obj


def write_form(name, form):
    folder = FORMS / name
    folder.mkdir(parents=True, exist_ok=True)
    text = json.dumps(form, indent="\t", ensure_ascii=False) + "\n"
    (folder / "form.4DForm").write_text(text, encoding="utf-8")
    print("wrote", folder / "form.4DForm")


# ---------------------------------------------------------------- Constellation
def build_constellation():
    f = base_form("Editorial Constellation", 1400, 820,
                  ["onLoad", "onClick", "onSelectionChange"])
    o = f["pages"][1]["objects"]
    o["bgStars"] = picture("/RESOURCES/Images/constellation.svg", 0, 0, 1400, 820)
    o["headerRule"] = rect(24, 86, 1352, 1, "#2A3855")
    o["brand"] = label("EDITORIAL CONSTELLATION", 28, 14, 720, 34, 26, GOLD, True, SERIF)
    o["tagline"] = label("Manuscripts in orbit between intake and release", 30, 52, 720, 20, 12, MUTED)
    o["summary"] = dyn("Form.summaryText", 640, 22, 700, 20, 12, MUTED, align="right")
    o["tourNote"] = label("New here? Start the guided tour.", 640, 50, 300, 16, 11, MUTED, align="right")
    o["btnTour"] = button("Guided tour", 1262, 48, 104, 26)
    o["btnNew"] = button("New submission", 1136, 48, 120, 26)
    o["btnTour"]["events"] = ["onClick"]
    o["btnNew"]["events"] = ["onClick"]

    # Left: constellation list
    o["leftPanel"] = rect(24, 100, 660, 640, PANEL, PANEL_EDGE, 10, 1)
    o["constellationKicker"] = label("THE CONSTELLATION", 44, 116, 320, 16, 10, GOLD, True)
    o["constellationHint"] = label("Grouped by editorial stage. Select a manuscript to open its brief.", 44, 134, 610, 16, 11, MUTED)
    o["lbManuscripts"] = listbox("Form.manuscripts", "Form.selected", [
        column("colTitle", "This.title", 250, 150, "MANUSCRIPT"),
        column("colAuthor", "This.author", 146, 90, "AUTHOR"),
        column("colStage", "This.stageName", 130, 90, "STAGE"),
        column("colStatus", "This.statusText", 110, 90, "GATE"),
    ], row_height="30px", events=["onSelectionChange"])
    o["lbManuscripts"].update(left=44, top=162, width=624, height=546)
    o["constellationFooter"] = label("Rows marked “Gate” still have required tasks open. Released manuscripts are locked.", 44, 716, 620, 16, 10, MUTED)

    # Right: paper editorial brief
    o["briefPaper"] = rect(700, 100, 676, 640, PAPER, "transparent", 10)
    o["briefKicker"] = label("EDITORIAL BRIEF", 728, 116, 300, 14, 9, PAPER_MUTED, True)
    o["detailTitle"] = dyn("Form.detailTitle", 728, 132, 620, 34, 24, PAPER_INK, True, SERIF)
    o["detailAuthor"] = dyn("Form.detailAuthor", 728, 170, 250, 18, 12, PAPER_MUTED)
    o["detailGenre"] = dyn("Form.detailGenre", 728, 190, 250, 16, 11, PAPER_MUTED)
    o["detailStage"] = dyn("Form.detailStage", 1000, 170, 348, 18, 11, PAPER_INK, True, align="right")
    o["detailWords"] = dyn("Form.detailWords", 900, 190, 140, 16, 10, PAPER_MUTED, align="right")
    o["detailTarget"] = dyn("Form.detailTarget", 1050, 190, 140, 16, 10, PAPER_MUTED, align="right")
    o["detailStamp"] = dyn("Form.detailStamp", 1000, 208, 348, 16, 10, "#8A6B2F", True, align="right")
    o["synopsisKicker"] = label("SYNOPSIS", 728, 236, 200, 14, 9, PAPER_MUTED, True)
    o["detailSynopsis"] = dyn("Form.detailSynopsis", 728, 252, 620, 56, 13, PAPER_INK, family=SERIF, multiline=True, italic=True)
    o["checklistKicker"] = label("WORKING CHECKLIST", 728, 316, 300, 14, 9, PAPER_MUTED, True)
    o["lbTasks"] = listbox("Form.tasks", "Form.selectedTask", [
        column("colTask", "This.title", 290, 170, "TASK"),
        column("colKind", "This.kindText", 76, 60, "KIND"),
        column("colRequired", "This.requiredText", 88, 68, "REQUIRED"),
        column("colTaskStatus", "This.statusText", 70, 56, "STATUS"),
    ], row_height="26px", events=["onSelectionChange"])
    o["lbTasks"].update(left=728, top=334, width=620, height=146)
    o["roundsKicker"] = label("EDITING ROUNDS", 728, 492, 300, 14, 9, PAPER_MUTED, True)
    o["lbRounds"] = listbox("Form.rounds", "Form.selectedRound", [
        column("colRound", "This.roundText", 70, 56, "ROUND"),
        column("colEditor", "This.editorText", 140, 90, "EDITOR"),
        column("colClosed", "This.closedText", 86, 70, "CLOSED"),
        column("colOutcome", "This.outcomeText", 130, 90, "OUTCOME"),
        column("colSummary", "This.summaryText", 180, 120, "SUMMARY"),
    ], row_height="26px", events=None)
    o["lbRounds"].update(left=728, top=510, width=620, height=58)
    o["gatePanel"] = rect(728, 578, 620, 70, "#EFE7D8", radius=8)
    o["gateHeadline"] = dyn("Form.gateHeadline", 742, 584, 300, 18, 12, PAPER_INK, True)
    o["gateText"] = dyn("Form.gateText", 742, 604, 592, 40, 11, PAPER_INK, multiline=True)
    o["btnComplete"] = button("Complete task", 728, 660, 128, 28)   # ink text on native button
    o["btnReopen"] = button("Reopen task", 864, 660, 112, 28)
    o["btnAdvance"] = button("Advance stage", 984, 660, 124, 28)
    o["btnRelease"] = button("Mark release-ready", 1116, 660, 144, 28)
    o["btnExport"] = button("Export brief", 1268, 660, 80, 28)
    for key in ("btnComplete", "btnReopen", "btnAdvance", "btnRelease", "btnExport"):
        o[key]["events"] = ["onClick"]
        o[key].pop("stroke", None)  # let the native button palette pick readable text
    o["statusMessage"] = dyn("Form.statusMessage", 728, 698, 620, 34, 11, PAPER_MUTED, multiline=True)
    write_form("Constellation", f)


# ----------------------------------------------------------------------- Tour
def build_tour():
    f = base_form("Guided tour", 500, 420, ["onLoad", "onClick"])
    o = f["pages"][1]["objects"]
    o["bgStars"] = picture("/RESOURCES/Images/constellation.svg", 0, 0, 500, 420)
    o["panel"] = rect(20, 20, 460, 380, PANEL, PANEL_EDGE, 12, 1)
    o["kicker"] = label("GUIDED TOUR  ·  EDITORIAL CONSTELLATION", 44, 38, 400, 16, 9, GOLD, True)
    o["stepTitle"] = dyn("Form.stepTitle", 44, 64, 412, 52, 20, INK, True, SERIF, multiline=True)
    o["stepBody"] = dyn("Form.stepBody", 44, 126, 412, 190, 13, MUTED, multiline=True)
    o["stepLabel"] = dyn("Form.stepLabel", 44, 328, 200, 16, 10, MUTED)
    o["btnTourBack"] = button("Back", 44, 358, 88, 28)
    o["btnTourSkip"] = button("Skip tour", 140, 358, 104, 28)
    o["btnTourNext"] = button("Next", 372, 358, 84, 28, primary=True)
    for key in ("btnTourBack", "btnTourSkip", "btnTourNext"):
        o[key]["events"] = ["onClick"]
    write_form("Tour", f)


# ----------------------------------------------------------------- Submission
def build_submission():
    f = base_form("New submission", 520, 470, ["onLoad", "onClick"])
    o = f["pages"][1]["objects"]
    o["bgStars"] = picture("/RESOURCES/Images/constellation.svg", 0, 0, 520, 470)
    o["sheet"] = rect(20, 20, 480, 430, PAPER, radius=12)
    o["kicker"] = label("SUBMISSION INTAKE", 44, 36, 300, 14, 9, PAPER_MUTED, True)
    o["heading"] = label("A new manuscript enters at Intake", 44, 52, 432, 30, 20, PAPER_INK, True, SERIF)
    o["lblTitle"] = label("TITLE *", 44, 94, 200, 14, 9, PAPER_MUTED, True)
    o["inpTitle"] = dyn("Form.newTitle", 44, 110, 432, 24, 13, PAPER_INK)
    o["inpTitle"].update(enterable=True, borderStyle="solid")
    o["lblAuthor"] = label("AUTHOR *", 44, 142, 200, 14, 9, PAPER_MUTED, True)
    o["inpAuthor"] = dyn("Form.newAuthor", 44, 158, 432, 24, 13, PAPER_INK)
    o["inpAuthor"].update(enterable=True, borderStyle="solid")
    o["lblGenre"] = label("GENRE", 44, 190, 200, 14, 9, PAPER_MUTED, True)
    o["inpGenre"] = dyn("Form.newGenre", 44, 206, 204, 24, 13, PAPER_INK)
    o["inpGenre"].update(enterable=True, borderStyle="solid")
    o["lblWords"] = label("WORD COUNT *", 268, 190, 200, 14, 9, PAPER_MUTED, True)
    o["inpWords"] = dyn("Form.newWordCount", 268, 206, 208, 24, 13, PAPER_INK)
    o["inpWords"].update(enterable=True, borderStyle="solid", dataSourceTypeHint="integer")
    o["lblTarget"] = label("TARGET DATE", 44, 238, 200, 14, 9, PAPER_MUTED, True)
    o["inpTarget"] = dyn("Form.newTargetDate", 44, 254, 204, 24, 13, PAPER_INK)
    o["inpTarget"].update(enterable=True, borderStyle="solid", dataSourceTypeHint="date")
    o["lblSynopsis"] = label("SYNOPSIS", 268, 238, 200, 14, 9, PAPER_MUTED, True)
    o["inpSynopsis"] = dyn("Form.newSynopsis", 268, 254, 208, 24, 12, PAPER_INK)
    o["inpSynopsis"].update(enterable=True, borderStyle="solid", multiline=True)
    o["message"] = dyn("Form.message", 44, 370, 280, 46, 10, PAPER_MUTED, multiline=True)
    o["btnCancel"] = button("Cancel", 340, 382, 64, 28)
    o["btnSave"] = button("Save", 412, 382, 64, 28, primary=True)
    o["btnCancel"]["events"] = ["onClick"]
    o["btnSave"]["events"] = ["onClick"]
    for key in ("btnCancel", "btnSave"):
        o[key].pop("stroke", None)
    write_form("Submission", f)


if __name__ == "__main__":
    build_constellation()
    build_tour()
    build_submission()

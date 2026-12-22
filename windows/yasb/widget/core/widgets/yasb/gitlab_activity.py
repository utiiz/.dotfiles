import logging
from datetime import datetime, timedelta, timezone, date as Date
from urllib.request import urlopen, Request
from urllib.error import URLError
import json

from PyQt6.QtWidgets import QLabel, QVBoxLayout, QGridLayout, QWidget, QHBoxLayout
from PyQt6.QtCore import Qt, QTimer
from PyQt6.QtGui import QCursor

from core.utils.utilities import PopupWidget
from core.widgets.base import BaseWidget
from core.validation.widgets.yasb.gitlab_activity import GitlabActivityConfig

logger = logging.getLogger("yasb.gitlab_activity")

LEVEL_COLORS = {
    0: "#28272d",
    1: "#303470",
    2: "#4e65cd",
    3: "#7992f5",
    4: "#d2dcff",
}

POPUP_MONTHS   = 6
CELL_SIZE      = 10   # px — square size in popup grid
CELL_SPACING   = 3    # px — gap between squares

# Weekday indices (0=Mon … 6=Sun) to show a label for — Mon, Wed, Fri
LABELED_ROWS   = {0, 2, 4}
DAY_INITIALS   = ["M", "T", "W", "T", "F", "S", "S"]


def _level(count: int) -> int:
    if count == 0:  return 0
    if count < 10:  return 1
    if count < 20:  return 2
    if count < 30:  return 3
    return 4


def _build_square_html(color: str) -> str:
    return f'<span style="color:{color};font-size:16px;line-height:1.2;">\uf0c8</span>'


def _weeks_for_months(months: int):
    """
    Return a list of weeks (each week = list of 7 date objects, Mon→Sun)
    covering the last `months` months, ending on the Sunday of the current week.
    """
    today   = datetime.now(timezone.utc).date()
    # rewind to the Monday of the week that started ~months*30 days ago
    start   = today - timedelta(days=months * 30)
    start  -= timedelta(days=start.weekday())   # snap to Monday

    weeks = []
    cursor = start
    while cursor <= today:
        weeks.append([cursor + timedelta(days=d) for d in range(7)])
        cursor += timedelta(weeks=1)
    return weeks


class GitlabActivityWidget(BaseWidget):
    validation_schema = GitlabActivityConfig

    def __init__(self, config: GitlabActivityConfig):
        super().__init__(class_name="gitlab-activity-widget")
        self.config   = config
        self._bar_activity: dict[str, int] = {}    # config.days window
        self._full_activity: dict[str, int] = {}   # 6-month window
        self._error: str | None = None
        self._menu = None

        self._init_container()
        self._label = QLabel()
        self._label.setProperty("class", "label")
        self._label.setAlignment(Qt.AlignmentFlag.AlignCenter)
        self._label.setCursor(QCursor(Qt.CursorShape.PointingHandCursor))
        self._widget_container_layout.addWidget(self._label)
        self._label.setMouseTracking(True)

        self.register_callback("toggle_menu", self._toggle_menu)
        self.callback_left = "toggle_menu"

        # Not configured (.env missing or empty): keep the bar clean
        if not (self.config.gitlab_url and self.config.username and self.config.token):
            self.hide()
            return

        self._fetch_and_render()
        self._timer = QTimer(self)
        self._timer.setInterval(self.config.refresh_interval)
        self._timer.timeout.connect(self._fetch_and_render)
        self._timer.start()

    # ------------------------------------------------------------------
    # Data fetching
    # ------------------------------------------------------------------

    def _fetch_events(self, days: int) -> dict[str, int]:
        since    = (datetime.now(timezone.utc) - timedelta(days=days)).strftime("%Y-%m-%dT%H:%M:%SZ")
        base     = self.config.gitlab_url.rstrip("/")
        username = self.config.username
        token    = self.config.token
        counts: dict[str, int] = {}
        page = 1

        while True:
            url = (
                f"{base}/api/v4/users/{username}/events"
                f"?after={since}&per_page=100&page={page}"
            )
            req = Request(url)
            if token:
                req.add_header("PRIVATE-TOKEN", token)
            req.add_header("User-Agent", "yasb-gitlab-widget/1.0")

            with urlopen(req, timeout=10) as resp:
                data = json.loads(resp.read().decode())

            if not data:
                break
            for event in data:
                d = event.get("created_at", "")[:10]
                counts[d] = counts.get(d, 0) + 1
            if len(data) < 100:
                break
            page += 1

        return counts

    def _fetch_and_render(self):
        try:
            popup_days          = POPUP_MONTHS * 31
            self._full_activity = self._fetch_events(popup_days)
            # Slice bar window from the full fetch
            today = datetime.now(timezone.utc).date()
            self._bar_activity = {
                k: v for k, v in self._full_activity.items()
                if (today - Date.fromisoformat(k)).days < self.config.days
            }
            self._error = None
        except URLError as e:
            self._error = f"Network error: {e.reason}"
            logger.warning("GitLab fetch failed: %s", e)
        except Exception as e:
            self._error = f"Error: {e}"
            logger.exception("GitLab widget error")

        if self._error:
            self._label.setText(f"  {self._error[:40]}")
            self._label.setToolTip(self._error)
        else:
            self._label.setText(self._build_label(self._bar_activity))
            self._label.setToolTip(self._build_tooltip(self._bar_activity))

    # ------------------------------------------------------------------
    # Bar label / tooltip
    # ------------------------------------------------------------------

    def _build_label(self, activity: dict[str, int]) -> str:
        today = datetime.now(timezone.utc).date()
        squares = []
        for i in range(self.config.days - 1, -1, -1):
            d     = today - timedelta(days=i)
            count = activity.get(str(d), 0)
            color = LEVEL_COLORS[_level(count)]
            squares.append(_build_square_html(color))
        return f'<span style="margin-right:4px">{self.config.icon}</span>' + "".join(squares)

    def _build_tooltip(self, activity: dict[str, int]) -> str:
        today = datetime.now(timezone.utc).date()
        lines = []
        for i in range(self.config.days - 1, -1, -1):
            d     = today - timedelta(days=i)
            count = activity.get(str(d), 0)
            lbl   = "today" if i == 0 else str(d)
            lines.append(f"{lbl}: {count} event{'s' if count != 1 else ''}")
        return "\n".join(lines)

    # ------------------------------------------------------------------
    # Popup heatmap grid
    # ------------------------------------------------------------------

    def _build_heatmap(self) -> QWidget:
        """
        Calendar-style heatmap grid.

        Layout (QGridLayout):
          row 0          → month labels (one per column where month changes)
          rows 1–7       → day squares  (Mon=1 … Sun=7)
          column 0       → day initials (M W F only, others blank)
          columns 1–N    → one column per week
        """
        today  = datetime.now(timezone.utc).date()
        weeks  = _weeks_for_months(POPUP_MONTHS)

        container = QWidget()
        container.setProperty("class", "heatmap-container")
        grid = QGridLayout(container)
        grid.setHorizontalSpacing(CELL_SPACING)
        grid.setVerticalSpacing(CELL_SPACING)
        grid.setContentsMargins(0, 0, 0, 0)

        # ── Column 0: day initials (M _ W _ F _ _) ──────────────────
        for row in range(7):
            if row in LABELED_ROWS:
                lbl = QLabel(DAY_INITIALS[row])
                lbl.setProperty("class", "heatmap-day-label")
                lbl.setFixedWidth(10)
                lbl.setAlignment(Qt.AlignmentFlag.AlignRight | Qt.AlignmentFlag.AlignVCenter)
            else:
                lbl = QLabel("")
                lbl.setFixedWidth(10)
            grid.addWidget(lbl, row + 1, 0)   # +1: row 0 is for month labels

        # ── Columns 1…N: one per week ────────────────────────────────
        last_month = None
        for col_idx, week in enumerate(weeks):
            col = col_idx + 1   # +1 for day-label column

            # Row 0: month label when the month changes
            month_str = ""
            for d in week:
                if d <= today and d.month != last_month:
                    month_str  = d.strftime("%b")
                    last_month = d.month
                    break
            month_lbl = QLabel(month_str)
            month_lbl.setProperty("class", "heatmap-month-label")
            month_lbl.setAlignment(Qt.AlignmentFlag.AlignLeft | Qt.AlignmentFlag.AlignVCenter)
            grid.addWidget(month_lbl, 0, col)

            # Rows 1–7: squares
            for row, day in enumerate(week):
                cell = QLabel()
                cell.setFixedSize(CELL_SIZE, CELL_SIZE)

                if day > today:
                    cell.setProperty("class", "heatmap-cell heatmap-cell-future")
                else:
                    count = self._full_activity.get(str(day), 0)
                    lvl   = _level(count)
                    cell.setProperty("class", f"heatmap-cell heatmap-cell-{lvl}")
                    cell.setToolTip(f"{day}  —  {count} event{'s' if count != 1 else ''}")

                grid.addWidget(cell, row + 1, col)

        return container

    def _toggle_menu(self):
        self._menu = PopupWidget(
            self,
            self.config.blur,
            self.config.round_corners,
            self.config.round_corners_type,
            self.config.border_color,
        )
        self._menu.setProperty("class", "gitlab-activity-menu")

        layout = QVBoxLayout(self._menu)
        layout.setSpacing(8)
        layout.setContentsMargins(12, 10, 12, 10)

        # Header
        total  = sum(self._full_activity.values())
        header = QLabel(f"{total} contributions in the last {POPUP_MONTHS} months")
        header.setProperty("class", "heatmap-header")
        layout.addWidget(header)

        # Heatmap grid
        layout.addWidget(self._build_heatmap())

        self._menu.adjustSize()
        self._menu.setPosition(
            alignment=self.config.alignment,
            direction=self.config.direction,
            offset_left=self.config.offset_left,
            offset_top=self.config.offset_top,
        )
        self._menu.show()

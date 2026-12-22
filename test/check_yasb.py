"""Validate the yasb config with yasb itself, without showing the bar."""

from PyQt6.QtWidgets import QApplication

app = QApplication([])

from core.config import get_config_and_stylesheet
from core.validation.widgets.yasb.gitlab_activity import GitlabActivityConfig
from core.widgets.yasb.gitlab_activity import GitlabActivityWidget

config, stylesheet = get_config_and_stylesheet()
assert stylesheet, "empty stylesheet"
widgets = config.widgets
print("widgets:", ", ".join(widgets))
assert {"komorebi_workspaces", "gitlab_activity"} <= set(widgets)

# Without a .env the widget must stay hidden and make no request
widget = GitlabActivityWidget(GitlabActivityConfig(gitlab_url="", username="", token=""))
assert widget.isHidden(), "the widget should be hidden"
print("yasb OK")

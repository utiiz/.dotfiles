from pydantic import Field
from core.validation.widgets.base_model import CustomBaseModel


class GitlabActivityConfig(CustomBaseModel):
    """Validation schema for the GitLab activity heatmap widget."""

    gitlab_url: str = Field(
        default="https://gitlab.com",
        description="Base URL of your GitLab instance (self-hosted or gitlab.com).",
    )
    username: str = Field(
        description="GitLab username whose events to display.",
    )
    token: str = Field(
        default="",
        description=(
            "Personal Access Token with read_api scope. "
            "Required for private profiles or self-hosted instances."
        ),
    )
    days: int = Field(
        default=7,
        ge=1,
        le=365,
        description="Number of past days to display (default: 7).",
    )
    refresh_interval: int = Field(
        default=1_800_000,
        ge=60_000,
        description="Refresh interval in milliseconds (default: 30 min).",
    )
    icon: str = Field(
        default="\uf296",   # Nerd Font GitLab icon 
        description="Icon displayed before the squares (Nerd Font glyph recommended).",
    )

    # Popup appearance — same options as home widget
    blur: bool = Field(default=True)
    round_corners: bool = Field(default=True)
    round_corners_type: str = Field(default="normal")
    border_color: str = Field(default="System")
    alignment: str = Field(default="right")
    direction: str = Field(default="down")
    offset_top: int = Field(default=6)
    offset_left: int = Field(default=0)


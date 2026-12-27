import sys
from pathlib import Path

from agents.mcp_enabled_agent import MCPEnabledAgent


ROOT_DIR = Path(__file__).resolve().parents[1]


class GitLabAgent(MCPEnabledAgent):

    def __init__(self):

        super().__init__(
            name="gitlab",

            instructions="""
You are a GitLab specialist.

Your responsibilities:
1. Search merge requests.
2. Read merge request details.
3. Identify related branches and projects.
4. Return factual information.
5. Never invent GitLab data.

Use available MCP tools to complete the task.
""",

            mcp_config={
                "transport": "stdio",
                "command": sys.executable,
                "args": [
                    "-m",
                    "mcp_servers.gitlab_mock_server",
                ],
                "cwd": str(ROOT_DIR),
            },
        )

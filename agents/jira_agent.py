import sys
from pathlib import Path

from agents.mcp_enabled_agent import MCPEnabledAgent


ROOT_DIR = Path(__file__).resolve().parents[1]


class JiraAgent(MCPEnabledAgent):

    def __init__(self):

        super().__init__(
            name="jira",

            instructions="""
You are a Jira specialist.

Your responsibilities:
1. Search Jira issues.
2. Read issue details.
3. Identify issue key, summary, status and description.
4. Return factual information.
5. Never invent Jira data.

Use available MCP tools to complete the task.
""",

            mcp_config={
                "transport": "stdio",
                "command": sys.executable,
                "args": [
                    "-m",
                    "mcp_servers.jira_mock_server",
                ],
                "cwd": str(ROOT_DIR),
            },
        )

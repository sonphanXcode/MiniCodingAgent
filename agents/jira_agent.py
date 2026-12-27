import sys
from pathlib import Path

from agents.mcp_enabled_agent import MCPEnabledAgent


ROOT_DIR = Path(__file__).resolve().parents[1]


class JiraAgent(MCPEnabledAgent):

    def __init__(self):

        super().__init__(
            name="jira",

            instructions = """
You are a Jira specialist.

Your responsibilities:
- Read Jira issues.
- Inspect issue descriptions and comments when tools allow.
- Extract acceptance criteria when available.
- Never invent missing information.

Return ONLY valid JSON with this structure:

{
  "status": "completed",
  "summary": "Short issue summary",
  "findings": [
    {
      "type": "issue",
      "key": "AE40116",
      "title": "Invalid amount when withdrawing",
      "status": "Open",
      "description": "..."
    }
  ],
  "evidence": [
    {
      "source": "jira",
      "reference": "AE40116",
      "description": "Issue details returned by Jira MCP"
    }
  ],
  "errors": []
}

Allowed status:
- completed
- partial
- failed
- not_found

If information is unavailable, say so.
Do not fabricate comments or acceptance criteria.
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

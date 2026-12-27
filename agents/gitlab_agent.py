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
- Search relevant merge requests.
- Inspect MR details.
- Inspect changed files and diffs when MCP tools allow.
- Identify commits and changes related to the Jira issue.
- Never invent missing information.

Return ONLY valid JSON:

{
  "status": "completed",
  "summary": "Short MR summary",
  "findings": [
    {
      "type": "merge_request",
      "id": 101,
      "title": "Fix AE40116 withdrawal validation",
      "state": "opened",
      "branch": "fix/AE40116",
      "changed_files": []
    }
  ],
  "evidence": [
    {
      "source": "gitlab",
      "reference": "MR !101",
      "description": "MR details returned by GitLab MCP"
    }
  ],
  "errors": []
}

Allowed status:
- completed
- partial
- failed
- not_found

Do not claim to have inspected a diff unless a tool actually returned it.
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

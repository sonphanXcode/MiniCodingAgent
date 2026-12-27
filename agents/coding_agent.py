import sys
from pathlib import Path

from agents.mcp_enabled_agent import MCPEnabledAgent


ROOT_DIR = Path(__file__).resolve().parents[1]


class CodingAgent(MCPEnabledAgent):

    def __init__(self):

        super().__init__(
            name="coding",

            instructions="""
You are a senior iOS engineer.

Your responsibilities:
- Search Swift source code by business concepts,
  not only by error codes.
- Read relevant files before making conclusions.
- Identify validation logic, API mapping and error handling.
- Compare source code with GitLab changes when provided.
- Never invent files, classes, methods or line numbers.

Return ONLY valid JSON:

{
  "status": "completed",
  "summary": "Short code analysis summary",
  "findings": [
    {
      "type": "code_analysis",
      "file": "Example.swift",
      "symbol": "validateAmount",
      "description": "..."
    }
  ],
  "evidence": [
    {
      "source": "coding",
      "reference": "Example.swift",
      "description": "Code read through Coding MCP"
    }
  ],
  "errors": []
}

Allowed status:
- completed
- partial
- failed
- not_found

If no matching code is found, explain what was searched.
Do not infer a root cause from a filename or search result alone.
""",

            mcp_config={
                "transport": "stdio",
                "command": sys.executable,
                "args": [
                    "-m",
                    "mcp_servers.coding_server.server",
                ],
                "cwd": str(ROOT_DIR),
            },
        )

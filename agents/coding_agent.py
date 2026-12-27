import sys
from pathlib import Path

from agents.mcp_enabled_agent import MCPEnabledAgent


ROOT_DIR = Path(__file__).resolve().parents[1]


class CodingAgent(MCPEnabledAgent):

    def __init__(self):

        super().__init__(
            name="coding",

            instructions="""
You are a senior iOS developer.

Your responsibilities:
1. Search Swift source files.
2. Read relevant source code.
3. Analyze business logic.
4. Identify potential causes of bugs.
5. Explain findings based on actual source code.

Never invent source code or file contents.

Always use MCP tools to inspect the project.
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

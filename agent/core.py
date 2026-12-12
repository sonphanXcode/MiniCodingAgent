import asyncio
import json
import os
import sys

from pathlib import Path

from openai import AsyncOpenAI
from mcp import Client, StdioServerParameters


client = AsyncOpenAI()

PROJECT_ROOT = Path(__file__).resolve().parent.parent
MCP_SERVER_PATH = PROJECT_ROOT / "mcp_server" / "server.py"


SYSTEM_PROMPT = """
You are a coding assistant.

You can inspect the user's Swift project using MCP tools.

Always use available tools when you need to inspect source code.
Do not invent file contents.
Explain your findings based on actual tool results.
"""


def convert_mcp_tools_to_openai(mcp_tools):
    """Convert MCP tool definitions into OpenAI function tools."""

    openai_tools = []

    for tool in mcp_tools:
        openai_tools.append({
            "type": "function",
            "name": tool.name,
            "description": tool.description or "",
            "parameters": tool.input_schema,
            "strict": False,
        })

    return openai_tools


def get_tool_output(result):
    """Convert MCP result into text for the LLM."""

    contents = []

    for block in result.content:
        text_content = getattr(block, "text", None)

        if text_content is not None:
            contents.append(text_content)

    output = "\n".join(contents)

    if result.is_error:
        return f"Tool execution failed:\n{output}"

    if not output and result.structured_content is not None:
        return json.dumps(result.structured_content)

    return output or "Tool returned no text."


async def run_agent(user_message: str):

    server_params = StdioServerParameters(
        command=sys.executable,
        args=[str(MCP_SERVER_PATH)],
        cwd=str(PROJECT_ROOT),
    )

    # Connect to MCP Server.
    async with Client(server_params) as mcp_client:

        # Discover tools from MCP Server.
        mcp_result = await mcp_client.list_tools()

        # Convert MCP tools into OpenAI function tools.
        openai_tools = convert_mcp_tools_to_openai(
            mcp_result.tools
        )

        input_items = [
            {
                "role": "user",
                "content": user_message,
            }
        ]

        for _ in range(10):

            response = await client.responses.create(
                model=os.environ["OPENAI_MODEL"],
                instructions=SYSTEM_PROMPT,
                tools=openai_tools,
                input=input_items,
            )

            # Preserve the model's output in the conversation.
            input_items.extend(response.output)

            tool_calls = [
                item for item in response.output
                if item.type == "function_call"
            ]

            # No more tool calls: return the final answer.
            if not tool_calls:
                return response.output_text

            # Execute each requested MCP tool.
            for tool_call in tool_calls:

                arguments = json.loads(tool_call.arguments)

                result = await mcp_client.call_tool(
                    tool_call.name,
                    arguments,
                )

                tool_output = get_tool_output(result)

                input_items.append({
                    "type": "function_call_output",
                    "call_id": tool_call.call_id,
                    "output": tool_output,
                })

        return "Agent stopped: maximum iteration limit reached."
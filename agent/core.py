import asyncio
import json
import os
import sys

from pathlib import Path

from openai import AsyncOpenAI
from mcp import Client, StdioServerParameters


PROJECT_ROOT = Path(__file__).resolve().parent.parent
MCP_SERVER_PATH = PROJECT_ROOT / "mcp_server" / "server.py"


SYSTEM_PROMPT = """
You are a coding assistant.

You can inspect the user's Swift project using MCP tools.

Always use available tools when you need to inspect source code.
Do not invent file contents.
Explain your findings based on actual tool results.
"""


def convert_mcp_tools_to_groq(mcp_tools):
    """Convert MCP tool definitions into Groq function tools."""

    groq_tools = []

    for tool in mcp_tools:
        groq_tools.append({
            "type": "function",
            "function": {
                "name": tool.name,
                "description": tool.description or "",
                "parameters": tool.input_schema,
            },
        })

    return groq_tools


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
    groq_api_key = os.environ.get("GROQ_API_KEY")
    groq_model = os.environ.get(
        "GROQ_MODEL",
        "qwen/qwen3.8-27b",
    )

    if not groq_api_key:
        raise RuntimeError(
            "GROQ_API_KEY is not set. "
            "Create a Groq API key and export GROQ_API_KEY."
        )

    client = AsyncOpenAI(
        api_key=groq_api_key,
        base_url="https://api.groq.com/openai/v1",
    )

    server_params = StdioServerParameters(
        command=sys.executable,
        args=[str(MCP_SERVER_PATH)],
        cwd=str(PROJECT_ROOT),
    )

    # Connect to MCP Server.
    async with Client(server_params) as mcp_client:

        # Discover tools from MCP Server.
        mcp_result = await mcp_client.list_tools()

        # Convert MCP tools into Groq function tools.
        groq_tools = convert_mcp_tools_to_groq(
            mcp_result.tools
        )

        messages = [
            {
                "role": "user",
                "content": user_message,
            }
        ]

        for _ in range(10):
            response = await client.chat.completions.create(
                model=groq_model,
                messages=[
                    {"role": "system", "content": SYSTEM_PROMPT},
                    *messages,
                ],
                tools=groq_tools,
            )

            message = response.choices[0].message
            tool_calls = message.tool_calls or []

            # No more tool calls: return the final answer.
            if not tool_calls:
                return message.content or ""

            messages.append({
                "role": "assistant",
                "content": message.content,
                "tool_calls": [
                    {
                        "id": tool_call.id,
                        "type": "function",
                        "function": {
                            "name": tool_call.function.name,
                            "arguments": tool_call.function.arguments,
                        },
                    }
                    for tool_call in tool_calls
                ],
            })

            # Execute each requested MCP tool.
            for tool_call in tool_calls:
                arguments = json.loads(tool_call.function.arguments)

                result = await mcp_client.call_tool(
                    tool_call.function.name,
                    arguments,
                )

                tool_output = get_tool_output(result)

                messages.append({
                    "role": "tool",
                    "tool_call_id": tool_call.id,
                    "content": tool_output,
                })

        return "Agent stopped: maximum iteration limit reached."
import json
import re

from agents.llm import create_llm_client, get_model
from agents.mcp_connection import connect_mcp


class MCPEnabledAgent:

    def __init__(
        self,
        name: str,
        instructions: str,
        mcp_config: dict,
        max_steps: int = 8,
    ):
        self.name = name
        self.instructions = instructions
        self.mcp_config = mcp_config
        self.max_steps = max_steps

        self.client = create_llm_client()
        self.model = get_model()

    # ----------------------------------
    # 1. Convert MCP Tools -> LLM Tools
    # ----------------------------------

    def convert_tools(self, mcp_tools):
        llm_tools = []
        tool_mapping = {}

        for index, mcp_tool in enumerate(mcp_tools):
            original_name = mcp_tool.name

            safe_name = re.sub(
                r"[^a-zA-Z0-9_-]",
                "_",
                original_name,
            )

            llm_tool_name = (
                f"{self.name}_{index}_{safe_name}"
            )[:64]

            llm_tools.append({
                "type": "function",
                "name": llm_tool_name,
                "description": (
                    mcp_tool.description
                    or f"Execute {original_name}"
                ),
                "parameters": mcp_tool.input_schema,
                "strict": False,
            })

            tool_mapping[llm_tool_name] = original_name

        return llm_tools, tool_mapping

    # ----------------------------------
    # 2. Format MCP Tool Result
    # ----------------------------------

    @staticmethod
    def format_result(result):
        if result.structured_content is not None:
            return json.dumps(
                result.structured_content,
                ensure_ascii=False,
                default=str,
            )

        contents = []

        for block in result.content:
            text = getattr(block, "text", None)

            if text is not None:
                contents.append(text)

        return "\n".join(contents)

    # ----------------------------------
    # 3. Execute MCP Tool
    # ----------------------------------

    async def execute_tool(
        self,
        mcp_client,
        tool_mapping,
        function_call,
    ):
        llm_tool_name = function_call.name

        mcp_tool_name = tool_mapping[llm_tool_name]

        arguments = json.loads(
            function_call.arguments or "{}"
        )

        print(
            f"\n[{self.name}] Calling MCP Tool: "
            f"{mcp_tool_name}"
        )

        result = await mcp_client.call_tool(
            mcp_tool_name,
            arguments,
            read_timeout_seconds=60,
        )

        if result.is_error:
            return "MCP_TOOL_ERROR: " + self.format_result(result)

        return self.format_result(result)

    # ----------------------------------
    # 4. Agent Loop
    # ----------------------------------

    async def run(self, task: str) -> str:

        print(f"\n========== {self.name.upper()} ==========")
        print(f"Task: {task}")

        async with connect_mcp(self.mcp_config) as mcp_client:

            # Step 1: Discover available MCP Tools
            tool_result = await mcp_client.list_tools()

            mcp_tools = tool_result.tools

            print(
                f"[{self.name}] Discovered "
                f"{len(mcp_tools)} MCP tools"
            )

            for tool in mcp_tools:
                print(f"  - {tool.name}")

            # Step 2: Convert MCP schema to LLM schema
            llm_tools, tool_mapping = self.convert_tools(
                mcp_tools
            )

            # Step 3: Initial conversation
            input_items = [
                {
                    "role": "user",
                    "content": task,
                }
            ]

            # Step 4: Agent Loop
            for step in range(self.max_steps):

                print(
                    f"\n[{self.name}] "
                    f"Agent Loop: {step + 1}"
                )

                response = await self.client.responses.create(
                    model=self.model,
                    instructions=self.instructions,
                    input=input_items,
                    tools=llm_tools,
                    parallel_tool_calls=False,
                )

                # Preserve all model output items
                input_items.extend([
                    item.model_dump(exclude_none=True)
                    for item in response.output
                ])

                # Find Function Calls
                function_calls = [
                    item
                    for item in response.output
                    if item.type == "function_call"
                ]

                # No Function Call => Agent finished
                if not function_calls:
                    print(
                        f"[{self.name}] Finished"
                    )

                    return response.output_text or ""

                # Execute Function Calls
                for function_call in function_calls:

                    try:
                        output = await self.execute_tool(
                            mcp_client,
                            tool_mapping,
                            function_call,
                        )

                    except Exception as error:
                        output = (
                            f"TOOL_EXECUTION_ERROR: {error}"
                        )

                    # Send Tool Output back to LLM
                    input_items.append({
                        "type": "function_call_output",
                        "call_id": function_call.call_id,
                        "output": output,
                    })

            return (
                f"[{self.name}] Reached maximum "
                f"Agent Loop steps: {self.max_steps}"
            )

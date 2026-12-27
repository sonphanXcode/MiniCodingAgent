import asyncio
import json

from agents.llm import create_llm_client, get_model

from agents.jira_agent import JiraAgent
from agents.gitlab_agent import GitLabAgent
from agents.coding_agent import CodingAgent


ORCHESTRATOR_TOOLS = [
    {
        "type": "function",
        "name": "delegate_to_jira",
        "description": (
            "Delegate Jira issue searching and analysis "
            "to JiraAgent."
        ),
        "parameters": {
            "type": "object",
            "properties": {
                "task": {
                    "type": "string",
                    "description": "Task for JiraAgent",
                }
            },
            "required": ["task"],
            "additionalProperties": False,
        },
        "strict": True,
    },
    {
        "type": "function",
        "name": "delegate_to_gitlab",
        "description": (
            "Delegate GitLab repository and merge request "
            "searching to GitLabAgent."
        ),
        "parameters": {
            "type": "object",
            "properties": {
                "task": {
                    "type": "string",
                    "description": "Task for GitLabAgent",
                }
            },
            "required": ["task"],
            "additionalProperties": False,
        },
        "strict": True,
    },
    {
        "type": "function",
        "name": "delegate_to_coding",
        "description": (
            "Delegate Swift source code analysis "
            "to CodingAgent."
        ),
        "parameters": {
            "type": "object",
            "properties": {
                "task": {
                    "type": "string",
                    "description": "Task for CodingAgent",
                }
            },
            "required": ["task"],
            "additionalProperties": False,
        },
        "strict": True,
    },
]


class Orchestrator:

    def __init__(self):

        self.client = create_llm_client()
        self.model = get_model()

        # Agent Registry
        self.agents = {
            "delegate_to_jira": JiraAgent(),
            "delegate_to_gitlab": GitLabAgent(),
            "delegate_to_coding": CodingAgent(),
        }

        self.max_steps = 8

        self.completed_agents = set()

        self.instructions = """
You are a Multi-Agent Orchestrator.

You can delegate tasks to three specialized agents:

1. JiraAgent:
   Searches and analyzes Jira issues.

2. GitLabAgent:
   Searches and analyzes GitLab merge requests.

3. CodingAgent:
   Searches and analyzes Swift source code.

Rules:

1. Understand the user's request first.

2. If the request involves Jira and GitLab,
   delegate those tasks first.

3. JiraAgent and GitLabAgent are independent.
   You may call them in parallel.

4. After receiving their results,
   delegate source code analysis to CodingAgent
   when relevant.

5. Do not execute the same unnecessary task twice.

6. Never invent results.

7. Final response must combine findings
   from the agents and clearly identify
   any missing information.
"""

    # ----------------------------------
    # Dispatch
    # ----------------------------------

    async def dispatch_agent(
        self,
        function_name: str,
        arguments: dict,
    ) -> str:

        # CodingAgent depends on Jira/GitLab findings
        if function_name == "delegate_to_coding":

            required = {"delegate_to_jira", "delegate_to_gitlab"}

            if not required.issubset(self.completed_agents):
                return (
                    "DEPENDENCY_NOT_READY: "
                    "JiraAgent and GitLabAgent must finish first."
                )

        agent = self.agents[function_name]

        try:
            result = await agent.run(arguments["task"])

            self.completed_agents.add(function_name)

            return result

        except Exception as error:
            return (
                f"AGENT_EXECUTION_ERROR "
                f"[{function_name}]: {error}"
            )

    # ----------------------------------
    # Execute multiple Agent calls
    # ----------------------------------

    async def execute_calls(self, function_calls):

        async def execute_one(function_call):

            function_name = function_call.name

            try:
                arguments = json.loads(
                    function_call.arguments or "{}"
                )

                output = await self.dispatch_agent(
                    function_name,
                    arguments,
                )

            except Exception as error:
                output = f"ORCHESTRATOR_ERROR: {error}"

            return {
                "type": "function_call_output",
                "call_id": function_call.call_id,
                "output": output,
            }

        return await asyncio.gather(
            *[
                execute_one(call)
                for call in function_calls
            ]
        )

    # ----------------------------------
    # Orchestrator Loop
    # ----------------------------------

    async def run(self, task: str) -> str:

        print("\n========== ORCHESTRATOR ==========")
        print(f"User task: {task}")

        self.completed_agents.clear()

        input_items = [
            {
                "role": "user",
                "content": task,
            }
        ]

        for step in range(self.max_steps):

            print(
                f"\n[Orchestrator] "
                f"Loop {step + 1}"
            )

            response = await self.client.responses.create(
                model=self.model,
                instructions=self.instructions,
                input=input_items,
                tools=ORCHESTRATOR_TOOLS,
                parallel_tool_calls=True,
            )

            # Preserve LLM output
            input_items.extend([
                item.model_dump(exclude_none=True)
                for item in response.output
            ])

            function_calls = [
                item
                for item in response.output
                if item.type == "function_call"
            ]

            # No more Agent calls
            if not function_calls:

                print(
                    "\n[Orchestrator] "
                    "All tasks completed."
                )

                return response.output_text or ""

            # Execute Agent calls
            outputs = await self.execute_calls(
                function_calls
            )

            input_items.extend(outputs)

        return (
            "Orchestrator reached maximum "
            f"steps: {self.max_steps}"
        )

import asyncio
import json

from agents.llm import create_llm_client, get_model

from agents.jira_agent import JiraAgent
from agents.gitlab_agent import GitLabAgent
from agents.coding_agent import CodingAgent

from agents.agent_result import parse_agent_result
from agents.shared_state import SharedState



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

Workflow:

Phase 1:
- Delegate Jira investigation.
- Delegate GitLab investigation.
- These two agents can run in parallel.

Phase 2:
- Wait for JiraAgent and GitLabAgent results.
- Delegate CodingAgent after both results are available.
- Include their findings in the CodingAgent task.

Phase 3:
- Review all agent results.
- Separate verified facts from hypotheses.
- Do not claim a root cause without source-code evidence.
- If evidence is missing, explicitly report it.

Final report must include:
1. Jira findings
2. GitLab findings
3. Source code findings
4. Evidence supporting each finding
5. Possible root cause
6. Confidence level
7. Missing information
8. Recommended next steps

Never fabricate tool results.
"""

    # ----------------------------------
    # Dispatch
    # ----------------------------------

    async def dispatch_agent(
        self,
        function_name: str,
        arguments: dict,
    ) -> str:
        agent = self.agents[function_name]
        agent_name = function_name.replace("delegate_to_", "")

        try:
            print(f"\n========== {agent_name.upper()} ==========")
            print(f"Task: {arguments['task']}")
            # 1. Chặn CodingAgent nếu JiraAgent và GitLabAgent chưa xong
            if function_name == "delegate_to_coding":
                required = {
                    "delegate_to_jira",
                    "delegate_to_gitlab",
                }

                if not required.issubset(self.completed_agents):
                    return json.dumps(
                        {
                            "agent": "coding",
                            "status": "partial",
                            "summary": "Dependencies are not ready.",
                            "errors": [
                                "JiraAgent and GitLabAgent must finish first."
                            ],
                        },
                        ensure_ascii=False,
                    )
            # Run the selected sub-agent. / Chuẩn bị task + context
            agent_task = arguments["task"]

            if agent_name == "coding":
                jira_result = self.state.get_result("jira")
                gitlab_result = self.state.get_result("gitlab")

                context = {
                    "jira_result": jira_result,
                    "gitlab_result": gitlab_result,
                }

                agent_task = f"""
Your task:
{arguments["task"]}

Context collected by other agents:

{json.dumps(context, ensure_ascii=False, indent=2)}

Use this context to guide your code investigation.

Important:
- Verify every claim against actual source code.
- Jira and GitLab data are investigation context,
  not proof of a source-code defect.
- If a relevant file or MR diff is unavailable,
  explicitly report that limitation.
"""

            raw_output = await agent.run(agent_task)

            # Convert text into a normalized AgentResult.
            agent_result = parse_agent_result(
                agent_name=agent_name,
                output=raw_output,
            )

            # Save result into shared state.
            self.state.save_result(
                agent_name,
                agent_result.to_dict(),
            )

            self.completed_agents.add(function_name)

            # Return structured data to Orchestrator LLM.
            return json.dumps(
                agent_result.to_dict(),
                ensure_ascii=False,
                indent=2,
            )

        except Exception as error:
            error_message = str(error)

            self.state.save_error(
                agent_name,
                error_message,
            )

            return json.dumps(
                {
                    "agent": agent_name,
                    "status": "failed",
                    "summary": "",
                    "findings": [],
                    "evidence": [],
                    "errors": [error_message],
                },
                ensure_ascii=False,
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

        self.state = SharedState(task=task)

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
            # No more Agent calls
            if not function_calls:
                print("\n========== SHARED STATE ==========")
                print(
                    json.dumps(
                        self.state.to_dict(),
                        ensure_ascii=False,
                        indent=2,
                    )
                )

                return response.output_text

            # Execute Agent calls
            outputs = await self.execute_calls(
                function_calls
            )

            input_items.extend(outputs)

        return (
            "Orchestrator reached maximum "
            f"steps: {self.max_steps}"
        )

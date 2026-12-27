import asyncio

from dotenv import load_dotenv

load_dotenv()

from agents.jira_agent import JiraAgent


async def main():

    agent = JiraAgent()

    result = await agent.run(
        "Find Jira issue AE40116 and return its details."
    )

    print("\nRESULT:")
    print(result)


if __name__ == "__main__":
    asyncio.run(main())

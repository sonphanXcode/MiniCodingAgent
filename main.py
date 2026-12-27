import asyncio

from dotenv import load_dotenv

load_dotenv()

from agents.orchestrator import Orchestrator


async def main():

    orchestrator = Orchestrator()

    result = await orchestrator.run(
        """
        Analyze Jira issue AE40116.

        1. Find the Jira issue details.
        2. Search GitLab for related merge requests
           in project saha-ios.
        3. Inspect the Swift source code related
           to AE40116.
        4. Identify the possible root cause.
        5. Summarize findings from all agents.
        """
    )

    print("\n========== FINAL RESULT ==========")
    print(result)


if __name__ == "__main__":
    asyncio.run(main())

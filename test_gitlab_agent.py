import asyncio

from dotenv import load_dotenv

load_dotenv()

from agents.gitlab_agent import GitLabAgent


async def main():

    agent = GitLabAgent()

    result = await agent.run(
        "Find merge requests related to AE40116 "
        "in project saha-ios."
    )

    print(result)


if __name__ == "__main__":
    asyncio.run(main())

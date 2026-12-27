import asyncio

from dotenv import load_dotenv

load_dotenv()

from agents.coding_agent import CodingAgent


async def main():

    agent = CodingAgent()

    result = await agent.run(
        "Find validateAmount func in MCCTG flow "
        "in sample_project"
    )

    print(result)


if __name__ == "__main__":
    asyncio.run(main())

import asyncio

from agent.core import run_agent


async def main():

    question = """
    Find CCTGIntroPageController.swift.

    Read the file and explain:
    1. Where the UI is initialized.
    2. Where the constraints are configured.
    3. How the main views are arranged.
    """

    answer = await run_agent(question)

    print("\nAI RESPONSE:\n")
    print(answer)


if __name__ == "__main__":
    asyncio.run(main())
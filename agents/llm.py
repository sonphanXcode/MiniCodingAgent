import os

from openai import AsyncOpenAI


def create_llm_client() -> AsyncOpenAI:
    return AsyncOpenAI(
        api_key=os.environ["LLM_API_KEY"],
        base_url=os.environ["LLM_BASE_URL"],
    )


def get_model() -> str:
    return os.environ["LLM_MODEL"]

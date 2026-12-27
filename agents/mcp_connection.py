from contextlib import asynccontextmanager

from mcp import Client, StdioServerParameters


@asynccontextmanager
async def connect_mcp(config: dict):
    transport = config["transport"]

    if transport == "stdio":
        server_params = StdioServerParameters(
            command=config["command"],
            args=config["args"],
            cwd=config["cwd"],
            env=config.get("env"),
        )

        async with Client(server_params) as client:
            yield client

    elif transport == "http":
        async with Client(config["url"]) as client:
            yield client

    else:
        raise ValueError(
            f"Unsupported MCP transport: {transport}"
        )

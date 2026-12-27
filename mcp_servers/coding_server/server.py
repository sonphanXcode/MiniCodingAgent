from mcp.server import MCPServer

from mcp_servers.coding_server.tools import (
    search_file,
    read_file,
    search_code,
)

mcp = MCPServer("MiniCoding MCP Server")


@mcp.tool()
def search_project_file(filename: str) -> str:
    """
    Search for a file in the user's source code project.
    Returns matching file paths.
    """
    return search_file(filename)


@mcp.tool()
def read_project_file(path: str) -> str:
    """
    Read the content of a source code file.
    Only files inside the configured project are accessible.
    """
    return read_file(path)


@mcp.tool()
def search_project_code(keyword: str) -> str:
    """
    Search for a keyword in Swift source code.
    Returns matching lines with file paths and line numbers.
    """
    return search_code(keyword)


if __name__ == "__main__":
    mcp.run()
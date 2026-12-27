from mcp.server import MCPServer

mcp = MCPServer("GitLab Mock Server")

MERGE_REQUESTS = [
    {
        "id": 101,
        "project": "saha-ios",
        "title": "Fix AE40116 withdrawal validation",
        "status": "opened",
        "branch": "fix/AE40116",
        "author": "developer_a",
    },
    {
        "id": 102,
        "project": "saha-ios",
        "title": "Refactor AE withdrawal flow",
        "status": "merged",
        "branch": "refactor/AE-withdraw",
        "author": "developer_b",
    },
]


@mcp.tool()
def search_merge_requests(
    project: str,
    keyword: str = "",
) -> list:
    """Search GitLab merge requests."""

    results = []

    for mr in MERGE_REQUESTS:

        if mr["project"].lower() != project.lower():
            continue

        if keyword:
            if keyword.lower() not in mr["title"].lower():
                continue

        results.append(mr)

    return results


@mcp.tool()
def get_merge_request(mr_id: int) -> dict:
    """Get merge request details by ID."""

    for mr in MERGE_REQUESTS:
        if mr["id"] == mr_id:
            return mr

    return {
        "error": f"Merge request not found: {mr_id}"
    }


if __name__ == "__main__":
    mcp.run()

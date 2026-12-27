from mcp.server import MCPServer

mcp = MCPServer("Jira Mock Server")

JIRA_ISSUES = {
    "AE40116": {
        "key": "AE40116",
        "summary": "Invalid amount when withdrawing",
        "status": "Open",
        "priority": "High",
        "description": (
            "User receives AE40116 when "
            "withdrawing an invalid amount."
        ),
        "assignee": "iOS Team",
    },
    "AE40105": {
        "key": "AE40105",
        "summary": "Invalid withdrawal account",
        "status": "In Progress",
        "priority": "Medium",
        "description": (
            "Withdrawal account does not satisfy "
            "business validation."
        ),
        "assignee": "Backend Team",
    },
}


@mcp.tool()
def get_issue(issue_key: str) -> dict:
    """Get Jira issue details by issue key."""

    issue = JIRA_ISSUES.get(issue_key.upper())

    if issue is None:
        return {
            "error": f"Issue not found: {issue_key}"
        }

    return issue


@mcp.tool()
def search_issues(keyword: str) -> list:
    """Search Jira issues by keyword."""

    results = []

    for issue in JIRA_ISSUES.values():
        content = (
            issue["summary"] + " " +
            issue["description"]
        ).lower()

        if keyword.lower() in content:
            results.append(issue)

    return results


if __name__ == "__main__":
    mcp.run()

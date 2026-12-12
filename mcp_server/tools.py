
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent / "sample_project"


def search_file(filename: str) -> str:
    """Tìm file trong project theo tên."""

    filename = filename.strip()
    patterns = [filename]
    if filename and not Path(filename).suffix:
        patterns.append(f"{filename}.*")

    matches = []

    for pattern in patterns:
        for path in PROJECT_ROOT.rglob(pattern):
            if path.is_file():
                relative_path = str(path.relative_to(PROJECT_ROOT))
                if relative_path not in matches:
                    matches.append(relative_path)

    if not matches:
        return "Không tìm thấy file."

    return "\n".join(matches[:20])
    
def read_file(path: str) -> str:
    """Đọc nội dung một file trong project."""

    target = (PROJECT_ROOT / path).resolve()

    # Chỉ cho phép đọc file bên trong project.
    if not target.is_relative_to(PROJECT_ROOT):
        return "Error: Access denied."

    if not target.is_file():
        return "Error: File does not exist."

    try:
        return target.read_text(encoding="utf-8")[:20000]
    except Exception as error:
        return f"Error: {error}"

def search_code(keyword: str) -> str:
    """Tìm kiếm keyword trong các file Swift."""

    results = []

    for path in PROJECT_ROOT.rglob("*.swift"):
        if not path.is_file():
            continue

        try:
            content = path.read_text(encoding="utf-8")
        except Exception:
            continue

        for line_number, line in enumerate(
            content.splitlines(), start=1
        ):
            if keyword.lower() in line.lower():
                results.append(
                    f"{path.relative_to(PROJECT_ROOT)}:"
                    f"{line_number}: {line.strip()}"
                )

    if not results:
        return "Không tìm thấy kết quả."

    return "\n".join(results[:30])


TOOLS_SCHEMA = [
    {
        "type": "function",
        "name": "search_file",
        "description": "Search for a file by filename in the project",
        "parameters": {
            "type": "object",
            "properties": {
                "filename": {"type": "string"}
            },
            "required": ["filename"],
            "additionalProperties": False
        },
        "strict": True
    },
    {
        "type": "function",
        "name": "read_file",
        "description": "Read a file from the project",
        "parameters": {
            "type": "object",
            "properties": {
                "path": {"type": "string"}
            },
            "required": ["path"],
            "additionalProperties": False
        },
        "strict": True
    },
    {
        "type": "function",
        "name": "search_code",
        "description": "Search for a keyword in Swift source files",
        "parameters": {
            "type": "object",
            "properties": {
                "keyword": {"type": "string"}
            },
            "required": ["keyword"],
            "additionalProperties": False
        },
        "strict": True
    }
]

TOOL_FUNCTIONS = {
    "search_file": search_file,
    "read_file": read_file,
    "search_code": search_code
}

def execute_tool(name: str, arguments: dict) -> str:
    """Tìm và thực thi Tool theo tên."""

    function = TOOL_FUNCTIONS.get(name)

    if function is None:
        return f"Error: Unknown tool '{name}'"

    try:
        result = function(**arguments)
        return str(result)

    except Exception as error:
        return f"Tool execution failed: {error}"


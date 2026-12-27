from dataclasses import dataclass, field
from typing import Any


@dataclass
class SharedState:
    task: str

    results: dict[str, dict[str, Any]] = field(
        default_factory=dict
    )

    execution_order: list[str] = field(
        default_factory=list
    )

    errors: list[dict[str, str]] = field(
        default_factory=list
    )

    def save_result(
        self,
        agent_name: str,
        result: dict[str, Any]
    ) -> None:
        self.results[agent_name] = result

        if agent_name not in self.execution_order:
            self.execution_order.append(agent_name)

    def save_error(
        self,
        agent_name: str,
        error: str
    ) -> None:
        self.errors.append({
            "agent": agent_name,
            "error": error
        })

    def get_result(
        self,
        agent_name: str
    ) -> dict[str, Any] | None:
        return self.results.get(agent_name)

    def get_all_results(self) -> dict[str, Any]:
        return self.results

    def to_dict(self) -> dict:
        return {
            "task": self.task,
            "results": self.results,
            "execution_order": self.execution_order,
            "errors": self.errors,
        }

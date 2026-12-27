from dataclasses import dataclass, field, asdict
from typing import Any
import json
import re


@dataclass
class Evidence:
    source: str
    reference: str
    description: str = ""
    file: str | None = None
    symbol: str | None = None

    def to_dict(self) -> dict:
        return asdict(self)


@dataclass
class AgentResult:
    agent: str
    status: str
    summary: str
    findings: list[dict[str, Any]] = field(default_factory=list)
    evidence: list[Evidence] = field(default_factory=list)
    errors: list[str] = field(default_factory=list)
    raw_output: str = ""

    def to_dict(self) -> dict:
        return {
            "agent": self.agent,
            "status": self.status,
            "summary": self.summary,
            "findings": self.findings,
            "evidence": [
                item.to_dict() for item in self.evidence
            ],
            "errors": self.errors,
            "raw_output": self.raw_output,
        }


def parse_agent_result(
    agent_name: str,
    output: str
) -> AgentResult:
    """
    Convert Agent's JSON output into a normalized result.
    """

    try:
        # Remove Markdown JSON code fences if present.
        cleaned = output.strip()
        cleaned = re.sub(
            r"^```(?:json)?\s*|\s*```$",
            "",
            cleaned,
            flags=re.IGNORECASE
        )

        data = json.loads(cleaned)

        if not isinstance(data, dict):
            raise ValueError("Agent output must be a JSON object")

        status = data.get("status", "completed")

        if status not in {
            "completed",
            "partial",
            "failed",
            "not_found"
        }:
            status = "partial"

        evidence = []

        for item in data.get("evidence", []):
            if not isinstance(item, dict):
                continue

            evidence.append(
                Evidence(
                    source=str(item.get("source", agent_name)),
                    reference=str(item.get("reference", "")),
                    description=str(item.get("description", "")),
                    file=item.get("file"),
                    symbol=item.get("symbol"),
                )
            )

        return AgentResult(
            agent=agent_name,
            status=status,
            summary=str(data.get("summary", "")),
            findings=data.get("findings", []),
            evidence=evidence,
            errors=data.get("errors", []),
            raw_output=output,
        )

    except (json.JSONDecodeError, ValueError, TypeError) as error:
        # Do not silently pretend that unstructured text
        # is a valid structured result.
        return AgentResult(
            agent=agent_name,
            status="partial",
            summary="Agent returned an unstructured response.",
            errors=[f"Structured output parsing failed: {error}"],
            raw_output=output,
        )


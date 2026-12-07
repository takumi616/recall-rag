from dataclasses import dataclass
from typing import Protocol


@dataclass(frozen=True, slots=True)
class Reference:
    id: str | None
    url: str| None

@dataclass(frozen=True, slots=True)
class RetrievalResult:
    context: str
    references: list[Reference]

class Retriever(Protocol):
    async def retrieve(self, query: str) -> RetrievalResult: ...


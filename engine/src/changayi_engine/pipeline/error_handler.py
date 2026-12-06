import asyncio
from typing import Callable, Any, TypeVar, Optional
import logging

logger = logging.getLogger(__name__)

T = TypeVar("T")

class ErrorPolicy:
    """Resilience policies for handling transient model provider errors and timeouts."""

    @staticmethod
    async def with_retry(
        func: Callable[[], Any],
        retries: int = 2,
        delay_seconds: float = 1.0,
        fallback_value: Optional[T] = None
    ) -> Optional[T]:
        for attempt in range(retries + 1):
            try:
                return await func()
            except Exception as e:
                logger.warning(f"Error on attempt {attempt+1}/{retries+1}: {e}")
                if attempt == retries:
                    if fallback_value is not None:
                        return fallback_value
                    raise
                await asyncio.sleep(delay_seconds * (2 ** attempt))
        return fallback_value

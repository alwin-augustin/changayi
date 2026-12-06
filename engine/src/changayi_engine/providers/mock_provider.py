from typing import Type, TypeVar, List, Optional, get_args, get_origin
import hashlib
from pydantic import BaseModel
from .base import ModelProvider, T

class MockProvider(ModelProvider):
    """Mock provider for testing, offline environments, and benchmark simulations."""
    def __init__(self, model_name: str = "mock-model", api_key: Optional[str] = None, base_url: Optional[str] = None):
        super().__init__(model_name=model_name, api_key=api_key, base_url=base_url)

    @property
    def provider_name(self) -> str:
        return "mock"

    async def generate(self, prompt: str, system_prompt: Optional[str] = None, temperature: float = 0.7) -> str:
        if "observation" in prompt.lower() or "ചങ്ങായി" in prompt or "writer" in (system_prompt or "").lower():
            return "ചങ്ങായി,\n\nജനാലയ്ക്ക് പുറത്തുള്ള മരം\n\nനമ്മൾ അറിയാതെ ഓരോ ദിവസവും\n\nകുറച്ച് വലുതായിട്ടുണ്ട്."
        return "Mock generated observation content."

    async def structured_generate(
        self,
        prompt: str,
        response_model: Type[T],
        system_prompt: Optional[str] = None,
        temperature: float = 0.3
    ) -> T:
        # Detect obvious rejection keywords in prompt
        is_cliche = any(kw in prompt for kw in [
            "വളർച്ചയ്ക്ക് സമയം വേണം",
            "ജീവിതം ഒരു യാത്രയാണ്",
            "നദിക്ക് കടൽ",
            "എല്ലാം ശരിയാകും",
            "അതിനാൽ നമ്മളും",
            "മറ്റുള്ളവർക്ക് തണലാകണം",
            "കാത്തിരിക്കുക",
            "വിശ്വസിക്കുക"
        ])

        fields = {}
        for name, field_info in response_model.model_fields.items():
            ann = field_info.annotation
            origin = get_origin(ann)
            args = get_args(ann)

            if origin is list:
                item_type = args[0] if args else str
                if issubclass(item_type, BaseModel) if isinstance(item_type, type) else False:
                    item1 = await self.structured_generate(prompt, item_type, system_prompt, temperature)
                    item2 = await self.structured_generate(prompt, item_type, system_prompt, temperature)
                    fields[name] = [item1, item2]
                elif item_type == str:
                    fields[name] = ["cliché detected", "preachy"] if is_cliche else ["rain", "memory"]
                else:
                    fields[name] = []
            elif isinstance(ann, type) and issubclass(ann, BaseModel):
                fields[name] = await self.structured_generate(prompt, ann, system_prompt, temperature)
            elif ann == str or getattr(ann, "__name__", "") == "str":
                if "id" in name:
                    fields[name] = "mock_id_001"
                elif "category" in name:
                    fields[name] = "notice"
                elif "text" in name:
                    fields[name] = "ചങ്ങായി,\n\nജനാലയ്ക്ക് പുറത്തുള്ള മരം\n\nനമ്മൾ അറിയാതെ ഓരോ ദിവസവും\n\nകുറച്ച് വലുതായിട്ടുണ്ട്."
                elif "topic" in name:
                    fields[name] = "tea"
                elif "physical" in name or "setting" in name or "fact" in name:
                    fields[name] = "a cup of hot black tea on a wooden desk"
                elif "detail" in name:
                    fields[name] = "steam rising slowly in the morning light"
                elif "perspective" in name or "title" in name:
                    fields[name] = "tea cooling while chatting"
                elif "forbidden" in name or "explanation" in name:
                    fields[name] = "never explain patience explicitly"
                else:
                    fields[name] = "Preachiness and cliché detected." if is_cliche else "Grounded in physical reality without preachiness."
            elif ann == int or getattr(ann, "__name__", "") == "int":
                if is_cliche:
                    fields[name] = 0 if "score" in name else 1
                else:
                    fields[name] = 2
            elif ann == bool or getattr(ann, "__name__", "") == "bool":
                if "pass" in name:
                    fields[name] = not is_cliche
                else:
                    fields[name] = True
            elif ann == dict or origin is dict:
                fields[name] = {}
            else:
                try:
                    fields[name] = ann()
                except Exception:
                    fields[name] = None
        return response_model.model_validate(fields)

    async def get_embeddings(self, texts: List[str]) -> List[List[float]]:
        result = []
        for text in texts:
            h = hashlib.sha256(text.encode("utf-8")).digest()
            vec = [(float(b) / 255.0) for b in h[:16]] * 8
            result.append(vec[:128])
        return result

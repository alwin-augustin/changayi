import pytest
from httpx import AsyncClient, ASGITransport
from changayi_engine.web.app import app

@pytest.mark.asyncio
async def test_web_endpoints():
    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as client:
        # 1. Status
        res_status = await client.get("/api/status")
        assert res_status.status_code == 200
        data_status = res_status.json()
        assert data_status["app_name"] == "ചങ്ങായി"
        assert "saturation" in data_status
        assert "category_stats" in data_status

        # 2. Agents
        res_agents = await client.get("/api/agents")
        assert res_agents.status_code == 200
        agents = res_agents.json()
        assert len(agents) >= 9
        agent_names = [a["name"] for a in agents]
        assert "ObserverAgent" in agent_names
        assert "ClicheJudgeAgent" in agent_names

        # 3. Generate
        res_gen = await client.post("/api/generate", json={"topic": "tea", "count": 2, "provider": "mock"})
        assert res_gen.status_code == 200
        gen_data = res_gen.json()
        run_id = gen_data["run_id"]
        assert gen_data["status"] == "success"

        # 4. Get Run
        res_run = await client.get(f"/api/runs/{run_id}")
        assert res_run.status_code == 200
        run_data = res_run.json()
        assert len(run_data["decisions"]) > 0

        cand_id = run_data["decisions"][0]["candidate_id"]

        # 5. Update Decision (Approve)
        res_dec = await client.post(
            f"/api/decisions/{run_id}/{cand_id}",
            json={"verdict": "approved", "notes": "Passed editorial test"}
        )
        assert res_dec.status_code == 200
        assert res_dec.json()["verdict"] == "approved"

        # 6. Library
        res_lib = await client.get("/api/library")
        assert res_lib.status_code == 200
        assert isinstance(res_lib.json(), list)

        # 7. Static index.html
        res_root = await client.get("/")
        assert res_root.status_code == 200
        assert "ചങ്ങായി" in res_root.text

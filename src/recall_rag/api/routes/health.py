from fastapi import APIRouter, HTTPException, Request


router = APIRouter(tags=["health"])

@router.get("/healthz")
async def healthz() -> dict[str, str]:
    """Liveness: プロセスが生きているか。外部依存は見ない"""
    return {"status": "OK"}

@router.get("/readyz")
async def readyz(request: Request) -> dict[str, str]:
    """Readiness: lifespanの初期化が完了し、共有リソースが載っているか。"""
    if getattr(request.app.state, "resources", None) is None:
        raise HTTPException(status_code=503, detail="not ready")
    
    return {"status": "ready"}


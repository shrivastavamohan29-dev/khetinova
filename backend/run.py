import asyncio
import selectors

import uvicorn


async def main():
    config = uvicorn.Config(
        "app.main:app",
        host="127.0.0.1",
        port=8000,
        reload=False,
    )

    server = uvicorn.Server(config)
    await server.serve()


if __name__ == "__main__":
    loop = asyncio.SelectorEventLoop(selectors.SelectSelector())
    asyncio.set_event_loop(loop)

    print("Event Loop:", type(asyncio.get_event_loop()).__name__)

    loop.run_until_complete(main())
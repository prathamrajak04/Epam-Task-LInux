
import asyncio
from websockets.asyncio.server import serve

async def handler(websocket):

    print("Client connected!")

    async for message in websocket:

        print("Client says:", message)

        response = "Hello! Message received by server."

        await websocket.send(response)


async def main():

    async with serve(handler, "localhost", 8765):

        print("WebSocket server started!")
        print("Waiting for clients...")

        await asyncio.Future()


asyncio.run(main())

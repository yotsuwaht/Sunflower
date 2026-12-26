#!/usr/bin/env python3

import json
import time
import urllib.request
import websocket

try:
    targets = json.load(
        urllib.request.urlopen("http://127.0.0.1:9222/json", timeout=2)
    )

    target = next(
        (
            item for item in targets
            if item.get("url", "").startswith(
                "https://xpui.app.spotify.com/"
            )
        ),
        None,
    )

    if not target:
        raise RuntimeError("Spotify tab not found")

    ws = websocket.create_connection(
        target["webSocketDebuggerUrl"],
        timeout=5,
        suppress_origin=True,
    )

    ws.send(json.dumps({
        "id": 1,
        "method": "Page.reload",
        "params": {"ignoreCache": True},
    }))

    while True:
        response = json.loads(ws.recv())
        if response.get("id") == 1:
            break

    ws.close()

except Exception as error:
    print(f"Sunflower: Spotify refresh skipped: {error}")

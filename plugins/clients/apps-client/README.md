# hopeit.engine apps-client plugin


This library is part of hopeit.engine:

> check: https://github.com/hopeit-git/hopeit.engine


### Install using hopeit.engine extras [apps-client]:

```
pip install hopeit.engine[apps-client]
```

## Configure app connections

`client-example` declares `hopeit.apps-client` as a Python dependency in its
[project manifest](https://github.com/hopeit-git/hopeit.engine/blob/master/apps/examples/client-example/pyproject.toml).

Register a connection under `app_connections`, configure its required
`connection_str` under the same key in `settings`, and list the allowed
targets in the calling event's `connections`. These are the relevant sections
of an app config.

```json
{
  "app_connections": {
    "target-app-conn": {
      "name": "target-app",
      "version": "1.0",
      "client": "hopeit.apps_client.AppsClient"
    }
  },
  "settings": {
    "target-app-conn": {
      "connection_str": "http://target.example"
    }
  },
  "events": {
    "my-event": {
      "type": "GET",
      "connections": [
        {
          "app_connection": "target-app-conn",
          "event": "target-event",
          "type": "GET"
        }
      ]
    }
  }
}
```

For retry, circuit breaker, and route override settings, see
`simple_example_conn` in the
[bundled client example config](https://github.com/hopeit-git/hopeit.engine/blob/master/apps/examples/client-example/config/app-config.json).

### Usage

Call the configured target with `app_call`.

```
    from hopeit.app.client import app_call

    ...

    async def my_event(payload: ..., context: EventContext) -> ResponseDataType:
        response = await app_call(
            "target-app-conn", event="target-event",
            datatype=ResponseDataType, payload=payload, context=context
        )
        return response
    ...

```

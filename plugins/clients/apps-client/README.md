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
Its [app config](https://github.com/hopeit-git/hopeit.engine/blob/master/apps/examples/client-example/config/app-config.json)
registers `hopeit.apps_client.AppsClient` under `app_connections` and lists the
allowed targets under each calling event's `connections`.

In your own app, define the target app and event in the same way.

```
    ...
    "app_connections": {
        "target-app-conn": {
            "name": "target-app",
            "version": "1.0",
            "client": "hopeit.apps_client.AppsClient"
        }
    },
    ...

    "events": {
        "my-event": {
            ...
            "connections": [
                {
                    "app_connection": "target-app-conn",
                    "event": "target-event",
                    "type": "GET"
                }
            ],
            ...
        }
    }
```

Configure the connection under the same key in the app's `settings`.
```
    ...

    "settings": {
        "target-app-conn": {
            "connection_str": "http://host1,http://host2"
        }
    }

```

`connection_str` is required. The bundled client example adds optional settings
under its `simple_example_conn` key.

```
    ...

    "settings": {
        "simple_example_conn": {
            "connection_str": "${HOPEIT_SIMPLE_EXAMPLE_HOSTS}",
            "circuit_breaker_open_failures": 10,
            "circuit_breaker_failure_reset_seconds": 90.0,
            "circuit_breaker_open_seconds": 60.0,
            "retries": 2,
            "retry_backoff_ms": 10,
            "ssl": true,
            "max_connections": 100,
            "max_connections_per_host": 0,
            "dns_cache_ttl": 10,
            "routes_override": {
                "__list-somethings": "simple-example/${HOPEIT_APPS_ROUTE_VERSION}/list-somethings"
            }
        }
    }
```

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

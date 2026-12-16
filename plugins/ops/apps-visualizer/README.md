# hopeit.engine apps-visualizer plugin


This library is part of hopeit.engine:

> check: https://github.com/hopeit-git/hopeit.engine


### Install the visualizer

Add the visualizer, filesystem storage, and Redis Streams to its `uv` project.

```sh
uv add "hopeit.engine[apps-visualizer,fs-storage,redis-streams]"
```

### Configure monitored servers

Install config-manager in each monitored app's environment and load its
plugin config alongside the app config.

```sh
uv add "hopeit.engine[config-manager]"
uv run hopeit_server run --port=8020 \
  --config-files=server-config.json,plugins/ops/config-manager/config/plugin-config.json,my-app-config.json
```

### Start the visualizer

Set the monitored hosts in the visualizer's environment. The bundled OpenAPI
spec covers both config-manager and apps-visualizer, so load both plugin
configs when using it. For both views, follow the
[Redis Streams quick start](https://hopeitengine.readthedocs.io/en/latest/quickstart/redis.html)
to configure the server connection, copy `redis-plugin-config.json`, and set
the Redis environment variables.

```sh
export HOPEIT_APPS_VISUALIZER_HOSTS="http://monitored.example:8020,in-process"

uv run hopeit_server run --port=8098 \
  --config-files=server-config.json,redis-plugin-config.json,plugins/ops/config-manager/config/plugin-config.json,plugins/ops/apps-visualizer/config/plugin-config.json \
  --api-file=plugins/ops/apps-visualizer/api/openapi.json
```

> For a URL in the host list, the visualizer periodically queries that server's config-manager endpoints.

> Using `in-process` as host name local process running apps-visualizer can be monitored also without network load.

> Instead of using an environment variable, list of hosts can be directly added to a customized version of plugin-config.json


### Visualize App events diagram using url:

```
http://host:8098/ops/apps-visualizer
```

### View live activity

Follow the [Log Streamer setup](https://github.com/hopeit-git/hopeit.engine/blob/master/plugins/ops/log-streamer/README.md#run-log-streamer)
on each monitored node. Use the same Redis connection for the visualizer and
Log Streamer. Add `--start-streams` to the visualizer's startup command above
and select **Live**.

To monitor Log Streamer itself, load config-manager on that server and add
its URL to the visualizer's host list.

```
export HOPEIT_APPS_VISUALIZER_HOSTS=$HOPEIT_APPS_VISUALIZER_HOSTS,http://host:8099
```

Restart apps-visualizer with the updated host list.

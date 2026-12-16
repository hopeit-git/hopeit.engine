# hopeit.engine log-streamer plugin

Log Streamer runs separately from your apps, reads logs on each monitored
node, and publishes records for live monitoring.

## Run Log Streamer

In your `uv` project, add Log Streamer, filesystem storage for checkpoints,
and the Redis Streams transport.

```sh
uv add "hopeit.engine[log-streamer,fs-storage,redis-streams]"
```

Configure your server to use the stream backend shared with the visualizer.
Follow the [Redis Streams quick start](https://hopeitengine.readthedocs.io/en/latest/quickstart/redis.html)
to set the server's Redis connection, copy `redis-plugin-config.json`, and set
the Redis environment variables.

Set `logging.console_only` to `false` in each monitored server's config so
it writes log files. Copy the
[Log Streamer plugin config](https://github.com/hopeit-git/hopeit.engine/blob/master/plugins/ops/log-streamer/config/plugin-config.json)
and set `settings.log_reader.logs_path` to the monitored server's
`logging.log_path`, including a trailing slash, such as `work/logs/apps/`.
Set `settings.log_reader.checkpoint_path` to a writable directory. Start
Log Streamer on each monitored node.

```sh
uv run hopeit_server run --port=8099 --start-streams \
  --config-files=server-config.json,redis-plugin-config.json,customized-plugin-config.json
```

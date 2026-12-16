# hopeit.engine basic-auth plugin

Basic-auth is a development-only Hopeit app providing login, refresh, logout,
and token decoding. Install it in editable mode from this plugin directory
when developing the plugin.

```sh
python -m pip install -e .
```

## Wire basic-auth into an app

1. Declare `hopeit.basic-auth` as a Python dependency. See the
   [simple-example project manifest](https://github.com/hopeit-git/hopeit.engine/blob/master/apps/examples/simple-example/pyproject.toml).
2. Add `basic-auth` and its version to the app's `plugins` list. See the
   [simple-example app config](https://github.com/hopeit-git/hopeit.engine/blob/master/apps/examples/simple-example/config/app-config.json).
3. Pass the server config first and the app config last in
   `hopeit_server run --config-files`. Include the
   [basic-auth plugin config](https://github.com/hopeit-git/hopeit.engine/blob/master/plugins/auth/basic-auth/config/plugin-config.json)
   with the other plugin configs between them. The
   [checkout quick start](https://hopeitengine.readthedocs.io/en/latest/quickstart/dev.html)
   shows how to run the bundled example with this order.

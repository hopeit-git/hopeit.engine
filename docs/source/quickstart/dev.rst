Run example application
=======================

Use a development checkout to run the bundled ``simple-example`` app. Make
sure ``uv``, ``make``, and a running Docker installation with Compose are
available. If you need a checkout, clone the repository.

.. code-block:: bash

   git clone https://github.com/hopeit-git/hopeit.engine.git
   cd hopeit.engine

From the repository root, set up the development environment, start Redis, and
run the example on port 8020.

.. code-block:: bash

   make dev
   make start-redis
   make PORT=8020 run-simple-example

``make dev`` uses ``uv`` to prepare the virtual environment and install the
engine, plugins, and examples from the checkout. Use ``uv run --no-sync`` for
individual commands in this prepared environment. ``run-simple-example``
starts ``hopeit_server`` with the server configuration first, the plugin
configurations next, and the app configuration last. It also starts the
stream consumers. The target loads the Redis Streams setup config and defaults
to empty Redis credentials for local development. Open
`the example's API documentation <http://localhost:8020/api/docs>`__.

To debug the app in VS Code, select the checkout's ``.venv`` interpreter and
add the following to ``.vscode/launch.json``. Start Redis before launching the
debugger.

.. code-block:: json

   {
     "version": "0.2.0",
     "configurations": [
       {
         "name": "simple-example",
         "type": "debugpy",
         "request": "launch",
         "module": "hopeit.server.web",
         "console": "integratedTerminal",
         "env": {
           "REDIS_USERNAME": "",
           "REDIS_PASSWORD": ""
         },
         "args": [
           "--port=8020",
           "--start-streams",
           "--config-files=engine/config/dev-local.json,plugins/streams/redis/config/plugin-config.json,plugins/auth/basic-auth/config/plugin-config.json,plugins/ops/config-manager/config/plugin-config.json,apps/examples/simple-example/config/app-config.json",
           "--api-file=apps/examples/simple-example/api/openapi.json"
         ],
         "cwd": "${workspaceFolder}"
       }
     ]
   }

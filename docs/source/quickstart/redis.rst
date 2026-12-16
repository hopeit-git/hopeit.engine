Run with Redis Streams
======================

In the app's ``uv`` project, add the Redis Streams transport.

.. code-block:: bash

   uv add "hopeit.engine[redis-streams]"

Add the ``streams`` section to the server configuration.

.. code-block:: json

   {
     "streams": {
       "stream_manager": "hopeit.redis_streams.RedisStreamManager",
       "connection_str": "redis://localhost:6379"
     }
   }

Copy the
`Redis Streams plugin config <https://github.com/hopeit-git/hopeit.engine/blob/master/plugins/streams/redis/config/plugin-config.json>`__
into the app project as ``redis-plugin-config.json``. Its setup event
initializes the connection pools. For local Redis without authentication,
set both credentials to empty values. For an authenticated server, supply
the credentials through the process environment.

.. code-block:: bash

   export REDIS_USERNAME="" REDIS_PASSWORD=""

From the root of a Hopeit checkout with Docker Compose available, start Redis
with the Makefile.

.. code-block:: bash

   make start-redis

In your app's project directory, load the Redis plugin config after the server
config and before the app config.

.. code-block:: bash

   PYTHONPATH=. uv run hopeit_server run --start-streams \
     --config-files=server.json,redis-plugin-config.json,config.json

See the :doc:`development quick start <dev>` for running the bundled example or
the :doc:`streams tutorial <../tutorials/05-streams>` for building your own app.


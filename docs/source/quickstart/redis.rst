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

From the root of a Hopeit checkout with Docker Compose available, start Redis
with the Makefile.

.. code-block:: bash

   make start-redis

See the :doc:`development quick start <dev>` for running the bundled example or
the :doc:`streams tutorial <../tutorials/05-streams>` for building your own app.


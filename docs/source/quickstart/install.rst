Install hopeit.engine
=====================

hopeit.engine requires Python 3.11 or later. Use the latest supported Python
for new projects. The ``hopeit.engine`` package includes the web server with
OpenAPI support and the command-line tools.

Install it in a virtual environment.

.. code-block:: bash

   python -m venv .venv
   source .venv/bin/activate
   python -m pip install "hopeit.engine"

If your app uses Redis Streams, install the optional transport plugin.

.. code-block:: bash

   python -m pip install "hopeit.engine[redis-streams]"

Continue with the :doc:`first app tutorial <../tutorials/01-first-app>` or
:doc:`set up a development checkout and run the bundled example <dev>`.

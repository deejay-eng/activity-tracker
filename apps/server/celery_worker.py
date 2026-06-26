"""
Celery application configuration.

Run the worker with::

    celery -A celery_worker.celery_app worker --loglevel=info

Run the beat scheduler (if periodic tasks needed later)::

    celery -A celery_worker.celery_app beat --loglevel=info
"""

from __future__ import annotations

import os

from celery import Celery
from dotenv import load_dotenv

load_dotenv()

celery_app = Celery(
    "fake_step_detector",
    broker=os.getenv("CELERY_BROKER_URL", "redis://localhost:6379/0"),
    backend=os.getenv("CELERY_RESULT_BACKEND", "redis://localhost:6379/1"),
)

celery_app.conf.update(
    # Serialisation
    task_serializer="json",
    accept_content=["json"],
    result_serializer="json",
    timezone="UTC",
    enable_utc=True,

    # Reliability
    task_acks_late=True,
    worker_prefetch_multiplier=1,
    task_reject_on_worker_lost=True,

    # Result expiry (7 days)
    result_expires=60 * 60 * 24 * 7,

    # Task routing
    task_routes={
        "src.fraud.tasks.*": {"queue": "fraud"},
    },

    # Auto-discover tasks in these modules
    include=[
        "src.fraud.tasks",
    ],
)


if __name__ == "__main__":
    celery_app.start()

from app import config


def seconds_for(service, mode=None):
    """How long a call to a service may take."""
    settings = config.load(mode)
    speed = SPEEDS.get(service.kind, "normal")
    return settings.TIMEOUT * getattr(settings, "FACTORS", {}).get(speed, 1) + service.grace


SPEEDS = {"bytes": "slow", "report": "slow", "json": "normal"}

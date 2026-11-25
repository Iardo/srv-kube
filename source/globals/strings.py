from source.globals.color import Color

class Strings:
    text_str = {
        "HOST_SELECTION_TITLE": 'Host Selection: ',
        "HOST_SELECTION_TEXT": 'Which host do you want to select? (Input the number): ',
        "SCRIPT_DESCRIPTION_INIT": 'Initialize a host configuration.',
        "SCRIPT_DESCRIPTION_START": 'Starts all the host services leveraging docker-compose.',
        "SCRIPT_DESCRIPTION_STOPS": 'Stops all the host services',
        "SCRIPT_ARG_HELP_HOST": 'The name of the host.',
        "SCRIPT_ARG_HELP_CLEANUP": 'Resets the host back to its initial, service-less state.',
        "SCRIPT_ARG_HELP_UPDATE_ENV_LOCAL": 'Overwrites .env-secrets.local with the freshly generated .env-secrets (development only, normally .env-secrets.local is never touched once it exists).',
    }

    # Only "HOST_SELECTION_TITLE" gets a format, the rest print as-is.
    text_fmt = {
        **{key: value for key, value in text_str.items()},
        "HOST_SELECTION_TITLE": Color.text["type"]["underline"] + text_str["HOST_SELECTION_TITLE"] + Color.text["type"]["reset"],
    }

    @staticmethod
    def get(attr):
        return Strings.text_fmt[attr]
    
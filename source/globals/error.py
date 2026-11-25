from source.globals.color import Color

class Error:
    error_str = {
        "INPUT_NAN": 'Invalid input. Please enter a valid number.',
        "SCRIPT_ARG_HOST_NOT_EXIST": 'The host does not exist. Please check for any typo.',
    }

    error_fmt = {
        key: Color.text["type"]["bold"] + Color.fore["bright"]["red"] + value + Color.text["type"]["reset"]
        for key, value in error_str.items()
    }

    @staticmethod
    def get(attr):
        return Error.error_fmt[attr]
    
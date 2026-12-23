"""Writes env/prod.json for a release from the PROD_ENV_JSON secret, and refuses a wrong one.

Firebase says nothing of a wrong key until a player turns notifications on, and then only that it
got no answer. Copying a key from a chat that hides it has given one of nothing but dots.

    PROD_ENV_JSON='{...}' python3 tool/prod_env.py env/prod.json
"""

import json
import os
import re
import sys

PUBLIC = 'env/firebase.prod.json'

SHAPES = {
    'SUPABASE_URL': r'https://[a-z0-9.-]+',
    'SUPABASE_ANON_KEY': r'[\w.-]{40,}',
    'FIREBASE_API_KEY': r'A[\w-]{38}',
    'FIREBASE_PROJECT_ID': r'[a-z0-9-]+',
    'FIREBASE_SENDER_ID': r'\d+',
    'FIREBASE_ANDROID_APP_ID': r'\d:\d+:android:[0-9a-f]+',
}


def wrong(settings):
    """The names of the settings that can't be right. Never their values."""
    return [
        name
        for name, shape in SHAPES.items()
        if not re.fullmatch(shape, str(settings.get(name, '')), re.ASCII)
    ]


def main(target):
    try:
        settings = json.loads(os.environ['PROD_ENV_JSON'])
    except ValueError:
        sys.exit('::error::PROD_ENV_JSON is not JSON. See docs/android-release.md.')
    with open(PUBLIC, encoding='utf-8') as file:
        settings |= json.load(file)
    if names := wrong(settings):
        sys.exit(f"::error::Wrong or missing in PROD_ENV_JSON: {', '.join(names)}")
    with open(target, 'w', encoding='utf-8') as file:
        json.dump(settings, file)


if __name__ == '__main__':
    main(sys.argv[1])

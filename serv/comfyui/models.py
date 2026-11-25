#!/usr/bin/env python3

# Ruleset
# --------------------
# Reads "data/models.yml" (symlinked from the host's own data folder),
# or the first "host/<host>/data/comfyui/models.yml" when that link does not exist,
# and downloads any listed model that isn't already present into "~/llms/models/comfyui/<category>",
# the central folder ComfyUI's own model folders point to, however it was installed.
#
# A civitai.com URL needs an API key, it is read from the COMFYUI_CIVITAI_API_KEY variable
# or from "host/<host>/.env-secrets.local", and sent only to civitai.com. Without it those models are skipped.

import glob
import os
import subprocess
import sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))

from source.lib.libyaml import load as ymlload, FullLoader

fullpath = os.path.dirname(os.path.abspath(__file__))
conf_path = os.path.join(fullpath, 'data', 'models.yml')
models_path = os.path.expanduser('~/llms/models/comfyui')
KEY_NAME = 'COMFYUI_CIVITAI_API_KEY'

'''
Returns the Civitai API key from the environment, or from the first host secrets file that sets it.
'''
def civitai_key() -> str:
    key = os.environ.get(KEY_NAME, '').strip()
    if key:
        return key

    pattern = os.path.join(fullpath, '..', '..', 'host', '*', '.env-secrets.local')
    for path in sorted(glob.glob(pattern)):
        for line in open(path, 'r'):
            if line.startswith(KEY_NAME + '='):
                key = line.split('=', 1)[1].split(' #', 1)[0].strip()
                if key:
                    return key
    return ''

'''
Downloads a single model into its category folder, skipping it if already present.
'''
def download(category: str, name: str, url: str):
    dest_dir = os.path.join(models_path, category)
    dest = os.path.join(dest_dir, name)
    if os.path.exists(dest):
        print(f'{name} already exists, skipping.')
        return

    header = []
    if 'civitai.com' in url:
        key = civitai_key()
        if not key:
            print(f'{name} needs {KEY_NAME}, skipping.')
            return
        header = ['-H', f'Authorization: Bearer {key}']

    print(f'Downloading {name} ({category}) ...')
    os.makedirs(dest_dir, exist_ok=True)
    subprocess.run(['curl', '-L', '-C', '-', *header, '-o', dest, '--progress-bar', url], check=True)

def main():
    global conf_path
    if not os.path.exists(conf_path):
        found = sorted(glob.glob(os.path.join(fullpath, '..', '..', 'host', '*', 'data', 'comfyui', 'models.yml')))
        conf_path = found[0] if found else conf_path

    if not os.path.exists(conf_path):
        print(f'{conf_path} not found, nothing to do.')
        return

    handle = open(conf_path, 'r')
    conf = ymlload(handle, Loader=FullLoader) or {}
    handle.close()

    for category, entries in (conf.get('models') or {}).items():
        for entry in entries or []:
            download(category, entry['name'], entry['url'])

main()

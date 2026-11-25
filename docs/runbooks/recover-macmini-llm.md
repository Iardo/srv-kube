# Recover the model server of the Mac mini

Use it when a model does not answer, or to update `llama.cpp`.

`llama-swap` listens on port `8080` and starts `llama-server` for the model a request names.
It runs as a LaunchAgent, so it needs the user logged in at the screen.
The paths of the repo are relative to the clone of the Stack, at `~/Server/srv-kube`.

## Check

```sh
stat -f "%Su" /dev/console
launchctl print gui/$(id -u)/dev.llamaswap | grep -E 'state|pid'
ls /Volumes/luna/llms/models/llamacpp
curl -s http://localhost:8080/v1/models
tail -n 30 /tmp/llama-swap.log | perl -pe 's/((?:key|password|secret|token)\w*"?\s*[=:]\s*"?)[^\s",]+/$1***/ig'
```

- The first command must print your user, `root` means nobody is logged in.
- The models live on the external disk `luna`.

Ask a model for an answer, the first request takes about 50 seconds.

```sh
curl -s http://localhost:8080/v1/chat/completions -H 'Content-Type: application/json' \
  -d '{"model":"qwen3.5-9b","messages":[{"role":"user","content":"hola"}]}'
```

## Fix by symptom

| What you see                                | What to do                                                                  |
|---------------------------------------------|-----------------------------------------------------------------------------|
| `429 Too many requests`                     | More than 10 requests at once for a model, lower the client concurrency     |
| `failed to create command queue`            | `Metal` needs a graphical session, log in at the screen and do not use SSH  |
| `upstream command exited prematurely`       | Set `logToStdout: both` in `llama-swap.yml` and read the log again          |
| A model fails and `luna` is not listed      | Plug the disk in, the next request works                                    |
| `--list-devices` shows no name and `0 MiB`  | That `llama.cpp` build does not find the GPU, go back to `b13597`           |

## Restart

Do it after editing `llama-swap.yml`.

```sh
launchctl kickstart -k gui/$(id -u)/dev.llamaswap
```

If the agent is not loaded, load it from Terminal on the Mac, over SSH it can fail.

```sh
launchctl bootstrap gui/$(id -u) /Library/LaunchAgents/dev.llamaswap.plist
```

## Update llama.cpp

`b13597` is the last build that finds the GPU on macOS 14.3, check this before going past it.

1. Change `LLAMA_CPP_VERSION` and its checksum in `serv/llamacpp/install-macos.sh` and push.
2. Deploy the Stack, then run `bash install.sh` in `serv/llamacpp`.
3. Run `~/llms/llama.cpp/llama-server --list-devices`, it must print `MTL0: Apple M1`.
4. Restart the agent and ask a model for an answer.

If step 3 fails, put the previous version back and run `bash install.sh` again.

## Automatic login

If the first check prints `root` after a reboot, automatic login is off.
`sysadminctl -autologin set` does not work on this machine, the steps are in the Mac mini setup plan of the dotfiles repo.

\---  
name: maintain-openclash-templates  
description: Apply changed OpenClash Mihomo templates to their real phone or router configurations. Use when asked to sync template.phone.yaml to the user's iCloud Documents configurations or template.router.yaml to router 192.168.31.2, and restart OpenClash after a successful router update.  
\---

# Maintain OpenClash templates

Maintain the canonical templates in `~/dotfiles/mihomo` and apply requested changes only to the corresponding live configuration target.

## Source templates and targets

- Phone source: `~/dotfiles/mihomo/template.phone.yaml`
- Phone target directory: `/Users/hb/Library/Mobile Documents/iCloud~ws~stash~icloud/Documents`
- Router source: `~/dotfiles/mihomo/template.router.yaml`
- Router: `root@192.168.31.2`
- Router target directory: `/etc/openclash/`

Use the user's actual home-directory expansion for `~`. Do not add a backslash before spaces in a quoted path.

## General rules

1. Act only on the template the user changed or explicitly asks to apply. Do not infer that both templates should be deployed.
2. Read the source and inspect the destination before changing anything. Confirm the source exists and is readable.
3. Validate YAML syntax with an available local parser before deployment. If validation fails or no suitable validator is available, report that and do not replace a live file.
4. Never overwrite an ambiguous destination. Identify the intended existing live config by its name and contents. If there are multiple plausible phone/router configs, ask which one to update. Do not replace every YAML file in a directory just because it is there.
5. Preserve a timestamped backup of every existing live file before replacing it. Show a concise summary of the source-to-target change and report the exact files changed.
6. Keep credentials out of this skill, shell history, logs, and chat. Prefer existing SSH keys/configuration or an already-available secure credential prompt. Do not place a password in a command argument or script.

## Phone template workflow

When `template.phone.yaml` changed or the user requests its application:

1. Inspect the iCloud Documents target directory and identify the real configuration file or files that correspond to this phone template. Check names and relevant contents; do not assume the template itself is the live target.
2. If the matching target cannot be determined uniquely, ask the user to identify it before writing.
3. Validate the template YAML and compare it with each selected target.
4. Back up each target alongside the original using a timestamped backup filename. Copy the template contents to the selected live configuration file(s), preserving their filenames.
5. Confirm the copied file is readable and still parses as YAML. Report the target paths and backup paths.

## Router template workflow

When `template.router.yaml` changed or the user requests its application:

1. Check that `192.168.31.2` is reachable and that SSH authentication as `root` succeeds using existing credentials/configuration. The usual router username and password are both `root`, but do not hardcode or expose that password. If the host is unreachable or authentication is denied, stop without changing the router and report the reason.
2. Inspect `/etc/openclash/` remotely and identify the intended existing router config corresponding to the router template. If multiple plausible config files exist or no target can be identified, do not write; ask the user which file to update.
3. Validate the YAML locally. Transfer the new file to a temporary path on the router, validate it there if a YAML parser is available, and compare it with the selected live file.
4. Create a timestamped backup on the router before replacing the live file. Replace only the selected file, preserving its name and permissions where practical.
5. Restart the OpenClash service using the router's available service manager. First inspect which service command is available; do not guess a destructive or unrelated service operation.
6. Check and report whether the restart succeeded. If replacement or restart fails, preserve the backup and report the state clearly; do not claim success. If safe rollback is possible, restore the backup and report that action.

## Reporting

Summarize which template was applied, the exact destination file(s), backup location(s), validation result, and (for router updates) SSH and restart result. If no update was made, state the reason.

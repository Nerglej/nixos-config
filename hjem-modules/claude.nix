{
  pkgs,
  lib,
  config,
  ...
}:
let
  inherit (lib.modules) mkIf;
  inherit (lib.options) mkEnableOption;

  cfg = config.wil.claude-code;

  claude-wrapped = pkgs.symlinkJoin {
    name = "claude-code";
    paths = [ pkgs.unstable.claude-code ];
    buildInputs = with pkgs; [ makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/claude \
        --set CLAUDE_CONFIG_DIR '${config.xdg.config.directory}/claude'
    '';
  };

  # Reads the hook JSON payload on stdin and sends a desktop notification
  # describing which session (and which subagent, if any) triggered it.
  # Each session gets one notification slot: new events replace the previous
  # notification, and ones that need attention (permission, question) are
  # closed again once Claude moves on.
  claude-notify = pkgs.writeShellApplication {
    name = "claude-notify";
    runtimeInputs = with pkgs; [
      jq
      libnotify
      gnugrep
      gnused
      coreutils
      glib
    ];
    text = ''
      input=$(cat)
      field() { jq -r "$1 // empty" <<<"$input"; }

      event=$(field .hook_event_name)
      session_id=$(field .session_id)
      cwd=$(field .cwd)
      transcript=$(field .transcript_path)
      agent_type=$(field .agent_type)

      project=$(basename "''${cwd:-unknown}")

      # Per-session slot: "<notification id> <kind>", kind = attention|info.
      state_dir=''${XDG_RUNTIME_DIR:-/tmp}/claude-notify
      state=$state_dir/''${session_id:-unknown}
      slot_id="" slot_kind=""
      [[ -r $state ]] && read -r slot_id slot_kind <"$state"

      close_slot() {
        [[ -n $slot_id ]] && gdbus call --session \
          --dest org.freedesktop.Notifications \
          --object-path /org/freedesktop/Notifications \
          --method org.freedesktop.Notifications.CloseNotification "$slot_id" >/dev/null 2>&1
        rm -f "$state"
        exit 0
      }

      # Events that only clean up: the user answered, or Claude moved on.
      case $event in
        UserPromptSubmit | SessionEnd) close_slot ;;
        PostToolUse | PostToolUseFailure | PermissionDenied)
          [[ $slot_kind == attention ]] && close_slot
          exit 0
          ;;
      esac

      # Session name: /rename title > auto-generated title > short session id.
      title=$(field .session_title)
      if [[ -z $title && -r $transcript ]]; then
        title=$(grep -h '"type":"custom-title"' "$transcript" | tail -n1 | jq -r '.customTitle // empty' || true)
        if [[ -z $title ]]; then
          title=$(grep -h '"type":"ai-title"' "$transcript" | tail -n1 | jq -r '.aiTitle // empty' || true)
        fi
      fi
      title=''${title:-''${session_id:0:8}}

      # Collapse whitespace and cap the length of text pulled from the payload.
      shorten() { tr -s '[:space:]' ' ' | cut -c1-"''${1:-200}"; }

      # Escape text for the notification body, which is parsed as markup.
      esc() { sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'; }

      # Layout: title = project, body = session name, then status, then detail.
      urgency=normal
      expire=10000
      detail=""
      kind=attention
      case $event in
        Stop)
          kind=info
          status="Finished"
          ;;
        SubagentStop)
          # Internal helper agents fire this with an empty agent_type; skip them.
          [[ -z $agent_type ]] && exit 0
          # Uses its own notification, so it never replaces a pending request.
          kind=""
          urgency=low
          expire=5000
          status="Subagent $agent_type done"
          ;;
        PermissionRequest)
          urgency=critical
          expire=0
          status="Wants to use $(field .tool_name)''${agent_type:+ (subagent $agent_type)}"
          detail=$(jq -r '.tool_input | .command // .file_path // .url // .pattern // .description // .prompt // empty' <<<"$input" | shorten 200)
          ;;
        Notification)
          ntype=$(field .notification_type)
          case $ntype in
            elicitation*) status="Has a question" ;;
            agent_needs_input) status="Subagent ''${agent_type:+$agent_type }needs input" ;;
            *) status=$(field .message | shorten 200) ;;
          esac
          urgency=critical
          ;;
        StopFailure)
          urgency=critical
          expire=0
          status="Stopped with an error"
          detail=$(jq -r '.error // .message // .reason // empty' <<<"$input" | shorten 200)
          ;;
        *)
          kind=info
          status="$event"
          ;;
      esac

      body="<b>$(esc <<<"$title")</b>"$'\n'"$(esc <<<"$status")"
      [[ -n $detail ]] && body+=$'\n'"<i>$(esc <<<"$detail")</i>"

      args=(
        --app-name="Claude Code"
        --transient
        --urgency="$urgency"
        --expire-time="$expire"
      )
      if [[ -z $kind ]]; then
        notify-send "''${args[@]}" "$project" "$body"
        exit 0
      fi
      [[ -n $slot_id ]] && args+=(--replace-id="$slot_id")
      new_id=$(notify-send "''${args[@]}" --print-id "$project" "$body")
      mkdir -p "$state_dir"
      echo "$new_id $kind" >"$state"
    '';
  };

  notifyHook = matcher: {
    inherit matcher;
    hooks = [
      {
        type = "command";
        command = lib.getExe claude-notify;
      }
    ];
  };
in
{
  options.wil.claude-code = {
    enable = mkEnableOption "claude-code";
  };

  config = mkIf cfg.enable {
    packages = [ claude-wrapped ];

    xdg.config.files."claude/settings.json" = {
      generator = lib.generators.toJSON { };
      value = {
        hooks = {
          PermissionRequest = [ (notifyHook "") ];
          Stop = [ (notifyHook "") ];
          StopFailure = [ (notifyHook "") ];
          SubagentStop = [ (notifyHook "") ];
          # Clean-up only: close the session's pending notification.
          UserPromptSubmit = [ (notifyHook "") ];
          SessionEnd = [ (notifyHook "") ];
          PostToolUse = [ (notifyHook "") ];
          PostToolUseFailure = [ (notifyHook "") ];
          PermissionDenied = [ (notifyHook "") ];
          # permission_prompt is already covered by PermissionRequest.
          Notification = [
            (notifyHook "elicitation_dialog|elicitation_url_dialog|agent_needs_input")
          ];
        };
      };
      clobber = true;
    };
  };
}

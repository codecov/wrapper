#!/usr/bin/env bash

CODECOV_CLI_ARGS=()

CODECOV_CLI_ARGS+=( $(k_arg AUTO_LOAD_PARAMS_FROM) $(v_arg AUTO_LOAD_PARAMS_FROM))
CODECOV_CLI_ARGS+=( $(k_arg ENTERPRISE_URL) $(v_arg ENTERPRISE_URL))
if [ -n "$CODECOV_YML_PATH" ]
then
  CODECOV_CLI_ARGS+=( "--codecov-yml-path" )
  CODECOV_CLI_ARGS+=( "$CODECOV_YML_PATH" )
fi
CODECOV_CLI_ARGS+=( $(write_bool_args CODECOV_DISABLE_TELEM) )
CODECOV_CLI_ARGS+=( $(write_bool_args CODECOV_VERBOSE) )

if [ "$CODECOV_CLI_TYPE" == "codecov-cli" ]; then
  CODECOV_WRAPPER_ID="wrapper-$CODECOV_WRAPPER_VERSION"
  if [ -n "$CODECOV_EXTENSION_NAME" ]; then
    CODECOV_WRAPPER_ID="$CODECOV_EXTENSION_NAME"
    [ -n "$CODECOV_EXTENSION_VERSION" ] && CODECOV_WRAPPER_ID+="-$CODECOV_EXTENSION_VERSION"
  fi
  cli_version=$("$CODECOV_COMMAND" --version 2>/dev/null | awk '{print $NF}')
  IFS=. read -r cli_major cli_minor _ <<< "$cli_version"
  if [[ ! "$CODECOV_WRAPPER_ID" =~ ^[A-Za-z0-9][A-Za-z0-9._+-]{0,63}$ ]]; then
    say "$r==>$x Ignoring invalid extension identifier $b$CODECOV_WRAPPER_ID$x"
  elif [[ "$cli_major" =~ ^[0-9]+$ && "$cli_minor" =~ ^[0-9]+$ ]] && (( cli_major > 11 || (cli_major == 11 && cli_minor >= 4) )); then
    CODECOV_CLI_ARGS+=( "--wrapper" "$CODECOV_WRAPPER_ID" )
  fi
fi

CODECOV_ARGS=()
if [ "$CODECOV_RUN_CMD" == "upload-coverage" ]; then
  . ./set_upload_coverage_args.sh
elif [ "$CODECOV_RUN_CMD" == "empty-upload" ]; then
  . ./set_empty_upload_args.sh
elif [ "$CODECOV_RUN_CMD" == "pr-base-picking" ]; then
  . ./set_pr_base_picking_args.sh
elif [ "$CODECOV_RUN_CMD" == "send-notifications" ]; then
  . ./set_send_notifications_args.sh
else
  exit_if_error "Invalid run command specified: $CODECOV_RUN_CMD"
  exit
fi

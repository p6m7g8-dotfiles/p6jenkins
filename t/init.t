#!/bin/sh

main() {
    local script="$1"
    shift

    . "$P6_DFZ_SRC_P6M7G8_DOTFILES_DIR/p6common/lib/_bootstrap.sh"
    p6_bootstrap "$P6_DFZ_SRC_P6M7G8_DOTFILES_DIR/p6common"

    ROOT=$(cd "$(dirname "$script")/.." && pwd)

    . "$ROOT/init.zsh"

    p6_test_setup "6"

    p6_test_start "p6_jenkins_cli_stub"
    (
        tmp="${TMPDIR:-/tmp}/p6jenkins-$$"
        mkdir -p "$tmp/bin"
        [ -d "$tmp/bin" ] || exit 1

        # stub java: record args and stdin
        printf '%s\n' '#!/bin/sh' \
            'echo "$@" > "$STUB_DIR/args"' \
            'cat > "$STUB_DIR/stdin"' > "$tmp/bin/java"
        chmod +x "$tmp/bin/java"

        STUB_DIR="$tmp"
        export STUB_DIR
        PATH="$tmp/bin:$PATH"
        P6_DFZ_SRC_P6M7G8_DOTFILES_DIR="/dotfiles"

        echo "<job/>" | p6_jenkins_job_create "myjob"
        p6_test_assert_contains "$(cat "$tmp/args")" "create-job myjob" "create args"
        p6_test_assert_eq "$(cat "$tmp/stdin")" "<job/>" "create stdin"

        echo "<job2/>" | p6_jenkins_jobs_update "myjob"
        p6_test_assert_contains "$(cat "$tmp/args")" "update-job myjob" "update args"
        p6_test_assert_eq "$(cat "$tmp/stdin")" "<job2/>" "update stdin"

        p6_test_assert_contains "$(cat "$tmp/args")" "/dotfiles/p6df-jenkins/libexec/jenkins-cli.jar" "jar path"
        p6_test_assert_contains "$(cat "$tmp/args")" "-webSocket" "websocket"

        rm -rf "$tmp"
    )
    p6_test_finish

    p6_test_teardown
}

main "$0" "$@"

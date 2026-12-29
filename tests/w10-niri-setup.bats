#!/usr/bin/env bats
# Tests for workstation/10-niri-setup.sh (Niri + Dux Shell for MacBookAir9,1)

load test_helper

setup() {
    common_setup
    source_script "$WORKSTATION_DIR/10-niri-setup.sh"

    # Default mocks: neither niri nor dms required on build host
    rm -f "${MOCK_BIN}/niri" "${MOCK_BIN}/dms"
}

teardown() {
    common_teardown
}

# ── configure_niri_outputs ───────────────────────────────────────────────────

@test "niri outputs: writes Retina 2560x1600 scale 1.6 config for eDP-1" {
    run configure_niri_outputs

    [ "$status" -eq 0 ]
    local out_file="${TEST_HOME}/.config/niri/dms/outputs.kdl"
    [ -f "$out_file" ]
    grep -q 'output "eDP-1"' "$out_file"
    grep -q 'mode "2560x1600"' "$out_file"
    grep -q 'scale 1.6' "$out_file"
}

@test "niri outputs: skips existing non-empty outputs.kdl without --force" {
    mkdir -p "${TEST_HOME}/.config/niri/dms"
    echo '// custom output' > "${TEST_HOME}/.config/niri/dms/outputs.kdl"

    run configure_niri_outputs

    [ "$status" -eq 0 ]
    [[ "$output" == *"already exists"* ]]
    grep -q "custom output" "${TEST_HOME}/.config/niri/dms/outputs.kdl"
}

@test "niri outputs: backs up and overwrites when FORCE=true" {
    mkdir -p "${TEST_HOME}/.config/niri/dms"
    echo '// old output' > "${TEST_HOME}/.config/niri/dms/outputs.kdl"
    FORCE=true

    run configure_niri_outputs

    [ "$status" -eq 0 ]
    [ -f "${TEST_HOME}/.config/niri/dms/outputs.kdl.bak" ]
    grep -q "scale 1.6" "${TEST_HOME}/.config/niri/dms/outputs.kdl"
}

# ── configure_niri_config ────────────────────────────────────────────────────

@test "niri config: writes MacBookAir9,1 config.kdl with Dux Shell includes" {
    run configure_niri_config

    [ "$status" -eq 0 ]
    local cfg="${TEST_HOME}/.config/niri/config.kdl"
    [ -f "$cfg" ]
    grep -q "Iceunit Niri Configuration" "$cfg"
    grep -q "prefer-no-csd" "$cfg"
    grep -q 'include optional=true "dms/colors.kdl"' "$cfg"
    grep -q 'include optional=true "dms/layout.kdl"' "$cfg"
    grep -q 'include optional=true "dms/outputs.kdl"' "$cfg"
    grep -q 'include optional=true "dms/binds.kdl"' "$cfg"
}

@test "niri config: configures Apple trackpad and keyboard backlight keys" {
    run configure_niri_config

    local cfg="${TEST_HOME}/.config/niri/config.kdl"
    grep -q "natural-scroll" "$cfg"
    grep -q 'click-method "clickfinger"' "$cfg"
    grep -q "smc::kbd_backlight" "$cfg"
    grep -q "apple::kbd_backlight" "$cfg"
}

@test "niri config: configures Dux Shell IPC spotlight, lock, lid-close, and ghostty" {
    run configure_niri_config

    local cfg="${TEST_HOME}/.config/niri/config.kdl"
    grep -q 'spawn "ghostty"' "$cfg"
    grep -q '"spotlight" "toggle"' "$cfg"
    grep -q '"lock" "lock"' "$cfg"
    grep -q "lid-close" "$cfg"
}

@test "niri config: backs up pre-existing non-Iceunit /etc/skel config.kdl" {
    mkdir -p "${TEST_HOME}/.config/niri"
    echo 'spawn-at-startup "waybar"' > "${TEST_HOME}/.config/niri/config.kdl"

    run configure_niri_config

    [ "$status" -eq 0 ]
    [ -f "${TEST_HOME}/.config/niri/config.kdl.bak" ]
    grep -q "waybar" "${TEST_HOME}/.config/niri/config.kdl.bak"
    ! grep -q "waybar" "${TEST_HOME}/.config/niri/config.kdl"
    grep -q "Iceunit Niri Configuration" "${TEST_HOME}/.config/niri/config.kdl"
}

@test "niri config: skips when already managed by Iceunit" {
    mkdir -p "${TEST_HOME}/.config/niri"
    echo '// Iceunit Niri Configuration' > "${TEST_HOME}/.config/niri/config.kdl"

    run configure_niri_config

    [ "$status" -eq 0 ]
    [[ "$output" == *"already managed"* ]]
}

# ── setup_dms_service ────────────────────────────────────────────────────────

@test "dms service: creates niri.service.wants/dms.service symlink" {
    run setup_dms_service

    [ "$status" -eq 0 ]
    [ -L "${TEST_HOME}/.config/systemd/user/niri.service.wants/dms.service" ]
}

@test "dms service: runs dms setup when dms binary is installed" {
    mock_command dms 0

    run setup_dms_service

    [ "$status" -eq 0 ]
    assert_mock_called_with dms "setup"
}

@test "wayland polish: writes environment.d Wayland drop-in and Retina Ghostty config" {
    run configure_wayland_Polish

    [ "$status" -eq 0 ]
    [ -f "${TEST_HOME}/.config/environment.d/10-iceunit-wayland.conf" ]
    grep -q "ELECTRON_OZONE_PLATFORM_HINT=auto" "${TEST_HOME}/.config/environment.d/10-iceunit-wayland.conf"
    [ -f "${TEST_HOME}/.config/ghostty/config" ]
    grep -q "JetBrainsMono Nerd Font" "${TEST_HOME}/.config/ghostty/config"
}

# ── validate_setup ───────────────────────────────────────────────────────────

@test "validate setup: runs niri validate when niri binary present" {
    configure_niri_config
    mock_command niri 0

    run validate_setup

    [ "$status" -eq 0 ]
    assert_mock_called_with niri "validate"
    [[ "$output" == *"passed validation"* ]]
}

@test "validate setup: fails when niri validate reports syntax error" {
    configure_niri_config
    mock_command niri 1

    run validate_setup

    [ "$status" -eq 1 ]
    [[ "$output" == *"failed validation"* ]]
}

# ── runnable flags & standards ───────────────────────────────────────────────

@test "niri-setup: runs in dry-run mode without writing files" {
    prepare_runnable_script "$WORKSTATION_DIR/10-niri-setup.sh"
    run bash "$RUNNABLE_SCRIPT" --dry-run
    [ "$status" -eq 0 ]
    [[ "$output" == *"DRY-RUN"* ]]
    [ ! -f "${TEST_HOME}/.config/niri/config.kdl" ]
}

@test "niri-setup: accepts --yes --dry-run from Go installer" {
    prepare_runnable_script "$WORKSTATION_DIR/10-niri-setup.sh"
    run bash "$RUNNABLE_SCRIPT" --yes --dry-run
    [ "$status" -eq 0 ]
}

@test "niri-setup: --help shows usage" {
    prepare_runnable_script "$WORKSTATION_DIR/10-niri-setup.sh"
    assert_help_shows_usage
}

@test "niri-setup: uses #!/usr/bin/env bash" {
    assert_shebang "$WORKSTATION_DIR/10-niri-setup.sh"
}

@test "niri-setup: no emoji in output" {
    assert_no_emoji "$WORKSTATION_DIR/10-niri-setup.sh"
}

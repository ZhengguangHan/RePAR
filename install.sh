#!/bin/bash
# ============================================================================
# RePAR Toolkit Installer
# Installs skills, agents, commands, and AGENTS.md into your project or global config.
# ============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERSION="1.0.0"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# ============================================================================
# Helper Functions
# ============================================================================

print_header() {
    echo ""
    echo -e "${CYAN}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${NC}  ${BOLD}RePAR Toolkit Installer v${VERSION}${NC}                            ${CYAN}║${NC}"
    echo -e "${CYAN}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
}

print_step() {
    echo -e "${BLUE}[*]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[+]${NC} $1"
}

print_warn() {
    echo -e "${YELLOW}[!]${NC} $1"
}

print_error() {
    echo -e "${RED}[x]${NC} $1"
}

print_info() {
    echo -e "    $1"
}

copy_dir() {
    local src="$1"
    local dst="$2"
    local name="$3"

    if [[ -d "$dst" ]]; then
        print_warn "$name already exists at $dst — overwriting"
        rm -rf "$dst"
    fi
    cp -r "$src" "$dst"
    print_success "Installed $name"
}

copy_file() {
    local src="$1"
    local dst="$2"
    local name="$3"

    if [[ -f "$dst" ]]; then
        print_warn "$name already exists at $dst — overwriting"
    fi
    cp "$src" "$dst"
    print_success "Installed $name"
}

# ============================================================================
# Verify source repo
# ============================================================================

verify_source() {
    local missing=0
    for item in agents skills commands rules/AGENTS.md; do
        if [[ ! -e "$SCRIPT_DIR/$item" ]]; then
            print_error "Missing source: $SCRIPT_DIR/$item"
            missing=1
        fi
    done
    if [[ $missing -eq 1 ]]; then
        print_error "Source repository is incomplete. Aborting."
        exit 1
    fi
}

# ============================================================================
# Environment Selection
# ============================================================================

select_environment() {
    echo -e "${BOLD}Select target environment:${NC}"
    echo ""
    echo "  1) Cursor  — Install to .cursor/ directories"
    echo "  2) Claude  — Install to .claude/ and project root"
    echo ""
    read -rp "Choose (1/2): " env_choice

    case "$env_choice" in
        1) TARGET_ENV="cursor" ;;
        2) TARGET_ENV="claude" ;;
        *)
            print_error "Invalid choice. Aborting."
            exit 1
            ;;
    esac
    echo ""
    print_step "Target environment: ${BOLD}${TARGET_ENV}${NC}"
}

# ============================================================================
# Scope Selection (project vs global)
# ============================================================================

select_scope() {
    echo ""
    echo -e "${BOLD}Select installation scope:${NC}"
    echo ""
    echo "  1) Project  — Install into current project directory"
    echo "  2) Global   — Install into user home (~/.cursor/ or ~/.claude/)"
    echo ""
    read -rp "Choose (1/2): " scope_choice

    case "$scope_choice" in
        1) INSTALL_SCOPE="project" ;;
        2) INSTALL_SCOPE="global" ;;
        *)
            print_error "Invalid choice. Aborting."
            exit 1
            ;;
    esac
    echo ""
    print_step "Installation scope: ${BOLD}${INSTALL_SCOPE}${NC}"
}

# ============================================================================
# Target Directory Resolution
# ============================================================================

resolve_target_dir() {
    if [[ "$INSTALL_SCOPE" == "global" ]]; then
        if [[ "$TARGET_ENV" == "cursor" ]]; then
            TARGET_BASE="$HOME/.cursor"
        else
            TARGET_BASE="$HOME/.claude"
        fi
    else
        # Project scope — use current working directory
        TARGET_BASE="$(pwd)"
        if [[ "$TARGET_ENV" == "cursor" ]]; then
            TARGET_BASE="$(pwd)/.cursor"
        fi
        # For Claude project scope, install to project root directly
    fi

    print_step "Target base: ${BOLD}${TARGET_BASE}${NC}"
}

# ============================================================================
# Component Selection
# ============================================================================

select_components() {
    echo ""
    echo -e "${BOLD}Select components to install:${NC}"
    echo ""
    echo "  1) All         — Skills + Agents + Commands + rules/AGENTS.md"
    echo "  2) Skills      — Reusable skill packages (skills/)"
    echo "  3) Agents      — Agent role definitions (agents/)"
    echo "  4) Commands    — Custom slash commands (commands/)"
    echo "  5) AGENTS.md   — Agent orchestration guide"
    echo "  6) Pick & choose (interactive)"
    echo ""
    read -rp "Choose (1-6): " component_choice

    INSTALL_SKILLS=false
    INSTALL_AGENTS=false
    INSTALL_COMMANDS=false
    INSTALL_AGENTSMD=false

    case "$component_choice" in
        1)
            INSTALL_SKILLS=true
            INSTALL_AGENTS=true
            INSTALL_COMMANDS=true
            INSTALL_AGENTSMD=true
            ;;
        2) INSTALL_SKILLS=true ;;
        3) INSTALL_AGENTS=true ;;
        4) INSTALL_COMMANDS=true ;;
        5) INSTALL_AGENTSMD=true ;;
        6)
            echo ""
            read -rp "  Install skills? (y/n): " yn
            [[ "$yn" =~ ^[Yy] ]] && INSTALL_SKILLS=true
            read -rp "  Install agents? (y/n): " yn
            [[ "$yn" =~ ^[Yy] ]] && INSTALL_AGENTS=true
            read -rp "  Install commands? (y/n): " yn
            [[ "$yn" =~ ^[Yy] ]] && INSTALL_COMMANDS=true
            read -rp "  Install AGENTS.md? (y/n): " yn
            [[ "$yn" =~ ^[Yy] ]] && INSTALL_AGENTSMD=true
            ;;
        *)
            print_error "Invalid choice. Aborting."
            exit 1
            ;;
    esac
}

# ============================================================================
# Installation Functions
# ============================================================================

install_skills() {
    echo ""
    print_step "Installing skills..."

    local skills_dst
    if [[ "$TARGET_ENV" == "cursor" ]]; then
        if [[ "$INSTALL_SCOPE" == "global" ]]; then
            skills_dst="$HOME/.cursor/skills"
        else
            # Project-level: skills/ at project root
            skills_dst="$(pwd)/skills"
        fi
    else
        # Claude
        if [[ "$INSTALL_SCOPE" == "global" ]]; then
            skills_dst="$HOME/.claude/skills"
        else
            skills_dst="$(pwd)/skills"
        fi
    fi

    mkdir -p "$skills_dst"

    local count=0
    for skill_dir in "$SCRIPT_DIR/skills"/*/; do
        local skill_name
        skill_name=$(basename "$skill_dir")
        copy_dir "$skill_dir" "$skills_dst/$skill_name" "skill: $skill_name"
        count=$((count + 1))
    done

    print_success "Installed $count skills to $skills_dst"
}

install_agents() {
    echo ""
    print_step "Installing agents..."

    local agents_dst
    if [[ "$TARGET_ENV" == "cursor" ]]; then
        if [[ "$INSTALL_SCOPE" == "global" ]]; then
            agents_dst="$HOME/.cursor/agents"
        else
            agents_dst="$(pwd)/agents"
        fi
    else
        # Claude
        if [[ "$INSTALL_SCOPE" == "global" ]]; then
            agents_dst="$HOME/.claude/agents"
        else
            agents_dst="$(pwd)/agents"
        fi
    fi

    mkdir -p "$agents_dst"

    local count=0
    for agent_file in "$SCRIPT_DIR/agents"/*.md; do
        local agent_name
        agent_name=$(basename "$agent_file")
        copy_file "$agent_file" "$agents_dst/$agent_name" "agent: ${agent_name%.md}"
        count=$((count + 1))
    done

    print_success "Installed $count agents to $agents_dst"
}

install_commands() {
    echo ""
    print_step "Installing commands..."

    local commands_dst
    if [[ "$TARGET_ENV" == "cursor" ]]; then
        if [[ "$INSTALL_SCOPE" == "global" ]]; then
            commands_dst="$HOME/.cursor/commands"
        else
            commands_dst="$(pwd)/.cursor/commands"
        fi
    else
        # Claude — commands map to custom slash commands or docs
        if [[ "$INSTALL_SCOPE" == "global" ]]; then
            commands_dst="$HOME/.claude/commands"
        else
            commands_dst="$(pwd)/.claude/commands"
        fi
    fi

    mkdir -p "$commands_dst"

    local count=0
    for cmd_file in "$SCRIPT_DIR/commands"/*.md; do
        local cmd_name
        cmd_name=$(basename "$cmd_file")
        copy_file "$cmd_file" "$commands_dst/$cmd_name" "command: ${cmd_name%.md}"
        count=$((count + 1))
    done

    print_success "Installed $count commands to $commands_dst"
}

install_agents_md() {
    echo ""
    print_step "Installing AGENTS.md..."

    local agentsmd_dir
    local agentsmd_dst
    if [[ "$TARGET_ENV" == "cursor" ]]; then
        if [[ "$INSTALL_SCOPE" == "global" ]]; then
            agentsmd_dir="$HOME/.cursor/rules"
        else
            agentsmd_dir="$(pwd)/.cursor/rules"
        fi
    else
        # Claude
        if [[ "$INSTALL_SCOPE" == "global" ]]; then
            agentsmd_dir="$HOME/.claude/rules"
        else
            agentsmd_dir="$(pwd)/.claude/rules"
        fi
    fi

    mkdir -p "$agentsmd_dir"
    agentsmd_dst="$agentsmd_dir/AGENTS.md"
    copy_file "$SCRIPT_DIR/rules/AGENTS.md" "$agentsmd_dst" "AGENTS.md"
}

# ============================================================================
# Summary
# ============================================================================

print_summary() {
    echo ""
    echo -e "${CYAN}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${NC}  ${BOLD}Installation Complete${NC}                                      ${CYAN}║${NC}"
    echo -e "${CYAN}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "  Environment:  ${BOLD}${TARGET_ENV}${NC}"
    echo -e "  Scope:        ${BOLD}${INSTALL_SCOPE}${NC}"
    echo ""
    echo "  Installed:"
    $INSTALL_SKILLS   && echo -e "    ${GREEN}+${NC} Skills       ($(ls -1 "$SCRIPT_DIR/skills" | wc -l | tr -d ' ') packages)"
    $INSTALL_AGENTS   && echo -e "    ${GREEN}+${NC} Agents       ($(ls -1 "$SCRIPT_DIR/agents"/*.md | wc -l | tr -d ' ') agents)"
    $INSTALL_COMMANDS && echo -e "    ${GREEN}+${NC} Commands     ($(ls -1 "$SCRIPT_DIR/commands"/*.md | wc -l | tr -d ' ') commands)"
    $INSTALL_AGENTSMD && echo -e "    ${GREEN}+${NC} AGENTS.md    (orchestration guide)"
    echo ""

    if [[ "$TARGET_ENV" == "cursor" ]]; then
        echo -e "  ${YELLOW}Next steps:${NC}"
        echo "    1. Open your project in Cursor"
        echo "    2. Agents and skills are auto-detected"
        echo "    3. Commands available via / in chat"
        echo "    4. See AGENTS.md for orchestration workflows"
    else
        echo -e "  ${YELLOW}Next steps:${NC}"
        echo "    1. Agents are available in your Claude environment"
        echo "    2. Skills provide methodology guidance"
        echo "    3. See AGENTS.md for orchestration workflows"
    fi
    echo ""
}

# ============================================================================
# Uninstall Function
# ============================================================================

uninstall() {
    echo ""
    print_step "Uninstalling toolkit..."

    local base
    if [[ "$INSTALL_SCOPE" == "global" ]]; then
        if [[ "$TARGET_ENV" == "cursor" ]]; then
            base="$HOME/.cursor"
        else
            base="$HOME/.claude"
        fi

        [[ -d "$base/skills" ]] && rm -rf "$base/skills" && print_success "Removed global skills"
        [[ -d "$base/agents" ]] && rm -rf "$base/agents" && print_success "Removed global agents"
        [[ -d "$base/commands" ]] && rm -rf "$base/commands" && print_success "Removed global commands"
        [[ -f "$base/rules/AGENTS.md" ]] && rm -f "$base/rules/AGENTS.md" && print_success "Removed global rules/AGENTS.md"
    else
        local project_dir="$(pwd)"
        [[ -d "$project_dir/skills" ]] && rm -rf "$project_dir/skills" && print_success "Removed skills/"
        [[ -d "$project_dir/agents" ]] && rm -rf "$project_dir/agents" && print_success "Removed agents/"

        if [[ "$TARGET_ENV" == "cursor" ]]; then
            [[ -f "$project_dir/.cursor/rules/AGENTS.md" ]] && rm -f "$project_dir/.cursor/rules/AGENTS.md" && print_success "Removed .cursor/rules/AGENTS.md"
            [[ -d "$project_dir/.cursor/commands" ]] && rm -rf "$project_dir/.cursor/commands" && print_success "Removed .cursor/commands/"
        else
            [[ -f "$project_dir/.claude/rules/AGENTS.md" ]] && rm -f "$project_dir/.claude/rules/AGENTS.md" && print_success "Removed .claude/rules/AGENTS.md"
            [[ -d "$project_dir/.claude/commands" ]] && rm -rf "$project_dir/.claude/commands" && print_success "Removed .claude/commands/"
        fi
    fi

    echo ""
    print_success "Uninstall complete."
}

# ============================================================================
# Main
# ============================================================================

main() {
    print_header
    verify_source

    # Check for --uninstall flag
    if [[ "${1:-}" == "--uninstall" ]]; then
        select_environment
        select_scope
        resolve_target_dir
        uninstall
        exit 0
    fi

    select_environment
    select_scope
    resolve_target_dir
    select_components

    # Confirm
    echo ""
    read -rp "Proceed with installation? (y/n): " confirm
    if [[ ! "$confirm" =~ ^[Yy] ]]; then
        print_warn "Installation cancelled."
        exit 0
    fi

    # Install selected components
    $INSTALL_SKILLS   && install_skills
    $INSTALL_AGENTS   && install_agents
    $INSTALL_COMMANDS && install_commands
    $INSTALL_AGENTSMD && install_agents_md

    print_summary
}

main "$@"

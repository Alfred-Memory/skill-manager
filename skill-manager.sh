#!/bin/bash
#
# Skill Manager - Manage OpenClaw skills
# Usage: skill-manager [command] [args]
#

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# Config
SKILLS_DIR="${SKILLS_DIR:-skills}"
CONFIG_FILE="${CONFIG_FILE:-.openclaw/config.yaml}"
DISABLED_MARKER=".disabled"

# Show help
show_help() {
    cat << 'HELP'
Skill Manager - Manage OpenClaw Skills

USAGE:
    skill-manager list              List all available skills
    skill-manager check <skill>     Check if skill is enabled
    skill-manager enable <skill>    Enable a skill
    skill-manager disable <skill>   Disable a skill
    skill-manager access            Show which skills this agent can access
    skill-manager create <name>     Create a new skill scaffold
    skill-manager info <skill>      Show detailed info about a skill
    skill-manager help              Show this help message

EXAMPLES:
    skill-manager list
    skill-manager check github
    skill-manager enable github
    skill-manager disable weather
    skill-manager access
    skill-manager create my-skill "My skill description"
HELP
}

# List all skills
list_skills() {
    echo -e "${BLUE}📦 Available Skills${NC}"
    echo ""
    
    if [ ! -d "$SKILLS_DIR" ]; then
        echo -e "${RED}❌ Skills directory not found: $SKILLS_DIR${NC}"
        exit 1
    fi
    
    local count=0
    local enabled_count=0
    local disabled_count=0
    
    for skill_dir in "$SKILLS_DIR"/*/; do
        if [ -d "$skill_dir" ]; then
            local skill_name=$(basename "$skill_dir")
            local skill_md="$skill_dir/SKILL.md"
            
            if [ -f "$skill_md" ]; then
                # Extract description from SKILL.md
                local description=$(grep "^description:" "$skill_md" 2>/dev/null | head -1 | sed 's/description: *//' | tr -d '"' || echo "No description")
                
                # Check if enabled
                if is_skill_enabled "$skill_name"; then
                    echo -e "${GREEN}✓${NC} $skill_name ${GREEN}(enabled)${NC}"
                    ((enabled_count++))
                else
                    echo -e "${YELLOW}○${NC} $skill_name ${YELLOW}(disabled)${NC}"
                    ((disabled_count++))
                fi
                
                echo "   $description"
                echo ""
                ((count++))
            fi
        fi
    done
    
    echo -e "${CYAN}Total: $count skills (${GREEN}$enabled_count enabled${NC}, ${YELLOW}$disabled_count disabled${NC})${NC}"
}

# Check if a skill is enabled
is_skill_enabled() {
    local skill_name=$1
    local skill_dir="$SKILLS_DIR/$skill_name"
    
    # Check if directory and SKILL.md exist
    if [ ! -d "$skill_dir" ] || [ ! -f "$skill_dir/SKILL.md" ]; then
        return 1
    fi
    
    # Check if disabled marker exists
    if [ -f "$skill_dir/$DISABLED_MARKER" ]; then
        return 1
    fi
    
    return 0
}

# Enable a skill
enable_skill() {
    local skill_name=$1
    
    if [ -z "$skill_name" ]; then
        echo -e "${RED}❌ Error: No skill name provided${NC}"
        echo "Usage: skill-manager enable <skill-name>"
        exit 1
    fi
    
    local skill_dir="$SKILLS_DIR/$skill_name"
    local marker_file="$skill_dir/$DISABLED_MARKER"
    
    # Check if skill exists
    if [ ! -d "$skill_dir" ]; then
        echo -e "${RED}❌ Skill not found: $skill_name${NC}"
        exit 1
    fi
    
    if [ ! -f "$skill_dir/SKILL.md" ]; then
        echo -e "${RED}❌ Invalid skill: SKILL.md missing${NC}"
        exit 1
    fi
    
    # Check if already enabled
    if is_skill_enabled "$skill_name"; then
        echo -e "${GREEN}✓ Skill '$skill_name' is already enabled${NC}"
        return 0
    fi
    
    # Remove disabled marker
    if [ -f "$marker_file" ]; then
        rm "$marker_file"
        echo -e "${GREEN}✅ Skill '$skill_name' has been enabled${NC}"
    else
        echo -e "${GREEN}✓ Skill '$skill_name' is enabled${NC}"
    fi
}

# Disable a skill
disable_skill() {
    local skill_name=$1
    
    if [ -z "$skill_name" ]; then
        echo -e "${RED}❌ Error: No skill name provided${NC}"
        echo "Usage: skill-manager disable <skill-name>"
        exit 1
    fi
    
    local skill_dir="$SKILLS_DIR/$skill_name"
    local marker_file="$skill_dir/$DISABLED_MARKER"
    
    # Check if skill exists
    if [ ! -d "$skill_dir" ]; then
        echo -e "${RED}❌ Skill not found: $skill_name${NC}"
        exit 1
    fi
    
    if [ ! -f "$skill_dir/SKILL.md" ]; then
        echo -e "${RED}❌ Invalid skill: SKILL.md missing${NC}"
        exit 1
    fi
    
    # Check if already disabled
    if ! is_skill_enabled "$skill_name"; then
        echo -e "${YELLOW}⚠ Skill '$skill_name' is already disabled${NC}"
        return 0
    fi
    
    # Create disabled marker
    touch "$marker_file"
    echo -e "${YELLOW}⏸️  Skill '$skill_name' has been disabled${NC}"
}

# Check specific skill
check_skill() {
    local skill_name=$1
    
    if [ -z "$skill_name" ]; then
        echo -e "${RED}❌ Error: No skill name provided${NC}"
        echo "Usage: skill-manager check <skill-name>"
        exit 1
    fi
    
    local skill_dir="$SKILLS_DIR/$skill_name"
    local skill_md="$skill_dir/SKILL.md"
    
    echo -e "${BLUE}🔍 Checking skill: $skill_name${NC}"
    echo ""
    
    # Check if exists
    if [ ! -d "$skill_dir" ]; then
        echo -e "${RED}❌ Skill not found: $skill_name${NC}"
        echo "   Location: $skill_dir"
        exit 1
    fi
    
    # Check SKILL.md
    if [ -f "$skill_md" ]; then
        echo -e "${GREEN}✓ SKILL.md exists${NC}"
        
        # Parse metadata
        local name=$(grep "^name:" "$skill_md" | head -1 | sed 's/name: *//' | tr -d '"')
        local description=$(grep "^description:" "$skill_md" | head -1 | sed 's/description: *//' | tr -d '"')
        
        echo "   Name: $name"
        echo "   Description: $description"
        
        # Check required binaries
        local bins=$(grep -A 5 "requires:" "$skill_md" | grep "bins:" | sed 's/.*bins: *//' | tr -d '[]"')
        if [ -n "$bins" ]; then
            echo "   Required binaries: $bins"
        fi
        
        # Check allowed tools
        local allowed=$(grep -A 10 "allow:" "$skill_md" | grep -o '"[^"]*"' | tr '\n' ' ' | tr -d '"')
        if [ -n "$allowed" ]; then
            echo "   Allowed tools: $allowed"
        fi
        
    else
        echo -e "${RED}❌ SKILL.md missing${NC}"
    fi
    
    # Check executable
    if [ -f "$skill_dir/$skill_name.sh" ]; then
        if [ -x "$skill_dir/$skill_name.sh" ]; then
            echo -e "${GREEN}✓ Executable: $skill_name.sh${NC}"
        else
            echo -e "${YELLOW}⚠ Script exists but not executable${NC}"
        fi
    else
        echo -e "${YELLOW}⚠ No executable script${NC}"
    fi
    
    # Check if enabled
    echo ""
    if is_skill_enabled "$skill_name"; then
        echo -e "${GREEN}✅ Skill is ENABLED${NC}"
        echo "   Use 'skill-manager disable $skill_name' to disable"
    else
        echo -e "${YELLOW}⏸️  Skill is DISABLED${NC}"
        if [ -f "$skill_dir/$DISABLED_MARKER" ]; then
            echo "   Use 'skill-manager enable $skill_name' to enable"
        fi
    fi
}

# Show which skills this agent can access
show_access() {
    echo -e "${BLUE}🔐 Skill Access for This Agent${NC}"
    echo ""
    
    # Check runtime info
    echo -e "${CYAN}Environment:${NC}"
    echo "  Host: $(hostname 2>/dev/null || echo 'unknown')"
    echo "  Working Dir: $(pwd)"
    echo "  Skills Dir: $SKILLS_DIR"
    echo ""
    
    # List accessible skills
    echo -e "${CYAN}Accessible Skills:${NC}"
    
    local accessible=0
    for skill_dir in "$SKILLS_DIR"/*/; do
        if [ -d "$skill_dir" ]; then
            local skill_name=$(basename "$skill_dir")
            
            if [ -f "$skill_dir/SKILL.md" ]; then
                # Check if enabled
                if is_skill_enabled "$skill_name"; then
                    echo -e "  ${GREEN}✓${NC} $skill_name"
                    ((accessible++))
                else
                    echo -e "  ${YELLOW}○${NC} $skill_name (disabled)"
                fi
            fi
        fi
    done
    
    echo ""
    echo -e "${CYAN}Total accessible: $accessible${NC}"
    
    # Check for any config restrictions
    echo ""
    echo -e "${CYAN}Configuration:${NC}"
    if [ -f "$CONFIG_FILE" ]; then
        echo "  Config file: $CONFIG_FILE (exists)"
        # Try to read tools.allow if possible
        if grep -q "tools.allow" "$CONFIG_FILE" 2>/dev/null; then
            local allowed=$(grep "tools.allow" "$CONFIG_FILE" | head -1)
            echo "  $allowed"
        fi
    else
        echo "  Config file: $CONFIG_FILE (not found)"
    fi
}

# Main command dispatcher
main() {
    local command=${1:-help}
    
    case "$command" in
        list|ls)
            list_skills
            ;;
        enable|on)
            enable_skill "$2"
            ;;
        disable|off)
            disable_skill "$2"
            ;;
        check|status)
            check_skill "$2"
            ;;
        access|env|whoami)
            show_access
            ;;
        create|new)
            echo "Use: ./create-skill.sh $2 \"description\""
            ;;
        info|details)
            check_skill "$2"
            ;;
        help|--help|-h|*)
            show_help
            ;;
    esac
}

main "$@"

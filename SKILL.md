---
name: skill-manager
description: "Manage OpenClaw skills - list, check status, verify access, and inspect skill configurations"
metadata:
  {
    "openclaw":
      {
        "requires": { "bins": ["bash", "grep", "sed"] },
        "allow": ["exec", "read"]
      }
  }
---

# Skill Manager

Manage OpenClaw skills - list all skills, check which are enabled, and verify which skills this agent/container can access.

## Commands

### List All Skills
```bash
skill-manager list
```
Shows all skills in the skills/ directory with their status (enabled/disabled) and descriptions.

### Check Specific Skill
```bash
skill-manager check <skill-name>
```
Shows detailed information about a skill:
- Whether SKILL.md exists and is valid
- Required binaries
- Allowed tools
- Whether executable script exists
- Enabled/disabled status

### Check Agent Access
```bash
skill-manager access
```
Shows which skills this specific agent/container can access based on:
- File permissions
- Configuration allowlist
- Runtime environment

### Show Help
```bash
skill-manager help
```

## Examples

```bash
# List all available skills
skill-manager list

# Check if github skill is properly configured
skill-manager check github

# See what this agent can access
skill-manager access

# Get detailed info about website-audit skill
skill-manager info website-audit
```

## Output Format

**List output:**
```
✓ skill-name (enabled)
   Description of what it does

○ another-skill (disabled)
   Another description
```

**Access output:**
```
Environment:
  Host: Mac-mini
  Working Dir: /workspace
  Skills Dir: skills

Accessible Skills:
  ✓ github
  ✓ website-audit
  ✓ skill-manager
```

## Use Cases

1. **Audit available tools**: See what skills are installed
2. **Debug permissions**: Check why a skill isn't working
3. **Verify access**: Confirm which skills this container can use
4. **Inspect configurations**: View skill metadata and requirements

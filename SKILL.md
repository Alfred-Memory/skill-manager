---
name: skill-manager
description: "Manage OpenClaw skills - list, check status, enable/disable, verify access, and inspect skill configurations"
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

Manage OpenClaw skills - list all skills, check which are enabled, enable/disable skills, and verify which skills this agent/container can access.

## Commands

### List All Skills
```bash
skill-manager list
```
Shows all skills in the skills/ directory with their status (enabled/disabled) and descriptions.

### Enable a Skill
```bash
skill-manager enable <skill-name>
```
Enables a skill by removing its `.disabled` marker file. Skills are enabled by default unless explicitly disabled.

### Disable a Skill
```bash
skill-manager disable <skill-name>
```
Disables a skill by creating a `.disabled` marker file in the skill directory. Disabled skills won't be loaded by OpenClaw.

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

# Disable a skill you don't need
skill-manager disable weather

# Re-enable it later
skill-manager enable weather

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

**Enable/Disable output:**
```
✅ Skill 'github' has been enabled
⏸️  Skill 'weather' has been disabled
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

## How Enable/Disable Works

Skills are disabled by creating a `.disabled` marker file in the skill directory. This is a simple convention that:
- Doesn't delete any files
- Makes it easy to see which skills are disabled
- Allows quick toggling without complex config changes

The skill directory structure looks like:
```
skills/
├── github/
│   ├── SKILL.md
│   └── skill.sh
├── weather/
│   ├── SKILL.md
│   ├── .disabled    ← This file means the skill is disabled
│   └── skill.sh
└── ...
```

## Use Cases

1. **Audit available tools**: See what skills are installed
2. **Debug permissions**: Check why a skill isn't working
3. **Toggle skills**: Enable/disable skills you need/don't need
4. **Verify access**: Confirm which skills this container can use
5. **Inspect configurations**: View skill metadata and requirements

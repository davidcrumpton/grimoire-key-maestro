# Moving Secrets Between Projects

The Grimoire Key Maestro (GKM) now supports moving secrets between projects. This is useful when you need to reorganize your secrets, merge projects, or migrate from one project structure to another.

## Syntax

```bash
gkm move <var_name> [-p source_project] -t target_project
```

Or using the `--to` flag:

```bash
gkm move <var_name> [--project source_project] --to target_project
```

## Parameters

- `<var_name>`: The name of the variable to move (e.g., `API_KEY`, `DB_HOST`)
- `-p, --project`: The source project name (optional if you're in a project directory)
- `-t, --to`: The target project name to move the secret to

## Examples

### Move a plain text variable

```bash
# Move from current project to another
gkm move DB_HOST -t newproject

# Specify source and target explicitly
gkm move DB_HOST -p myapp -t production
```

### Move an encrypted variable

```bash
# The move command preserves the encryption
echo "new-value" | gkm move API_KEY -p oldproject -t newproject

# Note: This copies the existing encrypted file to the new project
# The encryption remains intact and is decryptable by the same recipients
```

### Move with auto-sense

When you're inside a project directory, you can omit the `-p` flag:

```bash
cd /path/to/myapp
gkm move API_KEY -t otherproject
```

## What Gets Moved

The `move` command handles both plain text and encrypted variables:

- **Plain variables**: The file is copied from `$GKM_HOME/<source>/plain/<var>` to `$GKM_HOME/<target>/plain/<var>`
- **Encrypted variables**: The `.gpg` file is copied from `$GKM_HOME/<source>/encrypted/<var>.gpg` to `$GKM_HOME/<target>/encrypted/<var>.gpg`

## Important Notes

1. **Encryption is preserved**: When moving encrypted secrets, the original GPG-encrypted file is copied intact. The same recipients listed in `PGP_RECIPIENT_LIST` can decrypt it.

2. **Source deletion**: After a successful move, the source file is deleted. This is an atomic operation — if the target write fails, the source remains untouched.

3. **Permissions**: Files maintain their permissions (600 for secrets) after the move.

4. **No value override**: The `move` command does not change the stored value. If you need to update a value when moving, pipe a new value:
   ```bash
   echo "new-value" | gkm move API_KEY -p oldproject -t newproject
   ```

5. **Error handling**: If the variable doesn't exist in the source project, an error is reported and no changes are made.

## Use Cases

### Project Consolidation

You have multiple small projects and want to consolidate them:

```bash
# Move all API keys from dev projects to a central secrets project
gkm move ANTHROPIC_API_KEY -p proj1 -t centralized-secrets
gkm move OPENAI_API_KEY -p proj2 -t centralized-secrets
gkm move DB_PASSWORD -p proj3 -t centralized-secrets
```

### Environment Migration

Moving secrets when moving from development to production:

```bash
# Move dev secrets to a staging project
gkm move API_KEY -p development -t staging

# Later, move to production (with updated values if needed)
echo "prod-key" | gkm move API_KEY -p staging -t production
```

### Clean Up Old Projects

After archiving an old project:

```bash
# Move remaining secrets to a backup/archive project
for var in $(gkm list -p oldproject); do
  gkm move "$var" -p oldproject -t archive
done

# Delete the old project directory after verification
rm -rf ~/.gkm/oldproject
```

## Troubleshooting

### "Variable not found in source project"

Make sure the variable exists in the source project:

```bash
# Check what's in the source project
gkm list -p sourceproject

# Verify the variable name is correct (check for typos)
```

### Encryption Errors

If you get GPG errors when moving encrypted files, ensure:

1. Your GPG agent is running (`gpg --status-fd 0 > /dev/null && echo "OK"`)
2. The recipients in `PGP_RECIPIENT_LIST` are still valid

Note: Moving an encrypted file doesn't require re-encryption — it just copies the existing `.gpg` file.

## Related Commands

- `gkm init <project>` - Create a new project
- `gkm plain <var>` - Store a plain text secret
- `gkm encrypted <var>` - Store an encrypted secret
- `gkm delete <var>` - Remove a secret from a project
- `gkm list [-p project]` - List secrets in a project
- `gkm projects` - List all projects

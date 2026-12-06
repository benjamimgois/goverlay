# Spec Delta

## ADDED Requirements

### Requirement: Pre-main timezone sanitizing diagnostics

The wrapper SHALL record, before main execution begins, the resolved timezone source path, whether
it was accepted or replaced by the fallback, and the rejection reason, in `/tmp/bgmod.log` (and the
matching uninstaller/splash log), so a sanitized startup remains diagnosable even though the
top-level exception handler only runs after main starts.

#### Scenario: Timezone source rejected before main

- **WHEN** the timezone guard substitutes the fallback because the resolved source is invalid
- **THEN** `/tmp/bgmod.log` contains the rejected source path, the rejection reason and the fallback
  path, and no runtime error is printed to stderr

#### Scenario: Timezone source accepted before main

- **WHEN** the timezone guard accepts the resolved source
- **THEN** `/tmp/bgmod.log` contains the accepted source path and the timezone override is left
  untouched

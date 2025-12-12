# Reproducing --queue-include-units-reading bug

## First Reproducible Bug

```bash
$ terragrunt run --all --queue-strict-include --queue-include-units-reading=sources/source.hcl -- plan
09:03:29.305 WARN   No units discovered. Creating an empty runner.
09:03:29.305 INFO   Unit queue will be processed for plan in this order:
```

This is unexpected. Units do read `sources/source.hcl`, and should be included. It seems like there's a bug with the logic to avoid discovering configurations when using `--queue-strict-include` such that it doesn't also factor in the `--queue-include-units-reading` flag.

```bash
$ terragrunt run --all --queue-strict-include --queue-include-dir=live/foo --queue-include-units-reading=sources/source.hcl -- plan
09:04:45.163 INFO   Unit queue will be processed for plan in this order:
- Unit live/foo

09:04:45.225 INFO   [live/foo] tofu: Initializing the backend...
09:04:45.227 INFO   [live/foo] tofu: Initializing provider plugins...
09:04:45.227 INFO   [live/foo] tofu: OpenTofu has been successfully initialized!
09:04:45.227 INFO   [live/foo] tofu:
09:04:45.227 INFO   [live/foo] tofu: You may now begin working with OpenTofu. Try running "tofu plan" to see
09:04:45.227 INFO   [live/foo] tofu: any changes that are required for your infrastructure. All OpenTofu commands
09:04:45.227 INFO   [live/foo] tofu: should now work.
09:04:45.227 INFO   [live/foo] tofu: If you ever set or change modules or backend configuration for OpenTofu,
09:04:45.227 INFO   [live/foo] tofu: rerun this command to reinitialize your working directory. If you forget, other
09:04:45.227 INFO   [live/foo] tofu: commands will detect it and remind you to do so if necessary.
09:04:45.264 STDOUT [live/foo] tofu: No changes. Your infrastructure matches the configuration.
09:04:45.264 STDOUT [live/foo] tofu: OpenTofu has compared your real infrastructure against your configuration and
09:04:45.264 STDOUT [live/foo] tofu: found no differences, so no changes are needed.

❯❯ Run Summary  1 units  101ms
   ────────────────────────────
   Succeeded    1

```

## Second Unreproducible Bug

The following bug was reported, but is not reproducible:

```bash
$ terragrunt run --all --queue-include-units-reading=sources/source.hcl -- plan
09:06:40.045 INFO   Unit queue will be processed for plan in this order:
- Unit live/bar
- Unit live/foo
- Unit live/something.env1/foo
- Unit live/something.env2/foo

09:06:40.101 INFO   [live/bar] tofu: Initializing the backend...
09:06:40.101 INFO   [live/something.env1/foo] tofu: Initializing the backend...
09:06:40.102 INFO   [live/foo] tofu: Initializing the backend...
09:06:40.101 INFO   [live/something.env2/foo] tofu: Initializing the backend...
09:06:40.103 INFO   [live/something.env1/foo] tofu: Initializing provider plugins...
09:06:40.103 INFO   [live/something.env1/foo] tofu: OpenTofu has been successfully initialized!
09:06:40.103 INFO   [live/something.env1/foo] tofu:
09:06:40.103 INFO   [live/something.env1/foo] tofu: You may now begin working with OpenTofu. Try running "tofu plan" to see
09:06:40.103 INFO   [live/something.env1/foo] tofu: any changes that are required for your infrastructure. All OpenTofu commands
09:06:40.103 INFO   [live/something.env1/foo] tofu: should now work.
09:06:40.103 INFO   [live/something.env1/foo] tofu: If you ever set or change modules or backend configuration for OpenTofu,
09:06:40.103 INFO   [live/something.env1/foo] tofu: rerun this command to reinitialize your working directory. If you forget, other
09:06:40.103 INFO   [live/something.env1/foo] tofu: commands will detect it and remind you to do so if necessary.
09:06:40.103 INFO   [live/bar] tofu: Initializing provider plugins...
09:06:40.103 INFO   [live/foo] tofu: Initializing provider plugins...
09:06:40.103 INFO   [live/something.env2/foo] tofu: Initializing provider plugins...
09:06:40.103 INFO   [live/foo] tofu: OpenTofu has been successfully initialized!
09:06:40.103 INFO   [live/bar] tofu: OpenTofu has been successfully initialized!
09:06:40.103 INFO   [live/something.env2/foo] tofu: OpenTofu has been successfully initialized!
09:06:40.103 INFO   [live/foo] tofu:
09:06:40.103 INFO   [live/something.env2/foo] tofu:
09:06:40.103 INFO   [live/bar] tofu:
09:06:40.103 INFO   [live/foo] tofu: You may now begin working with OpenTofu. Try running "tofu plan" to see
09:06:40.103 INFO   [live/foo] tofu: any changes that are required for your infrastructure. All OpenTofu commands
09:06:40.103 INFO   [live/bar] tofu: You may now begin working with OpenTofu. Try running "tofu plan" to see
09:06:40.103 INFO   [live/foo] tofu: should now work.
09:06:40.103 INFO   [live/something.env2/foo] tofu: You may now begin working with OpenTofu. Try running "tofu plan" to see
09:06:40.103 INFO   [live/bar] tofu: any changes that are required for your infrastructure. All OpenTofu commands
09:06:40.103 INFO   [live/foo] tofu: If you ever set or change modules or backend configuration for OpenTofu,
09:06:40.103 INFO   [live/bar] tofu: should now work.
09:06:40.103 INFO   [live/something.env2/foo] tofu: any changes that are required for your infrastructure. All OpenTofu commands
09:06:40.103 INFO   [live/bar] tofu: If you ever set or change modules or backend configuration for OpenTofu,
09:06:40.103 INFO   [live/something.env2/foo] tofu: should now work.
09:06:40.103 INFO   [live/foo] tofu: rerun this command to reinitialize your working directory. If you forget, other
09:06:40.103 INFO   [live/something.env2/foo] tofu: If you ever set or change modules or backend configuration for OpenTofu,
09:06:40.103 INFO   [live/bar] tofu: rerun this command to reinitialize your working directory. If you forget, other
09:06:40.103 INFO   [live/something.env2/foo] tofu: rerun this command to reinitialize your working directory. If you forget, other
09:06:40.103 INFO   [live/foo] tofu: commands will detect it and remind you to do so if necessary.
09:06:40.103 INFO   [live/bar] tofu: commands will detect it and remind you to do so if necessary.
09:06:40.103 INFO   [live/something.env2/foo] tofu: commands will detect it and remind you to do so if necessary.
09:06:40.143 STDOUT [live/bar] tofu: No changes. Your infrastructure matches the configuration.
09:06:40.143 STDOUT [live/bar] tofu: OpenTofu has compared your real infrastructure against your configuration and
09:06:40.143 STDOUT [live/something.env2/foo] tofu: No changes. Your infrastructure matches the configuration.
09:06:40.143 STDOUT [live/bar] tofu: found no differences, so no changes are needed.
09:06:40.143 STDOUT [live/foo] tofu: No changes. Your infrastructure matches the configuration.
09:06:40.143 STDOUT [live/foo] tofu: OpenTofu has compared your real infrastructure against your configuration and
09:06:40.143 STDOUT [live/foo] tofu: found no differences, so no changes are needed.
09:06:40.143 STDOUT [live/something.env1/foo] tofu: No changes. Your infrastructure matches the configuration.
09:06:40.143 STDOUT [live/something.env2/foo] tofu: OpenTofu has compared your real infrastructure against your configuration and
09:06:40.143 STDOUT [live/something.env2/foo] tofu: found no differences, so no changes are needed.
09:06:40.143 STDOUT [live/something.env1/foo] tofu: OpenTofu has compared your real infrastructure against your configuration and
09:06:40.143 STDOUT [live/something.env1/foo] tofu: found no differences, so no changes are needed.

❯❯ Run Summary  5 units  99ms
   ────────────────────────────
   Succeeded    4
   Excluded     1

```

It seemed like the bug was related to the presence of the `.` in the name of the environment, but that doesn't seem to reliably prevent detection of multiple units reading the same source configuration.

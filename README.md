# terraform-modules
Home-made, handcrafted terraform modules made with love.

## Releases

This repository uses [release-please](https://github.com/googleapis/release-please)
to manage versions for Terraform modules stored under `modules/<module-name>`.

- Modules are discovered automatically from the `modules/` directory.
- Each module is released independently with tags in the form
  `<module-name>@vX.Y.Z`.
- The release workflow uses the `terraform-module` release-please strategy, so
  each module should include its own `README.md` and `CHANGELOG.md`.
- `.release-please-manifest.json` tracks the last released version for each
  module and will be updated automatically by release-please after the first
  release. If you need to seed an initial version manually, add an entry like
  `"modules/xen_vm": "1.2.3"` to that file.

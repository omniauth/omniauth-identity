# Changelog

[![SemVer 2.0.0][📌semver-img]][📌semver] [![Keep-A-Changelog 1.0.0][📗keep-changelog-img]][📗keep-changelog]

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog][📗keep-changelog],
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html),
and [yes][📌major-versions-not-sacred], platform and engine support are part of the [public API][📌semver-breaking].
Please file a bug if you notice a violation of semantic versioning.

[📌semver]: https://semver.org/spec/v2.0.0.html
[📌semver-img]: https://img.shields.io/badge/semver-2.0.0-FFDD67.svg?style=flat
[📌semver-breaking]: https://github.com/semver/semver/issues/716#issuecomment-869336139
[📌major-versions-not-sacred]: https://tom.preston-werner.com/2022/05/23/major-version-numbers-are-not-sacred.html
[📗keep-changelog]: https://keepachangelog.com/en/1.0.0/
[📗keep-changelog-img]: https://img.shields.io/badge/keep--a--changelog-1.0.0-FFDD67.svg?style=flat

## [Unreleased]

### Added

- README section on testing registration and login with Capybara, and why
  OmniAuth's test mode must be off for it
  ([#26](https://github.com/omniauth/omniauth-identity/issues/26)).
- Integration specs that register and log in through Rails, Sinatra, Roda, and
  Hanami apps with Capybara, in the new `integration` appraisals.
- `OmniAuth::Identity::Models::Rom#id` and `#persisted?`, which the strategy
  needs for login and registration.

- kettle-jem-template-20260720-005 - README Support & Community links now
  include RubyForum.
- kettle-jem-template-20260726-001 - Projects now include YARD lint
  configuration and documentation dependencies so documentation issues fail
  before generated docs are refreshed.
- kettle-jem-template-20260727-001 - Spec harness documentation now lists the
  RSpec helpers provided by `kettle-test`.
- kettle-jem-template-20260729-005 - Gemspec metadata now publishes this
  project's RubyForum tag as `mailing_list_uri`, and support docs link to the
  tagged RubyForum community alongside Discord.

- kettle-jem-template-20260913-001 - Templating now also surfaces a review
  entry in `dependency_conflicts.resolve` when a direct development
  dependency doesn't support one or more of this project's declared
  `engines:` and has no template-managed modular home (e.g. `sqlite3` on
  `jruby`). Review each entry and pick a resolution per the project's own
  engine support needs.

### Changed

- `OmniAuth::Identity::Models::Rom` now prefers an identity's own `name` for
  the auth hash when it has one and no owner names it, instead of falling
  straight back to the email. Apps whose identities have a `name` column but
  no owner will start to see that name instead of the email.
- kettle-jem-template-20260716-002 - Gemspecs now ship fewer repository-only
  files, reducing package noise for downstream packagers.
- kettle-jem-template-20260720-002 - Development Gemfiles now use the released
  `tree_sitter_language_pack` gem 1.13.3 or newer by default.
- kettle-jem-template-20260725-002 - Version specs now use `anonymous_loader` to
  cover `version.rb` without redefining constants, or are removed when version
  specs are not managed for the project.
- kettle-jem-template-20260728-001 - Generated Ruby workflows now use clearer
  setup-ruby-flash planning and can prepare appraisal-only jobs without
  installing the main Gemfile bundle.
- kettle-jem-template-20260801-001 - Generated README gem dashboard links now
  use ClickGems instead of BestGems.

- [kc] kettle-jem/prepare: updated 32 project files since the last release:
  - configuration (2)
  - dependencies (30)

- [kc] kettle-jem/template: updated 77 project files since the last release:
  - code and tests (4)
  - configuration (1)
  - dependencies (20)
  - documentation (2)
  - other (9)
  - workflows (41)

- Dependency floors raised to the latest releases, including auth-sanitizer >= 0.2.4 (Hash#inspect redaction in debug logging, GHSA-cmh8-5q25-68v6).

### Deprecated

### Removed

### Fixed

- kettle-jem-template-20260720-003 - StructuredMerge Git diff driver config now
  uses the installed `smorg-rb` driver command.
- kettle-jem-template-20260725-001 - Release pull request branches beginning
  with `feature/release` now run JRuby and TruffleRuby workflows.
- Login with `OmniAuth::Identity::Models::Sequel` and the default
  `locate_conditions`, which never found the identity
  ([#189](https://github.com/omniauth/omniauth-identity/issues/189)).
- kettle-jem-template-20260726-002 - Generated version files now document their
  version namespace and constants, reducing warning-only YARD lint output.
- kettle-jem-template-20260726-003 - Coverage upload steps now treat Coveralls,
  QLTY, and Codecov as optional, so provider outages do not fail CI when local
  coverage thresholds still pass.
- `update`, `save_changes`, and `save` with options on models that include
  `OmniAuth::Identity::Models::Sequel`, which raised `ArgumentError`
  ([#190](https://github.com/omniauth/omniauth-identity/issues/190)).
- kettle-jem-template-20260728-002 - Generated RuboCop configs now ignore the
  same `gemfiles/vendor/bundle` tree as `.gitignore`, so vendored dependency
  installs are not reported as project lint debt.
- kettle-jem-template-20260728-003 - Generated dep-heads workflows now run
  TruffleRuby jobs with current RubyGems and Bundler, avoiding setup failures
  before the test suite starts.
- kettle-jem-template-20260728-004 - Generated dep-heads workflows now use the
  setup-ruby Bundler install path for direct appraisal Gemfiles, avoiding rv
  lockfile parser failures on Git and path dependencies.
- kettle-jem-template-20260728-005 - VersionGem bootstrap now creates the
  missing canonical version spec when a project only has shim namespace version
  specs.
- Login and registration with `OmniAuth::Identity::Models::Rom`, which raised
  `NotImplementedError`
  ([#191](https://github.com/omniauth/omniauth-identity/issues/191)).
- kettle-jem-template-20260729-001 - Generated JRuby 9.4 workflows now use the
  legacy manual bundle install path, avoiding setup-time Bundler full-index
  failures against `gem.coop`.
- kettle-jem-template-20260730-001 - Gemspec package file enumeration now runs
  relative to the gemspec directory, so release package contents stay correct
  even when the gemspec is loaded from another working directory.
- A failed registration with `OmniAuth::Identity::Models::Sequel` now shows the
  form again or calls `on_failed_registration`, as with the other adapters,
  instead of redirecting to `/auth/failure`
  ([#192](https://github.com/omniauth/omniauth-identity/issues/192)).
- kettle-jem-template-20260801-002 - Generated RSpec helpers now normalize
  managed configuration block bindings structurally, preventing mixed block
  parameter names from producing invalid configuration after a merge.
- kettle-jem-template-20260801-003 - Generated project metadata and
  documentation now normalize configured underscore hostnames to valid
  hyphenated hostnames.
- kettle-jem-template-20260801-004 - Generated organization README logos now
  use GitHub's stable organization avatar endpoint instead of assuming a
  matching Galtzo-hosted asset exists.

- kettle-jem-template-20260802-001 - Devcontainer JSON files now merge as JSONC,
  preserving comments and trailing commas during template updates.

### Security

## [3.2.1] - 2026-07-14

- TAG: [v3.2.1][3.2.1t]
- COVERAGE: 22.91% -- 93/406 lines in 12 files
- BRANCH COVERAGE: 20.75% -- 22/106 branches in 12 files
- 85.26% documented

### Added

- Added support for JRuby 10.1 and TruffleRuby 34.0.

### Changed

- Retemplated generated project metadata, support documentation, CI workflows,
  binstubs, and development dependency floors with `kettle-jem` v7.0.0.
- Raised the `anonymous_loader` runtime dependency floor to `>= 0.1.3`.
- Raised the runtime dependency floor for `auth-sanitizer` to `>= 0.2.3`, so
  OmniAuth Identity consumers get hash and nested-attribute inspect redaction
  fixes plus downstream RBS duplicate-declaration fixes, and switched isolated
  sanitizer loading to the released `anonymous_loader` gem.
- Raised generated `version_gem` and `appraisal2` dependency floors to
  `version_gem` >= 1.1.14 and `appraisal2` >= 3.1.4.
- Refreshed generated Rakefile metadata from the current kettle-jem template.

### Fixed

- Restored ORM-specific spec rake tasks and made optional ORM spec files avoid
  loading unavailable adapter gems when the matching appraisal does not include them.

- Package configured license files in gem release file lists.

## [3.2.0] - 2026-06-05

- TAG: [v3.2.0][3.2.0t]
- COVERAGE: 94.21% -- 374/397 lines in 12 files
- BRANCH COVERAGE: 81.82% -- 90/110 branches in 12 files
- 81.82% documented

### Added

- Added `OmniAuth::Identity::VERSION` as the traditional public version
  constant, in addition to `OmniAuth::Identity::Version::VERSION`.

### Changed

- Refreshed generated package metadata, support documentation, CI workflows,
  and development dependency floors from the current kettle-jem template.
- Made identity model and secure password configuration accessors synchronized
  so concurrent callers do not race while reading or updating authentication
  keys, ROM adapter settings, or BCrypt minimum-cost mode.

### Fixed

- Made local `kettle-test` runs skip CouchDB, MongoDB, and RethinkDB adapter
  specs by default unless the matching service adapter environment variable is enabled.
- Updated ORM adapter specs to exercise concrete ActiveRecord and Mongoid model classes.

### Security

- Added `auth-sanitizer` integration so identity model `#inspect` output
  filters password-related attributes by default.

## [3.1.5] - 2025-10-13

- TAG: [v3.1.5][3.1.5t]
- COVERAGE: 93.58% -- 437/467 lines in 14 files
- BRANCH COVERAGE: 81.00% -- 81/100 branches in 14 files
- 92.39% documented

### Added

- Adapter support for Hanami and ROM
- Complete YARD documentation
- kettle-dev for easier maintenance & dev tooling

## [3.1.4] - 2025-07-28

- TAG: [v3.1.4][3.1.4t]
- COVERAGE:  92.06% -- 348/378 lines in 15 files
- BRANCH COVERAGE:  79.49% -- 62/78 branches in 15 files
- 44.44% documented

# Added

- More documentation
- Tracking maintainability and coverage with QLTY.sh
- Documentation site
  - https://omniauth-identity.galtzo.com
- Test against bson v5.1.1
- Test against locked and unlocked, runtime and development, dependencies

### Changed

- gemspec metadata
- Test against latest bundler
- Develop on ruby@3.4.5
- Switch to [Appraisal2](https://github.com/appraisal-rb/appraisal2)

## [3.1.3] - 2025-06-08

- TAG: [v3.1.3][3.1.3t]
- COVERAGE: 92.06% -- 348/378 lines in 15 files
- BRANCH COVERAGE: 79.49% -- 62/78 branches in 15 files
- 44.44% documented

### Added

- More documentation by @pboling
- Expanded test suite, covering many more points of the dependency matrix by @pboling
- Test workflows with latest dependencies and more platform and dep HEADs

### Changed

- Updated Code of Conduct to Contributor Covenant v2.1

### Fixed

- Set `SKIP_GEM_SIGNING` in env to allow `gem build` without cryptographic signing requirement by @pboling
  - Useful for linux distros whose package managers sign packages independently

## [3.1.2] - 2025-05-07

- TAG: [v3.1.2][3.1.2t]
- COVERAGE: 92.02% -- 346/376 lines in 15 files
- BRANCH COVERAGE: 79.49% -- 62/78 branches in 15 files

### Added

- 20 year signing cert expires 2045-04-29 by @pboling
- Added CITATION.cff by @pboling
- devcontainer for easier maintenance by @pboling
- Improved documentation by @pboling
- Greatly improved spec suite and CI config by @pboling
  - Testing against JRuby 9.2, 9.3, 9.4, 10.0, and head
  - Testing against many more combinations of Databases, ORMs, Rails, and Ruby versions

### Changed

- Upgraded Code of Conduct based on Contributor Covenant v2.1 by @pboling

## [3.1.1] - 2024-11-18

- TAG: [v3.1.1][3.1.1t]
- COVERAGE: 92.00% -- 345/375 lines in 15 files
- BRANCH COVERAGE: 80.26% -- 61/76 branches in 15 files
- 44.44% documented

### Added

- [PR 130][130] Add SECURITY.md policy by @pboling
- [PR 130][130] Add Maintainer contact email by @pboling

### Changed

- [PR 130][130] Require MFA to publish to RubyGems.org by @pboling

[130]: https://github.com/omniauth/omniauth-identity/pull/130

## [3.1.0] - 2024-11-18

- TAG: [v3.1.0][3.1.0t]
- COVERAGE: 91.98% -- 344/374 lines in 15 files
- BRANCH COVERAGE: 80.26% -- 61/76 branches in 15 files
- 44.44% documented

### Added

- [PR #123][123] Improve readability in #identity method of OmniAuth::Strategies::Identity by @Xeragus
- [PR #124][124] Modernized gem structure, and updated dependencies for development by @pboling
  - Gem releases are now cryptographically signed
  - All ORM adapters (except NoBrainer) are tested in CI
- [PR #127][127] Improved documentation by @pboling
- [PR #128][128] Instructions for contributing by @pboling

### Changed

- Deprecate `require 'omniauth/identity'` by @pboling
  - in favor of `require 'omniauth-identity'` (matching the gem name)

### Fixed

- [PR #120][120] Fix: handling of SCRIPT_NAME for registration_path by @btalbot
- [PR #122][122] Compatibility with rack v3.1+: use `req.params[]` instead of `req[]` by @emon
  - See: https://github.com/rack/rack/pull/2183

[128]: https://github.com/omniauth/omniauth-identity/pull/128
[127]: https://github.com/omniauth/omniauth-identity/pull/127
[124]: https://github.com/omniauth/omniauth-identity/pull/124
[123]: https://github.com/omniauth/omniauth-identity/pull/123
[122]: https://github.com/omniauth/omniauth-identity/pull/122
[120]: https://github.com/omniauth/omniauth-identity/pull/120

## [3.0.9] - 2021-06-16

- TAG: [v3.0.9][3.0.9t]

### Fixed

- \[Sequel\] Fixes loading the Sequel adapter, issue reported as [#112](https://github.com/omniauth/omniauth-identity/issues/112)

### Added

- 📝 Document the Database adapters and drivers the gem currently works with

## [3.0.8] - 2021-03-24

- TAG: [v3.0.8][3.0.8t]

### Fixed

- \[Model\] Fixes 2 issues raised in a comment on PR [#108](https://github.com/omniauth/omniauth-identity/pull/108#issuecomment-804456604)
  - When `options[:on_validation]` is set `new`/`save`/`persisted?` logic is used.
  - When `options[:on_validation]` is not set `create`/`persisted?` logic is used.

## [3.0.7] - 2021-03-23

- TAG: [v3.0.7][3.0.7t]

### Fixed

- \[ActiveRecord\] Fixed [#110](https://github.com/omniauth/omniauth-identity/issues/110) which prevented `OmniAuth::Identity::Models::ActiveRecord`-based records from saving.
- \[CouchPotato\] Fixed `OmniAuth::Identity::Models::CouchPotato`'s `#save`.
- \[Sequel\] Fixed `OmniAuth::Identity::Models::Sequel`'s `#save`.
- \[Model\] Only define `::create`, `#save`, and `#persisted?` when not already defined.
- \[Model\] Restore original `info` functionality which set `name` based on `first_name`, `last_name`, or `nickname`

### Changed

- Upgraded to a newer `OmniAuth::Identity::SecurePassword` ripped from [Rails 6-1-stable](https://github.com/rails/rails/blob/6-1-stable/activemodel/lib/active_model/secure_password.rb)
  - Aeons ago the original was ripped from Rails 3.1, and frozen in time.
    While writing specs, it was discovered to be incompatible with this gem's Sequel adapter.
  - Specs validate that the new version does work.
    In any case, the ripped version is only used when the `has_secure_password` macro is not yet defined in the class.

### Added

- New specs to cover real use cases and implementations of each ORM model adapter that ships with the gem:
  - ActiveRecord (Polyglot - Many Relational Databases)
  - Sequel (Polyglot - Many Relational Databases)
  - CouchPotato (CouchDB)
  - Mongoid (MongoDB)
  - NoBrainer (RethinkDB)

## [3.0.6] - 2021-03-20

- TAG: [v3.0.6][3.0.6t]

### Fixed

- Fix breaking changes introduced by [#108](https://github.com/omniauth/omniauth-identity/pull/108) which prevented `:on_validation` from firing

### Added

- New (or finally documented) options:
  - `:create_identity_link_text` defaults to `'Create an Identity'`
  - `:registration_failure_message` defaults to `'One or more fields were invalid'`
  - `:validation_failure_message` defaults to `'Validation failed'`
  - `:title` defaults to `'Identity Verification'`
  - `:registration_form_title` defaults to `'Register Identity'`

## [3.0.5] - 2021-03-19

- TAG: [v3.0.5][3.0.5t]

### Fixed

- Fix breaking changes introduced by [#86's](https://github.com/omniauth/omniauth-identity/pull/86) introduction of `:on_validation`

### Added

- Define `#save`, `#persisted?` and `::create` on `Omniauth::Identity::Model`
- Add `@since` YARD tags to interface methods
- Refactor `Omniauth::Strategies::Identity.registration_phase` to support `Omniauth::Identity::Model`-inheriting classes that do not define `#save`.
  - This support will be dropped in v4.0.

## [3.0.4] - 2021-02-14

- TAG: [v3.0.4][3.0.4t]

### Added

- Add support for [sequel ORM](http://sequel.jeremyevans.net/)

## [3.0.3] - 2021-02-14

- TAG: [v3.0.3][3.0.3t]

### Added

- Add option `:on_validation`, which can be used to add a Captcha
  - See [example here](https://github.com/omniauth/omniauth-identity/pull/86#issue-63225122)
- Add support for nobrainer, an ORM for RethinkDB
- Validation error message on invalid registration form submission

### Removed

- ruby-head build... simply too slow

## [3.0.2] - 2021-02-14

- TAG: [v3.0.2][3.0.2t]

### Fixed

- Github Actions CI Build for Ruby 2.4, 3.0 and ruby-head
- Updated copyright
- Code style cleanup
- Added Code Climate "Quality"
- Updated Readme

## [3.0.1] - 2021-02-14

- TAG: [v3.0.1][3.0.1t]

### Fixed

- Github Actions CI Build for various Rubies

## [3.0.0] - 2021-02-13

- TAG: [v3.0.0][3.0.0t]

### Added

- Compatibility with Ruby 3
- Add option `:enable_login` to bypass OmniAuth disabling of GET method (default `true`)
  - NOTE: This restores compatibility between this gem and the current, core, omniauth gem!
- README updates, including a rename to README.md
- CODE_OF_CONDUCT.md using v2
- Rubocop
- Github Actions for Continuous Integration
- Minimum Ruby version = 2.4
- Automatically adds "provider" => "identity" when "provider" column is detected
- Documentation in README.md

### Removed

- Support for Rubies < 2.4
- Support for DataMapper, which died long ago.
- Unwanted git artifacts

## [2.0.0] - 2020-09-01

- TAG: [v2.0.0][2.0.0t]

### Added

- CHANGELOG to maintain a history of changes.
- Include mongoid-rspec gem.

### Changed

- Fix failing Specs
- Update Spec syntax to RSpec 3
- Fix deprecation Warnings
- Updated mongoid_spec.rb to leverage mongoid-rspec features.
- Fix security warning about missing secret in session cookie.
- Dependency version limits so that the most up-to-date gem dependencies are used. (rspec 3+, mongo 2+, mongoid 7+, rake 13+, rack 2+, json 2+)
- Updated copyright information.
- Updated MongoMapper section of README to reflect its discontinued support.

### Removed

- Gemfile.lock file
- MongoMapper support; unable to satisfy dependencies of both MongoMapper and Mongoid now that MongoMapper is no longer actively maintained.

[Unreleased]: https://github.com/omniauth/omniauth-identity/compare/v3.2.1...HEAD
[3.2.1]: https://github.com/omniauth/omniauth-identity/compare/v3.2.0...v3.2.1
[3.2.1t]: https://github.com/omniauth/omniauth-identity/releases/tag/v3.2.1
[3.2.0]: https://github.com/omniauth/omniauth-identity/compare/v3.1.5...v3.2.0
[3.2.0t]: https://github.com/omniauth/omniauth-identity/releases/tag/v3.2.0
[3.1.5]: https://github.com/omniauth/omniauth-identity/compare/v3.1.4...v3.1.5
[3.1.5t]: https://github.com/omniauth/omniauth-identity/releases/tag/v3.1.5
[3.1.4]: https://github.com/omniauth/omniauth-identity/compare/v3.1.3...v3.1.4
[3.1.4t]: https://github.com/omniauth/omniauth-identity/tags/v3.1.4
[3.1.3]: https://github.com/omniauth/omniauth-identity/compare/v3.1.2...v3.1.3
[3.1.3t]: https://github.com/omniauth/omniauth-identity/tags/v3.1.3
[3.1.2]: https://github.com/omniauth/omniauth-identity/compare/v3.1.1...v3.1.2
[3.1.2t]: https://github.com/omniauth/omniauth-identity/tags/v3.1.2
[3.1.1]: https://github.com/omniauth/omniauth-identity/compare/v3.1.0...v3.1.1
[3.1.1t]: https://github.com/omniauth/omniauth-identity/tags/v3.1.1
[3.1.0]: https://github.com/omniauth/omniauth-identity/compare/v3.0.9...v3.1.0
[3.1.0t]: https://github.com/omniauth/omniauth-identity/tags/v3.1.0
[3.0.9]: https://github.com/omniauth/omniauth-identity/compare/v3.0.8...v3.0.9
[3.0.9t]: https://github.com/omniauth/omniauth-identity/tags/v3.0.9
[3.0.8]: https://github.com/omniauth/omniauth-identity/compare/v3.0.7...v3.0.8
[3.0.8t]: https://github.com/omniauth/omniauth-identity/tags/v3.0.8
[3.0.7]: https://github.com/omniauth/omniauth-identity/compare/v3.0.6...v3.0.7
[3.0.7t]: https://github.com/omniauth/omniauth-identity/tags/v3.0.7
[3.0.6]: https://github.com/omniauth/omniauth-identity/compare/v3.0.5...v3.0.6
[3.0.6t]: https://github.com/omniauth/omniauth-identity/tags/v3.0.6
[3.0.5]: https://github.com/omniauth/omniauth-identity/compare/v3.0.4...v3.0.5
[3.0.5t]: https://github.com/omniauth/omniauth-identity/tags/v3.0.5
[3.0.4]: https://github.com/omniauth/omniauth-identity/compare/v3.0.3...v3.0.4
[3.0.4t]: https://github.com/omniauth/omniauth-identity/tags/v3.0.4
[3.0.3]: https://github.com/omniauth/omniauth-identity/compare/v3.0.2...v3.0.3
[3.0.3t]: https://github.com/omniauth/omniauth-identity/tags/v3.0.3
[3.0.2]: https://github.com/omniauth/omniauth-identity/compare/v3.0.1...v3.0.2
[3.0.2t]: https://github.com/omniauth/omniauth-identity/tags/v3.0.2
[3.0.1]: https://github.com/omniauth/omniauth-identity/compare/v3.0.0...v3.0.1
[3.0.1t]: https://github.com/omniauth/omniauth-identity/tags/v3.0.1
[3.0.0]: https://github.com/omniauth/omniauth-identity/compare/v2.0.0...v3.0.0
[3.0.0t]: https://github.com/omniauth/omniauth-identity/tags/v3.0.0
[2.0.0]: https://github.com/omniauth/omniauth-identity/compare/v1.1.1...v2.0.0
[2.0.0t]: https://github.com/omniauth/omniauth-identity/tags/v2.0.0
[1.1.1]: https://github.com/omniauth/omniauth-identity/compare/v1.1.0...v1.1.1
[1.1.1t]: https://github.com/omniauth/omniauth-identity/tags/v1.1.1
[1.1.0]: https://github.com/omniauth/omniauth-identity/compare/v1.0.0...v1.1.0
[1.1.0t]: https://github.com/omniauth/omniauth-identity/tags/v1.0.0
[1.0.0]: https://github.com/omniauth/omniauth-identity/compare/v0.3.0...v1.0.0
[1.0.0t]: https://github.com/omniauth/omniauth-identity/tags/v1.0.0
[0.3.0]: https://github.com/omniauth/omniauth-identity/compare/v0.2.6...v0.3.0
[0.3.0t]: https://github.com/omniauth/omniauth-identity/tags/v0.3.0
[0.2.6]: https://github.com/omniauth/omniauth-identity/compare/v0.2.5...v0.2.6
[0.2.6t]: https://github.com/omniauth/omniauth-identity/tags/v0.2.6
[0.2.5]: https://github.com/omniauth/omniauth-identity/compare/v0.2.4...v0.2.5
[0.2.5t]: https://github.com/omniauth/omniauth-identity/tags/v0.2.5
[0.2.4]: https://github.com/omniauth/omniauth-identity/compare/v0.2.3...v0.2.4
[0.2.4t]: https://github.com/omniauth/omniauth-identity/tags/v0.2.5
[0.2.3]: https://github.com/omniauth/omniauth-identity/compare/v0.2.2...v0.2.3
[0.2.3t]: https://github.com/omniauth/omniauth-identity/tags/v0.2.3
[0.2.2]: https://github.com/omniauth/omniauth-identity/compare/v0.2.1...v0.2.2
[0.2.2t]: https://github.com/omniauth/omniauth-identity/tags/v0.2.2
[0.2.1]: https://github.com/omniauth/omniauth-identity/compare/v0.2.0...v0.2.1
[0.2.1t]: https://github.com/omniauth/omniauth-identity/tags/v0.2.1
[0.2.0]: https://github.com/omniauth/omniauth-identity/compare/v0.1.6...v0.2.0
[0.2.0t]: https://github.com/omniauth/omniauth-identity/tags/v0.2.0
[0.1.6]: https://github.com/omniauth/omniauth-identity/compare/v0.1.5...v0.1.6
[0.1.6t]: https://github.com/omniauth/omniauth-identity/tags/v0.1.6
[0.1.5]: https://github.com/omniauth/omniauth-identity/compare/v0.1.4...v0.1.5
[0.1.5t]: https://github.com/omniauth/omniauth-identity/tags/v0.1.5
[0.1.4]: https://github.com/omniauth/omniauth-identity/compare/v0.1.3...v0.1.4
[0.1.4t]: https://github.com/omniauth/omniauth-identity/tags/v0.1.4
[0.1.3]: https://github.com/omniauth/omniauth-identity/compare/v0.1.1...v0.1.3
[0.1.3t]: https://github.com/omniauth/omniauth-identity/tags/v0.1.3
[0.1.1]: https://github.com/omniauth/omniauth-identity/compare/v0.0.4...v0.1.1
[0.1.1t]: https://github.com/omniauth/omniauth-identity/tags/v0.1.1
[0.0.4]: https://github.com/omniauth/omniauth-identity/compare/v0.0.3...v0.0.4
[0.0.4t]: https://github.com/omniauth/omniauth-identity/tags/v0.0.4
[0.0.3]: https://github.com/omniauth/omniauth-identity/compare/v0.0.1...v0.0.3
[0.0.3t]: https://github.com/omniauth/omniauth-identity/tags/v0.0.3
[0.0.1]: https://github.com/omniauth/omniauth-identity/compare/be7b50aafea590caae6dc9dce550a96b997773cd...v0.0.1
[0.0.1t]: https://github.com/omniauth/omniauth-identity/tags/v0.0.1

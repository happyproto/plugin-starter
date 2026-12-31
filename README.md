# HappyView plugin template

A starting point for a [HappyView](https://happyview.dev) library plugin: a Rust crate that compiles to WebAssembly, tests that run it inside HappyView, and a GitHub Actions workflow that releases it and publishes it to the HappyProto plugin registry under your own atproto account.

The example plugin, `example.slugify`, gives scripts one function. `slugify("Hello, World!")` returns `"hello-world"`.

| Path | What it is |
| --- | --- |
| `src/lib.rs` | The plugin: its info, its API surface, and the function behind it |
| `manifest.json` | What HappyView reads to load the plugin: id, namespace, capabilities, and module name |
| `hpy.toml` | What the registry shows: your project's details, license, and the HappyView versions it runs on |
| `DESCRIPTION.md` | The description on the plugin's registry page |
| `tests/happyview/` | A HappyView project whose test files call the plugin |
| `scripts/build.sh` | Builds the module into `dist/` |
| `scripts/happyview.sh` | Runs the tests in HappyView, or serves a project with the plugin loaded |
| `scripts/changelog.sh` | Writes a version's `CHANGELOG.md` entry from its GitHub release, for `hpy` to publish |
| `.github/workflows/release.yml` | Checks every pull request, and releases and publishes from `main`, `beta`, and `alpha` |
| `.github/workflows/publish.yml` | Publishes an existing release to the registry, when the release workflow's registry step failed |

## Prerequisites

- [Rust](https://rustup.rs) through rustup. `rust-toolchain.toml` picks the version and the `wasm32-unknown-unknown` target, and rustup installs them on the first build.
- `jq` and `curl`.
- [`hpy`](https://happyview.dev/docs/getting-started/installation), HappyProto's command line, to sign in to the registry.
- An atproto account to publish under, such as your Bluesky account.

## Make it yours

Click **Use this template** on GitHub, clone your new repository, and rename the example. Pick a plugin id and a namespace:

- The **id** names your project in the registry, for example `acme-slugify`: lowercase letters, digits, and hyphens. It only has to be unique among your own projects.
- The **namespace** is what scripts import, for example `acme.slugify`. Every library installed on an instance needs its own, so pick one that's clearly yours. `internal.` is reserved.

Then change:

1. `Cargo.toml`: the package `name`, usually the id.
2. `manifest.json`: `id`, `name`, `namespace`, `description`, and `wasm_file` (`<id>.wasm`).
3. `src/lib.rs`: the id and name in `info()`, and the namespace in `surface()`.
4. `tests/happyview/src/lib/slugify.test.ts`: the namespace it imports.
5. `hpy.toml`: everything under `[project]`. The registry needs at least one author and one security contact.
6. `DESCRIPTION.md` and `LICENSE`.

`cargo test` checks that `src/lib.rs` and `manifest.json` agree, so a missed rename fails there. Commit the updated `Cargo.lock` too: CI builds with `--locked`.

If your plugin calls host functions, it has to declare their capabilities in `manifest.json`. [Developing plugins](https://happyview.dev/docs/guides/developing-plugins) covers the exports, the API surface format, and host functions, and the [Plugin SDK](https://happyview.dev/docs/reference/plugin-sdk) reference lists every capability. The [official plugins](https://github.com/happyproto/plugins) are worked examples.

## Build and test

```sh
cargo test                      # the plugin's own tests, run natively
scripts/build.sh                # dist/<id>.wasm and dist/manifest.json
scripts/happyview.sh test       # the test files under tests/happyview, in HappyView
```

`scripts/happyview.sh` downloads a HappyView binary and the TypeScript interpreter into `.happyview-test/` the first time, then loads them with your plugin. It takes a filter and `--watch` like `happyview test`. Test files can live anywhere under `tests/happyview/src/` and are named `*.test.ts`; see [Testing](https://happyview.dev/docs/getting-started/testing).

To call the plugin from a real project's scripts, serve that project with the plugin loaded:

```sh
scripts/happyview.sh dev ../my-app
```

It serves at `http://127.0.0.1:3000`, or on `PORT`. Writes from it reach your real PDS, as with `hpy happyview dev`.

## Release and publish

The workflow publishes to your account's own repository, as `software.release` records the registry indexes. Set it up once:

1. Sign in for CI and copy the credential it prints:

   ```sh
   hpy registry login --export
   ```

2. In your repository, go to **Settings > Secrets and variables > Actions** and add it as a secret named `HPY_CREDENTIAL`.

The credential is its own session. Signing out locally doesn't affect it. If it expires or you revoke it, publishing fails with `your session has expired or was revoked`; export a new one and replace the secret.

Releases follow your commit messages, using [Conventional Commits](https://www.conventionalcommits.org): `fix:` makes a patch release, `feat:` a minor one, and `feat!:` or a `BREAKING CHANGE:` footer a major one. The first release is 1.0.0. On each push to a release branch, the workflow:

1. runs the same checks as on a pull request;
2. works out the next version, stamps it into `manifest.json`, and builds the module;
3. creates a GitHub release with the module and manifest attached;
4. publishes the version to the registry with `hpy`, creating your registry project from `hpy.toml` the first time.

| Branch | Versions | Registry channel |
| --- | --- | --- |
| `main` | `1.2.0` | `latest` |
| `beta` | `1.3.0-beta.1` | `beta` |
| `alpha` | `1.3.0-alpha.1` | `alpha` |

Before starting new prereleases on `beta` or `alpha`, merge `main` into it, or the next version continues the old prerelease line. Pull requests and other branches never publish, and neither does `happyproto/plugin-starter` itself: both workflows' publishing jobs only run in repositories made from it.

A published version can't change. If the registry step fails after the GitHub release was created, rerunning the release workflow won't retry it, because there's no new release to make. Fix the cause, such as an expired `HPY_CREDENTIAL`, then go to **Actions > Publish a release > Run workflow** and enter the version, for example `1.2.0`. It publishes that release's own module and manifest to the channel its version belongs on (`latest`, or the prerelease's `beta` or `alpha`), and skips a version the registry already has. It never cuts a release.

`hpy registry plugin status` shows what the registry has.

## Keeping it current

The template pins the versions it builds and tests with. Bump them in their own commits, and run `cargo test` and `scripts/happyview.sh test` after each.

| Pin | Where | How to bump |
| --- | --- | --- |
| HappyView for tests | `HAPPYVIEW_VERSION` in `scripts/happyview.sh`, and `version` in `tests/happyview/happyview.toml` | Set both to a [HappyView release](https://github.com/gamesgamesgamesgamesgames/happyview/releases) without its `v`. Raise `"env:happyview"` in `hpy.toml` only when the plugin starts needing something newer. |
| TypeScript interpreter | `TYPESCRIPT_VERSION` in `scripts/happyview.sh` | Set it to a `happyview-typescript-v*` [plugins release](https://github.com/happyproto/plugins/releases) without the prefix. |
| Plugin SDK | `Cargo.toml` follows HappyView's `beta` branch; `Cargo.lock` holds the exact commit | `cargo update -p happyview-plugin-sdk`, then commit `Cargo.lock`. |
| `hpy` | `hpy-channel: beta` in both workflows | Change it to `stable` once `hpy` 1.0.0 is out. |
| Rust | `channel` in `rust-toolchain.toml` | Set it to a newer Rust release. |

## Install it

Once the registry lists your plugin (HappyView refreshes its copy every 15 minutes), an instance installs it from **Integrations > Plugins > Add plugin**. In a HappyView project:

```sh
hpy happyview add acme.slugify
```

If someone else publishes a project with the same name, pass `--project at://<your-did>/software.release.project/<id>`. Scripts also need an interpreter, such as `happyview-typescript`. [Plugins](https://happyview.dev/docs/guides/plugins) covers channels, updates, and capabilities.

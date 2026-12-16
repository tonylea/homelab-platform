# homelab-platform

This repo holds the shared services of a home Kubernetes cluster (networking, storage, secrets, GitOps, databases, runners and observability), the Terraform for the accounts and network around it, and the Ansible that builds its nodes and the homelab Mac.

## Layout

- `helm/<group>/<chart>`: one chart per function, grouped by area.
- `helm/<group>/<chart>/argo/<release>.yaml`: the chart's Argo settings file, one per release. It holds the namespace, sync options, and each chart value that takes a domain or cluster detail.
- `argo/root.yaml` and `argo/apps/<group>.yaml`: the root Application, and one ApplicationSet per group, which generates an Argo app from every settings file in that group. `argo/apps/applicationset-template.yaml` is the shared template they are built from.
- `terraform/<name>`: one root module per folder, each run by the Terrakube workspace of the same name, which `terraform/terrakube` declares. `terraform/hcp`, the base of an HCP Terraform organisation, has no workspace.
- `ansible/playbooks/<play>`: one folder per play, each run by its own Semaphore template, which `terraform/semaphore` declares.
- `poller/`: the Go source of `repo-poller`, which starts the Terrakube plans and Semaphore runs. A merge that changes it publishes an image, and `helm/gitops/repo-poller` pins the image to use.
- `docs/`: the Terraform layout, the naming convention and the Terrakube runbook.
- `scripts/`: scripts run by hand.

## Rules

- **Everything goes in by pull request, which the user merges.** Open one pull request for everything that can merge together.
- **Every change takes effect through a release.** Argo and `repo-poller` both follow the newest release tag, and a merge cuts a release only when it holds a `feat`, `fix`, `perf` or `revert` commit. A merge without one waits for the next release, which carries its changes whatever their commit types.
- **Know what a release starts before opening the pull request.** A release that changes `terraform/<name>` starts that workspace's plan, which waits for the user's approval. A release that changes a play's folder starts a real run of that play against its hosts, with no approval. The pull request says at the top what it will start.
- **A job started by hand in Terrakube's UI runs the head of `main`, not the release**, so it can apply changes no release holds yet.
- **Code over UI.** Anything that can be done by code is done by code. Where a step can only be done by hand, give the user exact instructions or a paste-ready command with every known value filled in, and wait.
- **Domains and cluster details never appear in the repo**: neither of the homelab's two domains in any form, dashes for dots included, nor the cluster's IP addresses, host names, NFS exports, or StorageClass, Gateway and Multus network names. Host names are kept in the private `homelab-inventory` repo, and the rest in 1Password. Charts get them as `global` Helm values, which `argo/apps/applicationset-template.yaml` builds and a settings file's `clusterValues` maps onto chart values. Terraform reads them from the `cluster-values` 1Password item, and playbooks get them as Semaphore variables named after the `global` keys in snake_case. CI fails on a domain or a private IP address; tests use `example.invalid` and 192.0.2.0/24.
- **Never run `op` and never read 1Password.** Write the `op` command for the user to run, and ask the user what an item holds.
- **Nothing is run against the cluster unless the user asks for it**, reads included. For logs, metrics and traces use the Grafana MCP tools.
- **Never run `terraform apply`.**
- **This file is changed only when the user asks.** If it looks wrong or out of date, tell the user what you found and the wording you propose, and wait.
- **A deletion that takes effect at once needs the user's say-so first**: a Kubernetes object, a branch, anything run by command. A request to remove something is that say-so for everything the removal plainly needs. A deletion made through a pull request needs no separate sign-off: the pull request names what it deletes at the top, and the user's merge, and the approval of the Terraform apply where Terraform is involved, are the sign-off.
- **An ApplicationSet can never delete an app.** Every ApplicationSet keeps `preserveResourcesOnDeletion: true` and `applicationsSync: create-update`. An app is retired by deleting its chart folder, then its Argo app.
- **Other charts depend on what this repo provides.** A change to a Gateway, a StorageClass, a `global` key, a CRD version or a node label key is checked against every chart in this repo, and named at the top of the pull request so the user can check the charts held elsewhere.
- **One chart per function.** Each chart here wraps one of three things: the project's own chart, where it is official or widely used and does what is needed; a `helm-chart-<name>` repo created by `terraform/github`, where the project publishes none; or, for a few manifests with no image of their own, templates in the chart folder.
- **Each Terraform root module reads 1Password with its own service account**, passed in as `op_service_account_token`. Tokens are never shared between modules.
- **A resource that already exists is imported, never recreated**, unless the user agrees to a replacement.
- **Terraform tests assert on what the code declares.** Mocks stand in only for the provider's API. Read `docs/terraform.md` and `docs/naming-convention.md` before writing Terraform.
- **A Trivy finding is fixed, not ignored, unless the user accepts the risk.** An accepted finding is ignored inline on the one resource it concerns, as `#trivy:ignore:<ID>`, under a comment giving the date it was accepted and the reason. It is never ignored repo-wide.
- **Metrics from every app**, through a `ServiceMonitor` or `PodMonitor`. Where an app exposes none, raise it with the user.
- **Every web UI has a URL**: an HTTPRoute on the internal Gateway as `<name>.internal.<baseDomain>`. external-dns writes its DNS record from the route, so `terraform/unifi` gets none. A component running more than one pod has none, since a URL would reach one pod at random.
- **Reuse, never blindly copy.** An existing file can be the starting point, but every line taken from it is checked for this chart, module and repo, and kept only if it fits.

## Who does what

- **The main session decides.** It makes the core decisions (what runs, which mechanism, trade-offs, requests and limits), reviews every diff, and keeps anything touching credentials or a deletion that takes effect at once.
- **The `builder` agent writes code**: charts, Terraform, Ansible and tests. It makes the detail choices left open (names, labels, value layout) to fit the repo, and stops when a decision is missing or a fact contradicts what it was told.
- **The `chore` agent does lookups and mechanical work**: file contents, chart defaults, provider docs, renames, formatting, spelling-list and lint fixes.

## Comments

A comment saying what a setting, step or block does is a sign the code needs a better name or structure:

- A comment explaining an expression: split it into named parts (Terraform `locals`, Ansible `vars`, a Helm template variable).
- A comment explaining a block: make the block its own named unit (a Terraform module, an Ansible task file, a Helm named template).
- A comment stating a rule that must hold: enforce it so breaking it fails (a Terraform `validation` or `precondition`, an Ansible `assert`, Helm `required` or `values.schema.json`).

A comment is fine to explain why something is done a particular way, once every other way of simplifying it has fallen short.

## Commit types

Types are commitlint's `config-conventional` set. Exactly one describes a change.

- `feat`: adds, alters or removes behaviour that users of the deployment can see and rely on.
- `fix`: makes something in the deployment that was broken work. Repairing CI, linting, spelling or anything else outside the deployment is not a `fix`: it takes the type of what it changes.
- `perf`: keeps the behaviour and uses less time, CPU, memory or storage.
- `revert`: undoes earlier commits.
- `refactor`: restructures code so it does exactly what it did before.
- `test`: changes tests.
- `ci`: changes GitHub Actions workflows or their scripts.
- `build`: changes the repo's own tooling: `package.json`, lock files, tool versions.
- `docs`: changes documentation for people, apart from `CLAUDE.md`.
- `style`: changes formatting and nothing else.
- `chore`: changes no behaviour and isn't code structure: editing `CLAUDE.md`, tidying tool config, release commits.

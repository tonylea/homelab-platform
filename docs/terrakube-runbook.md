# Terrakube runbook

Procedures for running Terrakube, which applies the Terraform in this repository. Each section is a numbered procedure for one task.

Terrakube runs in the namespace `terrakube`, from `helm/terraform/terrakube`. Its organisation, template, SSH key and workspaces are declared in `terraform/terrakube`, which the `terrakube` workspace applies to itself. `helm/gitops/repo-poller` runs the CronJob that starts plans, at the commit of this repository's newest release.

Terrakube holds no secret of its own: every value below lives in a 1Password item in the vault Homelab and reaches the cluster through an ExternalSecret.

## What a job runs

- **A job the poller starts** runs the commit of the newest release tag at or above 1.0.0. A merge cuts a release only when it holds a `feat`, `fix`, `perf` or `revert` commit. Any other merge starts nothing, and its changes wait for the next release.
- **A job started by hand in Terrakube's UI** runs the head of the branch `main`, not the release. It can hold merged changes that no release holds yet, and approving it applies them. Compare `main` with the newest release before approving one.

After a job started by hand, the poller does nothing for that workspace until a release newer than the job's commit changes its folder.

## Adding a workspace

A workspace runs the folder `terraform/<workspace>`, at the commit of the newest release. The workspace needs a 1Password service account that its Terraform reads secrets with.

1. In 1Password, create a service account named `terrakube-workspace-<workspace>-ro` (or `-rw` when the workspace writes 1Password items), with access to the vault Homelab only. This step can only be done by hand.
2. Store its token in the item "1Password Service Account: terrakube-workspace-`<workspace>`-ro" in the vault Homelab, in the field `credential`. The `terrakube` workspace reads the token from there, so the item's title must match the account name exactly.
3. Create the folder `terraform/<workspace>`. Declare the variable `op_service_account_token` in it as an ephemeral, sensitive variable, as the other folders do.
4. In `terraform/terrakube/locals.tf`, add the workspace to `local.workspaces`:

   ```hcl
   <workspace> = {
     service_account = "terrakube-workspace-<workspace>-ro"
   }
   ```

5. Open a pull request with a `feat` commit, so that its merge cuts a release. Every `onepassword_item` the new workspace reads must hold its custom fields inside a section, because provider 3.4.1 drops custom fields that sit outside a section.
6. The merge cuts a release. Within about a minute of it, the repo poller starts a plan of the `terrakube` workspace, since the release changes a file under `terraform/terrakube`. Open the Terrakube UI, read the plan, and approve it as a member of the team `TERRAKUBE_ADMIN`.
7. The apply creates the workspace, and nothing else changes. The code gives it:
   - the template "Plan, approve and apply": a plan, then an approval by `TERRAKUBE_ADMIN`, then an apply;
   - the SSH key `homelab-platform`, which is the read deploy key of this repository;
   - the folder `/terraform/<workspace>`, Terraform 1.11.3 and `require_approve_to_apply`;
   - the branch `main`, which only a job started by hand follows;
   - the variable `TF_VAR_op_service_account_token`, sensitive, in the category ENV.
8. The variable is ENV on purpose. Terrakube gives a Terraform-category variable to the plan only and not to the apply, and an ephemeral value is never saved in a plan, so only an ENV variable reaches both steps.
9. The poller finds a workspace with no earlier job and starts its first plan, at the newest release, within a minute. Approve it in the Terrakube UI.

## Rotating each secret

Two things decide how fast a new value takes effect:

- ExternalSecrets refresh every 24 hours. To pick up a new 1Password value sooner, force a sync:

  ```sh
  kubectl annotate externalsecret <name> -n <namespace> force-sync="$(date +%s)" --overwrite
  ```

- A pod reads most secrets only at start. Argo's self-heal reverts the annotation that `kubectl rollout restart` adds, so delete the pods instead:

  ```sh
  kubectl delete pod <pod> -n <namespace>
  ```

A Terraform value written with a `*_wo` argument is not read again until its `*_wo_version` is raised in a pull request and the workspace applies. The poller starts that plan when a release holds the change. Where a procedure below opens a pull request for Terraform, the plan to approve starts within about a minute of the release that holds the merge.

### terrakube-admin

- Lives in: 1Password item `terrakube-admin`, fields `username` and `bcrypt-hash`.
- Read by: ExternalSecret `terrakube-dex-config-1password`, which builds the Dex configuration with the one static user, a member of `TERRAKUBE_ADMIN`.

1. Generate a bcrypt hash of the new password and write it to `bcrypt-hash`. Change `username` only when the login itself changes.
2. Force a sync of `terrakube-dex-config-1password` in `terrakube`.
3. Delete the Dex pod. Dex reads its configuration at start.

### terrakube-secrets

- Lives in: 1Password item `terrakube-secrets`, fields `patSecret`, `internalSecret` and `valkeyPassword`.
- Read by: ExternalSecrets `terrakube-api-secrets` (all three), `terrakube-executor-secrets` (`internalSecret` and `valkeyPassword`) and `terrakube-valkey-users` (`valkeyPassword`).

1. Write the new values to the item.
2. Force a sync of the three ExternalSecrets in `terrakube`.
3. Delete the pods of the API, the executor and Valkey. All of them read these values at start. The API and the executor read `internalSecret` from this one item, so both pick up a change together once their pods restart, and `valkeyPassword` has to change in all three places together.
4. Terrakube tokens are JWTs that the API issues (issuer `Terrakube`). After changing `patSecret`, check that the poller's team token and `terrakube-workspace-token` still work: look at `repo_poller_run_success`, and start a plan on the `terrakube` workspace in the UI. That plan runs the head of `main`, not the release: read its result and reject it if it holds changes. When either fails, mint it again with the `repo-poller-terrakube-token` or `terrakube-workspace-token` procedure below.

### terrakube-s3

- Lives in: 1Password item `terrakube-s3`, fields `AccessKeyId` and `SecretAccessKey`, the access key of the AWS user `terrakube-s3`.
- Read by: ExternalSecrets `terrakube-api-secrets` and `terrakube-executor-secrets`.

1. In AWS, create a second access key for the user `terrakube-s3`. No Terraform manages the key, so this step is by hand.
2. Write the new pair to the item.
3. Force a sync of both ExternalSecrets in `terrakube`, then delete the API and executor pods.
4. When Terrakube works, deactivate and delete the old access key in AWS.

### cnpg-backups-s3

- Lives in: 1Password item `cnpg-backups-s3`, fields `AccessKeyId` and `SecretAccessKey`, the access key of the AWS user `cnpg-backups`.
- Read by: ExternalSecret `terrakube-postgres-backup-s3`, which the ObjectStore `terrakube-postgres` uses.

1. In AWS, create a second access key for the user `cnpg-backups`, by hand as above.
2. Write the new pair to the item and force a sync of `terrakube-postgres-backup-s3` in `terrakube`.
3. Delete the pod of the database. The Barman Cloud sidecar reads the credentials at start. A single instance means a short outage of Terrakube, so choose the time.
4. Check that a new backup completes (`kubectl get backups.postgresql.cnpg.io -n terrakube`; plain `kubectl get backup` resolves to the MariaDB kind). Then delete the old access key.

### The database password

- Lives in: the secret `terrakube-postgres-app`, key `password`, which CloudNativePG generates for the user `terrakube`. It is not in 1Password.
- Read by: the Terrakube API, as the environment variable `DatasourcePassword`.

CloudNativePG generates the password into `terrakube-postgres-app` and it is not in 1Password. The documented way to change a role's password is [declarative role management](https://cloudnative-pg.io/docs/1.30/declarative_role_management): a role under `spec.managed.roles` of the Cluster, with a `passwordSecret` labelled `cnpg.io/reload: "true"`.

1. Try the change on a scratch cluster first, and read the page above for the installed version.
2. In `helm/terraform/terrakube/templates/postgres-cluster.yaml`, declare the role `terrakube` under `spec.managed.roles` with a `passwordSecret` that holds the new password, as the page describes. Open a pull request.
3. After the change has applied, delete the API pod so it reads the new secret at start.

### terrakube-workspace-token

- Lives in: 1Password item `terrakube-workspace-token`, field `credential`. It is a personal Terrakube token, valid for 365 days.
- Read by: `ephemeral.onepassword_item.terrakube_workspace_token` in `terraform/terrakube/secrets.tf`, which sets the ENV variable `TERRAKUBE_TOKEN` of the `terrakube` workspace through `terrakube_workspace_variable.terrakube_token`.

1. In the Terrakube UI, as the owner of the token, mint a new personal token with the longest lifetime. Do it before the old one expires, because the `terrakube` workspace applies the change with the old token.
2. Write the token to the field `credential`.
3. In `terraform/terrakube/modules/organization/workspaces.tf`, raise `value_wo_version` of `terrakube_workspace_variable.terrakube_token`.
4. Open a pull request, then approve the plan of the `terrakube` workspace in Terrakube.
5. If the old token has already expired, set `TERRAKUBE_TOKEN` by hand on the `terrakube` workspace in the Terrakube UI first, then follow steps 3 and 4.

### repo-poller-github-token

- Lives in: 1Password item `repo-poller-github-token`, field `credential`. It is a GitHub token that can read the repositories the workspaces use.
- Read by: ExternalSecret `repo-poller` in the namespace `repo-poller`, key `github-token`.

1. Create the new token in GitHub, with read access to the repository contents only, and write it to the field `credential`.
2. Force a sync of `repo-poller` in `repo-poller`. The CronJob starts a new pod every minute, so no restart is needed.
3. Revoke the old token in GitHub.

### repo-poller-terrakube-token

- Lives in: 1Password item `repo-poller-terrakube-token`, field `credential`. It is a team token for `TERRAKUBE_ADMIN`, valid for 365 days.
- Read by: ExternalSecret `repo-poller` in the namespace `repo-poller`, key `terrakube-token`.

1. In the Terrakube UI, mint a new team token for `TERRAKUBE_ADMIN`, with the longest lifetime, and write it to the field `credential`.
2. Force a sync of `repo-poller` in `repo-poller`. No restart is needed.
3. Delete the old token in the Terrakube UI.

### homelab-platform-deploy-key

- Lives in: 1Password item `homelab-platform-deploy-key`, an SSH Key item whose public half is a read-only deploy key of the repository `homelab-platform`. No Terraform manages the key in GitHub.
- Read by three consumers:
  - Argo CD: ExternalSecret `homelab-platform-repo`, in `helm/gitops/argo-cd`;
  - Terrakube: `terrakube_ssh.homelab_platform` in `terraform/terrakube/modules/organization/ssh.tf`, which every workspace clones with;
  - Semaphore: `semaphoreui_project_key.homelab_platform` in `terraform/semaphore/repo-homelab-platform.tf`.

1. Create a new ed25519 key pair and store it in the item, replacing the old one.
2. In GitHub, add the new public key to the repository `homelab-platform` as a read-only deploy key, then remove the old one once the three consumers work.
3. Force a sync of `homelab-platform-repo` in the namespace of Argo CD. Argo CD reads the secret live, so no restart is needed.
4. Raise `private_key_wo_version` in `ssh.tf` and in `repo-homelab-platform.tf`. Open a pull request.
5. Approve the plan of the `terrakube` workspace in Terrakube. Approve the plan of the `semaphore` workspace after that. It runs from the same pull request.

### Each workspace's 1Password service account token

- Lives in: 1Password item "1Password Service Account: `<account>`", field `credential`, where `<account>` is the `service_account` of the workspace in `terraform/terrakube/locals.tf`.
- Read by: `ephemeral.onepassword_item.workspace_service_account`, which sets the ENV variable `TF_VAR_op_service_account_token` on each workspace through `terrakube_workspace_variable.op_service_account_token`.

1. In 1Password, rotate the token of the service account and write it to the item.
2. In `terraform/terrakube/modules/organization/workspaces.tf`, raise `value_wo_version` of `terrakube_workspace_variable.op_service_account_token`. The one version covers every workspace, so all the variables are written again from 1Password.
3. Open a pull request. Approve the plan of the `terrakube` workspace.
4. The `terrakube` workspace reads its own token from the same place. Rotate it the same way, when its old token still works.

## Restoring the database

Terrakube's Postgres is the CloudNativePG cluster `terrakube-postgres`. It is backed up through the Barman Cloud plugin: the ObjectStore `terrakube-postgres` in the chart, a daily ScheduledBackup, and continuous WAL archiving. A restore creates a new cluster from those backups and leaves the old one alone.

1. When the old cluster still runs, take a fresh backup first, so the restore holds the latest data. Check it completed:

   ```sh
   kubectl get backups.postgresql.cnpg.io -n terrakube
   ```

2. Apply a new Cluster whose `bootstrap.recovery.source` names an `externalClusters` entry that uses the Barman Cloud plugin, with the ObjectStore as `barmanObjectName` and `serverName: terrakube-postgres`. This shape was proven on this cluster. It has no `spec.plugins`, so it archives nothing and cannot overwrite the old cluster's backups:

   ```yaml
   apiVersion: postgresql.cnpg.io/v1
   kind: Cluster
   metadata:
     name: <restored cluster>
     namespace: terrakube
   spec:
     instances: 1
     enablePDB: false
     storage:
       size: 5Gi
       storageClass: <the longhorn StorageClass of global.storageClasses.longhorn>
     bootstrap:
       recovery:
         source: <source name>
         database: terrakube
         owner: terrakube
     externalClusters:
       - name: <source name>
         plugin:
           name: barman-cloud.cloudnative-pg.io
           parameters:
             barmanObjectName: terrakube-postgres
             serverName: terrakube-postgres
     affinity:
       nodeSelector:
         kubernetes.io/arch: arm64
   ```

   To restore to a moment before a mistake, add `recoveryTarget.targetTime` under `bootstrap.recovery`.
3. Wait until the cluster is healthy (`kubectl get cluster <restored cluster> -n terrakube`). CloudNativePG creates the secret `<restored cluster>-app` and the service `<restored cluster>-rw`.
4. Check the data: open a `psql` session in the restored pod and count the rows of a table such as `workspace`.
5. Switch Terrakube to the restored database. The API finds its database in `helm/terraform/terrakube/values.yaml`, under `terrakube.api`: `properties.databaseHostname` is the service `terrakube-postgres-rw`, and the environment variable `DatasourcePassword` reads the key `password` of the secret `terrakube-postgres-app`. In one pull request, change the host to `<restored cluster>-rw` and the secret name to `<restored cluster>-app`.
6. In the same pull request, make the chart own the restored cluster, which retires the old one:
   - in `templates/postgres-cluster.yaml`, replace the old Cluster with the restored one, keeping its `bootstrap` and `externalClusters` exactly as applied, and add the `spec.plugins` entry with `isWALArchiver: true`, `barmanObjectName: terrakube-postgres` and a new `serverName` parameter, such as `<restored cluster>`, as the [plugin's usage page](https://cloudnative-pg.io/plugin-barman-cloud/docs/usage/) describes. The ObjectStore's own `serverName` stays empty. A new `serverName` keeps the cluster from writing over the old cluster's backups;
   - in `templates/postgres-scheduledbackup.yaml`, set `spec.cluster.name` to the restored cluster;
   - in `templates/postgres-podmonitor.yaml`, set the `cnpg.io/cluster` label selector to the restored cluster.
7. The pull request deletes the old cluster, and Argo prunes it together with its volume. The backups in S3 stay for the 30 days of the ObjectStore's retention policy. Merge it only when the restored data is correct.
8. The API starts with the new host and password. Check that Terrakube lists its workspaces, then check that a backup of the new cluster completes.

## Upgrading the chart

1. Read the release notes of the new Terrakube chart and of Terrakube itself. Look for changed or removed values under `terrakube.api`, `terrakube.executor`, `terrakube.dex`, `terrakube.valkey` and `terrakube.ingress`, and for database migrations.
2. In `helm/terraform/terrakube/Chart.yaml`, change the `version` of the `terrakube` dependency.
3. Refresh the files the repository keeps. This step runs on your machine:

   ```sh
   helm dependency update helm/terraform/terrakube
   ```

   Commit the new `charts/terrakube-<version>.tgz` and `Chart.lock`, and remove the old `.tgz`.
4. Adapt `helm/terraform/terrakube/values.yaml` to the release notes. Check the settings that were chosen for the current version and may no longer fit:
   - the JVM ceilings in `JAVA_TOOL_OPTIONS`, `-Xmx1g` for the API and `-Xmx512m` for the executor, which are provisional: compare them with the memory the pods use after the upgrade;
   - the `startupProbe.failureThreshold` override of the API, which allows a slow first start;
   - the Dex image tag.
5. Open a pull request with a `feat` or `fix` commit, so that its merge cuts a release. Argo follows the newest release tag.
6. After the release, Argo deploys the chart. Watch the API pod start, then check the Terrakube UI and that the poller's next run succeeds.
7. Read the newest `terrakube-io/terrakube` provider release notes, for a line that names the Terrakube version it supports (the notes of provider 0.30.0 name 2.34.0). The provider is pinned in `terraform/terrakube/versions.tf` and in its lock file. When no note names the new version, support is unknown: start a plan of the `terrakube` workspace in the UI before relying on it. That plan runs the head of `main`, not the release.

## When the poller stops starting plans

The CronJob `repo-poller-terrakube` in the namespace `repo-poller` runs every minute and pushes its metrics to the Pushgateway when it ends. Its sibling `repo-poller-semaphore` starts Semaphore's runs by the same rule: see the last step.

1. Check that the change is in a release. The poller follows the newest release tag at or above 1.0.0, so a merge that cut no release starts nothing:

   ```sh
   git fetch --tags
   git tag --contains <commit>
   ```

   No output means that no release holds the commit yet.
2. Check the metrics of the job `repo-poller`, with the label `mode="terrakube"`:
   - `repo_poller_run_success` is 1 when the run finished without a Terrakube failure, and 0 when it did not;
   - `repo_poller_last_run_timestamp_seconds` shows when the last run finished. When it is older than a few minutes, the CronJob is not running: look at its Jobs and events;
   - `repo_poller_workspaces{decision="..."}` counts the workspaces by decision (`skip`, `none`, `plan` and `error`), and `repo_poller_workspace_errors` and `repo_poller_plans_started` count errors and started plans.
3. Read the decision lines in Loki. Each run writes one JSON line per workspace, with the message `workspace decision`. Query the namespace `repo-poller`:

   ```logql
   {namespace="repo-poller"} | json | decision != ""
   ```

   The fields are `org`, `workspace_id`, `workspace`, `repo`, `branch`, `folders`, `release`, `release_commit`, `last_seen`, `decision`, `reason`, `dry_run`, `auto_apply` and, when a plan started, `job_id`. Find the time of the release first, then count the lines around it, then read the raw lines of the workspace.
4. Read the `decision` and the `reason`:
   - `skip`: the workspace is deleted, locked, has a source that is not a GitHub repository, has no default template, or has no branch. `repository has no release at or above 1.0.0` means that the repository's releases are still 0.x, or that it has none. A `reason` that begins with "template lacks approval before apply" means the approval guard held the workspace back, because its template has no approval step before every apply step.
   - `none`: one of three reasons:
     - `release equals last-seen commit`: the workspace's last job already ran the release's commit;
     - `last-seen commit is newer than the release`: the last job was started by hand from the head of `main`. The poller waits for a newer release;
     - `no change under the folder`: the release changes nothing under the workspace's folder.
   - `plan`: a plan was started, for `no last-seen commit`, `folder is the repository root`, `change under the folder`, or a failed or truncated comparison.
   - `error`: the `reason` names the step that failed, such as looking up the newest release or creating the job.
5. When the run itself fails, the log line `list workspaces failed` carries `token_refused`. When it is true, a token has expired or been revoked. Both tokens last 365 days. Rotate `repo-poller-terrakube-token` or `repo-poller-github-token` above.
6. When no workspace is listed at all, check the organisation ID the CronJob reads. It is `global.terrakube.organizationId`, which comes from the field `terrakube-organization-id` of the 1Password item `cluster-values`, and reaches the CronJob as `TERRAKUBE_ORG_IDS`. A wrong or empty value lists no workspace.
7. When GitHub answers with errors in the `reason` of a workspace (the newest release or the comparison), check the rate limit of the token in `repo-poller-github-token`. The failing workspaces recover on a later run.
8. A plan that was started but did not run is in Terrakube, not in the poller: open the workspace in the Terrakube UI and check its jobs.
9. For a play that did not run, look at the CronJob `repo-poller-semaphore` in the same way. Its metrics have the label `mode="semaphore"`, and its decision lines have the message `template decision`, with `project`, `template` and `folder` in place of the workspace's fields, and `task_id` when a run started. Its `none` has one more reason, `task in progress`. A started run is a real run against real hosts: no step waits for approval. It runs the play at the release's commit, with the inventory from the head of the private `homelab-inventory` repository.

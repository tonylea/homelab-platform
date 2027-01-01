# Changelog

All notable changes to this project will be documented in this file. See [commit-and-tag-version](https://github.com/absolute-version/commit-and-tag-version) for commit guidelines.

## [2.35.0](https://github.com/tonylea/homelab-platform/compare/v2.34.0...v2.35.0) (2027-01-01)

### Features

* **repositories:** deploy a category repo and its workspaces from one module ([dfb9f45](https://github.com/tonylea/homelab-platform/commit/dfb9f45b04196277e3a805ca62554f77b0101f92))
* **repositories:** replace homelab-home-automation with homelab-smart-home ([8ef76f8](https://github.com/tonylea/homelab-platform/commit/8ef76f840f4a91a00b25422e425e75262be12e0e))

## [2.34.0](https://github.com/tonylea/homelab-platform/compare/v2.33.0...v2.34.0) (2027-01-01)

### Features

* **terrakube:** rename the github workspace to repositories ([41e91a8](https://github.com/tonylea/homelab-platform/commit/41e91a81afc612927bd124c461f45206fc07d825))

## [2.33.0](https://github.com/tonylea/homelab-platform/compare/v2.32.0...v2.33.0) (2026-12-31)

### Features

* **k3s:** apply node labels to running nodes ([576def4](https://github.com/tonylea/homelab-platform/commit/576def4fafca22c88a25c1dbaa0c740459535f82))

## [2.32.0](https://github.com/tonylea/homelab-platform/compare/v2.31.0...v2.32.0) (2026-12-31)

### Features

* **semaphore:** run media's playbook for real ([f998597](https://github.com/tonylea/homelab-platform/commit/f9985971345cb14eee261f098cbacf8b7978b2c8))

## [2.31.0](https://github.com/tonylea/homelab-platform/compare/v2.30.0...v2.31.0) (2026-12-31)

### Features

* **semaphore:** run media's playbook from homelab-media ([b390ed5](https://github.com/tonylea/homelab-platform/commit/b390ed5d9136f4dd3556932af7bd87682a7b126c))

## [2.30.0](https://github.com/tonylea/homelab-platform/compare/v2.29.0...v2.30.0) (2026-12-31)

### Features

* **ansible:** build k3s nodes with baseline roles that no longer patch ([e4939dc](https://github.com/tonylea/homelab-platform/commit/e4939dce513793a0b791fef5aa1c00c3c8d654b5))
* **ansible:** stop homelab-mac upgrading Tart on every run ([2909f41](https://github.com/tonylea/homelab-platform/commit/2909f41ed277166c848aeb37d222466a177d5864))

## [2.29.0](https://github.com/tonylea/homelab-platform/compare/v2.28.0...v2.29.0) (2026-12-31)

### Features

* **ansible:** add a manual play that patches the nodes and the Mac ([3e7fd48](https://github.com/tonylea/homelab-platform/commit/3e7fd4879743d84e565e18e11d361dc262648e70))
* **gitops:** run the repo-poller release that leaves manual templates alone ([0acbb67](https://github.com/tonylea/homelab-platform/commit/0acbb67bfec4a2449735c55e60b2615dfc606052))
* **semaphore:** add the patch environment and template ([914e2db](https://github.com/tonylea/homelab-platform/commit/914e2dbbdaabdf50bbe21ac136927cc4994b18e3))

## [2.28.0](https://github.com/tonylea/homelab-platform/compare/v2.27.3...v2.28.0) (2026-12-31)

### Features

* **gitops:** keep the patch template out of repo-poller's hands ([cbdc457](https://github.com/tonylea/homelab-platform/commit/cbdc457fbc322e9b59ec959b9bd4b90546f88238))
* **poller:** skip templates listed as manual ([1a65eca](https://github.com/tonylea/homelab-platform/commit/1a65ecadfc1162578116ddcddeba1ef434953dd7))

## [2.27.3](https://github.com/tonylea/homelab-platform/compare/v2.27.2...v2.27.3) (2026-12-31)

### Bug Fixes

* **ansible:** pin the k3s-cluster roles that fail a dry run on a node without python3-apt ([97918dd](https://github.com/tonylea/homelab-platform/commit/97918dddd3593ac14d787b9a6f10daa012a7681f))
* **scripts:** install python3-apt so Ansible can dry-run a new node ([9f875fc](https://github.com/tonylea/homelab-platform/commit/9f875fc46c0ec18737164da31aaac3c2c2266339))

## [2.27.2](https://github.com/tonylea/homelab-platform/compare/v2.27.1...v2.27.2) (2026-12-31)

### Bug Fixes

* **ansible:** fail a k3s-cluster dry run on any label read error except a node not yet in the cluster ([748be95](https://github.com/tonylea/homelab-platform/commit/748be95a28208479ba19946d7945fb95b44a6716))
* **ansible:** let the k3s-cluster dry run finish on a node that is not in the cluster yet ([b3a55de](https://github.com/tonylea/homelab-platform/commit/b3a55de9662ec52e0ff518bd05aa06efc0219d82))
* **ansible:** pin the k3s-cluster roles that complete a dry run on a fresh node ([e315fe9](https://github.com/tonylea/homelab-platform/commit/e315fe94fb003d7c541bc7b25154b1119d8dcac6))

## [2.27.1](https://github.com/tonylea/homelab-platform/compare/v2.27.0...v2.27.1) (2026-12-31)

### Bug Fixes

* **semaphore:** resend each secret's value when its list position changes name ([8107de5](https://github.com/tonylea/homelab-platform/commit/8107de5a8805e88c1e837ab207f4ea55b910fa1b))

## [2.27.0](https://github.com/tonylea/homelab-platform/compare/v2.26.0...v2.27.0) (2026-12-31)

### Features

* **ansible:** keep k3s and Longhorn data on a separate disk where a node sets one ([fd73687](https://github.com/tonylea/homelab-platform/commit/fd73687af09c8cb956b94c35f0b1d445b15db6f4))
* **scripts:** create the node's Ansible user instead of passwordless sudo ([5539c62](https://github.com/tonylea/homelab-platform/commit/5539c62777f78311e9798115c0f0670e33d98dcd))
* **scripts:** prepare nodes whose OS disk holds no Longhorn data ([b3dd119](https://github.com/tonylea/homelab-platform/commit/b3dd1195f3ba6972580e3d76afaacd44b781fdd1))
* **scripts:** warn about root space instead of stopping ([202c13b](https://github.com/tonylea/homelab-platform/commit/202c13bc099a5eaac6387654a0d7b8f3fa12d815))
* **scripts:** wipe a reused USB disk instead of stopping ([07ae7ab](https://github.com/tonylea/homelab-platform/commit/07ae7ab70ef54a08839eb798fb87c5e7e6e3cadb))
* **scripts:** wipe, partition and format the USB disk for k3s and Longhorn ([a4e7a3a](https://github.com/tonylea/homelab-platform/commit/a4e7a3a21c403961c5f3b4227d7621b42f9099c0))

### Bug Fixes

* **scripts:** drop the fixed k3s usage figure from the root space warning ([2ca5cff](https://github.com/tonylea/homelab-platform/commit/2ca5cff02e1435518e69c9aa9851330eaa525049))

## [2.26.0](https://github.com/tonylea/homelab-platform/compare/v2.25.0...v2.26.0) (2026-12-31)

### Features

* **ansible:** give media its own playbook ([1216b29](https://github.com/tonylea/homelab-platform/commit/1216b29726f7393fc68e3e67ebadee59eaf650c3))
* **semaphore:** add media's template, starting in check mode ([1b4f887](https://github.com/tonylea/homelab-platform/commit/1b4f88786c619dc54f18ce58650de81310d356da))

## [2.25.0](https://github.com/tonylea/homelab-platform/compare/v2.24.0...v2.25.0) (2026-12-30)

### Features

* **terrakube:** give homelab-media one workspace for all its Terraform ([709eb57](https://github.com/tonylea/homelab-platform/commit/709eb57c2c966599b0eda9865434910585b7ab1f))
* **terrakube:** run homelab-media's UniFi Terraform ([75d4941](https://github.com/tonylea/homelab-platform/commit/75d49416e2b92d9aa8fd555ed2e2d97260f0e936))
* **traefik:** give UniFi a URL with a certificate that checks out ([210316c](https://github.com/tonylea/homelab-platform/commit/210316c25dee1e570ea5e02dd52b67738c711d99))

## [2.24.0](https://github.com/tonylea/homelab-platform/compare/v2.23.0...v2.24.0) (2026-12-30)

### Features

* **unifi:** leave the media DNS records to external-dns ([17d1e09](https://github.com/tonylea/homelab-platform/commit/17d1e09b71b4e63476ffc97473dc20d321c81905))

## [2.23.0](https://github.com/tonylea/homelab-platform/compare/v2.22.0...v2.23.0) (2026-12-30)

### Features

* **unifi:** let external-dns take ownership of the media DNS records ([988ce11](https://github.com/tonylea/homelab-platform/commit/988ce111b23af77964862f973752c33ae7387e1a))

## [2.22.0](https://github.com/tonylea/homelab-platform/compare/v2.21.0...v2.22.0) (2026-12-30)

### Features

* **argo:** turn prune back on for the media apps ([352be73](https://github.com/tonylea/homelab-platform/commit/352be7384fb4d29a5c2140a3b5b1f6665d083a56))

### Reverts

* Revert "chore: ask before Claude runs kubectl" ([5bd770b](https://github.com/tonylea/homelab-platform/commit/5bd770b96691082a42f4417db232c1cae4ada5a7))

## [2.21.0](https://github.com/tonylea/homelab-platform/compare/v2.20.0...v2.21.0) (2026-12-30)

### Features

* **argo:** deploy the media apps from homelab-media's newest release ([430d7bd](https://github.com/tonylea/homelab-platform/commit/430d7bd016d6e0db28e19341e4ded5045656aeef))

## [2.20.0](https://github.com/tonylea/homelab-platform/compare/v2.19.0...v2.20.0) (2026-12-30)

### Features

* **argo:** pass the VPN provider to the apps as a global value ([ad9b0aa](https://github.com/tonylea/homelab-platform/commit/ad9b0aad2c854f1a2f5425d3fc42c29b7f7114b7))

## [2.19.0](https://github.com/tonylea/homelab-platform/compare/v2.18.0...v2.19.0) (2026-12-30)

### Features

* **argo:** generate the media apps from their settings files ([6eae504](https://github.com/tonylea/homelab-platform/commit/6eae5042fe5b1e08132dad5d1537f73baf4732ba))

## [2.18.0](https://github.com/tonylea/homelab-platform/compare/v2.17.0...v2.18.0) (2026-12-30)

### Features

* **argo:** let a settings file pass chart files as values ([1625851](https://github.com/tonylea/homelab-platform/commit/16258511aa0cef95b08631a003b54e915f839b51))
* **argo:** stop the media parent app pruning while its apps move ([69f1879](https://github.com/tonylea/homelab-platform/commit/69f1879b1e3f52b51f5d1d1ff1dee521334c1f6e))
* **terraform:** leave the second Plex's name to the media category ([0a8771d](https://github.com/tonylea/homelab-platform/commit/0a8771de7246f0f1cee9b311122049daf1c18ad7))
* **terraform:** make the nfs and plex2 names aliases of the Mac's own ([830e592](https://github.com/tonylea/homelab-platform/commit/830e592d7e86901a2910a6622b5ed6d1a8f99ce4))
* **terraform:** name the NFS server and the second Plex in DNS ([f3117fd](https://github.com/tonylea/homelab-platform/commit/f3117fd3024f12dfb58f3119fcb0912a4caf1746))

### Documentation

* add the naming convention for Terraform and UniFi ([04f65a0](https://github.com/tonylea/homelab-platform/commit/04f65a0a114fb32a37d323c12d8916b6ee6d8231))
* name UniFi clients by location and blocking policies DENY ([1fdf24a](https://github.com/tonylea/homelab-platform/commit/1fdf24ab0f3336d8c33b1c9b7aeac2105bd383d5))

## [2.17.0](https://github.com/tonylea/homelab-platform/compare/v2.16.0...v2.17.0) (2026-12-30)

### Features

* **gitops:** start plans and plays from releases, not from merges ([86f47c0](https://github.com/tonylea/homelab-platform/commit/86f47c0fde61e36422949ac8aad8e87c90bd03e3))

## [2.16.0](https://github.com/tonylea/homelab-platform/compare/v2.15.0...v2.16.0) (2026-12-30)

### Features

* **poller:** publish the image under the repo's release number ([c5d2371](https://github.com/tonylea/homelab-platform/commit/c5d2371b28552e1d6fb4d35f0a5de3a95f4e0b9b))

## [2.15.0](https://github.com/tonylea/homelab-platform/compare/v2.14.0...v2.15.0) (2026-12-30)

### Features

* **argo-cd:** read the media and home automation category repositories ([f907012](https://github.com/tonylea/homelab-platform/commit/f907012e9f983b8c7c531f258462acbd08c7b6bc))
* **terrakube:** add an SSH key for each category repository ([58b1378](https://github.com/tonylea/homelab-platform/commit/58b1378a4d4f7c1b97a25fce12207456e9030d5c))

### Documentation

* explain how to rotate the category repository deploy keys ([6ed549f](https://github.com/tonylea/homelab-platform/commit/6ed549fbc3081598d39c80f5c491f12312174d6d))
* remove the Terrakube runbook ([fc4c760](https://github.com/tonylea/homelab-platform/commit/fc4c7605cee9b80452bf27bdfcfe88775cac1818))

## [2.14.0](https://github.com/tonylea/homelab-platform/compare/v2.13.0...v2.14.0) (2026-12-30)

### Features

* **github:** create the media and home automation category repositories ([03a1163](https://github.com/tonylea/homelab-platform/commit/03a1163a812d2485b3df25842604fca0f2ba045e))
* **github:** describe what each category repository runs ([da7fde1](https://github.com/tonylea/homelab-platform/commit/da7fde1f235ca374a89b5ad9fdbb11407f00a5bd))
* **github:** say the home automation repository holds Ansible ([2c9f6f4](https://github.com/tonylea/homelab-platform/commit/2c9f6f4c319489a3e6f7b3b5227492eee068cf2b))

## [2.13.0](https://github.com/tonylea/homelab-platform/compare/v2.12.0...v2.13.0) (2026-12-29)

### Features

* **ansible:** make a downloads folder for Whisparr ([621ad3b](https://github.com/tonylea/homelab-platform/commit/621ad3ba392b40c01d1dbb8cf573b7499e9b6ae4))

## [2.12.0](https://github.com/tonylea/homelab-platform/compare/v2.11.0...v2.12.0) (2026-12-24)

### Features

* **github:** give homebrew-tap a release key so it can version itself ([6c63db3](https://github.com/tonylea/homelab-platform/commit/6c63db38e9e4a6cade9c5951922b0f973e788269))

## [2.11.0](https://github.com/tonylea/homelab-platform/compare/v2.10.0...v2.11.0) (2026-12-24)

### Features

* **github:** describe homebrew-tap without naming its first formula ([c55b01b](https://github.com/tonylea/homelab-platform/commit/c55b01b08bb819bb4d65eb0aca5c07a6a4d1e524))

## [2.10.0](https://github.com/tonylea/homelab-platform/compare/v2.9.0...v2.10.0) (2026-12-24)

### Features

* **github:** create the homebrew-tap repository for installing gtd-mcp ([fd76da4](https://github.com/tonylea/homelab-platform/commit/fd76da423a1ec626dbaf56371d9db0b17740c55d))

## [2.9.0](https://github.com/tonylea/homelab-platform/compare/v2.8.0...v2.9.0) (2026-12-23)

### Features

* **unifi:** allow k3s to ping the IoT VLAN ([d4ccbea](https://github.com/tonylea/homelab-platform/commit/d4ccbea98ca871d97a0d6a7b351bd125eadf09a0))

## [2.8.0](https://github.com/tonylea/homelab-platform/compare/v2.7.0...v2.8.0) (2026-12-23)

### Features

* **unifi:** allow ESPHome in k3s to reach ESP32 devices on the IoT VLAN ([ffbb4f6](https://github.com/tonylea/homelab-platform/commit/ffbb4f68e9cb28aaec87b93890e23817fbde1d41))

## [2.7.0](https://github.com/tonylea/homelab-platform/compare/v2.6.0...v2.7.0) (2026-12-21)

### Features

* **github:** create the gtd-mcp repository ([3565db5](https://github.com/tonylea/homelab-platform/commit/3565db52e3f00eba9d43dc70f05401fbef038e5f))
* **github:** give gtd-mcp the standard repository settings ([b99b4fd](https://github.com/tonylea/homelab-platform/commit/b99b4fd3f408b7cf8fe0ff7e0c8211b0222d35cc))
* **github:** make the gtd-mcp repository public ([bf32dc2](https://github.com/tonylea/homelab-platform/commit/bf32dc24b75c33d03d3a023c3ec307941053d101))
* **github:** protect main on the gtd-mcp repository ([720cecc](https://github.com/tonylea/homelab-platform/commit/720cecca5889fe8b35a807d86ed5a6e55750d47f))

## [2.6.0](https://github.com/tonylea/homelab-platform/compare/v2.5.0...v2.6.0) (2026-12-16)

### Features

* **poller:** follow each repo's newest release instead of its branch head ([00f99fa](https://github.com/tonylea/homelab-platform/commit/00f99fa4716048331ee303894013f19bee157380))
* **poller:** refuse a release tag that has no commit ([9724505](https://github.com/tonylea/homelab-platform/commit/97245057489a62ac74c3c069d9037e0247f36142))

## [2.5.0](https://github.com/tonylea/homelab-platform/compare/v2.4.0...v2.5.0) (2026-12-15)

### Features

* **alloy:** strip colour codes from pod logs and keep Home Assistant's logger name ([244f7ce](https://github.com/tonylea/homelab-platform/commit/244f7ce2a40448dd5236b06e34694749f2d64b3a))

## [2.4.0](https://github.com/tonylea/homelab-platform/compare/v2.3.0...v2.4.0) (2026-12-14)

### Features

* **semaphore:** run the homelab Mac's play for real ([5c62298](https://github.com/tonylea/homelab-platform/commit/5c6229880bf338f5d89473327275d6abd738d260))

## [2.3.0](https://github.com/tonylea/homelab-platform/compare/v2.2.0...v2.3.0) (2026-12-14)

### Features

* **semaphore:** add the homelab Mac's template, starting in check mode ([58c8250](https://github.com/tonylea/homelab-platform/commit/58c8250142f4dc96fa81d88469d46fdcb4d9ac3d))

## [2.2.0](https://github.com/tonylea/homelab-platform/compare/v2.1.0...v2.2.0) (2026-12-14)

### Features

* **ansible:** add the homelab Mac's play ([e46ff0a](https://github.com/tonylea/homelab-platform/commit/e46ff0a767294288e1c049fd211f869751b9c3fe))

## [2.1.0](https://github.com/tonylea/homelab-platform/compare/v2.0.1...v2.1.0) (2026-12-14)

### Features

* **semaphore:** name the cluster play's template and environment k3s-cluster ([01d614e](https://github.com/tonylea/homelab-platform/commit/01d614e639b0ce8df0a206e182a342cd2add3c95))
* **semaphore:** run the cluster play from its own folder, limited to its group ([702172d](https://github.com/tonylea/homelab-platform/commit/702172d100d61f14f099d568d0fd3a88e1142e6d))
* **unifi:** allow SSH from the k3s VLAN to the homelab Mac ([c68e839](https://github.com/tonylea/homelab-platform/commit/c68e839b8f68485fc6b5350d35c702cd9c28feee))

## [2.0.1](https://github.com/tonylea/homelab-platform/compare/v2.0.0...v2.0.1) (2026-12-14)

### Bug Fixes

* **ansible:** retry ufw when its capability check races k3s's ruleset sync ([99c6434](https://github.com/tonylea/homelab-platform/commit/99c64346bc2f8cda2afbcf09030b0d9819726842))

## [2.0.0](https://github.com/tonylea/homelab-platform/compare/v1.18.0...v2.0.0) (2026-12-14)

### ⚠ BREAKING CHANGES

* **ansible:** no login keeps sudo without a password on the nodes;
  every login's sudo asks for its own password.

### Features

* **ansible:** remove passwordless sudo from every node ([9f24d67](https://github.com/tonylea/homelab-platform/commit/9f24d671a43a2e13f5d9782c71f3c54cc2615829))

## [1.18.0](https://github.com/tonylea/homelab-platform/compare/v1.17.1...v1.18.0) (2026-12-14)

### Features

* **ansible:** stop giving Ansible's login passwordless sudo ([26eeddf](https://github.com/tonylea/homelab-platform/commit/26eeddfe5c05a5f0a11a7ae25b4de4ee96bf6aa0))

## [1.17.1](https://github.com/tonylea/homelab-platform/compare/v1.17.0...v1.17.1) (2026-12-14)

### Bug Fixes

* **semaphore:** read the inventory with its own read-only token ([78434ad](https://github.com/tonylea/homelab-platform/commit/78434ad1d212a971a3764764906493aa1aaac077))

## [1.17.0](https://github.com/tonylea/homelab-platform/compare/v1.16.0...v1.17.0) (2026-12-14)

### Features

* **semaphore:** run Ansible with each host's own login and sudo password ([c34a127](https://github.com/tonylea/homelab-platform/commit/c34a127c609d9c5ae3a60f729c697db536a53888))

## [1.16.0](https://github.com/tonylea/homelab-platform/compare/v1.15.0...v1.16.0) (2026-12-13)

### Features

* **semaphore:** remove the pagerduty template until terraform/pagerduty exists ([11d4d44](https://github.com/tonylea/homelab-platform/commit/11d4d44fb61cc2cb762c9cd9a72b121fd85d1f90))

## [1.15.0](https://github.com/tonylea/homelab-platform/compare/v1.14.1...v1.15.0) (2026-12-13)

### Features

* **gitops:** take repo-poller's Semaphore mode out of dry run ([27dd41f](https://github.com/tonylea/homelab-platform/commit/27dd41fb90cec2700bd6f22ca78977653e163b1e))

## [1.14.1](https://github.com/tonylea/homelab-platform/compare/v1.14.0...v1.14.1) (2026-12-13)

### Bug Fixes

* **networking:** write the app DNS records as CNAMEs to the Traefik records ([f27c001](https://github.com/tonylea/homelab-platform/commit/f27c0018afafe78a2865c4063fdfd2b37cf35977))

## [1.14.0](https://github.com/tonylea/homelab-platform/compare/v1.13.0...v1.14.0) (2026-12-13)

### Features

* **gitops:** run repo-poller's Semaphore mode as a dry run ([37104bf](https://github.com/tonylea/homelab-platform/commit/37104bf20904ee7eec46579e716b6b1a607f0a33))
* **unifi:** hand the platform apps' DNS records to external-dns ([46b76ac](https://github.com/tonylea/homelab-platform/commit/46b76acbca2b30aba87ea7e54ab9d34ce6533ff9))

## [1.13.0](https://github.com/tonylea/homelab-platform/compare/v1.12.1...v1.13.0) (2026-12-13)

### Features

* **networking:** add external-dns for the UniFi local DNS ([50418f0](https://github.com/tonylea/homelab-platform/commit/50418f0397e75daf70cd575c3dd5ca9e10e3d99d))
* **poller:** add a Semaphore mode that starts tasks when a watched folder changes ([26dde9f](https://github.com/tonylea/homelab-platform/commit/26dde9f01d7e3a7e4dc1a027db04c69fe29997a4))
* **semaphore:** give repo-poller its own task-runner login ([39ef346](https://github.com/tonylea/homelab-platform/commit/39ef346aafcaca1eb75e079aad62f55ab530f6de))

## [1.12.1](https://github.com/tonylea/homelab-platform/compare/v1.12.0...v1.12.1) (2026-12-13)

### Bug Fixes

* **ansible:** pin the role releases whose dry run completes ([9e4de07](https://github.com/tonylea/homelab-platform/commit/9e4de078a63d5a0b779ab9dd0bde543e69d8dad9))

## [1.12.0](https://github.com/tonylea/homelab-platform/compare/v1.11.1...v1.12.0) (2026-12-13)

### Features

* **semaphore:** read the homelab-platform repository with its existing deploy key ([5177658](https://github.com/tonylea/homelab-platform/commit/5177658a673db217a3f486765a99272ae4f2acfb))

### Documentation

* **terrakube:** add the Terrakube runbook ([b5b74e1](https://github.com/tonylea/homelab-platform/commit/b5b74e10c60f95ea05621dc04024ae93dd4f73bd))

## [1.11.1](https://github.com/tonylea/homelab-platform/compare/v1.11.0...v1.11.1) (2026-12-13)

### Bug Fixes

* **semaphore:** find each inventory through the template that uses it ([a7f6b24](https://github.com/tonylea/homelab-platform/commit/a7f6b2479e174e262924b84164ec44629cd0fdfb))

## [1.11.0](https://github.com/tonylea/homelab-platform/compare/v1.10.1...v1.11.0) (2026-12-13)

### Features

* **github:** import the existing repositories and their settings ([c9881b9](https://github.com/tonylea/homelab-platform/commit/c9881b99237dfb8abf3cd4312403b82d10a0ca56))
* **github:** restore the helm-chart-tfc-agent repository ([484cda4](https://github.com/tonylea/homelab-platform/commit/484cda4da5f855bc9289b1e172900c3a2e0b1351))
* **hcp:** keep only the HCP Terraform base, with no workspace for the other modules ([23c7f40](https://github.com/tonylea/homelab-platform/commit/23c7f402311d00ded40c347629fcd2e6e581b38f))
* **semaphore:** import the existing Semaphore project and deploy keys ([c747441](https://github.com/tonylea/homelab-platform/commit/c747441a87e626ae568ff0d0478f10186d1dce92))
* **terrakube:** add the semaphore and github workspaces ([52368cb](https://github.com/tonylea/homelab-platform/commit/52368cb0f0cfedc8579e175c4598524543101f62))

## [1.10.1](https://github.com/tonylea/homelab-platform/compare/v1.10.0...v1.10.1) (2026-12-13)

### Bug Fixes

* **terraform:** drop the grafana imports, which are already in state ([200832f](https://github.com/tonylea/homelab-platform/commit/200832f6342453cd992aadffbc8ce5b79ae185e9))
* **terraform:** manage the Cloudflare wildcard record that replaced komga and seerr ([f18cf3c](https://github.com/tonylea/homelab-platform/commit/f18cf3cdd0ab7b4d7ccb37a9b210766cc4087421))

## [1.10.0](https://github.com/tonylea/homelab-platform/compare/v1.9.0...v1.10.0) (2026-12-13)

### Features

* **terraform:** add the unifi, cloudflare and grafana Terrakube workspaces ([bdbbcb1](https://github.com/tonylea/homelab-platform/commit/bdbbcb15760586f26352041788181e6ded3f7989))
* **terraform:** import the existing unifi, cloudflare and grafana resources ([c4d0103](https://github.com/tonylea/homelab-platform/commit/c4d0103efe1bd19da63a59ee5e54a71097471558))
* **terraform:** leave Plex's port forwards and firewall policy to the media category ([643a208](https://github.com/tonylea/homelab-platform/commit/643a208b8055e574152838a4b0a64405ae3bcb04))
* **terraform:** recreate the UniFi port forwards and firewall policies, not import them ([b8687a9](https://github.com/tonylea/homelab-platform/commit/b8687a92f8784f7f0e444b1260a723ec6a0a4f77))

## [1.9.0](https://github.com/tonylea/homelab-platform/compare/v1.8.1...v1.9.0) (2026-12-13)

### Features

* **terraform:** add the aws Terrakube workspace ([fb04a8e](https://github.com/tonylea/homelab-platform/commit/fb04a8e1904fc7ddf0377d45b294a9dcb9f01978))
* **terraform:** manage the AWS buckets, IAM users and budget from terraform/aws ([828b5e5](https://github.com/tonylea/homelab-platform/commit/828b5e52440b6967fb3625940f755ab954353ee9))

## [1.8.1](https://github.com/tonylea/homelab-platform/compare/v1.8.0...v1.8.1) (2026-12-13)

### Bug Fixes

* **terraform:** give workspaces their 1Password token as an environment variable ([126364e](https://github.com/tonylea/homelab-platform/commit/126364e6e686dbec76fb887bdbb236d6556cb4c0))

## [1.8.0](https://github.com/tonylea/homelab-platform/compare/v1.7.0...v1.8.0) (2026-12-13)

### Features

* **gitops:** point repo-poller at the seeded Terrakube organisation ([204ccb6](https://github.com/tonylea/homelab-platform/commit/204ccb6dc46bb603affa463cac7565669388c2cd))
* **gitops:** read the poller's Terrakube organisation from the cluster values ([ba928a0](https://github.com/tonylea/homelab-platform/commit/ba928a09718047f6e3662932dd1bf53e441c47b7))
* **terraform:** import the Terrakube seed into terraform/terrakube ([2fec040](https://github.com/tonylea/homelab-platform/commit/2fec040a6544ca94a0fba5cb85deb29d813d205e))

## [1.7.0](https://github.com/tonylea/homelab-platform/compare/v1.6.0...v1.7.0) (2026-12-13)

### Features

* **terraform:** add a script that seeds Terrakube for its own workspace ([84a68a6](https://github.com/tonylea/homelab-platform/commit/84a68a6e01aae5798f5a0482d0bde07c26951cb1))
* **terraform:** declare Terrakube workspaces with a plan, approve and apply template ([d3100e9](https://github.com/tonylea/homelab-platform/commit/d3100e9b7d0ecba85ad120bff4bbbca4ee3ea0a4))

### Documentation

* explain when and how to run the Terrakube seed script ([9e1a6b5](https://github.com/tonylea/homelab-platform/commit/9e1a6b52551398db11a80e9fba780d2cbf3dcda2))

## [1.6.0](https://github.com/tonylea/homelab-platform/compare/v1.5.0...v1.6.0) (2026-12-13)

### Features

* **gitops:** run repo-poller every minute to start Terrakube plans ([dbce377](https://github.com/tonylea/homelab-platform/commit/dbce3770c60ff066269378f49cad758eee43070c))

## [1.5.0](https://github.com/tonylea/homelab-platform/compare/v1.4.0...v1.5.0) (2026-12-13)

### Features

* **gitops:** skip workspaces whose template can apply without approval ([6fcacc3](https://github.com/tonylea/homelab-platform/commit/6fcacc3cffab571e56911b975c0382e83b4b7069))

## [1.4.0](https://github.com/tonylea/homelab-platform/compare/v1.3.2...v1.4.0) (2026-12-13)

### Features

* **gitops:** add repo-poller to start Terrakube plans on merges ([917d6f2](https://github.com/tonylea/homelab-platform/commit/917d6f2e22d9e43e483df81f419f78a740c59f65))

## [1.3.2](https://github.com/tonylea/homelab-platform/compare/v1.3.1...v1.3.2) (2026-12-13)

### Bug Fixes

* **secrets-management:** read cluster-values field by field so a missing field fails ([c5fc39c](https://github.com/tonylea/homelab-platform/commit/c5fc39cf7b6abc68e0550cc32400eb75aa521736))

## [1.3.1](https://github.com/tonylea/homelab-platform/compare/v1.3.0...v1.3.1) (2026-12-12)

### Bug Fixes

* **secrets-management:** read cluster-values once a day in one request ([9e44276](https://github.com/tonylea/homelab-platform/commit/9e44276576b8c1736cf0b4adceb56d79268e87c4))

## [1.3.0](https://github.com/tonylea/homelab-platform/compare/v1.2.0...v1.3.0) (2026-12-12)

### Features

* **terraform:** back Terrakube's Postgres up to S3 every day ([25b57b9](https://github.com/tonylea/homelab-platform/commit/25b57b9ba9eac41c19bf6ae82767cd6150a6326b))
* **terraform:** keep Terrakube's state in the production bucket ([47786d9](https://github.com/tonylea/homelab-platform/commit/47786d969a4f23dc0068f1149d091f8e304c7d5a))

## [1.2.0](https://github.com/tonylea/homelab-platform/compare/v1.1.3...v1.2.0) (2026-12-12)

### Features

* **databases:** install the Barman Cloud plugin for CloudNativePG backups ([cda62b2](https://github.com/tonylea/homelab-platform/commit/cda62b2025a9351796ef7702e7cff25e2ddd1996))

## [1.1.3](https://github.com/tonylea/homelab-platform/compare/v1.1.2...v1.1.3) (2026-12-12)

### Bug Fixes

* **databases:** read TubeArchivist's Elasticsearch username from 1Password ([6f76367](https://github.com/tonylea/homelab-platform/commit/6f7636781e2d33c9455ad30d21bf1c8534ac7f00))
* **terraform:** read Semaphore's SSH login from 1Password ([ce3adc2](https://github.com/tonylea/homelab-platform/commit/ce3adc2e29a6aac09c0f790b90fe3dfde590047d))
* **terraform:** read Semaphore's SSH login from its own 1Password item ([1641551](https://github.com/tonylea/homelab-platform/commit/1641551c4597c2516c4357dd5b86c6a7907e7a5a))
* **terraform:** read Terrakube's admin login from 1Password ([229dd48](https://github.com/tonylea/homelab-platform/commit/229dd48b69a29e0efc4a87bc0df104307ae9d09b))

## [1.1.2](https://github.com/tonylea/homelab-platform/compare/v1.1.1...v1.1.2) (2026-12-12)

### Bug Fixes

* **terraform:** give the Terrakube API eight minutes to start ([9d7ebdc](https://github.com/tonylea/homelab-platform/commit/9d7ebdcdf8f022dc6eb0842a948170ad7567cb82))

## [1.1.1](https://github.com/tonylea/homelab-platform/compare/v1.1.0...v1.1.1) (2026-12-12)

### Bug Fixes

* **terraform:** stop Terrakube's JVMs logging an exemplar warning per scrape ([d12cfc6](https://github.com/tonylea/homelab-platform/commit/d12cfc65a7363dfde262349fab00b3db7f15622c))

### Performance

* **terraform:** cap the Terrakube API and executor heaps ([91cefcd](https://github.com/tonylea/homelab-platform/commit/91cefcd7382ea7fc10221adfef1d9cd6268531a7))
* **terraform:** give the Terrakube API a 1g provisional heap ceiling ([a71f3eb](https://github.com/tonylea/homelab-platform/commit/a71f3ebc01f8392f2776cebbdc52e74b431915c3))

## [1.1.0](https://github.com/tonylea/homelab-platform/compare/v1.0.0...v1.1.0) (2026-12-12)

### Features

* **observability:** probe the Terrakube UI with blackbox-exporter ([7306486](https://github.com/tonylea/homelab-platform/commit/7306486bc2db87ddad8f05e989ddb7afed7780b0))
* **terraform:** run Terraform on Terrakube in place of the HCP agent ([6637cfc](https://github.com/tonylea/homelab-platform/commit/6637cfcf74406811e0fd03e93f6c2132f7af4ef9))
* **unifi:** declare the DNS records for Terrakube's UI and API ([03a9d6f](https://github.com/tonylea/homelab-platform/commit/03a9d6f47f4cbd7801ba1a4cf000529cdad5a309))

### Reverts

* **terraform:** keep the tfc-agent chart ([5a6e90b](https://github.com/tonylea/homelab-platform/commit/5a6e90b6c738d14e9a307f874aa0c0626c3bb726))

## [1.0.0](https://github.com/tonylea/homelab-platform/compare/v0.1.1...v1.0.0) (2026-12-12)

## [0.1.1](https://github.com/tonylea/homelab-platform/compare/v0.1.0...v0.1.1) (2026-12-12)

### Bug Fixes

* **argo:** let a settings file leave out valueFiles, so the platform ApplicationSets generate ([f41a32c](https://github.com/tonylea/homelab-platform/commit/f41a32c63c61f06f69e225f8b79a1e1d9f5575a56a17ea55e7cab231d993a1cd))

## 0.1.0 (2026-12-12)

### Features

* **ansible:** copy the node playbook with the unprefixed label keys ([451ab54](https://github.com/tonylea/homelab-platform/commit/451ab5482d837a0c312d411ebb084a4d2b68d44fd69a19b04dc5174bad4bdd61))
* **argo:** generate the platform's apps from the charts' settings files ([cb15055](https://github.com/tonylea/homelab-platform/commit/cb15055e39c3ec97e3ecc1cd998a06dd51665f19f6ee5c1837541e36e8ca855d))
* **github:** declare vulnerability alerts on homelab-inventory ([e5ad479](https://github.com/tonylea/homelab-platform/commit/e5ad4798a0aacd2622aa250291d960a5a90e3c47e786537d84d883fca3fe97c5))
* **github:** stop declaring the ansible-mac-mini-m4-16 repository ([eb39d35](https://github.com/tonylea/homelab-platform/commit/eb39d359c15b176dfc7ec853f20cfd23933a928e43c0ff2fc6009c622e071cf8))
* **github:** stop declaring the helm-chart-tfc-agent repository ([11e87a6](https://github.com/tonylea/homelab-platform/commit/11e87a6fd8c6240344e860b22ca1a80a54e74a8d89bc10fa17b56987def47b68))
* **helm:** copy the platform charts, with their cluster values from global ([5c4923c](https://github.com/tonylea/homelab-platform/commit/5c4923c1f11556c6650b4ff2015ab2955c25a166fcdc61f8e7381481f8e28412))
* **terraform:** copy the platform's Terraform, reading domains and addresses from 1Password ([6977d1e](https://github.com/tonylea/homelab-platform/commit/6977d1e826f1c29b9805d9967a8fbb0d9731338a2cdce61f9a047d7ebdbd4b77))
* **terraform:** drop the HCP Terraform cloud blocks from every root module ([a9f2bea](https://github.com/tonylea/homelab-platform/commit/a9f2bea2c3cd1b6bacd167628989bfc0908ea2386ac27735de4341e6509c50a7))

# Changelog

All notable changes to this project will be documented in this file. See [commit-and-tag-version](https://github.com/absolute-version/commit-and-tag-version) for commit guidelines.

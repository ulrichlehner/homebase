# Changelog

## [1.13.1](https://github.com/ulrichlehner/homebase/compare/v1.13.0...v1.13.1) (2026-12-05)


### Bug Fixes

* the app stops cleanly instead of being killed on stop or update ([#116](https://github.com/ulrichlehner/homebase/issues/116)) ([56dbd26](https://github.com/ulrichlehner/homebase/commit/56dbd261dbfc0a69a5500916ec2136d816e90570))

## [1.13.0](https://github.com/ulrichlehner/homebase/compare/v1.12.6...v1.13.0) (2026-12-05)


### Features

* fill days without quarter hours from the portal's daily values ([#111](https://github.com/ulrichlehner/homebase/issues/111)) ([6203b8a](https://github.com/ulrichlehner/homebase/commit/6203b8a2806e3ce199916885db3154076c2a1ce8))

## [1.12.6](https://github.com/ulrichlehner/homebase/compare/v1.12.5...v1.12.6) (2026-12-05)


### Bug Fixes

* build the icon renderer and run CI on Python 3.15 ([#104](https://github.com/ulrichlehner/homebase/issues/104)) ([8dae265](https://github.com/ulrichlehner/homebase/commit/8dae2652eb043bac4653f4e75b68cb5e6b360a86))
* **deps:** Update requests requirement from &lt;3,&gt;=2.31 to &gt;=2.34.2,&lt;3 in /lib ([#109](https://github.com/ulrichlehner/homebase/issues/109)) ([a4b8e64](https://github.com/ulrichlehner/homebase/commit/a4b8e646856457b2b3cbe37b9e43f033ca0fdb9d))
* **deps:** Update websocket-client requirement from &lt;2,&gt;=1.7 to &gt;=1.9.2,&lt;2 in /lib ([#107](https://github.com/ulrichlehner/homebase/issues/107)) ([26a0199](https://github.com/ulrichlehner/homebase/commit/26a0199cb5247720d724c797f79f1482bc0c0dce))

## [1.12.5](https://github.com/ulrichlehner/homebase/compare/v1.12.4...v1.12.5) (2026-12-05)


### Bug Fixes

* **deps:** Update matplotlib requirement from &lt;4,&gt;=3.8 to &gt;=3.11.2,&lt;4 in /databot ([#100](https://github.com/ulrichlehner/homebase/issues/100)) ([45a9f16](https://github.com/ulrichlehner/homebase/commit/45a9f1665a1b5170a977e771c605c2aef72584ca))

## [1.12.4](https://github.com/ulrichlehner/homebase/compare/v1.12.3...v1.12.4) (2026-12-05)


### Bug Fixes

* hours without a consumption value no longer flag a priced month as without energy price ([#91](https://github.com/ulrichlehner/homebase/issues/91)) ([f721cff](https://github.com/ulrichlehner/homebase/commit/f721cff0ac00952d6f491c10d04892a4a6965e3e))

## [1.12.3](https://github.com/ulrichlehner/homebase/compare/v1.12.2...v1.12.3) (2026-12-04)


### Bug Fixes

* the live check flags a meter change within days instead of weeks ([#89](https://github.com/ulrichlehner/homebase/issues/89)) ([d46e479](https://github.com/ulrichlehner/homebase/commit/d46e47902b2159f9f24d4bb3e5f9895ece6127e9))

## [1.12.2](https://github.com/ulrichlehner/homebase/compare/v1.12.1...v1.12.2) (2026-12-04)


### Bug Fixes

* a new or removed live meter takes its old hours out of the statistic ([#86](https://github.com/ulrichlehner/homebase/issues/86)) ([c939671](https://github.com/ulrichlehner/homebase/commit/c93967147bd16df5dac06a4b732af451a4018aab))
* **smartmeter:** telegram_log reads the new meter's record order ([#88](https://github.com/ulrichlehner/homebase/issues/88)) ([521649e](https://github.com/ulrichlehner/homebase/commit/521649e9136eb151d00643ed8aea3724d1dda9cd))

## [1.12.1](https://github.com/ulrichlehner/homebase/compare/v1.12.0...v1.12.1) (2026-10-27)


### Bug Fixes

* the app's page, notifications and log say "app" ("die App") ([#84](https://github.com/ulrichlehner/homebase/issues/84)) ([3fd81bc](https://github.com/ulrichlehner/homebase/commit/3fd81bc87d1e630235e5b23882c2bbca3778af2b))

## [1.12.0](https://github.com/ulrichlehner/homebase/compare/v1.11.0...v1.12.0) (2026-10-21)


### Features

* bar details in a fixed panel, and how fresh the go green prices are ([#80](https://github.com/ulrichlehner/homebase/issues/80)) ([26732ba](https://github.com/ulrichlehner/homebase/commit/26732ba3d150137a2bf1bf5930a7c3d4454e90ed))

## [1.11.0](https://github.com/ulrichlehner/homebase/compare/v1.10.0...v1.11.0) (2026-10-21)


### Features

* the comparison's result at a glance, notes in the cell text ([#78](https://github.com/ulrichlehner/homebase/issues/78)) ([9a43293](https://github.com/ulrichlehner/homebase/commit/9a432931af5cd5e220838844394bec524c4ba9d0))

## [1.10.0](https://github.com/ulrichlehner/homebase/compare/v1.9.0...v1.10.0) (2026-10-21)


### Features

* runs on quarter hours, portal checks every quarter hour around the usual arrival ([#75](https://github.com/ulrichlehner/homebase/issues/75)) ([be9df82](https://github.com/ulrichlehner/homebase/commit/be9df82294c8e65c212102a1c7cbb66235629b9d))
* switch months as a bar chart, and what the add-on exposes ([#74](https://github.com/ulrichlehner/homebase/issues/74)) ([9893563](https://github.com/ulrichlehner/homebase/commit/98935639bad5294e0f5f7d90f0270736f1b3b8e1))

## [1.9.0](https://github.com/ulrichlehner/homebase/compare/v1.8.1...v1.9.0) (2026-10-21)


### Features

* compare the costs with go green's fixed price ([#70](https://github.com/ulrichlehner/homebase/issues/70)) ([ce15b1f](https://github.com/ulrichlehner/homebase/commit/ce15b1fd9866ba7ed1afee9e59b7cdc5215b2b08))
* electricity price sensors with their history ([#69](https://github.com/ulrichlehner/homebase/issues/69)) ([18b8b41](https://github.com/ulrichlehner/homebase/commit/18b8b418ceea4b5d36933bfcf311e146df997e7c))
* the add-on page in three tabs with a setup checklist ([#71](https://github.com/ulrichlehner/homebase/issues/71)) ([49d1f57](https://github.com/ulrichlehner/homebase/commit/49d1f577d93ba3932492d07f10befc6e127c8923))

## [1.8.1](https://github.com/ulrichlehner/homebase/compare/v1.8.0...v1.8.1) (2026-10-19)


### Bug Fixes

* **smartmeter:** energy fields are null instead of missing during non-spec phases ([#67](https://github.com/ulrichlehner/homebase/issues/67)) ([8242f72](https://github.com/ulrichlehner/homebase/commit/8242f728fa0379c3b32d55ee38fd2b23e3fa6f47))

## [1.8.0](https://github.com/ulrichlehner/homebase/compare/v1.7.1...v1.8.0) (2026-10-19)


### Features

* the AppArmor profile is enforced ([#64](https://github.com/ulrichlehner/homebase/issues/64)) ([51aa2a0](https://github.com/ulrichlehner/homebase/commit/51aa2a0d53d1df38b4c3e97b968a06280f5efb38))

## [1.7.1](https://github.com/ulrichlehner/homebase/compare/v1.7.0...v1.7.1) (2026-10-19)


### Bug Fixes

* Python writes no bytecode files at runtime ([#61](https://github.com/ulrichlehner/homebase/issues/61)) ([8059e5e](https://github.com/ulrichlehner/homebase/commit/8059e5eab52cdd15fb791aa74743d2302990d4e0))

## [1.7.0](https://github.com/ulrichlehner/homebase/compare/v1.6.2...v1.7.0) (2026-10-16)


### Features

* grid charges from the RIS, summer low rate, supplier fees with periods ([#56](https://github.com/ulrichlehner/homebase/issues/56)) ([d4f6981](https://github.com/ulrichlehner/homebase/commit/d4f6981e07239a52fb67d94d04feb0abb9097827))

## [1.6.2](https://github.com/ulrichlehner/homebase/compare/v1.6.1...v1.6.2) (2026-10-16)


### Bug Fixes

* price list upload in one step, feedback where the action was ([#54](https://github.com/ulrichlehner/homebase/issues/54)) ([df1106d](https://github.com/ulrichlehner/homebase/commit/df1106d8eb2da6de39073f66b3f5f8d6ae90bfa6))

## [1.6.1](https://github.com/ulrichlehner/homebase/compare/v1.6.0...v1.6.1) (2026-10-16)


### Bug Fixes

* the Costs card guides through the setup and reports in place ([#52](https://github.com/ulrichlehner/homebase/issues/52)) ([b554c79](https://github.com/ulrichlehner/homebase/commit/b554c79e3239dc183e82f82ef798a5015c832e6e))

## [1.6.0](https://github.com/ulrichlehner/homebase/compare/v1.5.0...v1.6.0) (2026-10-16)


### Features

* electricity costs for the Energy dashboard ([#50](https://github.com/ulrichlehner/homebase/issues/50)) ([dbad445](https://github.com/ulrichlehner/homebase/commit/dbad445efac585e3025d5a816f22d4b676b00de1))

## [1.5.0](https://github.com/ulrichlehner/homebase/compare/v1.4.0...v1.5.0) (2026-10-15)


### Features

* reception gaps of the live meter are split by its power readings ([#44](https://github.com/ulrichlehner/homebase/issues/44)) ([6338e8f](https://github.com/ulrichlehner/homebase/commit/6338e8f7ffd18f6587cd99f3fb3162825181c3de))
* the portal replaces live hours estimated across a reception gap ([#43](https://github.com/ulrichlehner/homebase/issues/43)) ([901099a](https://github.com/ulrichlehner/homebase/commit/901099a22a48062bbbb0b5ff2e97419a311eb19f))

## [1.4.0](https://github.com/ulrichlehner/homebase/compare/v1.3.1...v1.4.0) (2026-10-15)


### Features

* the add-on page lists gaps in the statistic ([#39](https://github.com/ulrichlehner/homebase/issues/39)) ([d91f2fe](https://github.com/ulrichlehner/homebase/commit/d91f2fe007333e92ae17931ff388af5b77acfc49))


### Bug Fixes

* add-on description ends with a period ([#42](https://github.com/ulrichlehner/homebase/issues/42)) ([83f96b2](https://github.com/ulrichlehner/homebase/commit/83f96b2899755e901c7cc9421f168bfee279b9d5))
* an upload during a run no longer crashes the add-on ([#41](https://github.com/ulrichlehner/homebase/issues/41)) ([e7eaba2](https://github.com/ulrichlehner/homebase/commit/e7eaba20b05e19d1cc3435503914ed3a47b6a6e8))

## [1.3.1](https://github.com/ulrichlehner/homebase/compare/v1.3.0...v1.3.1) (2026-10-15)


### Bug Fixes

* buttons on the add-on page return to the page instead of "Not Found" ([#37](https://github.com/ulrichlehner/homebase/issues/37)) ([3dedc71](https://github.com/ulrichlehner/homebase/commit/3dedc71397e1ea333964c0e0e41dd0fce1660a9f))
* password steps explain saving secrets.yaml and the one-minute delay ([#36](https://github.com/ulrichlehner/homebase/issues/36)) ([c55efd7](https://github.com/ulrichlehner/homebase/commit/c55efd7a0c6aece70af08e167621b75c87d93dfc))

## [1.3.0](https://github.com/ulrichlehner/homebase/compare/v1.2.0...v1.3.0) (2026-10-15)


### Features

* fetch the portal when a new day can be there, no interval option ([#35](https://github.com/ulrichlehner/homebase/issues/35)) ([a556cae](https://github.com/ulrichlehner/homebase/commit/a556cae20b448a8c8baf24e851838686e0cee3d7))
* live meter only on the add-on page, fetch button, clearer page ([#34](https://github.com/ulrichlehner/homebase/issues/34)) ([39e6418](https://github.com/ulrichlehner/homebase/commit/39e6418eb14f40cfbafada161b2f96085ad58492))
* warn while the portal password is not a !secret ([#32](https://github.com/ulrichlehner/homebase/issues/32)) ([d73cfe1](https://github.com/ulrichlehner/homebase/commit/d73cfe1d747b245477e41c4139c5e7184db106d0))


### Bug Fixes

* option names and help texts show again ([#31](https://github.com/ulrichlehner/homebase/issues/31)) ([7dd7793](https://github.com/ulrichlehner/homebase/commit/7dd7793fdcb1e4a8df2890a61c0bc0674de26dc3))

## [1.2.0](https://github.com/ulrichlehner/homebase/compare/v1.1.0...v1.2.0) (2026-10-15)


### Features

* AppArmor profile in complain mode ([#29](https://github.com/ulrichlehner/homebase/issues/29)) ([a405e6b](https://github.com/ulrichlehner/homebase/commit/a405e6b32e2a46e833ad23b0b099037dfefaaacd))

## [1.1.0](https://github.com/ulrichlehner/homebase/compare/v1.0.0...v1.1.0) (2026-10-15)


### Features

* pick the live meter on the add-on page ([#27](https://github.com/ulrichlehner/homebase/issues/27)) ([2212448](https://github.com/ulrichlehner/homebase/commit/2212448c38f9887e6a51565c6bad2a74674398d9))

## [1.0.0](https://github.com/ulrichlehner/homebase/compare/v0.2.2...v1.0.0) (2026-10-15)


### Features

* radio readings as primary source, MQTT status, Energy dashboard card, 1.0.0 (steps 6 to 8) ([#23](https://github.com/ulrichlehner/homebase/issues/23)) ([787f5bc](https://github.com/ulrichlehner/homebase/commit/787f5bc917994fb91ba49dcd597c114264cf7057))

## [0.2.2](https://github.com/ulrichlehner/homebase/compare/v0.2.1...v0.2.2) (2026-10-14)


### Bug Fixes

* add-on page scrolls in the Home Assistant app on iOS ([3c38ca4](https://github.com/ulrichlehner/homebase/commit/3c38ca43c1aedb7d9bdfa48f02d82e408b34054e))

## [0.2.1](https://github.com/ulrichlehner/homebase/compare/v0.2.0...v0.2.1) (2026-10-14)


### Bug Fixes

* add-on name "LINZ NETZ Energy", note that it is not affiliated with LINZ NETZ ([5ea195b](https://github.com/ulrichlehner/homebase/commit/5ea195bbfe61eb9a7a3e6baa3dd24de16222314e))
* add-on page fits phone screens ([dc6655f](https://github.com/ulrichlehner/homebase/commit/dc6655fd4865fec6d5d9edb9b804d587b86744f2))
* site is a free-text name, statistic names in the language of HA ([d5ba135](https://github.com/ulrichlehner/homebase/commit/d5ba135d39c11e485a48a26c58c6dac53f7a9e70))

## [0.2.0](https://github.com/ulrichlehner/homebase/compare/v0.1.1...v0.2.0) (2026-10-14)


### Features

* add-on texts in the language of Home Assistant, clearer upload ([fa7b6a2](https://github.com/ulrichlehner/homebase/commit/fa7b6a21bb8f4d56cb18fc5eb9ffdb265903e49f))

## [0.1.1](https://github.com/ulrichlehner/homebase/compare/v0.1.0...v0.1.1) (2026-10-14)


### Bug Fixes

* guide through the add-on setup instead of failing the start ([7785cf0](https://github.com/ulrichlehner/homebase/commit/7785cf058b454b944c2b08cf63fcd651c3ff4667))

## 0.1.0 (2026-10-14)


### Features

* add-on page in Home Assistant with status and history upload ([4d29c8d](https://github.com/ulrichlehner/homebase/commit/4d29c8dd40ecd19955ea112dc1070cbc6e86d96b))
* announce and report the first portal download with a notification ([013f5a6](https://github.com/ulrichlehner/homebase/commit/013f5a679ff6c53d61aa69d50eb3fb139086df57))
* cleaner add-on icon, bars and bolt side by side ([aeac5cf](https://github.com/ulrichlehner/homebase/commit/aeac5cfcf80d545162419a39ceab53276f1dc960))
* final names before the first install ([5c0b67a](https://github.com/ulrichlehner/homebase/commit/5c0b67a9e4b221a5fad7457a0b82fe0c359526fe))
* fuse portal, RF and reconstructed readings into one hourly series ([197fe0f](https://github.com/ulrichlehner/homebase/commit/197fe0f02096870f1434264474047b6ff6b1020c))
* Home Assistant add-on with the portal statistic ([c024718](https://github.com/ulrichlehner/homebase/commit/c024718102af4eaf67c9e9aecaa09f94243c0d51))
* Home Assistant websocket client and statistics import spike ([2e2245c](https://github.com/ulrichlehner/homebase/commit/2e2245cf98b9778b55ba0f7cfb8afebc2a6a2b41))
* icon, logo, changelog and store metadata for the add-on ([711ba69](https://github.com/ulrichlehner/homebase/commit/711ba696677840a36f6a28fb7f28afd90489af06))
* import older history into the add-on, fused statistic ([97ba026](https://github.com/ulrichlehner/homebase/commit/97ba026af3efbc8c0b0045b49f3d566d00e9285e))
* rename the add-on option to fetch_interval_hours, German translation ([9b96e05](https://github.com/ulrichlehner/homebase/commit/9b96e05be6ce1467ecf66bbe7cc1b771a326c059))
* RF readings are the primary source, the portal verifies and fills gaps ([8a9b9c3](https://github.com/ulrichlehner/homebase/commit/8a9b9c3e8289d1fcd3e2ac17d97c91fe879c2132))
* split the reconstructed 6h blocks into quarter hours ([ec4f78f](https://github.com/ulrichlehner/homebase/commit/ec4f78fb4fb8fc3a21517c259fc3514e6d8cbf39))


### Bug Fixes

* interpolate RF across silences of up to 60 minutes ([c3839cc](https://github.com/ulrichlehner/homebase/commit/c3839ccf495341b2c89ee1effc6fd5a3ae1faace))
* the first-download notification points to the add-on page for older history ([e2a43fa](https://github.com/ulrichlehner/homebase/commit/e2a43fa59e22c39f5d9a4df7ff64c91b941570c7))
* valid YAML in the add-on image workflow ([995e14b](https://github.com/ulrichlehner/homebase/commit/995e14b2b165711c02dff0250c7fcde5f72f1958))
* wait for the asynchronous statistics import before reading back ([c45c50e](https://github.com/ulrichlehner/homebase/commit/c45c50e34423b6f7538ffb7cb0cba14286e960fb))

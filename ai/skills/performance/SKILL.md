---
name: performance
description: Investigate application performance, verify bottlenecks and measure improvements when the user requests performance analysis or optimisation.
---

Default to investigation. Change code only within explicit fix scope. Respect server approvals and isolation rules. Avoid production load, live data and destructive workloads.

Define the affected user operation, success metric and a representative workload. Record the baseline revision, environment, input, build mode and measurement method. Repeat under comparable conditions. Separate cold and warm runs where relevant. Report variability and limits. If measurement is unsafe or unavailable, identify hypotheses and the missing evidence.

Rank plausible causes by user impact, frequency and evidence. Investigate independent causes in parallel when useful. Reproduce each finding and isolate the cause before recommending substantial work. Give reproduction steps, supporting measurements, confidence, likely benefit, effort and risk.

For authorised fixes, isolate conflicting edits. Repeat the baseline procedure after each change. Verify correct output and check for costs shifted to other operations or resources. Report before and after with units. Distinguish estimates from measured gains. Do not claim improvements within measurement noise. Follow [pr](../pr/SKILL.md) only for requested PR actions.

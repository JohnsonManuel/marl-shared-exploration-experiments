# Experiment data

Logs and configurations for the experiments that did not run through Slurm.
Experiments 2 and 3 ran on the university cluster and their configurations are
in `../configs/` and `../slurm/`; their logs are archived offline because of
their size.

The numbering matches the thesis.

| | Experiment | Algorithm | Configurations | Seeds | Runs | Where |
|---|---|---|---|---|---|---|
| `exp1_qmix_local/` | 1 | QMIX | baseline, all features, chosen features | 1 | 9 | local workstation |
| `exp4_iql_local/` | 4 | IQL | baseline, chosen features | 1 | 6 | local workstation |
| `exp5_redundancy_cloud/` | 5 | QMIX | two instrumented baselines | 1 | 6 | Hetzner CCX43 |

## What each one was for

**Experiment 1** was the exploratory campaign that justified the cost of the
main one. Chosen features came out ahead of the baseline on all three
scenarios. At five seeds, in Experiment 2, that advantage did not survive, so
these numbers are motivation rather than evidence.

**Experiment 4** applied the mechanism to independent Q-learning, which has no
centralised component, to check whether findings under QMIX depend on value
factorisation. One seed.

**Experiment 5** supplies the baseline that the redundancy measure lacked.
These runs enable the mechanism so that counts are recorded, and set its
strength to zero so the policy is exactly the baseline's. Run on a rented
Hetzner CCX43; see `../cloud/` for the setup and launch scripts, and
`compare_redundancy.py` here for the analysis.

## Reading a log

Every run writes `test_battle_won_mean` and, where the mechanism is enabled,
`sm_redundancy_ratio` at each evaluation point, preceded by the `t_env` line
giving the step count. The analysis scripts parse exactly those.

## Where the logs are

The run logs, curves and summaries that used to sit in this directory now live
in their own archive, so that this repository stays small enough to clone just
to read the run scripts:

  https://github.com/JohnsonManuel/marl-thesis-logs

That archive holds every campaign — 45-run published set, the MAPPO arrays, the
IQL campaigns, the cloud redundancy runs and the experiment tracker's records
for all 114 cluster runs. The launch scripts and configurations stay here.

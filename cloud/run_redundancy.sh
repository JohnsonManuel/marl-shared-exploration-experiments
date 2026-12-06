#!/usr/bin/env bash
# =============================================================================
# Instrumented baselines for the redundancy measure, on a rented VM.
#
# WHY THIS EXISTS
# The task description's central mechanism claim is that shared exploration
# reduces redundant state-action sampling. Jobs 378/379 could not test it: the
# redundancy ratio is only defined for an arm that maintains count tables, and
# the published baseline maintains none, so the measure was reported for the
# mechanism arms with nothing to compare against.
#
# HOW IT WORKS
# sm_active_selection=True makes the controller record every (obs, action) pair
# into the tables. sm_select_beta=0 makes the bonus it computes exactly zero,
# because the bonus is multiplied by beta before being added to the acting
# values. The resulting policy is the baseline's; the counts are the
# mechanism's. Verified in src/components/action_selectors.py, where the bonus
# enters as "masked_q_values + novelty_bonus".
#
# WHY TWO PROJECTIONS PER SCENARIO
# The ratio depends on the size of the hash space, so it is only comparable
# between arms hashing the same features. 'all' pairs with the all-features arm
# of job 378/379; the slice pairs with the chosen-features arm.
#
# WHY IT CAN BE STOPPED EARLY
# Redundancy is logged at every evaluation point, and the mechanism curves from
# jobs 378/379 are logged the same way across five seeds. The comparison is made
# at the latest step both sides reached, so whatever this run completes is
# usable. Stop it whenever you need to.
#
# ONE SEED IS ENOUGH HERE, and that is a judgement about this measure rather
# than a shortcut. The mechanism's redundancy varies little between seeds: the
# five-seed standard deviations in jobs 378/379 run from 0.005 to 0.034. A
# single baseline value falling outside that band is therefore decisive, and one
# falling inside it would not be rescued by more seeds.
#
#   bash cloud/run_redundancy.sh                  # 6 runs, seed 1
#   SEEDS="1 2" bash cloud/run_redundancy.sh      # 12 runs, if time allows
# =============================================================================
set -u
PROJECT="${PROJECT:-/root/marl-cluster}"
EPYMARL="${PROJECT}/epymarl"
VENV="${PROJECT}/.venv-cloud"
LOGS="${PROJECT}/logs/redundancy"
export SC2PATH="${PROJECT}/StarCraftII"
export OMP_NUM_THREADS=1 MKL_NUM_THREADS=1
SEEDS="${SEEDS:-1}"
mkdir -p "$LOGS"
cd "$EPYMARL" || { echo "no epymarl at $EPYMARL" >&2; exit 1; }

launch() {   # map  slice  steps  test_interval  seed
  local map=$1 slice=$2 steps=$3 ti=$4 seed=$5
  local tag="${map}_baseinstr_${slice//:/-}_s${seed}"
  nohup "${VENV}/bin/python" src/main.py --config=qmix --env-config=sc2 with \
      "env_args.map_name=${map}" "t_max=${steps}" \
      test_nepisode=32 "test_interval=${ti}" \
      use_cuda=False use_rnn=True standardise_rewards=False \
      "seed=${seed}" \
      sm_active_selection=True sm_count_mode=per_agent sm_combine=minimum \
      "sm_obs_slice=${slice}" sm_select_beta=0 sm_hash_dim=16 \
      "sm_beta_anneal_time=${steps}" sm_bonus_scaling=relative \
      > "${LOGS}/${tag}.log" 2>&1 &
  echo "[launch] ${tag}  steps=${steps}"
}

echo "[redundancy] $(date -u)  cores=$(nproc --all)  seeds=${SEEDS}"
for s in ${SEEDS}; do
  launch 3m       all  4050000  20000 "$s"
  launch 3m       4:19 4050000  20000 "$s"
  launch 5m_vs_6m all  10050000 50000 "$s"
  launch 5m_vs_6m 4:34 10050000 50000 "$s"
  launch 3s_vs_5z all  10050000 50000 "$s"
  launch 3s_vs_5z 4:34 10050000 50000 "$s"
done
sleep 20
echo "[redundancy] running: $(pgrep -cf 'main[.]py --config=qmix')"
echo "Monitor:  bash cloud/collect_redundancy.sh"

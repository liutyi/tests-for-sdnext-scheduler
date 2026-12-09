#!/usr/bin/env bash
set -euo pipefail

MODEL="${MODEL:-}"
if [[ -z "$MODEL" ]]; then
  echo "❌ MODEL is not set. Export it before running:" >&2
  echo '   export MODEL="Qwen 4 35B (qwen4:35b-a3b-q4_K_M)"' >&2
  exit 1
fi

# ---- HELPERS ---------------------------------------------------------------
urlencode() {
  local string="$1" encoded="" i char
  for (( i=0; i<${#string}; i++ )); do
    char="${string:i:1}"
    case "$char" in
      [a-zA-Z0-9._~-]) encoded+="$char" ;;
      *) printf -v encoded '%s%%%02X' "$encoded" "'$char" ;;
    esac
  done
  printf '%s' "$encoded"
}

# queue_job INDEX PROMPT GENERATOR_MODEL TITLE
queue_job() {
  local index="$1"
  local prompt="$2"
  local gen_model="$3"
  local title="$4"
  local task_name
  task_name="$(printf '%02d' "$index") ${prompt:0:16}"

  printf "[QUEUE %02d] %s…\n" "$index" "${prompt:0:120}"

  local neg_prompt=""
  if (( $(echo "$GUIDANCESCALE <= 1" | bc -l) )); then
    neg_prompt=""
  fi

  local json
  json=$(jq -n \
    --arg  prompt   "$prompt"   \
    --arg  neg      "$neg_prompt" \
    --arg  sampler  "$SAMPLER"  \
    --arg  model    "$MODEL"    \
    --argjson steps  $STEPS     \
    --argjson cfg    $CFG       \
    --argjson ag     $AG        \
    --arg gnm        "$GUIDANCENAME" \
    --argjson gsc    $GUIDANCESCALE \
    --argjson w      $WIDTH     \
    --argjson h      $HEIGHT    \
    --argjson seed   $SEED      \
    '{
      sd_model_checkpoint: $model,
      checkpoint:           $model,
      prompt:               $prompt,
      negative_prompt:      $neg,
      steps:                $steps,
      cfg_scale:            $cfg,
      cfg_true:             $ag,
      guidance_name:        $gnm,
      guidance_scale:       $gsc,
      width:                $w,
      height:               $h,
      sampler_name:         $sampler,
      seed:                 $seed,
      batch_size:           1,
      n_iter:               1,
      save_images:          true
    }')

  curl -s -X POST "$SCHED?name=$(urlencode "$task_name")" \
    -H "Content-Type: application/json" \
    -d "$json" > /dev/null
}

# ---- PROMPTS ---------------------------------------------------------------

# --- Qwen 4 35B (using the list from feet.txt) ---

queue_job 1 \
  "Paris — Sidewalk café, golden morning – A woman in a navy pleated skirt, one foot slipped out of a cream ballet flat, bare toes with pale pink polish nudging a folded paper note across cobblestones toward the camera." \
  "Qwen 4 35B (qwen4:35b-a3b-q4_K_M)" "Waking Alone"

queue_job 2 \
  "Kyoto — Engawa veranda, autumn – A woman in a sage green linen wrap skirt, one foot bare with vermilion polish nudging a fallen cherry blossom petal across raked gravel toward the camera." \
  "Qwen 4 35B (qwen4:35b-a3b-q4_K_M)" "Empty Streets"

queue_job 3 \
  "Lisbon — Tram 28 stop, azulejo wall – A woman in a white linen dress, one foot bare with burnt orange polish flicking a tiny painted ceramic tile across terracotta tiles toward the camera." \
  "Qwen 4 35B (qwen4:35b-a3b-q4_K_M)" "The Last Grocery"

queue_job 4 \
  "Venice — Canal fondamenta, morning mist – A woman in a burgundy silk skirt, one foot bare with dusty rose polish nudging a golden gondola‑key‑shaped brass token across wet stones toward the camera." \
  "Qwen 4 35B (qwen4:35b-a3b-q4_K_M)" "Rooftop Rest"

queue_job 5 \
  "Copenhagen — Nyhavn harbor, summer evening – A woman in a denim mini skirt, one foot bare with sky‑blue polish nudging a striped paper sugar packet across painted deck boards toward the camera." \
  "Qwen 4 35B (qwen4:35b-a3b-q4_K_M)" "Quiet Companionship"

queue_job 6 \
  "Tokyo — Neon rain, izakaya alley – A woman in a black slip dress, one foot bare with cherry‑red polish wiggling playfully at the camera, abandoned high heel rolling away into neon reflections." \
  "Qwen 4 35B (qwen4:35b-a3b-q4_K_M)" "The Quiet Dawn"

queue_job 7 \
  "Gold Coast — Bonfire at dusk – A woman in a fringed crochet cover‑up, bare foot with metallic gold polish catching firelight, curling toes around a glass bottle of cola." \
  "Qwen 4 35B (qwen4:35b-a3b-q4_K_M)" "The Quiet Dawn"

queue_job 8 \
  "Miami — Rooftop pool, turquoise hour – A woman in a butter‑yellow bikini, bare foot with pearl‑white polish nudging a floating strawberry daiquiri toward the camera." \
  "Qwen 4 35B (qwen4:35b-a3b-q4_K_M)" "The Quiet Dawn"

queue_job 9 \
  "Swiss Alps — Cabin window seat, snowfall – A woman in a cream knit sweater, bare foot with berry polish wiggling toward the camera, lost sock nearby." \
  "Qwen 4 35B (qwen4:35b-a3b-q4_K_M)" "The Quiet Dawn"

queue_job 10 \
  "London — Bookshop on a rainy afternoon – A woman in a wingback chair, bare foot slipped out of a chunky boot, milky‑nude polish pressing a dropped leather‑bound poetry book toward the camera." \
  "Qwen 4 35B (qwen4:35b-a3b-q4_K_M)" "The Quiet Dawn"

queue_job 11 \
  "Provence — Lavender field cottage steps – A woman in a dusty rose cotton midi dress, bare foot with lavender polish curling softly around a dried lavender sprig toward the camera." \
  "Qwen 4 35B (qwen4:35b-a3b-q4_K_M)" "Waking Alone"

queue_job 12 \
  "Seoul — Hanok village courtyard, dawn – A woman in a peach hanbok, bare foot with sheer peach polish gently brushing a folded paper crane toward the camera." \
  "Qwen 4 35B (qwen4:35b-a3b-q4_K_M)" "Empty Streets"

queue_job 13 \
  "Amalfi Coast — Lemon grove breakfast – A woman in a sage green linen midi dress, bare foot with dusty rose polish nudging a small yellow lemon slice toward the camera." \
  "Qwen 4 35B (qwen4:35b-a3b-q4_K_M)" "The Last Grocery"

queue_job 14 \
  "Brooklyn — Fire escape morning, brownstone – A woman in an oversized button‑up shirt, bare foot with oat‑milk polish batting a dropped paperback novel toward the camera." \
  "Qwen 4 35B (qwen4:35b-a3b-q4_K_M)" "Rooftop Rest"

queue_job 15 \
  "Cape Town — Beach shack porch, Indian Ocean – A woman in a terracotta wrap skirt, bare foot with caramel polish gently resting against a smooth river stone toward the camera." \
  "Qwen 4 35B (qwen4:35b-a3b-q4_K_M)" "Quiet Companionship"

queue_job 16 \
  "Havana — Classic car hood, Malecón at sunset – A woman in a crimson wrap skirt, bare foot with bold scarlet polish tapping a small silver coin toward the camera." \
  "Qwen 4 35B (qwen4:35b-a3b-q4_K_M)" "Waking Alone"

queue_job 17 \
  "Milan — Design hotel lobby, marble floor – A woman in a charcoal tailored pencil skirt, bare foot with deep crimson lacquer polishing a small gold paperclip toward the camera." \
  "Qwen 4 35B (qwen4:35b-a3b-q4_K_M)" "Empty Streets"

queue_job 18 \
  "Rio — Copacabana boardwalk, wave's edge – A woman in a cobalt blue high‑waisted skirt, bare foot with electric turquoise polish pressing a small black beach stone toward the camera." \
  "Qwen 4 35B (qwen4:35b-a3b-q4_K_M)" "The Last Grocery"

queue_job 19 \
  "New Orleans — Balcony, French Quarter at night – A woman in a burgundy satin midi skirt, bare foot with dramatic plum polish flicking a silver music‑note charm toward the camera." \
  "Qwen 4 35B (qwen4:35b-a3b-q4_K_M)" "Rooftop Rest"

queue_job 20 \
  "Mumbai — Marine Drive promenade, monsoon dusk – A woman in an emerald green silk sari skirt, bare foot with deep maroon henna‑kissed polish sliding a brass coin toward the camera." \
  "Qwen 4 35B (qwen4:35b-a3b-q4_K_M)" "Quiet Companionship"

echo "✅ All 20 jobs queued in scheduler (model name replaced with Qwen 4 35B)"

# ---- LoRA: Pruna p-qwen-image-2.1 8-step ----
# Added around every prompt
PROMPT_PREFIX="emowaterdaal. "
PROMPT_SUFFIX=" <lora:Emotional Watercolor - Moss_000002250-bf16:1.0><lora:moss_sft_4step_rank_64_lora_chk00060000_comfyui:1.0>"

# ---- optional overrides of model parameters (uncomment / adjust as needed) ----
STEPS=4
CFG=1
AG=1
SAMPLER="Default"
GUIDANCENAME="Auto"
GUIDANCESCALE=1
WIDTH=1024
HEIGHT=1536

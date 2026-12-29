import whisperx
from transformers import pipeline
whisperx.load_align_model("en","cpu")
pipeline("depth-estimation",model="depth-anything/Depth-Anything-V2-Small-hf",device="cpu")
print("modelos pequenos prontos")

#!/usr/bin/env python3
import json, time, urllib.request, sys, os, shutil
# usage: s2v.py <keyframe.jpg> <audio.wav> <out.mp4> <seconds> <prompt>
kf, audio, out, secs, prompt = sys.argv[1], sys.argv[2], sys.argv[3], float(sys.argv[4]), sys.argv[5]
inp="/workspace/runpod-slim/ComfyUI/input"; os.makedirs(inp,exist_ok=True)
shutil.copy(kf, inp+"/kf.jpg"); shutil.copy(audio, inp+"/au.wav")
frames=int(secs*16); frames=frames-(frames-1)%4  # 4n+1
wf={
 "1":{"class_type":"UNETLoader","inputs":{"unet_name":"wan2.2_s2v_14B_fp8_scaled.safetensors","weight_dtype":"default"}},
 "2":{"class_type":"CLIPLoader","inputs":{"clip_name":"umt5_xxl_fp8_e4m3fn_scaled.safetensors","type":"wan"}},
 "3":{"class_type":"VAELoader","inputs":{"vae_name":"wan_2.1_vae.safetensors"}},
 "4":{"class_type":"CLIPTextEncode","inputs":{"clip":["2",0],"text":prompt}},
 "5":{"class_type":"CLIPTextEncode","inputs":{"clip":["2",0],"text":"blurry, distorted face, deformed hands, morphing product label, unreadable text, extra fingers, low quality"}},
 "6":{"class_type":"LoadImage","inputs":{"image":"kf.jpg"}},
 "7":{"class_type":"LoadAudio","inputs":{"audio":"au.wav"}},
 "8":{"class_type":"AudioEncoderLoader","inputs":{"audio_encoder_name":"wav2vec2_large_english_fp16.safetensors"}},
 "9":{"class_type":"AudioEncoderEncode","inputs":{"audio_encoder":["8",0],"audio":["7",0]}},
 "10":{"class_type":"WanSoundImageToVideo","inputs":{"positive":["4",0],"negative":["5",0],"vae":["3",0],"width":720,"height":1280,"length":frames,"batch_size":1,"audio_encoder_output":["9",0],"ref_image":["6",0]}},
 "11":{"class_type":"ModelSamplingSD3","inputs":{"model":["1",0],"shift":8.0}},
 "12":{"class_type":"KSampler","inputs":{"model":["11",0],"positive":["10",0],"negative":["10",1],"latent_image":["10",2],"seed":42,"steps":20,"cfg":5.0,"sampler_name":"uni_pc","scheduler":"simple","denoise":1.0}},
 "13":{"class_type":"VAEDecode","inputs":{"samples":["12",0],"vae":["3",0]}},
 "14":{"class_type":"CreateVideo","inputs":{"images":["13",0],"fps":16.0,"audio":["7",0]}},
 "15":{"class_type":"SaveVideo","inputs":{"video":["14",0],"filename_prefix":"ugc","format":"mp4","codec":"h264"}},
}
req=urllib.request.Request("http://127.0.0.1:8188/prompt",data=json.dumps({"prompt":wf}).encode(),headers={"Content-Type":"application/json","Authorization":"Bearer "+os.environ.get("COMFYUI_PASSWORD","")})
t0=time.time()
pid=json.load(urllib.request.urlopen(req))["prompt_id"]; print("queued",pid,"frames",frames,flush=True)
while True:
    time.sleep(10)
    h=json.load(urllib.request.urlopen(urllib.request.Request(f"http://127.0.0.1:8188/history/{pid}",headers={"Authorization":"Bearer "+os.environ.get("COMFYUI_PASSWORD","")})))
    if pid in h:
        st=h[pid].get("status",{})
        if st.get("completed") or st.get("status_str")=="error":
            print("status",st, "elapsed",round(time.time()-t0,1),flush=True)
            outs=h[pid].get("outputs",{})
            print(json.dumps(outs)[:2000],flush=True)
            break
    print("waiting",round(time.time()-t0),flush=True)

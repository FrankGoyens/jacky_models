# Models used in the "Read to kids with Jacky" mobile app

```
                                      .:=+++++=-.           
                                    .-++++==--===-.         
                                   :=+=--:::::::-==:        
                                  -+==--==-::----:-=.       
                                 ====+%@@@&%+::-::::---:    
                                -===#@&==+@@@%=:::-:::--=. 
                               :===#@&-+%+*&&&=:------::-=. 
                               ===+&&**%%@*%@+:---------:-- 
                              :===*@&*+=-#%#%::----------:=.
                             .====%@@===:=%#+::----------:--
                             :===+%&@=.  =%#-:::---------:--
                            .====*%&@+:.:+&*:::::::------:--
                            -====+%&@%--=##+.:::::::::---:--
                           :=====+#%&@%**+**.::::::::::--:-.
                          -==--==+#%%&@@&&@*:-.::...::::-:- 
                         .--::===+*%%%&&@@@*:-...-:  .:::-: 
                             -====**%%%%%%&*.=...:=   .::-  
                            -==-==***%%%%%%#.---:=+.   :-.  
                          :-=---==+***#%%%%%-.=%###-   :.   
                         :------==+*****#%%%#::=#&&*.  .    
                             .=-==+*********#+.:-+#*+.      
                             .=-===************:.::::.      
                             .=-===***********#*            
                             :=-==+************#*.           
                             ---==+************#-           
                            .=--==+************#*           
                            :-----=*************#=          
                            --======++***********#-         
                           .========+++**********#*+*-      
                           ==========+*+**********#+*#+     
                          :===========*+*********##+==*-    
                          -===========+*+********##+===+    
                          ============+*+********#++===+    
                         .=============*=**++**+*#**===+.   
                         :=============*++*++**+*#+#+==+    
                         :=============*+++********#+===    
                         --============++****++**+*#+=+-    
                        .--============+***********#+=+:     
                        :--============+***********#+=+.    
                        :--============+***********#===     
                        .---===========+************=+:     
                        .----=-========***********#*=+      
                        :----=--======+***********#+=-      
                        ::---====-====************#=+.      
                       .-:---=--=-=-==***********#+=-       
                       :-:------==-==+***********#==        
                       -::------=--==***********#*=:        
                       -::-:-=------+***********#=:         
                      .::-:-------:=***********#+.          
                      .:-::---:----*************            
                      .:-:-:-::---*************=             
                       ::--::----+****+********-             
                       ::-::--:-+*****+******+*.             
                       ::::----*******+*****+#=              
                       :::----+*******=+**++*#.              
                       :::---=+******+=====***               
                       ::----=+******=++==++#+               
                       ::----=+*****+++::+==+:               
                       .::-=--+****+=-.  -++=                
                      :::-=-===****-.     *##-                
                    .-+--=-=+==***+       -##*                
                   :====--=+==-**#:   :-::.*##=---+=++.      
                 .===----====--=+=  .**#*#*###**#####+**+-    
               .-==----==-----.:*= .+#*#*###**#####+**+-    
             :-==----==--==--. -#+ *#=**+=:...:-=+*#*#%       
          .-===---====--==-=:  -**                .---*-      
     ..:-===----====--==--=:   =+*.                         
  .:-===---======---===--=:  =*+==**.                       
:=++==========----===--==:  =#*#=+*#+                       
 :---====-------===--===.   +*%**=%#+                       
   ---------=====---==:     :*@*-=&%-                       
   :-=========---===-.       :%.  *-                        
      ..::::.:----:           .                             
```

A streaming automatic speech recognition (ASR) model for Dutch language, trained from scratch using the [icefall](https://github.com/k2-fsa/icefall) framework. This repository contains a **25M parameter** Zipformer small streaming model optimized for real-time transcription of Dutch speech.

## Releases and model vocabularies

Releases publish the Dutch INT8 model as `.tar.bz2`, plus a separate
`bpe.vocab` for each language. The English ONNX model remains hosted
[upstream by Sherpa](https://huggingface.co/csukuangfj/sherpa-onnx-streaming-zipformer-en-20M-2023-02-17);
only its matching exported vocabulary is stored here. See the
[English vocabulary notes](sherpa-onnx-streaming-zipformer-en-20M-2023-02-17/README.md)
and [Dutch model notes](sherpa-onnx-streaming-zipformer-nl-25M-2026-11-29/README.md).
These vocabularies are model-specific and must be replaced together with the
corresponding model when its tokenizer changes.

Push a version tag such as `v1.0.0` to run the release workflow. It builds the
Dutch archive with the recognizer files at its root, publishes both vocabularies
separately, `SHA256SUMS`, and a schema-v2 `manifest.json` with the exact release
URLs, sizes and checksums. Copy the generated manifest to the app's manifest
host only after the release is available. Release
assets are immutable inputs to the manifest; publish a new tag for changes.

To build the same artifacts locally (requires `bash`, `tar`, `bzip2`,
`sha256sum` and `jq`):

```sh
bash scripts/build-release.sh /tmp/jacky-model-release OWNER/REPOSITORY v1.0.0
```

The Dutch files are part of this repository and must be present in the checkout
(with Git LFS files hydrated, if used).

## Overview

This model is based on the efficient Zipformer architecture designed by K2-FSA, which achieves state-of-the-art performance with 50% fewer FLOPs than Conformer models. It uses a UNet-style multi-scale encoder with specialized modules (BiasNorm, Swoosh, Balancer, Whitener) and is optimized for edge deployment via ONNX runtime.

**Key Features:**
- **Streaming Architecture**: Real-time transcription with low latency
- **Dutch Language Optimized**: Trained on diverse Dutch speech datasets
- **Efficient Design**: 25M parameters suitable for mobile and edge devices
- **Dual Precision Support**: Both INT8 (quantized) and FP32 (full precision) versions available

## Model Specifications

| Property | Value |
|----------|-------|
| Model Size | Small (~25M parameters) |
| Architecture | Streaming Zipformer (pruned_transducer_stateless7_streaming) |
| Encoder Layers | 5 layers with UNet structure |
| Feedforward Dims | 768 (all layers) |
| Attention Heads | 8 (all layers) |
| Encoder Dims | 256 (all layers) |
| Attention Dims | 192 (all layers) |
| CNN Kernel Size | 31 (all encoder layers) |
| Decoder Dim | 512 |
| Joiner Dim | 512 |
| Decode Chunk Length | 32 frames |
| Vocabulary Size | 500 tokens |
| BPE Model | Dutch-specific SentencePiece |
| Training Epochs | 30 |
| Validation Loss (final) | ~0.2355 |

## Dataset Composition

The model was trained on a carefully curated mix of Dutch speech data:

1. **Facebook Multilingual LibriSpeech (Dutch)**: 
   - Train: ~476K cuts from MLS Dutch subset
   - Dev: ~3K cuts
   - Test: ~3K cuts

2. **FLEURS (nl_nl)**:
   - Train: ~2.9K cuts
   - Dev: ~171 cuts  
   - Test: ~364 cuts

3. **Common Voice Scripted Speech 27.0 Dutch**:
   - Train: ~46.5K cuts
   - Dev: ~12.3K cuts
   - Test: ~12.3K cuts

**Total Training Data**: ~526K speech cuts, with some data augmentation through repetition strategies.

## Model Files

### Model Files

Dutch model files are located in `sherpa-onnx-streaming-zipformer-nl-25M-2026-11-29/`:

**FP32 Bundle (Full Precision)**:
- `encoder.onnx` (~86 MB) - Encoder model
- `decoder.onnx` (~2 MB) - Decoder model  
- `joiner.onnx` (~1 MB) - Joiner network
- `bpe.model` - SentencePiece BPE model
- `bpe.vocab` - BPE vocabulary file
- `tokens.txt` - Token definitions

**INT8 Bundle (Quantized for Mobile)**:
- `encoder.int8.onnx` (~41 MB) - Quantized encoder
- `decoder.int8.onnx` (~540 KB) - Quantized decoder
- `joiner.int8.onnx` (~260 KB) - Quantized joiner
- `tokens.txt`, `bpe.vocab` - Shared token definitions

## Installation

### Requirements

```bash
# Python dependencies
pip install torch sentencepiece onnxruntime sherpa-onnx soundfile librosa datasets
```

### Using the Model with Sherpa-ONNX

```python
import sherpa_onnx
import numpy as np
import soundfile as sf

# Load INT8 model for mobile deployment (run from the Dutch model directory)
recognizer = sherpa_onnx.OnlineRecognizer.from_transducer(
    tokens="tokens.txt",
    encoder="encoder.int8.onnx",
    decoder="decoder.int8.onnx",
    joiner="joiner.int8.onnx",
    num_threads=2,  # Adjust for your CPU cores
)

# Process audio file
audio_path = "your_dutch_audio.flac"
samples, sample_rate = sf.read(audio_path, dtype="float32")

stream = recognizer.create_stream()
stream.accept_waveform(sample_rate, samples)
stream.accept_waveform(sample_rate, np.zeros(int(0.66 * sample_rate), dtype=np.float32))  # EOS
stream.input_finished()

while recognizer.is_ready(stream):
    recognizer.decode_stream(stream)

result = recognizer.get_result(stream)
print(result)
```

### Using with Python Directly

```python
import numpy as np
import onnxruntime as rt

# Load models (run from the Dutch model directory)
encoder = rt.InferenceSession("encoder.onnx")
decoder = rt.InferenceSession("decoder.onnx")
joiner = rt.InferenceSession("joiner.onnx")

# Implement transducer decoder logic (requires icefall framework for full implementation)
```

## Performance

### Word Error Rate (WER) on Test Set

| Dataset | Clips | Reference Words | Errors | WER |
|---------|-------|-----------------|--------|-----|
| MLS Dutch | 20 | 595 | 93 | 15.6% |
| FLEURS | 20 | 437 | 145 | 33.2% |
| Common Voice | 20 | 168 | 29 | 17.3% |

*Note: WER varies based on audio quality, noise levels, and speaking style.*

## Training Configuration

The model was trained with the following hyperparameters:

- **Optimizer**: ScaledAdam (icefall default)
- **Learning Rate**: ~1.77e-03 (final epoch)
- **Mixed Precision**: FP16 training enabled
- **Batch Size**: Dynamic, up to 22 features/batch
- **Gradient Accumulation**: Enabled for effective batch scaling
- **SpecAugment**: Enabled for data augmentation
- **Training Duration**: ~400 seconds max per batch
- **GPU**: NVIDIA RTX 4090 (24GB) or A100
- **Icefall Revision**: f3353b772b0f8f4c7b0c74dc091ebbb0f2d417bf

### Training Script

The training was performed using `zipformer_nl_training.sh` which handles:
1. Dataset preparation and feature extraction
2. BPE vocabulary generation (500 tokens)
3. Model training with chunked streaming inference
4. ONNX export with model averaging (8 checkpoints averaged by default)
5. INT8 quantization for mobile deployment
6. Validation and sanity checks

### Key Training Parameters

| Parameter | Value |
|-----------|-------|
| Model Recipe | `pruned_transducer_stateless7_streaming` |
| Num Encoder Layers | 2,2,2,2,2 (5 layers) |
| Feedforward Dims | 768 (all layers) |
| Attention Heads | 8 (all layers) |
| Encoder Dims | 256 (all layers) |
| CNN Module Kernels | 31 (all layers) |
| Decoder Dim | 512 |
| Joiner Dim | 512 |
| Decode Chunk Length | 32 frames |
| Max Duration | 400 seconds |
| Num Epochs | 30 |
| Use Averaged Model | Yes (for final export) |

### Dataset Details

- **Total Cuts**: ~526K speech cuts
- **MLS Dutch**: Full multilingual LibriSpeech Dutch subset
- **FLEURS**: Google's FLEURS dataset (Dutch nl_nl split)
- **Common Voice 27.0**: Scripted Speech Dutch corpus
- **Repetition Strategy**: Training data repeated to increase effective batch size

## Usage Scenarios

### 1. Real-time Transcription
Use the INT8 bundle for low-latency, on-device transcription of Dutch podcasts, meetings, or live streams.

### 2. Mobile Applications
Deploy on Android/iOS devices using the quantized ONNX models with ONNX Runtime Mobile.

### 3. Edge Devices
Run on Raspberry Pi, Jetson Nano, or similar edge hardware with limited resources.

### 4. Batch Processing
Use FP32 bundle for offline transcription of large audio archives where accuracy is prioritized over speed.

## License

This model is released under the Apache 2.0 license. The training data (Common Voice, MLS, FLEURS) is subject to their respective licenses:

- **Common Voice**: Mozilla Public License (MPL 2.0) - requires attribution and sharing of derivatives
- **MLS (Multilingual LibriSpeech)**: Facebook Research license - typically allows research use with restrictions on redistribution
- **FLEURS**: Google dataset - check specific terms for nl_nl split

Please review dataset licenses before commercial use or redistribution. The model weights themselves are Apache 2.0, but the training data restrictions apply to your use case.

## References

- **Icefall Framework**: https://github.com/k2-fsa/icefall
- **Zipformer Paper**: "A Faster and Better Encoder for Automatic Speech Recognition"
- **Common Voice Dataset**: https://commonvoice.mozilla.org/nl
- **MLS Dutch**: Facebook Multilingual LibriSpeech
- **FLEURS**: Google's multilingual language understanding dataset

## Disclaimer

This model is provided for research and development purposes. Performance may vary based on:
- Audio quality and recording conditions
- Background noise levels
- Speaker accents and dialects
- Speaking rate and clarity

Always test with your specific use case before deployment in production environments.

---

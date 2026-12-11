# Model Specifications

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

# Dataset Composition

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

# Model Files

The release workflow packages the four INT8 recognizer files at the archive
root and publishes `bpe.vocab` as a separate versioned release asset.
The vocabulary and model must be kept together; they are not
interchangeable with the English model's vocabulary.

## Model Files

All model files are located in the repository root:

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

# Performance

## Word Error Rate (WER) on Test Set

| Dataset | Clips | Reference Words | Errors | WER |
|---------|-------|-----------------|--------|-----|
| MLS Dutch | 20 | 595 | 93 | 15.6% |
| FLEURS | 20 | 437 | 145 | 33.2% |
| Common Voice | 20 | 168 | 29 | 17.3% |

*Note: WER varies based on audio quality, noise levels, and speaking style.*

# Training Configuration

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

## Key Training Parameters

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

## Dataset Details

- **Total Cuts**: ~526K speech cuts
- **MLS Dutch**: Full multilingual LibriSpeech Dutch subset
- **FLEURS**: Google's FLEURS dataset (Dutch nl_nl split)
- **Common Voice 27.0**: Scripted Speech Dutch corpus
- **Repetition Strategy**: Training data repeated to increase effective batch size

# Usage Scenarios

## 1. Real-time Transcription
Use the INT8 bundle for low-latency, on-device transcription of Dutch podcasts, meetings, or live streams.

## 2. Mobile Applications
Deploy on Android/iOS devices using the quantized ONNX models with ONNX Runtime Mobile.

## 3. Edge Devices
Run on Raspberry Pi, Jetson Nano, or similar edge hardware with limited resources.

## 4. Batch Processing
Use FP32 bundle for offline transcription of large audio archives where accuracy is prioritized over speed.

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

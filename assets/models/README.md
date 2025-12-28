# AI Models for Lumo Chat

This directory contains the TensorFlow Lite models used for on-device AI generation.

## 📦 Required Models

Due to size constraints, models are not included in the repository. Please download them separately:

### 1. **Stable Diffusion (Image Generation)**
- **File**: `stable_diffusion.tflite`
- **Size**: ~400 MB
- **Purpose**: Text-to-image generation
- **Download**: [TensorFlow Hub](https://tfhub.dev/google/mobile-model-zoo)
- **Alternative**: Use [Hugging Face](https://huggingface.co/models?library=tf-lite&task=text-to-image)

### 2. **Text-to-Video Model**
- **File**: `text_to_video.tflite`
- **Size**: ~600 MB
- **Purpose**: Generate short videos from text prompts
- **Download**: [Coming soon]
- **Note**: Currently experimental

### 3. **Music Generation Model**
- **File**: `music_gen.tflite`
- **Size**: ~200 MB
- **Purpose**: AI music composition
- **Download**: [MagentaJS Models](https://github.com/magenta/magenta-js)

### 4. **Text Generation (GPT-2)**
- **File**: `gpt2.tflite`
- **Size**: ~500 MB
- **Purpose**: Conversational AI and text completion
- **Download**: [TFLite Model Garden](https://www.tensorflow.org/lite/models)

---

## 📥 Download & Setup Instructions

### Option 1: Manual Download

1. Download models from the links above
2. Place them in this directory: `assets/models/`
3. Ensure files are named exactly as listed above
4. Run `flutter pub get` to update assets

### Option 2: Auto-Download Script (Coming Soon)

```bash
# Run from project root
./scripts/download_models.sh
```

---

## 🖥️ Hardware Requirements

### Minimum Specifications:
- **RAM**: 4GB minimum, 8GB recommended
- **Storage**: 2GB free space for models
- **GPU**: Optional but recommended (Mali, Adreno, PowerVR)

### Platform Support:
- ✅ **Android** - SDK 26+ (Android 8.0+)
  - Best: Snapdragon 8xx series with Adreno GPU
  - Good: Mediatek with Mali GPU
  
- ✅ **iOS** - iOS 12+
  - Best: iPhone 11+ with Neural Engine
  - Good: iPhone 8+

- ✅ **Windows** - Windows 10+
  - Best: Dedicated GPU (NVIDIA/AMD)
  - Good: Intel integrated graphics

- 🔄 **Web** - Limited support
  - WebGL 2.0 required
  - Models run significantly slower

---

## ⚡ Performance Optimization

### Device Tier Detection

Lumo automatically detects your device capabilities:

- **Tier 1 (High-end)**: Full-resolution, all models
- **Tier 2 (Mid-range)**: Reduced resolution, optimized models
- **Tier 3 (Low-end)**: Minimal AI features, cloud fallback

### Manual Optimization

Edit `lib/core/ai/local_ai_engine.dart`:

```dart
// Reduce memory limit (default: 500MB)
static const int maxMemoryMB = 300;

// Disable specific models
ModelType.stableDiffusion: false,
```

---

## 🔧 Troubleshooting

### "Model file not found"
- Ensure models are in `assets/models/` directory
- Check file names match exactly (case-sensitive)
- Run `flutter clean` and `flutter pub get`

### "Out of memory"
- Close other apps
- Reduce model quality in settings
- Enable cloud mode as fallback

### "Model loading slow"
- First load is always slower (model initialization)
- Subsequent loads use cache
- Consider pre-loading models at app startup

---

## 📊 Model Details

| Model | Input | Output | Inference Time* |
|-------|-------|--------|----------------|
| Stable Diffusion | Text (256 chars) | 512x512 image | ~15s |
| Text-to-Video | Text (128 chars) | 5s video (24fps) | ~45s |
| Music Gen | Text (64 chars) | 30s audio | ~20s |
| GPT-2 | Text (512 chars) | Text (2048 chars) | ~5s |

*Inference time on Snapdragon 865, results may vary

---

## 🌐 Cloud Fallback

If a model fails to load or device isn't capable:

1. App automatically switches to cloud mode
2. Uses OpenAI, Stability AI, or similar APIs
3. Requires internet connection
4. May incur API costs (configure in settings)

---

## 📝 License Notes

- Models may have separate licenses from the app
- Commercial use may require licensing
- Check individual model licenses before distribution
- Some models are for research/educational use only

---

## 🆘 Need Help?

- **Discord**: [Join our community](https://discord.gg/lumo)
- **Email**: ai-support@lumo.app
- **Docs**: [AI Models Guide](https://docs.lumo.app/ai-models)

---

**Last Updated**: 2025-12-23

#!/bin/bash

MODELS_DIR="assets/ai_models"

echo "🧠 LUMO AI Model Downloader"
echo "============================="

mkdir -p "$MODELS_DIR"

declare -A models
models=( 
    ["llama-2-7b-chat.Q4_K_M.gguf"]="https://huggingface.co/TheBloke/Llama-2-7B-Chat-GGUF/resolve/main/llama-2-7b-chat.Q4_K_M.gguf?download=true"
    ["phi3-mini-4k-instruct.gguf"]="https://huggingface.co/microsoft/Phi-3-mini-4k-instruct-gguf/resolve/main/Phi-3-mini-4k-instruct-q4.gguf?download=true"
    ["tinyllama-1.1b-chat.Q4_K_M.gguf"]="https://huggingface.co/TheBloke/TinyLlama-1.1B-Chat-v1.0-GGUF/resolve/main/tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf?download=true"
)

for file in "${!models[@]}"; do
    url="${models[$file]}"
    filepath="$MODELS_DIR/$file"
    
    echo ""
    echo "🔍 Checking $file..."
    
    if [ -f "$filepath" ]; then
        echo "✅ $file already exists."
    else
        echo "⬇️ Downloading..."
        curl -L "$url" -o "$filepath"
        if [ $? -eq 0 ]; then
            echo "✅ Download Complete."
        else
            echo "❌ Download Failed."
        fi
    fi
done

echo ""
echo "🎉 All checks complete. LUMO AI is ready."

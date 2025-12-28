$models = @{
    "Llama-2-7B" = @{
        "Url"  = "https://huggingface.co/TheBloke/Llama-2-7B-Chat-GGUF/resolve/main/llama-2-7b-chat.Q4_K_M.gguf?download=true"
        "File" = "llama-2-7b-chat.Q4_K_M.gguf"
    }
    "Phi-3-Mini" = @{
        "Url"  = "https://huggingface.co/microsoft/Phi-3-mini-4k-instruct-gguf/resolve/main/Phi-3-mini-4k-instruct-q4.gguf?download=true"
        "File" = "phi3-mini-4k-instruct.gguf"
    }
    "TinyLlama"  = @{
        "Url"  = "https://huggingface.co/TheBloke/TinyLlama-1.1B-Chat-v1.0-GGUF/resolve/main/tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf?download=true"
        "File" = "tinyllama-1.1b-chat.Q4_K_M.gguf"
    }
}

$outputDir = "assets/ai_models"

Write-Host "🧠 LUMO AI Model Downloader"
Write-Host "============================="

if (!(Test-Path -Path $outputDir)) {
    New-Item -ItemType Directory -Path $outputDir | Out-Null
    Write-Host "📂 Created directory: $outputDir"
}

foreach ($name in $models.Keys) {
    $model = $models[$name]
    $file = "$outputDir/$($model.File)"
    $url = $model.Url

    Write-Host "`n🔍 Checking $name..."
    
    if (Test-Path -Path $file) {
        Write-Host "✅ $name already exists."
    }
    else {
        Write-Host "⬇️ Downloading $name from HuggingFace..."
        try {
            Invoke-WebRequest -Uri $url -OutFile $file
            Write-Host "✅ Download Complete: $name"
        }
        catch {
            Write-Host "❌ Failed to download $name. Error: $_"
        }
    }
}

Write-Host "`n🎉 All checks complete. LUMO AI is ready."

"""Convierte un clasificador de especies de Hugging Face a Core ML (Aves.mlpackage).

Funciona en Windows, Mac o Linux (no hace falta Mac para convertir):
    pip install torch transformers coremltools==8.* pillow
    python convertir_modelo.py
Deja Aves.mlpackage y etiquetas en ../VistaPajaro/Modelos/. Xcode lo compila a Aves.mlmodelc.

Modelo por defecto: chriamue/bird-species-classifier (MIT, 525 especies del dataset de Kaggle).
Cubre bastantes aves europeas pero no todas; más adelante se puede cambiar por uno entrenado
con especies de España pasando otro id con --modelo.
"""
import argparse, json, pathlib
import torch, coremltools as ct
from transformers import AutoImageProcessor, AutoModelForImageClassification

p = argparse.ArgumentParser()
p.add_argument("--modelo", default="chriamue/bird-species-classifier")
a = p.parse_args()
salida = pathlib.Path(__file__).resolve().parent.parent / "VistaPajaro" / "Modelos"
salida.mkdir(parents=True, exist_ok=True)

proc = AutoImageProcessor.from_pretrained(a.modelo)
modelo = AutoModelForImageClassification.from_pretrained(a.modelo).eval()
lado = proc.size.get("height") or proc.size.get("shortest_edge") or 224
media, desv = proc.image_mean, proc.image_std

class Envoltorio(torch.nn.Module):
    """Recibe la imagen en 0..1 y normaliza dentro, para que Core ML acepte una foto directamente."""
    def __init__(s, m):
        super().__init__(); s.m = m
        s.register_buffer("mu", torch.tensor(media).view(1, 3, 1, 1))
        s.register_buffer("sd", torch.tensor(desv).view(1, 3, 1, 1))
    def forward(s, x):
        return torch.softmax(s.m(pixel_values=(x - s.mu) / s.sd).logits, dim=-1)

ejemplo = torch.rand(1, 3, lado, lado)
traza = torch.jit.trace(Envoltorio(modelo), ejemplo)
etiquetas = [modelo.config.id2label[i] for i in range(len(modelo.config.id2label))]
ml = ct.convert(
    traza,
    inputs=[ct.ImageType(name="imagen", shape=ejemplo.shape, scale=1 / 255.0)],
    classifier_config=ct.ClassifierConfig(etiquetas),
    minimum_deployment_target=ct.target.iOS17,
)
ml.short_description = f"Especies de aves ({len(etiquetas)}) · {a.modelo}"
ml.save(salida / "Aves.mlpackage")
(salida / "etiquetas.json").write_text(json.dumps(etiquetas, ensure_ascii=False, indent=1), encoding="utf-8")
print(f"Listo: {len(etiquetas)} especies -> {salida / 'Aves.mlpackage'}")

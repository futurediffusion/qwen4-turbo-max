# ⚡ Qwen4 Turbo Max

### Grandes modelos. GPUs pequeñas. Rendimiento real.

Ejecuta un potente modelo Qwen4 MoE localmente en hardware de consumo, sin necesidad de una estación de trabajo cara ni de una GPU enorme.

🚀 Optimizado para GPU NVIDIA de poca VRAM.

🧠 Contexto de 32K en nuestro sistema probado de 8 GB de VRAM / 16 GB de RAM.

💻 Instalación orientada a Windows.

🔒 Inferencia local sin tarifas de API en la nube.

📊 Benchmarks de rendimiento transparentes y reproducibles.

Construido por **Future Diffusion**.

[🇬🇧 Read in English](README.md) · [🤗 Descargar el modelo exacto](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/tree/main/UD-IQ2_S)

[![Windows](https://img.shields.io/badge/OS-Windows-blue?style=flat-square)](https://www.microsoft.com/windows)
[![NVIDIA CUDA](https://img.shields.io/badge/Backend-NVIDIA%20CUDA%2012.4-76B900?style=flat-square&logo=nvidia)](https://developer.nvidia.com/cuda-toolkit)
[![Probado en 8GB de VRAM](https://img.shields.io/badge/Probado%20en-8GB%20VRAM-FF6600?style=flat-square)](https://www.nvidia.com/es-es/geforce/graphics-cards/rtx-4060/)
[![Contexto 32K](https://img.shields.io/badge/Contexto-32K%20tokens-00BFFF?style=flat-square)](https://github.com/ggerganov/llama.cpp)
[![llama.cpp b12973](https://img.shields.io/badge/Runtime-llama.cpp%20b12973-444444?style=flat-square)](https://github.com/ggerganov/llama.cpp/releases)
[![Licencia: MIT](https://img.shields.io/badge/Licencia-MIT-green?style=flat-square)](LICENSE)

---

## ⚡ Resumen

Los modelos de lenguaje grandes son potentes, pero ejecutarlos localmente suele requerir una GPU con 24 GB de VRAM o alquilar instancias costosas en la nube. La mayoría de los equipos de consumo —una RTX 4060 con 8 GB de VRAM y 16 GB de RAM— quedan excluidos.

**Qwen4 Turbo Max** lo cambia. Es una distribución curada, orientada a Windows, que ejecuta el modelo Qwen4-35B-A3B-UD-IQ2_S (mezcla de expertos) localmente a través de una API compatible con OpenAI, usando un único perfil de inferencia verificado llamado **TURBO MAX 32K**. Sin modos experimentales. Sin menú de configuraciones abandonadas. Una sola configuración, respaldada por resultados medidos.

## 🔥 ¿Por qué Turbo Max?

Qwen4-35B-A3B es un modelo de Mezcla de Expertos (MoE): sus pesos son mucho más grandes de lo que cabe en 8 GB de VRAM, pero solo un subconjunto de expertos está activo por cada token. Turbo Max aprovecha esto colocando un subconjunto de capas de expertos en la GPU y manteniendo el resto en la RAM del sistema, además de cachear activaciones de expertos en una caché MoE dedicada.

El resultado es una ubicación híbrida de expertos CPU/GPU que permite ejecutar un modelo MoE de clase 35B en una tarjeta de 8 GB. No es una garantía para cualquier ordenador: es la configuración que medimos y verificamos en nuestro hardware de referencia.

## 📊 Rendimiento

Todas las cifras a continuación provienen de nuestro hardware de referencia (RTX 4060 8 GB, Intel i5-11400F, 16 GB de RAM, Windows 11, llama.cpp b12973 CUDA 12.4) ejecutando el perfil **TURBO MAX 32K**. Los resultados en frío y en caliente se muestran por separado; los cálidos reutilizan la caché KV/prompt (reutilización de grafo).

| Situación | Métrica | Valor | Condición |
|---|---|---:|---|
| Hardware de referencia | Decode (sostenido, cálido) | hasta ~34 t/s | evidencia del log de llama.cpp b12973 |
| Hardware de referencia | Decode (histórico, productivo) | 34.35 t/s | medido y verificado |
| Hardware de referencia | Decode (histórico, contexto corto cálido) | hasta 38 t/s | caché cálida, contexto corto |
| Hardware de referencia | Decode (histórico, contexto largo) | 30.15 t/s | contexto largo |
| Hardware de referencia | Prefill (frío) | ~86 t/s | primera petición, mmap desde disco |
| Hardware de referencia | Prefill (cálido, caché reutilizada) | hasta ~412 t/s | reutilización de grafo / caché cálida |
| Histórico (24.157 entrada / 512 salida) | Prefill | 682.44 t/s | caché cálida, b12973 |
| Histórico (24.157 entrada / 512 salida) | Decode | 30.15 t/s | Turbo Max |
| Histórico (24.157 entrada / 512 salida) | Tiempo total | 52.34 s | Turbo Max |

> "Hasta 38 tokens/s observados en nuestro hardware de referencia bajo condiciones de caché cálida."

Esto **no** es una afirmación de que el modelo genere siempre a 38 tokens/s. El prefill del primer arranque en frío es más lento porque los pesos del modelo se mapean en memoria desde el disco. Las peticiones siguientes se benefician de la reutilización de caché y son notablemente más rápidas.

El pico de VRAM en el sistema de referencia fue de aproximadamente **7.6 GB de 8 GB**, dejando margen en una tarjeta de 8 GB. La RAM es el límite más ajustado: se recomiendan 16 GB, y cerrar otras aplicaciones evita paginación excesiva.

## 🖥️ Hardware probado

Esta es la configuración que desarrollamos y probamos. **No** es una garantía universal.

| Componente | Especificación |
|---|---|
| GPU | NVIDIA GeForce RTX 4060 |
| VRAM | 8 GB |
| CPU | Intel Core i5-11400F |
| Hilos | 12 |
| RAM | 16 GB |
| Sistema | Windows 11 |
| Backend | CUDA 12.4 |
| Runtime | llama.cpp b12973 |
| Modelo | Qwen4-35B-A3B-UD-IQ2_S |
| Contexto | 32768 tokens |

Otras GPU NVIDIA de 8 GB con especificaciones similares podrían beneficiarse, pero no afirmamos compatibilidad certificada con hardware no probado.

## Modelo y runtime

**Modelo exacto:** Qwen4-35B-A3B · **Cuantización:** Unsloth Dynamic UD-IQ2_S (GGUF) · **Tamaño total:** ~25,5 GB (23,8 GiB).

🤗 **[Descargar el modelo exacto en Hugging Face](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/tree/main/UD-IQ2_S)**

| Archivo requerido | Tamaño aproximado | Descarga |
|---|---:|---|
| `Qwen4-35B-A3B-UD-IQ2_S-00001-of-00002.gguf` | 14 GB | [Parte 1](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/UD-IQ2_S/Qwen4-35B-A3B-UD-IQ2_S-00001-of-00002.gguf) |
| `Qwen4-35B-A3B-UD-IQ2_S-00002-of-00002.gguf` | 11,5 GB | [Parte 2](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/UD-IQ2_S/Qwen4-35B-A3B-UD-IQ2_S-00002-of-00002.gguf) |

Descarga **ambas partes**, guárdalas juntas en la misma carpeta sin renombrarlas y selecciona la ubicación del modelo durante la instalación. El servidor carga la segunda parte automáticamente. No sustituyas esta cuantización por otra si quieres reproducir los benchmarks de Turbo Max.

El modelo no está incluido en este repositorio. Los pesos y la cuantización pertenecen a sus respectivos autores. Runtime de referencia: llama.cpp b12973, CUDA 12.4.

## 🚀 Inicio rápido

1. Descargue el repositorio o un GitHub Release y extrájalo en cualquier carpeta.
2. Ejecute **`INSTALL.bat`**. Comprueba Windows, GPU NVIDIA, VRAM, RAM, espacio en disco y controlador, y luego descarga el runtime de llama.cpp (o lo omite si ya está presente).
3. Descargue o copie el modelo dividido en dos partes **Qwen4-35B-A3B-UD-IQ2_S** (consulte [Modelo y runtime](#modelo-y-runtime)) y señale al instalador la parte `00001`. La parte `00002` se carga automáticamente.
4. Ejecute **`START.bat`**. La consola muestra los recursos, carga el modelo, espera a `/health` e imprime la dirección de la API local.
5. Llame a la API en `http://127.0.0.1:8081/v1` (compatible con OpenAI).

Detenga el servidor en cualquier momento con **`STOP.bat`**. Consulte el estado con **`STATUS.bat`**. Ejecute un benchmark de muestra con **`BENCHMARK.bat`**.

## ⚙️ Cómo funciona

Qwen4 Turbo Max combina técnicas consolidadas —no las inventa— y las configura para una GPU de consumo con poca VRAM:

- **Mezcla de Expertos (MoE).** El modelo dirige cada token a un pequeño subconjunto de sus sub-redes expertas, por lo que no necesita todos los pesos en VRAM a la vez.
- **Ubicación híbrida de expertos.** 12 capas de expertos permanecen residentes en la GPU; el resto de las capas de expertos reside en la RAM del sistema (`moe-cache-cpu-share 0`).
- **Caché MoE.** Una caché de 1024 MiB almacena activaciones de expertos para evitar recomputarlas entre tokens.
- **Caché KV cuantificado.** La caché KV usa cuantificación Q8_0 para reducir el ancho de banda de memoria y la presión sobre la VRAM.
- **Mapeo en memoria (`mmap`) + carga lenta (lazy loading).** Los pesos del modelo se mapean en memoria y se cargan bajo demanda, en lugar de copiarse por completo a la RAM al arrancar.
- **Una secuencia paralela, MTP desactivado.** Una petición a la vez; decodificación especulativa desactivada para un comportamiento estable y predecible.

Los ajustes completos y no experimentales están en `config/turbo-max-32k.json` y coinciden exactamente con el lanzador productivo medido.

## 🔌 Integración con la API

El servidor expone una API compatible con OpenAI en `http://127.0.0.1:8081/v1` (solo localhost por defecto). Ejemplos:

**Python**
```python
import requests
r = requests.post("http://127.0.0.1:8081/v1/chat/completions", json={
    "model": "Qwen4-35B-A3B-turbo-max",
    "messages": [{"role": "user", "content": "Hola, ¿cómo estás?"}],
    "max_tokens": 256,
    "temperature": 0.2
})
print(r.json()["choices"][0]["message"]["content"])
```

**PowerShell**
```powershell
Invoke-RestMethod -Uri "http://127.0.0.1:8081/v1/chat/completions" -Method Post `
  -ContentType "application/json" -Body ('{"model":"Qwen4-35B-A3B-turbo-max","messages":[{"role":"user","content":"Hola"}],"max_tokens":256}' | ConvertTo-Json)
```

**Pi Coding Agent** (harness local recomendado para programación): apunte Pi a `http://127.0.0.1:8081/v1` con el alias de modelo `Qwen4-35B-A3B-turbo-max`. Pi se presenta como el harness recomendado para programación local; este repositorio no incluye configuraciones personales de Pi, habilidades privadas ni historial de sesiones.

**OpenCode** y otras aplicaciones compatibles con endpoints OpenAI pueden conectarse del mismo modo. No prometemos compatibilidad con herramientas que no hayamos verificado.

## 🧪 Benchmarks

`BENCHMARK.bat` ejecuta un prompt de prueba reproducible contra el servidor local e informa de tokens reales de entrada/salida, prefill, decode, tiempo total, VRAM, RAM y condición de caché. Los resultados se escriben en `benchmarks/last-benchmark.json` y en una copia con marca de tiempo en `benchmarks/`.

Los resultados de referencia de nuestro hardware probado están en `benchmarks/reference-results.json`. Animamos a los usuarios a enviar sus propios resultados a través de la [plantilla de envío de benchmark](.github/ISSUE_TEMPLATE/benchmark_submission.md) para que la comunidad pueda comparar configuraciones en hardware económico.

No se inventaron benchmarks para ganar visibilidad. Cualquier cifra que no podamos respaldar con los logs del servidor se omite o se etiqueta claramente como histórica.

## 📋 Requisitos y limitaciones

**Requisitos**
- Windows 10 / 11
- GPU NVIDIA con controladores CUDA (probado: RTX 4060, 8 GB, controlador 610.88)
- ~40 GB de espacio libre en disco (runtime + dos partes GGUF del modelo, ~25.5 GB en total)
- 16 GB de RAM recomendados (8 GB de mínimo; el contexto 32K necesita RAM libre)
- Runtime llama.cpp b12973 CUDA 12.4 (descargado por el instalador o colocado manualmente)

**Limitaciones conocidas**
- **Falta de memoria:** 16 GB de RAM es ajustado para el contexto 32K. Cierre navegadores y aplicaciones pesadas; si no, el sistema paginará al disco y la generación se ralentizará drásticamente.
- **Falta de DLL de CUDA:** asegúrese de que los controladores de NVIDIA y CUDA 12.4 estén instalados; `nvidia-smi` debe funcionar.
- **Modelo no encontrado:** ambas partes GGUF (`00001-of-00002`, `00002-of-00002`) deben estar presentes juntas.
- **Puerto en uso:** solo una instancia del servidor de este modelo puede ejecutarse a la vez; use `STOP.bat` primero.
- **Primera generación lenta:** el prefill en frío mapea los pesos en memoria desde el disco; las peticiones siguientes son más rápidas.
- **Paginación excesiva:** ocurre cuando la RAM libre es demasiado baja; reduzca el contexto o cierre aplicaciones.
- **Cuantificación incorrecta:** solo se admiten los dos archivos GGUF en IQ2_S por este perfil.

Este es el hardware probado, no una garantía universal. Los resultados varían según el sistema.

## ❓ Solución de problemas

| Problema | Causa probable | Qué hacer |
|---|---|---|
| El servidor no inicia | Falta el runtime o el modelo | Ejecute `INSTALL.bat`; confirme que ambas partes GGUF están presentes |
| `nvidia-smi` no se encuentra / falta DLL de CUDA | Falta el controlador de NVIDIA o CUDA | Instale el controlador de NVIDIA + CUDA 12.4; reinicie |
| Falta de memoria / lentitud extrema | RAM libre insuficiente | Cierre aplicaciones; use 16 KB de contexto como mínimo; evite otros usuarios de la GPU |
| El puerto 8081 está en uso | Otra instancia del servidor | Ejecute `STOP.bat` o cierre el otro servidor |
| Primera generación lenta | Arranque en frío, pesos mapeados desde disco | Normal; las peticiones siguientes son más rápidas |
| Modelo / cuantificación incorrecta | Archivo no-IQ2_S o una sola parte | Use los dos archivos GGUF en IQ2_S |

## 🤝 Contribuciones

Recibimos con agrado resultados de otro hardware. Ejecute `BENCHMARK.bat` en su sistema y abra un [envío de benchmark](.github/ISSUE_TEMPLATE/benchmark_submission.md) con su GPU, VRAM, CPU, RAM, modelo, cuantificación, contexto, prefill/decode t/s y si funcionó. Las configuraciones reproducibles para hardware económico benefician a toda la comunidad.

También son bienvenidos los informes de errores, compatibilidad de hardware y solicitudes de funcionalidad a través de las plantillas de issues.

## ⭐ Apoye el proyecto

Si Turbo Max le ayuda a ejecutar modelos más grandes en el hardware que ya posee, considere darle una estrella a este repositorio. Así ayuda a que otros usuarios con poca VRAM descubran el proyecto.

## 🙏 Créditos

- **Qwen / Alibaba Cloud** — modelo base Qwen4-35B-A3B
- **ggerganov / colaboradores de llama.cpp** — runtime de llama.cpp (b12973, CUDA 12.4)
- **[Unsloth](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF)** — cuantización GGUF UD-IQ2_S del modelo Qwen4-35B-A3B
- **NVIDIA** — CUDA 12.4

Este proyecto es una distribución optimizada, un conjunto de configuraciones y herramientas de instalación. No somos los creadores del modelo base ni de llama.cpp.

## 📜 Licencia

El código y las herramientas de este repository se publican bajo la [Licencia MIT](LICENSE) (sujeta a aprobación del mantenedor antes de la publicación).

Los componentes de terceros (llama.cpp, CUDA, el modelo Qwen, la cuantificación GGUF) están sujetos a sus propias licencias y **no** se vuelven a licenciar aquí. Véase `THIRD_PARTY_NOTICES.md`.

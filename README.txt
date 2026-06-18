# RiskSIM Lab + Gemini IA + Simulación 3D

Este paquete incluye:
- index.html con diseño azul/celeste similar a RiskSIM Lab.
- assets/risksim-logo.jpeg con el logo proporcionado.
- api/gemini.js para conectar Gemini IA desde Vercel.

## Cómo activar Gemini IA en Vercel

1. Sube esta carpeta o ZIP a Vercel.
2. Entra a tu proyecto en Vercel.
3. Ve a Settings > Environment Variables.
4. Agrega:
   - Name: GEMINI_API_KEY
   - Value: tu clave de Google AI Studio
   - Environments: Production, Preview y Development
5. Guarda.
6. Ve a Deployments y haz Redeploy.

Opcional:
- Puedes agregar GEMINI_MODEL con el valor gemini-2.0-flash o el modelo que prefieras.

## Importante
No pegues la API Key dentro del HTML. La clave debe estar en Vercel Environment Variables.


SI NO TIENES PYTHON:
Da doble clic en ABRIR_SIN_PYTHON.bat.
Este usa PowerShell de Windows para abrir el proyecto en:
http://localhost:5500/app.html#risk3d

No cierres la ventana negra mientras uses la página.


VERSION RAPIDA:
Se reemplazo el compresor pesado por un modelo GLB ligero para que cargue rapido en navegador y en Vercel.
El motor y la bomba se mantienen como modelos GLB reales.

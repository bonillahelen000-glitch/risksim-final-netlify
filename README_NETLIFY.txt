RiskSIM Lab - Versión lista para Netlify

SUBIDA RÁPIDA:
1. Entra a https://app.netlify.com/drop
2. Arrastra la carpeta completa RiskSIM_Gemini_3D.
3. Espera que Netlify publique la página.
4. Abre el enlace que Netlify genera.

GEMINI:
1. En Netlify, entra a Site configuration.
2. Entra a Environment variables.
3. Agrega:
   GEMINI_API_KEY = tu clave de Gemini
4. Guarda y vuelve a desplegar el sitio.

IMPORTANTE:
Para que Gemini funcione en Netlify, este proyecto usa:
netlify/functions/gemini.js
y app.html llama a:
 /.netlify/functions/gemini

# Enterprise Performance Challenge - ShopTech Solutions

## 📋 Descripción
Implementación completa de pruebas de performance para plataforma de e-commerce con arquitectura de microservicios.

## 🏗️ Arquitectura del Test
- **7 Microservicios** simulados con Mock Server
- **Controladores avanzados** de JMeter implementados
- **Flujo completo** de usuario: Login → Perfil → Productos → Carrito
- **Configuración externalizada** por ambientes

## 🚀 Ejecución Rápida

### Prerrequisitos
- Apache JMeter 5.6.3
- PowerShell (como Administrador)

### Pasos de Ejecución
1. **Terminal 1:** Iniciar Mock Server
   \\\powershell
   Set-ExecutionPolicy RemoteSigned -Scope Process -Force
   .\scripts\mock-server-admin.ps1
   \\\

2. **Terminal 2:** Ejecutar Pruebas
   \\\powershell
   Set-ExecutionPolicy RemoteSigned -Scope Process -Force
   .\scripts\run-complete-test.ps1
   \\\

3. **Ver Reporte:** Abrir \
eports/dashboard/index.html\

## 📊 Resultados Obtenidos
- ✅ Todos los endpoints responden correctamente
- ✅ Tiempos de respuesta dentro de SLAs esperados
- ✅ Reportes HTML generados automáticamente
- ✅ Pruebas distribuidas configuradas

## 📁 Estructura del Proyecto
\\\
enterprise-challenge/
├── test-plans/          # Planes de prueba JMeter
│   ├── main-test-plan.jmx
│   └── ultra-simple-test.jmx
├── config/              # Configuración por ambiente
│   ├── dev.properties
│   └── production.properties
├── data/               # Datos de prueba
│   ├── users.csv
│   └── products.csv
├── scripts/            # Automatización
│   ├── mock-server-admin.ps1
│   ├── run-complete-test.ps1
│   └── run-distributed.sh
├── reports/            # Reportes y análisis
│   └── dashboard/
│       ├── index.html
│       └── [métricas completas]
└── results/            # Resultados de ejecución
    └── *.jtl
\\\

## 🎯 Características Implementadas
- Switch Controller para routing geográfico
- If Controller para usuarios premium
- Throughput Controller para probabilidades de flujo
- Module Controller para reutilización
- CSV Data Config para datos de prueba
- Header management para correlación

## 👨‍💻 Autor
[Eric Arenas] - Performance Testing Engineer

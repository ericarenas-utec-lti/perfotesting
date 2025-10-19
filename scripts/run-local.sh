#!/bin/bash

echo "🔧 Starting local performance tests..."
echo "📁 Current directory: $(pwd)"

# Chequear si el plan en JMeter existe
if [ ! -f "test-plans/main-test-plan.jmx" ]; then
    echo "❌ Error: test-plans/main-test-plan.jmx not found!"
    exit 1
fi

# Crear carpeta para resultados si no existe
mkdir -p results

# Correr test de Jmeter
jmeter -n -t test-plans/main-test-plan.jmx \
    -l results/local-results-$(date +%Y%m%d-%H%M%S).jtl \
    -e -o reports/html-dashboard \
    -q config/dev.properties

echo "✅ Local tests completed!"
echo "📊 Report available at: reports/html-dashboard/index.html"